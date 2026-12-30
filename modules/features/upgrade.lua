local Modules = ...
local M = {}

local function score(c, cfg)
	return (c.damage or 0) * cfg.ATTACK_WEIGHT + (c.level or 0)
end

function M.run()
	task.spawn(function()
		local sess = _G["__HANSZ_SESSION__"]
		while true do
			if _G["__HANSZ_SESSION__"] ~= sess then
				break
			end
			task.wait(0.5)
			local state = Modules.get("state")
			if state.flags.upgrade then
				local cfg = Modules.get("config")
				local rem = Modules.get("remotes")
				local chickens = cfg.GETTERS.getOwnChickens and cfg.GETTERS.getOwnChickens()
				if chickens and #chickens > 0 then
					local best = chickens[1]
					for _, c in ipairs(chickens) do
						if score(c, cfg) > score(best, cfg) then
							best = c
						end
					end
					local skip = false
					if cfg.GETTERS.getCurrency then
						local cur = cfg.GETTERS.getCurrency()
						if type(cur) == "number" and cur < 1 then
							state.log("upgrade: not enough resources (" .. tostring(cur) .. ")")
							skip = true
						end
					end
					if not skip then
						local oldLevel = best.level or 0
						local res = rem.send("UpgradeChicken", { best.name }, function()
							local now = cfg.GETTERS.getOwnChickens and cfg.GETTERS.getOwnChickens()
							if not now then
								return false
							end
							for _, c in ipairs(now) do
								if c.name == best.name and (c.level or 0) > oldLevel then
									return true
								end
							end
							return false
						end)
						if res.confirmed then
							local newLevel = oldLevel
							local now = cfg.GETTERS.getOwnChickens and cfg.GETTERS.getOwnChickens()
							if now then
								for _, c in ipairs(now) do
									if c.name == best.name then
										newLevel = c.level or oldLevel
									end
								end
							end
							state.upgrade.levelsGained = state.upgrade.levelsGained + math.max(0, newLevel - oldLevel)
							state.log("upgrade: " .. tostring(best.name) .. " level " .. oldLevel .. " -> " .. newLevel .. " (server confirmed)")
							if cfg.REMOTES.UpgradeAttack then
								rem.send("UpgradeAttack", { best.name, "attack" })
							end
						elseif res.sent then
							state.log("upgrade: sent for " .. tostring(best.name) .. ", pending server confirmation")
						else
							state.log("upgrade: " .. res.reason)
						end
					end
					task.wait(cfg.INTERVALS.upgrade)
				else
					state.log("upgrade idle: no chicken detected")
					task.wait(cfg.INTERVALS.upgrade)
				end
			end
		end
	end)
end
Modules.registry("features.upgrade", M)
return M
