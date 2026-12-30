-- The Ready flash settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Settings marked live apply at once; the rest after Reload UI.

local ns = PadKeys
if not ns.options_page then
  return
end

ns.options_page("Ready flash", "ready", ns.config.ready, {
  { key = "only_when_fighting", label = "Only in combat or with an enemy",
    live = true },
  { key = "label", label = "Spell name under the icon" },
  { key = "cooldown_min", label = "Cooldowns of at least (seconds, 0 off)",
    min = 0, max = 600, step = 5 },
  { key = "anchor", label = "Where",
    choices = { { "cursor", "At the mouse" }, { "center", "Screen centre" } } },
  { key = "size", label = "Icon size", min = 20, max = 80 },
})
