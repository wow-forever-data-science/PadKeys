-- The PadKeys entry in the game's Options, under AddOns: one page, a
-- sketch of the screen (Overview.lua). Click a part of it and its
-- addon's settings open beside it, as our own checkboxes, sliders and
-- buttons (built here). Each part has a Defaults button that puts it back
-- to the shipped Config.lua values.
--
-- Config.lua stays the shipped default. A value changed here is saved in
-- PadKeysDB.options (account wide), section by section, under its dotted
-- path ("ring.size"), and only while it differs from the default. Each
-- addon's Config.lua lays the saved values over its table at load
-- (ns.load_options), so the addon code reads them as if they were written
-- in Config.lua.
--
-- Most settings are read once at load: they apply after a reload (the
-- Reload UI button beside them). A setting with `live` applies at once:
-- live = true when the addon reads it as it runs, or a function that
-- applies it and returns false when it can't (a part that was off at
-- login and was never built), and a reload is suggested.
--
-- Each addon hands its settings over as it loads (ns.options_page); the
-- page goes to the Settings panel at login, once all of them are in.
-- Nothing here opens Blizzard's windows from addon code (that would taint
-- them): the page is reached through Options > AddOns.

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
           " (Reload UI beside the settings)."):format(label))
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

-- --- Pages ------------------------------------------------------------------

-- Each addon's settings by title: { title, section, config, items,
-- on_change }. The overview shows one beside its part of the sketch and
-- sets `shown` while it is open (the Readout preview follows it).
ns.option_pages = {}

local function have_settings()
  return Settings and Settings.RegisterCanvasLayoutCategory and
         Settings.RegisterAddOnCategory and true or false
end

-- A page for `section` (as given to ns.load_options), its settings
-- changing `config`. items: { key (dotted path), label, tooltip,
-- min/max/step for a number or choices ({ value, text } pairs) for a
-- string, live as above }, { header = "text" } to start a group, and
-- { edit = "list" or "map", key, label, tooltip } for a list edited as
-- text (lists: keys whose value is always a list; require: keys a filled
-- map must have; optional: an empty one is left out). on_change(key,
-- value), optional, runs after any of them changes (a preview). Returns
-- the page.
function ns.options_page(title, section, config, items, on_change)
  if not (have_settings() and defaults[section]) then
    return
  end
  local page = { title = title, section = section, config = config,
                 items = items, on_change = on_change }
  ns.option_pages[title] = page
  return page
end

-- --- Settings beside the sketch ---------------------------------------------

-- get and set of one plain setting (boolean, number, string), with its
-- default and type; nil for anything else.
local function accessors(page, item)
  local section, config = page.section, page.config
  local default = get_path(defaults[section], item.key)
  local kind = type(default)
  if kind ~= "boolean" and kind ~= "number" and kind ~= "string" then
    return nil
  end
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
    if page.on_change then
      page.on_change(item.key, value)
    end
  end
  return get, set, default, kind
end

local function label_of(item)
  return item.live and item.label or (item.label .. "  (reload)")
end

local function tooltip_of(item)
  local text = item.tooltip or ""
  if not item.live then
    text = text .. (text ~= "" and "\n" or "") .. "Applies after a reload."
  end
  return text
end

local function hover(row, item)
  row:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(item.label, 1, 1, 1)
    GameTooltip:AddLine(tooltip_of(item), 0.8, 0.8, 0.8, true)
    GameTooltip:Show()
  end)
  row:SetScript("OnLeave", function()
    GameTooltip:Hide()
  end)
end

local function number_text(value, step)
  if (step or 1) >= 1 then
    return ("%d"):format(value)
  end
  return ("%.2f"):format(value)
end

-- One row: a frame of `height` across `width`, its label at the top left.
local function row_frame(parent, width, height, item)
  local row = CreateFrame("Frame", nil, parent)
  row:SetSize(width, height)
  row:EnableMouse(true)
  hover(row, item)
  return row
end

local function checkbox(parent, width, item, get, set)
  local row = row_frame(parent, width, 24, item)
  local box = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
  box:SetSize(22, 22)
  box:SetPoint("LEFT", -2, 0)
  local text = ns.text(row, 12, "white")
  text:SetPoint("LEFT", box, "RIGHT", 4, 0)
  text:SetPoint("RIGHT")
  text:SetJustifyH("LEFT")
  text:SetText(label_of(item))
  box:SetScript("OnClick", function(self)
    set(self:GetChecked() and true or false)
  end)
  box:SetScript("OnEnter", function() row:GetScript("OnEnter")(row) end)
  box:SetScript("OnLeave", GameTooltip_Hide)
  return row, function()
    box:SetChecked(get())
  end
end

-- Our own slider: a hairline track and a white thumb, the value right.
local function slider(parent, width, item, get, set)
  local row = row_frame(parent, width, 38, item)
  local text = ns.text(row, 12, "white")
  text:SetPoint("TOPLEFT", 0, -2)
  text:SetText(label_of(item))
  local value = ns.text(row, 12, "light")
  value:SetPoint("BOTTOMRIGHT", 0, 4)
  value:SetWidth(44)
  value:SetJustifyH("RIGHT")

  local bar = CreateFrame("Slider", nil, row)
  bar:SetOrientation("HORIZONTAL")
  bar:SetPoint("BOTTOMLEFT", 2, 4)
  bar:SetPoint("BOTTOMRIGHT", -52, 4)
  bar:SetHeight(14)
  bar:SetMinMaxValues(item.min or 0, item.max or 100)
  bar:SetValueStep(item.step or 1)
  bar:SetObeyStepOnDrag(true)
  bar:EnableMouse(true)
  local track = bar:CreateTexture(nil, "BACKGROUND")
  track:SetPoint("LEFT")
  track:SetPoint("RIGHT")
  track:SetHeight(2)
  track:SetColorTexture(0.45, 0.45, 0.45, 1)
  local thumb = bar:CreateTexture(nil, "OVERLAY")
  thumb:SetColorTexture(1, 1, 1, 1)
  thumb:SetSize(6, 14)
  bar:SetThumbTexture(thumb)

  local filling = false
  bar:SetScript("OnValueChanged", function(_, v)
    if not filling then
      set(v)
    end
    value:SetText(number_text(get(), item.step))
  end)
  bar:SetScript("OnEnter", function() row:GetScript("OnEnter")(row) end)
  bar:SetScript("OnLeave", GameTooltip_Hide)
  return row, function()
    filling = true
    bar:SetValue(get())
    filling = false
    value:SetText(number_text(get(), item.step))
  end
end

-- A string with choices: a button showing the current one; click for the
-- next, right-click for the one before.
local function chooser(parent, width, item, get, set)
  local row = row_frame(parent, width, 26, item)
  local text = ns.text(row, 12, "white")
  text:SetPoint("LEFT")
  text:SetText(label_of(item))
  local button = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
  button:SetSize(130, 22)
  button:SetPoint("RIGHT")
  button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  local function index()
    for i, choice in ipairs(item.choices) do
      if choice[1] == get() then
        return i
      end
    end
    return 1
  end
  local function refresh()
    button:SetText(item.choices[index()][2])
  end
  button:SetScript("OnClick", function(_, mouse)
    local n = #item.choices
    local i = (index() + (mouse == "RightButton" and n - 2 or 0)) % n + 1
    set(item.choices[i][1])
    refresh()
  end)
  return row, refresh
end

local function edit_button(parent, width, page, item)
  local row = row_frame(parent, width, 26, item)
  local text = ns.text(row, 12, "white")
  text:SetPoint("LEFT")
  text:SetPoint("RIGHT", -70, 0)
  text:SetJustifyH("LEFT")
  text:SetText(item.label .. "  (reload)")
  local button = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
  button:SetSize(64, 22)
  button:SetPoint("RIGHT")
  button:SetText("Edit")
  button:SetScript("OnClick", function()
    open_editor(page.section, page.config, item)
  end)
  return row
end

local function header(parent, width, text)
  local row = CreateFrame("Frame", nil, parent)
  row:SetSize(width, 28)
  local label = ns.text(row, 13, "white")
  label:SetPoint("BOTTOMLEFT", 0, 4)
  label:SetText(text)
  local line = row:CreateTexture(nil, "ARTWORK")
  line:SetPoint("BOTTOMLEFT")
  line:SetPoint("BOTTOMRIGHT")
  line:SetHeight(1)
  line:SetColorTexture(0.35, 0.35, 0.35, 1)
  return row
end

-- Builds `page`'s settings into `parent`, `width` wide, once. Returns
-- the height they take, a refresh (widgets from the values) and a reset
-- (every plain setting back to its default; lists keep theirs: their
-- editor has its own Default).
function ns.build_options(page, parent, width)
  local y, refreshers, resets = 0, {}, {}
  for _, item in ipairs(page.items) do
    local row, refresh
    if item.header then
      row = header(parent, width, item.header)
    elseif item.edit then
      row = edit_button(parent, width, page, item)
    else
      local get, set, default, kind = accessors(page, item)
      if kind == "boolean" then
        row, refresh = checkbox(parent, width, item, get, set)
      elseif kind == "number" then
        row, refresh = slider(parent, width, item, get, set)
      elseif kind == "string" and item.choices then
        row, refresh = chooser(parent, width, item, get, set)
      end
      if row then
        resets[#resets + 1] = function()
          set(default)
        end
      end
    end
    if row then
      row:SetPoint("TOPLEFT", 0, -y)
      y = y + row:GetHeight() + 2
      refreshers[#refreshers + 1] = refresh
    end
  end
  local function refresh_all()
    for _, refresh in ipairs(refreshers) do
      refresh()
    end
  end
  local function reset_all()
    for _, reset in ipairs(resets) do
      reset()
    end
    refresh_all()
  end
  return y, refresh_all, reset_all
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self)
  self:UnregisterEvent("PLAYER_LOGIN")
  if have_settings() and ns.overview_frame then
    local root = Settings.RegisterCanvasLayoutCategory(ns.overview_frame,
                                                       "PadKeys")
    Settings.RegisterAddOnCategory(root)
  end
end)
