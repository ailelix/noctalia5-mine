--!nonstrict

local isOpen = false
local requestSerial = 0
local status = {
  fanProfile = "",
  fanAvailable = false,
  fanPending = false,
  gfxMode = "",
  gfxAvailable = false,
  gfxPending = false,
  gfxAwaitingLogout = false,
}

local function sendCommand(action, value)
  requestSerial += 1
  noctalia.state.set("command", {
    action = action,
    value = value,
    serial = requestSerial,
  })
end

local function modeButton(text, glyph, active, enabled, callback)
  return ui.button({
    text = text,
    glyph = glyph,
    variant = active and "primary" or "outline",
    selected = active,
    enabled = enabled,
    flexGrow = 1,
    onClick = callback,
  })
end

local function render()
  if not isOpen then
    return
  end

  local fanEnabled = status.fanAvailable and not status.fanPending
  local gfxEnabled = status.gfxAvailable
    and not status.gfxPending

  panel.render(ui.column({ flexGrow = 1, gap = 14 }, {
    ui.row({ align = "center", justify = "space_between", gap = 8 }, {
      ui.label({
        text = noctalia.tr("title"),
        fontSize = 16,
        fontWeight = "bold",
        color = "on_surface",
        flexGrow = 1,
      }),
      ui.button({
        glyph = "close",
        variant = "ghost",
        tooltip = noctalia.tr("common.close"),
        onClick = "onCloseClicked",
      }),
    }),

    ui.column({ gap = 8 }, {
      ui.label({
        text = noctalia.tr("panel.fan_profile"),
        fontSize = 12,
        fontWeight = "medium",
        color = status.fanAvailable and "on_surface_variant" or "error",
      }),
      ui.row({ gap = 8, align = "center" }, {
        modeButton(
          noctalia.tr("profile.quiet"),
          "leaf",
          status.fanProfile == "Quiet",
          fanEnabled,
          "onQuietClicked"
        ),
        modeButton(
          noctalia.tr("profile.balanced"),
          "scale",
          status.fanProfile == "Balanced",
          fanEnabled,
          "onBalancedClicked"
        ),
        modeButton(
          noctalia.tr("profile.performance"),
          "rocket",
          status.fanProfile == "Performance",
          fanEnabled,
          "onPerformanceClicked"
        ),
      }),
    }),

    ui.separator({ thickness = 1, color = "outline/0.3" }),

    ui.column({ gap = 8 }, {
      ui.label({
        text = noctalia.tr("panel.graphics_mode"),
        fontSize = 12,
        fontWeight = "medium",
        color = status.gfxAvailable and "on_surface_variant" or "error",
      }),
      ui.row({ gap = 10, align = "center" }, {
        modeButton(
          noctalia.tr("graphics.integrated"),
          "cpu",
          status.gfxMode == "Integrated",
          gfxEnabled,
          "onIntegratedClicked"
        ),
        modeButton(
          noctalia.tr("graphics.hybrid"),
          "layers-intersect",
          status.gfxMode == "Hybrid",
          gfxEnabled,
          "onHybridClicked"
        ),
      }),
    }),
  }))
end

local function applyStatus(nextStatus)
  if type(nextStatus) == "table" then
    status = nextStatus
  end
  render()
end

function onOpen(_context)
  isOpen = true
  render()
end

function onClose()
  isOpen = false
end

function onCloseClicked()
  panel.close()
end

function onQuietClicked()
  sendCommand("set-fan", "Quiet")
end

function onBalancedClicked()
  sendCommand("set-fan", "Balanced")
end

function onPerformanceClicked()
  sendCommand("set-fan", "Performance")
end

function onIntegratedClicked()
  sendCommand("set-graphics", "Integrated")
end

function onHybridClicked()
  sendCommand("set-graphics", "Hybrid")
end

applyStatus(noctalia.state.get("status"))
noctalia.state.watch("status", applyStatus)
