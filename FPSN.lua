
--[[
    FPS N - ANDROID EDITION
    Menu navideño rojo
    Botón flotante arrastrable
    Pausar / Reanudar / Restaurar / Detener
]]

if getgenv().FPSN then
    pcall(getgenv().FPSN.Stop)
end

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local guiParent = player:WaitForChild("PlayerGui")

local FPSN = {
    Active = true,
    Paused = false,
    Saved = {},
    Connections = {},
    Toggles = {
        Shadows = false,
        Particles = false,
        Lights = false,
        PostFX = false
    }
}

getgenv().FPSN = FPSN

local function remember(obj, property)
    FPSN.Saved[obj] = FPSN.Saved[obj] or {}
    if FPSN.Saved[obj][property] == nil then
        FPSN.Saved[obj][property] = obj[property]
    end
end

local function apply()
    if not FPSN.Active or FPSN.Paused then return end

    pcall(function()
        if FPSN.Toggles.Shadows then
            remember(Lighting, "GlobalShadows")
            Lighting.GlobalShadows = false
        end
    end)

    for _, obj in ipairs(game:GetDescendants()) do
        if not FPSN.Active or FPSN.Paused then break end

        pcall(function()
            if obj:IsA("ParticleEmitter") and FPSN.Toggles.Particles then
                remember(obj, "Enabled")
                obj.Enabled = false

            elseif (obj:IsA("PointLight")
                or obj:IsA("SpotLight")
                or obj:IsA("SurfaceLight"))
                and FPSN.Toggles.Lights then

                remember(obj, "Enabled")
                obj.Enabled = false

            elseif obj:IsA("PostEffect") and FPSN.Toggles.PostFX then
                remember(obj, "Enabled")
                obj.Enabled = false
            end
        end)
    end
end

function FPSN.Restore()
    for obj, properties in pairs(FPSN.Saved) do
        for property, value in pairs(properties) do
            pcall(function()
                obj[property] = value
            end)
        end
    end

    FPSN.Saved = {}
    FPSN.Toggles = {
        Shadows = false,
        Particles = false,
        Lights = false,
        PostFX = false
    }
end

function FPSN.Stop()
    if not FPSN.Active then return end

    FPSN.Active = false

    for _, connection in ipairs(FPSN.Connections) do
        pcall(function() connection:Disconnect() end)
    end

    FPSN.Restore()

    pcall(function()
        gui:Destroy()
    end)

    if getgenv().FPSN == FPSN then
        getgenv().FPSN = nil
    end
end

-- INTERFAZ

local function create(class, props, parent)
    local object = Instance.new(class)
    for k, v in pairs(props or {}) do
        object[k] = v
    end
    object.Parent = parent
    return object
end

local gui = create("ScreenGui", {
    Name = "FPS_N",
    ResetOnSpawn = false,
    DisplayOrder = 9999
}, guiParent)

local red = Color3.fromRGB(180, 15, 25)
local dark = Color3.fromRGB(35, 5, 8)
local white = Color3.fromRGB(255, 240, 240)

local function round(obj)
    create("UICorner", {
        CornerRadius = UDim.new(0, 12)
    }, obj)
end

local button = create("TextButton", {
    Name = "FloatingButton",
    Size = UDim2.fromOffset(58, 58),
    Position = UDim2.new(0, 18, 0.5, 0),
    BackgroundColor3 = red,
    Text = "❄",
    TextColor3 = white,
    TextSize = 30,
    Font = Enum.Font.GothamBold
}, gui)

round(button)

local panel = create("Frame", {
    Size = UDim2.fromOffset(265, 370),
    Position = UDim2.new(0.5, -132, 0.5, -185),
    BackgroundColor3 = dark,
    Visible = false
}, gui)

round(panel)

create("UIStroke", {
    Color = red,
    Thickness = 2
}, panel)

local title = create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 52),
    BackgroundColor3 = red,
    Text = "❄ FPS N ❄",
    TextColor3 = white,
    TextSize = 23,
    Font = Enum.Font.GothamBold
}, panel)

round(title)

local layout = create("UIListLayout", {
    Padding = UDim.new(0, 7),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder
}, create("Frame", {
    Size = UDim2.new(1, -16, 1, -65),
    Position = UDim2.fromOffset(8, 58),
    BackgroundTransparency = 1
}, panel))

local holder = layout.Parent

local function addButton(label, callback)
    local b = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = red,
        Text = label,
        TextColor3 = white,
        TextSize = 14,
        Font = Enum.Font.GothamBold
    }, holder)

    round(b)

    table.insert(FPSN.Connections, b.Activated:Connect(callback))
    return b
end

local function toggle(name, label)
    FPSN.Toggles[name] = not FPSN.Toggles[name]

    apply()

    return FPSN.Toggles[name]
end

local function refresh()
    -- Los botones muestran su estado mediante sus textos.
end

local controls = {}

controls.Particles = addButton("❄ Partículas: OFF", function()
    local value = toggle("Particles")
    controls.Particles.Text = "❄ Partículas: " .. (value and "ON" or "OFF")
end)

controls.Lights = addButton("✦ Luces: OFF", function()
    local value = toggle("Lights")
    controls.Lights.Text = "✦ Luces: " .. (value and "ON" or "OFF")
end)

controls.Shadows = addButton("☁ Sombras: OFF", function()
    local value = toggle("Shadows")
    controls.Shadows.Text = "☁ Sombras: " .. (value and "ON" or "OFF")
end)

controls.PostFX = addButton("✨ Efectos: OFF", function()
    local value = toggle("PostFX")
    controls.PostFX.Text = "✨ Efectos: " .. (value and "ON" or "OFF")
end)

addButton("⏸ Pausar / Reanudar", function()
    FPSN.Paused = not FPSN.Paused
    if not FPSN.Paused then apply() end
end)

addButton("↻ Restaurar", function()
    FPSN.Restore()
    for name, b in pairs(controls) do
        b.Text = name .. ": OFF"
    end
end)

addButton("✖ DETENER FPS N", function()
    FPSN.Stop()
end)

table.insert(FPSN.Connections, button.Activated:Connect(function()
    panel.Visible = not panel.Visible
end))

-- Arrastrar botón flotante

local dragging = false
local dragStart, startPosition

table.insert(FPSN.Connections, button.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then

        dragging = true
        dragStart = input.Position
        startPosition = button.Position
    end
end))

table.insert(FPSN.Connections, UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement) then

        local delta = input.Position - dragStart

        button.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end))

table.insert(FPSN.Connections, UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end))

print("FPS N iniciado correctamente")
