local function press(text)
  for i = #Widgets, 1, -1 do
    local w = Widgets[i]
    if w.text == text and w.scripts.OnClick then return w.scripts.OnClick() end
  end
  error("no button " .. text)
end

local function popup()
  for i = #Widgets, 1, -1 do
    if Widgets[i].name == "BagTriageFrame" then return Widgets[i] end
  end
end

for _, tab in ipairs({ "Weights", "Kept items" }) do
  test("Keep closes the card with the window open on " .. tab, function()
    NS.ForgetSnapshot()
    Game.enchanter = true
    Game.worn[1] = gear(99, "INVTYPE_HEAD", { AGILITY = 10 })
    bag(0, { size = 8, gear(1, "INVTYPE_HEAD", { AGILITY = 2 }) })
    NS.OpenWeights()
    press(tab)
    press("Scan bags")
    eq(popup():IsShown(), true)
    press("Keep")
    eq(popup():IsShown(), false)
  end)
end
