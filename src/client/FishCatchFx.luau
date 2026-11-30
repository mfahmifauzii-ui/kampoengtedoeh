--!strict
-- Catch effect (K-181): when a fish is caught, its 3D model leaps from the bobber in an arc to the player, spinning, and
-- shrinks away just before it reaches them. Presentation only: the server already put the fish in the Bag.
-- Models: ReplicatedStorage > FishModels > <fishId> (Model, anchored; head toward -Z). A fish without its own model uses
-- FALLBACK; with no FishModels at all nothing plays (the token flying to the Bag still does).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Bobber = require(ReplicatedStorage.Shared.Modules.Bobber)

local player = Players.LocalPlayer

local FALLBACK = "wader_cakul"
local SIZE_SCALE: { [string]: number } = { S = 0.8, M = 1, L = 1.25, Jumbo = 1.6 } -- Config/Fish SIZES ids
local FLIGHT_SECONDS = 0.9
local ARC_HEIGHT = 5 -- studs above the straight line at the top of the arc
local CHEST_LIFT = 1.5 -- the fish ends at the player's chest, not their feet
local SPINS = 2 -- full rolls during the flight
local SHRINK_FROM = 0.8 -- flight share after which the fish shrinks to nothing

local FishCatchFx = {}

local function template(fishId: string): Model?
	local folder = ReplicatedStorage:FindFirstChild("FishModels")
	local found = folder and (folder:FindFirstChild(fishId) or folder:FindFirstChild(FALLBACK))
	return if found and found:IsA("Model") then found else nil
end

local function bezier(a: Vector3, b: Vector3, c: Vector3, t: number): Vector3
	local u = 1 - t
	return a * (u * u) + b * (2 * u * t) + c * (t * t)
end

function FishCatchFx.Play(fishId: string, sizeId: string, spot: BasePart)
	local source = template(fishId)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not source or not root or not root:IsA("BasePart") then
		return
	end
	local model = source:Clone()
	local baseScale = model:GetScale() * (SIZE_SCALE[sizeId] or 1)
	model:ScaleTo(baseScale)
	local start = Bobber.landing(spot)
	model:PivotTo(CFrame.new(start))
	model.Parent = Workspace

	local startedAt = os.clock() -- real time: one long frame cannot end the flight early
	local connection: RBXScriptConnection? = nil
	connection = RunService.RenderStepped:Connect(function()
		local share = (os.clock() - startedAt) / FLIGHT_SECONDS
		if share >= 1 or not root.Parent then
			if connection then
				connection:Disconnect()
			end
			model:Destroy()
			return
		end
		local goal = root.Position + Vector3.new(0, CHEST_LIFT, 0)
		local top = (start + goal) / 2 + Vector3.new(0, ARC_HEIGHT, 0)
		local t = share * share * 0.6 + share * 0.4 -- slow lift-off, then it is pulled in
		local here = bezier(start, top, goal, t)
		local ahead = bezier(start, top, goal, t + 0.02) -- the curve is a polynomial, so t > 1 is fine
		model:PivotTo(CFrame.lookAt(here, ahead) * CFrame.Angles(0, 0, share * math.pi * 2 * SPINS))
		if share > SHRINK_FROM then
			model:ScaleTo(math.max(baseScale * (1 - (share - SHRINK_FROM) / (1 - SHRINK_FROM)), 0.05))
		end
	end)
end

return FishCatchFx
