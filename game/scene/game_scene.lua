-- Import from Hatchling
local Class = require("hatchling.engine.lib.class")
local Scene = require("hatchling.engine.class.scene")

-- Load entities
local Board = require("game.entity.board")
local Cat = require("game.entity.cat")
local Colours = require("game.constants.colours")
local Fridge = require("game.entity.fridge")
local Order = require("game.entity.order")
local Oven = require("game.entity.oven")
local Player = require("game.entity.player")
local Toast = require("game.entity.toast")
local ToastBox = require("game.entity.toast_box")
local Toaster = require("game.entity.toaster")

-- Create scene
local GameScene = Class{__includes = Scene}

-- Set constants
local CAMERA = {x = 120, y = 67.5, zoom = 1}

local DOOR_TOLERANCE = 8
local DOOR_X = 151.5

local FRIDGE_TOLERANCE = 8
local FRIDGE_X = 198.5
local OVEN_TOLERANCE = 8
local OVEN_X = 182.5
local BOARD_TOLERANCE = 14
local BOARD_X = 133
local TOASTBOX_X = 99.5
local TOASTBOX_TOLERANCE = 12
local TOASTER_TOLERANCE = 8
local TOASTER_X = 166.5
local TOASTER_Y = 96.5

local X_MIN, X_MAX = 71, 230
local X_MIN_INDOOR, X_MAX_INDOOR = 125, 200

local NUM_SLICES_IN_LOAF = 4

local PLAYSTATES = {
    KITCHEN = 'KITCHEN',
    OUTSIDE = 'OUTSIDE',
    FRIDGE = 'FRIDGE',
    ORDERSMENU = 'ORDERSMENU',
    MAINMENU = 'MAINMENU'
}


function GameScene:init(game, engine, fonts)
    Scene.init(self, game, engine)
    self.fonts = fonts
end


function GameScene:enter()
    Scene.enter(self)
    self:setup_keybinds()
    self:setup_events()

    -- Create scene sprites (now absolute world coords)
    local scene_sprites = {
        {"hedge", 94.5, 103, 1, 0, 4},
        {"tree_left", 76.5, 71.5, 1, 0, 5},
        {"fence", 74.5, 106, 1, 0, 6},
        {"ground", 120, 135.5, 1, 0, 16},
        {"house", 170, 80, 1, 0, 18},
        {"house_front", 162.5, 94.5, 1, 0, 40},
        {"kitchen", 163, 99, 1, 0, 19},
        {"tree_right", 229, 82.5, 1, 0, 21},
        {"shrub_right", 227.5, 101, 1, 0, 22},
    }
    for _, p in ipairs(scene_sprites) do
        self.engine:add_sprite(p[1], p[1], p[1], p[2], p[3], p[4], p[5], p[6])
    end
    self.engine:add_sprite("sky", "sky", "sky", 120, 71, 1, 0, -1000)

    self.engine:add_sprite("menu_base", "menu", "menu", 150.5, 68, 1, 0, 1200)
    self.engine:add_sprite("in_tray", "in_tray", "in_tray", 31, 79, 1, 0, 1202)
    self.engine:add_sprite("header_in_tray", "header_orders", "header_orders", 31, 12.5, 1, 0, 1202)
    
    self.fridge_x = 270
    self.engine:add_sprite("menu_right", "menu_right", "menu_right", self.fridge_x - 4, 68, 1, 0, 1201)
    self.engine:add_sprite("hud_fridge", "hud_fridge", "hud_fridge", self.fridge_x, 79, 1, 0, 1202)
    self.engine:add_sprite("header_fridge", "header_fridge", "header_fridge", self.fridge_x, 12.5, 1, 0, 1202)

    self.engine:add_sprite("debug_point", "debug_point", "debug_point", 0, 0, 1, 0, 1255)

    -- Initialize cat
    self.cat = Cat(self, 100, 93)

    -- Initialize player
    self.player = Player(self, 80, 103)
    
    self.engine:add_text("text_bread", tostring(self.player.bread), self.fonts["curtel"], Colours.WHITE, 85, 12, 1, 0, 1301, "left")
    self.engine:add_text("text_bread_shadow", tostring(self.player.bread), self.fonts["curtel"], Colours.BROWN4, 86, 13, 1, 0, 1300, "left")

    self.engine:add_text(
        "text_orders", "ORDERS", self.fonts["curtel"], Colours.WHITE, 31.75, 6.25, 1.5,
        0, 1301, "centre"
    )
    self.engine:add_text(
        "text_fridge", "FRIDGE", self.fonts["curtel"], Colours.BLACK, 209.75, 6.25, 1.5,
        0, 1301, "centre"
    )

    self.toastbox = ToastBox(self, TOASTBOX_X, 101.5)
    self.toaster = Toaster(self, TOASTER_X, 99.5, self.engine.flux)
    self.board = Board(self, BOARD_X, 101.5)
    self.oven = Oven(self, OVEN_X, 104.5)

    self.fridge = Fridge(self, FRIDGE_X, 99.5)
    for _, values in pairs(self.fridge.items) do
        if values.unlocked then
            self.engine:add_sprite('ingredient_' .. values.ingredient.id, values.ingredient.id, "1", self.fridge_x - values.x_offset, values.y, 1, 0, 1210)
        end
    end

    self.door_hovered = false

    -- Debug: give player toast straight away
    -- self.player.carrying = Toast(self)

    self.order_count = 0
    self.orders_y = {}
    for i = 1, 5 do
        self.orders_y[i] = 19 + (20 * i)
    end
    self:add_order()

    self.in_orders_menu = false
    self.highlighted_order = 1

    self.play_state = PLAYSTATES.OUTSIDE
end


function GameScene:trigger(trigger_id)
end


function GameScene:add_order()
    self.order_count = self.order_count + 1
    if self.orders then
        local num_orders = #self.orders
        if num_orders < 5 then
            local order_id = num_orders + 1
            table.insert(self.orders, Order(
                self, -36, self.orders_y[#self.orders + 1], self.order_count, 2)
            )
            self.flux.to(self.orders[order_id], 0.5, {x=35.5}):ease("expoout")
        end
    else
        self.orders = {Order(self, -20, self.orders_y[1], 1, 1)}
        self.flux.to(self.orders[1], 0.5, {x=35.5}):ease("expoout")
    end
end


function GameScene:remove_order(order)
    for i, o in ipairs(self.orders) do
        if o == order then
            table.remove(self.orders, i)
        end
    end
    self:update_orders()
end


function GameScene:update_orders()
    local num_orders = #self.orders
    for i=1, num_orders do
        self.flux.to(self.orders[i], 0.25, {y=self.orders_y[i]}):ease("expoout")
    end
end


function GameScene:toggle_house()
    if self.door_hovered then
        if not self.player.indoors then
            self:enter_house()
        else
            self:leave_house()
        end
    end
end


function GameScene:enter_garden()
    self.engine.flux.to(CAMERA, 0.5, {x=220, y=67.5, zoom=1}):ease("expoout")
end


function GameScene:leave_garden()
    self.engine.flux.to(CAMERA, 0.5, {x=120, y=67.5, zoom=1}):ease("expoout")
end


function GameScene:enter_house()
    self.engine:remove_sprite("house_front")
    self.player.indoors = true
    self.engine.flux.to(CAMERA, 0.5, {x=142, y=74.5, zoom=1.3}):ease("expoout")
    self.play_state = PLAYSTATES.KITCHEN
end


function GameScene:leave_house()
    self.engine:add_sprite("house_front", "house_front", "house_front", 162.5, 94.5, 1, 0, 40)
    self.player.indoors = false
    self.engine.flux.to(CAMERA, 0.5, {x=120, y=67.5, zoom=1}):ease("expoout")
    self.play_state = PLAYSTATES.OUTSIDE
end


function GameScene:open_fridge()
    if not self.player.carrying and self.fridge.hovered then
        self.engine.flux.to(self, 0.5, {fridge_x=209}):ease("expoout")
        self.engine.flux.to(CAMERA, 0.5, {x=184}):ease("expoout")

        for item in pairs(self.fridge.items) do
            local hud_key = "hud_fridge_" .. item
            local draw_obj = self.engine.render_manager.draw_objects[hud_key]
            if draw_obj then
                self.engine.flux.to(draw_obj, 0.5, {x = 209}):ease("expoout")
            end
        end

        self.fridge.open = true
        self.play_state = PLAYSTATES.FRIDGE

        self.fridge.sprite_tag = "open_top"
        self.fridge:redraw_sprites()
    end
end


function GameScene:take_from_fridge()
    local ingredient = self.fridge.items[self.fridge.selected_item].ingredient
    self.player:pick_up(ingredient)
    self:close_fridge()
end


function GameScene:close_fridge()
    self.engine.flux.to(CAMERA, 0.5, {x=142}):ease("expoout")
    self.engine.flux.to(self, 0.5, {fridge_x=270}):ease("expoout")

    self.fridge.open = false
    self.play_state = PLAYSTATES.KITCHEN
    self.fridge.sprite_tag = "shut"
    self.fridge:redraw_sprites()
end


function GameScene:use_board()
    -- Check if anything is on the board
    if self.board.hovered and self.board:check_empty() then

        -- Check if the player is carrying anything
        if self.player.carrying then

            -- If player is carrying toast and the board is empty, add toast
            if self.player.carrying.id == "toast" then
                self.board:add_toast(self.player.carrying)
                self.player:drop()
            end
                
        -- If player is not carrying anything and has no bread left, add a loaf
        elseif not self.player.carrying and self.player.bread == 0 then
            self.board:add_loaf(NUM_SLICES_IN_LOAF)
        end

    -- Check if the board is empty
    elseif self.board.hovered and not self.board:check_empty() then

        -- Check if the player is carrying anything
        if self.player.carrying then

            if self.player.carrying.id == "toast" then
                -- Conflict to sort
            
            elseif self.player.carrying.is_ingredient then
                
                if self.board.toast then
                    if self.player.carrying.id == "butter" and self.board.toast then
                        self.board:add_butter()
                        self.player:drop()
                    else
                        self.board:add_topping(self.player.carrying)
                        self.player:drop()
                    end
                end

            end
    
        -- If player's hands are free:
        else
            
            -- If there is a loaf on the board:
            if self.board.loaf then
                local chopped = self.player:chop(BOARD_X)
                if chopped then
                    self.board:chop_slice()
                end

            elseif self.board.slices > 0 then
                self.player.bread = self.board.slices
                self.board:remove_slices()

                self.engine:set_text("text_bread", tostring(self.player.bread))
                self.engine:set_text("text_bread_shadow", tostring(self.player.bread))
                self.engine.render_manager.text_objects["text_bread"].x = 86.5
                self.engine.render_manager.text_objects["text_bread_shadow"].x = 87.5
                self.engine.flux.to(self.engine.render_manager.text_objects["text_bread"], 0.25, {x=84.5})
                self.engine.flux.to(self.engine.render_manager.text_objects["text_bread_shadow"], 0.25, {x=85.5})

            -- If there is toast on the board, pick it up
            elseif self.board.toast then
                self.engine.flux.to(self.board.toast, 0, {y=-1000}):ease("expoout")
                local picked_up = self.player:pick_up(self.board.toast)
                if picked_up then
                    self.board:remove_toast()
                end
            end
        end
    end
end


function GameScene:use_toaster(input)
    -- If input == INTERACT and no toast has been toasted, try to add a slice. Otherwise, remove toast
    if input == "INTERACT" and self.toaster.hovered then
        
        -- If toast has been toasted, remove slice of toast. Otherwise, attempt to add bread
        if self.toaster.toasted then
            if not self.player.carrying then
                self.toaster:remove_bread()
                self.player:pick_up(Toast(self))
            end
        else
            if self.player.bread > 0 and self.toaster.bread < self.toaster.slots then
                self.player:remove_bread()
                self.engine:add_sprite("toaster_bread_outline", "bread", "outline", TOASTER_X, TOASTER_Y - self.toaster.bread_y, 1, 0, 21)
                self.engine:set_text("text_bread", tostring(self.player.bread))
                self.engine:set_text("text_bread_shadow", tostring(self.player.bread))
                self.toaster:add_bread()
            end
            
        end
    
    -- If input == "PRESS_DOWN" and bread in toaster, activate toaster
    elseif input == "PRESS_DOWN" then
        if not self.toaster.toasted and self.toaster.bread > 0 then
            self.toaster:toast_bread()
        end
    end
end


function GameScene:open_orders_menu()
    self.play_state = PLAYSTATES.ORDERSMENU
    self.in_orders_menu = true
    self.highlighted_order = 1
    if self.orders and #self.orders > 0 then
        self.orders[1]:highlight()
    end
end


function GameScene:highlight_order(direction)
    if direction == 1 then
        if #self.orders > self.highlighted_order then
            self.orders[self.highlighted_order]:unhighlight()
            self.highlighted_order = self.highlighted_order + 1
            self.orders[self.highlighted_order]:highlight()
        end
    elseif direction == -1 then
        if self.highlighted_order > 1 then
            self.orders[self.highlighted_order]:unhighlight()
            self.highlighted_order = self.highlighted_order - 1
            self.orders[self.highlighted_order]:highlight()
        end
    end
end


function GameScene:close_orders_menu()
    if self.player.indoors then
        self.play_state = PLAYSTATES.KITCHEN
    else
        self.play_state = PLAYSTATES.OUTSIDE
    end

    self.in_orders_menu = false
    if self.orders and #self.orders > 0 then
        self.orders[self.highlighted_order]:unhighlight()
    end
end



function GameScene:setup_events()
    self.engine.event_manager:on(self.engine.event_manager.events["PRESS_LEFT"], self, function()
        if self.play_state == PLAYSTATES.FRIDGE then
            self.fridge:select_nearest(-1, 0)
        end
    end)

    self.engine.event_manager:on(self.engine.event_manager.events["PRESS_RIGHT"], self, function()
        if self.play_state == PLAYSTATES.FRIDGE then
            self.fridge:select_nearest(1, 0)
        end
    end)

    self.engine.event_manager:on(self.engine.event_manager.events["HOLD_LEFT"], self, function()
        if self.play_state == PLAYSTATES.KITCHEN or self.play_state == PLAYSTATES.OUTSIDE then
            self.player:run(-1)
        end
    end)

    self.engine.event_manager:on(self.engine.event_manager.events["HOLD_RIGHT"], self, function()
        if self.play_state == PLAYSTATES.KITCHEN or self.play_state == PLAYSTATES.OUTSIDE then
            self.player:run(1)
        end
    end)

    self.engine.event_manager:on(self.engine.event_manager.events["PRESS_UP"], self, function()
        if self.play_state == PLAYSTATES.KITCHEN then
            self:toggle_house()
        elseif self.play_state == PLAYSTATES.OUTSIDE then
            self:toggle_house()
        elseif self.play_state == PLAYSTATES.ORDERSMENU then
            self:highlight_order(-1)
        elseif self.play_state == PLAYSTATES.FRIDGE then
            self.fridge:select_nearest(0, -1)
        end
    end)

    self.engine.event_manager:on(self.engine.event_manager.events["PRESS_DOWN"], self, function()
        if self.play_state == PLAYSTATES.ORDERSMENU then
            self:highlight_order(1)
        elseif self.play_state == PLAYSTATES.FRIDGE then
            self.fridge:select_nearest(0, 1)
        elseif self.play_state == PLAYSTATES.KITCHEN then
            self:use_toaster("PRESS_DOWN")
        end
    end)

    self.engine.event_manager:on(self.engine.event_manager.events["INTERACT"], self, function()
        if self.play_state == PLAYSTATES.FRIDGE then
            self:take_from_fridge()
        elseif self.play_state == PLAYSTATES.KITCHEN then
            self:open_fridge()
            self:use_board()
            self:use_toaster("INTERACT")
        elseif self.play_state == PLAYSTATES.OUTSIDE then
            if self.toastbox.hovered and self.player.carrying then
                if self.player.carrying.is_toast then
                    self.toastbox:post(self.player.carrying, self.orders)
                end
            end
        end
        if self.play_state == PLAYSTATES.ORDERSMENU then
            if self.highlighted_order then
                self.orders[self.highlighted_order]:open()
            end
        end
    end)

    self.engine.event_manager:on(self.engine.event_manager.events["GOBACK"], self, function()
        if self.play_state == PLAYSTATES.FRIDGE then
            if self.fridge.open then
                self:close_fridge()
            end
        elseif self.play_state == PLAYSTATES.ORDERSMENU then
            if self.player.carrying then
                self.player:drop()
            else
                self:close_orders_menu()
            end
        elseif self.play_state == PLAYSTATES.KITCHEN or self.play_state == PLAYSTATES.OUTSIDE then
            if self.player.carrying then
                self.player:drop()
            else
                self:open_orders_menu()
            end
        end
    end)
    
    self.engine.event_manager:on(self.engine.event_manager.events["ADD_ORDER"], self, function()
        self:add_order()
    end)
end


function GameScene:setup_keybinds()
    self.engine:create_keybind(self, "a", "HOLD_LEFT")
    self.engine:create_keybind(self, "d", "HOLD_RIGHT")
    self.engine:create_keybind(self, "w", "PRESS_UP", "press")
    self.engine:create_keybind(self, "s", "PRESS_DOWN", "press")
    self.engine:create_keybind(self, "a", "PRESS_LEFT", "press")
    self.engine:create_keybind(self, "d", "PRESS_RIGHT", "press")
    self.engine:create_keybind(self, "e", "INTERACT", "press")
    self.engine:create_keybind(self, "q", "GOBACK", "press")
    self.engine:create_keybind(self, "1", "ADD_ORDER", "press")
    self.engine:create_keybind(self, "2", "FINISH_ORDER", "press")
end


function GameScene:update(dt, mx, my, md, mp)

    self.engine:move_camera(CAMERA.x, CAMERA.y)
    self.engine:zoom_camera(CAMERA.zoom)

    -- Limit player movement on x axis
    local x_min = X_MIN
    local x_max = X_MAX
    if self.player.indoors then
        x_min = X_MIN_INDOOR
        x_max = X_MAX_INDOOR
    end
    if self.player.x < x_min then
        self.player.x = x_min
    elseif self.player.x > x_max then
        self.player.x = x_max
    end

    -- Position fridge HUD elements
    local fridge_hud_elements = {
        menu_right = {name = "menu_right", x_offset = -4},
        header_fridge = {name = "header_fridge", x_offset = 0},
        hud_fridge = {name = "hud_fridge", x_offset = 0},
    }

    for _, values in pairs(fridge_hud_elements) do
        local hud_element = self.engine.render_manager.draw_objects[values.name]
        if hud_element then
            hud_element.x = self.fridge_x + values.x_offset
        end
    end

    for _, item in pairs(self.fridge.items) do
        item.ingredient.x = self.fridge_x + item.x_offset
        item.ingredient.y = item.y
    end

    self.engine.render_manager.text_objects["text_fridge"].x = self.fridge_x
    -- self.engine.render_manager.text_objects["text_fridge_shadow"].x = self.fridge_x+1
    
    if self.fridge.selected_item and self.fridge.open then
        local values = self.fridge.items[self.fridge.selected_item]
        if values then
            self.engine:add_sprite("fridge_selection_outline", values.ingredient.id, "1_outline", self.fridge_x + values.x_offset, values.y, 1, 0, 1255)
            self.engine:add_sprite("bubble", "bubble", "text_" .. values.text_length, self.fridge_x + values.x_offset - 0.5, values.y - 11.5, 1, 0, 1265)
            self.engine:add_text("bubble_text", values.alias, self.fonts["curtel"], Colours.BLACK,  self.fridge_x + values.x_offset, values.y - 13.25, 0.75, 0, 1300, "centre")
        end
    elseif not self.fridge.open then
        self.engine.render_manager:remove_sprite("fridge_selection_outline")
        self.engine.render_manager.draw_objects["bubble"] = nil
        self.engine.render_manager.text_objects["bubble_text"] = nil
    end

    -- Update fridge hovering
    self.fridge.hovered = self:hover_entity(self.player.interact_x, FRIDGE_X, FRIDGE_TOLERANCE)
    if self.fridge.hovered and not self.fridge.open and self.player.indoors and not self.engine:check_sprite("fridge_outline") then
        self.engine:add_sprite("fridge_outline", "fridge", "outline", FRIDGE_X, 99.5, 1, 0, 21)
    elseif not self.fridge.hovered or self.fridge.open then
        self.engine:remove_sprite("fridge_outline")
    end

    -- Update door hovering
    self.door_hovered = self:hover_entity(self.player.interact_x, DOOR_X, DOOR_TOLERANCE)
    if self.door_hovered and not self.player.indoors and not self.engine:check_sprite("door_outline") then
        self.engine:add_sprite("door_outline", "door_outline", "door_outline", DOOR_X, 99, 1, 0, 41)
    elseif not self.door_hovered or self.player.indoors then
        self.engine:remove_sprite("door_outline")
    end

    -- Update oven hovering
    self.oven.hovered = self:hover_entity(self.player.interact_x, OVEN_X, OVEN_TOLERANCE)
    if self.oven.hovered and self.player.indoors and not self.engine:check_sprite("oven_outline") then
        self.engine:add_sprite("oven_outline", "oven", "outline", OVEN_X, 104.5, 1, 0, 21)
    elseif not self.oven.hovered then
        self.engine:remove_sprite("oven_outline")
    end

    -- Update board hovering
    self.board.hovered = self:hover_entity(self.player.interact_x, BOARD_X, BOARD_TOLERANCE)
    if self.board.hovered and self.player.indoors and not self.engine:check_sprite("board_outline") then
        self.engine:add_sprite("board_outline", "board", "outline", BOARD_X, 101.5, 1, 0, 21)
    elseif not self.board.hovered then
        self.engine:remove_sprite("board_outline")
    end

    -- Update toaster hovering
    self.toaster.hovered = self:hover_entity(self.player.interact_x, TOASTER_X, TOASTER_TOLERANCE)
    if self.toaster.hovered and self.player.indoors and not self.engine:check_sprite("toaster_outline") then
        self.toaster:hover()
    elseif not self.toaster.hovered then
        self.toaster:unhover()
    end
    
    -- Update toast box hovering
    self.toastbox.hovered = self:hover_entity(self.player.interact_x, TOASTBOX_X, TOASTBOX_TOLERANCE)
    if self.toastbox.hovered and not self.player.indoors and not self.engine:check_sprite("toastbox_outline") then
        self.engine:add_sprite("toastbox_outline", "toastbox_outline", "outline", TOASTBOX_X, 101.5, 1, 0, 26)
    elseif not self.toastbox.hovered then
        self.engine:remove_sprite("toastbox_outline")
    end

end


function GameScene:hover_entity(interact_x, x, tolerance)
    return interact_x >= (x - tolerance) and interact_x < (x + tolerance)
end


return GameScene