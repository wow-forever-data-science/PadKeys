-- The Combat text settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Settings marked live apply at once; the rest after Reload UI.

local ns = PadKeys
if not ns.options_page then
  return
end

ns.options_page("Combat text", "combattext", ns.config.combattext, {
  { key = "target.enabled", label = "Your hits at the target's nameplate" },
  { key = "target.show_misses", label = "Misses at the nameplate" },
  { key = "target.fallback", label = "Beside the target frame without a nameplate" },
  { key = "misses.enabled", label = "Misses at the mouse" },
  { key = "incoming.enabled", label = "Hits you take" },
  { key = "incoming.hits", label = "Which hits on you",
    choices = { { "crits", "Crits only" }, { "all", "All hits" } } },
  { key = "incoming.show_misses", label = "Misses on you" },
  { key = "plate_target.enabled", label = "Enemy's target under its nameplate",
    tooltip = "A small name at the bottom right of each enemy nameplate: " ..
              "who it targets, your pet for example." },
  { key = "plate_target.size", label = "Enemy's target, text size",
    min = 8, max = 24 },
})
