Config = Config or {}

-- Multi-job system integration
Config.UseMultiJob = true -- Set to true if using slrn_qbmultijob
Config.MaxJobs = 5 -- Maximum jobs a player can have (only used if UseMultiJob is true)

-- Cityhall locations
Config.Cityhalls = {
    {
        label = 'City Services',
        coords = vector3(231.00704956055, -426.0686340332, 47.726894378662),
        showBlip = true,
        blipData = {
            sprite = 487,
            display = 4,
            scale = 0.65,
            colour = 0,
            title = 'City Services'
        }
    }
}

-- Cityhall peds
Config.Peds = {
    {
        model = 'a_m_m_hasjew_01',
        coords = vector4(257.73, -412.70, 47.7, 58.86),
        scenario = 'WORLD_HUMAN_STAND_MOBILE',
        targetDistance = 2.0
    }
}

-- Available jobs for direct assignment
Config.AvailableJobs = {
    ['ambulance'] = { 
        label = 'EMS', 
        description = 'Provide emergency medical services',
        icon = 'fas fa-ambulance',
        defaultGrade = 0,
        giveItem = 'medbag',
        removeOnQuit = false
    },
    ['bail'] = {
        label = 'Bail Enforcement',
        description = 'Track down bail jumpers and bring them to justice',
        icon = 'fas fa-handcuffs',
        defaultGrade = 0,
    },
    ['fire'] = { 
        label = 'Firefighter', 
        description = 'Respond to fires and emergencies',
        icon = 'fas fa-fire-extinguisher',
        defaultGrade = 0
    },
    ['trucker'] = { 
        label = 'Trucker', 
        description = 'Deliver goods across the city',
        icon = 'fas fa-truck',
        defaultGrade = 0,
        giveItem = 'truckingtablet', -- Item to give when taking job
        removeOnQuit = true -- Remove item when quitting
    },
    ['taxi'] = { 
        label = 'Taxi Driver', 
        description = 'Transport passengers around the city',
        icon = 'fas fa-taxi',
        defaultGrade = 0
    },
    ['tow'] = { 
        label = 'Tow Truck Driver', 
        description = 'Tow broken down vehicles',
        icon = 'fas fa-truck-pickup',
        defaultGrade = 0
    },
    ['reporter'] = { 
        label = 'News Reporter', 
        description = 'Report on city events',
        icon = 'fas fa-newspaper',
        defaultGrade = 0
    },
    ['garbage'] = { 
        label = 'Garbage Collector', 
        description = 'Keep the city clean',
        icon = 'fas fa-dumpster',
        defaultGrade = 0
    },
    ['bus'] = { 
        label = 'Bus Driver', 
        description = 'Drive passengers on bus routes',
        icon = 'fas fa-bus',
        defaultGrade = 0
    },
    ['repo'] = { 
        label = 'Repo Worker', 
        description = 'Repossess vehicles',
        icon = 'fas fa-car',
        defaultGrade = 0,
        giveItem = 'towremote',
        removeOnQuit = true
    },
    ['hotdog'] = { 
        label = 'Hot Dog Stand', 
        description = 'Sell hot dogs to hungry citizens',
        icon = 'fas fa-hotdog',
        defaultGrade = 0
    },
    ['mower'] = { 
        label = 'Gardener', 
        description = 'Maintain lawns and gardens',
        icon = 'fas fa-leaf',
        defaultGrade = 0
    },
    ['cryptomining'] = { 
        label = 'Crypto Miner', 
        description = 'Mine cryptocurrency',
        icon = 'fas fa-bitcoin',
        defaultGrade = 0
    },
    ['recycle'] = { 
        label = 'Recycling Worker', 
        description = 'Collect and recycle materials',
        icon = 'fas fa-recycle',
        defaultGrade = 0
    },
    ['builder'] = { 
        label = 'Builder', 
        description = 'Construct and repair buildings',
        icon = 'fas fa-hard-hat',
        defaultGrade = 0
    },
    ['electrician'] = { 
        label = 'Electrician', 
        description = 'Electrical work and repairs',
        icon = 'fas fa-bolt',
        defaultGrade = 0
    },
    ['gruppesechs'] = { 
        label = 'Security Guard', 
        description = 'Provide security services',
        icon = 'fas fa-shield-alt',
        defaultGrade = 0
    },
    ['lumberjack'] = { 
        label = 'Lumberjack', 
        description = 'Harvest lumber from forests',
        icon = 'fas fa-tree',
        defaultGrade = 0
    },
    ['miner'] = { 
        label = 'Miner', 
        description = 'Extract valuable minerals',
        icon = 'fas fa-gem',
        defaultGrade = 0
    },
    ['oilrig'] = { 
        label = 'Oil Rig Worker', 
        description = 'Work on offshore oil platforms',
        icon = 'fas fa-oil-can',
        defaultGrade = 0
    },
    ['treasurehunter'] = { 
        label = 'Treasure Hunter', 
        description = 'Search for hidden treasures',
        icon = 'fas fa-search',
        defaultGrade = 0
    },
    ['windowcleaner'] = { 
        label = 'Window Cleaner', 
        description = 'Clean windows on tall buildings',
        icon = 'fas fa-spray-can',
        defaultGrade = 0
    }
}
