local ADDON, ns = ...

-- Practice and benchmarks (0.8.0).
--
-- Training dummy: a fight on a training dummy gets one chat line when it
-- ends, with your DPS, your best today and your best on a dummy for this
-- spec. Fights under MIN_DUMMY_SECONDS are shown but never count as a best.
--   CZMeterDB.dummy[specID] = { best = { dps, duration, when }, runs = { newest first, up to 20 } }
--
-- Run benchmark: after a Mythic+ key, your DPS over the whole run (HPS as a
-- healer: damage or healing done during the key, over the key's time, like
-- Warcraft Logs counts a run) against the median of the top Warcraft Logs
-- players of your spec in that dungeon this season (Benchmarks.lua, from
-- Push Planner's parse bands). Those players run much higher keys, so it's
-- a yardstick, not a grade.

local Practice = {}
ns.Practice = Practice

local PREFIX = "|cfff59e3bCZ Meter|r: "
local MIN_DUMMY_SECONDS = 20
local MAX_DUMMY_RUNS = 20
local READ_TRIES = 30

-- "Training Dummy" and the like, in every client language.
local DUMMY_WORDS = { "dummy", "puppe", "mannequin", "muñeco", "boneco", "manichino", "манекен", "木桩", "訓練假人", "허수아비" }

local function issecret(v) return issecretvalue and v ~= nil and issecretvalue(v) end

local function Lower(text)
  return (text and not issecret(text)) and text:lower() or nil
end

function Practice.IsDummyName(name)
  local lower = Lower(name)
  if not lower then return false end
  for _, word in ipairs(DUMMY_WORDS) do
    if lower:find(word, 1, true) then return true end
  end
  return false
end

local function TargetIsDummy()
  if not UnitExists("target") or UnitIsPlayer("target") then return false end
  return Practice.IsDummyName(UnitName("target"))
end

local function Spec()
  local ok, index = pcall(GetSpecialization)
  if ok and index then
    local ok2, id, name, _, _, role = pcall(GetSpecializationInfo, index)
    if ok2 and id then return id, name, role == "HEALER" end
  end
  local _, class = UnitClass("player")
  return class or "?", UnitClass("player"), false
end

-- Your total in a session, or nil while it's secret or missing.
local function MyTotal(sessionType, meterType)
  local ok, s = pcall(C_DamageMeter.GetCombatSessionFromType, sessionType, meterType)
  if not ok or type(s) ~= "table" then return nil end
  for _, src in ipairs(s.combatSources or {}) do
    if src.isLocalPlayer == true then
      if src.totalAmount == nil or issecret(src.totalAmount) then return nil end
      return src.totalAmount, s
    end
  end
  return 0, s
end

local function Short(n) return AbbreviateNumbers(math.floor((n or 0) + 0.5)) end

---------------------------------------------------------------------------
-- Training dummy
---------------------------------------------------------------------------
local onDummy = false

function Practice.CombatStarted()
  onDummy = TargetIsDummy()
end

function Practice.TargetChanged()
  if InCombatLockdown() and TargetIsDummy() then onDummy = true end
end

local function DummyBook(specID)
  CZMeterDB.dummy = CZMeterDB.dummy or {}
  local key = tostring(specID)
  CZMeterDB.dummy[key] = CZMeterDB.dummy[key] or { runs = {} }
  return CZMeterDB.dummy[key]
end

-- Records a dummy fight. Returns the chat line.
function Practice.RecordDummy(book, dps, duration, now, specName)
  local today = date("%Y-%m-%d", now)
  local bestToday
  for _, run in ipairs(book.runs) do
    if run.day == today and run.duration >= MIN_DUMMY_SECONDS then
      bestToday = math.max(bestToday or 0, run.dps)
    end
  end
  table.insert(book.runs, 1, { dps = dps, duration = duration, when = now, day = today })
  while #book.runs > MAX_DUMMY_RUNS do table.remove(book.runs) end

  local line = string.format("dummy: %s DPS over %s.", Short(dps), ns.Clock(duration))
  if duration < MIN_DUMMY_SECONDS then
    return line .. string.format(" Under %d seconds, so it doesn't count for a best.", MIN_DUMMY_SECONDS)
  end
  local old = book.best
  if not old or dps > old.dps then
    book.best = { dps = dps, duration = duration, when = now }
    if old then
      return line .. string.format(" New best for %s, up %.1f%% from %s.", specName or "this spec", (dps - old.dps) / old.dps * 100, Short(old.dps))
    end
    return line .. string.format(" First dummy best saved for %s.", specName or "this spec")
  end
  local parts = { line }
  if bestToday then parts[#parts + 1] = string.format("Best today %s.", Short(math.max(bestToday, dps))) end
  parts[#parts + 1] = string.format("Your best for %s: %s.", specName or "this spec", Short(old.dps))
  return table.concat(parts, " ")
end

local function DummyEnded(tries)
  local total, session = MyTotal(Enum.DamageMeterSessionType.Current, Enum.DamageMeterType.DamageDone)
  local duration = session and session.durationSeconds
  if not total or duration == nil or issecret(duration) then
    if (tries or 0) < 5 then C_Timer.After(1, function() DummyEnded((tries or 0) + 1) end) end
    return
  end
  if duration <= 0 or total <= 0 then return end
  local specID, specName = Spec()
  local line = Practice.RecordDummy(DummyBook(specID), total / duration, duration, time(), specName)
  if CZMeterDB.opt.dummyChat then print(PREFIX .. line) end
end

function Practice.CombatEnded()
  if not onDummy then return end
  onDummy = false
  if IsInInstance() and C_ChallengeMode and C_ChallengeMode.IsChallengeModeActive and C_ChallengeMode.IsChallengeModeActive() then return end
  DummyEnded(0)
end

function Practice.DummyLines()
  local specID, specName = Spec()
  local book = CZMeterDB.dummy and CZMeterDB.dummy[tostring(specID)]
  if not book or #book.runs == 0 then return nil, specName end
  local lines = {}
  if book.best then
    lines[#lines + 1] = string.format("best for %s: %s DPS over %s (%s)", specName or "this spec", Short(book.best.dps),
      ns.Clock(book.best.duration), date("%d %b", book.best.when))
  end
  for i, run in ipairs(book.runs) do
    if i > 10 then break end
    lines[#lines + 1] = string.format("  %s  %s DPS over %s", date("%d %b %H:%M", run.when), Short(run.dps), ns.Clock(run.duration))
  end
  return lines, specName
end

function Practice.ResetDummy()
  local specID = Spec()
  if CZMeterDB.dummy then CZMeterDB.dummy[tostring(specID)] = nil end
end

---------------------------------------------------------------------------
-- Run benchmark
---------------------------------------------------------------------------
local run -- { mapID, level, base = { damage, healing } , seconds }

local function ReadBase(tries)
  local damage = MyTotal(Enum.DamageMeterSessionType.Overall, Enum.DamageMeterType.DamageDone)
  local healing = MyTotal(Enum.DamageMeterSessionType.Overall, Enum.DamageMeterType.HealingDone)
  if damage and healing then
    run.base = { damage = damage, healing = healing }
  elseif (tries or 0) < 5 then
    C_Timer.After(1, function() if run and not run.base then ReadBase((tries or 0) + 1) end end)
  end
end

function Practice.KeyStarted()
  if not (C_ChallengeMode and C_ChallengeMode.GetActiveChallengeMapID) then return end
  local ok, mapID = pcall(C_ChallengeMode.GetActiveChallengeMapID)
  run = { mapID = ok and mapID or nil }
  -- After CZ Meter's own reset on a new key, when that's on.
  C_Timer.After(1.5, function() if run then ReadBase(0) end end)
end

-- { mapID, level, seconds } of the key just finished, or nil.
local function CompletionInfo()
  if C_ChallengeMode.GetChallengeCompletionInfo then
    local ok, info = pcall(C_ChallengeMode.GetChallengeCompletionInfo)
    if ok and type(info) == "table" and info.mapChallengeModeID then
      return info.mapChallengeModeID, info.level, (info.time or 0) / 1000
    end
  end
  if C_ChallengeMode.GetCompletionInfo then
    local ok, mapID, level, ms = pcall(C_ChallengeMode.GetCompletionInfo)
    if ok and mapID then return mapID, level, (ms or 0) / 1000 end
  end
end

-- The benchmark line, or nil when there's nothing to compare with.
function Practice.BenchmarkText(specID, specName, healer, mapID, level, seconds, mine)
  local bench = ns.BENCHMARKS and ns.BENCHMARKS.specs[specID]
  local cell = bench and bench[mapID]
  if not cell or not mine or mine <= 0 or not seconds or seconds <= 0 then return nil end
  local metric = healer and "HPS" or "DPS"
  local dungeon = C_ChallengeMode.GetMapUIInfo and C_ChallengeMode.GetMapUIInfo(mapID) or "this dungeon"
  local pct = mine / cell[2] * 100
  return string.format("%s +%d in %s: your %s %s is %d%% of the top %s players there (%s, usually at +%d).",
    dungeon, level or 0, ns.Clock(seconds), Short(mine), metric, math.floor(pct + 0.5), specName or "spec",
    Short(cell[2]), cell[1])
end

local function KeyDone(tries)
  if not run then return end
  local damage = MyTotal(Enum.DamageMeterSessionType.Overall, Enum.DamageMeterType.DamageDone)
  local healing = MyTotal(Enum.DamageMeterSessionType.Overall, Enum.DamageMeterType.HealingDone)
  if not (damage and healing) then
    if (tries or 0) < READ_TRIES then C_Timer.After(2, function() KeyDone((tries or 0) + 1) end) end
    return
  end
  local base = run.base or { damage = 0, healing = 0 }
  -- A reset during the key starts the totals again from 0.
  if damage < base.damage then base.damage = 0 end
  if healing < base.healing then base.healing = 0 end
  local specID, specName, healer = Spec()
  local amount = healer and (healing - base.healing) or (damage - base.damage)
  local seconds = run.seconds
  local text = Practice.BenchmarkText(specID, specName, healer, run.mapID, run.level, seconds, seconds and seconds > 0 and amount / seconds)
  run = nil
  if not text then return end
  CZMeterDB.lastBenchmark = text
  if CZMeterDB.opt.benchChat then print(PREFIX .. text) end
end

function Practice.KeyCompleted()
  if not run then return end
  local mapID, level, seconds = CompletionInfo()
  run.mapID, run.level, run.seconds = mapID or run.mapID, level, seconds
  C_Timer.After(2, function() KeyDone(0) end)
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_REGEN_DISABLED" then
    Practice.CombatStarted()
  elseif event == "PLAYER_REGEN_ENABLED" then
    C_Timer.After(1, Practice.CombatEnded)
  elseif event == "PLAYER_TARGET_CHANGED" then
    Practice.TargetChanged()
  elseif event == "CHALLENGE_MODE_START" then
    Practice.KeyStarted()
  elseif event == "CHALLENGE_MODE_COMPLETED" then
    Practice.KeyCompleted()
  end
end)
for _, event in ipairs({ "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "PLAYER_TARGET_CHANGED",
                         "CHALLENGE_MODE_START", "CHALLENGE_MODE_COMPLETED" }) do
  pcall(events.RegisterEvent, events, event)
end
