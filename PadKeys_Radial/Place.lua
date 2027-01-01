-- Spells and items on their radial slots: at login, and whenever your
-- spells, bags or gear change, each entry in `place` (Config.lua) for
-- every class (ALL) and for yours (over ALL, slot by slot) is put on its
-- bar slot, so the wheels
-- always show the same layout. An item entry:
--   { items = { name, ... } }  the first of these in your bags
--   { use = "First Aid" }      the bag item whose use is that spell, the
--                              highest level your level allows
--   { equipped = 13 }          what you wear in that slot (13, 14: the
--                              trinkets)
-- With none of it at hand, a spell on the slot is taken off (the G wheel
-- holds no class spells); an item or macro there stays. Only
-- spells you know are placed; a slot whose spell you don't know yet is
-- left as it is. A slot that already holds the spell is not touched. A
-- slot can list several spells: the first one you know goes there, so a
-- talent spell picks itself per talent tree.
--
-- Out of combat only (bar changes are blocked in combat): a change in a
-- fight waits for its end. While you hold something on the cursor (a
-- spell you are dragging) nothing is placed, so it is never dropped.
--
-- Your own changes are kept (PadKeysDB.places, per class and talent
-- tree): drag a spell, item or macro onto one of these slots, or clear
-- it, and PadKeys leaves it so from then on; a spell you put there keeps
-- its place (a new rank goes there too). No command needed; chat says
-- "kept". /padkeys save does the same for every slot at once, and
-- /padkeys reset drops them all: back to Config.lua.

local ns = PadKeys

-- First action slot of each bar, as Edit Mode numbers them.
local FIRST_SLOT = { 1, 61, 49, 25, 37, 145, 157, 169 }

-- ALL's bars, with your class's slots over them, slot by slot.
local function wanted()
  local place = ns.config.radial.place or {}
  local _, class = UnitClass("player")
  local bars = {}
  for _, source in ipairs({ place.ALL or {}, place[class] or {} }) do
    for bar, slots in pairs(source) do
      bars[bar] = bars[bar] or {}
      for i, entry in pairs(slots) do
        bars[bar][i] = entry
      end
    end
  end
  return next(bars) and bars or nil
end

local GetItemInfo = C_Item and C_Item.GetItemInfo or GetItemInfo
local GetItemSpell = C_Item and C_Item.GetItemSpell or GetItemSpell
local PickupItem = C_Item and C_Item.PickupItem or PickupItem
local NUM_BAGS = NUM_BAG_SLOTS or 4

local function is_item_entry(entry)
  return type(entry) == "table" and
         (entry.items or entry.use or entry.equipped) ~= nil
end

-- Your bag items: name -> item ID, and each item ID once.
local function bag_items()
  local by_name, ids, seen = {}, {}, {}
  for bag = 0, NUM_BAGS do
    for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
      local id = C_Container.GetContainerItemID(bag, slot)
      if id and not seen[id] then
        seen[id] = true
        ids[#ids + 1] = id
        local name = GetItemInfo(id)
        if name then
          by_name[name] = id
        end
      end
    end
  end
  return by_name, ids
end

-- The item ID an item entry stands for now, or nil.
local function item_for(entry, by_name, ids)
  if entry.equipped then
    return GetInventoryItemID("player", entry.equipped)
  elseif entry.items then
    for _, name in ipairs(entry.items) do
      if by_name[name] then
        return by_name[name]
      end
    end
  elseif entry.use then
    local level = UnitLevel("player")
    local best, best_level
    for _, id in ipairs(ids) do
      local spell = GetItemSpell(id)
      if spell == entry.use then
        local _, _, _, item_level, min_level = GetItemInfo(id)
        if (min_level or 0) <= level and
            (not best_level or (item_level or 0) > best_level) then
          best, best_level = id, item_level or 0
        end
      end
    end
    return best
  end
  return nil
end

-- Your saved changes for this class and talent tree: bar -> slot ->
-- spell name, or false (leave the slot alone).
local function saved()
  return ns.db.places and ns.db.places[(ns.spec())]
end

-- What goes on bar `bar` slot `i`: your saved spell, else Config.lua's.
-- nil or false: leave it.
local function spell_for(bar, i, name)
  local own = saved()
  local mine = own and own[bar] and own[bar][i]
  if mine ~= nil then
    return mine
  end
  return name
end

-- The spell ID your spellbook has under this name (its highest rank), or
-- nil if you don't know it.
local function known_id(name)
  local info = C_Spell.GetSpellInfo(name)
  local id = info and info.spellID
  if id and C_SpellBook.IsSpellKnown(id) then
    return id
  end
  return nil
end

-- A slot's spell: a name, or the first name you know of a list (nil when
-- you know none of them). false stays false (leave the slot alone).
local function resolve(entry)
  if type(entry) ~= "table" then
    return entry
  end
  for _, name in ipairs(entry) do
    if known_id(name) then
      return name
    end
  end
  return nil
end

-- A slot's spell for messages: the one you know, else its first name.
local function shown(entry)
  return resolve(entry) or (type(entry) == "table" and entry[1]) or entry
end

local function holds(slot, id, kind_wanted)
  local kind, action = GetActionInfo(slot)
  return kind == (kind_wanted or "spell") and action == id
end

-- An item entry on `slot`: the item you have, else no spell there.
local function place_item(slot, entry, by_name, ids, placed, bar, i)
  local id = item_for(entry, by_name, ids)
  if id then
    if holds(slot, id, "item") then
      return
    end
    if entry.equipped then
      PickupInventoryItem(entry.equipped)
    else
      PickupItem(id)
    end
    PlaceAction(slot)
    ClearCursor()
    placed[#placed + 1] = format("%s (Bar %d slot %d)",
                                 GetItemInfo(id) or id, bar, i)
  elseif GetActionInfo(slot) == "spell" then
    PickupAction(slot)
    ClearCursor()
  end
end

-- The spell's name on an action slot, or nil for anything else.
local function spell_on(slot)
  local kind, id = GetActionInfo(slot)
  if kind == "spell" and id then
    return C_Spell.GetSpellName(id)
  end
  return nil
end

-- --- Your hand changes -------------------------------------------------------

-- What each slot PadKeys fills held after its last placing, as
-- "kind:id". A slot that changes from that, to something PadKeys would
-- not put there, was changed by you. A better potion in your bags
-- doesn't change the slot (the old one stays until PadKeys swaps it).
local last = {}
-- Action slot -> { bar, i, entry } for every slot PadKeys fills.
local managed = {}

local function slot_key(slot)
  local kind, id = GetActionInfo(slot)
  return kind and (kind .. ":" .. tostring(id)) or "empty"
end

local function remember_slots(bars)
  wipe(managed)
  for bar, slots in pairs(bars) do
    local first = FIRST_SLOT[bar]
    for i, entry in pairs(first and slots or {}) do
      local slot = first + i - 1
      managed[slot] = { bar = bar, i = i, entry = entry }
      last[slot] = slot_key(slot)
    end
  end
end

-- Whether `slot` holds what `entry` (Config.lua's) puts there now; with
-- `with_own`, your kept change for the slot counts instead.
local function as_placed(slot, entry, with_own)
  local m = managed[slot]
  if with_own and m then
    local own = spell_for(m.bar, m.i, nil)
    if own ~= nil then
      entry = own -- a spell name, or false: leave it
    end
  end
  if entry == false then
    return false
  end
  if is_item_entry(entry) then
    local by_name, ids = bag_items()
    local id = item_for(entry, by_name, ids)
    if id then
      return holds(slot, id, "item")
    end
    return GetActionInfo(slot) == nil
  end
  local id = known_id(resolve(entry) or "")
  return id ~= nil and holds(slot, id)
end

-- ACTIONBAR_SLOT_CHANGED on a slot PadKeys fills: keep a change you made.
local function slot_changed(slot)
  local m = managed[slot]
  if not m or not last[slot] then
    return
  end
  local now = slot_key(slot)
  if now == last[slot] then
    return
  end
  last[slot] = now
  if as_placed(slot, m.entry, true) then
    return
  end
  local id = ns.spec()
  ns.db.places = ns.db.places or {}
  ns.db.places[id] = ns.db.places[id] or {}
  local own = ns.db.places[id]
  own[m.bar] = own[m.bar] or {}
  local spell = spell_on(slot)
  own[m.bar][m.i] = spell or false
  print(format("|cffffffffPadKeys|r: kept your Bar %d slot %d (%s). " ..
               "/padkeys reset gives it back to PadKeys.", m.bar, m.i,
               spell or (now == "empty" and "empty" or "your item or macro")))
end

local pending = false

local function place_all()
  local bars = wanted()
  if not bars then
    return
  end
  if InCombatLockdown() then
    pending = true
    return
  end
  if GetCursorInfo() then
    return -- you are dragging something; the next change tries again
  end
  pending = false
  local placed = {}
  local by_name, ids = bag_items()
  for bar, slots in pairs(bars) do
    local first = FIRST_SLOT[bar]
    for i, name in pairs(first and slots or {}) do
      local slot = first + i - 1
      local own = spell_for(bar, i, nil)
      if own ~= nil then
        name = resolve(own) -- your own: a spell, or false (leave it)
      elseif is_item_entry(name) then
        place_item(slot, name, by_name, ids, placed, bar, i)
        name = nil
      else
        name = resolve(name)
      end
      local id = name and known_id(name)
      if id and not holds(slot, id) then
        C_Spell.PickupSpell(id)
        PlaceAction(slot)
        ClearCursor() -- whatever was on the slot before
        placed[#placed + 1] = format("%s (Bar %d slot %d)", name, bar, i)
      end
    end
  end
  if #placed > 0 then
    print("|cffffffffPadKeys|r: placed " .. table.concat(placed, ", "))
  end
  remember_slots(bars)
end


-- /padkeys save: each listed slot that differs from Config.lua. A spell
-- of yours is kept; anything else (an item, a macro, empty) leaves the
-- slot alone, but only once you know Config.lua's spell: until then it
-- is empty because you haven't learnt it.
local function save(id)
  local bars, own, lines = wanted() or {}, {}, {}
  for bar, slots in pairs(bars) do
    local first = FIRST_SLOT[bar]
    for i, entry in pairs(first and slots or {}) do
      local slot = first + i - 1
      local mine, name
      if is_item_entry(entry) then
        -- An item slot: yours when it holds anything but PadKeys' pick.
        name = "an item"
        if not as_placed(slot, entry) then
          mine = spell_on(slot) or false
        end
      else
        local now = spell_on(slot)
        local want = resolve(entry)
        name = shown(entry)
        if now and now ~= want then
          mine = now
        elseif not now and want and known_id(want) then
          mine = false
        end
      end
      if mine ~= nil then
        own[bar] = own[bar] or {}
        own[bar][i] = mine
        lines[#lines + 1] = format("Bar %d slot %d: %s (was %s)", bar, i,
                                   mine or "left alone", name)
      end
    end
  end
  ns.db.places = ns.db.places or {}
  ns.db.places[id] = #lines > 0 and own or nil
  table.sort(lines)
  return lines
end

local function reset(id)
  local had = ns.db.places and ns.db.places[id] ~= nil
  if had then
    ns.db.places[id] = nil
    place_all()
  end
  return had
end

ns.layout_parts[#ns.layout_parts + 1] = { save = save, reset = reset }

-- A talent change can switch to another tree's saved slots.
local frame = CreateFrame("Frame")
for _, event in ipairs({
  "PLAYER_ENTERING_WORLD", "SPELLS_CHANGED", "PLAYER_REGEN_ENABLED",
  "PLAYER_TALENT_UPDATE", "CHARACTER_POINTS_CHANGED",
  "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED",
}) do
  pcall(frame.RegisterEvent, frame, event)
end
frame:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
frame:SetScript("OnEvent", function(_, event, slot)
  if event == "ACTIONBAR_SLOT_CHANGED" then
    if slot and slot > 0 then
      slot_changed(slot)
    end
    return
  end
  if event == "PLAYER_REGEN_ENABLED" and not pending then
    return
  end
  -- SPELLS_CHANGED comes in bursts at login: place once, a moment later.
  C_Timer.After(0.5, place_all)
end)
