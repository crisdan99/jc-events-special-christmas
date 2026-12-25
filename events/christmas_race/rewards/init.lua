
--[[
    JUST-CRAFT EVENTS
    Christmas Race 2026

    File: rewards/init.lua

    24-hour rewards system.
]]

local event = jc_event.events["christmas_race"]

if not event or not event.storage or not event.state then
    core.log("error", "[Christmas Race] Rewards dependencies missing.")
    return
end

event.rewards = event.rewards or {}

local PREFIX = "christmas_rewards:"

--------------------------------------------------
-- REWARD CONFIGURATION
--------------------------------------------------

local DAILY_REWARD = {
    name = "Just-Craft Memorial Block",
    item = "jc_event:christmas_justcraft_memorial"
}

local FORTUNE_ITEMS = {
    "jc_event:jc_glacial_oath",
    "jc_event:candy_pickaxe",
    "jc_event:frost_burst_ball",
    "jc_event:arctic_veil_potion"
}

--------------------------------------------------
-- STORAGE
--------------------------------------------------

local function load_players()
    local data = event.storage.load("rewards_players", {})

    if type(data) ~= "table" then
        return {}
    end

    return data
end

local function save_players(data)
    return event.storage.save("rewards_players", data)
end

local function get_player_data(name)
    local all = load_players()

    if type(all[name]) ~= "table" then
        all[name] = {
            daily_claimed = false,
            fortune_claimed = false,
            fortune_item = nil
        }
    end

    return all, all[name]
end

--------------------------------------------------
-- EVENT STATUS
--------------------------------------------------

function event.rewards.is_active()
    return event.state.is_active()
        and event.state.get_remaining() > 0
end

function event.rewards.get_status(name)
    local _, data = get_player_data(name)

    return {
        active = event.rewards.is_active(),
        daily_claimed = data.daily_claimed == true,
        fortune_claimed = data.fortune_claimed == true,
        fortune_item = data.fortune_item
    }
end

--------------------------------------------------
-- ITEM DELIVERY
--------------------------------------------------

local function give_item(player, item_name)
    local stack = ItemStack(item_name)

    if stack:is_empty() then
        core.log("error",
            "[Christmas Race] Invalid reward item: " .. item_name)
        return false
    end

    local inventory = player:get_inventory()
    local leftover = inventory:add_item("main", stack)

    if not leftover:is_empty() then
        core.add_item(player:get_pos(), leftover)
    end

    return true
end

--------------------------------------------------
-- DAILY REWARD
--------------------------------------------------

function event.rewards.claim_daily(player)
    if not player or not player:is_player() then
        return false, "Invalid player."
    end

    if not event.rewards.is_active() then
        return false, "Christmas Race is not active."
    end

    local name = player:get_player_name()
    local all, data = get_player_data(name)

    if data.daily_claimed then
        return false, "You have already claimed your reward."
    end

    if not give_item(player, DAILY_REWARD.item) then
        return false, "Reward item could not be delivered."
    end

    data.daily_claimed = true

    local success, message = save_players(all)

    if not success then
        core.log("error",
            "[Christmas Race] Could not save daily reward claim: "
            .. tostring(message))
        return false, "Reward record could not be saved."
    end

    core.chat_send_player(name,
        "[Christmas Race] Daily reward received: "
        .. DAILY_REWARD.name)

    return true, "Daily reward claimed."
end

--------------------------------------------------
-- CHRISTMAS FORTUNE
--------------------------------------------------

function event.rewards.show_fortune(player)
    if not player or not player:is_player() then
        return false
    end

    local name = player:get_player_name()
    local status = event.rewards.get_status(name)

    local formspec = {
        "formspec_version[6]",
        "size[10,8]",
        "bgcolor[#101827;true]",
        "box[0,0;10,0.8;#1c2a3d]",
        "label[0.4,0.35;Christmas Fortune]",
        "label[0.5,1.1;Choose one free reward.]",
        "label[0.5,1.6;All available items are shown below.]"
    }

    local positions = {
        {0.8, 2.6},
        {3.2, 2.6},
        {5.6, 2.6},
        {8.0, 2.6}
    }

    for index, item_name in ipairs(FORTUNE_ITEMS) do
        local pos = positions[index]
        local label = item_name:match(":(.+)$") or item_name

        formspec[#formspec + 1] =
            "item_image_button["
            .. pos[1] .. "," .. pos[2]
            .. ";1,1;" .. item_name
            .. ";fortune_" .. index .. ";]"

        formspec[#formspec + 1] =
            "label[" .. (pos[1] - 0.3)
            .. ",3.7;" .. core.formspec_escape(label) .. "]"
    end

    if status.fortune_claimed then
        formspec[#formspec + 1] =
            "label[0.8,5.3;You have already claimed your special reward.]"
    else
        formspec[#formspec + 1] =
            "label[0.8,5.3;One free selection is available during this event.]"
    end

    formspec[#formspec + 1] =
        "button_exit[7.6,6.8;1.8,0.7;close;Close]"

    core.show_formspec(
        name,
        "christmas_race:fortune",
        table.concat(formspec)
    )

    return true
end

--------------------------------------------------
-- FORTUNE SELECTION HANDLER
--------------------------------------------------

core.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= "christmas_race:fortune" then
        return false
    end

    if fields.close or fields.quit then
        return true
    end

    if not event.rewards.is_active() then
        return true
    end

    local name = player:get_player_name()
    local all, data = get_player_data(name)

    if data.fortune_claimed then
        core.chat_send_player(name,
            "[Christmas Fortune] You have already claimed your reward.")
        return true
    end

    for index, item_name in ipairs(FORTUNE_ITEMS) do
        if fields["fortune_" .. index] then

            if not give_item(player, item_name) then
                core.chat_send_player(name,
                    "[Christmas Fortune] Invalid reward item.")
                return true
            end

            data.fortune_claimed = true
            data.fortune_item = item_name

            local success, message = save_players(all)

            if not success then
                core.log("error",
                    "[Christmas Fortune] Save failed: "
                    .. tostring(message))
                return true
            end

            core.chat_send_player(name,
                "[Christmas Fortune] Received: " .. item_name)

            event.rewards.show_fortune(player)
            return true
        end
    end

    return true
end)

--------------------------------------------------
-- DAILY REWARD SCREEN
--------------------------------------------------

function event.rewards.show_daily(player)
    if not player or not player:is_player() then
        return false
    end

    local name = player:get_player_name()
    local status = event.rewards.get_status(name)

    local formspec = {
        "formspec_version[6]",
        "size[9,6]",
        "bgcolor[#101827;true]",
        "box[0,0;9,0.8;#1c2a3d]",
        "label[0.4,0.35;Daily Rewards]",
        "item_image[1,1.5;1.2,1.2;"
            .. DAILY_REWARD.item .. "]",
        "label[2.5,1.7;"
            .. core.formspec_escape(DAILY_REWARD.name) .. "]"
    }

    if status.daily_claimed then
        formspec[#formspec + 1] =
            "label[1,3.4;Your reward has already been claimed.]"
    elseif status.active then
        formspec[#formspec + 1] =
            "button[2.5,3.2;4,0.9;claim_daily;Claim Reward]"
    else
        formspec[#formspec + 1] =
            "label[1,3.4;The reward period is not active.]"
    end

    formspec[#formspec + 1] =
        "button_exit[6.8,4.8;1.7,0.7;close;Close]"

    core.show_formspec(
        name,
        "christmas_race:daily_rewards",
        table.concat(formspec)
    )

    return true
end

--------------------------------------------------
-- DAILY REWARD HANDLER
--------------------------------------------------

core.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= "christmas_race:daily_rewards" then
        return false
    end

    if fields.close or fields.quit then
        return true
    end

    if fields.claim_daily then
        event.rewards.claim_daily(player)
        event.rewards.show_daily(player)
        return true
    end

    return true
end)

--------------------------------------------------
-- PLAYER JOIN
--------------------------------------------------

core.register_on_joinplayer(function(player)
    core.after(3, function()
        local current = core.get_player_by_name(
            player:get_player_name()
        )

        if current and event.rewards.is_active() then
            local status = event.rewards.get_status(
                current:get_player_name()
            )

            if not status.daily_claimed then
                event.rewards.claim_daily(current)
            end
        end
    end)
end)

--------------------------------------------------
-- PLAYER COMMANDS
--------------------------------------------------

core.register_chatcommand("fortuna_navidad", {
    description = "Open Christmas Fortune.",
    privs = {},

    func = function(name)
        local player = core.get_player_by_name(name)

        if not player then
            return false, "Player not found."
        end

        if not event.rewards.is_active() then
            return false, "Christmas Fortune is not active."
        end

        event.rewards.show_fortune(player)
        return true, "Christmas Fortune opened."
    end
})

core.register_chatcommand("jcr_rewards", {
    description = "View your Christmas Race rewards.",
    privs = {},

    func = function(name)
        local player = core.get_player_by_name(name)

        if not player then
            return false, "Player not found."
        end

        event.rewards.show_daily(player)
        return true, "Daily Rewards opened."
    end
})

--------------------------------------------------
-- EVENT REGISTRATION
--------------------------------------------------

jc_event.events.fortuna_navidad = {
    id = "fortuna_navidad",
    name = "Christmas Fortune",
    edition = "2026",
    description = "Free special reward selection.",
    duration_hours = 24,
    command = "/fortuna_navidad",
    initialized = true
}

core.log("action",
    "[Christmas Race] 24-hour rewards system loaded.")
