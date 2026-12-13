-- Fades Blizzard's bars out until you need them. Edit Mode can hide most
-- action bars, but not Action Bar 1, the micro menu or the bags, and a
-- hidden bar doesn't come back on mouseover. This keeps every bar shown
-- (set them to "Always" in Edit Mode) and only changes its alpha: a group
-- fades in while the mouse is over one of its frames, while you drag a
-- spell, item or macro, and in Edit Mode. A group can also show by itself
-- (Config.lua): while a condition holds (show_when: in combat, with a
-- target, health or mana not full, ...) or for a few seconds after a game
-- event (flash_on: experience gained, loot in the bags). Holding the
-- show-all key (\ in Config.lua) shows every group until it is let go,
-- with your experience written on the XP bar (xp_text).
--
-- Current health and power are secret values, in and out of combat, and
-- no plain "is full" flag exists. So not_full and group_hurt never read
-- them: they watch the events instead (UNIT_HEALTH, UNIT_POWER_UPDATE,
-- whose payload is plain). Health or mana that changed in the last few
-- seconds isn't full yet: regeneration, eating and drinking tick every
-- 2-3 seconds until it is, then the events stop. Out of combat only; in
-- combat those groups rely on "combat".
--
-- Nothing here is secure, and it never shows, hides or moves a Blizzard
-- frame: alpha is all it sets, so it works in combat and the keys keep
-- pressing the buttons as before. It reads the bars' own fields
-- (commandNamePrefix, numButtons) and your live key bindings for the
-- labels.

local ns = PadKeys
local c = ns.config.fade

BINDING_HEADER_PADKEYS_FADE = "PadKeys: fade"
_G["BINDING_NAME_CLICK PadKeysFadeAll:LeftButton"] = "Show all faded frames (hold)"

local HOVER_INTERVAL = 0.05

-- Older names for the same frames.
local ALIASES = { MainActionBar = "MainMenuBar" }

local BAR_NAMES = {
  MainActionBar = "Bar 1", MainMenuBar = "Bar 1",
  MultiBarBottomLeft = "Bar 2", MultiBarBottomRight = "Bar 3",
  MultiBarRight = "Bar 4", MultiBarLeft = "Bar 5",
  MultiBar5 = "Bar 6", MultiBar6 = "Bar 7", MultiBar7 = "Bar 8",
  PetActionBar = "Pet bar", StanceBar = "Stance bar",
}

-- PadKeys_Radial's wheels that show Action Bars 6, 7 and 8 (slots 145,
-- 157 and 169), the first one bound, with a note: G opens Action Bar 6 in
-- combat and Action Bar 7 out of it (main_pick's default).
local WHEELS = {
  MultiBar5 = { { "CLICK PadKeysRing:main", " \194\183 combat" },
                { "CLICK PadKeysRing:actions" } },
  MultiBar6 = { { "CLICK PadKeysRing:main", " \194\183 rest" },
                { "CLICK PadKeysRing:extra" } },
  MultiBar7 = { { "CLICK PadKeysRing:third" } },
}

-- What can be dropped on an action button.
local DRAGGABLE = {
  spell = true, item = true, macro = true, petaction = true, mount = true,
  companion = true, flyout = true, equipmentset = true, battlepet = true,
}

local IS_MAC = IsMacClient and IsMacClient()
local MOD_NAMES = {
  ALT = IS_MAC and "Option" or "Alt", CTRL = "Ctrl", SHIFT = "Shift",
  META = "Cmd",
}

-- --- Labels ---------------------------------------------------------------

-- "META-SHIFT" -> "Cmd+Shift"; "" -> "No modifier".
local function mod_name(mods)
  if mods == "" then
    return "No modifier"
  end
  local names = {}
  for m in mods:gmatch("[^%-]+") do
    names[#names + 1] = MOD_NAMES[m] or m
  end
  return table.concat(names, "+")
end

-- {1, 2, 3, 4, 6} -> "1-4, 6" (with an en dash).
local function ranges(slots)
  table.sort(slots)
  local parts, first, last = {}, nil, nil
  for _, s in ipairs(slots) do
    if last and s == last + 1 then
      last = s
    else
      if first then
        parts[#parts + 1] = first == last and first or (first .. "\226\128\147" .. last)
      end
      first, last = s, s
    end
  end
  if first then
    parts[#parts + 1] = first == last and first or (first .. "\226\128\147" .. last)
  end
  return table.concat(parts, ", ")
end

-- Only PadKeys' eight action keys count: a modifier name says which layer
-- of 1 2 3 4 Q E R T fires the bar. Other keys (Blizzard's 9 0 - = on Bar
-- 1, Ctrl+F1 on the stance bar) are left out.
local FACE = {}
for _, key in ipairs(ns.config.face_keys) do
  FACE[key] = true
end

-- Which modifier layers press this bar's buttons, from the live bindings:
-- "Cmd", "Ctrl · slots 1-4", "G wheel". nil when nothing is bound.
local function keys_for(frame, name)
  local parts = {}
  local prefix = frame.commandNamePrefix
  if prefix then
    local order, slots = {}, {}
    for i = 1, frame.numButtons or 12 do
      local keys = { GetBindingKey(prefix .. "BUTTON" .. i) }
      for _, key in ipairs(keys) do
        local mods, base = key:match("^(.+)%-(.+)$")
        mods, base = mods or "", base or key
        if FACE[base] then
          if not slots[mods] then
            slots[mods] = {}
            order[#order + 1] = mods
          end
          local list = slots[mods]
          if list[#list] ~= i then
            list[#list + 1] = i
          end
        end
      end
    end
    for _, mods in ipairs(order) do
      local list = slots[mods]
      -- All eight face keys (or more) from slot 1: just the layer.
      local whole = #list >= 8 and list[1] == 1 and list[#list] == #list
      parts[#parts + 1] = whole and mod_name(mods) or
        (mod_name(mods) .. " \194\183 slots " .. ranges(list))
    end
  end
  local wheel, note
  for _, entry in ipairs(WHEELS[name] or {}) do
    if not wheel then
      wheel, note = GetBindingKey(entry[1]), entry[2]
    end
  end
  if wheel then
    local mods, key = wheel:match("^(.+)%-(.+)$")
    parts[#parts + 1] = (mods and (mod_name(mods) .. "+" .. key) or wheel) ..
      " wheel" .. (note or "")
  end
  return #parts > 0 and table.concat(parts, ", ") or nil
end

local labels = {}

local function make_label(frame, name)
  local holder = CreateFrame("Frame", nil, UIParent)
  holder:SetFrameStrata("MEDIUM")
  holder:SetSize(1, 1)
  local text = ns.text(holder, c.label_size or 12, "white", "OVERLAY",
                       "GameFontHighlightSmall")
  holder.text = text
  holder.bar = frame
  holder.name = name
  holder:SetAlpha(0)
  return holder
end

-- Beside the bar, vertically centred, so it never covers a button: to
-- its right, or to its left when the screen ends first (a bar at the
-- right edge). Placed again only when the side changes.
local function place_label(label)
  local bar, gap = label.bar, c.label_gap or 6
  local right = bar:GetRight()
  local fits = not right or
    right + gap + label.text:GetStringWidth() <= UIParent:GetRight()
  local side = fits and "right" or "left"
  if label.side == side then
    return
  end
  label.side = side
  label:ClearAllPoints()
  label.text:ClearAllPoints()
  if fits then
    label:SetPoint("LEFT", bar, "RIGHT", gap, 0)
    label.text:SetPoint("LEFT")
    label.text:SetJustifyH("LEFT")
  else
    label:SetPoint("RIGHT", bar, "LEFT", -gap, 0)
    label.text:SetPoint("RIGHT")
    label.text:SetJustifyH("RIGHT")
  end
end

local function update_labels()
  for _, label in ipairs(labels) do
    local keys = keys_for(label.bar, label.name)
    -- The bar's name in grey, its key in white.
    label.text:SetText(ns.paint(BAR_NAMES[label.name], "light") ..
      (keys and "  " .. ns.paint(keys, "white") or ""))
  end
end

-- --- Groups ---------------------------------------------------------------

local groups = {}
-- flashes[event] = the groups that event shows for a moment.
local flashes = {}

local function resolve()
  wipe(groups)
  wipe(labels)
  wipe(flashes)
  for group_name, names in pairs(c.groups) do
    local group = { name = group_name, frames = {}, labels = {}, alpha = 1,
                    last_hover = 0, last_flash = -math.huge,
                    show_when = names.show_when, flash_for = names.flash_for or 3 }
    for _, event in ipairs(names.flash_on or {}) do
      flashes[event] = flashes[event] or {}
      table.insert(flashes[event], group)
    end
    for _, name in ipairs(names) do
      local frame = _G[name] or (ALIASES[name] and _G[ALIASES[name]])
      if frame and frame.SetAlpha then
        group.frames[#group.frames + 1] = frame
        if c.labels and BAR_NAMES[name] then
          local label = make_label(frame, name)
          group.labels[#group.labels + 1] = label
          labels[#labels + 1] = label
        end
      end
    end
    groups[#groups + 1] = group
  end
  update_labels()
end

local function hovered(group)
  local pad = c.padding or 0
  for _, frame in ipairs(group.frames) do
    if frame:IsVisible() and frame:IsMouseOver(pad, -pad, -pad, pad) then
      return true
    end
  end
  for _, label in ipairs(group.labels) do
    if label.text:IsVisible() and label:GetAlpha() > 0 and
       label.text:IsMouseOver(pad, -pad, -pad, pad) then
      return true
    end
  end
  return false
end

local function set_alpha(group, a)
  group.alpha = a
  for _, frame in ipairs(group.frames) do
    if math.abs(frame:GetAlpha() - a) > 0.001 then
      frame:SetAlpha(a)
    end
  end
  -- Labels fade from nothing, whatever the faded alpha of the bars.
  local faded = c.faded_alpha or 0
  local la = faded < 1 and (a - faded) / (1 - faded) or 1
  for _, label in ipairs(group.labels) do
    label:SetShown(label.bar:IsVisible())
    if la > 0 then
      place_label(label)
    end
    label:SetAlpha(la)
  end
end

-- --- Conditions -----------------------------------------------------------

local function is_secret(v)
  return issecretvalue and issecretvalue(v)
end

-- Seconds after a change that health or mana still counts as not full:
-- longer than the 2-3 seconds between regeneration ticks.
local CHANGE_WINDOW = 5

-- changed_at[unit] = when that unit's health (or the player's mana) last
-- changed.
local changed_at = {}
local MANA_TOKEN = "MANA"

local function on_change(_, event, unit, power)
  if event == "UNIT_POWER_UPDATE" and power ~= MANA_TOKEN then
    return
  end
  changed_at[unit] = GetTime()
end

-- RegisterUnitEvent takes two units per event, so a frame per pair.
local function watch(event, unit1, unit2)
  local f = CreateFrame("Frame")
  f:RegisterUnitEvent(event, unit1, unit2)
  f:SetScript("OnEvent", on_change)
end
watch("UNIT_HEALTH", "player")
watch("UNIT_POWER_UPDATE", "player")
watch("UNIT_HEALTH", "party1", "party2")
watch("UNIT_HEALTH", "party3", "party4")

local function in_combat()
  return InCombatLockdown() or UnitAffectingCombat("player")
end

-- Out of combat: unit's health (or the player's mana) changed a moment
-- ago, so it is still filling up (or just dropped).
local function not_full(unit)
  if in_combat() or not UnitExists(unit) or UnitIsDeadOrGhost(unit) then
    return false
  end
  local at = changed_at[unit]
  return at ~= nil and GetTime() - at < CHANGE_WINDOW
end

local function group_hurt()
  for i = 1, 4 do
    if not_full("party" .. i) then
      return true
    end
  end
  return false
end

local function talents()
  local points = UnitCharacterPoints and UnitCharacterPoints("player")
  return type(points) == "number" and not is_secret(points) and points > 0
end

-- A chat line being typed: the active chat edit box has the focus.
local function typing()
  local box = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
  return box ~= nil and box:HasFocus()
end

local CONDITIONS = {
  combat = in_combat,
  no_combat = function() return not in_combat() end,
  target = function() return UnitExists("target") end,
  pet = function() return UnitExists("pet") end,
  group = function() return IsInGroup() end,
  resting = function() return IsResting() end,
  not_resting = function() return not IsResting() end,
  mounted = function() return IsMounted() end,
  not_full = function() return not_full("player") end,
  group_hurt = group_hurt,
  talents = talents,
  typing = typing,
}

-- Each condition once per check, however many groups ask for it.
local checked = {}

local function condition(name)
  local v = checked[name]
  if v == nil then
    local f = CONDITIONS[name]
    v = f and f() and true or false
    checked[name] = v
  end
  return v
end

local function wanted(group)
  for _, name in ipairs(group.show_when or {}) do
    if condition(name) then
      return true
    end
  end
  return false
end

local function editing()
  return EditModeManagerFrame and EditModeManagerFrame.IsEditModeActive and
         EditModeManagerFrame:IsEditModeActive()
end

local function dragging()
  local kind = GetCursorInfo()
  return kind and DRAGGABLE[kind] or false
end

-- --- Driver ---------------------------------------------------------------

local driver = CreateFrame("Frame")
local since_hover_check = HOVER_INTERVAL
local show = {}

-- Your experience, on the XP bar while the show-all key is held: our own
-- text, so Blizzard's bar is never touched.
local xp_holder = CreateFrame("Frame", nil, UIParent)
xp_holder:SetFrameStrata("HIGH")
xp_holder:SetSize(1, 1)
local xp_text = ns.text(xp_holder, c.xp_text_size or 12, "white")
xp_holder:Hide()

local function number(n)
  return BreakUpLargeNumbers and BreakUpLargeNumbers(n) or tostring(n)
end

local function show_xp()
  local bar = MainStatusTrackingBarContainer
  local max = UnitXPMax("player")
  if not (c.xp_text and bar and max and max > 0) or IsXPUserDisabled and IsXPUserDisabled() then
    return
  end
  local level = UnitLevel("player")
  local cap = GetMaxPlayerLevel and GetMaxPlayerLevel() or MAX_PLAYER_LEVEL
  if cap and level >= cap then
    return
  end
  local xp = UnitXP("player")
  local text = format("%s / %s (%d%%)", number(xp), number(max),
                      math.floor(xp / max * 100))
  local rested = GetXPExhaustion and GetXPExhaustion()
  if rested and rested > 0 then
    text = text .. ns.paint(format("  rested %s", number(rested)), "light")
  end
  xp_text:SetText(text)
  xp_holder:ClearAllPoints()
  xp_holder:SetPoint("CENTER", bar, "CENTER")
  xp_text:SetPoint("CENTER", xp_holder)
  xp_holder:Show()
end

-- The show-all key acts on press and release.
local held = false
local show_all = CreateFrame("Button", "PadKeysFadeAll", UIParent)
show_all:RegisterForClicks("AnyDown", "AnyUp")
show_all:SetScript("OnClick", function(_, _, down)
  held = down
  since_hover_check = HOVER_INTERVAL
  if down then
    pcall(show_xp)
  else
    xp_holder:Hide()
  end
end)

driver:SetScript("OnUpdate", function(_, elapsed)
  since_hover_check = since_hover_check + elapsed
  if since_hover_check >= HOVER_INTERVAL then
    since_hover_check = 0
    local now = GetTime()
    local all = held or ns.db.fade_off or editing()
    local drag = dragging()
    wipe(checked)
    for _, group in ipairs(groups) do
      if hovered(group) or wanted(group) then
        group.last_hover = now
      end
      show[group] = all or (drag and c.show_while_dragging and
                                c.show_while_dragging[group.name]) or
                    now - group.last_hover < (c.linger or 0) or
                    now - group.last_flash < group.flash_for
    end
  end

  local faded = c.faded_alpha or 0
  for _, group in ipairs(groups) do
    local target = show[group] and 1 or faded
    local a = group.alpha
    if a ~= target then
      local time = target > a and c.fade_in or c.fade_out
      local step = (time and time > 0) and elapsed * (1 - faded) / time or 1
      if target > a then
        a = math.min(target, a + step)
      else
        a = math.max(target, a - step)
      end
    end
    set_alpha(group, a)
  end
end)
driver:Hide()

-- Events that flash a group. The first seconds after a loading screen
-- are skipped: the game sends experience and reputation updates then.
local SETTLE = 5
local settled_at = math.huge
local flasher = CreateFrame("Frame")
flasher:SetScript("OnEvent", function(_, event)
  local now = GetTime()
  if now < settled_at then
    return
  end
  for _, group in ipairs(flashes[event] or {}) do
    group.last_flash = now
  end
end)

driver:RegisterEvent("PLAYER_LOGIN")
driver:RegisterEvent("PLAYER_ENTERING_WORLD")
driver:RegisterEvent("UPDATE_BINDINGS")
driver:SetScript("OnEvent", function(self, event)
  if event == "PLAYER_LOGIN" then
    resolve()
    for name in pairs(flashes) do
      pcall(flasher.RegisterEvent, flasher, name)
    end
    self:Show()
  elseif event == "PLAYER_ENTERING_WORLD" then
    settled_at = GetTime() + SETTLE
  else
    update_labels()
  end
end)

-- /padkeys fade: stop fading (to look at the bars), again to fade.
function ns.toggle_fade()
  ns.db.fade_off = not ns.db.fade_off or nil
  ns.say(ns.db.fade_off and "bars stay shown. /padkeys fade fades them again."
         or "bars fade until you need them (PadKeys_Fade/Config.lua).")
end
