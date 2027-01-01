-- Warns when a kept item has been sold. An addon cannot stop the sale, but the vendor can sell it back.
local _, NS = ...

local frame, itemText
local before            -- kept items already on the buyback page, or nil when no vendor is open
local pending = {}      -- keys of kept items sold on this visit, oldest first

local function keyFor(i)
  local link = GetBuybackItemLink and GetBuybackItemLink(i)
  if link then
    if NS.IsKept(link) then return NS.Key(link), link end
    return
  end
  local id = C_MerchantFrame and C_MerchantFrame.GetBuybackItemID(i)
  for key in pairs(id and BagTriageCharDB and BagTriageCharDB.keep or {}) do
    if key == "item:" .. id or key:find("item:" .. id .. ":", 1, true) == 1 then return key, key end
  end
end

-- How many of each kept item the vendor holds, and where the latest one is.
local function buyback()
  local counts, where, links = {}, {}, {}
  for i = 1, GetNumBuybackItems() do
    local key, link = keyFor(i)
    if key then
      counts[key] = (counts[key] or 0) + 1
      where[key], links[key] = i, link
    end
  end
  return counts, where, links
end

local function hide()
  if frame then frame:Hide() end
end

local show

local function build()
  frame = CreateFrame("Frame", "BagTriageSoldFrame", UIParent, "InsetFrameTemplate")
  frame:SetSize(280, 110)
  frame:SetPoint("TOP", UIParent, "TOP", 0, -280)
  frame:SetFrameStrata("DIALOG")
  local title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  title:SetPoint("TOP", 0, -12)
  title:SetText("|cffff4040You sold an item you marked Keep|r")
  itemText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  itemText:SetPoint("TOP", 0, -40)

  local function button(text, x, onClick)
    local b = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    b:SetSize(100, 22)
    b:SetPoint("BOTTOM", x, 12)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
  end
  button("Buy back", -55, function()
    local key = table.remove(pending)
    local _, where = buyback() -- positions shift, so look again at the moment of the click
    if key and where[key] then BuybackItem(where[key]) end
    before = buyback()
    show()
  end)
  button("Let it go", 55, function()
    table.remove(pending)
    show()
  end)
end

function show()
  local counts, _, links = buyback()
  while #pending > 0 and not counts[pending[#pending]] do table.remove(pending) end
  if #pending == 0 then return hide() end
  if not frame then build() end
  itemText:SetText(links[pending[#pending]])
  frame:Show()
end

function NS.VendorEvent(event)
  if event == "MERCHANT_CLOSED" then
    before, pending = nil, {}
    hide()
  elseif event == "MERCHANT_SHOW" then
    before, pending = buyback(), {}
  elseif before then
    local now, _, links = buyback()
    local new = false
    for key, count in pairs(now) do
      if count > (before[key] or 0) then
        new = true
        pending[#pending + 1] = key
        print("BagTriage: you sold " .. links[key] .. ", which you marked Keep. The vendor can sell it back.")
      end
    end
    before = now
    if new then show() end
  end
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "MERCHANT_SHOW", "MERCHANT_UPDATE", "MERCHANT_CLOSED" }) do events:RegisterEvent(event) end
events:SetScript("OnEvent", function(_, event) NS.VendorEvent(event) end)
