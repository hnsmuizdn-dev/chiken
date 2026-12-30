local Modules = ...
local M = {}

function M.run()
	task.spawn(function()
		local sess = _G["__HANSZ_SESSION__"]
		while true do
			if _G["__HANSZ_SESSION__"] ~= sess then
				break
			end
			task.wait(0.25)
			local state = Modules.get("state")
			if state.flags.goldenEgg then
				local cfg = Modules.get("config")
				local rem = Modules.get("remotes")
				local eggs = cfg.GETTERS.getAvailableEggs and cfg.GETTERS.getAvailableEggs()
				if eggs and #eggs > 0 then
					local pick
					if cfg.PREFER_GOLDEN_EGG then
						for _, e in ipairs(eggs) do
							if e.kind == "golden" then
								pick = e
								break
							end
						end
					end
					if pick == nil then
						pick = eggs[1]
					end
					local last = state.eggs.last
					if not (last and last.id == pick.id and tick() - last.t < cfg.EGG_DEDUP_SECONDS) then
						state.eggs.last = { id = pick.id, t = tick() }
						local counter = cfg.GETTERS.getEggCounter and cfg.GETTERS.getEggCounter()
						local before = type(counter) == "number" and counter or nil
						local res = rem.send("CollectEgg", { pick.id }, function()
							if before == nil then
								return false
							end
							local now = cfg.GETTERS.getEggCounter()
							return now ~= nil and now > before
						end)
						if res.confirmed then
							state.eggs.total = state.eggs.total + 1
							if pick.kind == "golden" then
								state.eggs.golden = state.eggs.golden + 1
							end
							state.log("egg collected: " .. tostring(pick.kind or pick.id) .. " (server confirmed)")
						elseif res.sent then
							state.eggs.failed = state.eggs.failed + 1
							state.log("egg claim unconfirmed: " .. tostring(pick.id))
						else
							state.eggs.failed = state.eggs.failed + 1
							state.log("egg: " .. res.reason)
						end
					else
						state.eggs.failed = state.eggs.failed + 1
						state.log("egg skipped: duplicate claim of " .. tostring(pick.id))
					end
					task.wait(cfg.INTERVALS.egg)
				else
					task.wait(cfg.INTERVALS.egg)
				end
			end
		end
	end)
end
Modules.registry("features.goldenegg", M)
return M
