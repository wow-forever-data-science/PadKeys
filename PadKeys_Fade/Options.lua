-- The Fading bars settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Settings marked live apply at once; the rest after Reload UI.

local ns = PadKeys
if not ns.options_page then
  return
end

ns.options_page("Fading bars", "fade", ns.config.fade, {
  { key = "labels", label = "Bar labels (name and key)" },
  { key = "xp_text", label = "Experience text while \\ is held",
    live = true },
  { key = "faded_alpha", label = "Alpha when faded",
    min = 0, max = 1, step = 0.05 },
  { key = "roles.enabled", label = "Healer or Damage layout by role" },
  { key = "roles.announce", label = "Chat line when the layout switches",
    live = true },
})
