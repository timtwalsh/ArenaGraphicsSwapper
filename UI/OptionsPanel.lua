local addonName, addon = ...

local function CreateSelectionWidget(parent, name, options, initialValue, onValueChanged)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(350, 30)

    local label = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("LEFT", frame, "LEFT", 10, 0)
    label:SetText(name)

    -- Background for the text
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetPoint("RIGHT", frame, "RIGHT", -30, 0)
    bg:SetSize(160, 24)
    bg:SetColorTexture(0.1, 0.1, 0.1, 0.9)

    -- Border for the background (optional, to make it look like the standard UI)
    local border = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    border:SetPoint("TOPLEFT", bg, "TOPLEFT", -2, 2)
    border:SetPoint("BOTTOMRIGHT", bg, "BOTTOMRIGHT", 2, -2)
    border:SetBackdrop({
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
    })
    border:SetBackdropBorderColor(0.5, 0.5, 0.5)

    local valText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    valText:SetPoint("CENTER", bg, "CENTER", 0, 0)
    
    local leftBtn = CreateFrame("Button", nil, frame)
    leftBtn:SetSize(24, 24)
    leftBtn:SetPoint("RIGHT", bg, "LEFT", -5, 0)
    leftBtn:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up")
    leftBtn:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Down")
    leftBtn:SetDisabledTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Disabled")
    leftBtn:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight")
    
    local rightBtn = CreateFrame("Button", nil, frame)
    rightBtn:SetSize(24, 24)
    rightBtn:SetPoint("LEFT", bg, "RIGHT", 5, 0)
    rightBtn:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up")
    rightBtn:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Down")
    rightBtn:SetDisabledTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Disabled")
    rightBtn:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight")

    local currentIndex = tonumber(initialValue) or 1
    valText:SetText(options[currentIndex] or "")

    local function UpdateButtons()
        leftBtn:SetEnabled(currentIndex > 1)
        rightBtn:SetEnabled(currentIndex < #options)
        if currentIndex > 1 then leftBtn:GetNormalTexture():SetDesaturated(false) else leftBtn:GetNormalTexture():SetDesaturated(true) end
        if currentIndex < #options then rightBtn:GetNormalTexture():SetDesaturated(false) else rightBtn:GetNormalTexture():SetDesaturated(true) end
    end
    UpdateButtons()

    leftBtn:SetScript("OnClick", function()
        if currentIndex > 1 then
            currentIndex = currentIndex - 1
            valText:SetText(options[currentIndex])
            UpdateButtons()
            onValueChanged(currentIndex)
        end
    end)

    rightBtn:SetScript("OnClick", function()
        if currentIndex < #options then
            currentIndex = currentIndex + 1
            valText:SetText(options[currentIndex])
            UpdateButtons()
            onValueChanged(currentIndex)
        end
    end)
    
    return frame
end

local function CreateSliderWidget(parent, name, minVal, maxVal, initialValue, onValueChanged)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(350, 40)
    
    local label = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("LEFT", frame, "LEFT", 10, 0)
    label:SetText(name)
    
    -- Generate a unique name for the slider so templates work properly
    local sliderName = "AGS_Slider_" .. string.gsub(name, "%s+", "")
    local slider = CreateFrame("Slider", sliderName, frame, "OptionsSliderTemplate")
    slider:SetPoint("RIGHT", frame, "RIGHT", -30, -5)
    slider:SetWidth(160)
    slider:SetMinMaxValues(minVal, maxVal)
    slider:SetValueStep(1)
    slider:SetObeyStepOnDrag(true)
    slider:SetValue(tonumber(initialValue) or minVal)
    
    _G[slider:GetName() .. "Low"]:SetText(minVal)
    _G[slider:GetName() .. "High"]:SetText(maxVal)
    _G[slider:GetName() .. "Text"]:SetText("")
    
    -- Value text to the right of slider
    local valText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    valText:SetPoint("LEFT", slider, "RIGHT", 10, 0)
    valText:SetText(slider:GetValue())
    
    slider:SetScript("OnValueChanged", function(self, value)
        local rounded = math.floor(value + 0.5)
        valText:SetText(rounded)
        onValueChanged(rounded)
    end)
    
    return frame
end

function addon:CreateOptionsPanel()
    local panel = CreateFrame("Frame")
    panel.name = "Arena Graphics Swapper"
    
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Arena Graphics Swapper Settings")
    
    local cb = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
    cb:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -20)
    cb.Text:SetText("Enable Addon")
    cb:SetChecked(ArenaGraphicsSwapperDB.enabled)
    cb:SetScript("OnClick", function(self)
        ArenaGraphicsSwapperDB.enabled = self:GetChecked()
        if not ArenaGraphicsSwapperDB.enabled then
            addon:RestoreWorldSettings()
        else
            addon:CheckArenaStatus()
        end
    end)

    local container = CreateFrame("Frame", nil, panel)
    container:SetPoint("TOPLEFT", cb, "BOTTOMLEFT", 0, -10)
    container:SetPoint("BOTTOMRIGHT", -10, 10)
    
    local yOffset = 0
    for i, data in ipairs(addon.cvarData) do
        local widget
        local initialVal = ArenaGraphicsSwapperDB.arenaSettings[data.cvar]
        
        if data.type == "selection" then
            widget = CreateSelectionWidget(container, data.name, data.options, initialVal, function(newVal)
                ArenaGraphicsSwapperDB.arenaSettings[data.cvar] = tostring(newVal)
                if addon.isInArenaMode and ArenaGraphicsSwapperDB.enabled then
                    SetCVar(data.cvar, tostring(newVal))
                end
            end)
        elseif data.type == "slider" then
            widget = CreateSliderWidget(container, data.name, data.min, data.max, initialVal, function(newVal)
                ArenaGraphicsSwapperDB.arenaSettings[data.cvar] = tostring(newVal)
                if addon.isInArenaMode and ArenaGraphicsSwapperDB.enabled then
                    SetCVar(data.cvar, tostring(newVal))
                end
            end)
        end
        
        widget:SetPoint("TOPLEFT", container, "TOPLEFT", 0, yOffset)
        yOffset = yOffset - 40
    end
    
    addon.optionsPanel = panel

    if Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(category)
        addon.optionsPanelCategory = category
    else
        InterfaceOptions_AddCategory(panel)
    end
end
