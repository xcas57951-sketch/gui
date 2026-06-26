--[[
    ZenithLib — UI Library
    Compatible with Project Delta script
    Toggle menu: RightShift
]]

local Library = {}
Library.Flags   = {}
Library.Folders = {
    [1] = "zenith",
    [2] = "zenith/configs",
    [3] = "zenith/assets",
    [4] = "zenith/icons",
    Assets  = "zenith/assets",
    Configs = "zenith/configs",
    Icons   = "zenith/icons"
}

local Players          = cloneref(game:GetService("Players"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local TweenService     = cloneref(game:GetService("TweenService"))

Library.BoldFont    = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
Library.RegFont     = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular)
Library.TargetBelt  = { SetVisible = function() end }
Library.TargetInfo  = { SetVisible = function() end }

-- ── Palette ──────────────────────────────────────────────────────────────────
local C = {
    Bg         = Color3.fromRGB(13, 13, 18),
    Panel      = Color3.fromRGB(18, 18, 26),
    Card       = Color3.fromRGB(22, 22, 32),
    Accent     = Color3.fromRGB(108, 130, 255),
    AccentDim  = Color3.fromRGB(70,  90, 200),
    Border     = Color3.fromRGB(38,  38, 55),
    Text       = Color3.fromRGB(220, 220, 232),
    Dim        = Color3.fromRGB(130, 130, 155),
    Off        = Color3.fromRGB(38,  38, 55),
    On         = Color3.fromRGB(108, 130, 255),
}

-- ── Helpers ───────────────────────────────────────────────────────────────────
local function New(class, props, parent)
    local i = Instance.new(class)
    if parent then i.Parent = parent end
    for k, v in props do i[k] = v end
    return i
end

local function Corner(r, p)   return New("UICorner",  {CornerRadius = UDim.new(0,r)}, p) end
local function Stroke(t, col, p) return New("UIStroke", {Thickness = t, Color = col or C.Border}, p) end
local function Pad(l,r,t,b, p)
    return New("UIPadding",{PaddingLeft=UDim.new(0,l),PaddingRight=UDim.new(0,r),PaddingTop=UDim.new(0,t),PaddingBottom=UDim.new(0,b)},p)
end
local function List(p, pad, axis)
    return New("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,pad or 0),FillDirection=axis or Enum.FillDirection.Vertical},p)
end

local function Tw(obj, t, props)
    TweenService:Create(obj, TweenInfo.new(t, Enum.EasingStyle.Quad), props):Play()
end

-- ── Root GUI ─────────────────────────────────────────────────────────────────
local Root = New("ScreenGui", {
    Name             = "ZenithLib",
    IgnoreGuiInset   = true,
    ResetOnSpawn     = false,
    ZIndexBehavior   = Enum.ZIndexBehavior.Sibling,
}, cloneref(gethui()))

-- ── Library:Create ────────────────────────────────────────────────────────────
function Library:Create(data)
    local Menu   = {}
    local W, H   = 740, 470
    local TAB_W  = 128

    -- Window frame
    local Win = New("Frame", {
        Parent          = Root,
        Size            = UDim2.fromOffset(W, H),
        Position        = UDim2.fromScale(0.5, 0.5),
        AnchorPoint     = Vector2.new(0.5, 0.5),
        BackgroundColor3 = C.Bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    })
    Corner(10, Win)
    Stroke(1, C.Border, Win)

    -- Title bar
    local TBar = New("Frame", {
        Parent          = Win,
        Size            = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = C.Panel,
        BorderSizePixel = 0,
    })
    New("TextLabel", {
        Parent              = TBar,
        Size                = UDim2.new(1,-80,1,0),
        Position            = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1,
        Text                = string.format("%s  |  %s  v%s", data.Name or "Menu", data.GameName or "", data.Version or "1.0"),
        TextColor3          = C.Text,
        FontFace            = Library.BoldFont,
        TextSize            = 13,
        TextXAlignment      = Enum.TextXAlignment.Left,
    })

    local TogBtn = New("TextButton", {
        Parent          = TBar,
        Size            = UDim2.fromOffset(58, 24),
        Position        = UDim2.new(1,-66,0.5,0),
        AnchorPoint     = Vector2.new(0,0.5),
        BackgroundColor3 = C.Card,
        Text            = "RShift",
        TextColor3      = C.Dim,
        FontFace        = Library.RegFont,
        TextSize        = 10,
        BorderSizePixel = 0,
        AutoButtonColor = false,
    })
    Corner(5, TogBtn)
    Stroke(1, C.Border, TogBtn)

    -- Drag
    local dragging, dStart, dWinStart
    TBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dStart = i.Position; dWinStart = Win.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            local d = i.Position - dStart
            Win.Position = UDim2.new(dWinStart.X.Scale, dWinStart.X.Offset + d.X, dWinStart.Y.Scale, dWinStart.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)

    UserInputService.InputBegan:Connect(function(i, gpe)
        if gpe then return end
        if i.KeyCode == Enum.KeyCode.RightShift then Win.Visible = not Win.Visible end
    end)

    -- Divider
    New("Frame",{Parent=Win,Size=UDim2.new(0,1,1,-38),Position=UDim2.new(0,TAB_W,0,38),BackgroundColor3=C.Border,BorderSizePixel=0})

    -- Tab sidebar
    local Sidebar = New("ScrollingFrame", {
        Parent              = Win,
        Size                = UDim2.new(0, TAB_W, 1, -38),
        Position            = UDim2.fromOffset(0, 38),
        BackgroundTransparency = 1,
        BorderSizePixel     = 0,
        ScrollBarThickness  = 0,
        CanvasSize          = UDim2.new(0,0,0,0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    })
    List(Sidebar, 3)
    Pad(6,6,6,6, Sidebar)

    -- Content host
    local ContentHost = New("Frame", {
        Parent              = Win,
        Size                = UDim2.new(1,-TAB_W,1,-38),
        Position            = UDim2.new(0,TAB_W,0,38),
        BackgroundTransparency = 1,
        BorderSizePixel     = 0,
    })

    local pages   = {}
    local tabBtns = {}
    local active  = nil

    local function SelectTab(name)
        if active == name then return end
        active = name
        for n, pg  in pages   do pg.Visible  = (n == name) end
        for n, btn in tabBtns do
            Tw(btn, 0.15, {BackgroundColor3 = n == name and C.Accent or C.Card,
                            TextColor3      = n == name and Color3.new(1,1,1) or C.Dim})
        end
    end

    -- ── Window ───────────────────────────────────────────────────────────────
    local Window = {}

    function Window:Tab(tabData)
        local name = tabData.Name

        local Btn = New("TextButton", {
            Parent          = Sidebar,
            Size            = UDim2.new(1,0,0,28),
            BackgroundColor3 = C.Card,
            Text            = name,
            TextColor3      = C.Dim,
            FontFace        = Library.RegFont,
            TextSize        = 12,
            BorderSizePixel = 0,
            AutoButtonColor = false,
        })
        Corner(6, Btn)
        tabBtns[name] = Btn
        Btn.MouseButton1Click:Connect(function() SelectTab(name) end)

        -- Page with two scroll columns
        local Page = New("Frame", {
            Parent              = ContentHost,
            Size                = UDim2.new(1,0,1,0),
            BackgroundTransparency = 1,
            Visible             = false,
        })
        pages[name] = Page

        local function MakeCol(xScale, xOffset, w)
            local sf = New("ScrollingFrame", {
                Parent              = Page,
                Size                = UDim2.new(w or 0.5, -4, 1, -8),
                Position            = UDim2.new(xScale, xOffset, 0, 4),
                BackgroundTransparency = 1,
                BorderSizePixel     = 0,
                ScrollBarThickness  = 2,
                ScrollBarImageColor3 = C.Accent,
                CanvasSize          = UDim2.new(0,0,0,0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
            })
            List(sf, 5)
            return sf
        end

        local Col1 = MakeCol(0,   4)
        local Col2 = MakeCol(0.5, 2)

        if not active then SelectTab(name) end

        -- ── Tab ──────────────────────────────────────────────────────────────
        local Tab = {}

        function Tab:Section(secData)
            local col = secData.Side == 2 and Col2 or Col1

            local SecF = New("Frame", {
                Parent          = col,
                Size            = UDim2.new(1,0,0,0),
                AutomaticSize   = Enum.AutomaticSize.Y,
                BackgroundColor3 = C.Card,
                BorderSizePixel = 0,
            })
            Corner(7, SecF)
            Stroke(1, C.Border, SecF)

            New("TextLabel", {
                Parent              = SecF,
                Size                = UDim2.new(1,-12,0,26),
                Position            = UDim2.fromOffset(10,0),
                BackgroundTransparency = 1,
                Text                = secData.Name or "",
                TextColor3          = C.Accent,
                FontFace            = Library.BoldFont,
                TextSize            = 11,
                TextXAlignment      = Enum.TextXAlignment.Left,
            })

            local Body = New("Frame", {
                Parent          = SecF,
                Size            = UDim2.new(1,0,0,0),
                Position        = UDim2.fromOffset(0,26),
                AutomaticSize   = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
            })
            List(Body, 2)
            Pad(8,8,0,6, Body)

            -- ── Section ──────────────────────────────────────────────────────
            local Section = {}

            local function Row(h)
                return New("Frame",{Parent=Body,Size=UDim2.new(1,0,0,h or 24),BackgroundTransparency=1})
            end

            -- ─ Toggle ────────────────────────────────────────────────────────
            function Section:Toggle(d)
                local flag = d.Flag
                local def  = d.Default
                if def == nil then def = false end
                Library.Flags[flag] = def

                local r = Row(24)

                New("TextLabel",{Parent=r,Size=UDim2.new(1,-38,1,0),BackgroundTransparency=1,
                    Text=d.Name or flag,TextColor3=C.Text,FontFace=Library.RegFont,TextSize=12,
                    TextXAlignment=Enum.TextXAlignment.Left})

                local Track = New("Frame",{Parent=r,Size=UDim2.fromOffset(28,15),
                    Position=UDim2.new(1,-28,0.5,0),AnchorPoint=Vector2.new(0,0.5),
                    BackgroundColor3=C.Off,BorderSizePixel=0})
                Corner(20, Track)

                local Knob = New("Frame",{Parent=Track,Size=UDim2.fromOffset(11,11),
                    Position=UDim2.fromOffset(2,2),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0})
                Corner(20, Knob)

                local function Set(v)
                    Library.Flags[flag] = v
                    Tw(Track, 0.15, {BackgroundColor3 = v and C.On or C.Off})
                    Tw(Knob,  0.15, {Position = v and UDim2.fromOffset(15,2) or UDim2.fromOffset(2,2)})
                    if d.Callback then pcall(d.Callback) end
                end

                local Overlay = New("TextButton",{Parent=r,Size=UDim2.new(1,0,1,0),
                    BackgroundTransparency=1,Text=""})
                Overlay.MouseButton1Click:Connect(function() Set(not Library.Flags[flag]) end)

                Set(def)

                local El = {_row = r}

                function El:Keybind(kd)
                    Section:_KeybindInRow(kd, r, true)
                    return self
                end
                function El:Colorpicker(cd)
                    Section:_ColorInRow(cd, r, true)
                    return self
                end
                return El
            end

            -- ─ Dropdown ──────────────────────────────────────────────────────
            function Section:Dropdown(d)
                local flag  = d.Flag
                local items = d.Items or {}
                local def   = d.Default or items[1]
                Library.Flags[flag] = def

                local r = Row(24)
                New("TextLabel",{Parent=r,Size=UDim2.new(0.45,0,1,0),BackgroundTransparency=1,
                    Text=d.Name or flag,TextColor3=C.Text,FontFace=Library.RegFont,TextSize=12,
                    TextXAlignment=Enum.TextXAlignment.Left})

                local Btn = New("TextButton",{Parent=r,Size=UDim2.new(0.55,-4,1,-4),
                    Position=UDim2.new(0.45,2,0,2),BackgroundColor3=C.Panel,
                    Text=tostring(def or "none"),TextColor3=C.Text,FontFace=Library.RegFont,
                    TextSize=11,BorderSizePixel=0,AutoButtonColor=false})
                Corner(5, Btn); Stroke(1,C.Border, Btn)

                local List_ = New("Frame",{Parent=Root,BackgroundColor3=C.Panel,
                    BorderSizePixel=0,Visible=false,ZIndex=200})
                Corner(5, List_); Stroke(1,C.Border, List_)
                List(List_, 0)

                local isOpen = false

                local function Close() isOpen=false; List_.Visible=false end
                local function Open()
                    for _,c in List_:GetChildren() do
                        if c:IsA("TextButton") then c:Destroy() end
                    end
                    for _, item in items do
                        local ib = New("TextButton",{Parent=List_,Size=UDim2.new(1,0,0,22),
                            BackgroundTransparency=1,Text="  "..tostring(item),
                            TextColor3=tostring(item)==tostring(Library.Flags[flag]) and C.Accent or C.Text,
                            FontFace=Library.RegFont,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=201})
                        ib.MouseButton1Click:Connect(function()
                            Library.Flags[flag] = item; Btn.Text = tostring(item)
                            if d.Callback then pcall(d.Callback) end; Close()
                        end)
                    end
                    local ap = Btn.AbsolutePosition; local as = Btn.AbsoluteSize
                    List_.Position = UDim2.fromOffset(ap.X, ap.Y + as.Y + 2)
                    List_.Size     = UDim2.fromOffset(as.X, #items * 22)
                    List_.Visible  = true; isOpen = true
                end

                Btn.MouseButton1Click:Connect(function() if isOpen then Close() else Open() end end)
                UserInputService.InputBegan:Connect(function(i)
                    if i.UserInputType ~= Enum.UserInputType.MouseButton1 or not isOpen then return end
                    local m=UserInputService:GetMouseLocation(); local p=List_.AbsolutePosition; local s=List_.AbsoluteSize
                    if not(m.X>=p.X and m.X<=p.X+s.X and m.Y>=p.Y and m.Y<=p.Y+s.Y) then Close() end
                end)

                return {}
            end

            -- ─ Slider ────────────────────────────────────────────────────────
            function Section:Slider(d)
                local flag = d.Flag
                local min_ = d.Min or 0; local max_ = d.Max or 100
                local def  = d.Default or min_
                local suf  = d.Suffix or ""; local dec = d.Decimals or 1
                Library.Flags[flag] = def

                local r = Row(36)

                New("TextLabel",{Parent=r,Size=UDim2.new(0.6,0,0,18),BackgroundTransparency=1,
                    Text=d.Name or flag,TextColor3=C.Text,FontFace=Library.RegFont,TextSize=12,
                    TextXAlignment=Enum.TextXAlignment.Left})

                local VLabel = New("TextLabel",{Parent=r,Size=UDim2.new(0.4,0,0,18),
                    BackgroundTransparency=1,TextColor3=C.Dim,FontFace=Library.RegFont,TextSize=11,
                    TextXAlignment=Enum.TextXAlignment.Right,Text=tostring(def)..suf})

                local Trk = New("Frame",{Parent=r,Size=UDim2.new(1,0,0,6),
                    Position=UDim2.fromOffset(0,22),BackgroundColor3=C.Off,BorderSizePixel=0})
                Corner(20, Trk)
                local Fill = New("Frame",{Parent=Trk,Size=UDim2.new(0,0,1,0),
                    BackgroundColor3=C.Accent,BorderSizePixel=0})
                Corner(20, Fill)

                local function Snap(v)
                    v = math.clamp(v, min_, max_)
                    if dec < 1 then
                        local f = 1/dec
                        v = math.floor(v*f+0.5)/f
                    else
                        v = math.floor(v+0.5)
                    end
                    return v
                end

                local function Set(v)
                    v = Snap(v)
                    Library.Flags[flag] = v
                    Fill.Size = UDim2.new((v-min_)/(max_-min_),0,1,0)
                    VLabel.Text = tostring(v)..suf
                    if d.Callback then pcall(d.Callback) end
                end

                local slDrag = false
                local Hitter = New("TextButton",{Parent=r,Size=UDim2.new(1,0,0,20),
                    Position=UDim2.fromOffset(0,16),BackgroundTransparency=1,Text=""})
                Hitter.MouseButton1Down:Connect(function()
                    slDrag=true
                    local m=UserInputService:GetMouseLocation()
                    Set(min_+((m.X-Trk.AbsolutePosition.X)/Trk.AbsoluteSize.X)*(max_-min_))
                end)
                UserInputService.InputChanged:Connect(function(i)
                    if slDrag and i.UserInputType==Enum.UserInputType.MouseMovement then
                        local m=UserInputService:GetMouseLocation()
                        Set(min_+((m.X-Trk.AbsolutePosition.X)/Trk.AbsoluteSize.X)*(max_-min_))
                    end
                end)
                UserInputService.InputEnded:Connect(function(i)
                    if i.UserInputType==Enum.UserInputType.MouseButton1 then slDrag=false end
                end)
                Set(def)
                return {}
            end

            -- ─ Label ─────────────────────────────────────────────────────────
            function Section:Label(text)
                local r = Row(20)
                New("TextLabel",{Parent=r,Size=UDim2.new(1,-24,1,0),BackgroundTransparency=1,
                    Text=tostring(text),TextColor3=C.Dim,FontFace=Library.RegFont,TextSize=11,
                    TextXAlignment=Enum.TextXAlignment.Left})
                local El = {_row = r}
                function El:Colorpicker(cd)
                    Section:_ColorInRow(cd, r, false)
                    return self
                end
                return El
            end

            -- ─ Button ────────────────────────────────────────────────────────
            function Section:Button(d)
                local r = Row(26)
                local b = New("TextButton",{Parent=r,Size=UDim2.new(1,0,1,-4),Position=UDim2.fromOffset(0,2),
                    BackgroundColor3=C.Panel,Text=d.Name or "Button",TextColor3=C.Text,
                    FontFace=Library.RegFont,TextSize=12,BorderSizePixel=0,AutoButtonColor=false})
                Corner(5,b); Stroke(1,C.Border,b)
                b.MouseButton1Click:Connect(function()
                    if d.Callback then pcall(d.Callback) end
                    Tw(b,0.08,{BackgroundColor3=C.Accent})
                    task.delay(0.15,function() Tw(b,0.1,{BackgroundColor3=C.Panel}) end)
                end)
                return {}
            end

            -- ─ Public Keybind row ────────────────────────────────────────────
            function Section:Keybind(d)
                local r = Row(24)
                New("TextLabel",{Parent=r,Size=UDim2.new(0.6,0,1,0),BackgroundTransparency=1,
                    Text=d.Name or d.Flag,TextColor3=C.Text,FontFace=Library.RegFont,TextSize=12,
                    TextXAlignment=Enum.TextXAlignment.Left})
                Section:_KeybindInRow(d, r, false)
                return {}
            end

            -- ─ Internal: keybind widget ──────────────────────────────────────
            function Section:_KeybindInRow(d, parentRow, inline)
                local flag = d.Flag; local mode = d.Mode
                if mode == "Toggle" then
                    Library.Flags[flag] = {Active = false}
                else
                    Library.Flags[flag] = {Active = false}
                end

                local xOff = inline and -82 or -4
                local KBtn = New("TextButton",{
                    Parent=parentRow,
                    Size=UDim2.fromOffset(52,16),
                    Position=UDim2.new(1,xOff-52,0.5,0),
                    AnchorPoint=Vector2.new(0,0.5),
                    BackgroundColor3=C.Panel,Text="None",TextColor3=C.Dim,
                    FontFace=Library.RegFont,TextSize=10,BorderSizePixel=0})
                Corner(4,KBtn); Stroke(1,C.Border,KBtn)

                local binding = false; local boundKey = nil

                KBtn.MouseButton1Click:Connect(function()
                    binding=true; KBtn.Text="..."; KBtn.TextColor3=C.Accent
                end)

                UserInputService.InputBegan:Connect(function(i, gpe)
                    if binding then
                        if i.UserInputType == Enum.UserInputType.Keyboard then
                            boundKey = i.KeyCode
                            KBtn.Text = tostring(i.KeyCode):gsub("Enum%.KeyCode%.","")
                            KBtn.TextColor3 = C.Text; binding = false
                        end
                        return
                    end
                    if gpe then return end
                    if boundKey and i.KeyCode == boundKey then
                        if mode == "Toggle" then
                            Library.Flags[flag].Active = not Library.Flags[flag].Active
                        else
                            Library.Flags[flag].Active = true
                        end
                    end
                end)

                UserInputService.InputEnded:Connect(function(i)
                    if boundKey and i.KeyCode == boundKey and mode ~= "Toggle" then
                        Library.Flags[flag].Active = false
                    end
                end)
            end

            -- ─ Internal: colorpicker swatch ──────────────────────────────────
            function Section:_ColorInRow(d, parentRow, inline)
                local flag = d.Flag
                local def  = d.Default or Color3.new(1,1,1)
                Library.Flags[flag] = def

                local xOff = inline and -34 or -4

                local Swatch = New("TextButton",{
                    Parent=parentRow,
                    Size=UDim2.fromOffset(18,13),
                    Position=UDim2.new(1,xOff-18,0.5,0),
                    AnchorPoint=Vector2.new(0,0.5),
                    BackgroundColor3=def,Text="",BorderSizePixel=0})
                Corner(3,Swatch); Stroke(1,C.Border,Swatch)

                -- Picker popup
                local Picker = New("Frame",{Parent=Root,Size=UDim2.fromOffset(180,168),
                    BackgroundColor3=C.Panel,BorderSizePixel=0,Visible=false,ZIndex=300})
                Corner(7,Picker); Stroke(1,C.Border,Picker)

                local h0,s0,v0 = Color3.toHSV(def)

                local function MkSl(label, yp)
                    New("TextLabel",{Parent=Picker,Size=UDim2.fromOffset(26,14),
                        Position=UDim2.fromOffset(6,yp),BackgroundTransparency=1,Text=label,
                        TextColor3=C.Dim,FontFace=Library.RegFont,TextSize=10,ZIndex=301,
                        TextXAlignment=Enum.TextXAlignment.Right})
                    local trk = New("Frame",{Parent=Picker,Size=UDim2.fromOffset(136,6),
                        Position=UDim2.fromOffset(34,yp+4),BackgroundColor3=C.Off,BorderSizePixel=0,ZIndex=301})
                    Corner(20,trk)
                    local fil = New("Frame",{Parent=trk,Size=UDim2.new(0,0,1,0),
                        BackgroundColor3=C.Accent,BorderSizePixel=0,ZIndex=302})
                    Corner(20,fil)
                    return trk, fil
                end

                local HT,HF = MkSl("H", 10)
                local ST,SF = MkSl("S", 32)
                local VT,VF = MkSl("V", 54)

                local Preview = New("Frame",{Parent=Picker,Size=UDim2.fromOffset(160,28),
                    Position=UDim2.fromOffset(10,74),BackgroundColor3=def,BorderSizePixel=0,ZIndex=301})
                Corner(5,Preview)

                local function RGBLabel(txt, xp)
                    local l=New("TextLabel",{Parent=Picker,Size=UDim2.fromOffset(50,18),
                        Position=UDim2.fromOffset(xp,112),BackgroundColor3=C.Card,
                        Text=txt,TextColor3=C.Text,FontFace=Library.RegFont,TextSize=10,ZIndex=301,
                        BorderSizePixel=0})
                    Corner(4,l); return l
                end
                local RL=RGBLabel("R:255",8); local GL=RGBLabel("G:255",62); local BL=RGBLabel("B:255",116)

                -- close label
                local CloseP = New("TextButton",{Parent=Picker,Size=UDim2.fromOffset(160,20),
                    Position=UDim2.fromOffset(10,140),BackgroundColor3=C.Bg,Text="Close",
                    TextColor3=C.Dim,FontFace=Library.RegFont,TextSize=10,BorderSizePixel=0,ZIndex=301})
                Corner(4,CloseP)

                local function UpdateColor()
                    local col = Color3.fromHSV(h0,s0,v0)
                    Library.Flags[flag] = col
                    Swatch.BackgroundColor3 = col; Preview.BackgroundColor3 = col
                    HF.Size=UDim2.new(h0,0,1,0); SF.Size=UDim2.new(s0,0,1,0); VF.Size=UDim2.new(v0,0,1,0)
                    RL.Text="R:"..math.floor(col.R*255)
                    GL.Text="G:"..math.floor(col.G*255)
                    BL.Text="B:"..math.floor(col.B*255)
                    if d.Callback then pcall(d.Callback) end
                end

                local function SliderDrag(trk, setter)
                    local dr=false
                    trk.InputBegan:Connect(function(i)
                        if i.UserInputType==Enum.UserInputType.MouseButton1 then dr=true end
                    end)
                    UserInputService.InputChanged:Connect(function(i)
                        if dr and i.UserInputType==Enum.UserInputType.MouseMovement then
                            local r=math.clamp((UserInputService:GetMouseLocation().X-trk.AbsolutePosition.X)/trk.AbsoluteSize.X,0,1)
                            setter(r); UpdateColor()
                        end
                    end)
                    UserInputService.InputEnded:Connect(function(i)
                        if i.UserInputType==Enum.UserInputType.MouseButton1 then dr=false end
                    end)
                end
                SliderDrag(HT,function(r) h0=r end)
                SliderDrag(ST,function(r) s0=r end)
                SliderDrag(VT,function(r) v0=r end)
                UpdateColor()

                local pOpen = false
                local function ClosePicker() pOpen=false; Picker.Visible=false end

                Swatch.MouseButton1Click:Connect(function()
                    pOpen = not pOpen
                    if pOpen then
                        local ap=Swatch.AbsolutePosition
                        Picker.Position=UDim2.fromOffset(math.clamp(ap.X-80,4,1200),ap.Y+22)
                        Picker.Visible=true
                    else ClosePicker() end
                end)

                CloseP.MouseButton1Click:Connect(ClosePicker)

                UserInputService.InputBegan:Connect(function(i)
                    if i.UserInputType~=Enum.UserInputType.MouseButton1 or not pOpen then return end
                    local m=UserInputService:GetMouseLocation()
                    local function inside(fr)
                        local p=fr.AbsolutePosition; local s=fr.AbsoluteSize
                        return m.X>=p.X and m.X<=p.X+s.X and m.Y>=p.Y and m.Y<=p.Y+s.Y
                    end
                    if not inside(Picker) and not inside(Swatch) then ClosePicker() end
                end)
            end

            return Section
        end -- Section

        return Tab
    end -- Tab

    Menu.Window = Window
    return Menu
end

-- ── Library:CreateSettings ────────────────────────────────────────────────────
function Library:CreateSettings(menu)
    local SettingsTab = menu.Window:Tab({Name = "Settings"})
    local sec = SettingsTab:Section({Name = "Config", Side = 1})

    sec:Button({Name = "Save Config", Callback = function()
        local ok, data = pcall(function()
            return game:GetService("HttpService"):JSONEncode(Library.Flags)
        end)
        if ok then
            pcall(writefile, Library.Folders.Configs.."/config.json", data)
        end
    end})

    sec:Button({Name = "Load Config", Callback = function()
        pcall(function()
            local raw = readfile(Library.Folders.Configs.."/config.json")
            local data = game:GetService("HttpService"):JSONDecode(raw)
            for k, v in data do
                Library.Flags[k] = v
            end
        end)
    end})

    return SettingsTab
end

return Library
