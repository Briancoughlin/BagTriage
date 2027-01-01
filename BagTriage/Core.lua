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
  if free > LOW_SPACE then
    dismissedAt = nil
    NS.HidePopup()
    return
  end
  if dismissedAt and free >= dismissedAt then return end
  local item = NS.GetWorstDeletableItem()
  if not item then
    NS.HidePopup()
    return
  end
  dismissedAt = nil
  NS.ShowMakeRoom(item, free)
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
  else
    NS.Refresh()
  end
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "BAG_UPDATE_DELAYED", "LOOT_CLOSED", "PLAYER_REGEN_DISABLED",
                         "PLAYER_REGEN_ENABLED", "GET_ITEM_INFO_RECEIVED" }) do
  events:RegisterEvent(event)
end
events:SetScript("OnEvent", function(_, event) NS.OnEvent(event) end)
