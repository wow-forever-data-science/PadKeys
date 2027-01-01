-- A faint copy of the wheels that follows the mouse: each configured page
-- as a ring of small icons around the cursor (Config.lua, `ghost`; by
-- default the G wheel inside, its consumables outside when G has its
-- outer ring, ring.main_outer). The G ring sits
-- exactly where the G wheel's icons will when you press G there, so a
-- glance tells you which way to flick. A lit segment (Lights.lua) shows
-- at full strength with a white frame in a dark edge; the rest stay faint, or with
-- show = "lit" (the default) don't show at all.
--
-- A rule may give its frame a colour and a pulse (Lights.lua,
-- ns.light_style): the pet heal pulses red.
--
-- In "lit" mode the copy is always up and each icon's alpha is its light:
-- a health or mana light is a secret alpha, which SetAlpha takes, so a
-- low-health potion shows by itself in combat too. A lit icon shows
-- whether or not it is on cooldown: then greyed, with a dark swipe and
-- the seconds left (a duration object, or numbers the widget may refuse
-- in combat, as on the wheel).
--
-- It only draws: no mouse, nothing secure. It hides while you turn with
-- the mouse (the cursor is hidden then) and while a wheel is open.

local ns = PadKeys
local config = ns.config.radial
local c = config.ghost
if not (c and c.enabled) then
  return
end

local frame = CreateFrame("Frame", "PadKeysGhost", UIParent)
frame:SetFrameStrata("DIALOG")
frame:SetSize(1, 1)
frame:EnableMouse(false)
frame:SetAlpha(0)

-- rings[r] = { page = "actions", icons = { [i] = { holder, icon, frame } } }
local rings = {}
local WHITE = { 1, 1, 1 }

local function make_icon(radius_scale, index)
  local x, y, size = ns.wheel_icon_place(index)
  size = size * (c.icon_scale or 0.8)
  local holder = CreateFrame("Frame", nil, frame)
  holder:SetSize(size, size)
  holder:SetPoint("CENTER", frame, "CENTER", x * radius_scale, y * radius_scale)
  holder:SetFrameLevel(frame:GetFrameLevel() + 2)
  -- The frame of a lit icon, behind it, on a frame of its own: the
  -- texture's alpha is the light (maybe secret), the frame's the pulse.
  -- A texture's colour is set before its alpha: setting the colour sets
  -- the alpha too. A dark edge around the frame keeps it apart from a
  -- light background (the map) and from other icons (the bags).
  local glow_frame = CreateFrame("Frame", nil, frame)
  glow_frame:SetAllPoints(holder)
  glow_frame:SetFrameLevel(frame:GetFrameLevel() + 1)
  local edge = glow_frame:CreateTexture(nil, "BACKGROUND", nil, -1)
  local e = c.edge or 2
  edge:SetPoint("TOPLEFT", -2 - e, 2 + e)
  edge:SetPoint("BOTTOMRIGHT", 2 + e, -2 - e)
  edge:SetColorTexture(0, 0, 0, 1)
  edge:SetAlpha(0)
  if c.rounded ~= false then
    ns.round(glow_frame, edge, -2 - e)
  end
  local glow = glow_frame:CreateTexture(nil, "BACKGROUND")
  glow:SetPoint("TOPLEFT", -2, 2)
  glow:SetPoint("BOTTOMRIGHT", 2, -2)
  glow:SetColorTexture(1, 1, 1, 1)
  glow:SetAlpha(0)
  if c.rounded ~= false then
    ns.round(glow_frame, glow, -2)
  end
  local icon = holder:CreateTexture(nil, "ARTWORK")
  ns.fit_icon(holder, icon)
  if c.rounded ~= false then
    ns.round(holder, icon, 1)
  end
  ns.icon(icon)
  local cooldown = CreateFrame("Cooldown", nil, holder, "CooldownFrameTemplate")
  cooldown:SetPoint("TOPLEFT", 1, -1)
  cooldown:SetPoint("BOTTOMRIGHT", -1, 1)
  cooldown:SetDrawEdge(false)
  cooldown:SetDrawBling(false)
  cooldown:SetSwipeColor(0, 0, 0, 0.6)
  cooldown:SetHideCountdownNumbers(false)
  local countdown = cooldown.GetCountdownFontString and
    cooldown:GetCountdownFontString()
  if countdown then
    ns.style(countdown, c.countdown_size or 11, nil, true)
  end
  return { holder = holder, icon = icon, glow = glow, edge = edge,
           glow_frame = glow_frame, cooldown = cooldown }
end

-- A duration object, { start, duration } or nil, as Wheel.lua takes it.
local function set_cooldown(cooldown, duration, cooling)
  if not cooling then
    cooldown:Clear()
  elseif type(duration) == "table" then
    if not pcall(cooldown.SetCooldown, cooldown, duration[1], duration[2]) then
      cooldown:Clear()
    end
  elseif duration then
    cooldown:SetCooldownFromDurationObject(duration)
  else
    cooldown:Clear()
  end
end

-- The consumables ring only with G's outer ring on (ring.main_outer):
-- without it, Bars 6 and 7 hold the same potions, and they lit twice.
local pages = {}
for _, page in ipairs(c.rings or { "actions" }) do
  if page ~= "items" or config.ring.main_outer then
    pages[#pages + 1] = page
  end
end

for r, page in ipairs(pages) do
  local ring = { page = page, icons = {} }
  local radius_scale = 1 + (r - 1) * ((c.spacing or config.outer_spacing or 1.6) - 1)
  for i = 1, ns.wheel_segments do
    ring.icons[i] = make_icon(radius_scale, i)
  end
  rings[r] = ring
end

-- --- What to show -----------------------------------------------------------

local function in_combat()
  return InCombatLockdown() or UnitAffectingCombat("player")
end

local function any_lit()
  for _, ring in ipairs(rings) do
    if ns.page_lit and ns.page_lit(ring.page) then
      return true
    end
  end
  return false
end

-- "lit": always up, only lit icons visible; "combat": in combat, and out
-- of it while a slice is lit; "always".
local function wanted()
  if IsMouselooking and IsMouselooking() then
    return false
  end
  if ns.ring_wheel and ns.ring_wheel:is_open() then
    return false
  end
  local mode = c.show or "lit"
  if mode == "always" or mode == "lit" then
    return true
  elseif mode == "combat" and in_combat() then
    return true
  end
  return any_lit()
end

local function update_icons()
  local idle = (c.show or "lit") == "lit" and 0 or (c.idle_alpha or 0.25)
  for _, ring in ipairs(rings) do
    local entries = ns.ring_entries and ns.ring_entries(ring.page) or {}
    for i, item in ipairs(ring.icons) do
      local entry = entries[i]
      if entry and type(entry.icon) ~= "string" then
        item.icon:SetTexture(entry.icon)
        local v = entry.tint or 1
        item.icon:SetVertexColor(v, v, v)
        item.icon:SetDesaturated(entry.cooling or ns.config.theme.grey_icons or false)
        item.icon:SetAlpha(ns.light_alpha(ring.page, i, idle, 1))
        local color, pulse = ns.light_style(ring.page, i)
        color = color or WHITE
        item.glow:SetVertexColor(color[1], color[2], color[3])
        item.glow:SetAlpha(ns.light_alpha(ring.page, i, 0, 0.9))
        item.edge:SetAlpha(ns.light_alpha(ring.page, i, 0, c.edge_alpha or 0.85))
        item.pulse = pulse and true or false
        if not item.pulse then
          item.glow_frame:SetAlpha(1)
        end
        set_cooldown(item.cooldown, entry.cooldown, entry.cooling)
        item.cooldown:SetAlpha(ns.light_alpha(ring.page, i, idle, 1))
        item.holder:Show()
        item.glow_frame:Show()
      else
        item.holder:Hide()
        item.glow_frame:Hide()
      end
    end
  end
end

-- --- Driver -----------------------------------------------------------------

-- A pulsing frame (a rule's pulse) fades its own frame up and down; the
-- texture's alpha stays the light, which may be secret.
local PULSE_PERIOD = c.pulse or 0.7
local function pulse_frames()
  local v = 0.55 + 0.45 * math.sin(GetTime() * 2 * math.pi / PULSE_PERIOD)
  for _, ring in ipairs(rings) do
    for _, item in ipairs(ring.icons) do
      if item.pulse then
        item.glow_frame:SetAlpha(v)
      end
    end
  end
end

local shown = false
local since_icons = 1
local fade_speed = 1 / (c.fade or 0.2)

frame:SetScript("OnUpdate", function(self, elapsed)
  local x, y = GetCursorPosition()
  local scale = UIParent:GetEffectiveScale()
  self:ClearAllPoints()
  self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / scale, y / scale)

  since_icons = since_icons + elapsed
  if since_icons >= 0.1 then
    since_icons = 0
    shown = wanted()
    if shown then
      update_icons()
    end
  end

  if shown then
    pulse_frames()
  end

  local target = shown and (c.alpha or 1) or 0
  local a = self:GetAlpha()
  if a ~= target then
    local step = elapsed * fade_speed
    a = target > a and math.min(target, a + step) or math.max(target, a - step)
    self:SetAlpha(a)
  end
end)
