-- Your rage, energy or mana as a full ring around the pointer (Config.lua,
-- readout.power): a thin line between the swing hairline and the health
-- and mana arcs, filling clockwise from the top in the power's colour,
-- the empty part a faint track. It follows the power you use now, so a
-- druid's ring changes with the form.
--
-- In combat it always shows (in_combat). Out of combat only while it
-- matters: rage while you have any, energy while it isn't full, mana at
-- mana_low or less. Dead or a ghost: hidden. While it shows mana, the
-- mana arc (Vitals.lua) stays away, so mana isn't shown twice.
--
-- Power is secret, also out of combat, so it is drawn as the health and
-- mana arcs are (Vitals.lua): 72 pieces of 5 degrees (Media/Power.tga),
-- each piece's alpha a step curve that UnitPowerPercent evaluates, the
-- secret result straight into SetAlpha. Out of combat, whether it shows
-- is one more curve into the alpha of the frame around the pieces.

local ns = PadKeys
local c = ns.config.readout
local p = c.power
local readout = PadKeysReadout
if not (p and p.enabled and readout and C_CurveUtil and UnitPowerPercent) then
  return
end

local PIECE = "Interface\\AddOns\\PadKeys_Readout\\Media\\Power"
local PIECES = 72
local MANA = Enum and Enum.PowerType and Enum.PowerType.Mana or 0

local E = 0.0001

-- A curve over the percent as 0-1 (CurveConstants), with the same points
-- again over 0-100, as Vitals.lua keeps both.
local function curve_of(points)
  local ok, curve = pcall(function()
    local curve = C_CurveUtil.CreateCurve()
    for _, point in ipairs(points) do
      curve:AddPoint(point[1], point[2])
    end
    curve:AddPoint(1 + E, points[1][2])
    for _, point in ipairs(points) do
      if point[1] * 100 > 1 + E then
        curve:AddPoint(point[1] * 100, point[2])
      end
    end
    return curve
  end)
  return ok and curve or nil
end
local track_alpha, lit_alpha = p.track_alpha or 0.15, p.alpha or 0.85

-- Out of combat, by power: 1 while it matters, else 0.
local mana_low = p.mana_low or 0.6
local SHOW = {
  mana = curve_of({ { 0, 1 }, { mana_low, 1 }, { mana_low + E, 0 }, { 1, 0 } }),
  rage = curve_of({ { 0, 0 }, { E, 1 }, { 1, 1 } }),
  energy = curve_of({ { 0, 1 }, { 1 - E, 1 }, { 1, 0 } }),
}

local part = ns.readout_part("power", "power.enabled")
local frame = CreateFrame("Frame", "PadKeysReadoutPower", part)
local size = p.size or 68
frame:SetSize(size, size)
frame:SetPoint("CENTER", readout, "CENTER")
frame:EnableMouse(false)

local show = CreateFrame("Frame", nil, frame)
show:SetAllPoints()
show:SetAlpha(0)

-- Piece i lit from (i - 0.5) / PIECES of the power on.
local pieces = {}
for i = 1, PIECES do
  local share = (i - 0.5) / PIECES
  local t = show:CreateTexture(nil, "ARTWORK")
  t:SetAllPoints()
  t:SetTexture(PIECE)
  t:SetRotation(math.rad(90 - (i - 0.5) * 360 / PIECES))
  pieces[i] = {
    texture = t,
    curve = curve_of({ { 0, track_alpha }, { share - E, track_alpha },
                       { share, lit_alpha }, { 1, lit_alpha } }),
  }
end

local COLORS = p.colors or {}
local function power_now()
  local ok, kind, token = pcall(UnitPowerType, "player")
  if not ok or (issecretvalue and issecretvalue(kind)) then
    return MANA, "MANA"
  end
  return kind, token
end

-- Whether the ring is on (the part); Vitals.lua stacks the mana arc
-- outside it in a form.
function ns.power_ring_shown()
  return part:IsShown()
end

-- Whether the ring shows mana now: the mana arc keeps away then.
function ns.power_ring_shows_mana()
  return part:IsShown() and power_now() == MANA
end

local function in_combat()
  return InCombatLockdown() or UnitAffectingCombat("player")
end

local function update()
  local kind, token = power_now()
  local color = COLORS[token] or COLORS.MANA or { 0.25, 0.5, 1 }
  for _, piece in ipairs(pieces) do
    -- The colour before the alpha: setting the colour sets the alpha too.
    piece.texture:SetVertexColor(color[1], color[2], color[3])
  end
  local ok_max, max = pcall(UnitPowerMax, "player", kind)
  if UnitIsDeadOrGhost("player") or (ok_max and max ~= nil and
     not (issecretvalue and issecretvalue(max)) and max == 0) then
    show:SetAlpha(0)
    return
  end
  if p.in_combat ~= false and in_combat() then
    show:SetAlpha(1)
  else
    local curve = SHOW[(token or ""):lower()] or SHOW.mana
    local ok, alpha = pcall(UnitPowerPercent, "player", kind, false, curve)
    if not (ok and alpha ~= nil and pcall(show.SetAlpha, show, alpha)) then
      show:SetAlpha(0)
      return
    end
  end
  for _, piece in ipairs(pieces) do
    local ok, alpha = pcall(UnitPowerPercent, "player", kind, false,
                            piece.curve)
    if ok and alpha ~= nil then
      piece.texture:SetAlpha(alpha)
    end
  end
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "UNIT_POWER_UPDATE", "UNIT_POWER_FREQUENT",
                         "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER" }) do
  pcall(events.RegisterUnitEvent, events, event, "player")
end
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_DISABLED",
                         "PLAYER_REGEN_ENABLED", "PLAYER_DEAD",
                         "PLAYER_ALIVE", "PLAYER_UNGHOST" }) do
  events:RegisterEvent(event)
end
events:SetScript("OnEvent", update)
