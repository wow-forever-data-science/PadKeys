-- The quest you just accepted goes to the top of Blizzard's quest
-- tracker (Config.lua, quest.newest_first), and so does a quest whose
-- objective just moved, a looted quest item or a kill (quest.progress_first),
-- tracked if it wasn't. The tracker lists quests in
-- the order of the watch list, and a new watch goes to its end, so the
-- watches are taken off and put back with the new quest first, the rest
-- in their old order.
--
-- Those watches are temporary: an accepted quest is untracked after
-- quest.accepted_for seconds, a progressed one quest.progress_for seconds
-- after its last progress. A quest you track yourself (shift-click in the
-- quest log) stays. Blizzard's quest log keeps that apart in
-- QUEST_WATCH_LIST: a watch you make yourself never expires, one made for
-- progress has a timer. The list is only read here, never written.
--
-- Quest IDs are plain values and C_QuestLog's watch functions take them
-- from addon code. Only the tracker changes, not the quest log window.

local ns = PadKeys
local c = ns.config.quest
if not (c and (c.newest_first or c.progress_first or c.accepted_for or
               c.progress_for) and C_QuestLog and C_QuestLog.AddQuestWatch) then
  return
end

local log = C_QuestLog

local function watched()
  local ids = {}
  for i = 1, log.GetNumQuestWatches() do
    local id = log.GetQuestIDForQuestWatchIndex(i)
    if id then
      ids[#ids + 1] = id
    end
  end
  return ids
end

-- Tracked by you: Blizzard's watch for it never expires.
local function yours(quest_id)
  for _, watch in ipairs(QUEST_WATCH_LIST or {}) do
    if watch.id == quest_id then
      return watch.timer == QUEST_WATCH_NO_EXPIRE
    end
  end
  return false
end

-- Until when watch events are our own: putting watches back may fire
-- QUEST_WATCH_UPDATE for each, which must not move them in turn.
local ours_until = 0
local OURS = 0.5

local function to_top(quest_id)
  local ids = watched()
  if ids[1] == quest_id then
    return
  end
  ours_until = GetTime() + OURS
  for _, id in ipairs(ids) do
    log.RemoveQuestWatch(id)
  end
  log.AddQuestWatch(quest_id)
  for _, id in ipairs(ids) do
    if id ~= quest_id then
      log.AddQuestWatch(id)
    end
  end
end

-- untrack_at[quest ID] = when its temporary watch ends.
local untrack_at = {}

local function untrack(quest_id)
  local at = untrack_at[quest_id]
  if not at or GetTime() < at then
    return -- progressed again since, a later timer untracks it
  end
  untrack_at[quest_id] = nil
  if not yours(quest_id) then
    ours_until = GetTime() + OURS
    log.RemoveQuestWatch(quest_id)
  end
end

local function untrack_after(quest_id, seconds)
  if not seconds or yours(quest_id) then
    return
  end
  untrack_at[quest_id] = GetTime() + seconds
  C_Timer.After(seconds, function()
    pcall(untrack, quest_id)
  end)
end

-- accepted_at[quest ID] = when you took it. A watch event that comes with
-- the accept is not progress.
local accepted_at = {}
local WITH_ACCEPT = 1

local function on_accepted(quest_id)
  if c.newest_first then
    pcall(to_top, quest_id)
  end
  untrack_after(quest_id, c.accepted_for)
end

local function on_progress(quest_id)
  if GetTime() - (accepted_at[quest_id] or -math.huge) < WITH_ACCEPT then
    return
  end
  if c.progress_first then
    pcall(to_top, quest_id)
  elseif c.progress_for then
    ours_until = GetTime() + OURS
    log.AddQuestWatch(quest_id)
  end
  untrack_after(quest_id, c.progress_for)
end

local events = CreateFrame("Frame")
if c.newest_first or c.accepted_for then
  events:RegisterEvent("QUEST_ACCEPTED")
end
if c.progress_first or c.progress_for then
  events:RegisterEvent("QUEST_WATCH_UPDATE")
end
events:SetScript("OnEvent", function(_, event, quest_id)
  if type(quest_id) ~= "number" or
     (event == "QUEST_WATCH_UPDATE" and GetTime() < ours_until) then
    return
  end
  if event == "QUEST_ACCEPTED" then
    accepted_at[quest_id] = GetTime()
  end
  -- After Blizzard's own handler has added or updated the watch.
  C_Timer.After(0.2, function()
    if event == "QUEST_ACCEPTED" then
      on_accepted(quest_id)
    elseif GetTime() >= ours_until then
      on_progress(quest_id)
    end
  end)
end)
