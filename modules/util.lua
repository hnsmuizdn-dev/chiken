local Modules = ...
local M = {}

local function viewportSize()
	local ok, s = pcall(function()
		return workspace.ViewportSize
	end)
	if ok and s then
		return s
	end
	local ok2, s2 = pcall(function()
		return workspace.AbsoluteWindowSize
	end)
	if ok2 and s2 then
		return s2
	end
	return Vector2.new(1920, 1080)
end

function M.draggable(frame, handle)
	local dragging = false
	local dragStart
	local startPos
	local lastPos
	local UIS = game:GetService("UserInputService")
	local function isDragInput(t)
		return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch
	end
	local function inside(inst, p)
		local ok, pos, size = pcall(function()
			return inst.AbsolutePosition, inst.AbsoluteSize
		end)
		if not ok then
			return false
		end
		return p.X >= pos.X and p.X <= pos.X + size.X and p.Y >= pos.Y and p.Y <= pos.Y + size.Y
	end
	local function beginDrag(pos)
		dragging = true
		dragStart = pos
		startPos = frame.Position
	end
	local started
	if handle:IsA("GuiButton") then
		started = handle.InputBegan:Connect(function(input)
			if isDragInput(input.UserInputType) then
				beginDrag(lastPos or (handle.AbsolutePosition + handle.AbsoluteSize * 0.5))
			end
		end)
	else
		started = UIS.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then
				return
			end
			if isDragInput(input.UserInputType) and inside(handle, input.Position) then
				beginDrag(input.Position)
			end
		end)
	end
	local changed = UIS.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			lastPos = input.Position
			if dragging then
				if not (frame and frame.Parent) then
					dragging = false
					return
				end
				local delta = input.Position - dragStart
				local vp = viewportSize()
				frame.Position = UDim2.new(
					startPos.X.Scale + delta.X / vp.X,
					startPos.X.Offset,
					startPos.Y.Scale + delta.Y / vp.Y,
					startPos.Y.Offset
				)
			end
		end
	end)
	local ended = UIS.InputEnded:Connect(function(input)
		if isDragInput(input.UserInputType) then
			dragging = false
		end
	end)
	local okD, errD = pcall(function()
		frame.Destroyed:Connect(function()
			started:Disconnect()
			changed:Disconnect()
			ended:Disconnect()
		end)
	end)
	if not okD then
		print("[HANSZ] note: Destroyed event not supported by executor, drag connections will stay until session end (" .. tostring(errD) .. ")")
	end
end
Modules.registry("util", M)
return M
