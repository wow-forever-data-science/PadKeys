-- The Combat settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Settings marked live apply at once; the rest after Reload UI.

local ns = PadKeys
if not ns.options_page then
  return
end

ns.options_page("Combat", "combat", ns.config.combat, {
  { key = "banner", label = "Combat banner", live = true,
    tooltip = "\"Combat\" and \"Out of Combat\" in the middle of the " ..
              "screen." },
  { key = "reset_meter", label = "Damage meter starts empty each fight" },
  { key = "buffs.hide_long_in_combat", label = "Fade long buffs in combat",
    tooltip = "Blizzard's buff frame shows only the short ones in combat." },
  { header = "Buff bar" },
  { key = "buffs.enabled", label = "Buff bar",
    tooltip = "Out of combat: missing or running-out buffs, consumables " ..
              "and supplies. Click one to fix it." },
  { key = "buffs.hide_resting", label = "Hidden while resting" },
  { key = "buffs.consumables", label = "Consumables you could use" },
  { key = "buffs.stat_values", label = "Only consumables for your stats" },
  { key = "buffs.supplies.always", label = "Durability and bag slots always" },
  { key = "buffs.supplies.pet", label = "Missing or dead pet" },
  { key = "buffs.warn_at", label = "Running out under (seconds)",
    min = 30, max = 1800, step = 30 },
})
