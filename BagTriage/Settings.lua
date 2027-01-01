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
local HEIGHT = 384
local RARITIES = { { 2, "Green" }, { 3, "Blue" }, { 4, "Purple" } }
local DANGER = { [3] = "rare items", [4] = "epic items" }
local rarityButtons, rarityLabel, rarityWarning = {}, nil, nil
local undoKeepButton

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

local function showUndoKeep()
  if NS.HasKept() then undoKeepButton:Show() else undoKeepButton:Hide() end
end

local function undoKeep()
  local link = NS.Unkeep()
  if not link then return end
  showUndoKeep()
  NS.QueueAll()
  NS.ClearDismissal()
  NS.Refresh()
  local _, shown = C_Item.GetItemInfo(link)
  say((shown or "That item") .. " can be offered again.")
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

local function button(text, width, x, y, onClick)
  local b = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
  b:SetSize(width, 22)
  b:SetPoint("TOPLEFT", x, y)
  b:SetText(text)
  b:SetScript("OnClick", onClick)
  return b
end

local function label(text, x, y)
  local l = window:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  l:SetPoint("TOPLEFT", x, y)
  l:SetText(text)
  return l
end

local function edit(name, width, x, y)
  local box = CreateFrame("EditBox", name, window, "InputBoxTemplate")
  box:SetSize(width, 20)
  box:SetPoint("TOPLEFT", x, y)
  box:SetAutoFocus(false)
  return box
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

  label("BagTriage weights", 12, -6)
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
  undoKeepButton = button("Undo last Keep", 130, 318, -339, undoKeep)
end

function NS.OpenWeights()
  if not window then build() end
  role, band = NS.Role(), NS.Band()
  load()
  showRarities()
  showUndoKeep()
  say("")
  window:Show()
end

-- A page under Options > AddOns, where the game supports it.
if Settings and Settings.RegisterCanvasLayoutCategory then
  local page = CreateFrame("Frame")
  local open = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
  open:SetSize(160, 24)
  open:SetPoint("TOPLEFT", 16, -16)
  open:SetText("Open weights")
  open:SetScript("OnClick", NS.OpenWeights)
  Settings.RegisterAddOnCategory(Settings.RegisterCanvasLayoutCategory(page, "BagTriage"))
end
