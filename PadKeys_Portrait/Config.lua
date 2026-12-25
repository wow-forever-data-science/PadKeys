-- PadKeys_Portrait settings. Edit, then /reload. Many can also be
-- changed in game: Options > AddOns > PadKeys (Options.lua); what you set
-- there is saved and wins over this file.

local ns = PadKeys

ns.config.portrait = {
  -- What shows in place of your portrait when you are in no stance, form,
  -- seal, aspect or aura: "class" for your class icon, "face" for Blizzard's
  -- portrait.
  fallback = "class",
  -- Hunter aspects and paladin auras and seals are buffs, read only out of
  -- combat (in combat they are secret); in combat your own casts switch the
  -- icon, and one cancelled in combat shows as combat ends. A seal shows
  -- over the aura; in combat it goes when you cast Judgement or after 30 s.
  -- false shows stances and forms only.
  buffs = true,
  -- A seal's time left: a round swipe and a countdown on the portrait.
  seal_timer = true,
  seal_countdown_size = 28,
}

-- Your changes from the in-game options, over the values above.
ns.load_options("portrait", ns.config.portrait)
