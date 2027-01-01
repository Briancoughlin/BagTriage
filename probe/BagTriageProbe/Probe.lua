-- Throwaway check: records how gear reports its stats. Deletes, moves and uses nothing.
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

-- Every talent node with its place in the tree and the points in it.
local function talents()
  local result = { nodes = {}, currencies = {} }
  local ok, err = pcall(function()
    local configID = C_ClassTalents.GetActiveConfigID()
    result.configID = configID
    for _, treeID in ipairs(C_Traits.GetConfigInfo(configID).treeIDs) do
      for _, currency in ipairs(C_Traits.GetTreeCurrencyInfo(configID, treeID, false) or {}) do
        result.currencies[#result.currencies + 1] = table.concat({ treeID, tostring(currency.traitCurrencyID),
          tostring(currency.spent), tostring(currency.quantity) }, "|")
      end
      for _, nodeID in ipairs(C_Traits.GetTreeNodes(treeID)) do
        local node = C_Traits.GetNodeInfo(configID, nodeID)
        local name = "?"
        local entryID = node.entryIDs and node.entryIDs[1]
        local entry = entryID and C_Traits.GetEntryInfo(configID, entryID)
        local definition = entry and entry.definitionID and C_Traits.GetDefinitionInfo(entry.definitionID)
        if definition then
          name = definition.overrideName
            or (definition.spellID and C_Spell and C_Spell.GetSpellName(definition.spellID)) or "?"
        end
        result.nodes[#result.nodes + 1] = table.concat({ treeID, nodeID, tostring(node.posX), tostring(node.posY),
          tostring(node.ranksPurchased), name }, "|")
      end
    end
  end)
  if not ok then result.error = tostring(err) end
  return result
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
  spec.talents = talents()
  result.specs[result.class] = spec

  BagTriageProbeDB = result
  print("BagTriage check: " .. #result.gear .. " pieces of gear recorded, " .. #result.errors .. " errors.")
  print("Now type /reload to save the results.")
end

SLASH_BAGTRIAGEPROBE1 = "/btprobe"
SlashCmdList.BAGTRIAGEPROBE = run
