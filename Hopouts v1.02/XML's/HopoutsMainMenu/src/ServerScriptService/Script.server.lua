local folders	= {
	game.Workspace;
	game.ReplicatedStorage;
	game.ServerScriptService;
	game.StarterGui;
	game.StarterPlayer;
	game.SoundService;
}

for _, folder in pairs(folders) do
	for _, v in pairs(folder:GetDescendants()) do
		if v:IsA("Sound") then
			print(v:GetFullName())
			v.SoundId	= ""
		end
	end
end

print("done")