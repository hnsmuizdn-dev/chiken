-- HANSZ CHICKEN AUTO FARM - CONFIG
-- Isi REMOTES hanya setelah deteksi remote (lihat tools/remote_logger.lua).
-- Format nilai: string path penuh ("ReplicatedStorage.Remotes.TrainChicken")
-- atau instance RemoteEvent langsung. Jangan isi nilai yang belum kamu verifikasi di game.
local Modules = ...
local M = {
	VERSION = "1.0.0",
	REMOTES = {
		TrainChicken = nil,
		UpgradeChicken = nil,
		UpgradeAttack = nil,
		CollectEgg = nil,
		SelectChicken = nil,
		StartBattle = nil,
	},
	GETTERS = {
		-- function() -> {{name, level, hp, maxHp, attack, damage, xp, maxXp}, ...}
		getOwnChickens = nil,
		-- function() -> {{id, kind}, ...}  kind: "golden" | "normal"
		getAvailableEggs = nil,
		-- function() -> number (total telur milik pemain)
		getEggCounter = nil,
		-- function() -> number (resource upgrade)
		getCurrency = nil,
		-- function() -> {{name, level, damage}, ...}
		getBattleOpponents = nil,
		-- function() -> {mine, enemy} saat battle, nil jika tidak ada
		getBattleHp = nil,
		-- function() -> "win" | "loss" | nil
		parseBattleResult = nil,
	},
	TARGET_LEVEL = 20,
	PREFER_GOLDEN_EGG = true,
	ATTACK_WEIGHT = 2,
	ACK_TIMEOUT = 5,
	EGG_DEDUP_SECONDS = 10,
	INTERVALS = { training = 1.5, egg = 2.0, upgrade = 5.0, battle = 5.0 },
}

local function keyCount(tbl)
	local n = 0
	for _ in pairs(tbl) do
		n = n + 1
	end
	return n
end

local function filledCount(tbl)
	local n = 0
	for _, v in pairs(tbl) do
		if v ~= nil then
			n = n + 1
		end
	end
	return n
end

function M.status()
	return {
		remotesFilled = filledCount(M.REMOTES),
		remotesTotal = keyCount(M.REMOTES),
		gettersFilled = filledCount(M.GETTERS),
		gettersTotal = keyCount(M.GETTERS),
	}
end

-- Fallback generik (read-only). Ganti dengan getter spesifik hasil deteksi game.
local function findLeaderstat(patterns)
	local pl = game.Players.LocalPlayer
	if not pl then
		return nil
	end
	local ls = pl:FindFirstChild("leaderstats")
	if not ls then
		return nil
	end
	local vals = {}
	for _, c in ipairs(ls:GetChildren()) do
		if c:IsA("IntValue") or c:IsA("NumberValue") then
			table.insert(vals, { n = c.Name:lower(), v = c.Value })
		end
	end
	for _, item in ipairs(vals) do
		for _, p in ipairs(patterns) do
			if string.find(item.n, p, 1, true) then
				return item.v
			end
		end
	end
	return nil
end

M.GETTERS.getCurrency = function()
	return findLeaderstat({ "coin", "gold", "money", "cash", "emerald", "gem" })
end

local CHICKEN_ATTRS = { level = true, lvl = true, xp = true, experience = true }
local function scanAttrInstants(attrKeys, cap)
	local out = {}
	local roots = { game.ReplicatedStorage, game.Workspace }
	for _, r in ipairs(roots) do
		if r == nil then
			continue
		end
		local okL, insts = pcall(function()
			return r:GetDescendants()
		end)
		if not okL then
			continue
		end
		for _, inst in ipairs(insts) do
			local okA, keys = pcall(function()
				return inst:GetAttributes()
			end)
			if okA then
				for _, k in ipairs(keys) do
					if attrKeys[k:lower()] then
						local function g(n)
							return inst:GetAttribute(n)
						end
						table.insert(out, {
							name = inst:GetFullName(),
							level = g("level") or g("Level") or g("lvl") or g("Lvl") or 0,
							xp = g("xp") or g("XP") or 0,
							maxXp = g("maxxp") or g("MaxXP") or g("maxXp"),
							damage = g("damage") or g("Damage"),
							hp = g("hp") or g("HP"),
							attack = g("attack") or g("Attack"),
						})
						break
					end
				end
			end
			if #out >= cap then
				break
			end
		end
		if #out >= cap then
			break
		end
	end
	return out
end

M.GETTERS.getOwnChickens = function()
	local list = scanAttrInstants(CHICKEN_ATTRS, 40)
	if #list > 0 then
		return list
	end
	return nil
end

Modules.registry("config", M)
return M
