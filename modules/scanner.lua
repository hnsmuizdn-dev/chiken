local Modules = ...
local M = { rows = {} }

local C = {
	bg = Color3.fromRGB(15, 17, 22),
	card = Color3.fromRGB(31, 36, 46),
	line = Color3.fromRGB(45, 51, 63),
	gold = Color3.fromRGB(255, 200, 87),
	text = Color3.fromRGB(228, 233, 240),
	dim = Color3.fromRGB(128, 138, 152),
	off = Color3.fromRGB(70, 78, 90),
	on = Color3.fromRGB(96, 205, 135),
}

local window
local scroll
local filterBox
local refreshBtn
local scanning = false

local function mk(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

function M.scan()
	local out = {}
	local function add(cat, txt)
		table.insert(out, { cat = cat, text = txt })
	end
	local n = 0
	for _, inst in ipairs(game:GetDescendants()) do
		if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") then
			add("REMOTE", inst:GetFullName() .. " (" .. inst.ClassName .. ")")
			n = n + 1
			if n >= 200 then
				break
			end
		end
	end
	local a = 0
	for _, inst in ipairs(game:GetDescendants()) do
		local keys = inst:GetAttributes()
		if #keys > 0 then
			local vals = {}
			for _, k in ipairs(keys) do
				table.insert(vals, k .. "=" .. tostring(inst:GetAttribute(k)))
			end
			add("ATTR", inst:GetFullName() .. " | " .. table.concat(vals, ", "))
			a = a + 1
			if a >= 150 then
				break
			end
		end
	end
	local player = game.Players.LocalPlayer
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		for _, c in ipairs(ls:GetChildren()) do
			add("STAT", c.Name .. " = " .. c.Value)
		end
	end
	local m = 0
	for _, c in ipairs(game.Workspace:GetChildren()) do
		add("MODEL", c:GetFullName() .. " (" .. c.ClassName .. ")")
		m = m + 1
		if m >= 60 then
			break
		end
	end
	return out
end

local function applyFilter()
	local q = (filterBox.Text or ""):lower()
	for _, child in ipairs(scroll:GetChildren()) do
		if child:IsA("TextLabel") then
			child.Visible = q == "" or string.find(child.Text:lower(), q, true) ~= nil
		end
	end
end

function M.render()
	for _, child in ipairs(scroll:GetChildren()) do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	for i, entry in ipairs(M.rows) do
		mk("TextLabel", {
			Name = "ROW_" .. i,
			Size = UDim2.new(1, -12, 0, 15),
			BackgroundTransparency = 1,
			Font = Enum.Font.Code,
			TextSize = 11,
			TextColor3 = C.text,
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "[" .. entry.cat .. "] " .. entry.text,
		}, scroll)
	end
end

function M.refresh()
	if scanning or not refreshBtn then
		return
	end
	scanning = true
	refreshBtn.Text = "SCANNING..."
	task.spawn(function()
		local ok, err = pcall(function()
			M.rows = M.scan()
		end)
		if ok then
			M.render()
			refreshBtn.Text = "REFRESH (" .. #M.rows .. ")"
		else
			refreshBtn.Text = "ERROR: " .. tostring(err)
		end
		scanning = false
	end)
end

function M.export()
	print("========== [HANSZ SCAN] " .. #M.rows .. " entries ==========")
	for _, r in ipairs(M.rows) do
		print("[SCAN] " .. r.cat .. " | " .. r.text)
	end
	print("========== send this to HANSZ developer ==========")
end

function M.hide()
	if window and window.Parent then
		window:Destroy()
		window = nil
		scroll = nil
		filterBox = nil
		refreshBtn = nil
	end
end

function M.toggle()
	if window and window.Parent then
		M.hide()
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
	local guiRoot = mk("ScreenGui", {
		Name = "HANSZScanGui",
		ResetOnSpawn = false,
		DisplayOrder = 101,
	}, parent)
	window = mk("Frame", {
		Name = "ScanWindow",
		Size = UDim2.fromOffset(520, 430),
		Position = UDim2.new(0.5, 290, 0.5, -215),
		BackgroundColor3 = C.bg,
	}, guiRoot)
	mk("UICorner", { CornerRadius = UDim.new(0, 10) }, window)
	mk("UIStroke", { Color = C.line, Thickness = 1 }, window)

	mk("TextLabel", {
		Size = UDim2.new(0.6, 0, 0, 30),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = C.gold,
		Text = "HANSZ SYSTEM SCAN",
		TextXAlignment = Enum.TextXAlignment.Left,
	}, window):SetAttribute("hansz", true)

	local close = mk("TextButton", {
		Size = UDim2.fromOffset(26, 24),
		Position = UDim2.new(1, -32, 0, 3),
		Text = "X",
		BackgroundColor3 = C.card,
		TextColor3 = C.text,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		AutoButtonColor = false,
	}, window)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, close)
	close.MouseButton1Click:Connect(function()
		M.hide()
	end)

	local titlebar = mk("Frame", {
		Size = UDim2.new(0.6, -60, 0, 26),
		Position = UDim2.new(0, 6, 0, 3),
		BackgroundTransparency = 1,
	}, window)
	Modules.get("util").draggable(window, titlebar)

	filterBox = mk("TextBox", {
		Size = UDim2.new(0.6, -16, 0, 24),
		Position = UDim2.new(0, 8, 0, 36),
		BackgroundColor3 = C.card,
		TextColor3 = C.text,
		PlaceholderText = "filter: remote / attr / stat / model / nama...",
		Font = Enum.Font.Code,
		TextSize = 11,
		ClearTextOnFocus = false,
	}, window)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, filterBox)
	filterBox.FocusLost:Connect(applyFilter)
	filterBox:GetPropertyChangedSignal("Text"):Connect(applyFilter)

	refreshBtn = mk("TextButton", {
		Size = UDim2.new(0.2, -12, 0, 24),
		Position = UDim2.new(0.62, 0, 0, 36),
		Text = "REFRESH",
		BackgroundColor3 = C.on,
		TextColor3 = Color3.fromRGB(10, 20, 14),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		AutoButtonColor = false,
	}, window)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, refreshBtn)
	refreshBtn.MouseButton1Click:Connect(M.refresh)

	local exportBtn = mk("TextButton", {
		Size = UDim2.new(0.18, -12, 0, 24),
		Position = UDim2.new(0.82, 0, 0, 36),
		Text = "EXPORT",
		BackgroundColor3 = C.gold,
		TextColor3 = Color3.fromRGB(20, 18, 10),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		AutoButtonColor = false,
	}, window)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, exportBtn)
	exportBtn.MouseButton1Click:Connect(M.export)

	local scrollFrame = mk("ScrollingFrame", {
		Size = UDim2.new(1, -16, 1, -76),
		Position = UDim2.new(0, 8, 0, 66),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(504, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = C.dim,
	}, window)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, scrollFrame)
	scroll = mk("Frame", {
		Size = UDim2.new(1, -8, 0, 0),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
	}, scrollFrame)
	local list = mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
	local pad = mk("UIPadding", {
		PaddingTop = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 6),
	}, scroll)
	M.refresh()
end
Modules.registry("scanner", M)
return M
