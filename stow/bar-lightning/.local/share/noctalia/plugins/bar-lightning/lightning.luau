--!nonstrict
local frameInterval = 1000 / 24
local layoutWidth = 1920
local layerHeight = 35
local edgeInset = 3
local gaps = {
    { first = 250 / layoutWidth, last = 800 / layoutWidth },
    { first = 1120 / layoutWidth, last = 1416 / layoutWidth },
}
local beadLayers = {
    { spacing = 110, speed = 38, halo = 8, core = 4, glow = "primary/0.17", light = "#ffffff88" },
    { spacing = 65, speed = 70, halo = 6, core = 3, glow = "primary/0.32", light = "#ffffffe6" },
}

local startedAt = noctalia.nowMs()
local nextFrame = startedAt + frameInterval
local width = layoutWidth

local function updateWidth()
    local name = layer.outputName()
    for _, output in ipairs(noctalia.outputs()) do
        if output.name == name and output.width and output.width > 0 then
            width = output.width
            return
        end
    end
end

local function renderGap(startX, gapWidth, elapsed)
    -- Flex lays these rows out vertically. Paint-only offsets place all of
    -- their centers on the same baseline inside the clipped gap.
    local rows = {}
    local height = 0
    local function addRow(rowWidth, rowHeight, offset, spacing, children)
        table.insert(rows, ui.row({
            width = rowWidth,
            height = rowHeight,
            gap = spacing,
            translateX = offset,
            translateY = layerHeight / 2 - height - rowHeight / 2,
        }, children))
        height += rowHeight
    end

    addRow(gapWidth, 7, 0, 0, {
        ui.box({ width = gapWidth, height = 7, fill = "primary/0.055", softness = 3 }),
    })
    addRow(gapWidth, 3, 0, 0, {
        ui.box({ width = gapWidth, height = 3, fill = "primary/0.17", softness = 1 }),
    })
    addRow(gapWidth, 1, 0, 0, {
        ui.box({ width = gapWidth, height = 1, fill = "primary/0.62" }),
    })

    for _, beads in ipairs(beadLayers) do
        -- One global grid per speed. Extra dots on both ends let the viewport
        -- clip the drifting rows without a visible jump when the phase wraps.
        local spacing = beads.spacing
        local offset = (elapsed * beads.speed - startX) % spacing - spacing
        local count = math.ceil(gapWidth / spacing) + 2
        local function addBeads(diameter, fill, softness)
            local dots = {}
            for index = 1, count do
                dots[index] = ui.box({
                    width = diameter,
                    height = diameter,
                    radius = diameter / 2,
                    softness = softness,
                    fill = fill,
                })
            end
            addRow((count - 1) * spacing + diameter, diameter, offset - diameter / 2, spacing - diameter, dots)
        end
        addBeads(beads.halo, beads.glow, 2)
        addBeads(beads.core, beads.light, 0)
    end

    return ui.column({ width = gapWidth, height = layerHeight, align = "start", clip = true }, rows)
end

local function render(now)
    local children = {}
    local previousEnd = 0
    local elapsed = math.max(0, now - startedAt) / 1000
    for _, gap in ipairs(gaps) do
        local startX = math.floor(gap.first * width) + edgeInset
        local endX = math.floor(gap.last * width) - edgeInset
        if endX > startX then
            table.insert(children, ui.box({ width = startX - previousEnd, height = 1 }))
            table.insert(children, renderGap(startX, endX - startX, elapsed))
            previousEnd = endX
        end
    end
    layer.render(ui.row({ flexGrow = 1, align = "center" }, children))
end

function update()
    updateWidth()
end

function onFrameTick(_deltaMs)
    local now = noctalia.nowMs()
    if now < nextFrame then
        return
    end

    -- Skip missed slots after a stall instead of submitting catch-up frames.
    local missed = math.floor((now - nextFrame) / frameInterval)
    nextFrame += (missed + 1) * frameInterval
    render(now)
end

updateWidth()
render(startedAt)
layer.setNeedsFrameTick(true)
