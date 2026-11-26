-- player.lua
local Class = require("hatchling.engine.lib.class")
local Entity = require("hatchling.engine.class.entity")
local Player = Class{__includes = Entity}

local INTERACT_OFFSET = 5.5
local CHOP_COOLDOWN = 0.1

local BODYSTATES = {
    IDLE = 'idle',
    RUNNING = 'running'
}

local HANDSTATES = {
    IDLE = 'idle',
    CARRYING = 'carrying',
    CHOPPING = 'chopping'
}


function Player:init(scene, x, y)
    Entity.init(self, scene, "player", {x=x, y=y, w=16, h=16, s=1, r=0, sprite_sheet="player", sprite_tag="player", animation_speed=0.1, depth=128, moveable=true})
    scene.engine:register_entity("player", self)

    -- Set player's progress
    self.bread = 0
    self.money = 0

    -- Register hands
    self.hand_front = Entity(self, "hand_front", {x=x, y=y, w=8, h=12, s=1, r=0, sprite_sheet="hand", sprite_tag="empty", depth=132})
    scene.engine:register_entity("hand_front", self.hand_front)
    self.hand_back = Entity(self, "hand_back", {x=x, y=y, w=8, h=12, s=1, r=0, sprite_sheet="hand", sprite_tag="empty", depth=126})
    scene.engine:register_entity("hand_back", self.hand_back)
    self.hand_back:rescale(-1, 1)
    self.hand_back:redraw_sprites()
    self:set_dominant_hand()

    -- Set movement parameters
    self.facing = 1
    self.indoors = false
    self.base_y = y
    self.interact_x = self.x
    self.input_direction = 0
    self.walking_momentum = 0
    self.chop_cooldown = 0

    -- Set initial states
    self:set_body_state(BODYSTATES.IDLE)
    self:set_hand_state(HANDSTATES.IDLE)
end


function Player:set_body_state(new_state)
    if self.body_state == new_state then return end
    self.body_state = new_state

    if new_state == BODYSTATES.IDLE then
        self:stop_sine_wave('rotation')
        self:stop_sine_wave('y')
        self.scene.engine.flux.to(self, 0.25, {y = self.base_y, rotation = 0})
    elseif new_state == BODYSTATES.RUNNING then
        self:set_sine_wave('rotation', {amplitude = 10, frequency = 2.5})
        self:set_sine_wave('y', {amplitude = 1, frequency = 5})
    end
end


function Player:set_hand_state(new_state)
    if self.hand_state == new_state then return end

    if self.hand_state == HANDSTATES.CARRYING then
        self.engine:remove_sprite('player_carrying')
    end
    self.hand_state = new_state
    if new_state == HANDSTATES.IDLE then
        self.carrying = nil
    end
end


function Player:run(direction)
    self.input_direction = direction
end


function Player:pick_up(item)
    if self.hand_state ~= HANDSTATES.IDLE then return false end
    self.carrying = item
    self:set_hand_state(HANDSTATES.CARRYING)
    return true
end


function Player:drop()
    self:set_hand_state(HANDSTATES.IDLE)
    self.carrying = nil
    self.engine:remove_sprite("player_carrying")
end


function Player:chop(board_x)
    if self.hand_state ~= HANDSTATES.IDLE then return false end
    self:set_hand_state(HANDSTATES.CHOPPING)

    self.dominant_hand.x = board_x - self.facing
    self.dominant_hand.y = self.y - 8
    self.dominant_hand.rotation = -90 * self.facing

    self.chop_cooldown = 1
    self.engine.flux.to(self.dominant_hand, CHOP_COOLDOWN, {x=self.x, y=self.y})
        :ease("expoout")
        :oncomplete(function() self:set_hand_state(HANDSTATES.IDLE) end)
    return true
end


function Player:remove_bread()
    if self.bread > 0 then
        self.bread = self.bread - 1
    end
end


function Player:set_dominant_hand()
    if self.facing == 1 then
        self.dominant_hand = self.hand_front
        self.other_hand = self.hand_back
    else
        self.dominant_hand = self.hand_back
        self.other_hand = self.hand_front
    end
end


function Player:update_body(dt)
    if self.body_state == BODYSTATES.IDLE then
        if self.input_direction ~= 0 then
            self:set_body_state(BODYSTATES.RUNNING)
        end

    elseif self.body_state == BODYSTATES.RUNNING then 
        if self.input_direction == 0 then
            self:set_body_state(BODYSTATES.IDLE)
            return
        end

        if self.scale_x ~= self.input_direction then
            self:rescale_x(self.input_direction)
        end
        self.facing = self.input_direction

        self:start_sine_wave('rotation')
        self:start_sine_wave('y')

        self.walking_momentum = math.max(-1, math.min(1, self.walking_momentum + 0.2 * self.input_direction))
    end
end


function Player:update_hands(dt)
    self:set_dominant_hand()

    if self.hand_state == HANDSTATES.IDLE then
        self.hand_front.x = self.x - 2 * self.facing
        self.hand_back.x = self.x + 2 * self.facing
        self.hand_front.y = self.y + 0.5
        self.hand_back.y = self.y + 0.5
        self.hand_front.rotation = -self.rotation * 5
        self.hand_back.rotation = self.rotation * 5
        self.dominant_hand.depth = self.depth + self.facing
        self.other_hand.depth = self.depth - self.facing

    elseif self.hand_state == HANDSTATES.CARRYING then
        if self.carrying then
            local depth = 130
            self.engine:add_sprite('player_carrying', "carry_items", self.carrying.id, self.x + 1.5 * self.facing, self.y+2, 1, 0, depth)
            self.hand_back.x = self.x + 4 * self.facing
            self.hand_front.x = self.x - 1 * self.facing
            self.hand_back.y = self.y + 0.5
            self.hand_front.y = self.y + 0.5
            self.hand_back.rotation = 0
            self.hand_front.rotation = 0
            self.hand_back.depth = depth + 1
            self.hand_front.depth = depth + 1
        end
    elseif self.hand_state == HANDSTATES.CHOPPING then
    end
end


function Player:update(dt, mx, my, mouse_down, mouse_pressed)
    Entity.update(self, dt, mx, my, mouse_down, mouse_pressed)
    self.interact_x = self.x + INTERACT_OFFSET * self.facing

    self.x = self.x + self.walking_momentum
    self.walking_momentum = math.max(math.abs(self.walking_momentum) - 0.1, 0) * (self.walking_momentum < 0 and -1 or 1)

    self:update_hands(dt)
    self:update_body(dt)
    self.input_direction = 0
end


function Player:draw()
    Entity.draw(self)
end


return Player