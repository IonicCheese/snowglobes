local v3, vz = vector.new, vector.zero
local pi     = math.pi

stage = {
    entities = {},
    state = {
        lantern     = "",
        initialized = false,
    }
}


local modpath = core.get_modpath("sg_stages")
dofile(modpath .. "/paths.lua")

local init = stage.entities



function stage.spawn_entity(pos, rot, name)
    local e = core.add_entity(pos, name)

    e:set_rotation(rot)

    return e
end

function stage.give_item(item, name)
    squeak.internal.player:get_inventory():add_item("main", item)
    if name then
        core.chat_send_all("You picked up a " .. name .. "!")
    end
end

function stage.get_wielded()
    return squeak.internal.player:get_wielded_item()
end



local function lock_box(pos, rot, win, on_solve)
    local box = stage.spawn_entity(vz(),
                                   vz(),
                                   "sg_nodes:box")

    local lock = stage.spawn_entity(v3(6, 3, 0),
                                    vz(), 
                                    "sg_nodes:lock")

    lock:set_properties({visual_size=v3(0.1,0.1,0.1)}) 
    lock:set_attach(box, "lid", v3(0, 1.15, -0.2), v3(-90,0,0))

    lock:get_luaentity().win = win
    lock:get_luaentity().on_solve = function()
        box:get_luaentity():open()
        if on_solve then
            on_solve()
        end
    end

    box:set_pos(pos)
    box:set_rotation(rot)

    return box, lock
end

local function door(pos, rot, open, locked, on_toggle) -- rot goes from 0-3
    local e = stage.spawn_entity(pos, v3(0, pi/2 * (rot), 0), "sg_nodes:door")
    e:get_luaentity().on_toggle = on_toggle or 0
    e:get_luaentity().open      = open or false
    e:get_luaentity().is_locked = locked or false
    e:get_luaentity().rotation  = rot+1
    e:get_luaentity():update_visuals()

    return e
end

local function door_func(l1, l2, lock)
    return function(self, open, ...)
        if lock and lock(self, open, ...) then
            return true
        end

        if open then squeak.connect(l1, l2)
        else      squeak.disconnect(l1, l2) end
        squeak.refresh_ui()
    end
end

local function credit_text(pos, rot, id)
    core.after(id/2, function()
        stage.spawn_entity(pos, rot, "sg_nodes:item"):set_properties({
            visual      = "upright_sprite",
            textures    = {"credit_"..id..".png"},
            visual_size = v3(2,2,2),
            glow        = 15
        })
    end)
end

local function snow_emitter(minp, maxp, amount)
    core.add_particlespawner({
        amount             = amount or 80,
        time               = 0,
        size               = 0.5,
        collisiondetection = true,
        collision_removal  = true,
        texture            = "white.png",

        pos = { min = minp, max = maxp },

        vel = { min = v3(-0.5, -0.5, -0.5), max = v3( 0.5, -2,  0.5) },
        exptime = { min = 3, max = 10 }
    })
end

local function B(f, ...) -- bind
    local a = {...}
    local n = select('#', ...)
    return function() f(unpack(a, 1, n)) end
end



-- NOTE: look in paths.lua for lantern handling

core.register_on_joinplayer(function(p)
    --
    -- player setup
    --
    p:set_inventory_formspec(table.concat{
        "size[12,5]",
        "label[0.5,0.5;Hello! Welcome to a small and pretty rushed game!]",
        "label[0.5,1;This release is my submission to the 2026 Luanti Game Jam.]",
        "label[0.5,1.5;(uhh if something malfunctions please tell me about it :D)]",
        "label[0.5,2;oh also the game doesn't have sounds at the moment]",
        "label[0.5,3.5;TUTORIAL: You will see arrows/icons which will turn yellow when you look at them.\npress aux1 or left click/punch them to interact with them!]",
        "label[0.5,4.5;WARNING: Your progress is NOT saved at the moment"

    })

    p:hud_set_hotbar_image("white.png^[multiply:#1c1c1c^[opacity:75")
    p:hud_set_hotbar_selected_image("hotbar_selected.png")
    p:hud_set_hotbar_itemcount(4)

    p:set_properties({
        zoom_fov = 45
    })

    p:set_camera({
        mode = "first"
    })



    --
    -- stage setup
    --
    if stage.state.initialized then return end

    snow_emitter(v3(  7, 5,  7), v3( -7, 5, -7))
    snow_emitter(v3(-18, 5,  9), v3(-27, 5, -7))
    snow_emitter(v3(-41, 7, -8), v3(-49, 7, -12), 40)

    core.after(0.2, function()
        core.place_schematic(v3(-53, -5, -20), modpath .. "/schematics/map.mts", nil, nil, true)
        core.clear_objects()

        --
        -- globe 1
        --
        init.g1_box1, init.g1_lock1 = lock_box(v3(7, -4, -3),
                                               v3(0, pi/2, 0),
                                               {2,0,5,8,4,9},
                                               function()
            stage.state.lantern = "inv"
            stage.give_item("sg_nodes:lantern", "lantern")
            squeak.links.g1_bti2.links.g1_bti_lantern = true
        end)

        init.g1_box2, init.g1_lock2 = lock_box(v3(-4, -4, 1),
                                               v3(0, pi, 0),
                                               {8,0,8,9,2,4},
                                               B(stage.give_item, "sg_nodes:key", "key"))

        door(v3(-3, -4, -3), 0, false, false, door_func("g1_start", "g1_house"))

        init.g1g2_door = door(v3(-5, -4, -2),
                              1,
                              false,
                              true,
                              door_func("g1_house_door", "g2_house", function(self, open, p)

            local i = p:get_wielded_item()

            if i:get_name() == "sg_nodes:key" and self.is_locked then
                self.is_locked = false
                p:get_inventory():set_stack("main", p:get_wield_index(), "")
            end

            return self.is_locked
        end))

        init.g1_code2 = stage.spawn_entity(v3(4, -3, -1.3), v3(0, pi/2, 0), "sg_nodes:item")
        init.g1_code2:set_properties({
            visual = "upright_sprite",
            textures = {"code2.png"},
            visual_size = v3(1.5,1.5,1.5)
        })



        --
        -- globe 2
        --
        init.g2_door = door(v3(-13, -4, 1),
                            3,
                            false,
                            false,
                            door_func("g2_i_start", "g2_start"))

        init.g2_lock = stage.spawn_entity(v3(-21, -3, 4.6),
                                          v3(math.rad(-20), 0, 0),
                                          "sg_nodes:lock")

        init.g2_gate = stage.spawn_entity(v3(-22, -4, 6), v3(0,pi/2,0), "sg_nodes:gate")

        stage.entities.g2_gate:set_bone_override("door", {
            rotation = {
                vec = v3(0, 0, pi),
                absolute = true
            }
        })

        init.g2_lock:get_luaentity().win = {6,3,7,4,8,2}
        init.g2_lock:get_luaentity().on_solve = function()
            stage.entities.g2_gate:set_bone_override("door", {
                rotation = {
                    vec = v3(pi/2, 0, pi),
                    interpolation = 1.5,
                    absolute = true
                }
            })
            squeak.links.g2_gate.links.g2_i_grill = true
            squeak.refresh_ui()
        end

        init.g2_key = stage.spawn_entity(v3(-25, -3.5, 3), v3(pi/2,pi/3,0), "sg_nodes:item")
        init.g2_key:set_properties({
            wield_item = "sg_nodes:key",
            visual_size = v3(0.3,0.3,0.3)
        })

        init.g2g3_door = door(v3(-25, -4, -5),
                              1,
                              false,
                              true,
                              door_func("g2_tree3", "g3_house", function(self, open, p)

            local i = p:get_wielded_item()

            if i:get_name() == "sg_nodes:key" and self.is_locked then
                self.is_locked = false
                p:get_inventory():set_stack("main", p:get_wield_index(), "")
            end

            return self.is_locked
        end))



        --
        -- globe 3
        --
        init.g3_radio = stage.spawn_entity(v3(-47.2, -3.2, -4.2), v3(-pi/2, pi/3+pi, 0), "sg_nodes:radio")
        init.g3_radio:get_luaentity().win = {0,8,7,0,2,2}
        init.g3_radio:get_luaentity().on_solve = function()
            credit_text(v3(-40, -3,   -11),  v3(0,0,0),        1)
            credit_text(v3(-33, -2.5, -5),   v3(0,pi/2,0),     2)
            credit_text(v3(-23, -2.5, -5),   v3(-pi/4,pi/2,0), 3)
            credit_text(v3(-17, -4,    2),   v3(0,0,0),        4)
            credit_text(v3(-11, -2,   -1),   v3(0,pi/4,0),     5)
            credit_text(v3(-2,  -3,   -1),   v3(0,pi/2,0),     6)
            credit_text(v3( 7,  -3,   -2),   v3(0,0,0),        7)
        end

        init.g3_code  = stage.spawn_entity(v3(-43.5, -4.48, -10.5), v3(pi/2, pi/4-pi/2, 0), "sg_nodes:item")
        init.g3_code:set_properties({
            visual = "upright_sprite",
            textures = {"code4.png"},
            visual_size = v3(2,2,2)
        })

        init.g3_door = door(v3(-35, -4, -5),
                            3,
                            false,
                            false,
                            door_func("g3_i_start", "g3_start"))

        -- finalize
        squeak.init(p)
        p:get_inventory():set_list("main", {})

        p:hud_set_flags({wielditem = false})
    end)

    core.after(0.2, squeak.refresh_ui)

    stage.state.initialized = true
end)

core.register_globalstep(function() core.set_timeofday(0) end)
