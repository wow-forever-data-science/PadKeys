-- Key layout: preview, apply and restore the bindings in Config.lua (the
-- base keys and the keys of the loaded PadKeys_* addons, ns.bindings). The first apply saves what each
-- key was, so restore can put it back. Binding changes are blocked in
-- combat. Console variables (soft targeting and so on) are not set here:
-- they are defaults in the wow-settings repository.
--
-- Config.lua is the source of truth for these keys: once applied, each
-- login applies the layout again if anything changed one of them (a
-- wow-settings apply of older bindings, a changed Config.lua). After
-- /padkeys restore nothing is applied until the next /padkeys apply.
--
-- /padkeys save keeps your own bindings of these keys, made in the game's
-- Key Bindings, for your class and talent tree (the tab with the most
-- points): that layout then wins over Config.lua, and changing tree
-- switches to the other tree's. /padkeys reset drops it again. Other
-- PadKeys addons save their part too (ns.layout_parts): PadKeys_Radial
-- the spells on the slots it fills.

local _, ns = ...

-- Your class and talent tree ("SHAMAN:1"), and a name for it ("Shaman
-- Elemental"). Before the first point: tree 0, the class alone.
function ns.spec()
  local class_name, class = UnitClass("player")
  local tree = ns.talent_tree() or 0
  local tree_name = tree > 0 and select(2, ns.talent_tab(tree)) or nil
  return class .. ":" .. tree,
         tree_name and class_name .. " " .. tree_name or class_name
end

local spec = ns.spec

-- More to save with /padkeys save, from other PadKeys addons: each
-- { save = function(id) -> lines saved, reset = function(id) -> bool }.
ns.layout_parts = {}

-- This spec's saved bindings: key -> action ("" unbinds), or nil.
local function saved_layout()
  return ns.db.layouts and ns.db.layouts[(spec())]
end

-- One row per key: the action it gets (false unbinds) and what it has now.
-- Keys an earlier apply took for an addon that is no longer loaded get
-- their saved binding back (released = true), so a disabled PadKeys_*
-- addon leaves no dead keys.
local function planned_changes()
  local rows = {}
  local own = saved_layout() or {}
  local keys = ns.bindings()
  for key, action in pairs(keys) do
    if own[key] ~= nil then
      action = own[key] ~= "" and own[key] or false
    end
    rows[#rows + 1] = { key = key, action = action, old = GetBindingAction(key) }
  end
  for key, saved in pairs(ns.db.keys or {}) do
    if keys[key] == nil then
      rows[#rows + 1] = { key = key, action = saved ~= "" and saved or false,
                          old = GetBindingAction(key), released = true }
    end
  end
  table.sort(rows, function(a, b) return a.key < b.key end)
  return rows
end

local function blocked()
  if InCombatLockdown() then
    ns.say("can't change key bindings in combat.")
    return true
  end
  return false
end

function ns.preview_layout()
  for _, row in ipairs(planned_changes()) do
    local new = row.action or ""
    if row.old ~= new then
      ns.say(format("%s: %s -> %s", row.key,
                    row.old ~= "" and row.old or "(unbound)",
                    new ~= "" and new or "(unbound)"))
    end
  end
end

local function out_of_date()
  for _, row in ipairs(planned_changes()) do
    if row.old ~= (row.action or "") then
      return true
    end
  end
  return false
end

function ns.apply_layout(quiet)
  if blocked() then
    return
  end
  ns.db.keys = ns.db.keys or {}

  for _, row in ipairs(planned_changes()) do
    if row.released then
      ns.db.keys[row.key] = nil
    elseif ns.db.keys[row.key] == nil then
      ns.db.keys[row.key] = row.old
    end
    if row.action then
      SetBinding(row.key, row.action)
    else
      SetBinding(row.key)
    end
  end
  SaveBindings(GetCurrentBindingSet())
  local _, name = spec()
  if quiet and saved_layout() then
    ns.say(format("keys set to your %s layout.", name))
  else
    ns.say(quiet and "keys were out of date; layout applied again." or
           "layout applied. /padkeys restore undoes it.")
  end
end

-- Your bindings of PadKeys' keys as they are now, where they differ from
-- Config.lua, become this spec's layout.
function ns.save_layout()
  local id, name = spec()
  local own, changed = {}, {}
  for key, action in pairs(ns.bindings()) do
    local now = GetBindingAction(key)
    if now ~= (action or "") then
      own[key] = now
      changed[#changed + 1] = key
    end
  end
  ns.db.layouts = ns.db.layouts or {}
  ns.db.layouts[id] = #changed > 0 and own or nil
  table.sort(changed)
  local lines = {}
  for _, key in ipairs(changed) do
    lines[#lines + 1] = format("%s: %s", key, own[key] ~= "" and own[key] or "(unbound)")
  end
  for _, part in ipairs(ns.layout_parts) do
    for _, line in ipairs(part.save(id)) do
      lines[#lines + 1] = line
    end
  end
  if #lines == 0 then
    ns.say(format("your keys and bars match Config.lua; nothing saved for %s.", name))
    return
  end
  for _, line in ipairs(lines) do
    ns.say(line)
  end
  ns.say(format("saved as your %s layout. /padkeys reset drops it.", name))
end

-- Drop this spec's layout and go back to Config.lua.
function ns.reset_layout()
  if blocked() then
    return
  end
  local id, name = spec()
  local had = ns.db.layouts and ns.db.layouts[id] ~= nil
  for _, part in ipairs(ns.layout_parts) do
    had = part.reset(id) or had
  end
  if not had then
    ns.say(format("no saved layout for %s.", name))
    return
  end
  if ns.db.layouts then
    ns.db.layouts[id] = nil
  end
  ns.say(format("%s layout dropped; back to Config.lua.", name))
  if ns.db.keys then
    ns.apply_layout()
  end
end

function ns.restore_layout()
  if blocked() then
    return
  end
  if not ns.db.keys then
    ns.say("nothing to restore.")
    return
  end

  for key, old in pairs(ns.db.keys) do
    if old == "" then
      SetBinding(key)
    else
      SetBinding(key, old)
    end
  end
  SaveBindings(GetCurrentBindingSet())
  ns.db.keys = nil
  ns.say("previous keys restored.")
end

-- The client loads the saved bindings around login, so this waits a moment.
-- Moving to another talent tree switches to its layout; several talent
-- events come at once, and a switch held back by combat runs as it ends.
-- Nothing else re-applies, so a rebind stays until the next login or
-- /padkeys save.
local last_spec, waiting

-- Layouts and placed spells saved while the talent tree couldn't be read
-- (before ns.talent_tab used C_SpecializationInfo) sit under tree 0
-- ("SHAMAN:0"). Once the tree is known they move to it, if it has none.
local function adopt_tree_zero()
  local id = spec()
  local zero = id:gsub(":%d+$", ":0")
  if id == zero then
    return
  end
  for _, key in ipairs({ "layouts", "places" }) do
    local saved = ns.db[key]
    if saved and saved[zero] and not saved[id] then
      saved[id], saved[zero] = saved[zero], nil
    end
  end
end

local function sync_soon()
  if waiting then
    return
  end
  waiting = true
  C_Timer.After(1, function()
    waiting = false
    if InCombatLockdown() then
      return -- PLAYER_REGEN_ENABLED tries again
    end
    adopt_tree_zero()
    last_spec = spec()
    if ns.db.keys and out_of_date() then
      ns.apply_layout(true)
    end
  end)
end

local sync = CreateFrame("Frame")
for _, event in ipairs({
  "PLAYER_LOGIN", "CHARACTER_POINTS_CHANGED", "PLAYER_TALENT_UPDATE",
  "ACTIVE_TALENT_GROUP_CHANGED", "PLAYER_REGEN_ENABLED",
}) do
  pcall(sync.RegisterEvent, sync, event)
end
sync:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_LOGIN" or (last_spec and spec() ~= last_spec) then
    sync_soon()
  end
end)
