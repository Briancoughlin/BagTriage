local dark = function() return gear(1, "INVTYPE_CLOAK", { STRENGTH = 2, AGILITY = 3, armor = 18 }) end
local lambent = function() return gear(2, "INVTYPE_CLOAK", { STRENGTH = 4, SPIRIT = 2, armor = 19 }) end
local function agi(id, loc, n, extra) return gear(id, loc, { AGILITY = n }, extra) end
local function upgrade(item)
  bag(0, { item })
  return NS.GetUpgrade(0, 1)
end

test("offers the better cloak with its percentage", function()
  Game.worn[15] = lambent()
  local up = upgrade(dark())
  eq(up.invSlot, 15)
  eq(string.format("%.1f", up.percent), "302.5")
  eq(up.link, "item:1")
end)

test("does not offer the worse cloak", function()
  Game.worn[15] = dark()
  eq(upgrade(lambent()), nil)
end)

test("replaces the weaker ring", function()
  Game.worn[11], Game.worn[12] = agi(1, "INVTYPE_FINGER", 5), agi(2, "INVTYPE_FINGER", 2)
  eq(upgrade(agi(3, "INVTYPE_FINGER", 3)).invSlot, 12)
end)

test("does not guess that an empty off hand takes a one-hander", function()
  Game.worn[16] = agi(1, "INVTYPE_WEAPON", 5)
  eq(upgrade(agi(2, "INVTYPE_WEAPON", 3)), nil)
end)

test("uses the off hand when a weapon is already there", function()
  Game.worn[16], Game.worn[17] = agi(1, "INVTYPE_WEAPON", 5), agi(2, "INVTYPE_WEAPON", 1)
  eq(upgrade(agi(3, "INVTYPE_WEAPON", 3)).invSlot, 17)
end)

test("offers no one-hander over a two-hander", function()
  Game.worn[16] = agi(1, "INVTYPE_2HWEAPON", 1)
  eq(upgrade(agi(2, "INVTYPE_WEAPON", 30)), nil)
end)

test("compares a two-hander with both hands", function()
  Game.worn[16], Game.worn[17] = agi(1, "INVTYPE_WEAPON", 5), agi(2, "INVTYPE_WEAPON", 4)
  eq(upgrade(agi(3, "INVTYPE_2HWEAPON", 9)), nil)
  eq(upgrade(agi(4, "INVTYPE_2HWEAPON", 10)).invSlot, 16)
end)

test("offers an item for an empty slot without a percentage", function()
  local up = upgrade(agi(1, "INVTYPE_HEAD", 3))
  eq(up.invSlot, 1)
  eq(up.percent, nil)
end)

test("never offers things that are not worn gear", function()
  eq(upgrade(agi(1, "INVTYPE_AMMO", 9)), nil)
  eq(upgrade(agi(2, "INVTYPE_BODY", 9)), nil)
  eq(upgrade(agi(3, "INVTYPE_2HWEAPON", 9, { class = 2, subclass = 20 })), nil)
  eq(upgrade(agi(4, "INVTYPE_WEAPON", 9, { class = 2, subclass = 14 })), nil)
end)

test("waits for the level", function()
  local up, why = upgrade(agi(1, "INVTYPE_HEAD", 9, { minLevel = 31 }))
  eq(up, nil)
  eq(why, "level")
end)

test("never offers what the character cannot use", function()
  Game.unusable[1] = true
  eq(upgrade(agi(1, "INVTYPE_HEAD", 9)), nil)
end)

test("waits for item details", function()
  local up, why = upgrade(agi(1, "INVTYPE_HEAD", 9, { uncached = true }))
  eq(up, nil)
  eq(why, "wait")
end)

test("waits for worn item details", function()
  Game.worn[1] = agi(1, "INVTYPE_HEAD", 1, { uncached = true })
  local up, why = upgrade(agi(2, "INVTYPE_HEAD", 9))
  eq(up, nil)
  eq(why, "wait")
end)

test("flags bind on equip until it is bound", function()
  eq(upgrade(agi(1, "INVTYPE_HEAD", 9, { bind = 2 })).boe, true)
  eq(upgrade(agi(2, "INVTYPE_HEAD", 9, { bind = 2, isBound = true })).boe, false)
end)

test("gives no percentage when a stat is unknown", function()
  Game.worn[1] = agi(1, "INVTYPE_HEAD", 1)
  local up = upgrade(gear(2, "INVTYPE_HEAD", { AGILITY = 9, HIT_RATING = 1 }))
  eq(up.percent, nil)
  eq(up.note, "Has a stat BagTriage can't score")
end)

test("notes an effect it does not score", function()
  Game.tooltips["item:1"] = "Use: Do something."
  Game.worn[1] = agi(1, "INVTYPE_HEAD", 1)
  eq(upgrade(agi(2, "INVTYPE_HEAD", 9)).note, "Has an effect that isn't scored")
end)

local function robe(id, sp) return gear(id, "INVTYPE_CHEST", { SPELL_POWER = sp }) end

test("previews another role without changing anything", function()
  Game.class = "DRUID"
  bag(0, { robe(1, 5) })
  local list = NS.Preview("balance")
  eq(#list, 1)
  eq(list[1].itemID, 1)
  eq(#NS.Preview("cat"), 0)
  eq(NS.Role(), "cat")
  eq(BagTriageCharDB, nil)
end)

test("previews only the best item for a slot", function()
  Game.class = "DRUID"
  bag(0, { robe(1, 5), robe(2, 9) })
  local list = NS.Preview("balance")
  eq(#list, 1)
  eq(list[1].itemID, 2)
end)
