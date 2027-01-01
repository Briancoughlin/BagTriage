-- Fakes for the game functions the addon uses. Reset() runs before every test.
Game = {}

function Reset()
  Game.bags, Game.deleted = {}, {}
  Game.worn, Game.level, Game.class, Game.unusable, Game.tooltips = {}, 30, "HUNTER", {}, {}
  Game.enchanter, BagTriageCharDB = false, nil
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
               hyperlink = item.link or ("item:" .. item.id), isLocked = item.locked or false,
               isBound = item.isBound or false }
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

-- A piece of gear. stats use short names: { AGILITY = 3, armor = 18 }.
function gear(id, equipLoc, stats, extra)
  local item = grey(id, 1, 1, { quality = 2, class = 4, equipLoc = equipLoc, stats = stats or {} })
  for key, value in pairs(extra or {}) do item[key] = value end
  return item
end

local function linkOf(item) return item.link or ("item:" .. item.id) end

local function find(link)
  for _, contents in pairs(Game.bags) do
    for slot = 1, contents.size do
      local item = contents[slot]
      if item and linkOf(item) == link then return item end
    end
  end
  for _, item in pairs(Game.worn) do
    if linkOf(item) == link then return item end
  end
end

C_Item = {
  GetItemInfo = function(link)
    local item = find(link)
    if not item or item.uncached then return nil end
    return "Item " .. item.id, link, item.quality, 1, item.minLevel or 0, "", "", 20, item.equipLoc or "", 0,
           item.price, item.class, item.subclass or 0, item.bind
  end,
  GetItemStats = function(link)
    local item, stats = find(link), {}
    for name, value in pairs(item and item.stats or {}) do
      local key = name == "armor" and "RESISTANCE0_NAME" or "ITEM_MOD_" .. name .. "_SHORT"
      stats[key] = value
    end
    return stats
  end,
}

function GetInventoryItemLink(_, slot) return Game.worn[slot] and linkOf(Game.worn[slot]) end
function UnitClass() return Game.class, Game.class end
function UnitLevel() return Game.level end
C_PlayerInfo = { CanUseItem = function(id) return not Game.unusable[id] end }
C_TooltipInfo = {
  GetHyperlink = function(link)
    return { lines = { { leftText = "Item" }, { leftText = Game.tooltips[link] or "" } } }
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
  local w = { scripts = {}, attributes = {}, shown = true }
  function w:SetScript(name, fn) self.scripts[name] = fn end
  function w:SetText(text) self.text = text end
  function w:GetText() return self.text or "" end
  function w:SetHeight(height) self.height = height end
  function w:LockHighlight() self.locked = true end
  function w:UnlockHighlight() self.locked = false end
  function w:Show() self.shown = true end
  function w:Hide() self.shown = false end
  function w:IsShown() return self.shown end
  function w:CreateFontString()
    local text = widget()
    text.kind = "FontString"
    Widgets[#Widgets + 1] = text
    return text
  end
  function w:CreateTexture() return widget() end
  function w:SetAttribute(name, value) self.attributes[name] = value end
  function w:GetAttribute(name) return self.attributes[name] end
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
function IsPlayerSpell(id) return id == 13262 and Game.enchanter end
C_Spell = { GetSpellName = function() return "Disenchant" end }
