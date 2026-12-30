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

function M.run()
	local config = Modules.get("config")
	local state = Modules.get("state")
	local ui = Modules.get("ui")
	local observer = Modules.get("observer")
	destroyGuis()
	observer.start()
	ui.build()
	ui.run()
	task.delay(2, function()
		Modules.get("scanner").toggle()
	end)
	Modules.get("features.training").run()
	Modules.get("features.goldenegg").run()
	Modules.get("features.upgrade").run()
	Modules.get("features.battle").run()
	state.log("HANSZ CHICKEN AUTO FARM v" .. tostring(config.VERSION) .. " online")
	if not next(config.REMOTES) then
		state.log("note: REMOTES empty - no remote will be fired until modules/config.lua is filled")
	end
end
Modules.registry("main", M)
return M
