-- services

local ReplicatedStorage	= game:GetService("ReplicatedStorage")
local RunService		= game:GetService("RunService")
local Players			= game:GetService("Players")

-- constants

local REMOTES	= ReplicatedStorage:WaitForChild("Remotes")

local PLAYER	= Players.LocalPlayer
local PLAYERGUI	= PLAYER:WaitForChild("PlayerGui")

local module	= {}

function module.Create(self, item)
	local itemModule	= {
		Item		= item;
		Equipped	= false;
		Connections	= {};
	}
	
	local character		= PLAYER.Character
	local humanoid		= character:WaitForChild("Humanoid")
	local config		= require(item:WaitForChild("Config"))
	local useAnim		= humanoid:LoadAnimation(item:WaitForChild("UseAnimation"))
	local gui			= PLAYERGUI:WaitForChild("MainGui")
	local boosterGui	= gui:WaitForChild("Booster")
	
	local inUse	= false
	local used	= false
	
	function itemModule.Connect(self)
		-- called when the item is first initialized on the client
	end
	
	function itemModule.Disconnect(self)
		-- called when the item leaves the client's control
		for _, connection in pairs(self.Connections) do
			connection:Disconnect()
		end
		self.Connections	= {}
	end
	
	function itemModule.Equip(self)
		-- called when the item is equipped
		self.Equipped	= true
	end
	
	function itemModule.Unequip(self)
		-- called when the item is unequipped
		self.Equipped	= false
		
		inUse	= false
		boosterGui.Visible	= false
	end
	
	function itemModule.Activate(self)
		-- called when the item is activated
		if (not used) and (not inUse) then
			local character	= PLAYER.Character
			local humanoid	= character:WaitForChild("Humanoid")
			local rootPart	= character:WaitForChild("HumanoidRootPart")
			
			if (config.Boost == "Health" and humanoid.Health < humanoid.MaxHealth) or (config.Boost == "Armor" and humanoid.Armor.Value < humanoid.ArmorSlots.Value * 20) then
				boosterGui.Visible	= true
				
				inUse			= true
				local health	= humanoid.Health
				local start		= tick()
				local alpha		= 0
				
				REMOTES.Booster:FireServer("Init", item)
				useAnim:Play(0.1, 1, 1 / config.UseTime)
				
				repeat
					local speed	= rootPart.Velocity.Magnitude
					alpha		= math.min((tick() - start) / config.UseTime, 1)
					boosterGui.Bar.Size	= UDim2.new(alpha, 0, 1, 0)
					
					RunService.RenderStepped:wait()
				until alpha == 1 or (not self.Equipped) or humanoid.Health < health
				inUse	= false
				boosterGui.Visible	= false
				useAnim:Stop()
				
				if alpha == 1 then
					--used	= true
					REMOTES.Booster:FireServer("Use", item)
				end
			end
		end
	end
	
	function itemModule.Deactivate(self)
		-- called when then item is deactivated
	end
	
	return itemModule
end

return module