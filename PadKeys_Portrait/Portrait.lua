-- Your player portrait shows what you are in, so a hidden buff frame still
-- tells you: the active stance or form (warrior stances, druid forms,
-- rogue stealth), else the active hunter aspect or paladin aura, else your
-- class icon (Config.lua). A paladin seal shows over all of these.
--
-- Stances and forms come from the stance bar's own flags
-- (GetShapeshiftFormInfo), plain in combat too; the icon is the form's
-- spell, as the stance bar shows the same "active" glow for every form.
-- Paladin auras are forms on this client. Aspects and auras are
-- buffs: auras are secret in combat, so they are read out of combat only.
-- In combat your own cast of an aspect or aura switches the icon instead
-- (UNIT_SPELLCAST_SUCCEEDED); one cancelled in combat shows as combat ends.
-- A seal cast in combat shows until Judgement uses it up or its 30 s run
-- out. A seal's time left shows as a round swipe and a countdown.
--
-- The icon is a texture of ours on top of Blizzard's portrait, in the same
-- frame and layer; Blizzard's portrait is only made see-through, so its
-- own updates never fight ours. Nothing here is secure.

local ns = PadKeys
local c = ns.config.portrait

local portrait = PlayerFrame and (PlayerFrame.PlayerFrameContainer
  and PlayerFrame.PlayerFrameContainer.PlayerPortrait or PlayerPortrait)
if not portrait then
  return
end

local _, class = UnitClass("player")

-- Buffs that act like a stance, matched by name (every rank shares it).
local BUFF_STANCES = {
  HUNTER = {
    13165, 13163, 5118, 13159, 13161, 20043,          -- Hawk, Monkey, Cheetah, Pack, Beast, Wild
  },
  PALADIN = {
    465, 7294, 19746, 19876, 19888, 19891, 20218,     -- Devotion, Retribution, Concentration,
  },                                                  -- Shadow, Frost, Fire Resistance, Sanctity
}

-- Paladin seals, shown over the aura while one is up.
local SEALS = {
  20154, 21082, 20165, 20166, 20164, 20375,           -- Righteousness, the Crusader, Light,
}                                                     -- Wisdom, Justice, Command
local JUDGEMENT = 20271
local SEAL_SECONDS = 30

local function spell_name(id)
  if C_Spell and C_Spell.GetSpellName then
    return C_Spell.GetSpellName(id)
  end
  return GetSpellInfo and (GetSpellInfo(id))
end

local buff_names = {}
for _, id in ipairs(BUFF_STANCES[class] or {}) do
  local name = spell_name(id)
  if name then
    buff_names[name] = true
  end
end

local seal_names = {}
if class == "PALADIN" then
  for _, id in ipairs(SEALS) do
    local name = spell_name(id)
    if name then
      seal_names[name] = true
    end
  end
end
local judgement_name = class == "PALADIN" and spell_name(JUDGEMENT)

-- The icon, round like the portrait it covers.
local parent = portrait:GetParent()
local layer, sublevel = portrait:GetDrawLayer()
local icon = parent:CreateTexture(nil, layer, nil, sublevel)
icon:SetAllPoints(portrait)
local mask = parent:CreateMaskTexture()
mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask",
                "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
mask:SetAllPoints(portrait)
icon:AddMaskTexture(mask)
icon:Hide()

-- The seal's time left; our own cast times are plain numbers.
local timer = CreateFrame("Cooldown", nil, parent, "CooldownFrameTemplate")
timer:SetAllPoints(portrait)
timer:SetDrawEdge(false)
timer:SetDrawBling(false)
timer:SetReverse(true)
timer:SetSwipeColor(0, 0, 0, 0.6)
pcall(timer.SetSwipeTexture, timer, "Interface\\CharacterFrame\\TempPortraitAlphaMask")
pcall(timer.SetUseCircularEdge, timer, true)
timer:SetHideCountdownNumbers(false)
local countdown = timer.GetCountdownFontString and timer:GetCountdownFontString()
if countdown then
  ns.style(countdown, c.seal_countdown_size or 28, nil, true)
end
timer:Hide()

local function show_icon(texture)
  icon:SetTexture(texture)
  local t = ns.ICON_TRIM
  icon:SetTexCoord(t, 1 - t, t, 1 - t)
  ns.icon(icon)
  icon:Show()
  portrait:SetAlpha(0)
end

local function show_fallback()
  local atlas = c.fallback == "class" and GetClassAtlas and GetClassAtlas(class)
  if atlas then
    icon:SetAtlas(atlas)
    icon:SetDesaturated(false)
    icon:Show()
    portrait:SetAlpha(0)
  else
    icon:Hide()
    portrait:SetAlpha(1)
  end
end

local function spell_texture(id)
  if C_Spell and C_Spell.GetSpellTexture then
    return C_Spell.GetSpellTexture(id)
  end
  return GetSpellTexture and GetSpellTexture(id)
end

local function stance_icon()
  for i = 1, GetNumShapeshiftForms() do
    local texture, active, _, spell_id = GetShapeshiftFormInfo(i)
    if active then
      return spell_id and spell_texture(spell_id) or texture
    end
  end
end

-- The last aspect, aura and seal seen out of combat; kept through combat.
local buff_icon, seal_icon
local seal_start, seal_duration

local function is_secret(v)
  return issecretvalue and issecretvalue(v)
end

local function read_buffs()
  if not (c.buffs and next(buff_names)) or InCombatLockdown() then
    return
  end
  local found, seal, start, duration
  pcall(function()
    for i = 1, 40 do
      local aura = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
      if not aura then
        break
      end
      if buff_names[aura.name] then
        found = found or aura.icon
      elseif seal_names[aura.name] and not seal then
        seal = aura.icon
        if not is_secret(aura.duration) and not is_secret(aura.expirationTime)
            and aura.duration > 0 then
          start, duration = aura.expirationTime - aura.duration, aura.duration
        end
      end
    end
  end)
  buff_icon, seal_icon = found, seal
  seal_start, seal_duration = start, duration
end

local update

-- A seal ends 30 s after its cast; a later cast restarts the count.
local seal_cast = 0
local function expire_seal()
  seal_cast = seal_cast + 1
  local cast = seal_cast
  C_Timer.After(SEAL_SECONDS, function()
    if cast == seal_cast and InCombatLockdown() then
      seal_icon = nil
      update()
    end
  end)
end

-- A cast of an aspect, aura or seal (any rank) makes it the one shown;
-- Judgement uses the seal up.
local function read_cast(spell_id)
  if not c.buffs or not spell_id or is_secret(spell_id) then
    return
  end
  local name = spell_name(spell_id)
  if not name or is_secret(name) then
    return
  end
  if buff_names[name] then
    buff_icon = spell_texture(spell_id) or buff_icon
  elseif seal_names[name] then
    seal_icon = spell_texture(spell_id) or seal_icon
    seal_start, seal_duration = GetTime(), SEAL_SECONDS
    expire_seal()
  elseif name == judgement_name then
    seal_icon = nil
  end
end

function update()
  local ok, texture = pcall(stance_icon)
  texture = seal_icon or ok and texture or buff_icon
  if texture then
    show_icon(texture)
  else
    show_fallback()
  end
  if c.seal_timer and texture and texture == seal_icon and seal_start then
    timer:SetCooldown(seal_start, seal_duration)
    timer:Show()
  else
    timer:Hide()
  end
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
events:RegisterEvent("UPDATE_SHAPESHIFT_FORMS")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterUnitEvent("UNIT_AURA", "player")
events:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
events:SetScript("OnEvent", function(_, event, _, _, spell_id)
  if event == "UNIT_SPELLCAST_SUCCEEDED" then
    read_cast(spell_id)
  elseif event ~= "UPDATE_SHAPESHIFT_FORM" and event ~= "UPDATE_SHAPESHIFT_FORMS" then
    read_buffs()
  end
  update()
end)
