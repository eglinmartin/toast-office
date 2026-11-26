local Class = require("hatchling.engine.lib.class")
local Entity = require("hatchling.engine.class.entity")
local Toaster = Class{__includes = Entity}


function Toaster:init(scene, x, y, flux)
    Entity.init(self, scene, "toaster", {x=x, y=y, w=15, h=19, s=1, r=0, sprite_sheet="toaster", sprite_tag="done", animation_speed=1, depth=23})
    scene.engine:register_entity("toaster", self)
    self.flux = flux
    self.engine = scene.engine

    self.hovered = false

    self.bread = 0
    self.bread_y = 0
    self.slots = 1

    self.toasting = false
    self.toast_time = 1
    self.toast_progress = 0
    self.toasted = false

    self.engine:add_sprite("toaster_dial", "toaster_dial", "toaster_dial", self.x - 3, self.y + self.bread_y, 1, 0, 24)
end


function Toaster:add_bread()
    self.bread = 1
    self.bread_y = -1
    self.flux.to(self, 0.25, {bread_y=0}):ease("expoout")
    self.engine:add_sprite("toaster_bread", "bread", "untoasted", self.x, self.y + self.bread_y, 1, 0, 22)
end


function Toaster:remove_bread()
    if self.bread > 0 then
        self.bread = self.bread - 1
        if self.bread == 0 then
            self.toasted = false
        end
        self.engine.render_manager.draw_objects["toaster_bread"] = nil
        self.engine.render_manager.draw_objects["toaster_bread_outline"] = nil
    end
end


function Toaster:toast_bread()
    if self.toasting or self.bread == 0 then
        return
    end
    self.toasting = true

    self.flux.to(self, self.toast_time, {toast_progress = 1})
        :ease("linear")
        :oncomplete(function()
            self:pop_up()
        end)

    self.flux.to(self, 0.1, {bread_y=2}):ease("expoout")

    self.toast_progress = 0
    self.sprite_tag = "cooking"
    self:redraw_sprites()
end


function Toaster:pop_up()
    self.toasting = false
    self.toasted = true
    self.toast_timer = nil
    self.sprite_tag = "done"
    self:redraw_sprites()
    self.engine:add_sprite("toaster_bread", "bread", "toaster", self.x, self.y + self.bread_y, 1, 0, 22)

    self.bread_y = -2
    self.flux.to(self, 0.25, {bread_y=0}):ease("expoout")
end


function Toaster:hover()
    self.hovered = true
    self.engine:add_sprite("toaster_outline", "toaster", "outline", self.x, 99.5, 1, 0, 21)
    if self.bread > 0 then
        self.engine:add_sprite("toaster_bread_outline", "bread", "outline", self.x, self.y - self.bread_y, 1, 0, 21)
    end
end


function Toaster:unhover()
    self.hovered = false
    self.engine.render_manager.draw_objects["toaster_outline"] = nil
    self.engine.render_manager.draw_objects["toaster_bread_outline"] = nil
end


function Toaster:update(dt, mx, my, mouse_down, mouse_pressed)
    Entity.update(self, dt, mx, my, mouse_down, mouse_pressed)
    self.engine.render_manager.draw_objects["toaster_dial"].y = self.y + self.bread_y - 1
    if self.engine.render_manager.draw_objects["toaster_bread"] then
        self.engine.render_manager.draw_objects["toaster_bread"].y = self.y + self.bread_y - 3
    end
    
    if self.engine.render_manager.draw_objects["toaster_bread_outline"] then
        self.engine.render_manager.draw_objects["toaster_bread_outline"].y = self.y + self.bread_y - 3
    end
end


return Toaster