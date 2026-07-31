--!nonstrict

local status = {
  fanProfile = "",
  fanAvailable = false,
  gfxMode = "",
  gfxAvailable = false,
}

local function valueOrUnavailable(value, available)
  if available and value ~= "" then
    return value
  end
  return noctalia.tr("common.unavailable")
end

local function render()
  barWidget.setGlyph("settings")
  barWidget.setGlyphColor("on_surface")
  barWidget.setTooltip({
    { key = noctalia.tr("panel.fan_profile"), value = valueOrUnavailable(status.fanProfile, status.fanAvailable) },
    { key = noctalia.tr("panel.graphics_mode"), value = valueOrUnavailable(status.gfxMode, status.gfxAvailable) },
  })
end

local function applyStatus(nextStatus)
  if type(nextStatus) == "table" then
    status = nextStatus
  end
  render()
end

function onClick()
  noctalia.togglePanel("ailelix/asus-control:panel")
end

function update()
  render()
end

applyStatus(noctalia.state.get("status"))
noctalia.state.watch("status", applyStatus)
