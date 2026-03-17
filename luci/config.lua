Config = {}

local function rgb(r, g, b)
    return {
        r = r,
        g = g,
        b = b
    }
end

local function palette(...)
    return { ... }
end

local function zoneStyle(label, modifier, strength, brightnessMultiplier, distanceMultiplier, transitionSpeed, overlayStrength, defaultRgb, rgbEnabled, rgbPalette)
    return {
        label = label,
        modifier = modifier,
        strength = strength,
        brightnessMultiplier = brightnessMultiplier,
        distanceMultiplier = distanceMultiplier,
        transitionSpeed = transitionSpeed,
        overlayStrength = overlayStrength,
        defaultRgb = defaultRgb,
        rgbEnabled = rgbEnabled,
        rgbPalette = rgbPalette
    }
end

Config.UpdateInterval = 5000
Config.BlendTick = 150
Config.DefaultZoneRadius = 550.0

-- Global night progression. Day stays mostly neutral, sunset and dawn fade in and out.
Config.TimeOfDay = {
    dayStart = 7.0,
    sunsetStart = 18.0,
    nightStart = 20.0,
    dawnStart = 5.0,
    sunriseEnd = 7.0,
    sunsetMinStrength = 0.25,
    dawnEndStrength = 0.10,
    dayStrength = 0.0,
    nightStrength = 1.0
}

-- Weather reacts by pushing the scene cooler and slightly brighter.
Config.Weather = {
    rainBrightnessBoost = 1.08,
    rainDistanceBoost = 1.10,
    rainOverlayStrength = 0.12,
    coolTint = rgb(180, 215, 255),
    coolOverlayModifier = 'glasses_blue'
}

-- Subtle automatic RGB cycling used at night for cinematic lighting.
Config.RgbTransition = {
    enabled = true,
    speed = 0.025,
    overlayStrength = 0.18,
    palette = palette(
        rgb(58, 92, 185),
        rgb(123, 92, 182),
        rgb(230, 240, 255)
    )
}

-- Each zone style is editable and can tune its own cinematic response.
Config.ZoneStyles = {
    downtown = zoneStyle('Downtown LS', 'int_extlight_large', 0.78, 1.18, 1.16, 0.10, 0.16, rgb(200, 225, 255), true, palette(rgb(70, 120, 220), rgb(120, 95, 185), rgb(230, 240, 255))),
    vinewood = zoneStyle('Vinewood', 'int_extlight_large', 0.72, 1.12, 1.08, 0.08, 0.12, rgb(235, 232, 220), true, palette(rgb(185, 205, 255), rgb(220, 215, 235), rgb(255, 244, 230))),
    vinewood_hills = zoneStyle('Vinewood Hills', 'cinema', 0.64, 1.00, 0.96, 0.07, 0.08, rgb(225, 223, 215), false, nil),
    mirror_park = zoneStyle('Mirror Park', 'tunnel', 0.62, 0.98, 0.94, 0.07, 0.08, rgb(220, 228, 240), true, palette(rgb(150, 185, 255), rgb(206, 184, 220), rgb(235, 240, 248))),
    del_perro = zoneStyle('Del Perro', 'int_extlight_large', 0.70, 1.08, 1.10, 0.08, 0.14, rgb(215, 230, 255), true, palette(rgb(90, 130, 215), rgb(120, 105, 188), rgb(235, 244, 255))),
    vespucci = zoneStyle('Vespucci', 'glasses_blue', 0.68, 1.06, 1.05, 0.09, 0.18, rgb(165, 205, 255), true, palette(rgb(55, 100, 210), rgb(110, 95, 185), rgb(220, 236, 255))),
    la_mesa = zoneStyle('La Mesa', 'glasses_yellow', 0.66, 1.04, 1.03, 0.08, 0.10, rgb(244, 218, 160), false, nil),
    industrial_port = zoneStyle('Industrial Port', 'glasses_brown', 0.74, 1.10, 1.12, 0.09, 0.10, rgb(255, 182, 98), false, nil),
    airport = zoneStyle('Airport', 'int_extlight_large', 0.74, 1.14, 1.18, 0.10, 0.12, rgb(210, 228, 255), true, palette(rgb(95, 138, 225), rgb(130, 108, 194), rgb(238, 244, 255))),
    cypress_flats = zoneStyle('Cypress Flats', 'glasses_brown', 0.70, 1.08, 1.08, 0.08, 0.08, rgb(250, 190, 118), false, nil),
    highways = zoneStyle('Highways', 'int_extlight_large', 0.82, 1.24, 1.26, 0.11, 0.14, rgb(222, 236, 255), true, palette(rgb(72, 112, 222), rgb(112, 96, 196), rgb(244, 248, 255))),
    great_ocean = zoneStyle('Great Ocean Highway', 'tunnel', 0.67, 1.02, 1.12, 0.08, 0.10, rgb(225, 232, 238), true, palette(rgb(88, 135, 215), rgb(122, 105, 178), rgb(236, 240, 246))),
    sandy_shores = zoneStyle('Sandy Shores', 'glasses_yellow', 0.69, 1.10, 1.08, 0.08, 0.08, rgb(255, 219, 145), false, nil),
    grapeseed = zoneStyle('Grapeseed', 'tunnel', 0.58, 0.94, 0.92, 0.06, 0.06, rgb(228, 222, 205), false, nil),
    paleto_bay = zoneStyle('Paleto Bay', 'tunnel', 0.60, 0.96, 0.96, 0.06, 0.06, rgb(220, 226, 230), false, nil),
    harmony = zoneStyle('Harmony', 'glasses_yellow', 0.63, 1.00, 0.98, 0.07, 0.08, rgb(252, 214, 135), false, nil),
    zancudo = zoneStyle('Zancudo Area', 'glasses_blue', 0.68, 1.04, 1.06, 0.08, 0.12, rgb(190, 220, 255), true, palette(rgb(70, 112, 210), rgb(104, 96, 176), rgb(228, 238, 255))),
    mount_chiliad = zoneStyle('Mount Chiliad', 'glasses_blue', 0.61, 0.94, 0.98, 0.07, 0.10, rgb(185, 212, 255), false, nil),
    tataviam = zoneStyle('Tataviam Mountains', 'glasses_purple', 0.62, 0.96, 0.98, 0.07, 0.10, rgb(195, 180, 225), true, palette(rgb(82, 118, 208), rgb(128, 92, 188), rgb(220, 224, 240))),
    desert_roads = zoneStyle('Desert Roads', 'glasses_yellow', 0.64, 1.02, 1.02, 0.07, 0.08, rgb(248, 212, 138), false, nil)
}

-- Presets override automatic zoning and are synchronized by the server.
Config.Presets = {
    preset1 = {
        label = 'Ultra White LED',
        modifier = 'int_extlight_large',
        rgb = rgb(240, 245, 255),
        brightnessMultiplier = 1.28,
        distanceMultiplier = 1.24,
        transitionSpeed = 0.12,
        overlayStrength = 0.12,
        rgbEnabled = true,
        rgbPalette = palette(rgb(180, 205, 255), rgb(210, 220, 255), rgb(245, 248, 255))
    },
    preset2 = {
        label = 'Cyberpunk Blue',
        modifier = 'glasses_blue',
        rgb = rgb(80, 140, 255),
        brightnessMultiplier = 1.18,
        distanceMultiplier = 1.14,
        transitionSpeed = 0.11,
        overlayStrength = 0.20,
        rgbEnabled = true,
        rgbPalette = palette(rgb(48, 95, 215), rgb(76, 120, 240), rgb(120, 170, 255))
    },
    preset3 = {
        label = 'Sodium Orange',
        modifier = 'glasses_brown',
        rgb = rgb(255, 176, 86),
        brightnessMultiplier = 1.10,
        distanceMultiplier = 1.08,
        transitionSpeed = 0.10,
        overlayStrength = 0.08,
        rgbEnabled = false,
        rgbPalette = nil
    },
    preset4 = {
        label = 'Neon Purple',
        modifier = 'glasses_purple',
        rgb = rgb(186, 115, 255),
        brightnessMultiplier = 1.12,
        distanceMultiplier = 1.06,
        transitionSpeed = 0.12,
        overlayStrength = 0.18,
        rgbEnabled = true,
        rgbPalette = palette(rgb(100, 76, 212), rgb(142, 96, 230), rgb(202, 144, 255))
    },
    preset5 = {
        label = 'Toxic Green',
        modifier = 'glasses_green',
        rgb = rgb(110, 255, 140),
        brightnessMultiplier = 1.05,
        distanceMultiplier = 1.02,
        transitionSpeed = 0.10,
        overlayStrength = 0.16,
        rgbEnabled = false,
        rgbPalette = nil
    },
    preset6 = {
        label = 'Emergency Red',
        modifier = 'glasses_red',
        rgb = rgb(255, 90, 90),
        brightnessMultiplier = 1.08,
        distanceMultiplier = 1.04,
        transitionSpeed = 0.14,
        overlayStrength = 0.20,
        rgbEnabled = false,
        rgbPalette = nil
    },
    preset7 = {
        label = 'Desert Yellow',
        modifier = 'glasses_yellow',
        rgb = rgb(255, 214, 120),
        brightnessMultiplier = 1.10,
        distanceMultiplier = 1.05,
        transitionSpeed = 0.09,
        overlayStrength = 0.08,
        rgbEnabled = false,
        rgbPalette = nil
    },
    preset8 = {
        label = 'Ice Blue',
        modifier = 'glasses_blue',
        rgb = rgb(180, 228, 255),
        brightnessMultiplier = 1.18,
        distanceMultiplier = 1.10,
        transitionSpeed = 0.11,
        overlayStrength = 0.16,
        rgbEnabled = true,
        rgbPalette = palette(rgb(120, 178, 255), rgb(170, 215, 255), rgb(235, 246, 255))
    },
    preset9 = {
        label = 'Sunset Pink',
        modifier = 'glasses_purple',
        rgb = rgb(255, 156, 210),
        brightnessMultiplier = 1.06,
        distanceMultiplier = 1.00,
        transitionSpeed = 0.10,
        overlayStrength = 0.14,
        rgbEnabled = false,
        rgbPalette = nil
    },
    preset10 = {
        label = 'Neutral Realistic',
        modifier = 'tunnel',
        rgb = rgb(224, 228, 230),
        brightnessMultiplier = 1.00,
        distanceMultiplier = 1.00,
        transitionSpeed = 0.08,
        overlayStrength = 0.06,
        rgbEnabled = false,
        rgbPalette = nil
    }
}

-- Automatic coordinate-driven zone assignments.
Config.Zones = {
    { key = 'downtown_ls', label = 'Downtown LS', coords = vector3(215.0, -915.0, 30.0), radius = 650.0, style = 'downtown' },
    { key = 'vinewood', label = 'Vinewood', coords = vector3(320.0, 250.0, 105.0), radius = 600.0, style = 'vinewood' },
    { key = 'vinewood_hills', label = 'Vinewood Hills', coords = vector3(-45.0, 880.0, 235.0), radius = 700.0, style = 'vinewood_hills' },
    { key = 'mirror_park', label = 'Mirror Park', coords = vector3(1125.0, -515.0, 64.0), radius = 425.0, style = 'mirror_park' },
    { key = 'del_perro', label = 'Del Perro', coords = vector3(-1470.0, -650.0, 29.0), radius = 550.0, style = 'del_perro' },
    { key = 'vespucci', label = 'Vespucci', coords = vector3(-1180.0, -1150.0, 6.0), radius = 650.0, style = 'vespucci' },
    { key = 'la_mesa', label = 'La Mesa', coords = vector3(805.0, -1015.0, 26.0), radius = 500.0, style = 'la_mesa' },
    { key = 'industrial_port', label = 'Industrial Port', coords = vector3(1035.0, -3055.0, 6.0), radius = 850.0, style = 'industrial_port' },
    { key = 'airport', label = 'Airport', coords = vector3(-1045.0, -2730.0, 20.0), radius = 900.0, style = 'airport' },
    { key = 'cypress_flats', label = 'Cypress Flats', coords = vector3(1020.0, -2190.0, 31.0), radius = 600.0, style = 'cypress_flats' },
    { key = 'highways', label = 'Highways', coords = vector3(1230.0, -1400.0, 60.0), radius = 1100.0, style = 'highways' },
    { key = 'great_ocean', label = 'Great Ocean Highway', coords = vector3(-2205.0, 4255.0, 48.0), radius = 1400.0, style = 'great_ocean' },
    { key = 'sandy_shores', label = 'Sandy Shores', coords = vector3(1860.0, 3705.0, 33.0), radius = 850.0, style = 'sandy_shores' },
    { key = 'grapeseed', label = 'Grapeseed', coords = vector3(1685.0, 4865.0, 42.0), radius = 700.0, style = 'grapeseed' },
    { key = 'paleto_bay', label = 'Paleto Bay', coords = vector3(-120.0, 6395.0, 32.0), radius = 900.0, style = 'paleto_bay' },
    { key = 'harmony', label = 'Harmony', coords = vector3(560.0, 2735.0, 42.0), radius = 650.0, style = 'harmony' },
    { key = 'zancudo', label = 'Zancudo Area', coords = vector3(-2075.0, 3035.0, 32.0), radius = 850.0, style = 'zancudo' },
    { key = 'mount_chiliad', label = 'Mount Chiliad', coords = vector3(493.0, 5585.0, 795.0), radius = 1200.0, style = 'mount_chiliad' },
    { key = 'tataviam', label = 'Tataviam Mountains', coords = vector3(2580.0, 1460.0, 255.0), radius = 950.0, style = 'tataviam' },
    { key = 'desert_roads', label = 'Desert Roads', coords = vector3(2450.0, 3120.0, 48.0), radius = 1100.0, style = 'desert_roads' }
}

Config.DefaultZoneStyle = 'highways'