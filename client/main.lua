-- Racing Tablet Client
local tabletOpen = false
local inRace = false
local currentRace = nil
local currentCheckpoint = 0
local raceBlip = nil
local checkpointBlips = {}

-- Open tablet
local function openTablet()
    if tabletOpen then return end
    
    -- Check if player has tablet
    local hasTablet = exports.ox_inventory:Search('count', Config.TabletItem)
    if hasTablet < 1 then
        lib.notify({
            title = 'Racing',
            description = 'You need a racing tablet',
            type = 'error'
        })
        return
    end
    
    tabletOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'open',
        tracks = Config.Tracks,
        categories = Config.TrackCategories
    })
    
    -- Request available races from server
    TriggerServerEvent('racing:requestRaces')
end

-- Close tablet
local function closeTablet()
    if not tabletOpen then return end
    
    tabletOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({
        action = 'close'
    })
end

-- Use tablet item
exports('use_racing_tablet', function()
    openTablet()
end)

-- NUI Callbacks
RegisterNUICallback('close', function(data, cb)
    closeTablet()
    cb({ ok = true })
end)

RegisterNUICallback('createRace', function(data, cb)
    TriggerServerEvent('racing:createRace', data)
    cb({ ok = true })
end)

RegisterNUICallback('joinRace', function(data, cb)
    TriggerServerEvent('racing:joinRace', data.raceId)
    cb({ ok = true })
end)

RegisterNUICallback('startRace', function(data, cb)
    TriggerServerEvent('racing:startRace', data.raceId)
    cb({ ok = true })
end)

RegisterNUICallback('leaveRace', function(data, cb)
    TriggerServerEvent('racing:leaveRace', data.raceId)
    cb({ ok = true })
end)

RegisterNUICallback('cancelRace', function(data, cb)
    TriggerServerEvent('racing:cancelRace', data.raceId)
    cb({ ok = true })
end)

-- Update races list in UI
RegisterNetEvent('racing:updateRaces', function(races)
    if tabletOpen then
        SendNUIMessage({
            action = 'updateRaces',
            races = races
        })
    end
end)

-- Race created notification
RegisterNetEvent('racing:raceCreated', function(race)
    lib.notify({
        title = 'Race Created',
        description = 'Race lobby opened: ' .. race.trackName,
        type = 'success'
    })
    
    -- Update UI
    if tabletOpen then
        SendNUIMessage({
            action = 'raceCreated',
            race = race
        })
    end
end)

-- Joined race
RegisterNetEvent('racing:joinedRace', function(race)
    lib.notify({
        title = 'Joined Race',
        description = 'Joined: ' .. race.trackName,
        type = 'success'
    })
    
    closeTablet()
end)

-- Player joined notification
RegisterNetEvent('racing:playerJoined', function(playerName, race)
    lib.notify({
        title = 'Player Joined',
        description = playerName .. ' joined the race',
        type = 'info'
    })
end)

-- Player left notification
RegisterNetEvent('racing:playerLeft', function(playerName)
    lib.notify({
        title = 'Player Left',
        description = playerName .. ' left the race',
        type = 'info'
    })
end)

-- Commands
RegisterCommand('racing', function()
    openTablet()
end)

-- Key mapping
RegisterKeyMapping('racing', 'Open Racing Tablet', 'keyboard', '')

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        if tabletOpen then
            closeTablet()
        end
    end
end)
