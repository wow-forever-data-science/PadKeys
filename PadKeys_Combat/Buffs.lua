-- Buff bar: out of combat, a row of icons for the long buffs that matter
-- for your class and group and are missing or running out (under 5
-- minutes, Config.lua), consumables whose buff you don't have, and your
-- supplies (ammo, reagents, durability, bag space, pet). Each icon is a
-- secure button that fixes it on a click. Combat hides it at once; it
-- fades back in as you leave combat.
--
-- What counts depends on who is in your party or raid:
-- - group buffs (Fortitude, Mark of the Wild, Arcane Intellect,
--   blessings) when someone of that class is in the group; Intellect only
--   for classes with mana;
-- - if you can cast one yourself, every member in the group who is missing
--   it (or has under 5 minutes left), by name;
-- - your own class buffs (mage and warlock armor, Inner Fire, Omen of
--   Clarity, Thorns, Trueshot Aura, Aspect of the Hawk, Lightning Shield) and, for rogues and shamans,
--   poisons or (Enhancement) an imbue on your weapons;
-- - consumables in your bags whose buff you don't have: elixirs, flasks,
--   scrolls, food that makes you Well Fed, and sharpening stones or oils
--   while your main or off hand weapon has no enchant (main hand first).
--
-- LongBuffs.lua hides the long buffs in Blizzard's buff frame in combat.
-- The target frame's and nameplates' auras are Blizzard's protected frames,
-- so they keep Blizzard's own filters; PadKeys_Auras (C) reads them.
--
-- Auras are read only out of combat (in combat they are secret), and every
-- read is wrapped in pcall. The icons are secure action buttons, set up
-- out of combat only; in combat a state driver keeps the bar hidden.

local ns = PadKeys
local c = ns.config.combat
local cfg = c.buffs
if not (cfg and cfg.enabled) then
  return
end

local MANA = {
  DRUID = true, HUNTER = true, MAGE = true, PALADIN = true,
  PRIEST = true, SHAMAN = true, WARLOCK = true,
}

-- Each buff, matched by name (every rank and the group version share a
-- family). `caster`: a group buff that class casts; `who = "mana"` only for
-- classes with mana; `own_only`: only when you know it (a talent nobody
-- else can be seen to have); `per_caster`: one each from every caster in
-- the group (blessings). `class`: a buff of your own, shown when you know
-- it. `weapon`: weapon enchants (rogue poisons, shaman imbues). `tree`:
-- only while that talent tab has the most points (before the first point,
-- that tab is assumed). `warn_at`:
-- seconds left under which it shows, for buffs shorter than the usual.
-- `charges`: its charges on the icon, and it shows once some are used
-- (fewer than it had when it went on). Turn one off with `ignore` in
-- Config.lua.
local BUFFS = {
  { key = "fortitude", caster = "PRIEST", who = "all", spells = { 1243, 21562 } },
  { key = "mark", caster = "DRUID", who = "all", spells = { 1126, 21849 } },
  { key = "intellect", caster = "MAGE", who = "mana", spells = { 1459, 23028 } },
  { key = "spirit", caster = "PRIEST", who = "mana", own_only = true, spells = { 14752, 27681 } },
  { key = "blessing", caster = "PALADIN", who = "all", per_caster = true, label = "Blessings",
    spells = { 19740, 19742, 20217, 1038, 19977, 20911,           -- Might, Wisdom, Kings, Salvation, Light, Sanctuary
               25782, 25894, 25898, 25895, 25890, 25899 } },      -- their Greater versions
  { key = "mage_armor", class = "MAGE", label = "Armor", spells = { 168, 7302, 6117 } },
  { key = "demon_armor", class = "WARLOCK", spells = { 687, 706 } },
  { key = "inner_fire", class = "PRIEST", spells = { 588 } },
  { key = "omen", class = "DRUID", spells = { 16864 } },
  { key = "thorns", class = "DRUID", spells = { 467, 782, 1075, 8914, 9756, 9910 } },
  { key = "trueshot", class = "HUNTER", spells = { 19506 } },
  { key = "aspect_hawk", class = "HUNTER", spells = { 13165 } },
  { key = "poisons", class = "ROGUE", weapon = true, spells = { 2842 } },
  -- Lightning Shield or Water Shield (Season of Discovery rune 408510,
  -- or 24398): one replaces the other, so either will do.
  { key = "lightning_shield", class = "SHAMAN", label = "Shield", charges = true,
    spells = { 324, 408510, 24398 } },
  -- Rockbiter lasts 5 minutes, so it warns under 1 minute. Enhancement
  -- only: an Elemental or Restoration shaman gets an oil instead.
  { key = "imbue", class = "SHAMAN", weapon = true, tree = 2, label = "Imbue", warn_at = 60,
    spells = { 8017, 8024, 8033, 8232 } },                      -- Rockbiter, Flametongue, Frostbrand, Windfury
}

-- --- Spells -----------------------------------------------------------------

local function spell_name(id)
  if C_Spell and C_Spell.GetSpellName then
    return C_Spell.GetSpellName(id)
  end
  return GetSpellInfo and (GetSpellInfo(id))
end

local function spell_icon(id)
  if C_Spell and C_Spell.GetSpellTexture then
    return C_Spell.GetSpellTexture(id)
  end
  return GetSpellTexture and GetSpellTexture(id)
end

local function knows(id)
  if IsPlayerSpell and IsPlayerSpell(id) then
    return true
  end
  if C_SpellBook and C_SpellBook.IsSpellKnown then
    return C_SpellBook.IsSpellKnown(id) and true or false
  end
  return IsSpellKnown and IsSpellKnown(id) or false
end

local function knows_any(buff)
  for _, id in ipairs(buff.spells) do
    if knows(id) then
      return true
    end
  end
  return false
end

-- The family's names (localised), filled once the client has them.
local function names_of(buff)
  if not buff.names then
    local names, complete = {}, true
    for _, id in ipairs(buff.spells) do
      local name = spell_name(id)
      if name then
        names[name] = true
      else
        complete = false
      end
    end
    if not complete then
      return names
    end
    buff.names = names
  end
  return buff.names
end

local function label_of(buff)
  return buff.label or spell_name(buff.spells[1]) or buff.key
end

-- --- Group ------------------------------------------------------------------

-- The units to look at: the raid, or you and your party.
local function group_units()
  local units = {}
  if IsInRaid() then
    for i = 1, GetNumGroupMembers() do
      units[#units + 1] = "raid" .. i
    end
  else
    units[1] = "player"
    if IsInGroup() then
      for i = 1, GetNumSubgroupMembers() do
        units[#units + 1] = "party" .. i
      end
    end
  end
  return units
end

local function class_of(unit)
  return select(2, UnitClass(unit))
end

-- A member whose buffs can be counted on: online, alive and in sight.
local function present(unit)
  return UnitExists(unit) and UnitIsConnected(unit) and not UnitIsDeadOrGhost(unit)
     and (UnitIsUnit(unit, "player") or UnitIsVisible(unit))
end

local function short_name(unit)
  if UnitIsUnit(unit, "player") then
    return "you"
  end
  return (UnitName(unit)) or unit
end

-- --- Auras ------------------------------------------------------------------

-- A unit's buffs as { name, left, source, spell }, read once per refresh; nil if
-- they can't be read. `left` is seconds, math.huge for no duration.
local aura_cache = {}

local function buffs_of(unit)
  local cached = aura_cache[unit]
  if cached ~= nil then
    return cached or nil
  end
  local list = {}
  local now = GetTime()
  local ok = pcall(function()
    for i = 1, 40 do
      local aura = C_UnitAuras.GetAuraDataByIndex(unit, i, "HELPFUL")
      if not aura then
        break
      end
      local expires = aura.expirationTime
      list[#list + 1] = {
        name = aura.name,
        left = (expires and expires > 0) and (expires - now) or math.huge,
        source = aura.sourceUnit,
        spell = aura.spellId,
        icon = aura.icon,
        stacks = aura.applications,
        instance = aura.auraInstanceID,
      }
    end
  end)
  aura_cache[unit] = ok and list or false
  return ok and list or nil
end

-- The most time left on any aura of the family on unit (from `source`
-- only, if given): seconds, math.huge for no duration, or nil if missing.
-- false if the auras can't be read.
local function time_left(unit, buff, source)
  local list = buffs_of(unit)
  if not list then
    return false
  end
  local names = names_of(buff)
  local best
  for _, aura in ipairs(list) do
    if names[aura.name] and (not source or (aura.source and UnitIsUnit(aura.source, source))) then
      if not best or aura.left > best then
        best = aura.left
      end
    end
  end
  return best
end

local function low(left, warn_at)
  return left == nil or left < (warn_at or cfg.warn_at)
end

local function clock(seconds)
  seconds = math.max(0, math.floor(seconds))
  return format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

-- Time left in one unit, short enough for an icon: 2h, 45m, 30s.
local function short_clock(seconds)
  seconds = math.max(0, math.floor(seconds))
  if seconds >= 3600 then
    return format("%dh", math.floor(seconds / 3600))
  elseif seconds >= 60 then
    return format("%dm", math.floor(seconds / 60))
  end
  return format("%ds", seconds)
end

-- --- Rows -------------------------------------------------------------------

-- Each row: { icon, label, missing = { names }, left = seconds, who = name }.
-- A row is shown when something is missing or a time is under warn_at.

-- Who is missing it (names) and the lowest time under warn_at among the
-- rest, over `units`.
-- Also returns the unit to cast on first: the first missing it, else the
-- one with the least time left.
local function survey(buff, units, source)
  local missing, lowest, lowest_who = {}, nil, nil
  local first, lowest_unit
  for _, unit in ipairs(units) do
    local left = time_left(unit, buff, source)
    if left == nil then
      missing[#missing + 1] = short_name(unit)
      first = first or unit
    elseif left and left < cfg.warn_at and (not lowest or left < lowest) then
      lowest, lowest_who, lowest_unit = left, short_name(unit), unit
    end
  end
  return missing, lowest, lowest_who, first or lowest_unit
end

-- The best rank you know of a family, by name: the last spell of the list
-- you know (single-target versions come first in the lists above).
local function best_known(buff)
  local best
  for _, id in ipairs(buff.spells) do
    if knows(id) then
      best = id
    end
  end
  return best and spell_name(best)
end

local function group_row(buff, units, casters)
  if casters == 0 or (buff.own_only and not knows_any(buff)) then
    return nil
  end
  local eligible = function(unit)
    return buff.who ~= "mana" or MANA[class_of(unit)]
  end
  local row = { icon = spell_icon(buff.spells[1]), label = label_of(buff) }
  if class_of("player") == buff.caster and knows_any(buff) then
    -- You cast it: everyone it is for, and for blessings only your own.
    local targets = {}
    for _, unit in ipairs(units) do
      if present(unit) and eligible(unit) then
        targets[#targets + 1] = unit
      end
    end
    local unit
    row.missing, row.left, row.who, unit =
      survey(buff, targets, buff.per_caster and "player" or nil)
    -- Click: the single-target spell on whoever needs it first.
    local spell = spell_name(buff.spells[1])
    if unit and spell then
      row.click = { type = "spell", spell = spell, unit = unit }
    end
  elseif eligible("player") then
    if buff.per_caster then
      -- One blessing from each paladin in the group.
      local list = buffs_of("player")
      if not list then
        return nil
      end
      local names, have, lowest = names_of(buff), 0, nil
      for _, aura in ipairs(list) do
        if names[aura.name] then
          have = have + 1
          if not lowest or aura.left < lowest then
            lowest = aura.left
          end
        end
      end
      if have < casters then
        row.count = format("%d/%d", have, casters)
      elseif lowest and lowest < cfg.warn_at then
        row.left = lowest
      end
      return (row.count or row.left) and row or nil
    end
    row.missing, row.left = survey(buff, { "player" })
  else
    return nil
  end
  if #row.missing == 0 and not row.left then
    return nil
  end
  return row
end

-- The aura of the family on you with the most time left, nil if none.
local function own_aura(buff)
  local names, best = names_of(buff), nil
  for _, aura in ipairs(buffs_of("player") or {}) do
    if names[aura.name] and (not best or aura.left > best.left) then
      best = aura
    end
  end
  return best
end

-- The most charges each aura had (by instance ID): its full charges,
-- as charges only go down after the cast.
local full_charges = {}

-- Its charges as text, and whether some are used; nil without charges.
local function charges_of(aura)
  local stacks = aura and aura.stacks
  if not stacks or stacks < 1 or not aura.instance then
    return nil, false
  end
  local full = math.max(full_charges[aura.instance] or 0, stacks)
  full_charges[aura.instance] = full
  return tostring(stacks), stacks < full
end

local function own_row(buff, my_class)
  if buff.class ~= my_class or not knows_any(buff) then
    return nil
  end
  local left = time_left("player", buff)
  if left == false then
    return nil
  end
  local aura = buff.charges and own_aura(buff)
  local badge, used = charges_of(aura)
  if not low(left, buff.warn_at) and not used then
    return nil
  end
  -- Click: the one on you again (Water Shield stays Water Shield), else
  -- the best you know.
  local spell = aura and aura.name or best_known(buff)
  return {
    icon = aura and aura.icon or spell_icon(buff.spells[1]),
    label = label_of(buff),
    missing = left == nil and { "you" } or {},
    left = left,
    badge = badge,
    click = spell and { type = "spell", spell = spell, unit = "player" },
  }
end

local SLOTS = {
  { name = "Main hand", inv = 16, slot = 0 },
  { name = "Off hand", inv = 17, slot = 1 },
}

local function is_weapon(item)
  if not item then
    return false
  end
  local get = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
  local class_id = get and select(6, get(item))
  return class_id == 2
end

-- Enchant types (Enum.ItemEnchantType): a shaman's imbue sits beside a
-- stone or oil on the same weapon, so each is looked for on its own.
local TEMPORARY, IMBUE = 2, 3

-- Seconds of enchant left on the weapon slot, or nil if none; false if
-- it can't be read. `kind`: only that enchant type (nil: any).
local function enchant_left(slot, kind)
  local ok, left = pcall(function()
    if C_Item and C_Item.GetWeaponEnchantInfo then
      for _, enchant in pairs(C_Item.GetWeaponEnchantInfo(slot.slot) or {}) do
        if enchant.hasEnchant and
           (not kind or not enchant.enchantType or enchant.enchantType == kind) then
          return (enchant.timeLeft or 0) / 1000
        end
      end
      return nil
    end
    local info = { GetWeaponEnchantInfo() }
    local base = slot.slot == 0 and 1 or 5
    if info[base] then
      return (info[base + 1] or 0) / 1000
    end
    return nil
  end)
  if not ok then
    return false
  end
  return left
end

-- The first weapon slot (main hand, then off hand) with a weapon and no
-- enchant, or nil. For stones and oils.
-- Whether the weapon `item` is of one of `subclasses` (weapon subclass
-- IDs; nil fits any weapon).
local function weapon_fits(item, subclasses)
  if not subclasses then
    return true
  end
  local get = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
  local subclass_id = get and select(7, get(item))
  for _, id in ipairs(subclasses) do
    if id == subclass_id then
      return true
    end
  end
  return false
end

-- The first weapon without a temporary enchant that `subclasses` fits
-- (sharpening stones on blades, weightstones on blunt weapons). A
-- shaman's imbue doesn't count: an oil goes on beside it.
local function bare_weapon_slot(subclasses)
  for _, slot in ipairs(SLOTS) do
    local item = GetInventoryItemID("player", slot.inv)
    if is_weapon(item) and enchant_left(slot, TEMPORARY) == nil and
       weapon_fits(item, subclasses) then
      return slot
    end
  end
end

local function weapon_rows(buff, my_class, rows)
  if buff.class ~= my_class or not knows_any(buff) or
     (buff.tree and (ns.talent_tree() or buff.tree) ~= buff.tree) then
    return
  end
  for _, slot in ipairs(SLOTS) do
    local item = GetInventoryItemID("player", slot.inv)
    if is_weapon(item) then
      local left = enchant_left(slot, my_class == "SHAMAN" and IMBUE or nil)
      if left ~= false and low(left, buff.warn_at) then
        local click
        if my_class == "ROGUE" then
          -- A poison from your bags onto this weapon.
          local poison = ns.bag_item_named and
            ns.bag_item_named(slot.inv == 16 and cfg.poison_main or cfg.poison_off)
          if poison then
            click = { type = "macro",
                      macrotext = format("/use %s\n/use %d", poison, slot.inv) }
          end
        elseif slot.inv == 16 then
          -- A shaman's imbue: the best one you know, on the main hand.
          local spell = best_known(buff)
          if spell then
            click = { type = "spell", spell = spell, unit = "player" }
          end
        end
        rows[#rows + 1] = {
          icon = GetInventoryItemTexture("player", slot.inv),
          label = slot.name .. " " .. label_of(buff):lower(),
          missing = left == nil and { "you" } or {},
          left = left,
          click = click,
        }
      end
    end
  end
end

-- --- Consumables ------------------------------------------------------------

local WELL_FED = 19705

local function item_icon_class(id)
  local get = C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant
  local _, _, _, _, icon, class_id, subclass_id = get(id)
  return icon, class_id, subclass_id
end

-- Consumable subclasses that give a buff: elixir, flask, scroll.
local BUFF_SUBCLASS = { [2] = true, [3] = true, [4] = true }

local function item_name(id)
  if C_Item and C_Item.GetItemNameByID then
    return C_Item.GetItemNameByID(id)
  end
  return (GetItemInfo(id))
end

-- What a consumable gives, from its use spell's description (the "Use:"
-- line), remembered per item: "food" (Well Fed), "weapon" (a temporary
-- weapon enchant: stones, oils), "buff" (anything lasting 10 minutes or
-- more: elixirs, flasks, scrolls), or false (potions, bandages, plain
-- food). Classic item data files many of these as plain consumables, so
-- an elixir, flask or scroll subclass counts as "buff" too, whatever the
-- description says. English descriptions only.
-- Also returns the use spell's name and ID, to match against your auras.
local kinds = {}
local function consumable_kind(id, subclass_id)
  local known = kinds[id]
  if known ~= nil then
    return known.kind, known.name, known.spell
  end
  local get = C_Item and C_Item.GetItemSpell or GetItemSpell
  local name, spell = get(id)
  if not spell then
    return false -- not loaded yet, or no use spell; asked again next time
  end
  if BUFF_SUBCLASS[subclass_id] then
    kinds[id] = { kind = "buff", name = name, spell = spell }
    return "buff", name, spell
  end
  local describe = C_Spell and C_Spell.GetSpellDescription or GetSpellDescription
  local text = describe and describe(spell)
  if not text or text == "" then
    if C_Spell and C_Spell.RequestLoadSpellData then
      C_Spell.RequestLoadSpellData(spell)
    end
    return false
  end
  text = text:lower()
  local minutes = 0
  for n in text:gmatch("(%d+) ho?u?rs?") do
    minutes = math.max(minutes, tonumber(n) * 60)
  end
  for n in text:gmatch("(%d+) min") do
    minutes = math.max(minutes, tonumber(n))
  end
  local kind = false
  if text:find("well fed", 1, true) then
    kind = "food"
  elseif minutes >= 10 and text:find("weapon", 1, true) then
    kind = "weapon"
  elseif minutes >= 10 then
    kind = "buff"
  end
  kinds[id] = { kind = kind, name = name, spell = spell }
  return kind, name, spell
end

-- A buff on you by spell ID or name.
local function has_buff(name, spell)
  for _, aura in ipairs(buffs_of("player") or {}) do
    if (spell and aura.spell == spell) or aura.name == name then
      return true
    end
  end
  return false
end

-- Whether `name` holds any of `parts`, ignoring case.
local function holds(name, parts)
  if not name then
    return false
  end
  name = name:lower()
  for _, part in ipairs(parts or {}) do
    if name:find(part:lower(), 1, true) then
      return true
    end
  end
  return false
end

-- Whether a consumable is for another role (cfg.consumables_skip): its
-- use spell's description holds one of the words listed for your role
-- (ns.is_healer). A description not loaded yet keeps it for now.
local descriptions = {}
local function for_other_role(spell, skip)
  if not (spell and skip and skip[1]) then
    return false
  end
  local text = descriptions[spell]
  if not text then
    local describe = C_Spell and C_Spell.GetSpellDescription or GetSpellDescription
    text = describe and describe(spell)
    if not text or text == "" then
      return false
    end
    descriptions[spell] = text
  end
  return holds(text, skip)
end

-- --- Stat values, as Consumabuddy ranks them ---------------------------------

-- LibForeverData-1.0 (embedded by Consumabuddy) holds each buff
-- consumable's stats and a stat-value profile per class and spec. A
-- consumable is for you when Consumabuddy would list it: among the best
-- TOP of its section for your profile and level, with a score above 0
-- (Core:Profile, Core:Score, Core:Ranked, Core:Shown). Without the
-- library, or for an item it doesn't list, the words in consumables_skip
-- decide instead.

-- Health regeneration (Troll's Blood) has no stat value, but its elixir
-- stacks with the others: the best one you can use is always listed
-- (Consumabuddy's Core:BestRegen).
--
-- Weapon buffs that fit only some weapons (item.weapons, subclass IDs)
-- count only when one fits a weapon you hold (Core:FitsWeapon).

-- Talent tab assumed before the first point (Consumabuddy's startTree).
local START_TREE = {
  DRUID = 2, HUNTER = 1, MAGE = 3, PALADIN = 3, PRIEST = 3, ROGUE = 2,
  SHAMAN = 2, WARLOCK = 1, WARRIOR = 1,
}
local CASTER_REFERENCE = { SpellDamage = true, HealingPower = true }
local TOP = 5
-- Enchant slots only some classes can use (Consumabuddy's slotClasses).
local SLOT_CLASSES = {
  ["Shield"] = { WARRIOR = true, PALADIN = true, SHAMAN = true },
  ["Ranged weapon"] = { HUNTER = true, WARRIOR = true, ROGUE = true },
  ["Two-hand weapon"] = { DRUID = true, HUNTER = true, MAGE = true, PALADIN = true,
                          PRIEST = true, SHAMAN = true, WARLOCK = true, WARRIOR = true },
}

local stat_data, by_id
local function consumable_data()
  if stat_data == nil then
    stat_data = LibStub and LibStub("LibForeverData-1.0", true) or false
    by_id = {}
    for _, item in ipairs(stat_data and stat_data.consumables or {}) do
      by_id[item.id] = item
    end
  end
  return stat_data or nil
end

-- Flagged as a healer (PadKeys/Config.lua role, or your group role): your
-- class's healing profile. Otherwise your talents: the profile of the tree
-- with the most points.
local function stat_profile(data)
  local _, class = UnitClass("player")
  local trees = data.trees[class]
  if not trees then
    return nil
  end
  local by_talents = data.profiles[trees[ns.talent_tree() or START_TREE[class] or 1] or trees[1]]
  if ns.flagged_healer() and not (by_talents and by_talents.reference == "HealingPower") then
    for _, id in ipairs(data.classProfiles[class] or {}) do
      local profile = data.profiles[id]
      if profile and profile.reference == "HealingPower" then
        return profile
      end
    end
  end
  return by_talents
end

-- Melee- or spell-only crit, hit and haste count only for the matching
-- kind of profile (Consumabuddy's Core:StatWeight).
local SPLIT = {
  CritMelee = { "CritRating", false }, CritSpell = { "CritRating", true },
  HitMelee = { "HitRating", false }, HitSpell = { "HitRating", true },
  HasteMelee = { "HasteRating", false }, HasteSpell = { "HasteRating", true },
}
local function score(item, profile)
  local weights = profile.weights or {}
  local caster = CASTER_REFERENCE[profile.reference] or false
  local total = 0
  for stat, amount in pairs(item.stats or {}) do
    local split = SPLIT[stat]
    local weight
    if split then
      weight = split[2] == caster and weights[split[1]] or 0
    else
      weight = weights[stat] or 0
    end
    total = total + amount * weight
  end
  return total
end

-- Whether a weapon buff fits a weapon you hold; anything fits with no
-- weapon on.
local function fits_held(item)
  if not item.weapons then
    return true
  end
  local any = false
  for _, slot in ipairs(SLOTS) do
    local weapon = GetInventoryItemID("player", slot.inv)
    if is_weapon(weapon) then
      any = true
      if weapon_fits(weapon, item.weapons) then
        return true
      end
    end
  end
  return not any
end

-- Whether your class can use an item: the client data's class mask, one
-- bit per class ID (Consumabuddy's Core:ForClass); a mage's familiar
-- scrolls are for mages only.
local function for_class(item)
  if not item.classes then
    return true
  end
  local _, _, class_id = UnitClass("player")
  return not class_id or bit.band(item.classes, 2 ^ (class_id - 1)) > 0
end

-- The IDs Consumabuddy would list for `profile` at your level: per
-- section the best TOP with a score above 0 (enchants: the best per
-- slot), and the best health regeneration. Remembered until the
-- profile, level or weapons change.
local listed, listed_key
local function listed_ids(data, profile)
  local _, class = UnitClass("player")
  local level = UnitLevel("player")
  local key = tostring(profile) .. ":" .. level .. ":" ..
              tostring((GetInventoryItemID("player", 16))) .. ":" ..
              tostring((GetInventoryItemID("player", 17)))
  if key == listed_key then
    return listed
  end
  local ranked = {}
  local regen
  for _, item in ipairs(data.consumables) do
    local allowed = (not item.slot or not SLOT_CLASSES[item.slot] or
                     SLOT_CLASSES[item.slot][class]) and for_class(item)
    local hp5 = item.stats and item.stats.HP5
    if allowed and item.level <= level and hp5 and
       (not regen or hp5 > regen.stats.HP5 or
        (hp5 == regen.stats.HP5 and item.level > regen.level)) then
      regen = item
    end
    if allowed and item.level <= level and fits_held(item) then
      ranked[item.section] = ranked[item.section] or {}
      table.insert(ranked[item.section], { item = item, score = score(item, profile) })
    end
  end
  listed, listed_key = {}, key
  for section, list in pairs(ranked) do
    table.sort(list, function(a, b)
      if a.score ~= b.score then return a.score > b.score end
      if a.item.level ~= b.item.level then return a.item.level > b.item.level end
      return a.item.name < b.item.name
    end)
    local taken, slots = 0, {}
    for _, entry in ipairs(list) do
      if entry.score > 0 then
        if section == "Enchants" then
          if not slots[entry.item.slot or ""] then
            slots[entry.item.slot or ""] = true
            listed[entry.item.id] = true
          end
        elseif taken < TOP then
          taken = taken + 1
          listed[entry.item.id] = true
        end
      end
    end
  end
  if regen then
    listed[regen.id] = true
  end
  return listed
end

-- Whether a consumable is for you: Consumabuddy's list, else the words.
local function for_you(id, spell, ids, skip)
  if ids and by_id[id] then
    return ids[id] == true
  end
  return not for_other_role(spell, skip)
end

-- How good a food is for you, to pick one when none is for you: its
-- score for your profile, 0 without one. nil when it lowers your stats
-- (Raptor Punch) or is for another role (consumables_skip).
local function food_score(id, spell, profile, skip)
  local item = by_id and by_id[id]
  if item and profile then
    local value = score(item, profile)
    return value >= 0 and value or nil
  end
  return not for_other_role(spell, skip) and 0 or nil
end

-- How good a stone, oil or scroll is for you: its score for your
-- profile, nil at 0 or below (Wizard Oil for a warrior) or when it is
-- for another role (consumables_skip); 0 without a score.
local function carried_score(id, spell, profile, skip)
  local item = by_id and by_id[id]
  if item and profile then
    local value = score(item, profile)
    return value > 0 and value or nil
  end
  return not for_other_role(spell, skip) and 0 or nil
end

-- A scroll: the scroll subclass, or an item named so (Classic item data
-- files many as plain consumables). English names only.
local function is_scroll(id, subclass_id)
  return subclass_id == 4 or (item_name(id) or ""):find("^Scroll of") ~= nil
end

-- Whether you can use a listed item yet: your level and class; an item
-- Consumabuddy doesn't list counts.
local function usable_now(id)
  local item = by_id and by_id[id]
  return not item or (item.level <= UnitLevel("player") and for_class(item))
end

-- Each consumable in your bags (once per item) whose buff you don't have,
-- and that is for you. Food is the exception: Well Fed of any kind
-- beats none (and gives more experience), so without a food that is for
-- you, the best other one you carry shows (Stamina food counts 0 for a
-- cat or a caster, but still feeds you). Stones and oils too: a weapon
-- holds one at a time, so the best one you carry that fits a bare weapon
-- shows, not the best 5 there are (a Minor Wizard Oil when Consumabuddy
-- ranks stones you don't carry above it). Scrolls too, per buff: ranks
-- of one scroll don't stack, and Consumabuddy ranks every scroll, rank
-- and familiar in one section ("Scrolls and other"), so its best 5 are
-- mostly scrolls you don't carry.
local function consumable_rows(rows)
  if not cfg.consumables or not buffs_of("player") then
    return
  end
  local roles = cfg.consumables_skip or {}
  local skip = roles[ns.is_healer() and "healer" or "other"]
  local data = cfg.stat_values ~= false and consumable_data()
  local profile = data and stat_profile(data)
  local ids = profile and listed_ids(data, profile)
  local ignored = {}
  for _, name in ipairs(cfg.consumables_ignore or {}) do
    ignored[name] = true
  end
  local seen, counts, found = {}, {}, {}
  local fed_listed, fed_best, fed_best_score = false, nil, nil
  local weapon_best, weapon_best_score, weapon_best_slot
  local scroll_best = {}
  for bag = 0, NUM_BAG_SLOTS or 4 do
    for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
      local id = C_Container.GetContainerItemID(bag, slot)
      if id then
        local info = C_Container.GetContainerItemInfo(bag, slot)
        counts[id] = (counts[id] or 0) + (info and info.stackCount or 1)
        if not seen[id] then
          seen[id] = true
          local icon, class_id, subclass_id = item_icon_class(id)
          local wanted
          if class_id == 0 and not ignored[item_name(id) or ""] then
            local kind, buff, spell = consumable_kind(id, subclass_id)
            if kind == "buff" and is_scroll(id, subclass_id) then
              -- Picked after the loop: the best one you carry per buff.
              local value = not has_buff(buff, spell) and usable_now(id) and
                            carried_score(id, spell, profile, skip)
              local best = scroll_best[buff or id]
              if value and (not best or value > best.score) then
                scroll_best[buff or id] = { id = id, score = value }
              end
            elseif kind == "buff" then
              wanted = not has_buff(buff, spell)
            elseif kind == "food" then
              wanted = not has_buff(spell_name(WELL_FED) or "Well Fed", WELL_FED)
            elseif kind == "weapon" then
              -- Picked after the loop: the best one you carry.
              local bare = bare_weapon_slot(by_id and by_id[id] and by_id[id].weapons)
              local value = bare and carried_score(id, spell, profile, skip)
              if value and (not weapon_best_score or value > weapon_best_score) then
                weapon_best, weapon_best_score, weapon_best_slot = id, value, bare
              end
            end
            local mine = wanted and for_you(id, spell, ids, skip)
            if kind == "food" and wanted then
              fed_listed = fed_listed or mine
              local value = not mine and food_score(id, spell, profile, skip)
              if value and (not fed_best_score or value > fed_best_score) then
                fed_best, fed_best_score = id, value
              end
            end
            wanted = mine
          end
          if wanted then
            found[#found + 1] = { id = id, icon = icon }
          end
        end
      end
    end
  end
  if fed_best and not fed_listed then
    local icon = item_icon_class(fed_best)
    found[#found + 1] = { id = fed_best, icon = icon }
  end
  local scrolls = {}
  for key, best in pairs(scroll_best) do
    scrolls[#scrolls + 1] = { key = tostring(key), id = best.id }
  end
  table.sort(scrolls, function(a, b) return a.key < b.key end)
  for _, scroll in ipairs(scrolls) do
    local icon = item_icon_class(scroll.id)
    found[#found + 1] = { id = scroll.id, icon = icon }
  end
  if weapon_best then
    local icon = item_icon_class(weapon_best)
    found[#found + 1] = { id = weapon_best, icon = icon, slot = weapon_best_slot }
  end
  for _, item in ipairs(found) do
    local name = item_name(item.id)
    if name then
      rows[#rows + 1] = {
        icon = item.icon,
        label = format("%s (%d)%s", name, counts[item.id],
                       item.slot and ", " .. item.slot.name:lower() or ""),
        missing = { "you" },
        count = counts[item.id] > 1 and tostring(counts[item.id]) or nil,
        -- Stones and oils go on the first bare weapon: main hand, then
        -- off hand.
        click = item.slot and
          { type = "macro",
            macrotext = format("/use %s\n/use %d", name, item.slot.inv) } or
          { type = "item", item = name },
      }
    end
  end
end

-- --- Supplies ---------------------------------------------------------------

-- Every item in your bags: counts by name, and free slots. Only plain
-- bags count free slots: a quiver, ammo pouch or soul bag (family not 0)
-- takes only its own kind.
local function bag_counts()
  local counts, free = {}, 0
  for bag = 0, NUM_BAG_SLOTS or 4 do
    local n, family = C_Container.GetContainerNumFreeSlots(bag)
    if family == 0 then
      free = free + (n or 0)
    end
    for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
      local id = C_Container.GetContainerItemID(bag, slot)
      local name = id and item_name(id)
      if name then
        local info = C_Container.GetContainerItemInfo(bag, slot)
        counts[name] = (counts[name] or 0) + (info and info.stackCount or 1)
      end
    end
  end
  return counts, free
end

-- The first item in your bags whose name holds `part` (e.g. "Instant
-- Poison"), or any poison; nil if none. For the poison click.
function ns.bag_item_named(part)
  local counts = bag_counts()
  local fallback
  for name in pairs(counts) do
    if part and name:find(part, 1, true) then
      return name
    end
    if name:find("Poison", 1, true) and not name:find("Antidote", 1, true) then
      fallback = fallback or name
    end
  end
  return fallback
end

local function is_secret(v)
  return issecretvalue and issecretvalue(v)
end

local AMMO_SLOT = 0
-- Classes that can fire a bow, gun or crossbow.
local AMMO_CLASSES = { HUNTER = true, ROGUE = true, WARRIOR = true }

-- The ammo you have equipped, or nil: slot 0 is checked for an ammo
-- item, as the slot is not ammo for every class on this client.
local function equipped_ammo()
  local id = GetInventoryItemID("player", AMMO_SLOT)
  local _, _, _, equip_loc = C_Item.GetItemInfoInstant(id or 0)
  return equip_loc == "INVTYPE_AMMO" and id or nil
end
local CALL_PET, REVIVE_PET = 883, 982

-- Ammo, reagents, durability, bag space and your pet: out of combat only.
local function supply_rows(rows, my_class)
  local s = cfg.supplies
  if not s then
    return
  end
  local counts = bag_counts()

  -- Ammo: what is in the ammo slot, counted across your bags. Always
  -- shown with s.always (as durability and bag space), yellow under
  -- ammo_low; else only under it.
  if s.ammo_low and s.ammo_low > 0 and AMMO_CLASSES[my_class] then
    if equipped_ammo() then
      local n = GetInventoryItemCount("player", AMMO_SLOT) or 0
      if s.always or n < s.ammo_low then
        rows[#rows + 1] = { icon = GetInventoryItemTexture("player", AMMO_SLOT),
                            label = "Ammo", count = tostring(n), supply = true,
                            missing = {}, warn = n < s.ammo_low }
      end
    elseif my_class == "HUNTER" then
      rows[#rows + 1] = { icon = "Interface\\Icons\\INV_Ammo_Arrow_02", label = "No ammo", missing = { "you" },
                          supply = true }
    end
  end

  -- Reagents for spells you know; `match` sums every item holding it.
  for _, r in ipairs((s.reagents or {})[my_class] or {}) do
    if not r.spell or knows(r.spell) then
      local n = 0
      for name, count in pairs(counts) do
        if name == r.item or (r.match and name:find(r.match, 1, true)) then
          n = n + count
        end
      end
      if n < (r.min or 1) then
        rows[#rows + 1] = { icon = r.icon or 134400, label = r.item or r.match,
                            count = tostring(n), supply = true, missing = {} }
      end
    end
  end


  -- Your pet, if you have one to call: missing or dead.
  if s.pet and (my_class == "HUNTER" or my_class == "WARLOCK") then
    local dead = UnitExists("pet") and UnitIsDead("pet")
    if not UnitExists("pet") or dead then
      local click
      if my_class == "HUNTER" then
        local id = (dead or not knows(CALL_PET)) and REVIVE_PET or CALL_PET
        if knows(id) then
          click = { type = "spell", spell = spell_name(id) }
        end
      elseif s.warlock_pet then
        click = { type = "spell", spell = s.warlock_pet }
      end
      if click or my_class == "WARLOCK" then
        rows[#rows + 1] = { icon = "Interface\\Icons\\Ability_Hunter_BeastCall",
                            label = dead and "Pet dead" or "No pet",
                            missing = { "you" }, click = click }
      end
    end
  end

  -- Your pet under full health: its percent on your pet heal's icon,
  -- click to heal it (Mend Pet, Health Funnel). Health is plain out of
  -- combat, when this bar shows; a secret one is skipped.
  local heal = (s.pet_heal or {})[my_class]
  if heal and knows(heal) and UnitExists("pet") and not UnitIsDead("pet") then
    local ok, cur, max = pcall(function()
      return UnitHealth("pet"), UnitHealthMax("pet")
    end)
    if ok and cur and max and not is_secret(cur) and not is_secret(max) and
       max > 0 and cur < max then
      rows[#rows + 1] = {
        icon = spell_icon(heal), label = "Pet health",
        count = format("%d%%", cur / max * 100), supply = true, warn = true,
        missing = {},
        click = { type = "spell", spell = spell_name(heal), unit = "pet" },
      }
    end
  end
end

-- --- Watched buffs ----------------------------------------------------------

local function max_level()
  local ok, level = pcall(function()
    return GetMaxPlayerLevel and GetMaxPlayerLevel() or MAX_PLAYER_LEVEL
  end)
  return ok and level or 60
end

-- The first item in your bags whose name holds any of `parts`: its name
-- and icon.
local function bag_item_holding(parts)
  if not parts then
    return nil
  end
  for bag = 0, NUM_BAG_SLOTS or 4 do
    for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
      local id = C_Container.GetContainerItemID(bag, slot)
      local name = id and item_name(id)
      if holds(name, parts) then
        return name, (item_icon_class(id))
      end
    end
  end
  return nil
end

-- The text of an aura's tooltip under its name: what it gives now, so a
-- buff that grows (Camp Benefits) reads its current state. Out of combat
-- only (the buff bar's time); nil if the client can't give it.
local function tooltip_text(aura)
  local tip = C_TooltipInfo and C_TooltipInfo.GetUnitBuffByAuraInstanceID
  if not (tip and aura.instance) then
    return nil
  end
  local ok, data = pcall(tip, "player", aura.instance)
  if not ok or not data or not data.lines then
    return nil
  end
  local lines = {}
  for i = 2, #data.lines do
    local text = data.lines[i].leftText
    if text and text ~= "" and not (issecretvalue and issecretvalue(text)) then
      lines[#lines + 1] = text
    end
  end
  return lines[1] and table.concat(lines, "\n") or nil
end

-- What an aura gives: its tooltip, else its spell's description with the
-- numbers filled in ("Stamina and Spirit increased by 12."), or nil until
-- the client has it.
local function aura_description(aura)
  local tooltip = tooltip_text(aura)
  if tooltip then
    return tooltip
  end
  local spell = aura.spell
  local describe = C_Spell and C_Spell.GetSpellDescription or GetSpellDescription
  local text = spell and describe and describe(spell)
  if not text or text == "" then
    if spell and C_Spell and C_Spell.RequestLoadSpellData then
      C_Spell.RequestLoadSpellData(spell)
    end
    return nil
  end
  return text
end

-- `text` without its sentences that hold any of `parts` (any case), line
-- by line; nil if nothing is left.
local function without_sentences(text, parts)
  if not text or not parts then
    return text
  end
  local lines = {}
  for line in text:gmatch("[^\n]+") do
    local kept = {}
    for sentence in line:gmatch("[^%.]+%.?") do
      sentence = sentence:match("^%s*(.-)%s*$")
      if sentence ~= "" and not holds(sentence, parts) then
        kept[#kept + 1] = sentence
      end
    end
    if kept[1] then
      lines[#lines + 1] = table.concat(kept, " ")
    end
  end
  return lines[1] and table.concat(lines, "\n") or nil
end

-- Buffs you want to keep an eye on out of combat (cfg.watch), e.g. the
-- sleeping bag's: its time left and stacks, also while resting. Shown
-- while you carry the item, know the spell or have the buff (and only
-- while levelling, for leveling = true). Red while missing (click uses
-- the item, else casts the spell), yellow under warn_at, grey otherwise.
local function watch_rows(rows)
  local level = UnitLevel("player") or 0
  for _, w in ipairs(cfg.watch or {}) do
    if not w.leveling or level < max_level() then
      local best
      for _, aura in ipairs(buffs_of("player") or {}) do
        if holds(aura.name, w.buff) and (not best or aura.left > best.left) then
          best = aura
        end
      end
      local item, item_icon = bag_item_holding(w.item)
      local spell = w.spell and knows(w.spell) and spell_name(w.spell)
      if best or item or spell then
        local click = item and { type = "item", item = item } or
                      spell and { type = "spell", spell = spell, unit = "player" } or nil
        local row = {
          icon = best and best.icon or item_icon or
                 (spell and spell_icon(w.spell)) or w.icon,
          label = w.label or (best and best.name) or item,
          missing = best and {} or { "you" },
          left = best and best.left or nil,
          badge = best and best.stacks and best.stacks > 1 and
            tostring(best.stacks) or nil,
          click = click,
          detail = w.describe and best and
            without_sentences(aura_description(best), w.drop) or nil,
        }
        if best and best.left >= (w.warn_at or cfg.warn_at) then
          row.supply = true
        end
        rows[#rows + 1] = row
      end
    end
  end
end

-- Your most worn item, with its icon and durability, and your free bag
-- slots: always out of combat (supplies.always), or only under their
-- limits. Yellow under their limits, grey otherwise.
local function fixed_rows()
  local s = cfg.supplies
  local rows = {}
  pcall(watch_rows, rows)
  if not s then
    return rows
  end
  local worst, worst_slot
  for slot = 1, 18 do
    local cur, max = GetInventoryItemDurability(slot)
    if cur and max and max > 0 and (not worst or cur / max < worst) then
      worst, worst_slot = cur / max, slot
    end
  end
  if worst then
    local id = GetInventoryItemID("player", worst_slot)
    rows[#rows + 1] = {
      icon = GetInventoryItemTexture("player", worst_slot),
      label = format("Most worn: %s", id and item_name(id) or "item"),
      count = format("%d%%", worst * 100), supply = true, missing = {},
      warn = worst < (s.durability_low or 0),
    }
  end
  local _, free = bag_counts()
  rows[#rows + 1] = {
    icon = "Interface\\Icons\\INV_Misc_Bag_08", label = "Free bag slots",
    count = tostring(free), supply = true, missing = {},
    warn = free < (s.bag_free_low or 0),
  }
  if not s.always then
    -- Only under their limits (watched buffs always stay).
    for i = #rows, 1, -1 do
      if rows[i].supply and not rows[i].warn and rows[i].count then
        table.remove(rows, i)
      end
    end
  end
  return rows
end

local function collect()
  wipe(aura_cache)
  local rows = {}
  local my_class = class_of("player")
  local units = group_units()
  -- How many of each class are in the group (you included).
  local counts = {}
  for _, unit in ipairs(units) do
    local class = UnitExists(unit) and UnitIsConnected(unit) and class_of(unit)
    if class then
      counts[class] = (counts[class] or 0) + 1
    end
  end
  for _, buff in ipairs(BUFFS) do
    if not cfg.ignore[buff.key] then
      local row
      if buff.caster then
        row = group_row(buff, units, counts[buff.caster] or 0)
      elseif buff.weapon then
        weapon_rows(buff, my_class, rows)
      else
        row = own_row(buff, my_class)
      end
      if row then
        rows[#rows + 1] = row
      end
      if #rows >= cfg.max_rows then
        break
      end
    end
  end
  if #rows < cfg.max_rows then
    pcall(consumable_rows, rows)
  end
  if #rows < cfg.max_rows then
    pcall(supply_rows, rows, my_class)
  end
  local fixed = fixed_rows()
  for i = #rows, cfg.max_rows - #fixed + 1, -1 do
    rows[i] = nil
  end
  for _, row in ipairs(fixed) do
    rows[#rows + 1] = row
  end
  return rows
end

-- In the PadKeys theme: the buff's name in light grey, what is wrong in
-- white.
local function row_text(row)
  local text = ns.paint(row.label, "light") .. "  "
  if row.detail then
    -- What the buff gives, on a line of its own below.
    return row_text({ label = row.label, left = row.left, badge = row.badge,
                      missing = row.missing, who = row.who }) ..
      "\n" .. ns.paint(row.detail, "white")
  end
  if row.count then
    return text .. ns.paint(row.count, "white")
  end
  local missing = row.missing or {}
  if #missing > 0 then
    local shown = {}
    for i = 1, math.min(#missing, cfg.max_names) do
      shown[i] = missing[i]
    end
    local who = table.concat(shown, ", ")
    if #missing > cfg.max_names then
      who = who .. format(" +%d", #missing - cfg.max_names)
    end
    if #missing == 1 and missing[1] == "you" then
      return text .. ns.paint("missing", "white")
    end
    return text .. ns.paint("missing: " .. who, "white")
  end
  if row.badge then
    text = text .. ns.paint(row.badge .. " stacks", "white") .. "  "
  end
  if row.left == math.huge then
    return text
  end
  text = text .. ns.paint(clock(row.left), "white")
  if row.who and row.who ~= "you" then
    text = text .. " " .. ns.paint(row.who, "light")
  end
  return text
end

-- --- Bar --------------------------------------------------------------------

-- One icon per row, side by side: a red frame when something is missing,
-- yellow with the time when it runs out, grey with a number for supplies.
-- Each icon is a secure button: clicking it casts the buff on whoever
-- needs it first, uses the consumable, puts poison on the weapon or calls
-- the pet. Its name and who is missing it show on hover. Secure buttons
-- can only change out of combat, so the bar is set up out of combat and a
-- state driver hides it as combat starts (and shows it after).
local bar = CreateFrame("Frame", "PadKeysBuffReminder", UIParent,
                        "SecureHandlerStateTemplate")
bar:SetSize(1, 1)
local ICON = cfg.icon_size or 32
local GAP = 4
-- Centred under the middle of the screen, centred over a frame (above:
-- the icons' bottom y over its top), or under a frame (its top left at
-- the frame's bottom left), offset by x, y. A named frame is looked up
-- each time the bar is drawn, so one moved in Edit Mode or dragged is
-- followed; with a list of names, the first one shown. The icons hang
-- down from the bar's top.
local function anchor_frame()
  local names = type(cfg.anchor) == "table" and cfg.anchor or { cfg.anchor }
  for _, name in ipairs(names) do
    local frame = name ~= "center" and _G[name]
    if frame and frame:IsShown() then
      return frame
    end
  end
  return nil
end

local centered
local function place()
  local frame = anchor_frame()
  centered = not frame or cfg.above
  bar:ClearAllPoints()
  if frame and cfg.above then
    bar:SetPoint("TOP", frame, "TOP", cfg.x, cfg.y + ICON)
  elseif frame then
    bar:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", cfg.x, cfg.y)
  else
    bar:SetPoint("TOP", UIParent, "CENTER", cfg.x, cfg.y)
  end
end
place()
bar:SetFrameStrata("MEDIUM")
bar:SetAlpha(0)
RegisterStateDriver(bar, "visibility", "[combat] hide; show")
local buttons = {}

local SHADES = {
  missing = { 0.9, 0.15, 0.15 },
  low = { 1, 0.8, 0.2 },
  supply = { 0.45, 0.45, 0.45 },
}

local function on_enter(self)
  if not self.row then
    return
  end
  GameTooltip:SetOwner(self, "ANCHOR_TOP")
  GameTooltip:SetText(row_text(self.row), 1, 1, 1, 1, true)
  if self.row.click then
    GameTooltip:AddLine("Click to fix", 0.6, 0.6, 0.6)
  end
  GameTooltip:Show()
end

local function button(i)
  if buttons[i] then
    return buttons[i]
  end
  local b = CreateFrame("Button", "PadKeysBuffReminderButton" .. i, bar,
                        "SecureActionButtonTemplate")
  b:SetSize(ICON, ICON)
  -- Down and up: the secure template acts on the one ActionButtonUseKeyDown
  -- picks, so an up-only click does nothing while that is on.
  b:RegisterForClicks("LeftButtonDown", "LeftButtonUp")
  b.edge = b:CreateTexture(nil, "BACKGROUND")
  b.edge:SetPoint("TOPLEFT", -2, 2)
  b.edge:SetPoint("BOTTOMRIGHT", 2, -2)
  b.edge:SetColorTexture(1, 1, 1, 1)
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetAllPoints()
  b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  ns.icon(b.icon)
  b.text = ns.text(b, cfg.size, "white", "OVERLAY", "NumberFontNormal")
  b.text:SetPoint("BOTTOMRIGHT", -1, 2)
  b.badge = ns.text(b, cfg.size - 2, "white", "OVERLAY", "NumberFontNormal")
  b.badge:SetPoint("TOPRIGHT", -1, -2)
  -- A black outline: the shadow alone is lost on a light icon.
  for _, fs in ipairs({ b.text, b.badge }) do
    local font, size = fs:GetFont()
    fs:SetFont(font, size, "OUTLINE")
  end
  b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  b:SetScript("OnEnter", on_enter)
  b:SetScript("OnLeave", GameTooltip_Hide)
  buttons[i] = b
  return b
end

-- What a click does; nil clears it.
local function set_click(b, click)
  b:SetAttribute("type", click and click.type or nil)
  b:SetAttribute("spell", click and click.spell or nil)
  b:SetAttribute("unit", click and click.unit or nil)
  b:SetAttribute("item", click and click.item or nil)
  b:SetAttribute("macrotext", click and click.macrotext or nil)
end

-- Out of combat only. Returns how many icons show.
local function draw(rows)
  if InCombatLockdown() then
    return 0
  end
  place()
  local n = #rows
  local width = n * ICON + math.max(n - 1, 0) * GAP
  for i, row in ipairs(rows) do
    local b = button(i)
    b.row = row
    b:ClearAllPoints()
    if centered then
      b:SetPoint("TOPLEFT", bar, "TOP", -width / 2 + (i - 1) * (ICON + GAP), 0)
    else
      b:SetPoint("TOPLEFT", bar, "TOPLEFT", (i - 1) * (ICON + GAP), 0)
    end
    b.icon:SetTexture(row.icon or 134400) -- question mark
    local missing = row.missing and #row.missing or 0
    local shade = row.supply and (row.warn and "low" or "supply") or
                  (missing > 0 and "missing") or "low"
    b.edge:SetVertexColor(unpack(SHADES[shade]))
    b.icon:SetDesaturated(shade == "missing")
    -- Bottom right: a count, or the time left; top right: how many miss it.
    local text = row.count
    if not text and row.left and row.left ~= math.huge then
      text = short_clock(row.left)
    end
    b.text:SetText(text or "")
    local others = missing > 1 or (missing == 1 and row.missing[1] ~= "you")
    -- A watched buff's stacks, a shield's charges, or how many miss it.
    b.badge:SetText(row.badge or (others and tostring(missing)) or "")
    set_click(b, row.click)
    b:Show()
  end
  for i = n + 1, #buttons do
    buttons[i].row = nil
    set_click(buttons[i], nil)
    buttons[i]:Hide()
  end
  return n
end

-- Fading in and out out of combat; combat itself hides the bar at once.
local fade_from, fade_to, fade_for, fade_t = 0, 0, 0, 0

local function fade_step(self, elapsed)
  fade_t = fade_t + elapsed
  local done = fade_t >= fade_for
  local p = done and 1 or fade_t / fade_for
  self:SetAlpha(fade_from + (fade_to - fade_from) * p)
  if done then
    self:SetScript("OnUpdate", nil)
  end
end

local function fade(target, duration)
  fade_from, fade_to, fade_for, fade_t = bar:GetAlpha(), target, math.max(duration or 0, 0.01), 0
  bar:SetScript("OnUpdate", fade_step)
end

-- --- Refresh ----------------------------------------------------------------

local in_combat = false
local wanted = false -- the panel has rows to show

local function refresh()
  if in_combat then
    return
  end
  local hide_now = UnitIsDeadOrGhost("player") or UnitOnTaxi("player")
  -- Resting: only durability and bag space.
  local resting = cfg.hide_resting and IsResting()
  local ok, count = pcall(function()
    if hide_now then
      return draw({})
    end
    wipe(aura_cache)
    return draw(resting and fixed_rows() or collect())
  end)
  if not ok then
    count = 0
  end
  local was = wanted
  wanted = count > 0
  if wanted and not was then
    fade(1, c.fade_in or 0.15)
  elseif not wanted and was then
    fade(0, c.fade_out or 0.6)
  end
end

local pending = false
local function refresh_soon()
  if pending or in_combat then
    return
  end
  pending = true
  C_Timer.After(0.2, function()
    pending = false
    refresh()
  end)
end

-- --- Events -----------------------------------------------------------------

local ticker
local function start_ticker()
  if not ticker then
    ticker = C_Timer.NewTicker(1, refresh)
  end
end
local function stop_ticker()
  if ticker then
    ticker:Cancel()
    ticker = nil
  end
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("GROUP_ROSTER_UPDATE")
events:RegisterEvent("UNIT_AURA")
events:RegisterEvent("UNIT_INVENTORY_CHANGED")
events:RegisterEvent("BAG_UPDATE_DELAYED")
events:RegisterEvent("SPELLS_CHANGED")
events:RegisterEvent("PLAYER_UPDATE_RESTING")
events:RegisterEvent("PLAYER_ALIVE")
events:RegisterEvent("PLAYER_DEAD")
events:RegisterEvent("PLAYER_UNGHOST")
events:SetScript("OnEvent", function(_, event, unit)
  if event == "PLAYER_REGEN_DISABLED" then
    in_combat = true
    stop_ticker()
    bar:SetAlpha(0)
  elseif event == "PLAYER_REGEN_ENABLED" then
    in_combat = false
    wanted = false
    bar:SetAlpha(0)
    refresh()
    start_ticker()
  elseif event == "PLAYER_ENTERING_WORLD" then
    in_combat = InCombatLockdown()
    if not in_combat then
      start_ticker()
      refresh_soon()
    end
  elseif event == "UNIT_AURA" then
    if unit and (unit == "player" or unit:find("^party") or unit:find("^raid")) then
      refresh_soon()
    end
  elseif event == "UNIT_INVENTORY_CHANGED" then
    if unit == "player" then
      refresh_soon()
    end
  else
    refresh_soon()
  end
end)

-- /pkstones: each stone, oil or scroll in your bags, and why the bar
-- shows it or not.
SLASH_PADKEYSSTONES1 = "/pkstones"
SlashCmdList.PADKEYSSTONES = function()
  for _, slot in ipairs(SLOTS) do
    local item = GetInventoryItemID("player", slot.inv)
    local class_id, subclass_id
    if item then
      class_id, subclass_id = select(2, item_icon_class(item))
    end
    ns.say(format("%s: item %s, class %s, subclass %s, enchant %s", slot.name,
                  tostring(item), tostring(class_id), tostring(subclass_id),
                  tostring(enchant_left(slot, TEMPORARY))))
  end
  local data = cfg.stat_values ~= false and consumable_data()
  local profile = data and stat_profile(data)
  ns.say(format("level %d, profile %s, healer %s", UnitLevel("player"),
                profile and profile.label or "none", tostring(ns.is_healer())))
  local seen = {}
  for bag = 0, NUM_BAG_SLOTS or 4 do
    for bag_slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
      local id = C_Container.GetContainerItemID(bag, bag_slot)
      if id and not seen[id] then
        seen[id] = true
        local _, class_id, subclass_id = item_icon_class(id)
        local kind, buff, spell
        if class_id == 0 then
          kind, buff, spell = consumable_kind(id, subclass_id)
        end
        local item = by_id and by_id[id]
        if kind == "buff" and is_scroll(id, subclass_id) then
          ns.say(format("%s (%d): scroll, buff %s on %s, usable %s, score %s",
                        item_name(id) or "?", id, tostring(buff),
                        tostring(has_buff(buff, spell)), tostring(usable_now(id)),
                        tostring(carried_score(id, spell, profile,
                          (cfg.consumables_skip or {})[ns.is_healer() and "healer" or "other"]))))
        elseif kind == "weapon" or (item and item.weapons) then
          local slot = bare_weapon_slot(item and item.weapons)
          ns.say(format("%s (%d): kind %s, bare weapon it fits %s, score %s",
                        item_name(id) or "?", id, tostring(kind),
                        slot and slot.name or "none",
                        tostring(carried_score(id, spell, profile,
                          (cfg.consumables_skip or {})[ns.is_healer() and "healer" or "other"]))))
        end
      end
    end
  end
end
