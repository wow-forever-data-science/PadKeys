-- Your health and mana, in and out of combat, as two arcs around the cast and
-- swing ring (Config.lua, readout.vitals), drawn as that ring is, towards
-- the G wheel's food and drink: health red south-east (the
-- food), mana blue south-west (the drink). Each fills counter-clockwise, the
-- empty part a faint track, with its percent just outside. In combat
-- health shows while you are hurt (hit in the last vitals.hurt_for
-- seconds) or tanking (vitals.health_in_combat), and mana all through
-- while the power ring (Power.lua) shows rage or energy, stacked outside
-- it, and out of combat then at 80% or less (vitals.mana_in_form). Otherwise each shows at vitals.low (60%) or
-- less; being dead or a ghost hides both. No mana (a warrior, a rogue):
-- no mana arc. Nor while the power ring (Power.lua) shows your mana.
--
-- Health and mana are secret, also out of combat, and addon code may not
-- compare them. So each arc is a row of 2.5 degree pieces of ring
-- (Media/Vital.tga, tools/make_ring.py, turned into place), and each piece's
-- alpha is a step curve (lit at or above its share of the arc, else the
-- track) that UnitHealthPercent / UnitPowerPercent evaluate; the secret
-- result goes straight to SetAlpha, as PadKeys_Radial's lights do.
-- Whether an arc shows is one more curve, into the alpha of a frame
-- around the pieces. The percent is Blizzard's curve to 0-100
-- (CurveConstants.ScaleTo100) into SetFormattedText, which takes secrets.

local ns = PadKeys
local c = ns.config.readout
local v = c.vitals
local readout = PadKeysReadout
if not (v and v.enabled and readout and C_CurveUtil and UnitHealthPercent) then
  return
end

local MANA = Enum and Enum.PowerType and Enum.PowerType.Mana or 0
local PIECE = "Interface\\AddOns\\PadKeys_Readout\\Media\\Vital"
local PIECE_DEGREES = 2.5

local function is_secret(value)
  return issecretvalue and issecretvalue(value)
end

-- `track` under the threshold, `lit` from it on. The percent comes as
-- 0-1 (CurveConstants); the 0-100 half is kept as PadKeys_Radial
-- Lights.lua has it.
local function step_curve(threshold, track, lit)
  local ok, curve = pcall(function()
    local curve = C_CurveUtil.CreateCurve()
    local e = 0.0001
    curve:AddPoint(0, track)
    curve:AddPoint(threshold - e, track)
    curve:AddPoint(threshold, lit)
    curve:AddPoint(1, lit)
    curve:AddPoint(1 + e, track)
    curve:AddPoint(threshold * 100 - e, track)
    curve:AddPoint(threshold * 100, lit)
    curve:AddPoint(100, lit)
    return curve
  end)
  return ok and curve or nil
end

-- 1 at `low` or less, else 0.
local low = (function()
  local ok, curve = pcall(function()
    local curve = C_CurveUtil.CreateCurve()
    curve:AddPoint(0, 1)
    curve:AddPoint(v.low or 0.6, 1)
    curve:AddPoint((v.low or 0.6) + 0.0001, 0)
    curve:AddPoint(1, 0)
    return curve
  end)
  return ok and curve or nil
end)()

local to_100 = CurveConstants and CurveConstants.ScaleTo100

local function dead()
  return UnitIsDeadOrGhost("player")
end

local function fighting()
  return InCombatLockdown() or UnitAffectingCombat("player")
end

-- Hurt: a hit on you (UNIT_COMBAT, plain) in the last vitals.hurt_for
-- seconds. Tank: the role you hold in the group, or PadKeys_CombatText's
-- read of it (a bear, Righteous Fury, Defensive Stance).
local hurt_until = 0

local function tanking()
  if ns.player_tank ~= nil then
    return ns.player_tank
  end
  return UnitGroupRolesAssigned and UnitGroupRolesAssigned("player") == "TANK"
end

-- In combat, health shows by vitals.health_in_combat: "always",
-- "hurt" while hurt or tanking, "low" only at `low`.
local function health_wanted()
  local mode = v.health_in_combat or "hurt"
  if mode == "hurt" then
    return tanking() or GetTime() < hurt_until
  end
  return mode == "always" or mode == true
end

-- 1 at vitals.mana_in_form_below or less, else 0.
local not_full = (function()
  local below = v.mana_in_form_below or 0.8
  local ok, curve = pcall(function()
    local curve = C_CurveUtil.CreateCurve()
    curve:AddPoint(0, 1)
    curve:AddPoint(below, 1)
    curve:AddPoint(below + 0.0001, 0)
    curve:AddPoint(1, 0)
    curve:AddPoint(1.0001, 1) -- the same again over 0-100
    curve:AddPoint(below * 100, 1)
    curve:AddPoint(below * 100 + 0.01, 0)
    curve:AddPoint(100, 0)
    return curve
  end)
  return ok and curve or nil
end)()

-- Mana in a form (the power ring shows rage or energy), so you know when
-- to drink (vitals.mana_in_form): all through combat, and out of combat
-- at vitals.mana_in_form_below (80%) or less.
local function mana_wanted()
  return v.mana_in_form ~= false
end

-- Shown or not: 1 in combat while `wanted()`, else the `low` curve's
-- alpha (or `not_full` with `calm_curve`), maybe secret.
local function show_alpha(read, wanted, calm_curve)
  if wanted and wanted() then
    if fighting() then
      return true, 1
    elseif calm_curve then
      return pcall(read, calm_curve)
    end
  end
  return pcall(read, low)
end

-- One arc: pieces from `from` to `to` degrees (counter-clockwise from
-- east), filling in that order. Each piece is the whole ring's square,
-- turned so its piece sits at its angle.
local part = ns.readout_part("vitals", "vitals.enabled")

local function make_arc(arc, color)
  local frame = CreateFrame("Frame", nil, part)
  frame:SetSize(v.size or 85, v.size or 85)
  frame:SetPoint("CENTER", readout, "CENTER")
  ns.attend(frame) -- info: dims while the mouse moves (PadKeys Attention.lua)
  -- Shown or not: a curve's alpha, maybe secret.
  local show = CreateFrame("Frame", nil, frame)
  show:SetAllPoints()
  show:SetAlpha(0)
  local count = math.max(1, math.floor(
    math.abs(arc.to - arc.from) / PIECE_DEGREES + 0.5))
  local step = (arc.to - arc.from) / count
  local pieces = {}
  for i = 1, count do
    local piece = show:CreateTexture(nil, "ARTWORK")
    piece:SetAllPoints()
    piece:SetTexture(PIECE)
    piece:SetRotation(math.rad(arc.from + step * (i - 0.5)))
    -- The colour before the alpha: setting the colour sets the alpha too.
    piece:SetVertexColor(color[1], color[2], color[3])
    piece:SetAlpha(v.track_alpha or 0.15)
    pieces[i] = {
      texture = piece,
      curve = step_curve((i - 0.5) / count, v.track_alpha or 0.15,
                         v.alpha or 0.85),
    }
  end
  -- The percent, just outside the arc's middle.
  local middle = math.rad((arc.from + arc.to) / 2)
  local distance = (v.size or 85) / 2 + (v.text_gap or 12)
  local text = ns.text(show, v.text_size or 12, "white")
  text:SetPoint("CENTER", frame, "CENTER",
                distance * math.cos(middle), distance * math.sin(middle))
  return { frame = frame, show = show, text = text, pieces = pieces }
end

local health = make_arc(v.health, v.health_color or { 0.9, 0.2, 0.2 })
local mana = make_arc(v.mana, v.mana_color or { 0.25, 0.5, 1 })

-- The loss trail (vitals.trail): the stretch of the health arc a hit
-- just took flashes white, then fades. Each white piece is "lit before
-- the hit" (the curve's secret result, kept from the last update: the
-- client lets it be used later) times "not lit now" (its holder frame's
-- alpha), so only the lost stretch shows and a heal shows nothing. Hits
-- in a row add up until the trail has faded. It shows with the arc (at
-- vitals.low or less) and is a flash: it never dims at the mouse.
local t = v.trail or {}
local trail
if t.enabled ~= false then
  local frame = CreateFrame("Frame", nil, part)
  frame:SetSize(v.size or 85, v.size or 85)
  frame:SetPoint("CENTER", readout, "CENTER")
  frame:SetFrameLevel(health.frame:GetFrameLevel() + 1)
  local show = CreateFrame("Frame", nil, frame)
  show:SetAllPoints()
  show:SetAlpha(0)
  local fade = CreateFrame("Frame", nil, show)
  fade:SetAllPoints()
  fade:SetAlpha(0)
  local color = t.color or { 1, 1, 1 }
  local arc = v.health
  local count = #health.pieces
  local step = (arc.to - arc.from) / count
  local pieces = {}
  for i = 1, count do
    local holder = CreateFrame("Frame", nil, fade)
    holder:SetAllPoints()
    local piece = holder:CreateTexture(nil, "OVERLAY")
    piece:SetAllPoints()
    piece:SetTexture(PIECE)
    piece:SetRotation(math.rad(arc.from + step * (i - 0.5)))
    piece:SetVertexColor(color[1], color[2], color[3])
    piece:SetAlpha(0)
    local threshold = (i - 0.5) / count
    pieces[i] = {
      holder = holder,
      texture = piece,
      lit = step_curve(threshold, 0, t.alpha or 0.9),
      unlit = step_curve(threshold, 1, 0),
    }
  end
  trail = { show = show, fade = fade, pieces = pieces, left = 0 }
end

local function update_trail(read)
  if not trail then
    return
  end
  local ok, shown = show_alpha(read, health_wanted)
  if dead() or not (low and ok and shown ~= nil and
                         pcall(trail.show.SetAlpha, trail.show, shown)) then
    trail.show:SetAlpha(0)
  end
  local fresh = trail.left <= 0
  for _, p in ipairs(trail.pieces) do
    if fresh and p.before ~= nil then
      pcall(p.texture.SetAlpha, p.texture, p.before)
    end
    local ok_u, unlit = pcall(read, p.unlit)
    if ok_u and unlit ~= nil then
      pcall(p.holder.SetAlpha, p.holder, unlit)
    end
    local ok_l, lit = pcall(read, p.lit)
    p.before = ok_l and lit or nil
  end
  trail.left = (t.hold or 0.2) + (t.fade or 0.5)
  trail.fade:SetAlpha(1)
end

if trail then
  trail.fade:SetScript("OnUpdate", function(self, elapsed)
    if trail.left <= 0 then
      return
    end
    trail.left = trail.left - elapsed
    local fade_time = t.fade or 0.5
    self:SetAlpha(math.max(0, math.min(1, trail.left / fade_time)))
  end)
end

-- read(curve): the percent through the curve, maybe secret.
local function fill(arc, read, always, calm_curve)
  local read_ok, shown = show_alpha(read, always, calm_curve)
  if dead() or not (low and read_ok and shown ~= nil and
                         pcall(arc.show.SetAlpha, arc.show, shown)) then
    arc.show:SetAlpha(0)
    return
  end
  local okt, percent = pcall(read, to_100)
  if not (to_100 and okt and percent ~= nil and
          pcall(arc.text.SetFormattedText, arc.text, "%.0f%%", percent)) then
    arc.text:SetText("")
  end
  for _, piece in ipairs(arc.pieces) do
    if piece.curve then
      local ok, alpha = pcall(read, piece.curve)
      if ok and alpha ~= nil then
        piece.texture:SetAlpha(alpha)
      end
    end
  end
end

-- Health as it is: a heal on its way pushes the predicted percent over
-- 100%.
local function read_health(curve)
  return UnitHealthPercent("player", false, curve)
end

local function read_mana(curve)
  return UnitPowerPercent("player", MANA, false, curve)
end

local function has_mana()
  local ok, max = pcall(UnitPowerMax, "player", MANA)
  return not (ok and max ~= nil and not is_secret(max) and max == 0)
end

local function update_health()
  fill(health, read_health, health_wanted)
  update_trail(read_health)
end

local function update_mana()
  -- The power ring (Power.lua) shows your mana: not twice. It shows
  -- rage or energy (a form): mana here, stacked outside it.
  local ring = ns.power_ring_shows_mana and ns.power_ring_shows_mana()
  local shown = has_mana() and not ring
  mana.frame:SetShown(shown)
  if shown then
    local in_form = ns.power_ring_shown and ns.power_ring_shown()
    fill(mana, read_mana, in_form and mana_wanted or nil,
         in_form and not_full or nil)
  end
end

local events = CreateFrame("Frame")
events:RegisterUnitEvent("UNIT_HEALTH", "player")
events:RegisterUnitEvent("UNIT_COMBAT", "player")
events:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
events:RegisterUnitEvent("UNIT_MAXHEALTH", "player")
events:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
events:RegisterUnitEvent("UNIT_MAXPOWER", "player")
events:RegisterUnitEvent("UNIT_DISPLAYPOWER", "player")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_DEAD")
events:RegisterEvent("PLAYER_ALIVE")
events:RegisterEvent("PLAYER_UNGHOST")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(_, event, _, action)
  if event == "UNIT_COMBAT" then
    if action == "WOUND" then
      local hold = v.hurt_for or 5
      local was = GetTime() < hurt_until
      hurt_until = GetTime() + hold
      if not was then
        update_health()
      end
      C_Timer.After(hold + 0.05, update_health)
    end
  elseif event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" then
    update_health()
  elseif event == "UPDATE_SHAPESHIFT_FORM" then
    update_health()
    update_mana()
  elseif event:find("^PLAYER_") then
    update_health()
    update_mana()
  else
    update_mana()
  end
end)
