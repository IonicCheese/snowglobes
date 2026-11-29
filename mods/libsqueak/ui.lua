local ti,tr,tc = function(t,v)t[#t+1]=v return #t end,table.remove,table.concat
local v3,v2,vz = vector.new,vector2.new,vector.zero

ui = setmetatable({
    new    = 0,
    del    = 0,
    nuke   = 0,
    show   = 0,
    hide   = 0,
    update = 0,
}, {
    __call = function(self, name)
        return setmetatable({
            player   = assert(core.get_player_by_name(name)),
            elements = {},
            hidden   = false,
        }, {__index = ui})
    end
})

function ui:new(def)
    def.type  = assert(def.type)
    def.text  = def.text or ""
    def.scale = def.scale or v2(1, 1)

    local id = self.player:hud_add(def)
    self.elements[id] = {
        id     = id,
        def    = def,
        update = def.update,
    }

    return id
end

function ui:del(id)
    self.player:hud_remove(self.elements[id].id)
    self.elements[id] = nil
end

function ui:nuke()
    for id in pairs(self.elements) do
        self:del(id)
    end
end

function ui:hide()
    self.hidden = true
    for id in pairs(self.elements) do
        self.player:hud_remove(id)
    end
end

function ui:show()
    self.hidden = false
    for _, e in pairs(self.elements) do
        e.id = self.player:hud_add(e.def)
    end
end

function ui:update(...)
    if self.hidden then return end
    for _,e in pairs(self.elements) do
        if e.update then
            e.update(e, self.player, ...)
        end
    end
end


-- presets!
function ui.interactive(func)
    return function(e, p, ...)
        local camera_pos = p:get_pos()
        camera_pos.y = camera_pos.y + p:get_properties().eye_height
        
        local ele     = p:hud_get(e.id)
        local diff    = ele.world_pos - camera_pos
        local dot     = diff:dot(p:get_look_dir())

        if dot < 0 then return end

        local looked_at = ele.scale.x/128 >= diff:dot(diff) - (dot * dot)

        if looked_at then
            p:hud_change(e.id, "text", e.def.text .. "^[multiply:#cff000")
            func(e, p, ...)
        else
            p:hud_change(e.id, "text", e.def.text)
        end
    end
end

function ui.perspective(func, size_var)
    return function(e, p, ...)
        local camera_pos = p:get_pos()
        camera_pos.y = camera_pos.y + p:get_properties().eye_height
        
        local ele  = p:hud_get(e.id)
        local diff = ele.world_pos - camera_pos

        p:hud_change(e.id, size_var or "scale", e.def.scale / diff:length())

        func(e, p, ...)
    end
end
