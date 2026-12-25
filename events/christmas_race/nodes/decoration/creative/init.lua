
--[[
    JUST-CRAFT EVENTS
    CHRISTMAS RACE 2026

    File: nodes/decoration/creative/init.lua

    CREATIVE-ONLY DECORATIONS

    Assets:
    models/
    textures/

    No crafting recipes.
]]

local event = jc_event.events["christmas_race"]

if not event then
    core.log("error", "[Christmas Race] Event not found.")
    return
end

local PREFIX = "jc_event:christmas_"

--------------------------------------------------
-- GENERAL REGISTRATION FUNCTION
--------------------------------------------------

local registered = 0

local function register_decoration(data)

    local model = data.model
    local texture = data.texture
    local inventory = data.inventory or data.texture

    -- Register every declared decoration even when its assets are not
    -- available yet. Missing models/textures can be added later without
    -- removing the node from the registry.

    local item_name = PREFIX .. data.id

    core.register_node(item_name, {
        description = data.description,

        drawtype = "mesh",

        mesh = model,

        tiles = {texture},

        inventory_image = inventory,
        wield_image = inventory,

        paramtype = "light",
        paramtype2 = "facedir",

        sunlight_propagates = true,
        is_ground_content = false,

        walkable = false,
        pointable = true,
        diggable = true,
        buildable_to = false,

        selection_box = {
            type = "fixed",
            fixed = data.selection_box or {
                -0.5, -0.5, -0.5,
                 0.5,  0.5,  0.5
            }
        },

        groups = {
            choppy = 2,
            oddly_breakable_by_hand = 2,
            deco = 1
        },

        -- No survival drop and no crafting recipe.
        drop = "",

        stack_max = 99
    })

    registered = registered + 1
end

--------------------------------------------------
-- SECTION 1: SANTA CLAUS
--------------------------------------------------

register_decoration({
    id = "santa_claus",
    description = "Santa Claus",

    model = "jce_santa_claus.obj",
    texture = "jce_santa_claus.png",
    inventory = "jce_santa_claus_inv.png",

    selection_box = {
        -0.5, -0.5, -0.5,
         0.5,  1.5,  0.5
    }
})

--------------------------------------------------
-- SECTION 2: SANTA'S SLEIGH
--------------------------------------------------

register_decoration({
    id = "santa_sleigh",
    description = "Santa's Sleigh",

    model = "jce_santa_sleigh.obj",
    texture = "jce_santa_sleigh.png",
    inventory = "jce_santa_sleigh_inv.png",

    selection_box = {
        -1.0, -0.5, -1.5,
         1.0,  1.0,  1.5
    }
})

--------------------------------------------------
-- SECTION 3: GIANT CHRISTMAS TREE
--------------------------------------------------

register_decoration({
    id = "giant_tree",
    description = "Giant Christmas Tree",

    model = "jce_giant_tree.obj",
    texture = "jce_giant_tree.png",
    inventory = "jce_giant_tree_inv.png",

    selection_box = {
        -1.5, -0.5, -1.5,
         1.5,  4.5,  1.5
    }
})

--------------------------------------------------
-- SECTION 4: GINGERBREAD HOUSE
--------------------------------------------------

register_decoration({
    id = "gingerbread_house",
    description = "Gingerbread House",

    model = "jce_gingerbread_house.obj",
    texture = "jce_gingerbread_house.png",
    inventory = "jce_gingerbread_house_inv.png",

    selection_box = {
        -1.5, -0.5, -1.5,
         1.5,  2.0,  1.5
    }
})

--------------------------------------------------
-- SECTION 5: FROZEN ICE THRONE
--------------------------------------------------

register_decoration({
    id = "ice_throne",
    description = "Frozen Ice Throne",

    model = "jce_ice_throne.obj",
    texture = "jce_ice_throne.png",
    inventory = "jce_ice_throne_inv.png",

    selection_box = {
        -0.75, -0.5, -0.75,
         0.75,  2.0,  0.75
    }
})

--------------------------------------------------
-- SECTION 6: GIANT SNOWMAN
--------------------------------------------------

register_decoration({
    id = "giant_snowman",
    description = "Giant Snowman",

    model = "jce_giant_snowman.obj",
    texture = "jce_giant_snowman.png",
    inventory = "jce_giant_snowman_inv.png",

    selection_box = {
        -1.0, -0.5, -1.0,
         1.0,  2.5,  1.0
    }
})

--------------------------------------------------
-- SECTION 7: ROYAL CHRISTMAS CARRIAGE
--------------------------------------------------

register_decoration({
    id = "christmas_carriage",
    description = "Royal Christmas Carriage",

    model = "jce_christmas_carriage.obj",
    texture = "jce_christmas_carriage.png",
    inventory = "jce_christmas_carriage_inv.png",

    selection_box = {
        -1.0, -0.5, -1.5,
         1.0,  1.5,  1.5
    }
})

--------------------------------------------------
-- FINALIZATION
--------------------------------------------------

core.log("action",
    "[Christmas Race] Creative decorations registered: "
    .. registered)
