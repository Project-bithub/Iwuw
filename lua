local BUTTON_TEXT = "ภาพกากแต่ลื่น"
local BUTTON_SIZE = UDim2.new(0, 140, 0, 30)
local BUTTON_POSITION = UDim2.new(0, 10, 0, 60) 
local GRAY_COLOR = Color3.fromRGB(128, 128, 128)
local GRAY_MATERIAL = Enum.Material.SmoothPlastic

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
if not player then return end

local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ภาพกากแต่ลื่น"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

local button = Instance.new("TextButton")
button.Name = "ToggleButton"
button.Size = BUTTON_SIZE
button.Position = BUTTON_POSITION
button.AnchorPoint = Vector2.new(0, 0)
button.Text = BUTTON_TEXT
button.Font = Enum.Font.SourceSansSemibold
button.TextSize = 14
button.BackgroundTransparency = 0.2
button.BorderSizePixel = 0
button.AutoButtonColor = true
button.Parent = screenGui

local originalParts = {}
local savedSkies = {}
local originalAmbient = {
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
}

local applied = false

local function collectAndApply()
    for _, c in ipairs(Lighting:GetChildren()) do
        if c:IsA("Sky") then
            table.insert(savedSkies, c)
            c.Parent = nil
        end
    end

    Lighting.Ambient = GRAY_COLOR
    Lighting.OutdoorAmbient = Color3.fromRGB(110, 110, 110)

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            if not originalParts[obj] then
                originalParts[obj] = {
                    Color = obj.Color,
                    Material = obj.Material,
                    Transparency = obj.Transparency,
                }
            end
            obj.Color = GRAY_COLOR
            obj.Material = GRAY_MATERIAL
            obj.Transparency = 0
        end
    end
end

local function restore()
    for _, sky in ipairs(savedSkies) do
        if not sky.Parent then
            sky.Parent = Lighting
        end
    end
    savedSkies = {}

    Lighting.Ambient = originalAmbient.Ambient
    Lighting.OutdoorAmbient = originalAmbient.OutdoorAmbient

    for part, props in pairs(originalParts) do
        if part and part.Parent then
            pcall(function()
                part.Color = props.Color
                part.Material = props.Material
                part.Transparency = props.Transparency or 0
            end)
        end
    end
    originalParts = {}
end

local addedConn
local function watchNewParts(enable)
    if enable then
        addedConn = workspace.DescendantAdded:Connect(function(desc)
            if desc:IsA("BasePart") and applied then
                if not originalParts[desc] then
                    originalParts[desc] = {
                        Color = desc.Color,
                        Material = desc.Material,
                        Transparency = desc.Transparency,
                    }
                end
                desc.Color = GRAY_COLOR
                desc.Material = GRAY_MATERIAL
                desc.Transparency = 0
            end
        end)
    else
        if addedConn then
            addedConn:Disconnect()
            addedConn = nil
        end
    end
end

button.MouseButton1Click:Connect(function()
    if not applied then
        collectAndApply()
        applied = true
        button.Text = BUTTON_TEXT .. " (เปิด)"
    else
        restore()
        applied = false
        button.Text = BUTTON_TEXT
    end
    watchNewParts(applied)
end)

print("ภาพกากแต่ลื่นเปิดละไอสัสส")
