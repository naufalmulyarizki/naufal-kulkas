local QBCore = exports['qb-core']:GetCoreObject()
local Config = require 'shared.config'

local function SendWebhook(webhook, title, description)
    local embed = {
        {
            ["title"] = title,
            ["description"] = description,
            ["color"] = 3447003,
            ["footer"] = {
                ["text"] = "Log Kulkas • " .. os.date("%Y-%m-%d %H:%M:%S")
            },
        }
    }
    PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({username = "Log Kulkas", embeds = embed}), { ['Content-Type'] = 'application/json' })
end

function StoreItemDurability(source, inventory, slot, metadata)
    CreateThread(function()
        Wait(10)
        
        if metadata.degrade then
            local currentTime = os.time()

            if metadata.durability <= currentTime then
                local storedMetadata = {
                    _stored_remaining = 0,
                    _stored_degrade = metadata.degrade,
                    _stored_time = currentTime,
                    description = string.format(
                        "Disimpan pada: %s\nStatus: Sudah Kedaluwarsa", 
                        os.date("%Y-%m-%d %H:%M:%S", currentTime)
                    )
                }
                exports.ox_inventory:SetMetadata(inventory, slot, storedMetadata)
            else
                local remainingTime = metadata.durability - currentTime
                local storedMetadata = {
                    _stored_remaining = remainingTime,
                    _stored_degrade = metadata.degrade,
                    _stored_time = currentTime,
                    description = string.format(
                        "Disimpan pada: %s\nKedaluwarsa awal: %s\nPenurunan Kadaluarsa: %s minutes", 
                        os.date("%Y-%m-%d %H:%M:%S", currentTime),
                        os.date("%Y-%m-%d %H:%M:%S", metadata.durability),
                        metadata.degrade
                    )
                }
                exports.ox_inventory:SetMetadata(inventory, slot, storedMetadata)
            end
        end
    end)
end

function RestoreItemDurability(source, inventory, slot, metadata)
    CreateThread(function()
        Wait(10)     
        if metadata._stored_remaining and metadata._stored_degrade then
            if metadata._stored_remaining <= 0 then
                local newMetadata = {
                    durability = 0,
                    degrade = metadata._stored_degrade
                }
                exports.ox_inventory:SetMetadata(inventory, slot, newMetadata)
            else
                local currentTime = os.time()
                local newDurability = currentTime + metadata._stored_remaining
                local newMetadata = {
                    durability = newDurability,
                    degrade = metadata._stored_degrade
                }
                exports.ox_inventory:SetMetadata(inventory, slot, newMetadata)
            end
        end
    end)
end

CreateThread(function()
    if not Config or not Config.Job then return end

    for JobName, stashes in pairs(Config.Job) do
        for _, stashData in ipairs(stashes) do
            if stashData.name and stashData.label and stashData.slots and stashData.weight then
                exports.ox_inventory:RegisterStash(stashData.name, stashData.label, stashData.slots, stashData.weight, nil, JobName)
            end
        end
    end

    exports.ox_inventory:registerHook('swapItems', function(payload)
        if payload.fromType == 'player' and payload.toType == 'stash' then
            for JobName, stashes in pairs(Config.Job) do
                for _, stashData in ipairs(stashes) do
                    if stashData.name == payload.toInventory then
                        local Player = QBCore.Functions.GetPlayer(payload.source)
                        if not Player then return false end
                        
                        if Player.PlayerData.job.name == JobName and Player.PlayerData.job.grade.level >= stashData.deposit then
                            -- Whitelist: hanya item yang ada di allowedItems yang boleh dideposit
                            if stashData.allowedItems and payload.fromSlot and payload.fromSlot.name then
                                local allowed = false
                                for _, name in ipairs(stashData.allowedItems) do
                                    if name == payload.fromSlot.name then
                                        allowed = true
                                        break
                                    end
                                end
                                if not allowed then
                                    return false
                                end
                            end
                            
                            if payload.fromSlot.metadata then
                                StoreItemDurability(payload.source, payload.toInventory, payload.toSlot, payload.fromSlot.metadata)
                            end
                            
                            local description = string.format("**Player:** %s (%s)\n**Action:** Deposit\n**Item:** %s\n**Amount:** %s\n**Job:** %s\n**Grade:** %s",
                                Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname,
                                Player.PlayerData.citizenid,
                                payload.fromSlot.name,
                                payload.count,
                                JobName,
                                Player.PlayerData.job.grade.name
                            )
                            SendWebhook(Config.Webhooks[JobName][stashData.name], "Item Deposit", description)
                            return true
                        end
                        return false
                    end
                end
            end

        elseif payload.fromType == 'stash' and payload.toType == 'player' then
            for JobName, stashes in pairs(Config.Job) do
                for _, stashData in ipairs(stashes) do
                    if stashData.name == payload.fromInventory then
                        local Player = QBCore.Functions.GetPlayer(payload.source)
                        if not Player then return false end
                        
                        if Player.PlayerData.job.name == JobName and Player.PlayerData.job.grade.level >= stashData.withdraw then
                            -- Cek item diblokir untuk withdraw (hanya jika item terverifikasi)
                            if stashData.blockedItems and payload.fromSlot and payload.fromSlot.name then
                                local isVerified = false
                                if payload.fromSlot.metadata then
                                    local v = payload.fromSlot.metadata.verified
                                    isVerified = (v == true or v == 1 or v == 'true')
                                end
                                if isVerified then
                                    for _, blocked in ipairs(stashData.blockedItems) do
                                        if blocked == payload.fromSlot.name then
                                            return false
                                        end
                                    end
                                end
                            end
                            if payload.fromSlot.metadata then
                                RestoreItemDurability(payload.source, payload.toInventory, payload.toSlot, payload.fromSlot.metadata)
                            end
                            
                            local description = string.format("**Player:** %s (%s)\n**Action:** Withdraw\n**Item:** %s\n**Amount:** %s\n**Job:** %s\n**Grade:** %s",
                                Player.PlayerData.charinfo.firstname .. " " .. Player.PlayerData.charinfo.lastname,
                                Player.PlayerData.citizenid,
                                payload.fromSlot.name,
                                payload.count,
                                JobName,
                                Player.PlayerData.job.grade.name
                            )
                            SendWebhook(Config.Webhooks[JobName][stashData.name], "Item Withdraw", description)
                            return true
                        end
                        return false
                    end
                end
            end
        end
    end, {
        print = false
    })
end)