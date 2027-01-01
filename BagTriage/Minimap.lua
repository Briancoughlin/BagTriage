-- The minimap button: left-click for the window, right-click to check the bags, drag to move it.
local _, NS = ...

local DEFAULT_ANGLE = 220
local button

function NS.MinimapOffset(angle, radius)
  local radians = math.rad(angle)
  return math.cos(radians) * radius, math.sin(radians) * radius
end

function NS.MinimapAngle(dx, dy)
  return math.deg(math.atan2(dy, dx)) % 360
end

local function place()
  local angle = BagTriageDB and BagTriageDB.minimapAngle or DEFAULT_ANGLE
  local x, y = NS.MinimapOffset(angle, Minimap:GetWidth() / 2 + 8)
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function follow()
  local x, y = GetCursorPosition()
  local scale = Minimap:GetEffectiveScale()
  local cx, cy = Minimap:GetCenter()
  BagTriageDB = BagTriageDB or {}
  BagTriageDB.minimapAngle = NS.MinimapAngle(x / scale - cx, y / scale - cy)
  place()
end

local function texture(layer, file, size, point)
  local t = button:CreateTexture(nil, layer)
  t:SetTexture(file)
  t:SetSize(size, size)
  t:SetPoint(point, 0, 0)
end

function NS.CreateMinimapButton()
  if button or not Minimap then return end
  button = CreateFrame("Button", "BagTriageMinimapButton", Minimap)
  button:SetSize(31, 31)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(8)
  texture("BACKGROUND", "Interface\\Minimap\\UI-Minimap-Background", 20, "CENTER")
  texture("ARTWORK", "Interface\\Icons\\INV_Misc_Bag_08", 19, "CENTER")
  texture("OVERLAY", "Interface\\Minimap\\MiniMap-TrackingBorder", 53, "TOPLEFT")
  button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
  button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  button:RegisterForDrag("LeftButton")
  button:SetScript("OnClick", function(_, mouseButton)
    if mouseButton == "RightButton" then
      NS.QueueAll()
      NS.ClearDismissal()
      NS.Refresh()
    else
      NS.ToggleWeights()
    end
  end)
  button:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", follow) end)
  button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
  button:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("BagTriage")
    GameTooltip:AddLine("Click for settings and kept items.", 1, 1, 1)
    GameTooltip:AddLine("Right-click to check your bags. Drag to move.", 1, 1, 1)
    GameTooltip:Show()
  end)
  button:SetScript("OnLeave", function() GameTooltip:Hide() end)
  place()
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", NS.CreateMinimapButton)
