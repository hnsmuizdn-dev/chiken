local HANSZ = {
	VERSION = "1.0.0",
	GITHUB = "hnsmuizdn-dev",
	REPO = "chiken",
	BRANCH = "main",
	LOCAL = false,
}

local RAW = "https://raw.githubusercontent.com/" .. HANSZ.GITHUB .. "/" .. HANSZ.REPO .. "/" .. HANSZ.BRANCH .. "/"
local Modules = {}
function Modules.registry(name, mod)
	Modules[name] = mod
end
function Modules.get(name)
	return Modules[name]
end

local ORDER = {
	"modules/config",
	"modules/remotes",
	"modules/state",
	"modules/util",
	"modules/observer",
	"modules/scanner",
	"modules/reader",
	"modules/ui",
	"modules/features/training",
	"modules/features/goldenegg",
	"modules/features/upgrade",
	"modules/features/battle",
	"modules/main",
}

local function fetch(path)
	local rf = _G["readfile"]
	if HANSZ.LOCAL and rf then
		return rf("hansz/" .. path .. ".lua")
	end
	return game:HttpGet(RAW .. path .. ".lua?v=" .. tostring(tick()))
end

local ok, err = pcall(function()
	for _, path in ipairs(ORDER) do
		local src = fetch(path)
		local fn, cmsg = loadstring(src, "=" .. path)
		if not fn then
			error("compile failed: " .. path .. " | " .. tostring(cmsg))
		end
		fn(Modules)
		print("[HANSZ] ok " .. path)
	end
end)

if not ok then
	print("[HANSZ] loader error: " .. tostring(err))
	return
end

print("[HANSZ] CHICKEN AUTO FARM v" .. HANSZ.VERSION .. " loaded")
_G["__HANSZ_SESSION__"] = "s" .. tostring(tick())
Modules.main.run()
