-- Game State Variables
local score = 0
local doublePointsActive = false
local doublePointsTimer = 0
local doublePointsDuration = 10 -- Duration of power-up in seconds

local pumpkins = {} -- Table to hold all falling pumpkin items
local powerup = nil -- Holds the power-up item
local powerupSpawned = false

-- Game object configuration
local pumpkinImage
local powerupImage
local pumpkinSpeed = 100 -- Pixels per second
local pumpkinSpawnInterval = 1 -- Seconds between spawns
local nextPumpkinSpawnTime = 0
local powerupSpawnInterval = 15 -- Seconds between power-up spawns
local nextPowerupSpawnTime = 0

-- Window size (adjust as needed)
local windowWidth = 800
local windowHeight = 600

-- A function to check for collisions between a point and a rectangle.
local function checkCollision(x, y, rectX, rectY, rectWidth, rectHeight)
    return x > rectX and x < rectX + rectWidth and y > rectY and y < rectY + rectHeight
end

-- LÖVE's main entry point for loading game assets.
function love.load()
    love.window.setMode(windowWidth, windowHeight)
    pumpkinImage = love.graphics.newImage("sprites/pumpkin.png")
    powerupImage = love.graphics.newImage("sprites/jack-o-lantern.png")
    love.graphics.setDefaultFilter("nearest", "nearest")
    nextPumpkinSpawnTime = love.timer.getTime() + pumpkinSpawnInterval
    nextPowerupSpawnTime = love.timer.getTime() + powerupSpawnInterval
end

-- LÖVE's main update function, called every frame.
function love.update(dt)
    -- Update the timer for double points
    if doublePointsActive then
        doublePointsTimer = doublePointsTimer - dt
        if doublePointsTimer <= 0 then
            doublePointsActive = false
            print("Double points expired.")
        end
    end

    -- Spawn new pumpkins
    if love.timer.getTime() >= nextPumpkinSpawnTime then
        table.insert(pumpkins, {
            x = math.random(0, windowWidth - pumpkinImage:getWidth()),
            y = -pumpkinImage:getHeight(), -- Start off-screen at the top
            speed = pumpkinSpeed
        })
        nextPumpkinSpawnTime = love.timer.getTime() + pumpkinSpawnInterval
    end

    -- Spawn a power-up
    if not powerupSpawned and love.timer.getTime() >= nextPowerupSpawnTime then
        powerup = {
            x = math.random(0, windowWidth - powerupImage:getWidth()),
            y = math.random(0, windowHeight - powerupImage:getHeight())
        }
        powerupSpawned = true
        nextPowerupSpawnTime = love.timer.getTime() + powerupSpawnInterval
    end

    -- Update pumpkin positions and remove if off-screen
    for i = #pumpkins, 1, -1 do
        pumpkins[i].y = pumpkins[i].y + pumpkins[i].speed * dt
        if pumpkins[i].y > windowHeight then
            table.remove(pumpkins, i)
        end
    end
end

-- LÖVE's main drawing function, called every frame.
function love.draw()
    love.graphics.setBackgroundColor(0.2, 0.4, 0.6) -- A nice sky-blue color

    -- Draw all pumpkins
    for _, pumpkin in ipairs(pumpkins) do
        love.graphics.draw(pumpkinImage, pumpkin.x, pumpkin.y)
    end

    -- Draw power-up if it exists
    if powerup then
        love.graphics.draw(powerupImage, powerup.x, powerup.y)
    end

    -- Draw the score and power-up status on the screen
    love.graphics.setColor(1, 1, 1) -- Set color to white for text
    love.graphics.print("Score: " .. score, 10, 10)
    if doublePointsActive then
        local timerText = string.format("DOUBLE POINTS: %.1f", doublePointsTimer)
        love.graphics.print(timerText, 10, 30)
    end
end

-- Function to handle mouse clicks.
function love.mousepressed(x, y, button)
    if button == 1 then -- Left mouse button
        -- Check if power-up was clicked
        if powerup and checkCollision(x, y, powerup.x, powerup.y, powerupImage:getWidth(), powerupImage:getHeight()) then
            powerup = nil
            powerupSpawned = false
            doublePointsActive = true
            doublePointsTimer = doublePointsDuration
            print("Power-up collected! Double points activated.")
            return -- Exit to prevent clicking on a pumpkin at the same time
        end

        -- Check if a pumpkin was clicked
        for i = #pumpkins, 1, -1 do
            local pumpkin = pumpkins[i]
            if checkCollision(x, y, pumpkin.x, pumpkin.y, pumpkinImage:getWidth(), pumpkinImage:getHeight()) then
                table.remove(pumpkins, i)
                if doublePointsActive then
                    score = score + 2
                    print("Double score! Current score: " .. score)
                else
                    score = score + 1
                    print("Score: " .. score)
                end
                return -- Stop after clicking one pumpkin
            end
        end
    end
end