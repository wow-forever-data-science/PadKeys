-- Spells on their radial slots: at login, and whenever your spells change
-- (a new spell or rank), each spell in `place` (Config.lua) for your class
-- is put on its bar slot, so the wheels always show the same layout. Only
-- spells you know are placed; a slot whose spell you don't know yet is
-- left as it is. A slot that already holds the spell is not touched.
--
-- Out of combat only (bar changes are blocked in combat): a change in a
-- fight waits for its end. While you hold something on the cursor (a
-- spell you are dragging) nothing is placed, so it is never dropped.

local ns = PadKeys

-- First action slot of each bar, as Edit Mode numbers them.
local FIRST_SLOT = { 1, 61, 49, 25, 37, 145, 157, 169 }

local function wanted()
  local place = ns.config.radial.place or {}
  local _, class = UnitClass("player")
  return place[class]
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
      local id = known_id(name)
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

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("SPELLS_CHANGED")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_REGEN_ENABLED" and not pending then
    return
  end
  -- SPELLS_CHANGED comes in bursts at login: place once, a moment later.
  C_Timer.After(0.5, place_all)
end)
