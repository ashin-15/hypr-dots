--!nonstrict
-- A shallow, continuous line modeled on the reference animation.
local wave = { 0.5, 0.7, 0.4, 0.66, 0.62, 0.36, 0.69, 0.39,
    0.67, 0.38, 0.69, 0.4, 0.65, 0.37, 0.66, 0.42, 0.5 }
local duration = 1350
-- Conservative gaps in the current 1920px eDP-1 bar layout. They scale with
-- output width, but must be revisited if the bar's widget arrangement changes.
local now = noctalia.nowMs()
local gaps = {
    { first = 250 / 1920, last = 800 / 1920, interval = 9000, nextStrike = now + 3000 },
    { first = 1120 / 1920, last = 1435 / 1920, interval = 13000, nextStrike = now + 6000 },
}

local function outputWidth()
    local name = layer.outputName()
    for _, output in ipairs(noctalia.outputs()) do
        if output.name == name and output.width and output.width > 0 then
            return output.width
        end
    end
    return 1920
end

local function render(nowMs)
    local width = outputWidth()
    local children = {}
    local previousEnd = 0
    for _, gap in ipairs(gaps) do
        local startX = math.floor(gap.first * width) + 3
        local endX = math.floor(gap.last * width) - 3
        local progress = gap.startedAt and (nowMs - gap.startedAt) / duration or 0
        local fade = math.max(0, math.min(1, progress * 12, (1 - progress) * 4))
        table.insert(children, ui.box({ width = startX - previousEnd, height = 1 }))
        table.insert(children, ui.graph({
            values = wave,
            width = endX - startX,
            height = 15,
            color = "#7dcfff",
            lineWidth = 2,
            fillOpacity = 0,
            opacity = fade * 0.85,
        }))
        previousEnd = endX
    end
    layer.render(ui.row({ flexGrow = 1, clip = true, align = "center" }, {
        ui.row({}, children),
    }))
end

function update()
    local nowMs = noctalia.nowMs()
    for _, gap in ipairs(gaps) do
        if gap.startedAt == nil and nowMs >= gap.nextStrike then
            gap.startedAt = nowMs
            layer.setNeedsFrameTick(true)
        end
    end
end

function onFrameTick(_deltaMs)
    local nowMs = noctalia.nowMs()
    local active = false
    for _, gap in ipairs(gaps) do
        if gap.startedAt ~= nil then
            local elapsed = nowMs - gap.startedAt
            if elapsed >= duration or elapsed < 0 then
                gap.startedAt = nil
                gap.nextStrike = nowMs + gap.interval
            else
                active = true
            end
        end
    end
    render(nowMs)
    if not active then
        layer.setNeedsFrameTick(false)
    end
end

noctalia.setUpdateInterval(1000)
render(now)
