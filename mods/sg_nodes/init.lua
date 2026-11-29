

local function C(c,b)
    return (b or"white.png").."^[multiply:"..c
end

local METAL    = C"#989898"
local WHITE    = C"#ffffff"
local SNOW     = C"#def4ff"
local ICE      = C"#6dbdfb"
local PINE     = C("#d8b683", "plank.png")
local ROOF     = C("#503f2b", "plank.png")
local FIRE     = { name = "fire_anim.png",
                   animation = { type = "vertical_frames", aspect_w = 16, aspect_h = 16, length = 0.6, } }


core.register_node("sg_nodes:snowman", {
    description   = "Snowman",
    drawtype      = "mesh",
    paramtype2    = "4dir",
    mesh          = "snowman.obj",
    tiles         = {SNOW,SNOW.."^snowman_face.png", "tree.png", C"#ff7f20"},
    selection_box = {
        type = "fixed",
        fixed = {-0.3,-0.9,-0.3,0.3,0.5,0.3}
    },
    collision_box = {
        type = "fixed",
        fixed = {-0.3,-0.9,-0.3,0.3,0.5,0.3}
    },
})

core.register_node("sg_nodes:snow", {
    description = "Snow",
    drawtype    = "normal",
    tiles       = {SNOW},
})

core.register_node("sg_nodes:ice", {
    description = "Ice",
    drawtype    = "normal",
    tiles       = {ICE.."^glass.png"},
})

core.register_node("sg_nodes:ice_translucent", {
    description = "Ice (translucent)",
    drawtype    = "nodebox",
    tiles       = {ICE.."^glass.png"},
    paramtype   = "light",
    sunlight_propagates = true,

    node_box = {
        type = "fixed",
        fixed = {
            -0.2, -0.5, -0.5, 0.2, 0.5, 0.5
        }
    }
})

core.register_node("sg_nodes:ice_translucent_glowing", {
    description  = "Ice (translucent)",
    drawtype     = "nodebox",
    tiles        = {ICE.."^glass.png"},
    paramtype    = "light",
    light_source = 2,

    node_box = {
        type = "fixed",
        fixed = {
            -0.2, -0.5, -0.5, 0.2, 0.5, 0.5
        }
    }
})

core.register_node("sg_nodes:tree", {
    description = "Tree",
    drawtype    = "normal",
    paramtype2  = "facedir",
    tiles       = {"tree_top.png","tree_top.png","tree.png"},
})

core.register_node("sg_nodes:planks", {
    description = "Planks",
    drawtype    = "normal",
    paramtype2  = "facedir",
    tiles       = {PINE},
})

core.register_node("sg_nodes:leaves", {
    description = "Leaves",
    drawtype    = "allfaces_optional",
    tiles       = {"leaves.png"},
})

core.register_node("sg_nodes:glass", {
    description         = "Glass",
    drawtype            = "glasslike_framed",
    use_texture_alpha   = "clip",
    paramtype           = "light",
    sunlight_propagates = true,
    tiles               = {"glass_edge.png", "glass.png"},
})

core.register_node("sg_nodes:glass_pane", {
    description         = "Glass",
    drawtype            = "nodebox",
    node_box            = {type = "fixed", fixed = {-0.5,-0.5,-0.05,0.5,0.5,0.05}},
    use_texture_alpha   = "clip",
    paramtype2          = "4dir",
    paramtype           = "light",
    sunlight_propagates = true,
    tiles               = {"glass.png"},
})


core.register_craftitem("sg_nodes:key", {
    description     = "Key",
    inventory_image = "key.png",
})

core.register_node("sg_nodes:lantern_hook", {
    description       = "Hook",
    drawtype          = "mesh",
    mesh              = "lantern_hook.obj",
    tiles             = {METAL},
    paramtype         = "light",
    paramtype2        = "facedir",
    use_texture_alpha = "clip",

    selection_box     = {type="fixed"},
    collision_box     = {type="fixed"},
})

core.register_craftitem("sg_nodes:lantern", {
    description     = "Lantern",
    inventory_image = "lantern.png",
})

core.register_node("sg_nodes:roof", {
    description = "Roof",
    drawtype    = "normal",
    tiles       = {ROOF},
})

core.register_node("sg_nodes:roof_stair", {
    description = "Roof stair",
    drawtype    = "nodebox",
    tiles       = {ROOF},
    paramtype2  = "facedir",

    node_box = {
        type = "fixed",
        fixed = {
            {-0.5, -0.5, -0.5, 0.5, 0.0, 0.5},
            {-0.5,  0.0,  0.0, 0.5, 0.5, 0.5},
        },
    }
})

core.register_node("sg_nodes:light", {
    description  = "a glowing thing of air",
    drawtype     = "airlike",
    light_source = 15,
    paramtype    = "light",

    selection_box = {type="fixed"},
    collision_box = {type="fixed"}
})

core.register_node("sg_nodes:map", {
    description       = "Map",
    drawtype          = "mesh",
    mesh              = "number.obj",
    tiles             = {"map_bg.png^map1.png"},
    paramtype         = "light",
    paramtype2        = "facedir",
    use_texture_alpha = "clip",

    selection_box     = {type="fixed"},
    collision_box     = {type="fixed"},
})

core.register_node("sg_nodes:map2", {
    description       = "Map",
    drawtype          = "mesh",
    mesh              = "number.obj",
    tiles             = {"map_bg.png^map2.png"},
    paramtype         = "light",
    paramtype2        = "facedir",
    use_texture_alpha = "clip",

    selection_box     = {type="fixed"},
    collision_box     = {type="fixed"},
})

for i = 1, 10 do
    core.register_node("sg_nodes:num"..i%10, {
        description       = tostring(i%10),
        drawtype          = "mesh",
        mesh              = "number.obj",
        tiles             = {"digits.png^[verticalframe:10:" .. i},
        paramtype         = "light",
        paramtype2        = "facedir",
        use_texture_alpha = "clip",

        selection_box     = {type="fixed"},
        collision_box     = {type="fixed"},
    })
end

local function new_campfire(name,tiles,glow)
    core.register_node("sg_nodes:"..name, {
        description         = "Campfire (" .. name .. ")",
        drawtype            = "mesh",
        mesh                = "grill.obj",
        use_texture_alpha   = "clip",
        paramtype           = "light",
        sunlight_propogates = true,
        light_source        = glow,
        tiles               = tiles
    })
end

new_campfire("campfire_empty",   {"blank.png"})
new_campfire("campfire",         {"blank.png", "tree.png",       "tree_top.png",       "blank.png"})
new_campfire("campfire_burning", {"blank.png", "tree.png",       "tree_top.png",       FIRE},        12) -- we did start the fire
new_campfire("campfire_burnt",   {"blank.png", "tree_burnt.png", "tree_top_burnt.png", "blank.png"}, 2)
new_campfire("grill_empty",      {METAL, "blank.png"})
new_campfire("grill",            {METAL,       "tree.png",       "tree_top.png",       "blank.png"})
new_campfire("grill_burning",    {METAL,       "tree.png",        "tree_top.png",      FIRE},        12)
new_campfire("grill_burnt",      {METAL,       "tree_burnt.png", "tree_top_burnt.png", "blank.png"}, 2)




local function new_torch(name,tiles,glow) 
    core.register_node("sg_nodes:"..name, { 
        description         = "Torch (" .. name .. ")", 
        drawtype            = "mesh", 
        mesh                = "torch.obj", 
        use_texture_alpha   = "clip", 
        paramtype           = "light",
        paramtype2          = "4dir",
        sunlight_propogates = true,
        walkable            = false,
        selection_box = {
            type = "fixed",
            fixed = {-1/2, -1/2, -1/8, -1/8, 1/8, 1/8},
        },
        light_source        = glow, 
        tiles               = tiles 
    }) 
end

new_torch("torch_mount",            {METAL,       "blank.png"})
new_torch("torch_no_mount",         {"blank.png", "tree.png", "tree.png", "blank.png"}, 0)
new_torch("torch_on_mount",         {METAL,       "tree.png", "tree.png", "blank.png"}, 0)
new_torch("torch_on_mount_burning", {METAL,       "tree.png", C"#f0f000", FIRE},        15)
new_torch("torch_no_mount_burning", {"blank.png", "tree.png", C"#f0f000", FIRE},        15)




--
-- not nodes (but still important)
--

local function safe_call(f, ...) if type(f) == "function" then return f(...) end end

local step             = math.pi / 5
local mr--[[cheese]]   = math.random
local last             = 0

core.register_entity("sg_nodes:lock", {
    initial_properties = {
        visual   = "mesh",
        mesh     = "combination_lock.glb",
        textures = {ICE, C"#050505", METAL, SNOW, METAL,
                                            SNOW, METAL,
                                            SNOW, METAL,
                                            SNOW, METAL,
                                            SNOW, METAL,
                                            SNOW, METAL},

        selectionbox = {},
        collisionbox = {}
    },

    wheels   = {[0] = 0, mr(0,9), mr(0,9), mr(0,9), mr(0,9), mr(0,9), mr(0,9)}, -- [0] is which index we are currently changing
    last_idx = 0,
    digits   = {0,0,0,0,0,0}, -- a proper 0-9 that is aligned with the corrosponding texture
    win      = {1,2,3,4,5,6},
    complete = false,

    -- callbacks
    on_solve = 0,

    highlight_wheel = function(self, w)
        local o = self.object

        local t = o:get_properties().textures
        local d = METAL.."^digits.png"

        t[4]  = d
        t[6]  = d
        t[8]  = d
        t[10] = d
        t[12] = d
        t[14] = d

        if w ~= -1 then
            t[4 + w * 2] = C"yellow^digits.png"
        end

        o:set_properties({textures = t})
    end,

    capture = function(self)
        if self.complete then return end
        self.active = true
        self.wheels[0] = 0
        self.highlight_wheel(self, 0)
    end,

    release = function(self)
        self.active = false
        self.highlight_wheel(self, -1)
    end,

    update_wheels = function(self)
        for i=1, 6 do
            self.object:set_bone_override("wheel"..i, {
                rotation = {
                    vec = vector.new(self.wheels[i] * step, 0, 0),
                    interpolation = 0.14,
                    absolute = true
                }
            })
        end
    end,

    on_step = function(self, dt)
        if self.complete or not self.active then return end
        local o = self.object

        local w = self.wheels
        local d = self.digits

        local solved = true
        for i=1, 6 do
            d[i] = (1 - w[i]) % 10
            solved = solved and d[i] == self.win[i]
        end


        if solved then
            self.complete = true
            self:highlight_wheel(-1)
            self.wheels = {[0] = 0, 1,1,1,1,1,1}
            self:update_wheels()

            safe_call(self.on_solve)

            return
        end

        if core.get_us_time() < last then return end
        if ctrl.x ~= 0 or ctrl.z ~= 0 then
            last = core.get_us_time() + 150 * 1000
        end

        w[0]        = (w[0]       + math.round(ctrl.x)) % 6
        w[w[0] + 1] = w[w[0] + 1] - math.round(ctrl.z)


        if w[0] ~= self.last_idx then
            self:highlight_wheel(w[0])
            self.last_idx = w[0]
        end
        
        self:update_wheels()

        last_idx = w[0]
    end
})

local d = METAL.."^digits.png"
local function clamp(v,a,b)return math.min(math.max(v, a),b)end
core.register_entity("sg_nodes:radio", {
    initial_properties = {
        visual   = "mesh",
        mesh     = "radio.glb",
        textures = {ICE, METAL, METAL.."^radio_speaker.png", C"#353535", C"#353535",
                                            d, METAL,
                                            d, METAL,
                                            d, METAL,
                                            d, METAL,
                                            d, METAL,
                                            d, METAL},

        selectionbox = {},
        collisionbox = {}
    },

    wheels   = {[0] = 0, mr(0,9), mr(0,9), mr(0,9), mr(0,9), mr(0,9), mr(0,9)}, -- [0] is which index we are currently changing
    last_idx = 0,
    digits   = {0,0,0,0,0,0}, -- a proper 0-9 that is aligned with the corrosponding texture
    win      = {1,2,3,4,5,6},
    complete = false,

    -- callbacks
    on_solve = 0,

    highlight_wheel = function(self, w)
        local o = self.object
        self.object:set_bone_override("arrow", {
            position = {
                vec = vector.new(1.75 - .7 * w, 0.709524, 1),
                interpolation = 0.14,
                absolute = true
            }
        })
        self.object:set_bone_override("knob", {
            rotation = {
                vec = vector.new(0, w * math.pi/3, 0),
                interpolation = 0.14,
                absolute = true
            }
        })
    end,

    capture = function(self)
        if self.complete then return end
        self.active = true
    end,

    release = function(self)
        self.active = false
    end,

    update_wheels = function(self)
        for i=1, 6 do
            self.object:set_bone_override("wheel"..i, {
                rotation = {
                    vec = vector.new(self.wheels[i] * step, 0, 0),
                    interpolation = 0.14,
                    absolute = true
                }
            })
        end
    end,

    on_step = function(self, dt)
        if self.complete or not self.active then return end
        local o = self.object

        local w = self.wheels
        local d = self.digits

        local solved = true
        for i=1, 6 do
            d[i] = (-1 - w[i]) % 10
            solved = solved and d[i] == self.win[i]
        end


        if solved then
            self.complete = true
            safe_call(self.on_solve)
            return
        end

        if core.get_us_time() < last then return end
        if ctrl.x ~= 0 or ctrl.z ~= 0 then
            last = core.get_us_time() + 150 * 1000
        end

        w[0]        = clamp(w[0]  + math.round(ctrl.x), 0, 5)
        w[w[0] + 1] = w[w[0] + 1] - math.round(ctrl.z)

        if math.round(ctrl.z) ~= 0 then
            self.object:set_bone_override("knob2", {
                rotation = {
                    vec = vector.new(0, w[w[0]+1] * -math.pi/5, 0),
                    interpolation = 0.14,
                    absolute = true
                }
            })
        end

        if w[0] ~= self.last_idx then
            self:highlight_wheel(w[0])
            self.last_idx = w[0]
        end
        
        self:update_wheels()

        last_idx = w[0]
    end
})




core.register_entity("sg_nodes:box", {
    initial_properties = {
        visual   = "mesh",
        mesh     = "chest.glb",
        textures = {C"#6b512a"},

        selectionbox = {},
        collisionbox = {}
    },

    item = "",
    is_open = false,

    on_activate = function(self)
        self.object:set_bone_override("lid", {
            rotation = {
                vec = vector.new(self.is_open and math.pi/4 or math.pi/2, 0, 0),
                absolute = true
            }
        })
    end,

    open = function(self)
        self.object:set_bone_override("lid", {
            rotation = {
                vec = vector.new(math.pi / 4, 0, 0),
                interpolation = 0.8,
                absolute = true
            }
        })

        self.is_open = true
    end,

    take_item = function(self, player)
        local inv = player:get_inventory()

        inv:add_item("main", self.item)
        self.item = ""
    end,

    on_step = function(self, dt)
        
    end
})



local boxes = {
    -- X     Y     Z       X     Y     Z
    {-0.5, -0.5, -0.5,    0.5,  1.5, -0.4},
    { 0.5, -0.5, -0.5,    0.4,  1.5,  0.5},
    { 0.5, -0.5,  0.5,   -0.5,  1.5,  0.4},
    {-0.5, -0.5,  0.5,    0.4,  1.5,  0.5},

    {-0.5, -0.5, -0.5,   -0.4,  1.5,  0.5},
    {-0.5, -0.5, -0.5,    0.5,  1.5, -0.4},
    { 0.5, -0.5, -0.5,    0.4,  1.5,  0.5},
    { 0.5, -0.5,  0.5,   -0.5,  1.5,  0.4},
}
core.register_entity("sg_nodes:door", {
    initial_properties = {
        visual   = "mesh",
        mesh     = "door.glb",
        textures = {C"#6b512a"},

        infotext = "Door",

        selectionbox = {-0.5,-0.5,-0.5,0.5,1.5,-0.4},
        collisionbox = {}
    },

    is_open   = false,
    is_locked = false, -- internal helper
    rotation  = 0,

    -- functions
    on_toggle  = 0, -- return true to lock

    update_visuals = function(self)
        local idx = self.rotation

        self.object:set_properties({
            selectionbox = boxes[idx + (self.is_open and 4 or 0)]
        })
        self.object:set_bone_override("door", {
            rotation = {
                vec = vector.new(self.is_open and math.pi / 2 or 0, 0, 0),
                interpolation = 0.3,
                absolute = true
            }
        })
    end,

    on_activate = function(self)
        self:update_visuals()
    end,

    on_punch = function() return true end,

    on_rightclick = function(self, ...)
        if safe_call(self.on_toggle, self, not self.is_open, ...) then return end

        if self.is_locked then
            return
        end

        self.is_open = not self.is_open
        self:update_visuals()
    end
})



core.register_entity("sg_nodes:gate", {
     initial_properties = {
        visual   = "mesh",
        mesh     = "gate.glb",
        textures = {METAL},

        selectionbox = {},
        collisionbox = {}
    },
})



core.register_entity("sg_nodes:lantern", {
     initial_properties = {
        visual   = "mesh",
        mesh     = "lantern.glb",
        textures = {METAL, C"#ffffef"},

        glow = 15,

        selectionbox = {},
        collisionbox = {}
    },
})



core.register_entity("sg_nodes:item", {
    initial_properties = {
        visual = "wielditem",
        wield_item = "air",

        collisionbox = {},
        selectionbox = {}
    }
})
