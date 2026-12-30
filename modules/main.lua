local Modules = ...
local M = {}

function M.run()
	local config = Modules.get("config")
	local state = Modules.get("state")
	local ui = Modules.get("ui")
	local observer = Modules.get("observer")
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
