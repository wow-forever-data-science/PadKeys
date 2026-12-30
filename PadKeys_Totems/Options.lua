-- The Totem bar settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Settings marked live apply at once; the rest after Reload UI.

local ns = PadKeys
if not ns.options_page then
  return
end

ns.options_page("Totem bar", "totems_bar", ns.config.totems, {
  { key = "element_colors", label = "Element colours on the slots" },
})
