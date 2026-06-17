local _, addon = ...

SLASH_AGS1 = "/ags"
SlashCmdList["AGS"] = function(msg)
    if not addon.optionsPanel then return end
    
    if Settings and Settings.OpenToCategory and addon.optionsPanelCategory then
        Settings.OpenToCategory(addon.optionsPanelCategory:GetID())
    else
        InterfaceOptionsFrame_OpenToCategory(addon.optionsPanel)
        InterfaceOptionsFrame_OpenToCategory(addon.optionsPanel)
    end
end
