-- Blizzard's damage meter is cleared as you enter combat, so it shows the
-- fight you are in (Config.lua, reset_meter). The same call as its own
-- "Reset all sessions" menu entry; it takes no arguments and touches no
-- secret values, so addon code may make it in combat.

local ns = PadKeys
local c = ns.config.combat
if not (c.reset_meter and C_DamageMeter and
        C_DamageMeter.ResetAllCombatSessions) then
  return
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:SetScript("OnEvent", function()
  pcall(C_DamageMeter.ResetAllCombatSessions)
end)
