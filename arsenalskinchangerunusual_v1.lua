local allowedId=286090429
if game.PlaceId~=allowedId and game.GameId~=allowedId then
script:Destroy()
return
end
task.wait()
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local qualityFolder = ReplicatedStorage:WaitForChild("ItemData"):WaitForChild("Quality")
local imageFolder = ReplicatedStorage:WaitForChild("ItemData"):WaitForChild("Images"):WaitForChild("Melees")
local eventIconFolder = ReplicatedStorage:WaitForChild("ItemData"):WaitForChild("Images"):WaitForChild("EventIcons")
local meleesFolder = ReplicatedStorage:WaitForChild("Melees")
local skinsFolder = ReplicatedStorage:WaitForChild("Skins")
local weaponUnusualsFolder = ReplicatedStorage:WaitForChild("ItemUnusuals"):WaitForChild("WeaponSkins")
local weaponsFolder = ReplicatedStorage:WaitForChild("Weapons")
local favwep = ReplicatedStorage:FindFirstChild("FavoriteWeapons")
local KillIcons = ReplicatedStorage:WaitForChild("KillIcons")
local Debris = Workspace:WaitForChild("Debris")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local data = player:WaitForChild("Data")
local meleeValue = data:WaitForChild("Melee")
local playermodelValue = data:WaitForChild("Skin")
local gunskinValue = player:WaitForChild("Equipped")
local viewmodelValue = playermodelValue:WaitForChild("Sleeve")
local function findKillswitchBool()
local containers = {
script,
playerGui,
player,
ReplicatedStorage,
Workspace,
}
for _, container in ipairs(containers) do
if container then
local found = container:FindFirstChild("killswitch", true)
if found and found:IsA("BoolValue") then
return found
end
end
end
return nil
end
local killswitch = findKillswitchBool()
if not killswitch then
killswitch = Instance.new("BoolValue")
killswitch.Name = "killswitch"
killswitch.Value = false
killswitch.Parent = script
end
killswitch.Value = true
task.wait(1)
if killswitch and killswitch.Parent then
killswitch.Value = false
end
local isKilled = false
local scriptConnections = {}
local scriptThreads = {}
local function trackConn(conn)
if conn then
table.insert(scriptConnections, conn)
end
return conn
end
local function spawnTracked(fn)
local co = task.spawn(function(...)
if isKilled then return end
fn(...)
end)
table.insert(scriptThreads, co)
return co
end
local meleeChoices = {
{
Name = "ACT Trophy",
Quality = "Promo",
Switch = "Balloon Sword"
},
{
Name = "Ban Hammer",
Quality = "Promo",
Switch = "Crowbar"
},
{
Name = "Let The Skies Fall",
Quality = "Remains of a Comet",
Switch = "Mop"
},
{
Name = "Da Melee",
Quality = "Bundle",
Switch = "Calculator"
},
{
Name = "Assimilator",
Quality = "Bundle",
Switch = "Can Mace"
},
{
Name = "Pumpkin Staff",
Quality = "Epic",
Switch = "Paddle"
},
{
Name = "Moderation Hammer",
Quality = "Promo",
Switch = "Sledgehammer"
},
{
Name = "Rubber Hammer",
Quality = "Epic",
Switch = "Makeshift Axe"
},
{
Name = "Killbrick Melee",
Quality = "Rare",
Switch = "Machete"
},
{
Name = "Bouquet",
Quality = "Common",
Event = "Valentines",
Switch = "Baton"
},
{
Name = "Bat",
Quality = "Common",
Event = "Summer",
Switch = "Newspaper"
},
{
Name = "Bloxy",
Quality = "Promo",
Switch = "Combat Knife"
},
{
Name = "Swordfish",
Quality = "Epic",
Event = "Christmas",
Switch = "Fish"
},
{
Name = "Icicle",
Quality = "Epic",
Event = "Christmas",
Switch = "Tactical Knife"
},
{
Name = "Wrench",
Quality = "Epic",
Event = "Summer",
Switch = "Rusty Pipe"
},
{
Name = "The Darkheart",
Quality = "Quest Item",
Switch = "Classic Sword"
},
{
Name = "The Firebrand",
Quality = "Quest Item",
Switch = "Candleabra"
},
{
Name = "The Illumina",
Quality = "Quest Item",
Switch = "Kukri"
},
{
Name = "Guitar",
Quality = "Quest Item",
Switch = "Coral Blade"
},
{
Name = "Toy Tree",
Quality = "Rare",
Switch = "Blade"
},
{
Name = "Space Katana",
Quality = "Legendary",
Event = "Galactic Assault",
Switch = "Katana"
},
{
Name = "OG Space Katana",
Quality = "Legendary-Old",
Event = "Galactic Assault",
Switch = "Katana"
},
{
Name = "Scythe",
Quality = "Epic",
Event = "Halloween",
Switch = "Bat Axe"
},
{
Name = "Seal",
Quality = "Bundle",
Switch = "Crowbar"
},
{
Name = "Handy Candy",
Quality = "Epic",
Event = "Halloween",
Switch = "Kunai"
}
}
local skinChoice = "1x1x1"
local weaponName = "Very Long Bat"
local originalEquippedSkin = gunskinValue.Value
gunskinValue.Value = "Creator"
local function cacheOriginalVisibility(instance)
if instance:IsA("BasePart") or instance:IsA("MeshPart") or instance:IsA("Decal") or instance:IsA("Texture") then
if instance:GetAttribute("OrigTransparency") == nil then
instance:SetAttribute("OrigTransparency", instance.Transparency)
end
elseif instance:IsA("ParticleEmitter") then
if instance:GetAttribute("OrigEnabled") == nil then
instance:SetAttribute("OrigEnabled", instance.Enabled)
end
end
end
local function applyCachedVisibility(instance, hidden)
cacheOriginalVisibility(instance)
if instance:IsA("BasePart") or instance:IsA("MeshPart") or instance:IsA("Decal") or instance:IsA("Texture") then
if hidden then
instance.Transparency = 1
else
local original = instance:GetAttribute("OrigTransparency")
if original ~= nil then instance.Transparency = original end
end
elseif instance:IsA("ParticleEmitter") then
if hidden then
instance.Enabled = false
else
local original = instance:GetAttribute("OrigEnabled")
if original ~= nil then instance.Enabled = original end
end
end
end
local function setClonedWeaponHidden(model, hidden)
if isKilled or not model then return end
local weaponPart = model:FindFirstChild("Model")
if not (weaponPart and weaponPart:IsA("BasePart")) then return end
applyCachedVisibility(weaponPart, hidden)
for _, desc in ipairs(weaponPart:GetDescendants()) do
applyCachedVisibility(desc, hidden)
end
end
local function applyModel(model)
if isKilled then return end
for _, item in ipairs(model:GetDescendants()) do
if (item:IsA("BasePart") or item:IsA("MeshPart")) and item.Name == "Model" then
item:Destroy()
end
end
local weapon = weaponsFolder:FindFirstChild(weaponName)
if not weapon then return end
local weaponModel = weapon:FindFirstChild("Model")
if not (weaponModel and weaponModel:IsA("MeshPart")) then return end
local clonedWeapon = weaponModel:Clone()
clonedWeapon.Parent = model
clonedWeapon.Anchored = false
clonedWeapon.CanCollide = false
local gunWeld = weaponModel:FindFirstChild("GunWeld")
local rightHand = model:FindFirstChild("RightHand")
local humanoid = model:FindFirstChildWhichIsA("Humanoid")
if humanoid then
local animator = humanoid:FindFirstChildWhichIsA("Animator")
or Instance.new("Animator", humanoid)
local equipAnim = weapon:FindFirstChild("Equip", true)
local idleAnim = weapon:FindFirstChild("Idle", true)
if equipAnim and idleAnim then
local equipTrack = animator:LoadAnimation(equipAnim)
local idleTrack = animator:LoadAnimation(idleAnim)
equipTrack:Play()
equipTrack.Stopped:Once(function()
if isKilled then return end
idleTrack.Looped = true
idleTrack:Play()
end)
end
end
setClonedWeaponHidden(model, false)
end
local locker = playerGui:WaitForChild("Menew"):WaitForChild("Locker")
local slots = locker:WaitForChild("Slots")
local melees = slots:WaitForChild("Melees")
local equipFrame = locker:WaitForChild("Equipping")
local scrolling = equipFrame:WaitForChild("ScrollingFrame")
local function updateCloneLabel(label)
if isKilled then return end
if label and label:IsA("TextLabel") then
label.Text = meleeValue.Value
end
end
for _, v in ipairs(melees:GetChildren()) do
if v.Name == "CloneLabel" and v:IsA("TextLabel") then
updateCloneLabel(v)
end
end
trackConn(melees.ChildAdded:Connect(function(child)
if isKilled then return end
if child.Name == "CloneLabel" and child:IsA("TextLabel") then
task.defer(function()
if not isKilled then
updateCloneLabel(child)
end
end)
end
end))
trackConn(meleeValue:GetPropertyChangedSignal("Value"):Connect(function()
if isKilled then return end
for _, v in ipairs(melees:GetChildren()) do
if v.Name == "CloneLabel" and v:IsA("TextLabel") then
updateCloneLabel(v)
end
end
end))
spawnTracked(function()
while not isKilled do
local currentEquip = locker:FindFirstChild("Equipping")
local currentScrolling = currentEquip and currentEquip:FindFirstChild("ScrollingFrame")
if currentScrolling then
for _, config in ipairs(meleeChoices) do
if isKilled then break end
local frame = currentScrolling:FindFirstChild(config.Switch)
if frame then
local imgValue = imageFolder:FindFirstChild(config.Name)
local qValue = qualityFolder:FindFirstChild(config.Quality)
local textLabel = frame:FindFirstChild("TextLabel")
local imageLabel = frame:FindFirstChild("Item")
local quality = frame:FindFirstChild("Quality")
if textLabel and textLabel.Text ~= config.Name then
textLabel.Text = config.Name
end
if imageLabel and imgValue and imageLabel.Image ~= imgValue.Value then
imageLabel.Image = imgValue.Value
end
if quality and qValue and quality.ImageColor3 ~= qValue.Value then
quality.ImageColor3 = qValue.Value
end
local eventImage = frame:FindFirstChild("EventImage")
if eventImage then
if config.Event then
local eventValue = eventIconFolder:FindFirstChild(config.Event)
if eventValue then
eventImage.Image = eventValue.Value
eventImage.Visible = true
else
eventImage.Visible = false
end
else
eventImage.Visible = false
end
end
end
end
end
task.wait()
end
end)
local function syncMeleeFromSlotImage()
if isKilled then return end
local slotMelees = locker:FindFirstChild("Slots") and locker.Slots:FindFirstChild("Melees")
local item = slotMelees and slotMelees:FindFirstChild("Item")
if not (item and item:IsA("ImageLabel")) then return end
local currentImage = item.Image
for _, config in ipairs(meleeChoices) do
local imgValue = imageFolder:FindFirstChild(config.Name)
if imgValue and imgValue.Value == currentImage then
if meleeValue.Value ~= config.Name then
meleeValue.Value = config.Name
end
break
end
end
end
local slotMeleesRef = slots:FindFirstChild("Melees")
local function hookLockerMeleeItem()
if isKilled then return end
local currentSlotMelees = locker:FindFirstChild("Slots") and locker.Slots:FindFirstChild("Melees")
if not currentSlotMelees then return end
local item = currentSlotMelees:FindFirstChild("Item")
if not (item and item:IsA("ImageLabel")) then return end
local function onImageChanged()
if isKilled then return end
local currentImage = item.Image
for _, config in ipairs(meleeChoices) do
local imgValue = imageFolder:FindFirstChild(config.Name)
if imgValue and imgValue.Value == currentImage then
if meleeValue.Value ~= config.Name then
meleeValue.Value = config.Name
end
break
end
end
end
if not item:GetAttribute("MeleeSyncConnected") then
item:SetAttribute("MeleeSyncConnected", true)
trackConn(item:GetPropertyChangedSignal("Image"):Connect(onImageChanged))
trackConn(item.Changed:Connect(function(prop)
if prop == "Image" then
onImageChanged()
end
end))
end
onImageChanged()
end
hookLockerMeleeItem()
trackConn(melees.ChildAdded:Connect(function(child)
if isKilled then return end
if child.Name == "Item" then
task.defer(function()
if not isKilled then
hookLockerMeleeItem()
end
end)
end
end))
spawnTracked(function()
while not isKilled do
task.wait()
if isKilled then break end
hookLockerMeleeItem()
end
end)
local baseMeleeItems = {}
local generatedMeleeItems = {}
for _, item in ipairs(meleesFolder:GetChildren()) do
if not item.Name:match("_CUSTOMIZER_ORIGINAL$") and not item:GetAttribute("MeleeCustomizerGenerated") then
baseMeleeItems[item.Name] = item
end
end
local function getBaseMelee(name)
return baseMeleeItems[name]
end
local function restoreMeleeTarget(targetName)
local generated = generatedMeleeItems[targetName]
if generated then
generated:Destroy()
generatedMeleeItems[targetName] = nil
end
local original = baseMeleeItems[targetName]
if original then
original.Name = targetName
original.Parent = meleesFolder
end
end
local function applyMeleeChoice(config)
if type(config) ~= "table" or type(config.Name) ~= "string" or type(config.Switch) ~= "string" then
return false, "Invalid configuration"
end
local source = getBaseMelee(config.Name)
local target = getBaseMelee(config.Switch)
if not source then
return false, "Source melee does not exist: " .. config.Name
end
if not target then
return false, "Target melee does not exist: " .. config.Switch
end
if config.Name == config.Switch then
return false, "Source and target cannot be the same melee"
end
restoreMeleeTarget(config.Switch)
target.Name = config.Switch .. "_CUSTOMIZER_ORIGINAL"
local clone = source:Clone()
clone.Name = config.Switch
clone:SetAttribute("MeleeCustomizerGenerated", true)
clone.Parent = meleesFolder
generatedMeleeItems[config.Switch] = clone
return true
end
local function restoreAllMeleeChoices()
for targetName in pairs(generatedMeleeItems) do
restoreMeleeTarget(targetName)
end
end
for _, choice in ipairs(meleeChoices) do
local ok, reason = applyMeleeChoice(choice)
if not ok then
warn("Melee customization failed:", reason)
end
end
local customizerGui = Instance.new("ScreenGui")
customizerGui.Name = "MeleeCustomizer"
customizerGui.ResetOnSpawn = false
customizerGui.IgnoreGuiInset = false
customizerGui.DisplayOrder = 100
customizerGui.Parent = playerGui
local function createCorner(parent, radius)
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, radius or 6)
corner.Parent = parent
return corner
end
local function createStroke(parent, color, thickness)
local stroke = Instance.new("UIStroke")
stroke.Color = color or Color3.fromRGB(65, 65, 75)
stroke.Thickness = thickness or 1
stroke.Parent = parent
return stroke
end
local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ToggleButton"
toggleButton.Size = UDim2.fromOffset(124, 36)
toggleButton.Position = UDim2.new(1, -136, 0, 12)
toggleButton.BackgroundColor3 = Color3.fromRGB(35, 35, 43)
toggleButton.TextColor3 = Color3.fromRGB(240, 240, 245)
toggleButton.Text = "Show GUIs"
toggleButton.TextSize = 13
toggleButton.Font = Enum.Font.GothamSemibold
toggleButton.Visible = true
toggleButton.ZIndex = 50
toggleButton.Parent = customizerGui
createCorner(toggleButton, 8)
createStroke(toggleButton, Color3.fromRGB(90, 90, 108), 1.5)
local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(550, 560)
panel.Position = UDim2.new(0.5, -565, 0.5, -280)
panel.BackgroundColor3 = Color3.fromRGB(23, 23, 29)
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = customizerGui
createCorner(panel, 10)
createStroke(panel, Color3.fromRGB(75, 75, 88), 1)
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
header.BorderSizePixel = 0
header.Parent = panel
createCorner(header, 10)
local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(14, 0)
title.Size = UDim2.new(1, -60, 1, 0)
title.Font = Enum.Font.GothamBold
title.Text = "MELEE CUSTOMIZER"
title.TextColor3 = Color3.fromRGB(245, 245, 250)
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header
local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(32, 28)
closeButton.Position = UDim2.new(1, -38, 0, 7)
closeButton.BackgroundColor3 = Color3.fromRGB(65, 40, 43)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.fromRGB(255, 235, 235)
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 13
closeButton.Parent = header
createCorner(closeButton, 6)
local function makeLabel(text, position, size, parent)
local label = Instance.new("TextLabel")
label.BackgroundTransparency = 1
label.Position = position
label.Size = size
label.Font = Enum.Font.GothamSemibold
label.Text = text
label.TextColor3 = Color3.fromRGB(195, 195, 205)
label.TextSize = 11
label.TextXAlignment = Enum.TextXAlignment.Left
label.Parent = parent
return label
end
local function makeInput(name, placeholder, position, width)
local input = Instance.new("TextBox")
input.Name = name
input.Position = position
input.Size = UDim2.fromOffset(width, 32)
input.BackgroundColor3 = Color3.fromRGB(37, 37, 46)
input.BorderSizePixel = 0
input.ClearTextOnFocus = false
input.Font = Enum.Font.Gotham
input.PlaceholderText = placeholder
input.PlaceholderColor3 = Color3.fromRGB(125, 125, 138)
input.Text = ""
input.TextColor3 = Color3.fromRGB(240, 240, 245)
input.TextSize = 12
input.Parent = panel
createCorner(input, 6)
createStroke(input, Color3.fromRGB(65, 65, 76))
return input
end
makeLabel("SOURCE MELEE", UDim2.fromOffset(16, 54), UDim2.fromOffset(240, 18), panel)
local sourceInput = makeInput("SourceInput", "Exact melee name to copy", UDim2.fromOffset(16, 74), 192)
makeLabel("TARGET SLOT", UDim2.fromOffset(280, 54), UDim2.fromOffset(240, 18), panel)
local targetInput = makeInput("TargetInput", "Exact melee name to replace", UDim2.fromOffset(280, 74), 254)
makeLabel("QUALITY", UDim2.fromOffset(16, 116), UDim2.fromOffset(120, 18), panel)
local qualityInput = makeInput("QualityInput", "Unknown", UDim2.fromOffset(16, 136), 155)
makeLabel("EVENT (OPTIONAL)", UDim2.fromOffset(185, 116), UDim2.fromOffset(180, 18), panel)
local eventInput = makeInput("EventInput", "Event name", UDim2.fromOffset(185, 136), 175)
local statusLabel = Instance.new("TextLabel")
statusLabel.BackgroundTransparency = 1
statusLabel.Position = UDim2.fromOffset(16, 174)
statusLabel.Size = UDim2.new(1, -32, 0, 20)
statusLabel.Font = Enum.Font.Gotham
statusLabel.Text = "Select an entry below or enter melee names manually."
statusLabel.TextColor3 = Color3.fromRGB(165, 165, 178)
statusLabel.TextSize = 11
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
statusLabel.Parent = panel
local listTitle = makeLabel("CURRENT SUBSTITUTIONS", UDim2.fromOffset(16, 263), UDim2.fromOffset(250, 18), panel)
local configList = Instance.new("ScrollingFrame")
configList.Name = "ConfigList"
configList.Position = UDim2.fromOffset(16, 283)
configList.Size = UDim2.fromOffset(518, 261)
configList.BackgroundColor3 = Color3.fromRGB(30, 30, 37)
configList.BorderSizePixel = 0
configList.ScrollBarThickness = 5
configList.CanvasSize = UDim2.new()
configList.AutomaticCanvasSize = Enum.AutomaticSize.Y
configList.Parent = panel
createCorner(configList, 6)
local listLayout = Instance.new("UIGridLayout")
listLayout.CellSize = UDim2.fromOffset(108, 108)
listLayout.CellPadding = UDim2.fromOffset(6, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
listLayout.Parent = configList
local itemTemplate = playerGui:WaitForChild("Menew"):WaitForChild("Templates"):WaitForChild("ItemTemp")
local sourcePreview = itemTemplate:Clone()
sourcePreview.Name = "SourcePreview"
sourcePreview.Visible = true
sourcePreview.Position = UDim2.fromOffset(214, 70)
sourcePreview.Size = UDim2.fromOffset(54, 42)
sourcePreview.Parent = panel
local listPadding = Instance.new("UIPadding")
listPadding.PaddingTop = UDim.new(0, 5)
listPadding.PaddingBottom = UDim.new(0, 5)
listPadding.PaddingLeft = UDim.new(0, 5)
listPadding.PaddingRight = UDim.new(0, 5)
listPadding.Parent = configList
local selectedIndex
local configCards = {}
local function setStatus(message, good)
statusLabel.Text = message
statusLabel.TextColor3 = good and Color3.fromRGB(135, 220, 155) or Color3.fromRGB(235, 145, 145)
end
local function setItemVisual(itemButton, config)
local itemImage = itemButton:FindFirstChild("Item")
local qualityImage = itemButton:FindFirstChild("Quality")
local eventImage = itemButton:FindFirstChild("EventImage")
local nameLabel = itemButton:FindFirstChild("TextLabel")
local imageValue = config.Name and imageFolder:FindFirstChild(config.Name)
local qualityValue = config.Quality and qualityFolder:FindFirstChild(config.Quality)
if itemImage and itemImage:IsA("ImageLabel") then
itemImage.Image = imageValue and imageValue.Value or ""
end
if qualityImage and (qualityImage:IsA("ImageLabel") or qualityImage:IsA("ImageButton")) then
qualityImage.ImageColor3 = qualityValue and qualityValue.Value or Color3.fromRGB(120, 120, 120)
end
if nameLabel and nameLabel:IsA("TextLabel") then
nameLabel.Text = config.Name or ""
end
if eventImage and (eventImage:IsA("ImageLabel") or eventImage:IsA("ImageButton")) then
local eventValue = config.Event and eventIconFolder:FindFirstChild(config.Event)
eventImage.Image = eventValue and eventValue.Value or ""
eventImage.Visible = eventValue ~= nil
end
end
local function makeTemplateButton(config, parent, name, size)
local entry = itemTemplate:Clone()
entry.Name = name
entry.Visible = true
entry.Size = size
entry.LayoutOrder = 1
entry.Parent = parent
setItemVisual(entry, config)
local clickTarget
if entry:IsA("GuiButton") then
clickTarget = entry
else
clickTarget = Instance.new("TextButton")
clickTarget.Name = "ClickTarget"
clickTarget.BackgroundTransparency = 1
clickTarget.Text = ""
clickTarget.Size = UDim2.fromScale(1, 1)
clickTarget.ZIndex = 20
clickTarget.Parent = entry
end
return entry, clickTarget
end
local function updateSourcePreview()
local previewName = sourceInput.Text:gsub("^%s+", ""):gsub("%s+$", "")
local previewQuality = qualityInput.Text:gsub("^%s+", ""):gsub("%s+$", "")
local previewEvent = eventInput.Text:gsub("^%s+", ""):gsub("%s+$", "")
setItemVisual(sourcePreview, {
Name = previewName,
Quality = previewQuality ~= "" and previewQuality or "Unknown",
Event = previewEvent ~= "" and previewEvent or nil
})
end
trackConn(sourceInput:GetPropertyChangedSignal("Text"):Connect(updateSourcePreview))
trackConn(qualityInput:GetPropertyChangedSignal("Text"):Connect(updateSourcePreview))
trackConn(eventInput:GetPropertyChangedSignal("Text"):Connect(updateSourcePreview))
local function updateConfigSelectionHighlights()
for idx, card in pairs(configCards) do
if card and card.Parent then
card.BackgroundColor3 = (selectedIndex == idx)
and Color3.fromRGB(65, 65, 82)
or Color3.fromRGB(36, 36, 44)
end
end
end
local function rebuildConfigList()
table.clear(configCards)
for _, child in ipairs(configList:GetChildren()) do
if child ~= listLayout and not child:IsA("UIPadding") then
child:Destroy()
end
end
for index, config in ipairs(meleeChoices) do
if isKilled then return end
local entry, clickTarget = makeTemplateButton(config, configList, "Entry" .. index, UDim2.fromOffset(108, 108))
entry.LayoutOrder = index
configCards[index] = entry
trackConn(clickTarget.Activated:Connect(function()
if isKilled then return end
selectedIndex = index
sourceInput.Text = config.Name or ""
targetInput.Text = config.Switch or ""
qualityInput.Text = config.Quality or "Unknown"
eventInput.Text = config.Event or ""
updateSourcePreview()
updateConfigSelectionHighlights()
setStatus("Selected substitution " .. index .. " | Target: " .. config.Switch, true)
end))
if index % 15 == 0 then
task.wait()
end
end
updateConfigSelectionHighlights()
end
local function findConfigByTarget(targetName, exceptIndex)
for index, config in ipairs(meleeChoices) do
if index ~= exceptIndex and config.Switch == targetName then
return index
end
end
end
local function readConfig()
local sourceName = sourceInput.Text:gsub("^%s+", ""):gsub("%s+$", "")
local targetName = targetInput.Text:gsub("^%s+", ""):gsub("%s+$", "")
local qualityName = qualityInput.Text:gsub("^%s+", ""):gsub("%s+$", "")
local eventName = eventInput.Text:gsub("^%s+", ""):gsub("%s+$", "")
if sourceName == "" or targetName == "" then
return nil, "Enter both a source melee and a target slot"
end
if not getBaseMelee(sourceName) then
return nil, "Source melee not found: " .. sourceName
end
if not getBaseMelee(targetName) then
return nil, "Target melee not found: " .. targetName
end
if sourceName == targetName then
return nil, "Source and target cannot be the same melee"
end
if findConfigByTarget(targetName, selectedIndex) then
return nil, "That target slot is already used by another substitution"
end
return {
Name = sourceName,
Switch = targetName,
Quality = qualityName ~= "" and qualityName or "Unknown",
Event = eventName ~= "" and eventName or nil
}
end
local function makeActionButton(name, text, position, width, color)
local button = Instance.new("TextButton")
button.Name = name
button.Position = position
button.Size = UDim2.fromOffset(width, 30)
button.BackgroundColor3 = color
button.BorderSizePixel = 0
button.Font = Enum.Font.GothamSemibold
button.Text = text
button.TextColor3 = Color3.fromRGB(245, 245, 248)
button.TextSize = 11
button.ZIndex = 5
button.Parent = panel
createCorner(button, 6)
return button
end
local addButton = makeActionButton("AddButton", "ADD", UDim2.fromOffset(16, 198), 90, Color3.fromRGB(42, 105, 68))
local changeButton = makeActionButton("ChangeButton", "CHANGE", UDim2.fromOffset(114, 198), 90, Color3.fromRGB(57, 83, 135))
local removeButton = makeActionButton("RemoveButton", "REMOVE", UDim2.fromOffset(212, 198), 90, Color3.fromRGB(130, 65, 65))
local revertButton = makeActionButton("RevertButton", "REVERT ALL", UDim2.fromOffset(310, 198), 108, Color3.fromRGB(105, 82, 45))
local clearButton = makeActionButton("ClearButton", "CLEAR FIELDS", UDim2.fromOffset(426, 198), 108, Color3.fromRGB(65, 65, 75))
trackConn(addButton.MouseButton1Click:Connect(function()
if isKilled then return end
local config, reason = readConfig()
if not config then
setStatus(reason, false)
return
end
table.insert(meleeChoices, config)
local ok, applyReason = applyMeleeChoice(config)
if not ok then
table.remove(meleeChoices, #meleeChoices)
setStatus(applyReason, false)
return
end
selectedIndex = #meleeChoices
spawnTracked(rebuildConfigList)
setStatus("Added: " .. config.Name .. " → " .. config.Switch, true)
end))
trackConn(changeButton.MouseButton1Click:Connect(function()
if isKilled then return end
if not selectedIndex or not meleeChoices[selectedIndex] then
setStatus("Select a substitution to change first", false)
return
end
local config, reason = readConfig()
if not config then
setStatus(reason, false)
return
end
local oldConfig = meleeChoices[selectedIndex]
local oldTarget = oldConfig.Switch
restoreMeleeTarget(oldTarget)
meleeChoices[selectedIndex] = config
local ok, applyReason = applyMeleeChoice(config)
if not ok then
meleeChoices[selectedIndex] = oldConfig
applyMeleeChoice(oldConfig)
setStatus(applyReason, false)
return
end
spawnTracked(rebuildConfigList)
setStatus("Updated substitution", true)
end))
trackConn(removeButton.MouseButton1Click:Connect(function()
if isKilled then return end
if not selectedIndex or not meleeChoices[selectedIndex] then
setStatus("Select a substitution to remove first", false)
return
end
local config = table.remove(meleeChoices, selectedIndex)
restoreMeleeTarget(config.Switch)
selectedIndex = nil
sourceInput.Text = ""
targetInput.Text = ""
qualityInput.Text = ""
eventInput.Text = ""
spawnTracked(rebuildConfigList)
setStatus("Removed and restored: " .. config.Switch, true)
end))
trackConn(revertButton.MouseButton1Click:Connect(function()
if isKilled then return end
restoreAllMeleeChoices()
table.clear(meleeChoices)
selectedIndex = nil
sourceInput.Text = ""
targetInput.Text = ""
qualityInput.Text = ""
eventInput.Text = ""
spawnTracked(rebuildConfigList)
setStatus("All melee substitutions have been reverted", true)
end))
trackConn(clearButton.MouseButton1Click:Connect(function()
if isKilled then return end
selectedIndex = nil
sourceInput.Text = ""
targetInput.Text = ""
qualityInput.Text = ""
eventInput.Text = ""
updateConfigSelectionHighlights()
setStatus("Fields cleared", true)
end))
updateSourcePreview()
spawnTracked(rebuildConfigList)
local browserFrame = Instance.new("Frame")
browserFrame.Name = "BrowserFrame"
browserFrame.Position = configList.Position
browserFrame.Size = configList.Size
browserFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 37)
browserFrame.BorderSizePixel = 0
browserFrame.Visible = false
browserFrame.Parent = panel
createCorner(browserFrame, 6)
local browserTitle = Instance.new("TextLabel")
browserTitle.BackgroundTransparency = 1
browserTitle.Position = UDim2.fromOffset(8, 3)
browserTitle.Size = UDim2.new(1, -46, 0, 20)
browserTitle.Font = Enum.Font.GothamSemibold
browserTitle.TextColor3 = Color3.fromRGB(225, 225, 235)
browserTitle.TextSize = 11
browserTitle.TextXAlignment = Enum.TextXAlignment.Left
browserTitle.Parent = browserFrame
local browserClose = Instance.new("TextButton")
browserClose.Size = UDim2.fromOffset(28, 22)
browserClose.Position = UDim2.new(1, -32, 0, 2)
browserClose.BackgroundColor3 = Color3.fromRGB(75, 48, 52)
browserClose.Text = "X"
browserClose.TextColor3 = Color3.fromRGB(255, 240, 240)
browserClose.Font = Enum.Font.GothamBold
browserClose.TextSize = 11
browserClose.Parent = browserFrame
createCorner(browserClose, 5)
local browserList = Instance.new("ScrollingFrame")
browserList.Name = "BrowserList"
browserList.Position = UDim2.fromOffset(6, 27)
browserList.Size = UDim2.new(1, -12, 1, -33)
browserList.BackgroundTransparency = 1
browserList.BorderSizePixel = 0
browserList.ScrollBarThickness = 5
browserList.AutomaticCanvasSize = Enum.AutomaticSize.Y
browserList.CanvasSize = UDim2.new()
browserList.Parent = browserFrame
local browserLayout = Instance.new("UIGridLayout")
browserLayout.CellSize = UDim2.fromOffset(108, 108)
browserLayout.CellPadding = UDim2.fromOffset(6, 6)
browserLayout.SortOrder = Enum.SortOrder.LayoutOrder
browserLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
browserLayout.Parent = browserList
local browserPadding = Instance.new("UIPadding")
browserPadding.PaddingRight = UDim.new(0, 4)
browserPadding.Parent = browserList
local function getMetaValue(object, names)
for _, name in ipairs(names) do
local attribute = object:GetAttribute(name)
if attribute ~= nil then
return tostring(attribute)
end
local child = object:FindFirstChild(name, true)
if child and child:IsA("ValueBase") then
return tostring(child.Value)
end
end
end
local function normalizeAssetId(value)
if type(value) ~= "string" then return "" end
local trimmed = value:match("^%s*(.-)%s*$")
if not trimmed or trimmed == "" then return "" end
if trimmed:find("rbxassetid://", 1, true) then
return trimmed
end
local digits = trimmed:match("%d+")
if digits then
return "rbxassetid://" .. digits
end
return trimmed
end
local function getSkinIcon(object)
if object:IsA("ValueBase") then
local normalized = normalizeAssetId(tostring(object.Value))
if normalized ~= "" then return normalized end
end
local icon = getMetaValue(object, {"Icon", "Image", "ImageId", "Thumbnail", "TextureId", "SkinImage", "Value"})
if icon and icon ~= "" then
local normalized = normalizeAssetId(icon)
if normalized ~= "" then return normalized end
end
for _, desc in ipairs(object:GetDescendants()) do
if desc:IsA("ValueBase") and typeof(desc.Value) == "string" then
local normalized = normalizeAssetId(desc.Value)
if normalized ~= "" then
return normalized
end
end
end
for _, desc in ipairs(object:GetDescendants()) do
if desc:IsA("ImageLabel") or desc:IsA("ImageButton") then
local normalized = normalizeAssetId(desc.Image)
if normalized ~= "" then return normalized end
elseif desc:IsA("Decal") or desc:IsA("Texture") then
local normalized = normalizeAssetId(desc.Texture)
if normalized ~= "" then return normalized end
elseif desc:IsA("MeshPart") then
local normalized = normalizeAssetId(desc.TextureID)
if normalized ~= "" then return normalized end
elseif desc:IsA("SpecialMesh") then
local normalized = normalizeAssetId(desc.TextureId)
if normalized ~= "" then return normalized end
end
end
return ""
end
local function clearBrowser()
for _, child in ipairs(browserList:GetChildren()) do
if child ~= browserLayout and not child:IsA("UIPadding") then
child:Destroy()
end
end
end
local browserBuildToken = 0
local function showBrowser(mode)
if isKilled then return end
browserBuildToken += 1
local currentToken = browserBuildToken
clearBrowser()
configList.Visible = false
listTitle.Text = "BROWSE " .. string.upper(mode)
browserTitle.Text = "Select an entry — you can still type names manually"
browserFrame.Visible = true
local entries = {}
if mode == "Source Melee" or mode == "Target Melee" then
for meleeName, object in pairs(baseMeleeItems) do
table.insert(entries, {Object = object, Name = meleeName, Kind = "Melee"})
end
elseif mode == "Weapon Skin" then
for _, object in ipairs(skinsFolder:GetChildren()) do
table.insert(entries, {Object = object, Name = object.Name, Kind = "Skin"})
end
elseif mode == "Quality" then
for _, object in ipairs(qualityFolder:GetChildren()) do
table.insert(entries, {Object = object, Name = object.Name, Kind = "Quality"})
end
elseif mode == "Event Icon" then
for _, object in ipairs(eventIconFolder:GetChildren()) do
table.insert(entries, {Object = object, Name = object.Name, Kind = "Event"})
end
end
table.sort(entries, function(a, b) return a.Name:lower() < b.Name:lower() end)
spawnTracked(function()
for index, entryData in ipairs(entries) do
if isKilled or currentToken ~= browserBuildToken or not browserFrame.Visible then
return
end
local object = entryData.Object
local row = itemTemplate:Clone()
row.Name = "BrowserEntry_" .. index
row.Visible = true
row.Size = UDim2.fromOffset(108, 108)
row.LayoutOrder = index
row.Parent = browserList
local config = {
Name = entryData.Name,
Quality = getMetaValue(object, {"Quality", "Rarity"}) or "Unknown",
Event = getMetaValue(object, {"Event", "EventName"})
}
setItemVisual(row, config)
local itemImage = row:FindFirstChild("Item")
if entryData.Kind == "Skin" and itemImage and (itemImage:IsA("ImageLabel") or itemImage:IsA("ImageButton")) then
itemImage.Image = getSkinIcon(object)
elseif entryData.Kind == "Quality" then
local qImage = row:FindFirstChild("Quality")
if qImage and (qImage:IsA("ImageLabel") or qImage:IsA("ImageButton")) then
qImage.ImageColor3 = object.Value
end
if itemImage and (itemImage:IsA("ImageLabel") or itemImage:IsA("ImageButton")) then
itemImage.Image = ""
end
elseif entryData.Kind == "Event" then
local eventImage = row:FindFirstChild("EventImage")
if eventImage and (eventImage:IsA("ImageLabel") or eventImage:IsA("ImageButton")) then
local value = object:IsA("ValueBase") and tostring(object.Value) or ""
eventImage.Image = value
eventImage.Visible = value ~= ""
end
if itemImage and (itemImage:IsA("ImageLabel") or itemImage:IsA("ImageButton")) then
itemImage.Image = ""
end
end
local clickTarget = row:IsA("GuiButton") and row or Instance.new("TextButton")
if clickTarget ~= row then
clickTarget.Name = "BrowserClickTarget"
clickTarget.BackgroundTransparency = 1
clickTarget.Text = ""
clickTarget.Size = UDim2.fromScale(1, 1)
clickTarget.ZIndex = 30
clickTarget.Parent = row
end
trackConn(clickTarget.Activated:Connect(function()
if isKilled then return end
if mode=="Source Melee"then
sourceInput.Text=entryData.Name
local meleeData=imageFolder:FindFirstChild(entryData.Name)
if meleeData then
local quality=meleeData:FindFirstChild("Quality")
local event=meleeData:FindFirstChild("EventImage")
if quality and quality:IsA("StringValue")then
qualityInput.Text=quality.Value
end
if event and event:IsA("StringValue")then
eventInput.Text=event.Value
end
end
elseif mode == "Target Melee" then
targetInput.Text = entryData.Name
elseif mode == "Weapon Skin" then
if gunskinValue:IsA("ValueBase") then
gunskinValue.Value = entryData.Name
end
setStatus("Selected weapon skin: " .. entryData.Name, true)
elseif mode == "Quality" then
qualityInput.Text = entryData.Name
elseif mode == "Event Icon" then
eventInput.Text = entryData.Name
end
updateSourcePreview()
browserFrame.Visible = false
configList.Visible = true
listTitle.Text = "CURRENT SUBSTITUTIONS"
end))
if index % 15 == 0 then
task.wait()
end
end
end)
end
local weaponSkinPanel
local function makeBrowseButton(name, text, position, width, mode)
local button = Instance.new("TextButton")
button.Name = name
button.Position = position
button.Size = UDim2.fromOffset(width, 25)
button.BackgroundColor3 = Color3.fromRGB(53, 64, 83)
button.BorderSizePixel = 0
button.Font = Enum.Font.GothamSemibold
button.Text = text
button.TextColor3 = Color3.fromRGB(240, 240, 245)
button.TextSize = 10
button.ZIndex = 5
button.Parent = panel
createCorner(button, 5)
trackConn(button.Activated:Connect(function()
if mode=="Weapon Skin"then
if weaponSkinPanel then weaponSkinPanel.Visible=not weaponSkinPanel.Visible end
else
showBrowser(mode)
end
end))
return button
end
makeBrowseButton("BrowseSource", "SOURCE LIST", UDim2.fromOffset(16, 234), 96, "Source Melee")
makeBrowseButton("BrowseTarget", "TARGET LIST", UDim2.fromOffset(118, 234), 96, "Target Melee")
makeBrowseButton("BrowseSkins", "WEAPON SKINS", UDim2.fromOffset(220, 234), 96, "Weapon Skin")
makeBrowseButton("BrowseQuality", "RARITIES", UDim2.fromOffset(322, 234), 96, "Quality")
makeBrowseButton("BrowseEvents", "EVENT ICONS", UDim2.fromOffset(424, 234), 110, "Event Icon")
trackConn(browserClose.Activated:Connect(function()
if isKilled then return end
browserFrame.Visible = false
configList.Visible = true
listTitle.Text = "CURRENT SUBSTITUTIONS"
end))
local weaponUnusualNames={"Collector's Sparkle","Collector's Shine","Collector's Aura"}
local selectedWeaponUnusual
local weaponSkinSelectionStatus
weaponSkinPanel=Instance.new("Frame")
weaponSkinPanel.Name="WeaponSkinPanel"
weaponSkinPanel.Size=UDim2.fromOffset(350,560)
weaponSkinPanel.Position=UDim2.new(0.5,15,0.5,-280)
weaponSkinPanel.BackgroundColor3=Color3.fromRGB(23,23,29)
weaponSkinPanel.BorderSizePixel=0
weaponSkinPanel.Visible=false
weaponSkinPanel.Parent=customizerGui
createCorner(weaponSkinPanel,10)
createStroke(weaponSkinPanel,Color3.fromRGB(75,75,88),1)
local weaponSkinHeader=Instance.new("Frame")
weaponSkinHeader.Name="Header"
weaponSkinHeader.Size=UDim2.new(1,0,0,42)
weaponSkinHeader.BackgroundColor3=Color3.fromRGB(32,32,40)
weaponSkinHeader.BorderSizePixel=0
weaponSkinHeader.Parent=weaponSkinPanel
createCorner(weaponSkinHeader,10)
local weaponSkinTitle=Instance.new("TextLabel")
weaponSkinTitle.BackgroundTransparency=1
weaponSkinTitle.Position=UDim2.fromOffset(14,0)
weaponSkinTitle.Size=UDim2.new(1,-60,1,0)
weaponSkinTitle.Font=Enum.Font.GothamBold
weaponSkinTitle.Text="WEAPON SKINS"
weaponSkinTitle.TextColor3=Color3.fromRGB(245,245,250)
weaponSkinTitle.TextSize=15
weaponSkinTitle.TextXAlignment=Enum.TextXAlignment.Left
weaponSkinTitle.Parent=weaponSkinHeader
local weaponSkinClose=Instance.new("TextButton")
weaponSkinClose.Size=UDim2.fromOffset(32,28)
weaponSkinClose.Position=UDim2.new(1,-38,0,7)
weaponSkinClose.BackgroundColor3=Color3.fromRGB(65,40,43)
weaponSkinClose.Text="X"
weaponSkinClose.TextColor3=Color3.fromRGB(255,235,235)
weaponSkinClose.Font=Enum.Font.GothamBold
weaponSkinClose.TextSize=13
weaponSkinClose.Parent=weaponSkinHeader
createCorner(weaponSkinClose,6)
local unusualLabel=Instance.new("TextLabel")
unusualLabel.BackgroundTransparency=1
unusualLabel.Position=UDim2.fromOffset(12,48)
unusualLabel.Size=UDim2.new(1,-24,0,18)
unusualLabel.Font=Enum.Font.GothamSemibold
unusualLabel.Text="WEAPON UNUSUAL"
unusualLabel.TextColor3=Color3.fromRGB(195,195,205)
unusualLabel.TextSize=11
unusualLabel.TextXAlignment=Enum.TextXAlignment.Left
unusualLabel.Parent=weaponSkinPanel
local unusualButtons={}
local function updateUnusualButtons()
for name,button in pairs(unusualButtons)do
button.BackgroundColor3=selectedWeaponUnusual==name and Color3.fromRGB(74,93,130)or Color3.fromRGB(43,43,53)
end
end
local function getEquippedBaseSkinName()
local equipped=tostring(gunskinValue.Value or "")
for _,unusualName in ipairs(weaponUnusualNames)do
local suffix="_"..unusualName
if equipped:sub(-#suffix)==suffix then
return equipped:sub(1,-#suffix-1)
end
end
return equipped
end
local function setSelectedWeaponUnusual(unusualName)
selectedWeaponUnusual=unusualName
local skinName=getEquippedBaseSkinName()
if skinName~=""and skinName~="Creator"then
 gunskinValue.Value=skinName.."_"..unusualName
end
updateUnusualButtons()
if weaponSkinSelectionStatus then
weaponSkinSelectionStatus.Text="Selected unusual: "..unusualName
end
end
for index,unusualName in ipairs(weaponUnusualNames)do
local button=Instance.new("TextButton")
button.Name="Unusual_"..index
button.Position=UDim2.fromOffset(12+(index-1)*109,70)
button.Size=UDim2.fromOffset(104,34)
button.BackgroundColor3=Color3.fromRGB(43,43,53)
button.BorderSizePixel=0
button.Font=Enum.Font.GothamSemibold
button.Text=unusualName:gsub("Collector's ","")
button.TextColor3=Color3.fromRGB(240,240,245)
button.TextSize=10
button.Parent=weaponSkinPanel
createCorner(button,6)
unusualButtons[unusualName]=button
trackConn(button.Activated:Connect(function()
if isKilled then return end
setSelectedWeaponUnusual(unusualName)
end))
end
weaponSkinSelectionStatus=Instance.new("TextLabel")
weaponSkinSelectionStatus.BackgroundTransparency=1
weaponSkinSelectionStatus.Position=UDim2.fromOffset(12,108)
weaponSkinSelectionStatus.Size=UDim2.new(1,-24,0,18)
weaponSkinSelectionStatus.Font=Enum.Font.Gotham
weaponSkinSelectionStatus.Text="No unusual selected"
weaponSkinSelectionStatus.TextColor3=Color3.fromRGB(165,165,178)
weaponSkinSelectionStatus.TextSize=10
weaponSkinSelectionStatus.TextXAlignment=Enum.TextXAlignment.Left
weaponSkinSelectionStatus.Parent=weaponSkinPanel
local weaponSkinList=Instance.new("ScrollingFrame")
weaponSkinList.Name="WeaponSkinList"
weaponSkinList.Position=UDim2.fromOffset(10,132)
weaponSkinList.Size=UDim2.new(1,-20,1,-142)
weaponSkinList.BackgroundColor3=Color3.fromRGB(30,30,37)
weaponSkinList.BorderSizePixel=0
weaponSkinList.ScrollBarThickness=5
weaponSkinList.AutomaticCanvasSize=Enum.AutomaticSize.Y
weaponSkinList.CanvasSize=UDim2.new()
weaponSkinList.Parent=weaponSkinPanel
createCorner(weaponSkinList,6)
local weaponSkinGrid=Instance.new("UIGridLayout")
weaponSkinGrid.CellSize=UDim2.fromOffset(100,100)
weaponSkinGrid.CellPadding=UDim2.fromOffset(6,6)
weaponSkinGrid.SortOrder=Enum.SortOrder.Name
weaponSkinGrid.HorizontalAlignment=Enum.HorizontalAlignment.Center
weaponSkinGrid.Parent=weaponSkinList
local weaponSkinPadding=Instance.new("UIPadding")
weaponSkinPadding.PaddingTop=UDim.new(0,6)
weaponSkinPadding.PaddingBottom=UDim.new(0,6)
weaponSkinPadding.PaddingLeft=UDim.new(0,5)
weaponSkinPadding.PaddingRight=UDim.new(0,5)
weaponSkinPadding.Parent=weaponSkinList
local function rebuildWeaponSkinList()
for _,child in ipairs(weaponSkinList:GetChildren())do
if child~=weaponSkinGrid and not child:IsA("UIPadding")then child:Destroy()end
end
local skinEntries=skinsFolder:GetChildren()
table.sort(skinEntries,function(a,b)return a.Name:lower()<b.Name:lower()end)
for index,skinObject in ipairs(skinEntries)do
if isKilled then return end
local entry=itemTemplate:Clone()
entry.Name="WeaponSkin_"..index
entry.Visible=true
entry.Size=UDim2.fromOffset(100,100)
entry.LayoutOrder=index
entry.Parent=weaponSkinList
setItemVisual(entry,{Name=skinObject.Name,Quality=getMetaValue(skinObject,{"Quality","Rarity"})or"Unknown",Event=getMetaValue(skinObject,{"Event","EventName"})})
local itemImage=entry:FindFirstChild("Item")
if itemImage and(itemImage:IsA("ImageLabel")or itemImage:IsA("ImageButton"))then
itemImage.Image=getSkinIcon(skinObject)
end
local clickTarget=entry:IsA("GuiButton")and entry or Instance.new("TextButton")
if clickTarget~=entry then
clickTarget.Name="SkinClickTarget"
clickTarget.BackgroundTransparency=1
clickTarget.Text=""
clickTarget.Size=UDim2.fromScale(1,1)
clickTarget.ZIndex=30
clickTarget.Parent=entry
end
trackConn(clickTarget.Activated:Connect(function()
if isKilled then return end
local unusualSuffix=selectedWeaponUnusual and("_"..selectedWeaponUnusual)or""
gunskinValue.Value=skinObject.Name..unusualSuffix
weaponSkinSelectionStatus.Text="Equipped: "..skinObject.Name..(selectedWeaponUnusual and(" + "..selectedWeaponUnusual)or"")
end))
if index%20==0 then task.wait()end
end
end
trackConn(weaponSkinClose.Activated:Connect(function()
if isKilled then return end
weaponSkinPanel.Visible=false
end))
trackConn(skinsFolder.ChildAdded:Connect(function()
if not isKilled then task.defer(rebuildWeaponSkinList)end
end))
trackConn(skinsFolder.ChildRemoved:Connect(function()
if not isKilled then task.defer(rebuildWeaponSkinList)end
end))
local initialEquipped=tostring(originalEquippedSkin or "")
for _,unusualName in ipairs(weaponUnusualNames)do
if initialEquipped:sub(-#("_"..unusualName))=="_"..unusualName then
selectedWeaponUnusual=unusualName
break
end
end
updateUnusualButtons()
if selectedWeaponUnusual then
weaponSkinSelectionStatus.Text="Selected unusual: "..selectedWeaponUnusual
end
spawnTracked(rebuildWeaponSkinList)
local shufflesGui = playerGui:WaitForChild("Shuffles", 10)
local shuffleMeleesFolder = shufflesGui and shufflesGui:WaitForChild("Melees", 10)
local DEFAULT_SHUFFLE_MELEE = "The Firebrand"
local selectedShuffleMelees = {}
local shuffleFolders = {}
local shuffleCardRefs = {}
local function clearShuffleFolders()
if not shuffleMeleesFolder then return end
for _, child in ipairs(shuffleMeleesFolder:GetChildren()) do
child:Destroy()
end
table.clear(shuffleFolders)
end
local function setShuffleMeleeEnabled(meleeName, enabled)
if not shuffleMeleesFolder then return end
if enabled then
if not shuffleFolders[meleeName] then
local folder = Instance.new("Folder")
folder.Name = meleeName
folder.Parent = shuffleMeleesFolder
shuffleFolders[meleeName] = folder
end
else
local existing = shuffleFolders[meleeName] or shuffleMeleesFolder:FindFirstChild(meleeName)
if existing then
existing:Destroy()
end
shuffleFolders[meleeName] = nil
end
end
local shufflePanel = Instance.new("Frame")
shufflePanel.Name = "ShufflePanel"
shufflePanel.Size = UDim2.fromOffset(360, 560)
shufflePanel.Position = UDim2.new(0.5, 5, 0.5, -280)
shufflePanel.BackgroundColor3 = Color3.fromRGB(23, 23, 29)
shufflePanel.BorderSizePixel = 0
shufflePanel.Visible = false
shufflePanel.Parent = customizerGui
createCorner(shufflePanel, 10)
createStroke(shufflePanel, Color3.fromRGB(75, 75, 88), 1)
local shuffleHeader = Instance.new("Frame")
shuffleHeader.Name = "Header"
shuffleHeader.Size = UDim2.new(1, 0, 0, 42)
shuffleHeader.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
shuffleHeader.BorderSizePixel = 0
shuffleHeader.Parent = shufflePanel
createCorner(shuffleHeader, 10)
local shuffleTitle = Instance.new("TextLabel")
shuffleTitle.BackgroundTransparency = 1
shuffleTitle.Position = UDim2.fromOffset(14, 0)
shuffleTitle.Size = UDim2.new(1, -115, 1, 0)
shuffleTitle.Font = Enum.Font.GothamBold
shuffleTitle.Text = "MELEE SHUFFLE"
shuffleTitle.TextColor3 = Color3.fromRGB(245, 245, 250)
shuffleTitle.TextSize = 15
shuffleTitle.TextXAlignment = Enum.TextXAlignment.Left
shuffleTitle.Parent = shuffleHeader
local shuffleClearButton = Instance.new("TextButton")
shuffleClearButton.Name = "ClearShuffleButton"
shuffleClearButton.Size = UDim2.fromOffset(64, 28)
shuffleClearButton.Position = UDim2.new(1, -108, 0, 7)
shuffleClearButton.BackgroundColor3 = Color3.fromRGB(130, 65, 65)
shuffleClearButton.BorderSizePixel = 0
shuffleClearButton.Text = "CLEAR"
shuffleClearButton.TextColor3 = Color3.fromRGB(255, 235, 235)
shuffleClearButton.Font = Enum.Font.GothamBold
shuffleClearButton.TextSize = 11
shuffleClearButton.Parent = shuffleHeader
createCorner(shuffleClearButton, 6)
local shuffleCloseButton = Instance.new("TextButton")
shuffleCloseButton.Name = "CloseButton"
shuffleCloseButton.Size = UDim2.fromOffset(32, 28)
shuffleCloseButton.Position = UDim2.new(1, -38, 0, 7)
shuffleCloseButton.BackgroundColor3 = Color3.fromRGB(65, 40, 43)
shuffleCloseButton.BorderSizePixel = 0
shuffleCloseButton.Text = "X"
shuffleCloseButton.TextColor3 = Color3.fromRGB(255, 235, 235)
shuffleCloseButton.Font = Enum.Font.GothamBold
shuffleCloseButton.TextSize = 13
shuffleCloseButton.Parent = shuffleHeader
createCorner(shuffleCloseButton, 6)
makeLabel(
"Tap/click melees to select or deselect for shuffle:",
UDim2.fromOffset(14, 48),
UDim2.new(1, -28, 0, 18),
shufflePanel
)
local shuffleStatusLabel = Instance.new("TextLabel")
shuffleStatusLabel.BackgroundTransparency = 1
shuffleStatusLabel.Position = UDim2.fromOffset(14, 66)
shuffleStatusLabel.Size = UDim2.new(1, -28, 0, 18)
shuffleStatusLabel.Font = Enum.Font.Gotham
shuffleStatusLabel.Text = shuffleMeleesFolder and "Selected: 0 melees" or "Warning: PlayerGui.Shuffles.Melees not found"
shuffleStatusLabel.TextColor3 = shuffleMeleesFolder and Color3.fromRGB(165, 165, 178) or Color3.fromRGB(235, 145, 145)
shuffleStatusLabel.TextSize = 11
shuffleStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
shuffleStatusLabel.TextTruncate = Enum.TextTruncate.AtEnd
shuffleStatusLabel.Parent = shufflePanel
local shuffleScroll = Instance.new("ScrollingFrame")
shuffleScroll.Name = "ShuffleList"
shuffleScroll.Position = UDim2.fromOffset(14, 90)
shuffleScroll.Size = UDim2.new(1, -28, 1, -104)
shuffleScroll.BackgroundColor3 = Color3.fromRGB(30, 30, 37)
shuffleScroll.BorderSizePixel = 0
shuffleScroll.ScrollBarThickness = 5
shuffleScroll.CanvasSize = UDim2.new()
shuffleScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
shuffleScroll.Parent = shufflePanel
createCorner(shuffleScroll, 6)
local shuffleGrid = Instance.new("UIGridLayout")
shuffleGrid.CellSize = UDim2.fromOffset(102, 102)
shuffleGrid.CellPadding = UDim2.fromOffset(6, 6)
shuffleGrid.SortOrder = Enum.SortOrder.LayoutOrder
shuffleGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
shuffleGrid.Parent = shuffleScroll
local shufflePadding = Instance.new("UIPadding")
shufflePadding.PaddingTop = UDim.new(0, 6)
shufflePadding.PaddingBottom = UDim.new(0, 6)
shufflePadding.PaddingLeft = UDim.new(0, 6)
shufflePadding.PaddingRight = UDim.new(0, 6)
shufflePadding.Parent = shuffleScroll
local function getSelectedShuffleCount()
local count = 0
for _, active in pairs(selectedShuffleMelees) do
if active then
count += 1
end
end
return count
end
local function updateShuffleStatus(customText, isGood)
if customText then
shuffleStatusLabel.Text = customText
shuffleStatusLabel.TextColor3 = (isGood ~= false) and Color3.fromRGB(135, 220, 155) or Color3.fromRGB(235, 145, 145)
return
end
if not shuffleMeleesFolder then
shuffleStatusLabel.Text = "PlayerGui.Shuffles.Melees missing"
shuffleStatusLabel.TextColor3 = Color3.fromRGB(235, 145, 145)
return
end
local count = getSelectedShuffleCount()
shuffleStatusLabel.Text = "Selected: " .. count .. (count == 1 and " melee" or " melees") .. " in Shuffles.Melees"
shuffleStatusLabel.TextColor3 = Color3.fromRGB(165, 165, 178)
end
local function applyShuffleCardState(meleeName)
local ref = shuffleCardRefs[meleeName]
if not ref then return end
local isSelected = selectedShuffleMelees[meleeName] == true
if ref.Card then
ref.Card.BackgroundColor3 = isSelected and Color3.fromRGB(45, 92, 62) or Color3.fromRGB(36, 36, 44)
end
if ref.Stroke then
ref.Stroke.Color = isSelected and Color3.fromRGB(115, 235, 150) or Color3.fromRGB(70, 70, 82)
ref.Stroke.Thickness = isSelected and 2.5 or 1.5
end
if ref.Badge then
ref.Badge.BackgroundColor3 = isSelected and Color3.fromRGB(38, 128, 70) or Color3.fromRGB(28, 28, 34)
ref.Badge.BackgroundTransparency = isSelected and 0.1 or 0.35
ref.Badge.TextColor3 = isSelected and Color3.fromRGB(235, 255, 240) or Color3.fromRGB(185, 185, 195)
ref.Badge.Text = isSelected and "IN SHUFFLE" or "OFF"
end
end
local function enableDefaultShuffleMelee(meleeName)
selectedShuffleMelees[meleeName] = true
setShuffleMeleeEnabled(meleeName, true)
applyShuffleCardState(meleeName)
updateShuffleStatus()
end
local function buildShuffleList()
table.clear(shuffleCardRefs)
for _, child in ipairs(shuffleScroll:GetChildren()) do
if child ~= shuffleGrid and not child:IsA("UIPadding") then
child:Destroy()
end
end
local entries = {}
local seen = {}
for _, cfg in ipairs(meleeChoices) do
if type(cfg.Name) == "string" and not seen[cfg.Name] then
seen[cfg.Name] = true
table.insert(entries, {
Name = cfg.Name,
Quality = cfg.Quality or "Unknown",
Event = cfg.Event
})
end
end
for meleeName, obj in pairs(baseMeleeItems) do
if not seen[meleeName] then
seen[meleeName] = true
table.insert(entries, {
Name = meleeName,
Quality = getMetaValue(obj, { "Quality", "Rarity" }) or "Unknown",
Event = getMetaValue(obj, { "Event", "EventName" })
})
end
end
if not seen[DEFAULT_SHUFFLE_MELEE] then
seen[DEFAULT_SHUFFLE_MELEE] = true
table.insert(entries, {
Name = DEFAULT_SHUFFLE_MELEE,
Quality = "Unknown",
Event = nil
})
end
table.sort(entries, function(a, b)
return a.Name:lower() < b.Name:lower()
end)
for index, entryData in ipairs(entries) do
if isKilled then return end
local card, clickTarget = makeTemplateButton(entryData, shuffleScroll, "ShuffleItem_" .. entryData.Name, UDim2.fromOffset(102, 102))
card.LayoutOrder = index
local stroke = card:FindFirstChildOfClass("UIStroke") or createStroke(card, Color3.fromRGB(70, 70, 82), 1.5)
local badge = Instance.new("TextLabel")
badge.Name = "ShuffleBadge"
badge.Size = UDim2.new(1, -8, 0, 16)
badge.Position = UDim2.fromOffset(4, 4)
badge.BorderSizePixel = 0
badge.Font = Enum.Font.GothamBold
badge.TextSize = 9
badge.ZIndex = 25
badge.Parent = card
createCorner(badge, 4)
shuffleCardRefs[entryData.Name] = {
Card = card,
Stroke = stroke,
Badge = badge
}
applyShuffleCardState(entryData.Name)
trackConn(clickTarget.Activated:Connect(function()
if isKilled then return end
local nextState = not (selectedShuffleMelees[entryData.Name] == true)
selectedShuffleMelees[entryData.Name] = nextState or nil
setShuffleMeleeEnabled(entryData.Name, nextState)
applyShuffleCardState(entryData.Name)
updateShuffleStatus(
(nextState and "Added to shuffle: " or "Removed from shuffle: ") .. entryData.Name,
true
)
end))
if index % 15 == 0 then
task.wait()
end
end
updateShuffleStatus()
end
trackConn(shuffleClearButton.Activated:Connect(function()
if isKilled then return end
for meleeName in pairs(selectedShuffleMelees) do
selectedShuffleMelees[meleeName] = nil
applyShuffleCardState(meleeName)
end
clearShuffleFolders()
updateShuffleStatus("Cleared all shuffle selections & folders", true)
end))
trackConn(shuffleCloseButton.Activated:Connect(function()
if isKilled then return end
shufflePanel.Visible = false
end))
trackConn(closeButton.MouseButton1Click:Connect(function()
if isKilled then return end
panel.Visible = false
end))
local function setBothFramesVisible(visible)
panel.Visible = visible
shufflePanel.Visible = visible
toggleButton.Text = visible and "Hide GUIs" or "Show GUIs"
end
trackConn(toggleButton.Activated:Connect(function()
if isKilled then return end
local showBoth = not (panel.Visible and shufflePanel.Visible)
setBothFramesVisible(showBoth)
end))
trackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
if isKilled or gameProcessed then return end
if input.KeyCode == Enum.KeyCode.P then
local showBoth = not (panel.Visible and shufflePanel.Visible)
setBothFramesVisible(showBoth)
end
end))
clearShuffleFolders()
enableDefaultShuffleMelee(DEFAULT_SHUFFLE_MELEE)
spawnTracked(buildShuffleList)
local ALL_FACES = {
Enum.NormalId.Front,
Enum.NormalId.Back,
Enum.NormalId.Left,
Enum.NormalId.Right,
Enum.NormalId.Top,
Enum.NormalId.Bottom,
}
local function getEquippedSkinProps()
local equippedName=gunskinValue and tostring(gunskinValue.Value or "")or""
local skinName=equippedName
for _,unusualName in ipairs(weaponUnusualNames)do
local suffix="_"..unusualName
if skinName:sub(-#suffix)==suffix then
skinName=skinName:sub(1,-#suffix-1)
break
end
end
if skinName==""or not skinsFolder then return nil end
local skinEntry=skinsFolder:FindFirstChild(skinName)
if not skinEntry then return nil end
local texObj = skinEntry:FindFirstChild("Skin") or skinEntry:FindFirstChild("Texture") or skinEntry:FindFirstChild("Value")
local textureId = (texObj and texObj:IsA("ValueBase") and tostring(texObj.Value))
or (skinEntry:IsA("ValueBase") and tostring(skinEntry.Value))
or tostring(skinEntry:GetAttribute("Skin") or skinEntry:GetAttribute("Texture") or "")
local hasNo = (skinEntry:FindFirstChild("No") ~= nil) or (skinEntry:GetAttribute("No") ~= nil)
local color3 = hasNo
and Color3.new(1, 1, 1)
or (player.TeamColor and player.TeamColor.Color or Color3.new(1, 1, 1))
return {
Texture = textureId,
Color3 = color3,
}
end
local function applySkinToGunParts(gun)
if not gun then return end
local props = getEquippedSkinProps()
if not props or props.Texture == "" then return end
for _, obj in ipairs(gun:GetDescendants()) do
if (obj:IsA("BasePart") or obj:IsA("MeshPart")) and obj.Name == "Part" then
local skinTextures = {}
for _, child in ipairs(obj:GetChildren()) do
if child:IsA("Texture") and (child.Name == "Skin" or child.Name == "Skin_f") then
table.insert(skinTextures, child)
end
end
if #skinTextures == 0 then
for _, face in ipairs(ALL_FACES) do
local tex = Instance.new("Texture")
tex.Name = "Skin_f"
tex.Face = face
tex.Parent = obj
table.insert(skinTextures, tex)
end
end
for _, tex in ipairs(skinTextures) do
tex.Texture = props.Texture
tex.Color3 = props.Color3
end
end
end
end
local function applySkinToCustomMelee(model)
if not model then return end
local props=getEquippedSkinProps()
if not props or props.Texture=="" then return end
for _,obj in ipairs(model:GetDescendants())do
if (obj:IsA("BasePart")or obj:IsA("MeshPart"))and(obj.Name=="Part"or obj.Name=="Handle")then
local skinTextures={}
for _,child in ipairs(obj:GetChildren())do
if child:IsA("Texture")and(child.Name=="Skin"or child.Name=="Skin_f")then
table.insert(skinTextures,child)
end
end
if #skinTextures==0 then
for _,face in ipairs(ALL_FACES)do
local tex=Instance.new("Texture")
tex.Name="Skin_f"
tex.Face=face
tex.Parent=obj
table.insert(skinTextures,tex)
end
end
for _,tex in ipairs(skinTextures)do
tex.Texture=props.Texture
tex.Color3=props.Color3
if props.ScaleU and props.ScaleV then
tex.StudsPerTileU=props.ScaleU
tex.StudsPerTileV=props.ScaleV
end
end
end
end
end
local ALL_FACES = {
Enum.NormalId.Front,
Enum.NormalId.Back,
Enum.NormalId.Left,
Enum.NormalId.Right,
Enum.NormalId.Top,
Enum.NormalId.Bottom,
}
local function parseScalePair(rawValue)
if rawValue == nil then return nil, nil end
if typeof(rawValue) == "Vector2" then
return rawValue.X, rawValue.Y
end
local str = tostring(rawValue):match("^%s*(.-)%s*$")
if str == "" then return nil, nil end
local single = tonumber(str)
if single and single > 0 then
return single, single
end
local uStr, vStr = str:match("^([%d%.]+)%s*[,xXyY]%s*([%d%.]+)$")
local uNum, vNum = tonumber(uStr), tonumber(vStr)
if uNum and vNum and uNum > 0 and vNum > 0 then
return uNum, vNum
end
return nil, nil
end
local function getEquippedSkinProps()
local equippedName=gunskinValue and tostring(gunskinValue.Value or "")or""
local skinName=equippedName
for _,unusualName in ipairs(weaponUnusualNames)do
local suffix="_"..unusualName
if skinName:sub(-#suffix)==suffix then
skinName=skinName:sub(1,-#suffix-1)
break
end
end
if skinName==""or not skinsFolder then return nil end
local skinEntry=skinsFolder:FindFirstChild(skinName)
if not skinEntry then return nil end
local texObj = skinEntry:FindFirstChild("Skin") or skinEntry:FindFirstChild("Texture") or skinEntry:FindFirstChild("Value")
local textureId = (texObj and texObj:IsA("ValueBase") and tostring(texObj.Value))
or (skinEntry:IsA("ValueBase") and tostring(skinEntry.Value))
or tostring(skinEntry:GetAttribute("Skin") or skinEntry:GetAttribute("Texture") or "")
local scaleObj = skinEntry:FindFirstChild("Scale")
local rawScale = (scaleObj and scaleObj:IsA("ValueBase") and scaleObj.Value)
or skinEntry:GetAttribute("Scale")
local scaleU, scaleV = parseScalePair(rawScale)
local hasNo = (skinEntry:FindFirstChild("No") ~= nil) or (skinEntry:GetAttribute("No") ~= nil)
local color3 = hasNo
and Color3.new(1, 1, 1)
or (player.TeamColor and player.TeamColor.Color or Color3.new(1, 1, 1))
return {
Texture = textureId,
ScaleU = scaleU,
ScaleV = scaleV,
Color3 = color3,
}
end
local function applySkinToGunParts(gun)
if not gun then return end
local props = getEquippedSkinProps()
if not props or props.Texture == "" then return end
for _, obj in ipairs(gun:GetDescendants()) do
if (obj:IsA("BasePart") or obj:IsA("MeshPart")) and obj.Name == "Part" then
local skinTextures = {}
for _, child in ipairs(obj:GetChildren()) do
if child:IsA("Texture") and (child.Name == "Skin" or child.Name == "Skin_f") then
table.insert(skinTextures, child)
end
end
if #skinTextures == 0 then
for _, face in ipairs(ALL_FACES) do
local tex = Instance.new("Texture")
tex.Name = "Skin_f"
tex.Face = face
tex.Parent = obj
table.insert(skinTextures, tex)
end
end
for _, tex in ipairs(skinTextures) do
tex.Texture = props.Texture
tex.Color3 = props.Color3
if props.ScaleU and props.ScaleV then
tex.StudsPerTileU = props.ScaleU
tex.StudsPerTileV = props.ScaleV
end
end
end
end
end
local equippedWeaponUnusualClone
local equippedWeaponUnusualGun
local equippedWeaponUnusualKey
local function clearEquippedWeaponUnusual()
if equippedWeaponUnusualClone and equippedWeaponUnusualClone.Parent then
 equippedWeaponUnusualClone:Destroy()
end
equippedWeaponUnusualClone=nil
equippedWeaponUnusualGun=nil
equippedWeaponUnusualKey=nil
end
local function applyWeaponSkinUnusual(gun)
if not gun then
clearEquippedWeaponUnusual()
return
end
local equipped=tostring(gunskinValue.Value or "")
local skinName,unusualName
for _,candidate in ipairs(weaponUnusualNames)do
local suffix="_"..candidate
if equipped:sub(-#suffix)==suffix then
skinName=equipped:sub(1,-#suffix-1)
unusualName=candidate
break
end
end
if not unusualName or skinName==""then
if equippedWeaponUnusualClone then clearEquippedWeaponUnusual()end
return
end
local flash=gun:FindFirstChild("Flash",true)
if not(flash and flash:IsA("BasePart"))then
if equippedWeaponUnusualClone then clearEquippedWeaponUnusual()end
return
end
local unusualSource=weaponUnusualsFolder:FindFirstChild(unusualName)
if not unusualSource then
if equippedWeaponUnusualClone then clearEquippedWeaponUnusual()end
return
end
local unusualKey=skinName.."_"..unusualName
if equippedWeaponUnusualClone and equippedWeaponUnusualClone.Parent and equippedWeaponUnusualGun==gun and equippedWeaponUnusualKey==unusualKey then
return
end
clearEquippedWeaponUnusual()
local unusualClone=unusualSource:Clone()
unusualClone.Name="EquippedWeaponUnusual"
unusualClone.Parent=flash
local unusualJoint=unusualClone:FindFirstChildWhichIsA("JointInstance",true)or unusualClone:FindFirstChildWhichIsA("WeldConstraint",true)
local unusualPart
if unusualJoint and unusualJoint.Part1 and unusualJoint.Part1:IsDescendantOf(unusualClone)then
unusualPart=unusualJoint.Part1
end
if not unusualPart then
local namedPart=unusualClone:FindFirstChild("UnusualPart",true)
if namedPart and namedPart:IsA("BasePart")then unusualPart=namedPart end
end
if not unusualPart then
unusualPart=unusualClone:IsA("BasePart")and unusualClone or unusualClone:FindFirstChildWhichIsA("BasePart",true)
end
if not unusualPart then
unusualClone:Destroy()
return
end
for _,part in ipairs(unusualClone:IsA("BasePart")and{unusualClone}or unusualClone:GetDescendants())do
if part:IsA("BasePart")then
part.Anchored=false
part.CanCollide=false
part.Massless=true
end
end
if not unusualJoint then
unusualJoint=unusualPart:FindFirstChildWhichIsA("JointInstance",true)or unusualPart:FindFirstChildWhichIsA("WeldConstraint",true)
end
if not unusualJoint then
unusualJoint=unusualClone:FindFirstChildWhichIsA("JointInstance",true)or unusualClone:FindFirstChildWhichIsA("WeldConstraint",true)
end
if not unusualJoint then
unusualClone:Destroy()
return
end
unusualJoint.Part0=flash
unusualJoint.Part1=unusualPart
equippedWeaponUnusualClone=unusualClone
equippedWeaponUnusualGun=gun
equippedWeaponUnusualKey=unusualKey
end
local cloneModel
local originalState = {}
local hiddenGuns = setmetatable({}, { __mode = "k" })
local originalGunSizes = setmetatable({}, { __mode = "k" })
local GOLD_KNIFE_COLOR = Color3.fromRGB(245, 205, 48)
local GOLD_KNIFE_HANDLE_COLOR = Color3.fromRGB(176, 142, 68)
local MIN_KNIFE_PART_SIZE = Vector3.new(0.001, 0.001, 0.001)
local function isGoldenKnifeEquipped()
local nrpbs = player:FindFirstChild("NRPBS")
local equippedTool = nrpbs and nrpbs:FindFirstChild("EquippedTool")
local value = equippedTool and tostring(equippedTool.Value or "") or ""
return string.find(string.lower(value), "golden knife", 1, true) ~= nil
end
local function applyGoldenKnifeColor(model)
if not model then return end
local golden = isGoldenKnifeEquipped()
local objects = {model}
for _, descendant in ipairs(model:GetDescendants()) do
table.insert(objects, descendant)
end
for _, object in ipairs(objects) do
if object:IsA("BasePart") then
local lowerName = string.lower(object.Name)
if not lowerName:find("teamcolor", 1, true) then
if object:GetAttribute("OriginalGoldenKnifeColor") == nil then
object:SetAttribute("OriginalGoldenKnifeColor", object.Color)
end
if object:GetAttribute("OriginalGoldenKnifeReflectance") == nil then
object:SetAttribute("OriginalGoldenKnifeReflectance", object.Reflectance)
end
if object:GetAttribute("OriginalGoldenKnifeMaterial") == nil then
object:SetAttribute("OriginalGoldenKnifeMaterial", object.Material.Name)
end
if golden then
if object.Name == "Handle" or object.Name == "BiteHandle" then
object.Color = GOLD_KNIFE_HANDLE_COLOR
else
object.Color = GOLD_KNIFE_COLOR
end
if object.Material ~= Enum.Material.Neon then
object.Material = Enum.Material.Plastic
end
object.Reflectance = 0.25
else
local originalColor = object:GetAttribute("OriginalGoldenKnifeColor")
local originalReflectance = object:GetAttribute("OriginalGoldenKnifeReflectance")
local originalMaterialName = object:GetAttribute("OriginalGoldenKnifeMaterial")
if typeof(originalColor) == "Color3" then
object.Color = originalColor
end
if typeof(originalReflectance) == "number" then
object.Reflectance = originalReflectance
end
if type(originalMaterialName) == "string" then
local okMat, matEnum = pcall(function() return Enum.Material[originalMaterialName] end)
if okMat and matEnum then
object.Material = matEnum
end
end
end
end
end
local textureProperty
if object:IsA("Decal") or object:IsA("Texture") then
textureProperty = "Texture"
elseif object:IsA("MeshPart") then
textureProperty = "TextureID"
elseif object:IsA("SpecialMesh") then
textureProperty = "TextureId"
end
if textureProperty then
local originalTexture = object:GetAttribute("OriginalGoldenKnifeTexture")
if originalTexture == nil then
originalTexture = object[textureProperty]
object:SetAttribute("OriginalGoldenKnifeTexture", originalTexture)
end
object[textureProperty] = golden and "" or originalTexture
elseif object:IsA("SurfaceAppearance") then
for _, property in ipairs({"ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap"}) do
local attributeName = "OriginalGoldenKnife" .. property
local originalMap = object:GetAttribute(attributeName)
if originalMap == nil then
originalMap = object[property]
object:SetAttribute(attributeName, originalMap)
end
object[property] = golden and "" or originalMap
end
end
end
end
local function cacheOriginal(model)
if originalState[model] then return end
local cached = {}
for _, v in ipairs(model:GetDescendants()) do
if v:IsA("BasePart") then
cached[v] = { Transparency = v.Transparency, CanCollide = v.CanCollide, CanQuery = v.CanQuery, CanTouch = v.CanTouch }
elseif v:IsA("Decal") or v:IsA("Texture") then
cached[v] = { Transparency = v.Transparency }
elseif v:IsA("ParticleEmitter") or v:IsA("Beam") or v:IsA("Trail") then
cached[v] = { Enabled = v.Enabled }
end
end
originalState[model] = cached
end
local function restoreCachedModel(model)
if not model then return end
applyCachedVisibility(model, false)
for _, v in ipairs(model:GetDescendants()) do
applyCachedVisibility(v, false)
end
end
local function isKnifeGun(gun)
if not gun then return false end
local realAttr=gun:GetAttribute("Real")
if realAttr==nil then return false end
return string.find(string.lower(tostring(realAttr)),"knife",1,true)~=nil
end
local function isTargetPart(inst)
return inst:IsA("Part") or inst:IsA("MeshPart") or inst:IsA("UnionOperation")
end
local function getSelectedKnifePartSize()
local currentName=meleeValue and tostring(meleeValue.Value or "") or ""
if currentName=="" then return nil end
local selectedMelee=meleesFolder:FindFirstChild(currentName)
if not selectedMelee then return nil end
local knifeModel=selectedMelee:FindFirstChild("Model")
if knifeModel and isTargetPart(knifeModel) then
return knifeModel.Size
end
if knifeModel then
for _,desc in ipairs(knifeModel:GetDescendants()) do
if isTargetPart(desc) then
return desc.Size
end
end
end
for _,desc in ipairs(selectedMelee:GetDescendants()) do
if isTargetPart(desc) then
return desc.Size
end
end
return nil
end
local function applySelectedKnifeSizeToGun(gun)
if not gun or not isKnifeGun(gun) then return end
local targetSize=getSelectedKnifePartSize()
if not targetSize then return end
local savedSizes=originalGunSizes[gun]
if not savedSizes then
savedSizes={}
originalGunSizes[gun]=savedSizes
end
if isTargetPart(gun) then
if savedSizes[gun]==nil then
savedSizes[gun]=gun.Size
end
if gun.Size~=targetSize then
gun.Size=targetSize
end
end
hiddenGuns[gun]=true
end
local function shrinkGunMelee(gun)
if not gun then return end
local savedSizes = originalGunSizes[gun]
if not savedSizes then
savedSizes = {}
originalGunSizes[gun] = savedSizes
end
for _, part in ipairs(gun:GetDescendants()) do
if part:IsA("BasePart") and part ~= gun then
if savedSizes[part] == nil then
savedSizes[part] = part.Size
end
part.Size = MIN_KNIFE_PART_SIZE
end
end
hiddenGuns[gun] = true
end
local lastCustomMeleeHidden = nil
local sourceHiddenSince = nil
local HIDE_CONFIRM_DELAY = 0
local function isSourceMeleeHidden(gun)
if not gun then return false end
local totalParts = 0
local hiddenParts = 0
local parts = {gun}
for _, descendant in ipairs(gun:GetDescendants()) do
table.insert(parts, descendant)
end
for _, part in ipairs(parts) do
if part:IsA("BasePart") then
totalParts += 1
if part.Transparency >= 0.99 then
hiddenParts += 1
end
end
end
return totalParts > 0 and hiddenParts == totalParts
end
local function syncCustomMeleeFromSource(gun)
if not cloneModel or not cloneModel.Parent then return end
local hidden = false
if isSourceMeleeHidden(gun) then
sourceHiddenSince = sourceHiddenSince or os.clock()
hidden = os.clock() - sourceHiddenSince >= HIDE_CONFIRM_DELAY
else
sourceHiddenSince = nil
end
if hidden == lastCustomMeleeHidden then return end
lastCustomMeleeHidden = hidden
applyCachedVisibility(cloneModel, hidden)
for _, item in ipairs(cloneModel:GetDescendants()) do
applyCachedVisibility(item, hidden)
end
end
local function restoreHiddenGuns()
for gun in pairs(hiddenGuns) do
if gun and gun.Parent then
local savedSizes = originalGunSizes[gun]
if savedSizes then
for part, size in pairs(savedSizes) do
if part and part.Parent then
part.Size = size
end
end
end
for _, v in ipairs(gun:GetDescendants()) do
if v:IsA("BasePart") or v:IsA("Decal") or v:IsA("Texture") then
if v:GetAttribute("OrigTransparency") ~= nil then
v.Transparency = v:GetAttribute("OrigTransparency")
end
elseif v:IsA("ParticleEmitter") then
if v:GetAttribute("OrigEnabled") ~= nil then
v.Enabled = v:GetAttribute("OrigEnabled")
end
elseif v:IsA("Beam") or v:IsA("Trail") then
v.Transparency = NumberSequence.new(0)
end
end
end
hiddenGuns[gun] = nil
end
end
local function applyPhysics(model)
for _, v in ipairs(model:GetDescendants()) do
if v:IsA("BasePart") or v:IsA("MeshPart") then
v.Massless = true
v.CanTouch = false
v.CanQuery = false
v.CanCollide = false
end
end
end
local function applyTeamColor(model)
local teamColor = player.TeamColor.Color
for _, v in ipairs(model:GetDescendants()) do
if (v:IsA("BasePart") or v:IsA("MeshPart")) and string.find(string.lower(v.Name), "teamcolor") then
v.BrickColor = BrickColor.new(teamColor)
end
end
end
local function attach()
if isKilled or cloneModel then return end
local meleeFolder=meleesFolder:FindFirstChild(meleeValue.Value)
if not meleeFolder then return end
local model=meleeFolder:FindFirstChild("Model")
if not model or not player.Character then return end
cloneModel=model:Clone()
lastCustomMeleeHidden=nil
sourceHiddenSince=nil
cloneModel.Parent=player.Character
cacheOriginal(cloneModel)
applyPhysics(cloneModel)
applyTeamColor(cloneModel)
applyGoldenKnifeColor(cloneModel)
local rightHand=player.Character:FindFirstChild("RightHand")
local leftHand=player.Character:FindFirstChild("LeftHand")
if not rightHand then return end
local mainWeld=cloneModel:FindFirstChildOfClass("Weld")
if mainWeld then
mainWeld.Part0=rightHand
mainWeld.Part1=cloneModel
end
local gunWeldCount=0
for _,obj in ipairs(cloneModel:GetDescendants())do
if obj:IsA("Weld")and obj.Name=="GunWeld"then
gunWeldCount+=1
if gunWeldCount>1 then
local nestedModel=obj.Parent
if nestedModel and nestedModel:IsA("BasePart")and leftHand then
obj.Part0=leftHand
obj.Part1=nestedModel
end
end
end
end
end
local TARGET_ID = "3732699835"
local playing = false
local function hookCharacter(character)
if isKilled then return end
local humanoid = character:WaitForChild("Humanoid")
local animator = humanoid:WaitForChild("Animator")
trackConn(animator.AnimationPlayed:Connect(function(track)
if isKilled then return end
local anim = track.Animation
if anim and anim.AnimationId then
local id = string.match(anim.AnimationId, "%d+")
if id == TARGET_ID then
playing = true
track.Stopped:Once(function()
playing = false
end)
end
end
end))
end
if player.Character then
hookCharacter(player.Character)
end
trackConn(player.CharacterAdded:Connect(hookCharacter))
local lastAppliedMelee=nil
local function isIgnoredTauntName(name)
if type(name)~="string"then return false end
return string.find(string.lower(name),"^taunt")~=nil
end
local function isUsingKnife()
local nrpbs=player:FindFirstChild("NRPBS")
local equippedTool=nrpbs and nrpbs:FindFirstChild("EquippedTool")
local val=equippedTool and tostring(equippedTool.Value or "")or ""
return string.find(string.lower(val),"knife",1,true)~=nil
end
local function copyValuesIntoGun(gun,sourceMelee)
for _,child in ipairs(gun:GetChildren())do
if child:IsA("ValueBase")then
pcall(function()
child:Destroy()
end)
end
end
for attrName in pairs(gun:GetAttributes())do
if attrName~="Real"then
gun:SetAttribute(attrName,nil)
end
end
for attrName,attrVal in pairs(sourceMelee:GetAttributes())do
if not isIgnoredTauntName(attrName)then
gun:SetAttribute(attrName,attrVal)
end
end
local valueContainer=sourceMelee:FindFirstChild("Model")or sourceMelee
for _,child in ipairs(valueContainer:GetChildren())do
if child:IsA("ValueBase")and not isIgnoredTauntName(child.Name)then
local ok,clonedVal=pcall(function()
return child:Clone()
end)
if ok and clonedVal then
clonedVal.Parent=gun
end
end
end
end
local function syncGunFromCurrentMelee(gun)
if isKilled or not gun then return end
local realAttr=gun:GetAttribute("Real")
if not realAttr or not isUsingKnife()or not string.find(string.lower(tostring(realAttr)),"knife")then return end
local currentMeleeName=meleeValue and tostring(meleeValue.Value or "")or ""
if currentMeleeName==""then return end
local sourceMelee=meleesFolder:FindFirstChild(currentMeleeName)
if not sourceMelee then return end
copyValuesIntoGun(gun,sourceMelee)
end
spawnTracked(function()
while not isKilled do
task.wait()
if isKilled then break end
local wrap=Workspace:FindFirstChild("HWRAP_"..player.Name)
local gun=wrap and wrap:FindFirstChild("Gun")
local real=gun and gun:GetAttribute("Real")
if gun then
applySkinToGunParts(gun)
applyWeaponSkinUnusual(gun)
elseif equippedWeaponUnusualClone then
clearEquippedWeaponUnusual()
end
if gun and real and isUsingKnife()and string.find(string.lower(tostring(real)),"knife")then
local currentMelee=tostring(meleeValue.Value or "")
if currentMelee~=""and currentMelee~=lastAppliedMelee then
syncGunFromCurrentMelee(gun)
lastAppliedMelee=currentMelee
end
else
lastAppliedMelee=nil
end
if not wrap or not gun or not real or not isUsingKnife()or not string.find(string.lower(tostring(real)),"knife")then
if cloneModel then
cloneModel:Destroy()
cloneModel=nil
lastCustomMeleeHidden=nil
sourceHiddenSince=nil
end
continue
end
shrinkGunMelee(gun)
applySelectedKnifeSizeToGun(gun)
if not cloneModel then
attach()
end
if cloneModel then
applySkinToCustomMelee(cloneModel)
applyGoldenKnifeColor(cloneModel)
syncCustomMeleeFromSource(gun)
end
end
end)
local killFeed=Workspace:WaitForChild("KillFeed")
local hookedKillFeedEntries={}
local function getMeleeKillIconMaps()
local imageMap={}
local replacementIds={}
for _,config in ipairs(meleeChoices) do
local originalIcon=KillIcons:FindFirstChild(config.Switch)
local replacementIcon=KillIcons:FindFirstChild(config.Name)
if originalIcon and originalIcon:IsA("ValueBase") then
local originalId=tostring(originalIcon.Value):match("%d+")
local replacementId
if replacementIcon and replacementIcon:IsA("ValueBase") then
replacementId=tostring(replacementIcon.Value):match("%d+")
end
replacementId=replacementId or "4194331239"
if originalId then
imageMap[originalId]="rbxassetid://"..replacementId
replacementIds[replacementId]=true
end
end
end
return imageMap,replacementIds
end
local function hookKillFeedEntry(entry)
if isKilled or not entry or hookedKillFeedEntries[entry] then return end
local entryNumber=tonumber(entry.Name)
if not entryNumber or entryNumber<1 or entryNumber>8 then return end
local killer=entry:WaitForChild("Killer",2)
local weapon=entry:WaitForChild("Weapon",2)
if not killer or not weapon
or not killer:IsA("StringValue")
or not weapon:IsA("StringValue") then return end
hookedKillFeedEntries[entry]=true
local function update()
if isKilled or killer.Value~=player.Name then return end
local currentId=tostring(weapon.Value):match("%d+")
if not currentId or currentId=="4194331239" then return end
local imageMap,replacementIds=getMeleeKillIconMaps()
if replacementIds[currentId] then return end
local replacement=imageMap[currentId]
if replacement and weapon.Value~=replacement then
weapon.Value=replacement
end
end
trackConn(killer:GetPropertyChangedSignal("Value"):Connect(update))
trackConn(weapon:GetPropertyChangedSignal("Value"):Connect(update))
update()
end
for index=1,8 do
local entry=killFeed:FindFirstChild(tostring(index))
if entry then
hookKillFeedEntry(entry)
end
end
trackConn(killFeed.ChildAdded:Connect(hookKillFeedEntry))
local function isMobileDevice()
return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end
local function updateToggleButtonVisibility()
if isKilled or not toggleButton.Parent then return end
toggleButton.Visible = isMobileDevice()
end
updateToggleButtonVisibility()
trackConn(UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(updateToggleButtonVisibility))
trackConn(UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(updateToggleButtonVisibility))
local AVATAR_USER_ID = 2615068449
local ACTION_MIN_DELAY = 2.5
local ACTION_MAX_DELAY = 6.0
local VISIBLE_GEAR_PARTS = {
Umbrella = true,
Handle = true,
Chair = true,
Drinky = true,
}
local menewpopGui = playerGui:WaitForChild("Menew_PopUp")
local originalYouGot = menewpopGui:WaitForChild("YouGot")
local targetGui = playerGui:FindFirstChild("MeleeCustomizer")
or playerGui:WaitForChild("MeleeCustomizer", 10)
or playerGui
local tauntsFolder = ReplicatedStorage:WaitForChild("Taunts")
local summerSlackFolder = tauntsFolder:WaitForChild("Summer Slack")
local gearTemplate = summerSlackFolder:FindFirstChild("Gear")
local startAnim = summerSlackFolder:FindFirstChild("start")
local idleAnim = summerSlackFolder:FindFirstChild("idle")
local actionAnim = summerSlackFolder:FindFirstChild("action")
local isActive = true
local connections = {}
local function trackConnection(conn)
if conn then
table.insert(connections, conn)
table.insert(scriptConnections, conn)
end
return conn
end
local youGotClone = originalYouGot:Clone()
youGotClone.Name = "YouGot"
youGotClone.Parent = targetGui
if youGotClone:IsA("GuiObject") then
youGotClone.Visible = true
end
local summerCareFrame = youGotClone:WaitForChild("SummerCareFrame")
if summerCareFrame:IsA("GuiObject") then
summerCareFrame.Visible = true
end
local scrollingFrame = summerCareFrame:WaitForChild("ScrollingFrame")
local infoYesContainer = scrollingFrame:FindFirstChild("infoyes")
if infoYesContainer then
local infoYes1 = infoYesContainer:FindFirstChild("infoyes")
if infoYes1 and (infoYes1:IsA("TextLabel") or infoYes1:IsA("TextButton")) then
infoYes1.Text = "Thank you for Using my little hacking thing 'Press P to Open the ui' -Anomaly ;)"
end
local infoYes2 = infoYesContainer:FindFirstChild("infoyes2")
if infoYes2 and (infoYes2:IsA("TextLabel") or infoYes2:IsA("TextButton")) then
infoYes2.Text = "HELLO! i -Anomaly has fixed melees and even improved them, same goes with the skins!, you can now see your melee and weapon skins when thirdperson!, for the melees it plays their corresponding sounds and also works on any type of melee you change one to. Enjoy! don't blame me if you get banned. 😜"
end
end
local itemOuter = scrollingFrame:FindFirstChild("Item")
local qualityObj = itemOuter and itemOuter:FindFirstChild("Quality")
if qualityObj and (qualityObj:IsA("ImageLabel") or qualityObj:IsA("ImageButton")) then
qualityObj.ImageColor3 = Color3.fromRGB(255, 255, 0)
end
local itemTextLabel = itemOuter and itemOuter:FindFirstChild("TextLabel")
if itemTextLabel and (itemTextLabel:IsA("TextLabel") or itemTextLabel:IsA("TextButton")) then
itemTextLabel.Text = "the reason why i even made this"
end
local itemInner = itemOuter and itemOuter:FindFirstChild("Item")
local viewportFrame = itemInner and itemInner:FindFirstChild("ViewportFrame")
local function createAvatarRig(userId)
local ok, rig = pcall(function()
return Players:CreateHumanoidModelFromUserId(userId)
end)
if ok and rig then
return rig
end
local fallbackModel = Instance.new("Model")
fallbackModel.Name = "Avatar_" .. tostring(userId)
local hrp = Instance.new("Part")
hrp.Name = "HumanoidRootPart"
hrp.Size = Vector3.new(2, 2, 1)
hrp.Transparency = 1
hrp.CanCollide = false
hrp.Parent = fallbackModel
local humanoid = Instance.new("Humanoid")
humanoid.Parent = fallbackModel
fallbackModel.PrimaryPart = hrp
local descOk, description = pcall(function()
return Players:GetHumanoidDescriptionFromUserId(userId)
end)
if descOk and description then
pcall(function()
humanoid:ApplyDescription(description)
humanoid:BuildRigFromAttachments()
end)
end
return fallbackModel
end
local function makeGearTargetPartsVisible(gearClone)
for _, desc in ipairs(gearClone:GetDescendants()) do
if VISIBLE_GEAR_PARTS[desc.Name] then
if desc:IsA("BasePart") then
desc.Transparency = 0
else
for _, sub in ipairs(desc:GetDescendants()) do
if sub:IsA("BasePart") then
sub.Transparency = 0
end
end
end
end
end
end
local function attachGearAndRemapJoints(avatarModel, gearSource)
if not avatarModel or not gearSource then return end
local gearClone = gearSource:Clone()
gearClone.Parent = avatarModel
local avatarPartsByName = {}
for _, desc in ipairs(avatarModel:GetDescendants()) do
if desc:IsA("BasePart") then
avatarPartsByName[desc.Name] = desc
end
end
for _, desc in ipairs(gearClone:GetDescendants()) do
if desc:IsA("BasePart") then
desc.Anchored = false
desc.CanCollide = false
end
end
makeGearTargetPartsVisible(gearClone)
for _, joint in ipairs(gearClone:GetDescendants()) do
if joint:IsA("Motor6D") or joint:IsA("Weld") then
if joint.Part0 and joint.Part0:IsA("BasePart") then
local matchedPart0 = avatarPartsByName[joint.Part0.Name]
if matchedPart0 then
joint.Part0 = matchedPart0
end
end
if joint.Part1 and joint.Part1:IsA("BasePart") then
local matchedPart1 = avatarPartsByName[joint.Part1.Name]
if matchedPart1 then
joint.Part1 = matchedPart1
end
end
end
end
end
local function setupViewportAvatar(vp)
if isKilled or not (vp and vp:IsA("ViewportFrame")) then return end
vp.Visible = true
for _, child in ipairs(vp:GetChildren()) do
if not child:IsA("Camera") then
child:Destroy()
end
end
local worldModel = Instance.new("WorldModel")
worldModel.Name = "ViewportWorld"
worldModel.Parent = vp
local avatarRig = createAvatarRig(AVATAR_USER_ID)
if isKilled or not avatarRig then return end
local humanoid = avatarRig:FindFirstChildOfClass("Humanoid")
if humanoid then
pcall(function()
humanoid:BuildRigFromAttachments()
end)
end
local rootPart = avatarRig:FindFirstChild("HumanoidRootPart")
or avatarRig:FindFirstChild("UpperTorso")
or avatarRig:FindFirstChild("Torso")
or avatarRig:FindFirstChildWhichIsA("BasePart")
for _, desc in ipairs(avatarRig:GetDescendants()) do
if desc:IsA("BasePart") then
desc.Anchored = (desc == rootPart)
desc.CanCollide = false
end
end
if rootPart and avatarRig:IsA("Model") and not avatarRig.PrimaryPart then
avatarRig.PrimaryPart = rootPart
end
local turnedCFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0, math.rad(180), 0)
if avatarRig:IsA("Model") and avatarRig.PrimaryPart then
avatarRig:PivotTo(turnedCFrame)
elseif rootPart then
rootPart.CFrame = turnedCFrame
end
attachGearAndRemapJoints(avatarRig, gearTemplate)
avatarRig.Parent = worldModel
local vpCamera = vp.CurrentCamera or vp:FindFirstChildOfClass("Camera")
if not vpCamera then
vpCamera = Instance.new("Camera")
vpCamera.Name = "ViewportCamera"
vpCamera.Parent = vp
end
vp.CurrentCamera = vpCamera
vpCamera.FieldOfView = 35
local focusPos = rootPart and rootPart.Position or Vector3.new(0, 0, 0)
vpCamera.CFrame = CFrame.lookAt(
focusPos + Vector3.new(0, 1.5, 17.5),
focusPos + Vector3.new(0, 0.2, 0)
)
task.wait()
if isKilled or not isActive or not youGotClone.Parent then return end
local animator = humanoid and (humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid))
if not animator then
local animController = avatarRig:FindFirstChildOfClass("AnimationController") or Instance.new("AnimationController", avatarRig)
animator = animController:FindFirstChildOfClass("Animator") or Instance.new("Animator", animController)
end
local startTrack
local idleTrack
local actionTrack
if animator then
if startAnim and startAnim:IsA("Animation") then
local ok, track = pcall(function()
return animator:LoadAnimation(startAnim)
end)
if ok then startTrack = track end
end
if idleAnim and idleAnim:IsA("Animation") then
local ok, track = pcall(function()
return animator:LoadAnimation(idleAnim)
end)
if ok then
track.Looped = true
idleTrack = track
end
end
if actionAnim and actionAnim:IsA("Animation") then
local ok, track = pcall(function()
return animator:LoadAnimation(actionAnim)
end)
if ok then
track.Looped = false
actionTrack = track
end
end
end
if startTrack then
startTrack:Play()
if idleTrack then
local stoppedConn
stoppedConn = startTrack.Stopped:Connect(function()
if stoppedConn then stoppedConn:Disconnect() end
if not isKilled and isActive and youGotClone.Parent then
idleTrack:Play()
end
end)
trackConnection(stoppedConn)
end
elseif idleTrack then
idleTrack:Play()
end
if actionTrack then
spawnTracked(function()
while not isKilled and isActive and youGotClone.Parent do
local waitTime = math.random() * (ACTION_MAX_DELAY - ACTION_MIN_DELAY) + ACTION_MIN_DELAY
task.wait(waitTime)
if isKilled or not isActive or not youGotClone.Parent then
break
end
if math.random() <= 0.65 then
pcall(function()
actionTrack:Play()
end)
end
end
end)
end
end
spawnTracked(function()
setupViewportAvatar(viewportFrame)
end)
local claimButton = scrollingFrame:FindFirstChild("claim")
if claimButton and (claimButton:IsA("TextButton") or claimButton:IsA("TextLabel")) then
claimButton.TextLabel.Text = "Ok  bro 🔴."
end
local function cleanupAndDestroyFrame()
if not isActive then return end
isActive = false
for _, conn in ipairs(connections) do
pcall(function()
conn:Disconnect()
end)
end
table.clear(connections)
if youGotClone and youGotClone.Parent then
youGotClone:Destroy()
end
end
if claimButton and claimButton:IsA("GuiButton") then
trackConnection(claimButton.Activated:Connect(cleanupAndDestroyFrame))
trackConnection(claimButton.MouseButton1Click:Connect(cleanupAndDestroyFrame))
end
local function triggerKillswitch()
if isKilled then return end
isKilled = true
isActive = false
for _, conn in ipairs(scriptConnections) do
pcall(function()
conn:Disconnect()
end)
end
table.clear(scriptConnections)
for _, co in ipairs(scriptThreads) do
if coroutine.status(co) == "suspended" then
pcall(task.cancel, co)
end
end
table.clear(scriptThreads)
pcall(restoreAllMeleeChoices)
pcall(clearShuffleFolders)
if cloneModel and cloneModel.Parent then
pcall(function()
cloneModel:Destroy()
end)
cloneModel = nil
end
pcall(clearEquippedWeaponUnusual)
pcall(restoreHiddenGuns)
if playermodelValue and playermodelValue.Value and playermodelValue.Value ~= "" then
for _, obj in ipairs(Workspace:GetChildren()) do
if obj:IsA("Model") and obj.Name == playermodelValue.Value then
pcall(setClonedWeaponHidden, obj, false)
end
end
end
if originalEquippedSkin ~= nil and gunskinValue then
pcall(function()
gunskinValue.Value = originalEquippedSkin
end)
end
if youGotClone and youGotClone.Parent then
pcall(function()
youGotClone:Destroy()
end)
end
if customizerGui and customizerGui.Parent then
pcall(function()
customizerGui:Destroy()
end)
end
if killswitch and killswitch.Parent then
pcall(function()
killswitch:Destroy()
end)
end
if script and script.Parent then
pcall(function()
script:Destroy()
end)
end
end
local killswitchConn = killswitch:GetPropertyChangedSignal("Value"):Connect(function()
if killswitch.Value == true then
triggerKillswitch()
end
end)
table.insert(scriptConnections, killswitchConn)
if killswitch.Value == true then
triggerKillswitch()
end
