--!nonstrict
-- Tasks Card — desktop version of the To Do count.
-- Reads the same todo.json store as nightwatch75/todo and opens its panel.

local pending = 0
local total = 0
local reading = false

local function todoFile()
    local dir = noctalia.getConfig("folder")
    if dir == nil or dir == "" then
        dir = noctalia.expandPath("~/Documents/Todo")
    else
        dir = noctalia.expandPath(dir)
    end
    return (dir:gsub("/+$", "")) .. "/todo.json"
end

local function counts(raw)
    if raw == nil or raw == "" then
        return 0, 0
    end
    local decoded = noctalia.json.decode(raw)
    if type(decoded) ~= "table" then
        return 0, 0
    end
    local list = decoded.tasks ~= nil and decoded.tasks or decoded
    if type(list) ~= "table" then
        return 0, 0
    end
    local pendingN, totalN = 0, 0
    for _, entry in ipairs(list) do
        if type(entry) == "table" then
            totalN += 1
            if entry.done ~= true then
                pendingN += 1
            end
        end
    end
    return pendingN, totalN
end

local function subtitle()
    if pending == 0 then
        return "nothing yet"
    elseif pending == 1 then
        return "1 task pending"
    end
    return tostring(pending) .. " tasks pending"
end

local function render()
    local title = noctalia.getConfig("title") or "Tasks"
    desktopWidget.render(ui.column({
        fill = "#0a1416BC",
        radius = 18,
        border = "#2b3f40",
        borderWidth = 1,
        padding = 22,
        minWidth = 578,
        minHeight = 267,
        onClick = "open_tasks",
    }, {
        ui.column({
            minWidth = 534,
            minHeight = 223,
            justify = "space_between",
        }, {
            ui.row({ minWidth = 534, gap = 8, align = "center", justify = "space_between" }, {
                ui.glyph({ name = "checklist", size = 22, color = "on_surface_variant" }),
                ui.label({ text = title, fontSize = 14, color = "on_surface_variant" }),
            }),
            ui.column({ gap = 2, align = "start" }, {
                ui.label({ text = tostring(pending), fontSize = 58, fontWeight = "bold", color = "on_surface" }),
                ui.label({ text = subtitle(), fontSize = 12, color = "on_surface_variant" }),
            }),
        }),
    }))
end

function open_tasks()
    local id = noctalia.getConfig("panel_id")
    if id == nil or id == "" then
        id = "nightwatch75/todo:panel"
    end
    noctalia.togglePanel(id)
end

local function refresh()
    if reading then
        return
    end
    reading = true
    local ok = noctalia.readFileAsync(todoFile(), function(data, _err)
        reading = false
        if data == nil then
            return
        end
        local pendingN, totalN = counts(data)
        if pendingN ~= pending or totalN ~= total then
            pending = pendingN
            total = totalN
            render()
        end
    end)
    if not ok then
        reading = false
    end
end

function update()
    refresh()
    render()
end

noctalia.setUpdateInterval(2000)
refresh()
render()
