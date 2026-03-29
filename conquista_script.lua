-- ============================================================
--  CONQUISTA EL MUNDO - Auto Script
--  By: Tu hermano favorito | Para Delta Executor
-- ============================================================

local RS   = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LP   = Players.LocalPlayer
local UIS  = game:GetService("UserInputService")

-- ══════════════════════════════
--  REMOTES
-- ══════════════════════════════
local PurchaseFactory = RS:WaitForChild("Cities"):WaitForChild("PurchaseFactory")
local PlayerFolder    = RS:WaitForChild("Player")

-- ══════════════════════════════
--  GUARDAR / CARGAR POSICIÓN
-- ══════════════════════════════
local CFG_FILE = "ConquistaMenu.json"

local function guardarPos(x, y)
    pcall(function()
        writefile(CFG_FILE, '{"x":' .. x .. ',"y":' .. y .. '}')
    end)
end

local function cargarPos()
    local ok, data = pcall(function() return readfile(CFG_FILE) end)
    if ok and data then
        local x = tonumber(data:match('"x":([%d%.%-]+)'))
        local y = tonumber(data:match('"y":([%d%.%-]+)'))
        if x and y then return x, y end
    end
    return 100, 100  -- posición por defecto
end

-- ══════════════════════════════
--  GUI
-- ══════════════════════════════
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ConquistaScript"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = LP:WaitForChild("PlayerGui")

-- Marco principal
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 220, 0, 160)
local px, py = cargarPos()
frame.Position = UDim2.new(0, px, 0, py)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = screenGui

-- Bordes redondeados
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

-- Borde de color
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(80, 120, 255)
stroke.Thickness = 1.5
stroke.Parent = frame

-- Título / barra de arrastre
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 30)
titleBar.BackgroundColor3 = Color3.fromRGB(40, 60, 180)
titleBar.BorderSizePixel = 0
titleBar.Parent = frame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 8)
titleCorner.Parent = titleBar

-- Fix: esquinas inferiores del título sin redondear
local titleFix = Instance.new("Frame")
titleFix.Size = UDim2.new(1, 0, 0, 8)
titleFix.Position = UDim2.new(0, 0, 1, -8)
titleFix.BackgroundColor3 = Color3.fromRGB(40, 60, 180)
titleFix.BorderSizePixel = 0
titleFix.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -10, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "🌍 Conquista el Mundo"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 13
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

-- ══════════════════════════════
--  FUNCIÓN: Crear toggle button
-- ══════════════════════════════
local toggleStates = {}

local function crearToggle(texto, posY, callback)
    local btn = Instance.new("Frame")
    btn.Size = UDim2.new(1, -20, 0, 36)
    btn.Position = UDim2.new(0, 10, 0, posY)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    btn.BorderSizePixel = 0
    btn.Parent = frame

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -60, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = texto
    label.TextColor3 = Color3.fromRGB(200, 200, 220)
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = btn

    -- Indicador ON/OFF
    local indicator = Instance.new("TextLabel")
    indicator.Size = UDim2.new(0, 44, 0, 22)
    indicator.Position = UDim2.new(1, -50, 0.5, -11)
    indicator.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
    indicator.BorderSizePixel = 0
    indicator.Text = "OFF"
    indicator.TextColor3 = Color3.fromRGB(255, 255, 255)
    indicator.TextSize = 11
    indicator.Font = Enum.Font.GothamBold
    indicator.Parent = btn

    local indCorner = Instance.new("UICorner")
    indCorner.CornerRadius = UDim.new(0, 5)
    indCorner.Parent = indicator

    local estado = false
    toggleStates[texto] = false

    -- Click en todo el frame
    local clickBtn = Instance.new("TextButton")
    clickBtn.Size = UDim2.new(1, 0, 1, 0)
    clickBtn.BackgroundTransparency = 1
    clickBtn.Text = ""
    clickBtn.Parent = btn

    clickBtn.MouseButton1Click:Connect(function()
        estado = not estado
        toggleStates[texto] = estado
        if estado then
            indicator.Text = "ON"
            indicator.BackgroundColor3 = Color3.fromRGB(40, 180, 80)
            btn.BackgroundColor3 = Color3.fromRGB(25, 40, 35)
        else
            indicator.Text = "OFF"
            indicator.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
            btn.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
        end
        callback(estado)
    end)

    return btn
end

-- ══════════════════════════════
--  ARRASTRAR EL MENÚ
-- ══════════════════════════════
local dragging, dragStart, startPos

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        local newX = startPos.X.Offset + delta.X
        local newY = startPos.Y.Offset + delta.Y
        frame.Position = UDim2.new(0, newX, 0, newY)
        guardarPos(newX, newY)
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- ══════════════════════════════
--  LÓGICA: Obtener país activo
-- ══════════════════════════════
local function obtenerPais()
    for _, v in pairs(PlayerFolder:GetChildren()) do
        if v:IsA("StringValue") and v.Value ~= "" then
            if RS:WaitForChild("Countries"):FindFirstChild(v.Value) then
                return v.Value
            end
        end
    end
    -- Fallback: atributos
    for _, attr in pairs({"Country","SelectedCountry","CountrySelected"}) do
        local val = PlayerFolder:GetAttribute(attr)
        if val and val ~= "" then return val end
    end
    return nil
end

-- ══════════════════════════════
--  LÓGICA: Mejorar fábricas
-- ══════════════════════════════
local fabricaActiva = false

local function loopFabricas()
    while true do
        if fabricaActiva then
            local pais = obtenerPais()
            if pais then
                local ciudadesCarpeta = RS:WaitForChild("Countries")
                    :FindFirstChild(pais) and
                    RS.Countries[pais]:FindFirstChild("Cities")

                if ciudadesCarpeta then
                    for _, ciudad in pairs(ciudadesCarpeta:GetChildren()) do
                        if not fabricaActiva then break end
                        pcall(function()
                            PurchaseFactory:FireServer(ciudad)
                        end)
                        task.wait(1.5)
                    end
                end
            end
        end
        task.wait(3)
    end
end

-- ══════════════════════════════
--  CREAR BOTONES EN EL MENÚ
-- ══════════════════════════════
crearToggle("🏭 Mejora de Fábricas", 38, function(estado)
    fabricaActiva = estado
end)

-- Aquí irán los próximos botones ↓
-- crearToggle("⚔️ Ataque Auto", 82, function(estado) ... end)
-- crearToggle("🔁 Otro Feature", 126, function(estado) ... end)

-- ══════════════════════════════
--  INICIAR LOOPS
-- ══════════════════════════════
task.spawn(loopFabricas)
