
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- UI LIBRARY
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("MM2 FIXED FARM", "DarkTheme")
local MainTab = Window:NewTab("Main Menu")
local Section = MainTab:NewSection("Auto Farm Settings")

_G.AutoFarm = false
_G.Noclip = false
local FarmSpeed = 30 
local VerticalOffset = -4.0 
local MaxFarmDistance = 100 -- Prevents character from flying into the void from Lobby

-- NOCLIP LOGIC
RunService.Stepped:Connect(function()
    if _G.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

-- ANTI-STUCK (BodyVelocity)
local function ManagePhysics(state)
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    if state then
        local bv = root:FindFirstChild("FarmVelocity") or Instance.new("BodyVelocity")
        bv.Name = "FarmVelocity"
        bv.Velocity = Vector3.new(0, 0, 0)
        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        bv.Parent = root
    else
        if root:FindFirstChild("FarmVelocity") then root.FarmVelocity:Destroy() end
    end
end

-- GET NEAREST COIN
local function GetNearestCoin()
    local Character = LocalPlayer.Character
    local Root = Character and Character:FindFirstChild("HumanoidRootPart")
    if not Root then return nil end

    local Coins = workspace:FindFirstChild("CoinContainer", true)
    local Closest, MinDist = nil, MaxFarmDistance 

    if Coins then
        for _, v in pairs(Coins:GetChildren()) do
            if v:IsA("BasePart") then
                local Dist = (Root.Position - v.Position).Magnitude
                if Dist < MinDist then
                    MinDist = Dist
                    Closest = v
                end
            end
        end
    end
    return Closest
end

-- TWEEN MOVEMENT
local function MoveTo(targetCFrame)
    local character = LocalPlayer.Character
    if character and character:FindFirstChild("HumanoidRootPart") then
        local part = character.HumanoidRootPart
        local offsetCFrame = targetCFrame * CFrame.new(0, VerticalOffset, 0)
        local distance = (part.Position - offsetCFrame.p).Magnitude
        local info = TweenInfo.new(distance / FarmSpeed, Enum.EasingStyle.Linear)
        local tween = TweenService:Create(part, info, {CFrame = offsetCFrame})
        tween:Play()
        return tween
    end
end

-- UI TOGGLE (ENGLISH LABELS)
Section:NewToggle("Enable Auto-Farm", "Underground Mode with Lobby Protection", function(state)
    _G.AutoFarm = state
    _G.Noclip = state
    ManagePhysics(state)
    
    task.spawn(function()
        while _G.AutoFarm do
            task.wait(0.2)
            local nearest = GetNearestCoin()
            
            if nearest and _G.AutoFarm then
                local move = MoveTo(nearest.CFrame)
                if move then
                    move.Completed:Wait() 
                    task.wait(0.1)
                end
            else
                -- Waits if coins are too far (Lobby) or match hasn't started
                task.wait(1)
            end
        end
    end)
end)

-- SPEED SLIDER (Max 30)
Section:NewSlider("Farm Speed", "Max 30 - Higher speed increases kick risk", 30, 5, function(s)
    FarmSpeed = s
end)

-- UTILITY SECTION
local Section2 = MainTab:NewSection("Utility")
Section2:NewButton("Enable Anti-AFK", "Prevents disconnection for being idle", function()
    local vu = game:GetService("VirtualUser")
    LocalPlayer.Idled:Connect(function()
        vu:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
        task.wait(1)
        vu:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    end)
    print("System: Anti-AFK Activated")
end)

print("------------------------------------------")
print("MM2 ENGLISH SCRIPT LOADED SUCCESSFULLY")
print("Settings: Speed 30 | Lobby Protection: ON")
print("------------------------------------------")
