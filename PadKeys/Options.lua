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
    -- false over a table: a list you emptied that may be left out (your
    -- class's entry in a per-class table).
    if value == false and type(current) ~= "boolean" then
      set_path(config, path, nil)
    -- A setting whose type changed in Config.lua keeps the new default.
    elseif current == nil or type(current) == type(value) then
      set_path(config, path, value)
    end
  end
end

local reload_hint_shown = false
local function hint_reload(label)
  if not reload_hint_shown then
    reload_hint_shown = true
    print(("|cff33ff99PadKeys|r: %s and other changes apply after a reload" ..
           " (Reload UI on the page)."):format(label))
  end
end

-- --- List editor ------------------------------------------------------------

-- Lists and tables (spells to ignore, per-class spells) are edited as text
-- in a window of ours, one entry per line, opened from a button on the
-- page. edit = "list": each line a value (a number is a spell ID, else a
-- name). edit = "map": each line "key = value"; a value with commas is a
-- list, true and false are flags. Text after "--" is a comment: spell IDs
-- get their name there, to read. Saved as the other settings, after a
-- reload.

local function deep_equal(a, b)
  if type(a) ~= "table" or type(b) ~= "table" then
    return a == b
  end
  for k, v in pairs(a) do
    if not deep_equal(v, b[k]) then
      return false
    end
  end
  for k in pairs(b) do
    if a[k] == nil then
      return false
    end
  end
  return true
end

local function spell_name(id)
  local ok, name = pcall(C_Spell.GetSpellName, id)
  if ok and type(name) == "string" and not (issecretvalue and
     issecretvalue(name)) then
    return name
  end
end

local function parse_value(text, as_list)
  text = strtrim(text)
  if text:find(",") or as_list then
    local out = {}
    for part in text:gmatch("[^,]+") do
      out[#out + 1] = parse_value(part)
    end
    return out
  end
  if text == "true" then
    return true
  elseif text == "false" then
    return false
  end
  return tonumber(text) or text
end

local function show_value(v)
  if type(v) == "table" then
    local parts = {}
    for _, x in ipairs(v) do
      parts[#parts + 1] = tostring(x)
    end
    return table.concat(parts, ", ")
  end
  return tostring(v)
end

local function with_name(text, v)
  local name = type(v) == "number" and v > 0 and spell_name(v)
  return name and (text .. "  -- " .. name) or text
end

local function to_text(value, kind)
  local lines = {}
  if type(value) ~= "table" then
    return ""
  end
  if kind == "list" then
    for _, v in ipairs(value) do
      lines[#lines + 1] = with_name(tostring(v), v)
    end
  else
    local keys = {}
    for k in pairs(value) do
      keys[#keys + 1] = k
    end
    table.sort(keys, function(a, b)
      return tostring(a) < tostring(b)
    end)
    for _, k in ipairs(keys) do
      local v = value[k]
      lines[#lines + 1] = with_name(("%s = %s"):format(tostring(k),
                                                        show_value(v)), v)
    end
  end
  return table.concat(lines, "\n")
end

-- The table the text stands for, or nil and what is wrong.
local function from_text(text, item)
  local out = {}
  local n = 0
  for line in (text .. "\n"):gmatch("([^\n]*)\n") do
    line = strtrim((line:gsub("%-%-.*$", "")))
    if line ~= "" then
      n = n + 1
      if item.edit == "list" then
        out[#out + 1] = parse_value(line)
      else
        local k, v = line:match("^([^=]-)%s*=%s*(.-)$")
        if not k or k == "" or v == "" then
          return nil, ("Line \"%s\" needs key = value."):format(line)
        end
        k = strtrim(k)
        k = tonumber(k) or k
        out[k] = parse_value(v, item.lists and item.lists[k])
      end
    end
  end
  if n > 0 then
    for _, need in ipairs(item.require or {}) do
      if out[need] == nil then
        return nil, ("Needs a line \"%s = ...\"."):format(need)
      end
    end
  end
  return out, n
end

local editor
local function make_editor()
  local f = CreateFrame("Frame", "PadKeysListEditor", UIParent,
                        "BackdropTemplate")
  f:SetSize(380, 360)
  f:SetPoint("CENTER")
  f:SetFrameStrata("FULLSCREEN_DIALOG")
  f:SetToplevel(true)
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", f.StartMoving)
  f:SetScript("OnDragStop", f.StopMovingOrSizing)
  local back = f:CreateTexture(nil, "BACKGROUND")
  back:SetAllPoints()
  back:SetColorTexture(0.05, 0.05, 0.05, 0.95)
  f.title = ns.text(f, 14, "white")
  f.title:SetPoint("TOPLEFT", 12, -10)
  f.help = ns.text(f, 11, "light")
  f.help:SetPoint("TOPLEFT", 12, -30)
  f.help:SetPoint("RIGHT", -12, 0)
  f.help:SetJustifyH("LEFT")
  f.error = ns.text(f, 11, "white")
  f.error:SetTextColor(1, 0.3, 0.3)
  f.error:SetPoint("BOTTOMLEFT", 12, 42)
  f.error:SetPoint("RIGHT", -12, 0)
  f.error:SetJustifyH("LEFT")

  local scroll = CreateFrame("ScrollFrame", nil, f,
                             "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 12, -70)
  scroll:SetPoint("BOTTOMRIGHT", -32, 60)
  local field = CreateFrame("EditBox", nil, scroll)
  field:SetMultiLine(true)
  field:SetAutoFocus(false)
  field:SetFontObject(ChatFontNormal)
  field:SetWidth(330)
  field:SetHeight(220)
  field:SetScript("OnEscapePressed", field.ClearFocus)
  scroll:SetScrollChild(field)
  f.field = field
  local field_back = f:CreateTexture(nil, "BORDER")
  field_back:SetPoint("TOPLEFT", scroll, -4, 4)
  field_back:SetPoint("BOTTOMRIGHT", scroll, 4, -4)
  field_back:SetColorTexture(0.15, 0.15, 0.15, 1)
  scroll:EnableMouse(true)
  scroll:SetScript("OnMouseDown", function()
    field:SetFocus()
  end)

  local function button(text, x, on_click)
    local b = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    b:SetSize(100, 24)
    b:SetPoint("BOTTOMLEFT", x, 12)
    b:SetText(text)
    b:SetScript("OnClick", on_click)
    return b
  end
  button("Save", 12, function()
    f.save()
  end)
  button("Default", 140, function()
    f.field:SetText(to_text(f.default, f.item.edit))
  end)
  button("Cancel", 268, function()
    f:Hide()
  end)
  f:Hide()
  -- Esc closes it (never RegisterGameMenuEscHandler: it taints).
  tinsert(UISpecialFrames, "PadKeysListEditor")
  return f
end

local function open_editor(section, config, item)
  editor = editor or make_editor()
  local f = editor
  local default = get_path(defaults[section], item.key)
  f.item, f.default = item, default
  f.title:SetText(item.label)
  f.help:SetText((item.tooltip and (item.tooltip .. "\n") or "") ..
    (item.edit == "list" and "One per line." or "One \"key = value\" per line.") ..
    " Applies after a reload.")
  f.error:SetText("")
  f.field:SetText(to_text(get_path(config, item.key), item.edit))
  f.save = function()
    local value, n = from_text(f.field:GetText(), item)
    if not value then
      f.error:SetText(n)
      return
    end
    -- Your class's entry emptied: left out, as for classes not listed.
    if n == 0 and item.optional then
      value = false
    end
    local store = saved_section(section)
    if deep_equal(value, default) or (value == false and default == nil) then
      store[item.key] = nil
    else
      store[item.key] = value
    end
    -- Shown again as saved when the editor reopens.
    set_path(config, item.key, value or nil)
    hint_reload(item.label)
    f:Hide()
  end
  f:Show()
  f.field:SetFocus()
end

local function add_edit_button(layout, section, config, item)
  if CreateSettingsButtonInitializer then
    layout:AddInitializer(CreateSettingsButtonInitializer(
      item.label .. " (reload)", "Edit", function()
        open_editor(section, config, item)
      end, item.tooltip, true))
  end
end

-- --- Pages ------------------------------------------------------------------

local root, root_layout

local function have_settings()
  return Settings and Settings.RegisterVerticalLayoutCategory and
         Settings.RegisterProxySetting and true or false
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
-- { header = "text" } to start a group, and { edit = "list" or "map",
-- key, label, tooltip } for a list edited as text (lists: keys whose value
-- is always a list; require: keys a filled map must have; optional: an
-- empty one is left out). on_change(key, value), optional,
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
    elseif item.edit then
      add_edit_button(layout, section, config, item)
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
