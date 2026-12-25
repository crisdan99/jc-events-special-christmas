
--[[
    JUST-CRAFT EVENTS
    CHRISTMAS RACE 2026

    File: nodes/decoration/craftable/init.lua

    CRAFTABLE DECORATIONS

    Assets:
    models/
    textures/
]]

local event = jc_event.events["christmas_race"]

if not event then
    core.log("error", "[Christmas Race] Event not found.")
    return
end

local PREFIX = "jc_event:christmas_"

--------------------------------------------------
-- DECORATION REGISTRATION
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
            flammable = 1,
            deco = 1
        },

        drop = item_name,
        stack_max = 99
    })

    if data.recipe then
        core.register_craft({
            output = item_name,
            recipe = data.recipe
        })
    else
        core.log("warning",
            "[Christmas Race] Missing recipe for " .. item_name)
    end

    registered = registered + 1
end

--------------------------------------------------
-- SECTION 1: CHRISTMAS TREES
--------------------------------------------------

local trees = {
    {"tree_classic", "Classic Christmas Tree", "jce_tree_01"},
    {"tree_snowy", "Snowy Christmas Tree", "jce_tree_02"},
    {"tree_golden", "Golden Christmas Tree", "jce_tree_03"},
    {"tree_red", "Red Christmas Tree", "jce_tree_04"},
    {"tree_blue", "Blue Christmas Tree", "jce_tree_05"},
    {"tree_magical", "Magical Christmas Tree", "jce_tree_06"}
}

for _, tree in ipairs(trees) do

    register_decoration({
        id = tree[1],
        description = tree[2],
        model = tree[3] .. ".obj",
        texture = tree[3] .. ".png",
        inventory = tree[3] .. "_inv.png",

        selection_box = {
            -0.5, -0.5, -0.5,
             0.5,  1.5,  0.5
        },

        recipe = {
            {"group:leaves", "group:wood", "group:leaves"},
            {"", "group:wood", ""},
            {"", "group:stick", ""}
        }
    })
end

--------------------------------------------------
-- SECTION 2: COLORFUL CHRISTMAS GIFTS
--------------------------------------------------

local gift_colors = {
    "red", "green", "blue", "yellow",
    "purple", "white", "black", "orange",
    "pink", "gold", "silver"
}

for _, color in ipairs(gift_colors) do

    register_decoration({
        id = "gift_" .. color,

        description = color:sub(1, 1):upper()
            .. color:sub(2) .. " Christmas Gift",

        model = "jce_gift.obj",
        texture = "jce_gift_" .. color .. ".png",
        inventory = "jce_gift_" .. color .. "_inv.png",

        recipe = {
            {"group:paper", "group:wool", "group:paper"},
            {"group:wool", "group:paper", "group:wool"},
            {"group:paper", "group:wool", "group:paper"}
        }
    })
end

--------------------------------------------------
-- SECTION 3: DECORATIVE REINDEER
--------------------------------------------------

register_decoration({
    id = "reindeer",
    description = "Decorative Reindeer",
    model = "jce_reindeer.obj",
    texture = "jce_reindeer.png",
    inventory = "jce_reindeer_inv.png",

    selection_box = {
        -0.5, -0.5, -0.75,
         0.5,  1.0,  0.75
    },

    recipe = {
        {"group:stick", "", "group:stick"},
        {"", "group:wood", ""},
        {"group:stick", "", "group:stick"}
    }
})

--------------------------------------------------
-- SECTION 4: CHRISTMAS BELLS
--------------------------------------------------

register_decoration({
    id = "bells",
    description = "Christmas Bells",
    model = "jce_bells.obj",
    texture = "jce_bells.png",
    inventory = "jce_bells_inv.png",

    recipe = {
        {"", "group:metal", ""},
        {"group:metal", "group:stick", "group:metal"},
        {"", "group:metal", ""}
    }
})

--------------------------------------------------
-- SECTION 5: CANDY CANES
--------------------------------------------------

register_decoration({
    id = "candy_cane",
    description = "Christmas Candy Cane",
    model = "jce_candy_cane.obj",
    texture = "jce_candy_cane.png",
    inventory = "jce_candy_cane_inv.png",

    recipe = {
        {"", "group:stick", ""},
        {"group:wool", "group:stick", "group:wool"},
        {"", "group:stick", ""}
    }
})

--------------------------------------------------
-- SECTION 6: SNOWFLAKES
--------------------------------------------------

register_decoration({
    id = "snowflake",
    description = "Snowflake Decoration",
    model = "jce_snowflake.obj",
    texture = "jce_snowflake.png",
    inventory = "jce_snowflake_inv.png",

    recipe = {
        {"", "default:snow", ""},
        {"default:snow", "default:snowblock", "default:snow"},
        {"", "default:snow", ""}
    }
})

--------------------------------------------------
-- SECTION 7: SNOWMEN
--------------------------------------------------

register_decoration({
    id = "snowman",
    description = "Snowman Decoration",
    model = "jce_snowman.obj",
    texture = "jce_snowman.png",
    inventory = "jce_snowman_inv.png",

    selection_box = {
        -0.5, -0.5, -0.5,
         0.5,  1.5,  0.5
    },

    recipe = {
        {"", "default:snowblock", ""},
        {"default:snowblock", "default:coal_lump", "default:snowblock"},
        {"", "default:snowblock", ""}
    }
})

--------------------------------------------------
-- SECTION 8: CHRISTMAS WREATHS
--------------------------------------------------

register_decoration({
    id = "wreath",
    description = "Christmas Wreath",
    model = "jce_wreath.obj",
    texture = "jce_wreath.png",
    inventory = "jce_wreath_inv.png",

    recipe = {
        {"group:leaves", "group:leaves", "group:leaves"},
        {"group:leaves", "", "group:leaves"},
        {"group:leaves", "group:leaves", "group:leaves"}
    }
})

--------------------------------------------------
-- SECTION 9: CHRISTMAS STOCKINGS
--------------------------------------------------

register_decoration({
    id = "stocking",
    description = "Christmas Stocking",
    model = "jce_stocking.obj",
    texture = "jce_stocking.png",
    inventory = "jce_stocking_inv.png",

    recipe = {
        {"group:wool", "", "group:wool"},
        {"group:wool", "group:stick", "group:wool"},
        {"group:wool", "group:wool", "group:wool"}
    }
})

--------------------------------------------------
-- SECTION 10: SNOW GLOBES
--------------------------------------------------

register_decoration({
    id = "snow_globe",
    description = "Snow Globe",
    model = "jce_snow_globe.obj",
    texture = "jce_snow_globe.png",
    inventory = "jce_snow_globe_inv.png",

    recipe = {
        {"group:glass", "group:glass", "group:glass"},
        {"group:glass", "default:snow", "group:glass"},
        {"", "group:wood", ""}
    }
})

--------------------------------------------------
-- SECTION 11: CHRISTMAS CANDLES
--------------------------------------------------

register_decoration({
    id = "candle",
    description = "Christmas Candle",
    model = "jce_candle.obj",
    texture = "jce_candle.png",
    inventory = "jce_candle_inv.png",

    recipe = {
        {"", "group:wool", ""},
        {"", "group:stick", ""},
        {"", "group:wood", ""}
    }
})

--------------------------------------------------
-- FINALIZATION
--------------------------------------------------

core.log("action",
    "[Christmas Race] Craftable decorations registered: "
    .. registered)
