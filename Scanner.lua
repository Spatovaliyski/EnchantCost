local _, ns = ...

-- Looks up commodity prices one item at a time, respecting the AH throttle.
--
-- cache[itemID] = {
--   state = "queued" | "scanning" | "ok" | "none" | "error" | "notcommodity",
--   tiers = { {price = copper, qty = n}, ... }  -- cheapest first, own auctions excluded
--   available = total buyable quantity,
--   full = true when the server sent every price tier,
-- }
local Scanner = {
  cache = {},
  queue = {},
  current = nil,
  paused = false,
}
ns.Scanner = Scanner

local SORTS = {
  { sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false },
}
local TIMEOUT = 8

local function AHOpen()
  return AuctionHouseFrame and AuctionHouseFrame:IsShown()
end

function Scanner:Reset()
  wipe(self.cache)
  wipe(self.queue)
  self.current = nil
  self.paused = false
  if self.timer then self.timer:Cancel() self.timer = nil end
end

-- Queue every reagent of an enchant. force = ignore cached results.
function Scanner:QueueEnchant(enchant, force)
  wipe(self.queue)
  for _, r in ipairs(enchant.reagents) do
    self:Enqueue(r[1], force)
  end
  self:Pump()
end

function Scanner:Enqueue(itemID, force)
  local c = self.cache[itemID]
  if c and not force then
    if c.state == "scanning" then return end
    if c.state ~= "error" and c.state ~= "queued" then return end -- already have data
  end
  if self.current == itemID then return end
  for _, id in ipairs(self.queue) do
    if id == itemID then return end
  end
  self.cache[itemID] = { state = "queued" }
  table.insert(self.queue, itemID)
end

function Scanner:Pump()
  if self.current or self.paused or #self.queue == 0 then return end
  if not AHOpen() then return end
  if not C_AuctionHouse.IsThrottledMessageSystemReady() then
    return -- resumed by AUCTION_HOUSE_THROTTLED_SYSTEM_READY
  end

  local itemID = table.remove(self.queue, 1)

  -- Non-stackable items are not commodities; the commodity search can't price them.
  local maxStack = ns.ItemMaxStack(itemID)
  if maxStack and maxStack <= 1 then
    self.cache[itemID] = { state = "notcommodity" }
    ns.FireUpdate()
    return self:Pump()
  end

  self.current = itemID
  self.cache[itemID] = { state = "scanning" }
  ns.Debug("search", itemID)
  C_AuctionHouse.SendSearchQuery(C_AuctionHouse.MakeItemKey(itemID), SORTS, false)

  if self.timer then self.timer:Cancel() end
  self.timer = C_Timer.NewTimer(TIMEOUT, function()
    if self.current == itemID then
      ns.Debug("search timed out", itemID)
      self.cache[itemID] = { state = "error" }
      self:Finish()
    end
  end)
  ns.FireUpdate()
end

function Scanner:Finish()
  self.current = nil
  if self.timer then self.timer:Cancel() self.timer = nil end
  ns.FireUpdate()
  self:Pump()
end

function Scanner:ReadResults(itemID)
  local tiers, available = {}, 0
  local n = C_AuctionHouse.GetNumCommoditySearchResults(itemID) or 0
  for i = 1, n do
    local r = C_AuctionHouse.GetCommoditySearchResultInfo(itemID, i)
    if r and r.unitPrice then
      local qty = (r.quantity or 0) - (r.numOwnerItems or 0)
      if qty > 0 then
        table.insert(tiers, { price = r.unitPrice, qty = qty })
        available = available + qty
      end
    end
  end
  table.sort(tiers, function(a, b) return a.price < b.price end)
  self.cache[itemID] = {
    state = available > 0 and "ok" or "none",
    tiers = tiers,
    available = available,
    full = C_AuctionHouse.HasFullCommoditySearchResults(itemID),
  }
end

function Scanner:OnCommodityResults(itemID)
  local wasCurrent = self.current == itemID
  local known = self.cache[itemID]
  if not wasCurrent and not known then return end -- someone else's search

  self:ReadResults(itemID)
  local c = self.cache[itemID]

  -- Ask for more tiers if the cheap ones don't cover what the enchant needs.
  if wasCurrent and not c.full and c.available < ns.NeedFor(itemID) then
    if C_AuctionHouse.RequestMoreCommoditySearchResults(itemID) then
      ns.Debug("requesting more results", itemID)
      c.state = "scanning"
      ns.FireUpdate()
      return
    end
  end

  if wasCurrent then
    self:Finish()
  else
    ns.FireUpdate()
  end
end

-- Cheapest cost of buying qty. Returns cost, obtainable, complete
-- (nil when no price data yet).
function Scanner:CostFor(itemID, qty)
  if qty <= 0 then return 0, 0, true end
  local c = self.cache[itemID]
  if not c or (c.state ~= "ok" and c.state ~= "none") then return nil end
  local cost, got = 0, 0
  for _, t in ipairs(c.tiers) do
    local take = math.min(t.qty, qty - got)
    cost = cost + take * t.price
    got = got + take
    if got >= qty then break end
  end
  return cost, got, got >= qty
end

-- How many of the enchant's reagents have finished scanning.
function Scanner:Progress(enchant)
  local done, total = 0, #enchant.reagents
  for _, r in ipairs(enchant.reagents) do
    local c = self.cache[r[1]]
    if c and c.state ~= "queued" and c.state ~= "scanning" then
      done = done + 1
    end
  end
  return done, total
end

ns.On("COMMODITY_SEARCH_RESULTS_UPDATED", function(itemID)
  Scanner:OnCommodityResults(itemID)
end)

ns.On("COMMODITY_SEARCH_RESULTS_ADDED", function(itemID)
  Scanner:OnCommodityResults(itemID)
end)

-- An item search result means the server treated it as a non-commodity.
ns.On("ITEM_SEARCH_RESULTS_UPDATED", function(itemKey)
  local itemID = itemKey and itemKey.itemID
  if itemID and Scanner.current == itemID then
    Scanner.cache[itemID] = { state = "notcommodity" }
    Scanner:Finish()
  end
end)

ns.On("AUCTION_HOUSE_THROTTLED_SYSTEM_READY", function()
  Scanner:Pump()
end)

ns.On("AUCTION_HOUSE_CLOSED", function()
  Scanner:Reset()
end)
