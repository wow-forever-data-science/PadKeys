-- Spells on their radial slots: at login, and whenever your spells change
-- (a new spell or rank), each spell in `place` (Config.lua) for your class
-- is put on its bar slot, so the wheels always show the same layout. Only
-- spells you know are placed; a slot whose spell you don't know yet is
-- left as it is. A slot that already holds the spell is not touched. A
-- slot can list several spells: the first one you know goes there, so a
-- talent spell picks itself per talent tree.
--
-- Out of combat only (bar changes are blocked in combat): a change in a
-- fight waits for its end. While you hold something on the cursor (a
-- spell you are dragging) nothing is placed, so it is never dropped.
--
-- /padkeys save keeps your own changes to these slots for your class and
-- talent tree (PadKeysDB.places): a slot gets the spell you put there,
-- or is left alone if you put anything else there or emptied it.
-- /padkeys reset drops them.

local ns = PadKeys

-- First action slot of each bar, as Edit Mode numbers them.
local FIRST_SLOT = { 1, 61, 49, 25, 37, 145, 157, 169 }

local function wanted()
  local place = ns.config.radial.place or {}
  local _, class = UnitClass("player")
  return place[class]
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

local function holds(slot, id)
  local kind, action = GetActionInfo(slot)
  return kind == "spell" and action == id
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
  for bar, slots in pairs(bars) do
    local first = FIRST_SLOT[bar]
    for i, name in pairs(first and slots or {}) do
      local slot = first + i - 1
      name = resolve(spell_for(bar, i, name))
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
end

-- The spell's name on an action slot, or nil for anything else.
local function spell_on(slot)
  local kind, id = GetActionInfo(slot)
  if kind == "spell" and id then
    return C_Spell.GetSpellName(id)
  end
  return nil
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
      local now = spell_on(first + i - 1)
      local want = resolve(entry)
      local name = shown(entry)
      local mine
      if now and now ~= want then
        mine = now
      elseif not now and want and known_id(want) then
        mine = false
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
}) do
  pcall(frame.RegisterEvent, frame, event)
end
frame:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_REGEN_ENABLED" and not pending then
    return
  end
  -- SPELLS_CHANGED comes in bursts at login: place once, a moment later.
  C_Timer.After(0.5, place_all)
end)
