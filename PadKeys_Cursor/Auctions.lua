-- The auction house: the cursor lands on the search box when the window
-- opens (F or Space to type), and on Search once you stop typing (Enter
-- searches, Escape doesn't), so F searches again. On Max when the sell
-- tab opens or an item is put up for sale, so F sells the whole stack and
-- the cursor moves on to Create Auction; on Create Auction when Max is
-- greyed out (autoFocus in Config.lua). Blizzard switches tabs with SetDisplayMode,
-- not by opening the window again, so the cursor follows each switch.
-- On the sell tab the all key (Cmd+F) creates the auction; while typing in
-- the search box it searches.

local ns = PadKeys

-- Pages the cursor follows; other tabs (your auctions, bids) keep it.
local function followed(mode)
  local modes = AuctionHouseFrameDisplayMode
  return mode == modes.Buy or mode == modes.ItemSell or
    mode == modes.CommoditiesSell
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
    if ns.cursor_current() and followed(mode) and not again then
      ns.cursor_take(self)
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

  -- The all key (Cmd+F) while typing in the search box: search, as Enter
  -- does. The box takes every key before the bindings, so it checks itself.
  bar.SearchBox:HookScript("OnKeyDown", function(self, key)
    if tContains(ns.config.cursor.keys.all, ns.cursor_held_chord(key)) then
      self:ClearFocus()
      bar.SearchButton:Click()
    end
  end)
end)

-- The all key (Cmd+F) on the sell tab: Create Auction, as its button does.
-- The button is greyed out until an item and a price are set.
ns.cursor_on_all(function()
  local ah = AuctionHouseFrame
  if not (ah and ah:IsVisible()) then
    return false
  end
  for _, sell in ipairs({ ah.ItemSellFrame, ah.CommoditiesSellFrame }) do
    local button = sell and sell.PostButton
    if button and button:IsVisible() and button:IsEnabled() then
      button:Click()
      return true
    end
  end
  return false
end)
