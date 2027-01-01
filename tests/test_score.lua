local function score(item, ranged)
  bag(0, { item })
  return NS.Score("item:" .. item.id, ranged)
end
local function near(got, want) eq(string.format("%.2f", got), string.format("%.2f", want)) end

test("scores the two cloaks for a hunter", function()
  near(score(gear(1, "INVTYPE_CLOAK", { STRENGTH = 2, AGILITY = 3, armor = 18 }), true), 3.18)
  near(score(gear(2, "INVTYPE_CLOAK", { STRENGTH = 4, SPIRIT = 2, armor = 19 }), true), 0.79)
end)

test("reports a stat it does not know", function()
  local _, unknown = score(gear(1, "INVTYPE_CHEST", { HIT_RATING = 5 }), true)
  eq(unknown, true)
end)

test("counts weapon damage only from the right weapon", function()
  near(score(gear(1, "INVTYPE_WEAPON", { DAMAGE_PER_SECOND = 13 }), true), 0)
  near(score(gear(2, "INVTYPE_RANGED", { DAMAGE_PER_SECOND = 9 }), true), 36)
end)

test("uses the chosen role only if the class allows it", function()
  Game.class = "DRUID"
  eq(NS.Role(), "cat")
  BagTriageCharDB = { role = "balance" }
  eq(NS.Role(), "balance")
  BagTriageCharDB = { role = "hunter" }
  eq(NS.Role(), "cat")
end)

local function cloak() return gear(1, "INVTYPE_CLOAK", { STRENGTH = 2, AGILITY = 3, armor = 18 }) end
local function stamina() return gear(2, "INVTYPE_HEAD", { STAMINA = 10 }) end

test("uses the level 60 set at 60", function()
  Game.level = 59
  near(score(stamina(), true), 6.00)
  Game.level = 60
  near(score(stamina(), true), 1.00)
  near(score(cloak(), true), 3.18)
end)

test("uses saved weights until reset", function()
  NS.SaveWeights("hunter", "leveling", { ITEM_MOD_AGILITY_SHORT = 2 })
  near(score(cloak(), true), 6.00)
  NS.ResetWeights("hunter", "leveling")
  near(score(cloak(), true), 3.18)
end)

test("keeps the two level bands apart", function()
  NS.SaveWeights("hunter", "leveling", { ITEM_MOD_AGILITY_SHORT = 2 })
  Game.level = 60
  near(score(cloak(), true), 3.18)
end)
