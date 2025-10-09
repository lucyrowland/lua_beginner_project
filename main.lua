local ButtonManager = require("lib/button")
roll_time = 0.8
particle_time = roll_time - 0.07




function createParticleSystem()
    local ok, particleImage = pcall(function()
        return love.graphics.newImage("assets/twirl.png")
    end)
    
    if not ok then
        addDebugMessage("Failed to load particle image!")
        -- Use a fallback 1x1 white pixel if image fails to load
        local data = love.image.newImageData(1, 1)
        data:setPixel(0, 0, 1, 1, 1, 1)
        particleImage = love.graphics.newImage(data)
    end
    local ps = love.graphics.newParticleSystem(particleImage, 100) -- Reduced buffer size
    
    -- Configure the particle system with more modest settings
    ps:setEmissionRate(0) -- Emit particles continuously
    ps:setParticleLifetime(particle_time) -- Shorter lifetime
    ps:setSpin(4*math.pi, 4*math.pi)
    ps:setSizes(0.2)
    ps:setColors(
        1,1,0,1, --yellow
        1,1,1,1, --red
        1,1,0,0 --yellow
    )
    
    return ps
end

function love.load()

    love.graphics.setLineWidth(5)

    tick = require("lib/tick")
    Object = require("lib/classic")
    Dice = require("dice")

    -- Debug messages list
    debug_messages = {}
    
    -- Get screen dimensions
    screen_width = love.graphics.getWidth()
    screen_height = love.graphics.getHeight()

    font = love.graphics.newFont(20)
    love.graphics.setFont(font)


    roll_button = ButtonManager.new("  Xs  Roll Dice", screen_width/2 - 100, screen_height - 100, 100, 50)
    print("Created roll button at:", roll_button.x, roll_button.y) -- Debug print


    -- Initialize dice and their particle systems
    Dice_list = {}
    particle_systems = {}
    local n_dice = 6

    local die_spacing = screen_width / (n_dice+1)

    for i=1, n_dice do
        -- create a Dice instance using the callable class (classic's __call)
        local dice = Dice()
        local ps = createParticleSystem()
        
        table.insert(Dice_list, {
            obj = dice,                            -- keep reference to the object so we can call its methods
            x = i*die_spacing - dice.width/2,
            y = screen_height/2 - dice.height/2,
            width = dice.width,
            height = dice.height,
            value = dice.roll_value,
            flash_timer = 0                        -- Add flash timer
        })
        table.insert(particle_systems, ps)
    end

    roll_button.onClick = function()
        addDebugMessage("Button clicked at: " .. os.time())
        
        -- roll all dice and update their displayed values
        for i, d in ipairs(Dice_list) do
            -- ensure the object exists before calling its method
            if d.obj then
                d.value = d.obj:roll()
                d.flash_timer = roll_time  -- Set flash timer
                
                -- Clear any existing particles and emit new ones
                local ps = particle_systems[i]
                if ps then
                    addDebugMessage("Emitting particles for die " .. i)
                    ps:reset()
                    ps:start() -- Start the system
                    ps:emit(1) -- Smaller burst of particles
                    addDebugMessage("Die " .. i .. " position: " .. d.x .. "," .. d.y)
                end
            end
        end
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


function love.keypressed(key, scancode, isrepeat)
    -- Get current position index or default to 1
    local current_position_i = 1
    
    -- Find which position we're currently at
    for i, pos in ipairs(player_movements) do
        if math.abs(player_pos.x - pos.x) < 1 and math.abs(player_pos.y - pos.y) < 1 then
            current_position_i = i
            local next_position = inputs[key](current_position_i)
            player_movement(next_position)
            break
        end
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
    

    
    -- Update buttons
    ButtonManager.update(dt)
    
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

function love.mousepressed(x, y, button)
    addDebugMessage("Mouse pressed at: " .. x .. "," .. y)
    local clicked = ButtonManager.mousepressed(x, y, button)
    addDebugMessage("Button clicked: " .. tostring(clicked))
end

function love.mousereleased(x, y, button)
    addDebugMessage("Mouse released at: " .. x .. "," .. y)
    local released = ButtonManager.mousereleased(x, y, button)
    addDebugMessage("Button released: " .. tostring(released))
end

-- Function to add debug messages that will show on screen
function addDebugMessage(message)
    table.insert(debug_messages, 1, message)
    if #debug_messages > 5 then -- Keep only last 5 messages
        table.remove(debug_messages, 6)
    end
end


function love.draw()

    
    love.graphics.print("loose games", 500, 100)
    love.graphics.rectangle("line", player_pos.x, player_pos.y, player_pos.width, player_pos.height)

    local yellow = {1, 0.906, 0.408}
    text_colour = {0,0,0}
    die_border_colour = {1,1,1}

    -- Draw dice first
    for _,die in ipairs(Dice_list) do 
        if die.flash_timer > 0 then
            -- Flash red when timer is active
            love.graphics.setColor(0, 0, 0)  -- Bright red
            text_colour = {0,0,0}
            die_border_colour = {0,0,0}
        else
            love.graphics.setColor(yellow)  -- Normal yellow
        end
        love.graphics.rectangle("fill", die.x, die.y, die.width, die.height)
        love.graphics.setColor(die_border_colour) -- die border
        love.graphics.rectangle("line", die.x, die.y, die.width, die.height)
    
        local text = tostring(die.value)
        local textWidth = font:getWidth(text)
        local textHeight = font:getHeight(text)
        local textX = die.x + (die.width - textWidth) / 2
        local textY = die.y + (die.height - textHeight) / 2

        love.graphics.setColor(text_colour) -- Set text colour
        love.graphics.print(text, textX, textY)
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
    ButtonManager.draw()

    -- Draw debug messages at the very top
    for i, message in ipairs(debug_messages) do
        love.graphics.print(message, 10, 10 + (i-1) * 20)
    end

end