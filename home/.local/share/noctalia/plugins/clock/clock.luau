--!nonstrict
-- Clock Card — reference-style desktop clock: glyph, large time, date.

local function render()
    local time_format = noctalia.getConfig("time_format")
    if time_format == nil or time_format == "" then
        time_format = "{:%H:%M}"
    end
    local date_format = noctalia.getConfig("date_format")
    if date_format == nil or date_format == "" then
        date_format = "{:%A, %d %B %Y}"
    end

    local time = noctalia.formatTime(time_format)
    local date = noctalia.formatTime(date_format)

    desktopWidget.render(ui.column({
        fill = "#0a1416B8",
        radius = 18,
        border = "#2b3f40",
        borderWidth = 1,
        padding = 22,
        minWidth = 578,
        minHeight = 263,
    }, {
        ui.column({
            minWidth = 534,
            minHeight = 219,
            gap = 28,
            align = "start",
        }, {
            ui.glyph({ name = "clock", size = 28, color = "on_surface" }),
            ui.column({ gap = 2, align = "start" }, {
                ui.label({ text = time, fontSize = 80, fontWeight = "bold", color = "on_surface" }),
                ui.label({ text = date, fontSize = 13, color = "on_surface_variant" }),
            }),
        }),
    }))
end

function update()
    render()
end

noctalia.setUpdateInterval(1000)
render()
