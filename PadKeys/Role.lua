-- Your role, shared by the PadKeys addons (ns.is_healer): the group frame
-- layouts (PadKeys_Fade) and the consumables on the buff bar
-- (PadKeys_Combat). ns.config.role decides it yourself; "auto" takes the
-- role you hold in the group (dungeon finder or the leader's pick), else
-- your talents: most points in Holy (priest, paladin), Discipline
-- (priest) or Restoration (druid, shaman).

local _, ns = ...

local HEAL_TREES = {
  PRIEST = { [1] = true, [2] = true },
  PALADIN = { [1] = true },
  DRUID = { [3] = true },
  SHAMAN = { [3] = true },
}

local function is_secret(v)
  return issecretvalue and issecretvalue(v)
end

local function plain_points(v)
  if type(v) ~= "number" or is_secret(v) then
    return 0
  end
  return v
end

-- Talent tab i: points spent in it and its name. `inspect`: the
-- inspected unit's. C_SpecializationInfo first: on this client
-- GetTalentTabInfo is a deprecation fallback Blizzard loads only with the
-- loadDeprecationFallbacks CVar, and GetNumTalentTabs is gone, so the
-- tree was never known (it read as Enhancement for a shaman).
function ns.talent_tab(i, inspect)
  local info = C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo
  if info then
    local ok, _, name, _, _, _, _, points = pcall(info, i, inspect or false, false)
    if ok then
      return plain_points(points), name
    end
  end
  if GetTalentTabInfo then
    -- classic: name, icon, points; newer: id, name, description, icon, points
    local ok, a, b, c, _, e = pcall(GetTalentTabInfo, i, inspect)
    if ok then
      if type(a) == "number" then
        return plain_points(e), b
      end
      return plain_points(c), a
    end
  end
  return 0, nil
end

-- How many talent tabs your class has (3 when the client won't say).
local function tab_count(inspect)
  local count = C_SpecializationInfo and
    C_SpecializationInfo.GetNumSpecializationsForClassID
  if count and not inspect then
    local ok, n = pcall(count, select(3, UnitClass("player")))
    if ok and plain_points(n) > 0 then
      return n
    end
  end
  if GetNumTalentTabs then
    local ok, n = pcall(GetNumTalentTabs, inspect)
    if ok and plain_points(n) > 0 then
      return n
    end
  end
  return 3
end

-- The talent tab with the most points, or nil before the first point.
-- `inspect`: the inspected unit's.
function ns.talent_tree(inspect)
  local best, best_points = nil, 0
  for i = 1, tab_count(inspect) do
    local points = ns.talent_tab(i, inspect)
    if points > best_points then
      best, best_points = i, points
    end
  end
  return best
end

local function healer_by_talents()
  local _, class = UnitClass("player")
  local trees = HEAL_TREES[class]
  local best = ns.talent_tree()
  return trees ~= nil and best ~= nil and trees[best] == true
end

-- true / false when you are flagged: ns.config.role, else the role you
-- hold in the group; nil when neither says.
function ns.flagged_healer()
  local role = ns.config.role
  if role == "healer" then
    return true
  elseif role == "other" then
    return false
  end
  local assigned = UnitGroupRolesAssigned and UnitGroupRolesAssigned("player")
  if assigned == "HEALER" then
    return true
  elseif assigned == "TANK" or assigned == "DAMAGER" then
    return false
  end
  return nil
end

function ns.is_healer()
  local flagged = ns.flagged_healer()
  if flagged ~= nil then
    return flagged
  end
  return healer_by_talents()
end
