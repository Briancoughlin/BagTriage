-- Shows which items are kept: a lock on the bag icon and a line in the tooltip. Changes no items.
local _, NS = ...

local LOCK = "Interface\\PetBattles\\PetBattle-LockIcon"
local FRAMES = {
  "ContainerFrameCombinedBags", "ContainerFrame1", "ContainerFrame2", "ContainerFrame3", "ContainerFrame4",
  "ContainerFrame5", "ContainerFrame6",
}
local locks = {} -- by bag button; kept here so nothing is written onto the game's own frames
local hooked = {}
local tooltipHooked

local function mark(button)
  local info = C_Container.GetContainerItemInfo(button:GetBagID(), button:GetID())
  local kept = info and NS.IsKept(info.hyperlink)
  local lock = locks[button]
  if kept and not lock then
    lock = button:CreateTexture(nil, "OVERLAY")
    lock:SetTexture(LOCK)
    lock:SetSize(16, 16)
    lock:SetPoint("TOPRIGHT", 0, 0)
    locks[button] = lock
  end
  if lock then
    if kept then lock:Show() else lock:Hide() end
  end
end

function NS.MarkBags()
  for _, name in ipairs(FRAMES) do
    local frame = _G[name]
    if frame and frame.EnumerateValidItems then
      for _, button in frame:EnumerateValidItems() do
        if button and button.GetBagID then mark(button) end
      end
    end
  end
end

function NS.MarkTooltip(tooltip, data)
  local link = data and data.hyperlink
  if not link and tooltip.GetItem then link = select(2, tooltip:GetItem()) end
  if link and NS.IsKept(link) then tooltip:AddLine("BagTriage: Keep", 1, 0.82, 0) end
end

function NS.SetUpMarks()
  for _, name in ipairs(FRAMES) do
    local frame = _G[name]
    if frame and frame.UpdateItems and hooksecurefunc and not hooked[frame] then
      hooked[frame] = true
      hooksecurefunc(frame, "UpdateItems", NS.MarkBags)
    end
  end
  if not tooltipHooked and TooltipDataProcessor and Enum and Enum.TooltipDataType then
    tooltipHooked = true
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, NS.MarkTooltip)
  end
  NS.MarkBags()
end

table.insert(NS.keptListeners, NS.MarkBags)

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("BAG_UPDATE_DELAYED")
events:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_ENTERING_WORLD" then NS.SetUpMarks() else NS.MarkBags() end
end)
