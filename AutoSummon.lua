-- AutoSummon.lua
-- Automatically accepts summon requests after a configurable delay.

-------------------------------------------------------------------------------
-- Defaults
-------------------------------------------------------------------------------
local ADDON_NAME            = "AutoSummon"
local DEFAULT_DELAY         = 5
local MIN_DELAY             = 0
local MAX_DELAY             = 60
local DEFAULT_CANCEL_COMBAT = true
local DEFAULT_CANCEL_DEATH  = true
local DEFAULT_SOUND_ALERT   = true
local DEFAULT_SHOW_INFO     = true

-------------------------------------------------------------------------------
-- Saved variables
-------------------------------------------------------------------------------
AutoSummonDB   = AutoSummonDB   or {}
AutoSummonDBPC = AutoSummonDBPC or {}

local function DB(key, default)
    if AutoSummonDB[key] == nil then AutoSummonDB[key] = default end
    return AutoSummonDB[key]
end
local function SetDB(key, val)    AutoSummonDB[key] = val end

local function DBPC(key, default)
    if AutoSummonDBPC[key] == nil then AutoSummonDBPC[key] = default end
    return AutoSummonDBPC[key]
end
local function SetDBPC(key, val)  AutoSummonDBPC[key] = val end

local function GetDelay()         return DB("delay",        DEFAULT_DELAY)         end
local function SetDelay(val)
    val = tonumber(val)
    if not val then return false end
    val = math.floor(val + 0.5)
    if val < MIN_DELAY or val > MAX_DELAY then return false end
    SetDB("delay", val)
    return true
end

local function IsEnabled()        return DB("enabled",      true)                  end
local function SetEnabled(v)      SetDB("enabled", v)                              end

local function GetSoundAlert()    return DB("soundAlert",   DEFAULT_SOUND_ALERT)   end
local function SetSoundAlert(v)   SetDB("soundAlert", v)                           end

local function GetShowInfo()      return DB("showInfo",     DEFAULT_SHOW_INFO)     end
local function SetShowInfo(v)     SetDB("showInfo", v)                             end

local function GetCancelCombat()  return DB("cancelCombat", DEFAULT_CANCEL_COMBAT) end
local function SetCancelCombat(v) SetDB("cancelCombat", v)                         end

local function GetCancelDeath()   return DB("cancelDeath",  DEFAULT_CANCEL_DEATH)  end
local function SetCancelDeath(v)  SetDB("cancelDeath", v)                          end

local function GetShowMinimap()   return DB("showMinimap",  true)                  end
local function SetShowMinimap(v)  SetDB("showMinimap", v)                          end

local function IsPerChar()        return DBPC("usePerChar", false)                 end
local function SetPerChar(v)      SetDBPC("usePerChar", v)                         end
local function GetPerCharDelay()  return DBPC("delay",      DEFAULT_DELAY)         end
local function SetPerCharDelay(val)
    val = tonumber(val)
    if not val then return false end
    val = math.floor(val + 0.5)
    if val < MIN_DELAY or val > MAX_DELAY then return false end
    SetDBPC("delay", val)
    return true
end

local function GetEffectiveDelay()
    if IsPerChar() then return GetPerCharDelay() end
    return GetDelay()
end

-------------------------------------------------------------------------------
-- Theme (shared with icey2488's other addons, see Libs/IcehunterTheme-1.0)
-------------------------------------------------------------------------------
local Theme = LibStub("IcehunterTheme-1.0")
local skin = Theme:NewSkin("AutoSummon", {
    get = function() return AutoSummonDB.theme end,
    set = function(choice) SetDB("theme", choice) end,
})

-- Defined further down; the ADDON_LOADED handler needs their names.
local RegisterSettingsPanel, ApplyMinimapVisibility

-------------------------------------------------------------------------------
-- Countdown state
-------------------------------------------------------------------------------
local countdownTimer  = nil
local countdownTick   = nil
local countdownRemain = 0

local function CancelCountdown(reason)
    if countdownTimer then countdownTimer:Cancel(); countdownTimer = nil end
    if countdownTick  then countdownTick:Cancel();  countdownTick  = nil end
    countdownRemain = 0
    if reason then
        print("|cff00ccff[AutoSummon]|r Summon acceptance cancelled: " .. reason)
    end
end

local function AcceptSummon()
    CancelCountdown()
    local ok = pcall(C_SummonInfo.ConfirmSummon)
    StaticPopup_Hide("CONFIRM_SUMMON")
    if ok then
        print("|cff00ff00[AutoSummon]|r Summon accepted!")
    else
        print("|cffff4444[AutoSummon]|r Summon dialog was no longer available.")
    end
end

local function StartCountdown(delay)
    CancelCountdown()

    local timeLeft = C_SummonInfo.GetSummonConfirmTimeLeft()
    if timeLeft and timeLeft > 0 then
        delay = math.min(delay, math.floor(timeLeft))
    end

    if GetSoundAlert() then PlaySound(SOUNDKIT.READY_CHECK) end

    local infoStr = ""
    if GetShowInfo() then
        local summoner = C_SummonInfo.GetSummonConfirmSummoner()
        local area     = C_SummonInfo.GetSummonConfirmAreaName()
        if summoner and summoner ~= "" then
            infoStr = string.format(" |cffaaaaaa(from |cffffffff%s|r|cffaaaaaa", summoner)
            if area and area ~= "" then
                infoStr = infoStr .. string.format(" to |cffffffff%s|r|cffaaaaaa", area)
            end
            infoStr = infoStr .. ")|r"
        end
    end

    if delay == 0 then
        print(string.format("|cff00ccff[AutoSummon]|r Summon detected%s — accepting instantly.", infoStr))
        AcceptSummon()
        return
    end

    countdownRemain = delay
    print(string.format(
        "|cff00ccff[AutoSummon]|r Summon detected%s — accepting in |cffffd700%d|r second%s. Type |cffffffff/as cancel|r to abort.",
        infoStr, delay, delay == 1 and "" or "s"))

    countdownTick = C_Timer.NewTicker(1, function()
        countdownRemain = countdownRemain - 1
        if countdownRemain > 0 then
            print(string.format("|cff00ccff[AutoSummon]|r Accepting in |cffffd700%d|r second%s...",
                countdownRemain, countdownRemain == 1 and "" or "s"))
        end
    end, delay - 1)

    countdownTimer = C_Timer.NewTimer(delay, AcceptSummon)
end

-------------------------------------------------------------------------------
-- Event handling
-------------------------------------------------------------------------------
local frame = CreateFrame("Frame", "AutoSummonFrame", UIParent)
frame:RegisterEvent("INCOMING_SUMMON_CHANGED")   -- fires on new summon AND on cancel/expiry
frame:RegisterEvent("PLAYER_DEAD")
frame:RegisterEvent("PLAYER_REGEN_DISABLED")
frame:RegisterEvent("ADDON_LOADED")

frame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        GetDelay(); IsEnabled(); GetSoundAlert(); GetShowInfo()
        GetCancelCombat(); GetCancelDeath(); GetShowMinimap(); IsPerChar(); GetPerCharDelay()
        skin:Apply()              -- saved theme is only known now
        RegisterSettingsPanel()
        ApplyMinimapVisibility()
        print(string.format(
            "|cff00ccff[AutoSummon]|r Loaded. Delay: |cffffd700%ds|r | Status: %s  — type |cffffffff/as|r for help.",
            GetEffectiveDelay(),
            IsEnabled() and "|cff00ff00Enabled|r" or "|cffff4444Disabled|r"))

    elseif event == "INCOMING_SUMMON_CHANGED" then
        -- GetSummonConfirmTimeLeft() > 0 means a new summon just arrived;
        -- 0 or nil means it was cancelled, expired, or already accepted.
        local timeLeft = C_SummonInfo.GetSummonConfirmTimeLeft()
        if timeLeft and timeLeft > 0 then
            if not IsEnabled() then return end
            StartCountdown(GetEffectiveDelay())
        else
            if countdownTimer then CancelCountdown("|cffaaaaaa(summon expired)") end
        end

    elseif event == "PLAYER_DEAD" then
        if countdownTimer and GetCancelDeath() then CancelCountdown("|cffaaaaaa(you died)") end

    elseif event == "PLAYER_REGEN_DISABLED" then
        if countdownTimer and GetCancelCombat() then CancelCountdown("|cffaaaaaa(entered combat)") end
    end
end)

-------------------------------------------------------------------------------
-- Options window
-------------------------------------------------------------------------------
local function PrintDelay(value)
    print(string.format("|cff00ccff[AutoSummon]|r Delay set to |cffffd700%ds|r.", value))
end

local function Toggle(page, label, help, getter, setter, onChange)
    page:Switch({
        label = label, help = help, get = getter,
        set = function(on)
            setter(on)
            if onChange then onChange(on) end
        end,
    })
end

local function BuildGeneralPage(page)
    page:Section("Accepting summons")
    Toggle(page, "Enable AutoSummon", "When this is off, summons are left alone and the normal dialog appears as usual.",
        IsEnabled, SetEnabled)
    page:Slider({
        label = "Delay before accepting", min = MIN_DELAY, max = MAX_DELAY, step = 1, input = true, suffix = "sec",
        help = "0 accepts right away. The delay is shortened if the summon would run out first.",
        get = GetEffectiveDelay,
        set = function(value) if IsPerChar() then SetPerCharDelay(value) else SetDelay(value) end end,
        onTyped = PrintDelay,
    })
    Toggle(page, "Separate delay for this character", "This character keeps its own delay instead of the shared one.",
        IsPerChar, SetPerChar, function()
            print(string.format("|cff00ccff[AutoSummon]|r Per-character delay %s (|cffffd700%ds|r).",
                IsPerChar() and "|cff00ff00enabled|r" or "|cffaaaaaadisabled|r", GetEffectiveDelay()))
        end)

    page:Section("When a summon arrives")
    Toggle(page, "Play a sound", "The ready check sound, so you hear it when you're looking away.",
        GetSoundAlert, SetSoundAlert, function(on) if on then PlaySound(SOUNDKIT.READY_CHECK) end end)
    Toggle(page, "Show who and where in chat", "Names the summoner and the destination in the countdown message.",
        GetShowInfo, SetShowInfo)

    page:Section("Stop the countdown")
    Toggle(page, "If you enter combat", "Keeps an accidental summon from pulling you out of a fight.",
        GetCancelCombat, SetCancelCombat)
    Toggle(page, "If you die", nil, GetCancelDeath, SetCancelDeath)
end

local function BuildAppearancePage(page)
    page:ThemePicker()
    page:Section("Minimap")
    Toggle(page, "Show the minimap button", "Click it to open this window.",
        GetShowMinimap, SetShowMinimap, function() ApplyMinimapVisibility() end)
end

local configFrame
local function ToggleConfig()
    if not configFrame then
        configFrame = skin:CreateWindow({
            name = "AutoSummonConfig", title = "AutoSummon", addon = ADDON_NAME,
            width = 700, height = 540, minWidth = 600, minHeight = 400,
            hint = "Changes save as you go. /as opens this window.",
            pages = {
                { title = "General",    build = BuildGeneralPage },
                { title = "Appearance", build = BuildAppearancePage },
            },
        })
    end
    configFrame:SetShown(not configFrame:IsShown())
end

-------------------------------------------------------------------------------
-- Settings panel (registered with the WoW Options > AddOns tab)
-- It sits inside Blizzard's own window, so it keeps Blizzard's look and only
-- points to the options window.
-------------------------------------------------------------------------------
local settingsCategory

function RegisterSettingsPanel()
    local canvas = CreateFrame("Frame", "AutoSummonSettingsCanvas", UIParent)
    canvas:SetSize(634, 500)   -- standard canvas dimensions
    canvas:Hide()

    local title = canvas:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(ADDON_NAME)
    local text = canvas:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -10)
    text:SetWidth(560)
    text:SetJustifyH("LEFT")
    text:SetText("Accepts summons for you after a delay. The options have their own window, which you can also open with /as.")
    local open = CreateFrame("Button", nil, canvas, "UIPanelButtonTemplate")
    open:SetSize(180, 26)
    open:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 0, -16)
    open:SetText("Open AutoSummon")
    open:SetScript("OnClick", ToggleConfig)

    settingsCategory = Settings.RegisterCanvasLayoutCategory(canvas, ADDON_NAME)
    Settings.RegisterAddOnCategory(settingsCategory)
end

-------------------------------------------------------------------------------
-- Minimap button  (standard circular style used by most addons)
-------------------------------------------------------------------------------
local minimapButton = CreateFrame("Button", "AutoSummonMinimapButton", Minimap)
minimapButton:SetMovable(true)
minimapButton:SetSize(31, 31)   -- matches the TrackingBorder inner circle
minimapButton:SetFrameStrata("MEDIUM")
minimapButton:SetFrameLevel(8)

-- Icon — custom "AS" texture
local minimapIcon = minimapButton:CreateTexture(nil, "BACKGROUND")
minimapIcon:SetSize(20, 20)
minimapIcon:SetPoint("CENTER")
minimapIcon:SetTexture("Interface\\AddOns\\AutoSummon\\icon.png")

-- Ring border — circular ring with transparent centre
local minimapBorder = minimapButton:CreateTexture(nil, "OVERLAY")
minimapBorder:SetSize(53, 53)
minimapBorder:SetPoint("TOPLEFT")
minimapBorder:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

-- Highlight on hover
local minimapHL = minimapButton:CreateTexture(nil, "HIGHLIGHT")
minimapHL:SetSize(18, 18)
minimapHL:SetPoint("CENTER")
minimapHL:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
minimapHL:SetBlendMode("ADD")

local minimapAngle = -math.pi / 4
local function UpdateMinimapPos()
    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("CENTER", Minimap, "CENTER",
        70 * math.cos(minimapAngle),
        70 * math.sin(minimapAngle))
end
UpdateMinimapPos()

minimapButton:EnableMouse(true)
minimapButton:RegisterForDrag("LeftButton")
minimapButton:SetScript("OnDragStart", minimapButton.StartMoving)
minimapButton:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local cx, cy = Minimap:GetCenter()
    local mx, my = self:GetCenter()
    minimapAngle = math.atan2(my - cy, mx - cx)
    UpdateMinimapPos()
end)

minimapButton:SetScript("OnClick", function(self, button)
    if button == "LeftButton" then
        ToggleConfig()
    end
end)

skin:Tooltip(minimapButton, "AutoSummon", "Click to open settings.\nDrag to reposition.")

function ApplyMinimapVisibility()
    minimapButton:SetShown(GetShowMinimap())
end

-------------------------------------------------------------------------------
-- Slash commands  /autosummon  /as
-------------------------------------------------------------------------------
local function PrintHelp()
    print("|cff00ccffAutoSummon commands:|r")
    print("  |cffffffff/as|r               — toggle settings window")
    print("  |cffffffff/as options|r       — open the Options panel (AddOns tab)")
    print("  |cffffffff/as delay <N>|r     — set delay in seconds (0–60)")
    print("  |cffffffff/as enable|r        — enable the addon")
    print("  |cffffffff/as disable|r       — disable the addon")
    print("  |cffffffff/as cancel|r        — cancel a pending summon acceptance")
    print("  |cffffffff/as status|r        — show current settings")
end

local function HandleSlash(msg)
    msg = strtrim(msg or ""):lower()
    local cmd, arg = msg:match("^(%S+)%s*(.*)$")
    cmd = cmd or ""
    arg = strtrim(arg or "")

    if cmd == "" then
        ToggleConfig()

    elseif cmd == "options" then
        Settings.OpenToCategory(settingsCategory:GetID())

    elseif cmd == "delay" then
        local ok = IsPerChar() and SetPerCharDelay(arg) or SetDelay(arg)
        if ok then
            print(string.format("|cff00ccff[AutoSummon]|r Delay set to |cffffd700%ds|r.", GetEffectiveDelay()))
        else
            print(string.format("|cffff4444[AutoSummon]|r Invalid value. Enter a whole number %d-%d.", MIN_DELAY, MAX_DELAY))
        end

    elseif cmd == "enable" then
        SetEnabled(true)
        print("|cff00ccff[AutoSummon]|r |cff00ff00Enabled|r.")

    elseif cmd == "disable" then
        SetEnabled(false)
        print("|cff00ccff[AutoSummon]|r |cffff4444Disabled|r.")

    elseif cmd == "cancel" then
        if countdownTimer then
            CancelCountdown("|cffaaaaaa(manual cancel)")
        else
            print("|cff00ccff[AutoSummon]|r No pending summon to cancel.")
        end

    elseif cmd == "status" then
        print(string.format(
            "|cff00ccff[AutoSummon]|r Delay: |cffffd700%ds|r%s | Status: %s | Sound: %s | Info: %s | CancelCombat: %s | CancelDeath: %s",
            GetEffectiveDelay(),
            IsPerChar() and " |cffaaaaaa(per-char)|r" or "",
            IsEnabled()       and "|cff00ff00On|r" or "|cffff4444Off|r",
            GetSoundAlert()   and "|cff00ff00On|r" or "|cffff4444Off|r",
            GetShowInfo()     and "|cff00ff00On|r" or "|cffff4444Off|r",
            GetCancelCombat() and "|cff00ff00On|r" or "|cffff4444Off|r",
            GetCancelDeath()  and "|cff00ff00On|r" or "|cffff4444Off|r"))
    else
        PrintHelp()
    end

    if configFrame and configFrame:IsShown() then configFrame:Refresh() end
end

SLASH_AUTOSUMMON1 = "/autosummon"
SLASH_AUTOSUMMON2 = "/as"
SlashCmdList["AUTOSUMMON"] = HandleSlash
