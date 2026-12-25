
--[[
    JUST-CRAFT EVENTS
    Christmas Race 2026

    File: functions/admin.lua
]]

local event = jc_event.events["christmas_race"]

if not event then
    core.log("error", "[Christmas Race] Event not found.")
    return
end

local function execute_action(name, action)
    local success, message = action()

    core.chat_send_player(
        name,
        "[Christmas Race] "
        .. (success and message or "Error: " .. tostring(message))
    )
end

--------------------------------------------------
-- OPEN REGISTRATION
--------------------------------------------------

core.register_chatcommand("jcr_open", {
    description = "Open Christmas Race registrations.",
    privs = {server = true},

    func = function(name)
        execute_action(name, function()
            return event.state.open_registration()
        end)
        return true
    end
})

--------------------------------------------------
-- CLOSE REGISTRATION
--------------------------------------------------

core.register_chatcommand("jcr_close", {
    description = "Close Christmas Race registrations.",
    privs = {server = true},

    func = function(name)
        execute_action(name, function()
            return event.state.close_registration()
        end)
        return true
    end
})

--------------------------------------------------
-- START EVENT
--------------------------------------------------

core.register_chatcommand("jcr_start", {
    description = "Start the 24-hour Christmas Race event.",
    privs = {server = true},

    func = function(name)
        execute_action(name, function()
            return event.state.start()
        end)
        return true
    end
})

--------------------------------------------------
-- PAUSE
--------------------------------------------------

core.register_chatcommand("jcr_pause", {
    description = "Pause Christmas Race.",
    privs = {server = true},

    func = function(name)
        execute_action(name, function()
            return event.state.pause()
        end)
        return true
    end
})

--------------------------------------------------
-- RESUME
--------------------------------------------------

core.register_chatcommand("jcr_resume", {
    description = "Resume Christmas Race.",
    privs = {server = true},

    func = function(name)
        execute_action(name, function()
            return event.state.resume()
        end)
        return true
    end
})

--------------------------------------------------
-- FINISH
--------------------------------------------------

core.register_chatcommand("jcr_finish", {
    description = "Finish Christmas Race immediately.",
    privs = {server = true},

    func = function(name)
        execute_action(name, function()
            return event.state.finish("administrator")
        end)
        return true
    end
})

--------------------------------------------------
-- STATUS
--------------------------------------------------

core.register_chatcommand("jcr_status", {
    description = "Check Christmas Race status.",
    privs = {server = true},

    func = function(name)
        local players = event.registration.get_players()

        core.chat_send_player(name,
            "========== CHRISTMAS RACE ==========")

        core.chat_send_player(name,
            "Event: " .. event.name)

        core.chat_send_player(name,
            "Edition: " .. event.edition)

        core.chat_send_player(name,
            "State: " .. event.state.get())

        core.chat_send_player(name,
            "Participants: " .. #players)

        core.chat_send_player(name,
            "Registrations: "
            .. (event.registration.open and "Open" or "Closed"))

        core.chat_send_player(name,
            "Start (UTC): "
            .. (event.state.get_start_time() > 0
                and os.date("!%d/%m/%Y %H:%M:%S",
                    event.state.get_start_time())
                or "Not started"))

        core.chat_send_player(name,
            "End (UTC): "
            .. (event.state.get_end_time() > 0
                and os.date("!%d/%m/%Y %H:%M:%S",
                    event.state.get_end_time())
                or "Not scheduled"))

        core.chat_send_player(name,
            "Remaining: "
            .. event.state.get_remaining()
            .. " seconds")

        core.chat_send_player(name,
            "====================================")

        return true
    end
})

--------------------------------------------------
-- PLAYERS
--------------------------------------------------

core.register_chatcommand("jcr_players", {
    description = "List Christmas Race participants.",
    privs = {server = true},

    func = function(name)
        local players = event.registration.get_players()

        core.chat_send_player(name,
            "===== CHRISTMAS RACE PARTICIPANTS =====")

        if #players == 0 then
            core.chat_send_player(name, "No participants registered.")
        else
            for index, player in ipairs(players) do
                core.chat_send_player(name,
                    index .. ". " .. player.name
                    .. " | Status: " .. tostring(player.status)
                    .. " | Progress: " .. tostring(player.progress))
            end
        end

        core.chat_send_player(name, "Total: " .. #players)
        return true
    end
})

--------------------------------------------------
-- RESET
--------------------------------------------------

core.register_chatcommand("jcr_reset", {
    description = "Reset Christmas Race event state.",
    privs = {server = true},

    func = function(name)
        execute_action(name, function()
            return event.state.reset()
        end)
        return true
    end
})

core.log("action",
    "[Christmas Race] Administration commands loaded.")
