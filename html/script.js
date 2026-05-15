// Global variables
let playerData = null;
let availableJobs = {};
let useMultiJob = false;

// Get resource name safely
const resourceName = (function() {
    if (window.GetParentResourceName) {
        return window.GetParentResourceName();
    }
    return 'un-cityhall';
})();

// Close menu function
function closeMenu() {
    const menu = document.getElementById('cityhallMenu');
    if (menu) {
        menu.classList.remove('show');
    }
    fetch(`https://${resourceName}/closeMenu`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    }).catch(() => {});
}

// Listen for messages from client
window.addEventListener('message', (event) => {
    const data = event.data;
    
    switch(data.action) {
        case 'openMenu':
            openMenu(data);
            break;
        case 'closeMenu':
            closeMenu();
            break;
        case 'updatePlayerData':
            updatePlayerData(data.playerData);
            break;
    }
});

// Open menu
function openMenu(data) {
    playerData = data.playerData;
    availableJobs = data.availableJobs;
    useMultiJob = data.useMultiJob;
    
    updatePlayerInfo();
    renderCurrentJobs();
    renderAvailableJobs();
    
    const menu = document.getElementById('cityhallMenu');
    if (menu) {
        menu.classList.add('show');
    }
}

// Update player info in header
function updatePlayerInfo() {
    if (!playerData) return;
    
    const playerName = document.getElementById('playerName');
    const currentJobBadge = document.getElementById('currentJobBadge');
    const jobCount = document.getElementById('jobCount');
    
    if (playerName) playerName.textContent = playerData.name || 'Unknown';
    if (currentJobBadge) currentJobBadge.textContent = playerData.currentJobLabel || 'UNEMPLOYED';
    if (jobCount) jobCount.textContent = `${playerData.jobCount || 0} / ${playerData.maxJobs || 5}`;
}

// Update player data
function updatePlayerData(data) {
    playerData = data;
    updatePlayerInfo();
    renderCurrentJobs();
    renderAvailableJobs();
}

// Render current jobs
function renderCurrentJobs() {
    const grid = document.getElementById('currentJobsGrid');
    if (!grid) return;
    
    if (!playerData || !playerData.jobs || playerData.jobs.length === 0) {
        grid.innerHTML = `
            <div class="empty-state">
                <i class="fas fa-briefcase fa-3x"></i>
                <p>You don't have any jobs yet</p>
                <span>Browse available jobs below to get started</span>
            </div>
        `;
        return;
    }
    
    grid.innerHTML = '';
    
    playerData.jobs.forEach(job => {
        const jobConfig = availableJobs[job.job] || {};
        const card = document.createElement('div');
        card.className = 'job-card';
        
        const switchButton = (!job.isCurrent && useMultiJob) ? `
            <button class="btn btn-success" data-action="switch" data-job="${job.job}">
                <i class="fas fa-sync"></i> Switch To
            </button>
        ` : '';
        
        card.innerHTML = `
            ${job.isCurrent ? '<div class="current-job-indicator">CURRENT</div>' : ''}
            <div class="job-card-header">
                <div class="job-icon">
                    <i class="${jobConfig.icon || 'fas fa-briefcase'}"></i>
                </div>
                <div class="job-info">
                    <h3>${job.jobLabel}</h3>
                    <div class="grade">${job.gradeLabel} (Grade ${job.grade})</div>
                </div>
            </div>
            <div class="job-description">
                ${jobConfig.description || 'No description available'}
            </div>
            <div class="job-details">
                <div class="job-detail">
                    <i class="fas fa-dollar-sign"></i>
                    <span>$${job.salary}/paycheck</span>
                </div>
            </div>
            <div class="job-actions">
                ${switchButton}
                <button class="btn btn-danger" data-action="quit" data-job="${job.job}">
                    <i class="fas fa-sign-out-alt"></i> Quit
                </button>
            </div>
        `;
        
        grid.appendChild(card);
    });
    
    // Add event listeners to buttons
    grid.querySelectorAll('button[data-action]').forEach(button => {
        button.addEventListener('click', handleJobAction);
    });
}

// Render available jobs
function renderAvailableJobs() {
    const grid = document.getElementById('availableJobsGrid');
    if (!grid) return;
    
    const searchInput = document.getElementById('jobSearch');
    const searchTerm = searchInput ? searchInput.value.toLowerCase() : '';
    
    grid.innerHTML = '';
    
    // Get list of jobs player already has
    const playerJobNames = playerData && playerData.jobs ? playerData.jobs.map(j => j.job) : [];
    
    Object.keys(availableJobs).forEach(jobName => {
        const job = availableJobs[jobName];
        const hasJob = playerJobNames.includes(jobName);
        
        // Filter by search
        if (searchTerm && !job.label.toLowerCase().includes(searchTerm) && !job.description.toLowerCase().includes(searchTerm)) {
            return;
        }
        
        const card = document.createElement('div');
        card.className = 'job-card';
        
        card.innerHTML = `
            ${hasJob ? '<div class="has-job-indicator">OWNED</div>' : ''}
            <div class="job-card-header">
                <div class="job-icon">
                    <i class="${job.icon || 'fas fa-briefcase'}"></i>
                </div>
                <div class="job-info">
                    <h3>${job.label}</h3>
                    <div class="grade">Starting Grade: ${job.defaultGrade || 0}</div>
                </div>
            </div>
            <div class="job-description">
                ${job.description || 'No description available'}
            </div>
            <div class="job-actions">
                <button class="btn btn-primary" data-action="take" data-job="${jobName}" ${hasJob ? 'disabled' : ''}>
                    <i class="fas fa-plus"></i> ${hasJob ? 'Already Own' : 'Take Job'}
                </button>
            </div>
        `;
        
        grid.appendChild(card);
    });
    
    // Add event listeners to buttons
    grid.querySelectorAll('button[data-action]').forEach(button => {
        button.addEventListener('click', handleJobAction);
    });
    
    if (grid.children.length === 0) {
        grid.innerHTML = `
            <div class="empty-state">
                <i class="fas fa-search fa-3x"></i>
                <p>No jobs found</p>
                <span>Try a different search term</span>
            </div>
        `;
    }
}

// Handle job actions
function handleJobAction(event) {
    const button = event.currentTarget;
    const action = button.getAttribute('data-action');
    const jobName = button.getAttribute('data-job');
    
    if (!action || !jobName) return;
    
    // Disable button to prevent double clicks
    button.disabled = true;
    
    switch(action) {
        case 'take':
            takeJob(jobName);
            break;
        case 'quit':
            quitJob(jobName);
            break;
        case 'switch':
            switchToJob(jobName);
            break;
    }
}

// Take job
function takeJob(jobName) {
    fetch(`https://${resourceName}/takeJob`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ jobName: jobName })
    }).then(resp => resp.json()).then(data => {
        if (data && data.message) {
            showNotification(data.message, data.success ? 'success' : 'error');
        }
    }).catch(err => {
        console.error('Take job error:', err);
    });
}

// Quit job
function quitJob(jobName) {
    fetch(`https://${resourceName}/quitJob`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ jobName: jobName })
    }).then(resp => resp.json()).then(data => {
        if (data && data.message) {
            showNotification(data.message, data.success ? 'success' : 'error');
        }
    }).catch(err => {
        console.error('Quit job error:', err);
    });
}

// Switch to job
function switchToJob(jobName) {
    fetch(`https://${resourceName}/switchJob`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ jobName: jobName })
    }).then(resp => resp.json()).then(data => {
        if (data && data.message) {
            showNotification(data.message, data.success ? 'success' : 'error');
        }
    }).catch(err => {
        console.error('Switch job error:', err);
    });
}

// Show notification
function showNotification(message, type) {
    console.log(`[${type.toUpperCase()}] ${message}`);
    // You can implement a fancy notification system here if you want
}

// Initialize search functionality
function initializeSearch() {
    const searchInput = document.getElementById('jobSearch');
    if (searchInput) {
        searchInput.addEventListener('input', () => {
            renderAvailableJobs();
        });
    }
}

// Initialize on load
document.addEventListener('DOMContentLoaded', () => {
    initializeSearch();
});

// ESC key to close
document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') {
        closeMenu();
    }
});
