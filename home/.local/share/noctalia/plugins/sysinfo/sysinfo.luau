--!nonstrict
-- System Info Overlay — title and RAM/load line over the stock sysmon card.

local ram_percent = nil
local load_avg = nil

local function parse_mem(raw)
    if raw == nil then
        return nil
    end
    local total = raw:match("MemTotal:%s*(%d+)")
    local available = raw:match("MemAvailable:%s*(%d+)")
    if total == nil or available == nil then
        return nil
    end
    local t = tonumber(total)
    local a = tonumber(available)
    if t == nil or a == nil or t <= 0 then
        return nil
    end
    return math.floor(((t - a) / t) * 100 + 0.5)
end

local function parse_load(raw)
    if raw == nil then
        return nil
    end
    return raw:match("^(%d+%.%d+)")
end

local function render()
    local ram_text = ram_percent ~= nil and (tostring(ram_percent) .. "%") or "--%"
    local load_text = load_avg or "--"

    desktopWidget.render(ui.column({
        minWidth = 534,
        minHeight = 30,
        padding = 12,
        justify = "center",
    }, {
        ui.column({ minWidth = 510, justify = "center" }, {
            ui.row({
                minWidth = 510,
                justify = "space_between",
                align = "center",
            }, {
                ui.label({
                    text = "RAM " .. ram_text .. " · load " .. load_text,
                    fontSize = 12,
                    color = "on_surface_variant",
                }),
                ui.row({ gap = 6, align = "center" }, {
                    ui.glyph({ name = "settings", size = 16, color = "on_surface_variant" }),
                    ui.label({ text = "System", fontSize = 14, color = "on_surface_variant" }),
                }),
            }),
        }),
    }))
end

local function refresh()
    noctalia.readFileAsync("/proc/meminfo", function(data, _err)
        local value = parse_mem(data)
        if value ~= nil then
            ram_percent = value
            render()
        end
    end)
    noctalia.readFileAsync("/proc/loadavg", function(data, _err)
        local value = parse_load(data)
        if value ~= nil then
            load_avg = value
            render()
        end
    end)
end

function update()
    refresh()
    render()
end

noctalia.setUpdateInterval(2000)
refresh()
render()
