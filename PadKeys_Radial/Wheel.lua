-- The wheel both radials draw: Blizzard's gamepad radial art (the atlases
-- of GamepadRadial, in Forever's Blizzard_Gamepad addon) at our scale, eight
-- segments, a title (radial.title), page dots, the picked segment's name below and an X
-- in the middle for exit.
-- It only draws and picks; Menu.lua and Ring.lua decide what the segments
-- are and what they do.
--
-- Picking: the direction of the mouse from where the wheel opened, once it
-- is further than the dead zone. Ring.lua's secure snippet picks with the
-- same rule (pick_index), so the highlight and the action agree.

local ns = PadKeys

local SEGMENT_COUNT = 8
local SEGMENT_ANGLE = 360 / SEGMENT_COUNT
-- Blizzard's geometry (GamepadRadial.lua/.xml), before our scale.
local HIGHLIGHT_DISTANCE = 150
local ATLAS_ICON_DISTANCE = 100
local TEXTURE_ICON_DISTANCE = 130
local ATLAS_ICON_SIZE = 57
local TEXTURE_ICON_SIZE = 38
-- The wheel art's size, if its atlas gives none.
local WHEEL_SIZE = 400

ns.wheel_segments = SEGMENT_COUNT

-- A wheel may have a second, outer ring of eight icons (segments 9-16,
-- same directions), further out by this factor; Ghost.lua uses the same.
local function outer_spacing()
  return ns.config.radial.outer_spacing or 1.6
end

-- How far the mouse has to go to pick from the outer ring: halfway
-- between the two rings, unless Config.lua sets outer_from.
function ns.wheel_outer_from()
  local config = ns.config.radial
  return config.outer_from or
    TEXTURE_ICON_DISTANCE * config.scale * (1 + outer_spacing()) / 2
end

-- Where segment `index`'s icon sits from the wheel's centre, and its size,
-- in screen units at the configured scale: Ghost.lua draws its faint copy
-- of a page with the same geometry, so its icons sit where the wheel's will.
function ns.wheel_icon_place(index)
  local config = ns.config.radial
  local radians = math.rad((index - 1) * SEGMENT_ANGLE)
  local distance = TEXTURE_ICON_DISTANCE * config.scale
  return distance * math.cos(radians), distance * math.sin(radians),
         TEXTURE_ICON_SIZE * (config.icon_scale or 1) * config.scale
end

-- Segment for an offset from the opening point, or nil inside the dead
-- zone. Segments go counter-clockwise from east, as in Blizzard's radial.
-- With outer_from, as far or further picks the outer ring (index + 8).
function ns.pick_index(dx, dy, dead_zone, outer_from)
  local d2 = dx * dx + dy * dy
  if d2 < dead_zone * dead_zone then
    return nil
  end
  local degrees = math.deg(math.atan2(dy, dx)) % 360
  local index = math.floor(degrees / SEGMENT_ANGLE + 0.5) % SEGMENT_COUNT + 1
  if outer_from and d2 >= outer_from * outer_from then
    index = index + SEGMENT_COUNT
  end
  return index
end

-- The cursor in UIParent units, the units of the dead zone.
local function cursor()
  local x, y = GetCursorPosition()
  local scale = UIParent:GetEffectiveScale()
  return x / scale, y / scale
end

local function is_outer(index)
  return index > SEGMENT_COUNT
end

local function polar(index, distance)
  if is_outer(index) then
    index = index - SEGMENT_COUNT
    distance = distance * outer_spacing()
  end
  local radians = math.rad((index - 1) * SEGMENT_ANGLE)
  return distance * math.cos(radians), distance * math.sin(radians)
end

-- Blizzard's highlight art points north; turn it towards the segment.
local function rotation(index)
  return math.rad((index - 1) * SEGMENT_ANGLE - 270)
end

local function play(sound)
  if SOUNDKIT[sound] then
    PlaySound(SOUNDKIT[sound])
  end
end

local Wheel = {}
Wheel.__index = Wheel

function ns.create_wheel(name)
  local w = setmetatable({}, Wheel)

  local frame = CreateFrame("Frame", name, UIParent)
  -- A strata over the readout and the lit copy at the mouse (DIALOG), so
  -- the open wheel covers them.
  frame:SetFrameStrata("FULLSCREEN_DIALOG")
  frame:SetSize(WHEEL_SIZE, WHEEL_SIZE)
  frame:SetClampedToScreen(true)
  frame:Hide()
  w.frame = frame

  -- The art lives on a scaled child; the text stays at its normal size.
  local art = CreateFrame("Frame", nil, frame)
  art:SetPoint("CENTER")
  local background = art:CreateTexture(nil, "ARTWORK", nil, 0)
  background:SetAtlas("gamepad-radial-menu-wheelbg", true)
  background:SetPoint("CENTER")
  local width, height = background:GetSize()
  if not (width and width > 0) then
    width, height = WHEEL_SIZE, WHEEL_SIZE
    background:SetSize(width, height)
  end
  art:SetSize(width, height)
  background:SetDesaturated(true)
  w.art = art
  w.background = background

  w.highlight = art:CreateTexture(nil, "ARTWORK", nil, 2)
  w.highlight:SetAtlas("gamepad-radial-menu-selected", true)
  w.highlight:Hide()

  w.segments = {}
  for i = 1, SEGMENT_COUNT do
    local disabled = art:CreateTexture(nil, "ARTWORK", nil, 1)
    disabled:SetAtlas("gamepad-radial-menu-disabled", true)
    disabled:SetPoint("CENTER", polar(i, HIGHLIGHT_DISTANCE))
    disabled:SetRotation(rotation(i))
    disabled:SetDesaturated(true)
    -- Lit (Lights.lua): the segment's shape in white, see-through.
    local lit = art:CreateTexture(nil, "ARTWORK", nil, 1)
    lit:SetAtlas("gamepad-radial-menu-selected", true)
    lit:SetPoint("CENTER", polar(i, HIGHLIGHT_DISTANCE))
    lit:SetRotation(rotation(i))
    lit:SetDesaturated(true)
    lit:SetAlpha(0)
    w.segments[i] = { icon = art:CreateTexture(nil, "OVERLAY"), disabled = disabled,
                      lit = lit }
  end
  -- The outer ring: no slice art of its own; a white square behind a lit
  -- icon, a dark one over a disabled icon, and its own highlight.
  for i = SEGMENT_COUNT + 1, 2 * SEGMENT_COUNT do
    local lit = art:CreateTexture(nil, "ARTWORK", nil, 3)
    lit:SetColorTexture(1, 1, 1, 0.8)
    lit:SetAlpha(0)
    local disabled = art:CreateTexture(nil, "OVERLAY", nil, 2)
    disabled:SetColorTexture(0, 0, 0, 0.55)
    w.segments[i] = { icon = art:CreateTexture(nil, "OVERLAY"), disabled = disabled,
                      lit = lit, outer = true }
  end
  w.outer_highlight = art:CreateTexture(nil, "ARTWORK", nil, 4)
  w.outer_highlight:SetColorTexture(1, 1, 1, 1)
  w.outer_highlight:Hide()

  -- Countdowns over the action icons: only the numbers, no swipe, edge or
  -- flash, as on the PadKeys bar. On the unscaled frame, so the numbers
  -- keep their size whatever the wheel's scale; set_entries places each
  -- on its icon.
  local countdown_size = ns.config.radial.countdown_size or 14
  for _, segment in ipairs(w.segments) do
    local cooldown = CreateFrame("Cooldown", nil, frame, "CooldownFrameTemplate")
    cooldown:SetFrameLevel(art:GetFrameLevel() + 2)
    cooldown:SetSize(40, 40)
    cooldown:SetDrawSwipe(false)
    cooldown:SetDrawEdge(false)
    cooldown:SetDrawBling(false)
    cooldown:SetHideCountdownNumbers(false)
    local countdown = cooldown.GetCountdownFontString and
      cooldown:GetCountdownFontString()
    if countdown then
      ns.style(countdown, countdown_size, nil, true)
    end
    segment.cooldown = cooldown
  end

  -- Stack counts (items, reagents) on each icon's lower right, above the
  -- countdowns; unscaled like them.
  local counts = CreateFrame("Frame", nil, frame)
  counts:SetAllPoints(frame)
  counts:SetFrameLevel(art:GetFrameLevel() + 3)
  local count_size = ns.config.radial.count_size or 14
  for _, segment in ipairs(w.segments) do
    segment.count = ns.text(counts, count_size, "white", "OVERLAY", "NumberFontNormal")
  end

  w.label = ns.text(frame, 13, "white", "OVERLAY", "GameFontHighlight")
  -- Under the wheel: the centre is too small for text at small scales.
  w.label:SetPoint("TOP", art, "BOTTOM", 0, -6)
  w.label:SetWidth(160)

  -- Exit: lit while letting go of the key would run nothing (back in the
  -- middle, or pointing at an empty segment).
  w.exit = ns.text(frame, 24, "white", "OVERLAY", "GameFontNormalHuge")
  w.exit:SetPoint("CENTER", art)
  w.exit:SetText("X")

  w.title = ns.text(frame, 16, "white", "OVERLAY", "GameFontNormalLarge")
  w.title:SetPoint("BOTTOM", art, "TOP", 0, 22)

  w.dots = {}
  for i = 1, 3 do
    local dot = frame:CreateTexture(nil, "OVERLAY")
    dot:SetSize(10, 10)
    dot:SetDesaturated(true)
    w.dots[i] = dot
  end
  w.dots[2]:SetPoint("TOP", w.title, "BOTTOM", 0, -6)
  w.dots[1]:SetPoint("RIGHT", w.dots[2], "LEFT", -4, 0)
  w.dots[3]:SetPoint("LEFT", w.dots[2], "RIGHT", 4, 0)

  w.previous_hint = ns.text(frame, 11, "light", "OVERLAY", "GameFontNormalSmall")
  w.previous_hint:SetPoint("RIGHT", w.dots[1], "LEFT", -6, 0)
  w.next_hint = ns.text(frame, 11, "light", "OVERLAY", "GameFontNormalSmall")
  w.next_hint:SetPoint("LEFT", w.dots[3], "RIGHT", 6, 0)

  frame:SetScript("OnUpdate", function() w:track() end)
  frame:SetScript("OnHide", function() play("GAMEPAD_RADIAL_MENU_CLOSE") end)
  return w
end

-- An atlas name or a texture (file ID or path), sized and placed as
-- Blizzard places each kind.
-- Blizzard's sizes, times icon_scale. Returns the icon's offset from the
-- wheel's centre, in the art's (scaled) units.
local function draw_icon(tex, index, icon)
  local grow = ns.config.radial.icon_scale or 1
  if is_outer(index) then
    grow = grow * (ns.config.radial.outer_icon_scale or 0.85)
  end
  local distance = TEXTURE_ICON_DISTANCE
  if type(icon) == "string" and C_Texture.GetAtlasInfo(icon) then
    local info = C_Texture.GetAtlasInfo(icon)
    local size = ATLAS_ICON_SIZE * grow
    tex:SetAtlas(icon)
    if info.width > 0 and info.height > 0 then
      local fit = math.min(size / info.width, size / info.height)
      tex:SetSize(info.width * fit, info.height * fit)
    else
      tex:SetSize(size, size)
    end
    distance = ATLAS_ICON_DISTANCE
  else
    tex:SetTexture(icon or 134400)
    tex:SetSize(TEXTURE_ICON_SIZE * grow, TEXTURE_ICON_SIZE * grow)
  end
  local x, y = polar(index, distance)
  tex:ClearAllPoints()
  tex:SetPoint("CENTER", x, y)
  return x, y
end

-- A duration object (C_ActionBar.GetActionCooldownDuration) or nil. The
-- numbers inside are secret in combat; the widget takes the object as is.
-- Items have no duration object: { start, duration } is tried with
-- SetCooldown, which may refuse secret numbers, and then shows nothing.
local function set_cooldown(segment, duration)
  if type(duration) == "table" then
    if not pcall(segment.cooldown.SetCooldown, segment.cooldown,
                 duration[1], duration[2]) then
      segment.cooldown:Clear()
    end
  elseif duration then
    segment.cooldown:SetCooldownFromDurationObject(duration)
  else
    segment.cooldown:Clear()
  end
end

-- entries[i] is nil (an empty segment) or
-- { icon = atlas or texture, label = text, enabled = bool, desaturate = bool,
--   cooldown = duration object, { start, duration } or nil,
--   cooling = bool, tint = number,
--   count = text or nil }.
-- cooling dims the icon (the spell can't be cast); a cooldown without it
-- (a charge recharging) only shows the countdown. tint darkens the icon
-- (1 is none), as the bar does when an action can't be used. count may be
-- a secret value; SetText takes it.
function Wheel:set_entries(entries)
  self.entries = entries
  local dim = ns.config.radial.cooldown_alpha or 0.35
  local scale = self.art:GetScale()
  for i, segment in ipairs(self.segments) do
    local entry = entries[i]
    if entry then
      local x, y = draw_icon(segment.icon, i, entry.icon)
      segment.cooldown:ClearAllPoints()
      segment.cooldown:SetPoint("CENTER", self.frame, "CENTER", x * scale, y * scale)
      local half = segment.icon:GetWidth() / 2
      segment.count:ClearAllPoints()
      segment.count:SetPoint("BOTTOMRIGHT", self.frame, "CENTER",
                             (x + half) * scale, (y - half) * scale)
      segment.count:SetText(entry.count or "")
      segment.icon:SetDesaturated(entry.desaturate or
                                  ns.config.theme.grey_icons or false)
      local v = entry.tint or 1
      segment.icon:SetVertexColor(v, v, v)
      segment.icon:SetAlpha(entry.cooling and dim or 1)
      segment.icon:Show()
      if segment.outer then
        -- Square marks around (lit) and over (disabled) the icon.
        local size = segment.icon:GetWidth()
        segment.lit:SetSize(size + 6, size + 6)
        segment.lit:ClearAllPoints()
        segment.lit:SetPoint("CENTER", x, y)
        segment.disabled:SetAllPoints(segment.icon)
      end
      segment.disabled:SetShown(not entry.enabled)
      set_cooldown(segment, entry.cooldown)
    else
      segment.icon:Hide()
      segment.disabled:Hide()
      segment.count:SetText("")
      set_cooldown(segment, nil)
    end
  end
  if self.current then
    self:select(self.current, true)
  end
end

-- Lights segment i: `alpha` is 0 (off) to 1, and may be a secret value
-- (a health curve's result); SetAlpha takes it.
function Wheel:set_lit(i, alpha)
  local segment = self.segments[i]
  if segment and (not segment.outer or self.two_rings) then
    segment.lit:SetAlpha(alpha)
  end
end

-- Page dots and the page keys beside them; hidden for a single page.
function Wheel:set_page(index, count, previous_text, next_text)
  local paging = count > 1
  for i, dot in ipairs(self.dots) do
    dot:SetShown(paging and i <= count)
    dot:SetAtlas("gamepad-radialgamemenu-cursorbg-" .. (i == index and "neutral" or "inactive"))
  end
  self.previous_hint:SetText(paging and previous_text or "")
  self.next_hint:SetText(paging and next_text or "")
end

function Wheel:select(index, refresh)
  if index == self.current and not refresh then
    return
  end
  local moved = index ~= self.current
  self.current = index
  local entry = self.entries and self.entries[index]
  self:light_exit(not entry)
  self.outer_highlight:Hide()
  if not entry then
    self.highlight:Hide()
    self.label:SetText("")
    return
  end
  if is_outer(index) then
    -- A white square behind the icon, as on the faint copy.
    local icon = self.segments[index].icon
    local x, y = polar(index, TEXTURE_ICON_DISTANCE)
    self.outer_highlight:SetSize(icon:GetWidth() + 8, icon:GetHeight() + 8)
    self.outer_highlight:ClearAllPoints()
    self.outer_highlight:SetPoint("CENTER", x, y)
    self.outer_highlight:Show()
    self.highlight:Hide()
    self.label:SetText(entry.label or "")
    local v = entry.enabled and ns.grey.white or ns.grey.mid
    self.label:SetTextColor(v, v, v)
    if moved then
      play("GAMEPAD_RADIAL_MENU_HIGHLIGHT")
    end
    return
  end
  self.highlight:ClearAllPoints()
  self.highlight:SetPoint("CENTER", polar(index, HIGHLIGHT_DISTANCE))
  self.highlight:SetRotation(rotation(index))
  self.highlight:SetDesaturated(true)
  self.highlight:Show()
  self.label:SetText(entry.label or "")
  local v = entry.enabled and ns.grey.white or ns.grey.mid
  self.label:SetTextColor(v, v, v)
  if moved then
    play("GAMEPAD_RADIAL_MENU_HIGHLIGHT")
  end
end

function Wheel:light_exit(lit)
  local v = lit and ns.grey.white or ns.grey.dark
  self.exit:SetTextColor(v, v, v)
end

-- Back inside the dead zone picks nothing, as Ring.lua's snippet does.
function Wheel:track()
  local x, y = cursor()
  local index = ns.pick_index(x - self.origin_x, y - self.origin_y,
                              ns.config.radial.dead_zone,
                              self.two_rings and ns.wheel_outer_from() or nil)
  -- As Ring.lua's snippet does on Cmd+G: no outer icon, the inner one.
  if index and index > SEGMENT_COUNT and self.outer_falls_back and
     not (self.entries and self.entries[index]) then
    index = index - SEGMENT_COUNT
  end
  self:select(index)
end

-- The picked entry's index, or nil.
function Wheel:picked()
  return self.current and self.entries and self.entries[self.current] and self.current
end

function Wheel:open(title)
  local config = ns.config.radial
  local frame = self.frame
  self.origin_x, self.origin_y = cursor()
  -- On the mouse, the direction you point is the direction on screen.
  -- Centred on the pointer's tip, where the flick is measured from (not
  -- moved by cursor_offset).
  frame:ClearAllPoints()
  if config.at_cursor then
    frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", self.origin_x, self.origin_y)
  else
    frame:SetPoint("CENTER", UIParent, "CENTER", config.x, config.y)
  end
  self.art:SetScale(config.scale)
  self.title:SetText(title)
  self.title:SetShown(config.title ~= false)
  self.current = nil
  self.two_rings = false
  self.outer_falls_back = false
  for i = SEGMENT_COUNT + 1, 2 * SEGMENT_COUNT do
    self.segments[i].lit:SetAlpha(0)
  end
  self.highlight:Hide()
  self.outer_highlight:Hide()
  self:light_exit(true)
  self.label:SetText("")
  frame:Show()
  play("GAMEPAD_RADIAL_MENU_OPEN")
  self:note_layout()
end

-- Once per session, what the wheel looks like on screen, for
-- PadKeys_Debug: sizes, visibility and whether the atlases exist.
function Wheel:note_layout()
  if self.noted or not PadKeysDebug_Note then
    return
  end
  self.noted = true
  local frame, art = self.frame, self.art
  local function size(region)
    local width, height = region:GetSize()
    return format("%.0fx%.0f", width or -1, height or -1)
  end
  PadKeysDebug_Note(format(
    "%s: frame %s visible=%s alpha=%.2f scale=%.2f strata=%s rect=%s | art %s visible=%s"
      .. " | background %s shown=%s atlas=%s | title %q visible=%s | wheelbg=%s selected=%s",
    frame:GetName() or "?", size(frame), tostring(frame:IsVisible()),
    frame:GetEffectiveAlpha(), frame:GetEffectiveScale(), frame:GetFrameStrata(),
    strjoin(",", tostringall(frame:GetRect())),
    size(art), tostring(art:IsVisible()),
    size(self.background), tostring(self.background:IsShown()),
    tostring(self.background:GetAtlas()),
    self.title:GetText() or "", tostring(self.title:IsVisible()),
    tostring(C_Texture.GetAtlasInfo("gamepad-radial-menu-wheelbg") ~= nil),
    tostring(C_Texture.GetAtlasInfo("gamepad-radial-menu-selected") ~= nil)))
end

function Wheel:close()
  self.frame:Hide()
end

function Wheel:is_open()
  return self.frame:IsShown()
end
