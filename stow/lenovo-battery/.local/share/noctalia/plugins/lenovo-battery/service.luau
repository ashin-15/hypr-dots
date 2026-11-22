--!nonstrict
local SNAPSHOT = "lenovo-battery.snapshot"
local COMMAND = "lenovo-battery.command"
local PATH = "/sys/bus/platform/drivers/ideapad_acpi/VPC2004:00/conservation_mode"
local busy = false
local writing = false
local refreshAfterRead = false
local snapshot = { percent = nil, status = "Unknown", mode = nil, writable = false, pending = false, profile = nil, profiles = {}, profilePending = false, pluggedIn = false }
local profileBusy = false
local profileWriting = false

local function publish()
  noctalia.state.set(SNAPSHOT, {
    percent = snapshot.percent, status = snapshot.status, mode = snapshot.mode,
    writable = snapshot.writable, pending = snapshot.pending, profile = snapshot.profile,
    profiles = snapshot.profiles, profilePending = snapshot.profilePending, pluggedIn = snapshot.pluggedIn,
  })
end

local function read()
  if busy or writing then return end
  busy = true
  local cmd = "cat /sys/class/power_supply/BAT0/uevent 2>/dev/null; echo __MODE__; cat " .. PATH
    .. " 2>/dev/null; echo __AC__; for supply in /sys/class/power_supply/*; do [ \"$(cat \"$supply/type\" 2>/dev/null)\" = Mains ] && cat \"$supply/online\" 2>/dev/null; done; echo __WRITE__; if [ -w " .. PATH .. " ]; then echo yes; else echo no; fi"
  local launched = noctalia.runAsync(cmd, function(res)
    busy = false
    local output = res.stdout or ""
    snapshot.percent = tonumber(output:match("POWER_SUPPLY_CAPACITY=(%d+)"))
    snapshot.status = output:match("POWER_SUPPLY_STATUS=([^\n]+)") or "Unknown"
    local mode = output:match("__MODE__%s*([01])%s*__AC__")
    snapshot.pluggedIn = (output:match("__AC__(.-)__WRITE__") or ""):match("1") ~= nil
    if mode == "1" then snapshot.mode = true
    elseif mode == "0" then snapshot.mode = false
    else snapshot.mode = nil end
    snapshot.writable = output:match("__WRITE__%s*(%a+)") == "yes"
    publish()
    if refreshAfterRead and not writing then
      refreshAfterRead = false
      read()
    end
  end, 4000)
  if not launched then busy = false end
end

local function readProfiles()
  if profileBusy or profileWriting then return end
  profileBusy = true
  local launched = noctalia.runAsync("powerprofilesctl get && echo __PROFILES__ && powerprofilesctl list", function(res)
    profileBusy = false
    if res.exitCode == 0 then
      local output = res.stdout or ""
      local current, list = output:match("^(.-)\n__PROFILES__\n(.*)$")
      local profiles = {}
      for line in (list or ""):gmatch("[^\n]+") do
        local name = line:match("^%s*%*?%s*([%w-]+):")
        if name == "power-saver" or name == "balanced" or name == "performance" then
          profiles[name] = true
        end
      end
      snapshot.profile = current
      snapshot.profiles = profiles
    else
      snapshot.profile = nil
      snapshot.profiles = {}
    end
    publish()
  end, 5000)
  if not launched then profileBusy = false end
end

noctalia.state.watch(COMMAND, function(command)
  if type(command) == "table" and command.action == "profile" then
    local profile = command.value
    if profileWriting or profileBusy or not snapshot.profiles[profile] then return end
    profileWriting = true
    snapshot.profilePending = true
    publish()
    local launched = noctalia.runAsync("powerprofilesctl set " .. profile, function(res)
      profileWriting = false
      snapshot.profilePending = false
      if res.exitCode ~= 0 then
        noctalia.notifyError("Power profile", "Could not change the power profile.")
        noctalia.log("power profile change failed: " .. (res.stderr or ""))
      end
      publish()
      readProfiles()
    end, 5000)
    if not launched then
      profileWriting = false
      snapshot.profilePending = false
      noctalia.notifyError("Power profile", "Could not start the command.")
      publish()
    end
    return
  end
  if type(command) ~= "table" or command.action ~= "set" or type(command.value) ~= "boolean"
    or writing or snapshot.mode == nil or not snapshot.writable then return end
  writing = true
  snapshot.pending = true
  publish()
  local launched = noctalia.runAsync("printf '%s\\n' " .. (command.value and "1" or "0") .. " > " .. PATH, function(res)
    writing = false
    snapshot.pending = false
    if res.exitCode ~= 0 then
      noctalia.notifyError("Battery conservation mode", "Could not change conservation mode. Check permissions.")
      noctalia.log("conservation mode write failed: " .. (res.stderr or ""))
    end
    if busy then refreshAfterRead = true else read() end
  end, 4000)
  if not launched then
    writing = false
    snapshot.pending = false
    noctalia.notifyError("Battery conservation mode", "Could not start the command.")
    publish()
  end
end)

function update() read(); readProfiles() end
noctalia.setUpdateInterval(5000)
publish()
read()
readProfiles()
