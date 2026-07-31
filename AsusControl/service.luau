--!nonstrict

local FAN_PROFILES = {
  Quiet = true,
  Balanced = true,
  Performance = true,
}

local GRAPHICS_MODES = {
  Integrated = true,
  Hybrid = true,
}

local fanProfile = ""
local fanAvailable = false
local fanPending = false
local fanQueryPending = false

local gfxMode = ""
local gfxAvailable = false
local gfxPending = false
local gfxQueryPending = false
local gfxAwaitingLogout = false
local gfxRequestedMode = ""

local lastStatusKey = ""

local function trim(value)
  return (value or ""):match("^%s*(.-)%s*$") or ""
end

local function normalizeFanProfile(output)
  local candidate = (output or ""):match("[Aa]ctive%s+[Pp]rofile:%s*([%a_-]+)")
  local lowered = (candidate or trim(output)):lower()

  if lowered:find("quiet", 1, true) then
    return "Quiet"
  elseif lowered:find("balanced", 1, true) then
    return "Balanced"
  elseif lowered:find("performance", 1, true) then
    return "Performance"
  end
  return nil
end

local function normalizeGraphicsMode(output)
  local lowered = trim(output):lower()
  if lowered:find("integrated", 1, true) then
    return "Integrated"
  elseif lowered:find("hybrid", 1, true) then
    return "Hybrid"
  end
  return nil
end

local function publishStatus()
  local statusKey = table.concat({
    fanProfile,
    fanAvailable and "1" or "0",
    fanPending and "1" or "0",
    gfxMode,
    gfxAvailable and "1" or "0",
    gfxPending and "1" or "0",
    gfxAwaitingLogout and "1" or "0",
  }, "/")

  if statusKey == lastStatusKey then
    return
  end
  lastStatusKey = statusKey

  noctalia.state.set("status", {
    fanProfile = fanProfile,
    fanAvailable = fanAvailable,
    fanPending = fanPending,
    gfxMode = gfxMode,
    gfxAvailable = gfxAvailable,
    gfxPending = gfxPending,
    gfxAwaitingLogout = gfxAwaitingLogout,
  })
end

local function refreshFanProfile()
  if fanQueryPending or fanPending then
    return
  end

  fanQueryPending = true
  local started = noctalia.runAsync("asusctl profile get", function(result)
    fanQueryPending = false
    if fanPending then
      return
    end

    local parsed = result.exitCode == 0 and normalizeFanProfile(result.stdout) or nil
    fanAvailable = parsed ~= nil
    if parsed then
      fanProfile = parsed
    end
    publishStatus()
  end)

  if not started then
    fanQueryPending = false
    fanAvailable = false
    publishStatus()
  end
end

local function refreshGraphicsMode()
  if gfxQueryPending or gfxPending or gfxAwaitingLogout then
    return
  end

  gfxQueryPending = true
  local started = noctalia.runAsync("supergfxctl -g", function(result)
    gfxQueryPending = false
    if gfxPending or gfxAwaitingLogout then
      return
    end

    local parsed = result.exitCode == 0 and normalizeGraphicsMode(result.stdout) or nil
    gfxAvailable = parsed ~= nil
    if parsed then
      gfxMode = parsed
    end
    publishStatus()
  end)

  if not started then
    gfxQueryPending = false
    gfxAvailable = false
    publishStatus()
  end
end

local function setFanProfile(profile)
  if not FAN_PROFILES[profile] or fanPending or profile == fanProfile then
    return
  end

  local previousProfile = fanProfile
  fanProfile = profile
  fanPending = true
  publishStatus()

  local started = noctalia.runAsync("asusctl profile set " .. profile, function(result)
    fanPending = false
    if result.exitCode ~= 0 then
      fanProfile = previousProfile
      noctalia.notifyError(
        noctalia.tr("title"),
        noctalia.tr("notification.fan_failed", { profile = profile })
      )
    end
    publishStatus()
    refreshFanProfile()
  end)

  if not started then
    fanProfile = previousProfile
    fanPending = false
    publishStatus()
    noctalia.notifyError(
      noctalia.tr("title"),
      noctalia.tr("notification.fan_failed", { profile = profile })
    )
  end
end

local function requestNiriLogout()
  local started = noctalia.runAsync("niri msg action quit", function(result)
    if result.exitCode ~= 0 then
      noctalia.notifyError(
        noctalia.tr("title"),
        noctalia.tr("notification.logout_failed")
      )
    end
  end)

  if not started then
    noctalia.notifyError(
      noctalia.tr("title"),
      noctalia.tr("notification.logout_failed")
    )
  end
end

local function setGraphicsMode(mode)
  if not GRAPHICS_MODES[mode]
    or gfxPending
    or mode == gfxMode
  then
    return
  end

  if gfxAwaitingLogout then
    if mode == gfxRequestedMode then
      requestNiriLogout()
    end
    return
  end

  gfxPending = true
  publishStatus()

  local started = noctalia.runAsync("supergfxctl -m " .. mode, function(result)
    gfxPending = false
    if result.exitCode ~= 0 then
      publishStatus()
      noctalia.notifyError(
        noctalia.tr("title"),
        noctalia.tr("notification.graphics_failed", { mode = mode })
      )
      return
    end

    -- The new mode takes effect only after logout. Keep showing the current
    -- mode, remember the request, and stop polling until the session ends.
    gfxRequestedMode = mode
    gfxAvailable = true
    gfxAwaitingLogout = true
    publishStatus()
    requestNiriLogout()
  end, 60000)

  if not started then
    gfxPending = false
    publishStatus()
    noctalia.notifyError(
      noctalia.tr("title"),
      noctalia.tr("notification.graphics_failed", { mode = mode })
    )
  end
end

local function handleCommand(command)
  if type(command) ~= "table" then
    return
  end

  if command.action == "set-fan" then
    setFanProfile(tostring(command.value or ""))
  elseif command.action == "set-graphics" then
    setGraphicsMode(tostring(command.value or ""))
  elseif command.action == "refresh" then
    refreshFanProfile()
    refreshGraphicsMode()
  end
end

noctalia.setUpdateInterval(3000)
noctalia.state.watch("command", handleCommand)

function update()
  refreshFanProfile()
  refreshGraphicsMode()
end

publishStatus()
refreshFanProfile()
refreshGraphicsMode()
