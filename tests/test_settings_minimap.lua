local function near(got, want)
  assert(math.abs(got - want) < 0.001, "expected " .. want .. ", got " .. got)
end

local function find(name)
  for i = #Widgets, 1, -1 do
    if Widgets[i].name == name then return Widgets[i] end
  end
end

local function create()
  Minimap = { GetWidth = function() return 140 end }
  BagTriageDB = nil
  NS.CreateMinimapButton()
  return find("BagTriageMinimapButton")
end

test("places the button on the circle and works out the drag angle", function()
  local x, y = NS.MinimapOffset(90, 80)
  near(x, 0)
  near(y, 80)
  near(NS.MinimapAngle(-10, 0), 180)
end)

test("left click opens the window and closes it again", function()
  local b = create()
  b.scripts.OnClick(b, "LeftButton")
  eq(find("BagTriageWeightsFrame"):IsShown(), true)
  b.scripts.OnClick(b, "LeftButton")
  eq(find("BagTriageWeightsFrame"):IsShown(), false)
end)

test("right click looks through the bags again", function()
  local b = create()
  Game.worn[1] = gear(99, "INVTYPE_HEAD", { AGILITY = 1 })
  bag(0, { size = 8, gear(1, "INVTYPE_HEAD", { AGILITY = 9 }) })
  b.scripts.OnClick(b, "RightButton")
  eq(find("BagTriageFrame"):IsShown(), true)
end)

test("only one button is made", function()
  local b = create()
  NS.CreateMinimapButton()
  eq(find("BagTriageMinimapButton"), b)
end)

test("Scan bags in the window checks the bags again", function()
  NS.HidePopup()
  Game.worn[1] = gear(99, "INVTYPE_HEAD", { AGILITY = 1 })
  bag(0, { size = 8, gear(2, "INVTYPE_HEAD", { AGILITY = 9 }) })
  NS.OpenWeights()
  for i = #Widgets, 1, -1 do
    if Widgets[i].text == "Scan bags" and Widgets[i].scripts.OnClick then
      Widgets[i].scripts.OnClick()
      break
    end
  end
  eq(find("BagTriageFrame"):IsShown(), true)
end)
