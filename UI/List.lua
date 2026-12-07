local _, ns = ...

local LIST_WIDTH = 220
local ROW_HEIGHT = 21
local SUB_ROW_HEIGHT = 18 -- plain text rows under an open category

local VIEWS = {
  { key = "categories", label = "Categories" },
  { key = "list", label = "Full list" },
}

local function HasAtlas(atlas)
  return C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas) ~= nil
end

---------------------------------------------------------------------------
-- List contents
---------------------------------------------------------------------------
-- Elements: { kind = "slot", slot = ... } or { kind = "enchant", enchant = ... },
-- each with style "category" (primary nav button) or "sub" (secondary).
local function BuildElements()
  local query = ns.searchText and ns.searchText:lower() or ""
  local function Matches(e)
    return query == "" or e.searchName:find(query, 1, true) ~= nil
  end

  local elements = {}
  if EnchantCostDB.view == "list" then
    for _, e in ipairs(ns.ENCHANTS) do
      if Matches(e) then
        table.insert(elements, { kind = "enchant", enchant = e, style = "category", text = e.listName })
      end
    end
    return elements
  end

  for _, slot in ipairs(ns.SLOTS) do
    local matches = {}
    for _, e in ipairs(ns.ENCHANTS) do
      if e.slot == slot and Matches(e) then table.insert(matches, e) end
    end
    if #matches > 0 then
      -- While searching, every category with a match is shown open.
      local open = query ~= "" or EnchantCostDB.expanded[slot]
      table.insert(elements, { kind = "slot", slot = slot, style = "category", text = slot, open = open })
      if open then
        for _, e in ipairs(matches) do
          table.insert(elements, { kind = "enchant", enchant = e, style = "sub", text = e.shortName })
        end
      end
    end
  end
  return elements
end

function ns.RefreshList()
  if not ns.scrollBox then return end
  local elements = BuildElements()
  for i, data in ipairs(elements) do
    data.index = i -- used for draw order, see InitRow
  end
  local provider = CreateDataProvider(elements)
  ns.scrollBox:SetDataProvider(provider, ScrollBoxConstants and ScrollBoxConstants.RetainScrollPosition)
end

local function ScrollToSelected()
  local box, e = ns.scrollBox, ns.selected
  if not (box and e and box.ScrollToElementDataByPredicate) then return end
  box:ScrollToElementDataByPredicate(function(data)
    return data.enchant == e
  end, ScrollBoxConstants and ScrollBoxConstants.AlignCenter)
end

---------------------------------------------------------------------------
-- View dropdown (modern Menu API, UIDropDownMenu fallback)
---------------------------------------------------------------------------
local function SetView(view)
  EnchantCostDB.view = view
  ns.RefreshList()
  ScrollToSelected()
end

local function ViewLabel(key)
  for _, v in ipairs(VIEWS) do
    if v.key == key then return v.label end
  end
end

local function CreateViewDropdown(parent)
  local ok, dd = pcall(CreateFrame, "DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
  if ok and dd and dd.SetupMenu then
    dd:SetWidth(120)
    dd:SetupMenu(function(_, root)
      for _, v in ipairs(VIEWS) do
        root:CreateRadio(v.label,
          function(value) return EnchantCostDB.view == value end,
          SetView, v.key)
      end
    end)
    return dd
  end

  dd = CreateFrame("Frame", "EnchantCostViewDropDown", parent, "UIDropDownMenuTemplate")
  UIDropDownMenu_SetWidth(dd, 100)
  UIDropDownMenu_Initialize(dd, function()
    for _, v in ipairs(VIEWS) do
      local info = UIDropDownMenu_CreateInfo()
      info.text = v.label
      info.checked = EnchantCostDB.view == v.key
      info.func = function()
        SetView(v.key)
        UIDropDownMenu_SetText(dd, v.label)
      end
      UIDropDownMenu_AddButton(info)
    end
  end)
  UIDropDownMenu_SetText(dd, ViewLabel(EnchantCostDB.view))
  dd.isLegacy = true
  return dd
end

---------------------------------------------------------------------------
-- Rows: categories use Blizzard AH navigation buttons (same atlases and
-- offsets as the AH category list), stretched to our list width. The
-- enchants inside an open category are a plain text list below it.
---------------------------------------------------------------------------
local useNavButtons -- decided once the AH is loaded
local useRowAtlases -- AH result-row highlight atlases, for sub-items
local variableHeights -- false if the scroll view only supports one row height

local function RowHeight(style)
  if style == "sub" and variableHeights then return SUB_ROW_HEIGHT end
  return ROW_HEIGHT
end

local function Place(tex, left, right, height)
  tex:ClearAllPoints()
  tex:SetPoint("TOPLEFT", left, 0)
  tex:SetPoint("TOPRIGHT", right, 0)
  tex:SetHeight(height)
end

-- Sub-items are a plain text list: no button art, only a row highlight on
-- hover and when selected (the AH's own result-row atlases when present).
local function StyleSubRow(row)
  local height = RowHeight("sub")
  row.NormalTexture:Hide()
  if useRowAtlases then
    row.HighlightTexture:SetAtlas("auctionhouse-ui-row-highlight", false)
    row.SelectedTexture:SetAtlas("auctionhouse-ui-row-select", false)
    row.HighlightTexture:SetVertexColor(1, 1, 1, 1)
  else
    row.HighlightTexture:SetTexture("Interface\\Buttons\\UI-Listbox-Highlight2")
    row.SelectedTexture:SetTexture("Interface\\QuestFrame\\UI-QuestLogTitleHighlight")
    row.HighlightTexture:SetVertexColor(1, 1, 1, 0.25)
  end
  row.HighlightTexture:SetBlendMode("ADD")
  Place(row.HighlightTexture, 8, 0, height)
  Place(row.SelectedTexture, 8, 0, height)
  row.Text:SetFontObject(GameFontHighlightSmall)
  row.Text:SetPoint("LEFT", 20, 0)
end

local function StyleRow(row, style)
  if row.style == style then return end
  row.style = style
  if not useNavButtons then
    row.Text:SetFontObject(style == "category" and GameFontNormalSmall or GameFontHighlightSmall)
    row.Text:SetPoint("LEFT", style == "category" and 8 or 18, 0)
    return
  end
  if style == "category" then
    row.NormalTexture:SetAtlas("auctionhouse-nav-button", false)
    row.NormalTexture:Show()
    Place(row.NormalTexture, -2, 2, 32)
    row.SelectedTexture:SetAtlas("auctionhouse-nav-button-select", false)
    Place(row.SelectedTexture, 0, 0, ROW_HEIGHT)
    row.HighlightTexture:SetAtlas("auctionhouse-nav-button-highlight", false)
    row.HighlightTexture:SetVertexColor(1, 1, 1, 1)
    row.HighlightTexture:SetBlendMode("BLEND")
    Place(row.HighlightTexture, 0, 0, ROW_HEIGHT)
    row.Text:SetFontObject(GameFontNormalSmall)
    row.Text:SetPoint("LEFT", 12, 0)
  else
    StyleSubRow(row)
  end
end

local function OnRowClick(row)
  local data = row.data
  if data.kind == "slot" then
    PlaySound(SOUNDKIT.U_CHAT_SCROLL_BUTTON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    EnchantCostDB.expanded[data.slot] = not EnchantCostDB.expanded[data.slot] or nil
  else
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    ns.Select(data.enchant)
  end
  ns.RefreshList()
end

local function BuildRow(row)
  row:SetHeight(ROW_HEIGHT)
  row.NormalTexture = row:CreateTexture(nil, "BACKGROUND")
  row.HighlightTexture = row:CreateTexture(nil, "BORDER")
  row.HighlightTexture:Hide()
  row.SelectedTexture = row:CreateTexture(nil, "ARTWORK")
  row.SelectedTexture:Hide()

  if useNavButtons then
    row.SelectedTexture:SetBlendMode("ADD")
  else
    -- Plain fallback if this client lacks the AH navigation atlases.
    row.SelectedTexture:SetAllPoints()
    row.SelectedTexture:SetTexture("Interface\\QuestFrame\\UI-QuestLogTitleHighlight")
    row.SelectedTexture:SetBlendMode("ADD")
    row.HighlightTexture:SetAllPoints()
    row.HighlightTexture:SetTexture("Interface\\Buttons\\UI-Listbox-Highlight2")
    row.HighlightTexture:SetBlendMode("ADD")
    row.HighlightTexture:SetVertexColor(1, 1, 1, 0.25)
  end

  row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  row.Text:SetPoint("RIGHT", -4, 0)
  row.Text:SetJustifyH("LEFT")
  row.Text:SetWordWrap(false)

  row:SetScript("OnClick", OnRowClick)
  row:SetScript("OnMouseDown", function(self) self.Text:AdjustPointsOffset(1, -1) end)
  row:SetScript("OnMouseUp", function(self) self.Text:AdjustPointsOffset(-1, 1) end)
  row:SetScript("OnEnter", function(self)
    self.HighlightTexture:Show()
    if self.data.kind == "enchant" then
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:SetSpellByID(self.data.enchant.spellID)
      GameTooltip:Show()
    end
  end)
  row:SetScript("OnLeave", function(self)
    self.HighlightTexture:Hide()
    GameTooltip_Hide()
  end)
end

local function InitRow(row, data)
  if not row.Text then BuildRow(row) end
  row.data = data
  -- Button art is taller than the row and its bottom shadow reaches into the
  -- next row. Draw each row above the one before it (as Blizzard's list
  -- does), otherwise recycled rows can end up under that shadow.
  row:SetFrameLevel(row:GetParent():GetFrameLevel() + data.index)
  row:SetHeight(RowHeight(data.style))
  StyleRow(row, data.style)
  row.Text:SetText(data.text)
  if data.kind == "slot" then
    row.SelectedTexture:SetShown(data.open)
  else
    row.SelectedTexture:SetShown(data.enchant == ns.selected)
  end
end

---------------------------------------------------------------------------
-- Panel
---------------------------------------------------------------------------
function ns.CreatePanel()
  useNavButtons = HasAtlas("auctionhouse-nav-button")
  useRowAtlases = HasAtlas("auctionhouse-ui-row-highlight") and HasAtlas("auctionhouse-ui-row-select")

  local panel = CreateFrame("Frame", "EnchantCostFrame", AuctionHouseFrame)
  ns.panel = panel
  panel:SetPoint("TOPLEFT", 4, -30)
  panel:SetPoint("BOTTOMRIGHT", -4, 28)
  panel:Hide()

  -- Top bar: search + view toggle
  local search = CreateFrame("EditBox", "EnchantCostSearchBox", panel, "SearchBoxTemplate")
  search:SetSize(150, 20)
  search:SetPoint("TOPLEFT", 72, -6) -- clear of the frame's portrait
  search:SetAutoFocus(false)
  search:HookScript("OnTextChanged", function(self)
    ns.searchText = self:GetText()
    ns.RefreshList()
  end)
  ns.searchBox = search

  local dd = CreateViewDropdown(panel)
  if dd.isLegacy then
    dd:SetPoint("LEFT", search, "RIGHT", -8, -2)
  else
    dd:SetPoint("LEFT", search, "RIGHT", 8, 0)
  end

  -- Left: enchant list
  local listInset = ns.CreateAHBackground(panel, "auctionhouse-background-categories")
  listInset:SetPoint("TOPLEFT", 0, -32)
  listInset:SetPoint("BOTTOMLEFT", 0, 0)
  listInset:SetWidth(LIST_WIDTH)
  ns.listInset = listInset

  local scrollBox = CreateFrame("Frame", nil, listInset, "WowScrollBoxList")
  scrollBox:SetPoint("TOPLEFT", 3, -6)
  scrollBox:SetPoint("BOTTOMRIGHT", -25, 2)
  local scrollBar = CreateFrame("EventFrame", nil, listInset, "MinimalScrollBar")
  scrollBar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", 6, 0)
  scrollBar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", 6, 4)

  local view = CreateScrollBoxListLinearView()
  variableHeights = view.SetElementExtentCalculator ~= nil
  if variableHeights then
    view:SetElementExtentCalculator(function(_, data)
      return RowHeight(data.style)
    end)
  else
    view:SetElementExtent(ROW_HEIGHT)
  end
  view:SetElementInitializer("Button", InitRow)
  view:SetPadding(0, 0, 3, 0, 0)
  ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)
  ns.scrollBox = scrollBox

  -- Right: details
  ns.CreateDetail(panel, listInset)

  panel:SetScript("OnShow", function()
    if ns.selected then
      EnchantCostDB.expanded[ns.selected.slot] = true
    end
    ns.RefreshList()
    if ns.selected then
      ns.Scanner:QueueEnchant(ns.selected, false)
      ScrollToSelected()
    end
    ns.FireUpdate()
  end)

  ns.RefreshList()
end
