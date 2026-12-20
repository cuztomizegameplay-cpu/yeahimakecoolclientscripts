local Players=game:GetService("Players")
local UserInputService=game:GetService("UserInputService")

local player=Players.LocalPlayer
local highlights={}
local enabled=true

local function updateHighlight(target)
	if target==player then return end

	local function apply(character)
		if not enabled then return end

		local highlight=highlights[target]
		if not highlight then
			highlight=Instance.new("Highlight")
			highlight.Name="PlayerOutline"
			highlight.FillTransparency=1
			highlight.OutlineTransparency=0
			highlight.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
			highlights[target]=highlight
		end

		highlight.Adornee=character
		highlight.OutlineColor=target.TeamColor.Color
		highlight.Parent=character
	end

	if target.Character then
		apply(target.Character)
	end
end

local function setupPlayer(target)
	if target==player then return end

	target.CharacterAdded:Connect(function(character)
		task.wait()
		updateHighlight(target)
	end)

	target:GetPropertyChangedSignal("TeamColor"):Connect(function()
		updateHighlight(target)
	end)

	if target.Character then
		updateHighlight(target)
	end
end

for _,target in ipairs(Players:GetPlayers()) do
	setupPlayer(target)
end

Players.PlayerAdded:Connect(setupPlayer)

Players.PlayerRemoving:Connect(function(target)
	if highlights[target] then
		highlights[target]:Destroy()
		highlights[target]=nil
	end
end)

local function toggleHighlights()
	enabled=not enabled

	for target,highlight in pairs(highlights) do
		if enabled then
			updateHighlight(target)
		else
			highlight.Enabled=false
		end
	end
end

UserInputService.InputBegan:Connect(function(input,processed)
	if processed then return end

	if input.KeyCode==Enum.KeyCode.L then
		toggleHighlights()
	end
end)
