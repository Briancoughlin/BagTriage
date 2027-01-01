-- Fakes for the game functions the addon uses. Reset() runs before every test.
Game = {}

function Reset()
  Game.bags, Game.deleted = {}, {}
  Game.combat, Game.cursor, Game.pickupGives, Game.now = false, nil, nil, Game.now and Game.now + 100 or 100
end

-- bag(0, { size = 4, grey(1), grey(2) }): listed items fill slots from 1.
function bag(index, contents)
  contents.size = contents.size or 16
  contents.family = contents.family or 0
  Game.bags[index] = contents
end

function grey(id, count, price, extra)
  local item = { id = id, count = count or 1, price = price or 1, quality = 0, class = 15, bind = 0 }
  for key, value in pairs(extra or {}) do item[key] = value end
  return item
end

function white(id)
  return grey(id, 1, 1, { quality = 1 })
end

local function at(b, slot)
  return Game.bags[b] and Game.bags[b][slot]
end

C_Container = {
  GetContainerNumSlots = function(b) return Game.bags[b] and Game.bags[b].size or 0 end,
  GetContainerNumFreeSlots = function(b)
    local contents = Game.bags[b]
    if not contents then return 0, 0 end
    local free = 0
    for slot = 1, contents.size do
      if not contents[slot] then free = free + 1 end
    end
    return free, contents.family
  end,
  GetContainerItemInfo = function(b, slot)
    local item = at(b, slot)
    if item then
      return { itemID = item.id, stackCount = item.count, quality = item.quality,
               hyperlink = "item:" .. item.id, isLocked = item.locked or false }
    end
  end,
  GetContainerItemQuestInfo = function(b, slot)
    local item = at(b, slot)
    return { isQuestItem = item and item.quest or false, questID = item and item.questID }
  end,
  GetContainerItemEquipmentSetInfo = function(b, slot)
    local item = at(b, slot)
    return item and item.inSet or false
  end,
  PickupContainerItem = function(b, slot)
    local item = at(b, slot)
    if item then Game.cursor = Game.pickupGives or item.id end
  end,
}

C_Item = {
  GetItemInfo = function(link)
    local id = tonumber(tostring(link):match("%d+"))
    for _, contents in pairs(Game.bags) do
      for slot = 1, contents.size do
        local item = contents[slot]
        if item and item.id == id then
          if item.uncached then return nil end
          return "Item " .. id, "item:" .. id, item.quality, 1, 1, "", "", 20, "", 0,
                 item.price, item.class, 0, item.bind
        end
      end
    end
  end,
}

function InCombatLockdown() return Game.combat end
function CursorHasItem() return Game.cursor ~= nil end
function GetCursorInfo()
  if Game.cursor then return "item", Game.cursor end
end
function ClearCursor() Game.cursor = nil end
function DeleteCursorItem()
  Game.deleted[#Game.deleted + 1] = Game.cursor
  Game.cursor = nil
end

-- A widget that remembers its scripts, text and visibility, and accepts any other call.
local function widget()
  local w = { scripts = {}, shown = true }
  function w:SetScript(name, fn) self.scripts[name] = fn end
  function w:SetText(text) self.text = text end
  function w:Show() self.shown = true end
  function w:Hide() self.shown = false end
  function w:IsShown() return self.shown end
  function w:CreateFontString() return widget() end
  function w:GetPoint() return "TOP", nil, "TOP", 10, -20 end
  function w:SetPoint(...) self.point = { ... } end
  return setmetatable(w, { __index = function() return function() end end })
end

Widgets = {}
function CreateFrame(kind, name)
  local w = widget()
  w.kind, w.name = kind, name
  Widgets[#Widgets + 1] = w
  return w
end
UIParent = widget()
SlashCmdList = {}
function GetTime() return Game.now end
