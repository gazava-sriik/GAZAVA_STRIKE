local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

_G.Gazya_ESP = true
_G.Gazya_TeamCheck = true
_G.Gazya_Aimbot = false
_G.Gazya_Smooth = 0.15
_G.Gazya_FOV = 120
_G.Gazya_AutoShoot = false
_G.Gazya_BHop = false

local Window = Rayfield:CreateWindow({
    Name = "Газява Strike",
    LoadingTitle = "Загрузка Газява Strike...",
    LoadingSubtitle = "by Inner",
    Theme = "Dark",
    ConfigurationSaving = {
        Enabled = false,
        FolderName = "GazyaStrike",
        FileName = "Config"
    },
    KeySystem = false
})

local CombatTab = Window:CreateTab("Бой", 4483362458)

CombatTab:CreateToggle({
    Name = "Aimbot (Наведение)",
    CurrentValue = false,
    Flag = "AimbotToggle",
    Callback = function(Value)
        _G.Gazya_Aimbot = Value
    end,
})

CombatTab:CreateSlider({
    Name = "Плавность Aimbot",
    Range = {0.01, 0.5},
    Increment = 0.01,
    Suffix = "x",
    CurrentValue = 0.15,
    Flag = "AimbotSmooth",
    Callback = function(Value)
        _G.Gazya_Smooth = Value
    end,
})

CombatTab:CreateToggle({
    Name = "AutoShoot (Автострельба)",
    CurrentValue = false,
    Flag = "AutoShootToggle",
    Callback = function(Value)
        _G.Gazya_AutoShoot = Value
    end,
})

local VisualsTab = Window:CreateTab("Визуал", 4483362458)

VisualsTab:CreateToggle({
    Name = "ESP (Подсветка)",
    CurrentValue = true,
    Flag = "ESPToggle",
    Callback = function(Value)
        _G.Gazya_ESP = Value
    end,
})

VisualsTab:CreateToggle({
    Name = "Team Check (Не светить своих)",
    CurrentValue = true,
    Flag = "TeamCheckToggle",
    Callback = function(Value)
        _G.Gazya_TeamCheck = Value
    end,
})

local MoveTab = Window:CreateTab("Движение", 4483362458)

MoveTab:CreateToggle({
    Name = "BunnyHop (BHop)",
    CurrentValue = false,
    Flag = "BHopToggle",
    Callback = function(Value)
        _G.Gazya_BHop = Value
    end,
})

local function UpdateESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        
        local char = player.Character
        if not char then continue end
        
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end
        
        if _G.Gazya_TeamCheck and player.Team == LocalPlayer.Team then
            if not hrp:FindFirstChild("GazyaHighlight") then
                local hl = Instance.new("Highlight")
                hl.Name = "GazyaHighlight"
                hl.Adornee = char
                hl.FillColor = Color3.fromRGB(0, 150, 255)
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.5
                hl.Parent = hrp
            end
        elseif not _G.Gazya_TeamCheck or player.Team ~= LocalPlayer.Team then
            if not hrp:FindFirstChild("GazyaHighlight") then
                local hl = Instance.new("Highlight")
                hl.Name = "GazyaHighlight"
                hl.Adornee = char
                hl.FillColor = Color3.fromRGB(255, 0, 0)
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.5
                hl.Parent = hrp
            end
        end
    end
end

local function GetClosestTarget()
    local closest = nil
    local shortestDist = _G.Gazya_FOV
    
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if player.Team == LocalPlayer.Team then continue end
        
        local char = player.Character
        if not char then continue end
        
        local head = char:FindFirstChild("Head")
        if not head then continue end
        
        local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
        if not onScreen then continue end
        
        local mousePos = UserInputService:GetMouseLocation()
        local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
        
        if dist < shortestDist then
            shortestDist = dist
            closest = head
        end
    end
    return closest
end

RunService.RenderStepped:Connect(function()
    if _G.Gazya_ESP then
        UpdateESP()
    else
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local hl = player.Character.HumanoidRootPart:FindFirstChild("GazyaHighlight")
                if hl then hl:Destroy() end
            end
        end
    end
    
    if _G.Gazya_Aimbot then
        local target = GetClosestTarget()
        if target then
            local aimPos = target.Position
            local currentCFrame = Camera.CFrame
            local newCFrame = CFrame.new(currentCFrame.Position, aimPos)
            Camera.CFrame = currentCFrame:Lerp(newCFrame, _G.Gazya_Smooth)
        end
    end
    
    if _G.Gazya_BHop then
        local char = LocalPlayer.Character
        if char then
            local humanoid = char:FindFirstChild("Humanoid")
            if humanoid and humanoid:GetState() ~= Enum.HumanoidStateType.Jumping then
                humanoid.Jump = true
            end
        end
    end
end)

Rayfield:Notify({
    Title = "Газява Strike",
    Content = "Скрипт успешно загружен!",
    Duration = 5
})
