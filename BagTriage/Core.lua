-- The only deletion in the addon. Call it straight from a click: the game requires one.
local _, NS = ...

function NS.DeleteItem(item)
  if InCombatLockdown() then return false, "combat" end
  if CursorHasItem() then return false, "cursor" end

  local current = NS.IsDeletable(item.bag, item.slot)
  if not current or current.link ~= item.link or current.count ~= item.count then
    return false, "changed"
  end

  C_Container.PickupContainerItem(item.bag, item.slot)
  local kind, id = GetCursorInfo()
  if kind ~= "item" or id ~= item.itemID then
    ClearCursor()
    return false, "pickup"
  end
  DeleteCursorItem()
  return true
end

local LOW_SPACE = 1
local dismissedAt -- free slots when the player closed the popup

function NS.Refresh()
  if InCombatLockdown() then return end
  local free = NS.FreeSlots()
  if free > LOW_SPACE then dismissedAt = nil end
  -- Making room comes first: a full bag blocks looting.
  if free <= LOW_SPACE and not (dismissedAt and free >= dismissedAt) then
    local item = NS.GetWorstDeletableItem()
    if item then
      dismissedAt = nil
      NS.ShowMakeRoom(item, free)
      return
    end
  end
  local offer = NS.NextOffer()
  if not offer then
    NS.HidePopup()
  elseif offer.kind == "disenchant" then
    NS.ShowDisenchant(offer)
  else
    NS.ShowUpgrade(offer)
  end
end

function NS.Dismiss()
  dismissedAt = NS.FreeSlots()
  NS.HidePopup()
end

function NS.ClearDismissal()
  dismissedAt = nil
end

function NS.OnEvent(event)
  if event == "PLAYER_REGEN_DISABLED" then
    NS.HidePopup()
    return
  end
  if event == "PLAYER_ENTERING_WORLD" then
    -- Only at login: what the character already owns is not "new".
    if not NS.HasSnapshot() then NS.Snapshot() end
  elseif event == "BAG_UPDATE_DELAYED" then
    NS.Scan()
  end
  NS.Refresh()
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "BAG_UPDATE_DELAYED", "LOOT_CLOSED", "PLAYER_REGEN_DISABLED",
                         "PLAYER_REGEN_ENABLED", "GET_ITEM_INFO_RECEIVED", "PLAYER_EQUIPMENT_CHANGED",
                         "PLAYER_LEVEL_UP" }) do
  events:RegisterEvent(event)
end
events:SetScript("OnEvent", function(_, event) NS.OnEvent(event) end)
