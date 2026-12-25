
--[[
    JUST-CRAFT EVENTS
    Christmas Race 2026

    File: functions/event_state.lua

    Persistent 24-hour event management.
]]

local event = jc_event.events["christmas_race"]

if not event or not event.storage or not event.registration then
    core.log("error", "[Christmas Race] Missing event dependencies.")
    return
end

local DURATION = 86400
local VALID_STATES = {
    pending = true,
    registration = true,
    ready = true,
    running = true,
    paused = true,
    finished = true
}

local saved = event.storage.load("event_state", {})

if type(saved) ~= "table" then
    saved = {}
end

event.state = event.state or {}
event.state.current = VALID_STATES[saved.current]
    and saved.current or "pending"

event.state.start_time = tonumber(saved.start_time) or 0
event.state.end_time = tonumber(saved.end_time) or 0
event.state.finished_at = tonumber(saved.finished_at) or 0

event.registration.open =
    saved.registration_open == true

--------------------------------------------------
-- SAVE
--------------------------------------------------

local function save_state()
    return event.storage.save("event_state", {
        current = event.state.current,
        start_time = event.state.start_time,
        end_time = event.state.end_time,
        finished_at = event.state.finished_at,
        registration_open = event.registration.open
    })
end

--------------------------------------------------
-- GETTERS
--------------------------------------------------

function event.state.get()
    return event.state.current
end

function event.state.get_start_time()
    return event.state.start_time
end

function event.state.get_end_time()
    return event.state.end_time
end

function event.state.get_remaining()
    if event.state.end_time <= 0 then
        return 0
    end

    return math.max(0, event.state.end_time - os.time())
end

function event.state.get_duration()
    return DURATION
end

function event.state.is_active()
    return event.state.current == "running"
        or event.state.current == "paused"
end

--------------------------------------------------
-- FINISH NOTIFICATIONS
--------------------------------------------------

local function notify_finished()
    for _, player in ipairs(core.get_connected_players()) do
        local name = player:get_player_name()

        core.chat_send_player(
            name,
            "[Christmas Race] The event has officially finished!"
        )

        if name == "crisdan" and event.show_finish_screen then
            event.show_finish_screen(player)
        end
    end
end

--------------------------------------------------
-- SET STATE
--------------------------------------------------

function event.state.set(new_state)
    if not VALID_STATES[new_state] then
        return false, "Invalid event state."
    end

    local previous = event.state.current
    event.state.current = new_state

    local success, message = save_state()

    if not success then
        event.state.current = previous
        return false, tostring(message)
    end

    return true, "State updated: " .. new_state
end

--------------------------------------------------
-- REGISTRATION
--------------------------------------------------

function event.state.open_registration()
    if event.state.current == "running" then
        if event.registration.open then
            return false, "Registrations are already open."
        end

        event.registration.open = true
        local success, message = save_state()

        if not success then
            event.registration.open = false
            return false, tostring(message)
        end

        return true, "Registrations opened while the event is running."
    end

    if event.state.current ~= "pending" then
        return false, "Registration cannot be opened in the current state."
    end

    event.state.current = "registration"
    event.registration.open = true

    local success, message = save_state()

    if not success then
        event.state.current = "pending"
        event.registration.open = false
        return false, tostring(message)
    end

    return true, "Registrations opened."
end

function event.state.close_registration()
    if event.state.current == "running" then
        if not event.registration.open then
            return false, "Registrations are already closed."
        end

        event.registration.open = false
        local success, message = save_state()

        if not success then
            event.registration.open = true
            return false, tostring(message)
        end

        return true, "Registrations closed. The event continues running."
    end

    if event.state.current ~= "registration" then
        return false, "Registrations are not open."
    end

    event.state.current = "ready"
    event.registration.open = false

    local success, message = save_state()

    if not success then
        event.state.current = "registration"
        event.registration.open = true
        return false, tostring(message)
    end

    return true, "Registrations closed."
end

--------------------------------------------------
-- START EVENT
--------------------------------------------------

function event.state.start()
    if event.state.current ~= "pending"
    and event.state.current ~= "registration"
    and event.state.current ~= "ready" then
        return false, "Event cannot be started in the current state."
    end

    local now = os.time()
    local previous_state = event.state.current
    local previous_registration = event.registration.open

    event.state.current = "running"
    event.state.start_time = now
    event.state.end_time = now + DURATION
    event.state.finished_at = 0
    event.registration.open = false

    local success, message = save_state()

    if not success then
        event.state.current = previous_state
        event.state.start_time = 0
        event.state.end_time = 0
        event.registration.open = previous_registration
        return false, tostring(message)
    end

    core.chat_send_all(
        "[Christmas Race] The event has started! Duration: 24 hours."
    )

    -- The sound file will be added separately by the project author.
    -- Expected asset: jc_event/sounds/jc_event_christmas_start.ogg
    core.sound_play("jc_event_christmas_start", {
        gain = 0.8,
        pitch = 1.0
    })

    return true,
        "Christmas Race started. Use /jcr_open to enable player registrations."
end

--------------------------------------------------
-- PAUSE
-- The 24-hour deadline continues running.
--------------------------------------------------

function event.state.pause()
    if event.state.current ~= "running" then
        return false, "Event is not running."
    end

    return event.state.set("paused")
end

--------------------------------------------------
-- RESUME
--------------------------------------------------

function event.state.resume()
    if event.state.current ~= "paused" then
        return false, "Event is not paused."
    end

    if event.state.get_remaining() <= 0 then
        event.state.finish("automatic")
        return false, "The 24-hour period has already expired."
    end

    return event.state.set("running")
end

--------------------------------------------------
-- FINISH EVENT
--------------------------------------------------

function event.state.finish(reason)
    if event.state.current ~= "running"
    and event.state.current ~= "paused" then
        return false, "Event cannot be finished now."
    end

    local previous = event.state.current

    event.state.current = "finished"
    event.state.finished_at = os.time()

    local success, message = save_state()

    if not success then
        event.state.current = previous
        return false, tostring(message)
    end

    notify_finished()

    core.log("action",
        "[Christmas Race] Event finished. Reason: "
        .. tostring(reason or "administrator"))

    return true, "Christmas Race has finished."
end

--------------------------------------------------
-- RESET
--------------------------------------------------

function event.state.reset()
    local previous = {
        current = event.state.current,
        start_time = event.state.start_time,
        end_time = event.state.end_time,
        finished_at = event.state.finished_at,
        registration_open = event.registration.open
    }

    event.state.current = "pending"
    event.state.start_time = 0
    event.state.end_time = 0
    event.state.finished_at = 0
    event.registration.open = false

    local success, message = save_state()

    if not success then
        event.state.current = previous.current
        event.state.start_time = previous.start_time
        event.state.end_time = previous.end_time
        event.state.finished_at = previous.finished_at
        event.registration.open = previous.registration_open

        return false, tostring(message)
    end

    return true, "Event state and timer reset."
end

--------------------------------------------------
-- AUTOMATIC EXPIRATION
--------------------------------------------------

local timer = 0

core.register_globalstep(function(delta)
    if event.state.current ~= "running"
    and event.state.current ~= "paused" then
        return
    end

    timer = timer + delta

    if timer < 1 then
        return
    end

    timer = 0

    if event.state.end_time > 0
    and os.time() >= event.state.end_time then
        event.state.finish("automatic")
    end
end)

--------------------------------------------------
-- RECOVERY
--------------------------------------------------

if event.state.current == "running"
or event.state.current == "paused" then

    if event.state.end_time <= 0 then
        core.log("error",
            "[Christmas Race] Invalid saved deadline.")
        event.state.current = "finished"
        event.state.finished_at = os.time()
        save_state()

    elseif os.time() >= event.state.end_time then
        event.state.finish("automatic_recovery")
    end
end

if not event.storage.exists("event_state") then
    save_state()
end

core.log("action",
    "[Christmas Race] State recovered: "
    .. event.state.current
    .. " | Remaining: "
    .. event.state.get_remaining()
    .. " seconds.")
