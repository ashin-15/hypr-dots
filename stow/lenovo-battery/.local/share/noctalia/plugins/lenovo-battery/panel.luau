--!nonstrict
local snap = noctalia.state.get("lenovo-battery.snapshot") or {}
local requestId = 0
local function render()
  local percent = snap.percent and tostring(snap.percent) .. "%" or "--%"
  local status = snap.status or "Unknown"
  local glyph = status == "Charging" and "battery-charging" or "battery-3"
  local profiles = snap.profiles or {}
  local profileButtons = {}
  for _, profile in ipairs({ { "power-saver", "leaf", "onPowerSaver", "Power saver" }, { "balanced", "scale", "onBalanced", "Balanced" }, { "performance", "gauge", "onPerformance", "Performance" } }) do
    if profiles[profile[1]] then
      table.insert(profileButtons, ui.button({ glyph = profile[2], tooltip = profile[4],
        variant = snap.profile == profile[1] and "primary" or "ghost",
        enabled = not snap.profilePending, onClick = profile[3] }))
    end
  end
  local children = {
    ui.row({ gap = 14, align = "center", padding = 10, fill = "surface_container/0.4", radius = 8 }, {
      ui.column({ align = "center", gap = 4 }, {
        ui.glyph({ name = glyph, size = 20, color = "primary" }),
        ui.label({ text = percent, fontWeight = "bold" }),
      }),
      ui.column({ gap = 4, flexGrow = 1 }, {
        ui.label({ text = status, fontWeight = "bold" }),
      }),
    }),
    ui.label({ text = "Power profile", fontSize = 12, color = "on_surface_variant" }),
    #profileButtons > 0 and ui.row({ gap = 8, justify = "center" }, profileButtons)
      or ui.label({ text = "Power profiles unavailable", color = "on_surface_variant" }),
    ui.label({ text = "Charge limit", fontSize = 12, color = "on_surface_variant" }),
  }
  if snap.mode == nil then
    table.insert(children, ui.label({ text = "Conservation mode unavailable", color = "on_surface_variant" }))
  else
    table.insert(children, ui.row({ gap = 10, align = "center" }, {
      ui.glyph({ name = "shield-heart", color = "on_surface_variant" }),
      ui.label({ text = "Conservation mode", flexGrow = 1 }),
      ui.toggle({ checked = snap.mode, enabled = snap.writable and not snap.pending, onChange = "onToggle" }),
    }))
    if not snap.writable then
      table.insert(children, ui.label({ text = "Read-only: see the plugin README for permission setup.", fontSize = 12, color = "on_surface_variant", maxLines = 2 }))
    elseif snap.pending then
      table.insert(children, ui.label({ text = "Applying change...", fontSize = 12, color = "on_surface_variant" }))
    else
      table.insert(children, ui.label({ text = "Limit set by your laptop", fontSize = 12, color = "on_surface_variant" }))
    end
  end
  panel.render(ui.column({ gap = 10, padding = 12 }, children))
end
local function setProfile(profile)
  requestId += 1
  noctalia.state.set("lenovo-battery.command", { action = "profile", value = profile, requestId = tostring(os.time()) .. "-" .. tostring(requestId) })
end
function onPowerSaver() setProfile("power-saver") end
function onBalanced() setProfile("balanced") end
function onPerformance() setProfile("performance") end
function onToggle(value)
  if snap.mode == nil or not snap.writable or snap.pending then return end
  requestId += 1
  noctalia.state.set("lenovo-battery.command", { action = "set", value = value == "true", requestId = tostring(os.time()) .. "-" .. tostring(requestId) })
end
function onOpen(_context) snap = noctalia.state.get("lenovo-battery.snapshot") or snap; render() end
noctalia.state.watch("lenovo-battery.snapshot", function(value)
  if type(value) == "table" then snap = value; render() end
end)
render()
