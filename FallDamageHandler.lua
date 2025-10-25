-- /// SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- /// INSTANCES
local Player:Player = Players.LocalPlayer

-- // CONFIG
local FallDamageVelocity = 50 -- Minimum Velocity required to start taking fall damage
local StopFallingVelocity:number = 20 -- Velocity at which the fall ended

local DamageRate:number = 15 -- Per 10 studs
local MinimumHeight = 15 -- Minimum Height to start taking fall damage

-- /// FUNCTIONS

-- / FALL DAMAGE HANDLER
local function HandleFallDamage(FallHeight:number, MaxVelocity:number)
	local Character:Model? = Player.Character

	if FallHeight < MinimumHeight then
		return
	end

	if not Character then
		return
	end

	local Humanoid:Humanoid? = Player.Character:FindFirstChildWhichIsA("Humanoid")

	if not Humanoid then
		return
	end

	local Multiplier:number = MaxVelocity/FallDamageVelocity -- Basically multiply the damage based on how often the maximumvelocity is exceeded (so the faster you fall the more damage you take)
	local Damage:number = (FallHeight/10) * DamageRate * Multiplier -- We divide the fallheight by 10 since the damage rate is per 10 studs, then we multiply it by our multiplier above

	local Health = Humanoid.Health

	if Health > 100 then -- Make it so Characters that have more health still receive the same amount of damage (100 Health takes 60 damage for example, while 200 Health takes 120 damage for example)
		Damage *= (Health/100)
	end

	Humanoid:TakeDamage(Damage)
end

-- / MONITOR CHARACTER
local function SetUpCharacter(Character:Model)
	local HumanoidRootPart:Part = Character:WaitForChild("HumanoidRootPart", 5)

	if not HumanoidRootPart then
		return
	end

	local HeartbeatConnection:RBXScriptConnection

	local Falling:boolean = false
	local MaxVelocity:number = 0

	local StartedHeight:number = HumanoidRootPart.Position.Y

	HeartbeatConnection = RunService.Heartbeat:Connect(function()
		if Character == Player.Character then
			local Velocity:number = math.abs(HumanoidRootPart.AssemblyLinearVelocity.Y) -- math.abs basically makes it so the number is always positive, we only use the vertical velocity since only that is really relevant to fall damage.

			if Velocity > FallDamageVelocity then

				if not Falling then -- Start a fall
					StartedHeight = HumanoidRootPart.Position.Y

					Falling = true
					MaxVelocity = Velocity

				elseif Velocity > MaxVelocity then -- Update the MaxVelocity if the Velocity is above the current MaxVelocity
					MaxVelocity = Velocity
				end

			else
				if Falling and Velocity < StopFallingVelocity then -- Handle the end of a fall
					local FallDistance:number = StartedHeight-HumanoidRootPart.Position.Y
					Falling = false
					HandleFallDamage(FallDistance, MaxVelocity)
				end
			end
		else
			HeartbeatConnection:Disconnect() -- Disconnect the heartbeat when the player gets respawned in order to prevent performance issues
		end
	end)
end

-- /// START

-- Line 19 till line 21 are basically only done since CharacterAdded doesn't always fire when the game starts, so the players first character would not receive any fall damage
local Character = Player.Character or Player.CharacterAdded:Wait()

warn(Character)

SetUpCharacter(Character)

Player.CharacterAdded:Connect(function(Character:Model)
	SetUpCharacter(Character)
end)
