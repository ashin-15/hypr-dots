--!nonstrict
local snap = noctalia.state.get("lenovo-battery.snapshot") or {}
local function render()
  local color = snap.status == "Charging" and "#7dbcf0" or "on_surface"
  local text = snap.percent and tostring(snap.percent) .. "%" or "--%"
  local glyph = "battery"
  if snap.pluggedIn and (snap.status == "Not charging" or snap.status == "Full") then glyph = "plug"
  elseif snap.status == "Charging" then glyph = "battery-charging"
  elseif snap.percent and snap.percent >= 86 then glyph = "battery-4"
  elseif snap.percent and snap.percent >= 56 then glyph = "battery-3"
  elseif snap.percent and snap.percent >= 31 then glyph = "battery-2"
  elseif snap.percent and snap.percent >= 11 then glyph = "battery-1" end
  local container = barWidget.isVertical() and ui.column or ui.row
  barWidget.render(container({ gap = 6, align = "center" }, {
    ui.glyph({ name = glyph, size = glyph == "battery-4" and 18 or 20, color = color }),
    ui.label({ text = text, color = color, fontWeight = "bold" }),
  }))
  barWidget.setTooltip({ { key = "Battery", value = text }, { key = "Status", value = snap.status or "Unknown" } })
end
noctalia.state.watch("lenovo-battery.snapshot", function(value)
  if type(value) == "table" then snap = value; render() end
end)
function update() render() end
function onClick() noctalia.togglePanel("ashin/lenovo-battery:panel") end
noctalia.setUpdateInterval(30000)
render()
