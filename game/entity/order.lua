-- player.lua
local Class = require("hatchling.engine.lib.class")
local Entity = require("hatchling.engine.class.entity")
local Order = Class{__includes = Entity}    
local Toast = require("game.entity.toast")


local STATE = {
    NEW = 'new',
    OPEN = 'open'
}


function Order:init(scene, x, y, id, num_toast)
    self.order_number = id
    Entity.init(self, scene, 'order_' .. id, {x=x,y=y, w=40, h=16, s=1, r=0,
                sprite_sheet="mail", sprite_tag="new", animation_speed=1,
                depth=1215 + id, hoverable=true, clickable=true})
    scene.engine:register_entity('order_' .. id, self)
    self.state = STATE.NEW

    self.toast = {
        [1] = {buttered = math.random() < 0.5, toppings={}, completed=false},
        -- [2] = {buttered = true, toppings={'strawberry_jam'}, completed=false},
        -- [3] = {buttered = true, toppings={'strawberry_jam'}, completed=false},
    }

    self:add_sprite("progress_bar_" .. id, "order_progress", "order_progress", {
        x=-24.5, depth = self.depth + 1
    })
    
end


function Order:update(dt, mx, my, mouse_down, mouse_pressed)
    Entity.update(self, dt, mx, my, mouse_down, mouse_pressed)
end


function Order:add_toast_sprite(id, xoff, yoff, toast_obj)
    local tick_xoff = xoff + 9.5
    local tick_yoff = yoff + 0
    if #self.toast > 1 then
        tick_xoff = xoff + 0.5
        tick_yoff = yoff + 5.5
    end

    local toast_sprite_id = "toast"
    if toast_obj.buttered then
        toast_sprite_id = "toast_buttered"
    end
    self:add_sprite("toast_" .. id, toast_sprite_id, toast_sprite_id, {
        layer = self.background and "background" or "foreground", x=xoff,
        y =yoff , depth = self.depth + 1
    })

    local completed_sprite = "cross"
    if self.completed then
        completed_sprite = "tick"
    end
    self:add_sprite("completed_" .. id, completed_sprite, completed_sprite, {
        layer = self.background and "background" or "foreground", x=tick_xoff,
        y=tick_yoff, depth = self.depth + 2
    })
end


function Order:open()
    self.state = STATE.OPEN
    self.sprite_tag = tostring(#self.toast)

    if #self.toast == 1 then
        self:add_toast_sprite(1, -2, -0.5, self.toast[1])

    elseif #self.toast == 2 then
        self:add_toast_sprite(1, -6, -2.5)
        self:add_toast_sprite(2, 6, -2.5)

    elseif #self.toast == 3 then
        self:add_toast_sprite(1, -11, -2.5)
        self:add_toast_sprite(2, 0, -2.5)
        self:add_toast_sprite(3, 11, -2.5)
    end

    -- self.x = 36.5
    -- self.engine.flux.to(self, 0.25, {x=38.5}):ease("expoout")
    self:redraw_sprites()
end


function Order:highlight()
    self.engine.flux.to(self, 0.25, {x=37.5}):ease("expoout")
    if self.state == STATE.NEW then
        self:open()
    end
    self:redraw_sprites()
end


function Order:unhighlight()
    self.engine.flux.to(self, 0.25, {x=35.5}):ease("expoout")
    self:redraw_sprites()
end


function Order:finish()
    self.engine.flux.to(self, 0.75, {x=-35.5}):ease("expoout"):oncomplete(function () self.scene:remove_order(self) end)
end



function Order:on_hover_start()
    Entity.on_hover_start(self)
end


function Order:on_hover_end()
    Entity.on_hover_end(self)
end


function Order:on_drag_start()
    Entity.on_drag_start(self)
    self:redraw_sprites()
end


function Order:on_click()
    Entity.on_click(self)
    self.scale_x = 0.9
    self.scale_y = 0.9
    self.engine.flux.to(self, 0.25, {scale_x=1, scale_y=1}):ease("expoout")
    self.clickable=false
    self:open()
end


function Order:on_drag_end()
    Entity.on_drag_end(self)
    self.sprite_tag = "sleep"
    self.engine.flux.to(self, 0.25, {scale_x=1, scale_y=1, y=self.y+1, depth=self.original_depth}):ease("expoout")
    self:redraw_sprites()
end


function Order:drag()
    Entity.drag(self)
    self:redraw_sprites()
end


function Order:draw()
    Entity.draw(self)
end


return Order
