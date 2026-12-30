-- The Not ready flash settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Settings marked live apply at once; the rest after Reload UI.

local ns = PadKeys
if not ns.options_page then
  return
end

ns.options_page("Not ready flash", "not_ready", ns.config.not_ready, {
  { key = "out_of_range", label = "Flash out-of-range presses", live = true },
  { key = "ignore_gcd", label = "Nothing during the global cooldown",
    live = true },
  { key = "bandage", label = "Recently Bandaged on a bandage press",
    live = true },
  { key = "countdown", label = "Countdown on the icon" },
  { key = "swipe", label = "Shadow for the time left" },
  { key = "anchor", label = "Where",
    choices = { { "cursor", "At the mouse" }, { "center", "Screen centre" } } },
  { key = "size", label = "Icon size", min = 20, max = 80 },
})
