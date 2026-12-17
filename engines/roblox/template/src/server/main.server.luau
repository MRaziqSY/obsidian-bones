--!strict
-- Gray-box server for the sample loop: a baseplate, yellow orbs to collect, a blue base to deliver them.
-- Logs the 5 onboarding funnel steps. Roblox sends funnel events only from the server of a PUBLISHED game.
local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loop = require(ReplicatedStorage.Shared.Loop)

local states: { [Player]: Loop.State } = {}
local random = Random.new()

local function grayPart(name: string, size: Vector3, position: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.Parent = workspace
	return part
end

local function randomPosition(): Vector3
	return Vector3.new(random:NextNumber(-90, 90), 1.5, random:NextNumber(-90, 90))
end

local function logSteps(player: Player, steps: { number })
	for _, step in steps do
		AnalyticsService:LogOnboardingFunnelStepEvent(player, step, Loop.FUNNEL[step])
	end
end

local function updateStats(player: Player, state: Loop.State)
	local stats = player:FindFirstChild("leaderstats")
	if not stats then
		return
	end
	local carried = stats:FindFirstChild("Carried")
	local score = stats:FindFirstChild("Score")
	if carried and carried:IsA("IntValue") then
		carried.Value = state.carried
	end
	if score and score:IsA("IntValue") then
		score.Value = state.banked
	end
end

local function playerFromHit(hit: BasePart): Player?
	local character = hit.Parent
	if not character or not character:IsA("Model") then
		return nil
	end
	return Players:GetPlayerFromCharacter(character)
end

local function onPlayerAdded(player: Player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	for _, name in { "Carried", "Score" } do
		local value = Instance.new("IntValue")
		value.Name = name
		value.Parent = stats
	end
	stats.Parent = player
	states[player] = Loop.new()
	logSteps(player, { 1 })
end

if not workspace:FindFirstChild("Baseplate") then
	grayPart("Baseplate", Vector3.new(220, 2, 220), Vector3.new(0, -1, 0), Color3.fromRGB(110, 110, 110))
end
if not workspace:FindFirstChildOfClass("SpawnLocation") then
	local spawnPad = Instance.new("SpawnLocation")
	spawnPad.Anchored = true
	spawnPad.Size = Vector3.new(6, 1, 6)
	spawnPad.Position = Vector3.new(0, 0.5, 20)
	spawnPad.Parent = workspace
end

local base = grayPart("Base", Vector3.new(12, 1, 12), Vector3.new(0, 0.5, 0), Color3.fromRGB(80, 160, 255))
base.Touched:Connect(function(hit: BasePart)
	local player = playerFromHit(hit)
	if not player then
		return
	end
	local state = states[player]
	if not state then
		return
	end
	local points, steps = Loop.deliver(state)
	if points > 0 then
		updateStats(player, state)
		logSteps(player, steps)
	end
end)

for i = 1, 30 do
	local orb = grayPart("Orb" .. i, Vector3.new(2, 2, 2), randomPosition(), Color3.fromRGB(255, 220, 80))
	orb.Shape = Enum.PartType.Ball
	orb.CanCollide = false
	orb.Touched:Connect(function(hit: BasePart)
		local player = playerFromHit(hit)
		if not player then
			return
		end
		local state = states[player]
		if not state then
			return
		end
		local ok, steps = Loop.collect(state)
		if ok then
			orb.Position = randomPosition()
			updateStats(player, state)
			logSteps(player, steps)
		end
	end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(function(player: Player)
	states[player] = nil
end)
for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end
