-- // Menu Logic and Functions (No UI Creation)
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

return function(MenuContainer, flags)
    local Menu = {}
    Menu.Flags = flags
    Menu.Container = MenuContainer

    local function Tween(Obj, Time, Props)
        if not Obj then return end
        local T = TweenService:Create(Obj, TweenInfo.new(Time, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), Props)
        T:Play()
        return T
    end

    -- Toggle Logic
    function Menu.CreateToggle(Container, Label, Flag, ToggleBg, ToggleBtn)
        local State = flags[Flag] or false

        local function UpdateToggle(Value)
            flags[Flag] = Value
            if Value then
                Tween(ToggleBtn, 0.2, {Position = UDim2.new(0, 30, 0.5, -9)})
                Tween(ToggleBg, 0.2, {BackgroundColor3 = Color3.fromRGB(70, 150, 255)})
            else
                Tween(ToggleBtn, 0.2, {Position = UDim2.new(0, 2, 0.5, -9)})
                Tween(ToggleBg, 0.2, {BackgroundColor3 = Color3.fromRGB(20, 20, 35)})
            end
        end

        Container.InputBegan:Connect(function(Input, GameProcessed)
            if GameProcessed then return end
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                State = not State
                UpdateToggle(State)
            end
        end)

        if State then
            Tween(ToggleBtn, 0, {Position = UDim2.new(0, 30, 0.5, -9)})
            Tween(ToggleBg, 0, {BackgroundColor3 = Color3.fromRGB(70, 150, 255)})
        end
    end

    -- Slider Logic
    function Menu.CreateSlider(SliderBg, SliderFill, ValueLabel, Flag, Min, Max)
        flags[Flag] = tonumber(ValueLabel.Text) or Min

        SliderBg.InputBegan:Connect(function(Input, GameProcessed)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                local MouseConnection
                MouseConnection = UserInputService.InputChanged:Connect(function(InputObj)
                    if InputObj.UserInputType == Enum.UserInputType.MouseMovement then
                        local Mouse = UserInputService:GetMouseLocation()
                        local Pos = SliderBg.AbsolutePosition.X
                        local Size = SliderBg.AbsoluteSize.X
                        local Percentage = math.max(0, math.min(1, (Mouse.X - Pos) / Size))
                        local NewValue = Min + (Max - Min) * Percentage
                        NewValue = math.round(NewValue * 10) / 10

                        SliderFill.Size = UDim2.new(Percentage, 0, 1, 0)
                        ValueLabel.Text = tostring(NewValue)
                        flags[Flag] = NewValue
                    end
                end)

                UserInputService.InputEnded:Connect(function(InputObj)
                    if InputObj.UserInputType == Enum.UserInputType.MouseButton1 then
                        MouseConnection:Disconnect()
                    end
                end)
            end
        end)
    end

    -- Tab Switching Logic
    function Menu.SwitchTab(TabIndex, TabButtons, ContentFrames)
        for j, OldContent in ipairs(ContentFrames) do
            OldContent.Visible = (j == TabIndex)
        end
        for j, OldBtn in ipairs(TabButtons) do
            if j == TabIndex then
                Tween(OldBtn, 0.2, {BackgroundColor3 = Color3.fromRGB(70, 150, 255)})
                Tween(OldBtn, 0.2, {TextColor3 = Color3.fromRGB(15, 15, 25)})
            else
                Tween(OldBtn, 0.2, {BackgroundColor3 = Color3.fromRGB(25, 25, 40)})
                Tween(OldBtn, 0.2, {TextColor3 = Color3.fromRGB(70, 150, 255)})
            end
        end
    end

    -- Menu Toggle
    function Menu.Toggle(MainWindow)
        MainWindow.Visible = not MainWindow.Visible
    end

    return Menu
end
