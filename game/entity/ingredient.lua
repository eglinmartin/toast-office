-- ingredient.lua
local Class = require("hatchling.engine.lib.class")
local Entity = require("hatchling.engine.class.entity")
local Ingredient = Class{__includes = Entity}


function Ingredient:init(scene, name)
    Entity.init(self, scene, "ingredient_" .. name, {x=-100, y=-100, w=15, h=19, s=1, r=0, sprite_sheet=name, sprite_tag="1", animation_speed=1, depth=1210})
    scene.engine:register_entity("ingredient_" .. name, self)
    self.is_ingredient = true

    self.id = name
    self.hp = 100
end


function Ingredient:update(dt, mx, my, mouse_down, mouse_pressed)
    Entity.update(self, dt, mx, my, mouse_down, mouse_pressed)
end


return Ingredient
