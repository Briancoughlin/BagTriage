-- Notices newly arrived gear and holds it until it has been judged.
local _, NS = ...

local LAST_WORN = 19
local queue = {} -- item keys, oldest first
local seen       -- how many of each key the character had at the last look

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
  queue, seen = {}, nil
end

function NS.Snapshot()
  queue, seen = {}, count()
end

function NS.Scan()
  if not seen then return end
  local now = count()
  eachBagItem(function(key)
    if now[key] > (seen[key] or 0) then push(key) end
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

-- The oldest queued item that is an upgrade now. Items that never will be are dropped.
function NS.NextUpgrade()
  local where = {}
  eachBagItem(function(key, b, slot) where[key] = where[key] or { b, slot } end)
  local i = 1
  while i <= #queue do
    local at = where[queue[i]]
    local upgrade, later
    if at then upgrade, later = NS.GetUpgrade(at[1], at[2]) end
    if upgrade then return upgrade end
    if later then i = i + 1 else table.remove(queue, i) end
  end
end

-- The player wants this one: never offer to disenchant it again.
function NS.Keep(link)
  BagTriageCharDB = BagTriageCharDB or {}
  BagTriageCharDB.keep = BagTriageCharDB.keep or {}
  BagTriageCharDB.keep[NS.Key(link)] = true
  NS.Drop(link)
end
