-- PadKeys_Combat settings. Edit, then /reload. Many can also be
-- changed in game: Options > AddOns > PadKeys (Options.lua); what you set
-- there is saved and wins over this file.

local ns = PadKeys

ns.config.combat = {
  -- A short text in the middle of the screen when you enter and leave
  -- combat, in white and the PadKeys font (PadKeys/Config.lua, theme).
  banner = true,
  enter_text = "Combat",
  leave_text = "Out of Combat",
  size = 28,
  -- Offset from the centre of the screen, in pixels (positive is up).
  x = 0,
  y = 120,
  -- Seconds to fade in, stay, and fade out.
  fade_in = 0.15,
  hold = 0.8,
  fade_out = 0.6,
  -- Blizzard's damage meter starts empty as you enter combat (Meter.lua):
  -- all its sessions are cleared, so it shows this fight only. false keeps
  -- them.
  reset_meter = true,
}

-- Buff bar (Buffs.lua): out of combat, a row of icons for what's missing
-- or running out: the long buffs your class and group should have,
-- consumables whose buff you don't have, and your supplies. A red frame
-- is missing, yellow with a time is running out, grey with a number is a
-- supply. Click an icon to fix it: the buff is cast on whoever needs it
-- first, the consumable used, poison put on the weapon, the pet called.
-- Times on an icon are in one unit (2h, 45m, 30s); hover for its name,
-- the exact time and who is missing it (the number on its top right).
-- Combat hides it at once; it fades back in as you leave (fade_in).
ns.config.combat.buffs = {
  enabled = true,
  -- Seconds left under which a buff shows (5 minutes).
  warn_at = 300,
  -- Where the list sits: just over the first of these frames that shows,
  -- wherever Edit Mode or a drag puts it (y: the icons' bottom over its
  -- top). A shaman's totem bar, else the PadKeys bar (room for the combo
  -- pips between them); with neither it goes to "center". Other choices:
  -- "center" puts its top x, y from the middle of the screen, e.g.
  -- y = -120; a frame's name without above puts it under that frame,
  -- e.g. "PlayerFrame" or "TargetFrame" (party and pet frames sit under
  -- the player frame, so it can cover them).
  -- x, y move it, in pixels (positive y is up).
  anchor = { "MultiCastActionBarFrame", "PadKeysBar" },
  above = true,
  x = 0,
  y = 20,
  icon_size = 32,
  size = 14,           -- the numbers on the icons
  max_rows = 10,       -- icons at most
  -- Names listed per buff before "+N", in the hover text.
  max_names = 3,
  -- Rogues: the poison a click puts on each weapon (the first item in your
  -- bags whose name holds this; any poison if none).
  poison_main = "Instant Poison",
  poison_off = "Deadly Poison",
  -- Hide the list while resting (in an inn or a city).
  hide_resting = true,
  -- Buffs to leave out: fortitude, mark, intellect, spirit, blessing,
  -- mage_armor, demon_armor, inner_fire, omen, thorns, trueshot, poisons,
  -- lightning_shield (Lightning or Water Shield, charges on the icon), imbue (Enhancement shamans only; Elemental and
  -- Restoration get an oil from the consumables instead).
  -- e.g. ignore = { spirit = true },
  ignore = {},
  -- Consumables in your bags whose buff you don't have (elixirs, flasks,
  -- scrolls, Well Fed food, sharpening stones and oils), out of combat.
  consumables = true,
  -- Only consumables that are for you, as Consumabuddy lists them: among
  -- the best 5 of their section (elixirs, food, weapon buffs, ...) for
  -- your stat-value profile and level, with a score above 0. Flagged as
  -- a healer (PadKeys/Config.lua role, or your group role): your class's
  -- healing profile; otherwise the profile of your talent tree with the
  -- most points. Stones and oils: a weapon holds one, so the best one you
  -- carry that fits a bare weapon (score above 0). Scrolls: the best one
  -- you carry per buff (score above 0, your level and class). And the
  -- best Troll's Blood Elixir always (no stat value, but it stacks with
  -- the other elixirs). Food is the exception: without a food that is for you,
  -- the best other Well Fed food you carry shows (Stamina food is worth 0
  -- to a cat or a caster, but Well Fed still gives more experience).
  -- Needs Consumabuddy (its LibForeverData-1.0); false, or
  -- without it, uses consumables_skip below for everything.
  stat_values = true,
  -- Items Consumabuddy doesn't list: left out when their effect (the
  -- item's "Use:" text) holds any of these words, for your role
  -- (healer or not). Any case, English only.
  consumables_skip = {
    healer = { "Strength", "Agility", "Attack Power", "weapon damage" },
    other = { "increases healing done" },  -- not "damage and healing"
  },
  -- Consumables never shown, by item name (your client's language).
  consumables_ignore = {
    "Shiny Silver Coin",
  },
  -- In combat, fade out the long buffs in Blizzard's buff frame (over 90
  -- seconds left as combat starts, or no duration) and weapon enchants,
  -- so it shows the short ones (LongBuffs.lua).
  hide_long_in_combat = true,

  -- Buffs to keep an eye on: always on the bar out of combat (also while
  -- resting) with their time left on the bottom right and stacks on the
  -- top right, while you carry the item or have the buff. Red when the
  -- buff is missing (click to use the item), yellow under warn_at.
  -- `buff` and `item` are parts of names, any case; `spell` a spell ID,
  -- shown while you know it (click casts it). leveling = true: only below
  -- the level cap. describe = true: hover shows what the buff gives now
  -- (its tooltip, else its spell's description).
  -- `drop`: sentences holding any of these parts are left out of it.
  -- The sleeping bag's buff is "Well-Rested" (checked in game). To check
  -- another buff's name, with it on, this prints your buffs' names, spell
  -- IDs and stacks:
  -- /run for i=1,40 do local a=C_UnitAuras.GetAuraDataByIndex("player",i)
  --   if a then print(a.name,a.spellId,a.applications) end end
  -- (one line in the chat box).
  watch = {
    { label = "Sleeping bag", buff = { "Well-Rested" },
      item = { "Sleeping Bag" }, leveling = true },
    -- Basic Campfire (cooking) and its Cozy Fire buff.
    { label = "Campfire", buff = { "Cozy Fire" }, spell = 818 },
    -- A Welcoming Campfire's buff (rested): its seconds counting down
    -- from 60, only while it is on. Grey to the end (warn_at = 0).
    { label = "Welcoming Campfire", buff = { "Welcoming Campfire" },
      warn_at = 0 },
    -- Well Fed's time left while it is on, and on hover its bonus; once
    -- it is gone, food in your bags shows as a consumable (click to eat).
    -- One buff gives both a stat and more experience ("Your Agility is
    -- increased by 10. Experience gained from kills increased by 5%."):
    -- hover shows the stat.
    { label = "Well Fed", buff = { "Well Fed" }, describe = true,
      drop = { "experience" } },
    -- Camp Benefits' time left while it is on, and on hover what it
    -- gives now (its tooltip).
    { label = "Camp Benefits", buff = { "Camp Benefits" }, describe = true },
    -- Eating and drinking: their time left while you sit (also in an inn).
    -- warn_at = 0 keeps them grey, not yellow as running out.
    { label = "Eating", buff = { "Food" }, warn_at = 0 },
    { label = "Drinking", buff = { "Drink", "Refreshment" }, warn_at = 0 },
  },

  -- Supplies, as grey icons with a count, out of combat.
  supplies = {
    ammo_low = 200,        -- arrows or bullets in the ammo slot (hunters,
                           -- rogues, warriors): yellow under this, and
                           -- shown always with `always`; 0 is off
    -- Always show your most worn item (its icon and %) and your free bag
    -- slots, at the end of the bar, also while resting; they turn yellow
    -- under the two limits below. false shows them only under the limits.
    always = true,
    durability_low = 0.3,  -- your most worn item under 30%
    bag_free_low = 3,      -- free bag slots under this (quivers, ammo
                           -- pouches and soul bags not counted)
    pet = true,            -- hunter and warlock: no pet, or a dead one
    -- Your pet under full health: its percent on this spell's icon, click
    -- to cast it on the pet (Mend Pet, Health Funnel).
    pet_heal = { HUNTER = 136, WARLOCK = 755 },
    -- Warlocks: the demon a click on the pet icon summons (nil: no click).
    warlock_pet = nil,     -- e.g. "Summon Voidwalker"
    -- Reagents per class, once you know the spell that uses them: shown
    -- under `min`. `match` counts every item whose name holds it.
    reagents = {
      WARLOCK = { { item = "Soul Shard", min = 3, spell = 6201,
                    icon = "Interface\\Icons\\INV_Misc_Gem_Amethyst_02" } },
      ROGUE = {
        { match = "Poison", min = 5, spell = 2842,
          icon = "Interface\\Icons\\Ability_Poisons" },
        { item = "Flash Powder", min = 3, spell = 1856,
          icon = "Interface\\Icons\\INV_Misc_Powder_Purple" },
      },
      PRIEST = { { item = "Sacred Candle", min = 5, spell = 21562,
                   icon = "Interface\\Icons\\INV_Misc_Candle_03" } },
      MAGE = {
        { item = "Arcane Powder", min = 5, spell = 23028,
          icon = "Interface\\Icons\\INV_Misc_Dust_01" },
        { item = "Rune of Teleportation", min = 1, spell = 3561,
          icon = "Interface\\Icons\\INV_Misc_Rune_06" },
      },
      DRUID = { { item = "Wild Thornroot", min = 5, spell = 21849,
                  icon = "Interface\\Icons\\INV_Misc_Root_02" } },
      PALADIN = { { item = "Symbol of Kings", min = 20, spell = 25898,
                    icon = "Interface\\Icons\\INV_Misc_Symbolofkings_01" } },
      SHAMAN = { { item = "Ankh", min = 1, spell = 20608,
                   icon = "Interface\\Icons\\INV_Jewelry_Talisman_06" } },
    },
  },
}

-- Your changes from the in-game options, over the values above.
ns.load_options("combat", ns.config.combat)
