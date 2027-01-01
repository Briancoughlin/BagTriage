-- A separate file: the window's role buttons are made once, for one class.
local function find(predicate)
  for i = #Widgets, 1, -1 do
    if predicate(Widgets[i]) then return Widgets[i] end
  end
end
local function button(text) return find(function(w) return w.kind == "Button" and w.text == text end) end
local function box(name) return find(function(w) return w.name == "BagTriageWeight" .. name end) end
local function pawn() return find(function(w) return w.name == "BagTriagePawnBox" end) end
local function press(text) button(text).scripts.OnClick() end
local function said(part)
  return find(function(w) return w.kind == "FontString" and w.text and w.text:find(part, 1, true) end) ~= nil
end
local function open() NS.OpenWeights() end

test("Use this role makes the shown role the character's", function()
  open()
  press("Survival")
  eq(NS.Role(), "beastmastery")
  press("Use this role")
  eq(NS.Role(), "survival")
end)

test("treats every hunter spec as ranged when importing", function()
  open()
  press("Marksmanship")
  pawn():SetText('( Pawn: v1: "x": Agility=1, Rap=0.4 )')
  press("Import")
  eq(BagTriageCharDB.weights.marksmanship.leveling.ITEM_MOD_ATTACK_POWER_SHORT, 0.4)
end)
