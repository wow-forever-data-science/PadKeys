-- Fuzzy search in the bags, like / in vim. With the bags open (out of
-- combat), / opens a search line above them; as you type, the items that
-- don't match grey out and the UI cursor jumps to the best match. Matching
-- is fuzzy, as in fzf: the letters in order, not next to each other
-- ("mhp" finds Minor Healing Potion), and each space-separated word must
-- match ("pot heal"). Matches at word starts and runs of letters score
-- higher. An item's type also matches as written ("food", "cloth"), below
-- name matches.
--
-- While typing: Tab / Down / Ctrl+N next match, Shift+Tab / Up / Ctrl+P
-- previous, Enter keeps the matches and gives the keys back to the cursor
-- (F / Space uses the item), Escape or Backspace on an empty line clears
-- the search. After Enter, N / Shift+N step through the matches, as in vim.
--
-- Its keys are override bindings, only while the bags are open; combat
-- clears the search. The grey covers are our own frames over Blizzard's
-- item buttons, so nothing of Blizzard's is changed.

local ns = PadKeys

local BAG_ROOTS = { "ContainerFrameCombinedBags" }
for i = 1, 13 do
  BAG_ROOTS[#BAG_ROOTS + 1] = "ContainerFrame" .. i
end

local function config()
  return ns.config.bag_search or {}
end

local function open_roots()
  local out = {}
  for _, name in ipairs(BAG_ROOTS) do
    local frame = _G[name]
    if frame and frame:IsVisible() then
      out[#out + 1] = frame
    end
  end
  return out
end

-- Every item button in the open bags, filled or empty, in bag order.
local function item_buttons()
  local out, seen = {}, {}
  local mixin = ContainerFrameItemButtonMixin
  if not mixin then
    return out
  end
  local function walk(frame, depth)
    for _, child in ipairs({ frame:GetChildren() }) do
      if not child:IsForbidden() and child:IsVisible() then
        if child.GetBagID == mixin.GetBagID then
          if not seen[child] then
            seen[child] = true
            out[#out + 1] = child
          end
        elseif depth < 3 then
          walk(child, depth + 1)
        end
      end
    end
  end
  for _, root in ipairs(open_roots()) do
    walk(root, 0)
  end
  return out
end

local item_info_instant = (C_Item and C_Item.GetItemInfoInstant) or
                          GetItemInfoInstant

-- An item's name and type words, lower case; nil for an empty slot.
local function item_text(button)
  local bag, slot = button:GetBagID(), button:GetID()
  local info = bag and slot and C_Container.GetContainerItemInfo(bag, slot)
  if not (info and info.itemID) then
    return nil
  end
  local name = info.hyperlink and info.hyperlink:match("%[(.-)%]")
  if not name and C_Item and C_Item.GetItemNameByID then
    name = C_Item.GetItemNameByID(info.itemID)
  end
  local kind
  if config().types ~= false and item_info_instant then
    local _, item_type, sub_type = item_info_instant(info.itemID)
    kind = ((item_type or "") .. " " .. (sub_type or "")):lower()
  end
  return (name or ""):lower(), kind
end

local function is_word_char(byte)
  local c = string.char(byte)
  return c:match("%w") ~= nil
end

-- Score of term's letters found in order in text, starting at start.
local function score_from(term, text, start)
  local score, last, streak, qi = 0, nil, 0, 1
  local qc = term:byte(1)
  for ti = start, #text do
    if text:byte(ti) == qc then
      local points = 1
      if ti == 1 then
        points = points + 4
      elseif not is_word_char(text:byte(ti - 1)) then
        points = points + 3
      end
      if last and ti == last + 1 then
        streak = streak + 1
        points = points + 2 * streak
      else
        streak = 0
        if last then
          points = points - math.min(ti - last - 1, 4) * 0.5
        end
      end
      score, last, qi = score + points, ti, qi + 1
      if qi > #term then
        return score
      end
      qc = term:byte(qi)
    end
  end
end

-- Best score of term in text from any place its first letter is, or nil.
local function fuzzy(term, text)
  local best
  local first = term:sub(1, 1)
  local at = text:find(first, 1, true)
  while at do
    local score = score_from(term, text, at)
    if not score then
      break -- no later start can find all the letters either
    end
    if not best or score > best then
      best = score
    end
    at = text:find(first, at + 1, true)
  end
  return best
end

-- Every word of the query must match the name, else the type (lower).
local function match(terms, name, kind)
  local total = 0
  for _, term in ipairs(terms) do
    local score = fuzzy(term, name)
    -- Types match only as written ("pot", "food"); fuzzy letters spread
    -- over "consumable food & drink" would match almost anything.
    if not score and kind and kind:find(term, 1, true) then
      score = 0
    end
    if not score then
      return nil
    end
    total = total + score
  end
  return total - #name * 0.05 -- shorter names first
end

-- The search line: "/" and what you type, the match count on the right.
local box = CreateFrame("EditBox", "PadKeysBagSearch", UIParent,
                        "InputBoxTemplate")
box:SetAutoFocus(false)
box:SetFrameStrata("DIALOG")
box:SetHeight(20)
box:SetTextInsets(10, 60, 0, 0)
box:Hide()
local slash = box:CreateFontString(nil, "OVERLAY", "GameFontNormal")
slash:SetPoint("LEFT", box, "LEFT", 0, 0)
slash:SetText("/")
local count = box:CreateFontString(nil, "OVERLAY", "GameFontDisable")
count:SetPoint("RIGHT", box, "RIGHT", -6, 0)

local covers = {}
local matches, index = {}, 0
local closing = false

local function cover(button)
  local frame = covers[button]
  if not frame then
    frame = CreateFrame("Frame", nil, UIParent)
    local tex = frame:CreateTexture(nil, "OVERLAY")
    tex:SetAllPoints()
    frame.tex = tex
    covers[button] = frame
  end
  frame.tex:SetColorTexture(0, 0, 0, config().dim or 0.75)
  frame:SetFrameStrata(button:GetFrameStrata())
  frame:SetFrameLevel(button:GetFrameLevel() + 10)
  frame:ClearAllPoints()
  frame:SetAllPoints(button)
  frame:Show()
end

local function uncover_all()
  for _, frame in pairs(covers) do
    frame:Hide()
  end
end

local function show_count()
  if box:GetText() == "" then
    count:SetText("")
  elseif #matches == 0 then
    count:SetText("no match")
  else
    count:SetText(index .. "/" .. #matches)
  end
end

local function select_match(i)
  index = i
  local button = matches[i] and matches[i].button
  if button and button:IsVisible() then
    ns.cursor_select(button)
  end
  show_count()
end

local keys = CreateFrame("Frame", "PadKeysBagSearchKeys", UIParent)

-- Bind the keys: / while the bags are open, N / Shift+N while kept matches
-- are shown. Out of combat only.
local function rebind()
  if InCombatLockdown() then
    return
  end
  ClearOverrideBindings(keys)
  if #open_roots() == 0 then
    return
  end
  local cfg = config()
  for _, key in ipairs(cfg.open or { "/" }) do
    SetOverrideBindingClick(keys, true, key, "PadKeysBagSearchOpen")
  end
  if box:IsShown() and not box:HasFocus() and #matches > 0 then
    for _, key in ipairs(cfg.next or {}) do
      SetOverrideBindingClick(keys, true, key, "PadKeysBagSearchNext")
    end
    for _, key in ipairs(cfg.previous or {}) do
      SetOverrideBindingClick(keys, true, key, "PadKeysBagSearchPrev")
    end
  end
end

-- Match the query against the open bags. jump: put the cursor on the best
-- match; else keep it, and the count follows the cursor.
local function update(jump)
  uncover_all()
  matches = {}
  local terms = {}
  for word in box:GetText():lower():gmatch("%S+") do
    terms[#terms + 1] = word
  end
  if #terms == 0 then
    index = 0
    show_count()
    return
  end
  for order, button in ipairs(item_buttons()) do
    local name, kind = item_text(button)
    local score = name and match(terms, name, kind)
    if score then
      matches[#matches + 1] = { button = button, score = score, order = order }
    else
      cover(button)
    end
  end
  table.sort(matches, function(a, b)
    if a.score ~= b.score then
      return a.score > b.score
    end
    return a.order < b.order
  end)
  if jump then
    select_match(#matches > 0 and 1 or 0)
    return
  end
  local current = ns.cursor_current()
  index = math.min(index, #matches)
  for i, m in ipairs(matches) do
    if m.button == current then
      index = i
    end
  end
  show_count()
end

local function clear()
  if closing then
    return
  end
  closing = true
  box:ClearFocus()
  box:SetText("")
  box:Hide()
  matches, index = {}, 0
  uncover_all()
  closing = false
  rebind()
end

local function step(delta)
  if #matches > 0 then
    select_match((index - 1 + delta) % #matches + 1)
  end
end

local function open()
  if InCombatLockdown() then
    return
  end
  local roots = open_roots()
  if #roots == 0 then
    return
  end
  local root = roots[1] -- the combined bags if open, else the backpack
  box:ClearAllPoints()
  box:SetPoint("BOTTOMLEFT", root, "TOPLEFT", 8, 4)
  box:SetWidth(math.max(root:GetWidth() - 16, 160))
  box:SetText("")
  box:Show()
  box:SetFocus()
  update(false)
  rebind()
end

local function button(name, func)
  local b = CreateFrame("Button", name, UIParent)
  b:RegisterForClicks("AnyDown")
  b:SetScript("OnClick", func)
end
button("PadKeysBagSearchOpen", open)
button("PadKeysBagSearchNext", function() step(1) end)
button("PadKeysBagSearchPrev", function() step(-1) end)

box:SetScript("OnTextChanged", function(self)
  local text = self:GetText()
  -- The / that opened the line can arrive as a typed letter too.
  local stripped = text:gsub("^/+", "")
  if stripped ~= text then
    self:SetText(stripped)
    return
  end
  if not closing then
    update(true)
  end
end)
box:SetScript("OnEnterPressed", function(self)
  if #matches == 0 then
    clear()
    return
  end
  self:ClearFocus()
end)
box:SetScript("OnEscapePressed", clear)
box:SetScript("OnTabPressed", function()
  step(IsShiftKeyDown() and -1 or 1)
end)
box:SetScript("OnArrowPressed", function(_, key)
  if key == "UP" then
    step(-1)
  elseif key == "DOWN" then
    step(1)
  end
end)
box:SetScript("OnKeyDown", function(self, key)
  if key == "BACKSPACE" and self:GetText() == "" then
    clear()
  elseif IsControlKeyDown() and key == "N" then
    step(1)
  elseif IsControlKeyDown() and key == "P" then
    step(-1)
  end
end)
-- Enter, or a click elsewhere: keep the matches and bind N / Shift+N.
box:SetScript("OnEditFocusLost", function()
  if closing then
    return
  end
  if #matches == 0 then
    clear()
  else
    rebind()
  end
end)

-- Bind / when bags open; clear the search when the last one closes.
local function bags_changed()
  C_Timer.After(0, function()
    if #open_roots() == 0 then
      clear()
    else
      rebind()
    end
  end)
end
for _, name in ipairs(BAG_ROOTS) do
  local frame = _G[name]
  if frame and frame.HookScript then
    frame:HookScript("OnShow", bags_changed)
    frame:HookScript("OnHide", bags_changed)
  end
end

keys:RegisterEvent("BAG_UPDATE_DELAYED")
keys:RegisterEvent("PLAYER_REGEN_DISABLED")
keys:RegisterEvent("PLAYER_REGEN_ENABLED")
keys:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_REGEN_DISABLED" then
    -- Fires just before combat lockdown, so bindings can still be cleared.
    clear()
    ClearOverrideBindings(keys)
  elseif event == "PLAYER_REGEN_ENABLED" then
    rebind()
  elseif box:IsShown() and box:GetText() ~= "" then
    -- Looted, used or moved an item: match again, keep the cursor.
    C_Timer.After(0, function() update(false) end)
  end
end)
