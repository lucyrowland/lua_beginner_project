function love.load()
    tick = require "tick"
    Object = require "classic"

    -- Get screen dimensions
    screen_width = love.graphics.getWidth()
    screen_height = love.graphics.getHeight()

    box_list = {}
    local n_box = 5
    local box_width = 50
    local box_height = 50

    local box_spacing = screen_width / (n_box+1)

    for i=1, n_box do 
        table.insert(box_list, {
            x = i*box_spacing - box_width/2,
            y = screen_height/2 - box_height/2,
            width = box_width,
            height = box_height
        })
    end


    shape = {x=100, y=50, width=200, height=150}
    speed = 300 

    inputs = {
        d = {1,0},
        a = {-1,0},
        s = {0,1},
        w = {0,-1},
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

function love.draw()
    love.graphics.print("loose games", 500, 100)
    love.graphics.rectangle("line", shape.x, shape.y, shape.width, shape.height)

    -- draw boxes for future dice
    for i,box in ipairs(box_list) do 
        love.graphics.rectangle("fill", box.x,box.y,box.width,box.height)
        print(box.x)
    end
end

