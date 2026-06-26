--local LPH_OBFUSCATED = false 
local IsStudio = false 

if not LPH_OBFUSCATED then
    LPH_NO_VIRTUALIZE = function(...)
        return ...
    end
    
    LPH_JIT_MAX = function(...)
        return ...
    end

    LPH_JIT = function(...)
        return ...
    end

    LPH_CRASH = function(...)
        return ...
    end

    JD_IS_PREMIUM = true 
    JD_EXPIRES_AT = 999999999
end

if IsStudio then
    cloneref = function(f)
        return f 
    end

    gethui = function()
        return script.Parent 
    end
end

local GlowImage2 = "rbxassetid://95194409279070"

LPH_JIT_MAX(function() 
    if getconnections then
        local Remote = cloneref(game:GetService("ReplicatedStorage").Remotes.Overwatch)
        for Index, Value in getconnections(Remote.OnClientEvent) do
            Value:Disable()
        end
    end
end)()

local DataModel = game 
local GarbageCollection = getgc 

local GetService = function(Name)
    return cloneref(DataModel:GetService(Name))
end

local Start = tick();

local ChangeHistoryService = GetService("ChangeHistoryService")
local HttpService = GetService("HttpService")
local Players = GetService("Players")
local TextService = GetService("TextService")
local Workspace = GetService("Workspace")
local ReplicatedStorage = GetService("ReplicatedStorage")
local ReplicatedFirst = GetService("ReplicatedFirst")
local Lighting = GetService("Lighting")
local RunService = GetService("RunService")
local TweenService = GetService("TweenService")
local TeleportService = GetService("TeleportService")
local UserInputService = GetService("UserInputService")
local Stats = GetService("Stats")
local ProximityPromptService = GetService("ProximityPromptService")
local SoundService = GetService("SoundService")

local Client = Players.LocalPlayer 
local Camera = Workspace.CurrentCamera 
local Infinity = math.huge 

if not Client.Character then
    repeat task.wait()

    until Client.Character
end

local ZenithFolder = Instance.new("Folder", Workspace )

local IgnoreList = {
    Client.Character, Camera, Workspace.NoCollision,
    ZenithFolder
}

local Vectors = {
    Vector3.new( 1,  1,  0), Vector3.new( 1, -1,  0),
    Vector3.new(-1,  1,  0), Vector3.new(-1, -1,  0), 
    Vector3.new( 1,  0,  1), Vector3.new( 1,  0, -1),
    Vector3.new(-1,  0,  1), Vector3.new(-1,  0, -1),
    Vector3.new( 0,  1,  1), Vector3.new( 0,  1, -1),
    Vector3.new( 0, -1,  1), Vector3.new( 0, -1, -1),
}


local RayParams = RaycastParams.new()
RayParams.FilterType = Enum.RaycastFilterType.Exclude;
RayParams.IgnoreWater = true 
RayParams.FilterDescendantsInstances = IgnoreList

local HitEvent = Instance.new("BindableEvent", ZenithFolder)
local TracerEvent = Instance.new("BindableEvent", ZenithFolder)

local Player = {}

local Visuals = {}

local Hooks = {}

local Connections = {}

local BaseEntity = {}

local MiscEntity = {}

local Math = {}

local Utils = {}

local Game = {}

local Threads = {}

local Garbage = {}

local Assets = {}

Assets.Hitsounds = {
    ["TF2"] = "rbxassetid://8255306220",
    ["Stapler"] = "rbxassetid://108157571955794",
    ["Skeet"] = "rbxassetid://4817809188",
    ["Rust"]      = "rbxassetid://1255040462",
    ["Neverlose"] = "rbxassetid://8726881116",
    ["Bubble"]    = "rbxassetid://198598793",
    ["Ding"]      = "rbxassetid://2868331684"
}

Assets.ItemIcons = {}


local Library = loadstring(DataModel:HttpGet("https://raw.githubusercontent.com/xcas57951-sketch/gui/refs/heads/main/ZenithMenu.lua"))()
local flags = Library.Flags 

for Index, Value in Library.Folders do
    makefolder(Value)
end
BaseEntity.Functions = {}
BaseEntity.Cache = {}

BaseEntity.LastUpdate = tick();

MiscEntity.Functions = {}
MiscEntity.Cache = {}

-- // Metatables Init 
BaseEntity.Functions.__index = BaseEntity.Functions 
MiscEntity.Functions.__index = MiscEntity.Functions 
Hooks.__index = Hooks 
Connections.__index = Connections 

-- // Font 
setreadonly(Font, false)

Font.Register = function(self, Name, Weight, Style, Data)
    if not isfile(Library.Folders.Assets.."/"..Data.Id) then
        writefile(Library.Folders.Assets.."/"..Data.Id, DataModel:HttpGet(Data.Url))
    end

    local data = {
        name = Name,
        faces = {{
            name = "Regular",
            weight = Weight,
            style= Style,
            assetId = getcustomasset(Library.Folders.Assets.."/"..Data.Id)
        }}
    }

    writefile(Library.Folders.Assets.."/"..Name..".font", HttpService:JSONEncode(data))

    return Font.new(getcustomasset(Library.Folders.Assets.."/"..Name..".font"), Enum.FontWeight.Regular, Enum.FontStyle.Normal)
end

setreadonly(Font, true)

BaseEntity.SmallFont = Font:Register("smallest_pixel7", 400, "normal", {Id = "smallest-pixel7.ttf", Url = "https://github.com/britzl/gbrausers/blob/master/assets/font/smallest_pixel-7.ttf?raw=true"})

Assets.Fonts = {}

Assets.Fonts["Inter"] = Library.BoldFont

MiscEntity.Font = Assets.Fonts["Inter"]
BaseEntity.Font = Assets.Fonts["Inter"]

--#region Global Functions

Utils.Instance = LPH_NO_VIRTUALIZE(function(self, Class, Properties)
    local New = Instance.new(Class)

    for Name, Value in Properties do
        New[Name] = Value 
    end

    return New 
end)

Connections.Connect = LPH_NO_VIRTUALIZE(function(self, Signal, Callback)
    local RealConn = Signal:Connect(Callback)
    local Connection = setmetatable({
        Connection = RealConn
    }, Connections)
    
    Connections[#Connections+1] = Connection 

    return Connection 
end)

Connections.Disconnect = LPH_NO_VIRTUALIZE(function(self)
    self.Connection:Disconnect()
    self = nil     
end)

Connections.Disable = LPH_NO_VIRTUALIZE(function(self)
    self.Connection:Disable()
    self.Active = false 
end)

Connections.Enable = LPH_NO_VIRTUALIZE(function(self)
    self.Connection:Enable()
    self.Active = true 
end)

if not IsStudio then
    -- // Hooks 

    Hooks.Cache = {};

    Hooks.Create = LPH_NO_VIRTUALIZE(function(self, Function, NewFunction)
        local Hook = setmetatable({
            Hooked = false,
            Original = Function,
            Replaced = NewFunction 
        }, Hooks)

        self.Cache[Function] = Hook 

        return Hook 
    end)

    Hooks.Hook = LPH_NO_VIRTUALIZE(function(self)
        if self.Hooked then return end 

        local og = self.Original 
        local old; old = hookfunction(og, function(...)
            return self.Replaced(old, ...)
        end)

        self.Hooked = true 
        self.Old = old 

        return old 
    end)

    Hooks.Unhook = LPH_NO_VIRTUALIZE(function(self)
        if not self.Hooked then return end 

        hookfunction(self.Original, self.Old) 
        self.Hooked = false 
    end)
end

-- // Math
Math.__index = Math 

Math.Lerp = function(self, a, b, t)
    return a + (b - a) * t 
end

Math.FloorVector = function(self, Vector)
    if typeof(Vector) == "Vector2" then
        return Vector2.new(math.floor(Vector.X), math.floor(Vector.Y))
    else
        return Vector3.new(math.floor(Vector.X), math.floor(Vector.Y), math.floor(Vector.Z))
    end
end

Math.GetDistance = function(self, Position1, Position2)
    return (Position1 - Position2).Magnitude 
end

Math.To2D = function(self, Vector)
    return Vector.X, Vector.Y
end

-- // Threads

Threads.New = function(self, Cooldown, Function)
    task.spawn(function()
        while true do
            task.wait(Cooldown)

            pcall(Function)
        end
    end)
end

--#endregion

--#region Utils

-- // Utils 

Utils.__index = Utils 

Utils.Tween = LPH_NO_VIRTUALIZE(function(self, ...)
    local Tween = TweenService:Create(...)
    
    Tween:Play()

    return Tween 
end)

Utils.GetItemIcon = LPH_NO_VIRTUALIZE(function(self, Name)
    local Temp = Game.Items:FindFirstChild(Name)
    local Repo = "raw.githubusercontent.com/absolutewtf/projectdelta/images/"

    local ImageLink = Repo..Name..".png"
    
    if not isfile("zenith/icons/"..Name..".png") then
        writefile("zenith/icons/"..Name..".png", game:HttpGet(ImageLink))
    end

    return getcustomasset("zenith/icons/"..Name..".png")
end)

Utils.IsVisible = LPH_NO_VIRTUALIZE(function(self, Destination, Origin)
    if not Origin then Origin = Camera.CFrame.p end 

    if typeof(Destination) ~= "Instance" then
        return false 
    end

    local Raycast = Workspace:Raycast(Origin, (Destination.Position - Origin).Unit * 10000, RayParams)

    return Raycast and Raycast.Instance and Raycast.Instance:IsDescendantOf(Destination.Parent)
end)

Utils.IsPositionVisible = LPH_NO_VIRTUALIZE(function(self, Destination, Origin)
    if not Origin then Origin = Camera.CFrame.p end 

    if typeof(Destination) ~= "Vector3" then
        Destination = Destination.CFrame.p 
    end

    local Direction = (Destination - Origin)

    local Raycast = Workspace:Raycast(Origin, Direction.Unit * Direction.Magnitude, RayParams)

    return not Raycast 
end)

Garbage.OriginalC0 = {};

Utils.UpdateViewmodel = LPH_NO_VIRTUALIZE(function(self, Viewmodel)
    if not Viewmodel then
        Viewmodel = Player.Viewmodel.Instance
    end

    if not Viewmodel then return end

    if flags["Custom Viewmodel"] then do
        
        local Item = Viewmodel:FindFirstChild("Item");

        if Item then
            for _, Value in Item:GetDescendants() do
                if Value:IsA("BasePart") and Value:GetAttribute("OriginalTransparency") ~= 1 then
                    Value.Material = flags["Gun Material"];
                    Value.Transparency = flags["VM Transparency"] / 100 
                    Value.Color = flags["Gun Color"]
                end

                local Temp = Value:FindFirstChildOfClass("SurfaceAppearance")
                if Temp then Temp:Destroy() end 
            end
        end end 

        do
            for _, Item in Viewmodel:GetChildren() do
                if Item:IsA("MeshPart") then
                    if string.find(string.lower(Item.Name), "hand") or string.find(string.lower(Item.Name), "arm") then
                        Item.Material = flags["Arms Material"]
                        Item.Transparency = flags["VM Transparency"] / 100 
                        Item.Color = flags["Arms Color"]
                    end 
                end 
            end
        end
    end

    if flags["Viewmodel Position"] then
        local Root = Viewmodel:FindFirstChild("HumanoidRootPart");

        if not Root then
            return 
        end

        local Vector = Vector3.new(flags["Viewmodel X"], flags["Viewmodel Y"], flags["Viewmodel Z"])

        for _, Motor in Root:GetChildren() do
            if Motor.ClassName == 'Motor6D' then
                if not Garbage.OriginalC0[Motor] then
                    Garbage.OriginalC0[Motor] = Motor.C0 
                end
                Motor.C0 = Garbage.OriginalC0[Motor] + Vector 
            end
        end
    end
end)

Utils.PlayHitsound = LPH_NO_VIRTUALIZE(function(self, IsHeadshot)
    local Flag = IsHeadshot and flags["Headshot Sound"] or flags["Bodyshot Sound"]
    
    local Sound = Utils:Instance("Sound", {
        Parent = SoundService,
        Looped = false,
        SoundId = Assets.Hitsounds[Flag],
        Volume = flags["Hitsounds Volume"]
    })

    Sound:Play()
    
    task.delay(2, function()
        Sound:Destroy()
    end)
end)

Utils.WorldToScreen = LPH_NO_VIRTUALIZE(function(self, Position)
    return Camera:WorldToScreenPoint(Position)
end)

Utils.Pitch = LPH_NO_VIRTUALIZE(function(self, pitch)
    local Character = Client.Character
    if not Character then return end
    local UpperTorso = Character:FindFirstChild("UpperTorso")
    if not UpperTorso then return end
    local Neck = UpperTorso:FindFirstChild("Neck")
    if not Neck then return end
    Neck.C0 = CFrame.new(0, 1, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0) * CFrame.Angles(-pitch, 0, 0)
end)

Utils.WorldToViewport = LPH_NO_VIRTUALIZE(function(self, Position)
    return Camera:WorldToViewportPoint(Position)
end)

local Center2D = Camera.ViewportSize / 2

Utils.GetDistanceFromCenter = LPH_NO_VIRTUALIZE(function(self, Destination)
    if typeof(Destination) ~= "Vector3" then
        Destination = Destination.CFrame.p 
    end

    local ScreenPos, OnScreen = self:WorldToViewport(Destination)

    if ScreenPos and OnScreen then
        return Math:GetDistance(Vector2.new(Center2D.X, Center2D.Y), Vector2.new(ScreenPos.X, ScreenPos.Y))
    end

    return 9e9 
end)

Utils.CreateContainer = LPH_NO_VIRTUALIZE(function(self, Name)
    return Utils:Instance("ScreenGui", {
        Name = Name,
        Parent = cloneref(gethui()),
        IgnoreGuiInset = true 
    })
end)


--#endregion

--#region Visuals

Visuals.DrawLine = LPH_NO_VIRTUALIZE(function(self)
    local Line = Drawing.new("Line")
    Line.Visible = false 
    Line.Thickness = 1
    Line.Color = Color3.fromRGB(255,255,255)
    Line.ZIndex = 2

    local Outline = Drawing.new("Line")
    Outline.Visible = false 
    Outline.Color = Color3.fromRGB(0,0,0)
    Outline.Thickness = 3
    Outline.ZIndex = 1

    return Line, Outline 
end)

-- // Visuals 
Visuals.ESPSpace = Utils:CreateContainer("ESPSpace") -- // ESP Rendering
Visuals.FOVSpace = Utils:CreateContainer("FOVSpace") -- // Everything On Screen

Visuals.FOVCircle = Utils:Instance("Frame",{
    Parent = Visuals.FOVSpace,
    BackgroundTransparency = 1,
    ZIndex = 9e9,
    BackgroundColor3 = Color3.new(1,1,1),
    Size = UDim2.new(0,200,0,200),
    Visible = false,
    AnchorPoint = Vector2.new(0.5,0.5),
    Position = UDim2.new(0,Center2D.X, 0, Center2D.Y)
})

Utils:Instance("UICorner", {
    Parent = Visuals.FOVCircle,
    CornerRadius = UDim.new(1,0)
})

Visuals.FOVStroke = Utils:Instance("UIStroke", {
    Parent = Visuals.FOVCircle,
    Thickness = 3,
    Color = Color3.new(1,1,1)
}) 

Visuals.FOVGradient = Utils:Instance("UIGradient", {
    Parent = Visuals.FOVStroke,
    Enabled = true 
})

Visuals.Snapline, Visuals.SnaplineOutline = Visuals:DrawLine()

Visuals.Snapline.From = Vector2.new(Center2D.X, Center2D.Y)
Visuals.SnaplineOutline.From = Visuals.Snapline.From

Visuals.CrosshairContainer = Utils:Instance("Frame", {
    Parent = Visuals.FOVSpace,
    Size = UDim2.new(),
    Position = UDim2.new(0, Center2D.X, 0, Center2D.Y),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 2
})

Visuals.CrosshairTop = Utils:Instance("Frame", {
    Parent = Visuals.CrosshairContainer,
    Size = UDim2.new(0,1,0,10), AnchorPoint = Vector2.new(0.5, 1),
    BackgroundColor3 = Color3.new(),
    ZIndex = 3
})

Visuals.CrosshairBottom = Utils:Instance("Frame", {
    Parent = Visuals.CrosshairContainer,
    Size = UDim2.new(0,1,0,10),
    AnchorPoint= Vector2.new(0.5, 0),
    ZIndex = 3,
    BackgroundColor3 = Color3.new()
})

Visuals.CrosshairLeft = Utils:Instance("Frame", {
    Parent = Visuals.CrosshairContainer,
    Size = UDim2.new(0,10,0,1),
    AnchorPoint = Vector2.new(1, 0.5),
    BackgroundColor3 = Color3.new(),
    ZIndex = 3
})

Visuals.CrosshairRight = Utils:Instance("Frame", {
    Parent = Visuals.CrosshairContainer,
    Size = UDim2.new(0,10,0,1),
    AnchorPoint = Vector2.new(0, 0.5),
    BackgroundColor3 = Color3.new(),
    ZIndex = 3
})

--#endregion

--#region BaseEntity

-- // BaseEntity

BaseEntity.Flags = {};

-- // Get BaseEntity Data For Caching

BaseEntity.Functions.GetCharacter = LPH_NO_VIRTUALIZE(function(self)
    if not self.AI then
        return self.Instance.Character 
    else
        return self.Instance 
    end

    return nil 
end)

BaseEntity.Functions.GetRoot = LPH_NO_VIRTUALIZE(function(self)
    local Humanoid = self.Data.Character and self.Data.Character:FindFirstChildOfClass("Humanoid")

    self.Data.Humanoid = Humanoid 

    return Humanoid and Humanoid.RootPart 
end)

BaseEntity.Functions.GetHP = LPH_NO_VIRTUALIZE(function(self)
    if self.Data.Humanoid then
        return self.Data.Humanoid.Health, self.Data.Humanoid.MaxHealth 
    end
end)

BaseEntity.Functions.GetItem = LPH_NO_VIRTUALIZE(function(self)
    if self.Data.Character then
        if not self.AI and self.Folder then

            local Status = self.Folder:FindFirstChild("Status")

            if not Status then
                return nil 
            end

            local Vars = Status.GameplayVariables

            if Vars.EquippedTool and Vars.EquippedTool.Value then
                return Vars.EquippedTool.Value.Name 
            end
        end
    end

    return nil 
end)

-- // Calculate Box Size + Get Some Visibility Information 
BaseEntity.Functions.CalculateBox = LPH_NO_VIRTUALIZE(function(self)
    local Data = {};

    local Character = self.Data.Character;
    local Root = self.Data.Root; 

    if not Root then
        return {
            OnScreen = false,
            ScreenPos = nil 
        }
    end

    local ScreenPos, OnScreen = Utils:WorldToViewport(Root.Position)

    if not OnScreen then
        return {
            OnScreen = false 
        }
    end

    local Size, Position, Center

    local CFPosition, CFSize = Character:GetBoundingBox()

    if not (CFPosition and CFSize) then
        return {
            OnScreen = false
        }
    end

    local Center = CFPosition.p
    local HalfSize = CFSize / 2 

    local TopLeft = Utils:WorldToViewport(Center - CFSize / 2)
    local BotRight = Utils:WorldToViewport(Center + CFSize / 2)

    local Width = math.abs(BotRight.X - TopLeft.X)
    local Height = math.abs(BotRight.Y - TopLeft.Y)

    local MinWidth, MaxHeight = 0, 6

    if flags["Box Style"] == "Corner" then
        MinWidth = 4    
    end

    Size = Math:FloorVector(Vector2.new(math.max(Width, MinWidth), math.max(Height, MaxHeight)))
    Position = Math:FloorVector(Vector2.new(ScreenPos.X - Width / 2, (ScreenPos.Y - Height / 2) + 3))
    Center = Vector2.new((Size.X + Position.X) / 2, (Size.Y + Position.Y) / 2)

    local Visible

    for Index, Value in Character:GetChildren() do
        if Value:IsA('BasePart') then
            Visible = Utils:IsVisible(Value)
        end
    end

    Data.Visible = Visible
    Data.Size = Size 
    Data.Position = Position 
    Data.Center = Center 
    Data.OnScreen = OnScreen
    Data.ScreenPos = ScreenPos

    return Data 
end)

BaseEntity.Functions.Update = LPH_NO_VIRTUALIZE(function(self)
    self.Data.Character = self:GetCharacter()
    self.Data.Root = self:GetRoot()
    self.Data.Item = self:GetItem()

    local Data = self:CalculateBox()

    local Drawings = self.Drawings 

    local Hide = function()
        Drawings.Core.Visible = false 
    end

    if not (self.Data.Root and self.Data.Character and Data) then
        Hide()
        return 
    end

    self.Data.Distance = Math:GetDistance(Camera.CFrame.p, self.Data.Root.Position)

    self.Status.OnScreen = Data.OnScreen
    self.Status.Visible = Data.Visible 
    self.Data.ScreenPos = Data.ScreenPos 

    local HP, MaxHP = self:GetHP()
    self.Data.Health = HP 

    self.Status.Alive = self.Data.Health > 0.1

    local Transparency = self.Status.Alive and 0 or 1 
    local BottomBounds = 6

    if ((self.AI and flags["AI ESP"]) or (not self.AI and flags["Player ESP"])) and self.Status.Alive then
        if self.Status.OnScreen then

            -- // Setup Size & Position 
            Drawings.Core.Position = UDim2.new(0, Data.Position.X, 0, Data.Position.Y)
            Drawings.Core.Size = UDim2.new(0, Data.Size.X, 0, Data.Size.Y)
            Drawings.Core.Visible = true 

            -- // Boxes
            Drawings.Box.Visible = flags["Box"]
            Drawings.OutlineStroke.Enabled = Drawings.Box.Visible
            Drawings.BoxStroke.Color = flags["Box Color"]
            Drawings.BoxStroke.Transparency = Transparency
            Drawings.OutlineStroke.Transparency = Transparency

            -- // Nametag Text
            if flags["Nametag"] then
                Drawings.Nametag.Visible = true 
                Drawings.Nametag.Text = self.Instance.Name 
                Drawings.Nametag.TextColor3 = flags["Nametag Color"]
                Drawings.Nametag.TextTransparency = Transparency 
            else
                Drawings.Nametag.Visible = false 
            end

            -- // Held Item Text
            if flags["Item"] and self.Data.Item then
                Drawings.Item.Visible = true 
                Drawings.Item.Text = self.Data.Item 
                Drawings.Item.TextColor3 = flags["Item Color"]
                Drawings.Item.TextTransparency = Transparency
                Drawings.Item.Position = UDim2.new(0,0,1,BottomBounds)
                BottomBounds += 11
            else
                Drawings.Item.Visible = false 
            end

            -- // Distance Text
            if flags["Distance"] then
                Drawings.Distance.Visible = true 
                Drawings.Distance.Text = math.floor(self.Data.Distance / 3).."m"
                Drawings.Distance.TextColor3 = flags["Distance Color"]
                Drawings.Distance.TextTransparency = Transparency
                Drawings.Distance.Position = UDim2.new(0.25,0,1,BottomBounds)
                BottomBounds += 11
            else
                Drawings.Distance.Visible = false 
            end
        else
            -- // OOF Arrows Space
            Hide()
        end
    else
        Hide()
    end
end)

-- // Cache BaseEntity's Metatable
BaseEntity.Create = LPH_NO_VIRTUALIZE(function(self, Object : Instance)
    local Drawings = {};

    local TextStroke = function(Text, Thickness)
        local stroke = Utils:Instance("UIStroke", {
            Parent = Text,
            Thickness = Thickness,
            Color = Color3.new()
        })

        return stroke 
    end

    Drawings.Core = Utils:Instance("Frame", {
        Parent = Visuals.ESPSpace,
        Name = Object.Name.."'s Drawings",
        BackgroundTransparency = 1,
        Visible = false -- // Master toggle for all ESP drawings
    })

    Drawings.Box = Utils:Instance("Frame", {
        Parent = Drawings.Core,
        Size = UDim2.new(1,2,1,2),
        Position = UDim2.new(0,-1,0,-1),
        BackgroundTransparency = 1,
        Visible = false 
    })

    Drawings.BoxStroke = Utils:Instance("UIStroke", {
        Parent = Drawings.Box,
        LineJoinMode = Enum.LineJoinMode.Miter,
        Thickness = 1,
        Enabled = true,
        ZIndex = 2,
        Color = Color3.new(1,1,1)
    })

    -- // Box outline, without outlines any object seems ugly
    Drawings.OutlineStroke = Utils:Instance("UIStroke", {
        Parent = Drawings.Core,
        ZIndex = 1,
        Thickness = 3, -- // Box Thickness + Box Thickness * 2, To Outline It For -X & +X
        Color = Color3.new(), -- // Black Outline Color 
        LineJoinMode = Enum.LineJoinMode.Miter
    })

    -- // Text

    -- // Nametag
    Drawings.Nametag = Utils:Instance("TextLabel", {
        Parent = Drawings.Core,
        FontFace = BaseEntity.Font,
        TextSize = 12,
        BackgroundTransparency = 1,
        TextColor3 = Color3.new(1,1,1),
        Size = UDim2.new(1,0,0,12),
        Position = UDim2.new(0,0,0,-16),
        Visible = false 
    })

    -- // Distance
    Drawings.Distance = Utils:Instance("TextLabel", {
        Parent = Drawings.Core,
        FontFace = BaseEntity.Font,
        TextSize = 12, 
        BackgroundTransparency = 1,
        TextColor3 = Color3.new(1,1,1),
        Size = UDim2.new(0.8,0,0,12),
        Position = UDim2.new(0.1,0,1,2),
        Visible = false 
    })

    -- // Item
    Drawings.Item = Utils:Instance("TextLabel", {
        Parent = Drawings.Core,
        FontFace = BaseEntity.Font,
        TextSize = 12,
        BackgroundTransparency = 1,
        TextColor3 = Color3.new(1,1,1),
        Size = UDim2.new(1,0,0,12),
        Position = UDim2.new(0,0,1,12),
        Visible = false 
    })

    -- // Outlines
    Drawings.NametagStroke = TextStroke(Drawings.Nametag, 1)
    Drawings.DistanceStroke = TextStroke(Drawings.Distance, 1)
    Drawings.ItemStroke = TextStroke(Drawings.Item, 1)

    local MT = setmetatable({
        Instance = Object,
        AI = not Object:IsA("Player"),
        Drawings = Drawings,
        Data = {},
        Status = {},
        Adornments = {},
        Folder = ReplicatedStorage.Players:FindFirstChild(Object.Name),
        LastChamsUpdate = tick(),
        LastUpdate = tick()
    }, self.Functions)

    self.Cache[Object] = MT 

    return MT 
end)

BaseEntity.Remove = LPH_NO_VIRTUALIZE(function(self, Object)
    local MT = BaseEntity.Cache[Object]
    if MT and MT.Drawings then
        for Index, Value in MT.Drawings do
            if typeof(Value) == "Instance" then
                Value:Destroy()
            else
                Value = nil 
            end
        end

        MT = nil 
    end
end)

--#endregion

--#region MiscEntity

-- // Misc BaseEntity

MiscEntity.ChangeFont = function(self, Name)
    MiscEntity.Font = Assets.Fonts[Name]

    for Index, Value in self.Cache do
        local Text = Value.Text 

        if Text then Text.FontFace = Assets.Fonts[Name] end 
    end
end

MiscEntity.Create = LPH_NO_VIRTUALIZE(function(self, Data)
    local Text = Utils:Instance("TextLabel", {
        Parent = Visuals.ESPSpace,
        Visible = false,
        BackgroundTransparency = 1,
        FontFace = MiscEntity.Font,
        TextSize = 12,
        Size = UDim2.new(0,20,0,13),
        TextColor3 = Color3.new(1,1,1),
        Text = ""
    })

    Utils:Instance("UIStroke", {
        Parent = Text
    })

    self.Cache[Data.Object] = {
        Flag = Data.Flag,
        Name = Data.Name,
        Parent = Data.Parent,
        Color =Data.Color,
        GetName = Data.GetName,
        GetPosition = Data.GetPosition,
        Text = Text,
        LastUpdate = tick(),
        Allow = Data.Allow
    }
end)

MiscEntity.NewClass = LPH_NO_VIRTUALIZE(function(self, Data)
    local Allow = Data.Allow or function (Object)
        return true 
    end

    for Index, Value in Data.Parent:GetChildren() do
        task.spawn(function()
            task.wait(0.21)
            if ((Value.Name == Data.Name or Value:IsA(Data.Class)) or type(Data.Name) == "table" and table.find(Data.Name, Value.Name)) and Allow(Value) then
                self:Create({
                    Object = Value,
                    Flag = Data.Flag.." ESP",
                    Name = Data.Name,
                    Parent = Data.Parent,
                    Color = Data.Flag.." Color",
                    GetName = Data.GetName or function (Object)
                        return Object.Name 
                    end,
                    GetPosition = Data.GetPosition or function (Object)
                        return Object.CFrame.p 
                    end,
                    Allow = Allow
                })
            end
        end)
    end

    Data.Parent.ChildAdded:Connect(function(Value)
        task.spawn(function()
            task.wait(0.25)
            if ((Value.Name == Data.Name or Value:IsA(Data.Class)) or type(Data.Name) == "table" and table.find(Data.Name, Value.Name)) and Allow(Value) then
                self:Create({
                    Object = Value,
                    Flag = Data.Flag.." ESP",
                    Name = Data.Name,
                    Parent = Data.Parent,
                    Color = Data.Flag.." Color",
                    GetName = Data.GetName or function (Object)
                        return Object.Name 
                    end,
                    GetPosition = Data.GetPosition or function (Object)
                        return Object.CFrame.p 
                    end,
                    Allow = Allow
                })
            end
        end)
    end)

    Data.Parent.ChildRemoved:Connect(function(Child)
        if self.Cache[Child] then
            self.Cache[Child].Text:Destroy();
            self.Cache[Child] = nil 
        end
    end)
end)

--#endregion

--#region UI Creating

local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere", Lighting)

-- // UI Creating
LPH_JIT_MAX(function()
    local Ver = not LPH_OBFUSCATED and "Developer" or "Public"

    local Menu = Library:Create({Name = "Zenith", GameName = "Project Delta", Version = Ver})
    local Window = Menu.Window 

    local Tabs = {
        Combat = Window:Tab({Name = "Combat"}),
        Weapon = Window:Tab({Name = "Weapon"}),
        ESP = Window:Tab({Name = "ESP"}),
		World = Window:Tab({Name = "World"}),
        Visuals = Window:Tab({Name = "Visuals"}),
        Misc = Window:Tab({Name = "Misc"}),
        Settings = Library:CreateSettings(Menu)
    }

    local VMCallback = LPH_NO_VIRTUALIZE(function()
        Utils:UpdateViewmodel()
    end)

    local sec = Tabs.Combat:Section({Name = "Aimbot", Side = 1})
    sec:Toggle({Name = "Enabled", Flag = "Aimbot"})
    :Keybind({Name = "Aimbot", Flag = "Aimbot Key", Mode = "Toggle"})
    sec:Dropdown({Name = "Mode", Flag = "Aimbot Mode", Items = {"Memory","Silent"}, Default = "Silent"})
    sec:Toggle({Name = "Manipulation", Flag = "Manipulation"})
    --[[sec:Toggle({Name = "Wallbang", Flag = "Wallbang"})
    sec:Toggle({Name = "Hitscan", Flag = "Wallbang Hitscan"})]]
    sec:Toggle({Name = "Dead Check", Flag = "Dead Check"})
    sec:Toggle({Name = "Visible Check", Flag = 'Hitscan'})
    sec:Toggle({Name = "Instant Hit", Flag = "Instant Bullet"})
    sec:Dropdown({Name = "Hitpart", Flag = "Target Part", Items = {"Head","HumanoidRootPart","Random"}, Default = "Head"})
    --sec:Slider({Name = "Distance", Flag = "Aimbot Distance", Min = 10, Max = 1000, Default = 1000, Suffix = "m"})
    local sec = Tabs.Combat:Section({Name = "Autoshoot", Side = 1})
    sec:Toggle({Name = "Autoshoot", Flag = "Autoshoot"})
    :Keybind({Name = "Autoshoot", Flag = "Autoshoot Key"})
    local sec = Tabs.Combat:Section({Name = "Visualization", Side = 2})
    --[[sec:Toggle({Name = "Target HUD", Flag = "Target HUD", Callback = function()
        if not flags["Target HUD"] then 
            Library.TargetInfo:SetVisible(false)
        end
    end})]]
    sec:Toggle({Name = "Hotbar Viewer", Flag = "Hotbar Viewer", Callback = function()
        if not flags["Hotbar Viewer"] then 
            Library.TargetBelt:SetVisible(false)
        end
    end})
    local t = sec:Toggle({Name = "Visualize FOV Circle", Flag = "Draw FOV"})
    t:Colorpicker({Flag = "FOV Main Color", Default = Color3.fromRGB(136, 154, 255)})
    t:Colorpicker({Flag = "FOV Second Color", Default = Color3.fromRGB(136, 154, 255)})
    sec:Slider({Name = "FOV Radius", Flag = "FOV Radius", Min = 10, Max = 1000, Decimals = 1, Default = 200, Suffix = "px"})
    sec:Toggle({Name = "Rotate FOV Gradient", Flag = "Rotate FOV"})
    sec:Toggle({Name = "Rainbow FOV", Flag = "Rainbow FOV"})
    sec:Toggle({Name = "Snapline", Flag = "Snapline"})
    :Colorpicker({Flag = "Snapline Color", Default = Color3.new(1,1,1)})
    sec:Toggle({Name = "Crosshair", Flag = "Crosshair"})
    :Colorpicker({Flag = "Crosshair Color", Default = Color3.new(1,1,1)})
    sec:Toggle({Name = "Rotate Crosshair", Flag = "Rotate Crosshair"})
    sec:Slider({Name = "Length", Flag = "Crosshair Length", Min = 1, Max = 10, Decimals = 1, Default = 10, Suffix = "px"})
    sec:Slider({Name = "Width", Flag = "Crosshair Width", Min = 1, Max = 10, Decimals = 1, Default = 3, Suffix = "px"})
    sec:Slider({Name = "Gap", Flag = "Crosshair Gap", Min = 1, Max = 10, Decimals = 1, Default = 10, Suffix = "px"})
    sec = Tabs.Combat:Section({Name = "Hit Detection", Side = 2})
    sec:Toggle({Name = "Custom Hitsounds", Flag = "Hitsounds"})
    sec:Dropdown({Name = "Headshot Sound", Flag = "Headshot Sound", Items = {"Rust","Skeet","Neverlose","Ding","Stapler","Bubble","TF2"}, Default = "Rust"})
    sec:Dropdown({Name = "Bodyshot Sound", Flag = "Bodyshot Sound", Items = {"Rust","Skeet","Neverlose","Ding","Stapler","Bubble","TF2"}, Default = "Skeet"})
    sec:Slider({Name = "Volume", Flag = "Hitsounds Volume", Min = 1, Max = 10, Default = 10, Suffix = "dB"})
    local sec = Tabs.Weapon:Section({Name = "Gun", Side = 1})
    sec:Toggle({Name = "Remove Recoil", Flag = "Remove Recoil"})
    sec:Toggle({Name = "Remove Spread", Flag = "Remove Spread"})
    sec:Toggle({Name = "Remove Bobbing", Flag = "Remove Bobbing"})
    sec:Toggle({Name = "Remove Sway", Flag = "Remove Sway"})
    sec:Toggle({Name  = "Remove Drag", Flag = "Remove Drag"})
    sec:Toggle({Name = "Instant Aim", Flag = "Instant Aim"})
    --sec:Toggle({Name = "Instant Bolt", Flag = "Instant Bolt"})
    --sec:Toggle({Name = "Instant Reload", Flag = 'Instant Reload'})
    --sec:Toggle({Name = "Instant Equip", Flag = "Instant Equip"})
    sec:Toggle({Name = "Unlock Firemodes", Flag = "Unlock Firemodes"})
    sec:Toggle({Name = "Remove Bullet Drop", Flag = "Remove Gravity"})
    sec:Toggle({Name = "Remove Obstructions", Flag = "Remove Obstructions"})
    sec:Toggle({Name = "Rapid Fire", Flag = "Rapid Fire"})
    sec:Slider({Name = "Firerate", Flag = "Firerate", Min = 1, Max = 100, Decimals = 1, Default = 50, Suffix = "x"})
    local sec = Tabs.Weapon:Section({Name = "Melee", Side = 2})
    sec:Toggle({Name = "Remove Cooldown", Flag = "Remove Cooldown Melee"})
    --[[sec:Toggle({Name = "Kill-Aura", Flag ="Kill Aura"})
    :Keybind({Name = "Kill Aura", Flag = "Kill Aura Key"})
    sec:Dropdown({Name = "Part", Flag = "Kill Aura Part", Items = {"Head","HumanoidRootPart"}, Default = "Head"})
    sec:Slider({Name = "Radius", Flag = "Kill Aura Distance", Min = 1, Max = 10, Decimals = 1, Default = 5, Suffix = "m"})]]
    local sec = Tabs.ESP:Section({Name = "Constructor", Side = 1})
    sec:Toggle({Name = "Players", Flag = "Player ESP"})
    sec:Toggle({Name = "NPCs", Flag = "AI ESP"})
    sec:Toggle({Name = "Box", Flag= "Box"})
    :Colorpicker({Flag = "Box Color", Default = Color3.new(1,1,1)})
    sec:Toggle({Name = "Box Glow", Flag = "Box Glow"})
    sec:Toggle({Name = "Nametag", Flag = "Nametag"})
    :Colorpicker({Name = "Nametag Text", Flag= "Nametag Color"})
    sec:Toggle({Name = "Distance", Flag = "Distance"})
    :Colorpicker({Name = "Distance Text", Flag = "Distance Color"})
    sec:Toggle({Name = "Item Text", Flag = "Item"})
    :Colorpicker({Flag = "Item Color"})
    sec:Toggle({Name = "Item Image (BETA)", Flag = "Item Image"})

    local sec = Tabs.ESP:Section({Name = "Misc Entity", Side = 1})
    sec:Toggle({Name = "Extractions", Flag = "Extracts ESP"}):Colorpicker({Name = "Extractions", Flag= "Extracts Color"})
    sec:Toggle({Name = "Corpses", Flag = "Corpses ESP"}):Colorpicker({Name = "Corpses", Flag=  "Corpses Color"})
    sec:Slider({Name = "Render Distance", Flag = "Entity Render Distance", Min = 100, Max = 1000, Default = 250})
    
    --[[local sec = Tabs.ESP:Section({Name = "Options", Side = 2})
    sec:Slider({Name = "Render Distance", Flag = "ESP Distance", Min = 10, Max= 1000, Suffix = "m", Default = 1000})]]
    local sec = Tabs.World:Section({Name = "Lighting", Side = 1})
    local t = sec:Toggle({Name = "Custom Ambient", Flag = "Ambient", Callback = LPH_NO_VIRTUALIZE(function()
        if flags["Ambient"] then
            if not Garbage.OldAmbient then
                Garbage.OldAmbient = Lighting.Ambient 
                Garbage.OldAmbient2 = Lighting.OutdoorAmbient
            end

            Lighting.Ambient = flags["Ambient1"]
            Lighting.OutdoorAmbient = flags["Ambient2"]
        elseif Garbage.OldAmbient then
            Lighting.Ambient = Garbage.OldAmbient
            Lighting.OutdoorAmbient = Garbage.OldAmbient2

            Garbage.OldAmbient = nil 
        end
    end)})
    t:Colorpicker({Flag = "Ambient1", Callback = LPH_NO_VIRTUALIZE(function()
        if flags["Ambient"] then
            Lighting.Ambient = flags["Ambient1"]
        end
    end)})
    t:Colorpicker({Flag = "Ambient2", Callback = LPH_NO_VIRTUALIZE(function()
        if flags['Ambient'] then 
            Lighting.OutdoorAmbient = flags["Ambient2"]
        end
    end)})
    sec:Toggle({Name = "Clock Time", Flag = "Clock Time", Callback = LPH_NO_VIRTUALIZE(function()
        if flags["Clock Time"] then
            if not Garbage.OldTime then
                Garbage.OldTime = Lighting.ClockTime 
            end

            Lighting.ClockTime = flags["Time"]
        elseif Garbage.OldTime then 
            Lighting.ClockTime = Garbage.OldTime 
            Garbage.OldTime = nil
        end
    end)})
    sec:Slider({Name = "Time", Flag = "Time", Suffix = "h", Min = 0, Max = 24, Default = 12, Callback = LPH_NO_VIRTUALIZE(function()
        if flags["Clock Time"] then
            Lighting.ClockTime = flags["Time"]
        end
    end)})
    --[[local skyboxes = {}
    sec:Dropdown({Name = "Skybox", Flag = "Skybox", Items = skyboxes, Default = "Blue Nebula"})
    sec:Button({Name = "Change Skybox", Callback = function()
        Visuals:SwitchSkybox(flags["Skybox"])
    end})
    sec:Button({Name = "Return Skybox", Callback = function()
        Visuals:SwitchSkybox("Original")
    end})]]
    sec:Slider({Name = "Exposure Compensation", Flag = "Exposure", Min = Lighting.ExposureCompensation, Max = 5, Default = Lighting.ExposureCompensation, Decimals = 0.1,Callback = LPH_NO_VIRTUALIZE(function()
        Lighting.ExposureCompensation = flags["Exposure"]
    end)})
    sec:Dropdown({Name = "Lighting Style", Flag = "Lighting Style", Items = {"Realistic","Soft"}, Default = "Realistic", Callback = LPH_NO_VIRTUALIZE(function()
        Lighting.LightingStyle = flags['Lighting Style']
    end)})

    local sec = Tabs.World:Section({Name = "Atmosphere", Side = 1})
    sec:Label("Color")
    :Colorpicker({Flag = "Atmosphere Color", Default = atmosphere.Color, Callback = LPH_NO_VIRTUALIZE(function()
        atmosphere.Color = flags["Atmosphere Color"]
    end)})
    sec:Label("Decay")
    :Colorpicker({Flag = "Atmosphere Decay", Default = atmosphere.Decay,Callback = LPH_NO_VIRTUALIZE(function()
        atmosphere.Decay = flags["Atmosphere Decay"]
    end)})
    sec:Slider({Name = "Glare", Flag = "Atmosphere Glare", Min = 0, Max = 10, Decimals = 1, Default = atmosphere.Glare, Callback = LPH_NO_VIRTUALIZE(function()
        atmosphere.Glare = flags["Atmosphere Glare"]
    end)})
    sec:Slider({Name = "Haze", Flag = "Atmosphere Haze", Min =0, Max = 10, Decimals = 1, Default = atmosphere.Haze, Callback = LPH_NO_VIRTUALIZE(function()
        atmosphere.Haze = flags["Atmosphere Haze"]
    end)})
    sec:Slider({Name = "Density", Flag = 'Atmosphere Density', Min =0, Max = 1, Decimals = 0.1, Default = atmosphere.Density, Callback = LPH_NO_VIRTUALIZE(function()
        atmosphere.Density = flags["Atmosphere Density"]
    end)})

    sec = Tabs.World:Section({Name = "Terrain", Side = 2})
    sec:Toggle({Name= 'Remove Grass', Flag = "Remove Grass", Callback = function()
        sethiddenproperty(Workspace:FindFirstChildOfClass("Terrain"), "Decoration", not flags["Remove Grass"])
    end})
    sec:Toggle({Name = "Remove Shadows", Flag = "Remove Shadows", Callback = function()
        Lighting.GlobalShadows = flags["Remove Shadows"]
    end})
    sec:Toggle({Name = "Remove Foliage", Flag = "Remove Foliage", Callback = LPH_NO_VIRTUALIZE(function()
        if Workspace:FindFirstChild("SpawnerZones") then
            for Index, Value in Workspace.SpawnerZones.Foliage:GetDescendants() do
                if Value:IsA("MeshPart") and Value.Color ~= Color3.fromRGB(100,88,75) then
                    Value.Transparency = flags["Remove Foliage"] and 1 or 0
                end
            end
        end
    end)})
    sec = Tabs.Visuals:Section({Name = "Viewmodel", Side = 1})
    sec:Toggle({Name = "Custom Viewmodel", Flag = "Custom Viewmodel", Callback = VMCallback})
    sec:Dropdown({Name = "Arms Material", Flag = "Arms Material", Items = {"ForceField", "SmoothPlastic", "Neon"}, Default = "ForceField", Callback = VMCallback})
    sec:Dropdown({Name = "Gun Material", Flag = "Gun Material", Items = {"ForceField", "SmoothPlastic", "Neon"}, Default = "ForceField", Callback = VMCallback})
    sec:Label("Arms Color")
    :Colorpicker({Flag = "Arms Color", Callback = VMCallback})
    sec:Label("Gun Color")
    :Colorpicker({Flag = "Gun Color", Callback = VMCallback})
    sec:Slider({Name = "Viewmodel Transparency", Flag = "VM Transparency", Min = 0, Max = 100, Default = 0, Decimals = 1})
    sec:Toggle({Name = "Viewmodel Position", Flag = "Viewmodel Position", Callback = VMCallback})
    sec:Slider({Name = "X Offset", Flag = "Viewmodel X", Min = -10, Max = 10, Default = 0, Decimals = 1, Callback = VMCallback})
    sec:Slider({Name = "Y Offset", Flag = "Viewmodel Y", Min = -10, Max = 10, Default = 0, Decimals = 1, Callback = VMCallback})
    sec:Slider({Name = "Z Offset", Flag = "Viewmodel Z", Min = -10, Max = 10, Default = 0, Decimals = 1, Callback = VMCallback})
    sec  =             Tabs.Visuals:Section({Name = "Hit Detection", Side = 2})
    sec:Toggle({Name = "Hitmarkers", Flag = "Hitmarkers"})
    :Colorpicker({Flag = 'Hitmarkers Color'})
    sec:Slider({Name = "Lifetime", Flag = "Hitmarkers Lifetime", Min = 1, Max = 10, Default = 5, Suffix = "s"})
    sec = Tabs.Visuals:Section({Name = "Character", Side = 2})
    sec:Toggle({Name = "Third Person", Flag = "Third Person"})
    :Keybind({Name = "Third Person", Flag= "Third Person Key",})
    sec:Slider({Name = "Distance", Flag = "Third Person Distance", Min = 1, Max =5, Default = 3})
    sec = Tabs.Visuals:Section({Name = "Bullet", Side = 2})
    sec:Toggle({Name = "Bullet Tracers", Flag = "Bullet Tracers"}):Colorpicker({Flag = "Bullet Tracers Color"})
    sec:Slider({Name = "Travel Time", Flag = "Bullet Tracers Travel Time", Min = 0, Max = 10, Default = 5, Decimals = 1})
    
    sec:Slider({Name = "Lifetime", Flag = "Bullet Tracers Lifetime", Min = 1, Max = 10, Default = 3})
    sec = Tabs.Misc:Section({Name= "Camera", Side = 1})
    sec:Toggle({Name = "Custom Camera FOV", Flag = "Custom Camera FOV"})
    sec:Slider({Name = "Camera FOV", Flag = "Camera FOV", Min = 60, Max = 120, Default = 90})
    sec:Toggle({Name = "Zoom", Flag = "Zoom"})
    :Keybind({Name = "Zoom", Flag = "Zoom Key"})
    sec:Slider({Name = "Zoom FOV", Flag = "Zoom FOV", Min = 10, Max = 40, Default = 20})
    sec = Tabs.Misc:Section({Name = "Movement", Side = 2})
    sec:Toggle({Name = "No Jump Cooldown", Flag = "Bunny Hop"})
    sec:Toggle({Name = "No Drowning", Flag = "Vodolaz"})
    sec:Toggle({Name = "No Fall Damage", Flag = "No Fall Damage"})
    local Humanoid = Client.Character and Client.Character:FindFirstChildOfClass("Humanoid")
    sec:Toggle({Name = "Omni Sprint", Flag = "Speedhack", Callback = LPH_NO_VIRTUALIZE(function()
        if Humanoid and flags["Speedhack"] then
            Humanoid.WalkSpeed = flags["Speedhack Speed"]
        end
    end)})
    sec:Slider({Name = "Speed", Flag = "Speedhack Speed", Min = 16, Max = 22, Default = 20, Callback = LPH_NO_VIRTUALIZE(function()
        if Humanoid and flags["Speedhack"] then
            Humanoid.WalkSpeed = flags["Speedhack Speed"]
        end
    end)})
    sec:Toggle({Name = "Jumphack", Flag = "Jumphack", Callback = LPH_NO_VIRTUALIZE(function()
        if Humanoid and flags["Jumphack"] then
            Humanoid.JumpHeight = flags["Jump Height"]
        end
    end)})
    sec:Slider({Name = "Jump Height", Flag = "Jump Height", Min = 1, Max = 5, Default = 5, Callback = LPH_NO_VIRTUALIZE(function()
        if Humanoid and flags["Jumphack"] then
            Humanoid.JumpHeight = flags["Jump Height"]
        end
    end)})
    sec:Toggle({Name = "Freecam", Flag = "Freecam"}):Keybind({Name = "Freecam", Flag = "Freecam Key", Mode = "Toggle"})
    sec:Slider({Name = "Freecam Speed", Flag = "Freecam Speed", Min = 10, Max = 100, Default = 30})
    sec:Toggle({Name = "Spiderman", Flag = "Spiderman"}):Keybind({Name = "Spiderman", Flag = "Spiderman Key", Mode = "Toggle"})
    sec = Tabs.Misc:Section({Name = "Desync", Side = 2})
    sec:Toggle({Name = "Underground AA", Flag = "Underground AA"}):Keybind({Name = "Underground AA", Flag = "Underground AA Key", Mode = "Toggle"})
    sec:Toggle({Name = "Visualize Desync", Flag = "Visualize Desync"})
    sec = Tabs.Misc:Section({Name = "Anti Aim", Side = 1})
    sec:Toggle({Name = "Enabled", Flag = "Anti Aim"})
    sec:Dropdown({Name = "Yaw Base", Flag = "Yaw Base", Items = {"None", "Back", "Spin", "HvH"}})
    sec:Dropdown({Name = "Pitch Base", Flag = "Pitch Base", Items = {"None", "Up", "Down", "HvH"}})
end)()

--#endregion

--#region Game Init

-- // Game Init 
do
    local FPS = ReplicatedStorage.Modules.FPS 

    Game.FPS = require(FPS)
    Game.Bullet = require(FPS.Bullet)
    Game.Melee = require(FPS.Melee)
    Game.CameraSystem = require(ReplicatedStorage.Modules.CameraSystem)
    Game.Items = ReplicatedStorage.ItemsList 

    LPH_NO_VIRTUALIZE(function()
        for _, Value in GarbageCollection(true) do
            if type(Value) == "table" then
                if rawget(Value, "RangedWeaponDefault") then
                    Game.ItemFunctions = Value 
                end

                if rawget(Value, "shove") and rawget(Value, "update") then
                    local oldShove = Value.shove 
                    local oldUpdate = Value.update 

                    Value["shove"] = function(...)
                        if flags["Remove Recoil"] then
                            return 
                        end

                        return oldShove(...)
                    end

                    Value.update = function(...)
                        return flags["Remove Bobbing"] and Vector3.zero or oldUpdate(...)
                    end

                    --shoveHook:Hook()
                    --updateHook:Hook()
                end

                if rawget(Value, "create") and debug.getinfo(Value.create).short_src == "ReplicatedStorage.Modules.SpringV2" then
                    local old = Value.create
                    Value.create = function(...)
                        local Functions = old(...);

                        local old1 = Functions.shove 
                        local old2 = Functions.update 

                        Functions.shove = function(...)
                            if flags["Remove Recoil"] then
                                return 
                            end

                            return old1(...)
                        end

                        Functions.update = function(...)
                            return flags["Remove Bobbing"] and Vector3.zero or old2(...)
                        end

                        --shoveHook:Hook()
                        --updateHook:Hook()

                        return Functions
                    end
                end
            end
        end
    end)()

    Game.ProjectileCodes = {}; -- // Fire & Inflict Codes

    local OnCharacterAdded = function(Character)
        if not Character then
            return 
        end

        RayParams.FilterDescendantsInstances = {Camera, Character, IgnoreList}

        local Humanoid = Character:FindFirstChildOfClass("Humanoid");

        Humanoid.StateChanged:Connect(function(Old, New)
            if flags["No Fall Damage"] and (New == Enum.HumanoidStateType.Freefall or New == Enum.HumanoidStateType.FallingDown) then
                Humanoid:ChangeState(Enum.HumanoidStateType.Landed)
            end
        end)

        Humanoid.Changed:Connect(function(Property)
            if Property == "WalkSpeed" and flags["Speedhack"] then
                Humanoid["WalkSpeed"] = flags["Speedhack Speed"]
            end

            if Property == "JumpHeight" and flags["Jumphack"] then
                Humanoid["JumpHeight"] = flags['Jump Height']
            end
        end)
    end

    Connections:Connect(Client.CharacterAdded, OnCharacterAdded)

    -- // Desync Init 
    local Folder = Instance.new("Folder", ZenithFolder)
    Folder.Name = "Desync Clone"

    local CreatePart = LPH_NO_VIRTUALIZE(function(RealPart, Parent)
        local Part = RealPart:Clone()
        Part.Parent = Parent
        
        Part.Material = Enum.Material.Neon
        Part.Color = Color3.fromRGB(255, 182, 239)
        Part.CanCollide = false
        Part.CanTouch = false 
        Part.CanQuery = false 
        Part.Anchored = true 
        Part.Transparency = 1

        local box = Instance.new("SelectionBox", Part)
        box.SurfaceTransparency = 1
        box.Color3 = Color3.new(1,1,1)
        box.Adornee = Part 
        box.LineThickness = 0.001
        
        for _, child in Part:GetChildren() do
            if child:IsA("Motor6D") or child:IsA("WeldConstraint") then
                child:Destroy()
            end
        end

        return Part 
    end)

    local PartsList = {"Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand", 
                   "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", 
                   "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot"}

    Game.CreateVisualizer = LPH_NO_VIRTUALIZE(function(self)
        local Temp = Folder:FindFirstChild("Visualizer")
        if Temp then return Temp end 

        local Clone = Instance.new("Model", Folder)
        Clone.Name = "Visualizer"

        for _, Name in PartsList do
            local RealPart = Client.Character:FindFirstChild(Name)
            if RealPart then
                CreatePart(RealPart, Clone)
            end
        end

        return Clone 
    end)

    Game.DestroyVisualizer = LPH_NO_VIRTUALIZE(function(self)
        local Temp = Folder:FindFirstChild("Visualizer")

        if Temp then Temp:Destroy() end 
    end)

    -- // Download Icons 
    for Index, Value in Game.Items:GetChildren() do
        local Icon = Value.ItemProperties.ItemIcon.Image

        Assets.ItemIcons[Value.Name] = Icon 
    end
end

--#endregion

--#region Connections

-- // Connections
Connections:Connect(Camera.ChildRemoved, LPH_NO_VIRTUALIZE(function(Child)
    if string.lower(Child.Name) == "viewmodel" then
        table.clear(Garbage.OriginalC0)
    end
end))

Player.Viewmodel = {};

Connections:Connect(Camera.ChildAdded, LPH_NO_VIRTUALIZE(function(Child)
    task.spawn(function()
        if string.lower(Child.Name) ~= "viewmodel" then
            return
        end

        Player.Viewmodel.Instance = Child
        Utils:UpdateViewmodel(Child)
    end)
end))
local nextSwing = 0
local MeleeInflict = ReplicatedStorage.Remotes:WaitForChild("MeleeInflict")
local MeleeReplicate = ReplicatedStorage.Remotes.MeleeReplicate
local meleeHit = LPH_JIT_MAX(function(hitModel, hitInstance)
    if not (Player.EquippedItem and Player.EquippedItem.useModuleName == "MeleeWeaponDefault") then
        return
    end

    if tick() < nextSwing then
        return
    end

    local EquippedItem = Player.EquippedItem
    local track = EquippedItem.clientAnimationTracks.UseAlt
    local cooldown = track.Length + 2

    local hitData = {
        [1] = "Attack",
        [2] = hitModel,
        [3] = hitInstance
    }

    local replicateData = {
        [1] = hitInstance.Position,
        [2] = hitInstance,
        [3] = hitInstance.Color,
        [4] = Vector3.zero
    }

    MeleeInflict:FireServer(unpack(hitData))
    MeleeReplicate:FireServer(unpack(replicateData))

    nextSwing += cooldown
end)

-- // Loops
Connections:Connect(RunService.RenderStepped, LPH_NO_VIRTUALIZE(function(Delta)
    Camera = Workspace.CurrentCamera
    local Target, TargetPart, TargetMT, LastDistance = nil, nil, nil, Visuals.FOVCircle.AbsoluteSize.X / 2

    for Object, Entity in BaseEntity.Cache do
        if tick() - Entity.LastUpdate > 0.00001 then
            Entity.LastUpdate = tick()
            Entity:Update() -- // ESP 
            --Entity:UpdateStats()
        end

        if flags['Dead Check'] and not Entity.Status.Alive then
            continue 
        end

        Entity.Folder = ReplicatedStorage.Players:FindFirstChild(Object.Name)

        if not (Entity.Data.Root and Entity.Data.Character) then
            continue 
        end

        local Root = Entity.Data.Root 
        local Character = Entity.Data.Character 

        local DistanceFromCenter = Utils:GetDistanceFromCenter(Root)

        if not (DistanceFromCenter < LastDistance and Entity.Status.OnScreen) then
            continue 
        end

        local Part = Character:FindFirstChild(flags["Target Part"])

        TargetPart = Part 

        if flags["Target Part"] == "Random" then
            local Parts = {
                "Head", "HumanoidRootPart"
            };

            TargetPart = Character:FindFirstChild(Parts[math.random(1, #Parts)])
        end

        if flags["Hitscan"] and TargetPart then
            TargetPart = Utils:IsVisible(TargetPart) and TargetPart or nil 
        end

        if TargetPart then
            TargetMT = Entity 
            Target = Object 
            LastDistance = DistanceFromCenter
        end
    end

    BaseEntity.TargetPart = TargetPart 
    BaseEntity.Target = Target 
    BaseEntity.TargetInfo = TargetMT

    if BaseEntity.TargetPart and flags["Aimbot"] and flags["Aimbot Key"].Active then
        Camera.CFrame = CFrame.new(Camera.CFrame.p ,BaseEntity.TargetPart.Position)
    end

    local rainbowColors = {}
    local angle = Visuals.FOVGradient.Rotation 
    local s = 0.5 
    local v = 0.9

    for i = 0,7 do
        local baseh = i / 7
        local o = angle / 360 
        local hue = (baseh + o) % 1 
        table.insert(rainbowColors, ColorSequenceKeypoint.new(i / 7, Color3.fromHSV(hue,s,v)))
    end

    Visuals.FOVCircle.Size = UDim2.fromOffset(flags["FOV Radius"], flags["FOV Radius"])
    Visuals.FOVCircle.Visible = flags["Draw FOV"]
    Visuals.FOVGradient.Color = not flags["Rainbow FOV"] and ColorSequence.new({
        ColorSequenceKeypoint.new(0, flags["FOV Main Color"]),
        ColorSequenceKeypoint.new(1, flags["FOV Second Color"])
    }) or ColorSequence.new(rainbowColors)
    Visuals.FOVGradient.Rotation = flags["Rotate FOV"] and math.sin(tick()) * 360 or 0 

    if flags["Snapline"] and BaseEntity.TargetPart then
        --local From = (Player.Viewmodel.Muzzle and Player.Viewmodel.Muzzle.Position) or Camera.ViewportSize / 2
        Visuals.SnaplineOutline.Visible = true
        
        --From = Utils:WorldToViewport(From)
        local ScreenPos = Utils:WorldToViewport(BaseEntity.TargetPart.Position)
        --Visuals.SnaplineOutline.From = Vector2.new(From.X, From.Y)
        Visuals.SnaplineOutline.To = Vector2.new(ScreenPos.X, ScreenPos.Y)

        Visuals.Snapline.Visible = true 
        Visuals.Snapline.To = Visuals.SnaplineOutline.To 
        --Visuals.Snapline.From = Vector2.new(From.X, From.Y)
        Visuals.Snapline.Color = flags["Snapline Color"]
    else
        Visuals.SnaplineOutline.Visible = false 
        Visuals.Snapline.Visible = false 
    end

    local Width,Length,Gap = flags["Crosshair Width"], flags["Crosshair Length"], flags["Crosshair Gap"]
    Visuals.CrosshairBottom.Size = UDim2.new(0,Width,0,Length)
    Visuals.CrosshairTop.Size = UDim2.new(0,Width,0,Length)
    Visuals.CrosshairLeft.Size = UDim2.new(0,Length, 0, Width)
    Visuals.CrosshairRight.Size = UDim2.new(0,Length,0,Width)

    Visuals.CrosshairBottom.Position = UDim2.new(0.5, 0, 0.5, Gap)
    Visuals.CrosshairTop.Position = UDim2.new(0.5,0,0.5, -Gap)
    Visuals.CrosshairLeft.Position = UDim2.new(0.5,-Gap,0.5,0)
    Visuals.CrosshairRight.Position = UDim2.new(0.5,Gap,0.5,0)

    for Index, Component in Visuals.CrosshairContainer:GetChildren() do
        Component.BackgroundColor3 = flags["Crosshair Color"]
    end

    Visuals.CrosshairContainer.Visible = flags["Crosshair"]

    Visuals.CrosshairContainer.Rotation = flags["Rotate Crosshair"] and (tick() * 120 % 360) or 0 

    -- // Viewmodel Chams (update every frame)
    if flags["Custom Viewmodel"] and Player.Viewmodel.Instance then
        Utils:UpdateViewmodel(Player.Viewmodel.Instance)
    end

    -- // Misc Entity
    for Object, Data in MiscEntity.Cache do
        task.spawn(function()
            if tick() - Data.LastUpdate > 0.025 then
                Data.LastUpdate = tick();

                local Passed = Data.Allow(Object)

                if Object and flags[Data.Flag] and Passed then
                    local Name = Data.GetName(Object)
                    local Position = Data.GetPosition(Object)

                    if Position then
                        local Distance = Math:GetDistance(Camera.CFrame.p, Position)
                        Distance = math.floor(Distance)

                        if Distance / 3 <= flags["Entity Render Distance"] then
                            local ScreenPos, OnScreen = Utils:WorldToViewport(Position)

                            Data.Text.Visible = OnScreen

                            if Data.Text.Visible then
                                Data.Text.Text = Name 
                                Data.Text.TextColor3 = flags[Data.Color]
                                Data.Text.Position = UDim2.fromOffset(ScreenPos.X, ScreenPos.Y)
                            end
                        else
                            Data.Text.Visible = false
                        end
                    else
                        Data.Text.Visible = false 
                    end
                else
                    Data.Text.Visible = false 
                end
            end
        end)
    end

    local _ok, _eq = pcall(function()
        return ReplicatedStorage.Players[Client.Name].Status.GameplayVariables.EquippedTool.Value
    end)
    if _ok then Player.EquippedItem = _eq end

    local Character = Client.Character 
    local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")

    if flags["Custom Camera FOV"] or flags["Zoom"] then
        if flags["Zoom"] and flags["Zoom Key"].Active then
            Camera.FieldOfView = Math:Lerp(Camera.FieldOfView, flags["Zoom FOV"], 0.1)
            return 
        end

        if flags["Custom Camera FOV"] then
            Camera.FieldOfView = flags["Camera FOV"]
        else
            Camera.FieldOfView = 70
        end
    else
        Camera.FieldOfView = 70 
    end

    if flags["Speedhack"] and Humanoid then
        Humanoid.WalkSpeed = flags["Speedhack Speed"]
    end

    if flags["Jumphack"] and Humanoid then
        Humanoid.JumpHeight = flags["Jump Height"]
    end

    if flags["Freecam"] and flags["Freecam Key"].Active and Humanoid then
        task.spawn(function()
            
            local LookDirection = Camera.CFrame.LookVector 
            local OriginalLookDirection = LookDirection
            local Root = Humanoid.RootPart 

            if not Player.FreecamStart then
                Player.FreecamStart = Root.CFrame 
            end

            sethiddenproperty(Root, "NetworkIsSleeping", true) 
            
            local OriginalCFrame = Root.CFrame 
            local Forward = UserInputService:IsKeyDown(Enum.KeyCode.W)
            local Backward = UserInputService:IsKeyDown(Enum.KeyCode.S)

            Root.Anchored= true 
            Root.Velocity = Vector3.zero 

            local Multiplier = Delta * flags["Freecam Speed"] * 3

            local Vector = (Humanoid.MoveDirection +
            (Forward and OriginalLookDirection or Vector3.zero)+
            (Backward and -OriginalLookDirection or Vector3.zero)
            ) * Multiplier 

            OriginalCFrame += Vector 

            Root.CFrame = CFrame.new(OriginalCFrame.p, OriginalCFrame.p + LookDirection)
            Humanoid.AutoRotate = false 
        end)
    elseif Player.FreecamStart and Character then 
        Humanoid.AutoRotate = true 
        sethiddenproperty(Humanoid.RootPart, "NetworkIsSleeping", false)

        for Index, Value in Character:GetChildren() do
            if Value:IsA('BasePart') then
                sethiddenproperty(Value, "NetworkIsSleeping", false)
            end
        end

        Humanoid.RootPart.CFrame = Player.FreecamStart
        Humanoid.RootPart.Anchored = false 

        Player.FreecamStart = nil 
    end

    -- // Anti Aim 
    if Humanoid and Character then 

        if flags["Anti Aim"] then 
            local Root = Humanoid.RootPart 
            
            Humanoid.AutoRotate = false 

            local ZeroAngle = -math.atan2(Camera.CFrame.LookVector.Z, Camera.CFrame.LookVector.X)
            local Angle = 0

            if flags["Yaw Base"] == "None" then
                Angle = ZeroAngle 
            elseif flags["Yaw Base"] == "Back" then
                Angle = ZeroAngle + math.rad(180)
            elseif flags["Yaw Base"] == "Spin" then
                Angle = ZeroAngle + tick() * 10 % 360 
            else
                Angle = ZeroAngle + math.rad(math.random(-180, 120))
            end
            Root.CFrame = CFrame.new(Root.CFrame.p) * CFrame.Angles(0, Angle, 0)

            -- // Pitch 
            local Pitch = 0 

            if flags["Pitch Base"] == "Down" then
                Pitch = -0.7
            elseif flags['Pitch Base'] == "Up" then
                Pitch = 0.7
            elseif flags["Pitch Base"] == "None" then
                Pitch = 0 
            else
                Pitch = math.random(-7, 7) / 10 
            end

            Utils:Pitch(Pitch)
            ReplicatedStorage.Remotes.UpdateTilt:FireServer(Pitch)
        else
            Humanoid.AutoRotate = true 
            Utils:Pitch(0)
        end
    end
    
end))

do
    local Desync = {}

    Connections:Connect(RunService.Heartbeat, LPH_NO_VIRTUALIZE(function(Delta)
        if Client.Character and Client.Character:FindFirstChild("HumanoidRootPart") then
            local Character = Client.Character
            local Root = Character["HumanoidRootPart"]

            

            if flags["Spiderman"] and flags["Spiderman Key"].Active then
                local Foot = Character:FindFirstChild("RightFoot")
                local Humanoid = Character:FindFirstChildOfClass("Humanoid")
                local Raycast = Workspace:Raycast(Foot.Position, Root.CFrame.LookVector* 2, RayParams)

                if Raycast and Raycast.Instance then
                    local HumanoidState = Humanoid:GetState()

                    if not Player.FlyhackViolationStart then
                        Player.FlyhackViolationStart = tick()
                    end

                    if tick() - Player.FlyhackViolationStart >= 3 then
                        Player.FlyhackViolationStart = nil
                        task.spawn(function() task.wait(3) end)
                    end

                    Root.Velocity = Vector3.new(Root.Velocity.X, 30, Root.Velocity.Z)

                    if HumanoidState ~= Enum.HumanoidStateType.Climbing then
                        Humanoid:ChangeState(Enum.HumanoidStateType.Climbing)
                    end
                end
            end
            
            Desync[1] = Root.CFrame 
            Desync[2] = Root.AssemblyLinearVelocity

            local Offset = Desync[1]

            if flags["Underground AA"] and flags["Underground AA Key"].Active and Offset then
                Offset = Offset * CFrame.new(0,-2,0) * CFrame.Angles(math.pi,0,0)
            end

            if Offset then
                Root.CFrame = Offset
            end
            
            if flags["Visualize Desync"] then
                local Vis = Game:CreateVisualizer()
                
                for name, part in Vis:GetChildren() do
                    part.CFrame = Client.Character[part.Name].CFrame
                end
            else
                Game:DestroyVisualizer()
            end

            RunService.RenderStepped:Wait()

            Root.CFrame = Desync[1]
            Root.AssemblyLinearVelocity = Desync[2]
        end
    end))
end

if Workspace:FindFirstChild("SpawnerZones")then
    Connections:Connect(Workspace.SpawnerZones.DescendantAdded, LPH_NO_VIRTUALIZE(function(Descendant)
        task.wait(0.1)
        if Descendant:IsA("MeshPart") and Descendant.Color ~= Color3.fromRGB(100,88,75) and flags["Remove Foliage"] then
            Descendant.Transparency = 1
        end
    end))
end

-- // Lighting Stuff
Connections:Connect(Lighting.Changed, LPH_NO_VIRTUALIZE(function(Property)
    if (Property == "Ambient" or Property == "OutdoorAmbient") and flags["Ambient"] then
        Lighting["Ambient"] = flags["Ambient1"]
        Lighting["OutdoorAmbient"] = flags["Ambient2"] 
    end

    if Property == "ClockTime" and flags["Clock Time"] then
        Lighting["ClockTime"] = flags["Time"]
    end

    if Property == "ExposureCompensation" then
        Lighting["ExposureCompensation"] = flags['Exposure']
    end
end))


--#endregion 

--#region Bindable Events

-- // Hit Event
HitEvent.Event:Connect(LPH_NO_VIRTUALIZE(function(HitInstance)
    if flags["Hitsounds"] then
        local IsHeadshot = HitInstance.Name == "Head"

        Utils:PlayHitsound(IsHeadshot)
    end

    if flags["Hitmarkers"] then
        local Hitmarker = Utils:Instance("ImageLabel", {
            Parent = Visuals.FOVSpace,
            BackgroundTransparency = 1,
            Size = UDim2.new(0,25,0,25),
            Visible = false,
            Rotation = 0,
            Image = "rbxassetid://117704376238153",
            AnchorPoint = Vector2.new(0.5,0.5),
            ImageColor3 = flags["Hitmarkers Color"],
            ImageTransparency = 1
        })

        local HitPos, OnScreen = Utils:WorldToViewport(HitInstance.Position)

        if OnScreen then
            Hitmarker.Visible = true 
            Hitmarker.Position = UDim2.fromOffset(HitPos.X, HitPos.Y)
        end

        Utils:Tween(Hitmarker, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
            ImageTransparency = 0
        })

        task.delay(flags["Hitmarkers Lifetime"], function()
            local Tween = Utils:Tween(Hitmarker, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
                ImageTransparency = 1
            })

            Tween.Completed:Wait()

            Hitmarker:Destroy()
        end)
    end
end))

TracerEvent.Event:Connect(LPH_NO_VIRTUALIZE(function(Origin, Position)
    local Parent = Instance.new("Model", ZenithFolder)
    Parent.Name = "Bullet Tracer"

    local CreateAnchoredPart = function(Position)
        local Part = Instance.new("Part", Parent)
        Part.Name = "AnchoredPart"
        Part.Size = Vector3.new(0.1,0,0)
        Part.Anchored = true 
        Part.Position = Position 
        Part.CanCollide = false 
        Part.CanQuery = false 
        Part.CanTouch = false 
        Part.Transparency = 1

        return Part
    end

    local StartPart = CreateAnchoredPart(Origin)
    local EndPart = CreateAnchoredPart(Origin)

    local Attachment0 = Instance.new("Attachment", StartPart)
    local Attachment1 = Instance.new("Attachment", EndPart)

    local Beam = Instance.new("Beam", Parent)
    Beam.Name = "Tracer"
    Beam.Attachment0 = Attachment0
    Beam.Attachment1 = Attachment1
    Beam.FaceCamera = true 
    Beam.Color = ColorSequence.new(flags["Bullet Tracers Color"])
    Beam.Width0 = 0.5
    Beam.Width1 = 0.5
    Beam.LightEmission = 1
    Beam.LightInfluence = 0
    Beam.Brightness = 1
    Beam.TextureLength = 4
    Beam.TextureSpeed = 10 
    Beam.Texture = "rbxassetid://12781800668"

    Utils:Tween(EndPart, TweenInfo.new(flags["Bullet Tracers Travel Time"], Enum.EasingStyle.Cubic), {
        Position = Position 
    })

    task.delay(flags["Bullet Tracers Lifetime"], function()
        local Tween = Utils:Tween(Beam, TweenInfo.new(0.5, Enum.EasingStyle.Circular), {
            Width0 = 0,
            Width1 = 0,
            TextureSpeed = 0,
            Brightness = 0
        })

        Tween.Completed:Wait()

        Parent:Destroy()
    end)
end))

--#endregion

--#region Hooks

do
    -- // Hooks

    local OldNamecall; OldNamecall = hookmetamethod(game, "__namecall", LPH_NO_VIRTUALIZE(function(self, ...)
        local Args = {...};
        local Method = getnamecallmethod();
        local Traceback = debug.traceback();
        
        if not checkcaller() then
            if Method == "GetAttribute" then
                local Attribute = Args[1];

                if Attribute == "AccuracyDeviation" and flags["Remove Spread"] then
                    return 0.01 
                end

                if Attribute == "ProjectileDrop" and flags["Remove Gravity"] then
                    return 0.01 
                end

                if Attribute == "UpAngle" and flags["Resolve Pitch"] and self.Name ~= Client.Name then
                    return 0 
                end

                if Attribute == "Drag" and flags["Remove Drag"] then
                    return 0
                end

                if Attribute == "JumpCooldown" and flags["Bunny Hop"] then
                    return 0 
                end
            end

            if Method == "Play" then
                if self.ClassName == "AnimationTrack" and (string.find(string.lower(self.Name), "reload") or string.find(string.lower(self.Name), "bolt")) and flags["Instant Reload"] then
                    Args[1] = Args[1] or 0.01 
                    Args[2] = 0.01 
                    Args[3] = 25 
                end
            end

            if Method == "Raycast" then
                if Traceback and string.find(Traceback, ".Bullet") and string.find(Traceback, "onStep") and BaseEntity.TargetPart then

                    if flags["Instant Bullet"] then
                        Args[2] = (BaseEntity.TargetPart.Position - Args[1]).Unit * 9e9
                    end
                end
            end

            if Method == "FireServer" then
                if self.Name == "Drowning" and flags["Vodolaz"] then
                    return 
                end

                if self.Name == "ProjectileInflict" then
                    if Traceback and Traceback:find("CharacterController") then
                        return coroutine.yield()
                    end

                    local HitInstance = Args[1]

                    task.spawn(function()
                        HitEvent:Fire(HitInstance)
                    end)
                end
            end
        end

        return OldNamecall(self, table.unpack(Args))
    end))

    local OldNewIndex; OldNewIndex = hookmetamethod(game, "__newindex", LPH_NO_VIRTUALIZE(function(self, Key, Value)
        if not checkcaller() and self == Camera and Key == "CFrame" and flags["Third Person"] and flags["Third Person Key"].Active then
            Value += Camera.CFrame.LookVector * -flags["Third Person Distance"]
        end

        return OldNewIndex(self, Key, Value)
    end))

    local BulletFunction = Game.Bullet.CreateBullet 

    Hooks:Create(BulletFunction, LPH_JIT_MAX(function(Old, ...)
        local Args = {...};
        
        local AimpartKey = 6 -- // Dont forget to update offset

        if not AimpartKey then
            return 
        end

        if flags["Aimbot"] and flags["Aimbot Mode"] == "Silent" and BaseEntity.TargetPart then
            local Origin = Camera.CFrame.Position
            local Destination = BaseEntity.TargetPart.Position
            
            if flags["Third Person"] and flags['Third Person Key'].Active then
                Origin = Client.Character.Head.Position
            end

            if flags["Manipulation"] then
                local ManipRange = 5
                Origin = Origin + Vector3.new(0, 0, ManipRange)
            end

            Args[AimpartKey] = {
                ClassName = "Part",
                CFrame = CFrame.new(Origin, Destination)
            }
        end

        if flags["Bullet Tracers"] and Player.Viewmodel.Muzzle then
            task.spawn(function()
                local Origin = Player.Viewmodel.Muzzle.Position
                local Destination = BaseEntity.TargetPart and BaseEntity.TargetPart.Position or Args[AimpartKey].CFrame.LookVector * 5000 

                TracerEvent:Fire(Origin, Destination)
            end)
        end

        task.spawn(function()
            Player.Shooting = true 
            task.wait(0.5)
            Player.Shooting = false 
        end)

        return Old(table.unpack(Args))
    end))

    local ClientUpdate = Game.FPS.updateClient 

    Hooks:Create(ClientUpdate, LPH_JIT_MAX(function(Old, ...)
        local Args = {...};
        
        local HeldItem = Args[1];
    
        if flags["Instant Aim"] then
            HeldItem.AimInSpeed = 0.01
            HeldItem.AimOutSpeed = 0.01
        end

        if flags["Remove Sway"] then
            HeldItem.swayMult = 0
        end

        --[[if flags["Force Firemodes"] then
            HeldItem.FireModes = {"Auto", "Semi"}
        end]]

        if flags["Remove Obstructions"] then
            HeldItem.TouchWallPosY = 0
            HeldItem.TouchWallPosZ = 0
            HeldItem.TouchWallRotX = 0
            HeldItem.TouchWallRotY = 0 
        end

        if flags["Rapid Fire"] then
            HeldItem.FireRate /= flags["Firerate"]
        end

        if flags["Autoshoot"] and flags["Autoshoot Key"].Active and BaseEntity.TargetPart and HeldItem.useModuleName == "RangedWeaponDefault" then
            Game.ItemFunctions.RangedWeaponDefault(HeldItem)
        end

        return Old(table.unpack(Args))
    end))

    local ZoomFunction = Game.CameraSystem.SetZoomTarget 

    Hooks:Create(ZoomFunction, LPH_JIT_MAX(function(Old, ...)
        local Args = {...};

        Args[4] = 0 

        return Old(table.unpack(Args))
    end))
end

local InitHooks = function()
    for Index, Value in Hooks.Cache do
        Value:Hook()
    end
end

task.wait(0.1)

InitHooks()

--#endregion

--#region BaseEntity Creating

-- // BaseEntity Creating

for Index, Value in Players:GetPlayers() do
    if Value ~= Client and Value:IsA("Player") then
        BaseEntity:Create(Value)
    end
end

Connections:Connect(Players.PlayerAdded, function(Player)
    BaseEntity:Create(Player)
end)

Connections:Connect(Players.PlayerRemoving, function(Player)
    BaseEntity:Remove(Player)
end)

-- // AI 
for Index, Value in Workspace.AiZones:GetDescendants() do
    if Value:FindFirstChildOfClass("Humanoid") then
        BaseEntity:Create(Value)
    end
end

Connections:Connect(Workspace.AiZones.DescendantAdded, LPH_NO_VIRTUALIZE(function(Descendant)
    if Descendant:FindFirstChildOfClass("Humanoid") then
        BaseEntity:Create(Descendant)
    end
end))

Connections:Connect(Workspace.AiZones.DescendantRemoving, function(Descendant)
    BaseEntity:Remove(Descendant)
end)

--#endregion

--#region MiscEntity Classes
MiscEntity:NewClass({
    Class = "Model",
    Parent = Workspace.DroppedItems,
    Flag = "Corpses",
    GetName = LPH_NO_VIRTUALIZE(function(Object)
        local Name = "Corpse"

        if Object.PrimaryPart then
            local Root = Object.PrimaryPart
            local Distance = (Root.CFrame.p - Camera.CFrame.p).Magnitude / 3

            Name = Object.Name.."'s ".."Corpse".." | "..math.floor(Distance / 3).."m"
        end

        return Name 
    end),
    GetPosition = function(Object)
        if Object.PrimaryPart then
            return Object.PrimaryPart.CFrame.p 
        end
    end,
    Allow = LPH_NO_VIRTUALIZE(function(Object)
        return (Object:FindFirstChild("Clothing") and Object.PrimaryPart)
    end)
})

MiscEntity:NewClass({
    Class = "Part",
    Parent = Workspace.NoCollision.ExitLocations,
    Flag = "Extracts",
    GetName = LPH_NO_VIRTUALIZE(function(Object)
        local Name = "Extract";
        local Distance = (Object.CFrame.p - Camera.CFrame.p).Magnitude 

        Name = Name.." | "..math.floor(Distance / 3).."m"

        return Name 
    end),
    GetPosition = function(Object)
        return Object.CFrame.p 
    end
})