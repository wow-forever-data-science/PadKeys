-- The Auras settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Settings marked live apply at once; the rest after Reload UI.

local ns = PadKeys
if not ns.options_page then
  return
end

ns.options_page("Auras", "auras", ns.config.auras, {
  { key = "tooltip_on_step", label = "Tooltip on each step", live = true,
    tooltip = "Ctrl+wheel through your auras shows each one's tooltip. " ..
              "Off: only while the tooltip key is held." },
})
