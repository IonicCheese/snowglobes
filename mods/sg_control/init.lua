ctrl = {
    x=0, -- left/right
    y=0, -- up/down
    z=0, -- front/back
}

function ctrl.init(player)
    ctrl.p = player
end

local function N(b)
    return b and 1 or 0
end

core.register_globalstep(function()
    if not ctrl.p then return end
    local c = ctrl.p:get_player_control()

    ctrl.x = c.movement_x
    ctrl.y = N(c.jump) - N(c.sneak)
    ctrl.z = c.movement_y
end)
