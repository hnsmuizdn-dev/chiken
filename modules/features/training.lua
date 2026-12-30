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
			if state.flags.training then
				local cfg = Modules.get("config")
				local rem = Modules.get("remotes")
				local chickens = cfg.GETTERS.getOwnChickens and cfg.GETTERS.getOwnChickens()
				if chickens and #chickens > 0 then
					local best
					for _, c in ipairs(chickens) do
						if (c.level or 0) < cfg.TARGET_LEVEL and (best == nil or c.level < best.level) then
							best = c
						end
					end
					if best == nil then
						if not state.training.stopped then
							state.training.stopped = true
							state.log("training stopped: target level " .. cfg.TARGET_LEVEL .. " reached")
						end
					else
						state.training.stopped = false
						state.training.level = best.level or 0
						state.training.xp = best.xp or 0
						state.training.progress = best.maxXp and best.maxXp > 0 and best.xp / best.maxXp or 0
						local before = best.xp or 0
						local res = rem.send("TrainChicken", { best.name }, function()
							local now = cfg.GETTERS.getOwnChickens and cfg.GETTERS.getOwnChickens()
							if not now then
								return false
							end
							for _, c in ipairs(now) do
								if c.name == best.name and (c.xp or 0) > before then
									return true
								end
							end
							return false
						end)
						if res.confirmed then
							state.log("training: server confirmed XP for " .. tostring(best.name))
						elseif res.sent then
							state.log("training: command sent, no server confirmation yet (" .. tostring(best.name) .. ")")
						else
							state.log("training: " .. res.reason)
						end
						task.wait(cfg.INTERVALS.training)
					end
				else
					state.log("training idle: no chicken detected (configure GETTERS.getOwnChickens)")
					task.wait(cfg.INTERVALS.training)
				end
			end
		end
	end)
end
Modules.registry("features.training", M)
return M
