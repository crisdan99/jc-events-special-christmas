
--[[
    JUST-CRAFT EVENTS
    Christmas Race 2026
    File: storage.lua

    Persistent file storage.
    Uses the world directory and atomic file writes.
    Includes legacy ModStorage migration.
]]

local event = jc_event.events["christmas_race"]

if not event then
    core.log("error", "[Christmas Race] Event not found.")
    return
end

local mod_storage = core.get_mod_storage()

event.storage = event.storage or {}

local ROOT = core.get_worldpath()
    .. "/jc_event/christmas_race/storage"

local PLAYER_DIR = ROOT .. "/players"
local PREFIX = "christmas_race:"
local VERSION = 2

--------------------------------------------------
-- INITIALIZATION
--------------------------------------------------

local function initialize_directories()
    if not core.mkdir(ROOT) then
        return false
    end

    if not core.mkdir(PLAYER_DIR) then
        return false
    end

    return true
end

if not initialize_directories() then
    core.log("error",
        "[Christmas Race] Could not create storage directories.")
    return
end

--------------------------------------------------
-- VALIDATE KEYS
--------------------------------------------------

local function valid_key(key)
    return type(key) == "string"
        and key ~= ""
        and key:match("^[%w_-]+$") ~= nil
end

local function get_file_path(key)
    if not valid_key(key) then
        return nil
    end

    return ROOT .. "/" .. key .. ".dat"
end

--------------------------------------------------
-- FILE READING
--------------------------------------------------

local function read_file(path)
    local file = io.open(path, "rb")

    if not file then
        return nil
    end

    local content = file:read("*a")
    file:close()

    return content
end

--------------------------------------------------
-- FILE WRITING
--------------------------------------------------

local function write_file(path, content)
    local success = core.safe_file_write(path, content)

    if not success then
        return false, "File write failed."
    end

    return true
end

--------------------------------------------------
-- SAVE DATA
--------------------------------------------------

function event.storage.save(key, data)

    local path = get_file_path(key)

    if not path then
        return false, "Invalid storage key."
    end

    local success, serialized = pcall(
        core.serialize,
        data
    )

    if not success or type(serialized) ~= "string" then
        return false, "Data serialization failed."
    end

    local written, message = write_file(path, serialized)

    if not written then
        return false, message
    end

    -- Keep legacy storage synchronized.
    mod_storage:set_string(
        PREFIX .. key,
        serialized
    )

    return true, "Data saved successfully."
end

--------------------------------------------------
-- LOAD DATA
--------------------------------------------------

function event.storage.load(key, default_value)

    local path = get_file_path(key)

    if not path then
        return default_value, false
    end

    local serialized = read_file(path)

    -- Migrate legacy ModStorage if the file does not exist.
    if not serialized or serialized == "" then

        local legacy = mod_storage:get_string(
            PREFIX .. key
        )

        if legacy ~= "" then

            local success, data = pcall(
                core.deserialize,
                legacy,
                true
            )

            if success and data ~= nil then
                write_file(path, legacy)
                return data, true
            end
        end

        return default_value, false
    end

    local success, data = pcall(
        core.deserialize,
        serialized,
        true
    )

    if not success or data == nil then
        core.log("error",
            "[Christmas Race] Invalid data file: " .. key)

        return default_value, false
    end

    return data, true
end

--------------------------------------------------
-- DELETE DATA
--------------------------------------------------

function event.storage.delete(key)

    local path = get_file_path(key)

    if not path then
        return false
    end

    if core.path_exists(path) then
        local success = os.remove(path)

        if not success then
            return false
        end
    end

    mod_storage:set_string(PREFIX .. key, "")

    return true
end

--------------------------------------------------
-- CHECK EXISTENCE
--------------------------------------------------

function event.storage.exists(key)

    local path = get_file_path(key)

    if not path then
        return false
    end

    if core.path_exists(path) then
        return true
    end

    return mod_storage:get_string(
        PREFIX .. key
    ) ~= ""
end

--------------------------------------------------
-- PLAYER FILE PATH
--------------------------------------------------

local function encode_player_name(name)

    if type(name) ~= "string" or name == "" then
        return nil
    end

    return (name:gsub(".", function(character)
        return string.format("%02x", string.byte(character))
    end))
end

local function get_player_path(name)

    local encoded = encode_player_name(name)

    if not encoded then
        return nil
    end

    return PLAYER_DIR .. "/" .. encoded .. ".dat"
end

--------------------------------------------------
-- SAVE INDIVIDUAL PLAYER
--------------------------------------------------

function event.storage.save_player(name, data)

    local path = get_player_path(name)

    if not path then
        return false, "Invalid player name."
    end

    local success, serialized = pcall(
        core.serialize,
        data
    )

    if not success or type(serialized) ~= "string" then
        return false, "Player serialization failed."
    end

    local written, message = write_file(path, serialized)

    if not written then
        return false, message
    end

    return true
end

--------------------------------------------------
-- LOAD INDIVIDUAL PLAYER
--------------------------------------------------

function event.storage.load_player(name)

    local path = get_player_path(name)

    if not path then
        return nil, false
    end

    local serialized = read_file(path)

    if not serialized then
        return nil, false
    end

    local success, data = pcall(
        core.deserialize,
        serialized,
        true
    )

    if not success or type(data) ~= "table" then
        core.log("error",
            "[Christmas Race] Invalid player file: " .. name)

        return nil, false
    end

    return data, true
end

--------------------------------------------------
-- DELETE INDIVIDUAL PLAYER
--------------------------------------------------

function event.storage.delete_player(name)

    local path = get_player_path(name)

    if not path then
        return false
    end

    if core.path_exists(path) then
        return os.remove(path)
    end

    return true
end

--------------------------------------------------
-- STORAGE VERSION
--------------------------------------------------

local old_version = mod_storage:get_int(
    PREFIX .. "version"
)

if old_version < VERSION then
    mod_storage:set_int(
        PREFIX .. "version",
        VERSION
    )
end

--------------------------------------------------
-- FINALIZATION
--------------------------------------------------

core.log("action",
    "[Christmas Race] File storage loaded: " .. ROOT)
