local M = {} -- Module table


function M.createParticleSystem()
    local ok, particleImage = pcall(function()
        return love.graphics.newImage("assets/twirl.png")
    end)
    
    if not ok then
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
    ps:setSizes(0.3)
    ps:setColors(
        209/255, 97/255, 163/255, 1,  -- Start color (pink)
        1, 1, 1, 0                     -- End color (white)
    )
    
    return ps
end

return M