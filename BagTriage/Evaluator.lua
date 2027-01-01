-- Reads the bags and decides which item may be offered for deletion.
local _, NS = ...

NS.LAST_BAG = 4 -- backpack (0) and the four bag slots

local HEARTHSTONE, POOR, QUEST_CLASS, BIND_ON_EQUIP, BIND_QUEST = 6948, 0, 12, 2, 4

function NS.FreeSlots()
  local total = 0
  for b = 0, NS.LAST_BAG do
    local free, family = C_Container.GetContainerNumFreeSlots(b)
    -- Quivers, soul bags and the like cannot hold ordinary loot.
    if family == 0 then total = total + free end
  end
  return total
end

-- Returns the item in this slot if version 1 may delete it, else nil.
function NS.IsDeletable(b, slot)
  local info = C_Container.GetContainerItemInfo(b, slot)
  if not info or info.isLocked or info.quality ~= POOR or info.itemID == HEARTHSTONE then return nil end
  local quest = C_Container.GetContainerItemQuestInfo(b, slot)
  -- questID without isQuestItem is an item that starts a quest.
  if quest and (quest.isQuestItem or quest.questID) then return nil end
  if C_Container.GetContainerItemEquipmentSetInfo(b, slot) then return nil end

  local name, _, _, _, _, _, _, _, _, _, price, class, _, bind = C_Item.GetItemInfo(info.hyperlink)
  -- Details not loaded yet: skip it rather than treat it as worthless.
  if not name or class == QUEST_CLASS or bind == BIND_ON_EQUIP or bind == BIND_QUEST then return nil end

  return { bag = b, slot = slot, itemID = info.itemID, link = info.hyperlink,
           count = info.stackCount, value = (price or 0) * info.stackCount }
end

function NS.GetWorstDeletableItem()
  local worst
  for b = 0, NS.LAST_BAG do
    for slot = 1, C_Container.GetContainerNumSlots(b) do
      local item = NS.IsDeletable(b, slot)
      if item and (not worst or item.value < worst.value) then worst = item end
    end
  end
  return worst
end

local RANGED = { INVTYPE_RANGED = true, INVTYPE_RANGEDRIGHT = true, INVTYPE_THROWN = true }

function NS.Role()
  local _, class = UnitClass("player")
  local allowed = NS.ROLES[class] or NS.ROLES.MAGE
  local chosen = BagTriageCharDB and BagTriageCharDB.role
  for _, role in ipairs(allowed) do
    if role == chosen then return role end
  end
  return allowed[1]
end

-- ranged: count weapon damage from ranged weapons (hunters) instead of melee ones.
function NS.Score(link, ranged, role)
  local weights = NS.Weights(role or NS.Role(), NS.Band())
  local equipLoc = select(9, C_Item.GetItemInfo(link))
  local total, unknown = 0, false
  for key, value in pairs(C_Item.GetItemStats(link) or {}) do
    if not NS.KNOWN[key] then
      unknown = true
    elseif key ~= NS.DPS_KEY or (RANGED[equipLoc] or false) == ranged then
      total = total + value * (weights[key] or 0)
    end
  end
  return total, unknown
end

local SLOTS = {
  INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 }, INVTYPE_CHEST = { 5 },
  INVTYPE_ROBE = { 5 }, INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 },
  INVTYPE_WRIST = { 9 }, INVTYPE_HAND = { 10 }, INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 },
  INVTYPE_CLOAK = { 15 }, INVTYPE_WEAPON = { 16, 17 }, INVTYPE_SHIELD = { 17 }, INVTYPE_HOLDABLE = { 17 },
  INVTYPE_WEAPONOFFHAND = { 17 }, INVTYPE_WEAPONMAINHAND = { 16 }, INVTYPE_2HWEAPON = { 16 },
  INVTYPE_RANGED = { 18 }, INVTYPE_RANGEDRIGHT = { 18 }, INVTYPE_THROWN = { 18 }, INVTYPE_RELIC = { 18 },
}
local WEAPON_CLASS, FISHING_POLE, TOOL = 2, 20, 14

local function locationOf(link)
  return (select(9, C_Item.GetItemInfo(link)))
end

local function hasUnscoredEffect(link)
  local data = C_TooltipInfo and C_TooltipInfo.GetHyperlink(link)
  for _, line in ipairs(data and data.lines or {}) do
    local text = line.leftText or ""
    if text:find("^Use:") or text:find("^Chance on hit:") then return true end
  end
  return false
end

-- Returns the upgrade this bag item would be, else nil, plus "wait" or "level" if it may be one later.
function NS.GetUpgrade(b, slot, role)
  local info = C_Container.GetContainerItemInfo(b, slot)
  if not info then return nil end
  local link = info.hyperlink
  local name, _, _, _, minLevel, _, _, _, equipLoc, _, _, class, subclass, bind = C_Item.GetItemInfo(link)
  if not name then return nil, "wait" end

  local slots = SLOTS[equipLoc]
  if not slots then return nil end
  if class == WEAPON_CLASS and (subclass == FISHING_POLE or subclass == TOOL) then return nil end
  if (minLevel or 0) > UnitLevel("player") then return nil, "level" end
  if not C_PlayerInfo.CanUseItem(info.itemID) then return nil end

  local worn = {}
  for _, invSlot in ipairs({ 16, 17, slots[1], slots[2] }) do
    local wornLink = GetInventoryItemLink("player", invSlot)
    if wornLink then
      if not C_Item.GetItemInfo(wornLink) then return nil, "wait" end
      worn[invSlot] = wornLink
    end
  end

  local twoHanded = worn[16] and locationOf(worn[16]) == "INVTYPE_2HWEAPON"
  if twoHanded and equipLoc ~= "INVTYPE_2HWEAPON" and (slots[1] == 16 or slots[1] == 17) then return nil end

  local _, playerClass = UnitClass("player")
  local ranged = playerClass == "HUNTER"
  local unknown = false
  local function scoreOf(wornLink)
    if not wornLink then return 0 end
    local score, strange = NS.Score(wornLink, ranged, role)
    unknown = unknown or strange
    return score
  end

  local invSlot, wornScore = slots[1], nil
  if equipLoc == "INVTYPE_2HWEAPON" then
    wornScore = scoreOf(worn[16]) + scoreOf(worn[17])
  else
    wornScore = scoreOf(worn[invSlot])
    local second = slots[2]
    -- A one-hander goes to the off hand only if a weapon is already there: no guess about dual wield.
    if second == 17 then
      local off = worn[17] and locationOf(worn[17])
      if off ~= "INVTYPE_WEAPON" and off ~= "INVTYPE_WEAPONOFFHAND" then second = nil end
    end
    if second then
      local other = scoreOf(worn[second])
      if other < wornScore then invSlot, wornScore = second, other end
    end
  end

  local new = scoreOf(link)
  if new <= wornScore then return nil end

  local note
  if unknown then
    note = "Has a stat BagTriage can't score"
  elseif hasUnscoredEffect(link) or (worn[invSlot] and hasUnscoredEffect(worn[invSlot])) then
    note = "Has an effect that isn't scored"
  end
  local percent
  if not unknown and wornScore > 0 then percent = (new - wornScore) / wornScore * 100 end

  return { bag = b, slot = slot, itemID = info.itemID, link = link, invSlot = invSlot, gain = new - wornScore,
           percent = percent, boe = bind == BIND_ON_EQUIP and not info.isBound, note = note }
end

-- The best item in the bags for each slot if the character played this role. Changes nothing.
function NS.Preview(role)
  local best = {}
  for b = 0, NS.LAST_BAG do
    for slot = 1, C_Container.GetContainerNumSlots(b) do
      local up = NS.GetUpgrade(b, slot, role)
      if up and (not best[up.invSlot] or up.gain > best[up.invSlot].gain) then best[up.invSlot] = up end
    end
  end
  local list = {}
  for invSlot = 1, 19 do
    list[#list + 1] = best[invSlot]
  end
  return list
end

NS.DISENCHANT_SPELL = 13262
local RARITY_DEFAULT = { [2] = true, [3] = false, [4] = false } -- green, blue, purple
local ARMOR_CLASS = 4
local DUAL_WIELD = { WARRIOR = true, ROGUE = true, HUNTER = true, SHAMAN = true }
-- Slots that can fairly be compared with each other.
local KIND = {
  INVTYPE_ROBE = "INVTYPE_CHEST", INVTYPE_RANGEDRIGHT = "INVTYPE_RANGED", INVTYPE_THROWN = "INVTYPE_RANGED",
  INVTYPE_WEAPONMAINHAND = "INVTYPE_WEAPON", INVTYPE_WEAPONOFFHAND = "INVTYPE_WEAPON",
}

function NS.IsEnchanter()
  return IsPlayerSpell(NS.DISENCHANT_SPELL) and true or false
end

function NS.Rarities()
  return BagTriageCharDB and BagTriageCharDB.disenchant or RARITY_DEFAULT
end

local function dps(link)
  return (C_Item.GetItemStats(link) or {})[NS.DPS_KEY] or 0
end

-- "Equip:" lines that GetItemStats is known to report (seen in game). Any other might be lost on us.
local READ_EFFECTS = { "^Equip: %+%d+ Attack Power%.", "^Equip: Increases damage and healing done by magical spells" }

local function hasUnreadEquipLine(link)
  local data = C_TooltipInfo and C_TooltipInfo.GetHyperlink(link)
  if not data then return true end
  for _, line in ipairs(data.lines or {}) do
    local text = line.leftText or ""
    if text:find("^Equip:") then
      local read = false
      for _, pattern in ipairs(READ_EFFECTS) do read = read or text:find(pattern) ~= nil end
      if not read then return true end
    end
  end
  return false
end

-- True only if what is worn is at least as good for every spec of the class.
local function clearlyWorse(link, equipLoc)
  local _, class = UnitClass("player")
  local kind = KIND[equipLoc] or equipLoc
  local slots = SLOTS[equipLoc]
  if kind == "INVTYPE_WEAPON" and not DUAL_WIELD[class] then slots = { 16 } end

  for _, invSlot in ipairs(slots) do
    local worn = GetInventoryItemLink("player", invSlot)
    if not worn then return false end
    local wornLoc = select(9, C_Item.GetItemInfo(worn))
    if not wornLoc or (KIND[wornLoc] or wornLoc) ~= kind then return false end
    if dps(link) > dps(worn) then return false end
    for _, role in ipairs(NS.ROLES[class] or NS.ROLES.MAGE) do
      local ranged = class == "HUNTER"
      if NS.Score(link, ranged, role) > NS.Score(worn, ranged, role) then return false end
    end
  end
  return true
end

-- Disenchanting cannot be undone, so anything doubtful is kept.
function NS.GetDisenchantable(b, slot)
  if not NS.IsEnchanter() then return nil end
  local info = C_Container.GetContainerItemInfo(b, slot)
  if not info or info.isLocked or not NS.Rarities()[info.quality] then return nil end
  local link = info.hyperlink
  if BagTriageCharDB and BagTriageCharDB.keep and BagTriageCharDB.keep[NS.Key(link)] then return nil end
  local quest = C_Container.GetContainerItemQuestInfo(b, slot)
  if quest and (quest.isQuestItem or quest.questID) then return nil end
  if C_Container.GetContainerItemEquipmentSetInfo(b, slot) then return nil end

  local name, _, _, _, minLevel, _, _, _, equipLoc, _, _, class, subclass, bind = C_Item.GetItemInfo(link)
  if not name then return nil, "wait" end
  if class ~= WEAPON_CLASS and class ~= ARMOR_CLASS then return nil end
  if not SLOTS[equipLoc] then return nil end
  if class == WEAPON_CLASS and (subclass == FISHING_POLE or subclass == TOOL) then return nil end
  if (minLevel or 0) > UnitLevel("player") then return nil, "level" end
  local _, unknown = NS.Score(link, false)
  if unknown or hasUnscoredEffect(link) or hasUnreadEquipLine(link) then return nil end
  if C_PlayerInfo.CanUseItem(info.itemID) and not clearlyWorse(link, equipLoc) then return nil end

  return { kind = "disenchant", bag = b, slot = slot, itemID = info.itemID, link = link,
           quality = info.quality, boe = bind == BIND_ON_EQUIP and not info.isBound }
end
