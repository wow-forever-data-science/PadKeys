-- Your health and mana out of combat (Config.lua, readout.vitals): two
-- small bars with the percent beside them, next to the G wheel's food and
-- drink out of combat (its rest set: food north-east, drink east), right
-- of those icons. Health red beside the food, mana blue beside the drink.
-- Each shows while it isn't full; combat hides both. No mana (a warrior,
-- a rogue): no mana bar.
--
-- Health and mana are secret, also out of combat, and addon code may not
-- compare them or do arithmetic on them. The widgets take them as they
-- are: the bar's SetValue the percent (0-1), the text's SetFormattedText
-- the percent scaled to 0-100 by Blizzard's curve (CurveConstants.
-- ScaleTo100). Whether a bar shows is a curve too (1 while not full, else
-- 0), into the bar's alpha.

local ns = PadKeys
local c = ns.config.readout
local v = c.vitals
local readout = PadKeysReadout
if not (v and v.enabled and readout and C_CurveUtil and UnitHealthPercent) then
  return
end

local MANA = Enum and Enum.PowerType and Enum.PowerType.Mana or 0
local BAR = "Interface\\Buttons\\WHITE8X8"

local function is_secret(value)
  return issecretvalue and issecretvalue(value)
end

local function in_combat()
  return InCombatLockdown() or UnitAffectingCombat("player")
end

-- 1 under full, else 0.
local not_full = (function()
  local ok, curve = pcall(function()
    local curve = C_CurveUtil.CreateCurve()
    curve:AddPoint(0, 1)
    curve:AddPoint(1 - 0.0001, 1)
    curve:AddPoint(1, 0)
    return curve
  end)
  return ok and curve or nil
end)()

local to_100 = CurveConstants and CurveConstants.ScaleTo100

local function make_bar(place, color)
  local holder = CreateFrame("Frame", nil, readout)
  holder:SetSize(v.width or 40, v.height or 5)
  holder:SetPoint("LEFT", readout, "CENTER", place.x, place.y)
  holder:SetAlpha(0)
  ns.box(holder, 0.6)
  local bar = CreateFrame("StatusBar", nil, holder)
  bar:SetPoint("TOPLEFT", 1, -1)
  bar:SetPoint("BOTTOMRIGHT", -1, 1)
  bar:SetStatusBarTexture(BAR)
  bar:SetStatusBarColor(color[1], color[2], color[3])
  bar:SetMinMaxValues(0, 1)
  local text = ns.text(holder, v.text_size or 10, "white")
  text:SetPoint("LEFT", holder, "RIGHT", 4, 0)
  return { holder = holder, bar = bar, text = text }
end

local health = make_bar(v.health, v.health_color or { 0.9, 0.2, 0.2 })
local mana = make_bar(v.mana, v.mana_color or { 0.25, 0.5, 1 })

-- read(curve): the percent (0-1), or through the curve; maybe secret.
local function fill(b, read)
  if in_combat() then
    b.holder:SetAlpha(0)
    return
  end
  local ok, shown = pcall(read, not_full)
  if not (not_full and ok and shown ~= nil and
          pcall(b.holder.SetAlpha, b.holder, shown)) then
    b.holder:SetAlpha(0)
    return
  end
  local okv, value = pcall(read)
  if okv and value ~= nil then
    pcall(b.bar.SetValue, b.bar, value)
  end
  local okt, percent = pcall(read, to_100)
  if not (to_100 and okt and percent ~= nil and
          pcall(b.text.SetFormattedText, b.text, "%.0f%%", percent)) then
    b.text:SetText("")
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
  fill(health, read_health)
end

local function update_mana()
  local shown = has_mana()
  mana.holder:SetShown(shown)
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
