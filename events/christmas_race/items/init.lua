
-- ============================================
-- JUST-CRAFT CHRISTMAS RACE 2026
-- INVENTORY ITEMS
-- ============================================

local PREFIX = "jc_event:"

-- ============================================
-- 1. CANDY CANE
-- ============================================

core.register_craftitem(PREFIX .. "candy_cane", {
    description = "Candy Cane",
    inventory_image = "jce_candy_cane_item.png",
    stack_max = 99,
})

-- ============================================
-- 2. JC GLACIAL OATH - CLASS C
-- ============================================

core.register_tool(PREFIX .. "jc_glacial_oath", {
    description = "JC Glacial Oath (Class C)",
    inventory_image = "jce_glacial_oath.png",
    wield_image = "jce_glacial_oath.png",
    stack_max = 1,

    tool_capabilities = {
        full_punch_interval = 0.8,
        max_drop_level = 1,
        groupcaps = {},
        damage_groups = {
            fleshy = 8,
        },
    },
})

-- ============================================
-- 3. GINGERBREAD COOKIE
-- ============================================

core.register_craftitem(PREFIX .. "gingerbread_cookie", {
    description = "Gingerbread Cookie",
    inventory_image = "jce_gingerbread_cookie.png",
    stack_max = 99,
    on_use = core.item_eat(4),
})

-- ============================================
-- 4. SANTA'S GREETING CARD
-- ============================================

core.register_craftitem(PREFIX .. "santa_card", {
    description = "Santa's Greeting Card",
    inventory_image = "jce_santa_card.png",
    stack_max = 99,
})

-- ============================================
-- 5. CANDY PICKAXE - CLASS C
-- ============================================

core.register_tool(PREFIX .. "candy_pickaxe", {
    description = "Candy Pickaxe (Class C)",
    inventory_image = "jce_candy_pickaxe.png",
    wield_image = "jce_candy_pickaxe.png",
    stack_max = 1,

    tool_capabilities = {
        full_punch_interval = 1.0,
        max_drop_level = 1,

        groupcaps = {
            cracky = {
                times = {
                    [1] = 2.0,
                    [2] = 1.0,
                    [3] = 0.5,
                },
                uses = 35,
                maxlevel = 2,
            },
        },

        damage_groups = {
            fleshy = 3,
        },
    },

    after_use = function(itemstack, user, node, digparams)
        if user and user:is_player() then
            local hp = user:get_hp()
            local properties = user:get_properties()
            local max_hp = properties.hp_max or 20

            user:set_hp(math.min(max_hp, hp + 1))
        end

        return itemstack
    end,
})

-- ============================================
-- 6. CHRISTMAS STAR
-- ============================================

core.register_craftitem(PREFIX .. "christmas_star", {
    description = "Christmas Star",
    inventory_image = "jce_christmas_star.png",
    stack_max = 99,
})

-- ============================================
-- 7. FROST BURST BALL - CLASS C
-- ============================================

local BALL_ENTITY = PREFIX .. "frost_burst_projectile"

core.register_entity(BALL_ENTITY, {
    initial_properties = {
        physical = true,
        collide_with_objects = true,

        collisionbox = {
            -0.15, -0.15, -0.15,
            0.15, 0.15, 0.15
        },

        visual = "sprite",

        visual_size = {
            x = 0.45,
            y = 0.45,
        },

        textures = {
            "jce_frost_burst_ball.png"
        },

        pointable = false,
        static_save = false,
    },

    timer = 0,
    thrower = "",

    on_activate = function(self, staticdata)
        self.thrower = staticdata or ""
        self.timer = 0
    end,

    on_step = function(self, dtime)
        self.timer = self.timer + dtime

        if self.timer >= 1.3 then
            local pos = self.object:get_pos()

            if pos then
                local radius = 3
                local damage = 6

                local objects = core.get_objects_inside_radius(
                    pos,
                    radius
                )

                for _, object in ipairs(objects) do
                    if object:is_player() then
                        local player_name = object:get_player_name()

                        if player_name ~= self.thrower then
                            object:punch(
                                self.object,
                                1.0,
                                {
                                    full_punch_interval = 1.0,
                                    damage_groups = {
                                        fleshy = damage,
                                    },
                                },
                                {x = 0, y = 1, z = 0}
                            )
                        end
                    end
                end

                core.sound_play("tnt_explode", {
                    pos = pos,
                    gain = 0.8,
                    max_hear_distance = 24,
                }, true)
            end

            self.object:remove()
        end
    end,
})

core.register_craftitem(PREFIX .. "frost_burst_ball", {
    description = "Frost Burst Ball (Class C)",
    inventory_image = "jce_frost_burst_ball.png",
    stack_max = 16,

    on_use = function(itemstack, user, pointed_thing)
        if not user or not user:is_player() then
            return itemstack
        end

        local pos = user:get_pos()
        local direction = user:get_look_dir()

        local spawn_pos = {
            x = pos.x + direction.x * 1.5,
            y = pos.y + 1.3 + direction.y * 1.5,
            z = pos.z + direction.z * 1.5,
        }

        local projectile = core.add_entity(
            spawn_pos,
            BALL_ENTITY,
            user:get_player_name()
        )

        if projectile then
            projectile:set_velocity({
                x = direction.x * 15,
                y = direction.y * 15,
                z = direction.z * 15,
            })

            projectile:set_acceleration({
                x = 0,
                y = -3,
                z = 0,
            })

            itemstack:take_item()
        end

        return itemstack
    end,
})

-- ============================================
-- 8. ROASTED REINDEER
-- ============================================

core.register_craftitem(PREFIX .. "roasted_reindeer", {
    description = "Roasted Reindeer",
    inventory_image = "jce_roasted_reindeer.png",
    stack_max = 32,
    on_use = core.item_eat(6),
})

-- ============================================
-- 9. ARCTIC VEIL POTION - CLASS C
-- ============================================

local invisible_players = {}
local invisibility_duration = 10

core.register_craftitem(PREFIX .. "arctic_veil_potion", {
    description = "Arctic Veil Potion (Class C)",
    inventory_image = "jce_arctic_veil_potion.png",
    stack_max = 10,

    on_use = function(itemstack, user, pointed_thing)
        if not user or not user:is_player() then
            return itemstack
        end

        local name = user:get_player_name()
        local current = invisible_players[name]

        local token = (current and current.token or 0) + 1

        local properties = user:get_properties()
        local nametag = user:get_nametag_attributes()

        if not current then
            current = {
                visible = properties.is_visible,
                nametag = nametag,
                token = token,
            }

            invisible_players[name] = current
        else
            current.token = token
        end

        user:set_properties({
            is_visible = false,
        })

        user:set_nametag_attributes({
            text = "",
        })

        core.after(invisibility_duration, function()
            local effect = invisible_players[name]

            if not effect or effect.token ~= token then
                return
            end

            local player = core.get_player_by_name(name)

            if player then
                player:set_properties({
                    is_visible = effect.visible,
                })

                player:set_nametag_attributes(effect.nametag)
            end

            invisible_players[name] = nil
        end)

        itemstack:take_item()

        return itemstack
    end,
})

-- ============================================
-- PLAYER CLEANUP
-- ============================================

core.register_on_leaveplayer(function(player)
    local name = player:get_player_name()
    invisible_players[name] = nil
end)

core.log(
    "action",
    "[JC Event] Christmas inventory items registered: 9"
)
