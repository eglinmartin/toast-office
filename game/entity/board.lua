-- player.lua
local Class = require("hatchling.engine.lib.class")
local Entity = require("hatchling.engine.class.entity")
local Toast = require("game.entity.toast")
local Board = Class{__includes = Entity}


function Board:init(scene, x, y)
    Entity.init(self, scene, "board", {x=x, y=y, w=15, h=19, s=1, r=0, sprite_sheet="board", sprite_tag="board", animation_speed=1, depth=20})
    scene.engine:register_entity("board", self)
    self.hovered = false

    self.loaf = nil
    self.toast = nil
    self.slices = 0

    self.num_slices_in_loaf = 0
end


function Board:add_loaf(loaf_hp)
    self.loaf = loaf_hp
    self.num_slices_in_loaf = loaf_hp
    self.engine:add_sprite('bread_loaf', 'bread_loaf', tostring(4 - self.loaf), 133, 97, 1, 0, 24)
end


function Board:chop_slice()
    self.slices = self.slices + 1

    if self.loaf then
        self.loaf = self.loaf - 1
        if self.loaf == 0 then
            self:remove_loaf()
        end

        if self.slices > 0 and self.slices <= self.num_slices_in_loaf then
            if self.loaf and self.loaf > 0 then
                self.engine:add_sprite('bread_loaf', 'bread_loaf', tostring(4 - self.loaf), 134, 97, 1, 0, 24)
                self.engine.flux.to(self.engine.render_manager.draw_objects['bread_loaf'], 0.5, {x=133}):ease("expoout")
            else
                self.engine:remove_sprite('bread_loaf')
            end
            self.engine:add_sprite('bread_stack', 'bread_stack', tostring(self.slices), 133, 95, 1, 0, 25)
            self.engine.flux.to(self.engine.render_manager.draw_objects['bread_stack'], 0.5, {y=96}):ease("expoout")
        end
    end
end


function Board:remove_loaf()
    self.loaf = nil
end


function Board:remove_slices()
    self.slices = 0
    self.engine:remove_sprite('bread_stack')
end


function Board:add_toast(toast)
    self.toast = toast
    self.toast.x = self.x
    self.toast.y = 89.5

    self.engine:add_sprite('board_slice', 'bread_stack', '1', 133, 96, 1, 0, 24)
    self.engine:add_sprite('board_bubble', 'bubble', 'toast', 133, 92, 1, 0, 23)
    self.engine.flux.to(self.engine.render_manager.draw_objects['board_bubble'], 1, {y=91}):ease("elasticout")
    self.engine.flux.to(self.toast, 1, {y=88.5}):ease("elasticout")
end


function Board:add_butter()
    if self.toast then
        self.toast:add_butter()
    end
end


function Board:add_topping(ingredient)
    self.topping_animation = 0
    if self.toast then
        self.toast:add_topping(ingredient)
    end
end


function Board:remove_toast()
    self.toast = nil
    self.engine:remove_sprite('board_slice')
    self.engine:remove_sprite('board_bubble')
    self.engine:remove_sprite('board_bubble_toast')
    self.engine:remove_sprite('board_bubble_toast_buttered')
end


function Board:check_empty()
    -- Check for bread loaf, toast, or sliced bread
    return not self.loaf and not self.toast and self.slices == 0
end


function Board:update(dt, mx, my, mouse_down, mouse_pressed)
    Entity.update(self, dt, mx, my, mouse_down, mouse_pressed)
end


return Board
