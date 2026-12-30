local Modules = ...
local M = { sent = 0, confirmed = 0, rejected = 0 }

local function resolve(spec)
	if spec == nil then
		return nil
	end
	if typeof(spec) == "Instance" then
		return spec
	end
	local inst = game
	for part in (tostring(spec)):gmatch("[%w_]+") do
		inst = inst:FindFirstChild(part)
		if inst == nil then
			return nil
		end
	end
	return inst
end

local autoCache = {}
local autoLogOnce = {}
local autoCacheT = 0
local function resolveAuto(name)
	local now = tick()
	if now - autoCacheT > 10 then
		autoCache = {}
		autoCacheT = now
	end
	if autoCache[name] ~= nil then
		return autoCache[name]
	end
	local found
	local lkey = name:lower()
	local okL, insts = pcall(function()
		return game:GetDescendants()
	end)
	if okL then
		for _, inst in ipairs(insts) do
			if inst:IsA("RemoteEvent") then
				local ln = inst.Name:lower()
				if ln == lkey then
					found = inst
					break
				end
				if found == nil and string.find(ln, lkey, 1, true) then
					found = inst
				end
			end
		end
	end
	autoCache[name] = found
	return found
end

-- Fire remote. Jika verify diberikan, klaim "confirmed" hanya setelah
-- kondisi server terdeteksi berubah dalam ACK_TIMEOUT.
function M.send(name, args, verify, timeout)
	local cfg = Modules.get("config")
	local re = resolve(cfg.REMOTES[name])
	if not (re and re:IsA("RemoteEvent")) then
		local auto = resolveAuto(name)
		if auto and auto:IsA("RemoteEvent") then
			re = auto
			if not autoLogOnce[name] then
				autoLogOnce[name] = true
				Modules.get("state").log("auto-resolved remote '" .. name .. "' -> " .. auto:GetFullName())
			end
		end
	end
	if not (re and re:IsA("RemoteEvent")) then
		M.rejected = M.rejected + 1
		return { sent = false, confirmed = false, reason = "remote '" .. name .. "' not configured or not found" }
	end
	local ok, err = pcall(function()
		if args == nil then
			re:FireServer()
		else
			re:FireServer(table.unpack(args))
		end
	end)
	if not ok then
		M.rejected = M.rejected + 1
		return { sent = false, confirmed = false, reason = "FireServer error: " .. tostring(err) }
	end
	M.sent = M.sent + 1
	if verify == nil then
		return { sent = true, confirmed = nil }
	end
	timeout = timeout or cfg.ACK_TIMEOUT
	local t0 = tick()
	while tick() - t0 < timeout do
		local okV, res = pcall(verify)
		if okV and res then
			M.confirmed = M.confirmed + 1
			return { sent = true, confirmed = true }
		end
		task.wait(0.25)
	end
	return { sent = true, confirmed = false }
end
Modules.registry("remotes", M)
return M
