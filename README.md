Don't done because of time

# Racing Tablet - Street Racing System

Modern racing tablet system for ox_core with advanced UI and random track generation.

## Features

### 🏁 Race Management
- Create custom races with buy-ins
- Join active races
- Lobby system with player management
- Automatic payout distribution

### 🗺️ Track System
- 6 pre-configured tracks across different categories
- Street Racing, Highway Sprint, Drift Circuit, Off-Road Rally
- Multiple difficulty levels
- Configurable laps and checkpoints

### 💰 Betting System
- Set custom buy-ins ($0 - $50,000)
- Winner takes pot (minus 10% host cut)
- Automatic refunds on race cancellation

### 🎨 Modern UI
- Sleek tablet interface
- Real-time race updates
- Track previews and filtering
- Smooth animations

## Installation

1. Ensure dependencies:
```cfg
ensure ox_lib
ensure ox_core
ensure ox_inventory
```

2. Add to server.cfg:
```cfg
ensure main-racingtablet
```

3. Add item to ox_inventory (see below)

4. Restart server

## Add Racing Tablet Item

Add this to `ox_inventory/data/items.lua`:

```lua
['racing_tablet'] = {
    label = 'Racing Tablet',
    weight = 500,
    stack = false,
    close = true,
    description = 'A high-tech tablet for managing street races',
    client = {
        export = 'main-racingtablet.use_racing_tablet'
    }
}
```

## Usage

### In-Game
- Use racing tablet from inventory
- Or type `/racing` command

### Create Race
1. Open tablet
2. Go to "Create" tab
3. Select a track
4. Set buy-in amount (optional)
5. Click "Create Race"

### Join Race
1. Open tablet
2. Go to "Races" tab
3. Click "Join Race" on any active race
4. Wait for host to start

### Race
- Follow checkpoints (yellow markers)
- Finish line is larger (green marker)
- Ghost mode active for first 3 seconds
- First to finish wins the pot

## Configuration

Edit `config.lua`:

### Race Settings
```lua
Config.RaceSettings = {
    minPlayers = 1,
    maxPlayers = 8,
    countdownTime = 10,
    checkpointRadius = 15.0,
    finishLineRadius = 20.0,
    ghostTime = 3000,
    minBet = 0,
    maxBet = 50000,
    hostCut = 0.10
}
```

### Add Custom Tracks
```lua
{
    id = 'my_track',
    name = 'My Custom Track',
    category = 'street',
    difficulty = 'Medium',
    laps = 2,
    checkpoints = {
        vector3(x1, y1, z1),
        vector3(x2, y2, z2),
        -- Add more checkpoints
    }
}
```

## Track Categories

- **Street** - Urban racing through city streets
- **Highway** - High-speed highway sprints
- **Drift** - Technical drift circuits
- **Off-Road** - Rally-style off-road racing

## Included Tracks

1. **Downtown Sprint** (Street, Easy) - 6 checkpoints, 2 laps
2. **Highway Rush** (Highway, Medium) - 8 checkpoints, 1 lap
3. **Vinewood Hills Circuit** (Street, Hard) - 6 checkpoints, 3 laps
4. **Great Ocean Highway** (Highway, Medium) - 7 checkpoints, 1 lap
5. **Sandy Shores Drift** (Drift, Hard) - 7 checkpoints, 2 laps
6. **Mount Chiliad Rally** (Off-Road, Extreme) - 8 checkpoints, 1 lap

## Commands

- `/racing` - Open racing tablet

## Notifications

Uses ox_lib for all notifications:
- Race created
- Player joined/left
- Race starting countdown
- Race finished
- Results and payouts

## Future Features

- Leaderboards
- Best lap times
- Race replays
- Custom track creator
- Team races
- Drift scoring
- More track categories

Enjoy racing! 🏁
