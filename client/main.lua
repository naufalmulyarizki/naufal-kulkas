local QBCore = exports['qb-core']:GetCoreObject()
local Config = require 'shared.config'

local function openStash(data)
    if not data or not data.name then return end
    exports.ox_inventory:openInventory('stash', data.name)
end

CreateThread(function()
    for JobName, stashes in pairs(Config.Job) do
        for _, stashData in ipairs(stashes) do
            exports.ox_target:addBoxZone({
                coords = stashData.coords,
                size = vec3(1.5, 1.5, 1.5),
                rotation = 0,
                debug = false,
                options = {
                    {
                        name = stashData.name,
                        label = stashData.label,
                        icon = 'fa-solid fa-box-open',
                        canInteract = function()
                            local Player = QBCore.Functions.GetPlayerData()
                            return Player.job.name == JobName and Player.job.grade.level >= stashData.access and Player.job.onduty
                        end,
                        onSelect = function(data)
                            openStash(data)
                        end,
                    },
                },
            })
        end
    end
end)