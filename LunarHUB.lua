-- LunarXV2 HUB - Versão Corrigida
-- Coloque este script em um LocalScript dentro de StarterPlayerScripts

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- Configurações
local player = Players.LocalPlayer
local settings = {
    fly = false,
    flyForce = 50,
    speed = false,
    speedForce = 50,
    jump = false,
    jumpForce = 50
}

-- Variáveis do personagem
local character, humanoid, rootPart

-- Sistema de voo
local flyBV, flyBG

-- Função para criar a interface
local function createUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "LunarXV2HUB"
    screenGui.Parent = player:WaitForChild("PlayerGui")
    screenGui.ResetOnSpawn = false
    
    -- Frame principal
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 350, 0, 500)
    mainFrame.Position = UDim2.new(0.5, -175, 0.5, -250)
    mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    mainFrame.Draggable = true
    mainFrame.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = mainFrame
    
    -- Barra de título
    local titleBar = Instance.new("Frame")
    titleBar.Name = "TitleBar"
    titleBar.Size = UDim2.new(1, 0, 0, 40)
    titleBar.Position = UDim2.new(0, 0, 0, 0)
    titleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    titleBar.BorderSizePixel = 0
    titleBar.Parent = mainFrame
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 1, 0)
    title.BackgroundTransparency = 1
    title.Text = "LUNAR XV2 HUB"
    title.TextColor3 = Color3.fromRGB(180, 150, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 18
    title.Parent = titleBar
    
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 30, 0, 30)
    closeBtn.Position = UDim2.new(1, -35, 0.5, -15)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 14
    closeBtn.Parent = titleBar
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = closeBtn
    
    -- Área de conteúdo
    local content = Instance.new("Frame")
    content.Name = "Content"
    content.Size = UDim2.new(1, -20, 1, -60)
    content.Position = UDim2.new(0, 10, 0, 50)
    content.BackgroundTransparency = 1
    content.Parent = mainFrame
    
    -- FUNÇÃO FLY
    local flyFrame = Instance.new("Frame")
    flyFrame.Size = UDim2.new(1, 0, 0, 120)
    flyFrame.Position = UDim2.new(0, 0, 0, 10)
    flyFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    flyFrame.BorderSizePixel = 0
    flyFrame.Parent = content
    
    local flyCorner = Instance.new("UICorner")
    flyCorner.CornerRadius = UDim.new(0, 8)
    flyCorner.Parent = flyFrame
    
    local flyTitle = Instance.new("TextLabel")
    flyTitle.Size = UDim2.new(1, 0, 0, 30)
    flyTitle.Position = UDim2.new(0, 10, 0, 5)
    flyTitle.BackgroundTransparency = 1
    flyTitle.Text = "FLY"
    flyTitle.TextColor3 = Color3.fromRGB(100, 200, 255)
    flyTitle.Font = Enum.Font.GothamBold
    flyTitle.TextSize = 16
    flyTitle.TextXAlignment = Enum.TextXAlignment.Left
    flyTitle.Parent = flyFrame
    
    local flyToggle = Instance.new("TextButton")
    flyToggle.Name = "FlyToggle"
    flyToggle.Size = UDim2.new(0, 80, 0, 30)
    flyToggle.Position = UDim2.new(0, 10, 0, 40)
    flyToggle.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
    flyToggle.Text = "OFF"
    flyToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    flyToggle.Font = Enum.Font.GothamBold
    flyToggle.TextSize = 14
    flyToggle.Parent = flyFrame
    
    local flyToggleCorner = Instance.new("UICorner")
    flyToggleCorner.CornerRadius = UDim.new(0, 6)
    flyToggleCorner.Parent = flyToggle
    
    local flyLabel = Instance.new("TextLabel")
    flyLabel.Size = UDim2.new(0, 120, 0, 30)
    flyLabel.Position = UDim2.new(0, 100, 0, 40)
    flyLabel.BackgroundTransparency = 1
    flyLabel.Text = "Força: 50"
    flyLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    flyLabel.Font = Enum.Font.Gotham
    flyLabel.TextSize = 14
    flyLabel.TextXAlignment = Enum.TextXAlignment.Left
    flyLabel.Parent = flyFrame
    
    local flySlider = Instance.new("Frame")
    flySlider.Size = UDim2.new(0, 200, 0, 20)
    flySlider.Position = UDim2.new(0, 10, 0, 80)
    flySlider.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    flySlider.BorderSizePixel = 0
    flySlider.Parent = flyFrame
    
    local flySliderCorner = Instance.new("UICorner")
    flySliderCorner.CornerRadius = UDim.new(0, 4)
    flySliderCorner.Parent = flySlider
    
    local flySliderFill = Instance.new("Frame")
    flySliderFill.Size = UDim2.new(0.5, 0, 1, 0)
    flySliderFill.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
    flySliderFill.BorderSizePixel = 0
    flySliderFill.Parent = flySlider
    
    local flySliderFillCorner = Instance.new("UICorner")
    flySliderFillCorner.CornerRadius = UDim.new(0, 4)
    flySliderFillCorner.Parent = flySliderFill
    
    local flySliderBtn = Instance.new("TextButton")
    flySliderBtn.Size = UDim2.new(1, 0, 1, 0)
    flySliderBtn.BackgroundTransparency = 1
    flySliderBtn.Text = ""
    flySliderBtn.Parent = flySlider
    
    -- FUNÇÃO SPEED
    local speedFrame = Instance.new("Frame")
    speedFrame.Size = UDim2.new(1, 0, 0, 120)
    speedFrame.Position = UDim2.new(0, 0, 0, 140)
    speedFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    speedFrame.BorderSizePixel = 0
    speedFrame.Parent = content
    
    local speedCorner = Instance.new("UICorner")
    speedCorner.CornerRadius = UDim.new(0, 8)
    speedCorner.Parent = speedFrame
    
    local speedTitle = Instance.new("TextLabel")
    speedTitle.Size = UDim2.new(1, 0, 0, 30)
    speedTitle.Position = UDim2.new(0, 10, 0, 5)
    speedTitle.BackgroundTransparency = 1
    speedTitle.Text = "SPEED"
    speedTitle.TextColor3 = Color3.fromRGB(100, 255, 150)
    speedTitle.Font = Enum.Font.GothamBold
    speedTitle.TextSize = 16
    speedTitle.TextXAlignment = Enum.TextXAlignment.Left
    speedTitle.Parent = speedFrame
    
    local speedToggle = Instance.new("TextButton")
    speedToggle.Name = "SpeedToggle"
    speedToggle.Size = UDim2.new(0, 80, 0, 30)
    speedToggle.Position = UDim2.new(0, 10, 0, 40)
    speedToggle.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
    speedToggle.Text = "OFF"
    speedToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    speedToggle.Font = Enum.Font.GothamBold
    speedToggle.TextSize = 14
    speedToggle.Parent = speedFrame
    
    local speedToggleCorner = Instance.new("UICorner")
    speedToggleCorner.CornerRadius = UDim.new(0, 6)
    speedToggleCorner.Parent = speedToggle
    
    local speedLabel = Instance.new("TextLabel")
    speedLabel.Size = UDim2.new(0, 120, 0, 30)
    speedLabel.Position = UDim2.new(0, 100, 0, 40)
    speedLabel.BackgroundTransparency = 1
    speedLabel.Text = "Força: 50"
    speedLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    speedLabel.Font = Enum.Font.Gotham
    speedLabel.TextSize = 14
    speedLabel.TextXAlignment = Enum.TextXAlignment.Left
    speedLabel.Parent = speedFrame
    
    local speedSlider = Instance.new("Frame")
    speedSlider.Size = UDim2.new(0, 200, 0, 20)
    speedSlider.Position = UDim2.new(0, 10, 0, 80)
    speedSlider.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    speedSlider.BorderSizePixel = 0
    speedSlider.Parent = speedFrame
    
    local speedSliderCorner = Instance.new("UICorner")
    speedSliderCorner.CornerRadius = UDim.new(0, 4)
    speedSliderCorner.Parent = speedSlider
    
    local speedSliderFill = Instance.new("Frame")
    speedSliderFill.Size = UDim2.new(0.5, 0, 1, 0)
    speedSliderFill.BackgroundColor3 = Color3.fromRGB(100, 255, 150)
    speedSliderFill.BorderSizePixel = 0
    speedSliderFill.Parent = speedSlider
    
    local speedSliderFillCorner = Instance.new("UICorner")
    speedSliderFillCorner.CornerRadius = UDim.new(0, 4)
    speedSliderFillCorner.Parent = speedSliderFill
    
    local speedSliderBtn = Instance.new("TextButton")
    speedSliderBtn.Size = UDim2.new(1, 0, 1, 0)
    speedSliderBtn.BackgroundTransparency = 1
    speedSliderBtn.Text = ""
    speedSliderBtn.Parent = speedSlider
    
    -- FUNÇÃO JUMP
    local jumpFrame = Instance.new("Frame")
    jumpFrame.Size = UDim2.new(1, 0, 0, 120)
    jumpFrame.Position = UDim2.new(0, 0, 0, 270)
    jumpFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    jumpFrame.BorderSizePixel = 0
    jumpFrame.Parent = content
    
    local jumpCorner = Instance.new("UICorner")
    jumpCorner.CornerRadius = UDim.new(0, 8)
    jumpCorner.Parent = jumpFrame
    
    local jumpTitle = Instance.new("TextLabel")
    jumpTitle.Size = UDim2.new(1, 0, 0, 30)
    jumpTitle.Position = UDim2.new(0, 10, 0, 5)
    jumpTitle.BackgroundTransparency = 1
    jumpTitle.Text = "JUMP"
    jumpTitle.TextColor3 = Color3.fromRGB(255, 200, 100)
    jumpTitle.Font = Enum.Font.GothamBold
    jumpTitle.TextSize = 16
    jumpTitle.TextXAlignment = Enum.TextXAlignment.Left
    jumpTitle.Parent = jumpFrame
    
    local jumpToggle = Instance.new("TextButton")
    jumpToggle.Name = "JumpToggle"
    jumpToggle.Size = UDim2.new(0, 80, 0, 30)
    jumpToggle.Position = UDim2.new(0, 10, 0, 40)
    jumpToggle.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
    jumpToggle.Text = "OFF"
    jumpToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    jumpToggle.Font = Enum.Font.GothamBold
    jumpToggle.TextSize = 14
    jumpToggle.Parent = jumpFrame
    
    local jumpToggleCorner = Instance.new("UICorner")
    jumpToggleCorner.CornerRadius = UDim.new(0, 6)
    jumpToggleCorner.Parent = jumpToggle
    
    local jumpLabel = Instance.new("TextLabel")
    jumpLabel.Size = UDim2.new(0, 120, 0, 30)
    jumpLabel.Position = UDim2.new(0, 100, 0, 40)
    jumpLabel.BackgroundTransparency = 1
    jumpLabel.Text = "Força: 50"
    jumpLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    jumpLabel.Font = Enum.Font.Gotham
    jumpLabel.TextSize = 14
    jumpLabel.TextXAlignment = Enum.TextXAlignment.Left
    jumpLabel.Parent = jumpFrame
    
    local jumpSlider = Instance.new("Frame")
    jumpSlider.Size = UDim2.new(0, 200, 0, 20)
    jumpSlider.Position = UDim2.new(0, 10, 0, 80)
    jumpSlider.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    jumpSlider.BorderSizePixel = 0
    jumpSlider.Parent = jumpFrame
    
    local jumpSliderCorner = Instance.new("UICorner")
    jumpSliderCorner.CornerRadius = UDim.new(0, 4)
    jumpSliderCorner.Parent = jumpSlider
    
    local jumpSliderFill = Instance.new("Frame")
    jumpSliderFill.Size = UDim2.new(0.5, 0, 1, 0)
    jumpSliderFill.BackgroundColor3 = Color3.fromRGB(255, 200, 100)
    jumpSliderFill.BorderSizePixel = 0
    jumpSliderFill.Parent = jumpSlider
    
    local jumpSliderFillCorner = Instance.new("UICorner")
    jumpSliderFillCorner.CornerRadius = UDim.new(0, 4)
    jumpSliderFillCorner.Parent = jumpSliderFill
    
    local jumpSliderBtn = Instance.new("TextButton")
    jumpSliderBtn.Size = UDim2.new(1, 0, 1, 0)
    jumpSliderBtn.BackgroundTransparency = 1
    jumpSliderBtn.Text = ""
    jumpSliderBtn.Parent = jumpSlider
    
    -- Botão de reset
    local resetBtn = Instance.new("TextButton")
    resetBtn.Size = UDim2.new(0, 120, 0, 35)
    resetBtn.Position = UDim2.new(0.5, -60, 1, -45)
    resetBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    resetBtn.Text = "RESETAR TUDO"
    resetBtn.TextColor3 = Color3.fromRGB(255, 150, 150)
    resetBtn.Font = Enum.Font.GothamBold
    resetBtn.TextSize = 14
    resetBtn.Parent = content
    
    local resetCorner = Instance.new("UICorner")
    resetCorner.CornerRadius = UDim.new(0, 8)
    resetCorner.Parent = resetBtn
    
    return screenGui
end

-- Inicializar personagem
local function initCharacter()
    character = player.Character or player.CharacterAdded:Wait()
    humanoid = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
    
    -- Salvar valores originais
    settings.originalWalkSpeed = humanoid.WalkSpeed
    settings.originalJumpPower = humanoid.JumpPower
end

-- Sistema de FLY
local function toggleFly()
    if not character or not humanoid or not rootPart then
        return
    end
    
    settings.fly = not settings.fly
    
    if settings.fly then
        -- Ativar fly
        humanoid.PlatformStand = true
        
        flyBV = Instance.new("BodyVelocity")
        flyBV.Name = "FlyBodyVelocity"
        flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        flyBV.Velocity = Vector3.new(0, 0, 0)
        flyBV.Parent = rootPart
        
        flyBG = Instance.new("BodyGyro")
        flyBG.Name = "FlyBodyGyro"
        flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        flyBG.CFrame = rootPart.CFrame
        flyBG.Parent = rootPart
    else
        -- Desativar fly
        humanoid.PlatformStand = false
        
        if flyBV then
            flyBV:Destroy()
            flyBV = nil
        end
        
        if flyBG then
            flyBG:Destroy()
            flyBG = nil
        end
    end
    
    return settings.fly
end

-- Sistema de SPEED
local function toggleSpeed()
    if not humanoid then return false end
    
    settings.speed = not settings.speed
    
    if settings.speed then
        humanoid.WalkSpeed = settings.speedForce
    else
        humanoid.WalkSpeed = settings.originalWalkSpeed or 16
    end
    
    return settings.speed
end

-- Sistema de JUMP
local function toggleJump()
    if not humanoid then return false end
    
    settings.jump = not settings.jump
    
    if settings.jump then
        humanoid.JumpPower = settings.jumpForce
    else
        humanoid.JumpPower = settings.originalJumpPower or 50
    end
    
    return settings.jump
end

-- Atualizar interface
local function updateUI()
    local gui = player.PlayerGui:FindFirstChild("LunarXV2HUB")
    if not gui then return end
    
    local mainFrame = gui:FindFirstChild("MainFrame")
    if not mainFrame then return end
    
    local content = mainFrame:FindFirstChild("Content")
    if not content then return end
    
    -- Atualizar FLY
    local flyFrame = content:FindFirstChild("Frame")
    if flyFrame then
        local flyToggle = flyFrame:FindFirstChild("FlyToggle")
        local flyLabel = flyFrame:FindFirstChild("TextLabel")
        
        if flyToggle then
            flyToggle.Text = settings.fly and "ON" or "OFF"
            flyToggle.BackgroundColor3 = settings.fly and Color3.fromRGB(60, 200, 60) or Color3.fromRGB(200, 60, 60)
        end
        
        if flyLabel then
            flyLabel.Text = "Força: " .. settings.flyForce
        end
    end
    
    -- Atualizar SPEED
    local speedFrame = content:FindFirstChild("Frame")
    if speedFrame and speedFrame.Parent == content then
        -- Encontrar o speedFrame corretamente
        local frames = content:GetChildren()
        for _, frame in ipairs(frames) do
            if frame:IsA("Frame") and frame ~= flyFrame then
                local speedToggle = frame:FindFirstChild("SpeedToggle")
                local speedLabel = frame:FindFirstChild("TextLabel")
                
                if speedToggle then
                    speedToggle.Text = settings.speed and "ON" or "OFF"
                    speedToggle.BackgroundColor3 = settings.speed and Color3.fromRGB(60, 200, 60) or Color3.fromRGB(200, 60, 60)
                end
                
                if speedLabel and speedLabel.Text == "Força: 50" then
                    speedLabel.Text = "Força: " .. settings.speedForce
                end
                break
            end
        end
    end
    
    -- Atualizar JUMP
    local jumpFrame
    local frames = content:GetChildren()
    for _, frame in ipairs(frames) do
        if frame:IsA("Frame") then
            local jumpToggle = frame:FindFirstChild("JumpToggle")
            if jumpToggle then
                jumpFrame = frame
                break
            end
        end
    end
    
    if jumpFrame then
        local jumpToggle = jumpFrame:FindFirstChild("JumpToggle")
        local jumpLabel = jumpFrame:FindFirstChild("TextLabel")
        
        if jumpToggle then
            jumpToggle.Text = settings.jump and "ON" or "OFF"
            jumpToggle.BackgroundColor3 = settings.jump and Color3.fromRGB(60, 200, 60) or Color3.fromRGB(200, 60, 60)
        end
        
        if jumpLabel then
            jumpLabel.Text = "Força: " .. settings.jumpForce
        end
    end
end

-- Configurar sliders
local function setupSliders(gui)
    local mainFrame = gui:FindFirstChild("MainFrame")
    if not mainFrame then return end
    
    local content = mainFrame:FindFirstChild("Content")
    if not content then return end
    
    -- Configurar slider do FLY
    local flyFrame = content:FindFirstChild("Frame")
    if flyFrame then
        local flySlider = flyFrame:FindFirstChild("Frame")
        if flySlider then
            local flySliderBtn = flySlider:FindFirstChild("TextButton")
            if flySliderBtn then
                flySliderBtn.MouseButton1Down:Connect(function()
                    local connection
                    connection = RunService.RenderStepped:Connect(function()
                        local mouse = game:GetService("Players").LocalPlayer:GetMouse()
                        local x = math.clamp(mouse.X - flySlider.AbsolutePosition.X, 0, flySlider.AbsoluteSize.X)
                        local percent = x / flySlider.AbsoluteSize.X
                        
                        settings.flyForce = math.floor(20 + (percent * 80)) -- 20 a 100
                        updateUI()
                        
                        -- Atualizar slider visual
                        local fill = flySlider:FindFirstChild("Frame")
                        if fill then
                            fill.Size = UDim2.new(percent, 0, 1, 0)
                        end
                        
                        -- Atualizar força do fly se estiver ativo
                        if settings.fly and flyBV then
                            flyBV.MaxForce = Vector3.new(settings.flyForce * 1000, settings.flyForce * 1000, settings.flyForce * 1000)
                        end
                    end)
                    
                    flySliderBtn.MouseButton1Up:Connect(function()
                        connection:Disconnect()
                    end)
                end)
            end
        end
    end
    
    -- Configurar slider do SPEED
    local speedFrame
    local frames = content:GetChildren()
    for _, frame in ipairs(frames) do
        if frame:IsA("Frame") and frame ~= flyFrame then
            local speedToggle = frame:FindFirstChild("SpeedToggle")
            if speedToggle then
                speedFrame = frame
                break
            end
        end
    end
    
    if speedFrame then
        local speedSlider = speedFrame:FindFirstChild("Frame")
        if speedSlider then
            local speedSliderBtn = speedSlider:FindFirstChild("TextButton")
            if speedSliderBtn then
                speedSliderBtn.MouseButton1Down:Connect(function()
                    local connection
                    connection = RunService.RenderStepped:Connect(function()
                        local mouse = game:GetService("Players").LocalPlayer:GetMouse()
                        local x = math.clamp(mouse.X - speedSlider.AbsolutePosition.X, 0, speedSlider.AbsoluteSize.X)
                        local percent = x / speedSlider.AbsoluteSize.X
                        
                        settings.speedForce = math.floor(16 + (percent * 84)) -- 16 a 100
                        updateUI()
                        
                        -- Atualizar slider visual
                        local fill = speedSlider:FindFirstChild("Frame")
                        if fill then
                            fill.Size = UDim2.new(percent, 0, 1, 0)
                        end
                        
                        -- Atualizar velocidade se estiver ativo
                        if settings.speed and humanoid then
                            humanoid.WalkSpeed = settings.speedForce
                        end
                    end)
                    
                    speedSliderBtn.MouseButton1Up:Connect(function()
                        connection:Disconnect()
                    end)
                end)
            end
        end
    end
    
    -- Configurar slider do JUMP
    local jumpFrame
    for _, frame in ipairs(frames) do
        if frame:IsA("Frame") then
            local jumpToggle = frame:FindFirstChild("JumpToggle")
            if jumpToggle then
                jumpFrame = frame
                break
            end
        end
    end
    
    if jumpFrame then
        local jumpSlider = jumpFrame:FindFirstChild("Frame")
        if jumpSlider then
            local jumpSliderBtn = jumpSlider:FindFirstChild("TextButton")
            if jumpSliderBtn then
                jumpSliderBtn.MouseButton1Down:Connect(function()
                    local connection
                    connection = RunService.RenderStepped:Connect(function()
                        local mouse = game:GetService("Players").LocalPlayer:GetMouse()
                        local x = math.clamp(mouse.X - jumpSlider.AbsolutePosition.X, 0, jumpSlider.AbsoluteSize.X)
                        local percent = x / jumpSlider.AbsoluteSize.X
                        
                        settings.jumpForce = math.floor(50 + (percent * 150)) -- 50 a 200
                        updateUI()
                        
                        -- Atualizar slider visual
                        local fill = jumpSlider:FindFirstChild("Frame")
                        if fill then
                            fill.Size = UDim2.new(percent, 0, 1, 0)
                        end
                        
                        -- Atualizar pulo se estiver ativo
                        if settings.jump and humanoid then
                            humanoid.JumpPower = settings.jumpForce
                        end
                    end)
                    
                    jumpSliderBtn.MouseButton1Up:Connect(function()
                        connection:Disconnect()
                    end)
                end)
            end
        end
    end
end

-- Configurar botões
local function setupButtons(gui)
    local mainFrame = gui:FindFirstChild("MainFrame")
    if not mainFrame then return end
    
    local content = mainFrame:FindFirstChild("Content")
    if not content then return end
    
    -- Botão de fechar
    local closeBtn = mainFrame.TitleBar:FindFirstChild("TextButton")
    if closeBtn then
        closeBtn.MouseButton1Click:Connect(function()
            gui.Enabled = not gui.Enabled
        end)
    end
    
    -- Botão FLY
    local flyFrame = content:FindFirstChild("Frame")
    if flyFrame then
        local flyToggle = flyFrame:FindFirstChild("FlyToggle")
        if flyToggle then
            flyToggle.MouseButton1Click:Connect(function()
                local success = pcall(toggleFly)
                if success then
                    updateUI()
                end
            end)
        end
    end
    
    -- Botão SPEED
    local speedFrame
    local frames = content:GetChildren()
    for _, frame in ipairs(frames) do
        if frame:IsA("Frame") and frame ~= flyFrame then
            local speedToggle = frame:FindFirstChild("SpeedToggle")
            if speedToggle then
                speedFrame = frame
                speedToggle.MouseButton1Click:Connect(function()
                    local success = pcall(toggleSpeed)
                    if success then
                        updateUI()
                    end
                end)
                break
            end
        end
    end
    
    -- Botão JUMP
    local jumpFrame
    for _, frame in ipairs(frames) do
        if frame:IsA("Frame") then
            local jumpToggle = frame:FindFirstChild("JumpToggle")
            if jumpToggle then
                jumpFrame = frame
                jumpToggle.MouseButton1Click:Connect(function()
                    local success = pcall(toggleJump)
                    if success then
                        updateUI()
                    end
                end)
                break
            end
        end
    end
    
    -- Botão RESET
    local resetBtn = content:FindFirstChild("TextButton")
    if resetBtn then
        resetBtn.MouseButton1Click:Connect(function()
            -- Desativar tudo
            if settings.fly then
                toggleFly()
            end
            
            if settings.speed then
                toggleSpeed()
            end
            
            if settings.jump then
                toggleJump()
            end
            
            -- Resetar valores
            settings.flyForce = 50
            settings.speedForce = 50
            settings.jumpForce = 50
            
            updateUI()
            setupSliders(gui)
        end)
    end
end

-- Sistema de controle do FLY
local function flyControl()
    if settings.fly and flyBV and flyBG and rootPart then
        local direction = Vector3.new(0, 0, 0)
        
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            direction = direction + (rootPart.CFrame.LookVector * settings.flyForce)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            direction = direction - (rootPart.CFrame.LookVector * settings.flyForce)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            direction = direction - (rootPart.CFrame.RightVector * settings.flyForce)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            direction = direction + (rootPart.CFrame.RightVector * settings.flyForce)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            direction = direction + Vector3.new(0, settings.flyForce, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            direction = direction - Vector3.new(0, settings.flyForce, 0)
        end
        
        flyBV.Velocity = direction
        flyBG.CFrame = rootPart.CFrame
    end
end

-- Hotkey para abrir/fechar
local function setupHotkey()
    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        
        if input.KeyCode == Enum.KeyCode.F9 then
            local gui = player.PlayerGui:FindFirstChild("LunarXV2HUB")
            if gui then
                gui.Enabled = not gui.Enabled
            end
        end
    end)
end

-- Inicializar tudo
local function initialize()
    -- Esperar jogador
    repeat wait() until player.Character
    initCharacter()
    
    -- Criar interface
    local gui = createUI()
    
    -- Configurar eventos
    setupButtons(gui)
    setupSliders(gui)
    setupHotkey()
    
    -- Atualizar interface inicial
    updateUI()
    
    -- Loop de controle do fly
    RunService.RenderStepped:Connect(flyControl)
    
    -- Resetar quando personagem morrer
    player.CharacterAdded:Connect(function()
        wait(1)
        initCharacter()
        
        -- Reaplicar configurações
        if settings.speed then
            humanoid.WalkSpeed = settings.speedForce
        end
        
        if settings.jump then
            humanoid.JumpPower = settings.jumpForce
        end
        
        -- Resetar fly
        if settings.fly then
            settings.fly = false
            if flyBV then flyBV:Destroy() end
            if flyBG then flyBG:Destroy() end
            updateUI()
        end
    end)
    
    print("====================================")
    print("LunarXV2 HUB Inicializada!")
    print("Pressione F9 para abrir/fechar")
    print("====================================")
end

-- Iniciar
spawn(initialize)
