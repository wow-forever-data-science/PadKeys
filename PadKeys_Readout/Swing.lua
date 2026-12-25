-- Your swing timer around the mouse pointer (Config.lua, readout.swing):
-- a hairline just outside the cast ring fills from one auto attack to the
-- next: white for your main hand, orange for Auto Shot, and the off hand
-- (a second hairline outside it) if you ask for it. Apart from the cast
-- ring, so you see a cast fit between two swings. With swing.size = nil
-- it fills the cast ring itself instead, under a cast or the global
-- cooldown. swing.track gives it a faint track of its own.
--
-- Range (swing.range): with a hostile target, the track shows in the
-- swing's colours: white while the target is in melee reach, orange while
-- your ranged attack reaches it, none in between (a hunter's dead zone)
-- or out of range. C_Spell.IsSpellInRange on one of your class's melee
-- spells and on the ranged attacks, asked ten times a second; it gives
-- plain answers in combat too.
--
-- The client tells us each swing as it happens (PLAYER_SWING, from
-- C_SwingTimer) with the time to the next one, so nothing is guessed from
-- the combat log or attack speed. The time goes to a Cooldown frame whose
-- swipe is a ring texture, like the cast ring. If the client ever makes
-- that time secret and SetCooldown refuses it, the ring stays empty
-- (pcall) instead of erroring. Nothing here is secure or takes the mouse.

local ns = PadKeys
local c = ns.config.readout
local s = c.swing
local readout = PadKeysReadout
if not (s and s.enabled and readout) then
  return
end

local MEDIA = "Interface\\AddOns\\PadKeys_Readout\\Media\\"
local ring = c.ring and c.ring.enabled and c.ring
local size = s.size or (ring and ring.size) or 48
local texture = MEDIA .. (s.size and (s.texture or "Hair")
                          or (ring and ring.texture or "Ring"))

local types = Enum and Enum.PlayerSwingType or {}
local MAIN, OFF, RANGED = types.MainHand or 0, types.OffHand or 1, types.Ranged or 2

local frame = CreateFrame("Frame", "PadKeysReadoutSwing",
                          ns.readout_part("swing", "swing.enabled"))
frame:SetSize(size, size)
frame:SetPoint("CENTER")
frame:EnableMouse(false)

-- The faint track: in combat, or only under a filling ring.
local track = frame:CreateTexture(nil, "BACKGROUND")
track:SetAllPoints()
track:SetTexture(texture)
track:SetVertexColor(0.5, 0.5, 0.5, s.track_alpha or 0.2)
track:Hide()

local layers = {}

local function in_combat()
  return InCombatLockdown() or UnitAffectingCombat("player")
end

local function is_secret(v)
  return issecretvalue and issecretvalue(v)
end

local range = s.range and s.range.enabled and C_Spell and
              C_Spell.IsSpellInRange and s.range
local _, class = UnitClass("player")
local melee_spells = range and range.melee and range.melee[class] or {}
local ranged_spells = range and range.ranged or {}

-- The first spell of `spells` that answers for the target: true or false;
-- nil when none does (not known, no target).
local function reaches(spells)
  for _, spell in ipairs(spells) do
    local ok, yes = pcall(C_Spell.IsSpellInRange, spell, "target")
    if ok and yes ~= nil and not is_secret(yes) then
      return yes
    end
  end
end

-- The colour the track shows in for range, or nil.
local reach
local function find_reach()
  if not (UnitExists("target") and UnitCanAttack("player", "target") and
          not UnitIsDeadOrGhost("target")) then
    return nil
  end
  if reaches(melee_spells) then
    return s.main_color or { 1, 1, 1 }
  end
  if reaches(ranged_spells) then
    return s.ranged_color or { 1, 0.6, 0.15 }
  end
end

local function refresh_track()
  if reach then
    track:SetVertexColor(reach[1], reach[2], reach[3], range.alpha or 0.35)
    track:Show()
    return
  end
  track:SetVertexColor(0.5, 0.5, 0.5, s.track_alpha or 0.2)
  if s.track ~= "combat" and s.track ~= "swing" then
    track:Hide()
    return
  end
  local any = s.track == "combat" and in_combat() or false
  for _, layer in pairs(layers) do
    any = any or layer:IsShown()
  end
  track:SetShown(any)
end

local function make_layer(color, layer_size)
  local layer = CreateFrame("Frame", nil, frame)
  layer:SetSize(layer_size, layer_size)
  layer:SetPoint("CENTER")
  local cd = CreateFrame("Cooldown", nil, layer, "CooldownFrameTemplate")
  cd:SetAllPoints()
  cd:SetDrawEdge(false)
  cd:SetDrawBling(false)
  cd:SetHideCountdownNumbers(true)
  -- Reverse: the coloured part is the time gone, so it fills up towards
  -- the next swing.
  cd:SetReverse(s.fill ~= false)
  pcall(cd.SetSwipeTexture, cd, texture)
  pcall(cd.SetUseCircularEdge, cd, true)
  cd:SetSwipeColor(color[1], color[2], color[3], s.alpha or 0.85)
  cd:HookScript("OnCooldownDone", function()
    layer:Hide()
    refresh_track()
  end)
  layer.cd = cd
  layer:Hide()
  return layer
end

if s.main_hand ~= false then
  layers[MAIN] = make_layer(s.main_color or { 1, 1, 1 }, size)
end
if s.ranged ~= false then
  layers[RANGED] = make_layer(s.ranged_color or { 1, 0.6, 0.15 }, size)
end
if s.off_hand then
  -- A little outside the main hand's, so both can show. Sharing the
  -- cast ring (no size), inside it instead.
  layers[OFF] = make_layer(s.off_color or { 0.7, 0.7, 0.7 },
                           s.size and size + 6 or size - 8)
end

local function on_swing(duration, kind)
  local layer = layers[kind]
  if not layer then
    return
  end
  -- Melee and Auto Shot share the ring: the newest one takes it.
  if kind == MAIN or kind == RANGED then
    local other = layers[kind == MAIN and RANGED or MAIN]
    if other then
      other.cd:Clear()
      other:Hide()
    end
  end
  local ok = pcall(layer.cd.SetCooldown, layer.cd, GetTime(), duration)
  layer:SetShown(ok)
  refresh_track()
end

local function clear()
  for _, layer in pairs(layers) do
    layer.cd:Clear()
    layer:Hide()
  end
  refresh_track()
end

local events = CreateFrame("Frame")
pcall(events.RegisterEvent, events, "PLAYER_SWING")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:SetScript("OnEvent", function(_, event, duration, kind)
  if event == "PLAYER_SWING" then
    on_swing(duration, kind)
  elseif event == "PLAYER_REGEN_DISABLED" then
    refresh_track()
  else
    clear()
  end
end)
refresh_track()

if range then
  local since = 0
  events:SetScript("OnUpdate", function(_, elapsed)
    since = since + elapsed
    if since < (range.interval or 0.1) then
      return
    end
    since = 0
    local now = find_reach()
    if now ~= reach then
      reach = now
      refresh_track()
    end
  end)
end
