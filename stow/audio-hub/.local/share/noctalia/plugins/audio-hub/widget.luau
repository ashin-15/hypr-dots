--!nonstrict
-- Derived from Audio Switcher by blackbartblues, MIT license. See NOTICE.

local SNAPSHOT_KEY = "audio_hub_snapshot"

local snapshot = noctalia.state.get(SNAPSHOT_KEY) or {
  available = false,
  loading = true,
  outputs = {},
  inputs = {},
  outputVolume = 0,
  inputVolume = 0,
  outputMuted = false,
}

local function activeDevice(devices, fallback)
  for _, device in ipairs(type(devices) == "table" and devices or {}) do
    if device.active == true then return device end
  end
  return nil
end

local function percent(value)
  return tostring(math.floor((tonumber(value) or 0) + 0.5)) .. "%"
end

local function render()
  local outputDevice = activeDevice(snapshot.outputs)
  local inputDevice = activeDevice(snapshot.inputs)
  local outputName = outputDevice and tostring(outputDevice.name or "") or noctalia.tr("panel.no_output")
  local inputPortName = inputDevice and tostring(inputDevice.activePortDescription or "") or ""
  local inputName = inputDevice and (inputPortName ~= "" and inputPortName or tostring(inputDevice.name or ""))
    or noctalia.tr("panel.no_input")
  local outputVolume = percent(snapshot.outputVolume)
  local inputVolume = percent(snapshot.inputVolume)

  local volume = tonumber(snapshot.outputVolume) or 0
  local glyph = "volume"
  if snapshot.outputMuted == true then
    glyph = "volume-off"
  elseif volume <= 0 then
    glyph = "volume-3"
  elseif volume <= 50 then
    glyph = "volume-2"
  end

  local glyphColor = "on_surface"
  if snapshot.busy == true then
    glyphColor = "secondary"
  elseif snapshot.available ~= true then
    glyphColor = "error"
  end

  local showPercentage = noctalia.getConfig("show_percentage") ~= false
  local vertical = barWidget.isVertical()
  local children = { ui.glyph({ name = glyph, size = 17, color = glyphColor }) }
  if showPercentage and not vertical then
    table.insert(children, ui.label({ text = outputVolume }))
  end
  local container = vertical and ui.column or ui.row
  barWidget.render(container({ gap = 6, align = "center" }, children))
  local tooltipItems = {{key = noctalia.tr("widget.output"), value = `{outputName} ({outputVolume})`},
                        {key = noctalia.tr("widget.input"), value = `{inputName} ({inputVolume})`}}
  if noctalia.getConfig("show_actions_in_tooltip") == true then
    table.insert(tooltipItems, {key = noctalia.tr("widget.action.scroll.key"), value = noctalia.tr("widget.action.scroll.description")})
    table.insert(tooltipItems, {key = noctalia.tr("widget.action.left_click.key"), value = noctalia.tr("widget.action.left_click.description")})
    table.insert(tooltipItems, {key = noctalia.tr("widget.action.right_click.key"), value = noctalia.tr("widget.action.right_click.description")})
    table.insert(tooltipItems, {key = noctalia.tr("widget.action.middle_click.key"), value = noctalia.tr("widget.action.middle_click.description")})
  end
  barWidget.setTooltip(tooltipItems)
end

noctalia.state.watch(SNAPSHOT_KEY, function(value)
  if type(value) == "table" then
    snapshot = value
    render()
  end
end)

function onConfigChanged()
  render()
end

render()
