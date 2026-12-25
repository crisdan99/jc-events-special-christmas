
-- ============================================
-- JUST-CRAFT CHRISTMAS RACE 2026
-- SPECIAL BLOCKS
-- ============================================

local PREFIX = "jc_event:christmas_"

local function register_special_block(data)
    core.register_node(PREFIX .. data.name, {
        description = data.description,

        tiles = data.tiles,

        drawtype = "normal",
        paramtype = "light",

        groups = {
            cracky = 2,
            oddly_breakable_by_hand = 2,
        },

        is_ground_content = false,
        sunlight_propagates = false,
        walkable = true,
        pointable = true,
        diggable = true,

        drop = "",
    })
end

-- ============================================
-- 1. Decorated Ice Block
-- ============================================

register_special_block({
    name = "decorated_ice_block",
    description = "Decorated Ice Block",

    tiles = {
        "jce_decorated_ice_block.png"
    },
})

-- ============================================
-- 2. Decorated Snow Block
-- ============================================

register_special_block({
    name = "decorated_snow_block",
    description = "Decorated Snow Block",

    tiles = {
        "jce_decorated_snow_block.png"
    },
})

-- ============================================
-- 3. Cookie Block
-- ============================================

register_special_block({
    name = "cookie_block",
    description = "Cookie Block",

    tiles = {
        "jce_cookie_block.png"
    },
})

-- ============================================
-- 4. Candy Block
-- ============================================

register_special_block({
    name = "candy_block",
    description = "Candy Block",

    tiles = {
        "jce_candy_block.png"
    },
})

-- ============================================
-- 5. Christmas Block
-- ============================================

register_special_block({
    name = "christmas_block",
    description = "Christmas Block",

    tiles = {
        "jce_christmas_block.png"
    },
})

-- ============================================
-- 6. Santa Block
-- ============================================

register_special_block({
    name = "santa_block",
    description = "Santa Block",

    tiles = {
        "jce_santa_block_top.png",
        "jce_santa_block_bottom.png",
        "jce_santa_block_side.png",
        "jce_santa_block_side.png",
        "jce_santa_block_front.png",
        "jce_santa_block_back.png",
    },
})

core.log(
    "action",
    "[JC Event] Special Christmas blocks registered: 6"
)
