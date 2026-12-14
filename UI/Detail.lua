local _, ns = ...

local MAX_ROWS = 8
local ROW_HEIGHT = 38

-- Column x offsets inside a row (right side is anchored from the right edge).
local COL_NEED, COL_HAVE, COL_BUY = 200, 240, 280
local BUY_BUTTON_WIDTH = 76 -- fits "Buy x20"

local rows = {}
local detail

local function Gray(text)
  return GRAY_FONT_COLOR:WrapTextInColorCode(text)
end

local function Red(text)
  return RED_FONT_COLOR:WrapTextInColorCode(text)
end

local function Green(text)
  return GREEN_FONT_COLOR:WrapTextInColorCode(text)
end

---------------------------------------------------------------------------
-- Construction
---------------------------------------------------------------------------
local function CreateRow(parent, index)
  local row = CreateFrame("Frame", nil, parent)
  row:SetHeight(ROW_HEIGHT)
  row:SetPoint("TOPLEFT", 8, -64 - (index - 1) * ROW_HEIGHT)
  row:SetPoint("RIGHT", -8, 0)

  local iconButton = CreateFrame("Button", nil, row)
  iconButton:SetSize(30, 30)
  iconButton:SetPoint("LEFT", 2, 0)
  row.Icon = iconButton:CreateTexture(nil, "ARTWORK")
  row.Icon:SetAllPoints()
  iconButton:SetScript("OnEnter", function(self)
    if not row.itemID then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetItemByID(row.itemID)
    GameTooltip:Show()
  end)
  iconButton:SetScript("OnLeave", GameTooltip_Hide)

  row.Name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  row.Name:SetPoint("TOPLEFT", iconButton, "TOPRIGHT", 8, -1)
  row.Name:SetWidth(COL_NEED - 62)
  row.Name:SetJustifyH("LEFT")
  row.Name:SetWordWrap(false)

  row.Each = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  row.Each:SetPoint("BOTTOMLEFT", iconButton, "BOTTOMRIGHT", 8, 1)
  row.Each:SetJustifyH("LEFT")

  local function Column(x)
    local fs = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    fs:SetPoint("CENTER", row, "LEFT", x, 0)
    fs:SetWidth(38)
    fs:SetJustifyH("CENTER")
    return fs
  end
  row.Need = Column(COL_NEED)
  row.Have = Column(COL_HAVE)
  row.Buy = Column(COL_BUY)

  row.BuyButton = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
  row.BuyButton:SetSize(BUY_BUTTON_WIDTH, 22)
  row.BuyButton:SetPoint("RIGHT", 0, 0)
  row.BuyButton:SetText(BUY or "Buy")
  row.BuyButton:SetScript("OnClick", function()
    if row.itemID and row.buyQty and row.buyQty > 0 then
      ns.Purchase:Start(row.itemID, row.buyQty, row.inBags)
    end
  end)
  row.BuyButton:SetMotionScriptsWhileDisabled(true)
  row.BuyButton:SetScript("OnEnter", function(self)
    if not self.tooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(self.tooltip, 1, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  row.BuyButton:SetScript("OnLeave", GameTooltip_Hide)

  row.Cost = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  row.Cost:SetPoint("RIGHT", row.BuyButton, "LEFT", -10, 0)
  row.Cost:SetJustifyH("RIGHT")

  if index > 1 then
    local line = row:CreateTexture(nil, "BACKGROUND")
    line:SetColorTexture(1, 1, 1, 0.06)
    line:SetHeight(1)
    line:SetPoint("TOPLEFT")
    line:SetPoint("TOPRIGHT")
  end

  row:Hide()
  return row
end

function ns.CreateDetail(panel, listInset)
  detail = ns.CreateAHBackground(panel, "auctionhouse-background-index")
  detail:SetPoint("TOPLEFT", listInset, "TOPRIGHT", 4, 0)
  detail:SetPoint("BOTTOMRIGHT", 0, 0)
  ns.detail = detail

  -- Header (hover for the enchant tooltip)
  local header = CreateFrame("Button", nil, detail)
  header:SetPoint("TOPLEFT", 14, -12)
  header:SetSize(400, 22)
  detail.Title = header:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  detail.Title:SetPoint("LEFT")
  detail.Title:SetJustifyH("LEFT")
  header:SetScript("OnEnter", function(self)
    if not ns.selected then return end
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
    GameTooltip:SetSpellByID(ns.selected.spellID)
    GameTooltip:Show()
  end)
  header:SetScript("OnLeave", GameTooltip_Hide)

  -- Column headers
  local function Header(text, point, x, justify)
    local fs = detail:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    fs:SetText(text)
    fs:SetPoint(point, detail, "TOPLEFT", x, -48)
    if justify then fs:SetJustifyH(justify) end
    return fs
  end
  Header("Material", "LEFT", 50)
  Header("Need", "CENTER", 8 + COL_NEED)
  Header("Have", "CENTER", 8 + COL_HAVE)
  Header("Buy", "CENTER", 8 + COL_BUY)
  local costHeader = detail:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  costHeader:SetText("Cost")
  costHeader:SetPoint("RIGHT", detail, "TOPRIGHT", -(8 + BUY_BUTTON_WIDTH + 10), -48)

  for i = 1, MAX_ROWS do
    rows[i] = CreateRow(detail, i)
  end

  -- Footer: totals, status, rescan
  detail.Rescan = CreateFrame("Button", nil, detail, "UIPanelButtonTemplate")
  detail.Rescan:SetSize(90, 22)
  detail.Rescan:SetPoint("BOTTOMRIGHT", -8, 8)
  detail.Rescan:SetText("Rescan")
  detail.Rescan:SetScript("OnClick", function()
    if ns.selected then
      ns.status.text = nil
      ns.Scanner:QueueEnchant(ns.selected, true)
      ns.FireUpdate()
    end
  end)

  detail.Status = detail:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  detail.Status:SetPoint("BOTTOMLEFT", 14, 13)
  detail.Status:SetPoint("RIGHT", detail.Rescan, "LEFT", -10, 0)
  detail.Status:SetJustifyH("LEFT")
  detail.Status:SetWordWrap(false)

  local function TotalLine(label, yOffset)
    local l = detail:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    l:SetPoint("BOTTOMLEFT", 14, yOffset)
    l:SetText(label)
    local v = detail:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    v:SetPoint("LEFT", l, "RIGHT", 8, 0)
    return v
  end
  detail.ToBuyTotal = TotalLine("To buy (after bags):", 40)
  detail.EnchantTotal = TotalLine("Full enchant cost:", 60)

  detail.Empty = detail:CreateFontString(nil, "OVERLAY", "GameFontDisableLarge")
  detail.Empty:SetPoint("CENTER")
  detail.Empty:SetText("Select an enchant")

  ns.OnUpdateNeeded(function()
    if ns.panel:IsShown() then ns.RefreshDetail() end
  end)
end

---------------------------------------------------------------------------
-- Refresh
---------------------------------------------------------------------------
local pendingItemLoads = {}
local function EnsureItemLoaded(itemID)
  if ns.ItemName(itemID) or pendingItemLoads[itemID] then return end
  pendingItemLoads[itemID] = true
  Item:CreateFromItemID(itemID):ContinueOnItemLoad(function()
    pendingItemLoads[itemID] = nil
    ns.FireUpdate()
  end)
end

local function StateText(state)
  if state == "queued" or state == "scanning" then return Gray("Scanning...") end
  if state == "none" then return Red("None on AH") end
  if state == "notcommodity" then return Red("Search manually") end
  return Red("No data")
end

local function SetBuyButton(button, enabled, tooltip)
  button:SetEnabled(enabled)
  button.tooltip = tooltip
end

function ns.RefreshDetail()
  local e = ns.selected
  detail.Empty:SetShown(not e)
  detail.Title:SetText(e and e.displayName or "")
  detail.Rescan:SetEnabled(e ~= nil)

  local scanner, busy = ns.Scanner, ns.Purchase:IsBusy()
  local enchantTotal, toBuyTotal = 0, 0
  local enchantComplete, toBuyComplete = true, true

  for i, row in ipairs(rows) do
    local r = e and e.reagents[i]
    if not r then
      row:Hide()
      row.itemID = nil
    else
      local itemID, need = r[1], r[2]
      EnsureItemLoaded(itemID)
      local have = ns.BagCount(itemID)
      local toBuy = math.max(0, need - have)
      -- Already covered by bags: the button still buys a full set, with a warning.
      local buyQty = toBuy > 0 and toBuy or need
      row.itemID, row.buyQty = itemID, buyQty
      row.inBags = toBuy == 0 and have or nil
      row.BuyButton:SetText(("%s x%d"):format(BUY or "Buy", buyQty))

      row.Icon:SetTexture(ns.ItemIcon(itemID))
      row.Name:SetText(ns.ColoredItemName(itemID))
      row.Need:SetText(need)
      row.Have:SetText(have >= need and Green(have) or have)
      row.Buy:SetText(toBuy > 0 and toBuy or Gray("0"))

      local c = scanner.cache[itemID]
      local state = c and c.state
      local fullCost, _, fullOk = scanner:CostFor(itemID, need)
      local buyCost, buyGot, buyOk = scanner:CostFor(itemID, toBuy)

      if c and c.tiers and c.tiers[1] then
        row.Each:SetText(ns.Money(c.tiers[1].price) .. " each")
      else
        row.Each:SetText("")
      end

      if fullCost and fullOk then
        enchantTotal = enchantTotal + fullCost
      else
        enchantComplete = false
      end

      if toBuy == 0 then
        row.Cost:SetText(Green("In bags"))
        if fullCost and fullOk then
          SetBuyButton(row.BuyButton, not busy,
            ("You already have %d in your bags.\nBuy %d more anyway for about %s"):format(have, need, ns.Money(fullCost)))
        else
          SetBuyButton(row.BuyButton, false, ("You already have %d in your bags.\n%s"):format(have,
            state == "notcommodity" and "This item is not sold as a commodity; search for it in the Buy tab."
            or (fullCost and "Not enough of this item on the Auction House." or "No price data yet.")))
        end
      elseif not buyCost then
        toBuyComplete = false
        row.Cost:SetText(StateText(state))
        SetBuyButton(row.BuyButton, false, state == "notcommodity"
          and "This item is not sold as a commodity; search for it in the Buy tab."
          or "No price data yet.")
      elseif not buyOk then
        toBuyComplete = false
        row.Cost:SetText(buyGot > 0 and Red(("Only %d on AH"):format(buyGot)) or Red("None on AH"))
        SetBuyButton(row.BuyButton, false, "Not enough of this item on the Auction House.")
      else
        toBuyTotal = toBuyTotal + buyCost
        row.Cost:SetText(ns.Money(buyCost))
        SetBuyButton(row.BuyButton, not busy,
          ("Buy exactly %d for about %s"):format(toBuy, ns.Money(buyCost)))
      end
      row:Show()
    end
  end

  if not e then
    detail.EnchantTotal:SetText("")
    detail.ToBuyTotal:SetText("")
    detail.Status:SetText("")
    return
  end

  detail.EnchantTotal:SetText(ns.Money(enchantTotal) .. (enchantComplete and "" or Gray("  (incomplete)")))
  detail.ToBuyTotal:SetText(ns.Money(toBuyTotal) .. (toBuyComplete and "" or Gray("  (incomplete)")))

  -- Status: purchase messages win; otherwise show scan progress.
  local done, total = scanner:Progress(e)
  local text, color = ns.status.text, ns.status.color
  if not text and done < total then
    text = ("Scanning %d/%d..."):format(done, total)
  end
  detail.Status:SetText(text or "")
  local c = color or NORMAL_FONT_COLOR
  detail.Status:SetTextColor(c.r, c.g, c.b)
end

ns.On("BAG_UPDATE_DELAYED", function()
  if ns.panel and ns.panel:IsShown() then ns.RefreshDetail() end
end)
