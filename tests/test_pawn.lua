local STR, AGI, AP, SP = "ITEM_MOD_STRENGTH_SHORT", "ITEM_MOD_AGILITY_SHORT",
  "ITEM_MOD_ATTACK_POWER_SHORT", "ITEM_MOD_SPELL_POWER_SHORT"

test("reads a Pawn string", function()
  local w = NS.ParsePawn('( Pawn: v1: "Mine": Strength=1, Agility=0.5 )', false)
  eq(w[STR], 1)
  eq(w[AGI], 0.5)
end)

test("lists the stats it cannot read and ignores labels", function()
  local w, skipped = NS.ParsePawn('( Pawn: v1: "H (x)": Class=Hunter, Agility=1, HitRating=8 )', true)
  eq(w[AGI], 1)
  eq(table.concat(skipped, ","), "HitRating")
end)

test("counts ranged attack power only for a ranged role", function()
  local text = '( Pawn: v1: "R": Agility=1, Rap=0.4 )'
  eq(NS.ParsePawn(text, true)[AP], 0.4)
  eq(NS.ParsePawn(text, false)[AP], nil)
end)

test("uses healing only without spell damage", function()
  eq(NS.ParsePawn('( Pawn: v1: "a": Healing=0.8 )', false)[SP], 0.8)
  eq(NS.ParsePawn('( Pawn: v1: "a": Healing=0.8, SpellDamage=1 )', false)[SP], 1)
end)

test("refuses text that is not a usable Pawn string", function()
  eq(NS.ParsePawn("hello", false), nil)
  eq(NS.ParsePawn("", false), nil)
  eq(NS.ParsePawn('( Pawn: v1: "a": HitRating=1 )', false), nil)
end)
