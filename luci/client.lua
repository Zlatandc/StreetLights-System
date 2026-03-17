local lightingState = {
    mode = 'auto',
    preset = nil
}

local cache = {
    ped = 0,
    coords = nil,
    rainLevel = 0.0,
    hour = 12,
    zoneKey = nil,
    phase = nil,
    raining = false,
    mode = 'auto',
    preset = nil,
    currentModifier = nil,
    currentStrength = -1.0,
    lightsForcedOn = false,
    dirty = true
}

local function clamp(value, minValue, maxValue)
    if value < minValue then
        return minValue
    end

    if value > maxValue then
        return maxValue
    end

    return value
end

local function Lerp(a, b, t)
    return a + ((b - a) * t)
end

local function CheckWeather(rainLevel)
    if rainLevel and rainLevel > 0.10 then
        return true
    end

    return false
end

local function CheckTime(hour)
    local timeConfig = Config.TimeOfDay
    local currentHour = tonumber(hour) or 12

    if currentHour >= timeConfig.dayStart and currentHour < timeConfig.sunsetStart then
        return timeConfig.dayStrength, 'day'
    end

    if currentHour >= timeConfig.sunsetStart and currentHour < timeConfig.nightStart then
        local progress = (currentHour - timeConfig.sunsetStart) / (timeConfig.nightStart - timeConfig.sunsetStart)
        return Lerp(timeConfig.sunsetMinStrength, timeConfig.nightStrength, progress), 'sunset'
    end

    if currentHour >= timeConfig.dawnStart and currentHour < timeConfig.sunriseEnd then
        local progress = (currentHour - timeConfig.dawnStart) / (timeConfig.sunriseEnd - timeConfig.dawnStart)
        return Lerp(timeConfig.nightStrength, timeConfig.dawnEndStrength, progress), 'dawn'
    end

    return timeConfig.nightStrength, 'night'
end

-- Uses cached coordinates and squared distances to keep zone checks fast.
local function GetClosestZone(coords)
    local closestZone = nil
    local closestDistance = math.huge

    for _, zone in ipairs(Config.Zones) do
        local radius = zone.radius or Config.DefaultZoneRadius
        local dx = coords.x - zone.coords.x
        local dy = coords.y - zone.coords.y
        local dz = coords.z - zone.coords.z
        local distanceSquared = (dx * dx) + (dy * dy) + (dz * dz)

        if distanceSquared <= (radius * radius) and distanceSquared < closestDistance then
            closestDistance = distanceSquared
            closestZone = zone
        end
    end

    if closestZone then
        return closestZone
    end

    return {
        key = 'fallback',
        style = Config.DefaultZoneStyle
    }
end

local function GetActiveProfile(zone)
    if lightingState.mode == 'preset' and lightingState.preset and Config.Presets[lightingState.preset] then
        local preset = Config.Presets[lightingState.preset]
        return {
            modifier = preset.modifier,
            strength = 0.78,
            brightnessMultiplier = preset.brightnessMultiplier,
            transitionSpeed = preset.transitionSpeed
        }
    end

    return Config.ZoneStyles[zone.style] or Config.ZoneStyles[Config.DefaultZoneStyle]
end

local function SetArtificialLights(enabled)
    if cache.lightsForcedOn == enabled then
        return
    end

    SetArtificialLightsState(enabled)
    SetArtificialLightsStateAffectsVehicles(enabled)
    cache.lightsForcedOn = enabled
end

local function ClearLighting()
    if cache.currentModifier ~= nil then
        ClearTimecycleModifier()
        cache.currentModifier = nil
    end

    cache.currentStrength = -1.0
    SetArtificialLights(false)
end

-- Applies modifier changes only when values changed to prevent micro-stutter.
local function ApplyLightingPreset(modifier, strength, transitionSpeed)
    local finalStrength = clamp(strength, 0.0, 1.0)
    local lerpSpeed = clamp(transitionSpeed or 0.10, 0.03, 0.35)

    if finalStrength <= 0.01 or not modifier then
        ClearLighting()
        return
    end

    if cache.currentModifier ~= modifier then
        SetTimecycleModifier(modifier)
        cache.currentModifier = modifier
    end

    local baseStrength = cache.currentStrength
    if baseStrength < 0.0 then
        baseStrength = finalStrength
    else
        baseStrength = Lerp(baseStrength, finalStrength, lerpSpeed)
    end

    if math.abs(baseStrength - cache.currentStrength) > 0.01 then
        SetTimecycleModifierStrength(baseStrength)
        cache.currentStrength = baseStrength
    end

    SetArtificialLights(true)
end

local function BuildStateSignature(zoneKey, phase, raining)
    return string.format('%s|%s|%s|%s|%s', zoneKey, phase, tostring(raining), lightingState.mode, tostring(lightingState.preset))
end

local function UpdateCacheSnapshot()
    cache.ped = PlayerPedId()

    if cache.ped == 0 then
        cache.coords = nil
        return false
    end

    cache.coords = GetEntityCoords(cache.ped)
    cache.rainLevel = GetRainLevel() or 0.0
    cache.hour = GetClockHours() or 12
    return true
end

function UpdateLighting(forceUpdate)
    if not cache.coords then
        ClearLighting()
        return
    end

    local zone = GetClosestZone(cache.coords)
    local phaseStrength, phaseName = CheckTime(cache.hour)
    local rainingNow = CheckWeather(cache.rainLevel)
    local signature = BuildStateSignature(zone.key, phaseName, rainingNow)

    if not forceUpdate and not cache.dirty and signature == cache.lastSignature then
        return
    end

    cache.lastSignature = signature
    cache.zoneKey = zone.key
    cache.phase = phaseName
    cache.raining = rainingNow
    cache.mode = lightingState.mode
    cache.preset = lightingState.preset
    cache.dirty = false

    local profile = GetActiveProfile(zone)
    local brightness = profile.brightnessMultiplier or 1.0
    local strength = (profile.strength or 0.70) * brightness * phaseStrength

    if rainingNow then
        strength = strength * (Config.Weather.rainBrightnessBoost or 1.05)
    end

    local modifier = profile.modifier
    if rainingNow and Config.Weather.coolOverlayModifier then
        modifier = Config.Weather.coolOverlayModifier
    end

    ApplyLightingPreset(modifier, strength, profile.transitionSpeed)
end

RegisterNetEvent('streetlights:setLightingState', function(state)
    lightingState.mode = state and state.mode == 'preset' and 'preset' or 'auto'
    lightingState.preset = state and state.preset or nil
    cache.dirty = true

    if UpdateCacheSnapshot() then
        UpdateLighting(true)
    end
end)

AddEventHandler('onClientResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end

    TriggerServerEvent('streetlights:requestSync')
    cache.dirty = true

    if UpdateCacheSnapshot() then
        UpdateLighting(true)
    end
end)

AddEventHandler('onClientResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end

    ClearLighting()
end)

-- Heavy logic runs only every 5000 ms to avoid CPU spikes and FPS drops.
CreateThread(function()
    while true do
        Wait(Config.UpdateInterval or 5000)

        if UpdateCacheSnapshot() then
            UpdateLighting(false)
        else
            ClearLighting()
        end
    end
end)