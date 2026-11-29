-- The ring: one secure button with six pages, picked by the key that
-- opens it (Config.lua):
--
-- * main (G): one of the pages below, picked by a macro condition
--   (main_pick: Action Bar 6 in combat, the town page while resting,
--   Action Bar 7 otherwise), with the consumables (items) as a second,
--   outer ring (main_outer; not on the town page): flick further to pick
--   from it;
-- * actions: Action Bar 6, slots 1-8 (drag spells, items, macros there);
-- * extra: Action Bar 7, slots 1-8, the same way;
-- * third (Cmd+G): Action Bar 8, slots 1-8, the same way, with slots 9-12
--   as small icons on an outer ring in the directions third_outer gives
--   (a shaman's totems: Strength of Earth inside, Stoneskin outside it); flick
--   further to pick one, and where no outer icon is, the inner one runs;
-- * markers (Shift+G): target markers, sent as /tm macros;
-- * menu (Ctrl+G): Blizzard's main-menu entries (Menu.lua), several pages
--   turned with the mouse wheel while it is open;
-- * items: consumables from your bags (Items.lua), one set in combat
--   and another out of it, picked by a macro condition; G's outer ring,
--   or a page of its own on any key bound to it;
-- * town: town errands (Town.lua), fixed entries: Consumabuddy, minimap
--   town tracking, professions.
--
-- Everything runs through the secure button, so it works in combat and
-- nothing it opens is tainted. The pick happens in a restricted snippet: on
-- key down it notes the mouse position, on key up it turns the direction
-- into a segment (ns.pick_index's rule) and passes the click on as that
-- segment's button ("actions3", "menu2x5"), whose attributes say what to
-- do. The wheel (Wheel.lua) only shows the same pick; it never runs
-- anything.

local ns = PadKeys

BINDING_HEADER_PADKEYS_RADIAL = "PadKeys: radials"
_G["BINDING_NAME_CLICK PadKeysRing:main"] = "Action radial with consumables, combat or not (hold)"
_G["BINDING_NAME_CLICK PadKeysRing:actions"] = "Action radial, Action Bar 6 (hold)"
_G["BINDING_NAME_CLICK PadKeysRing:extra"] = "Second action radial, Action Bar 7 (hold)"
_G["BINDING_NAME_CLICK PadKeysRing:third"] = "Third action radial, Action Bar 8 (hold)"
_G["BINDING_NAME_CLICK PadKeysRing:markers"] = "Target marker radial (hold)"
_G["BINDING_NAME_CLICK PadKeysRing:menu"] = "Main menu radial (hold)"
_G["BINDING_NAME_CLICK PadKeysRing:items"] = "Consumables radial (hold)"

local TITLES = {
  actions = "Actions",
  extra = "More actions",
  third = "Even more actions",
  markers = "Target markers",
  menu = FRAME_LABEL_MAIN_MENU or MAINMENU_BUTTON,
  items = "Items",
  town = "Town",
}

-- Runs in the restricted environment: self = the ring button, owner = the
-- header (as large as the screen, so GetMousePosition always answers),
-- button = the page, down = key down or up. The
-- direction rule is ns.pick_index's. The main page (G) and the items
-- page pick their page or set on key down ("main-pick", "items-pick",
-- macro conditions such as "[combat] fight; rest"), so what shows on
-- press is what runs on release.
local ON_CLICK = [[
  local outer = false -- "items" (G's consumables), "third" (Bar 8, 9-12)
  if button == "main" then
    if down then
      main_page = SecureCmdOptionParse(self:GetAttribute("main-pick") or "") or ""
    end
    button = main_page or ""
    -- The town page is one ring: nothing to drink or eat in a city.
    outer = self:GetAttribute("main-outer") and button ~= "town" and "items" or false
  elseif button == "third" and self:GetAttribute("third-outer") then
    outer = "third"
  end
  if down then
    origin_x, origin_y = owner:GetMousePosition()
    if button == "items" or outer == "items" then
      items_set = SecureCmdOptionParse(self:GetAttribute("items-pick") or "") or ""
    end
    if button == "menu" then
      self:SetAttribute("menu-open", true)
      self:SetAttribute("menu-page", self:GetAttribute("menu-start"))
      for key in gmatch(self:GetAttribute("menu-prev-keys"), "[^,]+") do
        owner:SetBindingClick(true, key, "PadKeysRingPage", "previous")
      end
      for key in gmatch(self:GetAttribute("menu-next-keys"), "[^,]+") do
        owner:SetBindingClick(true, key, "PadKeysRingPage", "next")
      end
    end
    return false
  end
  if self:GetAttribute("menu-open") then
    self:SetAttribute("menu-open", false)
    owner:ClearBindings()
  end
  local x, y = owner:GetMousePosition()
  local ox, oy = origin_x, origin_y
  origin_x, origin_y = nil, nil
  if not (x and ox) then
    return false
  end
  local dx = (x - ox) * owner:GetWidth()
  local dy = (y - oy) * owner:GetHeight()
  local dead_zone = self:GetAttribute("dead-zone")
  if dx * dx + dy * dy < dead_zone * dead_zone then
    return false
  end
  local degrees = math.deg(math.atan2(dy, dx)) % 360
  local index = math.floor(degrees / 45 + 0.5) % 8 + 1
  local segment = button .. index
  local outer_from = self:GetAttribute("outer-from")
  if outer and outer_from and dx * dx + dy * dy >= outer_from * outer_from then
    if outer == "items" then
      segment = "items" .. (items_set or "") .. index
    elseif self:GetAttribute("*type-thirdo" .. index) then
      segment = "thirdo" .. index
    end
  elseif button == "menu" then
    segment = "menu" .. self:GetAttribute("menu-page") .. "x" .. index
  elseif button == "items" then
    segment = "items" .. (items_set or "") .. index
  end
  if not self:GetAttribute("*type-" .. segment) then
    return false
  end
  return segment
]]

local header = CreateFrame("Frame", "PadKeysRingHeader", UIParent,
                           "SecureHandlerBaseTemplate")
local button = CreateFrame("Button", "PadKeysRing", UIParent,
                           "SecureActionButtonTemplate")
button:RegisterForClicks("AnyDown", "AnyUp")
SecureHandlerWrapScript(button, "OnClick", header, ON_CLICK)

-- Menu paging: its own button, so a page turn is never a second click on
-- the ring while Ctrl+G still holds it down (paging through the ring
-- itself lost the pick on the turned-to pages). The open menu binds the
-- page keys to it; it only moves the ring's "menu-page".
local PAGE_CLICK = [[
  local ring = self:GetFrameRef("ring")
  if down and ring:GetAttribute("menu-open") then
    local count = ring:GetAttribute("menu-pages")
    local step = (button == "next") and 1 or -1
    local page = ring:GetAttribute("menu-page") + step
    ring:SetAttribute("menu-page", (page - 1) % count + 1)
  end
  return false
]]

local pager = CreateFrame("Button", "PadKeysRingPage", UIParent,
                          "SecureActionButtonTemplate")
pager:RegisterForClicks("AnyDown")
SecureHandlerSetFrameRef(pager, "ring", button)
SecureHandlerWrapScript(pager, "OnClick", header, PAGE_CLICK)

local wheel = ns.create_wheel("PadKeysRingRadial")

-- For Items.lua, which sets the items page's segments.
ns.ring_button = button

-- Blizzard's action bar that starts at each first slot, as Edit Mode
-- names it.
local BAR_NAMES = {
  [1] = "Action Bar 1", [61] = "Action Bar 2", [49] = "Action Bar 3",
  [25] = "Action Bar 4", [37] = "Action Bar 5", [145] = "Action Bar 6",
  [157] = "Action Bar 7", [169] = "Action Bar 8",
}

local function ring_config()
  return ns.config.radial.ring
end

-- The action bar a page shows, or nil for a page that isn't one.
local function bar_name(page)
  local config = ring_config()
  local first = ({ actions = config.first_slot, extra = config.extra_first_slot,
                   third = config.third_first_slot })[page]
  return first and (BAR_NAMES[first] or format("slots %d-%d", first, first + 11))
end

-- What each segment does, as attributes of its button name ("markers1").
-- The "*" matches any modifier, so Cmd or Shift still held on release
-- doesn't matter. A nil kind empties the segment.
local function set_macro(segment, macro)
  button:SetAttribute("*type-" .. segment, macro and "macro")
  button:SetAttribute("*macrotext-" .. segment, macro)
end

-- The modifier that opened the menu (Ctrl) is still held while paging, so
-- Q arrives as Ctrl+Q: bind each page key with every modifier too.
local MODIFIERS = { "", "CTRL-", "SHIFT-", "ALT-", "META-" }
local function with_modifiers(keys)
  local out = {}
  for _, key in ipairs(keys) do
    for _, modifier in ipairs(MODIFIERS) do
      out[#out + 1] = modifier .. key
    end
  end
  return out
end

local function setup()
  local config = ring_config()
  local menu = ns.config.radial.menu
  header:SetAllPoints(UIParent)
  button:SetAttribute("useOnKeyDown", false)
  button:SetAttribute("dead-zone", ns.config.radial.dead_zone)
  button:SetAttribute("main-pick", config.main_pick)
  button:SetAttribute("main-outer", config.main_outer and true or nil)
  button:SetAttribute("outer-from", ns.wheel_outer_from())
  local third_outer = config.third_outer or {}
  button:SetAttribute("third-outer", next(third_outer) and true or nil)
  for i = 1, ns.wheel_segments do
    button:SetAttribute("*type-actions" .. i, "action")
    button:SetAttribute("*action-actions" .. i, config.first_slot + i - 1)
    button:SetAttribute("*type-extra" .. i, "action")
    button:SetAttribute("*action-extra" .. i, config.extra_first_slot + i - 1)
    button:SetAttribute("*type-third" .. i, "action")
    button:SetAttribute("*action-third" .. i, config.third_first_slot + i - 1)
    local outer_slot = third_outer[i]
    button:SetAttribute("*type-thirdo" .. i, outer_slot and "action" or nil)
    button:SetAttribute("*action-thirdo" .. i,
                        outer_slot and config.third_first_slot + outer_slot - 1 or nil)
    local marker = config.markers[i]
    set_macro("markers" .. i, marker and format(config.marker_macro, marker))
    for page, names in ipairs(menu.pages) do
      set_macro("menu" .. page .. "x" .. i, names[i] and ns.menu_macro(names[i]))
    end
  end
  button:SetAttribute("menu-start", menu.start_page)
  button:SetAttribute("menu-pages", #menu.pages)
  button:SetAttribute("menu-prev-keys", table.concat(with_modifiers(menu.page_keys.previous), ","))
  button:SetAttribute("menu-next-keys", table.concat(with_modifiers(menu.page_keys.next), ","))
end

-- Wheel entries per page.

local ab = C_ActionBar

local function action_name(slot)
  local kind, id = GetActionInfo(slot)
  if kind == "spell" and id then
    return C_Spell.GetSpellName(id)
  elseif kind == "item" and id then
    return C_Item.GetItemNameByID(id)
  end
  return ab.GetActionText(slot)
end

-- Which ring slots are only on the global cooldown, so a cast doesn't dim
-- the whole page. Blizzard's isOnGCD flag is only right while handling
-- SPELL_UPDATE_COOLDOWN (as PadKeys_Bar found), so it is read then.
local on_gcd = {}
local function read_gcd()
  local config = ring_config()
  for _, first in ipairs({ config.first_slot, config.extra_first_slot,
                            config.third_first_slot }) do
    for slot = first, first + 11 do -- a whole bar: Cmd+G's outer ring too
      local cd = ab.HasAction(slot) and ab.GetActionCooldown(slot)
      on_gcd[slot] = cd and cd.isOnGCD or nil
    end
  end
end

-- The countdown, as on the PadKeys bar: the global cooldown alone shows
-- nothing; a spell out of charges is on cooldown (dimmed); one recharging
-- with charges left shows the recharge time but stays solid. Only plain
-- flags (isActive) are tested; the numbers stay in duration objects.
local function slot_cooldown(slot)
  local cd = ab.GetActionCooldown(slot)
  if cd and cd.isActive and not on_gcd[slot] then
    return ab.GetActionCooldownDuration(slot, true), true
  end
  if ns.on_hold(cd) then
    return nil, true -- its cooldown starts when its buff ends: dimmed only
  end
  local charges = ab.GetActionCharges and ab.GetActionCharges(slot)
  if charges and charges.isActive then
    return ab.GetActionChargeDuration(slot), false
  end
  return nil, false
end

-- Blizzard's usable tint, as on the PadKeys bar: dark when the action
-- can't be used (an item you have none of, a missing reagent), lighter
-- when only the mana is short.
local function slot_tint(slot)
  local usable, no_mana = ab.IsUsableAction(slot)
  if usable then
    return 1
  elseif no_mana then
    return 0.6
  end
  return 0.35
end

local function slot_entry(slot)
  if not ab.HasAction(slot) then
    return nil
  end
  local cooldown, cooling = slot_cooldown(slot)
  return {
    icon = ab.GetActionTexture(slot),
    label = action_name(slot),
    enabled = true,
    cooldown = cooldown,
    cooling = cooling,
    tint = slot_tint(slot),
    count = ab.GetActionDisplayCount(slot),
  }
end

local function slot_entries(first)
  local entries = {}
  for i = 1, ns.wheel_segments do
    entries[i] = slot_entry(first + i - 1)
  end
  return entries
end

local function action_entries()
  return slot_entries(ring_config().first_slot)
end

local function extra_entries()
  return slot_entries(ring_config().extra_first_slot)
end

local function third_entries()
  return slot_entries(ring_config().third_first_slot)
end

-- Cmd+G's outer ring: Bar 8 slots 9-12, in the directions third_outer gives.
local function third_outer_entries()
  local config = ring_config()
  local entries = {}
  for i, n in pairs(config.third_outer or {}) do
    entries[i] = slot_entry(config.third_first_slot + n - 1)
  end
  return entries
end

local function has_third_outer()
  return next(ring_config().third_outer or {}) ~= nil
end

local function marker_entries()
  local entries = {}
  for i, marker in pairs(ring_config().markers) do
    if marker then
      entries[i] = {
        icon = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_" .. marker,
        label = _G["RAID_TARGET_" .. marker],
        enabled = true,
      }
    end
  end
  return entries
end

-- The page hint beside the dots: the first page key, short for the wheel.
local function key_text(keys)
  local key = keys[1]
  if key == "MOUSEWHEELUP" then
    return "Scroll up"
  elseif key == "MOUSEWHEELDOWN" then
    return "Scroll down"
  end
  return key and GetBindingText(key) or ""
end

-- The menu page the secure snippet is on.
local function show_menu_page()
  local menu = ns.config.radial.menu
  local page = button:GetAttribute("menu-page") or menu.start_page
  wheel:set_entries(ns.menu_entries(page))
  wheel:set_page(page, #menu.pages, key_text(menu.page_keys.previous),
                 key_text(menu.page_keys.next))
end

local ENTRIES = {
  actions = action_entries,
  extra = extra_entries,
  third = third_entries,
  markers = marker_entries,
  items = function()
    return ns.item_entries and ns.item_entries() or {}
  end,
}

-- For Town.lua: a page of fixed entries, named by its key in main_pick.
function ns.ring_add_page(name, title, entries)
  ENTRIES[name] = entries
  TITLES[name] = title
end

-- For Ghost.lua and Lights.lua: the page "main" stands for now, a page's
-- entries, the action slot behind a segment, and the wheel.
function ns.ring_page(page)
  if page == "main" then
    return SecureCmdOptionParse(ring_config().main_pick or "") or ""
  end
  return page
end

function ns.ring_entries(page)
  page = ns.ring_page(page)
  return ENTRIES[page] and ENTRIES[page]() or {}
end

local FIRST_SLOT = {
  actions = "first_slot", extra = "extra_first_slot", third = "third_first_slot",
}
function ns.ring_slot(page, index)
  local key = FIRST_SLOT[ns.ring_page(page)]
  return key and ring_config()[key] + index - 1 or nil
end

ns.ring_wheel = wheel

-- Lit segments on the open wheel (Lights.lua), for an action or items page,
-- and the consumables on G's outer ring.
local function show_lights(page)
  local n = ns.wheel_segments
  for i = 1, n do
    wheel:set_lit(i, ns.light_alpha and ns.light_alpha(page, i, 0, 0.45) or 0)
    if wheel.two_rings and page ~= "third" then
      wheel:set_lit(n + i, ns.light_alpha and ns.light_alpha("items", i, 0, 0.8) or 0)
    end
  end
end

-- A page's entries, with its outer ring after them (9-16): the
-- consumables on G's wheel, Bar 8 slots 9-12 on Cmd+G's.
local function entries_for(page)
  local entries = ENTRIES[page]()
  if wheel.two_rings then
    local n = ns.wheel_segments
    local combined = {}
    for i = 1, n do
      combined[i] = entries[i]
    end
    local outer = page == "third" and third_outer_entries() or ENTRIES.items()
    for i, entry in pairs(outer) do
      combined[n + i] = entry
    end
    return combined
  end
  return entries
end

-- Runs after the paging snippet: show the page it moved to.
pager:HookScript("OnClick", function(_, _, down)
  if down and wheel:is_open() then
    show_menu_page()
    if SOUNDKIT.GAMEPAD_RADIAL_MENU_TAB_OVER then
      PlaySound(SOUNDKIT.GAMEPAD_RADIAL_MENU_TAB_OVER)
    end
  end
end)

-- The page the open wheel shows ("actions"), or nil.
local shown_page

-- Runs after the secure snippet, with the original button name; "main"
-- reads the same macro condition the snippet just did.
button:HookScript("OnClick", function(_, page, down)
  if not down then
    shown_page = nil
    wheel:close()
    return
  end
  local two_rings = page == "main" and ring_config().main_outer and true or false
  page = ns.ring_page(page)
  two_rings = two_rings and page ~= "town" or page == "third" and has_third_outer()
  shown_page = page
  if page == "menu" then
    wheel:open(TITLES.menu)
    show_menu_page()
    show_lights(page)
    return
  end
  local entries = ENTRIES[page]
  if not entries then
    return
  end
  local bar = bar_name(page)
  wheel:open(bar and format("%s \194\183 %s", TITLES[page], bar) or TITLES[page])
  wheel.two_rings = two_rings and page ~= "items"
  -- Cmd+G: flicking far where no outer icon is still runs the inner one.
  wheel.outer_falls_back = page == "third"
  wheel:set_entries(entries_for(page))
  wheel:set_page(1, 1)
  show_lights(page)
  if not next(wheel.entries) then
    if bar then
      wheel.label:SetText("Put spells, items or macros on " .. bar)
    elseif page == "items" then
      wheel.label:SetText("None of this set's items are in your bags")
    elseif page == "town" then
      wheel.label:SetText("None of the town list is here (tracking names?)")
    end
  end
end)

local SLOT_PAGES = { actions = true, extra = true, third = true, items = true }

-- Cooldowns that start or end while an action page is open (a cast, the
-- end of the global cooldown), and changes to what can be used (mana, an
-- item used up), show at once.
local watcher = CreateFrame("Frame")
watcher:RegisterEvent("SPELL_UPDATE_COOLDOWN")
watcher:RegisterEvent("SPELL_UPDATE_CHARGES")
watcher:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
watcher:RegisterEvent("ACTIONBAR_UPDATE_USABLE")
watcher:RegisterEvent("BAG_UPDATE_DELAYED")
watcher:SetScript("OnEvent", function(_, event)
  if event == "SPELL_UPDATE_COOLDOWN" then
    read_gcd()
  end
  if wheel:is_open() and SLOT_PAGES[shown_page] then
    wheel:set_entries(entries_for(shown_page))
  end
end)

-- Lights change with health and the fight, not only with events here.
local lights_elapsed = 0
watcher:SetScript("OnUpdate", function(_, elapsed)
  lights_elapsed = lights_elapsed + elapsed
  if lights_elapsed >= 0.1 and wheel:is_open() and shown_page then
    lights_elapsed = 0
    show_lights(shown_page)
  end
end)

-- Attributes of protected frames can't change in combat, e.g. after a
-- /reload mid-fight.
if InCombatLockdown() then
  header:RegisterEvent("PLAYER_REGEN_ENABLED")
  header:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    setup()
  end)
else
  setup()
end
