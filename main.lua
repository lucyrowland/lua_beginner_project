RollTime = 0.8
ParticleTime = RollTime - 0.05
Bust = false
BustTime = 0
Rolled = false
local ColourInventory = require("colour_inventory")
function Contains(list, value)
    for _, v in ipairs(list) do
        if v == value then
            return true
        end
    end
    return false
end
function Filter(t, predicate)
    local result = {}
    for i, v in ipairs(t) do
        if predicate(v, i) then
            table.insert(result, v)
        end
    end
    return result
end



function love.load()

    -- Load the shader
    bg_shader = require("bg_shader")
    cloud_time = 0

    scoring_system = require("scoring")
    current_score = 0 


    tick = require("lib/tick")
    Object = require("lib/classic")
    Dice = require("dice")

    -- Debug messages list
    debug_messages = {}
    
    -- Get screen dimensions
    screen_width = love.graphics.getWidth()
    screen_height = love.graphics.getHeight()

    controls_font = love.graphics.newFont(14)
    text_font = love.graphics.newFont(20)  
    die_font = love.graphics.newFont(50)
    -- Load shader module once outside the loop
    local shader = require "dice_roll_shader"



    -- Initialize dice and their particle systems
    Dice_list = {}
    particle_systems = {}
    local n_dice = 6
    local die_spacing = screen_width / (n_dice+1)
    HeldDiceText = {0,0,0,0,0,0}
    

    for i=1, n_dice do
        -- create a Dice instance using the callable class (classic's __call)
        local dice = Dice()
        -- Create particle system from the already loaded shader module
        local ps = shader.createParticleSystem()
        
        table.insert(Dice_list, {
            obj = dice,                            -- keep reference to the object so we can call its methods
            x = i*die_spacing - dice.width/2,
            y = screen_height/2 - dice.height/2,
            width = dice.width,
            height = dice.height,
            value = dice.value,
            flash_timer = 0,
            held = false, 
            state = "free", -- can be free, locked, or held
            val = dice.value  -- store the current value for scoring purposes
        })
        table.insert(particle_systems, ps)
    end


    draw_objects = {
        loose_games_title = {x=500, y=100, text="loose games"}
    }
    player_movements = {
        {x=draw_objects.loose_games_title.x-10, y=draw_objects.loose_games_title.y-5, width=150, height=40},
        {x = Dice_list[1].x-10, y = Dice_list[1].y-10, width = Dice_list[1].width+20, height = Dice_list[1].height+20}, 
        {x = Dice_list[2].x-10, y = Dice_list[2].y-10, width = Dice_list[2].width+20, height = Dice_list[2].height+20},
        {x = Dice_list[3].x-10, y = Dice_list[3].y-10, width = Dice_list[3].width+20, height = Dice_list[3].height+20},
        {x = Dice_list[4].x-10, y = Dice_list[4].y-10, width = Dice_list[4].width+20, height = Dice_list[4].height+20},
        {x = Dice_list[5].x-10, y = Dice_list[5].y-10, width = Dice_list[5].width+20, height = Dice_list[5].height+20},  
        {x = Dice_list[6].x-10, y = Dice_list[6].y-10, width = Dice_list[6].width+20, height = Dice_list[6].height+20}
    }
    -- Initialize player position at first movement point
    player_pos = {
        x = player_movements[1].x,
        y = player_movements[1].y,
        width = player_movements[1].width,  
        height = player_movements[1].height,
        current_index = 1
    }
    speed = 500  -- Increased speed for snappier movement

    inputs = {
        d = function(i) return i < #player_movements and i + 1 or 1 end,  -- Move right or wrap to start
        a = function(i) return i > 1 and i - 1 or #player_movements end,  -- Move left or wrap to end
        s = function(i) if i == 1 then return 6 else return i end end,  -- Custom logic: if at 1, go to 7, else stay
        w = function(i) return 1 end   -- No vertical movement yet
    }
end

function findPosition(x, y)
    for i, pos in ipairs(player_movements) do
        -- Check if position matches
        if pos.x == x and pos.y == y then
            return i
        end
    end
    return nil  -- Return nil if no match found
end

function roll_and_reset(state)
    -- state can be "pass", "bust", or nil for normal roll

    function GameRoll(temp_Dice_list)
        RolledValues = {}
        for i, die in ipairs(temp_Dice_list) do
            if die.state == "free" then
                die.value = die.obj:roll()
                die.flash_timer = RollTime  -- Set flash timer
                table.insert(RolledValues, die.value)
                Rolled = true

                local ps = particle_systems[i]
                if ps then
                    ps:reset()
                    ps:start() -- Start the system
                    ps:emit(1) -- Smaller burst of particles
                end
            end
        end
    end


    scoring_system.add_scoreRound(Dice_list)

    Rolled = false
    
    
    if state == "pass" then
        scoring_system.add_scoreTotal()
        addDebugMessage("Player passed turn")
        for _, die in ipairs(Dice_list) do
            die.state = "free"
            die.held = false
        end
        scoring_system.new_round()
        GameRoll(Dice_list)
    else -- normal roll
        GameRoll(Dice_list)
    end

    for _, d in ipairs(Dice_list) do
        if d.state == "locked" then
            d.state = "empty"
        end
    end


    if not Rolled then
        scoring_system.add_scoreTotal()
        addDebugMessage("Round over: no dice to roll")
        scoring_system.new_round()
        return
    elseif not possible_score() then
        addDebugMessage("No scoring dice in roll: " .. table.concat(RolledValues, ","))
        Bust = true
        BustTime = 2
        -- Reset all dice to free state
        for _, die in ipairs(Dice_list) do
            die.state = "free"
            die.held = false
        end
        GameRoll(Dice_list)
        scoring_system.new_round()
    else
        addDebugMessage("Rolled: " .. table.concat(RolledValues, ","))
    end


end

function possible_score()
    local valid_roll = false
    if scoring_system.possible_score(Dice_list) > 0 then
        valid_roll = true
    elseif Contains(RolledValues, 1) or Contains(RolledValues, 5) then
        valid_roll = true
    end

    return valid_roll
end


function love.keypressed(key, scancode, isrepeat)
    -- Handle special keys first
    if key == "escape" then
        love.event.quit()
        return
    end
    
    if key == '`' then 
        love.event.quit('restart')
        return
    end
    
    -- Get current position
    local current_position_i = 1
    for i, pos in ipairs(player_movements) do
        if math.abs(player_pos.x - pos.x) < 1 and math.abs(player_pos.y - pos.y) < 1 then
            current_position_i = i
            break
        end
    end
    
    -- Handle interaction key
   
    if key == "e" then 
        if current_position_i > 1 and current_position_i < 8 then
            local die_index = current_position_i - 1
            local die = Dice_list[die_index]
            
            if die.state ~= "empty" then
                if die.held then
                    HeldDiceText[die_index] = 0
                    die.state = "free"
                    die.held = false
                    
                else
                    HeldDiceText[die_index] = die.value
                    die.state = 'held'
                    die.held = true
                end


                addDebugMessage("Held dice: " .. table.concat(HeldDiceText, ","))
                if scoring_system.sample_score(Dice_list) > 0 then
                    local potential_score = scoring_system.sample_score(Dice_list)
                    addDebugMessage("Potential score: " .. potential_score)
                end
            end
        end
        return  -- Important: exit after handling
    end


    if key == "r" then
        local scored_val = {}
        local dice_filtered = Filter(Dice_list, function(die) return die.state == "held" end)
        for _, die in ipairs(dice_filtered) do
            die.state = "locked"
            die.held = false
            table.insert(scored_val,die.val)
        end
        roll_and_reset()
        HeldDiceText = {0,0,0,0,0,0}
        debug_messages = {}
        return
    end

    if key == "p" then
        local scored_val_pass = {}
        local dice_filtered_pass = Filter(Dice_list, function(die) return die.state == "held" end)
        for _, die in ipairs(dice_filtered_pass) do
            die.state = "locked"
            die.held = false
            table.insert(scored_val_pass,die.val)
        end
        roll_and_reset("pass")
        HeldDiceText = {0,0,0,0,0,0}
        debug_messages = {}
        return  -- Important: exit after handling
    end
    if key == "x" then
        addDebugMessage("New game: resetting score and dice")
        scoring_system.new_game()
        HeldDiceText = {0,0,0,0,0,0}
        debug_messages = {}
        for _, die in ipairs(Dice_list) do
            die.state = "free"
            die.held = false
        end
        roll_and_reset()
        return  -- Important: exit after handling
    end
    
    -- Handle movement keys ONLY if it's a movement key
    if inputs[key] then
        local next_position = inputs[key](current_position_i)
        player_movement(next_position)
    end
end

function player_movement(next_position)
    -- Calculate next position using input function
    
    local target_x = player_movements[next_position].x
    local target_y = player_movements[next_position].y
    local dx = target_x - player_pos.x
    local dy = target_y - player_pos.y

    -- Move towards target at specified speed
    local dist = math.sqrt(dx * dx + dy * dy)
    if dist > 0 then
        player_pos.x = target_x
        player_pos.y = target_y
        player_pos.current_index = next_position
        player_pos.width = player_movements[next_position].width
        player_pos.height = player_movements[next_position].height        
    end
end

function love.update(dt)

    tick.update(dt)
    require("lib/lurker").update()
    cloud_time = cloud_time + dt


    if BustTime > 0 then
        BustTime = BustTime - dt
    end
    -- Update particle systems and flash timers
    for i, ps in ipairs(particle_systems) do
        local die = Dice_list[i]
        if die then
            -- Update flash timer
            if die.flash_timer > 0 then
                die.flash_timer = die.flash_timer - dt
            end
            
            -- Position particle system at the top center of the die
            local centerX = die.x + die.width/2
            local centerY = die.y + die.height/2
            ps:setPosition(centerX, centerY)
            ps:update(dt)
        end
    end

end

-- Function to add debug messages that will show on screen
function addDebugMessage(message)
    table.insert(debug_messages, 1, message)
    if #debug_messages > 5 then -- Keep only last 5 messages
        table.remove(debug_messages, 6)
    end
end

function convert_colours(r,g,b)
    return {r/255*1, g/255*1, b/255*1}  -- return normalized RGBA table 
end


function love.draw()

    
    -- Apply shader and draw the canvas
    love.graphics.setShader(bg_shader)
    bg_shader:send("time", cloud_time)
    bg_shader:send("resolution", {screen_width, screen_height})
    love.graphics.setLineWidth(3)
    love.graphics.rectangle("fill", 0, 0, screen_width, screen_height)
    love.graphics.setShader()  -- Reset shader

    love.graphics.setFont(text_font)
    love.graphics.print("loose games", 500, 100)
    love.graphics.print("Score: " .. tostring(scoring_system.get_score()), screen_width-150, screen_height-100)
    love.graphics.print("Round Score: " .. tostring(scoring_system.get_scoreRound()), screen_width/2-75, Dice_list[1].y-60)
    love.graphics.rectangle("line", player_pos.x, player_pos.y, player_pos.width, player_pos.height)

    local die_colour = ColourInventory.rgb_colour("white")
    local text_colour = ColourInventory.rgb_colour("orange")
    local die_border_colour = ColourInventory.rgb_colour("cream")
    local text_colour = ColourInventory.rgb_colour("purple_text")
    local die_border_colour = ColourInventory.rgb_colour("purple_border")
    local die_colour1 = ColourInventory.rgb_colour("cream_die")

    local die_colour = {die_colour1[1], die_colour1[2], die_colour1[3], 0.7}


    -- Draw dice first
    for _,die in ipairs(Dice_list) do
        if die.state ~= "empty" then
            local text_colour = ColourInventory.rgb_colour("purple_text")
            local die_border_colour = ColourInventory.rgb_colour("purple_border")
            local die_colour1 = ColourInventory.rgb_colour("cream_die")
            if die.flash_timer > 0 then
                -- Flash red when timer is active
                love.graphics.setColor(0, 0, 0, 0)  
                text_colour = {0,0,0, 0}
                die_border_colour = {0,0,0, 0}
            elseif die.held then
                love.graphics.setColor(0, 0, 0, 0)  
                text_colour = {1,1,1,0.7}
            else
                love.graphics.setColor(die_colour)  -- Normal colour
            end
            love.graphics.setLineWidth(10)
            love.graphics.rectangle("fill", die.x, die.y, die.width, die.height)
            love.graphics.setColor(die_border_colour) -- die border
            love.graphics.rectangle("line", die.x, die.y, die.width, die.height)

            love.graphics.setFont(die_font)
        
            local text = tostring(die.value)
            local textWidth = die_font:getWidth(text)
            local textHeight = die_font:getHeight(text)
            local textX = die.x + (die.width - textWidth) / 2
            local textY = die.y + (die.height - textHeight) / 2

            love.graphics.setColor(text_colour) -- Set text colour
            love.graphics.print(text, textX, textY)
        end
    end

    -- Draw particle systems with additive blending for extra brightness
    love.graphics.setBlendMode("add")
    love.graphics.setColor(1, 1, 1, 1)
    for _, ps in ipairs(particle_systems) do
        love.graphics.draw(ps)
    end
    love.graphics.setBlendMode("alpha") -- Reset blend mode

    -- Draw UI elements last
    love.graphics.setColor(1, 1, 1)
    -- Draw debug messages at the very top
    for i, message in ipairs(debug_messages) do
        love.graphics.setFont(text_font)
        love.graphics.print(message, 10, 10 + (i-1) * 20)
    end


    love.graphics.setFont(controls_font)
    love.graphics.print("Use WASD to move the selector", 50, screen_height - 30)
    love.graphics.print("Press E to hold/release a die", 50, screen_height - 90)
    love.graphics.print("Press R to lock in held dice and roll again", 50, screen_height - 150)
    love.graphics.print("Press P to lock in held dice and pass turn", 50, screen_height - 120)
    love.graphics.print("Press X to start a new game", 50, screen_height - 60)

    if BustTime > 0  then
        local bust_font = love.graphics.newFont(100)
        love.graphics.setColor(0, 0, 0, 0)
        text_colour = {0,0,0, 0}
        die_border_colour = {0,0,0, 0}
        love.graphics.setFont(bust_font)
        love.graphics.setColor(1, 0, 0)
        love.graphics.print("BUST!", screen_width/2 - 200, screen_height/2 + 100)
        love.graphics.setColor(1, 1, 1)  -- Reset color
        Bust = false
        love.graphics.setFont(text_font)
    end

end