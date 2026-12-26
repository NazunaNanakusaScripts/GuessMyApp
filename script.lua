-- Open Source
-- Nazuna Nanakusa Scripts
local Players = game:GetService("Players")
local player = Players.LocalPlayer
if game.PlaceId ~= 79096589808390 then
    player:Kick("Wrong Game!")
    return
end

local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local pg = player:WaitForChild("PlayerGui")
local brand = "Nazuna Nanakusa"
local iconIds = {"91824145598725", "76750421257271"}
local mint = Color3.fromRGB(160, 235, 190)
local ink = Color3.fromRGB(12, 28, 18)
local paper = Color3.fromRGB(241, 245, 246)

local function make(className, parent, props)
    local obj = Instance.new(className)
    for key, value in pairs(props) do
        obj[key] = value
    end
    obj.Parent = parent
    return obj
end

local function corner(obj, radius)
    make("UICorner", obj, {CornerRadius = UDim.new(0, radius)})
end

local function animate(obj, duration, props)
    local tween = TweenService:Create(obj, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
    tween:Play()
    return tween
end

local Workspace = game:GetService("Workspace")
local TARGET_NAME = "CharacterImage"
local characterImageConnection

local function makeVisible(object)
    if object.Name ~= TARGET_NAME then
        return false
    end

    if object:IsA("GuiObject") then
        object.Visible = true
        if object:IsA("ImageLabel") or object:IsA("ImageButton") then
            object.ImageTransparency = 0
        end
    elseif object:IsA("BillboardGui") or object:IsA("SurfaceGui") then
        object.Enabled = true
    elseif object:IsA("Decal") or object:IsA("Texture") then
        object.Transparency = 0
    elseif object:IsA("BasePart") then
        object.Transparency = 0
    end

    print("[CharacterImage] Detectado:", object:GetFullName())
    return true
end

-- ============================================================
-- CORRECCIÓN: Forzar la carga de imágenes con reintentos
-- ============================================================
local function preloadImage(imageLabel, uri, maxAttempts)
    maxAttempts = maxAttempts or 5
    imageLabel.Image = uri
    for attempt = 1, maxAttempts do
        if not imageLabel.Parent then return false end
        if imageLabel.IsLoaded then return true end
        pcall(function()
            ContentProvider:PreloadAsync({imageLabel})
        end)
        if imageLabel.IsLoaded then return true end
        task.wait(0.25 * attempt)
    end
    return imageLabel.IsLoaded
end

local previous = pg:FindFirstChild("NazunaGUI")
if previous then previous:Destroy() end
local screen = make("ScreenGui", pg, {
    Name = "NazunaGUI", ResetOnSpawn = false, DisplayOrder = 100,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

-- ============================================================
-- ANIMACIÓN DE INTRO MEJORADA (escala + transparencia + rebote)
-- ============================================================
local intro = make("CanvasGroup", screen, {
    Name = "Intro", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -20, 0, 160),
    BackgroundTransparency = 1, GroupTransparency = 0,
})
local introScale = make("UIScale", intro, {Scale = 0.6})
animate(introScale, 0.45, {Scale = 1})

local badge = make("Frame", intro, {
    AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0),
    Size = UDim2.fromOffset(96, 96), BackgroundTransparency = 1, ZIndex = 4,
})
local badgeScale = make("UIScale", badge, {Scale = 0})
animate(badgeScale, 0.5, {Scale = 1})

local title = make("TextLabel", intro, {
    Position = UDim2.fromOffset(0, 60), Size = UDim2.new(1, 0, 0, 38),
    BackgroundTransparency = 1, Text = "Nazuna Script", TextColor3 = paper,
    TextStrokeTransparency = 0.45, Font = Enum.Font.GothamBold, TextSize = 28,
    TextTransparency = 1,
})
animate(title, 0.4, {TextTransparency = 0})

local shownIcon
local headerPadding
local introClosing = false
local function requestIcon(uri)
    local icon = make("ImageLabel", badge, {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Image = "", ImageTransparency = 1, ScaleType = Enum.ScaleType.Fit,
    })
    local function showWhenReady()
        if shownIcon or not screen.Parent or not icon.IsLoaded then return end
        shownIcon = icon
        if headerPadding then
            headerPadding.PaddingLeft = UDim.new(0, 48)
        elseif not introClosing then
            animate(title, 0.22, {Position = UDim2.fromOffset(0, 106)})
        end
        animate(icon, 0.22, {ImageTransparency = 0})
        print("[Nazuna] Icono mostrado: " .. uri)
    end
    icon:GetPropertyChangedSignal("IsLoaded"):Connect(showWhenReady)

    -- Forzar carga con reintentos
    task.spawn(function()
        local loaded = preloadImage(icon, uri, 5)
        if loaded then
            showWhenReady()
        else
            -- Fallback: intentar con rbxthumb si el asset directo falla
            local id = uri:match("%d+")
            if id then
                local fallbackUri = "rbxthumb://type=Asset&id=" .. id .. "&w=150&h=150"
                preloadImage(icon, fallbackUri, 3)
                showWhenReady()
            end
        end
    end)
end
for _, id in ipairs(iconIds) do
    requestIcon("rbxassetid://" .. id)
end

-- Esperar a que la intro se muestre correctamente antes de cerrarla
task.wait(1.8)
if not screen.Parent then return end
introClosing = true
animate(introScale, 0.28, {Scale = 0.8})
animate(intro, 0.28, {GroupTransparency = 1}).Completed:Wait()
if not screen.Parent then return end
badge.Visible = false
badge.Parent = screen
intro:Destroy()

-- ============================================================
-- PANEL PRINCIPAL CON ANIMACIÓN DE APARICIÓN MEJORADA
-- ============================================================
local panel = make("CanvasGroup", screen, {
    Name = "MainFrame", AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.new(1, -32, 0, 180), Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(16, 18, 23), BorderSizePixel = 0,
    GroupTransparency = 1, ClipsDescendants = true,
})
make("UISizeConstraint", panel, {MaxSize = Vector2.new(420, 180)})
corner(panel, 12)

-- Fondo con imagen forzada
local bgImage = make("ImageLabel", panel, {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    Image = "", ImageTransparency = 0.78,
    ScaleType = Enum.ScaleType.Crop,
})
task.spawn(function()
    preloadImage(bgImage, "rbxassetid://117154391152025", 5)
end)

local titleBar = make("TextLabel", panel, {
    Name = "TitleBar", Size = UDim2.new(1, 0, 0, 44), Active = true,
    BackgroundColor3 = Color3.fromRGB(12, 14, 18), BorderSizePixel = 0,
    Text = brand, TextColor3 = paper, Font = Enum.Font.GothamBold,
    TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
})
headerPadding = make("UIPadding", titleBar, {PaddingLeft = UDim.new(0, shownIcon and 48 or 16)})
badge.AnchorPoint = Vector2.new(0, 0.5)
badge.Size = UDim2.fromOffset(28, 28)
badge.Position = UDim2.fromOffset(12, 22)
badge.Parent = panel
badge.Visible = true

local minimize = make("TextButton", panel, {
    Size = UDim2.fromOffset(44, 44), Position = UDim2.new(1, -44, 0, 0),
    Text = "−", TextColor3 = paper, BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
    TextSize = 22, ZIndex = 4,
})
local op = make("TextLabel", panel, {
    Name = "OP", Position = UDim2.fromOffset(16, 56), Size = UDim2.new(1, -32, 0, 26),
    BackgroundTransparency = 1, Text = "OP", TextColor3 = paper, TextSize = 17,
    Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2,
    TextTransparency = 1,
})
local unlock = make("TextButton", panel, {
    Name = "ShowCharacterImages", Position = UDim2.fromOffset(16, 92),
    Size = UDim2.new(1, -32, 0, 48), BackgroundColor3 = mint, TextColor3 = ink,
    Text = "Mostrar CharacterImage", Font = Enum.Font.GothamBold, TextSize = 16, ZIndex = 2,
    BackgroundTransparency = 1, TextTransparency = 1,
})
corner(unlock, 8)

-- Animación de aparición del panel (escala + transparencia + elementos)
local panelScale = make("UIScale", panel, {Scale = 0.85})
animate(panelScale, 0.4, {Scale = 1})
animate(panel, 0.3, {GroupTransparency = 0})
task.delay(0.25, function()
    if not panel.Parent then return end
    animate(op, 0.3, {TextTransparency = 0})
    animate(unlock, 0.35, {BackgroundTransparency = 0, TextTransparency = 0})
end)

local minimized = false
minimize.Activated:Connect(function()
    minimized = not minimized
    minimize.Text = minimized and "+" or "−"
    op.Visible = not minimized
    unlock.Visible = not minimized
    animate(panel, 0.22, {Size = UDim2.new(1, -32, 0, minimized and 44 or 180)})
end)

local dragInput, dragStart, origin
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragInput, dragStart, origin = input, input.Position, panel.Position
    end
end)
local move = UserInputService.InputChanged:Connect(function(input)
    if not dragInput then return end
    local mouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1
    if input == dragInput or (mouse and input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        panel.Position = origin + UDim2.fromOffset(delta.X, delta.Y)
    end
end)
local release = UserInputService.InputEnded:Connect(function(input)
    if input == dragInput then dragInput = nil end
end)
screen.Destroying:Connect(function()
    move:Disconnect()
    release:Disconnect()
    if characterImageConnection then
        characterImageConnection:Disconnect()
        characterImageConnection = nil
    end
end)

local function notify(message, success)
    local old = screen:FindFirstChild("Toast")
    if old then old:Destroy() end
    local toast = make("TextLabel", screen, {
        Name = "Toast", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12),
        Size = UDim2.new(1, -32, 0, 48), BackgroundColor3 = Color3.fromRGB(21, 24, 30),
        Text = message, TextColor3 = success and mint or paper, TextWrapped = true,
        TextSize = 14, Font = Enum.Font.GothamBold, ZIndex = 8,
    })
    make("UISizeConstraint", toast, {MaxSize = Vector2.new(400, 48)})
    corner(toast, 10)
    animate(toast, 0.2, {Position = UDim2.new(0.5, 0, 1, -26)})
    task.delay(2.5, function()
        if not toast.Parent then return end
        animate(toast, 0.22, {TextTransparency = 1, BackgroundTransparency = 1}).Completed:Wait()
        toast:Destroy()
    end)
end

unlock.Activated:Connect(function()
    if not characterImageConnection then
        characterImageConnection = Workspace.DescendantAdded:Connect(makeVisible)
    end

    local detected = 0
    for _, object in ipairs(Workspace:GetDescendants()) do
        if makeVisible(object) then
            detected += 1
        end
    end

    unlock.Text = "Volver a mostrar CharacterImage"
    notify("CharacterImage: " .. detected .. " delete...", true)
    print("[NazunaScript]: Ready")
end)
