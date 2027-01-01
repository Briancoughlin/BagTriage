-- Throwaway check: records how gear, bags and tooltips are reported. Deletes, moves and uses nothing.
local FUNCTIONS = {
  "C_Item.GetItemStats", "C_Item.GetItemInfo", "C_Item.EquipItemByName", "C_TooltipInfo.GetHyperlink",
  "GetInventoryItemLink", "UnitClass", "UnitLevel", "GetNumTalentTabs", "GetTalentTabInfo",
  "GetSpecialization", "C_SpecializationInfo.GetSpecialization", "IsPlayerSpell", "C_PlayerInfo.CanUseItem",
}

local function lookup(path)
  local value = _G
  for part in path:gmatch("[^.]+") do
    if type(value) ~= "table" then return nil end
    value = value[part]
  end
  return value
end

local function record(link, result)
  -- pcall: a function that differs from what we expect must not stop the report.
  local ok, err = pcall(function()
    local name, _, quality, itemLevel, minLevel, _, _, _, equipLoc, _, _, class, subclass, bind =
      C_Item.GetItemInfo(link)
    if not equipLoc or equipLoc == "" or equipLoc == "INVTYPE_NON_EQUIP_IGNORE" or equipLoc == "INVTYPE_BAG" then
      return
    end
    local item = { name = name, link = link, quality = quality, itemLevel = itemLevel, minLevel = minLevel,
                   equipLoc = equipLoc, class = class, subclass = subclass, bind = bind, tooltip = {} }
    local id = tonumber(link:match("item:(%d+)"))
    if id and C_PlayerInfo and C_PlayerInfo.CanUseItem then item.usable = C_PlayerInfo.CanUseItem(id) end
    item.stats = C_Item.GetItemStats(link)
    local data = C_TooltipInfo and C_TooltipInfo.GetHyperlink(link)
    for _, line in ipairs(data and data.lines or {}) do
      item.tooltip[#item.tooltip + 1] = line.leftText
    end
    result.gear[#result.gear + 1] = item
  end)
  if not ok then result.errors[#result.errors + 1] = tostring(err) end
end

-- What a "Keep" mark would have to hook into. Open the bags before running, so their buttons exist.
local BAG_PARTS = {
  "ContainerFrame_Update", "ContainerFrameMixin.UpdateItems", "ContainerFrameCombinedBagsMixin.UpdateItems",
  "ContainerFrameUtil_EnumerateContainerFrames", "TooltipDataProcessor.AddTooltipPostCall",
  "GameTooltip.SetBagItem", "hooksecurefunc",
  -- Selling a kept item: what could be watched, blocked or bought back.
  "C_Container.UseContainerItem", "C_Container.PickupContainerItem", "ContainerFrameItemButton_OnClick",
  "ContainerFrameItemButtonMixin.OnClick", "StaticPopup_Show", "BuybackItem", "GetNumBuybackItems",
  "C_MerchantFrame.GetBuybackItemID",
}
local BAG_FRAMES = {
  "ContainerFrameCombinedBags", "ContainerFrame1", "ContainerFrame2", "ContainerFrame3", "ContainerFrame4",
  "ContainerFrame5", "ContainerFrame6",
}

local function describe(frame)
  if not (frame.IsShown and frame:IsShown()) then return "hidden" end
  if not frame.EnumerateValidItems then return "shown, no EnumerateValidItems" end
  local count, first = 0, ""
  for _, itemButton in frame:EnumerateValidItems() do
    count = count + 1
    if count == 1 then
      first = tostring(itemButton.GetBagID and itemButton:GetBagID()) .. ":" .. tostring(itemButton:GetID())
    end
  end
  return count .. " buttons, first " .. first
end

local function bags()
  local found = { has = {}, frames = {}, addons = {} }
  for _, path in ipairs(BAG_PARTS) do found.has[path] = type(lookup(path)) == "function" end
  for _, name in ipairs(BAG_FRAMES) do
    local frame = _G[name]
    if frame then
      local ok, text = pcall(describe, frame)
      found.frames[name] = tostring(text)
    end
  end
  -- Another bag addon would draw its own buttons.
  pcall(function()
    for i = 1, C_AddOns.GetNumAddOns() do
      if C_AddOns.IsAddOnLoaded(i) then found.addons[#found.addons + 1] = (C_AddOns.GetAddOnInfo(i)) end
    end
  end)
  return found
end

local function run()
  local result = { interface = select(4, GetBuildInfo()), functions = {}, gear = {}, errors = {} }
  for _, path in ipairs(FUNCTIONS) do
    result.functions[path] = type(lookup(path)) == "function"
  end

  result.class = select(2, UnitClass("player"))
  result.level = UnitLevel("player")
  local ok, err = pcall(function()
    if not GetNumTalentTabs then return end
    result.talentTabs = {}
    for i = 1, GetNumTalentTabs() do
      local parts = {}
      for _, value in ipairs({ GetTalentTabInfo(i) }) do parts[#parts + 1] = tostring(value) end
      result.talentTabs[i] = table.concat(parts, "|")
    end
  end)
  if not ok then result.errors[#result.errors + 1] = tostring(err) end

  for slot = 1, 18 do
    local link = GetInventoryItemLink("player", slot)
    if link then record(link, result) end
  end
  for bag = 0, 4 do
    for slot = 1, C_Container.GetContainerNumSlots(bag) do
      local info = C_Container.GetContainerItemInfo(bag, slot)
      if info then record(info.hyperlink, result) end
    end
  end

  -- One entry per class, kept across characters so both can be checked in one go.
  result.specs = (BagTriageProbeDB and BagTriageProbeDB.specs) or {}
  local spec = { level = result.level }
  local specOk, specError = pcall(function()
    local api = C_SpecializationInfo
    if not (api and api.GetSpecialization) then return end
    spec.index = api.GetSpecialization()
    if spec.index and api.GetSpecializationInfo then
      local parts = {}
      for _, value in ipairs({ api.GetSpecializationInfo(spec.index) }) do parts[#parts + 1] = tostring(value) end
      spec.info = table.concat(parts, "|")
    end
  end)
  if not specOk then spec.error = tostring(specError) end
  result.specs[result.class] = spec

  pcall(function()
    result.enchant = {
      known = IsPlayerSpell(13262), name = C_Spell and C_Spell.GetSpellName(13262),
      canTargetItem = type(SpellCanTargetItem) == "function",
    }
  end)

  result.bags = bags()

  BagTriageProbeDB = result
  print("BagTriage check: " .. #result.gear .. " pieces of gear recorded, " .. #result.errors .. " errors.")
  print("Now type /reload to save the results.")
end

SLASH_BAGTRIAGEPROBE1 = "/btprobe"
SlashCmdList.BAGTRIAGEPROBE = run
