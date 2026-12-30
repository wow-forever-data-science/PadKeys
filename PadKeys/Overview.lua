-- The PadKeys page in Options > AddOns (Options.lua): a sketch of the
-- screen with each addon's part as a box where it shows. Hover a box: its
-- addon and what it does. Click it: that addon's settings open in a panel
-- beside the box; click the box again, or the empty screen, to close it.
--
-- Everything here is our own frames inside the Settings panel's canvas,
-- so nothing of Blizzard's is clicked or opened from addon code.
--
-- A box of an addon that is off is dimmed; one without settings
-- (Tracking) only has a tooltip.

local ns = PadKeys
if not (Settings and Settings.RegisterCanvasLayoutCategory) then
  return
end

-- Each part: page title (as given to ns.options_page; false: no page),
-- addon folder, short label, what it does, and its box on the screen as
-- fractions from the top left (x, y, width, height).
local PARTS = {
  { "Portrait", "PadKeys_Portrait", "Portrait",
    "Your stance, form, seal, aspect or aura in place of your portrait.",
    0.02, 0.03, 0.17, 0.09 },
  { "Targeting", "PadKeys_Targeting", "Targeting",
    "Party and raid cycling, target yourself or the tank, F attacks in " ..
    "combat, ally mode.",
    0.02, 0.17, 0.10, 0.36 },
  { "Cursor: quests", "PadKeys_Cursor", "Quests",
    "NPC dialogs and quests with F and Esc.",
    0.15, 0.17, 0.14, 0.30 },
  { false, "PadKeys_Tracking", "Tracking",
    "What you track as a badge on the minimap. No settings.",
    0.85, 0.03, 0.13, 0.22 },
  { "Combat", "PadKeys_Combat", "Combat",
    "\"Combat\" and \"Out of Combat\" in the middle of the screen, the " ..
    "damage meter cleared per fight, missing long buffs out of combat.",
    0.38, 0.10, 0.24, 0.07 },
  { "Auras", "PadKeys_Auras", "Auras",
    "Step through your target's auras (Cmd+wheel) and your debuffs " ..
    "(Ctrl+wheel), with a tooltip.",
    0.43, 0.24, 0.13, 0.05 },
  { "Combat text", "PadKeys_CombatText", "Text",
    "Your crits and misses beside the target's nameplate; the hits you " ..
    "take lower right of the mouse.",
    0.57, 0.22, 0.08, 0.09 },
  { "Radials", "PadKeys_Radial", "Radials",
    "Rings of actions at the mouse: G consumables, Cmd+G Bar 8, Shift+G " ..
    "markers, Ctrl+G main menu.",
    0.30, 0.38, 0.12, 0.21 },
  { "Ready flash", "PadKeys_Ready", "Ready",
    "A spell flashes above the mouse as it becomes ready.",
    0.52, 0.36, 0.07, 0.08 },
  { "Not ready flash", "PadKeys_NotReady", "Not ready",
    "A key pressed on cooldown or out of range flashes its icon and time " ..
    "above the mouse.",
    0.60, 0.36, 0.09, 0.08 },
  { "Readout", "PadKeys_Readout", "Readout",
    "At the mouse: the pointer, cast ring, swing timer, health and mana, " ..
    "power ring, big cooldowns, tracked buffs, debuffs, totems, warnings.",
    0.52, 0.46, 0.17, 0.20 },
  { "Cursor", "PadKeys_Cursor", "Cursor",
    "The UI cursor: windows, unit frames and buffs with the pad keys.",
    0.75, 0.32, 0.17, 0.34 },
  { "Look", "PadKeys_Look", "Look",
    "Every font in the theme font, and chat on a black background.",
    0.02, 0.62, 0.25, 0.26 },
  { "Cooldown Manager", "PadKeys_Cooldowns", "Cooldowns",
    "Blizzard's Cooldown Manager in the PadKeys look.",
    0.37, 0.70, 0.26, 0.08 },
  { "Combo points", "PadKeys_Combo", "Combo",
    "Combo points as pips above the bar.",
    0.43, 0.80, 0.14, 0.05 },
  { "Totem bar", "PadKeys_Totems", "Totems",
    "Blizzard's totem bar in the PadKeys look.",
    0.27, 0.87, 0.08, 0.09 },
  { "Bar", "PadKeys_Bar", "Bar",
    "One bar that shows the layer you hold (Cmd, Shift, Option, Ctrl).",
    0.36, 0.87, 0.28, 0.09 },
  { "Fading bars", "PadKeys_Fade", "Fading",
    "Action bars, micro menu, bags, unit frames, chat and the quest " ..
    "tracker fade out until you need them.",
    0.70, 0.87, 0.28, 0.09 },
}

local SCREEN_W, SCREEN_H = 600, 338
local PANEL_W = 300
local GAP = 8

local frame = CreateFrame("Frame")
ns.overview_frame = frame

local title = ns.text(frame, 16, "white")
title:SetPoint("TOPLEFT", 16, -16)
title:SetText("PadKeys")
local hint = ns.text(frame, 12, "light")
hint:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
hint:SetText("Click a part of the screen for its settings.")

local screen = CreateFrame("Frame", nil, frame)
screen:SetSize(SCREEN_W, SCREEN_H)
screen:SetPoint("TOPLEFT", hint, "BOTTOMLEFT", 0, -12)
local screen_back = screen:CreateTexture(nil, "BACKGROUND")
screen_back:SetAllPoints()
screen_back:SetColorTexture(0.06, 0.06, 0.06, 1)

local base = ns.text(frame, 11, "light")
base:SetPoint("TOPLEFT", screen, "BOTTOMLEFT", 0, -10)
base:SetWidth(SCREEN_W)
base:SetJustifyH("LEFT")
base:SetText("PadKeys itself has the key layout (PadKeys/Config.lua), the " ..
             "F1 key map and /padkeys. PadKeys_Debug saves errors (/pkdebug).")

-- --- The settings panel -----------------------------------------------------

local panel = CreateFrame("Frame", nil, frame)
panel:SetWidth(PANEL_W)
panel:SetFrameLevel(screen:GetFrameLevel() + 20)
panel:EnableMouse(true)
panel:Hide()
local edge = panel:CreateTexture(nil, "BACKGROUND")
edge:SetAllPoints()
edge:SetColorTexture(0.7, 0.7, 0.7, 1)
local fill = panel:CreateTexture(nil, "BORDER")
fill:SetPoint("TOPLEFT", 1, -1)
fill:SetPoint("BOTTOMRIGHT", -1, 1)
fill:SetColorTexture(0.03, 0.03, 0.03, 0.97)

panel.title = ns.text(panel, 14, "white")
panel.title:SetPoint("TOPLEFT", 12, -10)
panel.about = ns.text(panel, 11, "light")
panel.about:SetPoint("TOPLEFT", 12, -30)
panel.about:SetPoint("RIGHT", -12, 0)
panel.about:SetJustifyH("LEFT")

local scroll = CreateFrame("ScrollFrame", nil, panel,
                           "UIPanelScrollFrameTemplate")
scroll:SetPoint("BOTTOMRIGHT", -30, 42)
local CONTENT_W = PANEL_W - 12 - 30

local function button(text, x, on_click)
  local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  b:SetSize(90, 22)
  b:SetPoint("BOTTOMLEFT", x, 10)
  b:SetText(text)
  b:SetScript("OnClick", on_click)
  return b
end

local open_page -- the page on show
button("Defaults", 12, function()
  if open_page and open_page.reset then
    open_page.reset()
  end
end)
button("Reload UI", 110, function()
  ReloadUI()
end)

-- A page's widgets, built the first time it opens.
local function content(page)
  if not page.content then
    page.content = CreateFrame("Frame", nil, scroll)
    page.content:SetWidth(CONTENT_W)
    local height, refresh, reset = ns.build_options(page, page.content,
                                                    CONTENT_W)
    page.content:SetHeight(math.max(height, 1))
    page.refresh, page.reset = refresh, reset
  end
  return page.content
end

-- --- Boxes ------------------------------------------------------------------

local boxes = {}
local selected -- the box whose panel is open

local function shade(box)
  local v = (box.hot or box == selected) and 0.32 or 0.18
  box.fill:SetColorTexture(v, v, v, box.loaded and 1 or 0.35)
  local e = box == selected and 1 or 0.45
  box.edge:SetColorTexture(e, e, e, 1)
  box.label:SetAlpha(box.loaded and 1 or 0.4)
end

local function close()
  local was = selected
  selected = nil
  if open_page then
    open_page.shown = false
    if open_page.content then
      open_page.content:Hide()
    end
    open_page = nil
  end
  panel:Hide()
  if was then
    shade(was)
  end
end

-- The panel beside `box`: right of it on the left half of the screen,
-- left of it on the right half, its top level with the box's, kept
-- inside the page.
local function place(box, height)
  local top = screen:GetTop() and frame:GetTop() and
              (frame:GetTop() - screen:GetTop()) or 60
  local left = 16
  local frame_w = frame:GetWidth() > 0 and frame:GetWidth() or 640
  local frame_h = frame:GetHeight() > 0 and frame:GetHeight() or 560
  height = math.min(height, frame_h - 2 * GAP)
  local bx, by = box.x * SCREEN_W, box.y * SCREEN_H
  local bw = box.w * SCREEN_W
  local x
  if bx + bw / 2 < SCREEN_W / 2 then
    x = left + bx + bw + GAP
  else
    x = left + bx - GAP - PANEL_W
  end
  x = math.max(GAP, math.min(x, frame_w - PANEL_W - GAP))
  local y = math.max(GAP, math.min(top + by, frame_h - GAP - height))
  panel:ClearAllPoints()
  panel:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -y)
  panel:SetHeight(height)
end

local function open(box)
  local page = ns.option_pages[box.page]
  close()
  selected = box
  open_page = page
  panel.title:SetText(box.addon)
  panel.about:SetText(box.text)
  local about_h = panel.about:GetStringHeight() or 14
  scroll:ClearAllPoints()
  scroll:SetPoint("TOPLEFT", 12, -(36 + about_h + 10))
  scroll:SetPoint("BOTTOMRIGHT", -30, 42)
  local child = content(page)
  scroll:SetScrollChild(child)
  child:Show()
  scroll:SetVerticalScroll(0)
  page.refresh()
  page.shown = true
  place(box, 36 + about_h + 10 + child:GetHeight() + 52)
  panel:Show()
  shade(box)
end

local function tooltip(box)
  GameTooltip:SetOwner(box, "ANCHOR_RIGHT")
  GameTooltip:AddLine(box.addon, 1, 1, 1)
  GameTooltip:AddLine(box.text, 0.8, 0.8, 0.8, true)
  local how
  if not box.loaded then
    how = "Off: turn it on under AddOns at the character screen."
  elseif box.page and ns.option_pages[box.page] then
    how = box == selected and "Click to close its settings." or
          "Click: its settings, beside it."
  end
  if how then
    GameTooltip:AddLine(how, 0.6, 0.6, 0.6, true)
  end
  GameTooltip:Show()
end

for _, part in ipairs(PARTS) do
  local page, addon, label, text, x, y, w, h = unpack(part)
  local box = CreateFrame("Button", nil, screen)
  box:SetPoint("TOPLEFT", x * SCREEN_W, -y * SCREEN_H)
  box:SetSize(w * SCREEN_W, h * SCREEN_H)
  box.page, box.addon, box.text = page, addon, text
  box.x, box.y, box.w = x, y, w
  box.edge = box:CreateTexture(nil, "BACKGROUND")
  box.edge:SetAllPoints()
  box.fill = box:CreateTexture(nil, "BORDER")
  box.fill:SetPoint("TOPLEFT", 1, -1)
  box.fill:SetPoint("BOTTOMRIGHT", -1, 1)
  box.label = ns.text(box, 10, "white")
  box.label:SetPoint("CENTER")
  box.label:SetText(label)
  box.loaded = true
  shade(box)
  box:SetScript("OnEnter", function(self)
    self.hot = true
    shade(self)
    tooltip(self)
  end)
  box:SetScript("OnLeave", function(self)
    self.hot = false
    shade(self)
    GameTooltip:Hide()
  end)
  box:SetScript("OnClick", function(self)
    if self == selected then
      close()
    elseif self.loaded and self.page and ns.option_pages[self.page] then
      open(self)
    end
    tooltip(self)
  end)
  boxes[#boxes + 1] = box
end

-- A click on the empty screen closes the panel.
screen:EnableMouse(true)
screen:SetScript("OnMouseDown", close)

frame:SetScript("OnHide", function()
  close()
  GameTooltip:Hide()
end)
frame:SetScript("OnShow", function()
  local loaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
  for _, box in ipairs(boxes) do
    box.loaded = loaded(box.addon) and true or false
    shade(box)
  end
end)
