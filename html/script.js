let tracks = [];
let categories = {};
let currentRaces = [];

// NUI message handler
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.action) {
        case 'open':
            openTablet(data.tracks, data.categories);
            break;
        case 'close':
            closeTablet();
            break;
        case 'updateRaces':
            updateRacesList(data.races);
            break;
        case 'raceCreated':
            // Switch to races tab
            switchTab('races');
            break;
    }
});

// Add callback for refreshRaces
window.refreshRaces = function() {
    fetch(`https://${GetParentResourceName()}/close`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
}

// Open tablet
function openTablet(trackData, categoryData) {
    tracks = trackData || [];
    categories = categoryData || {};
    
    const container = document.getElementById('tablet-container');
    container.classList.remove('hidden');
    
    setTimeout(() => {
        container.classList.add('active');
    }, 10);
    
    populateTracks();
    populateTrackSelect();
    refreshRaces();
}

// Close tablet
function closeTablet() {
    const container = document.getElementById('tablet-container');
    container.classList.remove('active');
    
    setTimeout(() => {
        container.classList.add('hidden');
    }, 300);
    
    fetch(`https://${GetParentResourceName()}/close`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
}

// Get parent resource name
function GetParentResourceName() {
    const queryString = window.location.search;
    const urlParams = new URLSearchParams(queryString);
    return urlParams.get('resource') || 'main-racingtablet';
}

// Tab switching
document.querySelectorAll('.nav-btn').forEach(btn => {
    btn.addEventListener('click', function() {
        const tab = this.getAttribute('data-tab');
        switchTab(tab);
    });
});

function switchTab(tabName) {
    // Update nav buttons
    document.querySelectorAll('.nav-btn').forEach(btn => {
        btn.classList.remove('active');
    });
    document.querySelector(`[data-tab="${tabName}"]`).classList.add('active');
    
    // Update content
    document.querySelectorAll('.tab-content').forEach(content => {
        content.classList.remove('active');
    });
    document.getElementById(`${tabName}-tab`).classList.add('active');
}

// Populate tracks grid
function populateTracks() {
    const grid = document.getElementById('tracks-grid');
    grid.innerHTML = '';
    
    tracks.forEach(track => {
        const card = document.createElement('div');
        card.className = 'track-card';
        card.innerHTML = `
            <div class="track-name">${track.name}</div>
            <div class="race-category" style="background: ${categories[track.category]?.color || '#666'}20; color: ${categories[track.category]?.color || '#666'}; border: 1px solid ${categories[track.category]?.color || '#666'};">
                ${track.category}
            </div>
            <div class="track-details">
                <div><i class="fas fa-flag"></i> ${track.checkpoints.length} Checkpoints</div>
                <div><i class="fas fa-repeat"></i> ${track.laps} Lap(s)</div>
                <div class="difficulty-${track.difficulty.toLowerCase()}">
                    <i class="fas fa-gauge-high"></i> ${track.difficulty}
                </div>
            </div>
        `;
        grid.appendChild(card);
    });
}

// Populate track select dropdown
function populateTrackSelect() {
    const select = document.getElementById('track-select');
    select.innerHTML = '<option value="">Choose a track...</option>';
    
    tracks.forEach(track => {
        const option = document.createElement('option');
        option.value = track.id;
        option.textContent = `${track.name} (${track.category})`;
        select.appendChild(option);
    });
}

// Track select change
document.getElementById('track-select')?.addEventListener('change', function() {
    const trackId = this.value;
    const track = tracks.find(t => t.id === trackId);
    
    if (track) {
        showTrackPreview(track);
    } else {
        document.getElementById('track-preview').innerHTML = '';
    }
});

// Show track preview
function showTrackPreview(track) {
    const preview = document.getElementById('track-preview');
    preview.innerHTML = `
        <div class="preview-title">${track.name}</div>
        <div class="race-category" style="background: ${categories[track.category]?.color || '#666'}20; color: ${categories[track.category]?.color || '#666'}; border: 1px solid ${categories[track.category]?.color || '#666'}; display: inline-block;">
            ${track.category}
        </div>
        <div class="preview-details">
            <div class="preview-detail">
                <i class="fas fa-flag"></i>
                <span>${track.checkpoints.length} Checkpoints</span>
            </div>
            <div class="preview-detail">
                <i class="fas fa-repeat"></i>
                <span>${track.laps} Lap(s)</span>
            </div>
            <div class="preview-detail difficulty-${track.difficulty.toLowerCase()}">
                <i class="fas fa-gauge-high"></i>
                <span>${track.difficulty}</span>
            </div>
        </div>
    `;
}

// Create race
function createRace() {
    const trackId = document.getElementById('track-select').value;
    const buyIn = parseInt(document.getElementById('buyin-input').value) || 0;
    
    if (!trackId) {
        return;
    }
    
    fetch(`https://${GetParentResourceName()}/createRace`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            trackId: trackId,
            buyIn: buyIn
        })
    });
}

// Refresh races
function refreshRaces() {
    fetch(`https://${GetParentResourceName()}/refreshRaces`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
}

// Update races list
function updateRacesList(races) {
    currentRaces = races || [];
    const list = document.getElementById('races-list');
    
    if (races.length === 0) {
        list.innerHTML = `
            <div class="empty-state">
                <i class="fas fa-inbox"></i>
                <p>No active races</p>
            </div>
        `;
        return;
    }
    
    list.innerHTML = '';
    
    races.forEach(race => {
        const category = categories[race.category] || {};
        const card = document.createElement('div');
        card.className = 'race-card';
        card.innerHTML = `
            <div class="race-card-header">
                <div>
                    <div class="race-title">${race.trackName}</div>
                    <div class="race-category" style="background: ${category.color || '#666'}20; color: ${category.color || '#666'}; border: 1px solid ${category.color || '#666'};">
                        ${race.category}
                    </div>
                </div>
            </div>
            <div class="race-info">
                <div class="race-info-item">
                    <i class="fas fa-user"></i>
                    <span>Host: ${race.host}</span>
                </div>
                <div class="race-info-item">
                    <i class="fas fa-users"></i>
                    <span>${race.players}/${race.maxPlayers}</span>
                </div>
                <div class="race-info-item">
                    <i class="fas fa-dollar-sign"></i>
                    <span>$${race.buyIn}</span>
                </div>
                <div class="race-info-item">
                    <i class="fas fa-circle" style="color: ${race.status === 'lobby' ? '#00ff88' : '#ff4d4d'}"></i>
                    <span>${race.status}</span>
                </div>
            </div>
            <div class="race-actions">
                <button class="join-btn" onclick="joinRace('${race.id}')">
                    <i class="fas fa-right-to-bracket"></i>
                    Join Race
                </button>
            </div>
        `;
        list.appendChild(card);
    });
}

// Join race
function joinRace(raceId) {
    fetch(`https://${GetParentResourceName()}/joinRace`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            raceId: raceId
        })
    });
}

// Category filter
document.querySelectorAll('.filter-btn').forEach(btn => {
    btn.addEventListener('click', function() {
        const category = this.getAttribute('data-category');
        
        // Update active button
        document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
        this.classList.add('active');
        
        // Filter tracks
        const trackCards = document.querySelectorAll('.track-card');
        trackCards.forEach(card => {
            if (category === 'all') {
                card.style.display = 'block';
            } else {
                const trackCategory = card.querySelector('.race-category').textContent.trim().toLowerCase();
                card.style.display = trackCategory === category ? 'block' : 'none';
            }
        });
    });
});

// ESC key to close
document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape') {
        closeTablet();
    }
});
