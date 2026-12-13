-- A buff you need that is missing, in combat, just above the pointer
-- (Config.lua, readout.missing): its icon with a red frame, e.g. Aspect
-- of the Hawk for a hunter, or a seal for a paladin with none on (any
-- seal will do; the icon is the seal you cast last). Out of combat the
-- buff bar (PadKeys_Combat) shows the hawk, with a click to cast it.
--
-- Buffs are secret in combat and addon code can't read them, so which
-- buff of the group is on you is read out of combat, then followed
-- through combat by your own casts (UNIT_SPELLCAST_SUCCEEDED): casting
-- another aspect replaces the hawk. Death clears it. A seal ends on
-- Judgement or when its time runs out, timed from your cast. A buff
-- cancelled in combat is only seen as combat ends, as on
-- PadKeys_Portrait. Nothing here is secure, and nothing takes the mouse.

local ns = PadKeys
local c = ns.config.readout
local m = c.missing
local readout = PadKeysReadout
local _, class = UnitClass("player")
local need = m and m.enabled and m.buffs and m.buffs[class]
if not (need and readout) then
  return
end

local function is_secret(v)
  return issecretvalue and issecretvalue(v)
end

local function spell_name(id)
  if C_Spell and C_Spell.GetSpellName then
    return C_Spell.GetSpellName(id)
  end
  return GetSpellInfo and (GetSpellInfo(id))
end

local function spell_texture(id)
  if C_Spell and C_Spell.GetSpellTexture then
    return C_Spell.GetSpellTexture(id)
  end
  return GetSpellTexture and GetSpellTexture(id)
end

local function knows(id)
  if IsPlayerSpell and IsPlayerSpell(id) then
    return true
  end
  return IsSpellKnown and IsSpellKnown(id) or false
end

-- The group's names (every rank shares its name), filled once the client
-- has them.
local names = {}
local function group_names()
  if not next(names) then
    for _, id in ipairs(need.group or { need.spell }) do
      local name = spell_name(id)
      if name then
        names[name] = true
      end
    end
  end
  return names
end

local size = m.size or 29
local frame = CreateFrame("Frame", nil, readout)
frame:SetSize(size, size)
frame:SetPoint(m.point or "BOTTOM", readout, "CENTER", m.x or 0, m.y or 22)
frame:EnableMouse(false)
local edge = frame:CreateTexture(nil, "BACKGROUND")
edge:SetPoint("TOPLEFT", -2, 2)
edge:SetPoint("BOTTOMRIGHT", 2, -2)
edge:SetColorTexture(0.9, 0.1, 0.1, 1)
if c.rounded then
  ns.round(frame, edge, -2)
end
local icon = frame:CreateTexture(nil, "ARTWORK")
ns.fit_icon(frame, icon)
if c.rounded then
  ns.round(frame, icon, 1)
end
ns.icon(icon)
frame:Hide()

-- The group's buff on you: its name, false for none, nil not known yet.
local active
-- With `any`, the icon: the group's spell you cast last, else the first
-- one you know.
local shown_spell

-- With `any`, the first spell of the group you know (any rank: a rank's
-- ID can differ from the group's), else nil.
local function known_of_group()
  for _, id in ipairs(need.group or { need.spell }) do
    if knows(id) then
      return id
    end
  end
  for name in pairs(group_names()) do
    local info = C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(name)
    if info and info.spellID and knows(info.spellID) then
      return info.spellID
    end
  end
end

local function read_auras()
  if InCombatLockdown() then
    return
  end
  local group = group_names()
  local found = false
  local ok = pcall(function()
    for i = 1, 40 do
      local aura = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
      if not aura then
        break
      end
      if group[aura.name] then
        found = aura.name
        if need.any and aura.spellId and not is_secret(aura.spellId) then
          shown_spell = aura.spellId
        end
        return
      end
    end
  end)
  if ok then
    active = found
  end
end

local function in_combat()
  return InCombatLockdown() or UnitAffectingCombat("player")
end

local function update()
  local name = spell_name(need.spell)
  local missing
  if need.any then
    missing = active == false
  else
    missing = active ~= nil and active ~= name
  end
  local known
  if need.any then
    known = shown_spell or known_of_group()
  else
    known = knows(need.spell) and need.spell
  end
  local on = in_combat() and known and (need.any or name) and missing and
             not UnitIsDeadOrGhost("player")
  if on then
    icon:SetTexture(spell_texture(known))
  end
  frame:SetShown(on and true or false)
end

-- need.lasts: the buff ends that many seconds after its cast; a later
-- cast restarts the count.
local cast_count = 0
local function time_out()
  cast_count = cast_count + 1
  local cast = cast_count
  C_Timer.After(need.lasts, function()
    if cast == cast_count and in_combat() then
      active = false
      update()
    end
  end)
end

-- need.ends_on: spells whose cast uses the buff up.
local ends_on = {}
for _, id in ipairs(need.ends_on or {}) do
  ends_on[id] = true
end
local end_names = {}
local function ends_it(name)
  if not next(end_names) then
    for id in pairs(ends_on) do
      local n = spell_name(id)
      if n then
        end_names[n] = true
      end
    end
  end
  return end_names[name]
end

local events = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_DISABLED",
                         "PLAYER_REGEN_ENABLED", "PLAYER_DEAD", "SPELLS_CHANGED" }) do
  events:RegisterEvent(event)
end
events:RegisterUnitEvent("UNIT_AURA", "player")
events:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
events:SetScript("OnEvent", function(_, event, _, _, spell_id)
  if event == "UNIT_SPELLCAST_SUCCEEDED" then
    -- A cast of one of the group makes it the one on you.
    local name = spell_id and not is_secret(spell_id) and spell_name(spell_id)
    if name and not is_secret(name) and group_names()[name] then
      active = name
      if need.any then
        shown_spell = spell_id
      end
      if need.lasts then
        time_out()
      end
    elseif name and not is_secret(name) and ends_it(name) then
      active = false
    end
  elseif event == "PLAYER_DEAD" then
    active = false
  else
    read_auras()
  end
  update()
end)
