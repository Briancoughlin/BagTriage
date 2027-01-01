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
local AGI = "ITEM_MOD_AGILITY_SHORT"
local function saved() return BagTriageCharDB.weights.beastmastery.leveling end

local function open() NS.OpenWeights() end

-- First: the window's role buttons are made once, for the character's class.
test("clicking a spec applies and highlights it", function()
  Game.class = "DRUID"
  open()
  eq(button("Cat").locked, true)
  press("Balance")
  eq(box("SP"):GetText(), "1")
  eq(NS.Role(), "balance")
  eq(button("Balance").locked, true)
  eq(button("Cat").locked, false)
end)

test("opens on the current role and band", function()
  open()
  eq(box("AGI"):GetText(), "1")
  eq(box("DPS"):GetText(), "4")
  eq(box("STR"):GetText(), "0")
end)

test("saves edited boxes, reading a comma as a decimal point", function()
  open()
  box("AGI"):SetText("0,8")
  box("STR"):SetText("")
  press("Save")
  eq(saved()[AGI], 0.8)
  eq(saved().ITEM_MOD_STRENGTH_SHORT, 0)
end)

test("refuses bad numbers", function()
  for _, bad in ipairs({ "abc", "-1" }) do
    open()
    box("AGI"):SetText(bad)
    press("Save")
    eq(BagTriageCharDB, nil)
  end
end)

test("reset shows the defaults again", function()
  open()
  box("AGI"):SetText("5")
  press("Save")
  press("Reset to default")
  eq(box("AGI"):GetText(), "1")
  eq(BagTriageCharDB.weights.beastmastery.leveling, nil)
end)

test("imports a Pawn string and names what it left out", function()
  open()
  pawn():SetText('( Pawn: v1: "x": Agility=2, HitRating=8 )')
  press("Import")
  eq(saved()[AGI], 2)
  eq(box("AGI"):GetText(), "2")
  eq(said("HitRating"), true)
end)

test("offers a newly better item after saving", function()
  bag(0, { size = 8, gear(1, "INVTYPE_CLOAK", { STRENGTH = 5 }) })
  Game.worn[15] = gear(2, "INVTYPE_CLOAK", { AGILITY = 1 })
  NS.ForgetSnapshot()
  open()
  box("STR"):SetText("3")
  press("Save")
  eq(NS.NextOffer().itemID, 1)
end)

test("opens from the slash command", function()
  local window = find(function(w) return w.name == "BagTriageWeightsFrame" end)
  window:Hide()
  SlashCmdList.BAGTRIAGE("weights")
  eq(window:IsShown(), true)
end)

test("preview lists better items and says what it cannot see", function()
  bag(0, { gear(1, "INVTYPE_CLOAK", { AGILITY = 3 }) })
  Game.worn[15] = gear(2, "INVTYPE_CLOAK", { AGILITY = 1 })
  open()
  press("Preview other specs")
  eq(said("item:1"), true)
  eq(said("As Marksmanship"), true)
  eq(said("not your bank"), true)
  eq(NS.Role(), "beastmastery")
end)

test("the window grows to hold a preview and shrinks again", function()
  local window = find(function(w) return w.name == "BagTriageWeightsFrame" end)
  open()
  press("Preview other specs")
  eq(window.height > 412, true)
  press("1-59")
  eq(window.height, 412)
end)


test("rarity buttons toggle, highlight, warn and are stored", function()
  Game.enchanter = true
  open()
  eq(button("Green").locked, true)
  eq(button("Blue").locked, false)
  press("Blue")
  eq(button("Blue").locked, true)
  eq(BagTriageCharDB.disenchant[3], true)
  eq(said("destroy rare items"), true)
  press("Purple")
  eq(said("destroy epic items"), true)
  press("Blue")
  eq(BagTriageCharDB.disenchant[3], false)
end)

test("hides the rarity row from non-enchanters", function()
  open()
  eq(button("Green"):IsShown(), false)
end)

local function page(name)
  return find(function(w) return w.name == "BagTriage" .. name .. "Page" end)
end
local function undo(i) return find(function(w) return w.name == "BagTriageKeptUndo" .. i end) end

test("the Kept items tab swaps pages and highlights itself", function()
  open()
  eq(page("Weights"):IsShown(), true)
  eq(page("Kept"):IsShown(), false)
  press("Kept items")
  eq(page("Weights"):IsShown(), false)
  eq(page("Kept"):IsShown(), true)
  eq(button("Kept items").locked, true)
  eq(said("Nothing kept yet"), true)
  press("Weights")
  eq(page("Weights"):IsShown(), true)
  eq(page("Kept"):IsShown(), false)
end)

test("each kept item has its own Undo", function()
  open()
  NS.Keep("item:1")
  NS.Keep("item:2")
  press("Kept items")
  eq(said("item:1"), true)
  eq(undo(2):IsShown(), true)
  eq(undo(3):IsShown(), false)
  undo(2).scripts.OnClick()
  eq(BagTriageCharDB.keep["item:1"], nil)
  eq(BagTriageCharDB.keep["item:2"], true)
  eq(undo(2):IsShown(), false)
end)

test("an item kept while the tab is open appears at once", function()
  open()
  press("Kept items")
  NS.Keep("item:9")
  eq(undo(1):IsShown(), true)
end)

test("a long list is split into pages", function()
  open()
  for i = 1, 12 do NS.Keep("item:" .. i) end
  press("Kept items")
  eq(undo(10):IsShown(), true)
  press("Next")
  eq(undo(2):IsShown(), true)
  eq(undo(3):IsShown(), false)
  undo(2).scripts.OnClick()
  undo(1).scripts.OnClick()
  eq(undo(10):IsShown(), true)
end)
