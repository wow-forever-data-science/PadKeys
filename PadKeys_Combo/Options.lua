-- The Combo points settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Settings marked live apply at once; the rest after Reload UI.

local ns = PadKeys
if not ns.options_page then
  return
end

ns.options_page("Combo points", "combo", ns.config.combo, {
  { key = "always", label = "Always shown", live = true,
    tooltip = "Off: in combat and while you have points." },
  { key = "hide_blizzard", label = "Hide Blizzard's combo points" },
  { key = "scale", label = "Scale", min = 0.5, max = 3, step = 0.05 },
})
