# Job Items Configuration Guide

## Overview
Un-cityhall supports automatically giving items to players when they take certain jobs, and removing those items when they quit. This is useful for job-specific equipment like tablets, uniforms, tools, etc.

## How It Works

### When Taking a Job:
1. Player takes a job through un-cityhall
2. If the job has `giveItem` configured, the item is added to inventory
3. Player sees an inventory notification

### When Quitting a Job:
1. Player quits a job through un-cityhall
2. If the job has `removeOnQuit = true`, the item is removed from inventory
3. Player sees an inventory notification

## Configuration

Edit `config.lua` in the un-cityhall resource:

```lua
Config.AvailableJobs = {
    ['jobname'] = { 
        label = 'Job Label', 
        description = 'Job description',
        icon = 'fas fa-icon',
        defaultGrade = 0,
        giveItem = 'itemname',      -- Optional: Item to give when taking job
        removeOnQuit = true          -- Optional: Remove item when quitting (default: false)
    },
}
```

## Examples

### Trucker (Already Configured)
```lua
['trucker'] = { 
    label = 'Trucker', 
    description = 'Deliver goods across the city',
    icon = 'fas fa-truck',
    defaultGrade = 0,
    giveItem = 'truckingtablet',
    removeOnQuit = true
},
```

### Taxi Driver
```lua
['taxi'] = { 
    label = 'Taxi Driver', 
    description = 'Transport passengers around the city',
    icon = 'fas fa-taxi',
    defaultGrade = 0,
    giveItem = 'taxi_receipt',     -- Give receipts
    removeOnQuit = false            -- Keep receipts after quitting
},
```

### Security Guard (Gruppe Sechs)
```lua
['gruppesechs'] = { 
    label = 'Security Guard', 
    description = 'Provide security services',
    icon = 'fas fa-shield-alt',
    defaultGrade = 0,
    giveItem = 'gruppesechstablet',
    removeOnQuit = true
},
```

### Mechanic
```lua
['mechanic'] = { 
    label = 'Mechanic', 
    description = 'Repair vehicles',
    icon = 'fas fa-wrench',
    defaultGrade = 0,
    giveItem = 'mechanic_tablet',
    removeOnQuit = true
},
```

### Garbage Collector
```lua
['garbage'] = { 
    label = 'Garbage Collector', 
    description = 'Keep the city clean',
    icon = 'fas fa-dumpster',
    defaultGrade = 0,
    giveItem = 'garbage_bag',      -- Give some starting bags
    removeOnQuit = false            -- Let them keep bags
},
```

## Item Requirements

1. **Item must exist** in `qb-core/shared/items.lua`
2. **Item name must match exactly** (case-sensitive)
3. Item should be `unique = true` if it's job-specific equipment
4. Item should be `useable = true` if it's meant to be used

## Finding Item Names

Check your `qb-core/shared/items.lua` file for available items:

```bash
# Search for tablets
grep -i "tablet" qb-core/shared/items.lua

# Search for job-related items
grep -i "trucker\|taxi\|mechanic" qb-core/shared/items.lua
```

Common job item names:
- `truckingtablet` - Trucking tablet
- `gruppesechstablet` - Security guard tablet
- `mechanic_tablet` - Mechanic tablet
- `app_tablet` - Generic app tablet
- `taxi_receipt` - Taxi receipt pad

## Multi-Job Considerations

When using multi-job mode (`Config.UseMultiJob = true`):
- Players can have multiple jobs
- Each job gives its own item when taken
- Items are only removed when specifically quitting that job
- Switching jobs does NOT remove items from other jobs

## Troubleshooting

### Item Not Given
1. Check item name in config matches items.lua exactly
2. Verify player has inventory space
3. Check F8 console for errors
4. Check server console for errors

### Item Not Removed
1. Verify `removeOnQuit = true` is set
2. Make sure player actually has the item
3. Item name must match exactly

### Multiple Items Given
- Each time you take the job, you get the item
- Consider making items `unique = true` in items.lua to prevent duplicates

## Advanced Usage

### Give Multiple Items
Currently, each job can only give one item. If you need multiple items, you have two options:

1. Create a "starter kit" item that gives multiple items when used
2. Modify the server code to support an array of items:

```lua
giveItems = {'truckingtablet', 'trucker_license', 'fuel_card'}
```

### Conditional Items
To give items based on grade or other conditions, you'll need to modify `server/main.lua` to add custom logic.

## Support

If you have issues with job items:
1. Check the item exists in items.lua
2. Verify exact spelling in config
3. Test with a simple item like 'water' first
4. Check inventory has space
5. Restart the resource after config changes

---

**Note**: Always restart un-cityhall after changing config.lua:
```
restart un-cityhall
```
