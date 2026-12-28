-- Clark UI 3.4 | English standalone example.
-- Place ClarkUI.lua in your runtime's workspace folder, then run this script.
-- Or host your own copy and change the loader to:
-- local Library = loadstring(game:HttpGet("YOUR_RAW_FILE_URL"))()
local URL = "https://raw.githubusercontent.com/5LG/ClarkUI/refs/heads/main/ClarkUI.lua"
-- Offline alternative: local source = readfile("ClarkUI.lua")
local source = game:HttpGet(URL)
local loader,loadError=loadstring(source)
assert(loader,loadError)
local Library=loader()

-- Choose one: "Automatic", "Manual", "Custom", "Disabled"
local CONFIG_MODE = "Automatic"
local automatic = CONFIG_MODE == "Automatic"
local manual = CONFIG_MODE == "Manual"
local custom = CONFIG_MODE == "Custom"

local Window = Library:CreateWindow({
    Name = "Clark HUB",
    Theme = "Dark",
    Language = "en",
    Tooltips = true,
    TooltipDelay = 0.35,
    Animations = true,
    AnimationDuration = 0.14,
    FloatingDraggable = true,
    FloatingPosition = {X=0,Y=1}, -- normalized position: 0-1
    ToggleKey = Enum.KeyCode.K,
    GuiLayer = "Auto", -- Auto / Host / PlayerGui
    KeepOpenOnEscape = true,
    DisplayOrder = 10000,
    LoadingTitle = "Clark HUB",
    LoadingSubtitle = "Loading local interface",
    LoadingDuration = 0.6,
    -- Optional local UI gate (NOT real authentication):
    -- KeySystem = true,
    -- KeySettings = { Title = "Clark HUB", Key = {"ExampleKey"}, Note = "Demo only" },
    -- CreateSettingsTab = true,
    FloatingButton = true,
    ConfigurationSaving = {
        Enabled = CONFIG_MODE ~= "Disabled",
        FolderName = "ClarkHub",
        FileName = "Settings",
        PerPlace = false, -- true = different local file per Roblox place
        ProfileName = "Default",
        AutoSave = automatic,
        AutoLoad = automatic,
        AutoInitialize = false, -- initialize once all controls exist
        Debounce = 0.6,
        RememberPreferences = automatic or custom,
        RestoreActiveProfile = true,
        ApplyCallbacks = true,
        -- CreateConfigTab = true, -- optional: automatically add ready-made menu
        -- Storage = "Memory", -- optional: never write to local files
    },
})

print("[Clark UI] Render layer:",Window:GetGuiLayer())
local Tab = Window:CreateTab("Main","◈")
local General=Tab:CreateSection({Name="General",Collapsible=true})
local status=Tab:CreateLabel("Status: Ready")

local Enabled=Tab:CreateToggle({
    Name="Enabled", Description="Turns the sample feature on or off.", CurrentValue=false, Flag="Enabled",
    Callback=function(v) status:Set("Status: "..(v and "Enabled" or "Disabled")) end,
})
local Intensity=Tab:CreateSlider({
    Name="Intensity", Tooltip="Adjust the intensity from 0 to 100 percent.", Range={0,100}, Increment=1, Suffix="%",
    CurrentValue=50, Flag="Intensity", Callback=function(v) print("Intensity:",v) end,
})
local Mode=Tab:CreateDropdown({
    Name="Mode", Description="Choose a sample operating mode.", Options={"Default","Advanced","Custom"},
    CurrentOption="Default", Flag="Mode", Callback=function(v) print(v) end,
})
local Categories=Tab:CreateDropdown({
    Name="Categories", Options={"Music","Effects","Hints"},
    CurrentOption={"Music"}, MultipleOptions=true, Flag="Categories",
    Callback=function(v) print(table.concat(v,", ")) end,
})
local Input=Tab:CreateInput({
    Name="Display name", CurrentValue="Player", PlaceholderText="Enter name",
    Flag="DisplayName", Callback=function(v) print(v) end,
})
Tab:CreateDivider()
Tab:CreateParagraph({Title="Local configuration",Content="Only controls that have a unique Flag are included in the config."})
Tab:CreateButton({Name="Reset sample values",Callback=function()
    Enabled:Set(false)
    Intensity:Set(50)
    Mode:Set("Default")
    Categories:Set({"Music"})
    Input:Set("Player")
end})
Tab:CreateButton({Name="Refresh dropdown",Callback=function()
    Mode:Refresh({"Default","Advanced","Custom","Extra"},true)
end})
Tab:CreateButton({Name="Print current values",Callback=function()
    print(Enabled:Get(),Intensity:Get(),Mode:Get(),Input:Get())
end})

local Settings=Window:CreateTab("Settings","⚙")
Settings:CreateKeybind({Name="Menu shortcut",CurrentKeybind="K",ChangedCallback=function(v) Window:SetToggleKey(v) end})
Settings:CreateDropdown({Name="Theme",Options={"Dark","Amethyst","Ocean","Forest","Rose","Slate"},CurrentOption="Dark",Callback=function(v) Window:SetTheme(v) end})
Settings:CreateButton({Name="Toggle section",Callback=function() General:SetCollapsed(not General:IsCollapsed()) end})
Settings:CreateButton({Name="Toggle slider lock",Callback=function()
    if Intensity.Locked then Intensity:Unlock() else Intensity:Lock("Locked by settings") end
end})
Settings:CreateButton({Name="Move slider to top",Callback=function() Intensity:MoveToTop() end})
Settings:CreateButton({Name="Notification with action",Callback=function()
    Window:Notify({Title="Example",Content="Choose an action",Duration=6,Actions={{Name="OK",Callback=function() print("OK") end}}})
end})
local Custom=Settings:CreateCustom({
    Name="Local counter",CurrentValue=0,Flag="Counter",
    Render=function(frame,control,theme)
        local button=Instance.new("TextButton")
        button.Name="CounterButton"
        button.Size=UDim2.fromScale(1,1)
        button.TextSize=14
        button.Parent=frame
        control:Connect(button.Activated,function() control:Set(control:Get()+1) end)
    end,
    Update=function(frame,value,theme)
        local button=frame:FindFirstChild("CounterButton")
        if button then button.Text="Counter: "..value;button.BackgroundColor3=theme.Control;button.TextColor3=theme.Text end
    end,
})
Intensity:OnChanged(function(value) print("Observer:",value) end)
local Color=Settings:CreateColorPicker({
    Name="Accent color", Color=Color3.fromRGB(158,117,255), Flag="Accent",
    Callback=function(v)
        local theme=table.clone(Window.Theme)
        theme.Accent=v
        Window:SetTheme(theme)
    end,
})
Settings:CreateKeybind({
    Name="Notification key", CurrentKeybind="F", Flag="NotificationKey",
    Callback=function(v) Window:Notify({Title="Key pressed",Content=v}) end,
    ChangedCallback=function(v) print("New key:",v) end,
})
Settings:CreateButton({Name="Print color",Callback=function() print(Color:GetColor()) end})
Settings:CreateButton({Name="Hide UI",Callback=function() Window:SetVisible(false) end})
Settings:CreateButton({Name="Destroy UI",Callback=function() Window:Destroy() end})

local function report(ok,message)
    Window:Notify({Title=ok and "Configuration" or "Error",Content=tostring(message or "Done")})
end

if manual then
    -- Manual-only: no autosave, no autoload, no built-in config menu.
    -- Only the developer's buttons appear.
    local Config=Window:CreateTab("Save","▤")
    Config:CreateButton({Name="Save settings",Callback=function()
        report(Window:SaveConfiguration())
    end})
    Config:CreateButton({Name="Load settings",Callback=function()
        report(Window:LoadConfiguration())
    end})
    Config:CreateButton({Name="Reset (without saving)",Callback=function()
        report(Window:ResetConfiguration(false))
    end})
elseif custom then
    -- Build your very own config tab using the public API.
    local Config=Window:CreateTab("My Config","▤")
    local profile=Config:CreateInput({Name="Profile",CurrentValue="Default"})
    Config:CreateButton({Name="Save profile",Callback=function()
        report(Window:SaveConfiguration(profile:Get()))
    end})
    Config:CreateButton({Name="Load profile",Callback=function()
        report(Window:LoadConfiguration(profile:Get()))
    end})
    local autosave=Config:CreateToggle({Name="Auto save",CurrentValue=Window:GetConfigStatus().AutoSave,
        Callback=function(value) report(Window:SetAutoSave(value)) end})
    local autoload=Config:CreateToggle({Name="Auto load",CurrentValue=Window:GetConfigStatus().AutoLoad,
        Callback=function(value) report(Window:SetAutoLoad(value)) end})
    local ok,err=Window:Initialize()
    if not ok then report(ok,err) end
    local settings=Window:GetConfigStatus()
    autosave:Set(settings.AutoSave,false)
    autoload:Set(settings.AutoLoad,false)
elseif automatic then
    -- This manager is entirely optional.
    -- Remove the next line for silent autosave/autoload with no config tab.
    Window:CreateConfigTab("Configs")
end

local ok,err=Window:Initialize()
if ok then
    local config=Window:GetConfigStatus()
    print("[Clark UI]",config.Storage,config.Path or "",config.ActiveProfile)
    Window:Notify({Title="Ready",Content=config.Enabled and ("Config: "..config.Storage) or "Config disabled"})
else
    report(ok,err)
end

-- Public API examples (call when needed):
-- Window:SaveConfiguration()              -- save active profile
-- Window:LoadConfiguration("Default")     -- load manually
-- Window:CreateConfiguration("Gaming")
-- Window:RenameConfiguration("Gaming","Personal")
-- Window:DeleteConfiguration("Personal")   -- switch away from it first
-- Window:ListConfigurations()
-- Window:SetAutoSave(true)
-- Window:SetAutoLoad(true)
-- Window:ResetConfiguration(false)          -- false = do not save
-- local json=Window:ExportConfiguration()
-- Window:ImportConfiguration(json,false)   -- false = do not save
-- Window:GetConfigStatus()
-- Window:GetConfigurationPath()
-- Window:SetAnimations(false)
-- Window:SetFloatingPosition(0.8,0.3)
-- print(Window:GetFloatingPosition())
-- Window:SetToggleKey("K")
-- Window:SetTheme("Ocean")
-- Window:CreateSettingsTab("UI Settings")
-- Window:Show() / Window:Hide()
-- Enabled:Lock("Unavailable")
-- Enabled:Unlock()
-- Enabled:Hide() / Enabled:Show()
-- Enabled:Reset()
-- Enabled:MoveUp() / Enabled:MoveDown()
-- Enabled:Destroy()
-- Tab:Destroy()
-- General:SetCollapsed(true)
-- Library:SaveConfiguration()              -- shortcuts for latest window
-- Library:LoadConfiguration()
-- Library:SetAutoSave(false)
-- Library:Destroy()

-- Dynamic descriptions:
-- Enabled:SetDescription("New description")
-- Intensity:SetTooltip("Updated tooltip")
-- Enabled:ShowDescription()
-- Enabled:SetDescription(nil) -- remove
-- Window:SetTooltips(false)
