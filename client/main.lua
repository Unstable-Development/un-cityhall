local QBCore = exports['qb-core']:GetCoreObject()
local isMenuOpen = false
local spawnedPeds = {}

-- Create blips
CreateThread(function()
    for _, cityhall in ipairs(Config.Cityhalls) do
        if cityhall.showBlip then
            local blip = AddBlipForCoord(cityhall.coords.x, cityhall.coords.y, cityhall.coords.z)
            SetBlipSprite(blip, cityhall.blipData.sprite)
            SetBlipDisplay(blip, cityhall.blipData.display)
            SetBlipScale(blip, cityhall.blipData.scale)
            SetBlipColour(blip, cityhall.blipData.colour)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentString(cityhall.blipData.title)
            EndTextCommandSetBlipName(blip)
        end
    end
end)

-- Spawn peds
CreateThread(function()
    for i, pedConfig in ipairs(Config.Peds) do
        -- Request model
        local model = GetHashKey(pedConfig.model)
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(10)
        end
        
        -- Spawn ped
        local ped = CreatePed(0, model, pedConfig.coords.x, pedConfig.coords.y, pedConfig.coords.z - 1.0, pedConfig.coords.w, false, false)
        FreezeEntityPosition(ped, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        
        -- Set scenario
        if pedConfig.scenario then
            TaskStartScenarioInPlace(ped, pedConfig.scenario, 0, true)
        end
        
        -- Add to qb-target
        exports['qb-target']:AddTargetEntity(ped, {
            options = {
                {
                    type = 'client',
                    event = 'un-cityhall:client:openMenu',
                    icon = 'fas fa-briefcase',
                    label = 'City Services',
                }
            },
            distance = pedConfig.targetDistance or 2.0
        })
        
        spawnedPeds[#spawnedPeds + 1] = ped
    end
end)

-- Open menu event
RegisterNetEvent('un-cityhall:client:openMenu', function()
    if isMenuOpen then return end
    isMenuOpen = true
    
    -- Get player data
    QBCore.Functions.TriggerCallback('un-cityhall:server:getPlayerJobs', function(playerData)
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'openMenu',
            playerData = playerData,
            availableJobs = Config.AvailableJobs,
            useMultiJob = Config.UseMultiJob
        })
    end)
end)

-- Close menu
RegisterNUICallback('closeMenu', function(_, cb)
    SetNuiFocus(false, false)
    isMenuOpen = false
    cb('ok')
end)

-- Get jobs
RegisterNUICallback('getJobs', function(_, cb)
    QBCore.Functions.TriggerCallback('un-cityhall:server:getPlayerJobs', function(playerData)
        cb({
            playerData = playerData,
            availableJobs = Config.AvailableJobs,
            useMultiJob = Config.UseMultiJob
        })
    end)
end)

-- Take job
RegisterNUICallback('takeJob', function(data, cb)
    QBCore.Functions.TriggerCallback('un-cityhall:server:takeJob', function(success, message)
        cb({ success = success, message = message })
        
        if success then
            -- Refresh the menu after a short delay
            SetTimeout(1000, function()
                QBCore.Functions.TriggerCallback('un-cityhall:server:getPlayerJobs', function(playerData)
                    SendNUIMessage({
                        action = 'updatePlayerData',
                        playerData = playerData
                    })
                end)
            end)
        end
    end, data.jobName)
end)

-- Quit job
RegisterNUICallback('quitJob', function(data, cb)
    QBCore.Functions.TriggerCallback('un-cityhall:server:quitJob', function(success, message)
        cb({ success = success, message = message })
        
        if success then
            -- Refresh the menu after a short delay
            SetTimeout(1000, function()
                QBCore.Functions.TriggerCallback('un-cityhall:server:getPlayerJobs', function(playerData)
                    SendNUIMessage({
                        action = 'updatePlayerData',
                        playerData = playerData
                    })
                end)
            end)
        end
    end, data.jobName)
end)

-- Switch job (multi-job only)
RegisterNUICallback('switchJob', function(data, cb)
    QBCore.Functions.TriggerCallback('un-cityhall:server:switchJob', function(success, message)
        cb({ success = success, message = message })
        
        if success then
            -- Refresh the menu after a short delay
            SetTimeout(1000, function()
                QBCore.Functions.TriggerCallback('un-cityhall:server:getPlayerJobs', function(playerData)
                    SendNUIMessage({
                        action = 'updatePlayerData',
                        playerData = playerData
                    })
                end)
            end)
        end
    end, data.jobName)
end)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    
    -- Close menu if open
    if isMenuOpen then
        SetNuiFocus(false, false)
        isMenuOpen = false
    end
    
    -- Delete spawned peds
    for _, ped in ipairs(spawnedPeds) do
        if DoesEntityExist(ped) then
            DeleteEntity(ped)
        end
    end
end)

-- Debug command
RegisterCommand('cityhall', function()
    TriggerEvent('un-cityhall:client:openMenu')
end)
