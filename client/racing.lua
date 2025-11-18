-- Racing Logic Client
local inRace = false
local currentRace = nil
local currentCheckpoint = 1
local raceCheckpoints = {}
local raceBlips = {}
local startTime = 0
local ghostMode = false

-- Create checkpoint blips and markers
local function createCheckpoints(checkpoints)
    for i, checkpoint in ipairs(checkpoints) do
        local blip = AddBlipForCoord(checkpoint.x, checkpoint.y, checkpoint.z)
        SetBlipSprite(blip, i == 1 and 1 or 0)
        SetBlipColour(blip, i == 1 and 5 or 3)
        SetBlipRoute(blip, i == 1)
        SetBlipRouteColour(blip, 5)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(i == #checkpoints and 'Finish' or 'Checkpoint ' .. i)
        EndTextCommandSetBlipName(blip)
        table.insert(raceBlips, blip)
    end
end

-- Clear all race blips
local function clearRaceBlips()
    for _, blip in ipairs(raceBlips) do
        RemoveBlip(blip)
    end
    raceBlips = {}
end

-- Start race countdown
RegisterNetEvent('racing:startCountdown', function(race)
    currentRace = race
    raceCheckpoints = race.checkpoints
    
    lib.notify({
        title = 'Race Starting',
        description = 'Get ready!',
        type = 'info'
    })
    
    -- Countdown
    for i = Config.RaceSettings.countdownTime, 1, -1 do
        Wait(1000)
        lib.notify({
            title = 'Race Start',
            description = tostring(i),
            type = 'info'
        })
    end
    
    -- GO!
    lib.notify({
        title = 'GO!',
        description = 'Race started!',
        type = 'success'
    })
    
    TriggerEvent('racing:raceStarted', race)
end)

-- Race started
RegisterNetEvent('racing:raceStarted', function(race)
    inRace = true
    currentRace = race
    currentCheckpoint = 1
    startTime = GetGameTimer()
    ghostMode = true
    
    -- Enable ghost mode for a few seconds
    SetLocalPlayerAsGhost(true)
    
    Citizen.SetTimeout(Config.RaceSettings.ghostTime, function()
        ghostMode = false
        SetLocalPlayerAsGhost(false)
        lib.notify({
            title = 'Ghost Mode',
            description = 'Disabled',
            type = 'info'
        })
    end)
    
    -- Create checkpoints
    createCheckpoints(race.checkpoints)
    
    -- Start checkpoint thread
    Citizen.CreateThread(function()
        while inRace do
            Wait(0)
            
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local checkpoint = raceCheckpoints[currentCheckpoint]
            
            if checkpoint then
                local dist = #(playerCoords - checkpoint)
                
                -- Draw checkpoint marker
                DrawMarker(
                    currentCheckpoint == #raceCheckpoints and 9 or 1,
                    checkpoint.x, checkpoint.y, checkpoint.z,
                    0.0, 0.0, 0.0,
                    0.0, 0.0, 0.0,
                    currentCheckpoint == #raceCheckpoints and 20.0 or 8.0,
                    currentCheckpoint == #raceCheckpoints and 20.0 or 8.0,
                    2.0,
                    currentCheckpoint == #raceCheckpoints and 0 or 255,
                    currentCheckpoint == #raceCheckpoints and 255 or 255,
                    0,
                    150,
                    false, false, 2, false, nil, nil, false
                )
                
                -- Check if player reached checkpoint
                if dist < (currentCheckpoint == #raceCheckpoints and Config.RaceSettings.finishLineRadius or Config.RaceSettings.checkpointRadius) then
                    if currentCheckpoint == #raceCheckpoints then
                        -- Finished race
                        local raceTime = GetGameTimer() - startTime
                        TriggerServerEvent('racing:finishRace', currentRace.id, raceTime)
                        TriggerEvent('racing:raceFinished', raceTime)
                    else
                        -- Next checkpoint
                        PlaySoundFrontend(-1, 'CHECKPOINT_NORMAL', 'HUD_MINI_GAME_SOUNDSET', true)
                        currentCheckpoint = currentCheckpoint + 1
                        
                        -- Update blip
                        if raceBlips[currentCheckpoint] then
                            SetBlipRoute(raceBlips[currentCheckpoint], true)
                            SetBlipRouteColour(raceBlips[currentCheckpoint], 5)
                        end
                    end
                end
            end
        end
    end)
end)

-- Race finished
RegisterNetEvent('racing:raceFinished', function(raceTime)
    inRace = false
    currentRace = nil
    currentCheckpoint = 1
    clearRaceBlips()
    
    local minutes = math.floor(raceTime / 60000)
    local seconds = math.floor((raceTime % 60000) / 1000)
    local milliseconds = raceTime % 1000
    
    lib.notify({
        title = 'Race Finished!',
        description = string.format('Time: %02d:%02d.%03d', minutes, seconds, milliseconds),
        type = 'success',
        duration = 10000
    })
end)

-- Race results
RegisterNetEvent('racing:raceResults', function(results)
    lib.notify({
        title = 'Race Results',
        description = 'Position: #' .. results.position .. ' | Won: $' .. results.payout,
        type = results.position == 1 and 'success' or 'info',
        duration = 15000
    })
end)

-- Race cancelled
RegisterNetEvent('racing:raceCancelled', function()
    inRace = false
    currentRace = nil
    currentCheckpoint = 1
    clearRaceBlips()
    
    lib.notify({
        title = 'Race Cancelled',
        description = 'The race has been cancelled',
        type = 'error'
    })
end)

-- Cleanup
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        clearRaceBlips()
        if ghostMode then
            SetLocalPlayerAsGhost(false)
        end
    end
end)
