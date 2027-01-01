local shown, hidden, upgrades
NS.ShowMakeRoom = function() shown = shown + 1 end
NS.HidePopup = function() hidden = hidden + 1 end
NS.ShowUpgrade = function() upgrades = upgrades + 1 end

-- Fills the backpack with grey items, leaving n slots free.
local function full(n)
  local contents = { size = 4 }
  for slot = 1, 4 - n do contents[slot] = grey(100 + slot) end
  bag(0, contents)
end

local function case(name, fn)
  test(name, function()
    shown, hidden, upgrades = 0, 0, 0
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

local function loot(free)
  NS.ClearDismissal()
  full(free + 1)
  NS.OnEvent("PLAYER_ENTERING_WORLD")
  NS.ForgetSnapshot()
  NS.OnEvent("PLAYER_ENTERING_WORLD")
  for slot = 1, 4 do
    if not Game.bags[0][slot] then
      Game.bags[0][slot] = gear(900, "INVTYPE_HEAD", { AGILITY = 9 })
      break
    end
  end
end

case("offers looted gear after combat", function()
  loot(2); Game.combat = true; NS.OnEvent("BAG_UPDATE_DELAYED"); eq(upgrades, 0)
  Game.combat = false; NS.OnEvent("PLAYER_REGEN_ENABLED"); eq(upgrades, 1)
end)

case("makes room before offering gear", function()
  loot(1); NS.OnEvent("BAG_UPDATE_DELAYED"); eq(shown, 1); eq(upgrades, 0)
  NS.Dismiss(); NS.OnEvent("BAG_UPDATE_DELAYED"); eq(upgrades, 1)
end)
