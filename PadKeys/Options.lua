-- The PadKeys entry in the game's Options, under AddOns: a page per
-- addon, built with Blizzard's own settings list (checkboxes, sliders,
-- dropdowns). Blizzard's "Defaults" button on a page puts it back to the
-- shipped Config.lua values.
--
-- Config.lua stays the shipped default. A value changed here is saved in
-- PadKeysDB.options (account wide), section by section, under its dotted
-- path ("ring.size"), and only while it differs from the default. Each
-- addon's Config.lua lays the saved values over its table at load
-- (ns.load_options), so the addon code reads them as if they were written
-- in Config.lua.
--
-- Most settings are read once at load: they apply after a reload (the
-- page's Reload UI button). A setting with `live` applies at once: live =
-- true when the addon reads it as it runs, or a function that applies it
-- and returns false when it can't (a part that was off at login and was
-- never built), and a reload is suggested.
--
-- Pages are added as each addon loads; the category is handed to the
-- Settings panel at login, once all of them are in. Nothing here opens
-- Blizzard's windows from addon code (that would taint them): the page is
-- reached through Options > AddOns.

local ns = PadKeys

-- Shipped values, a deep copy per section from before the saved ones went
-- over them.
local defaults = {}

local function copy(v)
  if type(v) ~= "table" then
    return v
  end
  local out = {}
  for k, x in pairs(v) do
    out[k] = copy(x)
  end
  return out
end

local function saved_section(section)
  PadKeysDB = PadKeysDB or {}
  PadKeysDB.options = PadKeysDB.options or {}
  PadKeysDB.options[section] = PadKeysDB.options[section] or {}
  return PadKeysDB.options[section]
end

-- The table holding a dotted path's last key, and that key.
local function locate(tbl, path)
  local keys = { strsplit(".", path) }
  for i = 1, #keys - 1 do
    if type(tbl[keys[i]]) ~= "table" then
      return nil
    end
    tbl = tbl[keys[i]]
  end
  return tbl, keys[#keys]
end

local function get_path(tbl, path)
  local holder, key = locate(tbl, path)
  if holder then
    return holder[key]
  end
end

local function set_path(tbl, path, value)
  local holder, key = locate(tbl, path)
  if holder then
    holder[key] = value
  end
end

-- Lays the saved values of `section` over `config`. Called at the end of
-- an addon's Config.lua. PadKeysDB is loaded by then: PadKeys, which
-- saves it, loads before every PadKeys_* addon.
function ns.load_options(section, config)
  defaults[section] = copy(config)
  for path, value in pairs(saved_section(section)) do
    local current = get_path(config, path)
    -- A setting whose type changed in Config.lua keeps the new default.
    if current == nil or type(current) == type(value) then
      set_path(config, path, value)
    end
  end
end

-- --- Pages ------------------------------------------------------------------

local root, root_layout

local function have_settings()
  return Settings and Settings.RegisterVerticalLayoutCategory and
         Settings.RegisterProxySetting and true or false
end

local reload_hint_shown = false
local function hint_reload(label)
  if not reload_hint_shown then
    reload_hint_shown = true
    print(("|cff33ff99PadKeys|r: %s and other changes apply after a reload" ..
           " (Reload UI on the page)."):format(label))
  end
end

local function add_reload_button(layout)
  if CreateSettingsButtonInitializer then
    layout:AddInitializer(CreateSettingsButtonInitializer(
      "Apply changes", "Reload UI", ReloadUI,
      "Settings marked (reload) apply after the interface reloads.", false))
  end
end

local function add_header(layout, text)
  if CreateSettingsListSectionHeaderInitializer then
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(text))
  end
end

local function ensure_root()
  if root or not have_settings() then
    return root
  end
  root, root_layout = Settings.RegisterVerticalLayoutCategory("PadKeys")
  add_header(root_layout, "Pick an addon's page on the left.")
  add_reload_button(root_layout)
  return root
end

-- One setting on a page. item: key (dotted path), label, tooltip, and
-- min/max/step for a number or choices ({ value, text } pairs) for a
-- string; live as above.
local function add_item(category, section, config, item, on_change)
  local default = get_path(defaults[section], item.key)
  local kind = type(default)
  if kind ~= "boolean" and kind ~= "number" and kind ~= "string" then
    return
  end
  local variable = ("PADKEYS_%s_%s"):format(section, (item.key:gsub("%.", "_")))
  local tooltip = item.tooltip or ""
  if not item.live then
    tooltip = tooltip .. (tooltip ~= "" and "\n\n" or "") ..
              "Applies after a reload."
  end
  local label = item.live and item.label or (item.label .. " (reload)")

  local function get()
    local value = get_path(config, item.key)
    if value == nil then
      return default
    end
    return value
  end
  -- A slider's value on its steps, and the same as the default when it is
  -- (0.6 can come back as 0.6000001).
  local function same(a, b)
    if kind == "number" then
      return math.abs(a - b) < 1e-6
    end
    return a == b
  end
  local function set(value)
    if kind == "number" then
      local step = item.step or 1
      value = math.floor(value / step + 0.5) * step
      if same(value, default) then
        value = default
      end
    end
    if same(value, get()) then
      return
    end
    set_path(config, item.key, value)
    local store = saved_section(section)
    if value == default then
      store[item.key] = nil
    else
      store[item.key] = value
    end
    local applied = item.live == true or
                    (item.live and item.live(value) ~= false)
    if not applied then
      hint_reload(item.label)
    end
    if on_change then
      on_change(item.key, value)
    end
  end

  local var_type = ({ boolean = Settings.VarType.Boolean,
                      number = Settings.VarType.Number,
                      string = Settings.VarType.String })[kind]
  local setting = Settings.RegisterProxySetting(category, variable, var_type,
                                                label, default, get, set)
  if kind == "boolean" then
    Settings.CreateCheckbox(category, setting, tooltip)
  elseif kind == "number" then
    local options = Settings.CreateSliderOptions(item.min or 0,
                                                 item.max or 100,
                                                 item.step or 1)
    if MinimalSliderWithSteppersMixin then
      options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right)
    end
    Settings.CreateSlider(category, setting, options, tooltip)
  elseif item.choices then
    local function choices()
      local container = Settings.CreateControlTextContainer()
      for _, choice in ipairs(item.choices) do
        container:Add(choice[1], choice[2])
      end
      return container:GetData()
    end
    Settings.CreateDropdown(category, setting, choices, tooltip)
  end
end

-- A page under PadKeys for `section` (as given to ns.load_options), its
-- settings changing `config`. items: settings as add_item takes them, and
-- { header = "text" } to start a group. on_change(key, value), optional,
-- runs after any of them changes (a preview). Returns the page's category.
function ns.options_page(title, section, config, items, on_change)
  if not (ensure_root() and defaults[section]) then
    return
  end
  local category, layout = Settings.RegisterVerticalLayoutSubcategory(root,
                                                                      title)
  add_reload_button(layout)
  for _, item in ipairs(items) do
    if item.header then
      add_header(layout, item.header)
    else
      add_item(category, section, config, item, on_change)
    end
  end
  return category
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self)
  self:UnregisterEvent("PLAYER_LOGIN")
  if ensure_root() then
    Settings.RegisterAddOnCategory(root)
  end
end)
