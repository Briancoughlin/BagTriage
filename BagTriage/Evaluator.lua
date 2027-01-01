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
function NS.Score(link, ranged)
  local weights = NS.WEIGHTS[NS.Role()]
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
