-- PadKeys_Radial settings. Edit, then /reload. The keys (G, Cmd+G,
-- Shift+G, Ctrl+G) are in PadKeys/Config.lua.

local ns = PadKeys

-- Hold to open, point with the mouse, release to run the pick. All work in
-- combat; the page is the key you press. Only G changes with the
-- situation: Bar 6 in a fight, the town page while resting in an inn
-- or a city, Bar 7 otherwise, with your consumables as an outer ring
-- (potions in a fight, food and water out; none while resting). The other
-- keys never change: Cmd+G Bar 8, Shift+G target markers, Ctrl+G the
-- main menu.
-- Bar 7 west on every class: the first tracking you know, gathering first.
local TRACK = { "Find Herbs", "Find Minerals", "Find Treasure",
                "Track Beasts", "Track Humanoids", "Sense Undead",
                "Sense Demons" }

ns.config.radial = {
  -- Size against Blizzard's gamepad radial (1 = the same size).
  scale = 0.35,
  -- Icon size against Blizzard's (1 = the same), on top of scale.
  icon_scale = 1.5,
  -- Open centred on the pointer's tip (not moved by cursor_offset in
  -- PadKeys/Config.lua), so pointing at an icon picks it. false opens at
  -- x, y from the screen centre.
  at_cursor = true,
  x = 0,
  y = 0,
  -- The page's name above the wheel (e.g. "Actions · Action Bar 6");
  -- false: none, only the page dots.
  title = false,
  -- Action pages: the cooldown countdown over an icon, in this font size,
  -- and the icon's opacity while it can't be cast (0 is invisible). The
  -- global cooldown alone shows nothing; a charge recharging shows the
  -- countdown but keeps the icon solid.
  countdown_size = 14,
  -- Stack counts of items and reagents on an icon's lower right.
  count_size = 14,
  cooldown_alpha = 0.35,
  -- Mouse distance before a direction picks a segment.
  dead_zone = 8,
  -- A second ring of icons (G's consumables): its distance against the
  -- first ring, and its icons' size against the first ring's. Flicking at
  -- least outer_from pixels picks from it; nil is halfway between the
  -- rings (about 59 px at scale 0.35).
  outer_spacing = 1.6,
  outer_icon_scale = 0.85,
  outer_from = nil,

  -- Segments go counter-clockwise from east (right), eight per page;
  -- false leaves one empty.

  -- The ring pages (Ring.lua).
  ring = {
    -- The page G opens, as a macro condition: the first that is true.
    -- By default Action Bar 6 (actions) in combat or with an enemy
    -- targeted (your opener), the town page (town, below) while resting
    -- in an inn or a city, else Action Bar 7 (extra: mount, food, buffs).
    -- Any page works: actions, extra, third, markers, menu, items, town.
    main_pick = "[combat][harm,nodead] actions; [resting] town; extra",
    -- The consumables (items, below) as G's outer ring: flick further out
    -- to use one. false for a single ring. The town page never has one.
    main_outer = true,
    -- Action Bar 6 (Blizzard's MultiBar5) starts at action slot 145.
    first_slot = 145,
    -- G's page out of combat: Action Bar 7 (MultiBar6) starts at slot 157.
    extra_first_slot = 157,
    -- The Cmd+G page: Action Bar 8 (MultiBar7) starts at slot 169.
    third_first_slot = 169,
    -- Cmd+G's outer ring: Bar 8 slots 9-12 as smaller icons just outside
    -- the inner ones, by direction (1 = E, counter-clockwise; segment =
    -- Bar 8 slot). Flick further out to cast one; where a direction has
    -- none, flicking far still casts the inner icon. {} for one ring.
    -- The shaman totems in `place` below fit this: Windfury SE with Grace
    -- of Air outside it, Strength of Earth S with Stoneskin, Healing
    -- Stream SW with Mana Spring.
    third_outer = { [8] = 9, [7] = 10, [6] = 11 },
    -- Target markers 1-8: star, circle, diamond, triangle, moon, square,
    -- cross, skull; sent as marker_macro. Skull at the top.
    markers = { 6, 7, 8, 1, 2, 3, 4, 5 },
    marker_macro = "/tm %d",
  },

  -- Spells put on their bar slots at login and when you learn a spell or
  -- rank (Place.lua), per class (UnitClass's English name): bar number as
  -- Edit Mode names it, then slot = spell name, or a list of names where
  -- the first you know goes there (a talent spell picks itself per talent
  -- tree). Spells you don't know yet are skipped; a slot that holds its
  -- spell is left alone; anything else on a listed slot is replaced. Out
  -- of combat only. Unlisted slots are yours to fill by hand (a mount
  -- from your collection, say). {} for a class places nothing.
  -- To change a listed slot in game: drag your spell onto it (or clear
  -- it), then /padkeys save; kept per class and talent tree, and
  -- /padkeys reset drops it.
  --
  -- Every class follows one map, so a direction means the same thing on
  -- every character. Slots go 1 E, 2 NE, 3 N, 4 NW, 5 W, 6 SW, 7 S, 8 SE.
  -- The wheels hold what your regular bars don't: answers to what the
  -- readouts show, and the between-fights kit.
  --
  --   Dir  G in combat (Bar 6)          G out of combat (Bar 7)  Cmd+G (Bar 8)
  --   E    big offensive cooldown       mount                    mode 1
  --   NE   big self-buff                long self-buff           mode 2
  --   N    escape or move (lit: boss)   group buff               mode 3
  --   NW   interrupt (lit: casting)     second buff or enchant   mode 4
  --   W    clear a debuff, break CC     tracking                 mode 5
  --   SW   mana spell (lit: mana)       make things (water ...)  tool 1
  --   S    pet heal or 2nd defensive    pet                      tool 2
  --   SE   self-heal or defensive       resurrect                tool 3
  --
  -- Modes are what you switch between (stances, forms, aspects, auras,
  -- demons); tools are what you put down or use now and then (traps,
  -- seals, teleports). The shaman's Bar 8 is all totems.
  place = {
    WARRIOR = {
      [6] = {
        { "Death Wish", "Sweeping Strikes", "Recklessness" }, -- E
        "Battle Shout",                                       -- NE
        { "Intercept", "Charge" },                            -- N
        { "Pummel", "Shield Bash" },                          -- NW
        "Berserker Rage",                                     -- W: breaks fear
        "Bloodrage",                                          -- SW: rage
        { "Shield Wall", "Retaliation" },                     -- S
        { "Last Stand", "Shield Block" },                     -- SE
      },
      [7] = { [5] = TRACK },
      [8] = {
        "Battle Stance", "Defensive Stance", "Berserker Stance", -- E NE N
        [6] = "Demoralizing Shout",                              -- SW
        [7] = "Thunder Clap",                                    -- S
        [8] = "Challenging Shout",                               -- SE
      },
    },
    PALADIN = {
      [6] = {
        { "Repentance", "Holy Shield", "Divine Favor" },      -- E: by tree
        nil,                                                  -- NE
        "Blessing of Freedom",                                -- N
        "Hammer of Justice",                                  -- NW
        { "Cleanse", "Purify" },                              -- W
        nil,                                                  -- SW
        { "Divine Shield", "Divine Protection" },             -- S
        "Lay on Hands",                                       -- SE
      },
      [7] = {
        { "Summon Charger", "Summon Warhorse" },              -- E
        "Righteous Fury",                                     -- NE
        { "Blessing of Kings", "Blessing of Might", "Blessing of Wisdom" }, -- N
        { "Blessing of Sanctuary", "Blessing of Salvation",
          "Blessing of Light" },                              -- NW
        TRACK,                                                -- W
        [8] = "Redemption",                                   -- SE
      },
      [8] = {
        "Devotion Aura", "Retribution Aura", "Concentration Aura", -- E NE N
        { "Fire Resistance Aura", "Frost Resistance Aura",
          "Shadow Resistance Aura" },                         -- NW
        "Sanctity Aura",                                      -- W
        "Seal of Righteousness",                              -- SW
        { "Seal of Command", "Seal of the Crusader" },        -- S
        { "Seal of Wisdom", "Seal of Light" },                -- SE
      },
    },
    HUNTER = {
      [6] = {
        "Rapid Fire",                                         -- E
        { "Bestial Wrath", "Intimidation" },                  -- NE
        "Feign Death",                                        -- N
        { "Scatter Shot", "Wyvern Sting" },                   -- NW
        nil, nil,                                             -- W SW
        "Mend Pet",                                           -- S
        "Deterrence",                                         -- SE
      },
      [7] = {
        nil, "Trueshot Aura", nil, nil,                       -- E NE N NW
        TRACK,                                                -- W
        nil,                                                  -- SW
        "Call Pet",                                           -- S
        "Revive Pet",                                         -- SE
      },
      [8] = {
        "Aspect of the Hawk", "Aspect of the Monkey",
        "Aspect of the Cheetah", "Aspect of the Pack",        -- E NE N NW
        { "Aspect of the Wild", "Aspect of the Beast" },      -- W
        "Freezing Trap", "Frost Trap",                        -- SW S
        { "Explosive Trap", "Immolation Trap" },              -- SE
      },
    },
    ROGUE = {
      [6] = {
        { "Adrenaline Rush", "Cold Blood", "Preparation" },   -- E: by tree
        "Slice and Dice",                                     -- NE
        "Sprint",                                             -- N
        "Kick",                                               -- NW
        "Blind",                                              -- W
        nil,                                                  -- SW
        "Vanish",                                             -- S
        "Evasion",                                            -- SE
      },
      [7] = { [5] = TRACK, [6] = "Poisons" },                 -- W, SW
      [8] = {
        "Stealth", "Pick Pocket", "Distract", "Sap", "Detect Traps",
        "Disarm Trap", "Pick Lock",                           -- SW S
      },
    },
    PRIEST = {
      [6] = {
        "Inner Focus",                                        -- E
        "Power Infusion",                                     -- NE
        "Fade",                                               -- N
        { "Silence", "Psychic Scream" },                      -- NW
        "Dispel Magic",                                       -- W
        nil,                                                  -- SW
        "Power Word: Shield",                                 -- S
        { "Desperate Prayer", "Flash Heal" },                 -- SE
      },
      [7] = {
        nil,                                                  -- E
        "Inner Fire",                                         -- NE
        "Power Word: Fortitude",                              -- N
        { "Divine Spirit", "Shadow Protection" },             -- NW
        TRACK,                                                -- W
        [8] = "Resurrection",                                 -- SE
      },
      [8] = {
        "Shadowform", "Fear Ward", "Shackle Undead", "Mind Control",
        "Mind Soothe",                                        -- E to W
        "Lightwell", "Holy Nova", "Mana Burn",                -- SW S SE
      },
    },
    MAGE = {
      [6] = {
        { "Arcane Power", "Combustion", "Cold Snap" },        -- E: by tree
        { "Presence of Mind", "Ice Barrier" },                -- NE
        "Blink",                                              -- N
        "Counterspell",                                       -- NW
        "Remove Lesser Curse",                                -- W
        "Evocation",                                          -- SW
        "Mana Shield",                                        -- S
        "Ice Block",                                          -- SE
      },
      [7] = {
        nil,                                                  -- E
        { "Mage Armor", "Ice Armor", "Frost Armor" },         -- NE
        "Arcane Intellect",                                   -- N
        { "Dampen Magic", "Amplify Magic" },                  -- NW
        TRACK,                                                -- W
        "Conjure Water",                                      -- SW
        "Conjure Food",                                       -- S: no pet
      },
      -- No modes: teleports top, portals left, then Slow Fall and gems.
      [8] = {
        { "Teleport: Stormwind", "Teleport: Orgrimmar" },     -- E
        { "Teleport: Ironforge", "Teleport: Undercity" },     -- NE
        { "Teleport: Darnassus", "Teleport: Thunder Bluff" }, -- N
        { "Portal: Stormwind", "Portal: Orgrimmar" },         -- NW
        { "Portal: Ironforge", "Portal: Undercity" },         -- W
        { "Portal: Darnassus", "Portal: Thunder Bluff" },     -- SW
        "Slow Fall",                                          -- S
        { "Conjure Mana Ruby", "Conjure Mana Citrine",
          "Conjure Mana Jade", "Conjure Mana Agate" },        -- SE
      },
    },
    WARLOCK = {
      [6] = {
        { "Amplify Curse", "Fel Domination" },                -- E
        { "Demonic Sacrifice", "Shadow Ward" },               -- NE
        "Death Coil",                                         -- N
        "Fear",                                               -- NW
        nil,                                                  -- W
        { "Dark Pact", "Life Tap" },                          -- SW
        "Health Funnel",                                      -- S
        "Drain Life",                                         -- SE
      },
      [7] = {
        { "Summon Dreadsteed", "Summon Felsteed" },           -- E
        { "Demon Armor", "Demon Skin" },                      -- NE
        "Unending Breath",                                    -- N
        "Detect Invisibility",                                -- NW
        TRACK,                                                -- W
        { "Create Healthstone (Major)", "Create Healthstone (Greater)",
          "Create Healthstone", "Create Healthstone (Lesser)",
          "Create Healthstone (Minor)" },                     -- SW
        nil,                                                  -- S
        { "Create Soulstone (Major)", "Create Soulstone (Greater)",
          "Create Soulstone", "Create Soulstone (Lesser)",
          "Create Soulstone (Minor)" },                       -- SE
      },
      [8] = {
        "Summon Imp", "Summon Voidwalker", "Summon Succubus",
        "Summon Felhunter", "Eye of Kilrogg",                 -- E to W
        "Ritual of Summoning", "Enslave Demon",               -- SW S
        { "Inferno", "Ritual of Doom" },                      -- SE
      },
    },
    DRUID = {
      [6] = {
        { "Nature's Swiftness", "Tiger's Fury" },             -- E
        "Barkskin",                                           -- NE
        "Dash",                                               -- N
        { "Bash", "Feral Charge" },                           -- NW
        { "Remove Curse", "Abolish Poison", "Cure Poison" },  -- W
        "Innervate",                                          -- SW
        { "Frenzied Regeneration", "Rejuvenation" },          -- S
        { "Swiftmend", "Regrowth" },                          -- SE
      },
      [7] = {
        "Travel Form",                                        -- E
        "Thorns",                                             -- NE
        "Mark of the Wild",                                   -- N
        "Omen of Clarity",                                    -- NW
        TRACK,                                                -- W
        [8] = "Rebirth",                                      -- SE
      },
      [8] = {
        { "Dire Bear Form", "Bear Form" }, "Cat Form",        -- E NE
        "Moonkin Form", "Aquatic Form", "Prowl",              -- N NW W
        "Entangling Roots", "Hibernate", "Soothe Animal",     -- SW S SE
      },
    },
    SHAMAN = {
      [6] = {
        { "Elemental Mastery", "Nature's Swiftness" },        -- E
        "Lightning Shield",                                   -- NE
        "Ghost Wolf",                                         -- N
        "Earth Shock",                                        -- NW
        { "Cure Poison", "Cure Disease" },                    -- W
        "Mana Tide Totem",                                    -- SW
        { "Chain Heal", "Healing Wave" },                     -- S
        { "Lesser Healing Wave", "Healing Wave" },            -- SE
      },
      [7] = {
        nil, nil,                                             -- E NE
        "Water Walking",                                      -- N
        { "Windfury Weapon", "Flametongue Weapon", "Frostbrand Weapon",
          "Rockbiter Weapon" },                               -- NW
        TRACK,                                                -- W
        [8] = "Ancestral Spirit",                             -- SE
      },
      -- Cmd+G (Action Bar 8). Slots 1-8 go E, NE, N, NW, W, SW, S, SE;
      -- 9-11 are the small icons outside SE, S, SW (ring.third_outer).
      [8] = {
        "Magma Totem",            -- 1 E
        "Searing Totem",          -- 2 NE
        "Totemic Projection",     -- 3 N: moves your totems
        "Call of the Elements",   -- 4 NW: drops all four
        "Call of the Ancestors",  -- 5 W
        "Healing Stream Totem",   -- 6 SW
        "Strength of Earth Totem", -- 7 S
        "Windfury Totem",         -- 8 SE
        "Grace of Air Totem",     -- 9 outside SE
        "Stoneskin Totem",        -- 10 outside S
        "Mana Spring Totem",      -- 11 outside SW
      },
      -- Ctrl+Q E R T (Action Bar 4, slots 1-4): utility totems and Recall.
      [4] = {
        "Earthbind Totem",        -- Ctrl+Q
        "Grounding Totem",        -- Ctrl+E
        "Tremor Totem",           -- Ctrl+R
        "Totemic Recall",         -- Ctrl+T: removes your totems
      },
    },
  },

  -- The consumables (G's outer ring, Items.lua). Each set is eight segments
  -- (east, then counter-clockwise; false leaves one empty). A segment is a
  -- list of item names, best first: the first one in your bags is used.
  -- { spell = { "Astral Recall" } } holds the first of those spells you
  -- know instead of an item; with item names beside it
  -- ({ "Free Action Potion", spell = { ... } }) the spell wins when known.
  -- { use = "Drink" } instead takes any item in your bags whose use is
  -- that spell (Drink, Food, First Aid for bandages), the highest item
  -- level your level allows. The picks are made out of combat, as your
  -- bags change; in combat a used-up item stays, greyed, until combat ends.
  items = {
    -- Which set the wheel shows, as a macro condition: the first that is
    -- true. Set names are lower-case letters. e.g.
    -- "[stealth] sneak; [combat] fight; rest" with a `sneak` set below.
    pick = "[combat] fight; rest",
    sets = {
      -- In the directions of the readouts at the mouse: buffs upper
      -- right, healing lower right (where your incoming damage shows).
      -- Bandages west, the Hearthstone north and Astral Recall north-west
      -- in both sets (in a fight, to hearth out of one going badly). Mana south-west and health
      -- south-east in both sets too: the mana potion and the drink, the
      -- healing potion and the food.
      fight = {
        { "Mighty Rage Potion", "Great Rage Potion", "Rage Potion" },   -- E
        { "Limited Invulnerability Potion" },                           -- NE
        { "Hearthstone" },                                              -- N
        -- NW: Astral Recall for shamans, as out of combat; else the potion.
        { "Free Action Potion", spell = { "Astral Recall", "Ancestral Recall" } },
        { use = "First Aid" },                                          -- W
        { "Major Mana Potion", "Superior Mana Potion", "Greater Mana Potion",
          "Mana Potion", "Lesser Mana Potion", "Minor Mana Potion" },  -- SW
        { "Major Healthstone", "Greater Healthstone", "Healthstone",
          "Lesser Healthstone", "Minor Healthstone" },                  -- S
        { "Major Healing Potion", "Superior Healing Potion",
          "Greater Healing Potion", "Healing Potion", "Lesser Healing Potion",
          "Minor Healing Potion" },                                     -- SE
      },
      rest = {
        -- E: while you carry quest items you can use, opens the bags
        -- holding them, with those items lit (QuestItems.lua).
        { quest_items = true },
        false,                                                   -- NE
        { "Hearthstone" },                                       -- N
        -- NW: the shaman's second hearthstone, beside the first.
        { spell = { "Astral Recall", "Ancestral Recall" } },
        -- W: bandages, as in the fight set, in combat or out.
        { use = "First Aid" },
        { use = "Drink" },                                       -- SW, as the mana potion
        false,                                                   -- S
        { use = "Food" },                                        -- SE, as the healing potion
      },
    },
  },

  -- Quest items with a Use: get a pulsing gold border in your open bags
  -- (QuestItems.lua), however the bags were opened.
  quest_glow = {
    enabled = true,
    color = { 1, 0.82, 0.1 },
    pulse = 1,           -- seconds per pulse
  },

  -- The town page (Town.lua): G while resting, for town errands. Eight
  -- segments, east then counter-clockwise; false leaves one empty. Each
  -- is one of:
  --   { track_all = { "Repair", "Mailbox" }, label = ..., icon = ... }
  --                             all those minimap trackings: on if any is
  --                             off, else all off (names as the minimap's
  --                             tracking menu shows them; missing ones
  --                             are skipped; grey while all are off)
  --   { track = { "Repair" } }  one tracking on or off
  --   { macro = "/cbuddy", label = "Consumabuddy", icon = ...,
  --     addon = "Consumabuddy" } run a macro, only with that addon loaded
  --   { menu = "professions" }  a main-menu entry (names under menu.pages)
  --   { "Tailoring", ... }      the first spell you know that no earlier
  --                             segment took (a profession's window)
  -- Mailboxes, banks and vendors are people and objects you walk up to;
  -- tracking finds them, and PadKeys_Cursor handles their windows.
  town = {
    { macro = "/cbuddy", label = "Consumabuddy", addon = "Consumabuddy",
      icon = "Interface\\Icons\\INV_Potion_93" },                 -- E
    -- NE: all town tracking on, or all off again.
    { track_all = { "Repair", "Class Trainer", "Trainer", "Profession Trainers",
                    "Profession Trainer", "General Goods", "Food & Drink",
                    "Mailbox", "Banker", "Auctioneer" },
      label = "Town tracking", icon = "Interface\\Icons\\INV_Misc_Map_01" },
    { menu = "lfd" },                                               -- N: Dungeon Finder
    { menu = "pvp" },                                               -- NW: battlegrounds
    { menu = "guild" },                                             -- W
    { menu = "calendar" },                                          -- SW
    { menu = "professions" },                                       -- S
    { menu = "collections" },                                       -- SE: mounts, pets
  },
  -- Your professions, if you want them there instead, e.g.
  --   { "Alchemy", "Blacksmithing", "Engineering", "Leatherworking",
  --     "Tailoring", "Enchanting" }, { "Cooking" }, { "First Aid" },
  --   { menu = "professions" }

  -- A faint copy of the wheels that follows the mouse (Ghost.lua): each
  -- page in `rings` as a ring of small icons around the cursor, the first
  -- inside ("main" is whatever G opens now). The G ring sits where the G
  -- wheel's icons will. Lit segments (below) show at full strength with a
  -- white frame in a dark edge, so they stand out over the map and bags.
  ghost = {
    enabled = true,
    rings = { "main", "items" },
    -- "lit": only the lit segments, each where its wheel icon will be;
    -- "combat": the whole copy in combat, and out of it while a segment is
    -- lit by a rule other than health or mana; "always".
    show = "lit",
    alpha = 1,          -- the whole copy
    idle_alpha = 0.25,  -- an icon that isn't lit
    icon_scale = 1.4,   -- against the wheel's icons (about 28 px; with
                        -- the 2 px white frame of a lit icon, neighbours
                        -- on the inner ring, 35 px apart, stay clear);
                        -- outer rings are spaced by outer_spacing above,
                        -- as on the wheel
    fade = 0.2,         -- seconds to fade in or out
    edge = 2,           -- pixels of dark edge around a lit icon's frame
    edge_alpha = 0.85,  -- 0 for no edge
    countdown_size = 13, -- seconds left on an icon on cooldown
    pulse = 0.7,        -- seconds per pulse of a pulsing frame
  },

  -- Lit segments, on the wheels and their faint copy, per page and
  -- segment (1 = east, counter-clockwise). For the items page, per set.
  -- Lighting only changes the look; the segment does what it always does.
  -- On an action page only spells light: an item there (a Hearthstone)
  -- never does.
  -- Any rule can add color = { r, g, b } for its frame on the copy at the
  -- mouse (white otherwise) and pulse = true to make that frame pulse.
  --   { health = 0.35 }  your health under 35%; add hits = true to light
  --                      it too for a few seconds after heavy damage (the
  --                      incoming-damage readout's crit or burst)
  --   { pet = 0.35 }     your pet's health under 35%, or a few seconds
  --                      after it takes heavy damage (the pet readout);
  --                      with health beside it ({ pet = 0.35, health =
  --                      0.5 }) your own health while you have no pet
  --   { mana = 0.25 }    your mana under 25%
  --   { pull = 6 }       an enemy targeted before combat, and the first
  --                      6 seconds of combat
  --   "proc"             the spell's proc glow is on (SpellActivationOverlay
  --                      or Blizzard's own); action pages only
  --   "ready"            usable and off cooldown; action pages only
  --   "casting"          your target is casting (to interrupt)
  --   { combo = 5 }      5 combo points on your target
  --   spells = { ... }   added to any rule on an action page: lit only
  --                      while the slot holds one of these spells (names
  --                      as the spellbook shows them)
  --   "boss"             Blizzard's encounter timeline highlights a boss
  --                      ability (a few seconds before it lands): put it on
  --                      a defensive or a movement spell
  --
  -- In combat G's slices follow the readouts at the mouse, so a readout
  -- lighting up points at the slice that answers it. Each side of the
  -- wheel has one theme: the top is timing (boss abilities, cooldowns
  -- back, buffs and totems running), the right your power, the bottom
  -- health, the left debuffs. Action Bar 6 follows the map under `place`
  -- (above): slot 1 (east) your big cooldown, ready right of the mouse;
  -- slot 3 (north) your escape, lit as a boss ability comes; slot 4
  -- (north-west) your interrupt, lit while your target casts; slot 6
  -- (south-west) a mana spell, lit under 25% mana; slot 7 (south) heal
  -- your pet, or with no pet a second defensive lit by your own health;
  -- slot 8 (south-east) your heal or defensive, beside the healing potion
  -- and healthstone on the consumables ring.
  -- Ready cooldowns aren't lit: the column right of the mouse shows them.
  lights = {
    actions = {
      [3] = "boss",                         -- escape, north
      [4] = "casting",                      -- interrupt, north-west
      [6] = { mana = 0.25,                  -- mana spell, south-west
              spells = { "Evocation", "Innervate", "Life Tap",
                         "Dark Pact", "Mana Tide Totem" } },
      [7] = { pet = 0.35, health = 0.5, hits = true, -- heal pet, south:
              color = { 1, 0.1, 0.1 }, pulse = true },  -- a red frame, pulsing
      [8] = { health = 0.35, hits = true }, -- your heal, south-east
    },
    items = {
      fight = {
        [6] = { mana = 0.25 },                -- mana potion, south-west
        [7] = { health = 0.5, hits = true },  -- healthstone, south
        -- Health only: lit by heavy hits it lit at almost full health.
        [8] = { health = 0.6 },               -- healing potion, south-east
      },
    },
  },

  -- The main-menu page (Menu.lua).
  menu = {
    -- Page keys while it is open, also with a modifier held (Ctrl from
    -- Ctrl+G): scroll the mouse wheel. Add keys ("Q") to page with them too.
    page_keys = {
      -- The Ctrl variants win over PadKeys_Auras' Ctrl+wheel while it's open.
      previous = { "MOUSEWHEELUP", "CTRL-MOUSEWHEELUP" },
      next = { "MOUSEWHEELDOWN", "CTRL-MOUSEWHEELDOWN" },
    },
    -- The page it opens on.
    start_page = 2,
    -- Names are entries of Blizzard's radial that have a button to click
    -- (Menu.lua): bags, buffs, calendar, character, collections, guild,
    -- legacy, lfd, map, professions, pvp, spellbook, store, talents, time.
    -- The game menu is not one: Esc opens it.
    pages = {
      { "lfd", "legacy", "store", "guild", false, "buffs", false, "collections" },
      { "bags", "professions", "character", "talents", "map", false, false, "spellbook" },
      { "time", "calendar", false, false, "pvp", false, false, false },
    },
  },
}

-- Your changes from the in-game options, over the values above.
ns.load_options("radial", ns.config.radial)
