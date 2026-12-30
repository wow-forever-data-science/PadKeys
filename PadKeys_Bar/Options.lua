-- The Bar settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Settings marked live apply at once; the rest after Reload UI.

local ns = PadKeys
if not ns.options_page then
  return
end

ns.options_page("Bar", "bar", ns.config.bar, {
  { key = "show_macro_names", label = "Macro names on buttons", live = true },
  { key = "show_layer", label = "Held layer's name above the bar",
    live = true },
  { key = "glow", label = "Glow with procs" },
  { key = "pings", label = "Ping a slot with the ping key" },
  { key = "hotkey_background", label = "Box behind key labels" },
  { key = "hotkey_outline", label = "Edge on the key label box" },
  { key = "rounded", label = "Rounded corners" },
  { key = "scale", label = "Scale", min = 0.5, max = 2, step = 0.05 },
})
