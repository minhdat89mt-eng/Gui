-- Services
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- Global Toggle State
local ESP_Enabled = false

-- [SECURITY] Metatable Hooking to hide ESP from Game Scripts
local mt = getrawmetatable(game)
local old_index = mt.__index
local old_namecall = mt.__namecall
setreadonly(mt, false)

mt.__index = newcclosure(function(self, key)
    if not checkcaller() and (key == "GlobalESP" or key == "Highlight") then
        return nil
    end
    return old_index(self, key)
end)

mt.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    if not checkcaller() and (method == "Kick" or method == "kick") then
        return nil
    end
    return old_namecall(self, ...)
end)
setreadonly(mt, true)

-- [ESP Logic]
local function updateESP()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local highlight = player.Character:FindFirstChild("GlobalESP")
            if ESP_Enabled then
                if not highlight then
                    highlight = Instance.new("Highlight")
                    highlight.Name = "GlobalESP"
                    highlight.FillColor = Color3.fromRGB(255, 0, 0)
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlight.Adornee = player.Character
                    highlight.Parent = player.Character
                end
            else
                if highlight then highlight:Destroy() end
            end
        end
    end
end

-- [UI CONSTRUCTION]
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SecureMenu"
ScreenGui.Parent = CoreGui -- Hidden from PlayerGui to avoid detection

-- Main Square Button (The Toggle)
local MainBtn = Instance.new("TextButton")
MainBtn.Size = UDim2.new(0, 50, 0, 50)
MainBtn.Position = UDim2.new(0, 20, 0.5, -25)
MainBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
MainBtn.Text = "Menu"
MainBtn.TextColor3 = Color3.new(1, 1, 1)
MainBtn.BorderSizePixel = 2
MainBtn.Parent = ScreenGui

-- The Menu Frame
local MenuFrame = Instance.new("Frame")
MenuFrame.Size = UDim2.new(0, 150, 0, 100)
MenuFrame.Position = UDim2.new(0, 80, 0.5, -50)
MenuFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MenuFrame.Visible = false
MenuFrame.Parent = ScreenGui

-- ESP Toggle Button inside Menu
local ESPBtn = Instance.new("TextButton")
ESPBtn.Size = UDim2.new(0, 130, 0, 40)
ESPBtn.Position = UDim2.new(0, 10, 0, 30)
ESPBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
ESPBtn.Text = "ESP: OFF"
ESPBtn.TextColor3 = Color3.new(1, 1, 1)
ESPBtn.Parent = MenuFrame

-- [BUTTON LOGIC]
local MenuOpened = false

-- Toggle Menu Visibility
MainBtn.MouseButton1Click:Connect(function()
    MenuOpened = not MenuOpened
    MenuFrame.Visible = MenuOpened
end)

-- Toggle ESP Functionality
ESPBtn.MouseButton1Click:Connect(function()
    ESP_Enabled = not ESP_Enabled
    ESPBtn.Text = ESP_Enabled and "ESP: ON" or "ESP: OFF"
    ESPBtn.BackgroundColor3 = ESP_Enabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(60, 60, 60)
    updateESP()
end)

-- Continuous update for new players or respawns
spawn(function()
    while true do
        task.wait(1)
        updateESP()
    end
end)
