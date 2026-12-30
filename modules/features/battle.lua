local Modules = ...
local M = {}

local function pick(own, cfg)
	local best, bestScore
	for _, c in ipairs(own) do
		local s = (c.damage or 0) * cfg.ATTACK_WEIGHT + (c.level or 0)
		if bestScore == nil or s > bestScore then
			best, bestScore = c, s
		end
	end
	return best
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
			if state.flags.battle then
				local cfg = Modules.get("config")
				local rem = Modules.get("remotes")
				local opponents = cfg.GETTERS.getBattleOpponents and cfg.GETTERS.getBattleOpponents()
				if opponents and #opponents > 0 then
					local enemy = opponents[1]
					for _, o in ipairs(opponents) do
						if (o.damage or 0) <= (enemy.damage or 0) and (o.level or 0) <= (enemy.level or 0) then
							enemy = o
						end
					end
					local own = cfg.GETTERS.getOwnChickens and cfg.GETTERS.getOwnChickens()
					if own and #own > 0 then
						local hero = pick(own, cfg)
						if hero ~= nil then
							if cfg.REMOTES.SelectChicken then
								rem.send("SelectChicken", { hero.name })
							end
							local res = rem.send("StartBattle", { hero.name, enemy.name }, nil, 10)
							if res.sent then
								local result
								local prevEnemy
								local t0 = tick()
								while tick() - t0 < 30 do
									local r = cfg.GETTERS.parseBattleResult and cfg.GETTERS.parseBattleResult()
									if r == "win" then
										result = "win"
										break
									elseif r == "loss" then
										result = "loss"
										break
									end
									local hp = cfg.GETTERS.getBattleHp and cfg.GETTERS.getBattleHp()
									if hp then
										state.battle.hpMine, state.battle.hpEnemy = hp.mine, hp.enemy
										if prevEnemy ~= nil then
											state.addDamage(math.max(0, prevEnemy - (hp.enemy or prevEnemy)))
										end
										prevEnemy = hp.enemy
										if hp.enemy == 0 then
											result = "win"
											break
										elseif hp.mine == 0 then
											result = "loss"
											break
										end
									end
									task.wait(0.5)
								end
								if result == "win" then
									state.battle.wins = state.battle.wins + 1
									state.log("battle WIN vs " .. tostring(enemy.name) .. " using " .. tostring(hero.name))
								elseif result == "loss" then
									state.battle.losses = state.battle.losses + 1
									state.log("battle LOSS vs " .. tostring(enemy.name))
								else
									state.log("battle: no confirmed result within monitoring window")
								end
								state.battle.lastResult = result or "unknown"
							else
								state.log("battle: " .. res.reason)
							end
						end
						task.wait(cfg.INTERVALS.battle)
					else
						state.log("battle: no chicken available")
						task.wait(cfg.INTERVALS.battle)
					end
				else
					state.log("battle idle: no opponent detected")
					task.wait(cfg.INTERVALS.battle)
				end
			end
		end
	end)
end
Modules.registry("features.battle", M)
return M
