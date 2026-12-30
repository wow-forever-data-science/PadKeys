-- The Targeting settings: its box in Options > AddOns > PadKeys
-- (Options.lua).
-- Settings marked live apply at once; the rest after Reload UI.

local ns = PadKeys
if not ns.options_page then
  return
end

ns.options_page("Targeting", "interact", ns.config.interact, {
  { key = "auto_shot", label = "Interact starts Auto Shot (hunter)" },
  { key = "wand", label = "Interact shoots a wand" },
})
