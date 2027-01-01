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
