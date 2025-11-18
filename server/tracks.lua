-- Track management server

-- Generate random track
RegisterNetEvent('racing:requestRandomTrack', function(category)
    local src = source
    
    -- Simple random track generator
    local trackName = 'Random ' .. (category or 'Street') .. ' Race'
    
    TriggerClientEvent('racing:receiveRandomTrack', src, {
        name = trackName,
        category = category or 'street'
    })
end)
