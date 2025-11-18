Config = {}

-- Tablet item name in ox_inventory
Config.TabletItem = 'racing_tablet'

-- Race settings
Config.RaceSettings = {
    minPlayers = 1,
    maxPlayers = 8,
    countdownTime = 10, -- seconds
    checkpointRadius = 15.0,
    finishLineRadius = 20.0,
    ghostTime = 3000, -- ms of ghost mode at start
    minBet = 0,
    maxBet = 50000,
    hostCut = 0.10 -- 10% goes to race host
}

-- Random race tracks (will be generated procedurally)
Config.TrackCategories = {
    street = {
        label = 'Street Racing',
        color = '#ff4444',
        icon = 'road'
    },
    highway = {
        label = 'Highway Sprint',
        color = '#44ff44',
        icon = 'gauge-high'
    },
    drift = {
        label = 'Drift Circuit',
        color = '#4444ff',
        icon = 'car-side'
    },
    offroad = {
        label = 'Off-Road Rally',
        color = '#ff8800',
        icon = 'mountain'
    }
}

-- Predefined race tracks
Config.Tracks = {
    {
        id = 'downtown_sprint',
        name = 'Downtown Sprint',
        category = 'street',
        difficulty = 'Easy',
        laps = 2,
        checkpoints = {
            vector3(215.08, -934.87, 30.69),
            vector3(-196.92, -856.45, 30.76),
            vector3(-428.03, -689.45, 33.19),
            vector3(-586.03, -356.45, 34.69),
            vector3(-285.45, -205.34, 36.45),
            vector3(150.34, -765.23, 30.99)
        }
    },
    {
        id = 'highway_rush',
        name = 'Highway Rush',
        category = 'highway',
        difficulty = 'Medium',
        laps = 1,
        checkpoints = {
            vector3(-2500.0, 2350.0, 33.0),
            vector3(-2200.0, 2800.0, 33.0),
            vector3(-1800.0, 3100.0, 33.0),
            vector3(-1400.0, 3400.0, 33.0),
            vector3(-1000.0, 3600.0, 33.0),
            vector3(-600.0, 3800.0, 33.0),
            vector3(-200.0, 3900.0, 33.0),
            vector3(200.0, 3950.0, 33.0)
        }
    },
    {
        id = 'vinewood_hills',
        name = 'Vinewood Hills Circuit',
        category = 'street',
        difficulty = 'Hard',
        laps = 3,
        checkpoints = {
            vector3(752.89, 1190.45, 326.45),
            vector3(520.34, 850.67, 200.23),
            vector3(350.12, 450.89, 147.56),
            vector3(150.45, 200.34, 105.67),
            vector3(-200.34, -50.23, 80.45),
            vector3(500.67, 900.12, 250.34)
        }
    },
    {
        id = 'great_ocean',
        name = 'Great Ocean Highway',
        category = 'highway',
        difficulty = 'Medium',
        laps = 1,
        checkpoints = {
            vector3(-2950.0, 1350.0, 15.0),
            vector3(-3200.0, 1100.0, 10.0),
            vector3(-3300.0, 800.0, 8.0),
            vector3(-3250.0, 500.0, 8.0),
            vector3(-3100.0, 200.0, 11.0),
            vector3(-2900.0, -100.0, 15.0),
            vector3(-2600.0, -400.0, 7.0)
        }
    },
    {
        id = 'sandy_shores',
        name = 'Sandy Shores Drift',
        category = 'drift',
        difficulty = 'Hard',
        laps = 2,
        checkpoints = {
            vector3(1850.0, 3700.0, 33.0),
            vector3(2100.0, 3500.0, 45.0),
            vector3(2300.0, 3200.0, 55.0),
            vector3(2150.0, 2900.0, 50.0),
            vector3(1900.0, 2700.0, 45.0),
            vector3(1700.0, 3000.0, 40.0),
            vector3(1750.0, 3400.0, 35.0)
        }
    },
    {
        id = 'mount_chiliad',
        name = 'Mount Chiliad Rally',
        category = 'offroad',
        difficulty = 'Extreme',
        laps = 1,
        checkpoints = {
            vector3(500.0, 5600.0, 795.0),
            vector3(450.0, 5500.0, 780.0),
            vector3(350.0, 5400.0, 750.0),
            vector3(250.0, 5300.0, 700.0),
            vector3(150.0, 5200.0, 650.0),
            vector3(50.0, 5100.0, 600.0),
            vector3(-50.0, 5000.0, 550.0),
            vector3(-150.0, 4900.0, 500.0)
        }
    }
}

-- Race rewards (payouts based on position)
Config.Rewards = {
    [1] = 1.0,  -- 100% of pot
    [2] = 0.0,  -- Nothing
    [3] = 0.0   -- Nothing
}

return Config
