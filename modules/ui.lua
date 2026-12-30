local Modules = ...
local M = {}

local C = {
	bg = Color3.fromRGB(15, 17, 22),
	panel = Color3.fromRGB(24, 28, 36),
	card = Color3.fromRGB(31, 36, 46),
	line = Color3.fromRGB(45, 51, 63),
	gold = Color3.fromRGB(255, 200, 87),
	text = Color3.fromRGB(228, 233, 240),
	dim = Color3.fromRGB(128, 138, 152),
	on = Color3.fromRGB(96, 205, 135),
	off = Color3.fromRGB(70, 78, 90),
}

local gui
local handle
local pills = {}
local labels = {}
local bars = {}
local state, remotes, cfg, observer, reader

local function mk(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

local function text(parent, txt, size, color, props)
	local p = {
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = size,
		TextColor3 = color or C.text,
		Text = txt,
	}
	for k, v in pairs(props or {}) do
		p[k] = v
	end
	return mk("TextLabel", p, parent)
end

local function card(parent, props)
	local f = mk("Frame", { BackgroundColor3 = C.card, BorderSizePixel = 0 }, parent)
	for k, v in pairs(props) do
		f[k] = v
	end
	mk("UICorner", { CornerRadius = UDim.new(0, 8) }, f)
	mk("UIStroke", { Color = C.line, Thickness = 1 }, f)
	return f
end

local function pill(parent, key, title)
	local p = mk("TextButton", {
		Size = UDim2.new(0.35, 0, 0.7, 0),
		Position = UDim2.new(0.65, 0, 0.15, 0),
		Text = "OFF",
		BackgroundColor3 = C.off,
		TextColor3 = C.text,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		AutoButtonColor = false,
	}, parent)
	mk("UICorner", { CornerRadius = UDim.new(0, 999) }, p)
	p.MouseButton1Click:Connect(function()
		state.flags[key] = not state.flags[key]
		p.BackgroundColor3 = state.flags[key] and C.on or C.off
		p.Text = state.flags[key] and "ON" or "OFF"
		state.log(title .. " " .. (state.flags[key] and "ON" or "OFF"))
	end)
	pills[key] = p
end

local function bar(parent, y)
	local b = mk("Frame", {
		Size = UDim2.new(1, -16, 0, 10),
		Position = UDim2.new(0, 8, 0, y),
		BackgroundColor3 = C.panel,
	}, parent)
	mk("UICorner", { CornerRadius = UDim.new(0, 5) }, b)
	local fill = mk("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = C.gold,
		BorderSizePixel = 0,
	}, b)
	mk("UICorner", { CornerRadius = UDim.new(0, 5) }, fill)
	return fill
end

local readerList
local lastReader = 0

local function refreshReader()
	if not reader or not readerList or not readerList.Parent then
		return
	end
	if tick() - lastReader < 1 then
		return
	end
	lastReader = tick()
	local rows = reader.refreshRows()
	for _, l in ipairs(readerList:GetChildren()) do
		if l:IsA("TextLabel") then
			l:Destroy()
		end
	end
	for i, r in ipairs(rows) do
		local color = r.cat == "SHOP" and C.gold or (r.cat == "ERR" and C.off or C.text)
		mk("TextLabel", {
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			Font = Enum.Font.Code,
			TextSize = 11,
			TextColor3 = color,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "[" .. r.cat .. "] " .. r.text,
			LayoutOrder = i,
		}, readerList)
	end
end

local function setAll(on)
	for key in pairs(state.flags) do
		state.flags[key] = on
	end
	for _, p in pairs(pills) do
		p.BackgroundColor3 = on and C.on or C.off
		p.Text = on and "ON" or "OFF"
	end
	state.log(on and "START ALL" or "STOP ALL")
end

function M.build()
	if gui and gui.Parent then
		return
	end
	state = Modules.get("state")
	remotes = Modules.get("remotes")
	cfg = Modules.get("config")
	observer = Modules.get("observer")
	reader = Modules.get("reader")

	local okCp, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	local parent
	if okCp and coreGui then
		parent = coreGui
	else
		parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
	end
	gui = mk("ScreenGui", {
		Name = "HANSZChickenAutoFarm",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, parent)
	gui.DisplayOrder = 100

	local main = card(gui, {
		Name = "Main",
		Size = UDim2.fromOffset(560, 668),
		Position = UDim2.new(0.5, -280, 0.5, -334),
		BackgroundColor3 = C.bg,
	})

	local titlebar = mk("Frame", {
		Size = UDim2.new(1, -60, 0, 30),
		Position = UDim2.new(0, 4, 0, 1),
		BackgroundTransparency = 1,
	}, main)
	Modules.get("util").draggable(main, titlebar)

	text(main, "HANSZ CHICKEN AUTO FARM", 15, C.gold, {
		Size = UDim2.new(0.6, 0, 0, 32),
		Position = UDim2.new(0, 12, 0, 0),
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	text(main, "v" .. tostring(cfg.VERSION), 12, C.dim, {
		Size = UDim2.new(0.3, 0, 0, 32),
		Position = UDim2.new(0.3, 0, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	local scan = mk("TextButton", {
		Size = UDim2.fromOffset(44, 26),
		Position = UDim2.new(1, -78, 0, 3),
		Text = "SCAN",
		BackgroundColor3 = C.card,
		TextColor3 = C.gold,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		AutoButtonColor = false,
	}, main)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, scan)
	scan.MouseButton1Click:Connect(function()
		Modules.get("scanner").toggle()
	end)
	local minBtn = mk("TextButton", {
		Size = UDim2.fromOffset(24, 26),
		Position = UDim2.new(1, -130, 0, 3),
		Text = "-",
		BackgroundColor3 = C.card,
		TextColor3 = C.text,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		AutoButtonColor = false,
	}, main)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, minBtn)
	minBtn.MouseButton1Click:Connect(function()
		M.minimize()
	end)
	local close = mk("TextButton", {
		Size = UDim2.fromOffset(26, 26),
		Position = UDim2.new(1, -30, 0, 3),
		Text = "X",
		BackgroundColor3 = C.card,
		TextColor3 = C.text,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		AutoButtonColor = false,
	}, main)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, close)
	close.MouseButton1Click:Connect(function()
		M.minimize()
	end)

	local left = mk("Frame", {
		Size = UDim2.new(0, 250, 1, -40),
		Position = UDim2.new(0, 10, 0, 40),
		BackgroundTransparency = 1,
	}, main)
	local right = mk("Frame", {
		Size = UDim2.new(0, 290, 1, -40),
		Position = UDim2.new(0, 260, 0, 40),
		BackgroundTransparency = 1,
	}, main)

	local rows = {
		{ key = "training", title = "AUTO TRAINING" },
		{ key = "goldenEgg", title = "AUTO GOLDEN EGG" },
		{ key = "upgrade", title = "AUTO UPGRADE" },
		{ key = "battle", title = "AUTO BATTLE" },
	}
	for i, r in ipairs(rows) do
		local row = card(left, {
			Size = UDim2.new(1, 0, 0, 34),
			Position = UDim2.new(0, 0, 0, (i - 1) * 42),
		})
		text(row, r.title, 13, C.text, {
			Size = UDim2.new(0.6, -4, 1, 0),
			Position = UDim2.new(0, 10, 0, 0),
			TextXAlignment = Enum.TextXAlignment.Left,
		})
		pill(row, r.key, r.title)
	end

	local startAll = mk("TextButton", {
		Size = UDim2.new(0.5, -6, 0, 36),
		Position = UDim2.new(0, 0, 0, 4 * 42 + 6),
		Text = "START ALL",
		BackgroundColor3 = C.on,
		TextColor3 = Color3.fromRGB(10, 20, 14),
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		AutoButtonColor = false,
	}, left)
	mk("UICorner", { CornerRadius = UDim.new(0, 8) }, startAll)
	startAll.MouseButton1Click:Connect(function()
		setAll(true)
	end)

	local stopAll = mk("TextButton", {
		Size = UDim2.new(0.5, -6, 0, 36),
		Position = UDim2.new(0.5, 6, 0, 4 * 42 + 6),
		Text = "STOP ALL",
		BackgroundColor3 = C.off,
		TextColor3 = C.text,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		AutoButtonColor = false,
	}, left)
	mk("UICorner", { CornerRadius = UDim.new(0, 8) }, stopAll)
	stopAll.MouseButton1Click:Connect(function()
		setAll(false)
	end)

	local c1 = card(right, { Size = UDim2.new(1, 0, 0, 108), Position = UDim2.new(0, 0, 0, 0) })
	text(c1, "CHICKEN STATISTICS", 12, C.gold, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = UDim2.new(0, 8, 0, 6),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	labels.level = text(c1, "Level: --", 13, C.text, {
		Size = UDim2.new(0.5, -24, 0, 16),
		Position = UDim2.new(0, 8, 0, 28),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	labels.xp = text(c1, "XP: --", 13, C.text, {
		Size = UDim2.new(0.5, -24, 0, 16),
		Position = UDim2.new(0.5, 8, 0, 28),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	bars.xp = bar(c1, 50)
	labels.dmg = text(c1, "Damage: --", 13, C.text, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = UDim2.new(0, 8, 0, 68),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	labels.hp = text(c1, "Battle HP: -- / --", 12, C.dim, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = UDim2.new(0, 8, 0, 88),
		TextXAlignment = Enum.TextXAlignment.Left,
	})

	local c2 = card(right, { Size = UDim2.new(1, 0, 0, 76), Position = UDim2.new(0, 0, 0, 118) })
	text(c2, "FARMING", 12, C.gold, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = UDim2.new(0, 8, 0, 6),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	labels.eggs = text(c2, "Golden: --   Total: --", 13, C.text, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = UDim2.new(0, 8, 0, 28),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	labels.eggFail = text(c2, "Failed claims: --", 12, C.dim, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = UDim2.new(0, 8, 0, 50),
		TextXAlignment = Enum.TextXAlignment.Left,
	})

	local c3 = card(right, { Size = UDim2.new(1, 0, 0, 76), Position = UDim2.new(0, 0, 0, 204) })
	text(c3, "BATTLE", 12, C.gold, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = UDim2.new(0, 8, 0, 6),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	labels.wl = text(c3, "W: --  L: --", 13, C.text, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = UDim2.new(0, 8, 0, 28),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	labels.last = text(c3, "Last: --", 12, C.dim, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = UDim2.new(0, 8, 0, 50),
		TextXAlignment = Enum.TextXAlignment.Left,
	})

	local c4 = card(right, { Size = UDim2.new(1, 0, 0, 96), Position = UDim2.new(0, 0, 0, 290) })
	text(c4, "SYSTEM", 12, C.gold, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = UDim2.new(0, 8, 0, 6),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	labels.ack = text(c4, "Remotes: sent -- conf -- rej --", 12, C.text, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = UDim2.new(0, 8, 0, 28),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	labels.cfg = text(c4, "Config: --", 12, C.dim, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = UDim2.new(0, 8, 0, 46),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	labels.log = text(c4, "", 12, C.dim, {
		Size = UDim2.new(1, -16, 0, 30),
		Position = UDim2.new(0, 8, 0, 64),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
	})

	local c5 = card(right, { Size = UDim2.new(1, 0, 0, 96), Position = UDim2.new(0, 0, 0, 386) })
	text(c5, "OBSERVER - rekam klik kamu", 12, C.gold, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = UDim2.new(0, 8, 0, 6),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	labels.capCount = text(c5, "Captured: --", 12, C.text, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = UDim2.new(0, 8, 0, 24),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	labels.capLast = text(c5, "Last: -- (klik tombol di game)", 11, C.dim, {
		Size = UDim2.new(1, -16, 0, 20),
		Position = UDim2.new(0, 8, 0, 40),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
	})
	local obsBtn = mk("TextButton", {
		Size = UDim2.new(0.32, -8, 0, 24),
		Position = UDim2.new(0, 8, 0, 64),
		Text = "OBS: ON",
		BackgroundColor3 = C.on,
		TextColor3 = C.text,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		AutoButtonColor = false,
	}, c5)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, obsBtn)
	obsBtn.MouseButton1Click:Connect(function()
		observer.active = not observer.active
		obsBtn.BackgroundColor3 = observer.active and C.on or C.off
		obsBtn.Text = "OBS: " .. (observer.active and "ON" or "OFF")
		state.log("observer " .. (observer.active and "ON" or "OFF"))
	end)
	local clearBtn = mk("TextButton", {
		Size = UDim2.new(0.32, -8, 0, 24),
		Position = UDim2.new(0.36, 0, 0, 64),
		Text = "CLEAR",
		BackgroundColor3 = C.card,
		TextColor3 = C.text,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		AutoButtonColor = false,
	}, c5)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, clearBtn)
	clearBtn.MouseButton1Click:Connect(function()
		observer.clear()
		state.log("observer: captures cleared")
	end)
	local exportBtn = mk("TextButton", {
		Size = UDim2.new(0.32, -8, 0, 24),
		Position = UDim2.new(0.72, -8, 0, 64),
		Text = "EXPORT",
		BackgroundColor3 = C.gold,
		TextColor3 = Color3.fromRGB(20, 18, 10),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		AutoButtonColor = false,
	}, c5)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, exportBtn)
	exportBtn.MouseButton1Click:Connect(function()
		observer.export()
		state.log("observer: export dicetak ke konsol")
	end)

	local c6 = card(right, { Size = UDim2.new(1, 0, 0, 146), Position = UDim2.new(0, 0, 0, 482) })
	text(c6, "GAME READER - isi game (toko, stat, remote)", 12, C.gold, {
		Size = UDim2.new(1, -16, 0, 16),
		Position = UDim2.new(0, 8, 0, 6),
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local readerScroll = mk("ScrollingFrame", {
		Size = UDim2.new(1, -16, 1, -28),
		Position = UDim2.new(0, 8, 0, 24),
		BackgroundColor3 = C.panel,
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = C.dim,
	}, c6)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, readerScroll)
	readerList = mk("Frame", {
		Size = UDim2.new(1, -4, 0, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
	}, readerScroll)
	mk("UIListLayout", { Padding = UDim.new(0, 1) }, readerList)

	refreshReader()
	local okR, eR = pcall(M.refresh)
	if not okR then
		print("[HANSZ] ui.refresh (initial) ERROR: " .. tostring(eR))
	end
end

local function showHandle()
	if handle and handle.Parent then
		return
	end
	local okCp, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	local parent
	if okCp and coreGui then
		parent = coreGui
	else
		parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
	end
	local hgui = mk("ScreenGui", {
		Name = "HANSZHandleGui",
		ResetOnSpawn = false,
		DisplayOrder = 102,
	}, parent)
	handle = mk("TextButton", {
		Name = "HANSZHandle",
		Size = UDim2.fromOffset(46, 46),
		Position = UDim2.new(0, 12, 0, 12),
		Text = "H",
		BackgroundColor3 = C.gold,
		TextColor3 = Color3.fromRGB(20, 18, 10),
		Font = Enum.Font.GothamBold,
		TextSize = 20,
		AutoButtonColor = false,
	}, hgui)
	mk("UICorner", { CornerRadius = UDim.new(1, 0) }, handle)
	mk("UIStroke", { Color = C.line, Thickness = 2 }, handle)
	handle.MouseButton1Click:Connect(function()
		M.restore()
	end)
	Modules.get("util").draggable(handle, handle)
end

function M.minimize()
	if gui and gui.Parent then
		gui:Destroy()
		gui = nil
	end
	Modules.get("scanner").hide()
	showHandle()
end

function M.restore()
	if handle then
		handle.Parent = nil
		handle = nil
	end
	M.build()
end

function M.refresh()
	if not gui or not gui.Parent then
		return
	end
	for key, p in pairs(pills) do
		p.BackgroundColor3 = state.flags[key] and C.on or C.off
		p.Text = state.flags[key] and "ON" or "OFF"
	end
	labels.level.Text = "Level: " .. tostring(state.training.level)
	labels.xp.Text = "XP: " .. tostring(state.training.xp)
	bars.xp.Size = UDim2.new(math.clamp(state.training.progress or 0, 0, 1), 0, 1, 0)
	local h = state.damageHistory
	local avg
	if #h > 0 then
		local sum = 0
		for i = math.max(1, #h - 9), #h do
			sum = sum + h[i]
		end
		avg = string.format("%.1f", sum / math.min(#h, 10))
	end
	labels.dmg.Text = "Damage: " .. (avg or "--")
	labels.hp.Text = "Battle HP: " .. tostring(state.battle.hpMine or "--") .. " / " .. tostring(state.battle.hpEnemy or "--")
	labels.eggs.Text = "Golden: " .. state.eggs.golden .. "   Total: " .. state.eggs.total
	labels.eggFail.Text = "Failed claims: " .. state.eggs.failed
	labels.wl.Text = "W: " .. state.battle.wins .. "  L: " .. state.battle.losses
	labels.last.Text = "Last: " .. tostring(state.battle.lastResult or "--")
	labels.ack.Text = string.format("Remotes: sent %d conf %d rej %d", remotes.sent, remotes.confirmed, remotes.rejected)
	local cs = cfg.status()
	if cs.remotesFilled > 0 then
		labels.cfg.Text = string.format("Config: remotes %d/%d getters %d/%d", cs.remotesFilled, cs.remotesTotal, cs.gettersFilled, cs.gettersTotal)
		labels.cfg.TextColor3 = C.on
	else
		labels.cfg.Text = "Config: KOSONG - fitur idle, isi via deteksi"
		labels.cfg.TextColor3 = C.gold
	end
	labels.log.Text = state.logLines[#state.logLines] or ""
	labels.capCount.Text = "Captured: " .. #observer.captures
	local capLast = observer.captures[#observer.captures]
	if capLast then
		labels.capLast.Text = "Last: " .. capLast.name .. " " .. table.concat(capLast.args, ", ")
	else
		labels.capLast.Text = "Last: -- (klik tombol di game)"
	end
	refreshReader()
end

function M.run()
	task.spawn(function()
		local sess = _G["__HANSZ_SESSION__"]
		while true do
			if _G["__HANSZ_SESSION__"] ~= sess then
				break
			end
			task.wait(0.5)
			if gui and gui.Parent then
				local ok, e = pcall(M.refresh)
				if not ok then
					print("[HANSZ] ui.refresh ERROR: " .. tostring(e))
				end
			end
		end
	end)
end
Modules.registry("ui", M)
return M
