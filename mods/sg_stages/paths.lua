local v3, vz = vector.new, vector.zero
local pi     = math.pi
local init, state = stage.initialized, stage.state
local gettime  = core.get_us_time


-- reverse keys
-- this function takes a table {a = b, c = d} and returns {a = b, c = d,   b = a, d = c}
local function R(t) -- very useful for quickly filling out basic intermediate points
    local nt = {}
    for k, v in pairs(t) do
        nt[k] = v
        nt[v] = k
    end

    return nt
end

-- true keys
-- this function takes a table {a, b, c} and returns {a = true, b = true, c = true}
local function T(t)
    local nt = {}
    for _, v in ipairs(t) do
        nt[v] = true
    end

    return nt
end


local last_placed = 0
local function lantern_handler(loc, putdown, pickup)
    return function()
        local p = squeak.internal.player
        if last_placed < gettime() then
            local e = (init.lantern and init.lantern:is_valid())

            if not e and stage.get_wielded():get_name() == "sg_nodes:lantern" then
                p:get_inventory():set_stack("main", p:get_wield_index(), "")
                state.lantern = loc
                putdown()
            elseif e and loc == state.lantern then
                init.lantern:remove()
                stage.give_item("sg_nodes:lantern")
                pickup()
            end

            last_placed = gettime()+200*1000
        end

        return true
    end
end


--
-- start area
-- 
squeak.register_link("g1_start", {
    pos   = v3(-3, -3, -5),
    links = T{"g1_fire", "g1_num3"} -- connects with g1_house
})

squeak.register_link("g1_house", {
    pos   = v3(-3, -3, -2),
    links = T{"g1_start", "g1_house_door", "g1_house_lock2"},
})

squeak.register_link("g1_house_door", {
    pos   = v3(-4, -3, -2),
    links = T{"g1_house", "g1_house_lock2"}, -- connects with g2_house

    func = function()
        init.g1_lock2:get_luaentity():release()
    end
})

squeak.register_link("g1_house_lock2", {
    pos   = v3(-4, -3.4, 0),
    links = T{"g1_house_door"},

    func = function()
        init.g1_lock2:get_luaentity():capture()
    end,
})


squeak.register_link("g1_num3", {
    pos   = v3(-5, -3, -4),
    links = T{"g1_start"}
})
 
squeak.register_link("g1_num4", {
    pos   = v3(2, -3, -6.6),
    links = T{"g1_fire"}
})
 
squeak.register_link("g1_fire", {
    pos   = v3(-0.5, -3, -5),
    links = T{"g1_start", "g1_front", "g1_num4", "g1_map"}
})

squeak.register_link("g1_map", {
    pos   = v3(-1, -3, -4),
    links = T{"g1_fire"}
})
 
--
-- front area
--
squeak.register_link("g1_front", {
    pos   = v3(1, -3, -1),
    links = T{"g1_fire", "g1_code2", "g1_i_lumber", "g1_num5"}
})
 
squeak.register_link("g1_code2", {
    pos   = v3(3, -3, -1),
    links = T{"g1_front"}
})

squeak.register_link("g1_num5", {
    pos   = v3(1.5,-1.8,-0.5),
    links = T{"g1_front"}
})
 
--
-- lumber yard
--
squeak.register_link("g1_lumber", {
    pos   = v3(-1, -3, 4),
    links = T{"g1_i_lumber", "g1_num1", "g1_i_bti"}
})
 
squeak.register_link("g1_i_lumber", {
    pos   = v3(0, -3, 2.4),
    links = R{g1_front = "g1_lumber"},
    intermediate = true,
})
 
squeak.register_link("g1_num1", {
    pos   = v3(-4, -3.4, 3.3),
    links = T{"g1_lumber"}
})
 
--
-- behind the ice
--
squeak.register_link("g1_i_bti", {
    pos   = v3(1, -3, 6),
    links = R{g1_lumber = "g1_i2_bti"},
    intermediate = true
})
 
squeak.register_link("g1_i2_bti", {
    pos   = v3(4, -3, 6),
    links = R{g1_bti = "g1_i_bti"},
    intermediate = true
}) 
 
squeak.register_link("g1_bti", {
    pos   = v3(6, -3, 4),
    links = T{"g1_i2_bti", "g1_bti2"}
}) 
 
squeak.register_link("g1_bti2", {
    pos   = v3(6, -3, -1),
    links = T{"g1_bti", "g1_bti_lock1"},

    func = function()
        init.g1_lock1:get_luaentity():release()
    end
})

squeak.register_link("g1_bti_lock1", {
    pos   = v3(6, -3.5, -3),
    links = T{"g1_bti2"},

    func = function()
        init.g1_lock1:get_luaentity():capture()
    end,
})

squeak.register_link("g1_bti_lantern", {
    pos = v3(5, -2.7, -1),
    icon = "lantern.png",
    func = lantern_handler("g1", function()
        init.lantern = stage.spawn_entity(v3(5, -2.9, -0.8), v3(0, pi/2, 0), "sg_nodes:lantern")
        
        local g = "sg_nodes:ice_translucent_glowing"

        core.set_node(v3(5, -2, -1), {name="sg_nodes:light"})
        core.set_node(v3(3, -3, -1), {name="sg_nodes:light"})
        core.set_node(v3(4, -3, -1), {name=g})
        core.set_node(v3(4, -2, -1), {name=g})
        core.set_node(v3(4, -3, -2), {name=g})

        init.g1_code2:set_pos(v3(3.79, -3, -1.3))

        return true
    end, function()
        local i = "sg_nodes:ice_translucent"

        core.set_node(v3(5, -2, -1), {name="air"})
        core.set_node(v3(3, -3, -1), {name="air"})    

        core.set_node(v3(4, -3, -1), {name=i})
        core.set_node(v3(4, -2, -1), {name=i})
        core.set_node(v3(4, -3, -2), {name=i})

        init.g1_code2:set_pos(v3(4, -3, -1.3))

        return true
    end)
})




--
-- globe 2
--
squeak.register_link("g2_house", {
    pos   = v3(-10, -3, -2),
    links = T{"g2_i_start", "g1_house_door", "g2_num4"}
})

squeak.register_link("g2_num4", {
    pos   = v3(-12, -3, -2),
    links = T{"g2_house"},
})

squeak.register_link("g2_i_start", {
    pos   = v3(-12, -3, 1),
    links = R{g2_house = "g2_start"},
    intermediate = true
})

squeak.register_link("g2_start", {
    pos   = v3(-15, -3, 1),
    links = T{"g2_i_start", "g2_tree1", "g2_snowman", "g2_map"}
})

squeak.register_link("g2_map", {
    pos   = v3(-14, -3, 2),
    links = T{"g2_start"}
})

squeak.register_link("g2_tree1", {
    pos   = v3(-16.5, -3, -3),
    links = T{"g2_start", "g2_tree2", "g2_snowman"}
})

squeak.register_link("g2_tree2", {
    pos   = v3(-18.5, -3, -7),
    links = T{"g2_tree1", "g2_i_tree3"}
})

squeak.register_link("g2_i_tree3", {
    pos   = v3(-21.5, -3, -7),
    links = R{g2_tree2 = "g2_tree3"},
    intermediate = true
})

squeak.register_link("g2_tree3", {
    pos   = v3(-23.5, -3, -5),
    links = T{"g2_i_tree3", "g2_code1"},
})

squeak.register_link("g2_code1", {
    pos   = v3(-22.5, -3.8, -3),
    links = T{"g2_tree3"},
})

squeak.register_link("g2_code2", {
    pos   = v3(-22.5, -3.8, -3),
    links = T{"g2_tree3"},
})

squeak.register_link("g2_snowman", {
    pos   = v3(-16.7,-3,1),
    links = T{"g2_i_gate", "g2_start", "g2_tree1"},
})

squeak.register_link("g2_i_gate", {
    pos   = v3(-20,-3,5),
    links = R{g2_gate = "g2_snowman"},
    intermediate = true,
    func = function()
        init.g2_lock:get_luaentity():release()
    end,
})

squeak.register_link("g2_gate", {
    pos   = v3(-21,-3,5),
    links = T{"g2_i_gate"}, -- connects with g2_i_grill
    func = function()
        init.g2_lock:get_luaentity():capture()
    end,
})

squeak.register_link("g2_i_grill", {
    pos   = v3(-23,-3,5),
    links = R{g2_grill = "g2_gate"},
    intermediate = true,
    func = function()
        init.g2_lock:get_luaentity():release()
    end,
})

squeak.register_link("g2_grill", {
    pos   = v3(-25,-3,4),
    links = T{"g2_i_grill", "g2_grill_key"}
})

squeak.register_link("g2_grill_key", {
    pos   = v3(-25,-3.5,3),
    func  = function()
        init.g2_key:remove()
        stage.give_item("sg_nodes:key", "key")
        squeak.links.g2_grill.links.g2_grill_key = nil
        squeak.refresh_ui()

        return true
    end
})




--
-- globe 3
--
squeak.register_link("g3_house", {
    pos   = v3(-26,-3,-5),
    links = T{"g3_i_house"},
})

squeak.register_link("g3_i_house", {
    pos   = v3(-27.7,-3,-4),
    links = R{g3_house = "g3_house2"},
    intermediate = true
})

squeak.register_link("g3_house2", {
    pos   = v3(-33,-3,-4),
    links = T{"g3_i_start", "g3_i_house"},
})

squeak.register_link("g3_i_start", {
    pos   = v3(-34,-3,-5),
    links = R{g3_house2 = "g3_start"},
    intermediate = true
})

squeak.register_link("g3_start", {
    pos   = v3(-36,-3,-5),
    links = T{"g3_i_start", "g3_start2"},
})

squeak.register_link("g3_start2", {
    pos   = v3(-38,-3,-8),
    links = T{"g3_start", "g3_pond"},
})

squeak.register_link("g3_pond", {
    pos   = v3(-43,-3,-10),
    links = T{"g3_start2", "g3_end"},
})

squeak.register_link("g3_end", {
    pos   = v3(-46,-3,-6),
    links = T{"g3_radio", "g3_pond", "g3_lantern"},
    func  = function()
        init.g3_radio:get_luaentity():release()
    end
})

squeak.register_link("g3_radio", {
    pos   = v3(-46.8,-3.2,-4.5),
    links = T{"g3_end"},
    func  = function()
        init.g3_radio:get_luaentity():capture()
    end
})

squeak.register_link("g3_lantern", {
    pos = v3(-47, -4, -6),
    icon = "lantern.png",
    func = lantern_handler("g3", function()
        init.lantern = stage.spawn_entity(v3(-47, -4, -6), v3(0, pi/6, 0), "sg_nodes:lantern")
        
        core.set_node(v3(-47, -4, -6), {name="sg_nodes:light"})

        return true
    end, function()
        core.set_node(v3(-47, -4, -6), {name="air"})

        return true
    end)
})

