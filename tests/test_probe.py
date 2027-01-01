"""Runs the in-game check against fake game functions: it must report, and touch nothing."""
import os
import sys
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, ".deps"))
from lupa.lua51 import LuaRuntime

FAKES = r"""
TOUCHED, OUT, SlashCmdList = {}, {}, {}
local function touch(name) return function() TOUCHED[#TOUCHED + 1] = name end end
function print(...) OUT[#OUT + 1] = table.concat({...}, " ") end
function GetBuildInfo() return "1.60.1", "1", "date", 16001 end
function UnitClass() return "Druid", "DRUID" end
function UnitLevel() return 23 end
function GetNumTalentTabs() return 2 end
function GetTalentTabInfo(i) return i == 1 and "Balance" or "Feral", "icon", i * 5 end
function GetInventoryItemLink(_, slot) if slot == 1 then return "item:5" end end
C_Container = {
  GetContainerNumSlots = function() return 2 end,
  GetContainerItemInfo = function(bag, slot)
    if bag == 0 and slot == 1 then return { hyperlink = "item:8", itemID = 8 } end
    if bag == 0 and slot == 2 then return { hyperlink = "item:7", itemID = 7 } end
  end,
  PickupContainerItem = touch("pickup"), UseContainerItem = touch("use"),
}
C_Item = {
  GetItemInfo = function(link)
    local loc = ({ ["item:5"] = "INVTYPE_HEAD", ["item:8"] = "INVTYPE_FINGER", ["item:7"] = "" })[link]
    return link, link, 2, 30, 25, "", "", 1, loc, 0, 0, 4, 0, 1
  end,
  GetItemStats = function(link) return { ITEM_MOD_STAMINA_SHORT = #link - 2 } end,
  EquipItemByName = touch("equip"),
}
C_TooltipInfo = {
  GetHyperlink = function(link)
    return { lines = { { leftText = link }, { leftText = "Equip: Improves your chance to hit by 1%." } } }
  end,
}
DeleteCursorItem, ClearCursor = touch("delete"), touch("clear")
C_PlayerInfo = { CanUseItem = function(id) return id == 5 end }
"""


class Probe(unittest.TestCase):
    def setUp(self):
        self.lua = LuaRuntime()
        self.lua.execute(FAKES)
        with open(os.path.join(ROOT, "probe", "BagTriageProbe", "Probe.lua"), encoding="utf-8") as handle:
            self.lua.execute(handle.read())
        self.lua.execute("SlashCmdList.BAGTRIAGEPROBE('')")

    def test_records_the_character(self):
        self.assertEqual(self.lua.eval("BagTriageProbeDB.class"), "DRUID")
        self.assertEqual(self.lua.eval("BagTriageProbeDB.level"), 23)
        self.assertEqual(self.lua.eval("BagTriageProbeDB.talentTabs[2]"), "Feral|icon|10")

    def test_records_gear_from_worn_and_bags_but_not_junk(self):
        self.assertEqual(self.lua.eval("#BagTriageProbeDB.gear"), 2)
        self.assertEqual(self.lua.eval("BagTriageProbeDB.gear[1].equipLoc"), "INVTYPE_HEAD")
        self.assertEqual(self.lua.eval("BagTriageProbeDB.gear[2].stats.ITEM_MOD_STAMINA_SHORT"), 4)
        self.assertEqual(self.lua.eval("BagTriageProbeDB.gear[2].tooltip[2]"),
                         "Equip: Improves your chance to hit by 1%.")

    def test_survives_missing_functions(self):
        self.lua.execute("C_TooltipInfo, GetNumTalentTabs = nil, nil; SlashCmdList.BAGTRIAGEPROBE('')")
        self.assertEqual(self.lua.eval("#BagTriageProbeDB.gear"), 2)
        self.assertFalse(self.lua.eval("BagTriageProbeDB.functions['C_TooltipInfo.GetHyperlink']"))

    def test_records_whether_the_character_can_use_it(self):
        self.assertTrue(self.lua.eval("BagTriageProbeDB.gear[1].usable"))
        self.assertIs(self.lua.eval("BagTriageProbeDB.gear[2].usable"), False)

    def test_records_the_spec_and_keeps_other_classes(self):
        self.lua.execute("""
            C_SpecializationInfo = {
              GetSpecialization = function() return 2 end,
              GetSpecializationInfo = function(i) return 100 + i, "Feral" end,
            }
            SlashCmdList.BAGTRIAGEPROBE('')
            UnitClass = function() return "Hunter", "HUNTER" end
            C_SpecializationInfo.GetSpecialization = function() error("nope") end
            SlashCmdList.BAGTRIAGEPROBE('')
        """)
        self.assertEqual(self.lua.eval("BagTriageProbeDB.specs.DRUID.index"), 2)
        self.assertEqual(self.lua.eval("BagTriageProbeDB.specs.DRUID.info"), "102|Feral")
        self.assertIn("nope", self.lua.eval("BagTriageProbeDB.specs.HUNTER.error"))

    def test_records_whether_the_character_can_disenchant(self):
        self.lua.execute("""
            IsPlayerSpell = function(id) return id == 13262 end
            C_Spell = { GetSpellName = function() return "Disenchant" end }
            SpellCanTargetItem = function() return false end
            SlashCmdList.BAGTRIAGEPROBE('')
        """)
        self.assertTrue(self.lua.eval("BagTriageProbeDB.enchant.known"))
        self.assertEqual(self.lua.eval("BagTriageProbeDB.enchant.name"), "Disenchant")
        self.assertTrue(self.lua.eval("BagTriageProbeDB.enchant.canTargetItem"))

    def test_records_how_bags_and_tooltips_are_built(self):
        self.lua.execute("""
            local function itemButton()
              return { GetBagID = function() return 0 end, GetID = function() return 3 end }
            end
            ContainerFrameCombinedBags = {
              IsShown = function() return true end,
              EnumerateValidItems = function()
                local done
                return function() if not done then done = true; return 1, itemButton() end end
              end,
            }
            ContainerFrameMixin = { UpdateItems = function() end }
            TooltipDataProcessor = { AddTooltipPostCall = function() end }
            BuybackItem = function() end
            hooksecurefunc = function() end
            SlashCmdList.BAGTRIAGEPROBE('')
        """)
        self.assertTrue(self.lua.eval("BagTriageProbeDB.bags.has['ContainerFrameMixin.UpdateItems']"))
        self.assertTrue(self.lua.eval("BagTriageProbeDB.bags.has['TooltipDataProcessor.AddTooltipPostCall']"))
        self.assertFalse(self.lua.eval("BagTriageProbeDB.bags.has['ContainerFrame_Update']"))
        self.assertTrue(self.lua.eval("BagTriageProbeDB.bags.has['BuybackItem']"))
        self.assertFalse(self.lua.eval("BagTriageProbeDB.bags.has['C_MerchantFrame.GetBuybackItemID']"))
        frames = "BagTriageProbeDB.bags.frames.ContainerFrameCombinedBags"
        self.assertEqual(self.lua.eval(frames), "1 buttons, first 0:3")

    def test_touches_no_items(self):
        self.assertEqual(self.lua.eval("#TOUCHED"), 0)


if __name__ == "__main__":
    unittest.main()
