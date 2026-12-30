-- The golden glow (Config.lua, readout.glow): Blizzard's own spell alert,
-- the shine an action button gets when a spell procs, around a buff's icon
-- at the mouse as the buff starts, while its icon shows (glow.seconds 0;
-- a number stops it sooner).
-- - your tracked buffs (the Cooldown Manager's icons, Dock.lua): as an
--   icon shows;
-- - your timed own buffs (Totems.lua, totems.casts): as you cast one.
--
-- The glow is a frame of our own from Blizzard's template
-- (ActionButtonSpellAlertTemplate), parented to UIParent and anchored on
-- the icon, so no Blizzard frame gets a child or a changed script. An
-- icon made invisible (alpha 0: your buff on a party member,
-- PadKeys_Cooldowns own_buffs_only) shows no glow. The
-- tracked buffs' icons are only watched: a post-hook on their OnShow.
-- Nothing secret is read.

local ns = PadKeys
local c = ns.config.readout
local g = c.glow
ns.glow = function() end
if not (g and g.enabled) then
  return
end

-- Blizzard's alert is drawn for a 36 pixel button: the loop fills 1.4
-- times the button, the opening burst 150 pixels.
local BUTTON = 36
local START = 150

local function editing()
  return EditModeManagerFrame and EditModeManagerFrame.IsEditModeActive and
         EditModeManagerFrame:IsEditModeActive()
end

local glows = {} -- icon frame -> its glow

local function stop(f)
  f.ProcStartAnim:Stop()
  f.ProcLoop:Stop()
  f.target = nil
  f:Hide()
end

local function make()
  local ok, f = pcall(CreateFrame, "Frame", nil, UIParent,
                      "ActionButtonSpellAlertTemplate")
  if not (ok and f and f.ProcStartAnim and f.ProcLoop) then
    return nil
  end
  f:EnableMouse(false)
  f:SetScript("OnUpdate", function(self)
    local target = self.target
    if not target or (self.ends and GetTime() >= self.ends) or
        not target:IsVisible() then
      stop(self)
      return
    end
    -- A buff on someone else (Renew on a party member): PadKeys_Cooldowns
    -- gives its icon alpha 0, and the glow keeps away with it.
    self:SetAlpha(target:GetAlpha() > 0.01 and 1 or 0)
  end)
  return f
end

-- Glows around `target` while it shows, or `seconds` (glow.seconds;
-- 0: while it shows).
function ns.glow(target, seconds)
  if not target or editing() then
    return
  end
  local f = glows[target]
  if not f then
    f = make()
    if not f then
      return
    end
    glows[target] = f
  end
  local w, h = target:GetSize()
  if not (w and w > 0 and h and h > 0) then
    return
  end
  f:SetFrameStrata(target:GetFrameStrata())
  f:SetFrameLevel(target:GetFrameLevel() + 5)
  f:SetScale(target:GetEffectiveScale() / UIParent:GetEffectiveScale())
  f:SetSize(w * 1.4, h * 1.4)
  f.ProcStartFlipbook:SetSize(w * START / BUTTON, h * START / BUTTON)
  f:ClearAllPoints()
  f:SetPoint("CENTER", target, "CENTER")
  f.target = target
  local hold = seconds or g.seconds or 0
  f.ends = hold > 0 and GetTime() + hold or nil
  f.ProcStartAnim:Stop()
  f.ProcLoop:Stop()
  f:Show()
  f.ProcStartAnim:Play()
end

-- --- Tracked buffs ----------------------------------------------------------

local viewer = c.buffs and g.tracked ~= false and BuffIconCooldownViewer
if not viewer then
  return
end

-- Icons shown in the first seconds after a loading screen were already up.
local quiet_until = 0
local hooked = {}

local function watch()
  for _, item in ipairs({ viewer:GetChildren() }) do
    if not hooked[item] and item.Icon then
      hooked[item] = true
      item:HookScript("OnShow", function(self)
        if GetTime() >= quiet_until then
          ns.glow(self)
        end
      end)
    end
  end
end

local ticker = 0
local scan = CreateFrame("Frame")
scan:SetScript("OnUpdate", function(_, elapsed)
  ticker = ticker + elapsed
  if ticker >= 0.5 then
    ticker = 0
    watch()
  end
end)
scan:RegisterEvent("PLAYER_ENTERING_WORLD")
scan:SetScript("OnEvent", function()
  quiet_until = GetTime() + 3
  watch()
end)
