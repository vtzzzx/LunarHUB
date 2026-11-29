--[[
    LUNAR XV2 HUB  -  Versão 2
    Tipo: LocalScript
    Local: StarterPlayer > StarterPlayerScripts

    Funções: FLY, SPEED, JUMP, INVISIBLE, ESP (Name / Distance / Box)
    Atalho: F9 (ou RightControl) abre/fecha o menu.

    Observações importantes:
    * INVISIBLE é LOCAL por padrão: só você vê a mudança. Para invisibilidade
      real (visível a todos) use o script opcional LunarXV2_ServerInvisible
      (ServerScriptService). O menu detecta o RemoteEvent automaticamente.
    * Ferramenta pensada para depuração em experiências próprias / ambientes
      de teste autorizados.

    Organização do arquivo:
      1. Configuração e estado
      2. Funções (Fly, Speed, Jump, Invisible, ESP)
      3. Personagem (respawn / morte)
      4. Interface (helpers + construção do menu)
      5. Inicialização
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Evita duas instâncias do hub rodando ao mesmo tempo (conexões duplicadas)
if player:GetAttribute("LunarXV2Loaded") then
    warn("[LunarXV2 HUB] Já existe uma instância em execução.")
    return
end
player:SetAttribute("LunarXV2Loaded", true)

----------------------------------------------------------------------
-- 1. CONFIGURAÇÃO E ESTADO
----------------------------------------------------------------------

local CONFIG = {
    GUI_NAME = "LunarXV2HUB",
    ESP_GUI_NAME = "LunarXV2ESP",
    BRIDGE_NAME = "LunarXV2_Invisible", -- RemoteEvent opcional (servidor)
    TOGGLE_KEYS = { Enum.KeyCode.F9, Enum.KeyCode.RightControl },
    MENU_WIDTH = 360,
    ESP_REFRESH = 0.1, -- segundos entre atualizações do texto do ESP

    -- Faixas dos sliders
    FLY = { min = 20, max = 100, default = 50 },
    SPEED = { min = 16, max = 100, default = 50 },
    JUMP = { min = 50, max = 200, default = 50 },
}

local COLORS = {
    background = Color3.fromRGB(20, 20, 30),
    titleBar = Color3.fromRGB(30, 30, 45),
    panel = Color3.fromRGB(35, 35, 50),
    track = Color3.fromRGB(50, 50, 70),
    purple = Color3.fromRGB(180, 150, 255),
    blue = Color3.fromRGB(100, 200, 255),
    green = Color3.fromRGB(100, 255, 150),
    orange = Color3.fromRGB(255, 200, 100),
    espAccent = Color3.fromRGB(140, 170, 255),
    on = Color3.fromRGB(60, 200, 60),
    off = Color3.fromRGB(200, 60, 60),
    text = Color3.fromRGB(200, 200, 200),
    muted = Color3.fromRGB(140, 140, 160),
    white = Color3.fromRGB(255, 255, 255),
}

-- Estado de todas as funções
local settings = {
    fly = false,
    flyForce = CONFIG.FLY.default,
    speed = false,
    speedForce = CONFIG.SPEED.default,
    jump = false,
    jumpForce = CONFIG.JUMP.default,
    invisible = false,
    esp = false,
    nameESP = true,
    distanceESP = true,
    boxESP = true,
}

-- Valores originais do personagem (capturados a cada respawn)
local original = {
    walkSpeed = 16,
    jumpPower = 50,
    useJumpPower = true,
    displayDistance = Enum.HumanoidDisplayDistanceType.Viewer,
}

-- Personagem atual
local character, humanoid, rootPart

-- Conexões globais (desconectadas em destroyHub) e do personagem atual
local connections = {}
local characterConnections = {}

local function track(connection)
    connections[#connections + 1] = connection
    return connection
end

-- Referências da interface e atualizadores de widgets
local ui = {}
local widgets = {}
local refreshUI -- definida mais abaixo (atualiza botões e sliders)

----------------------------------------------------------------------
-- 2. FUNÇÕES
----------------------------------------------------------------------

------------------------------ FLY ------------------------------
local flyBV, flyBG

local function destroyFlyObjects()
    if flyBV then
        flyBV:Destroy()
        flyBV = nil
    end
    if flyBG then
        flyBG:Destroy()
        flyBG = nil
    end
end

local function setFly(state)
    if state then
        if not (humanoid and rootPart and humanoid.Health > 0) then
            settings.fly = false
            return
        end
        if settings.fly and flyBV and flyBG then
            return -- já está ativo
        end
        settings.fly = true
        destroyFlyObjects()
        humanoid.PlatformStand = true

        flyBV = Instance.new("BodyVelocity")
        flyBV.Name = "LunarFlyVelocity"
        flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        flyBV.Velocity = Vector3.zero
        flyBV.Parent = rootPart

        flyBG = Instance.new("BodyGyro")
        flyBG.Name = "LunarFlyGyro"
        flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        flyBG.P = 9e4
        flyBG.CFrame = rootPart.CFrame
        flyBG.Parent = rootPart
    else
        settings.fly = false
        destroyFlyObjects()
        if humanoid then
            humanoid.PlatformStand = false
        end
    end
end

-- Movimento do voo (WASD relativo à câmera, Espaço sobe, Shift desce)
local function flyStep()
    if not (settings.fly and flyBV and flyBG and rootPart) then
        return
    end
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end

    local direction = Vector3.zero
    if not UserInputService:GetFocusedTextBox() then
        local cf = camera.CFrame
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            direction += cf.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            direction -= cf.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            direction += cf.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            direction -= cf.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            direction += Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            direction -= Vector3.new(0, 1, 0)
        end
    end

    if direction.Magnitude > 0 then
        direction = direction.Unit * settings.flyForce
    end
    flyBV.Velocity = direction
    flyBG.CFrame = camera.CFrame
end

------------------------------ SPEED / JUMP ------------------------------
local function setSpeed(state)
    settings.speed = state
    if humanoid then
        humanoid.WalkSpeed = state and settings.speedForce or original.walkSpeed
    end
end

local function setJump(state)
    settings.jump = state
    if humanoid then
        if state then
            humanoid.UseJumpPower = true
            humanoid.JumpPower = settings.jumpForce
        else
            humanoid.UseJumpPower = original.useJumpPower
            humanoid.JumpPower = original.jumpPower
        end
    end
end

-- Mantém os valores dos sliders aplicados em tempo real
-- (e reaplica caso o jogo tente sobrescrever enquanto a função está ON)
local function maintainStats()
    if not humanoid then
        return
    end
    if settings.speed and humanoid.WalkSpeed ~= settings.speedForce then
        humanoid.WalkSpeed = settings.speedForce
    end
    if settings.jump then
        if not humanoid.UseJumpPower then
            humanoid.UseJumpPower = true
        end
        if humanoid.JumpPower ~= settings.jumpForce then
            humanoid.JumpPower = settings.jumpForce
        end
    end
end

------------------------------ INVISIBLE (local) ------------------------------
local invisibleCache = {} -- [Instance] = { prop = string, value = any }
local invisibleConns = {}

local function hideInstance(inst)
    if invisibleCache[inst] then
        return
    end
    if inst:IsA("BasePart") or inst:IsA("Decal") then -- Decal inclui Texture
        invisibleCache[inst] = { prop = "Transparency", value = inst.Transparency }
        inst.Transparency = 1
    elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
        invisibleCache[inst] = { prop = "Enabled", value = inst.Enabled }
        inst.Enabled = false
    end
end

local function restoreInstance(inst)
    local data = invisibleCache[inst]
    if data then
        invisibleCache[inst] = nil
        pcall(function()
            inst[data.prop] = data.value
        end)
    end
end

local function disconnectInvisible()
    for _, c in ipairs(invisibleConns) do
        c:Disconnect()
    end
    table.clear(invisibleConns)
end

-- Descarta o estado sem restaurar (usado quando o personagem antigo some)
local function clearInvisibleState()
    disconnectInvisible()
    table.clear(invisibleCache)
end

local function removeInvisible()
    disconnectInvisible()
    for inst in pairs(invisibleCache) do
        restoreInstance(inst)
    end
    if humanoid then
        humanoid.DisplayDistanceType = original.displayDistance
    end
end

local function applyInvisible()
    if not character then
        return
    end
    disconnectInvisible()
    for _, d in ipairs(character:GetDescendants()) do
        hideInstance(d)
    end
    -- Acessórios/ferramentas adicionados depois também ficam invisíveis
    table.insert(invisibleConns, character.DescendantAdded:Connect(hideInstance))
    -- Itens removidos (ex.: ferramenta guardada) voltam ao normal
    table.insert(invisibleConns, character.DescendantRemoving:Connect(restoreInstance))
    if humanoid then
        humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    end
end

local function setInvisible(state)
    settings.invisible = state
    if state then
        applyInvisible()
    else
        removeInvisible()
    end
    -- Ponte opcional para o servidor (invisibilidade visível a todos)
    local bridge = ReplicatedStorage:FindFirstChild(CONFIG.BRIDGE_NAME)
    if bridge and bridge:IsA("RemoteEvent") then
        bridge:FireServer(state)
    end
end

------------------------------ ESP ------------------------------
local espGui
local espData = {} -- [Player] = { conns, folder, box, billboard, label, root }

local function clearVisuals(plr)
    local data = espData[plr]
    if not data then
        return
    end
    if data.folder then
        data.folder:Destroy()
    end
    data.folder, data.box, data.billboard, data.label, data.root = nil, nil, nil, nil, nil
end

-- Atualiza os textos (nome / distância). Chamado em intervalos, não todo frame.
local function updateESPLabels()
    local myPos = rootPart and rootPart.Position
    for plr, data in pairs(espData) do
        local root = data.root
        if data.label and root and root.Parent then
            local lines = {}
            if settings.nameESP then
                table.insert(lines, plr.DisplayName)
            end
            if settings.distanceESP then
                if myPos then
                    table.insert(lines, string.format("[%d studs]", math.floor((root.Position - myPos).Magnitude)))
                else
                    table.insert(lines, "[? studs]")
                end
            end
            data.label.Text = table.concat(lines, "\n")
        end
    end
end

-- Aplica as opções independentes (Name / Distance / Box) aos visuais existentes
local function applyESPOptions()
    for _, data in pairs(espData) do
        if data.box then
            data.box.Visible = settings.boxESP
        end
        if data.billboard then
            data.billboard.Enabled = settings.nameESP or settings.distanceESP
        end
    end
    updateESPLabels()
end

local function buildVisuals(plr, char)
    local root = char:WaitForChild("HumanoidRootPart", 10)
    local data = espData[plr]
    -- Revalida: ESP pode ter sido desligado ou o personagem trocado durante a espera
    if not root or not data or not settings.esp or not espGui or plr.Character ~= char then
        return
    end
    clearVisuals(plr)

    local folder = Instance.new("Folder")
    folder.Name = "ESP_" .. plr.UserId
    folder.Parent = espGui

    -- Box ESP (caixa ao redor do personagem)
    local boxCFrame, boxSize = char:GetBoundingBox()
    local box = Instance.new("BoxHandleAdornment")
    box.Name = "Box"
    box.Adornee = root
    box.AlwaysOnTop = true
    box.ZIndex = 5
    box.Transparency = 0.65
    box.Color3 = COLORS.purple
    box.Size = boxSize
    box.CFrame = root.CFrame:Inverse() * boxCFrame
    box.Visible = settings.boxESP
    box.Parent = folder

    -- Name / Distance ESP (texto acima da cabeça)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "Info"
    billboard.Adornee = root
    billboard.AlwaysOnTop = true
    billboard.Size = UDim2.fromOffset(200, 40)
    billboard.StudsOffset = Vector3.new(0, 3.8, 0)
    billboard.Enabled = settings.nameESP or settings.distanceESP
    billboard.Parent = folder

    local label = Instance.new("TextLabel")
    label.Name = "Text"
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.TextColor3 = COLORS.purple
    label.TextStrokeTransparency = 0.4
    label.Text = ""
    label.Parent = billboard

    data.folder, data.box, data.billboard, data.label, data.root = folder, box, billboard, label, root
    updateESPLabels()
end

local function attachPlayer(plr)
    if plr == player or espData[plr] then
        return
    end
    local data = { conns = {} }
    espData[plr] = data
    table.insert(data.conns, plr.CharacterAdded:Connect(function(char)
        task.spawn(buildVisuals, plr, char)
    end))
    table.insert(data.conns, plr.CharacterRemoving:Connect(function()
        clearVisuals(plr)
    end))
    if plr.Character then
        task.spawn(buildVisuals, plr, plr.Character)
    end
end

local function detachPlayer(plr)
    local data = espData[plr]
    if not data then
        return
    end
    for _, c in ipairs(data.conns) do
        c:Disconnect()
    end
    clearVisuals(plr)
    espData[plr] = nil
end

local function setESP(state)
    settings.esp = state
    if state then
        if not espGui then
            espGui = Instance.new("ScreenGui")
            espGui.Name = CONFIG.ESP_GUI_NAME
            espGui.ResetOnSpawn = false
            espGui.Parent = playerGui
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            attachPlayer(plr)
        end
    else
        for plr in pairs(espData) do
            detachPlayer(plr)
        end
        if espGui then
            espGui:Destroy()
            espGui = nil
        end
    end
end

----------------------------------------------------------------------
-- 3. PERSONAGEM (respawn / morte)
----------------------------------------------------------------------

-- Chamado quando o personagem atual é removido
local function unbindCharacter()
    settings.fly = false -- voo sempre desliga ao morrer/renascer
    destroyFlyObjects()
    clearInvisibleState()
    for _, c in ipairs(characterConnections) do
        c:Disconnect()
    end
    table.clear(characterConnections)
    character, humanoid, rootPart = nil, nil, nil
    if refreshUI then
        refreshUI()
    end
end

-- Chamado a cada novo personagem
local function bindCharacter(char)
    unbindCharacter()
    character = char
    local hum = char:WaitForChild("Humanoid")
    local root = char:WaitForChild("HumanoidRootPart")
    if character ~= char then
        return -- personagem foi trocado enquanto esperávamos
    end
    humanoid, rootPart = hum, root

    -- Valores originais (personagem novo ainda não foi modificado por nós)
    original.walkSpeed = humanoid.WalkSpeed
    original.jumpPower = humanoid.JumpPower
    original.useJumpPower = humanoid.UseJumpPower
    original.displayDistance = humanoid.DisplayDistanceType

    -- Morte: desliga o voo e atualiza a interface
    table.insert(characterConnections, humanoid.Died:Connect(function()
        if settings.fly then
            setFly(false)
        end
        if refreshUI then
            refreshUI()
        end
    end))

    -- Reaplica as funções que continuam ligadas
    if settings.speed then
        humanoid.WalkSpeed = settings.speedForce
    end
    if settings.jump then
        humanoid.UseJumpPower = true
        humanoid.JumpPower = settings.jumpForce
    end
    if settings.invisible then
        applyInvisible()
    end
    if refreshUI then
        refreshUI()
    end
end

----------------------------------------------------------------------
-- 4. INTERFACE
----------------------------------------------------------------------

-- Cria uma instância já com propriedades; Parent é definido por último
local function make(className, props, parent)
    local inst = Instance.new(className)
    for k, v in pairs(props) do
        inst[k] = v
    end
    if parent then
        inst.Parent = parent
    end
    return inst
end

local function addCorner(inst, radius)
    return make("UICorner", { CornerRadius = UDim.new(0, radius) }, inst)
end

-- Cria uma seção (painel com título) dentro da área de rolagem
local function createSection(parent, name, titleText, accent, order)
    local frame = make("Frame", {
        Name = name .. "Section",
        LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = COLORS.panel,
        BorderSizePixel = 0,
    }, parent)
    addCorner(frame, 8)
    make("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
    }, frame)
    make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, frame)
    make("TextLabel", {
        Name = name .. "Title",
        LayoutOrder = 0,
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = accent,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, frame)
    return { frame = frame, accent = accent, order = 0 }
end

local function addToSection(section, inst)
    section.order += 1
    inst.LayoutOrder = section.order
    inst.Parent = section.frame
end

-- Linha com texto + botão ON/OFF
-- handler(novoEstado) aplica a função; settingKey é a chave em `settings`
local function createToggle(section, labelText, settingKey, handler)
    local row = make("Frame", {
        Name = settingKey .. "Row",
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1,
    })
    make("TextLabel", {
        Name = settingKey .. "Label",
        Size = UDim2.new(1, -80, 1, 0),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = COLORS.text,
        Font = Enum.Font.Gotham,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local button = make("TextButton", {
        Name = settingKey .. "Toggle",
        Size = UDim2.fromOffset(70, 28),
        Position = UDim2.new(1, -70, 0.5, -14),
        BackgroundColor3 = COLORS.off,
        Text = "OFF",
        TextColor3 = COLORS.white,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        AutoButtonColor = false,
    }, row)
    addCorner(button, 6)
    addToSection(section, row)

    button.Activated:Connect(function()
        handler(not settings[settingKey])
        refreshUI()
    end)

    table.insert(widgets, function()
        local on = settings[settingKey]
        button.Text = on and "ON" or "OFF"
        button.BackgroundColor3 = on and COLORS.on or COLORS.off
    end)
end

-- Slider moderno (mouse e toque). onChanged(valor) é chamado em tempo real.
local function createSlider(section, settingKey, minV, maxV, onChanged)
    local row = make("Frame", {
        Name = settingKey .. "SliderRow",
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundTransparency = 1,
    })
    local valueLabel = make("TextLabel", {
        Name = settingKey .. "Value",
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        Text = "Força: " .. settings[settingKey],
        TextColor3 = COLORS.text,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local trackBar = make("Frame", {
        Name = settingKey .. "SliderTrack",
        Size = UDim2.new(1, -8, 0, 8),
        Position = UDim2.new(0, 4, 0, 28),
        BackgroundColor3 = COLORS.track,
        BorderSizePixel = 0,
    }, row)
    addCorner(trackBar, 4)
    local fill = make("Frame", {
        Name = settingKey .. "SliderFill",
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = section.accent,
        BorderSizePixel = 0,
    }, trackBar)
    addCorner(fill, 4)
    local knob = make("Frame", {
        Name = settingKey .. "SliderKnob",
        Size = UDim2.fromOffset(16, 16),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = COLORS.white,
        BorderSizePixel = 0,
    }, trackBar)
    make("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
    -- Área de clique (maior que a barra, facilita o uso)
    local hit = make("TextButton", {
        Name = settingKey .. "SliderHit",
        Size = UDim2.new(1, 0, 0, 24),
        Position = UDim2.new(0, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, row)
    addToSection(section, row)

    local function setValue(v, fire)
        v = math.clamp(math.floor(v + 0.5), minV, maxV)
        local pct = (v - minV) / (maxV - minV)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, 0, 0.5, 0)
        valueLabel.Text = "Força: " .. v
        if fire then
            onChanged(v)
        end
    end

    local dragging = false
    local function updateFromX(x)
        local pct = math.clamp((x - trackBar.AbsolutePosition.X) / trackBar.AbsoluteSize.X, 0, 1)
        setValue(minV + pct * (maxV - minV), true)
    end

    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            if ui.scroll then
                ui.scroll.ScrollingEnabled = false -- evita rolar a lista enquanto arrasta
            end
            updateFromX(input.Position.X)
        end
    end)
    track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromX(input.Position.X)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            if ui.scroll then
                ui.scroll.ScrollingEnabled = true
            end
        end
    end))

    table.insert(widgets, function()
        setValue(settings[settingKey], false)
    end)
end

-- Texto de ajuda dentro de uma seção
local function createNote(section, name, text)
    local note = make("TextLabel", {
        Name = name,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = COLORS.muted,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    })
    addToSection(section, note)
    return note
end

-- Reseta tudo: desativa funções e restaura valores padrão
local function resetAll()
    setFly(false)
    setSpeed(false)
    setJump(false)
    setInvisible(false)
    setESP(false)

    settings.flyForce = CONFIG.FLY.default
    settings.speedForce = CONFIG.SPEED.default
    settings.jumpForce = CONFIG.JUMP.default
    settings.nameESP = true
    settings.distanceESP = true
    settings.boxESP = true

    refreshUI()
end

local function createUI()
    local screenGui = make("ScreenGui", {
        Name = CONFIG.GUI_NAME,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, playerGui)
    ui.gui = screenGui

    -- Janela principal
    local mainFrame = make("Frame", {
        Name = "MainFrame",
        Size = UDim2.fromOffset(CONFIG.MENU_WIDTH, 420),
        Position = UDim2.new(0.5, -CONFIG.MENU_WIDTH / 2, 0.5, -210),
        BackgroundColor3 = COLORS.background,
        BorderSizePixel = 0,
        Active = true,
    }, screenGui)
    addCorner(mainFrame, 10)
    make("UIStroke", { Color = COLORS.purple, Thickness = 1.5, Transparency = 0.45 }, mainFrame)

    -- Barra de título (também serve para arrastar a janela)
    local titleBar = make("Frame", {
        Name = "TitleBar",
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = COLORS.titleBar,
        BorderSizePixel = 0,
    }, mainFrame)
    addCorner(titleBar, 10)
    make("TextLabel", {
        Name = "Title",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "LUNAR XV2 HUB",
        TextColor3 = COLORS.purple,
        Font = Enum.Font.GothamBold,
        TextSize = 18,
    }, titleBar)
    local closeBtn = make("TextButton", {
        Name = "CloseButton",
        Size = UDim2.fromOffset(30, 30),
        Position = UDim2.new(1, -35, 0.5, -15),
        BackgroundColor3 = COLORS.off,
        Text = "X",
        TextColor3 = COLORS.white,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
    }, titleBar)
    addCorner(closeBtn, 6)
    closeBtn.Activated:Connect(function()
        screenGui.Enabled = false -- reabra com F9
    end)

    -- Arrastar a janela pela barra de título (mouse e toque)
    local draggingWindow, dragStart, startPos = false, nil, nil
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingWindow = true
            dragStart = input.Position
            startPos = mainFrame.Position
        end
    end)
    track(UserInputService.InputChanged:Connect(function(input)
        if draggingWindow and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingWindow = false
        end
    end))

    -- Área de rolagem com todas as seções
    local scroll = make("ScrollingFrame", {
        Name = "Scroll",
        Size = UDim2.new(1, -20, 1, -103), -- 48 (topo) + 55 (rodapé)
        Position = UDim2.new(0, 10, 0, 48),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 5,
        ScrollBarImageColor3 = COLORS.purple,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    }, mainFrame)
    ui.scroll = scroll
    local listLayout = make("UIListLayout", {
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, scroll)
    make("UIPadding", { PaddingRight = UDim.new(0, 8) }, scroll)

    ---------------- Seção FLY ----------------
    local flySection = createSection(scroll, "Fly", "FLY", COLORS.blue, 1)
    createToggle(flySection, "Ativar voo (WASD / Espaço / Shift)", "fly", setFly)
    createSlider(flySection, "flyForce", CONFIG.FLY.min, CONFIG.FLY.max, function(v)
        settings.flyForce = v
    end)

    ---------------- Seção SPEED ----------------
    local speedSection = createSection(scroll, "Speed", "SPEED", COLORS.green, 2)
    createToggle(speedSection, "Ativar velocidade", "speed", setSpeed)
    createSlider(speedSection, "speedForce", CONFIG.SPEED.min, CONFIG.SPEED.max, function(v)
        settings.speedForce = v -- aplicado em tempo real por maintainStats()
    end)

    ---------------- Seção JUMP ----------------
    local jumpSection = createSection(scroll, "Jump", "JUMP", COLORS.orange, 3)
    createToggle(jumpSection, "Ativar pulo", "jump", setJump)
    createSlider(jumpSection, "jumpForce", CONFIG.JUMP.min, CONFIG.JUMP.max, function(v)
        settings.jumpForce = v -- aplicado em tempo real por maintainStats()
    end)

    ---------------- Seção INVISIBLE ----------------
    local invisSection = createSection(scroll, "Invisible", "INVISIBLE", COLORS.purple, 4)
    createToggle(invisSection, "Ficar invisível", "invisible", setInvisible)
    local invisNote = createNote(
        invisSection,
        "InvisibleNote",
        "Efeito local: apenas você vê a mudança. Outros jogadores continuam te vendo, a menos que o servidor aplique a invisibilidade (script opcional LunarXV2_ServerInvisible)."
    )
    task.spawn(function()
        local bridge = ReplicatedStorage:WaitForChild(CONFIG.BRIDGE_NAME, 3)
        if bridge and invisNote.Parent then
            invisNote.Text = "Sincronizado com o servidor: a invisibilidade é aplicada para todos os jogadores."
        end
    end)

    ---------------- Seção ESP ----------------
    local espSection = createSection(scroll, "ESP", "ESP", COLORS.espAccent, 5)
    createToggle(espSection, "ESP (sistema)", "esp", setESP)
    createToggle(espSection, "Name ESP", "nameESP", function(s)
        settings.nameESP = s
        applyESPOptions()
    end)
    createToggle(espSection, "Distance ESP", "distanceESP", function(s)
        settings.distanceESP = s
        applyESPOptions()
    end)
    createToggle(espSection, "Box ESP", "boxESP", function(s)
        settings.boxESP = s
        applyESPOptions()
    end)

    ---------------- Botão RESET (fixo no rodapé) ----------------
    local resetBtn = make("TextButton", {
        Name = "ResetButton",
        Size = UDim2.fromOffset(140, 35),
        Position = UDim2.new(0.5, -70, 1, -45),
        BackgroundColor3 = Color3.fromRGB(60, 60, 80),
        Text = "RESETAR TUDO",
        TextColor3 = Color3.fromRGB(255, 150, 150),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
    }, mainFrame)
    addCorner(resetBtn, 8)
    resetBtn.Activated:Connect(resetAll)

    ---------------- Tamanho automático do menu ----------------
    local positioned = false
    local function resizeMenu()
        local contentH = listLayout.AbsoluteContentSize.Y
        local camera = workspace.CurrentCamera
        local viewportH = camera and camera.ViewportSize.Y or 700
        local desired = contentH + 48 + 55 + 4
        local height = math.max(200, math.min(desired, viewportH - 40))
        mainFrame.Size = UDim2.fromOffset(CONFIG.MENU_WIDTH, height)
        if not positioned and contentH > 0 then
            positioned = true
            mainFrame.Position = UDim2.new(0.5, -CONFIG.MENU_WIDTH / 2, 0.5, -height / 2)
        end
    end
    listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resizeMenu)
    resizeMenu()

    return screenGui
end

----------------------------------------------------------------------
-- 5. INICIALIZAÇÃO
----------------------------------------------------------------------

refreshUI = function()
    for _, update in ipairs(widgets) do
        update()
    end
end

-- Remove tudo (útil se o script for destruído)
local function destroyHub()
    for _, c in ipairs(connections) do
        c:Disconnect()
    end
    table.clear(connections)
    pcall(resetAll)
    unbindCharacter()
    if ui.gui then
        ui.gui:Destroy()
    end
    if espGui then
        espGui:Destroy()
        espGui = nil
    end
    player:SetAttribute("LunarXV2Loaded", nil)
end

local function initialize()
    -- Remove interface antiga, se existir (evita nomes duplicados)
    local old = playerGui:FindFirstChild(CONFIG.GUI_NAME)
    if old then
        old:Destroy()
    end

    createUI()
    refreshUI()

    -- Hotkey para abrir/fechar o menu
    track(UserInputService.InputBegan:Connect(function(input)
        if UserInputService:GetFocusedTextBox() then
            return
        end
        if table.find(CONFIG.TOGGLE_KEYS, input.KeyCode) and ui.gui then
            ui.gui.Enabled = not ui.gui.Enabled
        end
    end))

    -- Voo (RenderStepped para ficar sincronizado com a câmera)
    track(RunService.RenderStepped:Connect(flyStep))

    -- Speed/Jump em tempo real + atualização periódica do ESP
    local espTimer = 0
    track(RunService.Heartbeat:Connect(function(dt)
        maintainStats()
        if settings.esp then
            espTimer += dt
            if espTimer >= CONFIG.ESP_REFRESH then
                espTimer = 0
                updateESPLabels()
            end
        end
    end))

    -- Jogadores entrando e saindo (ESP)
    track(Players.PlayerAdded:Connect(function(plr)
        if settings.esp then
            attachPlayer(plr)
        end
    end))
    track(Players.PlayerRemoving:Connect(detachPlayer))

    -- Personagem (respawn / morte)
    track(player.CharacterAdded:Connect(bindCharacter))
    track(player.CharacterRemoving:Connect(unbindCharacter))
    if player.Character then
        task.spawn(bindCharacter, player.Character)
    end

    script.Destroying:Connect(destroyHub)

    print("====================================")
    print("LunarXV2 HUB inicializado!")
    print("Pressione F9 (ou RightControl) para abrir/fechar")
    print("====================================")
end

initialize()
