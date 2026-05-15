# Un-Cityhall (WORK IN PROGRESS)

A modern, clean job management system for FiveM QBCore servers with multi-job support.

## Features

- **Direct Job Assignment** - No more "apply" buttons, jobs are given instantly
- **Multi-Job Support** - Integrated with `slrn_qbmultijob` for players to hold multiple jobs
- **Job Items** - Automatically give/remove items when taking/quitting jobs (e.g., trucking tablet)
- **Modern UI** - Clean interface styled similar to un-admin
- **Job Switching** - Easily switch between your jobs
- **Search Functionality** - Quickly find jobs you're looking for
- **Job Management** - View all your jobs, quit jobs, or take new ones

## Installation

1. Place `un-cityhall` in your `resources/[UNSTABLE]/[SCRIPTS]/[UNSTABLE]` folder
2. Add `ensure un-cityhall` to your `server.cfg`
3. Make sure you have these dependencies:
   - qb-core
   - qb-target
   - ox_lib
   - oxmysql
   - slrn_qbmultijob (for multi-job support)

## Configuration

Edit `config.lua` to customize:

### Multi-Job Settings
```lua
Config.UseMultiJob = true -- Enable/disable multi-job system
Config.MaxJobs = 5 -- Maximum jobs a player can have
```

### Cityhall Locations
```lua
Config.Cityhalls = {
    {
        label = 'City Services',
        coords = vector3(231.01, -426.07, 48.73),
        showBlip = true,
        ...
    }
}
```

### Available Jobs
Add or remove jobs in `Config.AvailableJobs`:
```lua
['jobname'] = { 
    label = 'Job Label', 
    description = 'Job description',
    icon = 'fas fa-icon-name',
    defaultGrade = 0
}
```

## Usage

### For Players
1. Go to any City Hall location (marked on map with blip)
2. Look for the ped standing near city hall
3. Use qb-target on the ped
4. Browse available jobs
5. Click "Take Job" to instantly get hired
6. Switch between jobs or quit jobs as needed

### Commands
- `/cityhall` - Open cityhall menu from anywhere (for testing)

## Multi-Job System

When `Config.UseMultiJob = true`:
- Players can hold up to `Config.MaxJobs` jobs simultaneously
- Jobs are saved to the `save_jobs` database table
- Players can switch between jobs at any time
- Quitting a job removes it from their job list
- Current job is highlighted in green

When `Config.UseMultiJob = false`:
- Traditional single-job system
- Taking a new job replaces your current job
- Jobs are not saved to database

## Database

The multi-job system uses the `save_jobs` table created by `slrn_qbmultijob`:
```sql
CREATE TABLE IF NOT EXISTS `save_jobs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `cid` varchar(50) DEFAULT NULL,
  `job` varchar(50) DEFAULT 'unemployed',
  `grade` int(11) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `cid` (`cid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

## Customization

### Adding New Jobs
1. Make sure the job exists in `qb-core/shared/jobs.lua`
2. Add it to `Config.AvailableJobs` in un-cityhall config
3. Set label, description, icon, and default grade
4. **Optional**: Add `giveItem` to give players an item when taking the job
5. **Optional**: Set `removeOnQuit = true` to remove the item when quitting

**Example with item:**
```lua
['trucker'] = { 
    label = 'Trucker', 
    description = 'Deliver goods across the city',
    icon = 'fas fa-truck',
    defaultGrade = 0,
    giveItem = 'truckingtablet', -- Give this item on hire
    removeOnQuit = true -- Remove item on quit
}
```

### Changing UI Colors
Edit `html/style.css` CSS variables:
```css
:root {
    --primary-color: #3498db;
    --success-color: #27ae60;
    --danger-color: #e74c3c;
    ...
}
```

### Adding More Locations
Add more entries to `Config.Cityhalls` for multiple job centers

## Support

If you encounter issues:
1. Check F8 console for errors
2. Verify all dependencies are installed and started
3. Check server console for server-side errors
4. Make sure jobs exist in qb-core shared jobs

## Credits

- **Author**: Unstable Development
- **Inspired by**: un-admin UI design
- **Multi-Job System**: slrn_qbmultijob integration
- **Framework**: QBCore

## Version
1.0.0
