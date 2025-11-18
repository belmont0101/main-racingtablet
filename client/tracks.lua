-- Track generation and management
local generatedTracks = {}

-- Generate random track
local function generateRandomTrack(category)
    local trackTemplates = {
        street = {
            { area = 'downtown', center = vector3(0, 0, 30), radius = 500 },
            { area = 'vinewood', center = vector3(350, 200, 100), radius = 400 },
            { area = 'vespucci', center = vector3(-1200, -1500, 10), radius = 350 }
        },
        highway = {
            { area = 'great_ocean', center = vector3(-3000, 1000, 10), radius = 1000 },
            { area = 'senora', center = vector3(1500, 3500, 40), radius = 800 }
        },
        drift = {
            { area = 'industrial', center = vector3(800, -2000, 30), radius = 400 },
            { area = 'docks', center = vector3(-200, -2500, 15), radius = 350 }
        },
        offroad = {
            { area = 'chiliad', center = vector3(250, 5200, 700), radius = 600 },
            { area = 'grand_senora', center = vector3(2500, 3000, 50), radius = 700 }
        }
    }
    
    local templates = trackTemplates[category]
    if not templates then return nil end
    
    local template = templates[math.random(#templates)]
    local checkpoints = {}
    local numCheckpoints = math.random(5, 8)
    
    -- Generate checkpoints in a rough circle pattern
    for i = 1, numCheckpoints do
        local angle = (i / numCheckpoints) * math.pi * 2
        local distance = template.radius * (0.7 + math.random() * 0.3)
        local x = template.center.x + math.cos(angle) * distance
        local y = template.center.y + math.sin(angle) * distance
        local z = template.center.z + math.random(-20, 20)
        
        table.insert(checkpoints, vector3(x, y, z))
    end
    
    return {
        id = 'generated_' .. GetGameTimer(),
        name = template.area:gsub("_", " "):gsub("^%l", string.upper) .. ' Circuit',
        category = category,
        difficulty = 'Medium',
        laps = math.random(1, 3),
        checkpoints = checkpoints,
        generated = true
    }
end

-- Request random track
RegisterNetEvent('racing:receiveRandomTrack', function(track)
    if track then
        generatedTracks[track.id] = track
    end
end)

-- Export to get random track
function getRandomTrack(category)
    return generateRandomTrack(category)
end
