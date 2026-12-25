-- PadKeys_Fade settings. Edit, then /reload. Many can also be
-- changed in game: Options > AddOns > PadKeys (Options.lua); what you set
-- there is saved and wins over this file.

local ns = PadKeys

-- Hold \ to show every group, with your experience written on the XP
-- bar (xp_text below); they fade again as you let go.
ns.config.bindings["\\"] = "CLICK PadKeysFadeAll:LeftButton"

ns.config.fade = {
  -- Frames that fade together: hovering one shows its whole group. Names
  -- are Blizzard's globals; a name that doesn't exist is skipped. Bars
  -- must be set to "Always" (not "Hidden") in Edit Mode to show on hover.
  --
  -- A group can also show by itself:
  -- - show_when: it shows while any of these is true:
  --     combat       you are in combat
  --     no_combat    you are out of combat
  --     target       you have a target
  --     pet          you have a pet out
  --     group        you are in a party or raid
  --     resting      in an inn or a city
  --     not_resting  out of an inn or a city
  --     mounted      you are mounted
  --     not_full     out of combat, your health or mana changed in the last
  --                  5 seconds (still filling up: the game hides the numbers)
  --     group_hurt   out of combat, a party member's health changed in the
  --                  last 5 seconds
  --     talents      you have talent points to spend
  --     typing       a chat line is being typed
  -- - flash_on: game events that show it for flash_for seconds, then it
  --   fades again (e.g. PLAYER_XP_UPDATE as you gain experience).
  -- Hovering a group always shows it too.
  groups = {
    bars = {
      "MainActionBar",        -- Action Bar 1 (MainMenuBar on older clients)
      "MultiBarBottomLeft",   -- Action Bar 2
      "MultiBarBottomRight",  -- Action Bar 3
      "MultiBarRight",        -- Action Bar 4
      "MultiBarLeft",         -- Action Bar 5
      "MultiBar5",            -- Action Bar 6
      "MultiBar6",            -- Action Bar 7
      "MultiBar7",            -- Action Bar 8
      "PetActionBar",
      "StanceBar",
    },
    -- The PadKeys bar and the totem bar: hidden while resting in an inn
    -- or a city (unless you are in combat), shown everywhere else.
    hud = {
      "PadKeysBar",
      "MultiCastActionBarFrame",
      show_when = { "not_resting", "combat" },
    },
    -- The micro menu, while you have talent points to spend.
    menu = {
      "MicroMenuContainer",
      show_when = { "talents" },
    },
    -- The bags, for a moment as loot goes into them.
    bags = {
      "BagsBar",
      flash_on = { "ITEM_PUSH" },
      flash_for = 3,
    },
    -- Your own frame and your pet's: in combat, with a target, or while
    -- your health or mana fills back up.
    player = {
      "PlayerFrame",
      "PetFrame",
      show_when = { "combat", "target", "not_full" },
    },
    -- Your buffs, only on hover (debuffs stay). PadKeys_Portrait shows
    -- your stance, form, aspect or aura.
    buffs = {
      "BuffFrame",
    },
    -- Party frames: everywhere but in an inn or a city; there in combat,
    -- or while someone is hurt.
    party = {
      "PartyFrame",
      show_when = { "not_resting", "combat", "group_hurt" },
    },
    -- The experience and reputation bars, for a few seconds as they change.
    status = {
      "MainStatusTrackingBarContainer",
      "SecondaryStatusTrackingBarContainer",
      flash_on = { "PLAYER_XP_UPDATE", "UPDATE_FACTION" },
      flash_for = 4,
    },
    -- Chat: shown out of combat and while you type; in combat it fades,
    -- and comes back for flash_for seconds on whispers, party, raid and
    -- instance chat, raid warnings and what bosses say, yell or emote.
    -- Raid warnings and boss emotes also show in the middle of the
    -- screen (Blizzard's own frames, never faded). Hover to read it.
    chat = {
      "ChatFrame1", "ChatFrame2", "ChatFrame3", "ChatFrame4", "ChatFrame5",
      "ChatFrame6", "ChatFrame7", "ChatFrame8", "ChatFrame9", "ChatFrame10",
      "GeneralDockManager", "ChatFrameMenuButton", "ChatFrameChannelButton",
      "ChatFrameToggleVoiceDeafenButton", "ChatFrameToggleVoiceMuteButton",
      "QuickJoinToastButton",
      show_when = { "no_combat", "typing" },
      flash_on = {
        "CHAT_MSG_WHISPER", "CHAT_MSG_BN_WHISPER",
        "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER",
        "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_RAID_WARNING",
        "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER",
        "CHAT_MSG_RAID_BOSS_EMOTE", "CHAT_MSG_RAID_BOSS_WHISPER",
        "CHAT_MSG_MONSTER_YELL", "CHAT_MSG_MONSTER_SAY",
      },
      flash_for = 8,
    },
    -- The quest tracker, for a few seconds as you take a quest or an
    -- objective moves.
    quests = {
      "QuestWatchFrame",
      "ObjectiveTrackerFrame",
      flash_on = { "QUEST_ACCEPTED", "QUEST_WATCH_UPDATE" },
      flash_for = 10,
    },
  },
  -- Groups that show while you drag a spell, item, macro or pet action.
  show_while_dragging = { bars = true },
  -- Alpha when faded: 0 is invisible.
  faded_alpha = 0,
  -- Seconds to fade in and out, and to stay after the mouse leaves or a
  -- show_when stops being true.
  fade_in = 0.15,
  fade_out = 0.3,
  linger = 0.6,
  -- Extra pixels around each frame that still count as hovering it.
  padding = 10,
  -- A label to the right of each action bar (to its left at the right
  -- edge of the screen): its name and the PadKeys key that fires it
  -- ("Bar 2 · Cmd", "Bar 6 · G wheel · combat").
  labels = true,
  label_size = 12,
  label_gap = 6,      -- pixels between the label and the bar
  -- While \ is held: your experience on the XP bar ("1,234 / 5,000
  -- (24%)  rested 800"). Not at max level.
  xp_text = true,
  xp_text_size = 12,

  -- Group frames by role (Roles.lua): make two Edit Mode layouts with
  -- these names, the party and raid frames bottom centre in the healer
  -- one and at the left in the other, and pick one of them once. From
  -- then on the layout follows your role, out of combat: the role you
  -- hold in the group, else your talents (most points in Holy,
  -- Discipline or Restoration means healer); role in PadKeys/Config.lua
  -- decides it yourself. Any other layout you pick is left alone. The
  -- layouts themselves belong to wow-settings.
  roles = {
    enabled = true,
    healer_layout = "Healer",
    other_layout = "Damage",
    announce = true,     -- a chat line when it switches
  },
}

-- Your changes from the in-game options, over the values above.
ns.load_options("fade", ns.config.fade)
