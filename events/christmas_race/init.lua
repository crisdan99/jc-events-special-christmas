
--[[
    JUST-CRAFT EVENTS
    Event: Christmas Race
    Edition: Christmas 2026

    File: events/christmas_race/init.lua

    Main event loader.
]]

local MOD_NAME = "jc_event"
local modpath = core.get_modpath(MOD_NAME)

if not modpath then
    core.log("error", "[Christmas Race] Mod path not found.")
    return
end

--------------------------------------------------
-- EVENT REGISTRY
--------------------------------------------------

if not jc_event.events then
    jc_event.events = {}
end

--------------------------------------------------
-- EVENT IDENTITY
--------------------------------------------------

local event = {
    id = "christmas_race",
    name = "Christmas Race",
    edition = "Christmas 2026",
    description = "A special Christmas adventure on Just-Craft.",
    initialized = false
}

--------------------------------------------------
-- EVENT PATHS
--------------------------------------------------

event.path = modpath .. "/events/christmas_race"

event.paths = {
    formspec = event.path .. "/formspec",
    functions = event.path .. "/functions",
    nodes = event.path .. "/nodes",
    items = event.path .. "/items",
    entities = event.path .. "/entities",
    models = modpath .. "/models",
    textures = modpath .. "/textures",
    sounds = modpath .. "/sounds",
    rewards = event.path .. "/rewards",


    storage = core.get_worldpath()
        .. "/jc_event/christmas_race/storage"
}

event.paths.decoration = {
    craftable = event.paths.nodes .. "/decoration/craftable",
    creative = event.paths.nodes .. "/decoration/creative"
}

event.paths.special_blocks =
    event.paths.nodes .. "/special_blocks"

--------------------------------------------------
-- WELCOME IMAGE
--------------------------------------------------

event.welcome_texture = "jc_event_christmas_welcome.png"

--------------------------------------------------
-- REGISTER EVENT
--------------------------------------------------

jc_event.events[event.id] = event

--------------------------------------------------
-- SAFE FILE LOADER
--------------------------------------------------

local function load_file(path)

    local success, result = pcall(dofile, path)

    if not success then
        core.log("error",
            "[Christmas Race] Failed loading "
            .. path .. ": " .. tostring(result))

        return false
    end

    core.log("action",
        "[Christmas Race] Loaded: " .. path)

    return true
end

--------------------------------------------------
-- LOAD ALL LUA FILES FROM DIRECTORY
--------------------------------------------------

local function load_lua_directory(directory)

    local success, files = pcall(
        core.get_dir_list,
        directory,
        false
    )

    if not success or type(files) ~= "table" then
        core.log("error",
            "[Christmas Race] Cannot read directory: "
            .. directory)

        return false
    end

    table.sort(files, function(a, b)
        if a == "init.lua" then
            return b ~= "init.lua"
        end

        if b == "init.lua" then
            return false
        end

        return a < b
    end)

    local loaded = 0

    for _, filename in ipairs(files) do
        if filename:match("%.lua$") then
            local path = directory .. "/" .. filename

            if not load_file(path) then
                return false
            end

            loaded = loaded + 1
        end
    end

    core.log("action",
        "[Christmas Race] Directory loaded: "
        .. directory
        .. " | Lua files: "
        .. loaded)

    return true
end

--------------------------------------------------
-- LOAD FUNCTIONS
-- Dependency order is important.
--------------------------------------------------

local function_order = {
    "storage.lua",
    "registration.lua",
    "player_data.lua",
    "event_state.lua",
    "admin.lua"
}

for _, filename in ipairs(function_order) do
    local path = event.paths.functions .. "/" .. filename

    if not load_file(path) then
        core.log("error",
            "[Christmas Race] Function loading aborted.")
        return
    end
end

--------------------------------------------------
-- LOAD NODES
--------------------------------------------------

-- Decoration: Craftable
if not load_lua_directory(event.paths.decoration.craftable) then
    core.log("error",
        "[Christmas Race] Craftable nodes loading failed.")
    return
end

-- Decoration: Creative
if not load_lua_directory(event.paths.decoration.creative) then
    core.log("error",
        "[Christmas Race] Creative nodes loading failed.")
    return
end

-- Special blocks
if not load_lua_directory(event.paths.special_blocks) then
    core.log("error",
        "[Christmas Race] Special blocks loading failed.")
    return
end

--------------------------------------------------
-- LOAD ITEMS
--------------------------------------------------

if not load_lua_directory(event.paths.items) then
    core.log("error",
        "[Christmas Race] Items loading failed.")
    return
end

--------------------------------------------------
-- LOAD ENTITIES
--------------------------------------------------

if not load_lua_directory(event.paths.entities) then
    core.log("error",
        "[Christmas Race] Entities loading failed.")
    return
end

--------------------------------------------------
-- LOAD REWARDS
--------------------------------------------------

if not load_file(event.paths.rewards .. "/init.lua") then
    core.log("error",
        "[Christmas Race] Rewards loading failed.")
    return
end

--------------------------------------------------
-- LOAD WELCOME FORM
--------------------------------------------------

if not load_file(event.paths.formspec .. "/welcome.lua") then
    core.log("error",
        "[Christmas Race] Welcome system could not load.")
    return
end

--------------------------------------------------
-- LOAD DASHBOARD
--------------------------------------------------

if not load_file(event.paths.formspec .. "/dashboard.lua") then
    core.log("error",
        "[Christmas Race] Dashboard loading failed.")
    return
end

--------------------------------------------------
-- INITIALIZATION
--------------------------------------------------

event.initialized = true

core.log("action",
    "[Christmas Race] Event initialized successfully.")

core.log("action",
    "[Christmas Race] Registered components: "
    .. "Functions, Craftable Nodes, Creative Nodes, "
    .. "Special Blocks, Items, Entities, Rewards, "
    .. "Welcome and Dashboard.")
