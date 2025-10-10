-- dice.lua
Dice = Object:extend()
points = {
    ["1"] = 100,
    ["5"] = 50,
    ["1,1,1,"] = 1000,
    ["2,2,2"] = 200,
    ["3,3,3"] = 300,
    ["4,4,4"] = 400,
    ["5,5,5"] = 500,
    ["6,6,6"] = 600,
    ["1,1,1,1"] = 2000,
    ["2,2,2,2"] = 400,
    ["3,3,3,3"] = 600,
    ["4,4,4,4"] = 800,
    ["5,5,5,5"] = 1000,
    ["6,6,6,6"] = 1200,
    ["1,1,1,1,1"] = 4000,
    ["2,2,2,2,2"] = 800,
    ["3,3,3,3,3"] = 1200,
    ["4,4,4,4,4"] = 1600,
    ["5,5,5,5,5"] = 2000,
    ["6,6,6,6,6"] = 2400,
    ["1,1,1,1,1,1"] = 8000,
    ["2,2,2,2,2,2"] = 1600,
    ["3,3,3,3,3,3"] = 2400,
    ["4,4,4,4,4,4"] = 3200,
    ["5,5,5,5,5,5"] = 4000,
    ["6,6,6,6,6,6"] = 4800,
    ["1,2,3,4,5,6"] = 1500,
    ["1,2,3,4,5"] = 500,
    ["2,3,4,5,6"] = 750
}


function Dice:new(sides)
  self.width  = 85
  self.height = 85
  self.sides  = sides or 6
  self.range  = {1,2,3,4,5,6}  -- could also generate 1..self.sides
  self.value = love.math.random(1, self.sides)
  self.held = false
  self.state = "free" --can be free, locked, or held
end

function Dice:roll()
  if self.state == "locked" then
      return self.value -- Do not change value if held
  end
  local side_index = love.math.random(1, self.sides)
  self.value = self.range[side_index]
  return self.value
end

held_dice = {}

function Dice:keep(die)
    -- Toggle held state
    if die.held then
        -- Unhold the die
        die.held = false
        -- Remove from held_dice list
        for i, val in ipairs(held_dice) do
            if val == die.value then
                table.remove(held_dice, i)
                break
            end
        end
    else
        -- Hold the die
        die.held = true
        table.insert(held_dice, die.value)
    end
    
    return held_dice
end

function Dice:reset()
  self.value = love.math.random(1, self.sides)
end



return Dice

