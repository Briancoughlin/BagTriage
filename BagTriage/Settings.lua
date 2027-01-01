-- The weights window. It holds no secure buttons, so it may be used at any time.
local _, NS = ...

local STATS = {
  { "STR", "Strength", "ITEM_MOD_STRENGTH_SHORT" }, { "AGI", "Agility", "ITEM_MOD_AGILITY_SHORT" },
  { "STA", "Stamina", "ITEM_MOD_STAMINA_SHORT" }, { "INT", "Intellect", "ITEM_MOD_INTELLECT_SHORT" },
  { "SPI", "Spirit", "ITEM_MOD_SPIRIT_SHORT" }, { "AP", "Attack power", "ITEM_MOD_ATTACK_POWER_SHORT" },
  { "SP", "Spell power", "ITEM_MOD_SPELL_POWER_SHORT" }, { "DPS", "Weapon DPS", "ITEM_MOD_DAMAGE_PER_SECOND_SHORT" },
  { "ARMOR", "Armor", "RESISTANCE0_NAME" },
}
local BANDS = { { "leveling", "1-59" }, { "max", "60" } }

local window, status, editing, pawnBox, previewText
local boxes, roleButtons, bandButtons = {}, {}, {}
local role, band
local HEIGHT = 412
local RARITIES = { { 2, "Green" }, { 3, "Blue" }, { 4, "Purple" } }
local DANGER = { [3] = "rare items", [4] = "epic items" }
local rarityButtons, rarityLabel, rarityWarning = {}, nil, nil
local PER_PAGE, TABS_HEIGHT = 10, 28
local tabButtons, keptRows = {}, {}
local weightsPage, keptPage, keptNote, keptCount, previousButton, nextButton
local tab, keptFrom = "weights", 1
local host -- the frame that new buttons, labels and boxes go on

local function say(text) status:SetText(text) end

local function highlight(buttons, picked)
  for name, b in pairs(buttons) do
    if name == picked then b:LockHighlight() else b:UnlockHighlight() end
    b:SetNormalFontObject(name == picked and "GameFontGreen" or "GameFontNormal")
  end
end

-- Fills the boxes for the role and band being edited.
local function load()
  highlight(roleButtons, role)
  highlight(bandButtons, band)
  local values = NS.Weights(role, band)
  for _, stat in ipairs(STATS) do
    boxes[stat[1]]:SetText(tostring(values[stat[3]] or 0))
  end
  previewText:SetText("")
  window:SetHeight(HEIGHT)
  editing:SetText("Editing " .. NS.LABELS[role] .. ", levels " .. (band == "max" and "60" or "1-59"))
end

local function apply(values)
  NS.SaveWeights(role, band, values)
  load()
  -- Look at the bags again so the change counts without a command.
  NS.QueueAll()
  NS.ClearDismissal()
  NS.Refresh()
end

local function save()
  local values = {}
  for _, stat in ipairs(STATS) do
    local text = boxes[stat[1]]:GetText():gsub(",", "."):match("^%s*(.-)%s*$")
    local value = text == "" and 0 or tonumber(text)
    if not value or not (value >= 0 and value < 1000000) then
      say(stat[2] .. " needs a number of 0 or more. Nothing was saved.")
      return
    end
    values[stat[3]] = value
  end
  apply(values)
  say("Saved.")
end

local function import()
  local values, skipped = NS.ParsePawn(pawnBox:GetText(), select(2, UnitClass("player")) == "HUNTER")
  if not values then
    say("That is not a Pawn string BagTriage can use.")
    return
  end
  apply(values)
  say(#skipped == 0 and "Imported." or "Imported. Left out: " .. table.concat(skipped, ", "))
end

-- Which rarities an enchanter is offered. Hidden from everyone else.
local function showRarities()
  local enchanter, on = NS.IsEnchanter(), NS.Rarities()
  local warnings = {}
  if enchanter then rarityLabel:Show() else rarityLabel:Hide() end
  for _, rarity in ipairs(RARITIES) do
    local b = rarityButtons[rarity[1]]
    if enchanter then b:Show() else b:Hide() end
    if on[rarity[1]] then b:LockHighlight() else b:UnlockHighlight() end
    b:SetNormalFontObject(on[rarity[1]] and "GameFontGreen" or "GameFontNormal")
    if enchanter and on[rarity[1]] and DANGER[rarity[1]] then warnings[#warnings + 1] = DANGER[rarity[1]] end
  end
  rarityWarning:SetText(#warnings == 0 and "" or
    "|cffff4040Warning: one click can now destroy " .. table.concat(warnings, " and destroy ") .. ".|r")
end

local function toggleRarity(quality)
  local on = {}
  for _, rarity in ipairs(RARITIES) do on[rarity[1]] = NS.Rarities()[rarity[1]] and true or false end
  on[quality] = not on[quality]
  BagTriageCharDB = BagTriageCharDB or {}
  BagTriageCharDB.disenchant = on
  showRarities()
  NS.QueueAll()
  NS.ClearDismissal()
  NS.Refresh()
end

-- What would be worth wearing after a respec, without switching.
local function preview()
  local _, class = UnitClass("player")
  local lines = {}
  for _, other in ipairs(NS.ROLES[class] or NS.ROLES.MAGE) do
    if other ~= role then
      local list = NS.Preview(other)
      lines[#lines + 1] = "As " .. NS.LABELS[other] .. ":" .. (#list == 0 and " nothing better in your bags" or "")
      for _, up in ipairs(list) do
        local percent = up.percent and string.format("+%.1f%%", up.percent) or "better"
        lines[#lines + 1] = "   " .. up.link .. "  " .. percent
      end
    end
  end
  lines[#lines + 1] = "At your level. Looks at your bags, not your bank. Compares stats, not talents."
  previewText:SetText(table.concat(lines, "\n"))
  window:SetHeight(HEIGHT + 16 * (#lines + 1))
end

local function button(text, width, x, y, onClick, name)
  local b = CreateFrame("Button", name, host, "UIPanelButtonTemplate")
  b:SetSize(width, 22)
  b:SetPoint("TOPLEFT", x, y)
  b:SetText(text)
  b:SetScript("OnClick", onClick)
  return b
end

local function label(text, x, y)
  local l = host:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  l:SetPoint("TOPLEFT", x, y)
  l:SetText(text)
  return l
end

local function edit(name, width, x, y)
  local box = CreateFrame("EditBox", name, host, "InputBoxTemplate")
  box:SetSize(width, 20)
  box:SetPoint("TOPLEFT", x, y)
  box:SetAutoFocus(false)
  return box
end

-- The Kept items tab: one row per item, newest first.
local function showKept()
  local items = NS.KeptItems()
  while keptFrom > 1 and keptFrom > #items do keptFrom = keptFrom - PER_PAGE end
  for i, row in ipairs(keptRows) do
    local link = items[keptFrom + i - 1]
    row.link = link
    if link then
      local _, shown = C_Item.GetItemInfo(link)
      row.text:SetText(shown or link)
      row.text:Show()
      row.undo:Show()
    else
      row.text:SetText("")
      row.text:Hide()
      row.undo:Hide()
    end
  end
  keptNote:SetText(#items == 0 and "Nothing kept yet. Items you press Keep on are listed here."
    or "These are never offered for disenchanting. Undo to be offered one again.")
  local paged = #items > PER_PAGE
  keptCount:SetText(paged and (keptFrom .. "-" .. math.min(keptFrom + PER_PAGE - 1, #items) .. " of " .. #items) or "")
  if keptFrom > 1 then previousButton:Show() else previousButton:Hide() end
  if keptFrom + PER_PAGE <= #items then nextButton:Show() else nextButton:Hide() end
end

local function showTab(name)
  tab = name
  highlight(tabButtons, tab)
  if tab == "weights" then
    keptPage:Hide()
    weightsPage:Show()
    load()
    showRarities()
  else
    weightsPage:Hide()
    window:SetHeight(HEIGHT)
    keptFrom = 1
    keptPage:Show()
    showKept()
  end
end

table.insert(NS.keptListeners, function()
  if window and window:IsShown() and tab == "kept" then showKept() end
end)

local function undoKept(row)
  if not row.link then return end
  NS.Unkeep(row.link)
  showKept()
  NS.QueueAll()
  NS.ClearDismissal()
  NS.Refresh()
end

local function page(name)
  local f = CreateFrame("Frame", name, window)
  f:SetPoint("TOPLEFT", 0, -TABS_HEIGHT)
  f:SetSize(460, HEIGHT - TABS_HEIGHT)
  return f
end

local function buildKept()
  host = keptPage
  keptNote = label("", 12, -34)
  for i = 1, PER_PAGE do
    local y = -34 - i * 26
    local row = { text = label("", 16, y - 5) }
    row.undo = button("Undo", 70, 376, y, function() undoKept(row) end, "BagTriageKeptUndo" .. i)
    keptRows[i] = row
  end
  previousButton = button("Previous", 90, 12, -326, function()
    keptFrom = keptFrom - PER_PAGE
    showKept()
  end)
  nextButton = button("Next", 90, 108, -326, function()
    keptFrom = keptFrom + PER_PAGE
    showKept()
  end)
  keptCount = label("", 210, -330)
end

local function build()
  window = CreateFrame("Frame", "BagTriageWeightsFrame", UIParent, "BasicFrameTemplateWithInset")
  window:SetSize(460, HEIGHT)
  window:SetPoint("CENTER")
  window:SetFrameStrata("DIALOG")
  window:SetMovable(true)
  window:EnableMouse(true)
  window:RegisterForDrag("LeftButton")
  window:SetScript("OnDragStart", window.StartMoving)
  window:SetScript("OnDragStop", window.StopMovingOrSizing)

  host = window
  label("BagTriage", 12, -6)
  tabButtons.weights = button("Weights", 100, 12, -30, function() showTab("weights") end)
  tabButtons.kept = button("Kept items", 100, 118, -30, function() showTab("kept") end)
  button("Scan bags", 100, 348, -30, function()
    NS.QueueAll()
    NS.ClearDismissal()
    NS.Refresh()
  end)
  weightsPage, keptPage = page("BagTriageWeightsPage"), page("BagTriageKeptPage")
  host = weightsPage
  local _, class = UnitClass("player")
  for i, name in ipairs(NS.ROLES[class] or NS.ROLES.MAGE) do
    roleButtons[name] = button(NS.LABELS[name], 100, 12 + (i - 1) * 106, -32, function()
      role = name
      BagTriageCharDB = BagTriageCharDB or {}
      BagTriageCharDB.role = name
      load()
      NS.QueueAll()
      NS.ClearDismissal()
      NS.Refresh()
      say("Your gear is now judged as " .. NS.LABELS[name] .. ".")
    end)
  end
  for i, choice in ipairs(BANDS) do
    bandButtons[choice[1]] = button(choice[2], 60, 12 + (i - 1) * 66, -60, function()
      band = choice[1]
      load()
      say("")
    end)
  end
  editing = label("", 160, -64)

  for i, stat in ipairs(STATS) do
    local x, y = 12 + ((i - 1) % 3) * 148, -94 - math.floor((i - 1) / 3) * 26
    label(stat[2], x, y - 4)
    boxes[stat[1]] = edit("BagTriageWeight" .. stat[1], 40, x + 98, y)
  end

  button("Save", 100, 12, -178, save)
  button("Reset to default", 130, 118, -178, function()
    NS.ResetWeights(role, band)
    apply(nil)
    say("Back to the defaults.")
  end)

  button("Preview other specs", 150, 254, -178, preview)

  label("Pawn string:", 12, -214)
  pawnBox = edit("BagTriagePawnBox", 320, 16, -232)
  button("Import", 90, 350, -231, import)

  status = label("", 12, -264)
  previewText = label("", 12, -366)
  rarityLabel = label("Offer to disenchant:", 12, -292)
  for i, rarity in ipairs(RARITIES) do
    rarityButtons[rarity[1]] = button(rarity[2], 70, 160 + (i - 1) * 76, -287, function()
      toggleRarity(rarity[1])
    end)
  end
  rarityWarning = label("", 12, -316)

  label("Healer weights: SixtySim (sixtysim.com)", 12, -344)
  buildKept()
end

function NS.OpenWeights()
  if not window then build() end
  role, band = NS.Role(), NS.Band()
  showTab("weights")
  say("")
  window:Show()
end

function NS.ToggleWeights()
  if window and window:IsShown() then window:Hide() else NS.OpenWeights() end
end

-- A page under Options > AddOns, where the game supports it.
if Settings and Settings.RegisterCanvasLayoutCategory then
  local optionsPage = CreateFrame("Frame")
  local open = CreateFrame("Button", nil, optionsPage, "UIPanelButtonTemplate")
  open:SetSize(160, 24)
  open:SetPoint("TOPLEFT", 16, -16)
  open:SetText("Open weights")
  open:SetScript("OnClick", NS.OpenWeights)
  Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(optionsPage, "BagTriage"))
end
