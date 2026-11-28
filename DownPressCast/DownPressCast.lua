
-- Down-Press Cast
-- Version: 1.0.0
-- Target: World of Warcraft: Forever (Interface 16001)

local ADDON_NAME = "DownPressCast"
local CVAR_NAME = "ActionButtonUseKeyDown"

local DPC = {}
_G.DownPressCast = DPC

--------------------------------------------------
-- SETTINGS
--------------------------------------------------

local function GetCurrentSetting()
    local value = GetCVar(CVAR_NAME)

    if value == nil then
        return nil
    end

    return value ~= "0"
end

--------------------------------------------------
-- UI REFRESH
--------------------------------------------------

function DPC:Refresh()
    if not self.frame then
        return
    end

    local setting = GetCurrentSetting()

    if setting == nil then
        self.toggleButton:SetText("Unavailable")
        self.currentText:SetText(
            "Current setting: Unavailable"
        )
        self.statusText:SetText(
            "Could not read the game setting."
        )
        return
    end

    if setting then
        self.toggleButton:SetText("Yes")
        self.currentText:SetText(
            "Current setting: Key-down"
        )
        self.statusText:SetText("")
    else
        self.toggleButton:SetText("No")
        self.currentText:SetText(
            "Current setting: Key-up"
        )
        self.statusText:SetText("")
    end
end

--------------------------------------------------
-- TOGGLE SETTING
--------------------------------------------------

function DPC:Toggle()
    local current = GetCurrentSetting()

    if current == nil then
        self.statusText:SetText(
            "Unable to read ActionButtonUseKeyDown."
        )
        return
    end

    local newValue = current and "0" or "1"

    local success, err = pcall(
        SetCVar,
        CVAR_NAME,
        newValue
    )

    if not success then
        self.statusText:SetText(
            "Could not change setting: " .. tostring(err)
        )
        self:Refresh()
        return
    end

    local updated = GetCurrentSetting()

    if updated == nil or updated == current then
        self.statusText:SetText(
            "The game did not accept the new setting."
        )
    else
        self.statusText:SetText("")
    end

    self:Refresh()
end

--------------------------------------------------
-- CREATE CONFIGURATION WINDOW
--------------------------------------------------

function DPC:CreateWindow()

    if self.frame then
        return
    end

    local frame = CreateFrame(
        "Frame",
        "DownPressCastFrame",
        UIParent,
        "UIPanelDialogTemplate"
    )

    self.frame = frame

    frame:SetSize(320, 190)
    frame:SetPoint("CENTER")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")

    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)

    frame:Hide()

    -- Window title

    frame.Title:SetText("Down-Press Cast")

    -- Question label

    local question = frame:CreateFontString(
        nil,
        "OVERLAY",
        "GameFontNormal"
    )

    question:SetPoint("TOP", frame, "TOP", 0, -45)
    question:SetText("Cast on key-down?:")

    -- Yes / No button

    local toggleButton = CreateFrame(
        "Button",
        nil,
        frame,
        "UIPanelButtonTemplate"
    )

    self.toggleButton = toggleButton

    toggleButton:SetSize(130, 32)
    toggleButton:SetPoint("TOP", question, "BOTTOM", 0, -12)

    toggleButton:SetScript("OnClick", function()
        DPC:Toggle()
    end)

    -- Current setting text

    local currentText = frame:CreateFontString(
        nil,
        "OVERLAY",
        "GameFontNormal"
    )

    self.currentText = currentText

    currentText:SetPoint(
        "TOP",
        toggleButton,
        "BOTTOM",
        0,
        -20
    )

    -- Error / status text

    local statusText = frame:CreateFontString(
        nil,
        "OVERLAY",
        "GameFontHighlightSmall"
    )

    self.statusText = statusText

    statusText:SetPoint(
        "TOP",
        currentText,
        "BOTTOM",
        0,
        -10
    )

    statusText:SetWidth(280)
    statusText:SetJustifyH("CENTER")

    -- Initial state

    self:Refresh()
end

--------------------------------------------------
-- OPEN / CLOSE WINDOW
--------------------------------------------------

function DPC:ToggleWindow()

    if not self.frame then
        self:CreateWindow()
    end

    if self.frame:IsShown() then
        self.frame:Hide()
    else
        self:Refresh()
        self.frame:Show()
    end
end

--------------------------------------------------
-- SLASH COMMAND
--------------------------------------------------

SLASH_DOWNPRESSCAST1 = "/dpc"

SlashCmdList["DOWNPRESSCAST"] = function()
    DPC:ToggleWindow()
end

--------------------------------------------------
-- GAME EVENTS
--------------------------------------------------

local eventFrame = CreateFrame("Frame")

eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("CVAR_UPDATE")

eventFrame:SetScript("OnEvent", function(_, event, arg1)

    if event == "PLAYER_LOGIN" then

        -- Ensure the default is key-down if the CVar
        -- has no value. Normally WoW already defaults to 1.

        if GetCVar(CVAR_NAME) == nil then
            pcall(SetCVar, CVAR_NAME, "1")
        end

    elseif event == "CVAR_UPDATE" then

        if arg1 == CVAR_NAME then
            DPC:Refresh()
        end

    elseif event == "PLAYER_ENTERING_WORLD" then

        DPC:Refresh()

    end

end)
