local scores = {}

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

TheScore = 0

function scores.sample_score(held_dice_text_table)
    local vals = {}
    for i = 1, #held_dice_text_table do
        local v = held_dice_text_table[i]
        if v and v ~= 0 then
            vals[#vals + 1] = tostring(v)
        end
    end

    -- no held values -> no score
    if #vals == 0 then return 0 end

    local key = table.concat(vals, ",")   
    return points[key] or 0
end

function scores.add_score(locked_in_dice)
    local score_to_add = scores.sample_score(locked_in_dice)
    TheScore = TheScore + score_to_add
end

function scores.get_score()
    return TheScore
end
function scores.new_game()
    TheScore = 0
end

return scores