local Modules = ...
local M = {
	flags = { training = false, goldenEgg = false, upgrade = false, battle = false },
	training = { level = 0, xp = 0, progress = 0, stopped = false },
	eggs = { total = 0, golden = 0, failed = 0, last = nil },
	upgrade = { levelsGained = 0, lastDamage = nil },
	battle = { wins = 0, losses = 0, hpMine = nil, hpEnemy = nil, lastResult = nil },
	damageHistory = {},
	logLines = {},
}

function M.addDamage(v)
	if type(v) == "number" and v ~= 0 then
		table.insert(M.damageHistory, v)
		if #M.damageHistory > 60 then
			table.remove(M.damageHistory, 1)
		end
	end
end

function M.log(msg)
	local line = "[" .. os.date("%H:%M:%S") .. "] " .. msg
	table.insert(M.logLines, line)
	if #M.logLines > 200 then
		table.remove(M.logLines, 1)
	end
	print("[HANSZ] " .. msg)
end

function M.resetFlags()
	for k in pairs(M.flags) do
		M.flags[k] = false
	end
end
Modules.registry("state", M)
return M
