require("board")
require("card")
require("player")
local Sound = require("sound")

io.stdout:setvbuf('no')
math.randomseed(os.time())
-- Configs ----------------------------------------
VICTORY_POINTS = 20 

-- Game Globals ----------------------------------
game_state = {
    winner = nil,
    round = nil
}

UI = {
    sounds = {}
}

-- Track button hover state for sound effects
local prev_end_turn_hovered = false
local prev_restart_hovered = false

-- Button configs ---------------------------------
local end_turn_button = {
    x = 600,
    y = 500,
    width = 120,
    height = 40,
    text = "End Turn",
    font = nil,
    hovered = false
}

-- Restart button configuration
local restart_button = {
    x = 350,
    y = 350,
    width = 150,
    height = 50,
    text = "Restart Game",
    font = nil,
    hovered = false
}

---- Helper Functions -----------------------------
function is_point_in_button(x, y, button)
    return x >= button.x and x <= button.x + button.width and
           y >= button.y and y <= button.y + button.height
end

---- Loading --------------------------------------
function love.load()
    -- Configs vro
    love.window.setTitle("Card Wars")
    love.graphics.setDefaultFilter("nearest", "nearest")
    love.graphics.setBackgroundColor(184/255, 38/255, 28/255)
    reveal_timer = 0
    
    -- Fonts
    end_turn_button.font = love.graphics.newFont(16)
    restart_button.font = love.graphics.newFont(18)
    font_new = love.graphics.newFont(10)
    
    -- Load sounds
    UI.sounds = Sound.load_sounds()
    
    initialize_game()
end

-- Function to initialize/reset the game
function initialize_game()
    board = Board:constructor()
    board:initialize()
    board:update_position()
    board.state = "staging"
    game_state.round = 0
    game_state.winner = nil
end

-- Main Game Loop ---------------------------------
function love.update(dt)

    -- Update button hover states
    local mx, my = love.mouse.getPosition()
    local current_end_turn_hovered = is_point_in_button(mx, my, end_turn_button)
    local current_restart_hovered = is_point_in_button(mx, my, restart_button)
    
    -- Play hover sound when mouse enters button area
    if board.state == "staging" and current_end_turn_hovered and not prev_end_turn_hovered then
        Sound.play_sound(UI.sounds.button_hover)
    end
    
    if board.state == "win" and current_restart_hovered and not prev_restart_hovered then
        Sound.play_sound(UI.sounds.button_hover)
    end
    
    end_turn_button.hovered = current_end_turn_hovered
    restart_button.hovered = current_restart_hovered
    
    prev_end_turn_hovered = current_end_turn_hovered
    prev_restart_hovered = current_restart_hovered
    
    -- Check for win condition
    if board.state ~= "win" then
        check_win_condition()
    end
    
    if board.state == "staging" then
        board:staging(game_state.round)
    elseif board.state == "opponent_turn" then
        board:opponent_turn()
    elseif board.state == "reveal" then 
        reveal_timer = reveal_timer + dt   -- we add the time passed since the last update, probably a very small number like 0.01
            if reveal_timer >= 1 then
                reveal_timer = reveal_timer - 1   -- reduce our timer by a second, but don't discard the change... what if our framerate is 2/3 of a second?
                result = board:reveal()
                if result == "done" then 
                    board.state = "endturn"
                    board:endturn()
                    game_state.round = game_state.round + 1
                end
            end
    elseif board.state == "win" then
        -- Win state - waiting for restart
    end
end

-- Function to check win condition
function check_win_condition()
    local prev_winner = game_state.winner
    if board.players[1].score >= VICTORY_POINTS then
        game_state.winner = "Player"
        board.state = "win"
    elseif board.players[2].score >= VICTORY_POINTS then
        game_state.winner = "Opponent"
        board.state = "win"
    end
    
    -- Play victory sound when someone wins
    if game_state.winner and not prev_winner then
        Sound.play_sound(UI.sounds.win)
    end
end

-- Graphics----------------------------------------
function love.draw()
    if board.state == "win" then
        draw_win_screen()
    else
        draw_game_screen()
    end
end

-- Draw the main game screen
function draw_game_screen()
    love.graphics.setColor(1,1,1)
    love.graphics.print("Stage " .. board.state, 10, 6)
    love.graphics.print("Player score: " .. board.players[1].score, 10, 500)
    love.graphics.print("Opponents score: " .. board.players[2].score, 10, 515)
    love.graphics.print("Round: " .. game_state.round, 10, 530)
    love.graphics.print("Player mana: " .. board.players[1].mana, 10, 545)
    love.graphics.print("When stage is End Round-- press SPACE to enter staging", 10, 575)
    
    board.players[1].hand:draw()
    board.players[2].hand:draw()
    board.players[1].discard_pile:draw()
    board.players[2].discard_pile:draw()
    board.dek:draw()
    board.dek2:draw()
    for i=1, 3 do
        board.players[1].locations[i]:draw()
        board.players[2].locations[i]:draw()
    end
    
    -- Draw the End Turn button (only during staging state)
    if board.state == "staging" then
        draw_button(end_turn_button)
    end

    if grabber.dragging then
         love.graphics.setColor(1, 1, 1, 1) -- White for other text
        love.graphics.print(grabber.active_card.text, 10, 560)
    end

end

-- Draw the win screen
function draw_win_screen()
    -- Draw semi-transparent overlay
    love.graphics.setColor(0, 0, 0, 0.8)
    love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
    
    -- Draw win message
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(restart_button.font)
    local win_text = game_state.winner .. " Wins!"
    local final_score_text = "Final Score - Player: " .. board.players[1].score .. "  Opponent: " .. board.players[2].score
    local rounds_text = "Game lasted " .. game_state.round .. " rounds"
    
    -- Center the text
    local win_text_width = restart_button.font:getWidth(win_text)
    local score_text_width = restart_button.font:getWidth(final_score_text)
    local rounds_text_width = restart_button.font:getWidth(rounds_text)
    
    local screen_width = love.graphics.getWidth()
    
    -- Draw win message
    love.graphics.setColor(1, 1, 0, 1) -- Yellow for win text
    love.graphics.print(win_text, (screen_width - win_text_width) / 2, 200)
    
    -- Draw score
    love.graphics.setColor(1, 1, 1, 1) -- White for other text
    love.graphics.print(final_score_text, (screen_width - score_text_width) / 2, 250)
    love.graphics.print(rounds_text, (screen_width - rounds_text_width) / 2, 280)
    
    -- Draw restart button
    draw_button(restart_button)
end

-- Button drawing function
function draw_button(button)
    -- Set button color based on hover state
    if button.hovered then
        love.graphics.setColor(0.8, 0.8, 1, 1) -- Light blue when hovered
    else
        love.graphics.setColor(0.6, 0.6, 0.9, 1) -- Default blue
    end
    
    -- Draw button background
    love.graphics.rectangle("fill", button.x, button.y, button.width, button.height)
    
    -- Draw button border
    love.graphics.setColor(0.2, 0.2, 0.3, 1)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", button.x, button.y, button.width, button.height)
    
    -- Draw button text
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(button.font)
    local text_width = button.font:getWidth(button.text)
    local text_height = button.font:getHeight()
    local text_x = button.x + (button.width - text_width) / 2
    local text_y = button.y + (button.height - text_height) / 2
    love.graphics.print(button.text, text_x, text_y)
end

--Mouse Events-------------------------------------
-- Grabber table
grabber = {
    dragging = false,
    active_card = nil,
    location = nil,
    card_index = nil
}

-- Attempt picking up card
function love.mousepressed(x, y, button)
    if button == 1 then -- left click
        -- Check if restart button was clicked during win state
        if board.state == "win" and is_point_in_button(x, y, restart_button) then
            Sound.play_sound(UI.sounds.button_click)
            initialize_game()
            return
        end
        
        -- Check if End Turn button was clicked during staging
        if board.state == "staging" and is_point_in_button(x, y, end_turn_button) then
            Sound.play_sound(UI.sounds.button_click)
            board.state = 'opponent_turn'
            return
        end
        
        -- Original card dragging logic
        if board.state == "staging" then
            -- Find card that is clicked
            local card, card_index = board.players[1].hand:find_card(x, y)
            -- If card was clicked
            if card ~= nil then
            -- If card was clicked then start dragging
                grabber.active_card = card
                grabber.card_index = card_index
                grabber.dragging = true
                -- Set offset of activecard
                grabber.active_card:set_offset(x,y)
                -- Play card pickup sound
                Sound.play_sound(UI.sounds.card_pickup)
            end
        end
    end
end

-- Dragging card
function love.mousemoved(x,y,dx,dy)
    if grabber.dragging then
        grabber.active_card:drag_move(x,y)
    end
end

-- Attempt releasing card
function love.mousereleased(x, y, button)
    if button == 1 and board.state == "staging" then -- left click
        -- If had valid card selected check destination and move
        if grabber.active_card ~= nil then 
            local move_successful = check_move(grabber)
            -- Play appropriate sound based on move success
            if move_successful then
                Sound.play_sound(UI.sounds.card_place)
            else
                Sound.play_sound(UI.sounds.card_error)
            end
        end
        -- Refresh display of cards
        board:update_position()
        board:staging_display()

        -- Reset selector
        grabber.dragging = false
        grabber.active_card = nil
        grabber.card_index = nil
    end
end

-- Keep spacebar as backup, but main interaction is now the button
function love.keypressed(key)
    if key == "space" and board.state == 'staging' 
    then board.state ='opponent_turn'
    elseif key == "space" and board.state == 'endround' 
    then board.state = 'staging'
    elseif key == "r" and board.state == 'win'
    then initialize_game() -- keyboard shortcut for restart
    end
end

function check_move(grabber)
    local moving_buffer = {}
    for i=1, LOCATIONS do
        bounds = board.players[1].locations[i]:get_cap()
        if bounds:isOverlapping(grabber.active_card) then
            if #board.players[1].locations[i].card_stack >= 4 then
                return false
            end
            if not card_rules(grabber.active_card, grabber.card_index) then 
                return false
            else
                board.players[1].hand:remove(grabber.card_index,"single")
                board.players[1].locations[i]:insert(grabber.active_card)
                table.insert(board.player_order_buffer, grabber.active_card) 
                grabber.active_card.location = i
                return true
            end
        end
            -- Not in correct area
    end
    return false
end

function card_rules()
    if grabber.active_card.cost > board.players[1].mana then 
        return false
    elseif  board.players[1].mana >= grabber.active_card.cost then
        board.players[1].mana = board.players[1].mana - grabber.active_card.cost
        return true
    end
end