local _, ns = ...

-- Adds the "Enchants" tab to AuctionHouseFrame as a regular AH tab: it is
-- appended to AuctionHouseFrame.Tabs and mapped to our display mode, so the
-- AH's own tab logic selects and deselects it like Buy/Sell/Auctions.
-- Our display mode is a private table that hides every stock subframe;
-- a post-hook on SetDisplayMode shows or hides our panel.

local TAB_TEMPLATES = {
  "AuctionHouseFrameDisplayModeTabTemplate",
  "AuctionHouseFrameTabTemplate",
  "PanelTabButtonTemplate",
  "CharacterFrameTabButtonTemplate",
}

local function CreateTabButton()
  for _, template in ipairs(TAB_TEMPLATES) do
    local ok, tab = pcall(CreateFrame, "Button", "EnchantCostAHTab", AuctionHouseFrame, template)
    if ok and tab then return tab end
  end
  error("EnchantCost: no usable tab template found")
end

-- Spacing the client itself uses between stock tabs (Sell is anchored to Buy).
function ns.StockTabOffset()
  local sell = AuctionHouseFrame.SellTab
  if sell then
    for i = 1, sell:GetNumPoints() do
      local _, relativeTo, _, x, y = sell:GetPoint(i)
      if relativeTo == AuctionHouseFrame.BuyTab then
        return x or 0, y or 0
      end
    end
  end
  return -15, 0
end

-- True if frame is (directly or through a chain) anchored to target.
local function DependsOn(frame, target, depth)
  depth = depth or 0
  if depth > 20 then return true end -- be safe on very long chains
  for i = 1, frame:GetNumPoints() do
    local _, relativeTo = frame:GetPoint(i)
    if relativeTo then
      if relativeTo == target then return true end
      if relativeTo ~= AuctionHouseFrame and relativeTo.GetNumPoints
        and DependsOn(relativeTo, target, depth + 1) then
        return true
      end
    end
  end
  return false
end

-- Tabs other addons add without registering in AuctionHouseFrame.Tabs can end
-- up where ours is. Move ours after the right-most tab that isn't anchored to us.
local function PlaceAfterOtherTabs(tab)
  local ref = AuctionHouseFrame.BuyTab
  local refTop = ref and ref:GetTop()
  if not refTop then return end
  local best, bestRight
  for _, child in ipairs({ AuctionHouseFrame:GetChildren() }) do
    if child ~= tab and child:IsShown() and child:IsObjectType("Button") then
      local top, right = child:GetTop(), child:GetRight()
      if top and right and math.abs(top - refTop) < 6
        and (not bestRight or right > bestRight)
        and not DependsOn(child, tab) then
        best, bestRight = child, right
      end
    end
  end
  local _, current = tab:GetPoint(1)
  if best and best ~= current then
    local x, y = ns.StockTabOffset()
    tab:ClearAllPoints()
    tab:SetPoint("LEFT", best, "RIGHT", x, y)
  end
end

-- Auctionator's tabs (Shopping, Selling, ...) come from LibAHTab, which hides
-- its frames on SetDisplayMode only when the mode is a non-empty list. Our mode
-- is an empty table, so hide and deselect them ourselves.
local function HideLibAHTabs()
  local lib = LibStub and LibStub("LibAHTab-1-0", true)
  local state = lib and lib.internalState
  if not state then return end
  for _, t in ipairs(state.Tabs) do
    if t.frameRef then t.frameRef:Hide() end
    PanelTemplates_DeselectTab(t)
  end
end

function ns.CreateTab()
  local frame = AuctionHouseFrame
  local tabs = frame.Tabs
  local lastTab = tabs and tabs[#tabs] or frame.AuctionsTab or frame.BuyTab

  local tab = CreateTabButton()
  ns.tab = tab
  tab.displayMode = ns.DISPLAY_MODE
  tab:SetText("Enchants")
  if PanelTemplates_TabResize then pcall(PanelTemplates_TabResize, tab, 0) end
  tab:SetScript("OnClick", function()
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
    frame:SetDisplayMode(ns.DISPLAY_MODE)
  end)

  if tabs then
    -- Register with the AH's own tab system. The stock tab template already
    -- adds itself to AuctionHouseFrame.Tabs (parentArray), so only insert
    -- when it isn't there; a duplicate entry would anchor the tab to itself.
    local index
    for i, t in ipairs(tabs) do
      if t == tab then index = i break end
    end
    if not index then
      table.insert(tabs, tab)
      index = #tabs
    end
    tab:SetID(index)
    if frame.tabsForDisplayMode then
      frame.tabsForDisplayMode[ns.DISPLAY_MODE] = index
    end
    -- Blizzard anchors every registered tab after the previous one.
    tab:ClearAllPoints()
    PanelTemplates_SetNumTabs(frame, #tabs)
  else
    -- No tab list on this client: place it by hand after the last tab.
    local x, y = ns.StockTabOffset()
    tab:SetPoint("LEFT", lastTab, "RIGHT", x, y)
    frame:HookScript("OnShow", function()
      C_Timer.After(0, function() PlaceAfterOtherTabs(tab) end)
    end)
  end
  PanelTemplates_DeselectTab(tab)

  hooksecurefunc(frame, "SetDisplayMode", function(self, mode)
    if mode == ns.DISPLAY_MODE then
      -- Fallback when the client has no tab mapping table.
      if not self.tabsForDisplayMode then
        if self.Tabs then
          for _, t in ipairs(self.Tabs) do PanelTemplates_DeselectTab(t) end
        end
        PanelTemplates_SelectTab(tab)
      end
      HideLibAHTabs()
      if self.SetTitle then self:SetTitle(ns.TITLE) end
      ns.panel:Show()
    else
      if not self.tabsForDisplayMode then PanelTemplates_DeselectTab(tab) end
      ns.panel:Hide()
    end
  end)
end
