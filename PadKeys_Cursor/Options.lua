-- The Cursor settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Settings marked live apply at once; the rest after Reload UI.

local ns = PadKeys
if not ns.options_page then
  return
end

ns.options_page("Cursor", "cursor", ns.config.cursor, {
  { key = "tooltips", label = "Tooltips as the cursor moves",
    tooltip = "Off if it causes \"action blocked\" errors." },
})

ns.options_page("Cursor: quests", "quest", ns.config.quest, {
  { key = "newest_first", label = "Quest you accept goes to the top",
    live = true },
  { key = "progress_first", label = "Quest that moves goes to the top",
    live = true },
})
