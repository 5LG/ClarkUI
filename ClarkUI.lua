-- Clark UI 3.4 | Standalone Luau UI
-- Load with loadstring(source)() or use as a ModuleScript.
-- Local configuration files use optional host-provided filesystem functions.
-- No networking, external libraries, or server script required for local storage.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local Http = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")

local Library = { Version = "3.4.0", Windows = {}, Themes = {} }
Library.Themes.Dark = {
    Background = Color3.fromRGB(16,16,22), Sidebar = Color3.fromRGB(21,20,29),
    Panel = Color3.fromRGB(27,26,36), Control = Color3.fromRGB(38,36,49),
    Border = Color3.fromRGB(51,48,67), Accent = Color3.fromRGB(158,117,255),
    Text = Color3.fromRGB(239,237,247), Muted = Color3.fromRGB(155,150,175),
}
Library.Themes.Amethyst = table.clone(Library.Themes.Dark)
Library.Themes.Amethyst.Accent = Color3.fromRGB(218,126,255)
local function palette(accent, background, panel, control)
    local theme=table.clone(Library.Themes.Dark)
    theme.Accent=Color3.fromRGB(accent[1],accent[2],accent[3])
    theme.Background=Color3.fromRGB(background[1],background[2],background[3])
    theme.Panel=Color3.fromRGB(panel[1],panel[2],panel[3])
    theme.Control=Color3.fromRGB(control[1],control[2],control[3])
    theme.Sidebar=theme.Panel
    return theme
end
Library.Themes.Default=Library.Themes.Dark
Library.Themes.Ocean=palette({71,161,255},{13,19,29},{23,32,46},{35,48,66})
Library.Themes.Forest=palette({90,204,141},{13,24,20},{23,39,30},{37,60,48})
Library.Themes.Rose=palette({249,116,159},{26,15,24},{39,27,39},{59,41,55})
Library.Themes.Slate=palette({168,185,215},{20,24,30},{32,37,46},{46,54,68})
-- Localized presentation only. Flags, option values and configuration names remain unchanged.
Library.Translations={
    ar={
        ["NAVIGATION"]="التبويبات",["Main"]="الرئيسية",["Settings"]="الإعدادات",
        ["UI Settings"]="إعدادات الواجهة",["Configs"]="ملفات الإعدادات",
        ["General"]="عام",["Appearance"]="المظهر",["Profiles"]="ملفات الإعدادات",
        ["Profile"]="ملف الإعدادات",["New name"]="الاسم الجديد",["Profile name"]="اسم الملف",
        ["Search controls"]="ابحث في القائمة",["Select"]="اختر",["Enter text"]="أدخل النص",
        ["Theme"]="الثيم",["Accent"]="لون التمييز",["Menu key"]="زر القائمة",
        ["Floating button"]="الزر العائم",["Animations"]="الحركات",["Hide menu"]="إخفاء القائمة",
        ["Auto save"]="الحفظ التلقائي",["Auto load on startup"]="التحميل التلقائي عند التشغيل",
        ["Save active"]="حفظ الملف الحالي",["Load selected"]="تحميل الملف المحدد",
        ["Create profile"]="إنشاء ملف",["Rename selected"]="تغيير اسم الملف",
        ["Delete selected"]="حذف الملف المحدد",["Reset active to defaults"]="استعادة الإعدادات الافتراضية",
        ["Config JSON"]="إعدادات JSON",["Paste or select text"]="ألصق النص أو حدده",
        ["Export to text"]="تصدير كنص",["Import from text"]="استيراد من نص",
        ["Configuration"]="الإعدادات",["Config error"]="خطأ في الإعدادات",
        ["Config unavailable"]="الإعدادات غير متاحة",["Config storage"]="تخزين الإعدادات",
        ["Configuration saving is disabled"]="حفظ الإعدادات معطّل",
        ["Save, load or share your UI preferences. Profile names: letters, numbers, _ or -."]="احفظ إعداداتك أو حمّلها أو شاركها. استخدم حروفًا إنجليزية أو أرقامًا في اسم الملف.",
        ["Details"]="التفاصيل",["Description"]="الوصف",["Close"]="إغلاق",["Done"]="تم",["Failed"]="فشلت العملية",["Saved"]="تم الحفظ",
        ["Saved locally"]="تم الحفظ محليًا",["Session only"]="داخل الجلسة فقط",
        ["Local file"]="ملف محلي",["Custom adapter"]="تخزين مخصص",
        ["Press a key..."]="اضغط مفتاحًا...",["Locked"]="مقفل",["Loading"]="جارٍ التحميل",
        ["Access key"]="مفتاح الدخول",["Enter your key to open this UI."]="أدخل المفتاح لفتح الواجهة.",
        ["Key"]="المفتاح",["Unlock"]="فتح",["Incorrect key"]="المفتاح غير صحيح",
        ["Dark"]="داكن",["Default"]="افتراضي",["Amethyst"]="بنفسجي",["Ocean"]="محيط",
        ["Forest"]="أخضر",["Rose"]="وردي",["Slate"]="رمادي",["UI"]="القائمة",
    }
}
local Window, Tab = {}, {}
Window.__index, Tab.__index = Window, Tab
local function new(class, parent, props)
    local obj = Instance.new(class)
    for k,v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end
local function corner(obj, n) return new("UICorner",obj,{CornerRadius=UDim.new(0,n or 8)}) end
local function pad(obj,n)
    new("UIPadding",obj,{PaddingTop=UDim.new(0,n),PaddingBottom=UDim.new(0,n),PaddingLeft=UDim.new(0,n),PaddingRight=UDim.new(0,n)})
end
local function layout(obj, spacing)
    return new("UIListLayout",obj,{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,spacing or 8)})
end
local function copy(value)
    if type(value) ~= "table" then return value end
    local out = {}
    for k,v in pairs(value) do out[k] = copy(v) end
    return out
end
local function safe(fn,...)
    if type(fn) ~= "function" then return end
    local ok,err = pcall(fn,...)
    if not ok then warn("[ClarkUI] "..tostring(err)) end
end
local function validName(name)
    return type(name) == "string" and #name > 0 and #name <= 32 and name:match("^[%w_%-]+$") ~= nil
end
local function keyName(key)
    if typeof(key) == "EnumItem" then return key.Name end
    if type(key) == "string" then
        local ok,item = pcall(function() return Enum.KeyCode[key] end)
        if ok and item and item ~= Enum.KeyCode.Unknown then return item.Name end
    end
    return nil
end
local function scrolling(parent, props)
    local f = new("ScrollingFrame",parent,props)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.ScrollBarThickness = 3
    f.AutomaticCanvasSize = Enum.AutomaticSize.Y
    f.CanvasSize = UDim2.new()
    return f
end
function Window:_track(obj, prop, role)
    obj[prop] = self.Theme[role]
    table.insert(self.Styled,{obj,prop,role})
    return obj
end
function Window:_box(parent, role, props)
    local obj = new("Frame",parent,props)
    obj.BorderSizePixel = 0
    if role then self:_track(obj,"BackgroundColor3",role) else obj.BackgroundTransparency = 1 end
    return obj
end
function Window:Translate(value)
    local raw=tostring(value or "")
    local custom=self.Translations or {}
    if type(custom[raw])=="string" then return custom[raw] end
    local dictionary=Library.Translations[self.Language]
    if dictionary and dictionary[raw] then return dictionary[raw] end
    if self.Language=="ar" then
        for prefix,translation in pairs({["Active: "]="الحالي: ",["Storage: "]="التخزين: ",["Loaded "]="تم التحميل: "}) do
            if string.sub(raw,1,#prefix)==prefix then return translation..self:Translate(string.sub(raw,#prefix+1)) end
        end
    end
    return raw
end
function Window:_textDirection(obj)
    -- Auto keeps English terms/numbers in the correct direction inside Arabic text.
    pcall(function() obj.TextDirection=Enum.TextDirection.Auto end)
    if self.RTL and obj.TextXAlignment==Enum.TextXAlignment.Left then obj.TextXAlignment=Enum.TextXAlignment.Right end
    return obj
end
function Window:_text(parent, value, size, role, props)
    local obj = new("TextLabel",parent,{
        BackgroundTransparency=1, Text=self:Translate(value), TextSize=size or 13,
        TextXAlignment=Enum.TextXAlignment.Left, Font=Enum.Font.GothamMedium,
        TextTruncate=Enum.TextTruncate.AtEnd,
    })
    for k,v in pairs(props or {}) do obj[k]=v end
    self:_textDirection(obj)
    return self:_track(obj,"TextColor3",role or "Text")
end
function Window:_button(parent, value, props, role)
    local b = new("TextButton",parent,{
        Text=self:Translate(value),TextSize=13,Font=Enum.Font.GothamMedium,
        BorderSizePixel=0,AutoButtonColor=false,
    })
    for k,v in pairs(props or {}) do b[k]=v end
    self:_textDirection(b)
    self:_track(b,"BackgroundColor3",role or "Control")
    self:_track(b,"TextColor3","Text")
    corner(b,7)
    return b
end
function Window:_connect(signal, cb)
    local c=signal:Connect(cb)
    table.insert(self.Connections,c)
    return c
end
function Window:_animate(obj, props)
    if self.Animations==false then for k,v in pairs(props) do obj[k]=v end; return nil end
    local animation=Tween:Create(obj,TweenInfo.new(self.AnimationDuration or 0.14,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
    animation:Play()
    return animation
end
function Window:SetTheme(theme)
    if type(theme)=="string" then theme=Library.Themes[theme] end
    if type(theme)~="table" then return false end
    self.Theme=table.clone(Library.Themes.Dark)
    for k,v in pairs(theme) do if typeof(v)=="Color3" then self.Theme[k]=v end end
    local live={}
    for _,s in ipairs(self.Styled) do
        if s[1].Parent then s[1][s[2]]=self.Theme[s[3]]; table.insert(live,s) end
    end
    self.Styled=live
    for _,refresh in ipairs(self.Refreshers) do safe(refresh) end
    return true
end
function Window:Notify(options)
    if type(options)=="string" then options={Content=options} end
    options=options or {}
    local actions={}
    for name,action in pairs(options.Actions or {}) do
        if type(action)=="table" and type(action.Callback)=="function" and #actions<2 then
            table.insert(actions,{Name=action.Name or action.Text or tostring(name),Callback=action.Callback})
        end
    end
    local f=self:_box(self.Notices,"Panel",{Size=UDim2.new(1,0,0,#actions>0 and 111 or 74)})
    corner(f,9)
    local stroke=new("UIStroke",f,{Thickness=1}); self:_track(stroke,"Color","Border")
    self:_text(f,options.Title or "Clark UI",14,"Accent",{Position=UDim2.fromOffset(12,8),Size=UDim2.new(1,-24,0,20)})
    self:_text(f,options.Content or "",12,"Text",{Position=UDim2.fromOffset(12,30),Size=UDim2.new(1,-24,0,36),TextWrapped=true,TextTruncate=Enum.TextTruncate.None,TextYAlignment=Enum.TextYAlignment.Top})
    for i,action in ipairs(actions) do
        local width=1/#actions
        local b=self:_button(f,action.Name,{Position=UDim2.new((i-1)*width,8,0,74),Size=UDim2.new(width,-16,0,29)})
        b.Activated:Connect(function() safe(action.Callback); if f.Parent then f:Destroy() end end)
    end
    task.delay(math.clamp(tonumber(options.Duration) or 3,1,30),function() if f.Parent then f:Destroy() end end)
end
-- One reusable tooltip per window. Local UI only; descriptions never enter config storage.
function Window:_hideTooltip(owner)
    if owner and self.TooltipOwner~=owner and self.TooltipPending~=owner then return end
    self.TooltipRevision=(self.TooltipRevision or 0)+1
    self.TooltipOwner=nil
    self.TooltipPending=nil
    if self.TooltipPopup then self.TooltipPopup.Visible=false end
end
function Window:_showTooltip(owner,anchor)
    if self.Destroyed or not self:IsVisible() or self.GateLocked or not self.TooltipsEnabled
        or owner.Destroyed or not owner.Description or not owner.Frame.Visible
        or self.ActiveTab~=owner.TooltipTab or not anchor.Parent then return false end
    self:_hideTooltip()
    self.TooltipOwner=owner
    if not self.TooltipPopup then
        local popup=self:_box(self.Gui,"Panel",{Name="ClarkDescription",Visible=false,ZIndex=100,Active=true})
        corner(popup,9)
        local stroke=new("UIStroke",popup,{Thickness=1});self:_track(stroke,"Color","Border")
        self.TooltipPopup=popup
        self.TooltipTitle=self:_text(popup,"Description",12,"Accent",{Position=UDim2.fromOffset(10,5),Size=UDim2.new(1,-48,0,22),ZIndex=101})
        self.TooltipLabel=self:_text(popup,"",13,"Text",{Position=UDim2.fromOffset(10,31),Size=UDim2.new(1,-20,1,-39),TextWrapped=true,TextTruncate=Enum.TextTruncate.None,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=101})
        self.TooltipClose=self:_button(popup,"×",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-5,0,4),Size=UDim2.fromOffset(29,24),ZIndex=102})
        self:_connect(self.TooltipClose.Activated,function() self:_hideTooltip() end)
    end
    local viewport=self.Gui.AbsoluteSize
    if not viewport or viewport.X<100 or viewport.Y<100 then
        viewport=Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(800,600)
    end
    local text=self:Translate(owner.Description)
    local width=math.max(80,math.min(300,viewport.X-16))
    local calculatedHeight=62
    local ok,bounds=pcall(function()
        return TextService:GetTextSize(text,13,Enum.Font.GothamMedium,Vector2.new(width-20,10000))
    end)
    if ok then calculatedHeight=bounds.Y+45 end
    local height=math.max(60,math.min(calculatedHeight,viewport.Y-16,210))
    self.TooltipLabel.Text=text
    self.TooltipLabel.TextTruncate=calculatedHeight>height and Enum.TextTruncate.AtEnd or Enum.TextTruncate.None
    self.TooltipClose.Visible=self.IsMobile
    local screenOrigin=self.Gui.AbsolutePosition or Vector2.new(0,0)
    local ax=anchor.AbsolutePosition.X-screenOrigin.X
    local ay=anchor.AbsolutePosition.Y-screenOrigin.Y
    local x=self.RTL and ax+anchor.AbsoluteSize.X-width or ax
    local y=ay+anchor.AbsoluteSize.Y+5
    if y+height>viewport.Y-8 then y=ay-height-5 end
    self.TooltipPopup.Size=UDim2.fromOffset(width,height)
    self.TooltipPopup.Position=UDim2.fromOffset(math.clamp(x,8,math.max(8,viewport.X-width-8)),math.clamp(y,8,math.max(8,viewport.Y-height-8)))
    self.TooltipPopup.Visible=true
    return true
end
function Window:_queueTooltip(owner,anchor)
    if not self.TooltipsEnabled then return end
    self:_hideTooltip()
    self.TooltipPending=owner
    local revision=self.TooltipRevision
    task.delay(self.TooltipDelay,function()
        if not self.Destroyed and self.TooltipRevision==revision and self.TooltipPending==owner then self:_showTooltip(owner,anchor) end
    end)
end
function Window:SetTooltips(value)
    self.TooltipsEnabled=value~=false
    if not self.TooltipsEnabled then self:_hideTooltip() end
    for _,tab in ipairs(self.Tabs) do
        for _,entry in ipairs(tab.Rows) do
            local control=entry.Handle
            if control and control.DescriptionFooter then control.DescriptionFooter.Visible=self.TooltipsEnabled and control.Description~=nil end
        end
    end
end
function Window:SetVisible(value)
    if self.Destroyed then return end
    local visible=not not value
    if visible==self.MenuVisible then return end
    self.MenuVisible=visible
    if not visible then self:_hideTooltip() end
    self.VisibilityRevision=(self.VisibilityRevision or 0)+1
    local rev=self.VisibilityRevision
    if self.VisibilityTween then pcall(function() self.VisibilityTween:Cancel() end) end
    if self.Animations==false or not self.WindowScale then
        self.Root.Visible=visible
        if self.WindowScale then self.WindowScale.Scale=1 end
        return
    end
    if visible then
        if not self.Root.Visible then self.WindowScale.Scale=0.96 end
        self.Root.Visible=true
        self.VisibilityTween=self:_animate(self.WindowScale,{Scale=1})
    else
        self.VisibilityTween=self:_animate(self.WindowScale,{Scale=0.96})
        task.delay(self.AnimationDuration,function()
            if not self.Destroyed and self.VisibilityRevision==rev and not self.MenuVisible then
                self.Root.Visible=false; self.WindowScale.Scale=1
            end
        end)
    end
end
function Window:Toggle() self:SetVisible(not self:IsVisible()) end
function Window:Show() self:SetVisible(true) end
function Window:Hide() self:SetVisible(false) end
function Window:IsVisible() return self.MenuVisible==true end
function Window:SetAnimations(value)
    self.Animations=value~=false
    if not self.Animations then
        self.VisibilityRevision=(self.VisibilityRevision or 0)+1
        if self.VisibilityTween then pcall(function() self.VisibilityTween:Cancel() end) end
        if self.WindowScale then self.WindowScale.Scale=1 end
        self.Root.Visible=self.MenuVisible
    end
end
function Window:SetToggleKey(value)
    local key=keyName(value)
    if not key or key=="Escape" then return false,"Invalid menu key (Escape reserved)" end
    self.MenuKey=key
    return true
end
function Window:SetFloatingButton(value)
    self.FloatingRequested=value==true
    if self.Floating then
        self.Floating.Visible=self.FloatingRequested and self.IsMobile
    end
    return self.IsMobile
end
function Window:_floatingBounds()
    local bounds=self.Gui.AbsoluteSize
    if not bounds or bounds.X<60 or bounds.Y<60 then
        bounds=Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(800,600)
    end
    return math.max(1,bounds.X-64),math.max(1,bounds.Y-60)
end
function Window:_positionFloating()
    if not self.Floating then return end
    local maxX,maxY=self:_floatingBounds()
    local position=self.FloatingPosition
    self.Floating.Position=UDim2.fromOffset(8+position.X*maxX,8+position.Y*maxY)
end
function Window:SetFloatingPosition(x,y)
    if type(x)=="table" or typeof(x)=="Vector2" then y=x.Y; x=x.X end
    if type(x)~="number" or type(y)~="number" or x~=x or y~=y then return false end
    self.FloatingPosition={X=math.clamp(x,0,1),Y=math.clamp(y,0,1)}
    self:_positionFloating()
    return true
end
function Window:GetFloatingPosition()
    return self.FloatingPosition.X,self.FloatingPosition.Y
end
function Window:SetTitle(value)
    self.Title.Text=self:Translate(value)
end
function Window:GetGuiLayer()
    return self.GuiLayer,self.GuiLayerWarning
end
function Window:SetDisplayOrder(value)
    if type(value)~="number" then return false end
    self.DisplayOrder=math.clamp(math.floor(value),0,100000)
    self.Gui.DisplayOrder=self.DisplayOrder
    return true
end
function Window:Destroy()
    if self.Destroyed then return end
    if self.Config.Enabled and self.ConfigReady and self.AutoSave and self.Dirty then
        self:SaveConfiguration()
    end
    self.Destroyed=true
    self.SaveRevision=self.SaveRevision+1
    self.Capture=nil
    if self.Tabs then
        for _,tab in ipairs(self.Tabs) do
            for _,entry in ipairs(tab.Rows) do
                local c=entry.Handle
                if c then
                    if c.Release then c.Release() end
                    if c.Cleanup then safe(c.Cleanup) end
                    for _,connection in ipairs(c.CustomConnections or {}) do connection:Disconnect() end
                end
            end
        end
    end
    for _,c in ipairs(self.Connections) do c:Disconnect() end
    self.Gui:Destroy()
    local i=table.find(Library.Windows,self)
    if i then table.remove(Library.Windows,i) end
end

-- Profiles are stored together in one namespaced JSON file.
-- Storage is optional; a caller can supply a custom Load/Save adapter or disable it.
local MAX_CONFIG_BYTES = 256 * 1024
local function validPayload(data)
    if type(data)~="table" or data.version~=1 or not validName(data.active)
        or type(data.profiles)~="table" then return false end
    if type(data.autoSave)~="boolean" and data.autoSave~=nil then return false end
    if type(data.autoLoad)~="boolean" and data.autoLoad~=nil then return false end
    local count=0
    for name,values in pairs(data.profiles) do
        count=count+1
        if count>64 or not validName(name) or type(values)~="table" then return false end
        local flags=0
        for flag,v in pairs(values) do
            flags=flags+1
            if flags>500 or type(flag)~="string" or #flag>128 then return false end
            local kind=type(v)
            if kind=="number" then
                if v~=v or math.abs(v)==math.huge then return false end
            elseif kind=="string" then
                if #v>48000 then return false end
            elseif kind=="table" then
                if #v>500 then return false end
                for k,item in pairs(v) do
                    if type(k)~="number" or k%1~=0 or k<1 or k>#v then return false end
                    if type(item)~="string" and type(item)~="number" then return false end
                    if type(item)=="number" and (item~=item or math.abs(item)==math.huge) then return false end
                    if type(item)=="string" and #item>48000 then return false end
                end
            elseif kind~="boolean" then return false end
        end
    end
    return data.profiles[data.active]~=nil
end

function Library:CreateFileAdapter(config)
    config=config or {}
    local folder=config.FolderName or "ClarkUI"
    local filename=config.FileName or "Default"
    if not validName(folder) or not validName(filename) then
        return nil,"FolderName and FileName must use letters, numbers, _ or - (1-32 characters)"
    end
    -- Only the configured folder and JSON file are accessed; no arbitrary paths.
    local fs=config.FileSystem or {
        isfile=isfile, readfile=readfile, writefile=writefile,
        isfolder=isfolder, makefolder=makefolder,
    }
    for _,name in ipairs({"isfile","readfile","writefile","isfolder","makefolder"}) do
        if type(fs[name])~="function" then return nil,"Filesystem functions unavailable" end
    end
    local path=folder.."/"..filename..(config.PerPlace==true and ("_"..tostring(game.PlaceId)) or "")..".json"
    local adapter={Path=path,Kind="Local file"}
    function adapter:Load()
        local ok,result=pcall(function()
            if not fs.isfile(path) then return nil end
            local raw=fs.readfile(path)
            if type(raw)~="string" or #raw>MAX_CONFIG_BYTES then error("Invalid config file size") end
            local data=Http:JSONDecode(raw)
            if not validPayload(data) then error("Invalid config format") end
            return data
        end)
        if not ok then return false,"Cannot load config: "..tostring(result) end
        return result
    end
    function adapter:Save(data)
        if not validPayload(data) then return false,"Invalid config data or too many profiles/flags" end
        local ok,err=pcall(function()
            local raw=Http:JSONEncode(data)
            if #raw>MAX_CONFIG_BYTES then error("Config exceeds 256 KB") end
            if not fs.isfolder(folder) then fs.makefolder(folder) end
            fs.writefile(path,raw)
        end)
        if not ok then return false,"Cannot save config: "..tostring(err) end
        return true,"Saved locally"
    end
    return adapter
end

function Window:GetConfigurationPath()
    return self.Config.Adapter and self.Config.Adapter.Path or nil
end
function Window:GetConfigStatus()
    return {Enabled=self.Config.Enabled==true,Ready=self.ConfigReady==true,
        AutoSave=self.AutoSave,AutoLoad=self.AutoLoad,ActiveProfile=self.ActiveProfile,
        Storage=self.Config.Adapter and (self.Config.Adapter.Kind or "Custom adapter") or "Session only",
        Path=self:GetConfigurationPath(),Error=self.StorageError,Warning=self.StorageWarning,Dirty=self.Dirty==true}
end
function Window:_ensureReady()
    if not self.Config.Enabled then return false,"Config disabled" end
    if self.ConfigReady then return true end
    return self:Initialize()
end
function Window:_snapshot(name)
    local values=copy(self.Profiles[name or self.ActiveProfile] or {})
    for flag,control in pairs(self.Flags) do values[flag]=copy(control.Value) end
    return values
end
function Window:_persist()
    if not self.Config.Enabled then return false,"Config disabled" end
    if not self.ConfigReady then return false,"Config storage not ready" end
    if not self.Config.Adapter then return true,"Session only (not saved to disk)" end
    if self.Saving then self.SaveAgain=true; return true,"Queued" end
    self.Saving=true
    local payload={version=1,active=self.ActiveProfile,autoSave=self.AutoSave,autoLoad=self.AutoLoad,profiles=copy(self.Profiles)}
    local ok,result,reason=pcall(self.Config.Adapter.Save,self.Config.Adapter,payload)
    self.Saving=false
    if self.SaveAgain then self.SaveAgain=false; task.defer(function() if not self.Destroyed then self:_persist() end end) end
    if not ok or result==false then
        local message=tostring(ok and reason or result)
        self.StorageError=message
        warn("[ClarkUI] Config save: "..message)
        return false,message
    end
    self.StorageError=nil
    return true,reason or "Saved"
end
function Window:_schedule()
    if not self.Config.Enabled or not self.ConfigReady or self.Applying then return end
    self.Dirty=true
    if not self.AutoSave then return end
    self.SaveRevision=self.SaveRevision+1
    local rev=self.SaveRevision
    task.delay(self.Config.Debounce,function()
        if not self.Destroyed and self.AutoSave and self.SaveRevision==rev then
            self:SaveConfiguration()
        end
    end)
end
function Window:_refreshConfigTabs()
    for _,tab in ipairs(self.Tabs) do if tab._refreshConfig then tab._refreshConfig() end end
end
function Window:SaveConfiguration(name)
    local ok,err=self:_ensureReady()
    if not ok then return false,err end
    name=name or self.ActiveProfile
    if not validName(name) then return false,"Invalid profile name" end
    if not self.Profiles[name] and #self:ListConfigurations()>=64 then return false,"Profile limit reached (64)" end
    self.SaveRevision=self.SaveRevision+1
    self.Profiles[name]=self:_snapshot(name)
    local saved,message=self:_persist()
    if saved and name==self.ActiveProfile then self.Dirty=false end
    self:_refreshConfigTabs()
    return saved,message
end
function Window:_apply(values)
    self.Applying=true
    for flag,control in pairs(self.Flags) do
        local value=values[flag]
        if value==nil then value=copy(control.Default) end
        if not control:Set(value,false) then control:Set(copy(control.Default),false) end
    end
    if self.Config.ApplyCallbacks ~= false and not self.GateLocked then
        for _,control in pairs(self.Flags) do
            if control.OnLoad then safe(control.OnLoad,copy(control.Value)) end
        end
    end
    self.Applying=false
end
function Window:LoadConfiguration(name)
    local ok,err=self:_ensureReady()
    if not ok then return false,err end
    name=name or self.ActiveProfile
    local profile=self.Profiles[name]
    if not profile then return false,"Profile not found" end
    -- Preserve pending autosaved changes only when switching to another profile.
    if self.AutoSave and self.Dirty and name~=self.ActiveProfile then
        self.Profiles[self.ActiveProfile]=self:_snapshot()
    end
    local switched=name~=self.ActiveProfile
    self.SaveRevision=self.SaveRevision+1
    self.ActiveProfile=name
    self:_apply(profile)
    self.Dirty=false
    self:_refreshConfigTabs()
    if switched and self.Config.RestoreActiveProfile~=false then
        local saved,message=self:_persist()
        if not saved then return false,"Profile loaded but selection could not be saved: "..tostring(message) end
    end
    return true,"Loaded "..name
end
function Window:ListConfigurations()
    local names={}
    for name in pairs(self.Profiles) do table.insert(names,name) end
    table.sort(names)
    return names
end
function Window:CreateConfiguration(name)
    local ok,err=self:_ensureReady()
    if not ok then return false,err end
    if not validName(name) or self.Profiles[name] then return false,"Invalid or existing profile" end
    if #self:ListConfigurations()>=64 then return false,"Profile limit reached (64)" end
    self.SaveRevision=self.SaveRevision+1
    if self.AutoSave and self.Dirty then self.Profiles[self.ActiveProfile]=self:_snapshot() end
    self.Profiles[name]=self:_snapshot(name)
    self.ActiveProfile=name
    local saved,message=self:_persist()
    if saved then self.Dirty=false end
    self:_refreshConfigTabs()
    return saved,message
end
function Window:DeleteConfiguration(name)
    local ok,err=self:_ensureReady()
    if not ok then return false,err end
    if name==self.ActiveProfile then return false,"Switch profiles before deleting" end
    if not self.Profiles[name] then return false,"Profile not found" end
    self.Profiles[name]=nil
    local saved,message=self:_persist(); self:_refreshConfigTabs()
    return saved,message
end
function Window:RenameConfiguration(old,newName)
    local ok,err=self:_ensureReady()
    if not ok then return false,err end
    if not self.Profiles[old] or not validName(newName) or self.Profiles[newName] then return false,"Invalid name or profile" end
    self.Profiles[newName]=self.Profiles[old]; self.Profiles[old]=nil
    if self.ActiveProfile==old then self.ActiveProfile=newName end
    local saved,message=self:_persist(); self:_refreshConfigTabs()
    return saved,message
end
function Window:SetAutoSave(value)
    local ok,err=self:_ensureReady()
    if not ok then return false,err end
    self.AutoSave=not not value
    self.SaveRevision=self.SaveRevision+1
    -- Enabling autosave writes current values; disabling it never saves unsaved controls.
    if self.AutoSave then self.Profiles[self.ActiveProfile]=self:_snapshot() end
    local saved,message=self:_persist()
    if saved and self.AutoSave then self.Dirty=false end
    self:_refreshConfigTabs()
    return saved,message
end
function Window:SetAutoLoad(value)
    local ok,err=self:_ensureReady()
    if not ok then return false,err end
    self.AutoLoad=not not value
    local saved,message=self:_persist(); self:_refreshConfigTabs()
    return saved,message
end
function Window:ResetConfiguration(save)
    local ok,err=self:_ensureReady()
    if not ok then return false,err end
    self:_apply({})
    self.Dirty=true
    if save==true or (save~=false and self.AutoSave) then return self:SaveConfiguration() end
    return true,"Defaults applied (not saved)"
end
function Window:ExportConfiguration()
    return Http:JSONEncode({version=1,values=self:_snapshot()})
end
function Window:ImportConfiguration(json,save)
    local ready,err=self:_ensureReady()
    if not ready then return false,err end
    if type(json)~="string" or #json>MAX_CONFIG_BYTES then return false,"Invalid JSON size" end
    local ok,data=pcall(Http.JSONDecode,Http,json)
    if not ok or type(data)~="table" or data.version~=1 or type(data.values)~="table" then return false,"Invalid configuration" end
    if not validPayload({version=1,active="Import",profiles={Import=data.values}}) then return false,"Invalid configuration values" end
    self:_apply(data.values)
    self.Dirty=true
    if save==true or (save~=false and self.AutoSave) then return self:SaveConfiguration() end
    return true,"Imported (not saved)"
end

-- Explicit initialization is recommended after creating all controls.
-- Automatic initialization also works, including flags registered later.
function Window:Initialize()
    if self.ConfigReady then return true end
    if self.Initializing then return false,"Already initializing" end
    self.Initializing=true
    if self.Config.Enabled and self.Config.Adapter then
        local ok,data,err=pcall(self.Config.Adapter.Load,self.Config.Adapter)
        if not ok or data==false or (data~=nil and not validPayload(data)) then
            self.Initializing=false
            self.StorageError=tostring(not ok and data or (data==false and err or "Invalid stored configuration"))
            if self.Notify and self.Notices then self:Notify({Title="Config unavailable",Content=self.StorageError,Duration=5}) end
            return false,self.StorageError
        end
        if type(data)=="table" then
            self.Profiles=copy(data.profiles)
            if self.Config.RememberPreferences==true then
                if type(data.autoSave)=="boolean" then self.AutoSave=data.autoSave end
                if type(data.autoLoad)=="boolean" then self.AutoLoad=data.autoLoad end
            end
            if self.Config.RestoreActiveProfile~=false and validName(data.active) and self.Profiles[data.active] then self.ActiveProfile=data.active end
        end
    end
    self.Initializing=false
    self.ConfigReady=true
    self.StorageError=nil
    if self.Config.Enabled and self.AutoLoad and self.Profiles[self.ActiveProfile] then self:_apply(self.Profiles[self.ActiveProfile]) end
    if not self.Profiles[self.ActiveProfile] then self.Profiles[self.ActiveProfile]=self:_snapshot() end
    self.Dirty=false
    self:_refreshConfigTabs()
    return true
end

function Window:_select(tab)
    self:_hideTooltip()
    self.ActiveTab=tab
    for _,t in ipairs(self.Tabs) do
        t.Page.Visible=t==tab
        t.Button.BackgroundColor3=t==tab and self.Theme.Control or self.Theme.Sidebar
        t.Button.TextColor3=t==tab and self.Theme.Accent or self.Theme.Muted
    end
    self.PageTitle.Text=self:Translate(tab.Name)
    self.Search.Text=""
    tab:_reflow()
end
function Tab:_reflow()
    if self.Window.ActiveTab==self then self.Window:_hideTooltip() end
    local query=self.Window.ActiveTab==self and self.Window.Search.Text:lower() or ""
    for i,entry in ipairs(self.Rows) do
        entry.Frame.LayoutOrder=i
        local matches=query=="" or string.find(entry.Name,query,1,true)~=nil or string.find(entry.LocalizedName or "",query,1,true)~=nil
        local hiddenBySection=entry.Section and entry.Section.Collapsed and query==""
        entry.Frame.Visible=not entry.Hidden and not hiddenBySection and matches
    end
end
function Window:CreateTab(name,icon)
    if type(name)=="table" then icon=name.Icon or name.icon;name=name.Name or name.name end
    name=name or "Tab"
    local t=setmetatable({Window=self,Name=tostring(name),Rows={}},Tab)
    t.Button=self:_button(self.Nav,(icon and tostring(icon).."   " or "")..self:Translate(t.Name),{Size=self.Compact and UDim2.fromOffset(106,36) or UDim2.new(1,0,0,38),TextXAlignment=Enum.TextXAlignment.Left},"Sidebar")
    local p=new("UIPadding",t.Button,{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)})
    t.Page=scrolling(self.Content,{Size=UDim2.fromScale(1,1),Visible=false})
    pad(t.Page,4); layout(t.Page,8)
    table.insert(self.Tabs,t)
    self:_connect(t.Button.Activated,function() self:_select(t) end)
    self:_connect(t.Page:GetPropertyChangedSignal("CanvasPosition"),function() if self.ActiveTab==t then self:_hideTooltip() end end)
    if not self.ActiveTab then self:_select(t) end
    return t
end
function Tab:_row(name,height)
    local w=self.Window
    local row=w:_box(self.Page,"Panel",{Size=UDim2.new(1,-3,0,height or 48),LayoutOrder=#self.Rows+1})
    corner(row,8)
    table.insert(self.Rows,{Name=tostring(name or ""):lower(),LocalizedName=w:Translate(name):lower(),Frame=row,Section=self.ActiveSection})
    return row
end
function Tab:_label(row,name,width)
    return self.Window:_text(row,name,13,"Text",{Position=UDim2.fromOffset(12,0),Size=UDim2.new(width or 0.55,-14,0,44)})
end
function Tab:_control(options,default,normalize,render,fire)
    local w=self.Window
    local c={Default=copy(default),Value=copy(default),OnLoad=fire,Observers={}}
    function c:Get() return copy(self.Value) end
    function c:Set(value, callback)
        if self.Destroyed then return false end
        local ok,normalized=pcall(normalize,value)
        if not ok or normalized==nil then return false end
        self.Value=copy(normalized)
        render(self.Value)
        if callback~=false and not w.GateLocked then
            safe(fire,copy(self.Value))
            for _,observer in pairs(self.Observers) do safe(observer,copy(self.Value)) end
        end
        if options.Flag and w.Flags[options.Flag]==self then w:_schedule() end
        return true
    end
    function c:Reset(callback) return self:Set(copy(self.Default),callback) end
    function c:OnChanged(fn)
        assert(type(fn)=="function","Expected a callback")
        local token={}; self.Observers[token]=fn
        return {Disconnect=function() self.Observers[token]=nil end}
    end
    c:Set(default,false)
    if options.Flag then
        assert(type(options.Flag)=="string" and options.Flag~="" and #options.Flag<=128,"Flag must be a non-empty string (up to 128 bytes)")
        assert(not w.Flags[options.Flag],"Duplicate Flag: "..options.Flag)
        w.Flags[options.Flag]=c
        if w.Config.Enabled and w.ConfigReady and w.AutoLoad then
            local profile=w.Profiles[w.ActiveProfile]
            if profile and profile[options.Flag]~=nil then
                w.Applying=true
                c:Set(profile[options.Flag],false)
                if w.Config.ApplyCallbacks~=false and not w.GateLocked then safe(c.OnLoad,copy(c.Value)) end
                w.Applying=false
            end
        end
    end
    return c
end
function Tab:CreateSection(name)
    local opts=type(name)=="table" and name or {Name=name}
    local title=tostring(opts.Name or opts.Title or "Section")
    local row=self:_row(title,29)
    self.Rows[#self.Rows].Section=nil
    local section={Collapsed=opts.Collapsed==true}
    self.ActiveSection=section
    row.BackgroundTransparency=1
    local w=self.Window
    local l=w:_text(row,w.RTL and title or string.upper(title),11,"Muted",{Position=UDim2.fromOffset(5,0),Size=UDim2.new(1,-35,1,0)})
    local button=w:_button(row,"",{AnchorPoint=Vector2.new(1,0),Position=UDim2.fromScale(1,0),Size=UDim2.fromOffset(34,29),BackgroundTransparency=1})
    local handle={Section=section}
    function handle:SetCollapsed(v)
        section.Collapsed=not not v
        button.Text=section.Collapsed and "+" or "−"
        self.TabRef:_reflow()
    end
    handle.TabRef=self
    function handle:IsCollapsed() return section.Collapsed end
    function handle:Set(value) title=tostring(value);l.Text=w:Translate(w.RTL and title or string.upper(title)) end
    button.Visible=opts.Collapsible~=false
    w:_connect(button.Activated,function() handle:SetCollapsed(not section.Collapsed) end)
    handle:SetCollapsed(section.Collapsed)
    return handle
end
function Tab:CreateDivider()
    local row=self:_row("Divider",12);row.BackgroundTransparency=1
    self.Window:_box(row,"Border",{Position=UDim2.new(0,4,0.5,0),Size=UDim2.new(1,-8,0,1)})
    return {}
end
function Tab:CreateLabel(name)
    local row=self:_row(name,42)
    local l=self:_label(row,name,1)
    return {Set=function(_,s) l.Text=self.Window:Translate(s) end}
end
function Tab:CreateParagraph(o)
    local row=self:_row(o.Title or "Info",86)
    local w=self.Window
    local l=w:_text(row,o.Title or "Info",14,"Text",{Position=UDim2.fromOffset(12,8),Size=UDim2.new(1,-24,0,20)})
    local b=w:_text(row,o.Content or "",12,"Muted",{Position=UDim2.fromOffset(12,31),Size=UDim2.new(1,-24,0,48),TextWrapped=true,TextTruncate=Enum.TextTruncate.None,TextYAlignment=Enum.TextYAlignment.Top})
    return {Set=function(_,v) l.Text=v.Title and w:Translate(v.Title) or l.Text; b.Text=v.Content and w:Translate(v.Content) or b.Text end}
end
function Tab:CreateButton(o)
    local w=self.Window; local row=self:_row(o.Name,48)
    local b=w:_button(row,o.Name or "Button",{Position=UDim2.fromOffset(8,6),Size=UDim2.new(1,-16,1,-12)})
    w:_connect(b.Activated,function() safe(o.Callback) end)
    return {Set=function(_,s) b.Text=w:Translate(s) end}
end
function Tab:CreateToggle(o)
    local w=self.Window; local row=self:_row(o.Name,48); self:_label(row,o.Name)
    local b=w:_button(row,"",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-12,0.5,0),Size=UDim2.fromOffset(46,25)})
    corner(b,13)
    local knob=w:_box(b,"Text",{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(19,19)}); corner(knob,12)
    local c=self:_control(o,o.CurrentValue==true,function(v) if type(v)=="boolean" then return v end end,function(v)
        w:_animate(b,{BackgroundColor3=v and w.Theme.Accent or w.Theme.Control})
        w:_animate(knob,{Position=UDim2.fromOffset(v and 24 or 3,3)})
    end,o.Callback)
    table.insert(w.Refreshers,function() b.BackgroundColor3=c.Value and w.Theme.Accent or w.Theme.Control end)
    w:_connect(b.Activated,function() c:Set(not c.Value) end)
    return c
end
function Tab:CreateSlider(o)
    local w=self.Window; local row=self:_row(o.Name,75); self:_label(row,o.Name,0.68)
    local min,max=tonumber(o.Range and o.Range[1]) or 0,tonumber(o.Range and o.Range[2]) or 100
    if max<=min then max=min+1 end
    local step=math.max(tonumber(o.Increment) or 1,0.000001)
    local number=w:_text(row,"",12,"Accent",{Position=UDim2.new(0.68,0,0,0),Size=UDim2.new(0.32,-12,0,44),TextXAlignment=Enum.TextXAlignment.Right})
    local hit=w:_button(row,"",{Position=UDim2.new(0,12,0,42),Size=UDim2.new(1,-24,0,27),BackgroundTransparency=1})
    local bar=w:_box(hit,"Control",{Position=UDim2.new(0,0,0.5,-3),Size=UDim2.new(1,0,0,6)}); corner(bar,3)
    local fill=w:_box(bar,"Accent",{Size=UDim2.fromScale(0,1)}); corner(fill,3)
    local knob=w:_box(bar,"Text",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0,0.5),Size=UDim2.fromOffset(13,13)}); corner(knob,8)
    local function normalize(v)
        if type(v)~="number" or v~=v then return nil end
        return math.clamp(min+math.floor((v-min)/step+0.5)*step,min,max)
    end
    local c=self:_control(o,normalize(tonumber(o.CurrentValue) or min),normalize,function(v)
        local a=(v-min)/(max-min); fill.Size=UDim2.fromScale(a,1); knob.Position=UDim2.fromScale(a,0.5)
        number.Text=string.format("%.6g",v)..(o.Suffix and " "..o.Suffix or "")
    end,o.Callback)
    local held=nil
    local function update(x)
        if c.Locked or w.GateLocked or hit.AbsoluteSize.X<=0 then return end
        c:Set(min+math.clamp((x-hit.AbsolutePosition.X)/hit.AbsoluteSize.X,0,1)*(max-min))
    end
    w:_connect(hit.InputBegan,function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then held=i; self.Page.ScrollingEnabled=false; update(i.Position.X) end
    end)
    w:_connect(UIS.InputChanged,function(i)
        if held and (i==held or (held.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then update(i.Position.X) end
    end)
    w:_connect(UIS.InputEnded,function(i) if i==held or (held and i.UserInputType==held.UserInputType and i.UserInputType==Enum.UserInputType.MouseButton1) then held=nil; self.Page.ScrollingEnabled=true end end)
    return c
end
function Tab:CreateDropdown(o)
    local w=self.Window; local row=self:_row(o.Name,48); self:_label(row,o.Name,0.44)
    local multi=o.MultipleOptions==true
    local options={}
    local function setOptions(items)
        options={}
        for _,v in ipairs(items or {}) do if type(v)=="string" and not table.find(options,v) then table.insert(options,v) end end
    end
    setOptions(o.Options)
    local b=w:_button(row,"",{Position=UDim2.new(0.44,0,0,7),Size=UDim2.new(0.56,-9,0,34),TextTruncate=Enum.TextTruncate.AtEnd})
    local list=scrolling(row,{Position=UDim2.fromOffset(10,49),Size=UDim2.new(1,-20,0,0),Visible=false})
    layout(list,4)
    local function normalize(v)
        if multi then
            if type(v)=="string" then v={v} end
            if type(v)~="table" then return nil end
            local out={}
            for _,item in ipairs(options) do if table.find(v,item) then table.insert(out,item) end end
            return out
        end
        if type(v)=="table" then v=v[1] end
        if type(v)=="string" and table.find(options,v) then return v end
        return options[1] or ""
    end
    local open=false
    local buttons={}
    local c
    local function render(v)
        local display={}
        if multi then for _,item in ipairs(v) do table.insert(display,w:Translate(item)) end end
        local label=multi and table.concat(display,w.RTL and "، " or ", ") or w:Translate(v)
        b.Text=(label~="" and label or w:Translate("Select"))..(open and "  ▴" or "  ▾")
        for option,button in pairs(buttons) do
            local selected=multi and table.find(v,option)~=nil or (not multi and v==option)
            button.TextColor3=selected and w.Theme.Accent or w.Theme.Text
            button.Text=(selected and "✓  " or "")..w:Translate(option)
        end
    end
    c=self:_control(o,normalize(o.CurrentOption or (multi and {} or options[1] or "")),normalize,render,o.Callback)
    local function toggle(v)
        open=v; list.Visible=v
        local h=math.min(#options*36,180)
        list.Size=UDim2.new(1,-20,0,h)
        row.Size=UDim2.new(1,-3,0,v and 57+h or 48)
        render(c.Value)
    end
    local function rebuild()
        for _,child in ipairs(list:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
        buttons={}
        for i,option in ipairs(options) do
            local btn=w:_button(list,option,{Size=UDim2.new(1,-4,0,32),LayoutOrder=i})
            buttons[option]=btn
            btn.Activated:Connect(function()
                if multi then
                    local vals=c:Get(); local index=table.find(vals,option)
                    if index then table.remove(vals,index) else table.insert(vals,option) end
                    c:Set(vals)
                else c:Set(option); toggle(false) end
            end)
        end
        render(c.Value)
        if open then toggle(true) end
    end
    rebuild()
    function c:Refresh(items,keep)
        setOptions(items)
        self:Set(keep and self.Value or (multi and {} or options[1] or ""),false)
        rebuild()
    end
    table.insert(w.Refreshers,function() render(c.Value) end)
    w:_connect(b.Activated,function() toggle(not open) end)
    return c
end
function Tab:CreateInput(o)
    local w=self.Window; local row=self:_row(o.Name,56); self:_label(row,o.Name,0.4)
    local b=new("TextBox",row,{Position=UDim2.new(0.4,0,0,9),Size=UDim2.new(0.6,-10,0,37),BorderSizePixel=0,
        Text="",PlaceholderText=w:Translate(o.PlaceholderText or "Enter text"),TextSize=13,Font=Enum.Font.Gotham,ClearTextOnFocus=false})
    corner(b,7); w:_track(b,"BackgroundColor3","Control"); w:_track(b,"TextColor3","Text"); w:_track(b,"PlaceholderColor3","Muted")
    w:_textDirection(b)
    if w.RTL then b.TextXAlignment=Enum.TextXAlignment.Right end
    local c=self:_control(o,tostring(o.CurrentValue or ""),function(v)
        if type(v)=="string" then
            if o.NumbersOnly and v~="" and tonumber(v)==nil then return nil end
            local limit=math.max(0,math.floor(tonumber(o.MaxLength) or 500))
            local ok,index=pcall(utf8.offset,v,limit+1)
            if ok then return index and string.sub(v,1,index-1) or v end
            return nil
        end
    end,function(v) b.Text=v end,o.Callback)
    w:_connect(b.FocusLost,function(enter)
        if not o.EnterOnly or enter then
            if not c:Set(b.Text) then b.Text=c.Value
            elseif o.RemoveTextAfterFocusLost then b.Text="" end
        else b.Text=c.Value end
    end)
    return c
end
function Tab:CreateKeybind(o)
    local w=self.Window; local row=self:_row(o.Name,48); self:_label(row,o.Name)
    local b=w:_button(row,"",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-10,0.5,0),Size=UDim2.new(0.43,0,0,34)})
    local c=self:_control(o,keyName(o.CurrentKeybind) or "F",keyName,function(v) b.Text=v end,o.ChangedCallback)
    local held=false
    w:_connect(b.Activated,function()
        if c.Locked or w.GateLocked then return end
        if UIS.TouchEnabled and not UIS.KeyboardEnabled then
            if o.HoldToInteract then safe(o.Callback,true); task.defer(function() safe(o.Callback,false) end)
            else safe(o.Callback,c.Value) end
            return
        end
        if w.Capture then w.Capture(nil) end
        b.Text=w:Translate("Press a key...")
        w.Capture=function(key)
            w.Capture=nil
            if key and key~=Enum.KeyCode.Escape then c:Set(key) else b.Text=c.Value end
        end
    end)
    w:_connect(UIS.InputBegan,function(i,processed)
        if not c.Locked and not w.GateLocked and not processed and not UIS:GetFocusedTextBox() and not w.Capture and not w.CaptureConsumed and i.UserInputType==Enum.UserInputType.Keyboard and i.KeyCode.Name==c.Value then
            if o.HoldToInteract then if not held then held=true; safe(o.Callback,true) end
            else safe(o.Callback,c.Value) end
        end
    end)
    w:_connect(UIS.InputEnded,function(i)
        if held and i.KeyCode.Name==c.Value then held=false; safe(o.Callback,false) end
    end)
    w:_connect(UIS.WindowFocusReleased,function() if held then held=false;safe(o.Callback,false) end end)
    c.Release=function() if held then held=false;safe(o.Callback,false) end end
    return c
end
function Tab:CreateColorPicker(o)
    local w=self.Window; local row=self:_row(o.Name,48); self:_label(row,o.Name)
    local b=w:_button(row,"",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-11,0,8),Size=UDim2.fromOffset(58,32)})
    local colorArea=w:_box(row,nil,{Position=UDim2.fromOffset(12,53),Size=UDim2.new(1,-24,0,128),Visible=false})
    layout(colorArea,6)
    local channels={}
    for i,name in ipairs({"R","G","B"}) do
        local f=w:_box(colorArea,nil,{Size=UDim2.new(1,0,0,39),LayoutOrder=i})
        w:_text(f,name,12,"Muted",{Size=UDim2.fromOffset(24,39)})
        local hit=w:_button(f,"",{Position=UDim2.fromOffset(26,0),Size=UDim2.new(1,-70,1,0),BackgroundTransparency=1})
        local track=w:_box(hit,"Control",{Position=UDim2.new(0,0,0.5,-4),Size=UDim2.new(1,0,0,8)}); corner(track,4)
        local fill=w:_box(track,"Accent",{Size=UDim2.fromScale(0,1)}); corner(fill,4)
        local val=w:_text(f,"0",12,"Text",{AnchorPoint=Vector2.new(1,0),Position=UDim2.fromScale(1,0),Size=UDim2.fromOffset(40,39),TextXAlignment=Enum.TextXAlignment.Right})
        channels[i]={hit=hit,fill=fill,val=val}
    end
    local function normalize(v)
        if typeof(v)=="Color3" then v={v.R,v.G,v.B} end
        if type(v)~="table" then return nil end
        local rgb={}
        for i=1,3 do if type(v[i])~="number" or v[i]~=v[i] then return nil end; rgb[i]=math.clamp(v[i],0,1) end
        return rgb
    end
    local function render(v)
        b.BackgroundColor3=Color3.new(v[1],v[2],v[3])
        for i,ch in ipairs(channels) do ch.fill.Size=UDim2.fromScale(v[i],1); ch.val.Text=tostring(math.round(v[i]*255)) end
    end
    local c=self:_control(o,normalize(o.Color or Color3.fromRGB(158,117,255)),normalize,render,function(v) safe(o.Callback,Color3.new(v[1],v[2],v[3])) end)
    function c:GetColor() return Color3.new(self.Value[1],self.Value[2],self.Value[3]) end
    table.insert(w.Refreshers,function() render(c.Value) end)
    w:_connect(b.Activated,function()
        colorArea.Visible=not colorArea.Visible; row.Size=UDim2.new(1,-3,0,colorArea.Visible and 188 or 48)
    end)
    for i,ch in ipairs(channels) do
        local held
        local function update(x)
            if c.Locked or w.GateLocked or ch.hit.AbsoluteSize.X<=0 then return end
            local v=c:Get(); v[i]=math.round(math.clamp((x-ch.hit.AbsolutePosition.X)/ch.hit.AbsoluteSize.X,0,1)*255)/255; c:Set(v)
        end
        w:_connect(ch.hit.InputBegan,function(input)
            if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then held=input; self.Page.ScrollingEnabled=false; update(input.Position.X) end
        end)
        w:_connect(UIS.InputChanged,function(input)
            if held and (input==held or (held.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)) then update(input.Position.X) end
        end)
        w:_connect(UIS.InputEnded,function(input)
            if input==held or (held and input.UserInputType==Enum.UserInputType.MouseButton1 and held.UserInputType==Enum.UserInputType.MouseButton1) then held=nil; self.Page.ScrollingEnabled=true end
        end)
    end
    return c
end

-- Optional ready-made configuration page. Nothing is added unless requested.
function Window:CreateConfigTab(name)
    local t=self:CreateTab(name or "Configs","▤")
    if self.Config.RememberPreferences==nil then self.Config.RememberPreferences=true end
    if not self.Config.Enabled then
        t:CreateLabel("Configuration saving is disabled")
        return t
    end
    t:CreateParagraph({Title="Profiles",Content="Save, load or share your UI preferences. Profile names: letters, numbers, _ or -."})
    local chosen=t:CreateDropdown({Name="Profile",Options=self:ListConfigurations(),CurrentOption=self.ActiveProfile})
    local profileName=t:CreateInput({Name="New name",PlaceholderText="Profile name"})
    local status=t:CreateLabel("Active: "..self.ActiveProfile)
    local storage=t:CreateLabel("Storage: "..self:GetConfigStatus().Storage)
    local auto,load
    local function result(ok,message)
        self:Notify({Title=ok and "Configuration" or "Config error",Content=tostring(message or (ok and "Done" or "Failed"))})
    end
    auto=t:CreateToggle({Name="Auto save",CurrentValue=self.AutoSave,Callback=function(v) result(self:SetAutoSave(v)) end})
    load=t:CreateToggle({Name="Auto load on startup",CurrentValue=self.AutoLoad,Callback=function(v) result(self:SetAutoLoad(v)) end})
    t:CreateButton({Name="Save active",Callback=function() result(self:SaveConfiguration()) end})
    t:CreateButton({Name="Load selected",Callback=function() result(self:LoadConfiguration(chosen:Get())) end})
    t:CreateButton({Name="Create profile",Callback=function() result(self:CreateConfiguration(profileName:Get())) end})
    t:CreateButton({Name="Rename selected",Callback=function() result(self:RenameConfiguration(chosen:Get(),profileName:Get())) end})
    t:CreateButton({Name="Delete selected",Callback=function() result(self:DeleteConfiguration(chosen:Get())) end})
    t:CreateButton({Name="Reset active to defaults",Callback=function() result(self:ResetConfiguration()) end})
    local json=t:CreateInput({Name="Config JSON",PlaceholderText="Paste or select text",MaxLength=MAX_CONFIG_BYTES})
    t:CreateButton({Name="Export to text",Callback=function() json:Set(self:ExportConfiguration(),false) end})
    t:CreateButton({Name="Import from text",Callback=function() result(self:ImportConfiguration(json:Get())) end})
    t._refreshConfig=function()
        chosen:Refresh(self:ListConfigurations(),true)
        if not table.find(self:ListConfigurations(),chosen:Get()) then chosen:Set(self.ActiveProfile,false) end
        auto:Set(self.AutoSave,false); load:Set(self.AutoLoad,false)
        status:Set("Active: "..self.ActiveProfile)
        storage:Set("Storage: "..self:GetConfigStatus().Storage..(self.StorageError and " (error)" or ""))
    end
    t._refreshConfig()
    return t
end

-- Optional loading card and local-only access prompt. Not authentication.
function Window:CreateSettingsTab(name)
    local tab=self:CreateTab(name or "UI Settings","⚙")
    local names={}
    for themeName in pairs(Library.Themes) do table.insert(names,themeName) end
    table.sort(names)
    tab:CreateSection("Appearance")
    tab:CreateDropdown({Name="Theme",Options=names,CurrentOption="Dark",Callback=function(value) self:SetTheme(value) end})
    tab:CreateColorPicker({Name="Accent",Color=self.Theme.Accent,Callback=function(value)
        local theme=table.clone(self.Theme);theme.Accent=value;self:SetTheme(theme)
    end})
    tab:CreateKeybind({Name="Menu key",CurrentKeybind=self.MenuKey,ChangedCallback=function(value) self:SetToggleKey(value) end})
    if self.IsMobile then
        tab:CreateToggle({Name="Floating button",CurrentValue=self.Floating.Visible,Callback=function(value) self:SetFloatingButton(value) end})
    end
    tab:CreateToggle({Name="Animations",CurrentValue=self.Animations,Callback=function(v) self:SetAnimations(v) end})
    tab:CreateButton({Name="Hide menu",Callback=function() self:Hide() end})
    return tab
end
function Window:_showLoading(o)
    if not o.LoadingTitle and not o.LoadingSubtitle then return end
    local overlay=self:_box(self.Root,"Background",{Position=UDim2.fromOffset(1,1),Size=UDim2.new(1,-2,1,-2),ZIndex=80,Active=true})
    corner(overlay,math.max(0,(self.CornerRadius or 16)-1))
    self:_text(overlay,o.LoadingTitle or "Loading",22,"Accent",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.44),Size=UDim2.new(1,-24,0,32),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=81})
    self:_text(overlay,o.LoadingSubtitle or "",13,"Muted",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.56),Size=UDim2.new(1,-24,0,28),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=81})
    task.delay(math.clamp(tonumber(o.LoadingDuration) or 0.8,0.1,10),function() if overlay.Parent then overlay:Destroy() end end)
end
function Window:_showKeyGate(settings)
    settings=settings or {}
    local keys=settings.Key or settings.Keys
    if type(keys)=="string" then keys={keys} end
    assert(type(keys)=="table" and #keys>0,"KeySystem requires local KeySettings.Key")
    self.GateLocked=true
    local overlay=self:_box(self.Root,"Background",{Position=UDim2.fromOffset(1,1),Size=UDim2.new(1,-2,1,-2),ZIndex=60,Active=true})
    corner(overlay,math.max(0,(self.CornerRadius or 16)-1))
    local card=self:_box(overlay,"Panel",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.new(0.85,0,0,185),ZIndex=61});corner(card,10)
    self:_text(card,settings.Title or "Access key",18,"Accent",{Position=UDim2.fromOffset(14,10),Size=UDim2.new(1,-28,0,28),ZIndex=62})
    self:_text(card,settings.Note or settings.Subtitle or "Enter your key to open this UI.",12,"Muted",{Position=UDim2.fromOffset(14,43),Size=UDim2.new(1,-28,0,32),TextWrapped=true,ZIndex=62})
    local input=new("TextBox",card,{Position=UDim2.fromOffset(14,81),Size=UDim2.new(1,-28,0,36),Text="",PlaceholderText=self:Translate("Key"),ClearTextOnFocus=false,BorderSizePixel=0,Font=Enum.Font.Gotham,TextSize=14,ZIndex=62})
    corner(input,6);self:_track(input,"TextColor3","Text");self:_track(input,"BackgroundColor3","Control");self:_track(input,"PlaceholderColor3","Muted")
    local submit=self:_button(card,"Unlock",{Position=UDim2.fromOffset(14,126),Size=UDim2.new(1,-28,0,40),ZIndex=62},"Accent")
    local function check()
        if not self.GateLocked then return end
        if not table.find(keys,input.Text) then self:Notify({Title="Access key",Content="Incorrect key"});return end
        self.GateLocked=false
        overlay:Destroy()
        if self.ConfigReady and self.Config.ApplyCallbacks~=false and self.AutoLoad then
            for _,c in pairs(self.Flags) do safe(c.OnLoad,copy(c.Value)) end
        end
        safe(settings.Callback)
    end
    self:_connect(submit.Activated,check)
    self:_connect(input.FocusLost,function(enter) if enter then check() end end)
end

-- Shared element controls: visibility, lock, moving, deletion, local custom widgets.
function Tab:CreateCustom(o)
    local w=self.Window
    local row=self:_row(o.Name or o.name or "Custom",math.clamp(tonumber(o.Height or o.height) or 48,24,500))
    local initial=o.CurrentValue
    if initial==nil then initial=o.Value end
    if initial==nil then initial=o.value end
    assert(type(initial)=="string" or type(initial)=="number" or type(initial)=="boolean","Custom control requires a primitive value")
    if not o.Flag then o.Flag=o.flag end
    local update=o.Update or o.update
    local render=o.Render or o.render
    local ready=false
    local c=self:_control(o,initial,function(v) if type(v)==type(initial) then return v end end,function(v)
        if ready then safe(update,row,v,w.Theme) end
    end,o.Callback or o.callback)
    c.CustomConnections={}
    function c:Connect(signal,callback)
        local connection=signal:Connect(function(...)
            if not self.Locked and not self.Destroyed and not w.GateLocked then safe(callback,...) end
        end)
        table.insert(self.CustomConnections,connection)
        return connection
    end
    if type(render)=="function" then
        local ok,cleanup=pcall(render,row,c,w.Theme)
        if ok then c.Cleanup=cleanup else warn("[ClarkUI] Custom render: "..tostring(cleanup)) end
    end
    ready=true; safe(update,row,c.Value,w.Theme)
    table.insert(w.Refreshers,function() safe(update,row,c.Value,w.Theme) end)
    return c
end
function Tab:Select() self.Window:_select(self) end
function Tab:SetName(name)
    self.Name=tostring(name)
    self.Button.Text=self.Window:Translate(self.Name)
    if self.Window.ActiveTab==self then self.Window.PageTitle.Text=self.Window:Translate(self.Name) end
end

local function decorate(tab,c,entry,options,connections,refreshers)
    local w=tab.Window
    local frame=entry.Frame
    c.Frame=frame
    c.Locked=false
    c.Destroyed=false
    c._entry=entry
    local lock=w:_button(frame,"Locked",{Size=UDim2.fromScale(1,1),ZIndex=40,BackgroundTransparency=0.16,Visible=false},"Panel")
    c.TooltipTab=tab
    local infoButton,footer,hoverConnected
    local function trackDescriptionConnection(signal,callback)
        local connection=w:_connect(signal,callback)
        table.insert(connections,connection)
    end
    function c:GetDescription() return self.Description end
    function c:ShowDescription()
        return w:_showTooltip(self,infoButton or frame)
    end
    function c:HideDescription() w:_hideTooltip(self) end
    function c:SetDescription(value)
        if self.Destroyed then return false end
        if value~=nil and value~=false and type(value)~="string" then return false end
        self.Description=type(value)=="string" and value:match("%S") and value or nil
        w:_hideTooltip(self)
        if self.Description and not hoverConnected and not w.IsMobile then
            hoverConnected=true
            trackDescriptionConnection(frame.MouseEnter,function() if self.Description then w:_queueTooltip(self,frame) end end)
            trackDescriptionConnection(frame.MouseLeave,function() w:_hideTooltip(self) end)
        end
        if self.Description and w.IsMobile and not footer then
            -- A separate footer gives the info button its own touch target.
            -- This avoids covering toggles, dropdowns and slider thumbs.
            local wrapper=w:_box(tab.Page,nil,{Name="DescribedElement",Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=frame.LayoutOrder})
            layout(wrapper,2)
            frame.Parent=wrapper;frame.LayoutOrder=1
            footer=w:_box(wrapper,nil,{Size=UDim2.new(1,-3,0,30),LayoutOrder=2})
            infoButton=w:_button(footer,"ⓘ  "..w:Translate("Details"),{Size=UDim2.fromOffset(106,28),Position=w.RTL and UDim2.new(1,-106,0,0) or UDim2.fromOffset(0,0)},"Control")
            entry.Frame=wrapper
            self.Frame=wrapper
            self.DescriptionFooter=footer
            trackDescriptionConnection(infoButton.Activated,function()
                if w.TooltipOwner==self then w:_hideTooltip(self) else self:ShowDescription() end
            end)
        end
        if footer then footer.Visible=self.Description~=nil and w.TooltipsEnabled end
        tab:_reflow()
        return true
    end
    c.SetTooltip=c.SetDescription
    function c:Lock(message)
        self.Locked=true
        lock.Text=w:Translate(message or "Locked")
        lock.Visible=true
        if self.Release then self.Release() end
        return self
    end
    function c:Unlock() self.Locked=false;lock.Visible=false;return self end
    function c:SetVisible(value) entry.Hidden=not value;tab:_reflow();return self end
    function c:Hide() return self:SetVisible(false) end
    function c:Show() return self:SetVisible(true) end
    function c:MoveTo(index)
        local old=table.find(tab.Rows,entry)
        if old then
            table.remove(tab.Rows,old)
            index=math.clamp(math.floor(tonumber(index) or old),1,#tab.Rows+1)
            table.insert(tab.Rows,index,entry);tab:_reflow()
        end
        return self
    end
    function c:MoveToTop() return self:MoveTo(1) end
    function c:MoveToBottom() return self:MoveTo(#tab.Rows) end
    function c:MoveUp() return self:MoveTo((table.find(tab.Rows,entry) or 1)-1) end
    function c:MoveDown() return self:MoveTo((table.find(tab.Rows,entry) or 1)+1) end
    function c:Destroy()
        if self.Destroyed then return end
        self.Destroyed=true
        w:_hideTooltip(self)
        if self.Release then self.Release() end
        if self.Cleanup then safe(self.Cleanup) end
        for _,connection in ipairs(self.CustomConnections or {}) do connection:Disconnect() end
        for _,connection in ipairs(connections) do
            connection:Disconnect()
            local i=table.find(w.Connections,connection); if i then table.remove(w.Connections,i) end
        end
        for _,refresh in ipairs(refreshers) do
            local i=table.find(w.Refreshers,refresh);if i then table.remove(w.Refreshers,i) end
        end
        if type(options)=="table" and options.Flag and w.Flags[options.Flag]==self then w.Flags[options.Flag]=nil end
        local i=table.find(tab.Rows,entry);if i then table.remove(tab.Rows,i) end
        if self.Section then
            if tab.ActiveSection==self.Section then tab.ActiveSection=nil end
            for _,other in ipairs(tab.Rows) do if other.Section==self.Section then other.Section=nil end end
        end
        entry.Frame:Destroy();tab:_reflow()
        self.Page=nil
    end
    if type(options)=="table" then
        if options.Visible==false then c:Hide() end
        if options.Locked==true then c:Lock(options.LockReason) end
        local description=options.Description or options.Tooltip
        if type(description)=="string" then c:SetDescription(description) end
    end
    entry.Handle=c
    tab:_reflow()
    return c
end
for _,method in ipairs({"CreateSection","CreateDivider","CreateLabel","CreateParagraph","CreateButton","CreateToggle","CreateSlider","CreateDropdown","CreateInput","CreateKeybind","CreateColorPicker","CreateCustom"}) do
    local original=Tab[method]
    Tab[method]=function(self,options,...)
        local w=self.Window
        local nc,nr=#w.Connections,#w.Refreshers
        local rowIndex=#self.Rows+1
        local handle=original(self,options,...)
        local connections,refreshers={},{}
        for i=nc+1,#w.Connections do table.insert(connections,w.Connections[i]) end
        for i=nr+1,#w.Refreshers do table.insert(refreshers,w.Refreshers[i]) end
        return decorate(self,handle,self.Rows[rowIndex],options,connections,refreshers)
    end
end
function Tab:Destroy()
    local w=self.Window
    while #self.Rows>0 do
        local entry=self.Rows[#self.Rows]
        if entry.Handle then entry.Handle:Destroy() else table.remove(self.Rows) end
    end
    self.Button:Destroy();self.Page:Destroy()
    local i=table.find(w.Tabs,self);if i then table.remove(w.Tabs,i) end
    if w.ActiveTab==self then
        w.ActiveTab=nil
        if w.Tabs[1] then w:_select(w.Tabs[1]) else w.PageTitle.Text="" end
    end
end

function Library:CreateWindow(o)
    o=o or {}
    local config=table.clone(o.ConfigurationSaving or {})
    if config.RememberPreferences==nil and config.CreateConfigTab==true then config.RememberPreferences=true end
    config.Enabled=config.Enabled==true
    config.Debounce=math.clamp(tonumber(config.Debounce) or 0.6,0.1,30)
    local storageWarning
    if config.Enabled and not config.Adapter and config.Storage~="Memory" then
        assert(validName(config.FolderName or "ClarkUI"),"Invalid FolderName")
        assert(validName(config.FileName or "Default"),"Invalid FileName")
        config.Adapter,storageWarning=self:CreateFileAdapter(config)
    end
    local initialProfile=config.ProfileName or config.FileName or "Default"
    assert(validName(initialProfile),"Invalid ProfileName or FileName")
    local language=tostring(o.Language or "en"):lower()
    if language=="arabic" or language=="العربية" or language:match("^ar[%-%_]") then language="ar" end
    local w=setmetatable({Language=language,RTL=o.RTL==true or (o.RTL~=false and language=="ar"),
        Translations=type(o.Translations)=="table" and o.Translations or {},
        Animations=o.Animations~=false,AnimationDuration=math.clamp(tonumber(o.AnimationDuration) or 0.14,0.05,0.3),
        TooltipsEnabled=o.Tooltips~=false,TooltipDelay=math.clamp(tonumber(o.TooltipDelay) or 0.35,0,2),
        MenuVisible=true,VisibilityRevision=0,Config=config,AutoSave=config.AutoSave~=false,AutoLoad=config.AutoLoad~=false,ActiveProfile=initialProfile,
        Profiles={},Flags={},Connections={},Styled={},Refreshers={},Tabs={},SaveRevision=0,Theme=table.clone(self.Themes.Dark),StorageWarning=storageWarning},Window)
    if type(o.Theme)=="string" and self.Themes[o.Theme] then w.Theme=table.clone(self.Themes[o.Theme]) end
    if type(o.Theme)=="table" then for k,v in pairs(o.Theme) do if typeof(v)=="Color3" then w.Theme[k]=v end end end
    local player=Players.LocalPlayer
    while not player do
        Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
        player=Players.LocalPlayer
    end
    local playerGui=player:WaitForChild("PlayerGui")
    -- A host may expose its own local GUI container. Otherwise use PlayerGui.
    -- No changes to Roblox's native menus, and no server-side UI.
    local requestedLayer=o.GuiLayer or "Auto"
    assert(requestedLayer=="Auto" or requestedLayer=="Host" or requestedLayer=="PlayerGui","GuiLayer must be Auto, Host or PlayerGui")
    local parent=playerGui
    w.GuiLayer="PlayerGui"
    if o.Parent and typeof(o.Parent)=="Instance" and (o.Parent==playerGui or o.Parent:IsDescendantOf(playerGui)) then
        parent=o.Parent
    elseif requestedLayer~="PlayerGui" and type(gethui)=="function" then
        local ok,host=pcall(gethui)
        if ok and typeof(host)=="Instance" and host~=playerGui and not host:IsDescendantOf(playerGui) then
            parent=host
            w.GuiLayer="Host"
        else
            w.GuiLayerWarning="Host GUI container unavailable"
        end
    elseif requestedLayer=="Host" then
        w.GuiLayerWarning="Host GUI container unavailable"
    end
    local gui=new("ScreenGui",nil,{Name="ClarkUI",ResetOnSpawn=false,IgnoreGuiInset=false,DisplayOrder=math.clamp(tonumber(o.DisplayOrder) or 10000,0,100000),ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
    local mounted=pcall(function() gui.Parent=parent end)
    if not mounted then
        gui.Parent=playerGui
        w.GuiLayer="PlayerGui"
        w.GuiLayerWarning="Requested GUI container could not be used"
    end
    w.Gui=gui
    w.DisplayOrder=gui.DisplayOrder
    w.MenuKey=keyName(o.ToggleKey) or "K"
    if w.MenuKey=="Escape" then w.MenuKey="K" end
    w.KeepOpenOnEscape=o.KeepOpenOnEscape~=false
    if w.KeepOpenOnEscape then
        -- Preserve visibility while Roblox opens/closes its system menu.
        w.PauseMenuOpen=false
        local ok,isOpen=pcall(function() return GuiService.MenuIsOpen end)
        if ok then w.PauseMenuOpen=isOpen==true end
        w:_connect(GuiService.MenuOpened,function()
            w.PauseMenuOpen=true
            if not w.Destroyed then gui.Enabled=true; gui.DisplayOrder=w.DisplayOrder end
        end)
        w:_connect(GuiService.MenuClosed,function()
            w.PauseMenuOpen=false
            if not w.Destroyed then gui.Enabled=true; gui.DisplayOrder=w.DisplayOrder end
        end)
    end
    local root=w:_box(gui,"Background",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(680,460),ClipsDescendants=true})
    local radius=math.clamp(math.floor(tonumber(o.WindowCornerRadius) or 16),0,20)
    w.CornerRadius=radius
    w.Root=root; corner(root,radius)
    w.WindowScale=new("UIScale",root,{Scale=1})
    local stroke=new("UIStroke",root,{Thickness=1}); w:_track(stroke,"Color","Border")
    -- UICorner does not mask a Frame's descendants. Round the exposed edges
    -- of the actual header and sidebar, with a 1px inset for the outer outline.
    local innerRadius=math.max(0,radius-1)
    local header=w:_box(root,"Sidebar",{Name="Header",Position=UDim2.fromOffset(1,1),Size=UDim2.new(1,-2,0,47)})
    corner(header,innerRadius)
    -- Square only the inner bottom edge; the top corners stay rounded.
    w:_box(header,"Sidebar",{Name="HeaderInnerEdge",Position=UDim2.new(0,0,1,-innerRadius),Size=UDim2.new(1,0,0,innerRadius),Active=false})
    local logo=w:_box(header,"Accent",{Position=UDim2.fromOffset(13,14),Size=UDim2.fromOffset(5,20)}); corner(logo,3)
    w.Title=w:_text(header,o.Name or o.name or "Clark UI",17,"Text",{Position=UDim2.fromOffset(27,0),Size=UDim2.new(1,-122,1,0),Font=Enum.Font.GothamBold})
    local min=w:_button(header,"—",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-48,0.5,0),Size=UDim2.fromOffset(36,32)})
    local close=w:_button(header,"×",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-8,0.5,0),Size=UDim2.fromOffset(36,32)})
    w:_connect(min.Activated,function() w:SetVisible(false) end)
    w:_connect(close.Activated,function() w:SetVisible(false) end)
    local side=w:_box(root,"Sidebar",{Name="Sidebar",Position=UDim2.fromOffset(1,48),Size=UDim2.new(0,155,1,-49)})
    local sideCorner=corner(side,innerRadius)
    local sideTopFill=w:_box(side,"Sidebar",{Name="SidebarTopEdge",Size=UDim2.new(1,0,0,innerRadius),Active=false})
    local sideInnerFill=w:_box(side,"Sidebar",{Name="SidebarInnerEdge",
        Position=w.RTL and UDim2.fromOffset(0,0) or UDim2.new(1,-innerRadius,0,0),
        Size=UDim2.new(0,innerRadius,1,0),Active=false})
    local navTitle=w:_text(side,"NAVIGATION",10,"Muted",{Position=UDim2.fromOffset(12,5),Size=UDim2.new(1,-24,0,25)})
    w.Nav=scrolling(side,{Position=UDim2.fromOffset(8,34),Size=UDim2.new(1,-16,1,-68)})
    local navLayout=layout(w.Nav,4)
    local navFooter=w:_text(side,"CLARK  /  "..self.Version,10,"Muted",{Position=UDim2.new(0,12,1,-30),Size=UDim2.new(1,-20,0,24)})
    local main=w:_box(root,nil,{Position=UDim2.fromOffset(168,58),Size=UDim2.new(1,-180,1,-70)})
    w.PageTitle=w:_text(main,"",18,"Text",{Size=UDim2.new(0.48,0,0,36),Font=Enum.Font.GothamBold})
    local search=new("TextBox",main,{Position=UDim2.new(0.50,0,0,1),Size=UDim2.new(0.5,-2,0,34),Text="",PlaceholderText=w:Translate("Search controls"),TextSize=12,ClearTextOnFocus=false,Font=Enum.Font.Gotham,BorderSizePixel=0})
    corner(search,7); w:_track(search,"TextColor3","Text"); w:_track(search,"PlaceholderColor3","Muted"); w:_track(search,"BackgroundColor3","Control")
    w.Search=search
    w:_textDirection(search)
    if w.RTL then
        search.TextXAlignment=Enum.TextXAlignment.Right
        search.Position=UDim2.fromOffset(0,1)
        w.PageTitle.Position=UDim2.new(0.52,0,0,0)
        w.PageTitle.TextXAlignment=Enum.TextXAlignment.Right
    end
    w.Content=w:_box(main,nil,{Position=UDim2.fromOffset(0,42),Size=UDim2.new(1,0,1,-42)})
    w:_connect(search:GetPropertyChangedSignal("Text"),function()
        if not w.ActiveTab then return end
        w.ActiveTab:_reflow()
    end)
    local floating=w:_button(gui,"UI",{AnchorPoint=Vector2.new(0,0),Position=UDim2.new(0,8,1,-52),Size=UDim2.fromOffset(48,44)},"Accent")
    floating.ZIndex=10
    -- Touch-only clients get the floating control. Desktop clients use the menu hotkey.
    w.IsMobile=UIS.TouchEnabled==true and UIS.KeyboardEnabled~=true
    w.Floating=floating
    w.FloatingPosition={X=0,Y=1}
    if o.FloatingPosition then w:SetFloatingPosition(o.FloatingPosition) else w:_positionFloating() end
    w:SetFloatingButton(o.FloatingButton~=false)
    local floatInput,originX,originY,startX,startY
    local didDrag=false
    local suppressTapUntil=0
    w:_connect(floating.Activated,function()
        if not didDrag and os.clock()>=suppressTapUntil then w:Toggle() end
    end)
    if w.IsMobile and o.FloatingDraggable~=false then
        w:_connect(floating.InputBegan,function(i)
            if floatInput or i.UserInputType~=Enum.UserInputType.Touch then return end
            floatInput=i
            didDrag=false
            startX,startY=i.Position.X,i.Position.Y
            originX,originY=w:GetFloatingPosition()
        end)
        w:_connect(UIS.InputChanged,function(i)
            if i~=floatInput then return end
            local dx,dy=i.Position.X-startX,i.Position.Y-startY
            if not didDrag and math.abs(dx)<6 and math.abs(dy)<6 then return end
            didDrag=true
            local maxX,maxY=w:_floatingBounds()
            w:SetFloatingPosition(originX+dx/maxX,originY+dy/maxY)
        end)
        w:_connect(UIS.InputEnded,function(i)
            if i~=floatInput then return end
            if didDrag then suppressTapUntil=os.clock()+0.18 end
            floatInput=nil
            didDrag=false
        end)
    end
    w.Notices=w:_box(gui,nil,{AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-12,1,-12),Size=UDim2.fromOffset(260,240)})
    local nl=layout(w.Notices,6); nl.VerticalAlignment=Enum.VerticalAlignment.Bottom
    floating.Text=w:Translate("UI")
    w:_connect(UIS.InputBegan,function(i,processed)
        if w.Capture and i.UserInputType==Enum.UserInputType.Keyboard and i.KeyCode~=Enum.KeyCode.Unknown then
            w.CaptureConsumed=true
            w.Capture(i.KeyCode)
            task.defer(function() w.CaptureConsumed=false end)
            return
        end
        local canToggle=not processed or (w.GuiLayer=="Host" and w.PauseMenuOpen)
        if canToggle and not UIS:GetFocusedTextBox() and i.UserInputType==Enum.UserInputType.Keyboard and i.KeyCode.Name==w.MenuKey then w:Toggle() end
    end)
    local function resize()
        local camera=Workspace.CurrentCamera
        local viewport=camera and camera.ViewportSize or Vector2.new(800,600)
        local width=math.min(680,math.max(260,viewport.X-24))
        local height=math.min(460,math.max(220,viewport.Y-76))
        root.Size=UDim2.fromOffset(width,height)
        w.Compact=width<500
        navTitle.Visible=not w.Compact
        navFooter.Visible=not w.Compact
        if w.Compact then
            side.Position=UDim2.fromOffset(1,48)
            side.Size=UDim2.new(1,-2,0,46)
            sideCorner.CornerRadius=UDim.new(0,0)
            sideTopFill.Visible=false
            sideInnerFill.Visible=false
            w.Nav.Position=UDim2.fromOffset(8,4)
            w.Nav.Size=UDim2.new(1,-16,0,40)
            w.Nav.ScrollingDirection=Enum.ScrollingDirection.X
            w.Nav.AutomaticCanvasSize=Enum.AutomaticSize.X
            navLayout.FillDirection=Enum.FillDirection.Horizontal
            main.Position=UDim2.fromOffset(8,100)
            main.Size=UDim2.new(1,-16,1,-110)
        else
            side.Size=UDim2.new(0,155,1,-49)
            side.Position=w.RTL and UDim2.new(1,-156,0,48) or UDim2.fromOffset(1,48)
            sideCorner.CornerRadius=UDim.new(0,innerRadius)
            sideTopFill.Visible=true
            sideInnerFill.Visible=true
            w.Nav.Position=UDim2.fromOffset(8,34)
            w.Nav.Size=UDim2.new(1,-16,1,-68)
            w.Nav.ScrollingDirection=Enum.ScrollingDirection.Y
            w.Nav.AutomaticCanvasSize=Enum.AutomaticSize.Y
            navLayout.FillDirection=Enum.FillDirection.Vertical
            main.Position=UDim2.fromOffset(w.RTL and 8 or 164,56)
            main.Size=UDim2.new(1,-173,1,-66)
        end
        w.Nav.CanvasPosition=Vector2.zero
        for _,tab in ipairs(w.Tabs) do tab.Button.Size=w.Compact and UDim2.fromOffset(106,36) or UDim2.new(1,0,0,38) end
        w.Notices.Size=UDim2.fromOffset(math.min(260,viewport.X-24),240)
        root.Position=UDim2.fromScale(0.5,0.5)
        w:_positionFloating()
        w:_hideTooltip()
    end
    if Workspace.CurrentCamera then w:_connect(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"),resize) end
    w:_connect(Workspace:GetPropertyChangedSignal("CurrentCamera"),function()
        if Workspace.CurrentCamera then w:_connect(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"),resize) end
        resize()
    end)
    resize()
    local drag=w:_box(header,nil,{Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,-92,1,0),Active=true})
    local held,start,origin
    w:_connect(drag.InputBegan,function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then held=i; start=i.Position; origin=root.AbsolutePosition+root.AbsoluteSize/2 end
    end)
    w:_connect(UIS.InputChanged,function(i)
        if held and (i==held or (held.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then
            local bounds=gui.AbsoluteSize
            local half=root.AbsoluteSize/2
            local x=math.clamp(origin.X+i.Position.X-start.X,half.X,math.max(half.X,bounds.X-half.X))
            local y=math.clamp(origin.Y+i.Position.Y-start.Y,half.Y,math.max(half.Y,bounds.Y-half.Y))
            root.Position=UDim2.fromOffset(x,y)
        end
    end)
    w:_connect(UIS.InputEnded,function(i)
        if i==held or (held and i.UserInputType==Enum.UserInputType.MouseButton1 and held.UserInputType==Enum.UserInputType.MouseButton1) then held=nil end
    end)
    table.insert(self.Windows,w)
    table.insert(w.Refreshers,function() if w.ActiveTab then for _,t in ipairs(w.Tabs) do t.Button.BackgroundColor3=t==w.ActiveTab and w.Theme.Control or w.Theme.Sidebar; t.Button.TextColor3=t==w.ActiveTab and w.Theme.Accent or w.Theme.Muted end end end)
    if w.GuiLayerWarning and requestedLayer=="Host" then
        w:Notify({Title="GUI layer",Content=w.GuiLayerWarning.."; using PlayerGui",Duration=4})
    end
    if storageWarning then
        w:Notify({Title="Config storage",Content=storageWarning.."; using session memory",Duration=5})
    end
    if o.KeySystem==true then w:_showKeyGate(o.KeySettings) end
    w:_showLoading(o)
    if config.CreateConfigTab==true then w:CreateConfigTab(config.ConfigTabName or "Configs") end
    if o.CreateSettingsTab==true then w:CreateSettingsTab("UI Settings") end
    -- Initialize explicitly after the controls; optional deferred fallback.
    if config.AutoInitialize~=false then
        task.defer(function()
            if not w.Destroyed and not w.ConfigReady then
                w:Initialize()
                for _,tab in ipairs(w.Tabs) do if tab._refreshConfig then tab._refreshConfig() end end
            end
        end)
    end
    return w
end
function Library:Notify(o) if self.Windows[#self.Windows] then self.Windows[#self.Windows]:Notify(o) end end
function Library:LoadConfiguration(name)
    local w=self.Windows[#self.Windows]
    if not w then return false,"No window" end
    if not w.ConfigReady then local ok,err=w:Initialize(); if not ok then return false,err end end
    return w:LoadConfiguration(name)
end
function Library:SaveConfiguration(name)
    local w=self.Windows[#self.Windows]
    if not w then return false,"No window" end
    return w:SaveConfiguration(name)
end
function Library:SetAutoSave(value)
    local w=self.Windows[#self.Windows]
    if not w then return false,"No window" end
    return w:SetAutoSave(value)
end
function Library:SetAutoLoad(value)
    local w=self.Windows[#self.Windows]
    if not w then return false,"No window" end
    return w:SetAutoLoad(value)
end
function Library:CreateConfigTab(name)
    local w=self.Windows[#self.Windows]
    if not w then return nil,"No window" end
    return w:CreateConfigTab(name)
end
function Library:SetTheme(theme)
    local w=self.Windows[#self.Windows]; if w then return w:SetTheme(theme) end
    return false
end
function Library:Toggle()
    local w=self.Windows[#self.Windows]; if w then w:Toggle() end
end
function Library:SetToggleKey(key)
    local w=self.Windows[#self.Windows]; if w then return w:SetToggleKey(key) end
    return false
end
function Library:Destroy()
    for i=#self.Windows,1,-1 do self.Windows[i]:Destroy() end
end
return Library
