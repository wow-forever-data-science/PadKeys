-- PadKeys_Cooldowns settings. Edit, then /reload. Many can also be
-- changed in game: Options > AddOns > PadKeys (Options.lua); what you set
-- there is saved and wins over this file. Which spells show, the
-- layout, size and the timer are Blizzard's Cooldown Manager settings
-- (Edit Mode, and the Cooldown Manager's own options).

local ns = PadKeys

ns.config.cooldowns = {
  -- Slightly rounded corners, as on the PadKeys bar; false for square.
  rounded = true,
  -- The clock-hand shadow over a spell on cooldown. Off, as on the PadKeys
  -- bar: Blizzard greys the icon and the countdown shows the seconds
  -- (turn on "Show timer" in the Cooldown Manager's options).
  cooldown_swipe = false,
  -- The shadow on a buff icon that shrinks as the buff runs out. On, in
  -- black instead of Blizzard's yellow.
  buff_swipe = true,
  -- Blizzard tints an icon red out of range, blue without mana and dark
  -- grey when it can't be used. On: grey instead (light grey without
  -- mana, dark grey otherwise), as on the PadKeys bar.
  grey_tints = true,
  -- Buff bars: the bar in light grey on black instead of orange.
  grey_bars = true,
  -- Countdown size on the Essential icons. Utility countdowns and charges
  -- keep Blizzard's sizes, in the theme font.
  countdown_size = 18,
  -- Tracked buffs: the shown icons close up, no gap where a buff that
  -- isn't on you keeps its slot. false: Blizzard's fixed slots.
  pack_buffs = true,
  -- Tracked buffs: only auras on you. Blizzard also shows one on your
  -- target (your Renew on a friend or a mob); true hides those.
  own_buffs_only = true,
  -- Buff icons and buff bars: their countdown and stacks this many times
  -- Blizzard's size, outlined as all text on icons.
  buff_text_scale = 2,
}

-- Your changes from the in-game options, over the values above.
ns.load_options("cooldowns", ns.config.cooldowns)
