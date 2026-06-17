local _, addon = ...

addon.defaultSettings = {
    enabled = true,
    arenaSettings = {
        graphicsShadowQuality = "2",
        graphicsLiquidDetail = "1",
        graphicsParticleDensity = "3",
        graphicsSSAO = "1",
        graphicsSunshafts = "1",
        graphicsTextureResolution = "3",
        graphicsProjectedTextures = "2",
        graphicsEnvironmentDetail = "1",
        graphicsGroundClutter = "1",
        graphicsViewDistance = "1",
    },
    normalSettings = {}
}

addon.cvarData = {
    { cvar = "graphicsShadowQuality", name = "Shadow Quality", type = "selection", options = {"Low", "Fair", "Good", "High", "Ultra", "Ultra High"} },
    { cvar = "graphicsLiquidDetail", name = "Liquid Detail", type = "selection", options = {"Low", "Fair", "Good", "Ultra"} },
    { cvar = "graphicsParticleDensity", name = "Particle Density", type = "selection", options = {"Low", "Fair", "Good", "High", "Ultra", "Ultra High"} },
    { cvar = "graphicsSSAO", name = "SSAO", type = "selection", options = {"Disabled", "Low", "Good", "High", "Ultra"} },
    { cvar = "graphicsSunshafts", name = "Sunshafts", type = "selection", options = {"Disabled", "Low", "Good", "High"} },
    { cvar = "graphicsTextureResolution", name = "Texture Resolution", type = "selection", options = {"Low", "Fair", "High"} },
    { cvar = "graphicsProjectedTextures", name = "Projected Textures", type = "selection", options = {"Disabled", "Enabled"} },
    { cvar = "graphicsEnvironmentDetail", name = "Environment Detail", type = "slider", min = 1, max = 10 },
    { cvar = "graphicsGroundClutter", name = "Ground Clutter", type = "slider", min = 1, max = 10 },
    { cvar = "graphicsViewDistance", name = "View Distance", type = "slider", min = 1, max = 10 },
}
