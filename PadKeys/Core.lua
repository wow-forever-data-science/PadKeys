-- PadKeys core: saved variables, the /padkeys command and binding labels.
-- The PadKeys_* addons reach this addon's table through the PadKeys global.

local addonName, ns = ...
PadKeys = ns

BINDING_HEADER_PADKEYS = "PadKeys"
BINDING_NAME_PADKEYS_KEYMAP = "Show key map"

function ns.say(msg)
  print(ns.paint("PadKeys", "white") .. ": " .. msg)
end

-- The mouse pointer in UIParent units, moved by ns.config.cursor_offset:
-- the centre of what PadKeys draws at the mouse.
function ns.cursor_centre()
  local x, y = GetCursorPosition()
  local scale = UIParent:GetEffectiveScale()
  local o = ns.config.cursor_offset or {}
  return x / scale + (o.x or 0), y / scale + (o.y or 0)
end

-- A cooldown "on hold": used, but its timer only starts later, when its
-- buff ends (e.g. Rapid Fire). Blizzard reports it as isEnabled false,
-- which also makes isActive false, and it has no time left to show yet.
-- isEnabled is never secret. cd is a C_ActionBar.GetActionCooldown result.
function ns.on_hold(cd)
  return cd and cd.isEnabled == false or false
end

-- The global lock: every spell on your bars running at once. A wand
-- shot (seen in game) starts it without Blizzard's isOnGCD flag, so
-- each shot looked like all your cooldowns starting. Told from the
-- spells with no cooldown of their own (GetSpellBaseCooldown 0; not
-- the wand or Auto Shot themselves): when half of them or more run (two
-- at least), the lock is on. Half is what held for the wand in game; it
-- can't hide a real cooldown, since only slots starting with the lock
-- count (below).
-- Only a slot that started running with the lock is the lock: a real
-- cooldown already running before it (Inner Focus, Eureka) stays a
-- cooldown, which counting every slot during the lock got wrong (seen
-- in game: they flashed ready). The slots are read once a frame when
-- asked, and every 0.05 s; isActive is plain, also in combat.
local base_zero = {} -- spell ID -> no cooldown of its own (or false)
local active_since = {} -- action slot -> when its isActive turned on
local lock, lock_since = false, 0
local MAX_ACTION_SLOT = 180

local function is_secret(v)
  return issecretvalue and issecretvalue(v)
end

local function no_cooldown(id)
  local known = base_zero[id]
  if known == nil then
    local ok, ms = pcall(GetSpellBaseCooldown, id)
    known = ok and not is_secret(ms) and ms == 0 or false
    base_zero[id] = known
  end
  return known
end

local read_at

local function read_lock()
  local ab = C_ActionBar
  local now = GetTime()
  if read_at == now then
    return
  end
  read_at = now
  local spells, running = 0, 0
  for action = 1, MAX_ACTION_SLOT do
    local cd = ab.HasAction(action) and ab.GetActionCooldown(action)
    local active = cd and cd.isActive and true or false
    if active then
      active_since[action] = active_since[action] or now
    else
      active_since[action] = nil
    end
    if cd then
      local ok, kind, id = pcall(GetActionInfo, action)
      if ok and kind == "spell" and id and not is_secret(id) and
          no_cooldown(id) and not ab.IsAutoRepeatAction(action) then
        spells = spells + 1
        running = running + (active and 1 or 0)
      end
    end
  end
  local on = spells >= 2 and running * 2 >= spells
  if on and not lock then
    lock_since = now
  end
  lock = on
end

local lock_watch = CreateFrame("Frame")
local lock_tick = 0
lock_watch:SetScript("OnUpdate", function(_, elapsed)
  lock_tick = lock_tick + elapsed
  if lock_tick >= 0.05 then
    lock_tick = 0
    read_lock()
  end
end)

-- This slot runs only for the lock: it started with it (within 0.1 s).
-- Read fresh (once a frame): the 0.05 s ticker alone was late for a
-- check right after a cooldown event, and the wand blink came back.
local function in_lock(action)
  if not action then
    return false
  end
  read_lock()
  local since = active_since[action]
  return lock and since ~= nil and since >= lock_since - 0.1
end

-- Cooling down for the PadKeys addons: running (not just the global
-- cooldown; gcd is that slot's isOnGCD, kept from SPELL_UPDATE_COOLDOWN,
-- or the slot runs only for the global lock above, given its `action`
-- slot), or on hold. A real cooldown started with the lock (cast as it
-- began) counts from the lock's end, up to 1.5 s late.
function ns.cooling(cd, gcd, action)
  if not cd then
    return false
  end
  if cd.isEnabled == false then
    return true
  end
  return cd.isActive and not gcd and not in_lock(action) or false
end

local HELP = {
  "/padkeys preview - list the key changes /padkeys apply would make",
  "/padkeys apply - set the key layout from Config.lua",
  "/padkeys restore - put back the keys you had before",
  "/padkeys save - keep your own bindings of PadKeys' keys for this class and talent tree",
  "/padkeys reset - drop this class and talent tree's saved keys",
  "/padkeys cursor - toggle the keyboard UI cursor (PadKeys_Cursor)",
  "/padkeys map - show the key map",
  "/padkeys bar - unlock / lock the bar to drag it; bar reset (PadKeys_Bar)",
  "/padkeys fade - stop / start fading Blizzard's bars (PadKeys_Fade)",
  "/padkeys status - which PadKeys addons are loaded",
  "/padkeys why - say why the info at the mouse dims, until you type it again",
}

local IsAddOnLoaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded

-- Which PadKeys addons are loaded: enable them one at a time at character
-- select, so an error points at one of them.
local function status()
  ns.say("PadKeys (base): loaded")
  for _, m in ipairs(ns.modules) do
    ns.say(format("%s: %s - %s", m.addon,
                  IsAddOnLoaded(m.addon) and ns.paint("loaded", "white") or
                    ns.paint("not loaded", "mid"), m.does))
  end
end

SLASH_PADKEYS1 = "/padkeys"
SlashCmdList.PADKEYS = function(msg)
  local cmd, arg = strtrim(msg or ""):lower():match("^(%S*)%s*(.-)$")
  if cmd == "preview" then
    ns.preview_layout()
  elseif cmd == "apply" then
    ns.apply_layout()
  elseif cmd == "restore" then
    ns.restore_layout()
  elseif cmd == "save" then
    ns.save_layout()
  elseif cmd == "reset" then
    ns.reset_layout()
  elseif cmd == "cursor" then
    if ns.toggle_cursor then
      ns.toggle_cursor()
    else
      ns.say("the cursor is in PadKeys_Cursor, which isn't loaded.")
    end
  elseif cmd == "bar" then
    if ns.toggle_bar_move then
      ns.toggle_bar_move(arg)
    else
      ns.say("the bar is in PadKeys_Bar, which isn't loaded.")
    end
  elseif cmd == "fade" then
    if ns.toggle_fade then
      ns.toggle_fade()
    else
      ns.say("fading is in PadKeys_Fade, which isn't loaded.")
    end
  elseif cmd == "status" then
    status()
  elseif cmd == "why" then
    ns.toggle_attention_why()
  elseif cmd == "map" then
    ns.toggle_key_map()
  else
    for _, line in ipairs(HELP) do
      ns.say(line)
    end
  end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, name)
  if name ~= addonName then
    return
  end
  PadKeysDB = PadKeysDB or {}
  ns.db = PadKeysDB
  self:UnregisterEvent("ADDON_LOADED")
end)
