-- Your totems above right of the pointer, over the tracked buffs
-- (Config.lua, readout.totems): one small icon per totem that is down,
-- side by side outside the swing ring, each draining with its time left and
-- the seconds on it. Gone when none are down. They join the tracked
-- buffs' line (beside_buffs): right after the last tracked buff showing,
-- on its bottom edge, or at the buffs' corner on the swing ring while
-- none shows. The buff icons' edges are read from their frames, plain
-- values.
--
-- The time comes as a duration object (GetTotemDuration) into a Cooldown
-- frame's SetCooldownFromDurationObject, the icon from GetTotemInfo into
-- SetTexture: both may be secret and neither is compared. Whether a slot
-- has a totem is GetTotemInfo's haveTotem; if the client hides it, the
-- slot shows while the duration object is accepted. A slot held with no
-- icon or no duration (a summon that never runs out) is left out. Nothing here is
-- secure, and nothing takes the mouse.
--
-- Their countdown is as big as the tracked buffs' (same_text): its size
-- is read from a tracked buff icon on each update, times the scales.
--
-- Your own buffs in totems.casts (Elune's Light) join the row after the
-- totems. Auras can't be read in combat, so each is timed from your own
-- cast (UNIT_SPELLCAST_SUCCEEDED, matched by name) for its listed
-- seconds; death clears them. Buffs never dim, like the tracked buffs:
-- their icons sit on a frame over the row that isn't handed to
-- ns.attend.

local ns = PadKeys
local c = ns.config.readout
local t = c.totems
local readout = PadKeysReadout
if not (t and t.enabled and readout and GetTotemInfo) then
  return
end

local size = t.icon_size or 22
local gap = t.gap or 3
local slots = (GetNumTotemSlots and GetNumTotemSlots()) or 4

local function is_secret(v)
  return issecretvalue and issecretvalue(v)
end

local part = ns.readout_part("totems", "totems.enabled")
local row = CreateFrame("Frame", nil, part)
local point = t.point or "BOTTOMLEFT"
row:SetSize(1, size)
row:SetPoint(point, readout, "CENTER", t.x or 62, t.y or 96)
row:EnableMouse(false)
ns.attend(row) -- info: dims while the mouse moves (PadKeys Attention.lua)

-- The buffs' icons: over the row, following it, never dimmed.
local buff_row = CreateFrame("Frame", nil, part)
buff_row:SetAllPoints(row)
buff_row:EnableMouse(false)

local function make_icon(parent)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(size, size)
  ns.box(f, 0, c.rounded)
  f.icon = f:CreateTexture(nil, "ARTWORK")
  ns.fit_icon(f, f.icon)
  if c.rounded then
    ns.round(f, f.icon, 1)
  end
  ns.icon(f.icon)
  f.cooldown = CreateFrame("Cooldown", nil, f, "CooldownFrameTemplate")
  f.cooldown:SetPoint("TOPLEFT", 1, -1)
  f.cooldown:SetPoint("BOTTOMRIGHT", -1, 1)
  f.cooldown:SetDrawEdge(false)
  f.cooldown:SetDrawBling(false)
  f.cooldown:SetReverse(true)
  f.cooldown:SetSwipeColor(0, 0, 0, 0.6)
  f.cooldown:SetHideCountdownNumbers(not t.countdown)
  f.countdown = f.cooldown.GetCountdownFontString and
    f.cooldown:GetCountdownFontString()
  if f.countdown then
    ns.style(f.countdown, t.countdown_size or 11, nil, true)
  end
  f:Hide()
  return f
end

-- The tracked buffs' countdown size (PadKeys_Cooldowns buff_text_scale),
-- in this row's scale, read from one of their icons; nil while the
-- Cooldown Manager has handed out none. Font sizes and scales are plain.
local function buff_countdown_size()
  local viewer = BuffIconCooldownViewer
  if not viewer then
    return nil
  end
  for _, item in ipairs({ viewer:GetChildren() }) do
    local cooldown = item.GetCooldownFrame and item:GetCooldownFrame()
    local fs = cooldown and cooldown.GetCountdownFontString and
      cooldown:GetCountdownFontString()
    local font_size = fs and select(2, fs:GetFont())
    if font_size then
      return font_size * item:GetEffectiveScale() / row:GetEffectiveScale()
    end
  end
end

-- Every icon's countdown, as big as on the tracked buffs when same_text.
local text_size
local function size_text(all)
  local want = t.same_text and buff_countdown_size() or
               t.countdown_size or 11
  if math.abs(want - (text_size or 0)) < 0.5 then
    return
  end
  text_size = want
  for _, f in ipairs(all) do
    if f.countdown then
      ns.style(f.countdown, want, nil, true)
    end
  end
end

local icons = {}
for i = 1, slots do
  icons[i] = make_icon(row)
end

-- Own buffs: name -> { seconds, icon frame }; shown while running.
local casts = {}
for name, seconds in pairs(t.casts or {}) do
  casts[name] = { seconds = seconds, frame = make_icon(buff_row) }
end

local function update()
  local all = { unpack(icons) }
  for _, cast in pairs(casts) do
    all[#all + 1] = cast.frame
  end
  size_text(all)
  local shown = {}
  for slot = 1, slots do
    local f = icons[slot]
    local ok = pcall(function()
      local have, _, _, duration, icon = GetTotemInfo(slot)
      if not is_secret(have) and not have then
        error("no totem")
      end
      -- A slot held with no icon and no time (a hunter's summoned hawk:
      -- true, nil, start, 0, nil) would be an empty black box.
      if (not is_secret(icon) and not icon) or
         (not is_secret(duration) and duration == 0) then
        error("nothing to show")
      end
      f.icon:SetTexture(icon)
      f.cooldown:SetCooldownFromDurationObject(GetTotemDuration(slot))
    end)
    f:SetShown(ok)
    if ok then
      shown[#shown + 1] = f
    else
      f.cooldown:Clear()
    end
  end
  for _, cast in pairs(casts) do
    if cast.frame:IsShown() then
      shown[#shown + 1] = cast.frame
    end
  end
  -- In slot order (earth, fire, water, air), growing right from a LEFT
  -- point, left from a RIGHT one, else centred on it.
  local width = #shown * size + math.max(#shown - 1, 0) * gap
  local start = -width / 2
  if point:find("LEFT") then
    start = 0
  elseif point:find("RIGHT") then
    start = -width
  end
  for i, f in ipairs(shown) do
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", row, "TOPLEFT", start + (i - 1) * (size + gap), 0)
  end
end

-- The right and bottom edges of the tracked buff icons showing, around
-- the readout's centre in its scale; nil while none shows. An empty
-- Cooldown Manager viewer stays shown with its icons hidden.
local function buffs_edge(viewer)
  local right, bottom
  local s = viewer:GetEffectiveScale() / readout:GetEffectiveScale()
  local cx, cy = readout:GetCenter()
  for _, icon in ipairs({ viewer:GetChildren() }) do
    -- Alpha 0: a buff on your target (PadKeys_Cooldowns own_buffs_only).
    if icon:IsShown() and icon:GetAlpha() > 0 and icon:GetRight() then
      local r, b = icon:GetRight() * s - cx, icon:GetBottom() * s - cy
      right = math.max(right or r, r)
      bottom = math.min(bottom or b, b)
    end
  end
  return right, bottom
end

-- Right after the last tracked buff while one shows, else at x, y.
local viewer = c.buffs and t.beside_buffs and BuffIconCooldownViewer
local function place()
  local x, y = t.x or 62, t.y or 96
  if viewer and viewer:IsVisible() then
    local right, bottom = buffs_edge(viewer)
    if right then
      x, y = right + gap, bottom
    end
  end
  row:ClearAllPoints()
  row:SetPoint(point, readout, "CENTER", x, y)
end

-- Placed again while a totem shows: the tracked buffs come and go on
-- their own.
local PLACE_INTERVAL = 0.1
local since = 0
row:SetScript("OnUpdate", function(_, elapsed)
  since = since + elapsed
  if since >= PLACE_INTERVAL then
    since = 0
    pcall(place)
  end
end)

local function spell_name(id)
  local ok, name = pcall(C_Spell.GetSpellName, id)
  return ok and not is_secret(name) and name or nil
end

local function start_cast(id)
  local cast = casts[spell_name(id) or ""]
  if not cast then
    return
  end
  local f = cast.frame
  pcall(f.icon.SetTexture, f.icon, C_Spell.GetSpellTexture(id))
  f.cooldown:SetCooldown(GetTime(), cast.seconds)
  f:Show()
  update()
  ns.glow(f) -- the golden glow as it starts (Glow.lua)
end

local function clear_casts()
  for _, cast in pairs(casts) do
    cast.frame.cooldown:Clear()
    cast.frame:Hide()
  end
  update()
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_TOTEM_UPDATE", "PLAYER_ENTERING_WORLD" }) do
  pcall(events.RegisterEvent, events, event)
end
if next(casts) then
  pcall(events.RegisterUnitEvent, events, "UNIT_SPELLCAST_SUCCEEDED", "player")
  events:RegisterEvent("PLAYER_DEAD")
end
events:SetScript("OnEvent", function(_, event, _, _, id)
  if event == "UNIT_SPELLCAST_SUCCEEDED" then
    if not is_secret(id) then
      start_cast(id)
    end
  elseif event == "PLAYER_DEAD" then
    clear_casts()
  else
    update()
  end
end)

-- A totem that runs out may not send an event; its cooldown ending does.
for _, f in ipairs(icons) do
  f.cooldown:HookScript("OnCooldownDone", update)
end
for _, cast in pairs(casts) do
  cast.frame.cooldown:HookScript("OnCooldownDone", function()
    cast.frame:Hide()
    update()
  end)
end
