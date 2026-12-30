-- HANSZ DISCOVERY TOOL - Rooster Empire
-- Eksekusi DI DALAM game. Lalu interaksi manual: vilang bibit, telurkan,
-- tetas, train, upgrade, battle. Salin SEMUA output dan kirim.
print("========== [HANSZ DISCOVERY] " .. game.Name .. " ==========")

local remotes = {}
for _, inst in ipairs(game:GetDescendants()) do
	if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") then
		table.insert(remotes, inst)
	end
end
table.sort(remotes, function(a, b)
	return a:GetFullName() < b:GetFullName()
end)
print("--- REMOTES (" .. #remotes .. ") ---")
for _, re in ipairs(remotes) do
	print("[REMOTE]", re:GetFullName(), re.ClassName)
end

local ccFn = _G["cc"]
if ccFn then
	for _, re in ipairs(remotes) do
		pcall(function()
			ccFn(re, "FireServer", function(self, ...)
				local n = select("#", ...)
				local parts = {}
				for i = 1, math.min(n, 8) do
					local v = select(i, ...)
					if typeof(v) == "Instance" then
						table.insert(parts, "<" .. v:GetFullName() .. ">")
					else
						table.insert(parts, tostring(v))
					end
				end
				print("[FIRE]", self:GetFullName(), table.concat(parts, " | "))
			end)
		end)
	end
	print("--- argument logging ACTIVE (interaksi manual sekarang) ---")
else
	print("--- argument logging TIDAK Tersedia (exploit tidak punya cc) ---")
end

print("--- ATTRIBUTES ---")
local attrCount = 0
for _, inst in ipairs(game:GetDescendants()) do
	local keys = inst:GetAttributes()
	if #keys > 0 then
		local values = {}
		for _, k in ipairs(keys) do
			table.insert(values, k .. "=" .. tostring(inst:GetAttribute(k)))
		end
		print("[ATTRS]", inst:GetFullName(), "|", table.concat(values, ", "))
		attrCount = attrCount + 1
		if attrCount > 200 then
			print("[ATTRS] ... stopped at 200 entries, run again after more game states")
			break
		end
	end
end

local player = game.Players.LocalPlayer
print("--- LEADERSTATS ---")
local ls = player:FindFirstChild("leaderstats")
if ls then
	for _, c in ipairs(ls:GetChildren()) do
		print("[STAT]", c.Name, c.Value)
	end
end

print("--- PLAYER / CHARACTER DESCENDANTS ---")
local function walk(inst, depth, out)
	if depth > 3 then
		return
	end
	for _, c in ipairs(inst:GetChildren()) do
		table.insert(out, (" "):rep(depth) .. c:GetFullName() .. " (" .. c.ClassName .. ")")
		walk(c, depth + 1, out)
		if #out > 400 then
			return
		end
	end
end
local out = {}
walk(player, 0, out)
print(table.concat(out, "\n"))
local char = player.Character
if char then
	local out2 = {}
	walk(char, 0, out2)
	print("--- CHARACTER ---")
	print(table.concat(out2, "\n"))
end

print("========== [HANSZ DISCOVERY] done ==========")
