-- PadKeys_Readout settings. Edit, then /reload. Most can also be changed in
-- game: Options > AddOns > PadKeys > Readout (Options.lua); what you set
-- there is saved and wins over this file.

local ns = PadKeys

ns.config.readout = {
  -- All of it sits around one centre, the pointer's tip, as the G wheel
  -- (PadKeys/Config.lua, cursor_offset, moves it); every x, y below is
  -- from there.

  -- At the centre (Ring.lua): a solid white dot where the mouse points,
  -- and around it a ring that is empty most of the time.
  ring = {
    enabled = true,
    -- The pointer: a solid strong white dot, on top of everything (bags,
    -- windows, the G wheel), no outline. Never filled: casts fill the
    -- ring around it. false: no dot.
    pointer = true,
    pointer_size = 6,    -- pixels across
    pointer_color = { 1, 1, 1 },
    pointer_alpha = 1,
    pointer_rim = 0,     -- a dark rim's width in pixels (2 for one); 0 for none
    pointer_rim_alpha = 0.6,
    -- Out of range: the dot turns red while your target is out of range
    -- of your class's spell below, `harm` on an enemy, `help` on a friend
    -- (spell IDs, any rank; the range your action bars grey out by). No
    -- target, or no spell for it: white. false: always white.
    range = true,
    range_color = { 1, 0.15, 0.15 },
    range_spells = {
      DRUID = { harm = 5176, help = 5185 },    -- Wrath, Healing Touch
      HUNTER = { harm = 75 },                  -- Auto Shot
      MAGE = { harm = 116, help = 1459 },      -- Frostbolt, Arcane Intellect
      PALADIN = { harm = 20271, help = 635 },  -- Judgement, Holy Light
      PRIEST = { harm = 585, help = 2050 },    -- Smite, Lesser Heal
      ROGUE = { harm = 1752 },                 -- Sinister Strike
      SHAMAN = { harm = 403, help = 331 },     -- Lightning Bolt, Healing Wave
      WARLOCK = { harm = 686 },                -- Shadow Bolt
      WARRIOR = { harm = 78 },                 -- Heroic Strike
    },
    -- A spell's icon as the pointer instead of the dot, per class and
    -- talent tab (the one with the most points), round: grey while your
    -- target is out of range of it (range_spells when it has no range),
    -- instead of red. "last": your last ranged harmful cast in this form
    -- (no buffs, heals, melee or auto attacks; a new form shows the dot);
    -- false: the dot. pointer_icon_default is for every tab not listed;
    -- before your first cast the dot shows.
    pointer_icons = {
      SHAMAN = { [1] = 403 },  -- Elemental: Lightning Bolt
    },
    pointer_icon_default = false,  -- the dot; "last" tried, too busy
    pointer_icon_size = 18,    -- pixels across
    pointer_icon_grey = 0.5,   -- how bright the grey icon is (1: as bright)
    -- While you cast or channel, the spell's icon takes the dot's place
    -- in the middle, round; the dot is back as the cast ends. false: the
    -- dot stays.
    cast_icon = true,
    cast_icon_size = 24, -- pixels across; the cast ring's inside is ~38

    size = 48,           -- the cast ring, pixels across, just inside the
                         -- G wheel's inner icons; the line is about 4 px
    texture = "Ring",    -- Media/Ring.tga (tools/make_ring.py);
                         -- "CastRing" for the old 7 px line
    -- Its faint track: "fill" only under a fill, "always" all the time,
    -- "none" never.
    track = "always",
    track_color = { 0.85, 0.85, 0.85 },
    track_alpha = 0.25,
    -- true: the colour grows round the ring as time passes (fills up);
    -- false: it shrinks (drains).
    fill = true,

    -- Your cast or channel fills it: blue for a damaging spell, green for
    -- a healing (or other helpful) one.
    cast_color = { 0.25, 0.6, 1 },
    heal_color = { 0.3, 0.9, 0.4 },
    -- Glowing yellow instead when the cast lands while one of these buffs
    -- (spell IDs) is still on you, e.g. a proc that the cast should
    -- benefit from. Decided as the cast starts. If a buff's time is secret
    -- in combat and the client refuses the comparison, the ring stays blue.
    buffed_color = { 1, 0.85, 0.2 },
    glow_pulse = 0.45,   -- seconds per pulse of the yellow glow
    buffs = {
      12536,  -- Clearcasting (mage)
      16870,  -- Clearcasting (druid)
      16246,  -- Clearcasting (shaman, Elemental Focus)
      16166,  -- Elemental Mastery
      14751,  -- Inner Focus
      10060,  -- Power Infusion
      12042,  -- Arcane Power
      16886,  -- Nature's Grace
    },

    -- Blizzard's cast bar never shows: the ring shows your cast instead.
    -- false leaves it as Edit Mode has it.
    hide_cast_bar = true,

    -- Out of a cast, the global cooldown fills it faintly.
    gcd = true,
    gcd_color = { 1, 1, 1 },
    gcd_alpha = 0.35,
    gcd_in_combat_only = true,

    -- Off: the hits you take show lower right of the mouse instead
    -- (PadKeys_CombatText). true: a hit you take flashes it red for
    -- hit_time seconds. Crits, crushing
    -- blows and bursts (burst_hits hits within burst_window seconds) flash
    -- at full strength; other hits as bright as hit_by_health says, as
    -- { health, alpha } points from 0 to 1 joined by straight lines:
    -- nothing above 80% health, full at 50% and below.
    hits = false,
    hit_color = { 1, 0.1, 0.1 },
    hit_time = 0.35,
    hit_min_gap = 0.12,  -- at most one flash per this many seconds
    burst_hits = 4,
    burst_window = 1.5,
    hit_by_health = { { 0, 1 }, { 0.5, 1 }, { 0.8, 0 }, { 1, 0 } },
  },

  -- Your swing timer (Swing.lua): a hairline just outside the cast ring
  -- (Media/Hair.tga, about 2 px) fills from one auto attack to the next,
  -- white for melee, orange for Auto Shot. Apart from the cast ring, so a
  -- cast between two swings shows on both. size = nil fills the cast ring
  -- itself instead, under a cast or the global cooldown. Its own track:
  -- track = "combat" all through combat, "swing" only while it fills,
  -- "none" never.
  swing = {
    enabled = true,
    size = 58,           -- pixels across; the cast ring is 48
    texture = "Hair",    -- "Thin" for a 4 px line
    alpha = 0.85,
    track = "none",
    track_alpha = 0.2,
    fill = true,         -- as the cast ring: true fills up, false drains
    main_hand = true,
    main_color = { 1, 1, 1 },
    ranged = true,       -- Auto Shot, Shoot (wands)
    ranged_color = { 1, 0.6, 0.15 },
    off_hand = false,    -- true: a second hairline just outside for the off hand
    off_color = { 0.7, 0.7, 0.7 },
    -- Range: with a hostile target, the track shows white while it is in
    -- melee reach, orange while your ranged attack reaches it, and not
    -- at all in between (a hunter's dead zone) or out of range. The
    -- first spell you know of each list decides (names, your client's
    -- language). A class without a melee spell gets only orange.
    range = {
      enabled = true,
      alpha = 0.35,
      interval = 0.1,    -- seconds between checks
      melee = {
        HUNTER = { "Raptor Strike", "Wing Clip" },
        WARRIOR = { "Heroic Strike", "Hamstring" },
        ROGUE = { "Sinister Strike" },
        PALADIN = { "Crusader Strike" },
        SHAMAN = { "Stormstrike" },
        DRUID = { "Claw", "Maul" },  -- in cat or bear form
      },
      ranged = {
        "Auto Shot", "Shoot", "Shoot Bow", "Shoot Gun", "Shoot Crossbow",
        "Throw",
      },
    },
  },

  -- Everything below sits outside the ring with some room (about 40 px
  -- from the centre). Holding G covers it while the wheel is open.

  -- Your big cooldowns that are ready (Big.lua), right of the pointer: a
  -- row of icons for self-buffs, trinkets and impactful spells on any
  -- action bar (hidden bars count; put trinkets on one). Big means a
  -- cooldown of at least `min` seconds, learned as you use them and
  -- saved; `names` adds some before they were ever used. Each pops in as
  -- it comes back and goes as you use it; dimmed while you can't use it.
  -- A cooldown that only starts when its buff ends (Rapid Fire) counts as
  -- used from the press, so it goes at once.
  big = {
    enabled = true,
    -- Your race's spells (Racial on their tooltip) always show here,
    -- first in the row, whatever their cooldown: press them early in a
    -- fight. They must be on an action bar, as the rest.
    racials = true,
    min = 60,
    max = 4,              -- icons at most
    icon_size = 34,
    gap = 3,
    grow = "right",       -- a row growing right; "down": a column
    x = 40,               -- left edge of the first icon, from the centre
    y = 0,
    only_when_fighting = true,  -- in combat or with an enemy targeted
    names = {},           -- e.g. { "Recklessness", "Innervate" }
    -- Items only while worn (trinkets): potions, a sleeping bag and other
    -- items in your bags are left out (the G ring's copy at the mouse
    -- lights the potions by health). true counts bag items again.
    bag_items = false,
    -- Never shown, racials too (full names, any case): no use in a fight.
    ignore = {
      "Hearthstone",
      "Track Treasure", "Find Treasure",  -- dwarf
      "Read Leyline", "Walk on Air",      -- sky elf
      "Escape Artist",                    -- gnome: for a root, not an opener
      "Shadowmeld",                       -- night elf: out of combat
      "Enrage", "Bash",                   -- druid: on the bar, no reminder
    },
  },

  -- Your health and mana, also in combat (Vitals.lua): two arcs around the
  -- cast and swing ring, drawn like it, towards the G wheel's food and
  -- drink: health red south-east (food), mana blue south-west (drink). Each
  -- fills counter-clockwise, the rest a faint track, with its percent just
  -- outside; each shows at `low` or less, in combat too. No mana:
  -- no mana arc. Angles in degrees counter-clockwise from east; an arc
  -- fills from `from` towards `to`, in 2.5 degree steps.
  vitals = {
    enabled = true,
    -- Pixels across the arcs' circle; the line is its outer fifth
    -- (Media/Vital.tga).
    size = 85,
    health = { from = -65, to = -25 },
    mana = { from = 205, to = 245 },
    health_color = { 0.9, 0.2, 0.2 },
    mana_color = { 0.25, 0.5, 1 },
    alpha = 0.85,        -- the filled part, as the swing ring
    track_alpha = 0.15,  -- the empty part
    text_size = 12,
    text_gap = 12,       -- pixels from the arc's outer edge to the percent
    low = 0.6,           -- shown at this or less (0.6 = 60%); never
                         -- while dead or a ghost
    -- In combat health shows: "always" all fight, "hurt" while hit in
    -- the last hurt_for seconds or tanking, "low" only at `low`.
    health_in_combat = "hurt",
    hurt_for = 5,
    -- In a form (the power ring shows rage or energy), mana all fight
    -- and out of combat at mana_in_form_below or less: when to drink.
    mana_in_form = true,
    mana_in_form_below = 0.8,
    -- The loss trail: the stretch of the health arc a hit just took
    -- flashes white, holds, then fades; a heal shows nothing. Hits in a
    -- row add up. Shows with the arc; never dims at the mouse.
    trail = {
      enabled = true,
      color = { 1, 1, 1 },
      alpha = 0.9,
      hold = 0.2,          -- seconds at full strength
      fade = 0.5,          -- seconds to fade out
    },
  },

  -- Your rage, energy or mana as a full ring (Power.lua): a thin line
  -- between the swing hairline (58) and the health and mana arcs (85),
  -- filling clockwise from the top in the power's colour; a druid's
  -- follows the form. In combat always (in_combat); out of combat rage
  -- while you have any, energy while not full, mana at mana_low or less.
  -- While it shows mana, the mana arc above stays away.
  power = {
    enabled = true,
    size = 68,           -- pixels across; the line is its outer 7%
    in_combat = true,
    mana_low = 0.6,
    alpha = 0.85,
    track_alpha = 0.15,
    colors = {
      MANA = { 0.25, 0.5, 1 },
      RAGE = { 0.95, 0.3, 0.15 },
      ENERGY = { 1, 0.85, 0.2 },
      FOCUS = { 1, 0.55, 0.25 },
    },
  },

  -- Your pet in trouble (Pet.lua), lower left of the pointer (the bottom
  -- of the wheel is health: yours lower right, your pet's lower left): its
  -- portrait with a pulsing red ring while its health is under `low`.
  -- Otherwise nothing. Out of combat the buff bar tells you it's missing.
  pet = {
    enabled = true,
    -- false: no portrait. The G wheel's pet heal slice at the mouse
    -- pulses red on its own (PadKeys_Radial lights).
    portrait = true,
    size = 30,
    x = -27,             -- its top right, from the centre
    y = -27,
    low = 0.6,           -- as the healing potion lights for your health
    -- Heavy damage lights the G wheel's pet heal slice for `hold` seconds:
    -- a crit or crushing blow, or burst_hits hits within burst_window.
    burst_hits = 3,
    burst_window = 2,
    hold = 3,
    pulse = 0.35,        -- seconds per pulse
    combat_only = true,
  },

  -- Your debuffs, left of the pointer: Blizzard's debuff frame (Dock.lua),
  -- with its icons, times and dispel-type borders. debuffs_point is the
  -- frame's point placed at x, y from the centre ("RIGHT": it grows
  -- leftwards from there). debuffs_scale against its Edit Mode size. Edit
  -- Mode still shows it where Blizzard keeps it.
  debuffs = true,
  debuffs_point = "RIGHT",
  debuffs_x = -40,
  debuffs_y = 0,
  debuffs_scale = 0.92,
  -- Debuffs dim while the mouse moves or a warning is up (PadKeys
  -- attention); true dims them while you cast too.
  debuffs_dim_on_cast = false,
  -- Debuffs never shown there (spell IDs, or names as the tooltip shows
  -- them, in your client's language): invisible, their slot stays.
  -- Pressing a bandage under Recently Bandaged flashes it above the
  -- pointer instead (PadKeys_NotReady).
  debuffs_hide = {
    11196,           -- Recently Bandaged
    8326,            -- Ghost, after you die
    "Boosted Rest",  -- no more rested experience from a Camp Tent
  },

  -- Your totems and own buffs (casts) above right of the pointer, over
  -- the tracked buffs (Totems.lua): timers running on you, like them. One
  -- icon per totem that is down or buff in `casts` running, draining
  -- with its time left, the seconds on it. point is the row's point placed at x, y from the centre: "BOTTOMLEFT"
  -- grows right from there, "TOP" centres the row under it.
  -- beside_buffs: on the tracked buffs' line, right after the last one
  -- showing; x, y (the buffs' corner) while none does. For one line, set
  -- Tracked Buffs to horizontal in Edit Mode (a wow-settings layout).
  totems = {
    enabled = true,
    icon_size = 29,
    gap = 3,
    point = "BOTTOMLEFT",
    x = 30,
    y = 35,
    beside_buffs = true,
    countdown = true,
    -- The seconds as big as on the tracked buffs (PadKeys_Cooldowns
    -- buff_text_scale), so Elune's Light reads like Renew. false, or
    -- while no tracked buff has shown yet: countdown_size.
    same_text = true,
    countdown_size = 12,
    -- Your own buffs on the same row, after the totems: name (your
    -- client's language) = seconds, timed from your cast.
    casts = {
      ["Elune's Light"] = 15,  -- Night Elf racial, 10% crit
      ["Lightning Mastery"] = 15,  -- shaman, 16166: faster Lightning Bolt,
                                   -- no Chain Lightning cooldown
      ["Bestial Wrath"] = 18,  -- hunter: on the pet, cast by you
    },
  },

  -- A buff you need that is missing, in combat, just above the pointer
  -- (Missing.lua): its icon with a red frame. Per class: `spell` the buff
  -- to have, `group` the buffs that replace each other (any rank). `any`:
  -- any of the group will do, and the icon is the one you cast last
  -- (`spell` until then). `lasts`: seconds the buff lasts after your cast;
  -- `ends_on`: spells whose cast uses it up. `expiring`: its last seconds
  -- show too, with a pulsing amber frame (a buff with a time). Buffs
  -- are secret in combat: what is on you is read as combat starts and
  -- followed by your own casts. Out of combat the buff bar shows it.
  missing = {
    enabled = true,
    size = 29,
    point = "BOTTOM",    -- the icon's point placed at x, y from the centre
    x = 0,
    y = 40,
    buffs = {
      HUNTER = {
        spell = 13165,   -- Aspect of the Hawk
        group = { 13165, 13163, 5118, 13159, 20043, 13161 },  -- Hawk, Monkey,
                         -- Cheetah, Pack, Wild, Beast
      },
      PALADIN = {
        spell = 20154,   -- Seal of Righteousness
        group = { 20154, 21082, 20165, 20166, 20164, 20375 },  -- Righteousness,
                         -- the Crusader, Light, Wisdom, Justice, Command
        any = true,
        lasts = 30,
        expiring = 5,    -- an amber frame for its last 5 seconds
        ends_on = { 20271 },  -- Judgement
      },
      WARRIOR = {
        spell = 6673,    -- Battle Shout (any rank)
        lasts = 120,
        expiring = 5,    -- an amber frame for its last 5 seconds
      },
    },
  },

  -- Your target's cast or channel beside the mouse: its icon draining,
  -- and its name. Off: the big cooldowns took its place, and nameplates
  -- show casts too. true shows it above right of the pointer again.
  target_cast = false,

  -- Boss abilities from Blizzard's encounter timeline, upper left of the
  -- pointer, as the timeline highlights them (a few seconds before they
  -- land): icon, countdown and name to the left. Up to this many at once,
  -- stacking upwards from boss_x, boss_y (the lowest row's lower right).
  -- Blizzard's own timeline stays where it is.
  boss = true,
  boss_rows = 3,
  boss_x = -30,
  boss_y = 35,

  -- Your tracked buffs (Blizzard's Cooldown Manager, "Tracked Buffs")
  -- beside the mouse, while they are on you, with their time left. Pick
  -- the buffs in the Cooldown Manager's options. buffs_point is the
  -- viewer's point placed at x, y from the centre: "BOTTOMLEFT" puts it
  -- above and to the right, on the swing ring and above the big
  -- cooldowns. buffs_scale shrinks it against its Edit Mode size while
  -- docked.
  -- The golden glow (Glow.lua): Blizzard's proc shine around a buff's
  -- icon from when it starts while it shows (seconds 0; a number stops
  -- it sooner): a tracked buff as its icon shows (tracked), a timed own
  -- buff (totems.casts) as you cast it.
  glow = {
    enabled = true,
    seconds = 0,
    tracked = true,
  },

  buffs = true,
  -- Close the gap a tracked buff leaves as it ends: the ones showing
  -- move left, in the Cooldown Manager's order (Dock.lua).
  buffs_close_gaps = true,
  buffs_point = "BOTTOMLEFT",
  buffs_x = 30,
  -- Clear of the big cooldowns' row (34 px icons, at the centre).
  buffs_y = 35,
  buffs_scale = 0.8,

  -- Icon size and text size of the target cast and boss rows, and the
  -- target cast's place against the centre, in pixels (positive y
  -- is up).
  icon_size = 37,
  text_size = 13,
  x = 92,
  y = -80,
  -- Slightly rounded corners, as on the PadKeys bar; false for square.
  rounded = true,

  -- The game's arrow hidden over the 3D world (Pointer.lua), so the ring
  -- and the G wheel's copy are your pointer. It stays over the interface,
  -- while you drag something and while a spell waits for a target.
  -- Without flicker it needs the software cursor (CVar HardwareCursor 0,
  -- set in wow-settings). false: the arrow as always.
  hide_pointer = true,
  -- Hidden over the interface too (bags, bars, windows): you click with
  -- the ring's centre (PadKeys/Config.lua cursor_offset at 0, 0).
  hide_pointer_ui = true,
}

-- Your changes from the in-game options, over the values above.
ns.load_options("readout", ns.config.readout)
