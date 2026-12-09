-- Your health and mana as two arcs just outside the cast and swing ring
-- (Config.lua, readout.vitals), drawn as that ring is: health red lower
-- right (towards the healing potion), mana blue lower left (towards the
-- mana potion). Each arc fills from its bottom end; the empty part stays
-- as a faint track. No mana (a warrior, a rogue): no mana arc.
--
-- An arc shows only when it matters: in combat under vitals.low (60%),
-- pulsing as the pet's warning does; out of combat whenever it isn't full.
--
-- Health and mana are secret, also out of combat, and addon code may not
-- compare them. So each arc is a row of 2.5 degree pieces of ring
-- (Media/Vital.tga, tools/make_ring.py, turned into place), and each piece's
-- alpha is a step curve (lit at or above its share of the arc, else the
-- track) that UnitHealthPercent / UnitPowerPercent evaluate; the secret
-- result goes straight to SetAlpha, as PadKeys_Radial's lights do.
-- Whether an arc shows is one more curve, into the alpha of a frame
-- around the pieces; the pulse is a frame of its own (plain alpha); the
-- alphas multiply.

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

-- `track` under the threshold, `lit` from it on. Whether the client hands
-- the percent over as 0-1 or 0-100, the same curve answers (as in
-- PadKeys_Radial Lights.lua).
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

-- 1 under the threshold, else 0, read as 0-1 or 0-100 as above. A
-- threshold of 1: shown whenever it isn't full.
local function below_curve(threshold)
  local ok, curve = pcall(function()
    local curve = C_CurveUtil.CreateCurve()
    local e = 0.0001
    curve:AddPoint(0, 1)
    curve:AddPoint(threshold - e, 1)
    curve:AddPoint(threshold, 0)
    if threshold < 1 then
      curve:AddPoint(1, 0)
    end
    curve:AddPoint(1 + e, 1)
    curve:AddPoint(threshold * 100 - e, 1)
    curve:AddPoint(threshold * 100, 0)
    if threshold < 1 then
      curve:AddPoint(100, 0)
    end
    return curve
  end)
  return ok and curve or nil
end

local show_curves = {
  combat = below_curve(v.low or 0.6),
  rest = below_curve(1),
}

local function in_combat()
  return InCombatLockdown() or UnitAffectingCombat("player")
end

-- One arc: pieces from `from` to `to` degrees (counter-clockwise from
-- east), filling in that order. Each piece is the whole ring's square,
-- turned so its piece sits at its angle.
local function make_arc(arc, color)
  local frame = CreateFrame("Frame", nil, readout)
  frame:SetSize(v.size or 68, v.size or 68)
  frame:SetPoint("CENTER", readout, "CENTER")
  -- Shown or not (a curve's alpha, maybe secret), and the pulse inside.
  local show = CreateFrame("Frame", nil, frame)
  show:SetAllPoints()
  show:SetAlpha(0)
  local pulse = CreateFrame("Frame", nil, show)
  pulse:SetAllPoints()
  local anim = pulse:CreateAnimationGroup()
  anim:SetLooping("BOUNCE")
  local fade = anim:CreateAnimation("Alpha")
  fade:SetFromAlpha(1)
  fade:SetToAlpha(0.2)
  fade:SetDuration(v.pulse or 0.35)
  fade:SetSmoothing("IN_OUT")
  local count = math.max(1, math.floor(
    math.abs(arc.to - arc.from) / PIECE_DEGREES + 0.5))
  local step = (arc.to - arc.from) / count
  local pieces = {}
  for i = 1, count do
    local piece = pulse:CreateTexture(nil, "ARTWORK")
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
  return { frame = frame, show = show, anim = anim, pieces = pieces }
end

local health = make_arc(v.health, v.health_color or { 0.9, 0.2, 0.2 })
local mana = make_arc(v.mana, v.mana_color or { 0.25, 0.5, 1 })

-- read(curve): the percent through the curve, maybe secret.
local function fill(arc, read)
  local combat = in_combat()
  local curve = show_curves[combat and "combat" or "rest"]
  local read_ok, shown = pcall(read, curve)
  if not (curve and read_ok and shown ~= nil and
          pcall(arc.show.SetAlpha, arc.show, shown)) then
    arc.show:SetAlpha(0)
  end
  if combat and not arc.anim:IsPlaying() then
    arc.anim:Play()
  elseif not combat and arc.anim:IsPlaying() then
    arc.anim:Stop()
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
-- 100%, which the curve's 0-100 half would read as low.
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
  fill(health, read_health)
end

local function update_mana()
  local shown = has_mana()
  mana.frame:SetShown(shown)
  if shown then
    fill(mana, read_mana)
  end
end

local events = CreateFrame("Frame")
events:RegisterUnitEvent("UNIT_HEALTH", "player")
events:RegisterUnitEvent("UNIT_MAXHEALTH", "player")
events:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
events:RegisterUnitEvent("UNIT_MAXPOWER", "player")
events:RegisterUnitEvent("UNIT_DISPLAYPOWER", "player")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(_, event)
  if event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" then
    update_health()
  elseif event == "PLAYER_ENTERING_WORLD" or event:find("^PLAYER_REGEN") then
    update_health()
    update_mana()
  else
    update_mana()
  end
end)
