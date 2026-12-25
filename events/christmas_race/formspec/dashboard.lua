
--[[
    JUST-CRAFT EVENTS
    Christmas Race 2026

    File: formspec/dashboard.lua

    Main player dashboard.
]]

local event = jc_event.events["christmas_race"]

if not event then
    core.log("error", "[Christmas Race] Event not found.")
    return
end

local FORMNAME = "christmas_race:dashboard"
local FINISH_FORM = "christmas_race:event_finished"

local dashboard_players = {}
local refresh_running = {}

--------------------------------------------------
-- TIME FORMAT
--------------------------------------------------

local function format_time(seconds)
    seconds = math.max(0, math.floor(seconds or 0))

    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local secs = seconds % 60

    return string.format("%02d:%02d:%02d",
        hours, minutes, secs)
end

--------------------------------------------------
-- PLAYER REGISTRATION DATA
--------------------------------------------------

local function get_registration_data(name)
    local result = {
        registered = false,
        status = "Not registered",
        progress = 0,
        position = "N/A"
    }

    if not event.registration then
        return result
    end

    local players = event.registration.get_players()

    for index, data in ipairs(players) do
        if data.name == name then
            result.registered = true
            result.status = tostring(data.status or "Registered")
            result.progress = tonumber(data.progress) or 0
            result.position = index
            break
        end
    end

    return result
end

--------------------------------------------------
-- DASHBOARD FORM
--------------------------------------------------

function event.show_dashboard(player)
    if not player or not player:is_player() then
        return false
    end

    local name = player:get_player_name()
    local remaining = event.state.get_remaining()
    local state = event.state.get()

    local data = get_registration_data(name)

    local rewards = event.rewards
        and event.rewards.get_status(name)
        or {}

    local daily_status = rewards.daily_claimed
        and "Claimed" or "Pending"

    local fortune_status = rewards.fortune_claimed
        and "Claimed" or "Available"

    local formspec = {
        "formspec_version[6]",
        "size[16,12]",
        "position[0.5,0.5]",
        "anchor[0.5,0.5]",
        "bgcolor[#ffffff;true;#ffffff]",
        "style_type[label;textcolor=#b5121b]",
        "style_type[button;textcolor=#ffffff]",

        "box[0,0;16,1.1;#f5e8e8]",
        "label[0.7,0.42;CHRISTMAS RACE HUB]",
        "label[11.2,0.42;JUST-CRAFT 2026]",

        "label[0.8,1.55;Welcome, "
            .. core.formspec_escape(name) .. "]",

        "box[0.7,2.15;14.6,1.8;#fff4f4]",
        "label[1.1,2.48;CHRISTMAS RACE COUNTDOWN]",
        "label[1.1,3.05;"
            .. format_time(remaining) .. "]",
        "label[9.1,2.55;EVENT STATUS]",
        "label[9.1,3.08;"
            .. core.formspec_escape(state) .. "]",

        "box[0.7,4.35;7.1,2.45;#f8eeee]",
        "label[1.1,4.72;SPECIAL REWARDS]",
        "label[1.1,5.28;Christmas Fortune]",
        "label[1.1,5.72;Status: "
            .. fortune_status .. "]",
        "button[1.1,6.12;5.9,0.55;open_special;Open Special Rewards]",

        "box[8.2,4.35;7.1,2.45;#f8eeee]",
        "label[8.6,4.72;DAILY REWARDS]",
        "label[8.6,5.28;Just-Craft Memorial Block]",
        "label[8.6,5.72;Status: "
            .. daily_status .. "]",
        "button[8.6,6.12;5.9,0.55;open_daily;View Daily Rewards]",

        "box[0.7,7.2;14.6,2.55;#fff4f4]",
        "label[1.1,7.58;MY PLAYER STATISTICS]",
        "label[1.1,8.18;Registration: "
            .. (data.registered and "Registered" or "Not registered") .. "]",
        "label[1.1,8.72;Player status: "
            .. core.formspec_escape(data.status) .. "]",
        "label[8.0,8.18;Progress: "
            .. tostring(data.progress) .. "]",
        "label[8.0,8.72;Position: "
            .. tostring(data.position) .. "]",

        "button_exit[12.4,10.55;2.2,0.7;close;Close]"
    }

    dashboard_players[name] = true

    core.show_formspec(
        name,
        FORMNAME,
        table.concat(formspec)
    )

    return true
end

--------------------------------------------------
-- DASHBOARD ACTIONS
--------------------------------------------------

core.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= FORMNAME then
        return false
    end

    local name = player:get_player_name()

    if fields.quit or fields.close then
        dashboard_players[name] = nil
        return true
    end

    if fields.open_special then
        dashboard_players[name] = nil

        if event.rewards then
            event.rewards.show_fortune(player)
        end

        return true
    end

    if fields.open_daily then
        dashboard_players[name] = nil

        if event.rewards then
            event.rewards.show_daily(player)
        end

        return true
    end

    return true
end)

--------------------------------------------------
-- FINISH SCREEN
--------------------------------------------------

function event.show_finish_screen(player)
    if not player or not player:is_player() then
        return false
    end

    local name = player:get_player_name()

    core.show_formspec(
        name,
        FINISH_FORM,
        table.concat({
            "formspec_version[6]",
            "size[12,8]",
            "position[0.5,0.5]",
            "anchor[0.5,0.5]",
            "bgcolor[#ffffff;true;#ffffff]",
            "style_type[label;textcolor=#b5121b]",
            "style_type[button;textcolor=#ffffff]",
            "box[0,0;12,1;#f5e8e8]",
            "label[4.2,0.42;CHRISTMAS RACE]",
            "label[4.4,2.1;EVENT FINISHED]",
            "label[2.0,3.2;The Christmas Race event has officially ended.]",
            "label[3.4,4.1;Thank you for participating!]",
            "button_exit[4.5,6.0;3,0.8;close;Close]"
        })
    )

    return true
end

--------------------------------------------------
-- FINISH SCREEN HANDLER
--------------------------------------------------

core.register_on_player_receive_fields(function(player, formname, fields)
    if formname == FINISH_FORM then
        return true
    end

    return false
end)

--------------------------------------------------
-- SHOW FINISH SCREEN TO ADMIN AFTER REJOIN
--------------------------------------------------

core.register_on_joinplayer(function(player)
    local name = player:get_player_name()

    if name ~= "crisdan" then
        return
    end

    core.after(8, function()
        local current = core.get_player_by_name(name)

        if current and event.state.get() == "finished" then
            event.show_finish_screen(current)
        end
    end)
end)

--------------------------------------------------
-- LIVE DASHBOARD REFRESH
--------------------------------------------------

local original_show_dashboard = event.show_dashboard

local function schedule_dashboard_refresh(name)

    if refresh_running[name] then
        return
    end

    refresh_running[name] = true

    core.after(1, function()

        if not dashboard_players[name] then
            refresh_running[name] = nil
            return
        end

        local player = core.get_player_by_name(name)

        if not player then
            dashboard_players[name] = nil
            refresh_running[name] = nil
            return
        end

        if event.state.get() == "finished" then
            dashboard_players[name] = nil
            refresh_running[name] = nil
            return
        end

        original_show_dashboard(player)

        refresh_running[name] = nil

        schedule_dashboard_refresh(name)
    end)
end

--------------------------------------------------
-- DASHBOARD REFRESH INITIALIZATION
--------------------------------------------------

event.show_dashboard = function(player)

    local success = original_show_dashboard(player)

    if success then
        schedule_dashboard_refresh(
            player:get_player_name()
        )
    end

    return success
end

--------------------------------------------------
-- PLAYER LEAVE CLEANUP
--------------------------------------------------

core.register_on_leaveplayer(function(player)
    local name = player:get_player_name()

    dashboard_players[name] = nil
end)

--------------------------------------------------
-- INITIALIZATION
--------------------------------------------------

core.log("action",
    "[Christmas Race] Dashboard loaded.")
