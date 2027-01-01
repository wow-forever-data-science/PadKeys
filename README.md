# PadKeys (WoW addon)

Gamepad-style play on a keyboard for World of Warcraft: Forever, set up for
a **Mac**. It uses Blizzard's own gamepad code wherever that code runs
without a gamepad, and adds its own code only where Blizzard's doesn't:

- a **key layout** with eight action keys and modifier layers, like a
  gamepad's buttons and shoulders;
- **targeting**: enemy and group cycling, assist and last target, and an
  ally mode for F, all usable in combat;
- **radials** in the style of Blizzard's gamepad radial: actions and
  target markers in combat, and Blizzard's main-menu entries;
- a **keyboard UI cursor** that moves through open windows, unit frames and
  your buffs;
- **aura inspection**: step through your target's nameplate auras and your own debuffs in combat, with a tooltip on hold;
- **NPC dialogs** as on the gamepad: the cursor lands on the first option
  and F takes it, accepts, continues or completes;
- an in-game **key map** (F1), like Blizzard's Controller Map;
- **one action bar** that shows the layer you hold, like a gamepad's
  skill panel, so Blizzard's bars can be hidden;
- **fading bars and frames**: Blizzard's bars, micro menu, bags, unit
  frames, experience bar and quest tracker stay out of sight until you
  need them: on mouseover, while you drag a spell, in combat, with a
  target, while you regenerate, or for a moment as something changes;
- a **combat banner**: "Combat" / "Out of Combat" fades in and out in the
  middle of the screen as you enter and leave combat;
- a **buff bar**: out of combat, an icon for each long buff your class
  and group are missing or about to lose, consumables you haven't used
  and supplies running low; click one to fix it; combat hides it;
- one **look** for the whole game: every font in Roboto Condensed, and
  black chat windows.

It comes as several addons, so you can switch them on one at a time and an
error points at one part:

| Addon | What it adds | Needs |
|---|---|---|
| **PadKeys** | Key layout (action bars, movement, F interact, X sit, targeting keys), soft targeting, F1 key map, `/padkeys` | — |
| **PadKeys_Cursor** | UI cursor (windows, unit frames, buffs) and NPC dialogs (F = A, Esc = B) | PadKeys |
| **PadKeys_Auras** | Aura highlight on the mouse wheel: your target's nameplate auras (Cmd+wheel), your debuffs (Ctrl+wheel), next and previous | PadKeys |
| **PadKeys_Targeting** | Party/raid cycling (Ctrl+Tab), target yourself (C), the tank (Cmd+C) or set focus (Shift+C), F that attacks in combat, and ally mode (\`) where F targets the ally you face, or in a raid picks a raid frame with the mouse | PadKeys |
| **PadKeys_Radial** | Radials: items (G, by combat), Bar 8 (Cmd+G, yours), markers (Shift+G), main menu (Ctrl+G) | PadKeys |
| **PadKeys_Bar** | One bar that shows the layer you hold (Cmd, Shift, Option, Ctrl) | PadKeys (SpellActivationOverlay optional, for its proc glows) |
| **PadKeys_Fade** | Blizzard's action bars, micro menu, the PadKeys and totem bars (hidden while resting), bags, player, pet and party frames, experience and reputation bars, quest tracker and chat fade out until you need them (mouseover, a dragged spell, combat, a target, regenerating, talent points, loot, experience gained; chat fades in combat but comes back for whispers, group and raid chat and boss text); each bar is labelled with its PadKeys key (Cmd, Shift, G wheel) | PadKeys |
| **PadKeys_Look** | Every font in the game in the theme font (Roboto Condensed), and chat windows on a black background | PadKeys |
| **PadKeys_Combat** | "Combat" / "Out of Combat" fades in the middle of the screen as you enter and leave combat, in white; Blizzard's damage meter cleared for each fight; out of combat, a list of missing or expiring long buffs for your class and group | PadKeys |
| **PadKeys_CombatText** | Small combat text: your crits and misses scroll beside the target's nameplate with the spell's icon; the hits you take show lower right of the mouse, fading in as your health drops (earlier as a tank) and fully on heavy damage; under each enemy nameplate, who it targets | PadKeys |
| **PadKeys_Ready** | A spell flashes above the mouse as it becomes ready: reactive abilities (Overpower, Revenge, Execute, Riposte, ...) as they light up, and long cooldowns (30 s or more) as they come back, in combat | PadKeys |
| **PadKeys_Readout** | Beside the mouse: a white pointer dot, a ring around it that fills with your cast (blue, green for heals, or glowing yellow while a listed buff outlasts it) and the global cooldown, your swing timer as a hairline outside that, your health and mana out of combat, your big cooldowns that are ready, your debuffs, your totems, and boss abilities from Blizzard's encounter timeline as they come close | PadKeys |
| **PadKeys_NotReady** | Pressing a key or using an item that is still on cooldown flashes its icon and the time left just above the mouse pointer, fading out over a second; a spell out of range flashes in grey | PadKeys |
| **PadKeys_Cooldowns** | Blizzard's Cooldown Manager (cooldowns, buff icons, buff bars) in the PadKeys look: black borders, grey tints, the countdown without a swipe | PadKeys |
| **PadKeys_Totems** | Blizzard's totem bar in the PadKeys look: black borders, no gold or element frames | PadKeys |
| **PadKeys_Combo** | Combo points as a row of black and white pips above the bar, in place of Blizzard's (rogues, druids in Cat Form) | PadKeys |
| **PadKeys_Portrait** | Your stance, form, seal, aspect or aura in place of your portrait (else your class icon) | PadKeys |
| **PadKeys_Tracking** | What you are tracking (Find Herbs, Track Beasts, ...) as a round badge on the minimap | PadKeys |
| **PadKeys_Debug** | Saves Lua errors and blocked actions to a file, to send or read outside the game (`/pkdebug`) | — |

It started in the wowforevR R package repository and moved here as a
standalone addon; the history came along.

**Status: untested in game.** It was written before launch against
Forever's UI source (Gethe's mirror, branch `forever`, build 1.60.1 (70532):
<https://github.com/Gethe/wow-ui-source/tree/forever>). The function and
frame names were checked there, and the logic was run against a stubbed API.
Expect small fixes on launch day; see the checklist at the end.

## Key map

Press **F1** in game for this list, read from your live bindings (it lists
only the addons you have loaded). For a
visual version, open `keymap.html` (in this folder) in a browser: a Mac
keyboard with each layer's keys. It's also published at
<https://claude.ai/artifact/6CMswZFmZY5ys9Go17pcsa> (private to the owner).

| Key | Does | Key | Does |
|---|---|---|---|
| 1 2 3 4 Q E R T | Action Bar 1 | W / S | Forward / back |
| Cmd + those | Action Bar 2 | A / D | Strafe |
| Shift + those | Action Bar 3 | Space | Jump |
| Option + those | Action Bar 5 (Mac only) | F | Interact / choose in NPC dialogs |
| Ctrl + 1 2 3 4 | Pet bar, slots 1–4 | Shift+F | Assist |
| Ctrl + Q E R T | Action Bar 4, slots 1–4 | | |
| \` | Ally mode (F targets allies, Cmd+F inspects) | | |
| Tab / Shift+Tab | Next / previous enemy | Ctrl+F | Last target |
| Ctrl+Tab / Ctrl+Shift+Tab | Next / previous group member | Cmd+F | Last hostile target |
| G (hold) | Action radial: Bar 6 in combat or with an enemy targeted, town errands while resting, Bar 7 otherwise; with Cmd: Bar 8, Shift: target markers, Ctrl: main menu | C / Cmd+C / Shift+C | Target yourself / the tank / focus your target |
| Z | Sheathe / draw weapon | Cmd / Ctrl + wheel | Target's next aura / your next debuff (wheel up: previous) |
| Shift+\` | UI cursor | X | Sit / stand |
| F1 | Key map | B | Bags, with the UI cursor inside |
| Side mouse button (hold) | Blizzard's ping key: click a unit, a spot or a bar slot | | |

| Context | Keys |
|---|---|
| UI cursor | WASD / arrows move · F / Space click (uses a bag item) · Shift+F right-click · Ctrl+F pick up · Cmd+F buy a stack / create all / open all mail / apply talents or Legacy tree / create auction / buy at the auction house / search the auction house · Tab / Shift+Tab next / previous window · Esc leave |
| Radials | point with the mouse (further out for G's consumables) · release G: run · Ctrl+G only: mouse wheel pages |
| NPC dialog | W / S move to an option or reward · F choose, accept, continue, complete · Esc close |
| Auras | Cmd+wheel: target's auras · Ctrl+wheel: your debuffs · down: next, up: previous |
| Faded frames | hold `\`: show them all, XP written on its bar |

## Install

1. Download **PadKeys.zip** from the repository's **Releases** page, release
   "PadKeys (latest)". It's rebuilt every time the addon changes on `main`,
   and every day with the newest stable **SpellActivationOverlay**, which
   comes in the zip (see below). Unzip it into
   `<WoW install>/<Forever client folder>/Interface/AddOns/`, so you end up
   with `Interface/AddOns/PadKeys/PadKeys.toc` and the `PadKeys_*` and
   `SpellActivationOverlay` folders next to it. To update, delete those
   folders and unzip the new release the same way. If you installed an
   older PadKeys, delete its `PadKeys` folder first. (Without the release: download the
   repository as a ZIP and copy its `PadKeys` and `PadKeys_*` folders into
   `AddOns`.)
2. With the game closed, apply your `wow-settings` (`./wow.sh apply
   <flavor>`): it sets soft targeting (what makes F work), key-down
   casting, auto loot and turns on Action Bars 2 to 5. New characters need
   one more apply after their first login.
3. At character select, enable **PadKeys** (tick **Load out of date
   AddOns** if it is listed as out of date). Enable the `PadKeys_*` addons
   too, or add them one at a time (see the checklist at the end).
   **SpellActivationOverlay** is optional: enable it if you want its proc
   glows and effects, or leave it off.
4. In game, type `/padkeys preview` to see which keys would change, then
   `/padkeys apply`. `/padkeys restore` puts your old keys back. After the
   first apply, every login applies the layout again if a key drifted (an
   enabled or disabled `PadKeys_*` addon, a changed `Config.lua`, or a
   `wow-settings` apply of older bindings), so `Config.lua` stays the
   source of truth. After `/padkeys restore` this stops until the next
   apply.
   - **Your own keys per spec**: rebind any of PadKeys' keys in the game's
     Key Bindings, then `/padkeys save`. Those bindings become the layout
     for your class and talent tree (the one with the most points, e.g.
     Shaman Elemental) and win over `Config.lua`. Moving to another tree
     switches to its saved layout, or to `Config.lua` without one.
     `/padkeys reset` drops this tree's layout. A rebind you don't save is
     undone at the next login.
   - **Your own changes on the placed slots**: PadKeys_Radial fills some
     slots (G's items on Bars 6 and 7, a shaman's totems on Bar 8 and Bar
     4 slots 1-4). Drag a spell, item or macro onto one, or clear it:
     PadKeys keeps your change for this class and talent tree, no command
     needed (chat says "kept your Bar 6 slot 2 (...)"). A spell you put
     there keeps its place. `/padkeys reset` gives every slot back to
     PadKeys.
5. Check that **Action Bars 2, 3, 4 and 5** are on (Options or Edit Mode;
   `wow-settings` turns them on). The Cmd, Shift, Ctrl and Option layers
   fire those bars, so their buttons must exist. Only the first four
   buttons of Bar 4 have keys, so you can shrink it to 4 buttons in Edit
   Mode.
6. **On a Mac: turn on Options → Mac → "Disable OS shortcuts"** and allow
   WoW the macOS permission it asks for. Otherwise Cmd+Q (Action Bar 2,
   slot 5) **quits the game**, and other Cmd shortcuts go to macOS.

Commands: `/padkeys preview`, `apply`, `restore`, `save`, `reset`, `cursor`, `map`, `bar`,
`fade`, `status` (which PadKeys addons are loaded).
Every key PadKeys binds is in `PadKeys/Config.lua`, one table per addon
(an addon's keys bind only while it is loaded): edit it, `/reload` and
`/padkeys apply`. Each addon's own `Config.lua` has its other settings. On Windows, set `MOD = "ALT-"` at the top
of `PadKeys/Config.lua` to use Alt instead of Cmd. Windows has no fifth
modifier, so there's no Action Bar 5 layer there.

## Look: black and white, one font

Everything PadKeys draws is black, white and grey, in one font: Roboto
Condensed ExtraBold, shipped in `PadKeys/Fonts/` with its SIL Open Font
License. That covers the bar, the fade labels, the radial wheels (Blizzard's
art in grey), the UI cursor's arrow and glow, the key map window, the
ally mode label, the combat banner and PadKeys' messages. Grey
means dimmed: out of range, not usable, a bar's name next to its key.

Set the font once in the `theme` block at the end of `PadKeys/Config.lua`
(WoW's own fonts work too, e.g. `Fonts\\FRIZQT__.TTF`). Spell, item and menu
icons keep their colours so you can tell them apart; `grey_icons = true`
there shows them in grey too. Blizzard's own windows and tooltips (the
aura tooltips included) keep Blizzard's look.

## Key layout

Eight action keys, each with a layer per modifier, like the eight gamepad
action buttons plus the shoulder buttons:

| Keys | Plain | Cmd | Shift | Option | Ctrl |
|---|---|---|---|---|---|
| 1 2 3 4 | Action Bar 1, slots 1–4 | Action Bar 2, slots 1–4 | Action Bar 3, slots 1–4 | Action Bar 5, slots 1–4 | Pet bar, slots 1–4 |
| Q E R T | Action Bar 1, slots 5–8 | Action Bar 2, slots 5–8 | Action Bar 3, slots 5–8 | Action Bar 5, slots 5–8 | Action Bar 4, slots 1–4 |

That's 36 slots for your own spells and items, and the pet on four fixed
keys for every class. Pet bar buttons can be dragged around: put Attack,
Follow and the pet abilities you press in slots 1–4, and leave Stay, the
stance buttons and autocast abilities in slots 5–10 to click. (A priest's
Mind Control also puts the controlled mob's spells on the pet bar.)

**Option** is a fifth modifier that only a Mac has (WoW can't bind the
Windows key, and Windows uses Alt where the Mac uses Cmd). It suits rank 1
spells: put a buff on 1 and its rank 1 on Option+1, the same spot with one
more key held.

Movement is W/S, with **A/D strafing** (turn with the mouse or the arrow
keys). **F interacts** with whatever you face: loot, NPCs, herbs, ore.

PadKeys alone binds its keys, from `Config.lua`, and binds them again at
login if anything changed one. `wow-settings` leaves them out of its
snapshot and apply (it reads them from `PadKeysDB.keys`), so the two never
undo each other. With PadKeys disabled these keys go back to the client
defaults. Cmd+Q quits the game until install step 6 is done.

F needs soft targeting on for keyboard. PadKeys sets only key bindings;
the console settings live in the `wow-settings` repository
(`settings/account/config-cache.wtf`, applied with `./wow.sh apply`):
`SoftTargetInteract` and `SoftTargetEnemy` at 3 (Blizzard's "Enable
Interact Key" and "Action Targeting" options). `SoftTargetEnemy` and
`SoftTargetEnemyArc` are per character, so they sit in
`settings/characters/_default/config-cache.wtf`; a new character needs one
more apply after its first login. `SoftTargetWithLocked` is 0, so a
locked target stays until Tab, even with other mobs in front of you. The
client does not save it, so `wow-settings`' own addon sets it at every login. The other soft-targeting
settings at the values Blizzard's gamepad mode uses (F reaches 20 yards in
a cone in front of you, and an icon shows over the NPC, herb, ore or chest
it will use), key-down casting and auto loot. Without `wow-settings`, tick
Options → Controls → **Enable Interact Key** and Options → Combat →
**Action Targeting**.

Allies get soft targeted like enemies, in a cone in front of you, once
`wow-settings` has `SoftTargetFriend` 3, `SoftTargetFriendArc` 1,
`SoftTargetFriendRange` 40, `SoftTargetIconFriend` 1 and `autoSelfCast` 1.
A helpful spell then goes to your target if it is an ally, else the ally
you face, else you. With PadKeys_Targeting in ally mode (\`), F on an ally
you face (and no NPC or corpse to use) makes them your target. With an
ally targeted, each F moves on to the next ally in front of you, while an
enemy target stays until you change it.

What you lose from WoW's defaults:
- Q/E strafe (now A/D) and R reply to whisper (type `/r`);
- T attack (soft targeting starts attacks), Z sheathe, and C character
  window (it's on the Ctrl+G menu radial; C now targets yourself, Cmd+C the tank);
- G target last hostile (now Cmd+F) and Ctrl+Tab nearest friend (F in
  ally mode targets the ally you face);
- F1–F5 targeting yourself and party members (F1 is now the key map; C
  targets yourself);
- Shift+1–4 jumping to bar pages 1–4 (Shift+5/6, Shift+mouse wheel and
  the page arrows still page the main bar).

The pet bar stays on Ctrl, as in the defaults. Option takes the place of
WoW's "hold Alt to self-cast" key, so the self-cast key must be off:
`wow-settings` turns it off, and without it set Options → Combat → **Self
Cast Key** to None. Otherwise friendly spells on Bar 5 always land on you.
Cmd is `META` and Option is `ALT` in WoW's key names.

## One bar for every layer (PadKeys_Bar)

A single row of eight slightly rounded buttons on a dark background, with
white key labels in the PadKeys font (see [Look](#look-black-and-white-one-font)), that shows what
1 2 3 4 Q E R T
do **with the modifiers you hold right now**: Bar 1 with none, Bar 2 while
you hold Cmd, Bar 3 with Shift, Bar 5 with Option, and the pet bar plus
Bar 4 with Ctrl. Like a gamepad's skill panel, the bar changes the moment
you press or let go of a modifier, in combat too. The layer name ("Cmd")
shows above it while a modifier is held.

Each button shows the icon, charges or item count, macro name, a dim icon
when the spell can't be used now (a little less dim: not enough mana), a
grey border while the action is active (casting, auto attack, a pet
stance) and a white border while its key is down. Cooldown and range
show on the icon itself, and the key label stays white:

- **On cooldown** the icon turns see-through with the seconds left in
  the middle, drawn over the key label. There's no swipe, and the global cooldown alone shows
  nothing. A spell recharging with charges left shows its recharge time
  but stays solid; pet cooldowns show the time but don't fade.
- **Out of range** the icon turns grey and a little see-through.

How see-through, and the countdown's size, are in `PadKeys_Bar/Config.lua`. Stance and form paging of Bar 1 carries over.

**Proc glow:** when a Blizzard button lights up, the bar's button for that
key lights up too, on whichever layer you hold. That covers
**SpellActivationOverlay** and other addons that glow buttons with
LibButtonGlow, including its custom events, and Blizzard's own proc alerts.
Those addons keep lighting up Blizzard's buttons while their bars are
hidden; the bar copies the glow as a pulsing white ring. Turn it off with `glow = false` in
`PadKeys_Bar/Config.lua`. Pet buttons don't glow.

SpellActivationOverlay is **optional**: PadKeys_Bar works without it, and
Blizzard's own proc alerts still glow. It comes in `PadKeys.zip` for
convenience: the release is rebuilt daily with its newest stable version
(not alphas or betas), so reinstalling PadKeys also updates it. Enable or
disable it at character select. It is ennvina's addon
(<https://github.com/ennvina/spellactivationoverlay>, MIT licence, the
licence file is in its folder), set up in its own options
(`/sao`); bugs in it go to that project. The release notes name the
version included.

It reads your live key bindings, so it follows whatever you bind, and it
only **shows** the actions: your keys still press Blizzard's buttons. That
lets you hide Blizzard's bars:

1. Enable PadKeys_Bar, `/reload`.
2. Open **Edit Mode** and set **Bar Visible: Hidden** on every action bar
   and the pet bar. The keys keep working: Blizzard's key handlers press
   hidden buttons just the same.
   With PadKeys_Fade, set them to **Always** instead: they fade out and
   come back when you point at them (see Fading bars).
3. To put a spell on a bar, drag it out of the spellbook: Blizzard shows
   the hidden bars while you drag. Drop it on the bar and slot the key
   should fire (for example Bar 2, slot 5 for Cmd+Q).
4. Log out and `./wow.sh snapshot <flavor>` in `wow-settings`, so every
   character gets the same Edit Mode layout.

`/padkeys bar` unlocks the bar so you can drag it; `/padkeys bar` again
locks it, and the spot is saved. `/padkeys bar reset` goes back to the
position in `PadKeys_Bar/Config.lua`, which also has the button size and
height (70% of the width by default, for a flatter bar), text sizes,
spacing, scale, and switches for the layer name and macro names.

You can't click it with the mouse: it is a display, so it can't be blocked
in combat. Its tooltips and right-click menus are on Blizzard's bars.

## Fading bars (PadKeys_Fade)

Edit Mode can hide most action bars, but not Action Bar 1, the micro menu
or the bags, and a hidden bar doesn't come back when you point at it.
PadKeys_Fade keeps Blizzard's frames and makes them invisible instead:

- **Hover** any action bar and all of them fade in, each with a label
  to its right (its left at the right edge of the screen): the bar and the PadKeys key that fires it, read from your live
  bindings: `Bar 1 No modifier`, `Bar 2 Cmd`, `Bar 3 Shift`, `Bar 5
  Option`, `Bar 4 Ctrl · slots 1–4`, `Pet bar Ctrl · slots 1–4`, `Bar 6 G
  wheel · combat`, `Bar 7 G wheel · rest`, `Bar 8 Cmd+G wheel` (with
  PadKeys_Radial).
- **Drag** a spell, item or macro and the action bars fade in until you
  drop it.
- Other frames show by themselves when they matter (`show_when` and
  `flash_on` in `Config.lua`), and on mouseover:
  - the **PadKeys bar and the totem bar** everywhere but in an inn or a
    city (in combat there too);
  - the **micro menu** while you have talent points to spend;
  - the **bags** for 3 seconds as loot goes into them;
  - your **player and pet frames** in combat, with a target, or out of
    combat while your health or mana fills back up (it changed in the
    last 5 seconds; the game hides the numbers themselves);
  - the **party frames** everywhere but in an inn or a city; there in
    combat, or while someone is hurt;
  - the **experience and reputation bars** for 4 seconds as they change;
  - the **quest tracker** for 10 seconds as you take a quest or an
    objective moves. The quest you just took, or whose objective just
    moved, goes to its top, tracked if it wasn't (PadKeys_Cursor,
    `quest.newest_first`, `quest.progress_first`). It is untracked again
    after the flash (accepted) or 30 seconds after its last progress;
    quests you shift-click in the quest log stay (`quest.accepted_for`,
    `quest.progress_for`);
  - **chat** out of combat and while you type. In combat it fades, and
    comes back for 8 seconds on a whisper, party, raid or instance chat, a
    raid warning, or a boss's emote, yell or speech. Raid warnings and boss
    emotes also show mid-screen as always;
  - your **buffs** only on mouseover (PadKeys_Portrait shows your stance,
    form, seal, aspect or aura).
- **Group frames by role**: make two Edit Mode layouts, `Healer` (party
  and raid frames bottom centre) and `Damage` (at the left), and pick one
  once. From then on the layout follows your role out of combat: the role
  you hold in the group, else your talents (most points in Holy,
  Discipline or Restoration is healing). A chat line says when it
  switches. Any other layout, or one you pick by hand, is left alone
  until your role changes. `roles` in `Config.lua`; `role` in
  `PadKeys/Config.lua` decides your role yourself.
- **Hold `\`** and everything fades in, with your experience written on
  the XP bar (current / max, percent, rested; `xp_text`); let go and it
  fades out again.
- **Edit Mode** shows everything, labels included.

Set up:

1. Enable PadKeys_Fade, `/reload`.
2. In **Edit Mode**, set **Bar Visible: Always** on every bar you want to
   reach by mouse (a bar set to Hidden stays hidden), and stack them at the
   bottom of the screen. Leave room to the right of the bars for the
   labels.
3. `/padkeys fade` keeps them shown while you arrange things; again to fade.

It only changes the frames' alpha, so it works in combat and the keys
press the buttons as before. Invisible buttons still take clicks where
they sit, which is why the bottom of the screen is the place for them.
Groups, their conditions and events, timings, the faded alpha (0 is
invisible) and the labels are in `PadKeys_Fade/Config.lua`; take a frame
out of its group to keep it always shown. Health and mana are secret in
combat, so "not full" is only read out of combat; in combat those frames
show because you are in combat.

## Look (PadKeys_Look)

Every font object in the game takes the theme font (Roboto Condensed
ExtraBold, `ns.config.theme.font` in `PadKeys/Config.lua`), keeping
Blizzard's sizes and outlines. Names and damage numbers above heads change
after a relog. Chat windows get a black background through Blizzard's own
chat window settings, so they still fade with the mouse as before.
`game_font` and `chat_alpha` are in `PadKeys_Look/Config.lua`.

## Cooldown Manager, totem bar and combo points

Three addons put Blizzard's own frames in the PadKeys bar's look, one at a
time so an error points at one of them. They only change how things look:
the frames still work, and Edit Mode still moves them.

- **PadKeys_Cooldowns**: every icon of the Cooldown Manager (Essential,
  Utility, buff icons and buff bars) gets the bar's 1px black border and
  rounded corners instead of Blizzard's round mask and ring. Spells on
  cooldown lose the swipe, as on the bar: Blizzard greys them and the
  countdown shows the seconds, so turn on **Show timer** in the Cooldown
  Manager's options. Out of range, no mana and not usable are grey instead
  of red, blue and dark; buff swipes are black; buff bars are light grey
  on black. Text on icons has a black outline; buff icons' countdown and
  stacks are twice Blizzard's size (`buff_text_scale`). Tracked buffs
  close up: a buff that isn't on you leaves no gap (`pack_buffs`), and
  show only auras on you, not your Renew on your target
  (`own_buffs_only`).
- **PadKeys_Totems**: the totem bar's buttons and slots get the black
  border; Blizzard's frame art and the element-coloured frames go
  (`element_colors = true` keeps the colours).
- **PadKeys_Combo**: Blizzard's combo points around the target's portrait
  are hidden, and a row of pips above the PadKeys bar fills white, one per
  point. It shows in combat and while you have points. If the client keeps
  the count secret, the number shows instead of the pips.
- **PadKeys_Portrait**: your portrait shows the stance or form you are in
  (warrior stances, druid forms, stealth, paladin auras), else your
  hunter aspect, else your class icon; a paladin seal shows over all
  (`fallback = "face"` keeps Blizzard's portrait). Aspects and
  seals are buffs, read out of combat only; in combat your own cast of
  one switches the icon, and one cancelled in combat shows as combat
  ends. A seal cast in combat goes on Judgement or after 30 s. A seal
  shows its time left as a swipe and a countdown (`seal_timer`).
- **PadKeys_Tracking**: a round badge on the minimap's rim, at 2 o'clock
  next to the day and night dial, shows what you are tracking, in the ring
  Blizzard puts behind your level; hover it for the name. In combat only your own tracking casts change it.

Settings are in each addon's `Config.lua`.

## Combat banner (PadKeys_Combat)

As you enter combat, **Combat** fades in above the middle of the screen in
white and fades out a second later; as you leave it, **Out of Combat** does
the same, in the PadKeys font.
Texts, size, position and timings are in
`PadKeys_Combat/Config.lua`; `banner = false` turns it off.

It only sets a text's alpha, so it works in combat. Later this addon is
meant to show boss timers or, in PvP, enemy cooldowns.

### Damage meter per fight

As you enter combat, Blizzard's damage meter is cleared (the same as its
"Reset all sessions" menu entry), so it shows the fight you are in and,
after it, that fight until the next one. `reset_meter = false` in
`PadKeys_Combat/Config.lua` keeps all sessions.

### Buff bar

Long buffs matter before a pull, not during it. Out of combat, a row of
icons just over a shaman's totem bar, else over the PadKeys bar (above
the combo pips), following either when it moves, shows what needs doing; when nothing does, it
isn't there. Combat hides it at once, and it fades back in as you leave
combat (`fade_in`).

- A **red frame**: missing (the icon is grey). A number on its top right
  is how many in the group miss it.
- **Yellow** with a time: under 5 minutes left.
- A shaman's **Shield** (Lightning Shield or Water Shield, either will
  do): its charges on the top right, and yellow once some are used
  (fewer than when it went on). Click: the same shield again.
- **Grey** with a number: a supply running low (see below).
- **Click** an icon to fix it: a group buff you cast goes on whoever needs
  it first (click again for the next), your own buff on you, a consumable
  is used, a sharpening stone or oil goes on your first weapon without
  one that it fits (a shaman's imbue stays beside it) (main hand, then off hand, named in the label;
  sharpening stones on blades, weightstones on blunt weapons), a rogue's
  poison on its weapon (`poison_main`, `poison_off`), the pet is called,
  revived or healed. Hover for its name and who is missing it.
- **`/pkstones`** lists each stone, oil or scroll in your bags and why it
  shows or not: your weapons' subclass and enchant, your profile, whether
  it fits a bare weapon (stones, oils), whether its buff is on you and
  you can use it yet (scrolls), and its score for you (nil: not for you).
- **Consumables that are for you** only, as Consumabuddy lists them:
  among the best 5 of their section for your stat-value profile and
  level. Flagged as a healer (`role` in `PadKeys/Config.lua`, or your
  group role): your class's healing profile; otherwise your talent tree
  with the most points. Stones and oils are the exception: a weapon holds
  one at a time, so the best one you carry that fits a bare weapon shows
  (score above 0), even when Consumabuddy ranks 5 you don't carry above
  it. Scrolls too: the best one you carry per buff (ranks of one scroll
  don't stack), score above 0, your level and class (a mage's familiar
  scrolls for mages only); Consumabuddy ranks every scroll in one section
  with other items, so its best 5 are mostly ones you don't carry. The best Troll's Blood Elixir you can use always counts as for you
  (health regeneration has no stat value), as in Consumabuddy. Needs
  Consumabuddy loaded (`stat_values`); items
  it doesn't list, or without it, go by the words in `consumables_skip`
  (healer: no Strength, Agility or Attack Power; otherwise no
  healing-only ones). Food is the exception: with no food for you in
  your bags, the best other Well Fed food you carry shows (Stamina food
  scores 0 for a cat or a caster, but Well Fed still gives more
  experience); never one that lowers a stat. Items named in
  `consumables_ignore` never show (Shiny Silver Coin).
- **Supplies**: ammo (always with `supplies.always`, yellow under 200), reagents for spells you know (soul shards,
  poisons and Flash Powder, Sacred Candles, Arcane Powder and Runes of
  Teleportation, Wild Thornroot, Symbols of Kings, an Ankh), and for hunters and
  warlocks no pet or a dead one, or a pet under full health: its percent
  on Mend Pet's (Health Funnel's) icon, click to heal it (`pet_heal`).
- **Always**, at the end of the bar (also in inns and cities): your most
  worn item, with its own icon and its durability %, and your free bag
  slots (not counting quivers, ammo pouches or soul bags); yellow under 30% and under 3 slots (`supplies.always = false`
  shows them only then). Limits and lists are under `supplies`.
- **Watched buffs**, also always (and in inns and cities): the sleeping
  bag's buff while you carry the bag or have the buff, below the level
  cap: its time left bottom right (45m, then 30s), its stacks top right; red while
  missing (click to use the bag), yellow under 5 minutes; and the
  campfire's Cozy Fire while you know Basic Campfire (click lights one);
  a Welcoming Campfire's buff, its seconds counting down from 60 (grey);
  and Well Fed's time left while it is on (hover for its stat or damage
  bonus, without its experience bonus); and Camp Benefits' time left,
  hover for what it gives now; and while you eat or drink, Food's and
  Drink's time left (grey).
  Add others under `watch`.
  Your pet in trouble in combat shows at the mouse (PadKeys_Readout).

What it lists depends on your class and who is in your party or raid:

- **Group buffs** — Power Word: Fortitude, Mark of the Wild, Arcane
  Intellect (only for classes with mana) and paladin blessings — once
  someone who casts them is in the group. Blessings count one per paladin
  ("Blessings 1/2"). Divine Spirit only if you know it.
- **If you cast one yourself**, it lists every member missing it, by name
  ("Power Word: Fortitude missing: you, Bob, Cid +2"), or the lowest time
  left. Members who are offline, dead or out of sight are skipped. For
  blessings it counts only yours.
- **Your own buffs**: mage armor, warlock armor, Inner Fire, Omen of
  Clarity, Thorns, Trueshot Aura, Aspect of the Hawk, and poisons on a rogue's weapons, once you know
  the spell.

In combat, the reminder turns on Blizzard's buff consolidation
(`consolidateBuffs`): buffs with no duration or a long one fold into one
icon, so the buff frame shows the short ones (procs, cooldowns, debuffs are
untouched). Your own setting comes back as you leave combat. The target
frame's and nameplates' auras are Blizzard's protected frames, so they keep
Blizzard's own filters; inspect them with PadKeys_Auras (Cmd+wheel).

Settings are under `ns.config.combat.buffs` in `PadKeys_Combat/Config.lua`:
the 5-minute limit (`warn_at`), position (`anchor = "PlayerFrame"` puts it
under the player frame instead), size, `ignore` to drop a buff,
`hide_resting = false` to keep it in inns and cities,
`consolidate_in_combat = false` to leave the buff frame alone, and
`enabled = false` to turn the bar off.

## Combat text (PadKeys_CombatText)

Small scrolls in place of Blizzard's floating combat text (turn that
off in `wow-settings`: its CVars belong there). Lines are white, crits
red and special abilities yellow; nothing is coloured by school or source.
Each line drifts smoothly upward (24 px) and fades out over 1 s;
a new line glides the older ones further up to make room.

- **Your crits and misses** sit above the right end of the target's
  nameplate health bar (beside the target frame without a nameplate), up
  to 4 lines, each with an icon. Other hits are left out, and the lines
  sit above the nameplate's crowd control icons (a stun such as
  Intimidation), so those stay in view; `hits = "all"` shows every hit,
  `y` moves the lines. The game doesn't say which spell made a hit, so the icon
  is your last cast if it ended within 1.5 s before the hit; a melee swing
  shows your weapon. In a group the target's hits from others look the
  same, so there only hits that follow one of your casts show
  (`group_only_linked = false` shows all of them). So do a pet's (a
  hunter's hawk): with a pet out, the same rule applies
  (`pet_only_linked`).
- **Misses** show as a word in the same place: miss, dodge and parry
  only (`miss_kinds` adds block, resist, absorb, immune). Off by default:
  the same words above the rings at the mouse (`combattext.misses`).
- **Hits you take** show lower right of the mouse pointer, outside the G
  radial, with no icon (the game doesn't name the spell). Only crits and
  crushing blows get a number (`incoming.hits`; "all" for every hit):
  every hit shows as the health arc's loss trail. The whole
  scroll fades in as your health drops: hidden above 75%, fully shown at
  40% and below. As a tank (Defensive Stance, Bear Form, Righteous Fury
  or the tank role) it is half shown at full health and fully shown at
  70%. **Heavy damage** (a crit, a crushing blow, or 4 hits within 1.5 s)
  shows it fully for 3 seconds whatever your health, and lights G's
  healing slices (not the healing potion). `anchor = "center"` puts it under your character.

- **Who an enemy targets** shows as a small name at the bottom right of
  its nameplate's health bar: a mob on your pet shows your pet's name,
  one on you your name. Nothing while it targets nobody
  (`plate_target`, or "Enemy's target under its nameplate" on the page).

Damage amounts and health are secret in combat: they can be shown but not
compared, so the alpha comes from Blizzard's health curve
(`UnitHealthPercent`) and a hit fully absorbed in combat shows as 0. Sizes,
the health points of both curves and `tank = true / false` are in
`PadKeys_CombatText/Config.lua`.

## Not ready flash (PadKeys_NotReady)

Press a key whose spell or item is still on cooldown (or out of charges),
or use such an item from your bags, and its icon flashes above the mouse
pointer (just over the swing ring, bigger than the icons around it, with a
soft gold glow) with the time left
on it, then fades out over a second. `anchor = "center"` puts it above your
character instead. Another
press on cooldown, of the same key or another, replaces it at once. The
global cooldown alone flashes nothing.

Press a spell while your target is out of its range and its icon flashes
the same way, in grey and without a time (`out_of_range` in Config.lua).

A spell whose cooldown only starts when its buff ends (Rapid Fire) flashes
too while the buff runs, but without a time: the game has none to give
until the cooldown starts. The PadKeys bar and the G wheel show it
see-through without a countdown in that time, and the big cooldowns
beside the mouse drop it at once.

Bandages have no cooldown, only the Recently Bandaged debuff. Press a
bandage under it, from an action bar or the bags, and the debuff's icon
flashes with its time left. The debuff is kept from your own First Aid
channel, so this works in combat too (`bandage` in Config.lua).

The Forever client sends no "Spell is not ready yet." error for a key on
cooldown, so a key flashes when its action was cooling just before the
press (and still is). Items from your bags or worn wait for the game's
"Item is not ready yet." error. Size, position and timings are in
`PadKeys_NotReady/Config.lua`.

## Ready flash (PadKeys_Ready)

The opposite of the not-ready flash: a spell's icon and name pop up above
the mouse pointer, just outside the swing ring, as it becomes ready, then
fade out. `anchor = "center"` puts it above the middle of the screen.

- **Reactive abilities** flash as they light up: Overpower after a dodge,
  Revenge after a block, Execute under 20%, Riposte, Counterattack,
  Mongoose Bite, and Fire Nova as a fire totem goes down or it comes back
  with one down (the `reactive` list in `Config.lua`). Mana, rage or
  energy coming back doesn't flash them.
- **Cooldowns**: any spell or item on your action bars flashes as it
  comes back, if its cooldown lasted 30 seconds or more (`cooldown_min`):
  Evocation, Innervate, trinkets, potions. `ignore` leaves some out
  (Hearthstone by default).
- Only in combat or with an enemy targeted (`only_when_fighting`).

Cooldown numbers are secret in combat, so it times each cooldown itself,
from when Blizzard's plain "on cooldown" flag turns on to when it turns
off. Only spells and items on Blizzard's action bars (any of the eight,
hidden ones too) count; macros don't.

## Readout at the mouse (PadKeys_Readout)

What changes fast, beside the mouse pointer, only while it matters:

- a solid white **pointer dot** exactly where the mouse points
  (`ring.pointer`, 6 px, no outline; `ring.pointer_rim = 2` gives it a
  dark rim): with the arrow hidden it is
  your pointer. It sits on top of everything, bags and windows included,
  and never fills. **Red while your target is out of range** of your
  class's spell (`ring.range_spells`: Lightning Bolt on an enemy,
  Healing Wave on a friend for a shaman), as your action bars grey out.
  For an Elemental shaman **Lightning Bolt's icon** is the pointer
  instead, round, grey out of range (`ring.pointer_icons`, per class and
  talent tab). Every other spec keeps the dot;
  `ring.pointer_icon_default = "last"` shows your last ranged harmful
  cast in this form instead (no buffs, heals, melee or auto attacks; a
  form change brings the dot back).
  While you cast or channel, the spell's **icon**
  takes its place, round, in the middle (`ring.cast_icon`, 24 px); the
  dot is back as the cast ends;
- a **cast ring** around it, just inside the G wheel's inner icons,
  empty most of the time:
  - your **cast or channel** fills it: **blue** for a damaging spell,
    **green** for a heal (or another helpful spell). Blizzard's cast bar
    never shows (`ring.hide_cast_bar`);
  - **glowing yellow** instead when the cast will land while one of your
    listed buffs (`ring.buffs`, spell IDs: Clearcasting, Elemental
    Mastery, Power Infusion, ...) is still on you. This is decided as the
    cast starts; if the client keeps a buff's time secret in combat and
    refuses the comparison, the ring stays blue;
  - out of a cast, the **global cooldown** fills it faintly, in combat;
  - hits you take no longer flash it red: they show lower right of the
    mouse (PadKeys_CombatText). `ring.hits = true` brings the flash back;
- a faint **track** shows the cast ring all the time (`ring.track`;
  `"fill"` shows it only while it fills);
- your **swing timer** as a hairline just outside the cast ring
  (`swing.size`, 58 px), filling from one auto attack to the next, white
  for melee, orange for Auto Shot (the client's own swing timer,
  `PLAYER_SWING`). Apart from the cast, so you see whether a cast fits
  between two swings. `swing.size = nil` puts it back into the cast ring.
  With a hostile target its track shows your **range**: white while the
  target is in melee reach, orange while your ranged attack reaches it,
  nothing in between (a hunter's dead zone) or out of range
  (`swing.range`, a melee spell per class and the ranged shots).

Everything else sits outside the ring with some room (about 40 px
from the pointer, or the centre `cursor_offset` in `PadKeys/Config.lua`
sets), at about two thirds
of the size it had; holding G covers it while the wheel is open:

- your **big cooldowns that are ready**, to the right: a row of icons
  for self-buffs, trinkets and impactful spells, one per spell or item
  on any action bar (hidden bars count, so put trinkets on one) whose
  cooldown is a minute or longer and isn't running. Each pops in as it
  comes back and goes as you use it; dimmed while you can't use it (no
  mana, no target). Only in combat or with an enemy targeted. Which
  cooldowns are big is learned as you use them (and saved), so a spell
  shows once you've used it once; `big.names` adds some up front. Your
  race's spells ("Racial" on their tooltip) always show, first in the
  row, whatever their cooldown: they are for pressing early in a fight
  (`big.racials`). They too must be on an action bar. Racials of no use
  in a fight (Find Treasure, Read Leyline, Walk on Air, Escape Artist, Shadowmeld), Hearthstone,
  and a druid's Enrage and Bash
  never show (`big.ignore`), nor do items you aren't wearing (potions, a
  sleeping bag): only worn ones such as trinkets. The lit consumables
  ring shows the potions when your health or mana is low
  (`big.bag_items`);
- **boss abilities** from Blizzard's encounter timeline, upper left:
  each one as the timeline highlights it (a few seconds before it lands),
  with its icon, countdown and name to its left, up to three at once,
  stacking upwards; each goes when the timeline drops it. Blizzard's own
  timeline stays where it is;
- your **target's cast** (to interrupt) is off: the big cooldowns took
  its place and nameplates show casts. `target_cast = true` brings it
  back, lower right;
- your **pet in trouble**, lower left, in combat: its portrait with a
  pulsing red ring while its health is under 60%, as the healing potion
  lights for yours; otherwise nothing. Below, the G wheel's pet heal
  (Mend Pet on Action Bar 6 slot 7) pulses red under 35% and for 3
  seconds after a lot of damage (a crit, a crushing blow, or 3 hits
  within 2 seconds). `pet.portrait = false` leaves only the Mend Pet
  frame. Health is secret in combat; it goes
  from the client straight into the frame's visibility;
- your **debuffs**, left: Blizzard's own debuff frame, docked like the
  tracked buffs, with its icons, times and dispel-type borders. Blizzard
  reads the debuffs, so this works in combat; Edit Mode still shows it
  where Blizzard keeps it. Recently Bandaged, Ghost and Boosted Rest
  (Camp Tent) are left out (`debuffs_hide`, spell IDs or names):
  its icon is invisible, its slot stays (a gap beside other debuffs). One
  already on you stays hidden in combat, found by its place in the row
  (the game hides which debuff an icon is then); one that lands in combat
  shows until combat ends;
- your **health and mana**, in and out of combat: two arcs around the cast
  ring, drawn like it, towards the G wheel's food (health, red,
  south-east) and drink (mana, blue, south-west), each with its percent just
  outside; in combat health while you were hit in the last 5 s or tank
  (`vitals.health_in_combat`), and in bear or cat form mana all fight
  and out of combat at 80% or less, stacked outside the rage or energy
  ring (`vitals.mana_in_form`);
  otherwise each at 60% or less (`vitals.low`), never while dead or a
  ghost; what a hit just took flashes white on the health arc and fades
  (the loss trail, `vitals.trail`), a heal shows nothing;
- your **rage, energy or mana** as a full thin ring between the swing
  hairline and those arcs, filling clockwise from the top in the power's
  colour (rage red, energy yellow, mana blue; a druid's follows the
  form): always in combat, out of combat rage while you have any, energy
  while not full, mana at 60% or less (`power`). While it shows mana,
  the mana arc stays away;
- your **totems**, above right over the tracked buffs (timers running on
  you, like them): one small icon per totem that is down, draining
  with its time left and the seconds on it; gone when none are down.
  Your own buffs in `totems.casts` (**Elune's Light**, the Night Elf
  racial, a shaman's **Lightning Mastery**, which the Cooldown
  Manager doesn't offer, and a hunter's **Bestial Wrath** on the pet)
  join the row after them, timed from your cast;
  their seconds are as big as on the tracked buffs (`totems.same_text`);
  They join the tracked buffs' line, right after the last one showing
  (or take the buffs' corner on the ring while none shows);
- a **buff you need that is missing**, in combat, just above the
  pointer: its icon with a red frame, e.g. Aspect of the Hawk for a
  hunter, Battle Shout for a warrior, or for a paladin with no seal on,
  the seal you cast last
  (`missing`). Buffs are secret in combat, so what is on you is read as
  combat starts and followed by your own casts (casting another aspect
  replaces the hawk; Judgement or 30 s ends a seal, 2 min Battle
  Shout); out of combat the buff bar shows the hawk, click to cast. The
  last 5 seconds of a seal or Battle Shout show too, with a pulsing
  amber frame (`expiring`). An aspect has no time, so
  it is only ever missing;
- your **tracked buffs**, above right: Blizzard's Cooldown Manager buff
  icons ("Tracked Buffs") follow the pointer, each while the buff is on
  you, with its time left. Pick them in the Cooldown Manager's options
  (e.g. Rapid Fire and Quick Shots for a hunter). For one line growing
  right, set Tracked Buffs to horizontal with enough icons per row in
  Edit Mode (the layout belongs to `wow-settings`). Blizzard reads the
  buffs, so this works in combat; PadKeys only moves the icons, and Edit
  Mode still shows them where Blizzard keeps them. As a buff starts its
  icon gets Blizzard's golden proc glow while the buff is on (`glow`,
  Glow.lua), as do the timed own buffs as you cast them. The ones showing
  close up from the left as one ends (PadKeys_Cooldowns `pack_buffs`,
  also after Blizzard's own layout); a buff of yours on a party member
  shows no icon and no glow;

Over the 3D world the game's **arrow is hidden** (`hide_pointer`), so
the ring and the G wheel's copy are your pointer. Over the interface
it hides too (`hide_pointer_ui`): you click with the ring's centre. It
shows while you drag something and while a spell waits for a
target; tooltips, clicks and the camera work as always. The arrow is a
transparent image from the game's own data, as the Glint addon does it
(an addon's own image is ignored). It needs the software cursor (CVar
`HardwareCursor` 0, owned by `wow-settings`) to not flicker.

While you turn with the right mouse button the pointer is hidden, so the
readout stays where it was. Times, names and icons are secret in combat
and during encounters; they go straight from Blizzard's duration objects
and info into the widgets, never compared. Whether Classic raids and
dungeons on Forever fill Blizzard's encounter timeline isn't known yet:
if Blizzard's own timeline never shows in a boss fight, the boss rows
won't either. Sizes, places and switches are in
`PadKeys_Readout/Config.lua`.

Most of them can also be changed in game: **Options > AddOns > PadKeys**,
then click the Readout box on the screen sketch; its settings open beside
it. Every addon works this way: one page, a box where each addon draws,
no pages per addon. Showing or hiding a part (ring, swing timer, health
and mana, big cooldowns, totems, missing buff, pet, boss abilities,
target's cast) applies at once; settings marked (reload) apply after the
Reload UI button beside them. What you set is saved for the whole account
(`PadKeysDB`) and wins over `Config.lua`; the Defaults button beside them
puts the `Config.lua` values back (lists keep theirs: their editor has its
own Default). A part that was off at login needs a reload to turn on.
While the Readout settings are open, a preview beside the options
window sketches the readout from your settings and redraws on every
change (sizes and places too), so you see the result without a reload
and without the mouse. It is a sketch: grey icons, sample fills, and
Blizzard's tracked buffs and debuffs at their usual size.

The page's **Lists** buttons open an editor for the lists: big cooldowns
never shown (`big.ignore`) or shown before first use (`big.names`), timed
own buffs (`totems.casts`), debuffs never shown (`debuffs_hide`) and the
buffs that turn a cast yellow (`ring.buffs`). Under **Your class**: the
range spells for the red dot, the spell icon as the pointer, the melee
spells for swing range and the missing buff, for the class you play. One
entry per line, or `key = value`; a spell ID gets its name after `--`
to read. Save, then Reload UI; Default puts back `Config.lua`'s list.

Every other PadKeys addon has a page there too, with its main switches
(the combat banner, the buff bar, combat text scrolls, the flashes, the
radials' rings and more). Those marked (reload) apply after Reload UI;
the rest at once.

### Less at the mouse while your eyes are busy

Four kinds of things show at the mouse:

| Kind | What | Dims |
|---|---|---|
| Warning | missing or running-out buff, heavy damage, boss ability, lit potions and pet heal (G's faint wheel), pet in trouble | never |
| Info | totems, ready big cooldowns, debuffs, health and mana arcs | to 5% (debuffs not while you cast) |
| Flash | ready and not ready flashes, combat text, the health arc's loss trail | never (they fade by themselves) |
| Self buffs | tracked buffs, timed own buffs (`totems.casts`: Lightning Mastery, Elune's Light, Bestial Wrath) | never |

- Info dims while the mouse moves or you cast, and while a warning is up
- Wand and ranged auto shots don't count as casting
- Debuffs skip the cast: they stay while you cast
  (`debuffs_dim_on_cast` in Readout's `Config.lua`, or "Debuffs dim
  while casting" on the Readout page)
- It comes back 0.5 s after the last of them (a still mouse, no cast, no warning)
- Only plain warnings dim it: a missing or running-out buff, heavy damage
  (3 s), a boss ability. Low health or mana is secret in combat, so it
  can't
- Not while Edit Mode is open
- `attention` in `PadKeys/Config.lua`: `dimmed`, `still`, `moving_speed`,
  `fade`, `enabled = false` to turn it off

## Targeting (works in combat)

| Key | Does |
|---|---|
| \` | Toggle ally mode (off by default). On, F targets the ally you face, then the next ally on each press, Cmd+F inspects the ally you target, and "F targets allies" shows near the top of the screen. Off, F interacts. |
| Tab / Shift+Tab | Next / previous nearest enemy |
| F | Outside ally mode, in combat with a living enemy targeted: start your attack (hunters: Auto Shot; with a wand equipped: Shoot, also on a living enemy you target out of combat; `auto_shot = false` or `wand = false` in `PadKeys_Targeting/Config.lua` turns them off). Else a corpse or NPC you face: interact. Else, in ally mode, with an ally or enemy targeted: target the next ally in front of you. Else, in ally mode, the ally you face: target them. Else: interact (mailbox, herb, chest) |
| F in ally mode, in a raid | Hold F and move the mouse a little, wherever it is: a white frame moves over Blizzard's raid frames, from the member you last picked (out of combat: your target). Release F to target that member; a tap targets the one it starts on. `raid.step` and `raid.dead_zone` in `PadKeys_Targeting/Config.lua` set how far the mouse moves per frame. In combat the start doesn't follow a target picked another way, and raid frames created mid-combat can't be picked until combat ends |
| Ctrl+Tab / Ctrl+Shift+Tab | Next / previous party or raid member, in raid frame order |
| C | Target yourself |
| Shift+C | Focus: make your target your focus |
| Cmd+C | Target the tank, also in combat (see below) |
| Shift+F | Assist: target your target's target |
| Ctrl+F | Last target |
| Cmd+F | Last hostile target. In ally mode with a living ally targeted: inspect them |

The mode toggle and group cycling are secure buttons, so they work in
combat: the toggle rebinds Tab and Shift+Tab, and group cycling picks the
next group member that exists.

**Target the tank (Cmd+C).** C is the targeting key beside F: C targets yourself, Shift+C sets your focus, Cmd+C targets the tank, and Ctrl+C is kept free for more targeting. Out of combat PadKeys works out who your
tank is, first match wins: a member with the tank role (dungeon finder or
the leader's pick) or the raid's main tank; else a member of level 40 or
more who looks like a tank, by talents (most points in Protection, or
Feral for druids), Bear or Dire Bear Form, or Righteous Fury, the most max
health winning. Talents of other players come from an inspect, one member
at a time out of combat, as inspecting them by hand does. In combat the
key targets that tank (a dead tank only out of combat, to resurrect
them). With no tank found it targets the ally your enemy target is
attacking, else the melee member with the most max health. `/pktank` says
who it picks now; `tank.spec_level` in `PadKeys_Targeting/Config.lua`
sets the level.

A macro can't do this: macro conditions don't know group roles or
talents. The key stays within Blizzard's rules because the addon only
decides out of combat, as raid frames assign their units; in combat it
uses the same checks a `/target` macro could (does the unit exist, is it
dead, is your target an enemy, who does it target).

## Radials (PadKeys_Radial)

Hold **G** (with or without a modifier), point with the mouse, release G.
The wheel opens centred on the mouse, the direction picks a segment as soon
as the mouse leaves a small dead zone (8 px, so a flick is enough), and its
name shows below the wheel. The wheel is Blizzard's gamepad radial art at
about a third of its size. The modifier you press with G picks the radial:

| Key | Radial | In combat |
|---|---|---|
| G | In combat or with an enemy targeted, Action Bar 6, slots 1-8: drag spells, items and macros there. Resting in an inn or a city, the town page: Consumabuddy and town tracking. Otherwise Action Bar 7 (mount, food, Hearthstone, drink, tracking). PadKeys fills Bars 6 and 7 with items | yes |
| Cmd+G | Action Bar 8, slots 1-8, the same way (yours to fill; PadKeys places only a shaman's totems), and slots 9-12 as small icons on a second ring outside chosen directions (`third_outer`; by default SE, S and SW): flick further to pick one. Where a direction has no outer icon, a far flick still picks the inner one | yes |
| Shift+G | Target markers on your target, skull at the top | yes |
| Ctrl+G | Blizzard's main-menu entries, three pages | yes |

- **No title**: the wheel shows no name above it (`radial.title`).
  With `title = true`, an action page's title says which bar to
  fill, e.g. "Actions · Action Bar 6", "More actions · Action Bar 7",
  "Even more actions · Action Bar 8" (from the first slots in `ring`).
- **One wheel map for every class on G**: PadKeys fills Bars 6 and 7
  itself (`place` in `PadKeys_Radial/Config.lua`, at login and when your
  spells, bags or gear change, out of combat), so a direction means the
  same on every character. G holds items, no class spells (`place.ALL`):
  the best one you carry goes on each slot, and with none of it at hand
  a spell left there is taken off. A class's table goes over `ALL` slot
  by slot (a shaman's Astral Recall).

  | Dir | G in combat (Bar 6) | G out of combat (Bar 7) |
  |---|---|---|
  | E | Bombs and grenades | Mount (yours, by hand) |
  | NE | Trinket 1 | Food |
  | N | Escape (Free Action Potion, net), lit as a boss ability comes | Hearthstone |
  | NW | Trinket 2 | Drink |
  | W | Bandage | Tracking (gathering first) |
  | SW | Mana potion or rune, lit under 25% mana | Astral Recall (shamans) |
  | S | Healthstone, lit red at 50% health or a heavy hit | - |
  | SE | Healing potion, lit at 35% health or a heavy hit | - |

  A mount from your collection isn't something PadKeys can place: drag
  it to Bar 7 slot 1.
- **Cmd+G is yours**: Action Bar 8 is what you put there (your own
  buffs, say); PadKeys leaves it alone, except a shaman's totems.
- **Cmd+G for a shaman is all totems** (and Astral Recall goes on Bar
  7 south-west): Action Bar 8: slot 1 (E) Magma,
  2 (NE) Searing, 3 (N) Totemic Projection, 4 (NW) Call of the Elements, 5
  (W) Call of the Ancestors, 6 (SW) Healing Stream, 7 (S) Strength of
  Earth, 8 (SE) Windfury; outside, 9 (SE) Grace of Air, 10 (S)
  Stoneskin, 11 (SW) Mana Spring. Action Bar 4 slots 1-4 (Ctrl+Q E R T):
  Earthbind, Grounding, Tremor, Totemic Recall. Spells you don't know
  yet are skipped; anything else on a listed slot is replaced, so change
  the list there, or drag your own onto the slot (kept for you).
- **G follows the fight**: which page it opens is a macro condition,
  read on press (`main_pick = "[combat][harm,nodead] actions; [resting]
  town; extra"` under `ring` in `PadKeys_Radial/Config.lua`). Any page
  works there.
- **The town page** (resting, not fighting) is town errands, one ring
  of fixed entries: Consumabuddy east (when it's loaded); **town
  tracking** north-east, one segment for all of it (repair, trainers,
  general goods, mailbox, banker, auctioneer): on if any is off, else all
  off, grey while off; Dungeon Finder north, PvP north-west, guild west,
  calendar south-west, profession book south, collections (mounts, pets)
  south-east. Edit `town`: segments can also be a single tracking, a
  macro, another main-menu entry or your professions (examples in the
  comments).
  Only G changes; Cmd, Shift and Ctrl+G always open the same radial.
- **One ring on G**: Bars 6 and 7 already hold G's items, so the
  consumables outer ring is off (`main_outer = false`). With `true`, the
  consumables show on an outer ring: a short flick picks from the inner
  ring; past about 59 px (halfway between the rings, `outer_from`) from
  the outer one.
- **Action Bar 6** is Blizzard's bar 6; it can stay hidden in Edit Mode.
  The action radials show the cooldown countdown over each icon, as the
  PadKeys bar does: a spell on cooldown is dimmed with the seconds on
  top, a charge recharging shows its time but stays solid, and the global
  cooldown alone shows nothing. An action you can't use (an item you have
  none of, a missing reagent) is dark grey, one short of mana lighter
  grey, as on the bar. Items and reagents show their stack count on the
  icon's lower right. Range isn't shown.
- All four are one **secure button**: on release, a secure snippet
  turns the mouse direction into a segment and fires its action, so
  spells, macros and windows work in combat and nothing is tainted. The
  modifier only matters on press.
- **Z** is sheathe / draw again.

### Consumables (G's outer ring, off)

Off by default (`main_outer = false`): Bars 6 and 7 hold G's items now,
and the outer ring repeated them. With `main_outer = true`, G's **outer
ring** is what's in your bags, picked for you: no
dragging new ranks onto a bar as you level or restock. It shows one set
in combat and another out of it:

- **In combat**, in the directions of the readouts at the mouse: rage
  potion east, Limited Invulnerability Potion north-east, Hearthstone
  north (as out of combat, to hearth out of a fight going badly), Free
  Action Potion north-west (Astral Recall instead for shamans), bandage west, mana potion
  south-west, healthstone south, healing potion south-east.
- **Out of combat**: drink south-west (as the mana potion), food
  south-east (as the healing potion), Hearthstone north, Astral Recall
  north-west (shamans; a spell segment, `{ spell = { ... } }`), bandage
  west (as in combat), and east, while you carry quest items with a
  Use:, **quest items**: it opens the
  bags holding them (all of them with Combined Bags on). In any open bag
  those items pulse with a gold border, however you opened it.

Each segment takes the best one you carry: the first of its list in your
bags (Major before Superior before Greater…), or for drink, food and
bandages any item with that use, the highest item level your level
allows (conjured water too). A segment with nothing in your bags is
empty. Cooldowns and stack counts show as on the action radials.

The picks are made out of combat, as your bags change: a secure button's
actions can't change in combat. So a potion you use up in a fight stays,
greyed with a count of 0, until the fight ends. Which set shows is a macro
condition (`pick = "[combat] fight; rest"`), which does switch in
combat; add sets such as `"[stealth] sneak; [combat] fight; rest"`. The
sets and their item lists are under `items` in
`PadKeys_Radial/Config.lua`.

### Faint wheel at the mouse, lit segments

A copy of the wheels follows your mouse, but only its **lit segments**
show: nothing is drawn until a segment's moment comes. Each one sits
where its icon will be when you open the wheel there: the G wheel (the
page G opens now) on the inner ring (its consumables on the outer ring
only with `main_outer = true`, so a potion never shows twice), so you see which way to flick before you press. It hides while you
turn with the right mouse button, and while a wheel is open.
`show = "combat"` brings back the whole faint copy in combat.

A segment **lights up** when its moment comes: on the faint copy it shows
at full strength with a white frame in a dark edge (so it stands out over
the map and the bags; `edge` and `edge_alpha` under `ghost`), and on the
open wheel its slice glows. By default:

- the **healing potion** (south-east) under 60% health, and the
  **healthstone** (south) under 50% or for 3 seconds after heavy
  damage; the **mana potion** (south-west) under 25% mana. A lit item
  shows on cooldown too, greyed with a dark swipe and the seconds left;
  in combat the seconds need the item on an action bar as well (a hidden
  one is fine), as a bag item's cooldown is secret there;
- on Action Bar 6: **slot 6** (south-west) under 25% mana, only while
  it holds a mana spell (Evocation, Innervate, Life Tap, Mana Tide
  Totem; `spells` in `lights`);
  **slot 7** (south, heal your pet), with a pulsing red frame, while
  your pet is under 35% or just took heavy damage, or with no pet out like the healthstone, for a
  second heal or defensive of your own; and **slot 8** (south-east, your
  own heal or defensive) under 35% health or after heavy damage.

**In combat G follows the readouts at the mouse**, so a readout lighting
up points at the slice that answers it. Each side has one theme: the top
is timing (boss abilities, cooldowns back, buffs and totems running), the
right your power, the bottom health (yours and your pet's, with the mana,
healthstone and healing potion outside), the left debuffs. Action Bar 6
follows the wheel map: your big cooldown on slot 1 (east; ready ones
show right of the mouse), your big self-buff on slot 2 (north-east,
where tracked buffs show), your escape on slot 3 (north, lit as a boss
ability comes), your interrupt on slot 4 (north-west, lit while your
target casts), a mana spell on slot 6 (south-west), Mend Pet or Health
Funnel on slot 7 (south, where the pet warning shows; without a pet a
second defensive) and a heal or defensive on slot 8 (south-east, where
your incoming damage shows). Ready cooldowns aren't lit: the column at the mouse shows them.
`{ pull = 6 }` lights an opener if you want one back. On Action Bar 6
only spells light: an item put on one of these slots (a Hearthstone)
stays unlit, as the consumables ring lights the potions.

Other rules: `"proc"` (the spell's proc glow), `"ready"` (usable and off
cooldown), `"casting"` (your target is casting, for an interrupt),
`{ combo = 5 }` and `"boss"` (Blizzard's encounter timeline highlights a
boss ability: put it on a defensive). Set them per segment under `lights` in
`PadKeys_Radial/Config.lua`, and the copy under `ghost` (`show =
"lit"`, `"combat"` or `"always"`, its rings, sizes and alpha).

Lighting only changes the look: a lit segment does what it always does,
so this works in combat. Health and mana are secret in combat and addon
code may not compare them, so the health and mana rules hand the
comparison to the client: a curve turns the percent into the glow's
alpha (`UnitHealthPercent` with a curve), and only `SetAlpha` ever sees
the result. With `show = "lit"` that alpha is the icon's own, so a
health light shows by itself, in combat too; with `"combat"` it can't
bring the copy up out of combat.

### Main menu (Ctrl+G)

Three pages, centre page first:

- **Left:** Group Finder, Legacy, Shop, Guild, Buffs, Collections.
- **Centre:** Bags, Professions, Character, Talents, Map, Spellbook.
- **Right:** Clock, Calendar, PvP.

Switch pages with the **mouse wheel** (up: left, down: right) while it is open, in
combat too (the secure snippet binds the wheel until release). Release Ctrl+G
with nothing highlighted to close.

The labels, icons and enabled state come from Blizzard's gamepad radial
(`GamepadRadial`'s handlers). Each entry opens by `/click`ing Blizzard's
own button (`CharacterMicroButton` and so on), not by calling those
handlers: from addon code their windows open tainted, and tainted Blizzard
code errors on the client's secret values. Social, Chat and Tracking have
no button to click, so they are left out. The game menu is left out too:
its button only opens with the mouse over it, so a `/click` does nothing.
Esc opens it instead. Size, position, dead zone, the
pages and the marker order are in `PadKeys_Radial/Config.lua`.

**Buffs** opens the UI cursor on your buffs (or debuffs, if you have no
buffs) when PadKeys_Cursor is on.

## Pings (Blizzard's)

Hold the **side mouse button** (`BUTTON5`): Blizzard's ping key. The
binding lives in `wow-settings`, not in PadKeys; 5 is left unbound. It
takes a held modifier too, so nothing else can go on a modifier + the side
button. While you hold it:

- click a unit or a spot to send Blizzard's contextual ping;
- click a slot of the PadKeys bar to ping that spell: ready, or on
  cooldown with the time left (as on Blizzard's own buttons); hold a
  modifier too to ping that layer's slots;
- press and drag for Blizzard's ping wheel: attack, assist, warning, on my
  way.

## UI cursor (out of combat)

Press **Shift+\`**. The cursor also starts by itself when a gossip, quest,
merchant, loot, professions or mailbox window or a popup opens, and moves there if
it is already on. Where it lands depends on the window:

- vendor: the first item;
- trainer: the next skill you can learn;
- professions: in the recipe search box, so you can type straight away
  (Escape or Enter goes back to moving); with no profession shown, the
  first profession tab on the right, to pick one with W/S and F, and the
  cursor then moves into its search box;
- popup: its text field or accept button. Popups the game raises on its
  own (a resurrect offer, release spirit, an invite, a duel, a summon, a
  trade) never take the cursor, so a jump or an interact can't accept
  them (`popupIgnore`); click them, or Tab to them with the cursor on.

On a recipe, the first F selects it and the second crafts it (the amount
in Blizzard's box); F on Create / Create All runs them. **Cmd+F** does
the most at once: on a selected recipe it creates all (on another recipe
the first press selects it), on a vendor
item it buys a full stack (or as many as you can afford), at a mailbox it
opens all mail or sends the letter (with the cursor off too, after
dragging items in with the mouse), in the talents it applies your picks. **B** opens your bags with the
cursor on sort bags (in combat it only opens them; press B again to
close). **/** with the bags, the auction house or Options (Esc >
Options) open puts the cursor in its search box, ready to type; Escape or
Enter moves again (`/` opens chat as usual otherwise; `searchKeys` and
`searchBoxes` in PadKeys_Cursor `Config.lua`). It clicks Blizzard's backpack button through a secure button, so
the bags aren't tainted.

| Key | Does |
|---|---|
| W A S D / arrows | Move between buttons |
| F / Space | Click: cast from the spellbook, pick a gossip line, use a bag item (eat, drink, equip, sell to an open vendor); on a text field (search box), type in it, and Escape or Enter goes back to moving; in the auction house the cursor then lands on Search, so F searches; on its sell tab an item put up lands the cursor on Max, so F sells the whole stack and the cursor moves to Create Auction; a search result opened with F puts the caret in the quantity box of a stackable good (type, Enter: the cursor is on Buy, F opens the confirm dialog, F on Buy Now buys) or the cursor on the cheapest auction of any other item (F picks it, F on Buyout, F on Accept) |
| Shift+F | Right-click: use or sell an item, cancel a buff (takes over Assist while the cursor is on) |
| Ctrl+F | Pick up a spell or item; move to an action bar slot or bag slot and click to place it (takes over Last target while the cursor is on) |
| Cmd+F | Most at once: open all mail, apply talents, create all of a recipe, buy a full stack of a vendor item (or what you can afford), buy back on the Buyback tab; in the auction house create the auction, press Buy (also while typing the quantity), Buy Now or Buyout, or search while typing in its search box |
| Tab / Shift+Tab | Jump to the next / previous open window (the gamepad's "Next Frame") |
| / | With the bags, auction house or Options open: type in its search box; Escape or Enter moves again |
| Esc / Backspace | Close the window the cursor is in (the gamepad's B). Where there's nothing to close (unit frames, auras, popups), leave the cursor. |

While the cursor is on, these keys drive it instead of moving you, like the
gamepad's UI focus mode. They're only taken over while it's on.

- **Started with Shift+\`:** it also reaches the player, target, focus,
  party and raid frames (Space targets that unit) and your **buffs and
  debuffs** (the highlighted one shows its tooltip; Shift+F cancels a
  buff, the same right-click Blizzard's gamepad uses).
- **Started by a window opening:** it only covers windows, and switches off
  when they close.

Clicks go through a secure button bound to the key, so they count as real
key presses, and spells and items work. Moving the cursor is blocked in
combat, so it switches off when combat starts.

## Auras (works in combat)

| Key | Does |
|---|---|
| Cmd+wheel down | Highlight your target's first aura and show its tooltip, then the next with each step: debuffs first, then buffs, wrapping around |
| Cmd+wheel up | The same backwards, from the last aura |
| Ctrl+wheel down / up | The same for your own debuffs |

The plain wheel stays camera zoom. While the Ctrl+G menu is open,
Ctrl+wheel pages it as before. "Show highlighted aura (hold)" is still in
Key Bindings, unbound, for a key that keeps the tooltip up.

A label names the highlighted aura and its place ("Debuff 2/5"): above
your target's nameplate (under the target frame without one), or under
your debuff's icon, which also gets a white frame. The highlight stays 12 s
after the last step (with its tooltip; `tooltip_on_step = false` shows
the tooltip only on the hold key) and the tooltip 2 s after you let go of
that key; then they fade over 1 s. A step after that starts at the first
aura again (the last, scrolling up).
Timings are in `PadKeys_Auras/Config.lua`.

The auras are your target's: all its debuffs, then all its buffs (a
mob's own enrage too). The nameplate picks its auras from fields addons can't read in combat, so
PadKeys uses the Blizzard aura filters that come closest; they're in
`PadKeys_Auras/Config.lua`. In combat the client hides auras from addons,
so PadKeys fills a hidden tooltip of its own to find them. Where the client
keeps the name secret the label shows only the place. Your own buffs have
no key.

## NPC dialogs (gossip and quests)

These work as in Forever's gamepad UI, with F as the gamepad's A button.
Face an NPC and press **F** to talk. Then:

1. When the window shows a list (gossip options and quests, several
   quests, or quest rewards), the UI cursor lands on its **first entry**,
   as Blizzard's gamepad code does. Move with **W / S**.
2. **F** takes the entry under the cursor: a quest, or any option (vendor,
   trainer, innkeeper, banker, flight master, directions). Space does the
   same.
3. On a quest page **F** is Blizzard's own gamepad action: **Accept** →
   **Continue** → **Complete**. If you lack the quest items, F does nothing
   and Esc leaves.
4. With several rewards, move the cursor to one (its tooltip shows) and
   press **F** to choose it; F again completes the quest.
5. **Esc** closes the window.

Vendor, trainer, bank and similar windows are driven with the UI cursor.
When a vendor opens, gear is repaired from your own money and junk (grey
items) is sold, as Blizzard's "Sell All Junk" does; `autoRepair` and
`autoSellJunk` in `PadKeys_Cursor/Config.lua` turn them off.

## Key map (F1)

**F1** (or `/padkeys map`) opens the key map in a Blizzard-style window. It
reads your live keybindings each time it opens, with Blizzard's own key and
action names, so it always shows your real setup. Esc closes it.

## Errors (PadKeys_Debug)

Enable **PadKeys_Debug** to keep every Lua error and "action blocked"
message, with its stack, in
`WTF/Account/<account>/SavedVariables/PadKeys_Debug.lua`.

- The game writes the file on `/reload` and logout, so `/reload` after an
  error and the file has it.
- Each login or `/reload` starts a new session; the file holds only the last one.
- Repeats count up instead of adding entries; at most 100 entries.
- `/pkdebug` shows the count, `/pkdebug clear` empties it.
- Blizzard's own error popup still works.

## What is Blizzard's and what is ours

| Feature | Blizzard code used | Our code |
|---|---|---|
| Radials | `GamepadRadial` (`Blizzard_Gamepad/UI/Radials`): art (atlases), menu labels and icons; the micro buttons (clicked); the secure action button; `/tm` | the wheel, pages, mouse direction and paging (secure snippet), release |
| Pings | the ping system (`TOGGLEPINGLISTENER`, `Blizzard_PingUI`) and its wheel; `PingableTypeMixin` for the bar slots | the key; each bar slot answers for the Blizzard button its key presses |
| NPC dialogs | `QuestFrame_GeneralProgressAction` (accept/continue/complete) and the gamepad's rules: cursor on the first entry, A clicks it, B closes | our cursor in place of SmartNavigation |
| Key layout | Blizzard's binding actions | apply/restore of the bindings |
| Interact key | Blizzard's Interact and soft targets (`softinteract`, `softfriend`) | a state driver and the ally mode toggle that rebind F |
| Target auras | Blizzard's aura tooltip (`GameTooltip:SetUnitAura`) and aura filters | the highlight label and which aura is next |
| Buff cancelling | the aura icons' right-click (as `BuffFrameMixin:CancelSelectedBuff`) | reaching the icons with the cursor |
| Key map | `ButtonFrameTemplate` window, `GetBindingText` key names, `BINDING_NAME_*` action names | the list of sections |
| Group cycling | none: Blizzard's party/raid targeting only runs in gamepad mode | a secure button |
| UI cursor | none: Blizzard's SmartNavigation only runs in gamepad mode | our own cursor |
| One bar | the action API (`C_ActionBar`), the buttons' own `action`, pressed state and proc glow (LibButtonGlow, `ActionButtonSpellAlertManager`), Edit Mode's "Hidden" bars | choosing which button each key presses with the held modifiers, and drawing it |

Blizzard's menu cursor and group targeting depend on the gamepad frame
manager, which only starts when the interface is in gamepad mode. Turning
them on from an addon would mean forcing Blizzard's internal state, which is
more fragile than the small versions here.

## Launch-day checklist (Nov 4)

Install in stages: enable one addon, `/reload`, `/padkeys apply`, test it,
then add the next. Turn on Lua errors first with `/console scriptErrors 1`.
An error names the file and its folder, so you know which addon broke;
disable that one and carry on with the rest. `/padkeys status` shows what
is loaded.

**Stage 1: PadKeys only**

1. **Loads?** If it says out of date, check the interface number with
   `/dump select(4, GetBuildInfo())` and update `## Interface:` in every
   `.toc` file.
2. **Layout**: `/padkeys apply`, then press 1–T on their own and with Cmd,
   Shift, Option and Ctrl (Ctrl+1–4 is the pet bar, Ctrl+Q–T Bar 4). Check that Cmd+Q casts instead of quitting (install
   step 6). X sits.
3. **Interact and soft targeting**: an icon should show over the NPC, herb
   or chest in front of you; press F. No icon and F does nothing: the
   `wow-settings` apply didn't take (`/dump GetCVar("SoftTargetInteract")`
   should print 3). Facing a mob in range should soft-target it, so F or
   an ability attacks it; if not, `/dump GetCVar("SoftTargetEnemy")` on that character
   should print 3. Tab / Shift+Tab cycle enemies,
   Shift+F assists, Ctrl+F and Cmd+F go back to earlier targets.
4. **Key map**: press F1 and check it matches what the keys do.
5. **Pings** (in a group): hold the side mouse button and click a mob,
   then drag for the wheel. With PadKeys_Bar, click a bar slot too, also
   with Shift held.

**Stage 2: + PadKeys_Cursor**

6. **Cursor**: open the spellbook and bags, press Shift+\`, move with WASD,
   Tab between the windows, Space on a spell, Shift+F on a bag item,
   Esc to close the window.
   **Bag search**: press B, the cursor is on sort bags; press /, type
   `pot` (no "/" in the box), Enter, then move to a potion and F uses it.
   Close the bags and / opens chat.
   **Search elsewhere**: at the auction house press /, type `linen`,
   Enter searches. Press / again, type `wool`, Cmd+F searches too.
   Esc > Options, press /, type `sound`.
7. **NPC dialogs**: talk to a quest giver with F and keep pressing F; pick a
   reward with S and F. Talk to an innkeeper or banker, move to an option
   with S and press F. Esc closes.

**Stage 3: + PadKeys_Auras**

8. **Auras in combat**: put a debuff on a mob and scroll down with Cmd
   held. The label above its nameplate should name it ("Debuff 1/1") with
   its tooltip; each notch steps on, Cmd+scroll up steps back. On a mob
   that debuffs you, Ctrl+scroll should frame your debuff's icon. Open
   Ctrl+G and scroll: the menu should still page. Check that the label follows the nameplate and that the name
   shows in combat. With a target and the label up,
   press Esc: the label and tooltip should go, the target stay; a second
   Esc clears the target.

**Stage 4: + PadKeys_Targeting**

9. **Targeting** (in a group, also in combat): Ctrl+Tab through the party.
   With PadKeys_Cursor on, press Shift+\` and move over the raid frames.
   At a mailbox with an ally nearby: F should open the mailbox. Press \`,
   face an ally: F should target them, and F again the next ally in
   front of you; \` again and F interacts (needs the ally soft
   targeting settings in `wow-settings`; `/dump UnitName("softfriend")`
   shows whether the client sees one). With an enemy targeted, face an
   ally and cast a heal: it should land on the ally.
   **Tank key**: in a dungeon group, `/pktank` should name the tank and
   why; Cmd+C targets them, also in combat. In a group with no tank
   role, at level 40+, it should find a Protection warrior or paladin or
   a Feral druid (give the inspects a few seconds). With no tank, target
   an enemy that hits an ally: Cmd+C should target that ally. C should
   target yourself, Shift+C make your target your focus.

**Stage 5: + PadKeys_Radial**

10. **Menu radial**: hold Ctrl+G, move the mouse, switch pages with Q/E and
    the wheel, release on a segment, also in combat. Watch for Lua errors
    when the window opens.
11. **Buffs** (with PadKeys_Cursor on): hold Ctrl+G, left page, pick Buffs.
    The cursor should land on your buffs; cancel one with Shift+F.
12. **Combat ring**: put a spell on Action Bar 6 slot 3, hold G, point up,
    release: it should cast, also in combat. Then Shift+G, point up (skull
    on your target). The highlight must match what
    fires; if not, send the debug file.

**Stage 6: + PadKeys_Bar**

13. **Bar**: hold Cmd, Shift, Option and Ctrl in turn; the bar should show
    Bars 2, 3 and 5, then the pet bar and Bar 4. Cast something with a
    cooldown on each layer and watch the swipe. `/padkeys bar` and drag it.
14. **Hidden bars**: hide all of Blizzard's bars in Edit Mode, then press
    keys on every layer: they should still cast. Drag a spell from the
    spellbook: the hidden bars should appear until you drop it.
15. **Proc glow** (optional, only if you installed SpellActivationOverlay;
    skip it otherwise): trigger a proc it tracks
    for a spell on Bar 2, hold Cmd: that button should glow on the bar.

**Stage 7: + PadKeys_Combat**

16. **Banner**: pull a mob; "Combat" fades in and out, then "Out of
    Combat" as it dies. With the damage meter open, pull a second mob: the
    meter empties as combat starts and counts only that fight. If your
    first hit is missing from it, say so.
17. **Buff bar**: out of combat, cancel a buff you cast yourself: its
    icon shows with a red frame; hover it for its name; click it: you
    cast it and the icon goes. In a group where you cast a buff, the icon
    shows how many lack it; each click buffs the next. Pull a mob: the
    bar is gone at once and the buff frame folds its long buffs into one
    icon; after the fight both come back. Supplies: go under 200 arrows
    (hunter) or bring a pet out and dismiss it: a grey icon with a count,
    or the pet icon (click: Call Pet).

**Stage 8: + PadKeys_Look**

18. **Fonts**: windows, chat, tooltips and quest text should all be in
    Roboto Condensed; names and damage numbers above heads after a relog.
19. **Chat**: every chat window, and a new whisper tab, on a black
    background.
20. **Menu cursor** (PadKeys_Cursor): open a profession (e.g. Alchemy);
    the recipe search box should take your typing straight away. Escape,
    then pick another tab on the right with F; its search box should take
    your typing. Cmd+F on a recipe selects it, a second press
    creates all; Cmd+F on a
    vendor's reagent buys a stack.

**Stage 9: + PadKeys_Portrait, PadKeys_Tracking**

21. **Portrait**: your class icon shows in place of your face. Change
    stance, form, aspect or aura, in combat too; the icon follows. As a
    paladin, cast a seal: it shows over the aura, its time left as a
    swipe and countdown; cast Judgement in combat: the aura shows again.
22. **Tracking**: turn on Find Herbs or Track Beasts; a badge shows on the
    minimap's rim, and hovering it shows the name.

**Stage 10: + PadKeys_NotReady**

23. **Not ready**: cast a spell with a cooldown, then press its key again,
    in and out of combat: its icon flashes above the pointer with the time left
    and fades out over a second. Press it twice fast: the flash restarts.
    Press another key on cooldown mid-fade: its icon replaces the first.
    Spam a key during the global cooldown alone: nothing flashes. Use a
    potion on cooldown from the bags: it flashes too. Target a mob far
    away and press a ranged spell: its icon flashes in grey.

**Stage 11: PadKeys_Fade conditions**

24. **Frames that show by themselves**: out of combat at full health with
    no target, the player frame, bags, micro menu, buffs and quest
    tracker are faded. Target a mob: the player frame shows. Pull it:
    the player frame stays. Kill a quest mob: the quest tracker shows for
    10 seconds. Hold `\`: everything shows, the XP bar with its numbers;
    let go: it fades. After the fight,
    the player frame stays while health and mana fill up, and fades
    about 5 seconds after they are full. Eat or drink in the wild: the
    player frame shows until you are full. Kill a mob for
    experience: the experience bar shows for 4 seconds. Loot an item: the
    bags show for 3 seconds. In a party, a hurt member shows the party
    frames out of combat.

**Stage 12: + PadKeys_Ready**

25. **Ready**: as a warrior, fight until a mob dodges: Overpower pops up
    above the mouse pointer. Use a spell with a cooldown of 30 s or
    more in combat: it pops up as it comes back. A short cooldown, and the
    global cooldown, never pop up. As a shaman with a fire totem down,
    run low on mana and drink or regenerate past Fire Nova's cost: it
    doesn't pop up.

**Stage 13: PadKeys_Radial consumables (G's outer ring)**

Only with `main_outer = true` (off by default).

26. **Items**: `/padkeys apply` (5 goes back to unbound). Out of combat,
    hold G: Action Bar 7 inside, and your drink, food, Hearthstone and
    bandage on the outer ring, with counts; as a shaman Astral Recall
    north-west, beside the Hearthstone, greyed with its cooldown after
    you use it. Flick a short way: an inner
    icon highlights; flick further: an outer one, with a white square.
    The drink sits south-west, where the mana potion sits in combat, and
    the food south-east, where the healing potion sits.
    Release on the drink: you drink. Pull a mob and hold G: Action Bar 6
    inside, healing potion, healthstone and the rest outside, the
    Hearthstone north as out of combat. If you
    often get the outer ring when you meant the inner one, raise
    `outer_from` (e.g. 66). Drink a
    potion in combat: it greys with its cooldown. Buy a better potion: it
    takes the segment once out of combat.

**Stage 14: faint wheel and lights**

27. **G by context**: out of combat with no target, hold G: Action Bar 7.
    Target a mob, hold G: Action Bar 6. In combat: Action Bar 6.
    Nothing follows the mouse until a segment lights.
28. **Lights**: put Mend Pet on Action Bar 6 slot 7. In combat, let your
    pet drop under 35%: its icon shows below the mouse, and its
    slice glows when you hold G. Dismiss the pet and drop under 50%
    health: slot 7 lights for you instead. As a mage, drop under 25%
    mana with Evocation on slot 6: it and the mana potion light
    south-west. With another spell there (Cure Disease), only the mana
    potion lights; as a warrior slot 6 never lights. Drop under 50% health with a healthstone
    in your bags: it lights south on the outer ring; under 35% the healing
    potion south-east too. Take several quick hits: both light for 3 s. If
    neither ever lights, the health curve may need a different scale:
    send `/dump UnitHealthPercent("player")`.

**Stage 15: + PadKeys_Readout**

29. **Ring**: in combat, cast an instant: a faint white ring fills upper
    left of the pointer, clear of the arrow, with the global cooldown. Cast something with a cast time:
    a blue ring fills over the cast, on a grey track that is always there; a heal fills it
    green. As the cast ends, the spell's icon goes and the small white dot is back. Blizzard's cast bar doesn't show, also after opening and
    closing Edit Mode. If it drains instead
    of filling, set `ring.fill = false` and say so. Get a listed buff
    (e.g. Clearcasting) and cast while it's up: the ring is yellow and
    glows. If the
    ring stays blue with the buff up in combat but turns yellow out of
    combat, the buff's time is refused in combat: send
    `/run local a=C_UnitAuras.GetPlayerAuraBySpellID(16870) print(a and issecretvalue(a.expirationTime))`
    with the buff's ID.
30. **Big cooldowns**: put a spell with a cooldown of a minute or more
    (and a trinket you can use) on any bar. Use each once, then target a
    mob: their icons show in a row right of the pointer. Use one: it
    goes, and pops back in when its cooldown ends. Out of mana, its icon
    is dimmed. With no enemy targeted out of combat, nothing shows.
31. **Pet**: as a hunter or warlock, fight with your pet: nothing shows
    while it is above 60% health. Under 60%, its portrait shows lower
    left of the pointer with a pulsing red ring until healed above 60%.
    A crit alone doesn't show it. If it never shows at low health, send
    `/run print(UnitHealthPercent("pet"))`.
32. **Debuffs and totems**: get a debuff (a mob's poison, or a curse):
    its icon shows left of the pointer with its time. As a shaman, drop
    totems: their icons show above right of the pointer, over the
    tracked buffs, draining. A new file:
    restart the client first.
33. **Boss**: in a boss fight where Blizzard's encounter timeline shows,
    each ability shows upper left of the pointer a few seconds before it
    lands, with a countdown. If the timeline shows but the rows don't, send the
    debug file.

**Stage 16: town page and chat**

34. **Town page**: a new file, so restart the client first. In a city or
    an inn, out of combat with no enemy targeted, hold G: one ring with
    Consumabuddy east, town tracking north-east and Blizzard windows
    around it, no consumables outside. Flick east: Consumabuddy opens.
    Flick north-east: repairers, trainers, vendors, mailboxes, bankers and
    auctioneers show on the minimap, and the icon turns from grey to
    colour; again turns them all off. Hover shows how many are on (e.g.
    6/6). Flick north: the Dungeon Finder opens. If fewer trackings than
    you expect come on, the minimap names them differently: send
    `/run for i=1,C_Minimap.GetNumTrackingTypes() do print(C_Minimap.GetTrackingInfo(i).name) end`.
    Leave the city: G opens Action Bar 7 with food outside again. If G
    still opens Bar 7 in a city, the client may not know `[resting]`:
    send `/run print(SecureCmdOptionParse("[resting] yes; no"))` in an
    inn.
35. **Chat**: start a fight: chat fades. Have someone whisper you or
    write in party or raid: chat shows for 8 seconds. Press Enter to type:
    it shows while you type. Leave combat: it stays.
36. **Roles**: new files, so restart the client. Make Edit Mode layouts
    `Healer` and `Damage` and pick one. As a healer (Holy, Discipline or
    Restoration talents, or the healer role in a group) the layout turns
    `Healer` within a second or two, with a chat line; respec or take the
    damage role: `Damage`. If nothing happens, send
    `/run local l=C_EditMode.GetLayouts() print(l.activeLayout, #l.layouts, l.layouts[1] and l.layouts[1].layoutName)`.
37. **Quest items**: carry a quest item you can use (right-click to use).
    Out of combat away from a city, hold G and flick far east: the
    bag with it opens and the item pulses gold. Open your bags with B: it
    pulses too. Without such an item the segment is empty.

**Stage 17: cursor readout closer, swing timer, sleeping bag**

38. **Swing ring**: new files, so restart the client first. In combat a
    faint thin circle sits just outside the cast ring all the time. Melee
    a mob: a white ring fills around it from one swing to the next. As a
    hunter, Auto Shot fills it orange. If it never fills, send
    `/run print(C_SwingTimer and "yes" or "no")`.
39. **Closer, bigger icons**: in combat, the big cooldowns (a row to the
    right), tracked buffs and totems (upper right), boss rows (upper
    left), debuffs (left) and the pet (below) sit right against the swing
    ring, about twice as big as before. Holding G covers them. If they
    overlap each other, say which ones; the places are in
    `PadKeys_Readout/Config.lua`.
40. **Sleeping bag**: on a character below the level cap carrying the
    sleeping bag, out of combat: the buff bar always shows its icon, red
    while the buff is missing (click it to use the bag), with the time
    left on the bottom right and the stacks on the top right once it is
    on; yellow under 5 minutes. If nothing shows, send the line under
    `watch` in `PadKeys_Combat/Config.lua` with the buff on.
41. **Racials at the mouse**: put your race's spells on any action bar
    (a hidden one is fine), target a mob: they show first in the row
    right of the pointer, before any other big cooldown, even one you
    have never used. Use one: it goes, and pops back when it is ready.
    If one never shows, send
    `/run print(C_Spell.GetSpellSubtext(C_Spell.GetSpellIDForSpellIdentifier("NAME")))`
    with its name.
42. **Rapid Fire on hold**: as a hunter, use Rapid Fire, then press it
    again while its buff runs: its icon flashes above the pointer (no time on
    it), and the PadKeys bar shows it see-through. Once the buff ends the
    countdown appears as usual, and pressing it then flashes with the
    time. If nothing flashes during the buff, send
    `/run local c=C_ActionBar.GetActionCooldown(SLOT) print(c.isEnabled, c.isActive)`
    with its action slot.
43. **Buff bar click, no ammo for casters**: as a shaman without
    Lightning Shield, out of combat: click its icon on the buff bar, it
    casts and the icon goes. If nothing casts, hover it and send
    `/run local b=GetMouseFoci()[1] print(b:GetName(), b:GetAttribute("type"), b:GetAttribute("spell"), GetCVar("ActionButtonUseKeyDown"))`.
    No ammo icon shows on a shaman, mage, priest, warlock, druid or
    paladin; a hunter with under 200 arrows still sees one.
44. **No bars while resting**: walk into an inn or a city: the PadKeys
    bar and the totem bar fade out; hover where they are and they come
    back; walk out and they fade in. If one stays, send
    `/run print(IsResting(), PadKeysBar:GetAlpha(), MultiCastActionBarFrame and MultiCastActionBarFrame:GetAlpha())`.
45. **Smaller readout**: target a mob with a big cooldown ready, a
    tracked buff on and a debuff on you: the icons at the mouse are about
    two thirds of their old size, still just outside the swing ring, the
    totems just above the tracked buffs. If two groups overlap, say
    which.
46. **Campfire**: out of combat in the wild, with Basic Campfire known:
    a red campfire icon on the buff bar; click it (with Simple Wood and
    Flint and Tinder) and stand by the fire: it turns grey. If it stays
    red by the fire, send the `watch` line in
    `PadKeys_Combat/Config.lua` with the buff on.
47. **Well Fed timer**: eat buff food, out of combat: the buff bar shows
    Well Fed's icon with its time left (e.g. 14m), yellow under 5
    minutes. Once it runs out, the food in your bags shows red instead.
48. **Not ready, without the error**: as a dwarf, use Stoneform, then
    press it again: its icon flashes above the pointer with the time left. A
    ready key and the global cooldown flash nothing. As a hunter, Rapid
    Fire pressed again during its buff flashes without a time. If a key
    on cooldown flashes nothing, send
    `/run local c=C_ActionBar.GetActionCooldown(SLOT) print(c.isActive, c.isEnabled, c.isOnGCD)`
    with its action slot.
49. **No radial title**: hold G, Shift+G, Ctrl+G: no name above the
    wheel, the page dots are still there. With `radial.title = true`:
    hold G out of combat: the title reads
    "More actions · Action Bar 7"; target an enemy: "Actions · Action Bar
    6"; Cmd+G: "Even more actions · Action Bar 8". The town page,
    markers and main menu keep their plain titles.
50. **Well Fed bonus**: with Well Fed on, hover its icon on the buff bar:
    under its name and time, its stat or damage bonus (e.g. "Your
    Agility is increased by 10."), without the experience sentence. If
    only the name shows, hover again a second later; if the icon is gone
    with the buff on, send
    `/run for i=1,40 do local a=C_UnitAuras.GetAuraDataByIndex("player",i) if a and a.name:find("Fed") then local t=C_TooltipInfo.GetUnitBuffByAuraInstanceID("player",a.auraInstanceID) print(a.spellId,t and t.lines[2] and t.lines[2].leftText) end end`.
51. **Readout on the small rings**: target a mob with a big cooldown
    ready and a totem down: every group sits right outside the swing
    ring, about 40 px from the pointer. With no tracked buff on, the
    totems sit at the ring's upper right; when a tracked buff shows they
    move to its right, on the same line. If two groups overlap, say
    which.
52. **Potion at 60%, on cooldown too**: in combat, drop under 60%
    health: the healing potion shows lower right of the mouse. Drink it,
    stay under 60%: it stays, greyed with a dark swipe. With the potion
    also on an action bar (a hidden one), the seconds left show on it in
    combat; without, only out of combat. At full health, take a crit: the
    potion stays unlit (the healthstone lights for 3 seconds).
53. **Only worn items in the big cooldowns**: with potions and a bag
    item with a cooldown (sleeping bag) on an action bar, target an enemy
    out of combat at full health and mana: only Stoneform (and other big
    cooldowns) show right of the mouse, no potion or bag item. A worn
    trinket with a use still does.
54. **Camp Benefits**: with Camp Benefits on, out of combat: the buff
    bar shows its icon with the time left; hover it: under its name and
    time, the benefits it gives now, as its own tooltip lists them. If
    nothing shows with the buff on, send
    `/run for i=1,40 do local a=C_UnitAuras.GetAuraDataByIndex("player",i) if a and a.name:find("Camp") then print(a.name,a.spellId,a.duration) end end`.
55. **Party frames outside cities**: in a party, out of combat in the
    wild with everyone at full health: the party frames show. Walk into
    a city: they fade out, and come back in combat or while someone's
    health changes (fills back up after a fight).
56. **Mend Pet and dead mobs**: as a hunter, let your pet drop under
    35%, Mend Pet it back to full: the Mend Pet slice at the mouse goes
    once it is above 35%, also while Mend Pet still heals. Kill a mob and
    keep it targeted, out of combat: the big cooldowns right of the
    mouse go.
57. **Pet health on the buff bar**: as a hunter out of combat in the
    wild, with your pet under full health: a yellow Mend Pet icon with
    its health (e.g. 62%); click it: Mend Pet casts on the pet, and the
    icon goes at full health. Not in an inn or a city.
58. **Aspect of the Hawk missing**: as a hunter out of combat without
    the hawk: a red Aspect of the Hawk icon on the buff bar; click it:
    it casts, the icon goes. In combat, cast Aspect of the Cheetah: a
    red-framed hawk icon shows just above the mouse; cast the hawk: it
    goes.
    **Seal missing**: as a paladin in combat, cast a seal and then
    Judgement: a red-framed icon of that seal shows above the mouse; cast
    a seal: it goes. Without Judgement it shows again 30 s after the seal.
59. **Ammo always on the bar**: as a hunter out of combat with arrows in
    the ammo slot: the buff bar shows them with their count next to
    durability and bag space, grey over 200, yellow under. If it never
    shows, send
    `/run local id=GetInventoryItemID("player",0) print(id, id and select(4,C_Item.GetItemInfoInstant(id)))`.
    With a quiver on, the bag space count leaves its empty slots out.
61. **No accidental res**: die, get a resurrect offer: the cursor
    doesn't start, and Space (jump) or F does nothing to the popup; click
    Accept yourself. Delete an item: the popup still takes the cursor on
    its text field.
62. **Newest quest on top**: accept a quest: it shows first in the quest
    tracker, the others below in their old order. If it lands elsewhere,
    or the tracker flickers or errors, say what you see;
    `quest.newest_first = false` in `PadKeys_Cursor/Config.lua` turns it
    off.
63. **Mend Pet pulses red**: as a hunter in combat, let your pet drop
    under 35% (or take a crit): the Mend Pet icon shows with a pulsing
    red frame. The pet's portrait shows lower left of the mouse from 60%
    down (test 31). Heal it above 35%: the Mend Pet frame goes.
64. **Progressed quest on top**: loot a quest item for a quest lower in
    the tracker (or untracked): the tracker flashes with that quest
    first. If the tracker flickers on every update or errors, say what
    you see; `quest.progress_first = false` turns it off.
65. **Recently Bandaged**: use a bandage out of combat: no Recently
    Bandaged icon among the debuffs at the mouse. Press the bandage
    again: the debuff's icon flashes above the pointer with about a minute
    left. Wait it out and press again: you bandage, nothing flashes. Do
    the same in combat: the flash works; if the debuff icon shows at the
    mouse there, it should go once combat ends.
66. **Eating timer**: out of combat, eat and drink: the buff bar shows
    an Eating and a Drinking icon with the seconds left, in grey, also
    in an inn. Stand up or get full: they go. If nothing shows, send
    `/run for i=1,40 do local a=C_UnitAuras.GetAuraDataByIndex("player",i,"HELPFUL") if a then print(a.name, a.duration) end end`.
67. **Consumables by role**: with Consumabuddy loaded and both an Elixir
    of the Mongoose and a Greater Cleric's Elixir (or Sage's Tea) in your
    bags, out of combat: with the healer role (`role = "healer"`) only the
    healing one is on the buff bar; with `role = "auto"`, no group role
    and Enhancement talents only the Mongoose. Each matches Consumabuddy's
    list for that spec. If an item is missing that you expect, send its
    name.
    Stones and Troll's Blood (needs Consumabuddy's update): as a warrior
    with a sword and no weapon buff, carry a sharpening stone, a
    weightstone and a Troll's Blood Elixir. Out of combat the stone and the
    elixir show, not the weightstone; click the stone: it goes on the sword.
    Best oil you carry: as an Enhancement shaman with a bare weapon and
    only a Minor Wizard Oil, out of combat: the oil shows. Add a
    weightstone that fits the weapon: only the weightstone shows. If the
    oil doesn't show, send the `/pkstones` lines.
    Scrolls you carry: as a warrior away from a city, out of combat, carry a Scroll of
    Stamina and a Scroll of Stamina II (at level 20 or more) and a Scroll
    of Agility: Stamina II and Agility show, not Stamina I. Read Stamina
    II: it goes, Stamina I does not come back. As a non-mage, a familiar
    scroll never shows. If a scroll doesn't show, send the `/pkstones`
    lines (score nil: not for you).

68. **Cmd+G outer ring (totems)**: as a shaman, put Windfury in
    Action Bar 8 slot 8 and Grace of Air in slot 9. Hold Cmd+G: Windfury
    shows south-east, Grace of Air smaller just outside it. Flick
    south-east a little and release: Windfury; flick further: Grace of
    Air. Flick far north (no outer icon there): the north icon still
    casts. Both work in combat. If the outer ring doesn't show, send
    `/run print(PadKeysRing:GetAttribute("third-outer"), PadKeysRing:GetAttribute("*action-thirdo8"))`.

69. **Totems placed by themselves**: as a shaman, log in: chat says
    "PadKeys: placed ..." for each totem that moved, and Cmd+G shows Magma
    east, Searing north-east and so on; Ctrl+Q casts Earthbind. Drag
    another spell onto Bar 8 slot 1 and `/reload`: Magma is back. Learn a
    new rank: it replaces the old one on its slot. A totem missing from
    its slot that you know: send
    `/run local i=C_Spell.GetSpellInfo("Magma Totem") print(i and i.spellID, i and C_SpellBook.IsSpellKnown(i.spellID), GetActionInfo(169))`.
70. **Quests untracked again**: accept a quest: the tracker flashes with
    it on top, and 5 seconds later it is gone from the tracker. Kill a mob
    for it: it is back on top; kill nothing for 30 seconds and it goes
    again. Shift-click a quest in the quest log, progress it, wait 30
    seconds: it stays. If a quest stays or goes at the wrong time, send
    `/run for _,w in ipairs(QUEST_WATCH_LIST) do print(w.id, w.timer) end`.
71. **Misses at the mouse**: attack a mob several levels above you until
    a swing misses or a spell is resisted: "Miss" or "Resist" shows above
    the rings at the mouse, under where the ready flash shows, and fades.
    The rings, the ready flash and the not-ready flash are centred on
    the G wheel. Hold G and move over its
    icons: the slice under the pointer lights, and releasing G without
    moving picks nothing.
72. **Welcoming Campfire**: rest at a Welcoming Campfire: the buff bar
    shows its icon with 1m, then 59s counting down to 0. If nothing shows
    with the buff on, send the Camp Benefits line above (step 54).
73. **No arrow over the world**: after a full client restart, move the
    mouse over open ground, a mob and an NPC: no arrow, only the rings;
    the mob's tooltip still shows and a click still targets it. Pick
    up an item or cast a ground
    spell (Flare, Blizzard): the arrow is back until you place it. If the
    arrow flickers, check `/run print(C_CVar.GetCVar("HardwareCursor"))`
    is 0. If it never hides, send
    `/run print(SetCursor("Interface\\WorldMap\\Talador\\Gulrok4"), GetMouseFoci()[1])`.
74. **One ring**: out of combat with no cast, a faint grey ring sits at
    the hidden arrow's tip. Melee a mob: the swing fills white in that
    same ring, no second ring outside it. Cast a spell with a cast time
    while swinging: the blue fill draws over the white one; after the
    cast the white swing shows again.
75. **No arrow over windows**: open a crafting window and your bags:
    no arrow, only the ring; click a recipe and a bag item with the
    ring's centre: each one is picked. Pick up an item: the arrow shows
    while you hold it.
76. **Crits and misses only**: attack a mob: plain white and yellow hits
    no longer show beside its nameplate; crits (red) and misses do,
    above the right end of its health bar. As a hunter, use
    Intimidation: the stun icon right of the health bar stays visible
    while crits and misses show. If they still cover it, raise `y` in
    `combattext.target`.
77. **Auction Max**: on the auction house's sell tab, click a stack of
    20 from your bags into the slot: the cursor lands on Max. Press F:
    the quantity is 20 and the cursor is on Create Auction; Cmd+F posts.
    Put up a single item: Max is greyed out, so the cursor lands on
    Create Auction.
78. **Countdown over the key label**: use a spell with a long cooldown
    on the PadKeys bar: its seconds show whole in the middle, over the
    key label's box where they meet.
79. **Combat text, hawk and misses**: as a hunter with your hawk out,
    attack a mob: the hawk's crits no longer show at the nameplate, your
    Auto Shot and spell crits do. Misses, dodges and parries show there
    as a word; nothing shows above the rings at the mouse.
80. **Health and mana arcs**: after a fight, a red arc south-east of the
    pointer (towards the food) and a blue one south-west (towards the drink),
    each with its percent outside, at 60% or less. Eat and drink: they
    fill counter-clockwise, the percent counts up, and each goes above
    60%. Fight with no potions in your bags and drop under 60%: both
    arcs show in combat too. On a warrior or rogue no blue arc.
81. **Pointer dot and swing hairline**: new textures, so restart the
    client first. Over open ground a small solid white dot is the
    pointer. Open your bags and move over them: the dot stays on top,
    and a click lands on the item under it. Cast a spell: the ring
    around it fills blue, with a faint track, and the spell's round icon
    replaces the dot until the cast ends (also when it's interrupted).
    Channel one: the same. Melee a mob: a thin
    white line just outside the cast ring fills from swing to swing;
    cast between swings and both fill at once. As a hunter, Auto Shot
    fills it orange. If the dot or hairline never shows, check that
    `PadKeys_Readout/Media/Dot.tga` and `Hair.tga` are there.
82. **Dead**: die: no health or mana arc at the mouse. Release: as a
    ghost no Ghost debuff icon and no arcs. Resurrect: the arcs are back
    below 60%.
83. **Range on the swing hairline**: as a hunter, target a mob 30 yd
    away: the hairline's track is orange. Walk in: it goes at about 8 yd
    (dead zone) and turns white in melee reach. Walk out past 35 yd: it
    goes. Same in combat. On a warrior with a bow: white in melee, orange
    at range. If it never shows, send
    `/run print(C_Spell.IsSpellInRange("Auto Shot","target"), C_Spell.IsSpellInRange("Raptor Strike","target"))`.
84. **Elune's Light at the mouse**: as a Night Elf, cast Elune's Light,
    in and out of combat: its icon shows above right of the pointer,
    after any tracked buffs and totems, draining over 15 s with the
    seconds on it. Die with it up: it goes. If it never shows, send
    `/run print(C_Spell.GetSpellName(SPELLID))` with the spell ID from its
    tooltip (or the name your client shows).
    Same for Lightning Mastery as a shaman: 15 s after the cast. And
    Bestial Wrath as a hunter: 18 s after the cast.
85. **Thorns on the buff bar**: as a druid who knows Thorns, out of
    combat and not resting, without Thorns: a red Thorns icon on the buff
    bar. Click it: your highest rank goes on you and the icon goes. Under
    5 minutes left: yellow with the time.
86. **Any Well Fed food**: as a druid with only Stamina food (Herb
    Baked Egg, Kaldorei Spider Kabob) in your bags, out of combat, away
    from a city, without Well Fed: one of them shows red on the buff
    bar. Click it: you eat. Carry a food Consumabuddy lists for you
    too: only that one shows.
87. **Info dims while busy**: in combat with tracked buffs, debuffs and
    a ready big cooldown at the mouse, sweep the mouse: debuffs and the
    cooldown all but vanish (5%); hold still: back to full after half a
    second. Cast a 2 s spell with the mouse still: dimmed until the cast
    ends, then back. The tracked buffs, a timed own buff (Lightning
    Mastery), pointer dot, cast ring and lit G wheel icons stay full
    throughout; totems beside it dim. Open Edit Mode: nothing dims. If
    tracked buffs dim, or debuffs never dim or stay dim, send
    `/run print(BuffIconCooldownViewer:GetAlpha(), DebuffFrame:GetAlpha())`.
88. **Seal running out**: as a paladin in combat, cast a seal and wait:
    25 s later its icon shows above the mouse with a pulsing amber frame,
    and the info around it dims; at 30 s the frame turns red (missing).
    Cast a seal: it goes and the info comes back.
89. **Oil, not imbue, off Enhancement**: as a shaman with most talent
    points in Elemental or Restoration, a bare main hand and a wizard or
    mana oil in your bags, out of combat: the oil shows on the buff bar,
    no imbue icon. Respec to Enhancement: the imbue shows again. If the
    imbue still shows, send `/run print(PadKeys.talent_tree())`.
90. **Oil beside Windfury**: as an Enhancement shaman with Windfury on
    the main hand and an oil or stone for you in your bags, out of combat:
    the oil still shows, and using it keeps Windfury. Oil on, Windfury
    off: the imbue shows. If one hides the other, send
    `/run for _,e in pairs(C_Item.GetWeaponEnchantInfo(0)) do print(e.enchantType, e.timeLeft) end`.
91. **No Fire Nova flash while casting**: as a shaman with a fire totem
    down and Fire Nova ready, spam Lightning Bolt on a mob: Fire Nova
    never flashes. Cast Fire Nova, keep casting bolts: it flashes once,
    when its cooldown ends. If it still flashes with the bolts, send
    `/run local c=C_ActionBar.GetActionCooldown(SLOT) print(c.isActive, c.isOnGCD, C_ActionBar.IsUsableAction(SLOT))`
    with Fire Nova's action slot, run during a bolt.
92. **Keys saved per spec**: as an Elemental shaman, rebind a PadKeys
    key in Key Bindings (e.g. Cmd+R to another action), then
    `/padkeys save`: chat lists the key and says "saved as your Shaman
    Elemental layout". `/reload`: the key keeps your binding. Move most
    points into Enhancement: chat says the keys were set, the key is back
    to `Config.lua`'s. Back to Elemental: your binding returns.
    `/padkeys reset`: back to `Config.lua`. If a step fails, send
    `/run print(PadKeys.talent_tree(), GetBindingAction("META-R"))`.
93. **Placed spells saved per spec**: as an Elemental shaman, swap
    Earthbind (Bar 4 slot 1, Ctrl+Q) with another spell, then
    `/padkeys save`: chat lists "Bar 4 slot 1: ... (was Earthbind
    Totem)". `/reload`: no "placed Earthbind Totem" line, your spell
    stays. `/padkeys reset`: Earthbind goes back on slot 1. If it is
    placed back anyway, send
    `/run print(PadKeys.spec(), GetActionInfo(25))`.
94. **No lit Hearthstone**: put the Hearthstone on Action Bar 6 slot 7
    (south) and get hit hard, or drop under 50% health with no pet out:
    no red frame at the mouse. A spell there still lights. If the
    Hearthstone still flashes, send
    `/run print(GetActionInfo(151))`.
95. **Shield charges**: as a shaman, cast Lightning Shield and get hit
    once, then leave combat: the Shield icon shows on the buff bar, yellow,
    its charges left on the top right. Click it: the shield is full again
    and the icon goes. Same with Water Shield (click casts Water Shield).
    If Water Shield shows as missing while on, send
    `/run for i=1,40 do local a=C_UnitAuras.GetAuraDataByIndex("player",i,"HELPFUL") if a and a.name:find("Shield") then print(a.name, a.spellId, a.applications) end end`.
96. **Out of range at the mouse**: as a shaman, target a mob and walk
    away: past 30 yards the dot at the mouse turns red, and back in range
    it is white again. Target a friend past 40 yards: red (Healing Wave).
    No target: white. If it never turns red, send
    `/run print(C_Spell.IsSpellInRange(403, "target"))` while far away.
97. **Lightning Bolt pointer**: as an Elemental shaman (most points in
    Elemental), the pointer is Lightning Bolt's round icon, not the dot.
    Target a mob past 30 yards: the icon goes grey; back in range it is
    in colour. Respec to Enhancement: the white dot is back (red out of
    range). If the dot stays as Elemental, send
    `/run print(PadKeys.talent_tree())`.
98. **Last cast as the pointer** (with `pointer_icon_default = "last"`): as a druid in caster form, /reload:
    the white dot. Cast Moonfire on a mob: Moonfire's round icon is the
    pointer; walk past 30 yards: grey; back in: colour. Cast Thorns: still
    Moonfire. Shift to bear: the dot. Maul: still the dot (melee). Back to
    caster form: the dot until the next Moonfire or Wrath. If the dot
    stays after Moonfire, send
    `/run local i=C_Spell.GetSpellInfo(8921) print(i.maxRange, C_Spell.IsSpellHarmful(8921))`.
99. **Buff text**: put a buff on yourself that stacks or runs out
    (Rejuvenation, a weapon poison): its timer and stack count on the
    tracked buffs at the pointer are twice their old size with a black
    outline, readable on a bright green icon. Blizzard's buff frame keeps
    its own text. Too big: lower `buff_text_scale` in
    `PadKeys_Cooldowns/Config.lua`.
100. **Tracked buffs close up**: track three buffs in the Cooldown
    Manager and have the first and third on you: they sit side by side,
    no gap. The middle one goes on: it shows between them. One runs out
    in combat: the others close up at once. Edit Mode or the Cooldown
    Manager's options open: every slot shows, in Blizzard's order.
101. **Same buff text**: as a Night Elf with a tracked buff (any spell
    in the Cooldown Manager's Tracked Buffs) that has shown once since
    login, cast Elune's Light: its seconds at the pointer are as big as
    the tracked buff's. Too big or small for you: `buff_text_scale` in
    `PadKeys_Cooldowns/Config.lua` sets both. Still small: send
    `/run local i=BuffIconCooldownViewer:GetChildren() print(i and select(2,i:GetCooldownFrame():GetCountdownFontString():GetFont()), i and i:GetEffectiveScale())`.
102. **Own buffs only**: track Renew. Renew yourself: its icon shows.
    Target a friend and Renew them, not yourself: no Renew icon, and the
    other tracked buffs close up. Renew yourself too: it shows again.
122. **Tracked buffs close up**: get two tracked buffs, then let the
    first one end: the other moves left into its place, no gap. Cast a
    third: it joins right of the last one in the Cooldown Manager's
    order. Nothing flickers or dances. Renew or Power Word: Shield on a
    party member: no icon and no glow at the mouse.
121. **Cooldowns through a wand or a cast**: use Inner Focus or Eureka,
    then cast spells and wand while it cools down: no ready flash and no
    ready big cooldown icon for it until its cooldown really ends.
120. **Golden glow** (new file: restart the client once): cast a buff you
    track in the Cooldown Manager (Power Word: Shield): its icon at the
    mouse opens with Blizzard's golden proc burst, then shines until the
    buff ends.
    A timed own buff (Lightning Mastery, Elune's Light): the same as you
    cast it. No glows right after a loading screen.
119. **Crit numbers only**: fight a mob at full health: ordinary hits
    give no number at the mouse, only the white loss trail on the
    health arc; a crit shows its number in red lower right of the mouse,
    at full strength.
118. **Mana in form**: as a druid, go bear or cat and pull a mob: the
    rage or energy ring and, outside it, the blue mana arc south-west,
    all fight. After the fight, still in form: the mana arc stays while
    mana is 80% or less. Caster form: the ring is mana, no arc.
117. **Health in combat**: pull a mob at full health: no health arc
    until it hits you, then the red arc south-east of the mouse; 5 s
    after its last hit it goes. As a tank (bear, Righteous Fury, tank
    role): all fight.
116. **Loss trail**: fight a mob. Each hit: the
    stretch of the health arc it took flashes white for a moment, then
    fades; several quick hits make one longer trail. Move the mouse: the
    arc dims, the trail doesn't. Drink or get healed: the arc grows, no
    white. Off: Options > AddOns > PadKeys, Readout box, "Loss trail".
115. **Wand keeps the icons**: wand a mob in combat. The ready big
    cooldowns right of the mouse stay put between shots (no vanish and
    pop back), the PadKeys bar doesn't dim each shot, and nothing flashes
    ready. Use a big cooldown while wanding: its icon goes within 1.5 s.
114. **Wand doesn't dim**: as a priest, mage or warlock with a wand, hold
    the mouse still and wand a mob in combat: totems, big cooldowns and
    debuffs at the mouse stay up through every shot. Cast a spell: they
    dim, and come back half a second after it. A hunter's Auto Shot: the
    same. Still dims: type `/padkeys why` and wand again; chat names
    each reason the info dims (the mouse moves, a warning, a heavy hit,
    a cast). `/padkeys why` again stops it.
126. **Hand changes stay**: as any class, drag a spell onto Action Bar 6
    slot 2 (the trinket slot) and a macro onto Bar 7 slot 2 (food), and
    clear Bar 6 slot 5 (bandage). Chat says "kept your Bar 6 slot 2 ..."
    for each. Loot an item, learn a spell, `/reload`, relog: all three
    stay. Loot a better healing potion: Bar 6 slot 8 still swaps to it
    (untouched slots follow your bags). `/padkeys reset`: the trinket,
    food and bandage come back. Something undone anyway: send the chat
    line "PadKeys: placed ..." that came with it.
125. **Potions at the mouse once**: in combat with a healing and a mana
    potion, drop under 35% health and 25% mana: one healing potion
    lower right and one mana potion lower left at the mouse, not two
    each. Both on cooldown: still one each, with the seconds.
124. **One ring on G, Cmd+G yours**: `/reload`. Hold G out of combat:
    one ring only (food, Hearthstone, drink, tracking), no drink or
    Hearthstone a second time further out. As a shaman: Astral Recall
    south-west. In combat: one ring too. As any class but a shaman, drag
    your own buffs onto Action Bar 8 slots 1-8, relog: they stay, and
    chat names nothing on Bar 8. As a shaman the totems still place.
123. **G holds items**: log in with a healing potion, bandages and a
    trinket on. Chat says "placed ..." with them on Bar 6; the class
    spells that were there are gone. Pull a mob: G shows the trinket
    north-east, the bandage west, the potion south-east; at 35% health
    the potion is lit. Out of combat with no target: food north-east,
    Hearthstone north, drink north-west, tracking west. Use up the last
    potion, leave combat: the slot empties.
112. **Settings beside the sketch**: Esc > Options > AddOns > PadKeys:
    one page, the screen sketch, no pages under PadKeys on the left.
    Click the Bar box (bottom middle): a panel opens left or right of it
    with the Bar settings, kept inside the window. Untick "Macro names on
    buttons": the names go at once. Drag Scale: the number follows; press
    Reload UI: the bar has the new scale. Defaults, Reload UI: back. A
    setting with choices (Ready > place): click steps to the next,
    right-click back. Readout > Lists > Edit: the list editor opens as
    before. Click the Readout box: the preview box shows right of the
    options window; click the empty screen: panel and preview go. An
    addon that is off: its box is dimmed and opens nothing. Lua error or
    a panel off screen: send `/run print(PadKeys.overview_frame:GetSize())`.
103. **In-game options**: Esc > Options > AddOns > PadKeys > Readout.
    Untick Swing timer: the hairline goes at once. Tick it: it is back.
    Same for the cast ring, health and mana, big cooldowns, totems,
    missing buff, pet, boss abilities and target's cast. Move the Cast
    ring size slider, press Reload UI: the ring has the new size, also
    after a relog. Press Blizzard's Defaults on the page, then Reload UI:
    all as in `Config.lua`. A part off at login and ticked: chat says to
    reload. Lua error on opening the page: send it (PadKeys_Debug).
111. **Battle Shout missing**: as a warrior without Battle Shout, pull
    a mob: a red Battle Shout icon just above the pointer, and the info
    at the mouse dims. Shout: gone. Shout out of combat, wait until
    about 1 min 55 s have passed, then fight: its frame pulses amber,
    then turns red as it runs out. Out of combat: nothing.
110. **Auction buy**: at the auction house search `linen`, press F on
    Linen Cloth. A stackable good: the caret is in the quantity box with
    1 selected; type 5, Enter: the cursor is on Buy. F: Blizzard's
    dialog opens and the cursor lands on Buy Now once the price shows;
    F buys 5, the cursor is back on the quantity box. Again with Cmd+F
    while typing: the dialog opens straight away. A gear item instead:
    the cursor lands on the cheapest auction; F picks it, the cursor is
    on Buyout; F asks to confirm, the cursor is on Accept; F buys.
109. **Enemy's target on its nameplate**: after a client restart (new
    file), with enemy nameplates on, send your pet at a mob: a small grey
    name, your pet's, at the bottom right of the mob's health bar. Pull
    it onto you: your name. Out of combat and untargeting: gone. Untick
    "Enemy's target under its nameplate" on the Combat text page, Reload
    UI: gone.
108. **Debuffs while casting**: with a debuff on you, cast a long spell
    with the mouse still: the debuffs stay; totems and the big cooldowns
    dim. Move the mouse: the debuffs dim too. Tick "Debuffs dim while
    casting" on the Readout page: they dim on the next cast.
107. **Power ring**: as a warrior, hit a mob: a thin red ring between
    the swing hairline and the health arc fills clockwise from the top as
    rage builds. Leave combat: it stays while rage decays, gone at 0. As
    a rogue: yellow, gone out of combat once energy is full. A druid in
    Cat Form: yellow; caster form: blue, and no mana arc lower left. A
    mage out of combat at full mana: nothing; drink after a fight: the
    blue ring until 60%. Untick Power ring on the Readout page: gone at
    once; the preview box shows it at 70%.
106. **List editor**: Readout page > Lists > Big cooldowns never shown >
    Edit: a window with one name per line (Hearthstone, ..., Bash).
    Delete Bash, Save, Reload UI: Bash shows as a big cooldown again.
    Edit again: Default, Save, Reload UI: gone again. As a shaman, Your
    class > Spell icon as the pointer: `1 = 403  -- Lightning Bolt`.
    Missing buff without a `spell` line: Save says it needs one. Esc
    closes the window.
105. **Readout preview**: open the Readout page: a dark box right of the
    options window shows the ring half full, the swing hairline, health
    and mana at 70% and grey icons where the rows go. Drag Pointer dot
    size: the dot in the box grows at once. Untick Big cooldowns: their
    icons go from the box. Another page: the box goes. It doesn't show:
    send `/run print(SettingsPanel:GetCurrentCategory():GetName())` with
    the Readout page open.
104. **Options for every addon**: after a client restart (new files),
    Options > AddOns > PadKeys lists a page per loaded addon (Bar,
    Combat, Combat text, Combo points, Cooldown Manager, Cursor, Fading
    bars, Look, Not ready flash, Portrait, Radials, Ready flash,
    Targeting, Totem bar, Auras). Untick Combat banner, enter combat: no
    banner, no reload. Untick Buff bar, press Reload UI: the buff bar is
    gone. Defaults, Reload UI: back.

Known risks:
- The buff reminder reads auras by name out of combat. If a list stays
  empty with a buff missing, `/dump C_UnitAuras.GetAuraDataByIndex("player", 1)`
  and send what you see. If turning on consolidation in combat causes
  errors, set `consolidate_in_combat = false`.
- SpellActivationOverlay only lights up buttons that are shown. Edit Mode
  hides the bar, not its buttons, so it should still light them up; if
  procs never glow with the bars hidden, set the bars to "Always" to
  check, and send what you see.
- PadKeys_Bar checks range from Blizzard's range events. If the key label
  never turns grey out of range, the hidden bars may have stopped range
  checks; send what you see.
- The radial reads its entries from Blizzard's `GamepadRadial` frame. If
  Blizzard changes that table, or an entry's action only works in gamepad
  mode (like Buffs, which PadKeys hooks), send what you see.
- Tooltips while the cursor moves come from calling Blizzard's own OnEnter
  handlers. If that causes "action blocked" errors, set `tooltips = false`
  under `cursor` in `PadKeys_Cursor/Config.lua`.
- The cursor finds windows from `UIPanelWindows`, `UISpecialFrames` and a
  short list of names. A window it misses can be added to `EXTRA_ROOTS` in
  `PadKeys_Cursor/Cursor.lua`.
- Long scroll lists aren't scrolled by the cursor yet; use the mouse wheel.
- PadKeys_NotReady flashes keys from their cooldown state before the
  press, not from an error. If a key flashes on a good press (just as its
  cooldown ended), or an item on cooldown never flashes, send what you
  see.

## Related branch

`feat/padkeys-custom-rings` adds our own secure rings on top of this
(to become a sixth addon, PadKeys_Rings):
a Utility ring (Hearthstone, macros, your own spells and items). Blizzard has no ring
for your own spells and items, so those need our code.

## Terms of service

PadKeys.zip also carries SpellActivationOverlay unchanged, under its MIT
licence; the rest of this section is about PadKeys.

It only uses Blizzard's public UI API. Every key press does one thing, and
nothing runs on its own, reads game memory or automates play. Keys that
pick a unit in combat (the tank key, group cycling, raid picking) decide
from macro conditions and from choices made out of combat, never from
combat information a macro couldn't use. That's in
line with Blizzard's UI Add-On Development Policy.
