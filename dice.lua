-- dice.lua
Dice = Object:extend()

function Dice:new(sides)
  self.width  = 50
  self.height = 50
  self.sides  = sides or 6
  self.range  = {1,2,3,4,5,6}  -- could also generate 1..self.sides
  self.roll_value = love.math.random(1, self.sides)
end

function Dice:roll()
  local side_index = love.math.random(1, self.sides)
  self.roll_value = self.range[side_index]
  return self.roll_value
end

return Dice
