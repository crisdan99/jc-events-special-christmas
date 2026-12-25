
--[[
    JUST-CRAFT EVENTS
    Christmas Race 2026

    File: formspec/welcome.lua
]]

local event = jc_event.events["christmas_race"]

if not event then
    return
end

local IMAGE_NAME = event.welcome_texture
    or "jc_event_christmas_welcome.png"
local FORMNAME = "christmas_race:welcome"

--------------------------------------------------
-- SERVER DATE AND TIME (UTC)
--------------------------------------------------

local function get_server_date()
    return os.date("!%d/%m/%Y")
end

local function get_server_time()
    return os.date("!%H:%M")
end

--------------------------------------------------
-- SHOW WELCOME
--------------------------------------------------

function event.show_welcome(player)
    if not player or not player:is_player() then
        return false
    end

    local name = player:get_player_name()

    local formspec = {
        "formspec_version[4]",
        "size[16,9]",
        "position[0.5,0.5]",
        "anchor[0.5,0.5]",
        "no_prepend[]",
        "bgcolor[#00000000;true]",

        "image[0,0;16,9;" .. IMAGE_NAME .. "]",

        "label[3.02,8.10;"
            .. core.formspec_escape(name) .. "]",

        "label[7.18,8.16;"
            .. get_server_date() .. "]",

        "label[11.21,8.16;"
            .. get_server_time() .. "]"
    }

    core.show_formspec(
        name,
        FORMNAME,
        table.concat(formspec)
    )

    return true
end

--------------------------------------------------
-- CLOSE WELCOME -> OPEN DASHBOARD
--------------------------------------------------

core.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= FORMNAME then
        return false
    end

    if fields.quit then
        local name = player:get_player_name()

        core.after(0.2, function()
            local current = core.get_player_by_name(name)

            if current and event.show_dashboard then
                event.show_dashboard(current)
            end
        end)

        return true
    end

    return true
end)

--------------------------------------------------
-- PLAYER JOIN
--------------------------------------------------

core.register_on_joinplayer(function(player)
    local name = player:get_player_name()

    core.after(7, function()
        local current = core.get_player_by_name(name)

        if current then
            event.show_welcome(current)
        end
    end)
end)

core.log("action",
    "[Christmas Race] Welcome system loaded.")
