-- toastbox.lua
local Class = require("hatchling.engine.lib.class")
local Entity = require("hatchling.engine.class.entity")
local Ingredient = require("game.entity.ingredient")

local ToastBox = Class{__includes = Entity}


function ToastBox:init(scene, x, y)
    Entity.init(self, scene, "toastbox", {
        x=x, y=y, w=15, h=15, s=1, r=0, sprite_sheet="toastbox",
        sprite_tag="toastbox", animation_speed=1, depth=25
    })
    self.scene = scene
    scene.engine:register_entity("toastbox", self)

end


function ToastBox:update(dt, mx, my, mouse_down, mouse_pressed)
    Entity.update(self, dt, mx, my, mouse_down, mouse_pressed)
end


function ToastBox:post(toast, orders)
    for _, order in pairs(orders) do
        if toast.buttered == order.toast[1].buttered then
            order:finish()
            self.scene.player:drop()
            return
        end
    end
end


return ToastBox