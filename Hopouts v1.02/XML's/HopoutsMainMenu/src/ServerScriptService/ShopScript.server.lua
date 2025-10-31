-- services

local ReplicatedStorage	= game:GetService("ReplicatedStorage")

-- constants

local PLAYER_DATA	= ReplicatedStorage.PlayerData
local REMOTES		= ReplicatedStorage.Remotes

local SHOP	= {
	Featured	= {
		{Price = 1000; Items = {Outfits = {"Winter Camo"}; Hats = {"Winter Hood"}; Faces = {"Agent"}}};
		{Price = 1000; Items = {Outfits = {"Astronaut"}; Hats = {"Astronaut Helmet"}; Faces = {"Starface"}}};
	};
	Default		= {
		{Price = 200; Items = {Hats = {"Doge"}}};
		{Price = 200; Items = {Hats = {"Gaming Headset"}}};
		{Price = 200; Items = {Hats = {"Deluxe Paintball Helmet"}}};
		{Price = 200; Items = {Hats = {"Adventurer Hat"}}};
		{Price = 200; Items = {Hats = {"Elven Druid"}}};
		{Price = 200; Items = {Hats = {"Shady Mercenary"}}};
		{Price = 300; Items = {Backpacks = {"Beach Towel"}}};
		{Price = 100; Items = {Faces = {"Purple Glasses"}}};
	};
}

-- functions

local function PlayerOwnsBundle(player, bundle)
	local playerData	= PLAYER_DATA:FindFirstChild(player.Name)
	if playerData then
		for slot, items in pairs(bundle.Items) do
			for _, item in pairs(items) do
				if playerData.Inventory[slot]:FindFirstChild(item) then
					return true
				end
			end
		end
		return false
	end
end

local function GivePlayerBundle(player, bundle)
	local playerData	= PLAYER_DATA:FindFirstChild(player.Name)
	if playerData then
		for slot, items in pairs(bundle.Items) do
			for _, item in pairs(items) do
				if not playerData.Inventory[slot]:FindFirstChild(item) then
					local itemVal	= Instance.new("IntValue")
						itemVal.Value	= 0
						itemVal.Name	= item
						itemVal.Parent	= playerData.Inventory[slot]
				end
			end
		end
	end
end

-- events

REMOTES.BuyShopBundle.OnServerEvent:Connect(function(player, index, featured)
	local bundle
	if featured then
		bundle	= SHOP.Featured[index]
	else
		bundle	= SHOP.Default[index]
	end
	
	local playerData	= PLAYER_DATA:FindFirstChild(player.Name)
	if playerData then
		if not PlayerOwnsBundle(player, bundle) then
			if playerData.Currency.Tickets.Value >= bundle.Price then
				playerData.Currency.Tickets.Value	= playerData.Currency.Tickets.Value - bundle.Price
				GivePlayerBundle(player, bundle)
				script.Parent.DataScript.SaveData:Invoke(player)
			end
		end
	end
end)

REMOTES.GetShopInfo.OnServerInvoke	= function()
	return SHOP
end