-- PadKeys_CombatText settings. Edit, then /reload. Many can also be
-- changed in game: Options > AddOns > PadKeys (Options.lua); what you set
-- there is saved and wins over this file.
--
-- Blizzard's own floating combat text is switched by CVars, which belong to
-- wow-settings, not here (CLAUDE.md): turn it off there.

local ns = PadKeys

ns.config.combattext = {
  -- Colours, the same for both scrolls: crits red, special abilities
  -- yellow, everything else white. Nothing is coloured by school or source.
  colors = {
    normal = { 1, 1, 1 },
    crit = { 1, 0.25, 0.2 },
    special = { 1, 0.82, 0.1 },
  },
  -- Crits are this much bigger.
  crit_scale = 1.3,
  -- Seconds a line stays before it fades, and seconds to fade.
  hold = 0.6,
  fade = 0.4,
  -- Pixels a line drifts in its direction over those seconds.
  rise = 24,
}

-- Your hits on your target, above the right end of its nameplate's health
-- bar, clear of the crowd control icons Blizzard shows right of the bar
-- (a stun). The newest line is lowest, older ones move up.
ns.config.combattext.target = {
  enabled = true,
  -- "crits": only crits (and misses, below), so the nameplate's crowd
  -- control icons (a stun) stay in view. "all": every hit.
  hits = "crits",
  size = 14,
  -- Lines at most; a new one past this drops the oldest.
  lines = 4,
  -- "up": older lines move up; "down": they move down.
  direction = "up",
  -- Pixels between the health bar and the icons.
  gap = 40,
  -- Pixels up from the bar's middle to the newest line.
  y = 22,
  -- Without a nameplate (off screen, nameplates off): beside the target
  -- frame instead. false: nothing then.
  fallback = true,
  -- The icon of a hit is your last cast, if it ended this many seconds
  -- before the hit (spells that fly need the longer time).
  link_window = 1.5,
  -- In a group the target also takes the others' hits, which the game
  -- doesn't tell apart from yours. true: in a group, only hits that follow
  -- one of your casts show.
  group_only_linked = true,
  -- With a pet out its hits look the same too (a hunter's hawk). true:
  -- then only hits that follow one of your casts show (Auto Shot counts;
  -- a melee swing without a pet out still shows).
  pet_only_linked = true,
  -- Misses as a short word: these kinds only. Others the game has:
  -- "BLOCK", "RESIST", "ABSORB", "IMMUNE", "EVADE", "DEFLECT", "REFLECT".
  show_misses = true,
  miss_kinds = { "MISS", "DODGE", "PARRY" },
}

-- Who each enemy targets, as a small name at the bottom right of its
-- nameplate's health bar (PlateTarget.lua): a mob on your pet shows your
-- pet's name. Nothing while it targets nobody. Blizzard's nameplates
-- don't show it.
ns.config.combattext.plate_target = {
  enabled = true,
  size = 13,
  x = 0,       -- pixels from the bar's bottom right corner
  y = -1,
  every = 0.25,  -- seconds between checks, besides the game's events
}

-- Your misses at the mouse: a miss, dodge, parry, block, resist, absorb
-- or immune on your target shows as a short word above the rings at the
-- mouse, x, y from their centre (PadKeys/Config.lua cursor_offset;
-- positive y is up), under PadKeys_Ready's flash. It follows
-- the target scroll's rules (group_only_linked, miss_kinds), with or
-- without its show_misses. Off: misses show at the nameplate only.
ns.config.combattext.misses = {
  enabled = false,
  size = 14,
  lines = 2,
  direction = "up",
  x = 0,
  y = 72,
}

-- The hits you take, near your character. The whole list fades in as your
-- health drops: hidden at full health, clear when you're low. As a tank it
-- shows from full health, so you see the damage coming in earlier.
ns.config.combattext.incoming = {
  enabled = true,
  -- "crits": a number only for a crit or crushing blow (they show at full
  -- strength whatever your health); every hit is the health arc's loss
  -- trail (PadKeys_Readout). "all": every hit.
  hits = "crits",
  size = 13,
  lines = 5,
  direction = "down",
  -- "cursor": lower right of the mouse pointer, just outside the swing
  -- ring (PadKeys_Readout), x, y from the rings' centre (PadKeys/Config.lua
  -- cursor_offset; positive y is up). "center":
  -- under your character.
  anchor = "cursor",
  x = 84,
  y = -72,
  -- Heavy damage shows it at full strength for heavy_hold seconds: a crit,
  -- a crushing blow, or burst_hits hits within burst_window seconds.
  burst_hits = 4,
  burst_window = 1.5,
  heavy_hold = 3,
  -- Visibility by health, as { health, alpha } points from 0 to 1, joined
  -- by straight lines. Not a tank: nothing above 75% health, all of it at
  -- 40% and below.
  alpha_by_health = { { 0, 1 }, { 0.4, 1 }, { 0.75, 0 }, { 1, 0 } },
  -- As a tank: always half visible, all of it at 70% and below.
  tank_alpha_by_health = { { 0, 1 }, { 0.7, 1 }, { 1, 0.5 } },
  -- "auto": a tank in Defensive Stance, Bear or Dire Bear Form, with
  -- Righteous Fury, or with the tank role in the group. true / false to
  -- decide yourself.
  tank = "auto",
  show_misses = false,
}

-- Your changes from the in-game options, over the values above.
ns.load_options("combattext", ns.config.combattext)
