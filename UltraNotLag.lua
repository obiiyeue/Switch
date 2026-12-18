--[[
	ULTRA NOTLAG - Blox Fruits
	Client-side performance optimizer + Pill HUD (FPS / ON-OFF).

	Phím tắt : RightControl (hoặc bấm vào viên thuốc) để bật/tắt.
	Nguyên tắc: KHÔNG đụng vào Map (texture, cây, đảo, công trình), KHÔNG xóa nước,
	            KHÔNG can thiệp gameplay/hitbox. Chỉ giảm hiệu ứng tốn tài nguyên.
	Khi tắt   : khôi phục toàn bộ giá trị mà script đã đổi.
]]

----------------------------------------------------------------------
-- 0. Chạy lại script = dọn bản cũ trước, không bị trùng
----------------------------------------------------------------------
local env = (getgenv and getgenv()) or _G
if type(env.UltraNotLag) == "table" and type(env.UltraNotLag.Destroy) == "function" then
	pcall(env.UltraNotLag.Destroy)
end

if not game:IsLoaded() then
	game.Loaded:Wait()
end

----------------------------------------------------------------------
-- 1. Cấu hình
----------------------------------------------------------------------
local Config = {
	StartEnabled          = true,
	ToggleKey             = Enum.KeyCode.RightControl,
	MapName               = "Map",   -- thư mục Map trong Workspace: được BẢO VỆ tuyệt đối
	BrightnessScale       = 0.9,     -- giảm nhẹ độ sáng Lighting
	FogEnd                = 9e9,     -- đẩy sương mù ra vô cực
	WaterReflectanceScale = 0.25,    -- giảm phản chiếu mặt nước (không xóa nước)
	FrameBudget           = 0.0015,  -- giây xử lý hiệu ứng tối đa mỗi frame
	Accent                = Color3.fromRGB(0, 255, 140),
	Debug                 = false,
}

----------------------------------------------------------------------
-- 2. Services
----------------------------------------------------------------------
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local Lighting         = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local Workspace        = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
local Terrain     = Workspace:FindFirstChildOfClass("Terrain")

local function debugWarn(...)
	if Config.Debug then
		warn("[UltraNotLag]", ...)
	end
end

----------------------------------------------------------------------
-- 3. Trạng thái
----------------------------------------------------------------------
local State = { Enabled = false, Generation = 0 }

local records     = {}                                 -- thuộc tính "được quản lý" (Lighting, Terrain...)
local saved       = setmetatable({}, { __mode = "k" }) -- giá trị gốc của hiệu ứng (weak: không giữ rác)
local enabledConn = {}                                 -- kết nối chỉ sống khi đang ON
local permConn    = {}                                 -- kết nối sống suốt đời script
local queue, qHead, qTail = {}, 0, 0

local Hud = {}

local function disconnectAll(list)
	for i = #list, 1, -1 do
		pcall(function() list[i]:Disconnect() end)
		list[i] = nil
	end
end

----------------------------------------------------------------------
-- 4. Thuộc tính được quản lý (tự áp lại nếu game ghi đè, giữ giá trị gốc để khôi phục)
----------------------------------------------------------------------
local function manage(inst, prop, transform)
	local ok, orig = pcall(function() return inst[prop] end)
	if not ok then return end

	local rec = { inst = inst, prop = prop, orig = orig }

	local function apply()
		pcall(function() inst[prop] = transform(rec.orig) end)
	end

	rec.conn = inst:GetPropertyChangedSignal(prop):Connect(function()
		local okRead, cur = pcall(function() return inst[prop] end)
		if not okRead then return end
		-- Nếu giá trị hiện tại chính là giá trị do ta đặt -> bỏ qua (tránh vòng lặp)
		if cur == transform(rec.orig) then return end
		-- Ngược lại là game đổi giá trị mới -> ghi nhớ làm "gốc" rồi áp lại
		rec.orig = cur
		apply()
	end)

	apply()
	records[#records + 1] = rec
end

----------------------------------------------------------------------
-- 5. Môi trường: ánh sáng, bóng, sương mù, hậu kỳ, nước
----------------------------------------------------------------------
local PostEffects = {
	BloomEffect = true, BlurEffect = true, SunRaysEffect = true, DepthOfFieldEffect = true,
}

local function handleVisualChild(child)
	local cn = child.ClassName
	if PostEffects[cn] then
		manage(child, "Enabled", function() return false end)
	elseif cn == "Atmosphere" then
		manage(child, "Density", function() return 0 end)
		manage(child, "Haze", function() return 0 end)
	end
end

local function watchContainer(container)
	for _, child in ipairs(container:GetChildren()) do
		pcall(handleVisualChild, child)
	end
	enabledConn[#enabledConn + 1] = container.ChildAdded:Connect(function(child)
		pcall(handleVisualChild, child)
	end)
end

local function applyEnvironment()
	-- Bóng & ánh sáng
	manage(Lighting, "GlobalShadows", function() return false end)
	manage(Lighting, "Brightness", function(v) return v * Config.BrightnessScale end)
	-- Sương mù
	manage(Lighting, "FogEnd", function() return Config.FogEnd end)
	manage(Lighting, "FogStart", function() return 0 end)
	-- Nước: chỉ giảm sóng + phản chiếu. Màu / độ trong suốt giữ nguyên.
	if Terrain then
		manage(Terrain, "WaterWaveSize", function() return 0 end)
		manage(Terrain, "WaterWaveSpeed", function() return 0 end)
		manage(Terrain, "WaterReflectance", function(v) return v * Config.WaterReflectanceScale end)
	end
	-- Hậu kỳ nặng + Atmosphere
	watchContainer(Lighting)
	local cam = Workspace.CurrentCamera
	if cam then watchContainer(cam) end
end

----------------------------------------------------------------------
-- 6. Hiệu ứng skill: 3 mức theo chủ sở hữu
--    own    = của mình  -> giảm nhẹ (vẫn thấy rõ skill của mình)
--    world  = hiệu ứng thế giới / NPC / quái -> giảm vừa (vẫn thấy vùng đánh)
--    others = người chơi khác -> giảm mạnh
--    Map luôn bị bỏ qua.
----------------------------------------------------------------------
local function classify(inst)
	local node, top = inst.Parent, nil
	while node and node ~= Workspace do
		if node:IsA("Model") then
			local plr = Players:GetPlayerFromCharacter(node)
			if plr then
				return (plr == LocalPlayer) and "own" or "others"
			end
		end
		top = node
		node = node.Parent
	end
	if node ~= Workspace then return nil end            -- không nằm trong Workspace
	if top and top.Name == Config.MapName then return nil end -- BẢO VỆ MAP
	return "world"
end

local function put(inst, store, prop, value)
	if store[prop] == nil then
		store[prop] = inst[prop]
	end
	inst[prop] = value
end

local function scaleRange(r, s)
	return NumberRange.new(r.Min * s, r.Max * s)
end

local function othersOnlyDisable(inst, tier, store)
	if tier == "others" then put(inst, store, "Enabled", false) end
end

local function lightHandler(inst, tier, store)
	put(inst, store, "Shadows", false)
	if tier == "others" then put(inst, store, "Enabled", false) end
end

local HANDLERS = {
	ParticleEmitter = function(inst, tier, store)
		if tier == "others" then
			put(inst, store, "Rate", 0)
			put(inst, store, "Lifetime", scaleRange(inst.Lifetime, 0.2))
			put(inst, store, "Enabled", false)
		else
			local mild = (tier == "own")
			put(inst, store, "Rate", inst.Rate * (mild and 0.6 or 0.35))
			put(inst, store, "Lifetime", scaleRange(inst.Lifetime, mild and 0.8 or 0.6))
		end
	end,
	Trail = function(inst, tier, store)
		if tier == "others" then
			put(inst, store, "Enabled", false)
		else
			put(inst, store, "Lifetime", inst.Lifetime * (tier == "own" and 0.8 or 0.6))
		end
	end,
	Explosion = function(inst, tier, store)
		if tier == "others" then put(inst, store, "Visible", false) end
	end,
	Beam       = othersOnlyDisable,
	Smoke      = othersOnlyDisable,
	Fire       = othersOnlyDisable,
	Sparkles   = othersOnlyDisable,
	PointLight = lightHandler,
	SpotLight  = lightHandler,
	SurfaceLight = lightHandler,
}

local function processEffect(inst)
	if saved[inst] or not inst.Parent then return end
	local handler = HANDLERS[inst.ClassName]
	if not handler then return end
	local tier = classify(inst)
	if not tier then return end

	local store = {}
	local ok, err = pcall(handler, inst, tier, store)
	if not ok then debugWarn("handler error:", err) end
	if next(store) ~= nil then saved[inst] = store end
end

local function enqueue(inst)
	qTail += 1
	queue[qTail] = inst
end

-- Xử lý hàng đợi theo ngân sách thời gian mỗi frame -> không bao giờ gây khựng khi nổ skill đông người
local function drainQueue()
	local t0 = os.clock()
	while qHead < qTail and (os.clock() - t0) < Config.FrameBudget do
		qHead += 1
		local inst = queue[qHead]
		queue[qHead] = nil
		if inst then
			local ok, err = pcall(processEffect, inst)
			if not ok then debugWarn(err) end
		end
	end
	if qHead >= qTail then
		qHead, qTail = 0, 0
	end
end

local function initialScan(gen)
	local ok, list = pcall(Workspace.GetDescendants, Workspace)
	if not ok then return end
	for i, inst in ipairs(list) do
		if gen ~= State.Generation then return end -- bị tắt giữa chừng
		if HANDLERS[inst.ClassName] then enqueue(inst) end
		if i % 1500 == 0 then task.wait() end       -- nhường frame
	end
end

----------------------------------------------------------------------
-- 7. Bật / tắt / khôi phục
----------------------------------------------------------------------
local function restoreAll()
	for i = #records, 1, -1 do
		local rec = records[i]
		if rec.conn then pcall(function() rec.conn:Disconnect() end) end
		pcall(function() rec.inst[rec.prop] = rec.orig end)
	end
	records = {}

	for inst, props in pairs(saved) do
		for prop, value in pairs(props) do
			pcall(function() inst[prop] = value end)
		end
	end
	saved = setmetatable({}, { __mode = "k" })

	queue, qHead, qTail = {}, 0, 0
end

local function enable()
	if State.Enabled then return end
	State.Enabled = true
	State.Generation += 1
	local gen = State.Generation

	local ok, err = pcall(applyEnvironment)
	if not ok then debugWarn("environment error:", err) end

	enabledConn[#enabledConn + 1] = Workspace.DescendantAdded:Connect(function(inst)
		if HANDLERS[inst.ClassName] then enqueue(inst) end
	end)
	enabledConn[#enabledConn + 1] = RunService.Heartbeat:Connect(function()
		if qHead < qTail then
			local okDrain, errDrain = pcall(drainQueue)
			if not okDrain then debugWarn(errDrain) end
		end
	end)

	task.spawn(initialScan, gen)
	Hud.refresh()
end

local function disable()
	if not State.Enabled then return end
	State.Enabled = false
	State.Generation += 1
	disconnectAll(enabledConn)
	restoreAll()
	Hud.refresh()
end

local function toggle()
	if State.Enabled then disable() else enable() end
end

----------------------------------------------------------------------
-- 8. Pill HUD (giữa-trên màn hình)
----------------------------------------------------------------------
local function resolveGuiParent()
	if typeof(gethui) == "function" then
		local ok, res = pcall(gethui)
		if ok and res then return res end
	end
	local ok, core = pcall(function() return game:GetService("CoreGui") end)
	if ok and core then return core end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function newLabel(parent, width, order)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromOffset(width, 28)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 13
	l.TextColor3 = Color3.new(1, 1, 1)
	l.RichText = true
	l.LayoutOrder = order
	l.Parent = parent
	return l
end

local function round(inst)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = inst
end

local currentFps, lastKey = 0, ""

local function buildHud()
	local gui = Instance.new("ScreenGui")
	gui.Name = "UltraNotLagHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 999
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local pill = Instance.new("TextButton")
	pill.Name = "Pill"
	pill.Text = ""
	pill.AutoButtonColor = false
	pill.AnchorPoint = Vector2.new(0.5, 0)
	pill.Position = UDim2.new(0.5, 0, 0, 6)
	pill.Size = UDim2.fromOffset(140, 28)
	pill.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
	pill.BackgroundTransparency = 0.08
	pill.BorderSizePixel = 0
	pill.Parent = gui
	round(pill)

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1
	stroke.Transparency = 0.4
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = pill

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 8)
	layout.Parent = pill

	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(8, 8)
	dot.BorderSizePixel = 0
	dot.LayoutOrder = 1
	dot.Parent = pill
	round(dot)

	local fpsLabel = newLabel(pill, 62, 2)

	local divider = Instance.new("Frame")
	divider.Size = UDim2.fromOffset(1, 14)
	divider.BorderSizePixel = 0
	divider.BackgroundColor3 = Color3.fromRGB(70, 70, 80)
	divider.LayoutOrder = 3
	divider.Parent = pill

	local stateLabel = newLabel(pill, 30, 4)

	local parent = resolveGuiParent()
	pcall(function() gui.Parent = parent end)
	if not gui.Parent then
		gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	end

	pill.Activated:Connect(toggle)

	Hud.gui, Hud.stroke, Hud.dot, Hud.fpsLabel, Hud.stateLabel = gui, stroke, dot, fpsLabel, stateLabel
end

function Hud.refresh()
	if not Hud.gui then return end
	local on = State.Enabled
	local hex = "#FF4D4D"
	if currentFps >= 50 then hex = "#00FF8C" elseif currentFps >= 30 then hex = "#FFC83C" end

	local key = hex .. tostring(currentFps) .. tostring(on)
	if key == lastKey then return end
	lastKey = key

	Hud.fpsLabel.Text = string.format('FPS <font color="%s">%d</font>', hex, currentFps)
	Hud.stateLabel.Text = on and "ON" or "OFF"
	Hud.stateLabel.TextColor3 = on and Config.Accent or Color3.fromRGB(140, 140, 150)
	Hud.dot.BackgroundColor3 = on and Config.Accent or Color3.fromRGB(90, 90, 100)
	Hud.stroke.Color = on and Config.Accent or Color3.fromRGB(80, 80, 90)
end

----------------------------------------------------------------------
-- 9. Khởi động
----------------------------------------------------------------------
local okHud, errHud = pcall(buildHud)
if not okHud then debugWarn("HUD error:", errHud) end

do -- đo FPS: chỉ cộng dồn, cập nhật chữ mỗi 0.5 giây
	local frames, acc = 0, 0
	permConn[#permConn + 1] = RunService.Heartbeat:Connect(function(dt)
		frames += 1
		acc += dt
		if acc >= 0.5 then
			currentFps = math.floor(frames / acc + 0.5)
			frames, acc = 0, 0
			pcall(Hud.refresh)
		end
	end)
end

permConn[#permConn + 1] = UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Config.ToggleKey then
		toggle()
	end
end)

env.UltraNotLag = {
	Enable  = enable,
	Disable = disable,
	Toggle  = toggle,
	Destroy = function()
		disable()
		disconnectAll(permConn)
		if Hud.gui then pcall(function() Hud.gui:Destroy() end) end
		env.UltraNotLag = nil
	end,
}

Hud.refresh()
if Config.StartEnabled then
	enable()
end
