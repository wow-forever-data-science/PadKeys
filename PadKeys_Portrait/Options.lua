-- The Portrait settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Settings marked live apply at once; the rest after Reload UI.

local ns = PadKeys
if not ns.options_page then
  return
end

ns.options_page("Portrait", "portrait", ns.config.portrait, {
  { key = "buffs", label = "Aspects, auras and seals" },
  { key = "seal_timer", label = "Seal timer", live = true },
  { key = "fallback", label = "Otherwise",
    choices = { { "class", "Class icon" }, { "face", "Blizzard's portrait" } } },
})
