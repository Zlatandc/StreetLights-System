local activeLightingState = {
    mode = 'auto',
    preset = nil
}

-- Pushes the active lighting state to one player or every connected client.
local function syncLightingState(target)
    TriggerClientEvent('streetlights:setLightingState', target or -1, activeLightingState)
end

-- Applies a synchronized preset override.
local function setPresetOverride(source, presetKey)
    if not Config.Presets[presetKey] then
        return
    end

    activeLightingState.mode = 'preset'
    activeLightingState.preset = presetKey
    syncLightingState(-1)

    print(('[streetlights] %s enabled %s.'):format(source == 0 and 'Console' or ('Player ' .. source), Config.Presets[presetKey].label))
end

-- Restores automatic zone-based lighting.
local function setAutomaticMode(source)
    activeLightingState.mode = 'auto'
    activeLightingState.preset = nil
    syncLightingState(-1)

    print(('[streetlights] %s restored automatic zone lighting.'):format(source == 0 and 'Console' or ('Player ' .. source)))
end

for index = 1, 10 do
    local presetKey = ('preset%d'):format(index)
    local commandName = ('lights_preset%d'):format(index)

    RegisterCommand(commandName, function(source)
        setPresetOverride(source, presetKey)
    end, false)
end

RegisterCommand('lights_auto', function(source)
    setAutomaticMode(source)
end, false)

-- New clients request the current server-controlled mode when their resource starts.
RegisterNetEvent('streetlights:requestSync', function()
    syncLightingState(source)
end)

-- Re-broadcast the current state after a resource restart so all clients remain aligned.
AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end

    CreateThread(function()
        Wait(1000)
        syncLightingState(-1)
    end)
end)