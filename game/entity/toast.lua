-- toast.lua
local Class = require("hatchling.engine.lib.class")
local Entity = require("hatchling.engine.class.entity")
local Toast = Class{__includes = Entity}


function Toast:init(scene)
    Entity.init(self, scene, "toast", {x=0, y=0, w=15, h=19, s=1, r=0, sprite_sheet="toast", sprite_tag="toast", animation_speed=1, depth=25})
    scene.engine:register_entity("oven", self)
    self.hovered = false
    self.open = false
    self.is_toast = true

    self.cooked = 1
    self.buttered = false

    self.toppings = {}
end


function Toast:add_butter()
    self.buttered = true
    self:add_sprite("butter", "toast_buttered", "toast_buttered", {
        layer = self.background and "background" or "foreground",
        depth = self.depth + 1
    })
end


function Toast:add_topping(ingredient)
    table.insert(self.toppings, ingredient)
    self:add_sprite("topping", "topping_strawberry_jam", "topping_strawberry_jam", {
        layer = self.background and "background" or "foreground",
        depth = self.depth + 2
    })
end


function Toast:update(dt, mx, my, mouse_down, mouse_pressed)
    Entity.update(self, dt, mx, my, mouse_down, mouse_pressed)
end


return Toast
