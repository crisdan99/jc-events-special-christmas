
--[[
    JUST-CRAFT EVENTS
    Christmas Race 2026

    File: player_data.lua

    Individual participant data management.
]]

local event = jc_event.events["christmas_race"]

if not event then
    core.log("error", "[Christmas Race] Event not found.")
    return
end

if not event.registration or not event.storage then
    core.log("error", "[Christmas Race] Missing dependencies.")
    return
end

--------------------------------------------------
-- INITIALIZE
--------------------------------------------------

event.player_data = event.player_data or {}

--------------------------------------------------
-- SAVE PLAYER DATA
--------------------------------------------------

local function save_player_data(player_name)

    local data = event.registration.players[player_name]

    if not data then
        return false, "Player not found."
    end

    -- Save individual file first.
    local success, message =
        event.storage.save_player(player_name, data)

    if not success then
        return false, message
    end

    -- Update the participant index.
    success, message = event.storage.save(
        "participants",
        event.registration.players
    )

    if not success then
        return false, message
    end

    return true
end

--------------------------------------------------
-- GET PLAYER DATA
--------------------------------------------------

function event.player_data.get(player_name)

    if type(player_name) ~= "string" then
        return nil
    end

    local data = event.registration.players[player_name]

    if not data then
        return nil
    end

    return data
end

--------------------------------------------------
-- CHECK EXISTENCE
--------------------------------------------------

function event.player_data.exists(player_name)

    return event.player_data.get(player_name) ~= nil
end

--------------------------------------------------
-- UPDATE PROGRESS
--------------------------------------------------

function event.player_data.set_progress(player_name, progress)

    local data = event.player_data.get(player_name)

    if not data then
        return false, "Player is not registered."
    end

    if type(progress) ~= "number"
    or progress < 0 then
        return false, "Invalid progress."
    end

    local previous = data.progress

    data.progress = progress

    local success, message =
        save_player_data(player_name)

    if not success then
        data.progress = previous
        return false, message
    end

    return true, "Progress updated."
end

--------------------------------------------------
-- UPDATE STATUS
--------------------------------------------------

function event.player_data.set_status(player_name, status)

    local data = event.player_data.get(player_name)

    if not data then
        return false, "Player is not registered."
    end

    if type(status) ~= "string"
    or status == "" then
        return false, "Invalid status."
    end

    local previous = data.status

    data.status = status

    local success, message =
        save_player_data(player_name)

    if not success then
        data.status = previous
        return false, message
    end

    return true, "Status updated."
end

--------------------------------------------------
-- UPDATE POSITION
--------------------------------------------------

function event.player_data.set_position(player_name, position)

    local data = event.player_data.get(player_name)

    if not data then
        return false, "Player is not registered."
    end

    if position ~= nil and (
        type(position) ~= "number"
        or position < 1
        or position % 1 ~= 0
    ) then
        return false, "Invalid position."
    end

    local previous = data.position

    data.position = position

    local success, message =
        save_player_data(player_name)

    if not success then
        data.position = previous
        return false, message
    end

    return true, "Position updated."
end

--------------------------------------------------
-- GET SUMMARY
--------------------------------------------------

function event.player_data.get_summary(player_name)

    local data = event.player_data.get(player_name)

    if not data then
        return nil
    end

    return {
        name = data.name,
        registered_at = data.registered_at,
        status = data.status,
        progress = data.progress,
        position = data.position
    }
end

--------------------------------------------------
-- RESET PLAYER DATA
--------------------------------------------------

function event.player_data.reset(player_name)

    local data = event.player_data.get(player_name)

    if not data then
        return false, "Player is not registered."
    end

    local previous = {
        status = data.status,
        progress = data.progress,
        position = data.position
    }

    data.status = "registered"
    data.progress = 0
    data.position = nil

    local success, message =
        save_player_data(player_name)

    if not success then
        data.status = previous.status
        data.progress = previous.progress
        data.position = previous.position

        return false, message
    end

    return true, "Player data reset."
end

--------------------------------------------------
-- FINALIZATION
--------------------------------------------------

core.log("action",
    "[Christmas Race] Individual player data loaded.")
