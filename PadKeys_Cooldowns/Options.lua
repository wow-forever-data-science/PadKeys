-- The Cooldown Manager settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Settings marked live apply at once; the rest after Reload UI.

local ns = PadKeys
if not ns.options_page then
  return
end

ns.options_page("Cooldown Manager", "cooldowns", ns.config.cooldowns, {
  { key = "own_buffs_only", label = "Tracked buffs: only on you",
    tooltip = "Hides your buffs on the target (Renew on a friend)." },
  { key = "pack_buffs", label = "Tracked buffs close up" },
  { key = "buff_swipe", label = "Shadow on buffs as they run out" },
  { key = "cooldown_swipe", label = "Clock-hand shadow on cooldowns" },
  { key = "grey_tints", label = "Grey instead of red and blue tints" },
  { key = "grey_bars", label = "Grey buff bars" },
  { key = "buff_text_scale", label = "Buff timer text size (x Blizzard's)",
    min = 1, max = 4, step = 0.1 },
})
