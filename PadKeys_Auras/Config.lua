-- PadKeys_Auras settings. Edit, then /reload and /padkeys apply.

local ns = PadKeys

-- Inspect auras, in combat too, on the mouse wheel: Cmd+wheel steps
-- through your target's auras, Ctrl+wheel through your own debuffs; wheel
-- down the next, wheel up the previous. Each step shows the aura's
-- tooltip (tooltip_on_step). The plain wheel stays camera zoom
-- (wow-settings). Ctrl+wheel also pages the Ctrl+G menu while it is open
-- (PadKeys_Radial takes it over then). C is free for targeting
-- (PadKeys_Targeting's tank key).
local b = ns.config.bindings
local MOD = ns.config.mod
b[MOD .. "MOUSEWHEELDOWN"] = "CLICK PadKeysAura:target"
b[MOD .. "MOUSEWHEELUP"] = "CLICK PadKeysAura:target-back"
b["CTRL-MOUSEWHEELDOWN"] = "CLICK PadKeysAura:mine"
b["CTRL-MOUSEWHEELUP"] = "CLICK PadKeysAura:mine-back"
-- "Show highlighted aura (hold)" is in Key Bindings, unbound: the wheel
-- can't be held, and each step shows the tooltip anyway. To bind it:
-- b["SHIFT-C"] = "CLICK PadKeysAura:tooltip"

ns.config.auras = {
  -- The auras Cmd+wheel steps through, in order, as Blizzard's aura filters.
  -- Debuffs: all of them ("HARMFUL|PLAYER" for only yours). Buffs: all
  -- of them, a mob's own enrage too ("HELPFUL|IMPORTANT" for only the
  -- ones Blizzard flags as important to see on an enemy).
  target_lists = {
    { name = "Debuff", filter = "HARMFUL|INCLUDE_NAME_PLATE_ONLY" },
    { name = "Buff", filter = "HELPFUL|INCLUDE_NAME_PLATE_ONLY" },
  },
  -- The auras Ctrl+wheel steps through: your debuffs, in Blizzard's order.
  my_lists = {
    { name = "Your debuff", filter = "HARMFUL" },
  },
  -- Each step also shows the highlighted aura's tooltip,
  -- fading with the highlight. false: only while the tooltip key is held.
  tooltip_on_step = true,
  -- The label: text size, and pixels above the nameplate.
  label_size = 13,
  label_gap = 4,
  -- Seconds the highlight stays after the last step, and the tooltip
  -- after the tooltip key is let go, before they fade; then seconds to fade.
  show_for = 12,
  linger = 2,
  fade_time = 1,
}

-- Your changes from the in-game options, over the values above.
ns.load_options("auras", ns.config.auras)
