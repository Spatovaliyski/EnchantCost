local addonName, ns = ...
EnchantCost = ns

local GetAddOnMetadataFn = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
ns.VERSION = GetAddOnMetadataFn and GetAddOnMetadataFn(addonName, "Version")
-- Shown as the Auction House title while our tab is open.
ns.TITLE = ns.VERSION and ("EnchantCost v" .. ns.VERSION) or "EnchantCost"

-- Unique table used as our AuctionHouseFrame display mode. Passing it to
-- AuctionHouseFrame:SetDisplayMode hides every stock subframe.
ns.DISPLAY_MODE = { }

local defaults = {
  view = "categories", -- "categories" or "list"
  expanded = {},       -- [slot] = true for open categories
  selected = nil,
  debug = false,
}

---------------------------------------------------------------------------
-- Events: ns.On(event, fn) registers any number of handlers per event.
---------------------------------------------------------------------------
local eventFrame = CreateFrame("Frame")
local handlers = {}

function ns.On(event, fn)
  if not handlers[event] then
    local ok = pcall(eventFrame.RegisterEvent, eventFrame, event)
    if not ok then
      ns.Debug("event not available on this client:", event)
      return
    end
    handlers[event] = {}
  end
  table.insert(handlers[event], fn)
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
  local list = handlers[event]
  if not list then return end
  for i = 1, #list do
    list[i](...)
  end
end)

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
function ns.Print(...)
  print("|cff33ff99EnchantCost|r:", ...)
end

function ns.Debug(...)
  if EnchantCostDB and EnchantCostDB.debug then
    ns.Print("|cff999999[debug]|r", ...)
  end
end

local GetItemCountFn = (C_Item and C_Item.GetItemCount) or GetItemCount
local GetItemInfoFn = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local GetItemIconFn = (C_Item and C_Item.GetItemIconByID) or GetItemIcon

-- Count in bags only.
function ns.BagCount(itemID)
  return GetItemCountFn(itemID) or 0
end

function ns.ItemName(itemID)
  local name, _, quality = GetItemInfoFn(itemID)
  return name, quality
end

function ns.ItemIcon(itemID)
  return GetItemIconFn(itemID) or 134400 -- question mark
end

function ns.ItemMaxStack(itemID)
  local stack = select(8, GetItemInfoFn(itemID))
  return stack
end

function ns.ColoredItemName(itemID)
  local name, quality = ns.ItemName(itemID)
  if not name then return RETRIEVING_ITEM_INFO or "..." end
  local color = quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
  if color and color.hex then
    return color.hex .. name .. "|r"
  end
  return name
end

function ns.SpellName(spellID)
  if C_Spell and C_Spell.GetSpellName then
    return C_Spell.GetSpellName(spellID)
  end
  if GetSpellInfo then
    return (GetSpellInfo(spellID))
  end
end

function ns.Money(copper)
  return GetMoneyString(copper or 0, true)
end

-- Modern Auction House panel background: an AH background atlas framed by the
-- InsetFrameTemplate nine-slice border (what Blizzard's AH lists use).
-- Falls back to the plain inset if the atlas or nine-slice API is missing.
function ns.CreateAHBackground(parent, atlas)
  local hasAtlas = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas)
  if not (hasAtlas and NineSliceUtil and NineSliceUtil.ApplyLayoutByName) then
    return CreateFrame("Frame", nil, parent, "InsetFrameTemplate")
  end

  local frame = CreateFrame("Frame", nil, parent)
  frame.layoutType = "InsetFrameTemplate"

  frame.Background = frame:CreateTexture(nil, "BACKGROUND")
  frame.Background:SetAtlas(atlas)
  frame.Background:SetPoint("TOPLEFT", 3, -3)
  frame.Background:SetPoint("BOTTOMRIGHT", -3, 3)

  local ok, nineSlice = pcall(CreateFrame, "Frame", nil, frame, "NineSlicePanelTemplate")
  if not ok then
    nineSlice = CreateFrame("Frame", nil, frame)
  end
  nineSlice:SetAllPoints()
  nineSlice:SetFrameLevel(frame:GetFrameLevel())
  NineSliceUtil.ApplyLayoutByName(nineSlice, "InsetFrameTemplate")
  frame.NineSlice = nineSlice
  return frame
end

-- Fired whenever prices, bags or purchase state change; the UI listens.
local updateCallbacks = {}
function ns.OnUpdateNeeded(fn)
  table.insert(updateCallbacks, fn)
end

function ns.FireUpdate()
  for i = 1, #updateCallbacks do
    updateCallbacks[i]()
  end
end

-- Status line shown in the detail panel.
ns.status = { text = nil, color = nil }
function ns.SetStatus(text, color)
  ns.status.text = text
  ns.status.color = color
  ns.FireUpdate()
end

---------------------------------------------------------------------------
-- Selection
---------------------------------------------------------------------------
ns.selected = nil

function ns.Select(enchant)
  ns.selected = enchant
  EnchantCostDB.selected = enchant and enchant.spellID or nil
  if not (ns.Purchase and ns.Purchase:IsBusy()) then
    ns.status.text, ns.status.color = nil, nil
  end
  if enchant then
    ns.Scanner:QueueEnchant(enchant, false)
  end
  ns.FireUpdate()
end

-- How many of itemID the selected enchant needs (0 if none).
function ns.NeedFor(itemID)
  local e = ns.selected
  if not e then return 0 end
  for _, r in ipairs(e.reagents) do
    if r[1] == itemID then return r[2] end
  end
  return 0
end

---------------------------------------------------------------------------
-- Init
---------------------------------------------------------------------------
local function PrepareData()
  ns.enchantBySpell = {}
  for _, e in ipairs(ns.ENCHANTS) do
    e.displayName = ns.SpellName(e.spellID) or e.name
    e.listName = e.displayName:gsub("^Enchant ", "")
    e.shortName = e.listName:gsub("^.- %- ", "") -- name within its slot category
    e.searchName = e.displayName:lower()
    ns.enchantBySpell[e.spellID] = e
  end
end

local uiBuilt = false
local function TryBuildUI()
  if uiBuilt then return end
  if not AuctionHouseFrame then return end
  uiBuilt = true
  ns.CreatePanel()
  ns.CreateTab()
  if EnchantCostDB.selected and ns.enchantBySpell[EnchantCostDB.selected] then
    ns.selected = ns.enchantBySpell[EnchantCostDB.selected]
  end
end

local IsLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded

ns.On("ADDON_LOADED", function(name)
  if name == addonName then
    EnchantCostDB = EnchantCostDB or {}
    for k, v in pairs(defaults) do
      if EnchantCostDB[k] == nil then EnchantCostDB[k] = v end
    end
    PrepareData()
    if IsLoaded("Blizzard_AuctionHouseUI") then TryBuildUI() end
  elseif name == "Blizzard_AuctionHouseUI" then
    TryBuildUI()
  end
end)

ns.On("AUCTION_HOUSE_SHOW", function()
  TryBuildUI()
  if not uiBuilt and not ns.warnedNoModernAH then
    ns.warnedNoModernAH = true
    ns.Print("modern Auction House frame not found; the Enchants tab is unavailable on this client.")
  end
end)

SLASH_ENCHANTCOST1 = "/enchantcost"
SLASH_ENCHANTCOST2 = "/ec"
SlashCmdList.ENCHANTCOST = function(msg)
  msg = (msg or ""):lower():match("^%s*(.-)%s*$")
  if msg == "debug" then
    EnchantCostDB.debug = not EnchantCostDB.debug
    ns.Print("debug", EnchantCostDB.debug and "on" or "off")
  else
    ns.Print(("%d enchants loaded. Open the Auction House and use the Enchants tab. '/ec debug' toggles debug output."):format(#ns.ENCHANTS))
  end
end
