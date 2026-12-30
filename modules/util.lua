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
	local UIS = game:GetService("UserInputService")
	local started = handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
		end
	end)
	local changed = UIS.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
			local delta = input.Position - dragStart
			local vp = viewportSize()
			frame.Position = UDim2.new(
				startPos.X.Scale + delta.X / vp.X,
				startPos.X.Offset,
				startPos.Y.Scale + delta.Y / vp.Y,
				startPos.Y.Offset
			)
		end
	end)
	local ended = UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	frame.Destroyed:Connect(function()
		started:Disconnect()
		changed:Disconnect()
		ended:Disconnect()
	end)
end
Modules.registry("util", M)
return M
