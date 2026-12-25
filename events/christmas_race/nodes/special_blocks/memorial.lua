
-- ============================================
-- JUST-CRAFT CHRISTMAS RACE 2026
-- MEMORIAL BLOCKS
-- ============================================

local PREFIX = "jc_event:christmas_"

local SPEED_DURATION = 5
local PROTECTION_DURATION = 5
local SPEED_MULTIPLIER = 1.5

local active_players = {}
local protected_players = {}

-- ============================================
-- BLOCK REGISTRATION
-- ============================================

local function register_memorial_block(name, description, texture)
    core.register_node(PREFIX .. name, {
        description = description,
        tiles = {texture},

        drawtype = "normal",
        paramtype = "light",

        groups = {
            cracky = 2,
            oddly_breakable_by_hand = 2,
        },

        is_ground_content = false,
        walkable = true,
        pointable = true,
        diggable = true,

        drop = "",
    })
end

-- ============================================
-- MEMORIAL BLOCK
-- ============================================

register_memorial_block(
    "justcraft_memorial",
    "Just-Craft Memorial Block",
    "jce_justcraft_memorial.png"
)

-- ============================================
-- SANTA PROTECTION BLOCK
-- ============================================

register_memorial_block(
    "santa_protection",
    "Santa Protection Block",
    "jce_santa_protection.png"
)

-- ============================================
-- PLAYER EFFECTS
-- ============================================

local function activate_memorial(player)
    local properties = player:get_properties()
    local max_hp = properties and properties.hp_max or 20

    -- Restore player health
    player:set_hp(max_hp)

    -- Apply temporary movement speed
    local physics = player:get_physics_override()
    local original_speed = physics.speed or 1

    player:set_physics_override({
        speed = original_speed * SPEED_MULTIPLIER
    })

    core.after(SPEED_DURATION, function()
        if not player or not player:is_player() then
            return
        end

        player:set_physics_override({
            speed = original_speed
        })
    end)
end

local function activate_santa(player)
    local name = player:get_player_name()

    -- Enable temporary protection
    protected_players[name] =
        core.get_gametime() + PROTECTION_DURATION

    -- Play Santa's Ho Ho Ho sound
    core.sound_play(
        "jc_event_christmas_hoho",
        {
            pos = player:get_pos(),
            gain = 1.0,
            max_hear_distance = 20,
        },
        true
    )
end

-- ============================================
-- PLAYER PROTECTION
-- ============================================

core.register_on_punchplayer(function(
    player,
    hitter,
    time_from_last_punch,
    tool_capabilities,
    dir,
    damage
)
    if not player or not player:is_player() then
        return
    end

    if not hitter or not hitter:is_player() then
        return
    end

    local name = player:get_player_name()
    local expiration = protected_players[name]

    if expiration and core.get_gametime() < expiration then
        return true
    end

    return false
end)

-- ============================================
-- BLOCK DETECTION
-- ============================================

local function get_block_below(player)
    local pos = player:get_pos()

    if not pos then
        return nil
    end

    local properties = player:get_properties()
    local half_height = properties and
        properties.collisionbox and
        math.abs(properties.collisionbox[2]) or 1

    local check_pos = {
        x = math.floor(pos.x),
        y = math.floor(pos.y - half_height - 0.05),
        z = math.floor(pos.z),
    }

    return core.get_node(check_pos).name
end

core.register_globalstep(function(dtime)
    for _, player in ipairs(core.get_connected_players()) do
        local name = player:get_player_name()
        local block = get_block_below(player)

        local memorial = PREFIX .. "justcraft_memorial"
        local santa = PREFIX .. "santa_protection"

        if block == memorial or block == santa then
            if not active_players[name] then
                active_players[name] = true

                if block == memorial then
                    activate_memorial(player)

                elseif block == santa then
                    activate_santa(player)
                end
            end
        else
            active_players[name] = nil
        end
    end
end)

-- ============================================
-- CLEANUP
-- ============================================

core.register_on_leaveplayer(function(player)
    local name = player:get_player_name()

    active_players[name] = nil
    protected_players[name] = nil
end)

core.log(
    "action",
    "[JC Event] Memorial blocks registered: 2"
)
