-- The game's arrow hidden over the 3D world (c.hide_pointer), so the
-- cast ring and the G wheel's copy are the pointer. The way is Glint's
-- (Zyra_V21, GPL v3, Pointer.lua):
-- - SetCursor ignores an addon's own image (tried in #201), so the empty
--   cursor is a fully transparent 32 px image from the game's own data;
-- - over the world the client puts its arrow back every frame and says so
--   with CURSOR_CHANGED: it is emptied again at once, and every frame;
-- - with the hardware cursor the two changes may flicker; the software
--   cursor (CVar HardwareCursor 0) draws once a frame, after the change.
--   That CVar belongs to wow-settings, so it is not set here.
--
-- Over the interface (bags, bars, windows) it hides too with
-- c.hide_pointer_ui; the ring's centre is where you click. The arrow
-- stays while something is on the cursor, while a spell waits for a
-- target, and while you turn with the mouse (the client hides it then). Nothing covers the
-- world: tooltips, mouseover, clicks and the camera work as always.

local ns = PadKeys
local c = ns.config.readout

if not c.hide_pointer then
  return
end

-- Fully transparent 32 px images; the first one the client loads stays.
local EMPTIES = {
  "Interface\\WorldMap\\Talador\\Gulrok4",
  "Interface\\AdventureMap\\Shadowlands\\Torghast\\TG93_Floor_MM\\C30",
}
local MAX_MISSES = 120  -- SetCursor may say no while the image loads

local empty = 1
local misses = 0
local hiding = false

local function over_world()
  local foci = GetMouseFoci and GetMouseFoci()
  local top = foci and foci[1]
  return top == nil or top == WorldFrame
end

local function wanted()
  return (c.hide_pointer_ui or over_world()) and not GetCursorInfo() and
         not (SpellIsTargeting and SpellIsTargeting())
end

local function put_empty()
  if SetCursor(EMPTIES[empty]) then
    misses = 0
    return
  end
  misses = misses + 1
  if misses >= MAX_MISSES and EMPTIES[empty + 1] then
    empty, misses = empty + 1, 0
  end
end

local function update()
  if IsMouselooking and IsMouselooking() then
    return
  end
  local want = wanted()
  if want then
    put_empty()
  elseif hiding then
    ResetCursor()
  end
  hiding = want
end

local driver = CreateFrame("Frame")
driver:SetScript("OnUpdate", function()
  pcall(update)
end)
for _, event in ipairs({
  "CURSOR_CHANGED", "UPDATE_MOUSEOVER_UNIT", "WORLD_CURSOR_TOOLTIP_UPDATE",
}) do
  pcall(driver.RegisterEvent, driver, event)
end
driver:SetScript("OnEvent", function()
  if hiding then
    pcall(put_empty)
  end
end)
