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
function GetInventoryItemLink(_, slot) if slot == 1 then return "helm" end end
C_Container = {
  GetContainerNumSlots = function() return 2 end,
  GetContainerItemInfo = function(bag, slot)
    if bag == 0 and slot == 2 then return { itemID = 7, stackCount = 3 } end
  end,
  PickupContainerItem = touch("pickup"), UseContainerItem = touch("use"),
}
C_Item = {
  GetItemInfo = function() return "Junk", "link", 0 end,
  GetItemStats = function() return { ITEM_MOD_STAMINA_SHORT = 5 } end,
  EquipItemByName = touch("equip"),
}
DeleteCursorItem, ClearCursor = touch("delete"), touch("clear")
"""


class Probe(unittest.TestCase):
    def setUp(self):
        self.lua = LuaRuntime()
        self.lua.execute(FAKES)
        with open(os.path.join(ROOT, "probe", "BagTriageProbe", "Probe.lua"), encoding="utf-8") as handle:
            self.lua.execute(handle.read())
        self.lua.execute("SlashCmdList.BAGTRIAGEPROBE('')")

    def test_records_what_exists(self):
        self.assertEqual(self.lua.eval("BagTriageProbeDB.interface"), 16001)
        self.assertTrue(self.lua.eval("BagTriageProbeDB.functions['DeleteCursorItem']"))
        self.assertFalse(self.lua.eval("BagTriageProbeDB.functions['CursorHasItem']"))
        self.assertEqual(self.lua.eval("BagTriageProbeDB.containerFields"), "itemID,stackCount")
        self.assertEqual(self.lua.eval("BagTriageProbeDB.itemInfo[1]"), "Junk")
        self.assertEqual(self.lua.eval("BagTriageProbeDB.statKeys"), "ITEM_MOD_STAMINA_SHORT")

    def test_touches_no_items(self):
        self.assertEqual(self.lua.eval("#TOUCHED"), 0)


if __name__ == "__main__":
    unittest.main()
