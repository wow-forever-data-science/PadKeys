-- At the mouse pointer (Config.lua, readout.ring; PadKeys/Config.lua
-- cursor_offset moves it): a solid white dot exactly where it points
-- (ring.pointer), over everything, bags and windows included, red while
-- your target is out of range (ring.range); for some specs a spell's icon
-- instead, grey out of range (ring.pointer_icons); the spell's
-- icon in its place while you cast (ring.cast_icon), and around
-- it, just inside the G wheel's inner icons, a ring that is empty most of
-- the time:
-- - your cast or channel fills it: blue for a damaging spell, green for
--   a healing one (C_Spell.IsSpellHelpful, asked as the cast starts);
-- - yellow and glowing instead when the cast lands while one of your
--   listed buffs (ring.buffs) is still on you;
-- - out of a cast, the global cooldown fills it faintly, in combat;
-- - off by default (ring.hits; the hits you take show lower right of the
--   mouse instead): a hit you take flashes it red for a moment: bright on a crit, a
--   crushing blow or a burst of hits, and otherwise as bright as your
--   health is low (nothing at full health).
--
-- The fill is a Cooldown frame whose swipe texture is a ring
-- (Media/Ring.tga, made by tools/make_ring.py), so the client draws it
-- from Blizzard's duration objects (UnitCastingDuration,
-- C_Spell.GetSpellCooldownDuration): times are secret in combat and
-- nothing here reads them.
--
-- Blue or yellow: whether the buff outlasts the cast is decided once as
-- the cast starts (again if it is pushed back). The cast's end time is
-- plain for your own casts; the buff's may be secret in combat. Then the
-- comparison goes to the client: a step curve at the cast's time left
-- (plain) is evaluated against the buff's duration object
-- (EvaluateRemainingDuration), and the secret result goes only to the
-- yellow and blue layers' SetAlpha. Anything refused (pcall) leaves the
-- ring blue.
--
-- The red flash's brightness by health is the same trick:
-- UnitHealthPercent through a curve, straight into SetAlpha. The amount of
-- a hit is secret and never read; crits, crushing blows and how many hits
-- came in a short time are plain.

local ns = PadKeys
local c = ns.config.readout
local r = c.ring
local readout = PadKeysReadout
if not (r and r.enabled and readout) then
  return
end

local MEDIA = "Interface\\AddOns\\PadKeys_Readout\\Media\\"
local RING, GLOW = MEDIA .. (r.texture or "Ring"), MEDIA .. "RingGlow"
local GCD_SPELL = 61304
local size = r.size or 56

local function is_secret(v)
  return issecretvalue and issecretvalue(v)
end

local function present(v)
  if is_secret(v) then
    return true
  end
  return v ~= nil
end

local function in_combat()
  return InCombatLockdown() or UnitAffectingCombat("player")
end

local function rgb(t)
  return t[1], t[2], t[3]
end

local frame = CreateFrame("Frame", "PadKeysReadoutRing",
                          ns.readout_part("ring", "ring.enabled"))
frame:SetSize(size, size)
frame:SetPoint("CENTER")
frame:EnableMouse(false)

-- Over the swing hairline (Swing.lua), should a size make them meet.
frame:SetFrameLevel(readout:GetFrameLevel() + 5)

-- The pointer: a solid white dot where the mouse points, on a dark rim
-- so it shows on light ground too. A frame of its own in the TOOLTIP
-- strata, so it stays on top of bags, windows and the G wheel.
local dot, pointer, pointer_rim
if r.pointer ~= false then
  dot = CreateFrame("Frame", "PadKeysReadoutPointerDot", frame)
  dot:SetAllPoints()
  dot:SetFrameStrata("TOOLTIP")
  dot:SetFrameLevel(10000)
  dot:EnableMouse(false)
  local DOT = MEDIA .. "Dot"
  local pointer_size = r.pointer_size or 6
  local rim = r.pointer_rim or 2
  if rim > 0 then
    pointer_rim = dot:CreateTexture(nil, "BACKGROUND")
    pointer_rim:SetSize(pointer_size + 2 * rim, pointer_size + 2 * rim)
    pointer_rim:SetPoint("CENTER")
    pointer_rim:SetTexture(DOT)
    pointer_rim:SetVertexColor(0, 0, 0, r.pointer_rim_alpha or 0.6)
  end
  pointer = dot:CreateTexture(nil, "ARTWORK")
  pointer:SetSize(pointer_size, pointer_size)
  pointer:SetPoint("CENTER")
  pointer:SetTexture(DOT)
  local pc = r.pointer_color or { 1, 1, 1 }
  pointer:SetVertexColor(pc[1], pc[2], pc[3], r.pointer_alpha or 1)
end

-- A spell's icon, round, on a dark rim, centred in `parent`.
local function round_icon(parent, icon_size)
  local rim = r.pointer_rim or 2
  local back
  if rim > 0 then
    back = parent:CreateTexture(nil, "BACKGROUND")
    back:SetSize(icon_size + 2 * rim, icon_size + 2 * rim)
    back:SetPoint("CENTER")
    back:SetTexture(MEDIA .. "Dot")
    back:SetVertexColor(0, 0, 0, r.pointer_rim_alpha or 0.6)
  end
  local tex = parent:CreateTexture(nil, "ARTWORK")
  tex:SetSize(icon_size, icon_size)
  tex:SetPoint("CENTER")
  tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  local mask = parent:CreateMaskTexture()
  mask:SetAllPoints(tex)
  mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask",
                  "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
  tex:AddMaskTexture(mask)
  return tex, back
end

-- Out of range: the dot red while your target is out of range of your
-- class's spell (ring.range_spells; harm on an enemy, help on a friend),
-- asked a few times a second while you have a target. Unknown (no
-- spell for it, not learnt, or a secret answer): white.
-- A spell's icon takes the dot's place, round, grey out of range instead
-- of red: per talent tab (the one with the most points) the spell in
-- ring.pointer_icons, else ring.pointer_icon_default (off: the dot; or
-- "last", your last cast: ranged harmful spells only, cleared by a form change; its own
-- range first, range_spells when it has none). Before
-- your first cast: the dot.
local class = select(2, UnitClass("player"))
local range_spells = r.range ~= false and (r.range_spells or {})[class] or {}
local spec_icons = (r.pointer_icons or {})[class] or {}
local default_icon = r.pointer_icon_default
if pointer then
  local white = r.pointer_color or { 1, 1, 1 }
  local red = r.range_color or { 1, 0.15, 0.15 }
  local alpha = r.pointer_alpha or 1
  local grey = r.pointer_icon_grey or 0.5

  local holder = CreateFrame("Frame", nil, dot)
  holder:SetAllPoints()
  holder:EnableMouse(false)
  local spell_icon = round_icon(holder, r.pointer_icon_size or 18)
  holder:Hide()

  -- Your last ranged harmful cast in this form, for "last": no buffs,
  -- heals or forms (Thorns stayed up), no melee attacks (Maul: range
  -- up to MELEE yards), no auto attacks. A new form (bear, cat, caster)
  -- starts from the dot.
  local AUTO = { [6603] = true, [75] = true, [5019] = true }  -- Attack, Auto Shot, Shoot
  local MELEE = 5
  local last_cast
  local form = GetShapeshiftForm and GetShapeshiftForm() or 0

  local function counts(id)
    if is_secret(id) or not id or AUTO[id] or not C_Spell.GetSpellTexture(id) then
      return false
    end
    local ok, harmful = pcall(C_Spell.IsSpellHarmful, id)
    if not ok or is_secret(harmful) or not harmful then
      return false
    end
    local info = C_Spell.GetSpellInfo(id)
    local range = info and info.maxRange
    return type(range) == "number" and not is_secret(range) and range > MELEE
  end

  -- Whether the target is in range of `spell`: true, false, or nil when
  -- the client can't say (no range, wrong kind of target, secret).
  local function in_range_of(spell)
    local ok, in_range = pcall(C_Spell.IsSpellInRange, spell, "target")
    if not ok or is_secret(in_range) then
      return nil
    end
    return in_range
  end

  -- Out of range of the icon's spell, else of your class's spell for this
  -- kind of target.
  local function out_of_range(icon)
    if r.range == false or not UnitExists("target") then
      return false
    end
    local in_range = icon and in_range_of(icon)
    if in_range == nil then
      local spell
      if UnitCanAttack("player", "target") then
        spell = range_spells.harm
      elseif UnitCanAssist("player", "target") then
        spell = range_spells.help
      end
      in_range = spell and in_range_of(spell)
    end
    return in_range == false
  end

  -- The spell whose icon is the pointer now, or nil for the dot.
  local function icon_spell()
    local tree = ns.talent_tree and ns.talent_tree()
    local pick = tree and spec_icons[tree]
    if pick == nil then
      pick = default_icon
    end
    if pick == "last" then
      return last_cast
    end
    return pick or nil
  end

  local shown_out, shown_spell
  local function update_range()
    local spell = icon_spell()
    local out = out_of_range(spell)
    if out == shown_out and spell == shown_spell then
      return
    end
    shown_out, shown_spell = out, spell
    if spell then
      spell_icon:SetTexture(C_Spell.GetSpellTexture(spell))
      spell_icon:SetDesaturated(out)
      local v = out and grey or 1
      spell_icon:SetVertexColor(v, v, v, alpha)
      holder:Show()
      pointer:Hide()
      if pointer_rim then
        pointer_rim:Hide()
      end
    else
      holder:Hide()
      local color = out and red or white
      pointer:SetVertexColor(color[1], color[2], color[3], alpha)
      pointer:Show()
      if pointer_rim then
        pointer_rim:Show()
      end
    end
  end

  update_range()
  C_Timer.NewTicker(r.range_every or 0.2, update_range)
  local watch = CreateFrame("Frame")
  watch:RegisterEvent("PLAYER_TARGET_CHANGED")
  pcall(watch.RegisterEvent, watch, "PLAYER_TALENT_UPDATE")
  pcall(watch.RegisterEvent, watch, "CHARACTER_POINTS_CHANGED")
  pcall(watch.RegisterUnitEvent, watch, "UNIT_SPELLCAST_SUCCEEDED", "player")
  pcall(watch.RegisterEvent, watch, "UPDATE_SHAPESHIFT_FORM")
  watch:SetScript("OnEvent", function(_, event, _, _, id)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
      if not counts(id) then
        return
      end
      last_cast = id
    elseif event == "UPDATE_SHAPESHIFT_FORM" then
      local now = GetShapeshiftForm and GetShapeshiftForm() or 0
      if now == form then
        return
      end
      form, last_cast = now, nil
    end
    update_range()
  end)
end

-- While you cast or channel, the spell's icon takes the dot's place in
-- the middle, round, on the same dark rim; the dot comes back as the cast
-- ends (ring.cast_icon).
local icon
if r.cast_icon ~= false then
  icon = CreateFrame("Frame", "PadKeysReadoutCastIcon", frame)
  icon:SetAllPoints()
  icon:SetFrameStrata("TOOLTIP")
  icon:SetFrameLevel(10000)
  icon:EnableMouse(false)
  icon.tex = round_icon(icon, r.cast_icon_size or 24)
  icon:Hide()
end

-- Your cast's or channel's icon, plain or secret (a texture setter takes
-- it either way); nil without a cast.
local function cast_texture()
  local ok, tex = pcall(function()
    local name, _, tex = UnitCastingInfo("player")
    if not present(name) then
      name, _, tex = UnitChannelInfo("player")
    end
    if not present(name) then
      return nil
    end
    return tex
  end)
  if ok then
    return tex
  end
end

local function show_icon(on)
  if not icon then
    return
  end
  -- Not `on and cast_texture()`: false ~= nil, which showed the empty
  -- icon's dark rim in place of the dot after every cast.
  local tex
  if on then
    tex = cast_texture()
  end
  if tex ~= nil and pcall(icon.tex.SetTexture, icon.tex, tex) then
    icon:Show()
    if dot then
      dot:Hide()
    end
  else
    icon:Hide()
    if dot then
      dot:Show()
    end
  end
end

-- The faint track the fill runs along: "fill" only while anything fills,
-- "always" all the time, "none" never.
local track = frame:CreateTexture(nil, "BACKGROUND")
track:SetAllPoints()
track:SetTexture(RING)
local track_color = r.track_color or { 0.85, 0.85, 0.85 }
track:SetVertexColor(track_color[1], track_color[2], track_color[3],
                     r.track_alpha or 0.25)
track:Hide()

-- A layer: a frame (its alpha may be secret) holding a ring-swipe
-- Cooldown in one colour, and optionally a pulsing glow behind it.
local function make_fill(color, alpha, glow)
  local layer = CreateFrame("Frame", nil, frame)
  layer:SetAllPoints()
  local cd = CreateFrame("Cooldown", nil, layer, "CooldownFrameTemplate")
  cd:SetAllPoints()
  cd:SetDrawEdge(false)
  cd:SetDrawBling(false)
  cd:SetHideCountdownNumbers(true)
  -- Reverse: the coloured part is the time gone, so it fills up.
  cd:SetReverse(r.fill ~= false)
  pcall(cd.SetSwipeTexture, cd, RING)
  pcall(cd.SetUseCircularEdge, cd, true)
  local cr, cg, cb = rgb(color)
  cd:SetSwipeColor(cr, cg, cb, alpha)
  layer.cd = cd
  if glow then
    local tex = layer:CreateTexture(nil, "BACKGROUND", nil, 1)
    tex:SetPoint("CENTER")
    tex:SetSize(size * 1.35, size * 1.35)
    tex:SetTexture(GLOW)
    tex:SetBlendMode("ADD")
    tex:SetVertexColor(cr, cg, cb, 1)
    local pulse = tex:CreateAnimationGroup()
    pulse:SetLooping("BOUNCE")
    local a = pulse:CreateAnimation("Alpha")
    a:SetFromAlpha(0.25)
    a:SetToAlpha(0.9)
    a:SetDuration(r.glow_pulse or 0.45)
    a:SetSmoothing("IN_OUT")
    pulse:Play()
    -- Ends with the cast, though the layer's alpha says yellow.
    cd:HookScript("OnCooldownDone", function()
      tex:Hide()
    end)
    layer.glow = tex
  end
  layer:Hide()
  return layer
end

local gcd = make_fill(r.gcd_color or { 1, 1, 1 }, r.gcd_alpha or 0.35)
local blue = make_fill(r.cast_color or { 0.25, 0.6, 1 }, 1)
local yellow = make_fill(r.buffed_color or { 1, 0.85, 0.2 }, 1, true)

local function set_duration(layer, get, ...)
  local ok = pcall(function(...)
    layer.cd:SetCooldownFromDurationObject(get(...))
  end, ...)
  if not ok then
    layer.cd:Clear()
  end
  return ok
end

-- --- Blue or yellow ---------------------------------------------------------

-- Step curves over seconds left: 1 from `t` on (the buff outlasts the
-- cast), 0 below; and the opposite.
local function step_curve(t, below, above)
  local ok, curve = pcall(function()
    local cv = C_CurveUtil.CreateCurve()
    local e = 0.01
    cv:AddPoint(0, below)
    cv:AddPoint(math.max(t - e, 0), below)
    cv:AddPoint(t, above)
    cv:AddPoint(86400, above)
    return cv
  end)
  return ok and curve or nil
end

-- Your cast's or channel's end, in GetTime() seconds; nil when secret.
local function cast_end()
  local ok, value = pcall(function()
    local name, _, _, _, end_ms = UnitCastingInfo("player")
    if not present(name) then
      name, _, _, _, end_ms = UnitChannelInfo("player")
    end
    if not present(name) or is_secret(end_ms) or not end_ms then
      return nil
    end
    return end_ms / 1000
  end)
  return ok and value or nil
end

-- Returns yellow's and blue's alpha, plain or secret.
local function decide()
  local buffs = r.buffs
  if not (buffs and buffs[1] and C_UnitAuras) then
    return 0, 1
  end
  local ends = cast_end()
  if not ends then
    return 0, 1
  end
  local left = ends - GetTime()
  for _, id in ipairs(buffs) do
    local ok, y, b = pcall(function()
      local aura = C_UnitAuras.GetPlayerAuraBySpellID(id)
      if not present(aura) then
        return nil
      end
      local expires = aura.expirationTime
      if not is_secret(expires) then
        -- 0: no end at all.
        if expires == 0 or expires >= ends then
          return 1, 0
        end
        return nil
      end
      local duration = C_UnitAuras.GetAuraDuration("player",
                                                   aura.auraInstanceID)
      local on = step_curve(left, 0, 1)
      local off = step_curve(left, 1, 0)
      return duration:EvaluateRemainingDuration(on),
             duration:EvaluateRemainingDuration(off)
    end)
    -- y is maybe secret: only nil is tested, which a secret never is.
    if ok and y ~= nil then
      return y, b
    end
  end
  return 0, 1
end

-- --- Driver -------------------------------------------------------------------

local casting = false

local function refresh_track()
  if r.track == "none" then
    track:Hide()
    return
  end
  track:SetShown(r.track == "always" or gcd:IsShown() or blue:IsShown()
                 or yellow:IsShown())
end

local function update_gcd()
  if casting or not r.gcd or (r.gcd_in_combat_only and not in_combat()) then
    gcd.cd:Clear()
    gcd:Hide()
  else
    gcd:SetShown(set_duration(gcd, C_Spell.GetSpellCooldownDuration,
                              GCD_SPELL))
  end
  refresh_track()
end

-- Your cast's or channel's spell ID, if plain.
local function cast_spell()
  local ok, id = pcall(function()
    local name, _, _, _, _, _, _, _, id = UnitCastingInfo("player")
    if not present(name) then
      name, _, _, _, _, _, _, id = UnitChannelInfo("player")
    end
    if not present(name) or is_secret(id) then
      return nil
    end
    return id
  end)
  return ok and id or nil
end

local CAST = r.cast_color or { 0.25, 0.6, 1 }
local HEAL = r.heal_color or { 0.3, 0.9, 0.4 }

-- Green for a helpful spell (a heal, a buff), blue otherwise.
local function color_cast()
  local id = cast_spell()
  local helpful = false
  if id and C_Spell and C_Spell.IsSpellHelpful then
    local ok, h = pcall(C_Spell.IsSpellHelpful, id)
    helpful = ok and not is_secret(h) and h and true or false
  end
  local cr, cg, cb = rgb(helpful and HEAL or CAST)
  blue.cd:SetSwipeColor(cr, cg, cb, 1)
end

local function start_cast()
  casting = true
  color_cast()
  local ok = false
  for _, layer in ipairs({ blue, yellow }) do
    ok = set_duration(layer, UnitCastingDuration, "player")
      or set_duration(layer, UnitChannelDuration, "player")
  end
  if ok then
    local y, b = decide()
    if not pcall(yellow.SetAlpha, yellow, y) then
      yellow:SetAlpha(0)
    end
    if not pcall(blue.SetAlpha, blue, b) then
      blue:SetAlpha(1)
    end
    if yellow.glow then
      yellow.glow:Show()
    end
  end
  blue:SetShown(ok)
  yellow:SetShown(ok)
  show_icon(true)
  update_gcd()
end

local function stop_cast()
  casting = false
  show_icon(false)
  for _, layer in ipairs({ blue, yellow }) do
    layer.cd:Clear()
    layer:Hide()
  end
  update_gcd()
end

-- A finished fill hides its layer, so the track goes with it.
for _, layer in ipairs({ gcd, blue, yellow }) do
  layer.cd:HookScript("OnCooldownDone", function()
    layer:Hide()
    refresh_track()
  end)
end

-- --- Red flash ------------------------------------------------------------------

local function make_flash()
  local holder = CreateFrame("Frame", nil, frame)
  holder:SetAllPoints()
  holder:SetFrameLevel(frame:GetFrameLevel() + 5)
  -- The flash itself: on at once, then fading. Its alpha is plain; the
  -- holder's (by health) may be secret, and they multiply.
  local body = CreateFrame("Frame", nil, holder)
  body:SetAllPoints()
  body:SetAlpha(0)
  local cr, cg, cb = rgb(r.hit_color or { 1, 0.1, 0.1 })
  local ring = body:CreateTexture(nil, "OVERLAY")
  ring:SetAllPoints()
  ring:SetTexture(RING)
  ring:SetVertexColor(cr, cg, cb, 1)
  local glow = body:CreateTexture(nil, "ARTWORK")
  glow:SetPoint("CENTER")
  glow:SetSize(size * 1.35, size * 1.35)
  glow:SetTexture(GLOW)
  glow:SetBlendMode("ADD")
  glow:SetVertexColor(cr, cg, cb, 1)
  local anim = body:CreateAnimationGroup()
  local fade = anim:CreateAnimation("Alpha")
  fade:SetFromAlpha(1)
  fade:SetToAlpha(0)
  fade:SetDuration(r.hit_time or 0.35)
  fade:SetSmoothing("OUT")
  holder.flash = function()
    anim:Stop()
    anim:Play()
  end
  return holder
end

local strong = make_flash()     -- crits, crushing blows, bursts
local by_health = make_flash()  -- every other hit, as bright as health low

local health_curve
if C_CurveUtil and C_CurveUtil.CreateCurve and r.hit_by_health then
  local ok, cv = pcall(function()
    local cv = C_CurveUtil.CreateCurve()
    for _, p in ipairs(r.hit_by_health) do
      cv:AddPoint(p[1], p[2])
    end
    return cv
  end)
  health_curve = ok and cv or nil
end

local function update_health_alpha()
  if health_curve and UnitHealthPercent then
    local ok, alpha = pcall(UnitHealthPercent, "player", false, health_curve)
    if ok and pcall(by_health.SetAlpha, by_health, alpha) then
      return
    end
  end
  by_health:SetAlpha(0) -- without the curve, only strong hits flash
end

local hits = {}
local last_flash = 0

local function on_hit(action, flags, amount)
  if action ~= "WOUND" or not r.hits then
    return
  end
  if not is_secret(amount) and amount == 0 then
    return -- fully absorbed, blocked or resisted
  end
  local now = GetTime()
  -- This hit, and those still inside the burst window.
  local window = r.burst_window or 1.5
  local kept = { now }
  for _, t in ipairs(hits) do
    if now - t <= window then
      kept[#kept + 1] = t
    end
  end
  hits = kept
  if now - last_flash < (r.hit_min_gap or 0.12) then
    return
  end
  last_flash = now
  if flags == "CRITICAL" or flags == "CRUSHING"
      or #hits >= (r.burst_hits or 4) then
    strong.flash()
  else
    update_health_alpha()
    by_health.flash()
  end
end

-- --- Events -------------------------------------------------------------------

local CAST_START = {
  UNIT_SPELLCAST_START = true, UNIT_SPELLCAST_CHANNEL_START = true,
  UNIT_SPELLCAST_DELAYED = true, UNIT_SPELLCAST_CHANNEL_UPDATE = true,
}

local events = CreateFrame("Frame")
for _, event in ipairs({
  "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_FAILED",
  "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_DELAYED",
  "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_UPDATE",
  "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_COMBAT",
}) do
  pcall(events.RegisterUnitEvent, events, event, "player")
end
for _, event in ipairs({
  "SPELL_UPDATE_COOLDOWN", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
  "PLAYER_ENTERING_WORLD",
}) do
  pcall(events.RegisterEvent, events, event)
end
events:SetScript("OnEvent", function(_, event, _, a, b, c4)
  if event == "UNIT_COMBAT" then
    on_hit(a, b, c4)
  elseif event == "PLAYER_ENTERING_WORLD" then
    stop_cast()
  elseif CAST_START[event] then
    start_cast()
  elseif event == "UNIT_SPELLCAST_FAILED" then
    -- A spell pressed while casting fails ("another action is in
    -- progress") and must not end the cast it couldn't interrupt. A cast
    -- that really ends sends STOP (or CHANNEL_STOP) too.
    return
  elseif event:find("^UNIT_SPELLCAST") then
    stop_cast()
  else
    update_gcd()
  end
end)

-- --- Blizzard's cast bar -------------------------------------------------------

-- Moved into a hidden frame of ours, as PadKeys_Combo does with the combo
-- points: nothing of Blizzard's is written, so its cast code stays
-- untainted. Edit Mode or the managed frame container may give it its
-- parent back; the hook moves it again.
local bar = PlayerCastingBarFrame
if r.hide_cast_bar and bar then
  local hidden = CreateFrame("Frame")
  hidden:Hide()
  local function park()
    if bar:GetParent() ~= hidden then
      bar:SetParent(hidden)
    end
  end
  park()
  hooksecurefunc(bar, "SetParent", park)
end
