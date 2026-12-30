-- A sketch of the readout beside the options window, while the Readout
-- settings are open (Options.lua): drawn again from the readout config on
-- every change, so a size or place shows at once, without a reload and
-- without the mouse. The real readout at the mouse still changes after
-- Reload UI.
--
-- It draws with the readout's own images and the same sizes and places
-- as each part, in a sample state: the cast ring half full, the swing
-- hairline at 60%, health and mana at 70%, the power ring at 70%, grey question-mark icons for
-- the rows (big cooldowns, totems, tracked buffs, debuffs, missing buff,
-- pet, boss abilities, target's cast). Blizzard's tracked buffs and
-- debuffs are guessed at their default icon sizes (40 and 30 pixels)
-- times their scale. It has its own layout code: a part that changes how
-- it places itself needs the same change here.

local ns = PadKeys
local c = ns.config.readout
if not ns.options_page then
  return
end

local MEDIA = "Interface\\AddOns\\PadKeys_Readout\\Media\\"
local QUESTION = 134400
local SIZE = 440 -- the sketch's box, pixels across; what lies outside is cut

local box = CreateFrame("Frame", "PadKeysReadoutPreview", UIParent)
box:SetSize(SIZE, SIZE)
box:SetFrameStrata("DIALOG")
box:SetClampedToScreen(true)
box:SetClipsChildren(true)
box:EnableMouse(false)
box:Hide()
local back = box:CreateTexture(nil, "BACKGROUND")
back:SetAllPoints()
back:SetColorTexture(0.1, 0.1, 0.1, 0.9)
local title = ns.text(box, 12, "white")
title:SetPoint("TOPLEFT", 8, -6)
title:SetText("Preview (after Reload UI at the mouse)")

-- The readout's centre: the pointer's tip.
local centre = CreateFrame("Frame", nil, box)
centre:SetSize(1, 1)
centre:SetPoint("CENTER", 0, -8)

-- Everything drawn is kept by name and hidden before each drawing, so a
-- redraw makes nothing new once each piece exists.
local made = {}
local function piece(name, make)
  local p = made[name]
  if not p then
    p = make()
    made[name] = p
  end
  p:Show()
  return p
end

local function frame_piece(name, level)
  return piece(name, function()
    local f = CreateFrame("Frame", nil, centre)
    f:SetFrameLevel(centre:GetFrameLevel() + (level or 1))
    return f
  end)
end

local function texture_piece(name, parent, layer)
  return piece(name, function()
    return parent:CreateTexture(nil, layer or "ARTWORK")
  end)
end

-- A ring image of `size` with a fill of `share` (0 to 1), as the cast and
-- swing rings draw it: a Cooldown's ring swipe, held still.
local function ring(name, texture, size, color, alpha, track_alpha, share)
  local f = frame_piece(name, 2)
  f:SetSize(size, size)
  f:ClearAllPoints()
  f:SetPoint("CENTER", centre)
  local track = texture_piece(name .. ".track", f, "BACKGROUND")
  track:SetAllPoints()
  track:SetTexture(texture)
  track:SetVertexColor(0.85, 0.85, 0.85, track_alpha)
  local cd = piece(name .. ".fill", function()
    local cooldown = CreateFrame("Cooldown", nil, f, "CooldownFrameTemplate")
    cooldown:SetAllPoints()
    cooldown:SetDrawEdge(false)
    cooldown:SetDrawBling(false)
    cooldown:SetHideCountdownNumbers(true)
    pcall(cooldown.SetUseCircularEdge, cooldown, true)
    return cooldown
  end)
  pcall(cd.SetSwipeTexture, cd, texture)
  cd:SetSwipeColor(color[1], color[2], color[3], alpha)
  cd:SetReverse(true)
  cd:SetCooldown(GetTime() - share * 100, 100)
  pcall(cd.Pause, cd)
end

-- A grey question-mark icon in the PadKeys box, `size` across, its
-- `point` at x, y from the centre. `edge`: a coloured frame around it.
local function icon(name, size, point, x, y, edge)
  local f = frame_piece(name, 3)
  if not f.icon then
    ns.box(f, 0, c.rounded)
    f.icon = f:CreateTexture(nil, "ARTWORK")
    ns.fit_icon(f, f.icon)
    if c.rounded then
      ns.round(f, f.icon, 1)
    end
    ns.icon(f.icon)
    f.icon:SetTexture(QUESTION)
    f.icon:SetDesaturated(true)
    f.edge = f:CreateTexture(nil, "BACKGROUND", nil, -1)
    f.edge:SetPoint("TOPLEFT", -2, 2)
    f.edge:SetPoint("BOTTOMRIGHT", 2, -2)
  end
  f:SetSize(size, size)
  f:ClearAllPoints()
  f:SetPoint(point, centre, "CENTER", x, y)
  f.edge:SetShown(edge and true or false)
  if edge then
    f.edge:SetColorTexture(edge[1], edge[2], edge[3], 1)
  end
  return f
end

-- A row of `count` icons from `point` at x, y; "right" or "left" grows
-- that way from the point's side, "down" a column, "up" a stack.
local function row(name, count, size, gap, point, x, y, grow, edge)
  for i = 1, count do
    local step = (i - 1) * (size + gap)
    local dx, dy = 0, 0
    if grow == "right" then
      dx = step
    elseif grow == "left" then
      dx = -step
    elseif grow == "down" then
      dy = -step
    else
      dy = step
    end
    icon(name .. i, size, point, x + dx, y + dy, edge)
  end
end

local function draw_vitals(v)
  local size = v.size or 85
  for _, which in ipairs({ "health", "mana" }) do
    local arc = v[which]
    local color = v[which .. "_color"] or { 1, 1, 1 }
    local f = frame_piece("vitals." .. which, 1)
    f:SetSize(size, size)
    f:ClearAllPoints()
    f:SetPoint("CENTER", centre)
    local count = math.max(1, math.floor(math.abs(arc.to - arc.from) / 2.5 + 0.5))
    local step = (arc.to - arc.from) / count
    for i = 1, count do
      local t = texture_piece(("vitals.%s.%d"):format(which, i), f)
      t:SetAllPoints()
      t:SetTexture(MEDIA .. "Vital")
      t:SetRotation(math.rad(arc.from + step * (i - 0.5)))
      t:SetVertexColor(color[1], color[2], color[3])
      t:SetAlpha((i - 0.5) / count <= 0.7 and (v.alpha or 0.85)
                 or (v.track_alpha or 0.15))
    end
    -- A count that shrank leaves pieces behind; hide them.
    for i = count + 1, 200 do
      local old = made[("vitals.%s.%d"):format(which, i)]
      if not old then
        break
      end
      old:Hide()
    end
    local text = piece("vitals." .. which .. ".text", function()
      return ns.text(f, v.text_size or 12, "white")
    end)
    ns.style(text, v.text_size or 12)
    local middle = math.rad((arc.from + arc.to) / 2)
    local distance = size / 2 + (v.text_gap or 12)
    text:ClearAllPoints()
    text:SetPoint("CENTER", f, "CENTER", distance * math.cos(middle),
                  distance * math.sin(middle))
    text:SetText("70%")
  end
end

-- The power ring at 70%, in the colour of the power you use now.
local function draw_power(pw)
  local size = pw.size or 68
  local f = frame_piece("power", 1)
  f:SetSize(size, size)
  f:ClearAllPoints()
  f:SetPoint("CENTER", centre)
  local ok, _, token = pcall(UnitPowerType, "player")
  local colors = pw.colors or {}
  local color = ok and colors[token] or colors.MANA or { 0.25, 0.5, 1 }
  for i = 1, 72 do
    local t = texture_piece("power." .. i, f)
    t:SetAllPoints()
    t:SetTexture(MEDIA .. "Power")
    t:SetRotation(math.rad(90 - (i - 0.5) * 5))
    t:SetVertexColor(color[1], color[2], color[3])
    t:SetAlpha((i - 0.5) / 72 <= 0.7 and (pw.alpha or 0.85)
               or (pw.track_alpha or 0.15))
  end
end

local function draw_ring(r)
  local size = r.size or 48
  local texture = MEDIA .. (r.texture or "Ring")
  local track = r.track ~= "none" and (r.track_alpha or 0.25) or 0
  ring("ring", texture, size, r.cast_color or { 0.25, 0.6, 1 }, 1, track, 0.5)
  if r.pointer ~= false then
    local dot_size = r.pointer_size or 6
    local f = frame_piece("dot", 6)
    f:SetSize(1, 1)
    f:ClearAllPoints()
    f:SetPoint("CENTER", centre)
    local rim = r.pointer_rim or 0
    local rim_tex = texture_piece("dot.rim", f, "BACKGROUND")
    rim_tex:SetTexture(MEDIA .. "Dot")
    rim_tex:SetSize(dot_size + 2 * rim, dot_size + 2 * rim)
    rim_tex:SetPoint("CENTER")
    rim_tex:SetVertexColor(0, 0, 0, r.pointer_rim_alpha or 0.6)
    rim_tex:SetShown(rim > 0)
    local dot = texture_piece("dot.dot", f)
    dot:SetTexture(MEDIA .. "Dot")
    dot:SetSize(dot_size, dot_size)
    dot:SetPoint("CENTER")
    local pc = r.pointer_color or { 1, 1, 1 }
    dot:SetVertexColor(pc[1], pc[2], pc[3], r.pointer_alpha or 1)
  end
end

local function draw_swing(s, r)
  local size = s.size or (r.enabled and r.size) or 48
  local texture = MEDIA .. (s.size and (s.texture or "Hair") or (r.texture or "Ring"))
  ring("swing", texture, size, s.main_color or { 1, 1, 1 }, s.alpha or 0.85,
       s.track ~= "none" and (s.track_alpha or 0.2) or 0, 0.6)
end

local function draw_rows()
  local big = c.big
  if big.enabled then
    row("big", big.max or 4, big.icon_size or 34, big.gap or 3, "LEFT",
        big.x or 92, big.y or 0, big.grow == "down" and "down" or "right")
  end
  -- Tracked buffs: two icons at Blizzard's 40 pixels, times their scale.
  local buffs_right, buffs_bottom
  if c.buffs then
    local size = 40 * (c.buffs_scale or 1)
    local x, y = c.buffs_x or 62, c.buffs_y or 62
    row("buffs", 2, size, 2, c.buffs_point or "BOTTOMLEFT", x, y, "right")
    buffs_right, buffs_bottom = x + 2 * size + 2, y
  end
  local t = c.totems
  if t.enabled then
    local x, y = t.x or 62, t.y or 96
    if t.beside_buffs and buffs_right then
      x, y = buffs_right + (t.gap or 3), buffs_bottom
    end
    row("totems", 2, t.icon_size or 22, t.gap or 3, t.point or "BOTTOMLEFT",
        x, y, "right")
  end
  if c.debuffs then
    row("debuffs", 2, 30 * (c.debuffs_scale or 1), 2,
        c.debuffs_point or "RIGHT", c.debuffs_x or -96, c.debuffs_y or 0,
        "left")
  end
  local m = c.missing
  if m.enabled then
    icon("missing", m.size or 29, m.point or "BOTTOM", m.x or 0, m.y or 22,
         { 1, 0.15, 0.15 })
  end
  local p = c.pet
  if p.enabled and p.portrait ~= false then
    icon("pet", p.size or 30, "TOPRIGHT", p.x or 15, p.y or -88,
         { 1, 0.15, 0.15 })
  end
  local size = c.icon_size or 28
  if c.boss then
    row("boss", c.boss_rows or 3, size, 4, "BOTTOMRIGHT", c.boss_x or -72,
        c.boss_y or 44, "up")
  end
  if c.target_cast then
    icon("target_cast", size, "TOPLEFT", c.x or 92, (c.y or -80) + size + 4)
  end
end

local function draw()
  for _, p in pairs(made) do
    p:Hide()
  end
  if c.vitals.enabled then
    draw_vitals(c.vitals)
  end
  if c.swing.enabled then
    draw_swing(c.swing, c.ring)
  end
  if c.power and c.power.enabled then
    draw_power(c.power)
  end
  if c.ring.enabled then
    draw_ring(c.ring)
  end
  draw_rows()
end

-- The Readout settings (Options.lua's page), and whether they show now:
-- open beside the Readout box on the PadKeys page.
local page
local function on_page()
  local panel = SettingsPanel
  return page and page.shown and panel and panel:IsShown() and
         ns.overview_frame and ns.overview_frame:IsVisible() or false
end

local function follow()
  local shown = on_page()
  if shown and not box:IsShown() then
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", SettingsPanel, "TOPRIGHT", 8, 0)
    box:Show()
    draw()
  elseif not shown and box:IsShown() then
    box:Hide()
  end
end

ns.readout_preview = {
  -- After any change on the page.
  refresh = function()
    if box:IsShown() then
      draw()
    end
  end,
  -- Shows the sketch while `options` (the Readout settings) are open.
  attach = function(options)
    page = options
    local driver = CreateFrame("Frame")
    local since = 0
    driver:SetScript("OnUpdate", function(_, elapsed)
      since = since + elapsed
      if since >= 0.2 then
        since = 0
        follow()
      end
    end)
  end,
}
