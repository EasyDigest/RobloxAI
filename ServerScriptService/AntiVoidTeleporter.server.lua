--!strict
--[[
	AntiVoidTeleporter.server.lua

	Creates a large, invisible, non-collidable VoidFloor part at the bottom of
	the map. When a player touches it (i.e. falls into the void) the script
	plays a funny sound, deducts 50 from their "Aura" leaderstats value, and
	teleports their character back to the game's SpawnLocation.

	Place this script inside ServerScriptService.
]]

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

-- ============================================================
-- Configuration
-- ============================================================

local VOID_FLOOR_NAME = "VoidFloor"
local VOID_FLOOR_SIZE = Vector3.new(8192, 8, 8192)
local VOID_FLOOR_Y = -500            -- Y level for the floor (below most maps).
local AURA_PENALTY = 50              -- How much Aura to remove on a void touch.
local TOUCH_COOLDOWN_SECONDS = 2     -- Per-player debounce so penalties don't spam.
local FUNNY_SOUND_ID = "rbxassetid://5153886650" -- "Bonk" / classic comedy sound.
local SOUND_VOLUME = 1.5

-- ============================================================
-- Helpers
-- ============================================================

--- Find a usable SpawnLocation in the workspace, falling back to origin.
local function getSpawnCFrame(): CFrame
	local spawn = Workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	if spawn then
		return spawn.CFrame + Vector3.new(0, 5, 0)
	end
	return CFrame.new(0, 25, 0)
end

--- Create (or reuse) the invisible VoidFloor part.
local function ensureVoidFloor(): BasePart
	local existing = Workspace:FindFirstChild(VOID_FLOOR_NAME)
	if existing and existing:IsA("BasePart") then
		return existing
	end

	local part = Instance.new("Part")
	part.Name = VOID_FLOOR_NAME
	part.Size = VOID_FLOOR_SIZE
	part.Position = Vector3.new(0, VOID_FLOOR_Y, 0)
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = true
	part.CanQuery = false
	part.Transparency = 1
	part.Massless = true
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = Workspace
	return part
end

--- Create the funny sound as a child of VoidFloor so it can be reused.
local function ensureFunnySound(parent: Instance): Sound
	local existing = parent:FindFirstChild("VoidSound")
	if existing and existing:IsA("Sound") then
		return existing
	end

	local sound = Instance.new("Sound")
	sound.Name = "VoidSound"
	sound.SoundId = FUNNY_SOUND_ID
	sound.Volume = SOUND_VOLUME
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.Parent = parent
	return sound
end

--- Play the funny sound at the player's character (so it's audible to them).
local function playFunnySound(character: Model)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not (root and root:IsA("BasePart")) then
		return
	end

	local sfx = Instance.new("Sound")
	sfx.Name = "VoidSFX"
	sfx.SoundId = FUNNY_SOUND_ID
	sfx.Volume = SOUND_VOLUME
	sfx.PlayOnRemove = false
	sfx.Parent = root
	sfx:Play()

	sfx.Ended:Connect(function()
		sfx:Destroy()
	end)
	task.delay(5, function()
		if sfx and sfx.Parent then
			sfx:Destroy()
		end
	end)
end

--- Deduct AURA_PENALTY from the player's leaderstats.Aura, if present.
local function deductAura(player: Player)
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		return
	end
	local aura = leaderstats:FindFirstChild("Aura")
	if aura and (aura:IsA("IntValue") or aura:IsA("NumberValue")) then
		aura.Value = aura.Value - AURA_PENALTY
	end
end

--- Teleport the character back to the SpawnLocation.
local function respawnAtSpawn(character: Model)
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.CFrame = getSpawnCFrame()
	end
end

-- ============================================================
-- Main wiring
-- ============================================================

local voidFloor = ensureVoidFloor()
ensureFunnySound(voidFloor)

local lastTouchAt: {[Player]: number} = {}

voidFloor.Touched:Connect(function(hit: BasePart)
	if not hit or not hit.Parent then
		return
	end

	local character = hit:FindFirstAncestorOfClass("Model")
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end

	local player = Players:GetPlayerFromCharacter(character)
	if not player then
		return
	end

	local now = os.clock()
	local last = lastTouchAt[player] or 0
	if now - last < TOUCH_COOLDOWN_SECONDS then
		return
	end
	lastTouchAt[player] = now

	playFunnySound(character)
	deductAura(player)
	respawnAtSpawn(character)
end)

Players.PlayerRemoving:Connect(function(player)
	lastTouchAt[player] = nil
end)
