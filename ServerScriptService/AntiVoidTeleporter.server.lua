-- Anti-Void Teleporter
-- Place this Script in ServerScriptService.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local VOID_FLOOR_NAME = "VoidFloor"
local VOID_FLOOR_SIZE = Vector3.new(10000, 1, 10000)
local VOID_FLOOR_POSITION = Vector3.new(0, -500, 0)
local AURA_PENALTY = 50
local TELEPORT_OFFSET = Vector3.new(0, 5, 0)
local TOUCH_COOLDOWN_SECONDS = 2

-- Upload/select a funny sound in Roblox, then paste its asset id here.
-- Example format: "rbxassetid://123456789"
local FUNNY_SOUND_ID = ""

local touchCooldowns = {}

local function getOrCreateVoidFloor()
	local existingVoidFloor = Workspace:FindFirstChild(VOID_FLOOR_NAME)

	if existingVoidFloor then
		if not existingVoidFloor:IsA("BasePart") then
			error(VOID_FLOOR_NAME .. " exists, but it is not a BasePart.")
		end

		return existingVoidFloor
	end

	local voidFloor = Instance.new("Part")
	voidFloor.Name = VOID_FLOOR_NAME
	voidFloor.Parent = Workspace

	return voidFloor
end

local function configureVoidFloor(voidFloor)
	voidFloor.Anchored = true
	voidFloor.CanCollide = false
	voidFloor.CanQuery = false
	voidFloor.CanTouch = true
	voidFloor.Locked = true
	voidFloor.Transparency = 1
	voidFloor.Size = VOID_FLOOR_SIZE
	voidFloor.Position = VOID_FLOOR_POSITION
end

local function findSpawnLocation()
	return Workspace:FindFirstChildWhichIsA("SpawnLocation", true)
end

local function subtractAura(player)
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		return
	end

	local aura = leaderstats:FindFirstChild("Aura")
	if aura and (aura:IsA("IntValue") or aura:IsA("NumberValue")) then
		aura.Value -= AURA_PENALTY
	end
end

local function playFunnySound(parent)
	if FUNNY_SOUND_ID == "" then
		return
	end

	local sound = Instance.new("Sound")
	sound.Name = "AntiVoidFunnySound"
	sound.SoundId = FUNNY_SOUND_ID
	sound.Volume = 1
	sound.Parent = parent
	sound:Play()

	sound.Ended:Once(function()
		sound:Destroy()
	end)

	task.delay(5, function()
		if sound.Parent then
			sound:Destroy()
		end
	end)
end

local function teleportToSpawn(rootPart)
	local spawnLocation = findSpawnLocation()
	if not spawnLocation then
		warn("Anti-Void Teleporter could not find a SpawnLocation.")
		return
	end

	rootPart.AssemblyLinearVelocity = Vector3.zero
	rootPart.AssemblyAngularVelocity = Vector3.zero
	rootPart.CFrame = spawnLocation.CFrame + TELEPORT_OFFSET
end

local function onVoidFloorTouched(hit)
	local character = hit:FindFirstAncestorOfClass("Model")
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end

	local player = Players:GetPlayerFromCharacter(character)
	if not player or touchCooldowns[player] then
		return
	end

	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then
		return
	end

	touchCooldowns[player] = true

	playFunnySound(rootPart)
	subtractAura(player)
	teleportToSpawn(rootPart)

	task.delay(TOUCH_COOLDOWN_SECONDS, function()
		touchCooldowns[player] = nil
	end)
end

Players.PlayerRemoving:Connect(function(player)
	touchCooldowns[player] = nil
end)

local voidFloor = getOrCreateVoidFloor()
configureVoidFloor(voidFloor)
voidFloor.Touched:Connect(onVoidFloorTouched)
