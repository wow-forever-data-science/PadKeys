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

-- Points spent in talent tab i, whichever form GetTalentTabInfo returns
-- (classic: name, icon, points; newer: id, name, description, icon,
-- points).
local function tab_points(i)
  local ok, a, _, b, _, d = pcall(GetTalentTabInfo, i)
  if not ok then
    return 0
  end
  local points = type(a) == "number" and d or b
  if type(points) ~= "number" or is_secret(points) then
    return 0
  end
  return points
end

local function healer_by_talents()
  local _, class = UnitClass("player")
  local trees = HEAL_TREES[class]
  if not (trees and GetNumTalentTabs and GetTalentTabInfo) then
    return false
  end
  local best, best_points = nil, 0
  for i = 1, GetNumTalentTabs() do
    local points = tab_points(i)
    if points > best_points then
      best, best_points = i, points
    end
  end
  return best ~= nil and trees[best] == true
end

function ns.is_healer()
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
  return healer_by_talents()
end
