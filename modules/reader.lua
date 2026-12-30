local Modules = ...
local M = {}

local SHOP_NAMES = {
	shop = true,
	stores = true,
	store = true,
	toko = true,
	market = true,
	bazaar = true,
	sell = true,
	selling = true,
	buy = true,
	buying = true,
	item = true,
	items = true,
	products = true,
	merchandise = true,
	vendor = true,
}

local VISIT_CAP = 6000

local function attrPairs(inst)
	local out = {}
	for _, k in ipairs(inst:GetAttributes()) do
		table.insert(out, k .. "=" .. tostring(inst:GetAttribute(k)))
	end
	return out
end

local function describe(inst)
	local parts = {}
	local a = attrPairs(inst)
	if #a > 0 then
		table.insert(parts, table.concat(a, " "))
	end
	local n = 0
	for _, c in ipairs(inst:GetChildren()) do
		local ca = attrPairs(c)
		if #ca > 0 then
			table.insert(parts, c.Name .. "{" .. table.concat(ca, " ") .. "}")
			n = n + 1
			if n >= 12 then
				break
			end
		end
	end
	if #inst:GetChildren() > 0 and #parts == 0 then
		table.insert(parts, "(" .. tostring(#inst:GetChildren()) .. " anak, tanpa attributes)")
	end
	return parts
end

function M.collect()
	local rows = {}
	local function add(cat, t)
		if #rows < 150 then
			table.insert(rows, { cat = cat, text = t })
		end
	end

	local player = game.Players.LocalPlayer

	local ls = player:FindFirstChild("leaderstats")
	if ls then
		for _, c in ipairs(ls:GetChildren()) do
			if c:IsA("BaseValue") then
				add("STAT", c.Name .. " = " .. tostring(c.Value))
			end
		end
	end
	local pa = attrPairs(player)
	if #pa > 0 then
		add("ATTR", "Players." .. player.Name .. " | " .. table.concat(pa, " "))
	end
	local ch = player.Character
	if ch then
		local ca = attrPairs(ch)
		if #ca > 0 then
			add("ATTR", "Char | " .. table.concat(ca, " "))
		end
	end

	local visits = 0
	local shopCount = 0
	local function walkShop(inst, depth)
		if depth > 6 or visits > VISIT_CAP then
			return
		end
		for _, c in ipairs(inst:GetChildren()) do
			if visits > VISIT_CAP then
				return
			end
			visits = visits + 1
			if SHOP_NAMES[c.Name:lower()] then
				shopCount = shopCount + 1
				local parts = describe(c)
				if #parts > 0 then
					add("SHOP", c:GetFullName() .. " -> " .. table.concat(parts, " | "))
				else
					add("SHOP", c:GetFullName() .. " (kosong)")
				end
				if #c:GetChildren() > 0 then
					walkShop(c, depth + 1)
				end
			elseif #c:GetChildren() > 0 then
				walkShop(c, depth + 1)
			end
		end
	end
	local roots = { game.ReplicatedStorage, game.Workspace, player }
	for _, r in ipairs(roots) do
		if r then
			pcall(function()
				walkShop(r, 0)
			end)
		end
	end
	if shopCount == 0 then
		add("SHOP", "-- (belum ketemu instance bernama shop/store/toko/item di ReplicatedStorage/Workspace/Player)")
	end

	local rn = 0
	for _, inst in ipairs(game:GetDescendants()) do
		if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") then
			rn = rn + 1
			add("REMOTE", inst:GetFullName() .. " (" .. inst.ClassName .. ")")
			if rn >= 60 then
				break
			end
		end
	end
	return rows
end

function M.refreshRows()
	local ok, rows = pcall(function()
		return M.collect()
	end)
	if ok then
		return rows
	end
	return { { cat = "ERR", text = tostring(rows) } }
end

Modules.registry("reader", M)
return M
