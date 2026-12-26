-- StarterGui > Frames > AdminPanel > LocalScript
-- Nazuna Nanakusa Scripts
-- Script For Roblox Studio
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
local iconIds = {
    "87904382333146", "91810049334303", "110005165330443",
    "97879301713120", "76750421257271", "91824145598725", "131339884662641",
}
local mint = Color3.fromRGB(149, 240, 201)
local ink = Color3.fromRGB(13, 35, 30)
local paper = Color3.fromRGB(237, 244, 243)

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

local function detectExecutor()
    local name, version = "---", "---"

    if typeof(identifyexecutor) == "function" then
        local ok, n, v = pcall(identifyexecutor)
        if ok and n and n ~= "" then
            name = n
            version = (v and v ~= "") and v or "---"
        end
    end

    if name == "---" and typeof(getexecutorname) == "function" then
        local ok, n = pcall(getexecutorname)
        if ok and n and n ~= "" then
            name = n
        end
    end

    if name == "---" then
        if syn and syn.request then name = "Synapse X"; version = syn.version or "---"
        elseif KRNL_LOADED then name = "KRNL"; version = KRNL_VERSION or "---"
        elseif Fluxus then name = "Fluxus"; version = Fluxus.Version or "---"
        elseif isexecutorclosure and getscriptbytecode then name = "Script-Ware"
        elseif oxygenui then name = "Oxygen U"
        elseif wrapasync and Codex then name = "Codex"; version = Codex.Version or "---"
        elseif queue_on_teleport and not syn then name = "Delta"
        elseif WebSocket and getconnections then name = "Comet"
        end
    end

    return name, version
end

-- ============================================================
-- TABLA DE COLORES Y ANIMACIONES
-- ============================================================
local EXECUTOR_COLORS = {
    -- 用户指定
    ["Xeno"] = { color = Color3.fromRGB(255, 70, 70), anim = "none" },
    ["Lynx"] = { color = Color3.fromRGB(255, 235, 80), anim = "showoff" },

    -- 免费/开源 → 暗褐/灰暗
    ["Delta"] = { color = Color3.fromRGB(150, 130, 110), anim = "none" },
    ["Codex"] = { color = Color3.fromRGB(150, 130, 110), anim = "none" },
    ["Solara"] = { color = Color3.fromRGB(150, 130, 110), anim = "none" },
    ["Arceus X"] = { color = Color3.fromRGB(150, 130, 110), anim = "none" },
    ["Arceus X Neo"] = { color = Color3.fromRGB(150, 130, 110), anim = "none" },
    ["JJSploit"] = { color = Color3.fromRGB(150, 130, 110), anim = "none" },
    ["Oxygen U"] = { color = Color3.fromRGB(150, 130, 110), anim = "none" },
    ["Comet"] = { color = Color3.fromRGB(150, 130, 110), anim = "none" },
    ["Hydrogen"] = { color = Color3.fromRGB(150, 130, 110), anim = "none" },
    ["Vega X"] = { color = Color3.fromRGB(150, 130, 110), anim = "none" },
    ["Electron"] = { color = Color3.fromRGB(150, 130, 110), anim = "none" },

    -- 月费订阅 → 亮绿 + 轻脉冲
    ["Wave"] = { color = Color3.fromRGB(100, 255, 150), anim = "pulse" },
    ["SynapseZ"] = { color = Color3.fromRGB(100, 255, 150), anim = "pulse" },
    ["Synapse Z"] = { color = Color3.fromRGB(100, 255, 150), anim = "pulse" },
    ["Seliware"] = { color = Color3.fromRGB(100, 255, 150), anim = "pulse" },
    ["Potassium"] = { color = Color3.fromRGB(100, 255, 150), anim = "pulse" },
    ["Nezur"] = { color = Color3.fromRGB(100, 255, 150), anim = "pulse" },

    -- 付费终身 → 亮金 + 轻炫耀
    ["MacSploit"] = { color = Color3.fromRGB(255, 235, 80), anim = "showoff" },
    ["Synapse X"] = { color = Color3.fromRGB(255, 235, 80), anim = "showoff" },
    ["Script-Ware"] = { color = Color3.fromRGB(255, 235, 80), anim = "showoff" },
    ["KRNL"] = { color = Color3.fromRGB(255, 235, 80), anim = "showoff" },
    ["Fluxus"] = { color = Color3.fromRGB(255, 235, 80), anim = "showoff" },
}

local function getExecutorStyle(name)
    if EXECUTOR_COLORS[name] then return EXECUTOR_COLORS[name] end
    local lower = name:lower()
    for key, style in pairs(EXECUTOR_COLORS) do
        if key:lower() == lower or lower:find(key:lower(), 1, true) then
            return style
        end
    end
    return { color = Color3.fromRGB(255, 255, 255), anim = "none" }
end


-- UI settings: sizes are logical pixels; responsive scaling never enlarges them.
local UI = { Width = 360, Height = 184, Header = 52, Scale = 1,
    BackgroundTransparency = 0.12, IntroFadeSeconds = 3 }
local connections = {}
local function track(connection)
    table.insert(connections, connection)
    return connection
end
local previous = pg:FindFirstChild("NazunaGUI")
if previous then previous:Destroy() end
local screen = make("ScreenGui", pg, {
    Name = "NazunaGUI", ResetOnSpawn = false, DisplayOrder = 100,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local root = make("Frame", screen, {
    Name = "SafeArea", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
})
screen.Destroying:Connect(function()
    for _, connection in ipairs(connections) do connection:Disconnect() end
    if characterImageConnection then
        characterImageConnection:Disconnect()
        characterImageConnection = nil
    end
end)
local function stroke(object, color, transparency)
    return make("UIStroke", object, {Color = color, Thickness = 1,
        Transparency = transparency or 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
end
local function label(parent, name, text, position, size, color, textSize)
    return make("TextLabel", parent, {
        Name = name, Text = text, Position = position, Size = size,
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Font = Enum.Font.GothamMedium, TextSize = textSize or 13,
        TextColor3 = color or paper, TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
    })
end
local function fitText(object, maximum)
    object.TextScaled = true
    make("UITextSizeConstraint", object, {MinTextSize = 8, MaxTextSize = maximum})
end
local function safeScale(width, height)
    local size = root.AbsoluteSize
    return math.max(0.1, math.min(UI.Scale, 1, (size.X - 24) / width, (size.Y - 24) / height))
end

-- Every candidate is rendered at its actual display size, inside its destination.
-- Preloading is only an optimization; visibility never waits on an invisible cache probe.
local function imageResource(ids, resourceName)
    local candidates = {}
    for _, id in ipairs(ids) do
        for variant, uri in ipairs({
            "rbxassetid://" .. id,
            "rbxthumb://type=Asset&id=" .. id .. "&w=420&h=420",
            "rbxthumb://type=Asset&id=" .. id .. "&w=150&h=150",
        }) do
            table.insert(candidates, {uri = uri, quality = variant})
            task.spawn(function() pcall(function() ContentProvider:PreloadAsync({uri}) end) end)
        end
    end
    local resource = {}
    function resource:bind(target, transparency)
        target.Image = ""
        target.ImageTransparency = 1
        target.ClipsDescendants = false
        local current
        local bestQuality = math.huge
        for index, entry in ipairs(candidates) do
            local image = make("ImageLabel", target, {
                Name = resourceName .. "Candidate" .. index,
                Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0, 0),
                BackgroundTransparency = 1, Image = entry.uri,
                ImageTransparency = 0.999, ImageColor3 = Color3.new(1, 1, 1),
                Visible = true, ScaleType = target.ScaleType, ZIndex = target.ZIndex + 1,
            })
            local published = false
            local connection
            local function reveal()
                if published or not image.Parent or not image.IsLoaded then return end
                published = true
                if connection then connection:Disconnect() end
                if resourceName == "Background" and entry.quality >= bestQuality then return end
                bestQuality = entry.quality
                if current and current.Parent then
                    current.ImageTransparency = 0.999
                    current:SetAttribute("BaseImageTransparency", 0.999)
                end
                current = image
                local base = transparency or 0
                image:SetAttribute("BaseImageTransparency", base)
                local fade = 0
                local ancestor = image.Parent
                while ancestor do
                    local value = ancestor:GetAttribute("IntroFade")
                    if value then fade = value break end
                    ancestor = ancestor.Parent
                end
                image.ImageTransparency = base + (1 - base) * fade
            end
            connection = track(image:GetPropertyChangedSignal("IsLoaded"):Connect(reveal))
            reveal()
            task.spawn(function()
                pcall(function()
                    ContentProvider:PreloadAsync({image}, function(_, status)
                        if status == Enum.AssetFetchStatus.Failure then
                            warn("[Nazuna UI] " .. resourceName .. ": could not load " .. entry.uri)
                        end
                    end)
                end)
                if image.Parent then reveal() end
            end)
        end
    end
    return resource
end
local logoResource = imageResource(iconIds, "Logo")


local intro = make("Frame", root, {
    Name = "Intro", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(430, 330),
    BackgroundTransparency = 1, BorderSizePixel = 0,
})

local introScale = make("UIScale", intro, {Scale = safeScale(430, 330)})
local introResize = track(root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    if intro.Parent then introScale.Scale = safeScale(430, 330) end
end))
local logoHolder = make("Frame", intro, {
    Name = "Logo", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromOffset(215, 112), Size = UDim2.fromOffset(144, 144),
    BackgroundTransparency = 1, ClipsDescendants = false, ZIndex = 3,
})
local logo = make("ImageLabel", logoHolder, {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    ImageTransparency = 0, Image = "rbxassetid://76750421257271",
    Visible = true, ZIndex = 4, ScaleType = Enum.ScaleType.Fit,
})
logoResource:bind(logo, 0, 0.18)
local logoScale = make("UIScale", logoHolder, {Scale = 0.45})
logoHolder.Rotation = 35
local logoEntrance = TweenService:Create(logoScale,
    TweenInfo.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1})
logoEntrance:Play()
animate(logoHolder, 0.9, {Rotation = -360})
local textPlate = make("Frame", intro, {
    Name = "TextContrast", Position = UDim2.fromOffset(28, 187),
    Size = UDim2.fromOffset(374, 140), BackgroundColor3 = Color3.fromRGB(8, 12, 18),
    BackgroundTransparency = 0.12, BorderSizePixel = 0, ZIndex = 2,
})
corner(textPlate, 16)
local title = label(intro, "Title", "Nazuna Script", UDim2.fromOffset(40, 204), UDim2.fromOffset(350, 40), paper, 30)
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Center
title.TextTransparency = 0
title.TextColor3 = Color3.new(1, 1, 1)
title.TextStrokeColor3 = Color3.new(0, 0, 0)
title.TextStrokeTransparency = 0.15
local execName, execVersion = detectExecutor()
local style = getExecutorStyle(execName)
-- Separate labels: executor colors never tint the title or the detection caption.
local detectedLabel = label(intro, "DetectionCaption", "Exploit detected", UDim2.fromOffset(40, 251), UDim2.fromOffset(350, 19), Color3.fromRGB(242, 246, 250), 13)
detectedLabel.TextXAlignment = Enum.TextXAlignment.Center
detectedLabel.TextTransparency = 0
detectedLabel.Font = Enum.Font.GothamBold
detectedLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
detectedLabel.TextStrokeTransparency = 0.2
local executorInfo = make("Frame", intro, {
    Name = "ExecutorInfo", Position = UDim2.fromOffset(40, 274),
    Size = UDim2.fromOffset(350, 42), BackgroundTransparency = 1, ZIndex = 4,
})
-- Independent, centered lines preserve the exact executor color without a biased text split.
local nameLabel = label(executorInfo, "ExecutorName", tostring(execName), UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 21), style.color, 14)
local versionLabel = label(executorInfo, "ExecutorVersion", "Ver: " .. tostring(execVersion), UDim2.fromOffset(0, 23), UDim2.new(1, 0, 0, 17), style.color, 11)
for _, text in ipairs({nameLabel, versionLabel}) do
    text.TextXAlignment = Enum.TextXAlignment.Center
    fitText(text, text == nameLabel and 14 or 11)
    text.TextTransparency = 0
    text.TextStrokeColor3 = Color3.new(0, 0, 0)
    text.TextStrokeTransparency = 0.1
    text.Font = Enum.Font.GothamBold
end
local titleScale = make("UIScale", title, {Scale = 0.95})
-- Intro begins immediately; these delays only stagger the visible animation.
animate(title, 0.45, {TextTransparency = 0, Position = UDim2.fromOffset(40, 194)})
animate(titleScale, 0.5, {Scale = 1})
task.delay(0.12, function()
    if not intro.Parent then return end
    animate(detectedLabel, 0.35, {TextTransparency = 0})
    for _, text in ipairs({nameLabel, versionLabel}) do animate(text, 0.4, {TextTransparency = 0}) end
end)
local introClosing = false
if style.anim == "pulse" then
    task.spawn(function()
        while intro.Parent and not introClosing do
            for _, text in ipairs({nameLabel, versionLabel}) do animate(text, 0.6, {TextTransparency = 0.04}) end
            task.wait(0.6)
            if not intro.Parent or introClosing then break end
            for _, text in ipairs({nameLabel, versionLabel}) do animate(text, 0.6, {TextTransparency = 0}) end
            task.wait(0.6)
        end
    end)
elseif style.anim == "showoff" then
    local infoScale = make("UIScale", executorInfo, {Scale = 0.96})
    animate(infoScale, 0.7, {Scale = 1})
end
task.wait(1.15)
if not screen.Parent then return end
introClosing = true
-- Fade the actual rendered objects, avoiding a CanvasGroup texture for the logo.
local opacity = make("NumberValue", intro, {Name = "Fade", Value = 0})
for _, object in ipairs(intro:GetDescendants()) do
    if object:IsA("GuiObject") then
        object:SetAttribute("BaseBackgroundTransparency", object.BackgroundTransparency)
    end
    if object:IsA("ImageLabel") and object:GetAttribute("BaseImageTransparency") == nil then
        object:SetAttribute("BaseImageTransparency", object.ImageTransparency)
    end
    if object:IsA("TextLabel") then
        object:SetAttribute("BaseTextTransparency", 0)
        object:SetAttribute("BaseStrokeTransparency", object.TextStrokeTransparency)
    end
end
track(opacity.Changed:Connect(function(value)
    intro:SetAttribute("IntroFade", value)
    for _, object in ipairs(intro:GetDescendants()) do
        local function fading(attribute, property)
            local base = object:GetAttribute(attribute)
            if base ~= nil then object[property] = base + (1 - base) * value end
        end
        if object:IsA("GuiObject") then fading("BaseBackgroundTransparency", "BackgroundTransparency") end
        if object:IsA("ImageLabel") then fading("BaseImageTransparency", "ImageTransparency") end
        if object:IsA("TextLabel") then
            fading("BaseTextTransparency", "TextTransparency")
            fading("BaseStrokeTransparency", "TextStrokeTransparency")
        end
    end
end))
local fade = TweenService:Create(opacity, TweenInfo.new(UI.IntroFadeSeconds, Enum.EasingStyle.Linear), {Value = 1})
fade:Play()
fade.Completed:Wait()
introResize:Disconnect()
intro:Destroy()
if not screen.Parent then return end

local panel = make("Frame", root, {
    Name = "MainFrame", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(UI.Width, UI.Height),
    BackgroundColor3 = Color3.fromRGB(17, 25, 32), BorderSizePixel = 0,
    ClipsDescendants = true,
})
corner(panel, 16)
stroke(panel, Color3.fromRGB(119, 169, 156), 0.58)
local panelScale = make("UIScale", panel, {Scale = safeScale(UI.Width, UI.Height)})
local bgImage = make("ImageLabel", panel, {
    Name = "Background", Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1, Image = "rbxassetid://117154391152025",
    ImageTransparency = 0, ImageColor3 = Color3.new(1, 1, 1), Visible = true,
    ScaleType = Enum.ScaleType.Crop, ZIndex = 0,
})
-- Match the original: the image is visible immediately with no full-panel dark veil.
task.spawn(function() pcall(function() ContentProvider:PreloadAsync({bgImage}) end) end)
local titleBar = make("Frame", panel, {
    Name = "TitleBar", Size = UDim2.new(1, -48, 0, UI.Header),
    BackgroundColor3 = Color3.fromRGB(12, 12, 18),
    BackgroundTransparency = 0.25, Active = true, ZIndex = 5,
})
local badge = make("ImageLabel", titleBar, {
    Position = UDim2.fromOffset(16, 12), Size = UDim2.fromOffset(28, 28),
    BackgroundTransparency = 1, Image = "", ImageTransparency = 1, ScaleType = Enum.ScaleType.Fit,
})
logoResource:bind(badge, 0, 0.18)
local headerTitle = label(titleBar, "Brand", brand, UDim2.fromOffset(54, 10), UDim2.new(1, -62, 0, 20), paper, 14)
headerTitle.Font = Enum.Font.GothamBold
fitText(headerTitle, 14)
label(titleBar, "Subtitle", "Nazuna Script", UDim2.fromOffset(54, 30), UDim2.new(1, -62, 0, 14), Color3.fromRGB(151, 176, 176), 10)
local minimize = make("TextButton", panel, {
    Name = "Minimize", Position = UDim2.new(1, -48, 0, 4), Size = UDim2.fromOffset(44, 44),
    Text = "−", TextColor3 = paper, TextSize = 24, Font = Enum.Font.GothamMedium,
    BackgroundTransparency = 1, ZIndex = 6,
})
local body = make("Frame", panel, {
    Name = "Content", Position = UDim2.fromOffset(0, UI.Header),
    Size = UDim2.new(1, 0, 0, UI.Height - UI.Header), BackgroundTransparency = 1, ZIndex = 4,
})
make("Frame", body, {Size = UDim2.new(1, -36, 0, 1), Position = UDim2.fromOffset(18, 0),
    BackgroundColor3 = mint, BackgroundTransparency = 0.8, BorderSizePixel = 0})
local op = label(body, "OP", "OP", UDim2.fromOffset(20, 17), UDim2.fromOffset(40, 20), mint, 14)
op.Font = Enum.Font.GothamBold
local unlock = make("TextButton", body, {
    Name = "ShowCharacterImages", Position = UDim2.fromOffset(20, 58), Size = UDim2.new(1, -40, 0, 48),
    BackgroundColor3 = mint, TextColor3 = ink, Text = "Mostrar CharacterImage",
    Font = Enum.Font.GothamBold, TextSize = 14, ZIndex = 5,
})
corner(unlock, 10)
fitText(unlock, 14)
make("UIPadding", unlock, {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)})
make("UIGradient", unlock, {Rotation = 12, Color = ColorSequence.new(Color3.fromRGB(191, 255, 227), Color3.fromRGB(127, 221, 194))})

local minimized = false
local sizeTween
local function clampPanel()
    local area = root.AbsoluteSize
    if area.X <= 0 or area.Y <= 0 then return end
    local half = panel.AbsoluteSize / 2
    local position = panel.Position
    local x = area.X * position.X.Scale + position.X.Offset
    local y = area.Y * position.Y.Scale + position.Y.Offset
    local minX, minY = half.X + 8, half.Y + 8
    panel.Position = UDim2.fromOffset(
        math.clamp(x, math.min(minX, area.X / 2), math.max(area.X - minX, area.X / 2)),
        math.clamp(y, math.min(minY, area.Y / 2), math.max(area.Y - minY, area.Y / 2)))
end
minimize.Activated:Connect(function()
    minimized = not minimized
    minimize.Text = minimized and "+" or "−"
    body.Visible = not minimized
    if sizeTween then sizeTween:Cancel() end
    sizeTween = animate(panel, 0.22, {Size = UDim2.fromOffset(UI.Width, minimized and UI.Header or UI.Height)})
    sizeTween.Completed:Connect(clampPanel)
end)
local dragInput, dragStart, origin
local function stopDrag() dragInput = nil end
titleBar.InputBegan:Connect(function(input)
    if dragInput then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        clampPanel()
        dragInput, dragStart, origin = input, input.Position, panel.Position
    end
end)
track(UserInputService.InputChanged:Connect(function(input)
    if not dragInput then return end
    local mouse = dragInput.UserInputType == Enum.UserInputType.MouseButton1
    if input == dragInput or (mouse and input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        panel.Position = origin + UDim2.fromOffset(delta.X, delta.Y)
        clampPanel()
    end
end))
track(UserInputService.InputEnded:Connect(function(input)
    if input == dragInput then stopDrag() end
end))
track(UserInputService.WindowFocusReleased:Connect(stopDrag))
track(root:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    stopDrag()
    panelScale.Scale = safeScale(UI.Width, UI.Height)
    task.defer(function() if panel.Parent then clampPanel() end end)
end))
track(panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(clampPanel))
clampPanel()
local function notify(message, success)
    local old = screen:FindFirstChild("Toast")
    if old then old:Destroy() end
    local toast = make("CanvasGroup", screen, {
        Name = "Toast", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -20),
        Size = UDim2.new(1, -32, 0, 56), BackgroundColor3 = Color3.fromRGB(20, 32, 38),
        BorderSizePixel = 0, GroupTransparency = 1, ZIndex = 10,
    })
    make("UISizeConstraint", toast, {MaxSize = Vector2.new(360, 56)})
    corner(toast, 12)
    local text = label(toast, "Message", message, UDim2.fromOffset(16, 6), UDim2.new(1, -32, 1, -12), success and mint or paper, 12)
    text.TextWrapped = true
    text.TextXAlignment = Enum.TextXAlignment.Center
    animate(toast, 0.2, {GroupTransparency = 0})
    task.delay(2.5, function()
        if not toast.Parent then return end
        animate(toast, 0.3, {GroupTransparency = 1}).Completed:Wait()
        if toast.Parent then toast:Destroy() end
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
