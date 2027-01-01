local function head(id, agi, extra) return gear(id, "INVTYPE_HEAD", { AGILITY = agi }, extra) end

-- One item in the bag, an enchanter wearing a better head piece.
local function judge(item, worn)
  Game.enchanter = true
  Game.worn[1] = worn or head(99, 10)
  bag(0, { item })
  return NS.GetDisenchantable(0, 1)
end

test("offers a plainly worse green", function()
  local item = judge(head(1, 2))
  eq(item.itemID, 1)
  eq(item.quality, 2)
  eq(item.kind, "disenchant")
end)

test("offers nothing to a non-enchanter", function()
  judge(head(1, 2))
  Game.enchanter = false
  eq(NS.GetDisenchantable(0, 1), nil)
end)

test("offers blue and purple only when turned on", function()
  eq(judge(head(1, 2, { quality = 3 })), nil)
  BagTriageCharDB = { disenchant = { [2] = true, [3] = true, [4] = false } }
  eq(judge(head(1, 2, { quality = 3 })).quality, 3)
  eq(judge(head(1, 2, { quality = 4 })), nil)
  BagTriageCharDB.disenchant[4] = true
  eq(judge(head(1, 2, { quality = 4 })).quality, 4)
  eq(judge(head(1, 2, { quality = 5 })), nil)
end)

test("keeps set items, quest items, locked and kept items", function()
  eq(judge(head(1, 2, { inSet = true })), nil)
  eq(judge(head(1, 2, { questID = 5 })), nil)
  eq(judge(head(1, 2, { locked = true })), nil)
  NS.Keep("item:1")
  eq(judge(head(1, 2)), nil)
end)

test("keeps an item that is better for any spec", function()
  Game.class = "DRUID"
  eq(judge(gear(1, "INVTYPE_HEAD", { SPELL_POWER = 5 }), head(99, 10)), nil)
end)

test("keeps an item when the slot is empty", function()
  Game.enchanter = true
  bag(0, { head(1, 2) })
  eq(NS.GetDisenchantable(0, 1), nil)
end)

test("keeps a one-hander while a two-hander is worn", function()
  Game.enchanter = true
  Game.worn[16] = gear(99, "INVTYPE_2HWEAPON", { AGILITY = 20 })
  bag(0, { gear(1, "INVTYPE_WEAPON", { AGILITY = 1 }, { class = 2 }) })
  eq(NS.GetDisenchantable(0, 1), nil)
end)

test("keeps a weapon that hits harder even with worse stats", function()
  Game.enchanter = true
  Game.worn[16] = gear(98, "INVTYPE_2HWEAPON", { AGILITY = 20, DAMAGE_PER_SECOND = 5 })
  bag(0, { gear(1, "INVTYPE_2HWEAPON", { AGILITY = 1, DAMAGE_PER_SECOND = 9 }, { class = 2 }) })
  eq(NS.GetDisenchantable(0, 1), nil)
end)

test("offers gear the character cannot use", function()
  Game.unusable[1] = true
  Game.enchanter = true
  bag(0, { head(1, 50) })
  eq(NS.GetDisenchantable(0, 1).itemID, 1)
end)

test("never offers shirts or fishing poles", function()
  Game.unusable[1], Game.unusable[2], Game.enchanter = true, true, true
  bag(0, { gear(1, "INVTYPE_BODY", {}), gear(2, "INVTYPE_2HWEAPON", {}, { class = 2, subclass = 20 }) })
  eq(NS.GetDisenchantable(0, 1), nil)
  eq(NS.GetDisenchantable(0, 2), nil)
end)

test("keeps what it cannot judge", function()
  eq(judge(gear(1, "INVTYPE_HEAD", { HIT_RATING = 1 })), nil)
  Game.tooltips["item:2"] = "Use: Do something."
  eq(judge(head(2, 1)), nil)
  eq(judge(head(3, 1, { minLevel = 31 })), nil)
  eq(judge(head(4, 1, { uncached = true })), nil)
end)

test("flags bind on equip", function()
  eq(judge(head(1, 2, { bind = 2 })).boe, true)
end)

test("keeps an item with an Equip effect it cannot read", function()
  Game.tooltips["item:1"] = "Equip: Improves your chance to hit by 1%."
  eq(judge(head(1, 2)), nil)
end)

test("still offers items whose Equip line is a stat it reads", function()
  Game.tooltips["item:1"] = "Equip: +3 Attack Power."
  eq(judge(head(1, 2)).itemID, 1)
  Game.tooltips["item:2"] = "Equip: Increases damage and healing done by magical spells and effects by up to 5."
  eq(judge(head(2, 2)).itemID, 2)
end)
