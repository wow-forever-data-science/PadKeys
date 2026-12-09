-- Your health and mana as two thin arcs around the pointer (Config.lua,
-- readout.vitals), just outside the G wheel's consumables, where the
-- potions sit: health red lower right (the healing potion), mana blue
-- lower left (the mana potion). Each arc fills from its bottom end; the
-- empty part stays as a faint track. No mana (a warrior, a rogue): no
-- mana arc.
--
-- Health and mana are secret, also out of combat, and addon code may not
-- compare them. So each arc is a row of small pieces, and each piece's
-- alpha is a step curve (lit at or above its share of the arc, else the
-- track) that UnitHealthPercent / UnitPowerPercent evaluate; the secret
-- result goes straight to SetAlpha, as PadKeys_Radial's lights do.

local ns = PadKeys
local c = ns.config.readout
local v = c.vitals
local readout = PadKeysReadout
if not (v and v.enabled and readout and C_CurveUtil and UnitHealthPercent) then
  return
end

local MANA = Enum and Enum.PowerType and Enum.PowerType.Mana or 0
local PIECES = v.pieces or 24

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

-- One arc: pieces from `from` to `to` degrees (counter-clockwise from
-- east), filling in that order.
local function make_arc(arc, color)
  local frame = CreateFrame("Frame", nil, readout)
  frame:SetAllPoints()
  local size = v.thickness or 3
  local pieces = {}
  for i = 1, PIECES do
    local degrees = arc.from + (arc.to - arc.from) * (i - 0.5) / PIECES
    local radians = math.rad(degrees)
    local piece = frame:CreateTexture(nil, "ARTWORK")
    piece:SetSize(size, size)
    piece:SetPoint("CENTER", readout, "CENTER",
                   v.radius * math.cos(radians), v.radius * math.sin(radians))
    -- The colour before the alpha: setting the colour sets the alpha too.
    piece:SetColorTexture(color[1], color[2], color[3], 1)
    piece:SetAlpha(v.track_alpha or 0.15)
    pieces[i] = {
      texture = piece,
      curve = step_curve((i - 0.5) / PIECES, v.track_alpha or 0.15,
                         v.alpha or 0.9),
    }
  end
  return { frame = frame, pieces = pieces }
end

local health = make_arc(v.health, v.health_color or { 0.9, 0.2, 0.2 })
local mana = make_arc(v.mana, v.mana_color or { 0.25, 0.5, 1 })

-- read(curve): the percent through the curve, maybe secret.
local function fill(arc, read)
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
events:SetScript("OnEvent", function(_, event)
  if event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" then
    update_health()
  elseif event == "PLAYER_ENTERING_WORLD" then
    update_health()
    update_mana()
  else
    update_mana()
  end
end)
