-- The auction house: the cursor lands on the search box when the window
-- opens (F or Space to type), and on Search once you stop typing (Enter
-- searches, Escape doesn't), so F searches again. On Max when the sell
-- tab opens or an item is put up for sale, so F sells the whole stack and
-- the cursor moves on to Create Auction; on Create Auction when Max is
-- greyed out (autoFocus in Config.lua). Blizzard switches tabs with SetDisplayMode,
-- not by opening the window again, so the cursor follows each switch.
-- On the sell tab the all key (Cmd+F) creates the auction; while typing in
-- the search box it searches.
--
-- Buying, one press per step: F on a search result opens it.
-- * Stackable goods (commodities): the caret goes into the quantity box;
--   type the number, Enter puts the cursor on Buy, F opens Blizzard's
--   confirm dialog and the cursor lands on Buy Now once the price is in;
--   F buys. Cmd+F while typing presses Buy, as Enter then F does.
-- * Other items: the cursor lands on the cheapest auction; F picks it and
--   the cursor moves to Buyout; F asks to confirm (Accept), F buys.
-- Cmd+F presses Buy, Buy Now or Buyout where F would on the next step;
-- each purchase still needs its own press on Buy Now or Accept.

local ns = PadKeys

-- Pages the cursor follows; other tabs (your auctions, bids) keep it.
local function followed(mode)
  local modes = AuctionHouseFrameDisplayMode
  return mode == modes.Buy or mode == modes.ItemSell or
    mode == modes.CommoditiesSell
end

local function enabled(button)
  return button and button:IsVisible() and button:IsEnabled()
end

-- The commodity page's quantity box, its Buy button, and Buy Now / Okay
-- in Blizzard's confirm dialog.
local function quantity_box()
  local display = AuctionHouseFrame.CommoditiesBuyFrame.BuyDisplay
  return display.QuantityInput.InputBox, display.BuyButton
end

-- The caret in the quantity box with its number selected, so typing
-- replaces the 1 Blizzard puts there.
local function type_quantity()
  local box = quantity_box()
  if box:IsVisible() then
    ns.cursor_type(box)
    box:HighlightText()
  end
end

-- The cheapest auction of an item: the list's first row, nil while the
-- list is empty (Blizzard's FindElementData errors before it has data).
local function first_auction()
  local list = AuctionHouseFrame.ItemBuyFrame.ItemList.ScrollBox
  if not (list and list:HasDataProvider() and
          list:GetDataProviderSize() > 0) then
    return nil
  end
  local data = list:FindElementData(1)
  return data and list:FindFrame(data)
end

-- Items: the cursor on the cheapest auction once the list fills, unless
-- it is in the list or on Buyout already; picking one moves it on to
-- Buyout.
local function land_on_cheapest()
  local items = AuctionHouseFrame.ItemBuyFrame
  local buyout = items.BuyoutFrame.BuyoutButton
  local current = ns.cursor_current()
  if not (current and items:IsVisible()) or
    (current == buyout and enabled(buyout)) then
    return
  end
  local parent = current:GetParent()
  while parent and parent ~= items.ItemList do
    parent = parent:GetParent()
  end
  local row = not parent and first_auction()
  if row then
    ns.cursor_select(row)
  end
end

local owner = CreateFrame("Frame", "PadKeysAuctionsOwner", UIParent)
owner:RegisterEvent("ADDON_LOADED")
owner:SetScript("OnEvent", function(_, _, addon)
  if addon ~= "Blizzard_AuctionHouseUI" then
    return
  end
  -- A search can set the Buy page again; only a switch to it takes the
  -- cursor, so it stays on Search.
  local last
  hooksecurefunc(AuctionHouseFrame, "SetDisplayMode", function(self)
    local mode = self:GetDisplayMode()
    local again = mode == last and mode == AuctionHouseFrameDisplayMode.Buy
    last = mode
    if not ns.cursor_current() or again then
      return
    end
    if followed(mode) then
      ns.cursor_take(self)
    elseif mode == AuctionHouseFrameDisplayMode.CommoditiesBuy then
      C_Timer.After(0.05, type_quantity)
    elseif mode == AuctionHouseFrameDisplayMode.ItemBuy then
      C_Timer.After(0.05, land_on_cheapest)
    end
  end)
  AuctionHouseFrame:HookScript("OnHide", function()
    last = nil
  end)

  -- Leaving the search box puts the cursor on Search. Without this it
  -- stayed on the box, and moving right landed on the box's clear button.
  local bar = AuctionHouseFrame.SearchBar
  bar.SearchBox:HookScript("OnEditFocusLost", function()
    if ns.cursor_current() then
      ns.cursor_select(bar.SearchButton)
    end
  end)

  -- Max pressed: on to Create Auction, as Max is now greyed out.
  for _, sell in ipairs({ AuctionHouseFrame.ItemSellFrame,
                          AuctionHouseFrame.CommoditiesSellFrame }) do
    local max = sell and sell.QuantityInput and sell.QuantityInput.MaxButton
    if max then
      max:HookScript("OnClick", function()
        if ns.cursor_current() and sell.PostButton:IsEnabled() then
          ns.cursor_select(sell.PostButton)
        end
      end)
    end
  end

  -- Commodities: leaving the quantity box (Enter) puts the cursor on Buy.
  local box, buy = quantity_box()
  box:HookScript("OnEditFocusLost", function()
    if ns.cursor_current() and enabled(buy) then
      ns.cursor_select(buy)
    end
  end)
  box:HookScript("OnKeyDown", function(self, key)
    if tContains(ns.config.cursor.keys.all, ns.cursor_held_chord(key)) then
      self:ClearFocus()
      if enabled(buy) then
        buy:Click()
      end
    end
  end)

  -- The confirm dialog: the cursor on Buy Now once the price is in (it is
  -- greyed out until then), or on Okay if the price is gone. Closed (bought
  -- or cancelled): back on the quantity box, F to type the next number.
  local dialog = AuctionHouseFrame.BuyDialog
  hooksecurefunc(dialog, "SetState", function(self)
    if not ns.cursor_current() then
      return
    end
    if enabled(self.BuyNowButton) then
      ns.cursor_select(self.BuyNowButton)
    elseif enabled(self.OkayButton) then
      ns.cursor_select(self.OkayButton)
    end
  end)
  dialog:HookScript("OnHide", function()
    if ns.cursor_current() and box:IsVisible() then
      ns.cursor_select(box)
    end
  end)

  local items = AuctionHouseFrame.ItemBuyFrame
  local buyout = items.BuyoutFrame.BuyoutButton
  local watcher = CreateFrame("Frame")
  watcher:RegisterEvent("ITEM_SEARCH_RESULTS_UPDATED")
  watcher:SetScript("OnEvent", function()
    C_Timer.After(0.05, land_on_cheapest)
  end)
  hooksecurefunc(items, "SetAuction", function(_, auction_id)
    if auction_id and ns.cursor_current() and enabled(buyout) then
      ns.cursor_select(buyout)
    end
  end)

  -- The all key (Cmd+F) while typing in the search box: search, as Enter
  -- does. The box takes every key before the bindings, so it checks itself.
  bar.SearchBox:HookScript("OnKeyDown", function(self, key)
    if tContains(ns.config.cursor.keys.all, ns.cursor_held_chord(key)) then
      self:ClearFocus()
      bar.SearchButton:Click()
    end
  end)
end)

-- The all key (Cmd+F): Buy Now in the confirm dialog, else Create
-- Auction on the sell tab, Buy on a commodity, or Buyout of the picked
-- auction, as their buttons do. Each is greyed out until it can be used.
ns.cursor_on_all(function()
  local ah = AuctionHouseFrame
  if not (ah and ah:IsVisible()) then
    return false
  end
  for _, button in ipairs({
    ah.BuyDialog.BuyNowButton,
    ah.ItemSellFrame.PostButton,
    ah.CommoditiesSellFrame.PostButton,
    ah.CommoditiesBuyFrame.BuyDisplay.BuyButton,
    ah.ItemBuyFrame.BuyoutFrame.BuyoutButton,
  }) do
    if enabled(button) then
      button:Click()
      return true
    end
  end
  return false
end)
