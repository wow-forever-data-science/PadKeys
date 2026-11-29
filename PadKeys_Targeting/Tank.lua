-- Target the tank: one key (Config.lua, tank) targets your group's tank.
--
-- Who the tank is gets decided out of combat, by insecure code, and
-- handed to a secure button as unit attributes, the way Blizzard's raid
-- frames get their units. First match wins:
--   1. a member with the tank role, or the raid's main tank
--   2. none: a member of level 40 or more who looks like a tank, by
--      talents (most points in Protection, or Feral for druids), Bear or
--      Dire Bear Form, or Righteous Fury; the most max health wins
--   3. none: the melee member (warrior, paladin, rogue, druid, shaman, not
--      a known healer) with the most max health, as a backup
-- In combat the button can't learn anything new: it targets the tank from
-- 1 or 2. Without one, it targets the ally your enemy target is attacking
-- (the one taking its hits), else the backup from 3. Those checks are
-- macro conditions (SecureCmdOptionParse), the same a /target macro can
-- make, so nothing here picks a target from information a macro couldn't
-- use. Health in combat is secret anyway, so "who is taking damage" is
-- the enemy's own target.
--
-- Talents of other players need an inspect. Out of combat, one member at a
-- time and never while Blizzard's inspect window is open, the button asks
-- for one (NotifyInspect, as inspecting by hand does) and keeps the result
-- for that character.

local ns = PadKeys

_G["BINDING_NAME_CLICK PadKeysTargetTank:LeftButton"] =
  "Target the tank (role, else a tank by talents or form, else who the enemy hits)"

local cfg = ns.config.tank

-- Runs in the restricted environment, with self = the button.
local ON_CLICK = [[
  local tank = self:GetAttribute("tank")
  local unit
  -- A dead tank only out of combat (to resurrect them).
  if tank and SecureCmdOptionParse(
      "[@" .. tank .. ",exists,nodead] 1; [@" .. tank .. ",exists,nocombat] 1") then
    unit = tank
  elseif SecureCmdOptionParse("[harm,nodead] 1") and SecureCmdOptionParse("[@targettarget,help,nodead] 1") then
    unit = "targettarget"
  else
    local backup = self:GetAttribute("backup")
    if backup and SecureCmdOptionParse("[@" .. backup .. ",exists] 1") then
      unit = backup
    end
  end
  if not unit then
    return false
  end
  self:SetAttribute("unit", unit)
]]

local header = CreateFrame("Frame", "PadKeysTankHeader", UIParent,
                           "SecureHandlerBaseTemplate")

local button = CreateFrame("Button", "PadKeysTargetTank", UIParent,
                           "SecureActionButtonTemplate")
button:RegisterForClicks("AnyDown")
button:SetAttribute("useOnKeyDown", true)
button:SetAttribute("type", "target")
SecureHandlerWrapScript(button, "OnClick", header, ON_CLICK)

-- --- Who is who --------------------------------------------------------------

-- Talent tab that makes a tank, and tabs that make a healer.
local TANK_TREE = { WARRIOR = 3, PALADIN = 2, DRUID = 2 }
local HEAL_TREES = {
  PRIEST = { [1] = true, [2] = true },
  PALADIN = { [1] = true },
  DRUID = { [3] = true },
  SHAMAN = { [3] = true },
}
local MELEE = { WARRIOR = true, PALADIN = true, ROGUE = true, DRUID = true,
                SHAMAN = true }
-- Righteous Fury, Bear Form, Dire Bear Form.
local TANK_AURAS = { 25780, 5487, 9634 }

local function is_secret(v)
  return issecretvalue and issecretvalue(v)
end

local function plain_number(v)
  if type(v) == "number" and not is_secret(v) then
    return v
  end
  return 0
end

local function spell_name(id)
  return C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)
    or GetSpellInfo and (GetSpellInfo(id))
end

-- Talent tree with the most points, per character (GUID): from an inspect.
local trees = {}

local function inspected_tree()
  if not (GetNumTalentTabs and GetTalentTabInfo) then
    return nil
  end
  local best, best_points = nil, 0
  for i = 1, GetNumTalentTabs(true) or 3 do
    -- classic: name, icon, points; newer: id, name, description, icon, points
    local ok, a, _, b, _, d = pcall(GetTalentTabInfo, i, true)
    local points = ok and plain_number(type(a) == "number" and d or b) or 0
    if points > best_points then
      best, best_points = i, points
    end
  end
  return best
end

local function has_tank_aura(unit)
  if not (C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName) then
    return false
  end
  for _, id in ipairs(TANK_AURAS) do
    local name = spell_name(id)
    if name then
      local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName, unit, name,
                             "HELPFUL")
      if ok and aura then
        return true
      end
    end
  end
  return false
end

local function group_units()
  local units = {}
  if IsInRaid() then
    for i = 1, GetNumGroupMembers() do
      local unit = "raid" .. i
      if UnitExists(unit) and not UnitIsUnit(unit, "player") then
        units[#units + 1] = unit
      end
    end
  else
    for i = 1, 4 do
      local unit = "party" .. i
      if UnitExists(unit) then
        units[#units + 1] = unit
      end
    end
  end
  return units
end

local function assigned_tank(unit)
  if UnitGroupRolesAssigned and UnitGroupRolesAssigned(unit) == "TANK" then
    return true
  end
  return GetPartyAssignment and GetPartyAssignment("MAINTANK", unit) and true
    or false
end

local function looks_like_tank(unit, class)
  if plain_number(UnitLevel(unit)) < cfg.spec_level then
    return false
  end
  local tree = trees[UnitGUID(unit)]
  if tree then
    return TANK_TREE[class] == tree
  end
  return has_tank_aura(unit)
end

local function known_healer(unit, class)
  local tree = trees[UnitGUID(unit)]
  return tree ~= nil and HEAL_TREES[class] ~= nil and HEAL_TREES[class][tree]
    == true
end

-- Returns tank unit (or nil), backup unit (or nil), and why, for /pktank.
local function pick()
  local units = group_units()
  for _, unit in ipairs(units) do
    if assigned_tank(unit) then
      return unit, nil, "tank role or main tank"
    end
  end
  local best, best_hp
  local backup, backup_hp
  for _, unit in ipairs(units) do
    local _, class = UnitClass(unit)
    local hp = plain_number(UnitHealthMax(unit))
    if class and looks_like_tank(unit, class) and (not best or hp > best_hp) then
      best, best_hp = unit, hp
    end
    if class and MELEE[class] and not known_healer(unit, class)
        and (not backup or hp > backup_hp) then
      backup, backup_hp = unit, hp
    end
  end
  if best then
    return best, nil, "talents, form or Righteous Fury"
  end
  return nil, backup, "no tank found"
end

local pending = false
local last_why

local function refresh()
  if InCombatLockdown() then
    pending = true
    return
  end
  pending = false
  local tank, backup, why = pick()
  button:SetAttribute("tank", tank)
  button:SetAttribute("backup", backup)
  last_why = why
end

-- Several events come at once (a roster change, auras): refresh once.
local queued = false
local function queue_refresh()
  if queued then
    return
  end
  queued = true
  C_Timer.After(0.5, function()
    queued = false
    refresh()
  end)
end

-- --- Inspects ----------------------------------------------------------------

local inspecting -- GUID asked for, waiting for INSPECT_READY
local asked = {}  -- GUID -> time of the last ask, so a miss is retried later

local function next_inspect()
  if inspecting or InCombatLockdown() or not (NotifyInspect and CanInspect) then
    return
  end
  if InspectFrame and InspectFrame:IsShown() then
    return
  end
  for _, unit in ipairs(group_units()) do
    local guid = UnitGUID(unit)
    local _, class = UnitClass(unit)
    if guid and not trees[guid] and (TANK_TREE[class] or HEAL_TREES[class])
        and (not asked[guid] or GetTime() - asked[guid] > 30)
        and UnitIsConnected(unit) and CanInspect(unit)
        and plain_number(UnitLevel(unit)) >= 10 then
      inspecting, asked[guid] = guid, GetTime()
      NotifyInspect(unit)
      -- No answer (out of range after all): move on.
      C_Timer.After(5, function()
        if inspecting == guid then
          inspecting = nil
          next_inspect()
        end
      end)
      return
    end
  end
end

-- --- Events ------------------------------------------------------------------

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("GROUP_ROSTER_UPDATE")
events:RegisterEvent("PLAYER_ROLES_ASSIGNED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("UNIT_LEVEL")
events:RegisterEvent("UNIT_MAXHEALTH")
events:RegisterEvent("UNIT_AURA")
events:RegisterEvent("INSPECT_READY")
events:SetScript("OnEvent", function(_, event, arg)
  if event == "INSPECT_READY" then
    if arg and arg == inspecting then
      trees[arg] = inspected_tree()
      inspecting = nil
      if ClearInspectPlayer and not (InspectFrame and InspectFrame:IsShown()) then
        ClearInspectPlayer()
      end
      queue_refresh()
    end
    next_inspect()
    return
  end
  if (event == "UNIT_AURA" or event == "UNIT_MAXHEALTH" or event == "UNIT_LEVEL")
      and not (arg and (arg:match("^party%d") or arg:match("^raid%d"))) then
    return
  end
  if InCombatLockdown() then
    pending = true
    return
  end
  if event == "PLAYER_REGEN_ENABLED" and not pending then
    next_inspect()
    return
  end
  queue_refresh()
  if event ~= "UNIT_AURA" and event ~= "UNIT_MAXHEALTH" then
    next_inspect()
  end
end)

-- /pktank: who the key targets now, and why.
SLASH_PADKEYSTANK1 = "/pktank"
SlashCmdList.PADKEYSTANK = function()
  if not InCombatLockdown() then
    refresh()
  end
  local tank = button:GetAttribute("tank")
  local backup = button:GetAttribute("backup")
  if tank then
    ns.say(format("tank key: %s (%s)", UnitName(tank) or tank, last_why or "?"))
  elseif backup then
    ns.say(format("tank key: no tank found; the ally your enemy hits, else %s",
                  UnitName(backup) or backup))
  else
    ns.say("tank key: no tank found; the ally your enemy hits")
  end
end
