--!nonstrict

local SING_BOX_UNIT = "sing-box.service"
local WIREGUARD_UNIT = "wg-quick@wg-uk.service"
local COMMAND_TIMEOUT_MS = 20000

local singBoxActive = false
local wireGuardActive = false
local singBoxAvailable = false
local wireGuardAvailable = false
local queryPending = false
local operationPending = false

local refreshStatus

local function trim(value)
  return (value or ""):match("^%s*(.-)%s*$") or ""
end

local function proxyActive()
  return singBoxActive and not wireGuardActive
end

local function updatePresentation()
  shortcut.setLabel(noctalia.tr("title"))
  shortcut.setIcon("route", "route-off")
  shortcut.setActive(proxyActive())
  shortcut.setEnabled(
    singBoxAvailable
      and wireGuardAvailable
      and not operationPending
  )
end

local function parseUnitState(result)
  if type(result) ~= "table" or result.timedOut then
    return false, false
  end

  local state = trim(result.stdout)
  if state == "active" then
    return true, true
  elseif state == "inactive"
    or state == "failed"
    or state == "activating"
    or state == "deactivating"
    or state == "reloading"
  then
    return false, true
  end

  return false, false
end

local function runSystemctl(action, unit, callback)
  local command = "sudo systemctl " .. action .. " " .. unit
  local started = noctalia.runAsync(command, function(result)
    callback(result.exitCode == 0 and not result.timedOut)
  end, COMMAND_TIMEOUT_MS)

  if not started then
    callback(false)
  end
end

local function finishOperation(errorKey)
  operationPending = false
  updatePresentation()

  if errorKey then
    noctalia.notifyError(noctalia.tr("title"), noctalia.tr(errorKey))
  end

  refreshStatus()
end

local function enableProxy()
  operationPending = true
  updatePresentation()

  runSystemctl("stop", WIREGUARD_UNIT, function(wireGuardStopped)
    if not wireGuardStopped then
      finishOperation("notification.enable_failed")
      return
    end

    runSystemctl("start", SING_BOX_UNIT, function(singBoxStarted)
      if singBoxStarted then
        finishOperation(nil)
        return
      end

      -- Restore the previous route when Sing-box cannot be started.
      runSystemctl("start", WIREGUARD_UNIT, function(_restored)
        finishOperation("notification.enable_failed")
      end)
    end)
  end)
end

local function disableProxy()
  operationPending = true
  updatePresentation()

  runSystemctl("stop", SING_BOX_UNIT, function(singBoxStopped)
    if not singBoxStopped then
      finishOperation("notification.disable_failed")
      return
    end

    runSystemctl("start", WIREGUARD_UNIT, function(wireGuardStarted)
      if wireGuardStarted then
        finishOperation(nil)
        return
      end

      -- Restore the previous route when WireGuard cannot be started.
      runSystemctl("start", SING_BOX_UNIT, function(_restored)
        finishOperation("notification.disable_failed")
      end)
    end)
  end)
end

refreshStatus = function()
  if queryPending or operationPending then
    return
  end

  queryPending = true
  local completed = 0
  local singBoxResult = nil
  local wireGuardResult = nil

  local function finishQuery()
    completed += 1
    if completed < 2 then
      return
    end

    queryPending = false
    singBoxActive, singBoxAvailable = parseUnitState(singBoxResult)
    wireGuardActive, wireGuardAvailable = parseUnitState(wireGuardResult)
    updatePresentation()
  end

  local singBoxStarted = noctalia.runAsync(
    "systemctl is-active " .. SING_BOX_UNIT,
    function(result)
      singBoxResult = result
      finishQuery()
    end,
    5000
  )
  if not singBoxStarted then
    finishQuery()
  end

  local wireGuardStarted = noctalia.runAsync(
    "systemctl is-active " .. WIREGUARD_UNIT,
    function(result)
      wireGuardResult = result
      finishQuery()
    end,
    5000
  )
  if not wireGuardStarted then
    finishQuery()
  end
end

function onClick()
  if operationPending or not singBoxAvailable or not wireGuardAvailable then
    return
  end

  if proxyActive() then
    disableProxy()
  else
    enableProxy()
  end
end

function update()
  refreshStatus()
end

noctalia.setUpdateInterval(2000)
updatePresentation()
refreshStatus()
