local sold, bought

local function merchant()
  sold, bought = {}, {}
  GetNumBuybackItems = function() return #sold end
  GetBuybackItemLink = function(i) return sold[i] end
  BuybackItem = function(i) bought[#bought + 1] = table.remove(sold, i) end
end

local function card()
  for i = #Widgets, 1, -1 do
    if Widgets[i].name == "BagTriageSoldFrame" then return Widgets[i] end
  end
end

local function press(text)
  for i = #Widgets, 1, -1 do
    local w = Widgets[i]
    if w.kind == "Button" and w.text == text then return w.scripts.OnClick() end
  end
end

local function visit()
  NS.VendorEvent("MERCHANT_CLOSED")
  merchant()
  NS.Keep("item:1")
  NS.VendorEvent("MERCHANT_SHOW")
end

local function sell(link)
  sold[#sold + 1] = link
  NS.VendorEvent("MERCHANT_UPDATE")
end

test("warns when a kept item is sold, and buys it back on a click", function()
  visit()
  sell("item:1")
  eq(card():IsShown(), true)
  press("Buy back")
  eq(bought[1], "item:1")
  eq(card():IsShown(), false)
end)

test("says nothing about other items", function()
  visit()
  sell("item:2")
  eq(card() == nil or not card():IsShown(), true)
end)

test("says nothing about a sale from before this visit", function()
  NS.VendorEvent("MERCHANT_CLOSED")
  merchant()
  NS.Keep("item:1")
  sold[1] = "item:1"
  NS.VendorEvent("MERCHANT_SHOW")
  NS.VendorEvent("MERCHANT_UPDATE")
  eq(card() == nil or not card():IsShown(), true)
end)

test("buys back the right entry, then shows the next kept sale", function()
  visit()
  NS.Keep("item:3")
  sell("item:1")
  sell("item:2")
  sell("item:3")
  press("Buy back")
  eq(bought[1], "item:3")
  eq(card():IsShown(), true)
  press("Buy back")
  eq(bought[2], "item:1")
  eq(card():IsShown(), false)
end)

test("closing the vendor closes the warning", function()
  visit()
  sell("item:1")
  NS.VendorEvent("MERCHANT_CLOSED")
  eq(card():IsShown(), false)
end)
