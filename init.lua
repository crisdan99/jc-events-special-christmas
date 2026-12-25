
--[[
    Just-Craft Events
    Mod: jc_event
    Edition: Christmas

    Main system:
    - Automatically detect and load events.
    - Register the /jcevents command.
    - Display registered events.
]]

--------------------------------------------------
-- MOD INITIALIZATION
--------------------------------------------------

local modname = core.get_current_modname()
local modpath = core.get_modpath(modname)

if not modpath then
    core.log("error", "[JC Events] Mod path not found.")
    return
end

core.log("warning", "[JC DIAGNOSTIC] MAIN INIT EXECUTED")
core.log("warning", "[JC DIAGNOSTIC] ACTIVE PATH: " .. modpath)

--------------------------------------------------
-- MAIN REGISTRY
--------------------------------------------------

rawset(_G, "jc_event", rawget(_G, "jc_event") or {})

jc_event.modname = modname
jc_event.modpath = modpath
jc_event.events_path = modpath .. "/events"

jc_event.events = jc_event.events or {}
jc_event.loaded_events = {}

--------------------------------------------------
-- EVENT LOADER
--------------------------------------------------

local function load_event(event_name)

    local event_path =
        jc_event.events_path .. "/" .. event_name

    local success, files = pcall(
        core.get_dir_list,
        event_path,
        false
    )

    if not success or type(files) ~= "table" then
        core.log("error",
            "[JC Events] Cannot read event directory: "
            .. event_path)
        return false
    end

    local has_init = false

    for _, filename in ipairs(files) do
        if filename == "init.lua" then
            has_init = true
            break
        end
    end

    if not has_init then
        core.log("warning",
            "[JC Events] Event without init.lua: "
            .. event_name)
        return false
    end

    local loaded, result = pcall(
        dofile,
        event_path .. "/init.lua"
    )

    if not loaded then
        core.log("error",
            "[JC Events] Error loading "
            .. event_name .. ": "
            .. tostring(result))
        return false
    end

    local event = jc_event.events[event_name]

    if not event or not event.initialized then
        core.log("error",
            "[JC Events] Event did not initialize correctly: "
            .. event_name)
        return false
    end

    table.insert(jc_event.loaded_events, event_name)

    core.log("action",
        "[JC Events] Event loaded successfully: "
        .. event_name)

    return true
end

--------------------------------------------------
-- DETECT EVENTS
--------------------------------------------------

local success, events = pcall(
    core.get_dir_list,
    jc_event.events_path,
    true
)

if not success or type(events) ~= "table" then
    core.log("error",
        "[JC Events] Cannot read events directory.")
    return
end

table.sort(events)

for _, event_name in ipairs(events) do
    load_event(event_name)
end

--------------------------------------------------
-- EVENTS INTERFACE
--------------------------------------------------

function jc_event.show_events(player_name)

    local entries = {}

    for _, event_name in ipairs(jc_event.loaded_events) do
        table.insert(
            entries,
            core.formspec_escape(event_name)
        )
    end

    local formspec =
        "formspec_version[4]" ..
        "size[10,7]" ..
        "no_prepend[]" ..
        "bgcolor[#17202A;true]" ..
        "label[0.5,0.5;JUST-CRAFT EVENTS]" ..
        "label[0.5,1.0;Registered events: "
        .. #entries .. "]"

    if #entries > 0 then
        formspec = formspec ..
            "textlist[0.5,1.5;9,4.8;event_list;"
            .. table.concat(entries, ",")
            .. ";0;false]"
    else
        formspec = formspec ..
            "label[0.5,2.5;No events registered.]"
    end

    core.show_formspec(
        player_name,
        "jc_event:events",
        formspec
    )
end

--------------------------------------------------
-- COMMAND /jcevents
--------------------------------------------------

core.register_chatcommand("jcevents", {
    params = "",
    description = "Show registered Just-Craft events",

    func = function(name, param)

        local player = core.get_player_by_name(name)

        if not player then
            return false,
                "This command can only be used in-game."
        end

        jc_event.show_events(name)

        return true, "Opening registered events."
    end
})

--------------------------------------------------
-- FINALIZATION
--------------------------------------------------

core.log("action",
    "[JC Events] Initialization completed. "
    .. "Successfully loaded events: "
    .. #jc_event.loaded_events)
