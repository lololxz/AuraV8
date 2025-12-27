-- ==========================================
-- SISTEMA DE PROTEÇÃO HWID COM EXPIRAÇÃO 24H
-- + AURA V8 PRO COMPLETO (Aimbot + ESP)
-- ==========================================

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Aguardar o jogo carregar
if not game:IsLoaded() then game.Loaded:Wait() end
wait(0.5)

-- Limpeza de instâncias
pcall(function()
    if CoreGui:FindFirstChild("AuraSecurityLoader") then CoreGui.AuraSecurityLoader:Destroy() end
    if CoreGui:FindFirstChild("AuraNotification") then CoreGui.AuraNotification:Destroy() end
    if CoreGui:FindFirstChild("AuraV8Pro") then CoreGui.AuraV8Pro:Destroy() end
end)
wait(0.2)

-- ==========================================
-- MÓDULO DE SEGURANÇA CORE
-- ==========================================
local SecurityModule = {}

function SecurityModule:GetHardwareID()
    local success, hwid = pcall(function()
        return game:GetService("RbxAnalyticsService"):GetClientId()
    end)
    
    if success and hwid and hwid ~= "" then
        return hwid
    end
    
    local playerId = tostring(Players.LocalPlayer.UserId)
    return "HWID_" .. playerId .. "_" .. tostring(tick()):sub(1, 10)
end

function SecurityModule:GenerateKey(hwid)
    local utcTime = os.date("!*t")
    local day = string.format("%02d", utcTime.day)
    local month = string.format("%02d", utcTime.month)
    local year = tostring(utcTime.year)
    local rawString = hwid .. day .. month .. year
    
    local hash = 0
    for i = 1, #rawString do
        hash = (hash + string.byte(rawString, i) * i) % 999999
    end
    
    local keyHash = string.format("%06d", hash)
    return string.format("AURA-%s%s%s-%s", day, month, year, keyHash)
end

function SecurityModule:ValidateKey(hwid, inputKey)
    if not inputKey or inputKey == "" then
        return false, "Chave vazia"
    end
    
    inputKey = string.upper(string.gsub(inputKey, "%s+", ""))
    local validKey = self:GenerateKey(hwid)
    
    if inputKey == validKey then
        return true, "Acesso autorizado"
    end
    
    return false, "Chave inválida ou expirada"
end

-- ==========================================
-- SISTEMA DE NOTIFICAÇÕES
-- ==========================================
local function ShowNotification(message, isSuccess)
    local NotifGui = Instance.new("ScreenGui")
    NotifGui.Name = "AuraNotification"
    NotifGui.Parent = CoreGui
    NotifGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    NotifGui.ResetOnSpawn = false
    
    local Notif = Instance.new("Frame")
    Notif.Size = UDim2.new(0, 350, 0, 70)
    Notif.Position = UDim2.new(1, -370, 0, 20)
    Notif.BackgroundColor3 = isSuccess and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(200, 0, 0)
    Notif.BorderSizePixel = 0
    Notif.Parent = NotifGui
    
    Instance.new("UICorner", Notif).CornerRadius = UDim.new(0, 12)
    
    local NotifText = Instance.new("TextLabel")
    NotifText.Size = UDim2.new(1, -20, 1, 0)
    NotifText.Position = UDim2.new(0, 10, 0, 0)
    NotifText.BackgroundTransparency = 1
    NotifText.Text = message
    NotifText.TextColor3 = Color3.new(1, 1, 1)
    NotifText.Font = Enum.Font.GothamBold
    NotifText.TextSize = 14
    NotifText.TextWrapped = true
    NotifText.Parent = Notif
    
    spawn(function()
        wait(3)
        TweenService:Create(Notif, TweenInfo.new(0.3), {Position = UDim2.new(1, 0, 0, 20)}):Play()
        wait(0.3)
        NotifGui:Destroy()
    end)
end

-- ==========================================
-- INTERFACE DO LOADER
-- ==========================================
local function CreateLoader()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "AuraSecurityLoader"
    ScreenGui.Parent = CoreGui
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.IgnoreGuiInset = true
    
    local Overlay = Instance.new("Frame")
    Overlay.Size = UDim2.new(1, 0, 1, 0)
    Overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Overlay.BackgroundTransparency = 0.4
    Overlay.BorderSizePixel = 0
    Overlay.Parent = ScreenGui
    
    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(0, 450, 0, 380)
    Container.Position = UDim2.new(0.5, -225, 0.5, -190)
    Container.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    Container.BorderSizePixel = 0
    Container.Parent = ScreenGui
    
    local ContainerCorner = Instance.new("UICorner")
    ContainerCorner.CornerRadius = UDim.new(0, 16)
    ContainerCorner.Parent = Container
    
    local ContainerStroke = Instance.new("UIStroke")
    ContainerStroke.Color = Color3.fromRGB(139, 0, 139)
    ContainerStroke.Thickness = 3
    ContainerStroke.Parent = Container
    
    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1, 0, 0, 70)
    Header.BackgroundColor3 = Color3.fromRGB(139, 0, 139)
    Header.BorderSizePixel = 0
    Header.Parent = Container
    
    local HeaderCorner = Instance.new("UICorner")
    HeaderCorner.CornerRadius = UDim.new(0, 16)
    HeaderCorner.Parent = Header
    
    local HeaderTitle = Instance.new("TextLabel")
    HeaderTitle.Size = UDim2.new(1, -30, 0, 30)
    HeaderTitle.Position = UDim2.new(0, 15, 0, 10)
    HeaderTitle.BackgroundTransparency = 1
    HeaderTitle.Text = "🔒 SISTEMA DE AUTENTICAÇÃO"
    HeaderTitle.TextColor3 = Color3.new(1, 1, 1)
    HeaderTitle.Font = Enum.Font.GothamBold
    HeaderTitle.TextSize = 20
    HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
    HeaderTitle.Parent = Header
    
    local HeaderSubtitle = Instance.new("TextLabel")
    HeaderSubtitle.Size = UDim2.new(1, -30, 0, 20)
    HeaderSubtitle.Position = UDim2.new(0, 15, 0, 45)
    HeaderSubtitle.BackgroundTransparency = 1
    HeaderSubtitle.Text = "Proteção HWID • Válido por 24 horas"
    HeaderSubtitle.TextColor3 = Color3.fromRGB(230, 230, 230)
    HeaderSubtitle.Font = Enum.Font.Gotham
    HeaderSubtitle.TextSize = 12
    HeaderSubtitle.TextXAlignment = Enum.TextXAlignment.Left
    HeaderSubtitle.Parent = Header
    
    local Content = Instance.new("Frame")
    Content.Size = UDim2.new(1, -40, 1, -90)
    Content.Position = UDim2.new(0, 20, 0, 80)
    Content.BackgroundTransparency = 1
    Content.BorderSizePixel = 0
    Content.Parent = Container
    
    local HWIDLabel = Instance.new("TextLabel")
    HWIDLabel.Size = UDim2.new(1, 0, 0, 25)
    HWIDLabel.Position = UDim2.new(0, 0, 0, 10)
    HWIDLabel.BackgroundTransparency = 1
    HWIDLabel.Text = "🆔 SEU ID DE HARDWARE"
    HWIDLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    HWIDLabel.Font = Enum.Font.GothamBold
    HWIDLabel.TextSize = 13
    HWIDLabel.TextXAlignment = Enum.TextXAlignment.Left
    HWIDLabel.Parent = Content
    
    local HWIDBox = Instance.new("Frame")
    HWIDBox.Size = UDim2.new(1, 0, 0, 50)
    HWIDBox.Position = UDim2.new(0, 0, 0, 40)
    HWIDBox.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
    HWIDBox.BorderSizePixel = 0
    HWIDBox.Parent = Content
    
    local HWIDCorner = Instance.new("UICorner")
    HWIDCorner.CornerRadius = UDim.new(0, 10)
    HWIDCorner.Parent = HWIDBox
    
    local HWIDText = Instance.new("TextLabel")
    HWIDText.Size = UDim2.new(1, -20, 1, 0)
    HWIDText.Position = UDim2.new(0, 10, 0, 0)
    HWIDText.BackgroundTransparency = 1
    HWIDText.Text = SecurityModule:GetHardwareID()
    HWIDText.TextColor3 = Color3.fromRGB(139, 0, 139)
    HWIDText.Font = Enum.Font.GothamBold
    HWIDText.TextSize = 13
    HWIDText.TextXAlignment = Enum.TextXAlignment.Left
    HWIDText.TextTruncate = Enum.TextTruncate.AtEnd
    HWIDText.Parent = HWIDBox
    
    local CopyButton = Instance.new("TextButton")
    CopyButton.Size = UDim2.new(1, 0, 0, 45)
    CopyButton.Position = UDim2.new(0, 0, 0, 100)
    CopyButton.BackgroundColor3 = Color3.fromRGB(75, 0, 130)
    CopyButton.BorderSizePixel = 0
    CopyButton.Text = "📋 COPIAR ID"
    CopyButton.TextColor3 = Color3.new(1, 1, 1)
    CopyButton.Font = Enum.Font.GothamBold
    CopyButton.TextSize = 14
    CopyButton.AutoButtonColor = false
    CopyButton.Parent = Content
    
    Instance.new("UICorner", CopyButton).CornerRadius = UDim.new(0, 10)
    
    local KeyLabel = Instance.new("TextLabel")
    KeyLabel.Size = UDim2.new(1, 0, 0, 25)
    KeyLabel.Position = UDim2.new(0, 0, 0, 160)
    KeyLabel.BackgroundTransparency = 1
    KeyLabel.Text = "🔑 INSIRA SUA CHAVE DE ACESSO"
    KeyLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    KeyLabel.Font = Enum.Font.GothamBold
    KeyLabel.TextSize = 13
    KeyLabel.TextXAlignment = Enum.TextXAlignment.Left
    KeyLabel.Parent = Content
    
    local KeyInput = Instance.new("TextBox")
    KeyInput.Size = UDim2.new(1, 0, 0, 50)
    KeyInput.Position = UDim2.new(0, 0, 0, 190)
    KeyInput.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
    KeyInput.BorderSizePixel = 0
    KeyInput.Text = ""
    KeyInput.PlaceholderText = "AURA-27122025-123456"
    KeyInput.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
    KeyInput.TextColor3 = Color3.new(1, 1, 1)
    KeyInput.Font = Enum.Font.GothamBold
    KeyInput.TextSize = 14
    KeyInput.ClearTextOnFocus = false
    KeyInput.Parent = Content
    
    Instance.new("UICorner", KeyInput).CornerRadius = UDim.new(0, 10)
    
    local VerifyButton = Instance.new("TextButton")
    VerifyButton.Size = UDim2.new(1, 0, 0, 50)
    VerifyButton.Position = UDim2.new(0, 0, 1, -50)
    VerifyButton.BackgroundColor3 = Color3.fromRGB(139, 0, 139)
    VerifyButton.BorderSizePixel = 0
    VerifyButton.Text = "✓ VERIFICAR ACESSO"
    VerifyButton.TextColor3 = Color3.new(1, 1, 1)
    VerifyButton.Font = Enum.Font.GothamBold
    VerifyButton.TextSize = 16
    VerifyButton.AutoButtonColor = false
    VerifyButton.Parent = Content
    
    Instance.new("UICorner", VerifyButton).CornerRadius = UDim.new(0, 10)
    
    Container.Position = UDim2.new(0.5, -225, 1.5, 0)
    TweenService:Create(Container, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), 
        {Position = UDim2.new(0.5, -225, 0.5, -190)}):Play()
    
    return {
        ScreenGui = ScreenGui,
        Container = Container,
        HWIDText = HWIDText,
        KeyInput = KeyInput,
        CopyButton = CopyButton,
        VerifyButton = VerifyButton
    }
end

-- ==========================================
-- AURA V8 PRO - SCRIPT PRINCIPAL COMPLETO
-- ==========================================
local function LoadMainScript()
    print("========================================")
    print("✓ AURA V8 PRO - CARREGANDO...")
    print("✓ Acesso válido até: " .. os.date("!%d/%m/%Y 23:59 UTC"))
    print("========================================")
    
    ShowNotification("✓ Aura V8 Pro carregado com sucesso!", true)
    wait(0.5)
    
    -- Configurações Globais
    local Settings = {
        Aim = { Enabled = false, FOV = 150, Smooth = 0.15, TeamCheck = true, VisibleCheck = true },
        Visual = { Enabled = false, Names = true, Distance = true, Health = true, TeamCheck = true, MaxDistance = 2000 },
        Page = "Aim"
    }
    
    local function Tween(obj, props, duration)
        TweenService:Create(obj, TweenInfo.new(duration or 0.3, Enum.EasingStyle.Quad), props):Play()
    end
    
    -- Interface Principal
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "AuraV8Pro"
    ScreenGui.Parent = CoreGui
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- Botão Flutuante
    local OpenBtn = Instance.new("TextButton")
    OpenBtn.Size = UDim2.new(0, 60, 0, 60)
    OpenBtn.Position = UDim2.new(0, 15, 0.45, 0)
    OpenBtn.BackgroundColor3 = Color3.fromRGB(139, 0, 139)
    OpenBtn.Text = "⚡"
    OpenBtn.TextColor3 = Color3.new(1,1,1)
    OpenBtn.Font = Enum.Font.GothamBold
    OpenBtn.TextSize = 30
    OpenBtn.BorderSizePixel = 0
    OpenBtn.Parent = ScreenGui
    Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(0, 15)
    
    -- Círculo FOV
    local FOVFrame = Instance.new("Frame")
    FOVFrame.Name = "FOV"
    FOVFrame.BackgroundColor3 = Color3.fromRGB(139, 0, 139)
    FOVFrame.BackgroundTransparency = 0.95
    FOVFrame.Visible = false
    FOVFrame.BorderSizePixel = 0
    FOVFrame.Parent = ScreenGui
    Instance.new("UICorner", FOVFrame).CornerRadius = UDim.new(1, 0)
    local FOVStroke = Instance.new("UIStroke")
    FOVStroke.Color = Color3.fromRGB(200, 0, 200)
    FOVStroke.Thickness = 2
    FOVStroke.Parent = FOVFrame
    
    -- Painel Principal
    local Main = Instance.new("Frame")
    Main.Size = UDim2.new(0, 420, 0, 480)
    Main.Position = UDim2.new(0.5, -210, 0.5, -240)
    Main.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    Main.Visible = false
    Main.Active = true
    Main.Draggable = true
    Main.BorderSizePixel = 0
    Main.Parent = ScreenGui
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)
    local MainStroke = Instance.new("UIStroke")
    MainStroke.Color = Color3.fromRGB(139, 0, 139)
    MainStroke.Thickness = 2
    MainStroke.Parent = Main
    
    -- Barra de Título
    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1, 0, 0, 50)
    TitleBar.BackgroundColor3 = Color3.fromRGB(139, 0, 139)
    TitleBar.BorderSizePixel = 0
    TitleBar.Parent = Main
    Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 12)
    
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -80, 1, 0)
    Title.Position = UDim2.new(0, 15, 0, 0)
    Title.Text = "⚡ AURA V8 PRO"
    Title.TextColor3 = Color3.new(1,1,1)
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 20
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.BackgroundTransparency = 1
    Title.Parent = TitleBar
    
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 40, 0, 40)
    CloseBtn.Position = UDim2.new(1, -45, 0, 5)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    CloseBtn.Text = "×"
    CloseBtn.TextColor3 = Color3.new(1,1,1)
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.TextSize = 24
    CloseBtn.BorderSizePixel = 0
    CloseBtn.Parent = TitleBar
    Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)
    
    -- Sistema de Abas
    local TabBar = Instance.new("Frame")
    TabBar.Size = UDim2.new(1, -20, 0, 45)
    TabBar.Position = UDim2.new(0, 10, 0, 60)
    TabBar.BackgroundTransparency = 1
    TabBar.BorderSizePixel = 0
    TabBar.Parent = Main
    
    local function CreateTab(name, icon, xPos, targetPage)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0.5, -7, 1, 0)
        btn.Position = UDim2.new(0, xPos, 0, 0)
        btn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.BorderSizePixel = 0
        btn.Parent = TabBar
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = icon .. " " .. name
        label.TextColor3 = Color3.fromRGB(150, 150, 150)
        label.Font = Enum.Font.GothamBold
        label.TextSize = 14
        label.Parent = btn
        
        btn.MouseButton1Click:Connect(function()
            Settings.Page = targetPage
            for _, child in pairs(TabBar:GetChildren()) do
                if child:IsA("TextButton") then
                    Tween(child, {BackgroundColor3 = Color3.fromRGB(25, 25, 30)}, 0.2)
                    if child:FindFirstChild("TextLabel") then
                        child.TextLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
                    end
                end
            end
            Tween(btn, {BackgroundColor3 = Color3.fromRGB(139, 0, 139)}, 0.2)
            label.TextColor3 = Color3.new(1,1,1)
        end)
        
        if targetPage == "Aim" then
            btn.BackgroundColor3 = Color3.fromRGB(139, 0, 139)
            label.TextColor3 = Color3.new(1,1,1)
        end
    end
    
    CreateTab("AIMBOT", "🎯", 0, "Aim")
    CreateTab("VISUAL", "👁️", 210, "Visual")
    
    -- Páginas
    local AimPage = Instance.new("ScrollingFrame")
    AimPage.Size = UDim2.new(1, -20, 1, -125)
    AimPage.Position = UDim2.new(0, 10, 0, 115)
    AimPage.BackgroundTransparency = 1
    AimPage.ScrollBarThickness = 4
    AimPage.ScrollBarImageColor3 = Color3.fromRGB(139, 0, 139)
    AimPage.BorderSizePixel = 0
    AimPage.Parent = Main
    
    local VisualPage = Instance.new("ScrollingFrame")
    VisualPage.Size = UDim2.new(1, -20, 1, -125)
    VisualPage.Position = UDim2.new(0, 10, 0, 115)
    VisualPage.BackgroundTransparency = 1
    VisualPage.ScrollBarThickness = 4
    VisualPage.ScrollBarImageColor3 = Color3.fromRGB(139, 0, 139)
    VisualPage.Visible = false
    VisualPage.BorderSizePixel = 0
    VisualPage.Parent = Main
    
    Instance.new("UIListLayout", AimPage).Padding = UDim.new(0, 8)
    Instance.new("UIListLayout", VisualPage).Padding = UDim.new(0, 8)
    
    -- Componentes
    local function AddToggle(parent, text, icon, callback, default)
        local container = Instance.new("Frame")
        container.Size = UDim2.new(1, 0, 0, 50)
        container.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
        container.BorderSizePixel = 0
        container.Parent = parent
        Instance.new("UICorner", container).CornerRadius = UDim.new(0, 10)
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -70, 1, 0)
        label.Position = UDim2.new(0, 15, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = icon .. " " .. text
        label.TextColor3 = Color3.new(1,1,1)
        label.Font = Enum.Font.GothamSemibold
        label.TextSize = 14
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = container
        
        local toggle = Instance.new("Frame")
        toggle.Size = UDim2.new(0, 45, 0, 25)
        toggle.Position = UDim2.new(1, -55, 0.5, -12.5)
        toggle.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
        toggle.BorderSizePixel = 0
        toggle.Parent = container
        Instance.new("UICorner", toggle).CornerRadius = UDim.new(1, 0)
        
        local circle = Instance.new("Frame")
        circle.Size = UDim2.new(0, 21, 0, 21)
        circle.Position = UDim2.new(0, 2, 0.5, -10.5)
        circle.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
        circle.BorderSizePixel = 0
        circle.Parent = toggle
        Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)
        
        local state = default or false
        if state then
            toggle.BackgroundColor3 = Color3.fromRGB(139, 0, 139)
            circle.Position = UDim2.new(1, -23, 0.5, -10.5)
            callback(state)
        end
        
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 1, 0)
        btn.BackgroundTransparency = 1
        btn.Text = ""
        btn.BorderSizePixel = 0
        btn.Parent = container
        
        btn.MouseButton1Click:Connect(function()
            state = not state
            callback(state)
            if state then
                Tween(toggle, {BackgroundColor3 = Color3.fromRGB(139, 0, 139)}, 0.2)
                Tween(circle, {Position = UDim2.new(1, -23, 0.5, -10.5)}, 0.2)
            else
                Tween(toggle, {BackgroundColor3 = Color3.fromRGB(40, 40, 45)}, 0.2)
                Tween(circle, {Position = UDim2.new(0, 2, 0.5, -10.5)}, 0.2)
            end
        end)
    end
    
    local function AddSlider(parent, text, icon, min, max, default, callback)
        local container = Instance.new("Frame")
        container.Size = UDim2.new(1, 0, 0, 65)
        container.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
        container.BorderSizePixel = 0
        container.Parent = parent
        Instance.new("UICorner", container).CornerRadius = UDim.new(0, 10)
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -20, 0, 25)
        label.Position = UDim2.new(0, 10, 0, 5)
        label.BackgroundTransparency = 1
        label.Text = icon .. " " .. text .. ": " .. default
        label.TextColor3 = Color3.new(1,1,1)
        label.Font = Enum.Font.GothamSemibold
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = container
        
        local sliderBg = Instance.new("Frame")
        sliderBg.Size = UDim2.new(1, -20, 0, 6)
        sliderBg.Position = UDim2.new(0, 10, 1, -15)
        sliderBg.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
        sliderBg.BorderSizePixel = 0
        sliderBg.Parent = container
        Instance.new("UICorner", sliderBg).CornerRadius = UDim.new(1, 0)
        
        local sliderFill = Instance.new("Frame")
        sliderFill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
        sliderFill.BackgroundColor3 = Color3.fromRGB(139, 0, 139)
        sliderFill.BorderSizePixel = 0
        sliderFill.Parent = sliderBg
        Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(1, 0)
        
        local dragging = false
        local function update(input)
            local pos = math.clamp((input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
            local value = math.floor(min + (max - min) * pos)
            sliderFill.Size = UDim2.new(pos, 0, 1, 0)
            label.Text = icon .. " " .. text .. ": " .. value
            callback(value)
        end
        
        sliderBg.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                update(input)
            end
        end)
        
        UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        
        UIS.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                update(input)
            end
        end)
        callback(default)
    end
    
    -- Configurações Aimbot
    AddToggle(AimPage, "Ativar Aimbot", "🎯", function(v) Settings.Aim.Enabled = v end)
    AddToggle(AimPage, "Mostrar FOV", "⭕", function(v) FOVFrame.Visible = v end)
    AddToggle(AimPage, "Team Check", "👥", function(v) Settings.Aim.TeamCheck = v end, true)
    AddToggle(AimPage, "Visible Check", "👁️", function(v) Settings.Aim.VisibleCheck = v end, true)
    AddSlider(AimPage, "FOV Size", "📐", 50, 400, 150, function(v) Settings.Aim.FOV = v end)
    AddSlider(AimPage, "Smoothness", "🎚️", 1, 50, 15, function(v) Settings.Aim.Smooth = v / 100 end)
    
    -- Configurações Visuais
    AddToggle(VisualPage, "Ativar ESP", "👁️", function(v) Settings.Visual.Enabled = v end)
    AddToggle(VisualPage, "Mostrar Nomes", "📛", function(v) Settings.Visual.Names = v end, true)
    AddToggle(VisualPage, "Mostrar Distância", "📏", function(v) Settings.Visual.Distance = v end, true)
    AddToggle(VisualPage, "Mostrar Vida", "❤️", function(v) Settings.Visual.Health = v end, true)
    AddToggle(VisualPage, "Team Check", "👥", function(v) Settings.Visual.TeamCheck = v end, true)
    AddSlider(VisualPage, "Distância Máxima", "🔭", 100, 2000, 500, function(v) Settings.Visual.MaxDistance = v end)
    
    -- Eventos de UI
    OpenBtn.MouseButton1Click:Connect(function()
        Main.Visible = not Main.Visible
    end)
    
    CloseBtn.MouseButton1Click:Connect(function()
        Main.Visible = false
    end)
    
    -- Lógica do Aimbot
    local function GetClosestPlayer()
        local target, shortest = nil, Settings.Aim.FOV
        local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
        
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
                if Settings.Aim.TeamCheck and p.Team == LocalPlayer.Team then continue end
                
                local pos, onScreen = Camera:WorldToViewportPoint(p.Character.Head.Position)
                if onScreen then
                    local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if dist < shortest then
                        shortest = dist
                        target = p.Character.Head
                    end
                end
            end
        end
        return target
    end
    
    -- Loop de Renderização
    RunService.RenderStepped:Connect(function()
        -- Controle de Páginas
        AimPage.Visible = (Settings.Page == "Aim")
        VisualPage.Visible = (Settings.Page == "Visual")
        
        -- Atualizar FOV
        if FOVFrame.Visible then
            FOVFrame.Size = UDim2.new(0, Settings.Aim.FOV * 2, 0, Settings.Aim.FOV * 2)
            FOVFrame.Position = UDim2.new(0.5, -Settings.Aim.FOV, 0.5, -Settings.Aim.FOV)
        end
        
        -- Aimbot Ativo
        if Settings.Aim.Enabled then
            local target = GetClosestPlayer()
            if target then
                Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, target.Position), Settings.Aim.Smooth)
            end
        end
    end)
    
    -- Sistema ESP (Corrigido e Otimizado)
    local ESPConnections = {}
    
    local function RemoveESP(playerName)
        local id = "ESP_" .. playerName
        local existing = CoreGui:FindFirstChild(id)
        if existing then
            existing:Destroy()
        end
        if ESPConnections[playerName] then
            ESPConnections[playerName]:Disconnect()
            ESPConnections[playerName] = nil
        end
    end
    
    local function CreateESP(p)
        if p == LocalPlayer then return end
        
        -- Remover ESP anterior se existir
        RemoveESP(p.Name)
        
        local id = "ESP_" .. p.Name
        
        ESPConnections[p.Name] = RunService.RenderStepped:Connect(function()
            if not Settings.Visual.Enabled then
                local existing = CoreGui:FindFirstChild(id)
                if existing then existing:Destroy() end
                return
            end
            
            if not p.Character or not p.Character:FindFirstChild("HumanoidRootPart") or not p.Character:FindFirstChild("Humanoid") then
                local existing = CoreGui:FindFirstChild(id)
                if existing then existing:Destroy() end
                return
            end
            
            -- Team Check
            if Settings.Visual.TeamCheck and p.Team and LocalPlayer.Team and p.Team == LocalPlayer.Team then
                local existing = CoreGui:FindFirstChild(id)
                if existing then existing:Destroy() end
                return
            end
            
            local hrp = p.Character.HumanoidRootPart
            local humanoid = p.Character.Humanoid
            local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            local dist = (Camera.CFrame.Position - hrp.Position).Magnitude
            
            if onScreen and dist < Settings.Visual.MaxDistance then
                local existing = CoreGui:FindFirstChild(id)
                
                if not existing then
                    existing = Instance.new("BillboardGui")
                    existing.Name = id
                    existing.AlwaysOnTop = true
                    existing.Size = UDim2.new(0, 200, 0, 80)
                    existing.StudsOffset = Vector3.new(0, 2, 0)
                    existing.Parent = CoreGui
                    
                    local label = Instance.new("TextLabel")
                    label.Name = "ESPLabel"
                    label.Size = UDim2.new(1, 0, 1, 0)
                    label.BackgroundTransparency = 1
                    label.TextColor3 = Color3.new(1, 1, 1)
                    label.Font = Enum.Font.GothamBold
                    label.TextSize = 14
                    label.TextStrokeTransparency = 0.5
                    label.TextStrokeColor3 = Color3.new(0, 0, 0)
                    label.Parent = existing
                end
                
                existing.Adornee = hrp
                
                -- Construir texto do ESP
                local content = ""
                if Settings.Visual.Names then
                    content = p.Name
                end
                if Settings.Visual.Health and humanoid then
                    local hp = math.floor(humanoid.Health)
                    local maxHp = math.floor(humanoid.MaxHealth)
                    content = content .. "\n❤️ " .. hp .. "/" .. maxHp
                end
                if Settings.Visual.Distance then
                    content = content .. "\n📏 " .. math.floor(dist) .. "m"
                end
                
                existing.ESPLabel.Text = content
            else
                local existing = CoreGui:FindFirstChild(id)
                if existing then
                    existing:Destroy()
                end
            end
        end)
    end
    
    -- Criar ESP para jogadores existentes
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            CreateESP(p)
        end
    end
    
    -- Criar ESP para novos jogadores
    Players.PlayerAdded:Connect(function(p)
        wait(1) -- Aguardar character spawnar
        CreateESP(p)
    end)
    
    -- Remover ESP quando jogador sai
    Players.PlayerRemoving:Connect(function(p)
        RemoveESP(p.Name)
    end)
    
    -- Recriar ESP quando character respawna
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            p.CharacterAdded:Connect(function()
                wait(0.5)
                CreateESP(p)
            end)
        end
    end
    
    print("✅ Aura V8 Pro Totalmente Ativado!")
end

-- ==========================================
-- INICIALIZAÇÃO DO SISTEMA
-- ==========================================
print("========================================")
print("INICIANDO SISTEMA DE PROTEÇÃO HWID...")
print("========================================")

local currentHWID = SecurityModule:GetHardwareID()
print("HWID: " .. currentHWID)
print("Chave válida para hoje: " .. SecurityModule:GenerateKey(currentHWID))
print("Válido até: " .. os.date("!%d/%m/%Y 23:59 UTC"))
print("========================================")

local UI = CreateLoader()

-- Eventos
UI.CopyButton.MouseButton1Click:Connect(function()
    pcall(function()
        setclipboard(currentHWID)
    end)
    ShowNotification("✓ HWID copiado para área de transferência!", true)
end)

UI.VerifyButton.MouseButton1Click:Connect(function()
    local inputKey = UI.KeyInput.Text
    
    UI.VerifyButton.Text = "VERIFICANDO..."
    UI.VerifyButton.BackgroundColor3 = Color3.fromRGB(100, 100, 0)
    
    wait(0.5)
    
    local isValid, message = SecurityModule:ValidateKey(currentHWID, inputKey)
    
    if isValid then
        UI.VerifyButton.Text = "✓ ACESSO AUTORIZADO"
        UI.VerifyButton.BackgroundColor3 = Color3.fromRGB(0, 180, 0)
        
        wait(1)
        
        TweenService:Create(UI.Container, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), 
            {Position = UDim2.new(0.5, -225, -1, 0)}):Play()
        
        wait(0.5)
        UI.ScreenGui:Destroy()
        
        LoadMainScript()
    else
        UI.VerifyButton.Text = "✗ CHAVE INVÁLIDA"
        UI.VerifyButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
        ShowNotification("✗ " .. message .. "\nVerifique com o administrador.", false)
        
        wait(2)
        UI.VerifyButton.Text = "✓ VERIFICAR ACESSO"
        UI.VerifyButton.BackgroundColor3 = Color3.fromRGB(139, 0, 139)
    end
end)

print("✓ Interface carregada! Aguardando validação...")