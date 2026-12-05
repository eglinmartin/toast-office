local Class = require("hatchling.engine.lib.class")
local Game = Class{}
local GameScene = require("game.scene.game_scene")


function Game:init(hatchling)
    self.hatchling = hatchling
    math.randomseed(os.time())

    self.fonts = self:load_fonts()
    self.hatchling.render_manager.shadow_offset = {1, 1}
    self.hatchling.render_manager.shadow_colour = {9/255, 10/255, 20/255}

    self.hatchling:add_scene("GAME", GameScene(self, self.hatchling, self.fonts))
    self.hatchling:switch_scene("GAME")
end


function Game:load_fonts()
    local curtel = love.graphics.newFont("game/font/Curtel.ttf", 16)
    curtel:setFilter("nearest", "nearest")

    return {curtel = curtel}
end


function Game:update(dt)
end


return Game
