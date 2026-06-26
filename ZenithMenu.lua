--[[
    ZenithMenu  ·  Modern UI Library
    Toggle: RightShift
]]

local Library   = {}
Library.Flags   = {}
Library.Folders = {
    [1] = "zenith", [2] = "zenith/configs",
    [3] = "zenith/assets", [4] = "zenith/icons",
    Assets  = "zenith/assets",
    Configs = "zenith/configs",
    Icons   = "zenith/icons",
}
Library.BoldFont   = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
Library.RegFont    = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular)
Library.TargetBelt = { SetVisible = function() end }
Library.TargetInfo = { SetVisible = function() end }

-- ── Services ─────────────────────────────────────────────────────────────────
local UIS = cloneref(game:GetService("UserInputService"))
local TS  = cloneref(game:GetService("TweenService"))

-- ── Palette ──────────────────────────────────────────────────────────────────
local C = {
    Bg       = Color3.fromRGB(10,  10,  14),
    Panel    = Color3.fromRGB(16,  16,  22),
    Card     = Color3.fromRGB(20,  20,  30),
    Elevated = Color3.fromRGB(26,  26,  38),
    Accent   = Color3.fromRGB(110, 130, 255),
    AccentLo = Color3.fromRGB(70,  90,  200),
    Border   = Color3.fromRGB(40,  40,  60),
    Text     = Color3.fromRGB(225, 225, 235),
    Dim      = Color3.fromRGB(120, 120, 145),
    Off      = Color3.fromRGB(35,  35,  52),
}

-- ── Helpers ───────────────────────────────────────────────────────────────────
local function N(class, props, parent)
    local i = Instance.new(class)
    if parent then i.Parent = parent end
    for k, v in props do i[k] = v end
    return i
end
local function Corner(r, p)
    return N("UICorner", {CornerRadius = UDim.new(0, r)}, p)
end
local function Stroke(t, col, p)
    return N("UIStroke", {Thickness = t, Color = col or C.Border}, p)
end
local function Pad(l, r, t, b, p)
    return N("UIPadding", {
        PaddingLeft = UDim.new(0,l), PaddingRight  = UDim.new(0,r),
        PaddingTop  = UDim.new(0,t), PaddingBottom = UDim.new(0,b),
    }, p)
end
local function List(p, gap)
    return N("UIListLayout", {
        SortOrder     = Enum.SortOrder.LayoutOrder,
        Padding       = UDim.new(0, gap or 0),
        FillDirection = Enum.FillDirection.Vertical,
    }, p)
end
local function Tw(obj, t, props, style)
    TS:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props):Play()
end
local function Shadow(parent, size)
    size = size or 8
    return N("ImageLabel", {
        Parent = parent, BackgroundTransparency = 1,
        Size   = UDim2.new(1, size*2, 1, size*2),
        Position = UDim2.fromOffset(-size, -size),
        Image  = "rbxassetid://6014261993",
        ImageColor3 = Color3.new(0,0,0),
        ImageTransparency = 0.6,
        ScaleType   = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49,49,450,450),
        ZIndex      = parent.ZIndex - 1,
    })
end

-- ── Root GUI ─────────────────────────────────────────────────────────────────
local Root = N("ScreenGui", {
    Name = "ZenithUI", IgnoreGuiInset = true,
    ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Global,
}, cloneref(gethui()))

-- ── Notifications ────────────────────────────────────────────────────────────
local NotifHolder = N("Frame", {
    Parent = Root,
    Size   = UDim2.fromOffset(280, 0),
    Position = UDim2.new(1,-292, 1,-10),
    AnchorPoint = Vector2.new(0,1),
    BackgroundTransparency = 1,
    ZIndex = 9000, AutomaticSize = Enum.AutomaticSize.Y,
})
List(NotifHolder, 6)

function Library.Notify(title, msg, dur)
    dur = dur or 3
    local nf = N("Frame", {
        Parent = NotifHolder,
        Size   = UDim2.fromOffset(280, 60),
        BackgroundColor3 = C.Card,
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 9001,
    })
    Corner(8, nf); Stroke(1, C.Border, nf)
    N("Frame",{Parent=nf,Size=UDim2.fromOffset(3,44),Position=UDim2.fromOffset(0,8),
        BackgroundColor3=C.Accent,BorderSizePixel=0,ZIndex=9002})
    N("TextLabel",{Parent=nf,Size=UDim2.new(1,-14,0,20),Position=UDim2.fromOffset(12,7),
        BackgroundTransparency=1,Text=title,TextColor3=C.Text,
        FontFace=Library.BoldFont,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=9002})
    N("TextLabel",{Parent=nf,Size=UDim2.new(1,-14,0,22),Position=UDim2.fromOffset(12,30),
        BackgroundTransparency=1,Text=msg or "",TextColor3=C.Dim,
        FontFace=Library.RegFont,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,
        TextWrapped=true,ZIndex=9002})

    Tw(nf, 0.25, {BackgroundTransparency = 0})
    task.delay(dur, function()
        Tw(nf, 0.2, {BackgroundTransparency = 1})
        task.delay(0.22, function() nf:Destroy() end)
    end)
end

-- ══════════════════════════════════════════════════════════════════════════════
-- Library:Create
-- ══════════════════════════════════════════════════════════════════════════════
function Library:Create(data)
    local Menu = {}
    local W, H, SIDE = 760, 490, 132

    -- ── Window frame ─────────────────────────────────────────────────────────
    local Win = N("Frame", {
        Parent = Root,
        Size   = UDim2.fromOffset(W, H),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = C.Bg,
        BorderSizePixel = 0, ZIndex = 10,
    })
    Corner(12, Win)
    Stroke(1, C.Border, Win)
    Shadow(Win, 22)

    local Clip = N("Frame", {
        Parent = Win, Size = UDim2.new(1,0,1,0),
        BackgroundTransparency = 1,
        ClipsDescendants = true, ZIndex = 10,
    })
    Corner(12, Clip)

    -- Open animation
    Win.Size = UDim2.fromOffset(W * 0.92, H * 0.92)
    Win.BackgroundTransparency = 0.25
    Tw(Win, 0.28, {Size = UDim2.fromOffset(W,H), BackgroundTransparency = 0})

    -- ── Title bar ─────────────────────────────────────────────────────────────
    local TH = 44
    local TBar = N("Frame", {
        Parent = Clip, Size = UDim2.new(1,0,0,TH),
        BackgroundColor3 = C.Panel, BorderSizePixel = 0, ZIndex = 11,
    })

    -- Top accent gradient bar
    local AccBar = N("Frame", {
        Parent = TBar, Size = UDim2.new(1,0,0,2),
        BackgroundColor3 = C.Accent, BorderSizePixel = 0, ZIndex = 12,
    })
    N("UIGradient", {
        Parent = AccBar,
        Color  = ColorSequence.new({
            ColorSequenceKeypoint.new(0,   Color3.fromRGB(70, 90, 220)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(150,170,255)),
            ColorSequenceKeypoint.new(1,   Color3.fromRGB(70, 90, 220)),
        }),
    })

    -- Traffic-light dots
    for i, col in {Color3.fromRGB(255,95,86), Color3.fromRGB(255,189,46), Color3.fromRGB(39,201,63)} do
        local d = N("Frame", {Parent=TBar,Size=UDim2.fromOffset(11,11),
            Position=UDim2.fromOffset(12+(i-1)*16,(TH-11)/2),
            BackgroundColor3=col,BorderSizePixel=0,ZIndex=12})
        Corner(20,d)
    end

    N("TextLabel", {
        Parent = TBar, Size = UDim2.new(1,-130,1,0),
        Position = UDim2.fromOffset(68,0),
        BackgroundTransparency = 1,
        Text = string.format("%s  ·  %s  [%s]",
            data.Name or "Menu", data.GameName or "", data.Version or "1.0"),
        TextColor3 = C.Text, FontFace = Library.BoldFont,
        TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12,
    })

    local HintF = N("Frame", {
        Parent = TBar, Size = UDim2.fromOffset(68,22),
        Position = UDim2.new(1,-76,0.5,0), AnchorPoint = Vector2.new(0,0.5),
        BackgroundColor3 = C.Elevated, BorderSizePixel = 0, ZIndex = 12,
    })
    Corner(6,HintF); Stroke(1,C.Border,HintF)
    N("TextLabel",{Parent=HintF,Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,
        Text="RShift",TextColor3=C.Dim,FontFace=Library.RegFont,TextSize=10,ZIndex=13})

    -- ── Drag ─────────────────────────────────────────────────────────────────
    local drag, dStart, dPos = false
    TBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            drag=true; dStart=i.Position; dPos=Win.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
            local d = i.Position - dStart
            Win.Position = UDim2.new(dPos.X.Scale, dPos.X.Offset+d.X,
                                     dPos.Y.Scale, dPos.Y.Offset+d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag=false end
    end)

    -- Toggle with RightShift
    UIS.InputBegan:Connect(function(i, gpe)
        if gpe then return end
        if i.KeyCode == Enum.KeyCode.RightShift then
            local show = not Win.Visible
            Win.Visible = show
            if show then
                Win.Size = UDim2.fromOffset(W*0.92, H*0.92)
                Win.BackgroundTransparency = 0.25
                Tw(Win,0.25,{Size=UDim2.fromOffset(W,H),BackgroundTransparency=0})
            end
        end
    end)

    -- Sidebar / content divider
    N("Frame",{Parent=Clip,Size=UDim2.new(0,1,1,-TH),
        Position=UDim2.new(0,SIDE,0,TH),BackgroundColor3=C.Border,
        BorderSizePixel=0,ZIndex=11})

    -- ── Sidebar ───────────────────────────────────────────────────────────────
    local Sidebar = N("ScrollingFrame",{
        Parent=Clip,Size=UDim2.new(0,SIDE,1,-TH),
        Position=UDim2.fromOffset(0,TH),
        BackgroundColor3=C.Panel,BorderSizePixel=0,
        ScrollBarThickness=0,
        CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,
        ZIndex=11,
    })
    List(Sidebar,2); Pad(6,6,8,8,Sidebar)

    -- ── Content host ─────────────────────────────────────────────────────────
    local CHost = N("Frame",{
        Parent=Clip,Size=UDim2.new(1,-SIDE,1,-TH),
        Position=UDim2.new(0,SIDE,0,TH),
        BackgroundTransparency=1,ZIndex=11,
    })

    local pages, btns, active = {}, {}, nil

    local function SelectTab(name)
        if active == name then return end
        active = name
        for n,pg in pages do
            pg.Visible = (n==name)
        end
        for n,b in btns do
            if n==name then
                Tw(b.bg, 0.16, {BackgroundColor3=C.Accent})
                Tw(b.lbl,0.16, {TextColor3=Color3.new(1,1,1)})
                b.dot.BackgroundTransparency = 0
            else
                Tw(b.bg, 0.16, {BackgroundColor3=C.Elevated})
                Tw(b.lbl,0.16, {TextColor3=C.Dim})
                b.dot.BackgroundTransparency = 1
            end
        end
    end

    -- ══════════════════════════════════════════════════════════════════════════
    -- Window:Tab
    -- ══════════════════════════════════════════════════════════════════════════
    local Window = {}

    function Window:Tab(d)
        local name = d.Name

        local BtnF = N("Frame",{Parent=Sidebar,Size=UDim2.new(1,0,0,30),
            BackgroundColor3=C.Elevated,BorderSizePixel=0,ZIndex=12})
        Corner(7,BtnF)

        local Dot = N("Frame",{Parent=BtnF,Size=UDim2.fromOffset(3,16),
            Position=UDim2.fromOffset(0,7),
            BackgroundColor3=Color3.new(1,1,1),
            BackgroundTransparency=1,BorderSizePixel=0,ZIndex=13})
        Corner(4,Dot)

        local Lbl = N("TextLabel",{Parent=BtnF,Size=UDim2.new(1,-8,1,0),
            Position=UDim2.fromOffset(10,0),BackgroundTransparency=1,
            Text=name,TextColor3=C.Dim,FontFace=Library.RegFont,
            TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=13})

        local CA = N("TextButton",{Parent=BtnF,Size=UDim2.new(1,0,1,0),
            BackgroundTransparency=1,Text="",ZIndex=14})

        btns[name] = {bg=BtnF, lbl=Lbl, dot=Dot}
        CA.MouseButton1Click:Connect(function() SelectTab(name) end)
        CA.MouseEnter:Connect(function()
            if active~=name then Tw(BtnF,0.1,{BackgroundColor3=C.Card}) end
        end)
        CA.MouseLeave:Connect(function()
            if active~=name then Tw(BtnF,0.1,{BackgroundColor3=C.Elevated}) end
        end)

        local Page = N("Frame",{Parent=CHost,Size=UDim2.new(1,0,1,0),
            BackgroundTransparency=1,Visible=false,ZIndex=12})
        pages[name] = Page

        local function MkCol(xSc, xOff)
            local sf = N("ScrollingFrame",{
                Parent=Page,Size=UDim2.new(0.5,-5,1,-10),
                Position=UDim2.new(xSc,xOff,0,5),
                BackgroundTransparency=1,BorderSizePixel=0,
                ScrollBarThickness=2,ScrollBarImageColor3=C.Accent,
                CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,
                ZIndex=13,
            })
            List(sf,6); Pad(4,4,0,4,sf)
            return sf
        end
        local Col1 = MkCol(0, 4)
        local Col2 = MkCol(0.5, 2)

        if not active then SelectTab(name) end

        -- ════════════════════════════════════════════════════════════════════
        -- Tab:Section
        -- ════════════════════════════════════════════════════════════════════
        local Tab = {}

        function Tab:Section(sd)
            local col = sd.Side==2 and Col2 or Col1

            local SecF = N("Frame",{Parent=col,Size=UDim2.new(1,0,0,0),
                AutomaticSize=Enum.AutomaticSize.Y,
                BackgroundColor3=C.Card,BorderSizePixel=0,ZIndex=14})
            Corner(8,SecF); Stroke(1,C.Border,SecF)

            -- Header
            local SH = N("Frame",{Parent=SecF,Size=UDim2.new(1,0,0,28),
                BackgroundColor3=C.Elevated,BorderSizePixel=0,ZIndex=15})
            Corner(8,SH)
            N("Frame",{Parent=SH,Size=UDim2.new(1,0,0,10),
                Position=UDim2.new(0,0,1,-10),
                BackgroundColor3=C.Elevated,BorderSizePixel=0,ZIndex=15})

            N("Frame",{Parent=SH,Size=UDim2.fromOffset(3,14),
                Position=UDim2.fromOffset(10,7),
                BackgroundColor3=C.Accent,BorderSizePixel=0,ZIndex=16})

            N("TextLabel",{Parent=SH,Size=UDim2.new(1,-22,1,0),
                Position=UDim2.fromOffset(20,0),BackgroundTransparency=1,
                Text=sd.Name or "",TextColor3=C.Text,
                FontFace=Library.BoldFont,TextSize=11,
                TextXAlignment=Enum.TextXAlignment.Left,ZIndex=16})

            local Body = N("Frame",{Parent=SecF,Size=UDim2.new(1,0,0,0),
                Position=UDim2.fromOffset(0,28),AutomaticSize=Enum.AutomaticSize.Y,
                BackgroundTransparency=1,ZIndex=15})
            List(Body,1); Pad(8,8,4,6,Body)

            -- ──────────────────────────────────────────────────────────────
            local Section = {}

            local function Row(h)
                return N("Frame",{Parent=Body,Size=UDim2.new(1,0,0,h or 26),
                    BackgroundTransparency=1,ZIndex=16})
            end

            -- ── Internal: Colorpicker ──────────────────────────────────────
            function Section:_ColorInRow(cd, parentRow, isInline)
                local flag = cd.Flag
                local def  = cd.Default or Color3.new(1,1,1)
                Library.Flags[flag] = def

                local xR = isInline and -36 or -4

                local SW = N("TextButton",{Parent=parentRow,
                    Size=UDim2.fromOffset(20,14),
                    Position=UDim2.new(1,xR-20,0.5,0),
                    AnchorPoint=Vector2.new(0,0.5),
                    BackgroundColor3=def,Text="",BorderSizePixel=0,ZIndex=17})
                Corner(4,SW); Stroke(1,C.Border,SW)

                local h0,s0,v0 = Color3.toHSV(def)

                local Pick = N("Frame",{Parent=Root,
                    Size=UDim2.fromOffset(196,180),
                    BackgroundColor3=C.Panel,BorderSizePixel=0,
                    Visible=false,ZIndex=700})
                Corner(8,Pick); Stroke(1,C.Border,Pick); Shadow(Pick,8)

                -- Header
                N("Frame",{Parent=Pick,Size=UDim2.new(1,0,0,26),
                    BackgroundColor3=C.Elevated,BorderSizePixel=0,ZIndex=701})
                N("TextLabel",{Parent=Pick,Size=UDim2.new(1,0,0,26),
                    BackgroundTransparency=1,Text="Color Picker",
                    TextColor3=C.Text,FontFace=Library.BoldFont,TextSize=11,ZIndex=702})

                local function MkSl(lbl, yp)
                    N("TextLabel",{Parent=Pick,Size=UDim2.fromOffset(22,14),
                        Position=UDim2.fromOffset(8,yp),BackgroundTransparency=1,
                        Text=lbl,TextColor3=C.Dim,FontFace=Library.RegFont,
                        TextSize=10,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=702})
                    local trk=N("Frame",{Parent=Pick,Size=UDim2.fromOffset(144,6),
                        Position=UDim2.fromOffset(34,yp+4),
                        BackgroundColor3=C.Off,BorderSizePixel=0,ZIndex=702})
                    Corner(20,trk)
                    local fil=N("Frame",{Parent=trk,Size=UDim2.new(0,0,1,0),
                        BackgroundColor3=C.Accent,BorderSizePixel=0,ZIndex=703})
                    Corner(20,fil)
                    return trk,fil
                end
                local HT,HF=MkSl("H",34)
                local ST,SF=MkSl("S",54)
                local VT,VF=MkSl("V",74)

                local Prev=N("Frame",{Parent=Pick,Size=UDim2.fromOffset(172,26),
                    Position=UDim2.fromOffset(12,94),
                    BackgroundColor3=def,BorderSizePixel=0,ZIndex=702})
                Corner(6,Prev)

                local function RGBLbl(txt,x)
                    local l=N("TextLabel",{Parent=Pick,Size=UDim2.fromOffset(54,18),
                        Position=UDim2.fromOffset(x,130),BackgroundColor3=C.Elevated,
                        Text=txt,TextColor3=C.Text,FontFace=Library.RegFont,
                        TextSize=10,BorderSizePixel=0,ZIndex=702})
                    Corner(4,l); return l
                end
                local RL=RGBLbl("R:255",8)
                local GL=RGBLbl("G:255",70)
                local BL=RGBLbl("B:255",132)

                local CloseB=N("TextButton",{Parent=Pick,
                    Size=UDim2.fromOffset(172,20),Position=UDim2.fromOffset(12,154),
                    BackgroundColor3=C.Elevated,Text="Close",
                    TextColor3=C.Dim,FontFace=Library.RegFont,
                    TextSize=10,BorderSizePixel=0,ZIndex=702})
                Corner(5,CloseB)

                local function UpdCol()
                    local col=Color3.fromHSV(h0,s0,v0)
                    Library.Flags[flag]=col
                    SW.BackgroundColor3=col; Prev.BackgroundColor3=col
                    HF.Size=UDim2.new(h0,0,1,0)
                    SF.Size=UDim2.new(s0,0,1,0)
                    VF.Size=UDim2.new(v0,0,1,0)
                    RL.Text="R:"..math.floor(col.R*255)
                    GL.Text="G:"..math.floor(col.G*255)
                    BL.Text="B:"..math.floor(col.B*255)
                    if cd.Callback then pcall(cd.Callback) end
                end

                local function MkDrag(trk, setter)
                    local dr=false
                    trk.InputBegan:Connect(function(i)
                        if i.UserInputType==Enum.UserInputType.MouseButton1 then dr=true end
                    end)
                    UIS.InputChanged:Connect(function(i)
                        if dr and i.UserInputType==Enum.UserInputType.MouseMovement then
                            local r=math.clamp((UIS:GetMouseLocation().X-trk.AbsolutePosition.X)/trk.AbsoluteSize.X,0,1)
                            setter(r); UpdCol()
                        end
                    end)
                    UIS.InputEnded:Connect(function(i)
                        if i.UserInputType==Enum.UserInputType.MouseButton1 then dr=false end
                    end)
                end
                MkDrag(HT,function(r)h0=r end)
                MkDrag(ST,function(r)s0=r end)
                MkDrag(VT,function(r)v0=r end)
                UpdCol()

                local pOpen=false
                local function ClosePick()
                    pOpen=false
                    Tw(Pick,0.15,{Size=UDim2.fromOffset(196,0)})
                    task.delay(0.16,function()
                        Pick.Visible=false
                        Pick.Size=UDim2.fromOffset(196,180)
                    end)
                end

                SW.MouseButton1Click:Connect(function()
                    pOpen=not pOpen
                    if pOpen then
                        local ap=SW.AbsolutePosition
                        Pick.Size=UDim2.fromOffset(196,0)
                        Pick.Position=UDim2.fromOffset(math.clamp(ap.X-90,4,1200),ap.Y+22)
                        Pick.Visible=true
                        Tw(Pick,0.2,{Size=UDim2.fromOffset(196,180)})
                    else ClosePick() end
                end)
                CloseB.MouseButton1Click:Connect(ClosePick)

                UIS.InputBegan:Connect(function(i)
                    if i.UserInputType~=Enum.UserInputType.MouseButton1 or not pOpen then return end
                    local m=UIS:GetMouseLocation()
                    local function inside(f)
                        local p=f.AbsolutePosition; local s=f.AbsoluteSize
                        return m.X>=p.X and m.X<=p.X+s.X and m.Y>=p.Y and m.Y<=p.Y+s.Y
                    end
                    if not inside(Pick) and not inside(SW) then ClosePick() end
                end)
            end

            -- ── Internal: Keybind ──────────────────────────────────────────
            function Section:_KeybindInRow(kd, parentRow, isInline)
                local flag=kd.Flag; local mode=kd.Mode
                Library.Flags[flag]={Active=false}

                local xOff = isInline and -92 or -4

                local KB=N("TextButton",{Parent=parentRow,
                    Size=UDim2.fromOffset(56,16),
                    Position=UDim2.new(1,xOff-56,0.5,0),
                    AnchorPoint=Vector2.new(0,0.5),
                    BackgroundColor3=C.Elevated,Text="None",
                    TextColor3=C.Dim,FontFace=Library.RegFont,
                    TextSize=10,BorderSizePixel=0,ZIndex=17})
                Corner(4,KB); Stroke(1,C.Border,KB)

                local binding=false; local bound=nil

                KB.MouseButton1Click:Connect(function()
                    binding=true; KB.Text="..."; KB.TextColor3=C.Accent
                    Tw(KB,0.1,{BackgroundColor3=C.AccentLo})
                end)
                UIS.InputBegan:Connect(function(i,gpe)
                    if binding then
                        if i.UserInputType==Enum.UserInputType.Keyboard then
                            bound=i.KeyCode
                            KB.Text=tostring(i.KeyCode):gsub("Enum%.KeyCode%.","")
                            KB.TextColor3=C.Text; binding=false
                            Tw(KB,0.1,{BackgroundColor3=C.Elevated})
                        end
                        return
                    end
                    if gpe then return end
                    if bound and i.KeyCode==bound then
                        if mode=="Toggle" then
                            Library.Flags[flag].Active=not Library.Flags[flag].Active
                        else
                            Library.Flags[flag].Active=true
                        end
                    end
                end)
                UIS.InputEnded:Connect(function(i)
                    if bound and i.KeyCode==bound and mode~="Toggle" then
                        Library.Flags[flag].Active=false
                    end
                end)
            end

            -- ── Toggle ────────────────────────────────────────────────────
            function Section:Toggle(d)
                local flag=d.Flag; local def=d.Default
                if def==nil then def=false end
                Library.Flags[flag]=def

                local r=Row(26)

                N("TextLabel",{Parent=r,Size=UDim2.new(1,-40,1,0),
                    BackgroundTransparency=1,Text=d.Name or flag,
                    TextColor3=C.Text,FontFace=Library.RegFont,TextSize=12,
                    TextXAlignment=Enum.TextXAlignment.Left,ZIndex=17})

                local Trk=N("Frame",{Parent=r,
                    Size=UDim2.fromOffset(30,16),
                    Position=UDim2.new(1,-30,0.5,0),AnchorPoint=Vector2.new(0,0.5),
                    BackgroundColor3=C.Off,BorderSizePixel=0,ZIndex=17})
                Corner(20,Trk)

                local Knob=N("Frame",{Parent=Trk,
                    Size=UDim2.fromOffset(12,12),Position=UDim2.fromOffset(2,2),
                    BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=18})
                Corner(20,Knob)

                local function Set(v)
                    Library.Flags[flag]=v
                    Tw(Trk,0.18,{BackgroundColor3=v and C.Accent or C.Off})
                    Tw(Knob,0.18,{Position=v and UDim2.fromOffset(16,2) or UDim2.fromOffset(2,2)})
                    if d.Callback then pcall(d.Callback) end
                end

                local OvBtn=N("TextButton",{Parent=r,Size=UDim2.new(1,0,1,0),
                    BackgroundTransparency=1,Text="",ZIndex=19})
                OvBtn.MouseButton1Click:Connect(function() Set(not Library.Flags[flag]) end)
                Set(def)

                local El={_row=r}
                function El:Keybind(kd) Section:_KeybindInRow(kd,r,true); return self end
                function El:Colorpicker(cd) Section:_ColorInRow(cd,r,true); return self end
                return El
            end

            -- ── Dropdown ──────────────────────────────────────────────────
            function Section:Dropdown(d)
                local flag=d.Flag; local items=d.Items or {}
                local def=d.Default or items[1]
                Library.Flags[flag]=def

                local r=Row(26)

                N("TextLabel",{Parent=r,Size=UDim2.new(0.44,0,1,0),
                    BackgroundTransparency=1,Text=d.Name or flag,
                    TextColor3=C.Text,FontFace=Library.RegFont,TextSize=12,
                    TextXAlignment=Enum.TextXAlignment.Left,ZIndex=17})

                local Btn=N("TextButton",{Parent=r,
                    Size=UDim2.new(0.56,-4,1,-4),Position=UDim2.new(0.44,2,0,2),
                    BackgroundColor3=C.Elevated,Text=tostring(def or ""),
                    TextColor3=C.Text,FontFace=Library.RegFont,TextSize=11,
                    BorderSizePixel=0,AutoButtonColor=false,ZIndex=17})
                Corner(5,Btn); Stroke(1,C.Border,Btn)

                N("TextLabel",{Parent=Btn,Size=UDim2.fromOffset(14,14),
                    Position=UDim2.new(1,-16,0.5,0),AnchorPoint=Vector2.new(0,0.5),
                    BackgroundTransparency=1,Text="▾",TextColor3=C.Dim,
                    FontFace=Library.RegFont,TextSize=12,ZIndex=18})

                local LF=N("Frame",{Parent=Root,BackgroundColor3=C.Panel,
                    BorderSizePixel=0,Visible=false,ZIndex=800})
                Corner(6,LF); Stroke(1,C.Border,LF); Shadow(LF,6)
                List(LF,0)

                local isOpen=false
                local function CloseDD()
                    isOpen=false
                    local cur=LF.AbsoluteSize.X
                    Tw(LF,0.15,{Size=UDim2.fromOffset(cur,0)})
                    task.delay(0.16,function() LF.Visible=false end)
                end

                local function OpenDD()
                    for _,c in LF:GetChildren() do
                        if c:IsA("TextButton") then c:Destroy() end
                    end
                    local IH=22
                    for _, item in items do
                        local active_item = tostring(item)==tostring(Library.Flags[flag])
                        local ib=N("TextButton",{Parent=LF,
                            Size=UDim2.new(1,0,0,IH),
                            BackgroundTransparency=active_item and 0.85 or 1,
                            BackgroundColor3=C.Accent,
                            Text="  "..tostring(item),
                            TextColor3=active_item and C.Accent or C.Text,
                            FontFace=Library.RegFont,TextSize=11,
                            TextXAlignment=Enum.TextXAlignment.Left,ZIndex=801})
                        ib.MouseEnter:Connect(function() Tw(ib,0.08,{BackgroundTransparency=0.7}) end)
                        ib.MouseLeave:Connect(function() Tw(ib,0.08,{BackgroundTransparency=active_item and 0.85 or 1}) end)
                        ib.MouseButton1Click:Connect(function()
                            Library.Flags[flag]=item; Btn.Text=tostring(item)
                            if d.Callback then pcall(d.Callback) end; CloseDD()
                        end)
                    end
                    local ap=Btn.AbsolutePosition; local as_=Btn.AbsoluteSize
                    local tH=#items*IH
                    LF.Size=UDim2.fromOffset(as_.X,0)
                    LF.Position=UDim2.fromOffset(ap.X,ap.Y+as_.Y+2)
                    LF.Visible=true
                    Tw(LF,0.18,{Size=UDim2.fromOffset(as_.X,tH)})
                end

                Btn.MouseButton1Click:Connect(function()
                    if isOpen then CloseDD() else isOpen=true; OpenDD() end
                end)
                UIS.InputBegan:Connect(function(i)
                    if i.UserInputType~=Enum.UserInputType.MouseButton1 or not isOpen then return end
                    local m=UIS:GetMouseLocation()
                    local function inside(f)
                        local p=f.AbsolutePosition; local s=f.AbsoluteSize
                        return m.X>=p.X and m.X<=p.X+s.X and m.Y>=p.Y and m.Y<=p.Y+s.Y
                    end
                    if not inside(LF) and not inside(Btn) then CloseDD() end
                end)
                return {}
            end

            -- ── Slider ────────────────────────────────────────────────────
            function Section:Slider(d)
                local flag=d.Flag; local mn=d.Min or 0; local mx=d.Max or 100
                local def=d.Default or mn; local suf=d.Suffix or ""; local dec=d.Decimals or 1
                Library.Flags[flag]=def

                local r=Row(38)

                N("TextLabel",{Parent=r,Size=UDim2.new(0.65,0,0,18),
                    BackgroundTransparency=1,Text=d.Name or flag,
                    TextColor3=C.Text,FontFace=Library.RegFont,TextSize=12,
                    TextXAlignment=Enum.TextXAlignment.Left,ZIndex=17})

                local VLbl=N("TextLabel",{Parent=r,Size=UDim2.new(0.35,0,0,18),
                    BackgroundTransparency=1,TextColor3=C.Accent,
                    FontFace=Library.BoldFont,TextSize=11,
                    TextXAlignment=Enum.TextXAlignment.Right,
                    Text=tostring(def)..suf,ZIndex=17})

                local Trk=N("Frame",{Parent=r,Size=UDim2.new(1,0,0,6),
                    Position=UDim2.fromOffset(0,22),
                    BackgroundColor3=C.Off,BorderSizePixel=0,ZIndex=17})
                Corner(20,Trk)

                local Fill=N("Frame",{Parent=Trk,Size=UDim2.new(0,0,1,0),
                    BackgroundColor3=C.Accent,BorderSizePixel=0,ZIndex=18})
                Corner(20,Fill)
                N("UIGradient",{Parent=Fill,
                    Color=ColorSequence.new({
                        ColorSequenceKeypoint.new(0, C.AccentLo),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(155,175,255)),
                    })})

                local Kn=N("Frame",{Parent=Trk,
                    Size=UDim2.fromOffset(10,10),AnchorPoint=Vector2.new(0.5,0.5),
                    Position=UDim2.new(0,0,0.5,0),
                    BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=19})
                Corner(20,Kn)

                local function Snap(v)
                    v=math.clamp(v,mn,mx)
                    if dec<1 then local f=1/dec; v=math.floor(v*f+0.5)/f
                    else v=math.floor(v+0.5) end
                    return v
                end
                local function SetVal(v)
                    v=Snap(v)
                    Library.Flags[flag]=v
                    local ratio=(v-mn)/(mx-mn)
                    Fill.Size=UDim2.new(ratio,0,1,0)
                    Kn.Position=UDim2.new(ratio,0,0.5,0)
                    VLbl.Text=tostring(v)..suf
                    if d.Callback then pcall(d.Callback) end
                end

                local slDrag=false
                local Hit=N("TextButton",{Parent=r,Size=UDim2.new(1,0,0,20),
                    Position=UDim2.fromOffset(0,18),BackgroundTransparency=1,Text="",ZIndex=20})
                Hit.MouseButton1Down:Connect(function()
                    slDrag=true
                    local m=UIS:GetMouseLocation()
                    SetVal(mn+((m.X-Trk.AbsolutePosition.X)/Trk.AbsoluteSize.X)*(mx-mn))
                end)
                UIS.InputChanged:Connect(function(i)
                    if slDrag and i.UserInputType==Enum.UserInputType.MouseMovement then
                        local m=UIS:GetMouseLocation()
                        SetVal(mn+((m.X-Trk.AbsolutePosition.X)/Trk.AbsoluteSize.X)*(mx-mn))
                    end
                end)
                UIS.InputEnded:Connect(function(i)
                    if i.UserInputType==Enum.UserInputType.MouseButton1 then slDrag=false end
                end)

                SetVal(def)
                return {}
            end

            -- ── Label ─────────────────────────────────────────────────────
            function Section:Label(text)
                local r=Row(22)
                N("TextLabel",{Parent=r,Size=UDim2.new(1,-26,1,0),
                    BackgroundTransparency=1,Text=tostring(text),
                    TextColor3=C.Dim,FontFace=Library.RegFont,TextSize=11,
                    TextXAlignment=Enum.TextXAlignment.Left,ZIndex=17})
                local El={_row=r}
                function El:Colorpicker(cd) Section:_ColorInRow(cd,r,false); return self end
                return El
            end

            -- ── Button ────────────────────────────────────────────────────
            function Section:Button(d)
                local r=Row(28)
                local b=N("TextButton",{Parent=r,
                    Size=UDim2.new(1,0,1,-4),Position=UDim2.fromOffset(0,2),
                    BackgroundColor3=C.Elevated,Text=d.Name or "Button",
                    TextColor3=C.Text,FontFace=Library.RegFont,TextSize=12,
                    BorderSizePixel=0,AutoButtonColor=false,ZIndex=17})
                Corner(6,b); Stroke(1,C.Border,b)
                b.MouseEnter:Connect(function() Tw(b,0.1,{BackgroundColor3=C.Card}) end)
                b.MouseLeave:Connect(function() Tw(b,0.1,{BackgroundColor3=C.Elevated}) end)
                b.MouseButton1Click:Connect(function()
                    if d.Callback then pcall(d.Callback) end
                    Tw(b,0.08,{BackgroundColor3=C.Accent})
                    task.delay(0.18,function() Tw(b,0.1,{BackgroundColor3=C.Elevated}) end)
                end)
                return {}
            end

            -- ── Keybind (public row) ───────────────────────────────────────
            function Section:Keybind(d)
                local r=Row(26)
                N("TextLabel",{Parent=r,Size=UDim2.new(0.6,0,1,0),
                    BackgroundTransparency=1,Text=d.Name or d.Flag,
                    TextColor3=C.Text,FontFace=Library.RegFont,TextSize=12,
                    TextXAlignment=Enum.TextXAlignment.Left,ZIndex=17})
                Section:_KeybindInRow(d,r,false)
                return {}
            end

            return Section
        end -- Tab:Section

        return Tab
    end -- Window:Tab

    Menu.Window = Window
    return Menu
end

-- ── Library:CreateSettings ────────────────────────────────────────────────────
function Library:CreateSettings(menu)
    local T   = menu.Window:Tab({Name = "Settings"})
    local sec = T:Section({Name = "Config", Side = 1})

    sec:Button({Name = "Save Config", Callback = function()
        pcall(function()
            local data = game:GetService("HttpService"):JSONEncode(Library.Flags)
            writefile(Library.Folders.Configs.."/config.json", data)
            Library.Notify("Config", "Saved successfully")
        end)
    end})

    sec:Button({Name = "Load Config", Callback = function()
        pcall(function()
            local raw  = readfile(Library.Folders.Configs.."/config.json")
            local data = game:GetService("HttpService"):JSONDecode(raw)
            for k,v in data do Library.Flags[k] = v end
            Library.Notify("Config", "Loaded successfully")
        end)
    end})

    local sec2 = T:Section({Name = "Info", Side = 2})
    sec2:Label("Zenith  ·  Project Delta")
    sec2:Label("Toggle menu: RightShift")

    return T
end

return Library
