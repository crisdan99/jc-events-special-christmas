
--[[
    JUST-CRAFT EVENTS
    Christmas Race 2026

    File: registration.lua

    Registration management.
    Includes player registration commands.
]]

local event = jc_event.events["christmas_race"]

if not event then
    core.log("error", "[Christmas Race] Event not found.")
    return
end

if not event.storage then
    core.log("error", "[Christmas Race] Storage unavailable.")
    return
end

--------------------------------------------------
-- INITIALIZE REGISTRATION
--------------------------------------------------

event.registration = event.registration or {}

local saved_players = event.storage.load(
    "participants",
    {}
)

if type(saved_players) ~= "table" then
    saved_players = {}
end

event.registration.players = saved_players
event.registration.open =
    event.registration.open or false

--------------------------------------------------
-- SAVE PARTICIPANTS
--------------------------------------------------

local function save_players()

    -- Save individual player files.
    for name, data in pairs(event.registration.players) do

        local success, message =
            event.storage.save_player(name, data)

        if not success then
            core.log("error",
                "[Christmas Race] Player save failed: "
                .. name .. " | " .. tostring(message))

            return false, message
        end
    end

    -- Save the complete participant index.
    local success, message = event.storage.save(
        "participants",
        event.registration.players
    )

    if not success then
        return false, message
    end

    return true
end

--------------------------------------------------
-- REGISTRATION CHECK
--------------------------------------------------

function event.registration.is_registered(player_name)

    return event.registration.players[player_name] ~= nil
end

--------------------------------------------------
-- REGISTER PLAYER
--------------------------------------------------

function event.registration.register(player_name)

    if type(player_name) ~= "string"
    or player_name == "" then
        return false, "Invalid player name."
    end

    if not event.registration.open then
        return false, "Registrations are closed."
    end

    if event.registration.is_registered(player_name) then
        return false, "You are already registered."
    end

    local player_data = {
        name = player_name,
        registered_at = os.time(),
        status = "registered",
        progress = 0,
        position = nil
    }

    event.registration.players[player_name] = player_data

    local success, message = save_players()

    if not success then
        event.registration.players[player_name] = nil

        event.storage.delete_player(player_name)

        return false, "Registration could not be saved."
    end

    return true, "Registration completed successfully."
end

--------------------------------------------------
-- UNREGISTER PLAYER
--------------------------------------------------

function event.registration.unregister(player_name)

    local previous =
        event.registration.players[player_name]

    if not previous then
        return false, "Player is not registered."
    end

    event.registration.players[player_name] = nil

    local success, message = event.storage.save(
        "participants",
        event.registration.players
    )

    if not success then
        event.registration.players[player_name] = previous
        return false, message
    end

    if not event.storage.delete_player(player_name) then
        core.log("warning",
            "[Christmas Race] Could not delete player file: "
            .. player_name)
    end

    return true, "Registration cancelled successfully."
end

--------------------------------------------------
-- GET PARTICIPANTS
--------------------------------------------------

function event.registration.get_players()

    local players = {}

    for _, data in pairs(event.registration.players) do
        players[#players + 1] = data
    end

    table.sort(players, function(a, b)
        return (a.registered_at or 0)
            < (b.registered_at or 0)
    end)

    return players
end

--------------------------------------------------
-- COUNT PARTICIPANTS
--------------------------------------------------

function event.registration.count()

    local count = 0

    for _ in pairs(event.registration.players) do
        count = count + 1
    end

    return count
end

--------------------------------------------------
-- OPEN REGISTRATION
--------------------------------------------------

function event.registration.open_registration()

    event.registration.open = true

    return true
end

--------------------------------------------------
-- CLOSE REGISTRATION
--------------------------------------------------

function event.registration.close_registration()

    event.registration.open = false

    return true
end

--------------------------------------------------
-- PLAYER REGISTRATION COMMAND
--------------------------------------------------

core.register_chatcommand("jcr_register", {
    description = "Register for Christmas Race.",

    privs = {},

    func = function(name)

        local success, message =
            event.registration.register(name)

        if success then
            return true, "[Christmas Race] " .. message
        end

        return false, "[Christmas Race] " .. message
    end
})

--------------------------------------------------
-- PLAYER UNREGISTER COMMAND
--------------------------------------------------

core.register_chatcommand("jcr_unregister", {
    description = "Cancel your Christmas Race registration.",

    privs = {},

    func = function(name)

        local success, message =
            event.registration.unregister(name)

        if success then
            return true, "[Christmas Race] " .. message
        end

        return false, "[Christmas Race] " .. message
    end
})

--------------------------------------------------
-- INITIAL SAVE
--------------------------------------------------

if not event.storage.exists("participants") then
    save_players()
else
    -- Ensure old participants receive individual files.
    save_players()
end

--------------------------------------------------
-- FINALIZATION
--------------------------------------------------

core.log("action",
    "[Christmas Race] Registration loaded. Participants: "
    .. event.registration.count())
