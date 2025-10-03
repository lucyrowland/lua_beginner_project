local ButtonManager = require "button"


function love.load()
    tick = require "tick"
    Object = require "classic"
    Dice = require "dice"

    -- Get screen dimensions
    screen_width = love.graphics.getWidth()
    screen_height = love.graphics.getHeight()

    font = love.graphics.newFont(20)
    love.graphics.setFont(font)


    roll_button = ButtonManager.new("Roll Dice", screen_width/2 - 50, screen_height - 100, 100, 50)


    Dice_list = {}
    local n_dice = 6

    local die_spacing = screen_width / (n_dice+1)

    for i=1, n_dice do
        -- create a Dice instance using the callable class (classic's __call)
        local dice = Dice()
        table.insert(Dice_list, {
            obj = dice,                            -- keep reference to the object so we can call its methods
            x = i*die_spacing - dice.width/2,
            y = screen_height/2 - dice.height/2,
            width = dice.width,
            height = dice.height,
            value = dice.roll_value
        })
    end

    roll_button.onClick = function()
        -- roll all dice and update their displayed values
        for _, d in ipairs(Dice_list) do
            -- ensure the object exists before calling its method
            if d.obj then
                d.value = d.obj:roll()
            end
        end
    end


    shape = {x=100, y=50, width=200, height=150}
    speed = 300

    inputs = {
        d = {1,0},
        a = {-1,0},
        s = {0,1},
        w = {0,-1}
    }
end

function wasd_move(x,y, new_movement, dt)

    new_x = new_movement[1]
    new_y = new_movement[2]
    
    vx = x + new_x 
    vy = y + new_y

    --check for diagonal movement and normalize the velocity
    local diag = math.sqrt(vx*vx + vy*vy)

    if diag > 0 then

        vx = vx/diag 
        vy = vy/diag

        shape.x = shape.x + vx * speed * dt
        shape.y = shape.y + vy * speed * dt
    end
end

function love.update(dt)
    tick.update(dt)

    local x = 0 
    local y = 0

    --- check if key from inputs is pressed, if it is then send to wasd_move to calculate direction
    for key, vec in pairs(inputs) do
        if love.keyboard.isDown(key) then
            wasd_move(x, y, vec, dt)
        end
    end

end

function love.mousepressed(x, y, button)
    ButtonManager.mousepressed(x, y, button)
end
function love.mousereleased(x, y, button)
    ButtonManager.mousereleased(x, y, button)
end

function love.draw()
    love.graphics.print("loose games", 500, 100)
    love.graphics.rectangle("line", shape.x, shape.y, shape.width, shape.height)

    -- draw boxes for future dice
    for _,die in ipairs(Dice_list) do 
        love.graphics.setColor(0.2, 0.2, 0.2)                        -- die body
        love.graphics.rectangle("fill", die.x, die.y, die.width, die.height)
        love.graphics.setColor(1, 1, 1)                              -- die border
        love.graphics.rectangle("line", die.x, die.y, die.width, die.height)
    
        local text = tostring(die.value)
        local textWidth = font:getWidth(text)
        local textHeight = font:getHeight()
        local textX = die.x + (die.width - textWidth) / 2
        local textY = die.y + (die.height - textHeight) / 2

        love.graphics.setColor(1, 0, 0) -- Red color
        love.graphics.print(text, textX, textY)
    end
    love.graphics.setColor(1, 1, 1) -- Reset color to white
    ButtonManager.draw()

end

