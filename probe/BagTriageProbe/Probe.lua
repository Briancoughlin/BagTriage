-- Throwaway check: records which game functions exist. Deletes, moves and uses nothing.
local FUNCTIONS = {
  "C_Container.GetContainerNumFreeSlots", "C_Container.GetContainerItemInfo",
  "C_Container.GetContainerItemQuestInfo", "C_Container.GetContainerItemEquipmentSetInfo",
  "C_Container.PickupContainerItem", "C_Container.UseContainerItem",
  "C_Item.GetItemInfo", "C_Item.GetItemStats", "C_Item.EquipItemByName",
  "DeleteCursorItem", "CursorHasItem", "GetCursorInfo", "ClearCursor",
}

local function lookup(path)
  local value = _G
  for part in path:gmatch("[^.]+") do
    if type(value) ~= "table" then return nil end
    value = value[part]
  end
  return value
end

local function keys(t)
  local names = {}
  for name in pairs(t) do names[#names + 1] = tostring(name) end
  table.sort(names)
  return table.concat(names, ",")
end

local function run()
  local result = { interface = select(4, GetBuildInfo()), functions = {} }
  local missing = {}
  for _, path in ipairs(FUNCTIONS) do
    result.functions[path] = type(lookup(path)) == "function"
    if not result.functions[path] then missing[#missing + 1] = path end
  end

  -- pcall: a function that differs from what we expect must not stop the report.
  local ok, err = pcall(function()
    for bag = 0, 4 do
      for slot = 1, C_Container.GetContainerNumSlots(bag) do
        local info = C_Container.GetContainerItemInfo(bag, slot)
        if info then
          result.containerFields = keys(info)
          result.itemInfo = { C_Item.GetItemInfo(info.itemID) }
          return
        end
      end
    end
  end)
  if not ok then result.bagError = tostring(err) end

  ok, err = pcall(function()
    for slot = 1, 18 do
      local link = GetInventoryItemLink("player", slot)
      if link then
        result.statKeys = keys(C_Item.GetItemStats(link))
        return
      end
    end
  end)
  if not ok then result.statError = tostring(err) end

  BagTriageProbeDB = result
  print("BagTriage check: interface " .. tostring(result.interface))
  print("Missing: " .. (#missing > 0 and table.concat(missing, ", ") or "none"))
  if result.bagError or result.statError then
    print("Errors: " .. tostring(result.bagError) .. " / " .. tostring(result.statError))
  end
  print("Now type /reload to save the results.")
end

SLASH_BAGTRIAGEPROBE1 = "/btprobe"
SlashCmdList.BAGTRIAGEPROBE = run
