local scores = {}

points = {
    ["1"] = 100,
    ["5"] = 50,
    ["1,1,1"] = 1000,
    ["2,2,2"] = 200,
    ["3,3,3"] = 300,
    ["4,4,4"] = 400,
    ["5,5,5"] = 500,
    ["6,6,6,6"] = 600,
    ["1,1,1,1"] = 2000,
    ["2,2,2,2"] = 400,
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
    ["1,2,3,4,5"] = 500,
    ["2,3,4,5,6"] = 750,
    ["1,2,3,4,5,6"] = 1500,
}

function scores.get_score(dice_values)
    table.sort(dice_values)
    local key = table.concat(dice_values, ",")
    return points[key] or 0
end

function scores.add_score(current_score, locked_in_dice)
    local score = scores.get_score(locked_in_dice)
    return current_score + score
end

return scores