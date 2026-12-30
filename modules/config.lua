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
Modules.registry("config", M)
return M
