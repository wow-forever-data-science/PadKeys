-- The Look settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Settings marked live apply at once; the rest after Reload UI.

local ns = PadKeys
if not ns.options_page then
  return
end

ns.options_page("Look", "look", ns.config.look, {
  { key = "game_font", label = "PadKeys font everywhere" },
  { key = "chat_alpha", label = "Chat background", min = 0, max = 1,
    step = 0.05 },
})
