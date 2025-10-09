-- dice.lua
Dice = Object:extend()
points = {
    ["1"] = 100,
    ["5"] = 50,
    ["3x1"] = 1000,
    ["3x2"] = 200,
    ["3x3"] = 300,
    ["3x4"] = 400,
    ["3x5"] = 500,
    ["3x6"] = 600,
    ["4x1"] = 2000,
    ["4x2"] = 400,
    ["4x3"] = 600,
    ["4x4"] = 800,
    ["4x5"] = 1000,
    ["4x6"] = 1200,
    ["5x1"] = 4000,
    ["5x2"] = 800,
    ["5x3"] = 1200,
    ["5x4"] = 1600,
    ["5x5"] = 2000,
    ["5x6"] = 2400,
    ["6x1"] = 8000,
    ["6x2"] = 1600,
    ["6x3"] = 2400,
    ["6x4"] = 3200,
    ["6x5"] = 4000,
    ["6x6"] = 4800,
    ["straight"] = 1500,
    ["three_pairs"] = 1500,
    ["two_triplets"] = 2500,
    ["four_and_pair"] = 1500,
    ["six_of_a_kind"] = 3000,
}


function Dice:new(sides)
  self.width  = 85
  self.height = 85
  self.sides  = sides or 6
  self.range  = {1,2,3,4,5,6}  -- could also generate 1..self.sides
  self.value = love.math.random(1, self.sides)
  self.held = false
end

function Dice:roll()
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

