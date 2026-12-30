-- PadKeys base settings, and every key PadKeys binds (all PadKeys_*
-- addons' keys are here too, one table per addon). Console variables
-- (soft targeting, key-down casting, auto loot) are defaults in the
-- wow-settings repository, not set by this addon; wow-settings binds no
-- key listed here. Edit, then /reload and /padkeys apply. Key names are
-- WoW binding strings: "Q", "SHIFT-1", "CTRL-SPACE", "`", "BACKSPACE",
-- "UP". On a Mac, Cmd is "META" ("META-1").

local _, ns = ...

-- Modifier for Action Bar 2 and last hostile target: "META-" is Cmd on a
-- Mac. Use "ALT-" on Windows.
local MOD = "META-"

-- Eight "face buttons", like the eight gamepad action buttons Forever's
-- gamepad bar has. Each modifier is a layer, like the gamepad shoulders.
local FACE_KEYS = { "1", "2", "3", "4", "Q", "E", "R", "T" }
local LAYERS = {
  [""] = "ACTIONBUTTON",                -- main bar (Action Bar 1)
  [MOD] = "MULTIACTIONBAR1BUTTON",      -- Action Bar 2 (Cmd)
  ["SHIFT-"] = "MULTIACTIONBAR2BUTTON", -- Action Bar 3
}
-- Option is a fifth modifier only a Mac has (on Windows, Alt is MOD): it
-- fires Action Bar 5. WoW's "hold Alt to self-cast" must be off for this
-- layer (wow-settings sets it to None).
if MOD ~= "ALT-" then
  LAYERS["ALT-"] = "MULTIACTIONBAR4BUTTON"
end
-- Ctrl is split: Ctrl+1-4 fire pet bar slots 1-4 on every class (drag
-- Attack, Follow and the pet abilities you press into those slots), and
-- Ctrl+Q E R T fire Action Bar 4, slots 1-4.
local CTRL_KEYS = {
  ["1"] = "BONUSACTIONBUTTON1", ["2"] = "BONUSACTIONBUTTON2",
  ["3"] = "BONUSACTIONBUTTON3", ["4"] = "BONUSACTIONBUTTON4",
  Q = "MULTIACTIONBAR3BUTTON1", E = "MULTIACTIONBAR3BUTTON2",
  R = "MULTIACTIONBAR3BUTTON3", T = "MULTIACTIONBAR3BUTTON4",
}

local bindings = {
  -- Strafe on A/D like a gamepad's left stick; turn with the mouse or the
  -- arrow keys.
  A = "STRAFELEFT",
  D = "STRAFERIGHT",
  -- F cluster: interact and target memory.
  -- Interact with whatever you face: loot, NPCs, herbs, ore, mailboxes.
  F = "INTERACTTARGET",
  ["SHIFT-F"] = "ASSISTTARGET",       -- target your target's target
  ["CTRL-F"] = "TARGETLASTTARGET",    -- swap back to your previous target
  [MOD .. "F"] = "TARGETLASTHOSTILE", -- last enemy you targeted (Cmd+F)
  -- Next / previous nearest enemy. PadKeys_Targeting adds Ctrl+Tab for
  -- your group.
  TAB = "TARGETNEARESTENEMY",
  ["SHIFT-TAB"] = "TARGETPREVIOUSENEMY",
  -- 5: Blizzard's ping key moved to the side mouse button (BUTTON5),
  -- which wow-settings binds. false keeps 5 off the client's default
  -- (Action Bar 1, slot 5, already on Q).
  ["5"] = false,
  -- G is PadKeys_Radial's ring (below); without it, G stays free.
  G = false,
  -- Sheathe / draw your weapon, as in WoW's defaults.
  Z = "TOGGLESHEATH",
  -- Sit / stand, as in WoW's defaults.
  X = "SITORSTAND",
  -- This key map (like Blizzard's Controller Map).
  F1 = "PADKEYS_KEYMAP",
}
for prefix, command in pairs(LAYERS) do
  for i, key in ipairs(FACE_KEYS) do
    bindings[prefix .. key] = command .. i
  end
end
for key, command in pairs(CTRL_KEYS) do
  bindings["CTRL-" .. key] = command
end
-- false unbinds a key: F2-F5 target party members by default (F1 is the
-- key map).
for i = 2, 5 do
  bindings["F" .. i] = false
end
-- Shift+wheel and Shift+Up / Down page the main bar by default; Shift is
-- the Action Bar 3 layer, so a scroll or arrow turn while holding it would
-- swap the main bar for another page.
for _, key in ipairs({ "MOUSEWHEELUP", "MOUSEWHEELDOWN", "UP", "DOWN" }) do
  bindings["SHIFT-" .. key] = false
end

-- The keys of each PadKeys_* addon, bound only while it is loaded (a key
-- here wins over the same key above). Turn an addon off and its keys get
-- back what they had before the first /padkeys apply.
local ADDON_KEYS = {
  -- Hold to open, point with the mouse, release to run the pick
  -- (PadKeys_Radial Config.lua has what each page holds).
  PadKeys_Radial = {
    G = "CLICK PadKeysRing:main",            -- Bar 6 in combat, Bar 7 out, town while resting; consumables outside
    [MOD .. "G"] = "CLICK PadKeysRing:third", -- Action Bar 8
    -- Not Shift + the side mouse button: Blizzard's ping key there takes
    -- a held modifier too (to ping a bar layer's slots), so both would open.
    ["SHIFT-G"] = "CLICK PadKeysRing:markers",
    ["CTRL-G"] = "CLICK PadKeysRing:menu",   -- Blizzard's main menu entries
    -- The consumables are G's outer ring, so 5 stays free. For them on a
    -- key of their own as well: ["5"] = "CLICK PadKeysRing:items",
  },
  -- Step through auras, in combat too, wheel down the next, up the
  -- previous. The plain wheel stays camera zoom. Ctrl+wheel also pages
  -- the Ctrl+G menu while it is open. "Show highlighted aura (hold)" is
  -- in Key Bindings, unbound: the wheel can't be held, and each step
  -- shows the tooltip anyway.
  PadKeys_Auras = {
    [MOD .. "MOUSEWHEELDOWN"] = "CLICK PadKeysAura:target",
    [MOD .. "MOUSEWHEELUP"] = "CLICK PadKeysAura:target-back",
    ["CTRL-MOUSEWHEELDOWN"] = "CLICK PadKeysAura:mine",
    ["CTRL-MOUSEWHEELUP"] = "CLICK PadKeysAura:mine-back",
  },
  -- All of these work in combat.
  PadKeys_Targeting = {
    ["`"] = "CLICK PadKeysAllyMode:LeftButton",  -- ally mode: F targets allies
    -- Next / previous party or raid member, in raid frame order.
    ["CTRL-TAB"] = "CLICK PadKeysGroupCycle:LeftButton",
    ["CTRL-SHIFT-TAB"] = "CLICK PadKeysGroupCycle:RightButton",
    -- C, next to F: yourself (F1 in WoW's defaults, now the key map), Cmd+C
    -- your group's tank, Shift+C your target as focus ("TARGETFOCUS"
    -- would target your focus instead). Ctrl+C is kept free.
    C = "TARGETSELF",
    [MOD .. "C"] = "CLICK PadKeysTargetTank:LeftButton",
    ["SHIFT-C"] = "FOCUSTARGET",
  },
  PadKeys_Cursor = {
    ["SHIFT-`"] = "PADKEYS_CURSOR",           -- the UI cursor, by hand
    -- Open / close the bags; out of combat the cursor lands on sort bags.
    B = "CLICK PadKeysBags:LeftButton",
  },
  -- Hold to show every faded group, with your experience on the XP bar.
  PadKeys_Fade = {
    ["\\"] = "CLICK PadKeysFadeAll:LeftButton",
  },
}
-- Option+G is free on a Mac (on Windows Alt is the Cmd+G key above).
if MOD ~= "ALT-" then
  ADDON_KEYS.PadKeys_Radial["ALT-G"] = false
end

ns.config = {
  bindings = bindings,
  addon_keys = ADDON_KEYS,
  face_keys = FACE_KEYS,
  mod = MOD,
}

-- Every key to bind now: the base keys, then the loaded addons' keys.
function ns.bindings()
  local loaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
  local all = {}
  for key, action in pairs(bindings) do
    all[key] = action
  end
  for addon, keys in pairs(ADDON_KEYS) do
    if loaded(addon) then
      for key, action in pairs(keys) do
        all[key] = action
      end
    end
  end
  return all
end

-- The PadKeys_* addons; /padkeys status lists the loaded ones.
ns.modules = {
  { addon = "PadKeys_Cursor", does = "UI cursor and NPC dialogs" },
  { addon = "PadKeys_Auras", does = "Aura highlight on the wheel: target (Cmd+wheel), your debuffs (Ctrl+wheel)" },
  { addon = "PadKeys_Targeting", does = "Group cycling, C: yourself / tank / focus, F attacks or targets allies" },
  { addon = "PadKeys_Radial", does = "Action ring (G, by combat), consumables (5), main menu (Ctrl+G)" },
  { addon = "PadKeys_Bar", does = "One bar that shows the layer you hold" },
  { addon = "PadKeys_Fade", does = "Blizzard's bars and frames fade in when you need them" },
  { addon = "PadKeys_Look", does = "Theme font everywhere, black chat" },
  { addon = "PadKeys_Combat", does = "Combat banner, and missing buffs out of combat" },
  { addon = "PadKeys_Ready", does = "A spell flashes mid-screen as it becomes ready" },
  { addon = "PadKeys_Readout", does = "GCD, casts and boss timers beside the mouse" },
  { addon = "PadKeys_NotReady", does = "A key on cooldown flashes its icon mid-screen" },
  { addon = "PadKeys_Cooldowns", does = "Blizzard's Cooldown Manager in the PadKeys look" },
  { addon = "PadKeys_Totems", does = "Blizzard's totem bar in the PadKeys look" },
  { addon = "PadKeys_Combo", does = "Combo points as black and white pips" },
  { addon = "PadKeys_Portrait", does = "Stance, form, seal or aspect as your portrait" },
  { addon = "PadKeys_Tracking", does = "What you are tracking as a badge on the minimap" },
  { addon = "PadKeys_Debug", does = "Saves errors to SavedVariables (/pkdebug)" },
}

-- The centre of what PadKeys draws at the mouse (PadKeys_Readout's rings
-- and icons, the ready and not-ready flashes, combat text at the mouse),
-- from the pointer's tip, in pixels (positive y is up). 0, 0 centres it
-- all on the tip, as the G wheel always is; e.g. -16, 16 moves it upper
-- left, clear of the arrow. Edit, then /reload.
ns.config.cursor_offset = { x = 0, y = 0 }

-- Less at the mouse while your eyes are busy (Attention.lua). The info
-- there (totems, ready big cooldowns, debuffs, the health and mana arcs)
-- dims while the mouse moves or you cast (wand and auto shots don't
-- count), and while a warning is up (a
-- missing or running-out buff, heavy damage, a boss ability); `still`
-- seconds after the last of them it comes back. Warnings, the ready /
-- not ready flashes and your buffs (tracked, and timed ones like
-- Lightning Mastery) never dim.
ns.config.attention = {
  enabled = true,
  dimmed = 0.05,      -- the info's alpha while dimmed
  still = 0.5,        -- seconds of a still mouse, no cast and no warning
  moving_speed = 60,  -- pixels per second that count as moving
  fade = 0.15,        -- seconds to fade down or up
}

-- Your role, for the group frame layouts (PadKeys_Fade) and the
-- consumables on the buff bar (PadKeys_Combat): "auto" is the role you
-- hold in the group, else your talents (most points in Holy, Discipline
-- or Restoration means healer). "healer" or "other" decides it yourself.
ns.config.role = "auto"

-- The look every PadKeys addon shares: black and white, one font. Roboto
-- Condensed ExtraBold comes with PadKeys (Fonts/, SIL Open Font License);
-- WoW's own fonts work too, e.g. "Fonts\\FRIZQT__.TTF" or
-- "Fonts\\ARIALN.TTF".
ns.config.theme = {
  font = "Interface\\AddOns\\PadKeys\\Fonts\\RobotoCondensed-ExtraBold.ttf",
  -- Spell, item and menu icons keep their own colours; true shows them in
  -- grey as well.
  grey_icons = false,
}
