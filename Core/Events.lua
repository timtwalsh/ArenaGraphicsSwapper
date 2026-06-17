local _, addon = ...

local frame = CreateFrame("Frame")
addon.isInArenaMode = false

function addon:PopulateNormalSettingsOnFirstLoad()
    if not ArenaGraphicsSwapperDB.normalSettings then
        ArenaGraphicsSwapperDB.normalSettings = {}
    end
    
    local needsInit = false
    for _, data in ipairs(addon.cvarData) do
        if not ArenaGraphicsSwapperDB.normalSettings[data.cvar] then
            needsInit = true
            break
        end
    end
    
    if needsInit then
        for _, data in ipairs(addon.cvarData) do
            ArenaGraphicsSwapperDB.normalSettings[data.cvar] = GetCVar(data.cvar)
        end
    end
end

function addon:ApplyArenaSettings()
    if not ArenaGraphicsSwapperDB.enabled then return end
    if self.isInArenaMode then return end
    
    self.isInArenaMode = true
    print("|cff00ff00[Arena Graphics Swapper]|r Applying arena graphics settings...")
    
    for cvar, value in pairs(ArenaGraphicsSwapperDB.arenaSettings) do
        SetCVar(cvar, value)
    end
end

function addon:RestoreWorldSettings()
    if not self.isInArenaMode then return end
    
    self.isInArenaMode = false
    print("|cff00ff00[Arena Graphics Swapper]|r Restoring world graphics settings...")
    
    for cvar, value in pairs(ArenaGraphicsSwapperDB.normalSettings) do
        if value then
            SetCVar(cvar, value)
        end
    end
end

function addon:CheckArenaStatus()
    local inInstance, instanceType = IsInInstance()
    if inInstance and instanceType == "arena" then
        self:ApplyArenaSettings()
    else
        self:RestoreWorldSettings()
    end
end

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" then
        local arg1 = ...
        if arg1 == "ArenaGraphicsSwapper" then
            if not ArenaGraphicsSwapperDB then
                ArenaGraphicsSwapperDB = {}
            end
            
            if ArenaGraphicsSwapperDB.enabled == nil then
                ArenaGraphicsSwapperDB.enabled = addon.defaultSettings.enabled
            end
            
            if ArenaGraphicsSwapperDB.cvars then
                ArenaGraphicsSwapperDB.arenaSettings = ArenaGraphicsSwapperDB.cvars
                ArenaGraphicsSwapperDB.cvars = nil
            end
            
            if not ArenaGraphicsSwapperDB.arenaSettings then
                ArenaGraphicsSwapperDB.arenaSettings = {}
            end
            for k, v in pairs(addon.defaultSettings.arenaSettings) do
                if ArenaGraphicsSwapperDB.arenaSettings[k] == nil then
                    ArenaGraphicsSwapperDB.arenaSettings[k] = v
                end
            end
            
            addon:PopulateNormalSettingsOnFirstLoad()
            addon:CreateOptionsPanel()
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(1, function() addon:CheckArenaStatus() end)
    elseif event == "CVAR_UPDATE" then
        local cvarName, cvarValue = ...
        if not addon.isInArenaMode and ArenaGraphicsSwapperDB and ArenaGraphicsSwapperDB.normalSettings then
            for _, data in ipairs(addon.cvarData) do
                if string.lower(data.cvar) == string.lower(cvarName) then
                    ArenaGraphicsSwapperDB.normalSettings[data.cvar] = cvarValue
                    break
                end
            end
        end
    end
end)

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("CVAR_UPDATE")
