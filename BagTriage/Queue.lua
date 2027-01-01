-- Notices newly arrived gear and holds it until it has been judged.
local _, NS = ...

local LAST_WORN = 19
local queue = {} -- item keys, oldest first
local seen       -- how many of each key the character had at the last look
local replaced = {} -- keys taken off by Equip that have not reached the bags yet
NS.keptListeners = {} -- called when the Keep list changes

local function keptChanged()
  for _, listener in ipairs(NS.keptListeners) do listener() end
end

function NS.IsKept(link)
  local keep = BagTriageCharDB and BagTriageCharDB.keep
  return keep ~= nil and keep[NS.Key(link)] == true
end

-- A link also carries the character's level and spec, which change without the item changing.
function NS.Key(link)
  local body = link:match("item:([^|]*)")
  if not body then return link end
  local fields = {}
  for field in (body .. ":"):gmatch("([^:]*):") do fields[#fields + 1] = field end
  if fields[9] then fields[9] = "" end
  if fields[10] then fields[10] = "" end
  return "item:" .. table.concat(fields, ":")
end

local function eachBagItem(fn)
  for b = 0, NS.LAST_BAG do
    for slot = 1, C_Container.GetContainerNumSlots(b) do
      local info = C_Container.GetContainerItemInfo(b, slot)
      if info then fn(NS.Key(info.hyperlink), b, slot) end
    end
  end
end

local function count()
  local counts = {}
  local function add(key) counts[key] = (counts[key] or 0) + 1 end
  eachBagItem(add)
  for slot = 1, LAST_WORN do
    local link = GetInventoryItemLink("player", slot)
    if link then add(NS.Key(link)) end
  end
  return counts
end

local function push(key)
  for _, queued in ipairs(queue) do
    if queued == key then return end
  end
  queue[#queue + 1] = key
end

function NS.HasSnapshot() return seen ~= nil end

function NS.ForgetSnapshot()
  queue, seen, replaced = {}, nil, {}
end

function NS.Snapshot()
  queue, seen = {}, count()
end

function NS.Scan()
  if not seen then return end
  local now = count()
  eachBagItem(function(key)
    if replaced[key] then
      replaced[key] = nil
      NS.Drop(key)
      table.insert(queue, 1, key)
    elseif now[key] > (seen[key] or 0) then
      push(key)
    end
  end)
  seen = now
end

function NS.QueueAll()
  eachBagItem(push)
end

function NS.Drop(link)
  local key = NS.Key(link)
  for i = #queue, 1, -1 do
    if queue[i] == key then table.remove(queue, i) end
  end
end

function NS.Replaced(link)
  replaced[NS.Key(link)] = true
end

-- The first queued item worth a card now: an upgrade, else one to disenchant.
-- Items that never will be either are dropped.
function NS.NextOffer()
  local where = {} -- every copy of each item
  eachBagItem(function(key, b, slot)
    where[key] = where[key] or {}
    table.insert(where[key], { b, slot })
  end)
  local i = 1
  while i <= #queue do
    local wait = false
    for _, at in ipairs(where[queue[i]] or {}) do
      -- A locked item is mid-cast or being moved: judge it again once it is free.
      if C_Container.GetContainerItemInfo(at[1], at[2]).isLocked then
        wait = true
      else
        local offer, later = NS.GetUpgrade(at[1], at[2])
        if offer then
          offer.kind = "upgrade"
          return offer
        end
        local why
        offer, why = NS.GetDisenchantable(at[1], at[2])
        if offer then return offer end
        if later or why then wait = true end
      end
    end
    if wait then i = i + 1 else table.remove(queue, i) end
  end
end

-- The player wants this one: never offer to disenchant it again.
function NS.Keep(link)
  BagTriageCharDB = BagTriageCharDB or {}
  BagTriageCharDB.keep = BagTriageCharDB.keep or {}
  BagTriageCharDB.keep[NS.Key(link)] = true
  BagTriageCharDB.kept = BagTriageCharDB.kept or {} -- links in the order kept, for the list
  table.insert(BagTriageCharDB.kept, link)
  NS.Drop(link)
  keptChanged()
end

-- Links of everything kept, newest first.
function NS.KeptItems()
  local items, listed = {}, {}
  local keep = BagTriageCharDB and BagTriageCharDB.keep or {}
  local kept = BagTriageCharDB and BagTriageCharDB.kept or {}
  for i = #kept, 1, -1 do
    local key = NS.Key(kept[i])
    if keep[key] and not listed[key] then
      listed[key] = true
      items[#items + 1] = kept[i]
    end
  end
  -- Items kept by an earlier version have no recorded link or order.
  local rest = {}
  for key in pairs(keep) do
    if not listed[key] then rest[#rest + 1] = key end
  end
  table.sort(rest)
  for _, key in ipairs(rest) do items[#items + 1] = key end
  return items
end

function NS.Unkeep(link)
  if not (BagTriageCharDB and BagTriageCharDB.keep) then return end
  local key = NS.Key(link)
  BagTriageCharDB.keep[key] = nil
  local kept = BagTriageCharDB.kept or {}
  for i = #kept, 1, -1 do
    if NS.Key(kept[i]) == key then table.remove(kept, i) end
  end
  keptChanged()
end
