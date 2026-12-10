--!nonstrict
-- Media Progress — a slim MPRIS scrubber for the stock desktop media card.
--
-- The built-in media_player card owns the artwork, title, artist, and controls.
-- This widget only mirrors the active player's position so the card can keep
-- using the supported stock settings. playerctl reports MPRIS time values in
-- microseconds; position/length are converted to seconds for display.

local reading = false
local hasMedia = false
local status = "Stopped"
local position = 0
local length = 0

local function configBool(key, fallback)
    local value = noctalia.getConfig(key)
    if type(value) == "boolean" then
        return value
    end
    return fallback
end

local function configNumber(key, fallback)
    local value = noctalia.getConfig(key)
    if type(value) == "number" then
        return value
    end
    return fallback
end

local function formatTime(seconds)
    if seconds == nil or seconds ~= seconds or seconds < 0 then
        return "0:00"
    end

    local total = math.floor(seconds + 0.5)
    local hours = math.floor(total / 3600)
    local minutes = math.floor((total % 3600) / 60)
    local secs = total % 60

    if hours > 0 then
        return string.format("%d:%02d:%02d", hours, minutes, secs)
    end
    return string.format("%d:%02d", minutes, secs)
end

local function progress()
    if length <= 0 then
        return 0
    end
    return math.max(0, math.min(1, position / length))
end

local function render()
    local showTimes = configBool("show_times", true)
    local barHeight = math.max(2, math.min(8, configNumber("bar_height", 4)))
    local fillColor = noctalia.getConfig("fill_color")
    if type(fillColor) ~= "string" or fillColor == "" then
        fillColor = "primary"
    end

    if not hasMedia then
        desktopWidget.render(ui.box({ visible = false, width = 578, height = 32 }))
        return
    end

    local children = {}

    if showTimes then
        table.insert(children, ui.label({
            text = formatTime(position),
            fontSize = 11,
            color = "on_surface_variant",
            width = 42,
        }))
    end

    table.insert(children, ui.progress({
        progress = progress(),
        fill = fillColor,
        track = "on_surface_variant/0.22",
        height = barHeight,
        radius = barHeight / 2,
        flexGrow = 1,
    }))

    if showTimes then
        table.insert(children, ui.label({
            text = formatTime(length),
            fontSize = 11,
            color = "on_surface_variant",
            width = 42,
            textAlign = "end",
        }))
    end

    desktopWidget.render(ui.column({
        minWidth = 578,
        minHeight = 32,
        paddingH = 22,
        justify = "center",
    }, {
        ui.row({
            minWidth = 534,
            gap = 10,
            align = "center",
        }, children),
    }))
end

local function refresh()
    if reading then
        return
    end

    reading = true
    local ok = noctalia.runAsync({
        "playerctl",
        "metadata",
        "--format",
        "{{status}}\t{{mpris:length}}\t{{position}}",
    }, function(result)
        reading = false

        if result == nil or result.exitCode ~= 0 then
            hasMedia = false
            render()
            return
        end

        local raw = result.stdout or ""
        raw = raw:gsub("%s+$", "")
        local state, rawLength, rawPosition = raw:match("^([^\t]*)\t([^\t]*)\t([^\t]*)$")

        if state == nil then
            hasMedia = false
            render()
            return
        end

        status = state
        length = (tonumber(rawLength) or 0) / 1000000
        position = (tonumber(rawPosition) or 0) / 1000000
        hasMedia = (status == "Playing" or status == "Paused") and length > 0
        render()
    end, 2000)

    if not ok then
        reading = false
    end
end

function update()
    refresh()
end

noctalia.setUpdateInterval(1000)
render()
refresh()
