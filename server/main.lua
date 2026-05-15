local QBCore = exports['qb-core']:GetCoreObject()

-- Helper function to check if player has a job in multijob system
local function PlayerHasJob(cid, jobName)
    if not Config.UseMultiJob then return false end
    
    local result = MySQL.query.await('SELECT * FROM save_jobs WHERE cid = ? AND job = ?', { cid, jobName })
    return result and #result > 0
end

-- Helper function to get player's job count
local function GetJobCount(cid)
    if not Config.UseMultiJob then return 1 end
    
    local result = MySQL.query.await('SELECT COUNT(*) as jobCount FROM save_jobs WHERE cid = ?', { cid })
    return result and result[1] and result[1].jobCount or 0
end

-- Get player jobs callback
QBCore.Functions.CreateCallback('un-cityhall:server:getPlayerJobs', function(source, cb)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then 
        cb(nil)
        return 
    end
    
    local playerJobs = {}
    
    if Config.UseMultiJob then
        -- Get all jobs from save_jobs table
        local result = MySQL.query.await('SELECT * FROM save_jobs WHERE cid = ?', { Player.PlayerData.citizenid })
        
        if result then
            for _, v in pairs(result) do
                local job = QBCore.Shared.Jobs[v.job]
                if job then
                    local grade = job.grades[tostring(v.grade)]
                    if grade then
                        playerJobs[#playerJobs + 1] = {
                            job = v.job,
                            jobLabel = job.label,
                            grade = v.grade,
                            gradeLabel = grade.name,
                            salary = grade.payment,
                            isCurrent = Player.PlayerData.job.name == v.job
                        }
                    end
                end
            end
        end
    else
        -- Single job mode - only show current job
        if Player.PlayerData.job.name ~= 'unemployed' then
            local job = QBCore.Shared.Jobs[Player.PlayerData.job.name]
            if job then
                playerJobs[#playerJobs + 1] = {
                    job = Player.PlayerData.job.name,
                    jobLabel = job.label,
                    grade = Player.PlayerData.job.grade.level,
                    gradeLabel = Player.PlayerData.job.grade.name,
                    salary = Player.PlayerData.job.payment,
                    isCurrent = true
                }
            end
        end
    end
    
    cb({
        name = Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname,
        citizenid = Player.PlayerData.citizenid,
        currentJob = Player.PlayerData.job.name,
        currentJobLabel = Player.PlayerData.job.label,
        jobs = playerJobs,
        jobCount = #playerJobs,
        maxJobs = Config.MaxJobs
    })
end)

-- Take job callback
QBCore.Functions.CreateCallback('un-cityhall:server:takeJob', function(source, cb, jobName)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then 
        cb(false, 'Player not found')
        return 
    end
    
    -- Check if job exists
    if not Config.AvailableJobs[jobName] then
        cb(false, 'Job not found')
        return
    end
    
    -- Check if job exists in QBCore
    if not QBCore.Shared.Jobs[jobName] then
        cb(false, 'Job not configured in QBCore')
        return
    end
    
    local cid = Player.PlayerData.citizenid
    local defaultGrade = Config.AvailableJobs[jobName].defaultGrade or 0
    
    if Config.UseMultiJob then
        -- Check if player already has this job
        if PlayerHasJob(cid, jobName) then
            cb(false, 'You already have this job')
            return
        end
        
        -- Check job count limit
        local jobCount = GetJobCount(cid)
        if jobCount >= Config.MaxJobs then
            cb(false, 'You have reached the maximum number of jobs (' .. Config.MaxJobs .. ')')
            return
        end
        
        -- Add job to save_jobs table
        MySQL.insert.await('INSERT INTO save_jobs (cid, job, grade) VALUES (?, ?, ?)', {
            cid,
            jobName,
            defaultGrade
        })
        
        -- Set as current job
        Player.Functions.SetJob(jobName, defaultGrade)
        Player.Functions.SetJobDuty(false)
        
        -- Give job item if configured
        local jobConfig = Config.AvailableJobs[jobName]
        if jobConfig.giveItem then
            Player.Functions.AddItem(jobConfig.giveItem, 1)
            TriggerClientEvent('inventory:client:ItemBox', source, QBCore.Shared.Items[jobConfig.giveItem], 'add')
        end
        
        cb(true, 'You have been hired as ' .. Config.AvailableJobs[jobName].label)
    else
        -- Single job mode - just set the job
        Player.Functions.SetJob(jobName, defaultGrade)
        Player.Functions.SetJobDuty(false)
        
        -- Give job item if configured
        local jobConfig = Config.AvailableJobs[jobName]
        if jobConfig.giveItem then
            Player.Functions.AddItem(jobConfig.giveItem, 1)
            TriggerClientEvent('inventory:client:ItemBox', source, QBCore.Shared.Items[jobConfig.giveItem], 'add')
        end
        
        cb(true, 'You are now working as ' .. Config.AvailableJobs[jobName].label)
    end
end)

-- Quit job callback
QBCore.Functions.CreateCallback('un-cityhall:server:quitJob', function(source, cb, jobName)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then 
        cb(false, 'Player not found')
        return 
    end
    
    local cid = Player.PlayerData.citizenid
    
    if Config.UseMultiJob then
        -- Check if player has this job
        if not PlayerHasJob(cid, jobName) then
            cb(false, 'You don\'t have this job')
            return
        end
        
        -- Remove from save_jobs
        MySQL.query.await('DELETE FROM save_jobs WHERE cid = ? AND job = ?', { cid, jobName })
        
        -- Remove job item if configured
        local jobConfig = Config.AvailableJobs[jobName]
        if jobConfig and jobConfig.giveItem and jobConfig.removeOnQuit then
            Player.Functions.RemoveItem(jobConfig.giveItem, 1)
            TriggerClientEvent('inventory:client:ItemBox', source, QBCore.Shared.Items[jobConfig.giveItem], 'remove')
        end
        
        -- If it's their current job, set to unemployed
        if Player.PlayerData.job.name == jobName then
            Player.Functions.SetJob('unemployed', 0)
        end
        
        cb(true, 'You have quit your job as ' .. (Config.AvailableJobs[jobName] and Config.AvailableJobs[jobName].label or jobName))
    else
        -- Single job mode - set to unemployed
        if Player.PlayerData.job.name == jobName then
            -- Remove job item if configured
            local jobConfig = Config.AvailableJobs[jobName]
            if jobConfig and jobConfig.giveItem and jobConfig.removeOnQuit then
                Player.Functions.RemoveItem(jobConfig.giveItem, 1)
                TriggerClientEvent('inventory:client:ItemBox', source, QBCore.Shared.Items[jobConfig.giveItem], 'remove')
            end
            
            Player.Functions.SetJob('unemployed', 0)
            cb(true, 'You have quit your job')
        else
            cb(false, 'You don\'t have this job')
        end
    end
end)

-- Switch job callback (multi-job only)
QBCore.Functions.CreateCallback('un-cityhall:server:switchJob', function(source, cb, jobName)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then 
        cb(false, 'Player not found')
        return 
    end
    
    if not Config.UseMultiJob then
        cb(false, 'Multi-job system is not enabled')
        return
    end
    
    local cid = Player.PlayerData.citizenid
    
    -- Check if player has this job
    local result = MySQL.query.await('SELECT * FROM save_jobs WHERE cid = ? AND job = ?', { cid, jobName })
    
    if not result or #result == 0 then
        cb(false, 'You don\'t have this job')
        return
    end
    
    -- Check if already current job
    if Player.PlayerData.job.name == jobName then
        cb(false, 'This is already your current job')
        return
    end
    
    local grade = result[1].grade
    
    -- Set as current job
    Player.Functions.SetJob(jobName, grade)
    Player.Functions.SetJobDuty(false)
    
    local jobLabel = Config.AvailableJobs[jobName] and Config.AvailableJobs[jobName].label or jobName
    cb(true, 'You are now working as ' .. jobLabel)
end)
