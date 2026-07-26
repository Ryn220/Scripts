local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

if CoreGui:FindFirstChild("TeleportGui") then
    CoreGui.TeleportGui:Destroy()
end
if player.PlayerGui:FindFirstChild("TeleportGui") then
    player.PlayerGui.TeleportGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TeleportGui"
screenGui.ResetOnSpawn = false
local success = pcall(function()
    screenGui.Parent = CoreGui
end)
if not success then
    screenGui.Parent = player:WaitForChild("PlayerGui")
end

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 200, 0, 115)
mainFrame.Position = UDim2.new(0.5, -100, 0.70, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 14)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(60, 60, 80)
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "TitleLabel"
titleLabel.Size = UDim2.new(1, 0, 0, 25)
titleLabel.Position = UDim2.new(0, 0, 0, 5)
titleLabel.BackgroundTransparency = 1
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 16
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Text = "Dog Race"
titleLabel.Parent = mainFrame

local button = Instance.new("TextButton")
button.Name = "AutofarmButton"
button.Size = UDim2.new(0, 170, 0, 40)
button.Position = UDim2.new(0.5, -85, 0, 33)
button.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.TextSize = 15
button.Font = Enum.Font.GothamBold
button.Text = "Autofarm: OFF"
button.AutoButtonColor = false
button.Parent = mainFrame

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 10)
uiCorner.Parent = button

local buttonStroke = Instance.new("UIStroke")
buttonStroke.Color = Color3.fromRGB(80, 80, 100)
buttonStroke.Thickness = 1.5
buttonStroke.Parent = button

local creditLabel = Instance.new("TextLabel")
creditLabel.Name = "CreditLabel"
creditLabel.Size = UDim2.new(1, -10, 0, 15)
creditLabel.Position = UDim2.new(0, 5, 1, -18)
creditLabel.BackgroundTransparency = 1
creditLabel.TextColor3 = Color3.fromRGB(120, 120, 140)
creditLabel.TextSize = 10
creditLabel.Font = Enum.Font.GothamMedium
creditLabel.Text = "made by Ryn0x"
creditLabel.TextXAlignment = Enum.TextXAlignment.Right
creditLabel.Parent = mainFrame

local userToggledOn = false
local previouslyActiveGuis = {}

local function getWinGates()
    local areas = workspace:FindFirstChild("Areas")
    if areas then
        local area1 = areas:FindFirstChild("Area_1")
        if area1 then
            return area1:FindFirstChild("WinGates")
        end
    end
    return nil
end

local function clickButtons()
    local pGui = player:FindFirstChild("PlayerGui")
    if pGui then
        local homeGui = pGui:FindFirstChild("HomeGui")
        if homeGui then
            local rightFrame = homeGui:FindFirstChild("RightFrame")
            if rightFrame then
                local autoFightButton = rightFrame:FindFirstChild("AutoFightButton")
                if autoFightButton then
                    for _, connection in ipairs(getconnections(autoFightButton.MouseButton1Click)) do
                        connection:Fire()
                    end
                    for _, connection in ipairs(getconnections(autoFightButton.Activated)) do
                        connection:Fire()
                    end
                end
                
                local autoTrainButton = rightFrame:FindFirstChild("AutoTrainButton")
                if autoTrainButton then
                    for _, connection in ipairs(getconnections(autoTrainButton.MouseButton1Click)) do
                        connection:Fire()
                    end
                    for _, connection in ipairs(getconnections(autoTrainButton.Activated)) do
                        connection:Fire()
                    end
                end
            end
        end
    end
end

local function removeConfetti()
    local pGui = player:FindFirstChild("PlayerGui")
    if pGui then
        for _, gui in ipairs(pGui:GetDescendants()) do
            if gui:IsA("ParticleEmitter") or gui.Name:lower():find("confetti") or gui.Name:lower():find("particle") then
                gui:Destroy()
            end
        end
    end
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("ParticleEmitter") and (obj.Name:lower():find("confetti") or obj.Name:lower():find("firework")) then
            obj:Destroy()
        end
    end
end

button.MouseButton1Click:Connect(function()
    userToggledOn = not userToggledOn
    local pGui = player:FindFirstChild("PlayerGui")
    
    if userToggledOn then
        button.Text = "Autofarm: ON"
        button.BackgroundColor3 = Color3.fromRGB(0, 140, 60)
        buttonStroke.Color = Color3.fromRGB(0, 220, 90)
        
        previouslyActiveGuis = {}
        if pGui then
            for _, gui in ipairs(pGui:GetChildren()) do
                if gui:IsA("ScreenGui") and gui ~= screenGui then
                    if gui.Enabled then
                        table.insert(previouslyActiveGuis, gui)
                        gui.Enabled = false
                    end
                end
            end
        end
        
        clickButtons()
    else
        button.Text = "Autofarm: OFF"
        button.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
        buttonStroke.Color = Color3.fromRGB(80, 80, 100)
        
        for _, gui in ipairs(previouslyActiveGuis) do
            if gui and gui.Parent then
                gui.Enabled = true
            end
        end
        previouslyActiveGuis = {}
        
        clickButtons()
    end
end)

RunService.RenderStepped:Connect(function()
    removeConfetti()
    
    if not userToggledOn then return end
    
    local character = player.Character
    if not character then return end
    
    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    
    if humanoidRootPart and humanoid and humanoid.Health > 0 then
        local winGates = getWinGates()
        if winGates then
            local targetCFrame = nil
            for _, child in ipairs(winGates:GetDescendants()) do
                if child:IsA("BasePart") then
                    child.CFrame = CFrame.new(0, 9999, 0)
                    child.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    child.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                    targetCFrame = child.CFrame
                end
            end
            
            for _, child in ipairs(winGates:GetChildren()) do
                if child:IsA("Model") and child.PrimaryPart then
                    child:SetPrimaryPartCFrame(CFrame.new(0, 9999, 0))
                    targetCFrame = child.PrimaryPart.CFrame
                end
            end
            
            if targetCFrame then
                humanoidRootPart.CFrame = targetCFrame
                humanoidRootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                humanoidRootPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
            end
        end
    end
end)