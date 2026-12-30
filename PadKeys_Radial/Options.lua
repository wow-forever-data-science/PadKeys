-- The Radials settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Settings marked live apply at once; the rest after Reload UI.

local ns = PadKeys
if not ns.options_page then
  return
end

ns.options_page("Radials", "radial", ns.config.radial, {
  { key = "at_cursor", label = "Open at the pointer" },
  { key = "title", label = "Page name above the wheel" },
  { key = "ring.main_outer", label = "Consumables as G's outer ring" },
  { key = "ghost.enabled", label = "Faint wheel at the mouse" },
  { key = "quest_glow.enabled", label = "Gold border on quest items in bags" },
  { key = "scale", label = "Scale", min = 0.2, max = 1, step = 0.05 },
})
