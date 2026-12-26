-- Who each enemy targets, as a small name at the bottom right of its
-- nameplate's health bar (Config.lua, combattext.plate_target): a mob on
-- your pet shows your pet's name. Gone while it targets nobody.
--
-- The name may be secret (UnitName of "nameplate1target"): it goes
-- straight into SetText, which takes secret text, and is never compared.
-- Whether there is a target is UnitExists, a plain flag (if the client
-- ever hides it, the label shows, empty without a target). Updated on
-- UNIT_TARGET for the nameplate units and every `every` seconds, in case
-- the client doesn't send it for them. Nothing takes the mouse.

local ns = PadKeys
local p = ns.config.combattext.plate_target
if not (p and p.enabled and C_NamePlate) then
  return
end

local labels = {} -- labels[unit] = font string, for the plates shown now
local spare = {}

local function health_bar(unit)
  local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
  if not (ok and plate) then
    return nil
  end
  local unit_frame = plate.UnitFrame
  if unit_frame then
    local container = unit_frame.HealthBarsContainer
    return unit_frame.healthBar or (container and container.healthBar)
      or unit_frame
  end
  return plate
end

local function is_secret(v)
  return issecretvalue and issecretvalue(v)
end

-- A secret answer counts as an enemy (it is never compared).
local function enemy(unit)
  local ok, can = pcall(UnitCanAttack, "player", unit)
  return ok and (is_secret(can) or can == true)
end

local function update(unit)
  local label = labels[unit]
  if not label then
    return
  end
  local target = unit .. "target"
  local exists = UnitExists(target)
  if is_secret(exists) or exists then
    label:SetText(UnitName(target))
    label:Show()
  else
    label:Hide()
  end
end

local holder = CreateFrame("Frame", nil, UIParent)
holder:SetAllPoints()
holder:EnableMouse(false)

local function add(unit)
  if labels[unit] or not enemy(unit) then
    return
  end
  local bar = health_bar(unit)
  if not bar then
    return
  end
  local label = table.remove(spare) or ns.text(holder, p.size or 13, "light")
  label:ClearAllPoints()
  label:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", p.x or 0, p.y or -1)
  labels[unit] = label
  update(unit)
end

local function remove(unit)
  local label = labels[unit]
  if label then
    label:Hide()
    labels[unit] = nil
    spare[#spare + 1] = label
  end
end

local events = CreateFrame("Frame")
events:RegisterEvent("NAME_PLATE_UNIT_ADDED")
events:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
events:RegisterEvent("UNIT_TARGET")
events:SetScript("OnEvent", function(_, event, unit)
  if event == "NAME_PLATE_UNIT_ADDED" then
    add(unit)
  elseif event == "NAME_PLATE_UNIT_REMOVED" then
    remove(unit)
  else
    update(unit)
  end
end)

local wait = 0
events:SetScript("OnUpdate", function(_, elapsed)
  wait = wait - elapsed
  if wait > 0 then
    return
  end
  wait = p.every or 0.25
  for unit in pairs(labels) do
    update(unit)
  end
end)
