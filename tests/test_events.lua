local shown, hidden
NS.ShowMakeRoom = function() shown = shown + 1 end
NS.HidePopup = function() hidden = hidden + 1 end

-- Fills the backpack with grey items, leaving n slots free.
local function full(n)
  local contents = { size = 4 }
  for slot = 1, 4 - n do contents[slot] = grey(100 + slot) end
  bag(0, contents)
end

local function case(name, fn)
  test(name, function()
    shown, hidden = 0, 0
    fn()
  end)
end

case("offers at one free slot, not at two", function()
  full(2); NS.OnEvent("BAG_UPDATE_DELAYED"); eq(shown, 0)
  full(1); NS.OnEvent("BAG_UPDATE_DELAYED"); eq(shown, 1)
end)

case("waits for combat to end", function()
  full(0); Game.combat = true; NS.OnEvent("BAG_UPDATE_DELAYED"); eq(shown, 0)
  Game.combat = false; NS.OnEvent("PLAYER_REGEN_ENABLED"); eq(shown, 1)
end)

case("hides as combat starts", function()
  full(0); NS.Refresh()
  NS.OnEvent("PLAYER_REGEN_DISABLED"); eq(hidden, 1)
end)

case("stays closed until space drops further", function()
  full(1); NS.Refresh(); NS.Dismiss(); NS.Refresh(); eq(shown, 1)
  full(0); NS.Refresh(); eq(shown, 2)
end)
