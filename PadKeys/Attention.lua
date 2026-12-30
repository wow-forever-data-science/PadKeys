-- Less at the mouse while your eyes are busy (Config.lua, attention).
-- What the PadKeys addons draw at the mouse comes in four kinds:
-- - warnings, to act on now: a missing or running-out buff, heavy damage,
--   a boss ability, low health or mana (lit potions, the pet heal);
-- - info, to glance at when calm: totems, ready big cooldowns, debuffs,
--   the health and mana arcs;
-- - flashes, which fade by themselves: ready and not ready, combat text;
-- - your buffs, always shown: the tracked buffs (PadKeys_Readout
--   Dock.lua) and your timed own buffs (Totems.lua, totems.casts).
--
-- Info dims to `dimmed` while the mouse moves or you cast (not a wand or
-- auto shot), and while a warning is up; it comes back `still` seconds
-- after the last of them.
-- Warnings, flashes and buffs never dim. A frame attended with
-- `keep` (the debuffs, Readout `debuffs_dim_on_cast = false`)
-- skips the cast: it dims only for the mouse and warnings.
--
-- An info piece hands its frame to ns.attend. Only that frame's alpha is
-- set, a plain number; a secret alpha on a frame inside it (a health
-- curve) is multiplied in by the client, never by addon code. A
-- Blizzard frame keeps the alpha Blizzard gives it, times ours.
--
-- Health and mana are secret in combat, so their warnings can't dim the
-- info: only plain warnings (ns.warn, the hit times) do.

local ns = PadKeys
local c = ns.config.attention
if not (c and c.enabled) then
  ns.attend = function() end
  ns.warn = function() end
  ns.toggle_attention_why = function()
    ns.say("the info at the mouse never dims (attention is off).")
  end
  return
end

local function is_secret(v)
  return issecretvalue and issecretvalue(v)
end

local function editing()
  return EditModeManagerFrame and EditModeManagerFrame.IsEditModeActive and
         EditModeManagerFrame:IsEditModeActive()
end

-- --- Warnings ---------------------------------------------------------------

local warnings = {}

-- A plain warning by name ("missing", "boss"), on or off.
function ns.warn(name, on)
  warnings[name] = on and true or nil
end

local function warning_up(now)
  return next(warnings) ~= nil or
         (ns.player_hit_until or 0) > now or (ns.pet_hit_until or 0) > now
end

-- --- Frames -----------------------------------------------------------------

-- frames[frame] = Blizzard's own alpha for it, or 1 for one of ours;
-- set_alpha[frame] = the widget's own SetAlpha (Blizzard may replace the
-- frame's method, and nothing is stored on Blizzard's frames);
-- keep_on_cast[frame] = a function, true while the frame skips the cast.
local frames, set_alpha, keep_on_cast = {}, {}, {}
-- level: all reasons dim; level_no_cast: the mouse and warnings only.
local level, level_no_cast = 1, 1
local applying = false

local function level_of(frame)
  local keep = keep_on_cast[frame]
  return keep and keep() and level_no_cast or level
end

local applied = {} -- applied[frame] = the level last set on it

local function apply(frame)
  local base = frames[frame]
  applied[frame] = level_of(frame)
  applying = true
  pcall(set_alpha[frame], frame, base * applied[frame])
  applying = false
end

-- An info frame, dimmed with the rest. blizzard: a Blizzard frame, whose
-- own SetAlpha calls are kept as its base. keep: a function, true while
-- the frame stays up during a cast (read every frame, so live).
function ns.attend(frame, blizzard, keep)
  if not frame or frames[frame] then
    return
  end
  keep_on_cast[frame] = keep
  set_alpha[frame] = getmetatable(frame).__index.SetAlpha
  frames[frame] = blizzard and frame:GetAlpha() or 1
  if blizzard then
    hooksecurefunc(frame, "SetAlpha", function(self, alpha)
      if applying or alpha == nil or is_secret(alpha) then
        return
      end
      frames[self] = alpha
      apply(self)
    end)
  end
  apply(frame)
end

-- --- Driver -----------------------------------------------------------------

local casting = false
local cast_until, moved_until = 0, 0
local last_x, last_y
local WINDOW, window, last_speed = 0.1, 0, 0

local driver = CreateFrame("Frame")
for _, event in ipairs({
  "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP",
  "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP",
}) do
  driver:RegisterUnitEvent(event, "player")
end
-- Wand and ranged auto shots start a cast each shot: not your eyes
-- being busy, so they don't count.
local AUTO = {
  [75] = true,    -- Auto Shot
  [5019] = true,  -- Shoot (wand)
  [2480] = true,  -- Shoot Bow
  [7918] = true,  -- Shoot Gun
  [7919] = true,  -- Shoot Crossbow
  [2764] = true,  -- Throw
}

-- A wand shot sends no cast start at all (seen in game); this guards
-- clients that do. In combat the spell ID of a cast event can be secret,
-- so while auto-repeat (a plain state) is on, a cast start whose spell
-- can't be read counts as a shot. A hunter's Aimed Shot during Auto
-- Shot then doesn't dim either. The icons that vanished between wand
-- shots were the global lock (PadKeys Core.lua, ns.cooling).
local auto_repeat = false
driver:RegisterEvent("START_AUTOREPEAT_SPELL")
driver:RegisterEvent("STOP_AUTOREPEAT_SPELL")
driver:RegisterEvent("PLAYER_ENTERING_WORLD")

local function is_shot(spell)
  if spell == nil or is_secret(spell) then
    return auto_repeat
  end
  return AUTO[spell] or false
end

driver:SetScript("OnEvent", function(_, event, _, _, spell)
  if event == "START_AUTOREPEAT_SPELL" then
    auto_repeat = true
    return
  elseif event == "STOP_AUTOREPEAT_SPELL" then
    auto_repeat = false
    return
  elseif event == "PLAYER_ENTERING_WORLD" then
    auto_repeat = false
    casting = false
    return
  end
  local start = event == "UNIT_SPELLCAST_START" or
                event == "UNIT_SPELLCAST_CHANNEL_START"
  if start and is_shot(spell) then
    return
  end
  casting = start
end)

local fade_speed = 1 / (c.fade or 0.15)

-- /padkeys why: says each change of the reason the info dims, to find
-- what dims it when it shouldn't.
local why_on, last_why = false, nil

local function reason(now)
  if editing() then
    return nil
  end
  local parts = {}
  if moved_until > now then
    parts[#parts + 1] = format("the mouse moves (%d px/s)", math.floor(last_speed))
  end
  for name in pairs(warnings) do
    parts[#parts + 1] = "warning " .. name
  end
  if (ns.player_hit_until or 0) > now then
    parts[#parts + 1] = "a heavy hit on you"
  end
  if (ns.pet_hit_until or 0) > now then
    parts[#parts + 1] = "a heavy hit on your pet"
  end
  if cast_until > now then
    parts[#parts + 1] = "a cast"
  end
  return #parts > 0 and table.concat(parts, ", ") or nil
end

local function tell_why(now)
  local why = reason(now)
  if why ~= last_why then
    ns.say(why and ("dims: " .. why) or "no longer dims.")
    last_why = why
  end
end

function ns.toggle_attention_why()
  why_on = not why_on
  last_why = nil
  ns.say(why_on and "saying why the info at the mouse dims; /padkeys why to stop." or
         "stopped saying why the info dims.")
end

driver:SetScript("OnUpdate", function(_, elapsed)
  local now = GetTime()
  -- The speed over a short window, not one frame: a one-pixel twitch
  -- in a single frame reads as 60+ pixels a second at high frame rates.
  local x, y = GetCursorPosition()
  if not last_x then
    last_x, last_y, window = x, y, 0
  end
  window = window + elapsed
  if window >= WINDOW then
    local scale = UIParent:GetEffectiveScale()
    local speed = math.sqrt((x - last_x) ^ 2 + (y - last_y) ^ 2) / scale / window
    if speed > (c.moving_speed or 60) then
      moved_until = now + (c.still or 0.5)
      last_speed = speed
    end
    last_x, last_y, window = x, y, 0
  end
  if casting then
    cast_until = now + (c.still or 0.5)
  end

  local dimmed = c.dimmed or 0.05
  local target, target_no_cast = 1, 1
  if not editing() then
    if moved_until > now or warning_up(now) then
      target, target_no_cast = dimmed, dimmed
    elseif cast_until > now then
      target = dimmed
    end
  end
  if why_on then
    tell_why(now)
  end
  local step = elapsed * fade_speed
  local function toward(from, to)
    return to > from and math.min(to, from + step) or math.max(to, from - step)
  end
  level = toward(level, target)
  level_no_cast = toward(level_no_cast, target_no_cast)
  -- Only frames whose level changed (a keep switch flips live too).
  for frame in pairs(frames) do
    local now_level = level_of(frame)
    if applied[frame] ~= now_level then
      apply(frame)
    end
  end
end)
