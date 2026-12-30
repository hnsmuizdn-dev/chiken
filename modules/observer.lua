local Modules = ...
local M = { active = true, captures = {}, hooked = {} }

local function formatArg(v)
	if typeof(v) == "Instance" then
		return "<" .. v:GetFullName() .. ">"
	elseif type(v) == "table" then
		return "{table}"
	elseif type(v) == "string" then
		return '"' .. v .. '"'
	else
		return tostring(v)
	end
end

local function record(inst, args)
	if not M.active then
		return
	end
	local parts = {}
	for i = 1, math.min(#args, 8) do
		table.insert(parts, formatArg(args[i]))
	end
	table.insert(M.captures, {
		t = os.date("%H:%M:%S"),
		name = inst:GetFullName(),
		args = parts,
	})
	if #M.captures > 100 then
		table.remove(M.captures, 1)
	end
end

local function hook(inst)
	if M.hooked[inst] then
		return
	end
	local ccFn = _G["cc"]
	if not ccFn then
		return
	end
	local ok = pcall(function()
		ccFn(inst, "FireServer", function(self, ...)
			local packed = table.pack(...)
			record(self, packed)
		end)
		M.hooked[inst] = true
	end)
end

function M.start()
	local function scan()
		for _, inst in ipairs(game:GetDescendants()) do
			if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") then
				hook(inst)
			end
		end
	end
	scan()
	task.spawn(function()
		local sess = _G["__HANSZ_SESSION__"]
		while true do
			if _G["__HANSZ_SESSION__"] ~= sess then
				break
			end
			task.wait(5)
			scan()
		end
	end)
end

function M.clear()
	M.captures = {}
end

function M.export()
	local order = {}
	local seen = {}
	for _, c in ipairs(M.captures) do
		if not seen[c.name] then
			seen[c.name] = true
			table.insert(order, c.name)
		end
	end
	print("========== [HANSZ EXPORT] " .. #M.captures .. " captures, " .. #order .. " remotes ==========")
	for _, name in ipairs(order) do
		local sample
		local total = 0
		for _, c in ipairs(M.captures) do
			if c.name == name then
				total = total + 1
				sample = c.args
			end
		end
		print("[CAP]", name, "| times: " .. total, "| args: " .. table.concat(sample, ", "))
	end
	print("========== send this to HANSZ developer to build automation ==========")
end
Modules.registry("observer", M)
return M
