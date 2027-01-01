-- The popup: "Make room", "Upgrade" or "Disenchant".
local _, NS = ...

local CLICK_PAUSE = 0.5 -- seconds, so a double click cannot delete an item the player has not seen
local frame, titleText, itemText, valueText, noteText, deleteButton, equipButton
local disenchantButton, closeButton, keepButton
local border = {}
local mode, current, shownKey, readyAt

local YELLOW = { 1, 0.82, 0 }
local RARITY = { [3] = { 0, 0.44, 0.87, name = "Rare" }, [4] = { 0.64, 0.21, 0.93, name = "Epic" } }

function NS.FormatMoney(copper)
  local parts = {}
  local gold, silver = math.floor(copper / 10000), math.floor(copper / 100) % 100
  if gold > 0 then parts[#parts + 1] = gold .. "g" end
  if silver > 0 then parts[#parts + 1] = silver .. "s" end
  if copper % 100 > 0 or #parts == 0 then parts[#parts + 1] = (copper % 100) .. "c" end
  return table.concat(parts, " ")
end

local function button(text, x, onClick, name, template)
  local b = CreateFrame("Button", name, frame, template or "UIPanelButtonTemplate")
  b:SetSize(100, 22)
  b:SetPoint("BOTTOM", x, 12)
  b:SetText(text)
  if onClick then b:SetScript("OnClick", onClick) end
  return b
end

local function line(y)
  local text = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  text:SetPoint("TOP", 0, y)
  return text
end

local function build()
  frame = CreateFrame("Frame", "BagTriageFrame", UIParent, "InsetFrameTemplate")
  frame:SetSize(260, 130)
  frame:SetFrameStrata("DIALOG")
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, _, x, y = self:GetPoint()
    BagTriageDB = BagTriageDB or {}
    BagTriageDB.point = { point, x, y }
  end)

  local saved = BagTriageDB and BagTriageDB.point
  if saved then
    frame:SetPoint(saved[1], UIParent, saved[1], saved[2], saved[3])
  else
    frame:SetPoint("TOP", UIParent, "TOP", 0, -140)
  end

  titleText = line(-12)
  itemText = line(-36)
  valueText = line(-56)
  noteText = line(-76)

  deleteButton = button("Delete", -55, function()
    if mode ~= "room" or not current or GetTime() < readyAt then return end
    if not NS.DeleteItem(current) then NS.Refresh() end
  end)

  -- Equipping needs a secure button; the macro is filled in only at the moment of the click.
  equipButton = button("Equip", -55, nil, "BagTriageEquip", "SecureActionButtonTemplate, UIPanelButtonTemplate")
  equipButton:RegisterForClicks("AnyUp")
  equipButton:SetAttribute("useOnKeyDown", false)
  equipButton:SetAttribute("type", "macro")
  equipButton:SetScript("PreClick", function(self)
    if InCombatLockdown() then return end
    local text = ""
    if mode == "upgrade" and current and GetTime() >= readyAt then
      local info = C_Container.GetContainerItemInfo(current.bag, current.slot)
      if info and info.hyperlink == current.link then
        text = "/equipslot " .. current.invSlot .. " " .. current.bag .. " " .. current.slot
      end
    end
    self:SetAttribute("macrotext", text)
  end)
  -- What comes off is queued, so an enchanter can deal with it next.
  equipButton:SetScript("PostClick", function(self)
    if not self:GetAttribute("macrotext") or self:GetAttribute("macrotext") == "" then return end
    local slots = { current.invSlot }
    if select(9, C_Item.GetItemInfo(current.link)) == "INVTYPE_2HWEAPON" then slots = { 16, 17 } end
    for _, invSlot in ipairs(slots) do
      local worn = GetInventoryItemLink("player", invSlot)
      if worn then NS.Replaced(worn) end
    end
  end)

  -- Cast by name, then let the game target the bag slot. Unlike "/use", a failed cast cannot equip the item.
  disenchantButton = button("Disenchant", -55, nil, "BagTriageDisenchant",
                            "SecureActionButtonTemplate, UIPanelButtonTemplate")
  disenchantButton:RegisterForClicks("AnyUp")
  disenchantButton:SetAttribute("useOnKeyDown", false)
  disenchantButton:SetAttribute("type", "spell")
  disenchantButton:SetScript("PreClick", function(self)
    if InCombatLockdown() then return end
    local spell, bagID, slotID
    if mode == "disenchant" and current and GetTime() >= readyAt then
      local info = C_Container.GetContainerItemInfo(current.bag, current.slot)
      if info and info.hyperlink == current.link then
        spell, bagID, slotID = C_Spell.GetSpellName(NS.DISENCHANT_SPELL), current.bag, current.slot
      end
    end
    self:SetAttribute("spell", spell)
    self:SetAttribute("target-bag", bagID)
    self:SetAttribute("target-slot", slotID)
  end)

  keepButton = button("Keep", 55, function()
    NS.Keep(current.link)
    NS.Refresh()
  end)

  closeButton = button("Close", 55, function()
    if mode == "upgrade" then
      NS.Drop(current.link)
      NS.Refresh()
    else
      NS.Dismiss()
    end
  end)

  -- A coloured edge draws the eye to a warning.
  for i, edge in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" },
                          { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
    local texture = frame:CreateTexture(nil, "OVERLAY")
    texture:SetPoint(edge[1])
    texture:SetPoint(edge[2])
    if i <= 2 then texture:SetHeight(2) else texture:SetWidth(2) end
    border[i] = texture
  end
end

local function show(newMode, title, item, value, note, colour)
  if not frame then build() end
  -- A new item must be on screen for a moment before a click counts.
  local key = newMode .. item.bag .. ":" .. item.slot .. ":" .. item.link
  if key ~= shownKey then
    shownKey, readyAt = key, GetTime() + CLICK_PAUSE
  end
  mode, current = newMode, item
  titleText:SetText(title)
  itemText:SetText(item.link .. (item.count and " x" .. item.count or ""))
  valueText:SetText(value)
  noteText:SetText(note)
  if mode == "room" then deleteButton:Show() else deleteButton:Hide() end
  if mode == "upgrade" then equipButton:Show() else equipButton:Hide() end
  if mode == "disenchant" then
    disenchantButton:Show()
    keepButton:Show()
    closeButton:Hide()
  else
    disenchantButton:Hide()
    keepButton:Hide()
    closeButton:Show()
  end
  for _, edge in ipairs(border) do
    if colour then
      edge:SetColorTexture(colour[1], colour[2], colour[3], 1)
      edge:Show()
    else
      edge:Hide()
    end
  end
  frame:Show()
end

function NS.ShowMakeRoom(item)
  show("room", "Make room", item, "Vendor value: " .. NS.FormatMoney(item.value), "")
end

function NS.ShowUpgrade(upgrade)
  local value = upgrade.percent and string.format("+%.1f%%", upgrade.percent) or "Better"
  local notes = {}
  if upgrade.boe then notes[#notes + 1] = "|cffffd100Binds when you equip it|r" end
  notes[#notes + 1] = upgrade.note
  show("upgrade", "Upgrade", upgrade, value, table.concat(notes, "\n"), upgrade.boe and YELLOW or nil)
end

function NS.ShowDisenchant(item)
  local rarity, notes = RARITY[item.quality], {}
  if rarity then notes[#notes + 1] = "|cffff4040" .. rarity.name .. " item: disenchanting destroys it|r" end
  if item.boe then notes[#notes + 1] = "|cffffd100Binds when equipped. Could be sold instead|r" end
  show("disenchant", "Disenchant", item, "", table.concat(notes, "\n"), rarity or (item.boe and YELLOW) or nil)
end

function NS.HidePopup()
  shownKey = nil -- reappearing starts the click pause again
  if frame then frame:Hide() end
end

SLASH_BAGTRIAGE1 = "/bagtriage"
SlashCmdList.BAGTRIAGE = function(message)
  local command, argument = (message or ""):lower():match("^%s*(%S*)%s*(%S*)")
  if command == "role" then
    local _, class = UnitClass("player")
    for _, role in ipairs(NS.ROLES[class] or {}) do
      if role == argument then
        BagTriageCharDB = BagTriageCharDB or {}
        BagTriageCharDB.role = role
        print("BagTriage: judging gear as " .. role .. ".")
        NS.QueueAll()
        NS.ClearDismissal()
        NS.Refresh()
        return
      end
    end
    print("BagTriage: choose /bagtriage role " .. table.concat(NS.ROLES[class] or {}, " or ") ..
          ". Now: " .. NS.Role() .. ".")
    return
  end
  if command == "weights" then
    NS.OpenWeights()
    return
  end
  if command == "scan" then NS.QueueAll() end
  -- Closing only lasts until the player asks for the popup again.
  NS.ClearDismissal()
  NS.Refresh()
end
