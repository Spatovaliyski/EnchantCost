local _, ns = ...

-- Commodity purchase flow:
--   Start()  -> C_AuctionHouse.StartCommoditiesPurchase
--   COMMODITY_PRICE_UPDATED -> confirmation popup with the exact quantity and price
--   Accept   -> C_AuctionHouse.ConfirmCommoditiesPurchase (the click is the hardware event)
--   COMMODITY_PURCHASE_SUCCEEDED / FAILED -> status line, rescan
local Purchase = { pending = nil }
ns.Purchase = Purchase

local POPUP = "ENCHANTCOST_CONFIRM_BUY"
local TIMEOUT = 15

local function Label(p)
  return ("%dx %s"):format(p.qty, ns.ColoredItemName(p.itemID))
end

function Purchase:IsBusy()
  return self.pending ~= nil
end

function Purchase:StartTimer()
  if self.timer then self.timer:Cancel() end
  local p = self.pending
  self.timer = C_Timer.NewTimer(TIMEOUT, function()
    if self.pending == p and p.state ~= "confirm" then
      self:Fail("no response from the Auction House")
    end
  end)
end

-- inBags: set when the bags already hold enough; the confirmation then warns
-- and its accept button reads "Buy anyway".
function Purchase:Start(itemID, qty, inBags)
  if self.pending or qty <= 0 then return end
  self.pending = { itemID = itemID, qty = qty, inBags = inBags, state = "starting" }
  ns.Scanner.paused = true
  ns.SetStatus(("Buying %s..."):format(Label(self.pending)))
  self:StartTimer()
  C_AuctionHouse.StartCommoditiesPurchase(itemID, qty)
end

function Purchase:Clear()
  self.pending = nil
  if self.timer then self.timer:Cancel() self.timer = nil end
  StaticPopup_Hide(POPUP)
  ns.Scanner.paused = false
  ns.Scanner:Pump()
end

function Purchase:Fail(reason, cancelOnServer)
  local p = self.pending
  if not p then return end
  if cancelOnServer then
    C_AuctionHouse.CancelCommoditiesPurchase()
  end
  self:Clear()
  ns.SetStatus(("Could not buy %s: %s"):format(Label(p), reason), RED_FONT_COLOR)
end

function Purchase:OnPriceUpdated(unitPrice, totalPrice)
  local p = self.pending
  if not p or (p.state ~= "starting" and p.state ~= "confirm") then return end
  p.unitPrice, p.totalPrice = unitPrice, totalPrice
  if totalPrice > GetMoney() then
    self:Fail("not enough money (" .. ns.Money(totalPrice) .. ")", true)
    return
  end
  p.state = "confirm"
  if self.timer then self.timer:Cancel() self.timer = nil end
  StaticPopup_Hide(POPUP)
  local text = ("Buy %s for %s?\n(%s each)"):format(Label(p), ns.Money(totalPrice), ns.Money(unitPrice))
  if p.inBags then
    text = ("You already have %d %s in your bags.\n\n%s"):format(
      p.inBags, ns.ColoredItemName(p.itemID), text)
    StaticPopupDialogs[POPUP].button1 = "Buy anyway"
  else
    StaticPopupDialogs[POPUP].button1 = ACCEPT
  end
  StaticPopup_Show(POPUP, text)
  ns.SetStatus(("Confirm: %s for %s"):format(Label(p), ns.Money(totalPrice)))
end

function Purchase:Confirm()
  local p = self.pending
  if not p or p.state ~= "confirm" then return end
  p.state = "buying"
  ns.SetStatus(("Buying %s..."):format(Label(p)))
  self:StartTimer()
  C_AuctionHouse.ConfirmCommoditiesPurchase(p.itemID, p.qty)
end

function Purchase:Cancel()
  local p = self.pending
  if not p or p.state ~= "confirm" then return end
  C_AuctionHouse.CancelCommoditiesPurchase()
  self:Clear()
  ns.SetStatus(("Cancelled buying %s"):format(Label(p)))
end

function Purchase:OnSucceeded()
  local p = self.pending
  if not p then return end
  self:Clear()
  ns.SetStatus(("Bought %s for %s"):format(Label(p), ns.Money(p.totalPrice)), GREEN_FONT_COLOR)
  -- Prices changed for that item; look again.
  ns.Scanner:Enqueue(p.itemID, true)
  ns.Scanner:Pump()
end

StaticPopupDialogs[POPUP] = {
  text = "%s",
  button1 = ACCEPT,
  button2 = CANCEL,
  OnAccept = function() Purchase:Confirm() end,
  OnCancel = function(_, _, reason)
    -- "override" means we replaced the popup ourselves (price update); keep pending.
    if reason ~= "override" then Purchase:Cancel() end
  end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
  showAlert = true,
}

ns.On("COMMODITY_PRICE_UPDATED", function(unitPrice, totalPrice)
  Purchase:OnPriceUpdated(unitPrice, totalPrice)
end)

ns.On("COMMODITY_PRICE_UNAVAILABLE", function()
  Purchase:Fail("price unavailable")
end)

ns.On("COMMODITY_PURCHASE_SUCCEEDED", function()
  Purchase:OnSucceeded()
end)

ns.On("COMMODITY_PURCHASE_FAILED", function()
  Purchase:Fail("purchase failed (prices may have changed, try again)")
end)

ns.On("AUCTION_HOUSE_CLOSED", function()
  if Purchase.pending then
    if Purchase.pending.state == "confirm" then
      C_AuctionHouse.CancelCommoditiesPurchase()
    end
    Purchase:Clear()
  end
  ns.status.text = nil
end)
