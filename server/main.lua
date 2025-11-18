-- Racing Server
local activeRaces = {}
local raceIdCounter = 0

-- Get all active races
local function getActiveRaces()
    local races = {}
    for id, race in pairs(activeRaces) do
        table.insert(races, {
            id = race.id,
            trackName = race.trackName,
            trackId = race.trackId,
            category = race.category,
            host = race.hostName,
            players = #race.players,
            maxPlayers = Config.RaceSettings.maxPlayers,
            buyIn = race.buyIn,
            status = race.status
        })
    end
    return races
end

-- Request races
RegisterNetEvent('racing:requestRaces', function()
    local src = source
    TriggerClientEvent('racing:updateRaces', src, getActiveRaces())
end)

-- Create race
RegisterNetEvent('racing:createRace', function(data)
    local src = source
    
    -- Get player name
    local playerName = GetPlayerName(src)
    
    -- Generate race ID
    raceIdCounter = raceIdCounter + 1
    local raceId = raceIdCounter
    
    -- Find track
    local track = nil
    for _, t in ipairs(Config.Tracks) do
        if t.id == data.trackId then
            track = t
            break
        end
    end
    
    if not track then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Racing',
            description = 'Invalid track selected',
            type = 'error'
        })
        return
    end
    
    -- Create race
    activeRaces[raceId] = {
        id = raceId,
        trackId = track.id,
        trackName = track.name,
        category = track.category,
        checkpoints = track.checkpoints,
        laps = track.laps,
        host = src,
        hostName = playerName,
        players = { src },
        buyIn = data.buyIn or 0,
        pot = data.buyIn or 0,
        status = 'lobby',
        results = {}
    }
    
    -- Take buy-in from host
    if data.buyIn and data.buyIn > 0 then
        exports.ox_inventory:RemoveItem(src, 'money', data.buyIn)
    end
    
    -- Notify host
    TriggerClientEvent('racing:raceCreated', src, activeRaces[raceId])
    
    -- Broadcast to all players
    TriggerClientEvent('racing:updateRaces', -1, getActiveRaces())
end)

-- Join race
RegisterNetEvent('racing:joinRace', function(raceId)
    local src = source
    local race = activeRaces[raceId]
    
    if not race then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Racing',
            description = 'Race not found',
            type = 'error'
        })
        return
    end
    
    if race.status ~= 'lobby' then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Racing',
            description = 'Race already started',
            type = 'error'
        })
        return
    end
    
    if #race.players >= Config.RaceSettings.maxPlayers then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Racing',
            description = 'Race is full',
            type = 'error'
        })
        return
    end
    
    -- Check if already in race
    for _, playerId in ipairs(race.players) do
        if playerId == src then
            return
        end
    end
    
    -- Take buy-in
    if race.buyIn > 0 then
        local hasMoney = exports.ox_inventory:Search(src, 'count', 'money')
        if hasMoney < race.buyIn then
            TriggerClientEvent('ox_lib:notify', src, {
                title = 'Racing',
                description = 'Not enough money',
                type = 'error'
            })
            return
        end
        
        exports.ox_inventory:RemoveItem(src, 'money', race.buyIn)
        race.pot = race.pot + race.buyIn
    end
    
    -- Add player
    table.insert(race.players, src)
    
    -- Notify player
    TriggerClientEvent('racing:joinedRace', src, race)
    
    -- Notify all players in race
    local playerName = GetPlayerName(src)
    for _, playerId in ipairs(race.players) do
        TriggerClientEvent('racing:playerJoined', playerId, playerName, race)
    end
    
    -- Update races list
    TriggerClientEvent('racing:updateRaces', -1, getActiveRaces())
end)

-- Leave race
RegisterNetEvent('racing:leaveRace', function(raceId)
    local src = source
    local race = activeRaces[raceId]
    
    if not race then return end
    
    -- Remove player
    for i, playerId in ipairs(race.players) do
        if playerId == src then
            table.remove(race.players, i)
            break
        end
    end
    
    -- Refund buy-in if in lobby
    if race.status == 'lobby' and race.buyIn > 0 then
        exports.ox_inventory:AddItem(src, 'money', race.buyIn)
        race.pot = race.pot - race.buyIn
    end
    
    -- Notify players
    local playerName = GetPlayerName(src)
    for _, playerId in ipairs(race.players) do
        TriggerClientEvent('racing:playerLeft', playerId, playerName)
    end
    
    -- Cancel race if no players left
    if #race.players == 0 then
        activeRaces[raceId] = nil
        TriggerClientEvent('racing:updateRaces', -1, getActiveRaces())
    end
end)

-- Start race
RegisterNetEvent('racing:startRace', function(raceId)
    local src = source
    local race = activeRaces[raceId]
    
    if not race then return end
    if race.host ~= src then return end
    if race.status ~= 'lobby' then return end
    
    if #race.players < Config.RaceSettings.minPlayers then
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Racing',
            description = 'Not enough players',
            type = 'error'
        })
        return
    end
    
    -- Update status
    race.status = 'countdown'
    
    -- Start countdown for all players
    for _, playerId in ipairs(race.players) do
        TriggerClientEvent('racing:startCountdown', playerId, race)
    end
    
    -- Update races list
    TriggerClientEvent('racing:updateRaces', -1, getActiveRaces())
end)

-- Cancel race
RegisterNetEvent('racing:cancelRace', function(raceId)
    local src = source
    local race = activeRaces[raceId]
    
    if not race then return end
    if race.host ~= src then return end
    
    -- Refund all players
    if race.buyIn > 0 then
        for _, playerId in ipairs(race.players) do
            exports.ox_inventory:AddItem(playerId, 'money', race.buyIn)
        end
    end
    
    -- Notify all players
    for _, playerId in ipairs(race.players) do
        TriggerClientEvent('racing:raceCancelled', playerId)
    end
    
    -- Remove race
    activeRaces[raceId] = nil
    TriggerClientEvent('racing:updateRaces', -1, getActiveRaces())
end)

-- Finish race
RegisterNetEvent('racing:finishRace', function(raceId, raceTime)
    local src = source
    local race = activeRaces[raceId]
    
    if not race then return end
    
    -- Add result
    table.insert(race.results, {
        player = src,
        playerName = GetPlayerName(src),
        time = raceTime
    })
    
    -- Send finish event
    TriggerClientEvent('racing:raceFinished', src, raceTime)
    
    -- Check if all players finished
    if #race.results >= #race.players then
        -- Sort results by time
        table.sort(race.results, function(a, b)
            return a.time < b.time
        end)
        
        -- Distribute payouts
        local hostCut = math.floor(race.pot * Config.RaceSettings.hostCut)
        local remainingPot = race.pot - hostCut
        
        -- Give host their cut
        if race.buyIn > 0 then
            exports.ox_inventory:AddItem(race.host, 'money', hostCut)
        end
        
        -- Give winner the pot
        for position, result in ipairs(race.results) do
            local payout = 0
            if position == 1 and race.buyIn > 0 then
                payout = remainingPot
                exports.ox_inventory:AddItem(result.player, 'money', payout)
            end
            
            TriggerClientEvent('racing:raceResults', result.player, {
                position = position,
                payout = payout,
                results = race.results
            })
        end
        
        -- Remove race
        activeRaces[raceId] = nil
        TriggerClientEvent('racing:updateRaces', -1, getActiveRaces())
    end
end)
