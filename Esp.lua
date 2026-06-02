-- ============================================
-- esp
-- ============================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local ESP = {
    Enabled = true,
    TeamCheck = true,
    Box = true,
    Name = true,
    HealthBar = true,
    Tracers = true,
    Distance = true,
    Chams = true,
    BoxColor = Color3.fromRGB(255, 0, 0),
    ChamsColor = Color3.fromRGB(255, 0, 0),
}

local drawings = {}
local highlights = {}

print("ESP Loading...")

-- Try to load Linoria (most popular)
local success, Library = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/Library.lua"))()
end)

local Window
if success and Library then
    Window = Library:CreateWindow({Title = "CoolGUI's ESP", Center = true, AutoShow = true})
    local Tab = Window:AddTab("ESP")
    local Left = Tab:AddLeftGroupbox("Toggles")
    local Right = Tab:AddRightGroupbox("Features")

    Left:AddToggle("Enabled", {Text = "ESP Enabled", Default = true, Callback = function(v) ESP.Enabled = v end})
    Left:AddToggle("TeamCheck", {Text = "Team Check", Default = true, Callback = function(v) ESP.TeamCheck = v end})

    Right:AddToggle("Box", {Text = "Box ESP", Default = true, Callback = function(v) ESP.Box = v end})
    Right:AddToggle("Name", {Text = "Name ESP", Default = true, Callback = function(v) ESP.Name = v end})
    Right:AddToggle("HealthBar", {Text = "Health Bar", Default = true, Callback = function(v) ESP.HealthBar = v end})
    Right:AddToggle("Tracers", {Text = "Tracers", Default = true, Callback = function(v) ESP.Tracers = v end})
    Right:AddToggle("Distance", {Text = "Distance", Default = true, Callback = function(v) ESP.Distance = v end})
    Right:AddToggle("Chams", {Text = "Chams", Default = true, Callback = function(v) ESP.Chams = v end})
    
    print("✅ Menu Loaded with Linoria")
else
    print("⚠️ Menu library failed, using RightShift toggle instead")
end

-- ==================== ESP CORE ====================
local function createDrawings(player)
    drawings[player] = {
        Box = Drawing.new("Square"),
        Name = Drawing.new("Text"),
        HealthBar = Drawing.new("Square"),
        HealthOutline = Drawing.new("Square"),
        Tracer = Drawing.new("Line")
    }
    for _, v in pairs(drawings[player]) do
        v.Visible = false
        v.Transparency = 1
    end
    drawings[player].Box.Thickness = 2
    drawings[player].Name.Size = 14
    drawings[player].Name.Center = true
    drawings[player].Name.Outline = true
end

local function updateESP()
    if not ESP.Enabled then return end
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        
        local char = player.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then
            if drawings[player] then
                for _, v in pairs(drawings[player]) do v.Visible = false end
            end
            continue
        end

        local root = char.HumanoidRootPart
        local head = char:FindFirstChild("Head")
        local hum = char:FindFirstChild("Humanoid")
        if not head then continue end

        local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
        if not onScreen then continue end

        if not drawings[player] then createDrawings(player) end
        local d = drawings[player]

        if ESP.TeamCheck and player.Team == LocalPlayer.Team then
            for _, v in pairs(d) do v.Visible = false end
            continue
        end

        local top = Camera:WorldToViewportPoint(head.Position + Vector3.new(0,2,0))
        local bottom = Camera:WorldToViewportPoint(root.Position - Vector3.new(0,3,0))
        local height = bottom.Y - top.Y
        local width = height / 2.2

        -- Box
        if ESP.Box then
            d.Box.Size = Vector2.new(width, height)
            d.Box.Position = Vector2.new(pos.X - width/2, top.Y)
            d.Box.Color = ESP.BoxColor
            d.Box.Visible = true
        else
            d.Box.Visible = false
        end

        -- Name + Distance
        if ESP.Name then
            local dist = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") 
                and math.floor((root.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude) or 0
            d.Name.Text = player.Name .. (ESP.Distance and " ["..dist.."]" or "")
            d.Name.Position = Vector2.new(pos.X, top.Y - 22)
            d.Name.Visible = true
        else
            d.Name.Visible = false
        end

        -- Health
        if ESP.HealthBar and hum then
            local hp = hum.Health / hum.MaxHealth
            d.HealthOutline.Size = Vector2.new(4, height)
            d.HealthOutline.Position = Vector2.new(pos.X - width/2 - 6, top.Y)
            d.HealthOutline.Visible = true

            d.HealthBar.Size = Vector2.new(2, height * hp)
            d.HealthBar.Position = Vector2.new(pos.X - width/2 - 5, top.Y + height*(1-hp))
            d.HealthBar.Color = Color3.fromHSV(hp*0.3, 1, 1)
            d.HealthBar.Visible = true
        else
            d.HealthBar.Visible = false
            d.HealthOutline.Visible = false
        end

        -- Tracer
        if ESP.Tracers then
            d.Tracer.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
            d.Tracer.To = Vector2.new(pos.X, pos.Y + height/2)
            d.Tracer.Color = ESP.BoxColor
            d.Tracer.Visible = true
        else
            d.Tracer.Visible = false
        end
    end
end

local function updateChams()
    if not ESP.Chams or not ESP.Enabled then
        for _, hl in pairs(highlights) do hl:Destroy() end
        highlights = {}
        return
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local char = player.Character
        if not char then continue end

        if not highlights[player] then
            local hl = Instance.new("Highlight")
            hl.FillColor = ESP.ChamsColor
            hl.OutlineColor = Color3.new(1,1,1)
            hl.FillTransparency = 0.5
            hl.Adornee = char
            hl.Parent = char
            highlights[player] = hl
        end
    end
end

RunService.RenderStepped:Connect(function()
    updateESP()
    updateChams()
end)

-- Toggle with RightShift
game:GetService("UserInputService").InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.RightShift then
        ESP.Enabled = not ESP.Enabled
        print("ESP Toggled: " .. tostring(ESP.Enabled))
    end
end)

print("✅ESP Loaded!")
