-- fridge.lua
local Class = require("hatchling.engine.lib.class")
local Entity = require("hatchling.engine.class.entity")
local Fridge = Class{__includes = Entity}
local Ingredient = require("game.entity.ingredient")


function Fridge:init(scene, x, y)
    Entity.init(self, scene, "fridge", {
        x=x, y=y, w=15, h=19, s=1, r=0, sprite_sheet="fridge", sprite_tag="shut",
        animation_speed=1, depth=20
    })
    self.scene = scene
    scene.engine:register_entity("fridge", self)
    self.hovered = false
    self.open = false

    self.items = {
        JAM_STRAWBERRY = {
            ingredient=Ingredient(self.scene, "strawberry_jam", 0, 42.5),
            alias="Strawberry Jam", unlocked=true, x_offset=-14, y=42.5,
            text_length="huge"
        },
        -- JAM_BLUEBERRY = {
        --     ingredient=Ingredient(self.scene, "blueberry_jam", 0, 62.5),
        --     alias="Blueberry Jam", unlocked=true, x_offset=-3, y=42.5,
        --     text_length="huge"
        -- },

        -- MARMALADE = {
        --     ingredient=Ingredient(self.scene, "marmalade", 0, 42.5),
        --     alias="Marmalade", unlocked=true, x_offset=12, y=42.5, text_length="medium"
        -- },
        
        BUTTER = {
            ingredient=Ingredient(self.scene, "butter", 0, 62.5),
            alias="Butter", unlocked=true, x_offset=14, y=62.5, text_length="small"
        },
        -- EGGS = {
        --     ingredient=Ingredient(self.scene, "eggs", 0, 82.5),
        --     alias="Eggs", unlocked=true, x_offset=-10, y=82.5, text_length="small"
        -- },
    }
    self.selected_item = "JAM_STRAWBERRY"
end


function Fridge:update(dt, mx, my, mouse_down, mouse_pressed)
    Entity.update(self, dt, mx, my, mouse_down, mouse_pressed)
end


function Fridge:select_nearest(dx, dy)
    local current = self.items[self.selected_item]
    if not current then return end

    local best_item = nil
    local best_dist = math.huge

    for item, values in pairs(self.items) do
        if values.unlocked and item ~= self.selected_item then
            local ix = values.x_offset - current.x_offset
            local iy = values.y - current.y

            local in_direction = (dx ~= 0 and ix * dx > 0) or (dy ~= 0 and iy * dy > 0)

            if in_direction then
                local dist = math.abs(ix) * (dy ~= 0 and 3 or 1)
                           + math.abs(iy) * (dx ~= 0 and 3 or 1)

                if dist < best_dist then
                    best_dist = dist
                    best_item = item
                end
            end
        end
    end

    if best_item then
        self.selected_item = best_item
    end
end


return Fridge