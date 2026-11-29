local ti = function(t,v)t[#t+1]=v return #t end
local gettime  = core.get_us_time
local v3, vz   = vector.new, vector.zero

function ms(n) return n * 1000 end

dofile(core.get_modpath("libsqueak") .. "/ui.lua")

squeak = {
    links = setmetatable({
            g1_start = {pos = vz()}
        }, {
        __index = function(t, k)
            error("Link not found: " .. k)
        end
    });

    -- functions
    register_link = 0,
    start         = 0,
    stop          = 0,
    init          = 0,
    connect       = 0,
    disconnect    = 0,

    -- not functions
    internal = {
        start_t = nil, -- start time
        end_t   = nil,
        -- these are gonna be references to links we are jumping between
        depart  = 0,
        destin  = 0,
        current = "",

        ui = 0,
        key_held = false,

        player         = 0,
        player_carrier = 0,
    },
}




local int = squeak.internal

function squeak.init(p)
    if int.ui == 0 then -- arbitrary value that happnes to only exist after initialization .-.
        int.player = p
        int.player_carrier = core.add_entity(p:get_pos(), "libsqueak:carrier")
        p:set_detach()
        p:set_attach(int.player_carrier)
        p:set_properties({eye_height = 0})

        int.current = "g1_start"
        int.ui      = ui(p:get_player_name())

        ctrl.init(p)

        squeak.start("g1_start")
    end
end

function squeak.register_link(name, def)
    def.pos      = assert(def.pos)

    squeak.links[name] = def
end

local function move_to_end()
    int.player_carrier:set_pos(squeak.links[int.destin].pos)
end

function squeak.clear_ui()
    int.ui:nuke()
end

function squeak.update_ui()
    if int.start_t then
        return
    end

    local links = squeak.links[int.current].links
    local pos   = squeak.links[int.destin].pos
    for l in pairs(links) do
        local data = squeak.links[l]
        int.ui:new({
            type      = "image_waypoint",
            text      = data.icon or "squeak_arrow.png",
            scale     = vector2.new(6, 6),
            world_pos = (data.pos - v3(0,0.5,0) - pos):normalize() + pos,

            update = ui.interactive(function()
                local c = int.player:get_player_control()
                if c.aux1 or c.dig then
                    if not int.held then
                        squeak.start(l)
                        int.key_held = true
                    end
                else
                    int.key_held = false
                end
            end)
        })
    end
end

function squeak.refresh_ui()
    squeak.clear_ui()
    squeak.update_ui()
end




squeak.tspeed = 5 -- transition speed
function squeak.start(target)
    local l = squeak.links[target]
    local c = squeak.links[int.current]
    
    if l.func and l.func() then
        return
    end

    local dist = l.pos:distance(c.pos)
    int.player_carrier:set_velocity((l.pos - c.pos):normalize() * squeak.tspeed)

    int.start_t = gettime()
    int.end_t   = int.start_t + (squeak.tspeed ~= 0 and (dist * ms(1000 / squeak.tspeed)) or 0)
    int.depart  = int.current
    int.destin  = target

    squeak.clear_ui()

    if int.end_t == 0 then
        move_to_end()
        squeak.stop()
    end
end

function squeak.stop() -- ends transition
    int.player_carrier:set_velocity(vz())
    int.start_t = nil
    int.current = int.destin

    if squeak.links[int.destin].intermediate then
        squeak.start(squeak.links[int.destin].links[int.depart])
        return
    end

    squeak.update_ui()
end



function squeak.connect(l1, l2) -- NOTE: this will completely fail on intermediate nodes
    squeak.links[l1].links[l2] = true
    squeak.links[l2].links[l1] = true
end

function squeak.disconnect(l1, l2)
    squeak.links[l1].links[l2] = nil
    squeak.links[l2].links[l1] = nil
end



core.register_entity("libsqueak:carrier", {
    initial_properties = {
        pointable = false,
        visual = "sprite",
        textures = {"blank.png"},
    },


    on_step = function(self)
        local has_player = false

        for _, e in ipairs(self.object:get_children()) do
            if e:is_player() and e:is_valid() then
                has_player = true
            end
        end

        if not has_player then
            self.object:remove()
        end
    end

})


core.register_globalstep(function(dt)
    if int.ui == 0 then return end

    if int.start_t then
        if gettime() > int.end_t then
            squeak.stop()
        end

    else
        if gettime() > int.end_t + ms(200) then
            move_to_end()
        end

        int.ui:update()
    end
end)

