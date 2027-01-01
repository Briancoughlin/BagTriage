-- The "Make room" popup.
local _, NS = ...

local CLICK_PAUSE = 0.5 -- seconds, so a double click cannot delete an item the player has not seen
local frame, itemText, valueText, current, readyAt

function NS.FormatMoney(copper)
  local parts = {}
  local gold, silver = math.floor(copper / 10000), math.floor(copper / 100) % 100
  if gold > 0 then parts[#parts + 1] = gold .. "g" end
  if silver > 0 then parts[#parts + 1] = silver .. "s" end
  if copper % 100 > 0 or #parts == 0 then parts[#parts + 1] = (copper % 100) .. "c" end
  return table.concat(parts, " ")
end

local function button(text, x, onClick)
  local b = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
  b:SetSize(100, 22)
  b:SetPoint("BOTTOM", x, 12)
  b:SetText(text)
  b:SetScript("OnClick", onClick)
end

local function line(y)
  local text = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  text:SetPoint("TOP", 0, y)
  return text
end

local function build()
  frame = CreateFrame("Frame", "BagTriageFrame", UIParent, "InsetFrameTemplate")
  frame:SetSize(260, 110)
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

  line(-12):SetText("Make room")
  itemText = line(-36)
  valueText = line(-56)
  button("Delete", -55, function()
    if not current or GetTime() < readyAt then return end
    if not NS.DeleteItem(current) then NS.Refresh() end
  end)
  button("Close", 55, function() NS.Dismiss() end)
end

function NS.ShowMakeRoom(item)
  if not frame then build() end
  if not current or current.bag ~= item.bag or current.slot ~= item.slot or current.link ~= item.link then
    readyAt = GetTime() + CLICK_PAUSE
  end
  current = item
  itemText:SetText(item.link .. " x" .. item.count)
  valueText:SetText("Vendor value: " .. NS.FormatMoney(item.value))
  frame:Show()
end

function NS.HidePopup()
  if frame then frame:Hide() end
end

SLASH_BAGTRIAGE1 = "/bagtriage"
SlashCmdList.BAGTRIAGE = function()
  -- Closing only lasts until the player asks for the popup again.
  NS.ClearDismissal()
  NS.Refresh()
end
