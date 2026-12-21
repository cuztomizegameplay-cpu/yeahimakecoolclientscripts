local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer

local MAX_DISTANCE = 15
local MIN_INTERVAL = 1.0
local SPRAY_SIZE = 3.5
local DEFAULT_SPRAY_ID = "rbxassetid://10865427961"
local IMAGE_RESOLUTION = Vector2.new(1000, 1000)
local SURFACE_OFFSET = 0.001
local MAX_WRAP_DEPTH = 3

local activeSprays = {}
local lastSpray = 0

local function clearPlayerSpray(player)
	local parts = activeSprays[player]
	if parts then
		for _, p in ipairs(parts) do
			if p and p.Parent then
				p:Destroy()
			end
		end
	end
	activeSprays[player] = nil
end

local function getPartSpanAlongAxis(part, worldAxis)
	local localAxis = part.CFrame:VectorToObjectSpace(worldAxis)
	return (
		math.abs(localAxis.X) * part.Size.X +
			math.abs(localAxis.Y) * part.Size.Y +
			math.abs(localAxis.Z) * part.Size.Z
	) * 0.5
end

local function isValidHit(hit)
	local part = hit and hit.Instance
	return part and part:IsA("BasePart") and part.CanCollide and part.CanQuery and part.Transparency <= 0.98
end

local function filteredRaycast(origin, direction, params)
	local ignored = {}
	for _, instance in ipairs(params.FilterDescendantsInstances) do
		table.insert(ignored, instance)
	end

	while true do
		params.FilterDescendantsInstances = ignored
		local hit = workspace:Raycast(origin, direction, params)
		if not hit then return nil end
		if isValidHit(hit) then return hit end
		table.insert(ignored, hit.Instance)
	end
end

-- Creates a SurfaceGui slice with optional seam extensions (padLeft, padRight, padBottom, padTop)
-- so adjacent corner planes meet edge-to-edge without a gap
local function createSpraySlice(
	player, assetId, centerPos, normal, upDir,
	widthStuds, heightStuds, uMin, uMax, vMin, vMax,
	rayParams, padLeft, padRight, padBottom, padTop
)
	if widthStuds <= 0.03 or heightStuds <= 0.03 then return nil end
	if (uMax - uMin) <= 0.005 or (vMax - vMin) <= 0.005 then return nil end

	padLeft = padLeft or 0
	padRight = padRight or 0
	padBottom = padBottom or 0
	padTop = padTop or 0

	local rightDir = upDir:Cross(normal).Unit

	-- Validate against actual backing geometry (before adding corner-bridge padding)
	local centerHit = filteredRaycast(centerPos + normal * 0.05, -normal * 0.15, rayParams)
	if not centerHit or not centerHit.Instance:IsA("BasePart") or centerHit.Instance.Transparency >= 1 then
		return nil
	end

	local backingPart = centerHit.Instance
	local halfSpanU = getPartSpanAlongAxis(backingPart, rightDir)
	local centerProjU = (backingPart.Position - centerPos):Dot(rightDir)
	local partMinU = centerProjU - halfSpanU
	local partMaxU = centerProjU + halfSpanU

	local halfW = widthStuds * 0.5
	local validMinU = math.max(-halfW, partMinU)
	local validMaxU = math.min(halfW, partMaxU)

	local halfSpanV = getPartSpanAlongAxis(backingPart, upDir)
	local centerProjV = (backingPart.Position - centerPos):Dot(upDir)
	local partMinV = centerProjV - halfSpanV
	local partMaxV = centerProjV + halfSpanV

	local halfH = heightStuds * 0.5
	local validMinV = math.max(-halfH, partMinV)
	local validMaxV = math.min(halfH, partMaxV)

	local trimmedW = validMaxU - validMinU
	local trimmedH = validMaxV - validMinV
	if trimmedW <= 0.03 or trimmedH <= 0.03 then return nil end

	-- Only keep seam padding on edges that were NOT trimmed by open air
	local keepPadLeft   = (validMinU <= -halfW + 0.005) and padLeft or 0
	local keepPadRight  = (validMaxU >=  halfW - 0.005) and padRight or 0
	local keepPadBottom = (validMinV <= -halfH + 0.005) and padBottom or 0
	local keepPadTop    = (validMaxV >=  halfH - 0.005) and padTop or 0

	local uSpan = uMax - uMin
	local finalUMin = uMin + ((validMinU + halfW) / widthStuds) * uSpan
	local finalUMax = uMin + ((validMaxU + halfW) / widthStuds) * uSpan

	local vSpan = vMax - vMin
	local finalVMin = vMin + ((halfH - validMaxV) / heightStuds) * vSpan
	local finalVMax = vMin + ((halfH - validMinV) / heightStuds) * vSpan

	local adjustedCenter = centerPos + rightDir * ((validMinU + validMaxU) * 0.5) + upDir * ((validMinV + validMaxV) * 0.5)
	local insetW = math.max(0, trimmedW * 0.5 - 0.03)
	local insetH = math.max(0, trimmedH * 0.5 - 0.03)

	local corners = {
		adjustedCenter + rightDir * insetW + upDir * insetH,
		adjustedCenter - rightDir * insetW + upDir * insetH,
		adjustedCenter + rightDir * insetW - upDir * insetH,
		adjustedCenter - rightDir * insetW - upDir * insetH,
	}
	for _, corner in ipairs(corners) do
		if not filteredRaycast(corner + normal * 0.05, -normal * 0.15, rayParams) then
			return nil
		end
	end

	-- Apply seam-closing extension so adjacent SurfaceGui edges touch at the exact corner line
	local finalW = trimmedW + keepPadLeft + keepPadRight
	local finalH = trimmedH + keepPadBottom + keepPadTop
	local paddedCenter = adjustedCenter
		+ rightDir * ((keepPadRight - keepPadLeft) * 0.5)
		+ upDir * ((keepPadTop - keepPadBottom) * 0.5)

	local cframe = CFrame.fromMatrix(paddedCenter + normal * SURFACE_OFFSET, rightDir, upDir, normal)

	local part = Instance.new("Part")
	part.Name = "HL_SpraySlice_" .. player.UserId
	part.Size = Vector3.new(finalW, finalH, 0.001)
	part.CFrame = cframe
	part.Transparency = 1
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false

	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 64
	gui.LightInfluence = 0.6
	gui.ClipsDescendants = true
	gui.Parent = part

	local img = Instance.new("ImageLabel")
	img.Size = UDim2.fromScale(1, 1)
	img.BackgroundTransparency = 1
	img.Image = assetId
	img.ScaleType = Enum.ScaleType.Stretch
	img.ImageRectOffset = Vector2.new(finalUMin * IMAGE_RESOLUTION.X, finalVMin * IMAGE_RESOLUTION.Y)
	img.ImageRectSize = Vector2.new((finalUMax - finalUMin) * IMAGE_RESOLUTION.X, (finalVMax - finalVMin) * IMAGE_RESOLUTION.Y)
	img.Parent = gui

	part.Parent = workspace
	return part
end

local function raycastCorner(edgePos, normal, stepDir, travelDist, rayParams)
	local insideHit = filteredRaycast(
		edgePos + normal * 0.08 - stepDir * 0.05,
		stepDir * (travelDist + 0.1),
		rayParams
	)
	if insideHit then
		return insideHit, "inside"
	end

	local probeOrigin = edgePos + stepDir * 0.06 - normal * 0.08
	local outsideHit = filteredRaycast(
		probeOrigin,
		-stepDir * 0.25,
		rayParams
	)
	if outsideHit then
		return outsideHit, "outside"
	end

	return nil, nil
end

local function placeSpray(hitPos, hitNormal, hitPart)
	if typeof(hitPos) ~= "Vector3" or typeof(hitNormal) ~= "Vector3" then return end
	if typeof(hitPart) ~= "Instance" or not hitPart:IsA("BasePart") then return end
	if not hitPart.CanCollide or not hitPart.CanQuery or hitPart.Transparency > 0.98 then return end
	if hitNormal.Magnitude < 0.5 then return end

	local now = os.clock()
	if now - lastSpray < MIN_INTERVAL then return end
	lastSpray = now

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or (hitPos - root.Position).Magnitude > MAX_DISTANCE then return end

	clearPlayerSpray(player)

	local assetId = player:GetAttribute("SprayAssetId") or DEFAULT_SPRAY_ID
	local normal = hitNormal.Unit
	local worldUp = math.abs(normal:Dot(Vector3.yAxis)) > 0.95 and Vector3.zAxis or Vector3.yAxis
	local rightDir = worldUp:Cross(normal).Unit
	local upDir = normal:Cross(rightDir).Unit

	local halfSpray = SPRAY_SIZE * 0.5
	local spawned = {}

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { character }
	rayParams.RespectCanCollide = false

	local function getEffectiveBounds(origin, axisDir, partHalfSpan, partCenterOffset)
		local minBound = math.max(-halfSpray, partCenterOffset - partHalfSpan)
		local maxBound = math.min(halfSpray, partCenterOffset + partHalfSpan)
		local hitPlus, hitMinus = false, false

		if maxBound > 0.05 then
			local hitPosPlus = filteredRaycast(origin + normal * 0.06, axisDir * maxBound, rayParams)
			if hitPosPlus then
				maxBound = math.min(maxBound, (hitPosPlus.Position - origin):Dot(axisDir))
				hitPlus = true
			end
		end

		if minBound < -0.05 then
			local hitPosMinus = filteredRaycast(origin + normal * 0.06, -axisDir * math.abs(minBound), rayParams)
			if hitPosMinus then
				minBound = math.max(minBound, -(hitPosMinus.Position - origin):Dot(-axisDir))
				hitMinus = true
			end
		end

		return minBound, maxBound, hitPlus, hitMinus
	end

	local halfSpanU = getPartSpanAlongAxis(hitPart, rightDir)
	local centerProjU = (hitPart.Position - hitPos):Dot(rightDir)
	local clampedMinU, clampedMaxU, insideRight, insideLeft = getEffectiveBounds(hitPos, rightDir, halfSpanU, centerProjU)

	local halfSpanV = getPartSpanAlongAxis(hitPart, upDir)
	local centerProjV = (hitPart.Position - hitPos):Dot(upDir)
	local clampedMinV, clampedMaxV, insideTop, insideBot = getEffectiveBounds(hitPos, upDir, halfSpanV, centerProjV)

	local mainWidth = clampedMaxU - clampedMinU
	local mainHeight = clampedMaxV - clampedMinV
	local mainOffsetU = (clampedMinU + clampedMaxU) * 0.5
	local mainOffsetV = (clampedMinV + clampedMaxV) * 0.5

	local mainUMin = (clampedMinU + halfSpray) / SPRAY_SIZE
	local mainUMax = (clampedMaxU + halfSpray) / SPRAY_SIZE
	local mainVMin = (halfSpray - clampedMaxV) / SPRAY_SIZE
	local mainVMax = (halfSpray - clampedMinV) / SPRAY_SIZE

	local rightOverhang = math.max(0, halfSpray - clampedMaxU)
	local leftOverhang  = math.max(0, clampedMinU - (-halfSpray))
	local topOverhang   = math.max(0, halfSpray - clampedMaxV)
	local botOverhang   = math.max(0, clampedMinV - (-halfSpray))

	-- Compute seam padding for the primary slice (+SURFACE_OFFSET on outside corners, -SURFACE_OFFSET on inside corners)
	local mainPadRight  = if rightOverhang > 0.05 then (if insideRight then -SURFACE_OFFSET else SURFACE_OFFSET) else 0
	local mainPadLeft   = if leftOverhang  > 0.05 then (if insideLeft  then -SURFACE_OFFSET else SURFACE_OFFSET) else 0
	local mainPadTop    = if topOverhang   > 0.05 then (if insideTop   then -SURFACE_OFFSET else SURFACE_OFFSET) else 0
	local mainPadBottom = if botOverhang   > 0.05 then (if insideBot   then -SURFACE_OFFSET else SURFACE_OFFSET) else 0

	local mainCenter = hitPos + rightDir * mainOffsetU + upDir * mainOffsetV
	local mainPart = createSpraySlice(
		player, assetId,
		mainCenter, normal, upDir,
		mainWidth, mainHeight,
		mainUMin, mainUMax, mainVMin, mainVMax,
		rayParams,
		mainPadLeft, mainPadRight, mainPadBottom, mainPadTop
	)
	if mainPart then table.insert(spawned, mainPart) end

	local function wrapHorizontalChain(edgePos, prevNormal, sliceUp, remainingW, sliceH, uMin, uMax, vMin, vMax, dirSign, depth, padBottom, padTop)
		if depth > MAX_WRAP_DEPTH or remainingW <= 0.05 or (uMax - uMin) <= 0.005 then return end
		local prevRight = sliceUp:Cross(prevNormal).Unit
		local cornerHit, cornerType = raycastCorner(edgePos, prevNormal, prevRight * dirSign, remainingW, rayParams)
		if not cornerHit or not cornerHit.Instance:IsA("BasePart") then return end
		local cPart = cornerHit.Instance
		local cNormal = cornerHit.Normal.Unit
		local cRight = sliceUp:Cross(cNormal).Unit
		local stepDir = cRight * dirSign
		local seamStart = if cornerType == "outside"
			then edgePos - prevNormal * SURFACE_OFFSET
			else cornerHit.Position + prevNormal * SURFACE_OFFSET
		local halfSpan = getPartSpanAlongAxis(cPart, cRight)
		local centerProj = (cPart.Position - seamStart):Dot(stepDir)
		local availableW = math.max(0, centerProj + halfSpan)
		local hitInnerWall = false
		local blockHit = filteredRaycast(seamStart + cNormal * 0.06, stepDir * math.min(remainingW, availableW), rayParams)
		if blockHit then
			availableW = math.min(availableW, (blockHit.Position - seamStart):Dot(stepDir))
			hitInnerWall = true
		end
		local placedW = math.min(remainingW, availableW)
		if placedW <= 0.03 then return end
		local leftoverW = remainingW - placedW
		local hasNextCorner = leftoverW > 0.05
		-- Bridge the seam behind the start edge on outside corners, and bridge the far edge if wrapping again
		local startSeamPad = if cornerType == "outside" then SURFACE_OFFSET else 0
		local endSeamPad   = if hasNextCorner then (if hitInnerWall then -SURFACE_OFFSET else SURFACE_OFFSET) else 0
		local slicePadLeft  = if dirSign == 1 then startSeamPad else endSeamPad
		local slicePadRight = if dirSign == 1 then endSeamPad   else startSeamPad
		local uSpan = uMax - uMin
		local ratio = placedW / remainingW
		local placedUMin, placedUMax, nextUMin, nextUMax
		if dirSign == 1 then
			placedUMin = uMin
			placedUMax = uMin + uSpan * ratio
			nextUMin = placedUMax
			nextUMax = uMax
		else
			placedUMax = uMax
			placedUMin = uMax - uSpan * ratio
			nextUMin = uMin
			nextUMax = placedUMin
		end
		local cCenter = seamStart + stepDir * (placedW * 0.5)
		local slice = createSpraySlice(
			player, assetId,
			cCenter, cNormal, sliceUp,
			placedW, sliceH,
			placedUMin, placedUMax, vMin, vMax,
			rayParams,
			slicePadLeft, slicePadRight, padBottom, padTop
		)
		if slice then table.insert(spawned, slice) end
		if hasNextCorner then
			local nextEdgePos = seamStart + stepDir * placedW
			wrapHorizontalChain(nextEdgePos, cNormal, sliceUp, leftoverW, sliceH, nextUMin, nextUMax, vMin, vMax, dirSign, depth + 1, padBottom, padTop)
		end
	end
	local function wrapVerticalChain(edgePos, prevNormal, sliceRight, sliceW, remainingH, uMin, uMax, vMin, vMax, dirSign, depth, padLeft, padRight)
		if depth > MAX_WRAP_DEPTH or remainingH <= 0.05 or (vMax - vMin) <= 0.005 then return end
		local prevUp = prevNormal:Cross(sliceRight).Unit
		local cornerHit, cornerType = raycastCorner(edgePos, prevNormal, prevUp * dirSign, remainingH, rayParams)
		if not cornerHit or not cornerHit.Instance:IsA("BasePart") then return end
		local cPart = cornerHit.Instance
		local cNormal = cornerHit.Normal.Unit
		local cUp = cNormal:Cross(sliceRight).Unit
		local stepDir = cUp * dirSign
		local seamStart = if cornerType == "outside"
			then edgePos - prevNormal * SURFACE_OFFSET
			else cornerHit.Position + prevNormal * SURFACE_OFFSET
		local halfSpan = getPartSpanAlongAxis(cPart, cUp)
		local centerProj = (cPart.Position - seamStart):Dot(stepDir)
		local availableH = math.max(0, centerProj + halfSpan)
		local hitInnerWall = false
		local blockHit = filteredRaycast(seamStart + cNormal * 0.06, stepDir * math.min(remainingH, availableH), rayParams)
		if blockHit then
			availableH = math.min(availableH, (blockHit.Position - seamStart):Dot(stepDir))
			hitInnerWall = true
		end
		local placedH = math.min(remainingH, availableH)
		if placedH <= 0.03 then return end
		local leftoverH = remainingH - placedH
		local hasNextCorner = leftoverH > 0.05
		local startSeamPad = if cornerType == "outside" then SURFACE_OFFSET else 0
		local endSeamPad   = if hasNextCorner then (if hitInnerWall then -SURFACE_OFFSET else SURFACE_OFFSET) else 0
		local slicePadBottom = if dirSign == 1 then startSeamPad else endSeamPad
		local slicePadTop    = if dirSign == 1 then endSeamPad   else startSeamPad
		local vSpan = vMax - vMin
		local ratio = placedH / remainingH
		local placedVMin, placedVMax, nextVMin, nextVMax
		if dirSign == 1 then
			placedVMax = vMax
			placedVMin = vMax - vSpan * ratio
			nextVMin = vMin
			nextVMax = placedVMin
		else
			placedVMin = vMin
			placedVMax = vMin + vSpan * ratio
			nextVMin = placedVMax
			nextVMax = vMax
		end
		local cCenter = seamStart + stepDir * (placedH * 0.5)
		local slice = createSpraySlice(
			player, assetId,
			cCenter, cNormal, cUp,
			sliceW, placedH,
			uMin, uMax, placedVMin, placedVMax,
			rayParams,
			padLeft, padRight, slicePadBottom, slicePadTop
		)
		if slice then table.insert(spawned, slice) end
		if hasNextCorner then
			local nextEdgePos = seamStart + stepDir * placedH
			wrapVerticalChain(nextEdgePos, cNormal, sliceRight, sliceW, leftoverH, uMin, uMax, nextVMin, nextVMax, dirSign, depth + 1, padLeft, padRight)
		end
	end
	if rightOverhang > 0.05 then
		local edgePos = hitPos + rightDir * clampedMaxU + upDir * mainOffsetV
		wrapHorizontalChain(edgePos, normal, upDir, rightOverhang, mainHeight, mainUMax, 1, mainVMin, mainVMax, 1, 1, mainPadBottom, mainPadTop)
	end
	if leftOverhang > 0.05 then
		local edgePos = hitPos + rightDir * clampedMinU + upDir * mainOffsetV
		wrapHorizontalChain(edgePos, normal, upDir, leftOverhang, mainHeight, 0, mainUMin, mainVMin, mainVMax, -1, 1, mainPadBottom, mainPadTop)
	end
	if topOverhang > 0.05 then
		local edgePos = hitPos + rightDir * mainOffsetU + upDir * clampedMaxV
		wrapVerticalChain(edgePos, normal, rightDir, mainWidth, topOverhang, mainUMin, mainUMax, 0, mainVMin, 1, 1, mainPadLeft, mainPadRight)
	end
	if botOverhang > 0.05 then
		local edgePos = hitPos + rightDir * mainOffsetU + upDir * clampedMinV
		wrapVerticalChain(edgePos, normal, rightDir, mainWidth, botOverhang, mainUMin, mainUMax, mainVMax, 1, -1, 1, mainPadLeft, mainPadRight)
	end
	local function tryCornerQuadrant(uEdge, hOver, uMin, uMax, uSign, vEdge, vOver, vMin, vMax, vSign)
		if hOver <= 0.05 or vOver <= 0.05 then return end
		local vEdgePos = hitPos + rightDir * uEdge + upDir * vEdge
		local vHit, vType = raycastCorner(vEdgePos, normal, upDir * vSign, vOver, rayParams)
		if vHit then
			local tNormal = vHit.Normal.Unit
			local tUp = tNormal:Cross(rightDir).Unit
			local seamV = if vType == "outside" then vEdgePos - normal * SURFACE_OFFSET else vHit.Position + normal * SURFACE_OFFSET
			local patchCenter = seamV + rightDir * (uSign * hOver * 0.5) + tUp * (vSign * vOver * 0.5)
			local startVPad = if vType == "outside" then SURFACE_OFFSET else 0
			local pPadLeft   = if uSign == -1 then SURFACE_OFFSET else 0
			local pPadRight  = if uSign ==  1 then SURFACE_OFFSET else 0
			local pPadBottom = if vSign ==  1 then startVPad      else 0
			local pPadTop    = if vSign == -1 then startVPad      else 0
			local patch = createSpraySlice(
				player, assetId,
				patchCenter, tNormal, tUp,
				hOver, vOver,
				uMin, uMax, vMin, vMax,
				rayParams,
				pPadLeft, pPadRight, pPadBottom, pPadTop
			)
			if patch then table.insert(spawned, patch) end
		end
	end
	tryCornerQuadrant(clampedMaxU, rightOverhang, mainUMax, 1, 1, clampedMaxV, topOverhang, 0, mainVMin, 1)
	tryCornerQuadrant(clampedMinU, leftOverhang, 0, mainUMin, -1, clampedMaxV, topOverhang, 0, mainVMin, 1)
	tryCornerQuadrant(clampedMaxU, rightOverhang, mainUMax, 1, 1, clampedMinV, botOverhang, mainVMax, 1, -1)
	tryCornerQuadrant(clampedMinU, leftOverhang, 0, mainUMin, -1, clampedMinV, botOverhang, mainVMax, 1, -1)
	activeSprays[player] = spawned

	if #spawned > 0 then
		local soundAnchor = Instance.new("Part")
		soundAnchor.Name = "SpraySoundAnchor"
		soundAnchor.Size = Vector3.new(0.1, 0.1, 0.1)
		soundAnchor.CFrame = CFrame.new(hitPos)
		soundAnchor.Transparency = 1
		soundAnchor.Anchored = true
		soundAnchor.CanCollide = false
		soundAnchor.CanQuery = false
		soundAnchor.CanTouch = false
		soundAnchor.Parent = workspace

		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://161750388"
		sound.Volume = 1
		sound.RollOffMaxDistance = 60
		sound.Parent = soundAnchor
		sound:Play()

		Debris:AddItem(soundAnchor, 10)
	end
end

UserInputService.InputBegan:Connect(function(input,gameProcessed)
	if gameProcessed or input.KeyCode~=Enum.KeyCode.T then return end
	local character=player.Character
	local camera=workspace.CurrentCamera
	if not character or not camera then return end
	local params=RaycastParams.new()
	params.FilterType=Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances={character}
	local result=workspace:Raycast(camera.CFrame.Position,camera.CFrame.LookVector*MAX_DISTANCE,params)
	if result then
		placeSpray(result.Position,result.Normal,result.Instance)
	end
end)
