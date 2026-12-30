local Modules = ...
local M = {}

local function destroyGuis()
	for _, g in ipairs(game:GetDescendants()) do
		if g:IsA("ScreenGui") and g.Name:sub(1, 5) == "HANSZ" then
			g:Destroy()
		end
	end
	local okCp, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCp and coreGui then
		for _, g in ipairs(coreGui:GetChildren()) do
			if g:IsA("ScreenGui") and g.Name:sub(1, 5) == "HANSZ" then
				g:Destroy()
			end
		end
	end
end

local function showError(msg, tb)
	local ok, err2 = pcall(function()
		local s = Instance.new("ScreenGui")
		s.Name = "HANSZErrGui"
		s.ResetOnSpawn = false
		s.DisplayOrder = 200
		local f = Instance.new("Frame")
		f.Name = "ErrFrame"
		f.Size = UDim2.fromOffset(560, 140)
		f.Position = UDim2.new(0.5, -280, 0, 60)
		f.BackgroundColor3 = Color3.fromRGB(120, 30, 30)
		f.BorderSizePixel = 0
		local cr = Instance.new("UICorner")
		cr.CornerRadius = UDim.new(0, 8)
		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -16, 1, -16)
		t.Position = UDim2.new(0, 8, 0, 8)
		t.BackgroundTransparency = 1
		t.Text = "HANSZ ERROR: " .. tostring(msg):sub(1, 500)
			.. (tb and ("\n\n" .. tostring(tb):sub(1, 500)) or "")
		t.Font = Enum.Font.Code
		t.TextSize = 11
		t.TextColor3 = Color3.new(1, 1, 1)
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextYAlignment = Enum.TextYAlignment.Top
		t.TextWrapped = true
		f.Parent = s
		cr.Parent = f
		t.Parent = f
		s.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
	end)
	if not ok then
		print("[HANSZ] showError failed: " .. tostring(err2))
	end
end

function M.run()
	local config = Modules.get("config")
	local state = Modules.get("state")
	local ui = Modules.get("ui")
	local observer = Modules.get("observer")

	local function guarded(label, fn)
		local ok, err = pcall(fn)
		if not ok then
			local tb = debug.traceback()
			print("[HANSZ] " .. label .. " ERROR: " .. tostring(err))
			print("[HANSZ] " .. label .. " TRACE:\n" .. tostring(tb))
			state.log(label .. " ERROR: " .. tostring(err))
			showError(err, tb)
		end
		return ok
	end

	destroyGuis()
	guarded("observer.start", function()
		observer.start()
	end)
	guarded("ui.build", function()
		ui.build()
	end)
	guarded("ui.run", function()
		ui.run()
	end)
	guarded("features.training", function()
		Modules.get("features.training").run()
	end)
	guarded("features.goldenegg", function()
		Modules.get("features.goldenegg").run()
	end)
	guarded("features.upgrade", function()
		Modules.get("features.upgrade").run()
	end)
	guarded("features.battle", function()
		Modules.get("features.battle").run()
	end)
	task.delay(2, function()
		guarded("scanner.toggle", function()
			Modules.get("scanner").toggle()
		end)
	end)
	state.log("HANSZ CHICKEN AUTO FARM v" .. tostring(config.VERSION) .. " online")
	if not next(config.REMOTES) then
		state.log("note: REMOTES empty - no remote will be fired until modules/config.lua is filled")
	end
end
Modules.registry("main", M)
return M
