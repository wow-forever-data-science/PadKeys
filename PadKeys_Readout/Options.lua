-- The Readout settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Showing or hiding a part applies at once: each part sits in a holder of
-- its own (Readout.lua, ns.readout_part). A part that was off at login was
-- never built, so turning it on needs a reload, as do every size, place
-- and the docked Blizzard frames (tracked buffs, debuffs). While this
-- page is open, a sketch beside the options window shows every change at
-- once (Preview.lua).

local ns = PadKeys
local c = ns.config.readout
if not (ns.options_page and PadKeysReadout) then
  return
end

local function live(key)
  return function(value)
    return ns.show_readout_part(key, value)
  end
end

local preview = ns.readout_preview
local _, class = UnitClass("player")
local class_name = UnitClass("player") or class

local page = ns.options_page("Readout", "readout", c, {
  { header = "Cast ring and pointer" },
  { key = "ring.enabled", label = "Cast ring", live = live("ring"),
    tooltip = "The ring at the pointer: your cast, the global cooldown and " ..
              "the pointer dot." },
  { key = "ring.pointer", label = "Pointer dot" },
  { key = "ring.pointer_size", label = "Pointer dot size", min = 2, max = 20 },
  { key = "ring.size", label = "Cast ring size", min = 24, max = 120 },
  { key = "ring.range", label = "Red dot when out of range" },
  { key = "ring.cast_icon", label = "Spell icon while casting" },
  { key = "ring.gcd", label = "Global cooldown on the ring" },
  { key = "ring.gcd_in_combat_only", label = "Global cooldown in combat only" },
  { key = "ring.hits", label = "Flash red on hits taken" },
  { key = "ring.hide_cast_bar", label = "Hide Blizzard's cast bar" },
  { key = "hide_pointer", label = "Hide the game's arrow over the world" },
  { key = "hide_pointer_ui", label = "Hide the game's arrow over windows" },

  { header = "Swing timer" },
  { key = "swing.enabled", label = "Swing timer", live = live("swing"),
    tooltip = "A hairline around the cast ring, from one auto attack to " ..
              "the next." },
  { key = "swing.size", label = "Swing ring size", min = 30, max = 140 },
  { key = "swing.main_hand", label = "Main hand" },
  { key = "swing.off_hand", label = "Off hand (second hairline)" },
  { key = "swing.ranged", label = "Auto Shot and wands" },
  { key = "swing.range.enabled", label = "Range on the hairline's track",
    tooltip = "White in melee reach, orange in ranged reach." },

  { header = "Health and mana" },
  { key = "vitals.enabled", label = "Health and mana arcs",
    live = live("vitals") },
  { key = "vitals.size", label = "Arc size", min = 50, max = 200 },
  { key = "vitals.low", label = "Show at or below (0.6 = 60%)",
    min = 0.1, max = 1, step = 0.05 },
  { key = "vitals.text_size", label = "Percent text size", min = 6, max = 30 },
  { key = "vitals.health_in_combat", label = "Health arc in combat",
    choices = { { "always", "All fight" }, { "hurt", "Hurt or tanking" },
                { "low", "Only when low" } } },
  { key = "vitals.mana_in_form", label = "Mana arc in bear and cat form" },
  { key = "vitals.mana_in_form_below",
    label = "In form out of combat, at or below (0.8 = 80%)",
    min = 0.1, max = 1, step = 0.05 },
  { key = "vitals.trail.enabled", label = "Loss trail on the health arc",
    tooltip = "What a hit just took flashes white, then fades. Reload to apply." },

  { header = "Rage, energy or mana ring" },
  { key = "power.enabled", label = "Power ring", live = live("power"),
    tooltip = "A full ring around the pointer for your rage, energy or " ..
              "mana, in its colour." },
  { key = "power.in_combat", label = "Always in combat",
    tooltip = "Off: only while it matters, also in combat (rage while you " ..
              "have any, energy not full, mana low)." },
  { key = "power.size", label = "Power ring size", min = 40, max = 140 },
  { key = "power.mana_low", label = "Mana out of combat at or below",
    min = 0.1, max = 1, step = 0.05 },

  { header = "Big cooldowns" },
  { key = "big.enabled", label = "Big cooldowns that are ready",
    live = live("big") },
  { key = "big.racials", label = "Always show racials" },
  { key = "big.only_when_fighting", label = "Only in combat or with an enemy" },
  { key = "big.bag_items", label = "Bag items too (potions)" },
  { key = "big.min", label = "Cooldown of at least (seconds)",
    min = 10, max = 600, step = 5 },
  { key = "big.max", label = "Icons at most", min = 1, max = 10 },
  { key = "big.icon_size", label = "Icon size", min = 16, max = 64 },
  { key = "big.grow", label = "Direction",
    choices = { { "right", "Row, growing right" },
                { "down", "Column, growing down" } } },
  { key = "big.x", label = "Place, x", min = -300, max = 300 },
  { key = "big.y", label = "Place, y", min = -300, max = 300 },

  { header = "Totems and own buffs" },
  { key = "totems.enabled", label = "Totems and timed own buffs",
    live = live("totems") },
  { key = "totems.icon_size", label = "Icon size", min = 16, max = 64 },
  { key = "totems.beside_buffs", label = "On the tracked buffs' line" },
  { key = "totems.same_text", label = "Seconds as big as the tracked buffs'" },
  { key = "totems.countdown_size", label = "Seconds size otherwise",
    min = 6, max = 30 },

  { header = "Tracked buffs and debuffs" },
  { key = "buffs", label = "Tracked buffs at the pointer",
    tooltip = "Blizzard's Cooldown Manager tracked buffs. Which buffs: " ..
              "the Cooldown Manager's options." },
  { key = "buffs_close_gaps", label = "Tracked buffs close up as one ends",
    tooltip = "Reload to apply." },
  { key = "glow.enabled", label = "Golden glow as a buff starts",
    tooltip = "Blizzard's proc shine around a tracked or timed own buff's icon. Reload to apply." },
  { key = "glow.seconds", label = "Glow seconds (0: while the buff is on)",
    min = 0, max = 30 },
  { key = "buffs_x", label = "Tracked buffs, x", min = -300, max = 300 },
  { key = "buffs_y", label = "Tracked buffs, y", min = -300, max = 300 },
  { key = "buffs_scale", label = "Tracked buffs, scale",
    min = 0.3, max = 2, step = 0.05 },
  { key = "debuffs", label = "Debuffs at the pointer",
    tooltip = "Blizzard's debuff frame, left of the pointer." },
  { key = "debuffs_x", label = "Debuffs, x", min = -300, max = 300 },
  { key = "debuffs_y", label = "Debuffs, y", min = -300, max = 300 },
  { key = "debuffs_scale", label = "Debuffs, scale",
    min = 0.3, max = 2, step = 0.05 },
  { key = "debuffs_dim_on_cast", label = "Debuffs dim while casting",
    tooltip = "Off: they stay while you cast, and dim only while the " ..
              "mouse moves or a warning is up.",
    live = true },

  { header = "Warnings" },
  { key = "missing.enabled", label = "Missing buff (aspect, seal)",
    live = live("missing") },
  { key = "missing.size", label = "Missing buff icon size", min = 16, max = 64 },
  { key = "pet.enabled", label = "Pet in trouble", live = live("pet") },
  { key = "pet.portrait", label = "Pet portrait" },
  { key = "pet.low", label = "Pet health below (0.6 = 60%)",
    min = 0.1, max = 1, step = 0.05 },
  { key = "boss", label = "Boss abilities", live = live("boss"),
    tooltip = "From Blizzard's encounter timeline, upper left." },
  { key = "boss_rows", label = "Boss rows at most", min = 1, max = 6 },
  { key = "target_cast", label = "Target's cast", live = live("target_cast") },

  { header = "Lists" },
  { edit = "list", key = "big.ignore", label = "Big cooldowns never shown",
    tooltip = "Spell or item names (full name, any case), racials too." },
  { edit = "list", key = "big.names", label = "Big cooldowns before first use",
    tooltip = "Names shown as big cooldowns before you ever used them." },
  { edit = "map", key = "totems.casts", label = "Timed own buffs",
    tooltip = "Name = seconds, timed from your cast (Elune's Light = 15)." },
  { edit = "list", key = "debuffs_hide", label = "Debuffs never shown",
    tooltip = "Spell IDs, or names as the tooltip shows them." },
  { edit = "list", key = "ring.buffs", label = "Buffs that turn the cast yellow",
    tooltip = "Spell IDs of procs a cast should land under (Clearcasting)." },

  { header = "Your class: " .. class_name },
  { edit = "map", key = "ring.range_spells." .. class, optional = true,
    label = "Range spells for the red dot",
    tooltip = "harm = spell ID for enemies, help = spell ID for friends." },
  { edit = "map", key = "ring.pointer_icons." .. class, optional = true,
    label = "Spell icon as the pointer",
    tooltip = "Talent tab = spell ID (1 = 403: Lightning Bolt on tab 1), " ..
              "or last: your last ranged harmful cast." },
  { edit = "list", key = "swing.range.melee." .. class, optional = true,
    label = "Melee spells for swing range",
    tooltip = "Names; the first you know decides melee reach." },
  { edit = "map", key = "missing.buffs." .. class, optional = true,
    lists = { group = true, ends_on = true }, require = { "spell" },
    label = "Missing buff",
    tooltip = "spell = ID, group = IDs that replace it, any = true, " ..
              "lasts = seconds, expiring = seconds, ends_on = IDs." },
}, preview and preview.refresh)

if preview and page then
  preview.attach(page)
end
