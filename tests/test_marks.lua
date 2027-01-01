local function texture()
  local t = { shown = false }
  function t:SetTexture() end
  function t:SetSize() end
  function t:SetPoint() end
  function t:Show() self.shown = true end
  function t:Hide() self.shown = false end
  return t
end

local function itemButton(b, slot)
  local button = { made = {} }
  function button:GetBagID() return b end
  function button:GetID() return slot end
  function button:CreateTexture()
    self.made[#self.made + 1] = texture()
    return self.made[#self.made]
  end
  return button
end

local function combinedBags(buttons)
  local frame = { UpdateItems = function() end }
  function frame:EnumerateValidItems() return ipairs(buttons) end
  ContainerFrameCombinedBags = frame
  return frame
end

local function marked(button) return button.made[1] ~= nil and button.made[1].shown end

test("puts a lock on every copy of a kept item, and takes it off on undo", function()
  bag(0, { grey(1), grey(1), grey(2) })
  local buttons = { itemButton(0, 1), itemButton(0, 2), itemButton(0, 3), itemButton(0, 4) }
  combinedBags(buttons)
  NS.SetUpMarks()
  NS.Keep("item:1")
  eq(marked(buttons[1]), true)
  eq(marked(buttons[2]), true)
  eq(marked(buttons[3]), false)
  eq(marked(buttons[4]), false)
  NS.Unkeep("item:1")
  eq(marked(buttons[1]), false)
  eq(#buttons[1].made, 1)
end)

test("marks again whenever the bags redraw", function()
  bag(0, { grey(1) })
  local buttons = { itemButton(0, 1) }
  local frame = combinedBags(buttons)
  local hooked
  hooksecurefunc = function(target, name, fn) if target == frame and name == "UpdateItems" then hooked = fn end end
  NS.SetUpMarks()
  BagTriageCharDB = { keep = { ["item:1"] = true } }
  hooked(frame)
  eq(marked(buttons[1]), true)
end)

test("adds a Keep line to a kept item's tooltip only", function()
  NS.Keep("item:1")
  local lines = {}
  local tooltip = { AddLine = function(_, text) lines[#lines + 1] = text end }
  NS.MarkTooltip(tooltip, { hyperlink = "item:2" })
  eq(#lines, 0)
  NS.MarkTooltip(tooltip, { hyperlink = "item:1" })
  eq(lines[1], "BagTriage: Keep")
end)

test("does nothing on a game without bag frames or tooltip hooks", function()
  ContainerFrameCombinedBags = nil
  NS.SetUpMarks()
  NS.MarkBags()
end)

test("copes with a bag frame that lists a position with no button", function()
  bag(0, { grey(1) })
  local only = itemButton(0, 1)
  local frame = combinedBags({})
  -- As the game does: the position is given, the button is not.
  function frame:EnumerateValidItems()
    local list, i = { false, only }, 0
    return function()
      i = i + 1
      if i <= 2 then return i, list[i] or nil end
    end
  end
  NS.Keep("item:1")
  eq(marked(only), true)
end)
