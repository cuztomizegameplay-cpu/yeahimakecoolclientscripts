
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local playerGui=player:WaitForChild("PlayerGui")
local unusualsFolder=ReplicatedStorage:WaitForChild("Unusual")
local itemData=ReplicatedStorage:WaitForChild("ItemData")
local iconsFolder=itemData:WaitForChild("Images"):WaitForChild("UnusualIcons")
local qualityFolder=itemData:WaitForChild("Quality")
local menewGui=playerGui:WaitForChild("Menew")
local itemTemplate=menewGui:WaitForChild("Templates"):WaitForChild("ItemTemp")
local skinData=player:WaitForChild("Data"):WaitForChild("Skin")
local unusualValue=skinData:WaitForChild("Unusual")
local HEAD_UNUSUAL_TAG="EquippedUnusualAttachment"
local CHAR_UNUSUAL_TAG="EquippedUnusualAnimation"
local ORBIT_CLONE_NAME="UnusualAnimation"
local EFFECT_CLASSES={"ParticleEmitter","Beam","Trail","Fire","Smoke","Sparkles","PointLight","SpotLight","SurfaceLight","Decal","Texture"}
local activeOrbitTracks={}
local appliedCharacters={}
local buttonEntries={}
local workspaceConnections={}
local function findUnusualTarget(unusualName)
	if unusualName=="" then return nil,false end
	for _,desc in ipairs(unusualsFolder:GetDescendants()) do
		if not desc:IsA("ValueBase") and desc.Name==unusualName then
			local orbitBool=desc:FindFirstChild("Orbit")
			return desc,orbitBool~=nil and orbitBool:IsA("BoolValue") and orbitBool.Value
		end
	end
	return nil,false
end
local function findAttachmentIn(target)
	if target:IsA("Attachment") then return target end
	return target:FindFirstChildWhichIsA("Attachment",true)
end
local function hasOtherEffects(instance)
	for _,desc in ipairs(instance:GetDescendants()) do
		for _,className in ipairs(EFFECT_CLASSES) do
			if desc:IsA(className) then return true end
		end
	end
	return false
end
local function hasAttachment(instance)
	return instance:FindFirstChildWhichIsA("Attachment",true)~=nil
end
local function applyOrbitTransparencyRules(orbitClone)
	if not orbitClone:IsA("BasePart") then return end
	local function syncTransparency()
		if not orbitClone.Parent then return end
		if hasAttachment(orbitClone) then
			orbitClone.Transparency=1
		elseif not hasOtherEffects(orbitClone) then
			orbitClone.Transparency=0
		end
	end
	syncTransparency()
	orbitClone:GetPropertyChangedSignal("Transparency"):Connect(function()
		if not orbitClone.Parent then return end
		if orbitClone.Transparency==1 and not hasAttachment(orbitClone) and not hasOtherEffects(orbitClone) then
			orbitClone.Transparency=0
		end
	end)
end
local function stopOrbitAnimation(character)
	local track=activeOrbitTracks[character]
	if track then
		pcall(function() track:Stop(0) end)
		pcall(function() track:Destroy() end)
		activeOrbitTracks[character]=nil
	end
end
local function playOrbitAnimationOnce(character,orbitClone)
	stopOrbitAnimation(character)
	local animObj=orbitClone:FindFirstChild("Anim",true)
	if not animObj or not animObj:IsA("Animation") then return end
	local humanoid=character:FindFirstChildOfClass("Humanoid")
	local animator
	if humanoid then
		animator=humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator",humanoid)
	else
		local controller=character:FindFirstChildOfClass("AnimationController") or orbitClone:FindFirstChildOfClass("AnimationController")
		if controller then
			animator=controller:FindFirstChildOfClass("Animator") or Instance.new("Animator",controller)
		end
	end
	if not animator then return end
	local track
	local success,result=pcall(function()
		return animator:LoadAnimation(animObj)
	end)
	if not success or not result then return end
	track=result
	track.Looped=true
	activeOrbitTracks[character]=track
	track:Play()
	track.Stopped:Once(function()
		if activeOrbitTracks[character]==track then
			activeOrbitTracks[character]=nil
		end
		track:Destroy()
	end)
end
local function clearEquippedUnusuals(character)
	stopOrbitAnimation(character)
	if not character then return end
	for _,child in ipairs(character:GetChildren()) do
		if child:GetAttribute(CHAR_UNUSUAL_TAG)==true or child.Name==ORBIT_CLONE_NAME then
			child:Destroy()
		end
	end
	local head=character:FindFirstChild("Head")
	if head then
		for _,child in ipairs(head:GetChildren()) do
			if child:GetAttribute(HEAD_UNUSUAL_TAG)==true then
				child:Destroy()
			end
		end
	end
end
local function applyUnusualToCharacter(character,unusualName)
	if not character or not character:IsA("Model") then return end
	clearEquippedUnusuals(character)
	if not unusualName or unusualName=="" then return end
	local target,isOrbit=findUnusualTarget(unusualName)
	if not target then
		warn("[UnusualGUI] No unusual found for:",unusualName)
		return
	end
	if isOrbit then
		local orbitClone=target:Clone()
		orbitClone.Name=ORBIT_CLONE_NAME
		orbitClone:SetAttribute(CHAR_UNUSUAL_TAG,true)
		orbitClone.Parent=character
		applyOrbitTransparencyRules(orbitClone)
		local head=character:FindFirstChild("Head")
		local motor6D
		if orbitClone:IsA("Motor6D") then
			motor6D=orbitClone
		else
			motor6D=orbitClone:FindFirstChild("UnusualAnimation",true) or orbitClone:FindFirstChildWhichIsA("Motor6D",true)
		end
		if motor6D and motor6D:IsA("Motor6D") and head and head:IsA("BasePart") then
			if motor6D.Part0 then
				motor6D.C0=motor6D.Part0.CFrame:ToObjectSpace(head.CFrame)
			else
				motor6D.Part0=head
				motor6D.C0=CFrame.identity
			end
		end
		playOrbitAnimationOnce(character,orbitClone)
	else
		local head=character:FindFirstChild("Head")
		if not head or not head:IsA("BasePart") then return end
		local sourceAttachment=findAttachmentIn(target)
		if not sourceAttachment then
			warn("[UnusualGUI] No attachment found for:",unusualName)
			return
		end
		local clone=sourceAttachment:Clone()
		clone:SetAttribute(HEAD_UNUSUAL_TAG,true)
		clone.Parent=head
	end
end

local equippedSkinNames = {}
local pendingModels = {}

local function rebuildSkinNameList()
	table.clear(equippedSkinNames)

	for _, valueObject in ipairs(skinData:GetDescendants()) do
		if valueObject:IsA("StringValue")
			and valueObject ~= unusualValue
			and valueObject.Value ~= "" then

			equippedSkinNames[valueObject.Value] = true
		end
	end
end

local function isEquippedSkinModel(model)
	return model:IsA("Model")
		and equippedSkinNames[model.Name] == true
end

local function trackWorkspaceModel(model)
	if not isEquippedSkinModel(model) then
		return
	end

	if appliedCharacters[model] == unusualValue.Value then
		return
	end

	if pendingModels[model] then
		return
	end

	pendingModels[model] = true

	task.spawn(function()
		local head = model:FindFirstChild("Head")
			or model:WaitForChild("Head", 10)

		pendingModels[model] = nil

		if not model.Parent then
			return
		end

		if not head or not head:IsA("BasePart") then
			return
		end

		if not isEquippedSkinModel(model) then
			return
		end

		if appliedCharacters[model] == unusualValue.Value then
			return
		end

		applyUnusualToCharacter(model, unusualValue.Value)
		appliedCharacters[model] = unusualValue.Value
	end)
end

local function refreshWorkspaceSkins()
	rebuildSkinNameList()

	for model in pairs(appliedCharacters) do
		if not model.Parent or not isEquippedSkinModel(model) then
			clearEquippedUnusuals(model)
			appliedCharacters[model] = nil
		end
	end

	for _, instance in ipairs(workspace:GetDescendants()) do
		if instance:IsA("Model") and isEquippedSkinModel(instance) then
			trackWorkspaceModel(instance)
		end
	end
end

local function refreshAllUnusuals()
	if player.Character then
		applyUnusualToCharacter(player.Character, unusualValue.Value)
	end

	for model in pairs(appliedCharacters) do
		if model.Parent and isEquippedSkinModel(model) then
			if appliedCharacters[model] ~= unusualValue.Value then
				trackWorkspaceModel(model)
			end
		end
	end
end

unusualValue.Changed:Connect(function()
	refreshAllUnusuals()
end)

for _, valueObject in ipairs(skinData:GetDescendants()) do
	if valueObject:IsA("StringValue") and valueObject ~= unusualValue then
		valueObject:GetPropertyChangedSignal("Value"):Connect(refreshWorkspaceSkins)
	end
end

skinData.DescendantAdded:Connect(function(desc)
	if desc:IsA("StringValue") and desc ~= unusualValue then
		desc:GetPropertyChangedSignal("Value"):Connect(refreshWorkspaceSkins)
		refreshWorkspaceSkins()
	end
end)

workspace.DescendantAdded:Connect(function(desc)
	if desc:IsA("Model") then
		trackWorkspaceModel(desc)
	end
end)

workspace.DescendantRemoving:Connect(function(desc)
	if desc:IsA("Model") and appliedCharacters[desc] then
		clearEquippedUnusuals(desc)
		appliedCharacters[desc] = nil
	end

	pendingModels[desc] = nil
end)

player.CharacterAdded:Connect(function(character)
	local head = character:WaitForChild("Head", 10)

	if head then
		applyUnusualToCharacter(character, unusualValue.Value)
	end

	task.defer(refreshWorkspaceSkins)
end)

player.CharacterRemoving:Connect(function(character)
	clearEquippedUnusuals(character)
end)

rebuildSkinNameList()

if player.Character then
	applyUnusualToCharacter(player.Character, unusualValue.Value)
end

task.defer(refreshWorkspaceSkins)

local screenGui=Instance.new("ScreenGui")
screenGui.Name="UnusualSelectorGui"
screenGui.DisplayOrder=100
screenGui.ResetOnSpawn=false
screenGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
screenGui.Parent=playerGui
local openButton=Instance.new("TextButton")
openButton.Name="ToggleUnusualsButton"
openButton.Size=UDim2.new(0,140,0,40)
openButton.Position=UDim2.new(0,16,1,-56)
openButton.BackgroundColor3=Color3.fromRGB(32,34,42)
openButton.BorderSizePixel=0
openButton.Font=Enum.Font.GothamBold
openButton.Text="Unusuals"
openButton.TextColor3=Color3.fromRGB(255,255,255)
openButton.TextSize=15
openButton.Parent=screenGui
openButton.Visible=false
local openCorner=Instance.new("UICorner")
openCorner.CornerRadius=UDim.new(0,8)
openCorner.Parent=openButton
local openStroke=Instance.new("UIStroke")
openStroke.Color=Color3.fromRGB(90,95,115)
openStroke.Thickness=1.5
openStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
openStroke.Parent=openButton
local mainFrame=Instance.new("Frame")
mainFrame.Name="MainFrame"
mainFrame.Size=UDim2.new(0,520,0,380)
mainFrame.Position=UDim2.new(0.5,-260,0.5,-190)
mainFrame.BackgroundColor3=Color3.fromRGB(24,26,32)
mainFrame.BorderSizePixel=0
mainFrame.Visible=false
mainFrame.Parent=screenGui
local mainCorner=Instance.new("UICorner")
mainCorner.CornerRadius=UDim.new(0,12)
mainCorner.Parent=mainFrame
local mainStroke=Instance.new("UIStroke")
mainStroke.Color=Color3.fromRGB(70,75,92)
mainStroke.Thickness=1.5
mainStroke.Parent=mainFrame
local header=Instance.new("Frame")
header.Name="Header"
header.Size=UDim2.new(1,0,0,46)
header.BackgroundColor3=Color3.fromRGB(32,35,44)
header.BorderSizePixel=0
header.Parent=mainFrame
local headerCorner=Instance.new("UICorner")
headerCorner.CornerRadius=UDim.new(0,12)
headerCorner.Parent=header
local titleLabel=Instance.new("TextLabel")
titleLabel.Size=UDim2.new(1,-160,1,0)
titleLabel.Position=UDim2.new(0,16,0,0)
titleLabel.BackgroundTransparency=1
titleLabel.Font=Enum.Font.GothamBold
titleLabel.Text="Select Unusual Effect"
titleLabel.TextColor3=Color3.fromRGB(245,245,250)
titleLabel.TextSize=17
titleLabel.TextXAlignment=Enum.TextXAlignment.Left
titleLabel.Parent=header
local clearButton=Instance.new("TextButton")
clearButton.Name="ClearButton"
clearButton.Size=UDim2.new(0,78,0,28)
clearButton.Position=UDim2.new(1,-124,0.5,-14)
clearButton.BackgroundColor3=Color3.fromRGB(175,55,55)
clearButton.BorderSizePixel=0
clearButton.Font=Enum.Font.GothamBold
clearButton.Text="Unequip"
clearButton.TextColor3=Color3.fromRGB(255,255,255)
clearButton.TextSize=13
clearButton.Parent=header
local clearCorner=Instance.new("UICorner")
clearCorner.CornerRadius=UDim.new(0,6)
clearCorner.Parent=clearButton
local closeButton=Instance.new("TextButton")
closeButton.Name="CloseButton"
closeButton.Size=UDim2.new(0,28,0,28)
closeButton.Position=UDim2.new(1,-38,0.5,-14)
closeButton.BackgroundColor3=Color3.fromRGB(50,54,66)
closeButton.BorderSizePixel=0
closeButton.Font=Enum.Font.GothamBold
closeButton.Text="X"
closeButton.TextColor3=Color3.fromRGB(230,230,235)
closeButton.TextSize=14
closeButton.Parent=header
local closeCorner=Instance.new("UICorner")
closeCorner.CornerRadius=UDim.new(0,6)
closeCorner.Parent=closeButton
local searchBox=Instance.new("TextBox")
searchBox.Name="SearchBox"
searchBox.Size=UDim2.new(1,-24,0,34)
searchBox.Position=UDim2.new(0,12,0,56)
searchBox.BackgroundColor3=Color3.fromRGB(36,39,48)
searchBox.BorderSizePixel=0
searchBox.Font=Enum.Font.Gotham
searchBox.PlaceholderText="Search unusuals..."
searchBox.PlaceholderColor3=Color3.fromRGB(140,145,160)
searchBox.Text=""
searchBox.TextColor3=Color3.fromRGB(255,255,255)
searchBox.TextSize=14
searchBox.ClearTextOnFocus=false
searchBox.Parent=mainFrame
local searchCorner=Instance.new("UICorner")
searchCorner.CornerRadius=UDim.new(0,8)
searchCorner.Parent=searchBox
local searchPadding=Instance.new("UIPadding")
searchPadding.PaddingLeft=UDim.new(0,10)
searchPadding.Parent=searchBox
local gridScroll=Instance.new("ScrollingFrame")
gridScroll.Name="UnusualGrid"
gridScroll.Size=UDim2.new(1,-24,1,-110)
gridScroll.Position=UDim2.new(0,12,0,98)
gridScroll.BackgroundTransparency=1
gridScroll.BorderSizePixel=0
gridScroll.ScrollBarThickness=6
gridScroll.ScrollBarImageColor3=Color3.fromRGB(110,115,135)
gridScroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
gridScroll.CanvasSize=UDim2.new(0,0,0,0)
gridScroll.Parent=mainFrame
local gridLayout=Instance.new("UIGridLayout")
gridLayout.CellSize=UDim2.new(0,112,0,125)
gridLayout.CellPadding=UDim2.new(0,10,0,10)
gridLayout.SortOrder=Enum.SortOrder.LayoutOrder
gridLayout.Parent=gridScroll
local gridPadding=Instance.new("UIPadding")
gridPadding.PaddingTop=UDim.new(0,4)
gridPadding.PaddingBottom=UDim.new(0,8)
gridPadding.PaddingLeft=UDim.new(0,4)
gridPadding.Parent=gridScroll
local function updateSelectedHighlight()
	local current=unusualValue.Value
	for _,entry in ipairs(buttonEntries) do
		local stroke=entry.button:FindFirstChild("SelectedStroke")
		if stroke then
			stroke.Enabled=entry.name==current and current~=""
		end
	end
end
local function applySearchFilter()
	local query=string.lower(string.gsub(searchBox.Text,"^%s*(.-)%s*$","%1"))
	for _,entry in ipairs(buttonEntries) do
		local matchesName=string.find(string.lower(entry.name),query,1,true)~=nil
		local matchesLabel=string.find(string.lower(entry.displayText),query,1,true)~=nil
		entry.button.Visible=query=="" or matchesName or matchesLabel
	end
	gridLayout:ApplyLayout()
end
local orderIndex=0
for _,iconVal in ipairs(iconsFolder:GetChildren()) do
	if iconVal:IsA("StringValue") then
		orderIndex+=1
		local unusualName=iconVal.Name
		local card=itemTemplate:Clone()
		card.Name=unusualName
		card.TextLabel.Text=unusualName
		card.LayoutOrder=orderIndex
		card.Visible=true
		local label=card:FindFirstChildWhichIsA("TextLabel",true)
		local displayText=unusualName
		if label then
			label.Text=unusualName
			displayText=label.Text
		end
		local img=card:FindFirstChild("Item",true)
		if img and (img:IsA("ImageLabel") or img:IsA("ImageButton")) then
			img.Image=iconVal.Value
		end
		local selectedStroke=Instance.new("UIStroke")
		selectedStroke.Name="SelectedStroke"
		selectedStroke.Color=Color3.fromRGB(255,200,60)
		selectedStroke.Thickness=2.5
		selectedStroke.Enabled=false
		selectedStroke.Parent=card
		card.Parent=gridScroll
		table.insert(buttonEntries,{button=card,name=unusualName,displayText=displayText})
		local clickTarget=card:IsA("GuiButton") and card or card:FindFirstChildWhichIsA("GuiButton",true)
		if clickTarget then
			clickTarget.MouseButton1Click:Connect(function()
				unusualValue.Value=unusualValue.Value==unusualName and "" or unusualName
			end)
		end
	end
end
unusualValue.Changed:Connect(updateSelectedHighlight)
updateSelectedHighlight()
searchBox:GetPropertyChangedSignal("Text"):Connect(applySearchFilter)
searchBox.FocusLost:Connect(applySearchFilter)
local function getSkinSlot()
	local locker=menewGui:FindFirstChild("Locker")
	local slots=locker and locker:FindFirstChild("Slots")
	return slots and slots:FindFirstChild("Skins")
end
local function findQualityColorName(qualityImage)
	if not qualityImage or not qualityImage:IsA("ImageLabel") and not qualityImage:IsA("ImageButton") then return nil end
	local targetColor=qualityImage.ImageColor3
	for _,qualityValue in ipairs(qualityFolder:GetChildren()) do
		if qualityValue:IsA("Color3Value") then
			local color=qualityValue.Value
			if math.abs(color.R-targetColor.R)<0.01 and math.abs(color.G-targetColor.G)<0.01 and math.abs(color.B-targetColor.B)<0.01 then
				return qualityValue.Name
			end
		end
	end
	return nil
end
local function updateSkinSlot()
	local skinSlot=getSkinSlot()
	if not skinSlot then return end
	local equipped=unusualValue.Value~=""
	if skinSlot:IsA("ImageLabel") or skinSlot:IsA("ImageButton") then
		skinSlot.ImageColor3=equipped and Color3.fromRGB(170,170,255) or Color3.fromRGB(255,255,255)
	end
	local quality=skinSlot:FindFirstChild("Quality",true)
	if quality then
		local star=quality:FindFirstChild("Star",true)
		if star and (star:IsA("ImageLabel") or star:IsA("ImageButton")) then
			local icon=iconsFolder:FindFirstChild(unusualValue.Value)
			star.Image=equipped and icon and icon.Value or ""
			star.Visible = true
		end
	end
	local qualityName=quality and findQualityColorName(quality)
	local label=skinSlot:FindFirstChild("CloneLabel",true)
	if label and label:IsA("TextLabel") then
		if equipped then
			label.Text=(qualityName and qualityName.." / " or "")..unusualValue.Value
		else
			label.Text=""
		end
	end
end
local function watchSkinSlot()
	local skinSlot=getSkinSlot()
	if not skinSlot then return end
	skinSlot.DescendantAdded:Connect(function(desc)
		if desc.Name=="CloneLabel" or desc.Name=="Quality" or desc.Name=="Star" then
			task.defer(updateSkinSlot)
			if desc.Name=="Quality" and (desc:IsA("ImageLabel") or desc:IsA("ImageButton")) then
				desc:GetPropertyChangedSignal("ImageColor3"):Connect(updateSkinSlot)
			end
		end
	end)
	skinSlot.DescendantRemoving:Connect(function()
		task.defer(updateSkinSlot)
	end)
	local quality=skinSlot:FindFirstChild("Quality",true)
	if quality and (quality:IsA("ImageLabel") or quality:IsA("ImageButton")) then
		quality:GetPropertyChangedSignal("ImageColor3"):Connect(updateSkinSlot)
	end
end
local function toggleGui()
	mainFrame.Visible=not mainFrame.Visible
	if mainFrame.Visible then applySearchFilter() end
end
openButton.MouseButton1Click:Connect(toggleGui)
closeButton.MouseButton1Click:Connect(function()
	mainFrame.Visible=false
end)
clearButton.MouseButton1Click:Connect(function()
	unusualValue.Value=""
end)
UserInputService.InputBegan:Connect(function(input,gameProcessed)
	if gameProcessed then return end
	if input.KeyCode==Enum.KeyCode.U then
		toggleGui()
	end
end)
unusualValue.Changed:Connect(updateSkinSlot)
for _,quality in ipairs(qualityFolder:GetChildren()) do
	if quality:IsA("Color3Value") then
		quality:GetPropertyChangedSignal("Value"):Connect(updateSkinSlot)
	end
end
qualityFolder.ChildAdded:Connect(function(quality)
	if quality:IsA("Color3Value") then
		quality:GetPropertyChangedSignal("Value"):Connect(updateSkinSlot)
		updateSkinSlot()
	end
end)
watchSkinSlot()
updateSkinSlot()
task.defer(refreshWorkspaceSkins)
