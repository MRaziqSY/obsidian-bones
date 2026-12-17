--!strict
-- Gray-box hint for the sample loop. Player-facing text goes through a LocalizationTable once the loop is proven.
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "LoopHint"
gui.ResetOnSpawn = false

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, 0, 0, 36)
label.BackgroundTransparency = 0.5
label.TextScaled = true
label.Text = "Collect yellow orbs, bring them to the blue base. A full load gives a bonus."
label.Parent = gui

gui.Parent = player:WaitForChild("PlayerGui")
