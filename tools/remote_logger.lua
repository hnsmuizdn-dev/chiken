-- HANSZ remote discovery tool.
-- Jalankan di dalam game target SEBELUM script utama.
-- Interaksi manual (train / kumpul telur / upgrade / battle) lalu baca log [FIRE].
local remotes = {}
for _, inst in ipairs(game:GetDescendants()) do
	if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") then
		table.insert(remotes, inst)
	end
end
print("[HANSZ] found " .. #remotes .. " remotes")
for _, re in ipairs(remotes) do
	print("[REMOTE]", re:GetFullName(), re.ClassName)
end
local ccFn = _G["cc"]
local hooked = 0
if ccFn then
	for _, re in ipairs(remotes) do
		local ok = pcall(function()
			ccFn(re, "FireServer", function(self, ...)
				local n = select("#", ...)
				local args = table.concat({...}, ", ", 1, math.min(n, 5))
				print("[FIRE]", self:GetFullName(), args)
			end)
			hooked = hooked + 1
		end)
	end
end
print("[HANSZ] argument logging " .. (hooked > 0 and "active (" .. hooked .. " remotes)" or "unavailable (exploit lacks cc); copy [REMOTE] paths manually"))
