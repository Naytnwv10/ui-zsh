--[[
	Zenith UI Library  v1.3.0
	UI library สำหรับ Roblox (เขียนด้วย Luau) | คู่มือเต็มอยู่ใน README.md

	local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_NAME/ZenithUI/main/ZenithUI.lua"))()
	local Window  = Library:CreateWindow{Title = "ZS", Brand = "My Hub"}
	local Tab     = Window:AddTab("Farm", "zap")
	local Group   = Tab.Left:Group("Auto Farm", "zap")
	Group:Toggle{Name = "Auto Start", Flag = "AutoStart", Callback = function(v) print(v) end}

	ไอคอน: Lucide (สไปรต์ชีตจาก latte-soft/lucide-roblox) | License: MIT
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")

local Library = {Version = "1.3.0"}

----------------------------------------------------------------
-- SHARED: THEMES / ICONS / HELPERS (ใช้ร่วมกันทุกหน้าต่าง)
----------------------------------------------------------------
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

local THEMES = {
	Zenith = {
		win = rgb(10, 10, 11), winA = rgb(46, 46, 50), winB = rgb(4, 4, 5),
		top = rgb(18, 18, 20), card = rgb(22, 22, 25), cardLine = rgb(58, 58, 63),
		topLine = rgb(52, 52, 57), footLine = rgb(38, 38, 42), tabOn = rgb(42, 42, 47), tabLine = rgb(222, 222, 226),
		text = rgb(250, 250, 250), sub = rgb(176, 176, 181), mute = rgb(128, 128, 134),
		accent = rgb(238, 238, 240), glow = rgb(205, 205, 210), border = rgb(72, 72, 78),
		btn = rgb(30, 30, 34), btnLine = rgb(64, 64, 70), btnHover = rgb(42, 42, 47), btnHoverLine = rgb(150, 150, 156), off = rgb(58, 58, 64),
		knobOn = rgb(14, 14, 16),
		logoA = rgb(120, 120, 126), logoB = rgb(30, 30, 34), coverA = rgb(84, 84, 90), coverB = rgb(8, 8, 9),
	},
	Winter = {
		win = rgb(12, 22, 38), winA = rgb(20, 38, 64), winB = rgb(9, 18, 34),
		top = rgb(18, 34, 58), card = rgb(24, 42, 68), cardLine = rgb(78, 114, 156),
		topLine = rgb(92, 130, 174), footLine = rgb(48, 72, 106), tabOn = rgb(38, 64, 102), tabLine = rgb(218, 238, 254),
		text = rgb(246, 251, 255), sub = rgb(178, 202, 230), mute = rgb(132, 158, 188),
		accent = rgb(120, 200, 250), glow = rgb(140, 210, 252), border = rgb(104, 146, 190),
		btn = rgb(34, 56, 90), btnLine = rgb(78, 114, 156), btnHover = rgb(42, 68, 106), btnHoverLine = rgb(144, 194, 238), off = rgb(56, 80, 116),
		knobOn = rgb(255, 255, 255), logoA = rgb(160, 198, 230), logoB = rgb(44, 70, 104), coverA = rgb(44, 68, 104), coverB = rgb(13, 22, 38),
	},
}
local THEME_META = {Zenith = {"star", "Black & white"}, Winter = {"snowflake", "Clean frost"}}
local THEME_ORDER = {"Zenith", "Winter"}

-- เพิ่มธีมของคุณเอง: ใส่เฉพาะสีที่อยากเปลี่ยน ที่เหลือจะยืมจากธีม Zenith
function Library.AddTheme(name, palette, meta)
	local full = {}
	for k, v in pairs(THEMES.Zenith) do full[k] = v end
	for k, v in pairs(palette or {}) do full[k] = v end
	if not THEMES[name] then table.insert(THEME_ORDER, name) end
	THEMES[name] = full
	THEME_META[name] = meta or {"star", "Custom theme"}
end

-- Lucide (48px sheets) : {assetId, x, y}   เพิ่มเอง: Library.Icons["name"] = {id, x, y}
local LUCIDE = {
	["home"] = {16898613509, 820, 147}, ["users"] = {16898613869, 967, 98}, ["eye"] = {16898613353, 771, 563},
	["bot"] = {16898612819, 869, 98}, ["sparkles"] = {16898613777, 918, 49}, ["swords"] = {16898613777, 967, 759},
	["settings"] = {16898613777, 771, 257}, ["search"] = {16898613699, 918, 857}, ["gamepad-2"] = {16898613353, 710, 967},
	["chevron-left"] = {16898612819, 404, 967}, ["chevron-right"] = {16898612819, 869, 759},
	["chevron-down"] = {16898612819, 196, 918}, ["chevron-up"] = {16898612819, 710, 918},
	["play"] = {16898613699, 918, 257}, ["zap"] = {16898613869, 918, 906}, ["rotate-ccw"] = {16898613699, 967, 355},
	["sliders-horizontal"] = {16898613777, 820, 355}, ["crosshair"] = {16898613044, 453, 869}, ["shield"] = {16898613777, 869, 0},
	["refresh-cw"] = {16898613699, 404, 869}, ["mouse-pointer-click"] = {16898613613, 771, 710}, ["power"] = {16898613699, 820, 147},
	["target"] = {16898613869, 514, 771}, ["snowflake"] = {16898613777, 771, 661}, ["palette"] = {16898613613, 453, 918},
	["keyboard"] = {16898613509, 453, 820}, ["check"] = {16898612819, 710, 869}, ["x"] = {16898613869, 869, 906},
	["bell"] = {16898612819, 820, 257}, ["info"] = {16898613509, 612, 869}, ["type"] = {16898613869, 967, 257},
	["star"] = {16898613777, 967, 147}, ["circle-help"] = {16898613044, 820, 257}, ["lightbulb"] = {16898613509, 918, 196},
	["list"] = {16898613509, 869, 808}, ["book-open"] = {16898612819, 820, 355},
}
Library.Themes = THEMES
Library.Icons = LUCIDE

-- โค้ดแชร์ค่าตั้ง: "ZUI1:" + base64(JSON)
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64IDX = {}
for i = 1, 64 do B64IDX[B64:sub(i, i)] = i - 1 end
local function b64encode(data)
	local out = {}
	for i = 1, #data, 3 do
		local a, b, c = string.byte(data, i, i + 2)
		local n = a * 65536 + (b or 0) * 256 + (c or 0)
		local c1 = bit32.rshift(n, 18) % 64
		local c2 = bit32.rshift(n, 12) % 64
		local c3 = bit32.rshift(n, 6) % 64
		local c4 = n % 64
		out[#out + 1] = B64:sub(c1 + 1, c1 + 1) .. B64:sub(c2 + 1, c2 + 1) .. (b and B64:sub(c3 + 1, c3 + 1) or "=") .. (c and B64:sub(c4 + 1, c4 + 1) or "=")
	end
	return table.concat(out)
end
local function b64decode(str)
	str = (str:gsub("[^%w%+/=]", ""))
	local out = {}
	for i = 1, #str, 4 do
		local c1, c2, c3, c4 = str:sub(i, i), str:sub(i + 1, i + 1), str:sub(i + 2, i + 2), str:sub(i + 3, i + 3)
		local n = (B64IDX[c1] or 0) * 262144 + (B64IDX[c2] or 0) * 4096 + (B64IDX[c3] or 0) * 64 + (B64IDX[c4] or 0)
		out[#out + 1] = string.char(bit32.rshift(n, 16) % 256)
		if c3 ~= "=" and c3 ~= "" then out[#out + 1] = string.char(bit32.rshift(n, 8) % 256) end
		if c4 ~= "=" and c4 ~= "" then out[#out + 1] = string.char(n % 256) end
	end
	return table.concat(out)
end
function Library.Encode(tbl)
	return "ZUI1:" .. b64encode(HttpService:JSONEncode(tbl))
end
function Library.Decode(code)
	code = tostring(code or "")
	code = (code:gsub("^%s+", ""))
	code = (code:gsub("%s+$", ""))
	if code:sub(1, 5) ~= "ZUI1:" then return nil, "โค้ดไม่ถูกต้อง (ต้องขึ้นต้นด้วย ZUI1:)" end
	local ok, data = pcall(function() return HttpService:JSONDecode(b64decode(code:sub(6))) end)
	if not ok or type(data) ~= "table" then return nil, "อ่านโค้ดไม่ได้ (โค้ดอาจไม่ครบหรือเสียหาย)" end
	return data
end
local function copyText(t)
	local fn = setclipboard or toclipboard or (syn and syn.write_clipboard)
	if fn then return (pcall(fn, t)) end
	return false
end

local L = {
	W = 660, H = 420, TOP = 46, NAV = 56, FOOT = 34, PAD = 18, GAP = 14,
	R_WIN = 14, R_CARD = 12, R_TAB = 11, R_COVER = 12,
}
local TOUCH = UIS.TouchEnabled
local ROW = TOUCH and 32 or 28
local W_ = Enum.FontWeight
local function sans(w) return Font.new("rbxasset://fonts/families/BuilderSans.json", w or W_.Medium) end
local function mono(w) return Font.new("rbxasset://fonts/families/RobotoMono.json", w or W_.Regular) end

local function tweenE(o, t, p, style, dir)
	TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), p):Play()
end
local function tween(o, t, p) tweenE(o, t, p) end
local function round(r) return (function()
	local c = Instance.new("UICorner")
	c.CornerRadius = r == "full" and UDim.new(0.5, 0) or UDim.new(0, r)
	return c
end)() end
local function measure(text, face, size)
	local ok, res = pcall(function()
		local p = Instance.new("GetTextBoundsParams")
		p.Text, p.Font, p.Size, p.Width = text, face, size, 10000
		return TextService:GetTextBoundsAsync(p).X
	end)
	return ok and res or (#text * size * 0.56)
end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
local function getParent()
	local ok, ui = pcall(function() return gethui and gethui() end)
	if ok and ui then return ui end
	ok, ui = pcall(function() return game:GetService("CoreGui") end)
	if ok and ui then return ui end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- แปลง asset id (Decal/Image) เป็น URL ที่ ImageLabel แสดงได้: เดาแบบ rbxassetid ก่อน แล้วลองแกะ Decal ผ่าน GetObjects
local imgCache = {}
local function resolveImage(id, cb)
	if id == nil or id == "" then return end
	local str = tostring(id)
	if str:find("rbxassetid://", 1, true) or str:find("rbxthumb", 1, true) or str:find("http", 1, true) then cb(str); return end
	local n = str:match("%d+")
	if not n then return end
	if imgCache[n] ~= nil then cb(imgCache[n] or ("rbxassetid://" .. n)); return end
	cb("rbxassetid://" .. n)
	task.spawn(function()
		local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. n) end)
		local url = false
		if ok and type(objs) == "table" and objs[1] then
			local o = objs[1]
			if o:IsA("Decal") or o:IsA("Texture") then url = o.Texture
			elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then url = o.Image end
			pcall(function() o:Destroy() end)
		end
		if type(url) ~= "string" or url == "" then url = false end
		imgCache[n] = url
		if url then pcall(cb, url) end
	end)
end
Library.ResolveImage = resolveImage

local LOOSE = {"Button", "ButtonRow", "Toggle", "Slider", "Dropdown", "Input", "Keybind", "ColorPicker", "InfoRow", "Hint", "ThemePicker", "Label", "Paragraph", "Section", "Divider", "FilePicker", "ConfigManager", "ConfigShare"}

----------------------------------------------------------------
-- CREATE WINDOW
----------------------------------------------------------------
function Library.CreateWindow(a, b)
	local user = (a == Library) and b or a
	local CFG = {
		Name = "Default",                         -- ชื่อภายใน (ใช้ตั้งชื่อ ScreenGui / โฟลเดอร์ config) ห้ามซ้ำกันถ้ามีหลายหน้าต่าง
		Title = "ZS", Brand = "Zenith UI", Logo = "",
		ToggleKey = Enum.KeyCode.RightShift,
		AutoScale = true, Scale = 1, Glass = 0.5,
		Theme = nil, SaveTheme = true,
		SelectedFmt = "%d selected",              -- ภาษาไทย: "เลือกไว้ %d อย่าง"
		ImageResolver = nil,                      -- function(name) -> "rbxassetid://..." | nil
		ConfigFolder = nil,                       -- ค่าเริ่มต้น "ZenithUI/&lt;Name&gt;"
		SettingsTab = "Settings",
		RowDividers = false,                      -- true = มีเส้นคั่นบางๆ ระหว่างแถวฟังก์ชัน (ค่าเริ่มต้นปิด)
		Loading = true,                           -- หน้าโหลดตอนเริ่มสคริปต์
		LoadingTime = 1.6,                        -- วินาที (ใช้เมื่อ LoadingManual = false)
		LoadingSteps = nil,                       -- {"Loading assets", "Building interface", ...}
		LoadingManual = false,                    -- true = ค้างหน้าโหลดจนเรียก Window:FinishLoading()
		ContentScale = 1,                         -- ขนาดเฉพาะ "ข้างในฟังก์ชัน" (กรอบหน้าต่างไม่ขยายตาม) 0.6 - 1.6
		Cover = "70378125898045",                 -- ปกค่าย: ใช้ในหน้าโหลด + แบนเนอร์หน้า Home ("" = ปิด)
		WinterBackground = "131166840821374",     -- ภาพพื้นหลังธีม Winter ("" = ปิด)
		FloatButton = nil,                        -- ปุ่มลอยเปิด/ปิดหน้าต่าง (nil = เปิดอัตโนมัติบนมือถือ)
		LoadingTips = nil,                        -- {"ทิป 1", "ทิป 2", ...} แสดงสลับบนหน้าโหลด
		PersistState = true,                      -- จำตำแหน่งหน้าต่าง / แท็บ / ขนาด / ค่าตั้ง
	}
	for k, v in pairs(user or {}) do CFG[k] = v end

	local THEME_FILE = "ZenithUI_" .. CFG.Name .. "_theme.txt"
	local GUI_NAME = "ZenithUI_" .. CFG.Name
	local STATE_FILE = "ZenithUI_" .. CFG.Name .. "_state.json"
	local State = {}
	if CFG.PersistState ~= false then
		pcall(function()
			if isfile and isfile(STATE_FILE) then
				local d = HttpService:JSONDecode(readfile(STATE_FILE))
				if type(d) == "table" then State = d end
			end
		end)
	end
	local function saveState()
		if CFG.PersistState == false then return end
		pcall(function() if writefile then writefile(STATE_FILE, HttpService:JSONEncode(State)) end end)
	end
	local savedTab = State.tab
	local contentScale = math.clamp(tonumber(State.contentScale) or tonumber(CFG.ContentScale) or 1, 0.6, 1.6)

	----------------------------------------------------------------
	-- PALETTE + THEMING
	----------------------------------------------------------------
	local Glass = math.clamp(CFG.Glass, 0, 0.85)
	local C = {}
	local ThemeName = "Zenith"
	local function derive()
		C.badgeBg = C.card:Lerp(C.accent, 0.13)
		C.badgeLine = C.card:Lerp(C.accent, 0.32)
		C.hoverText = C.sub:Lerp(C.text, 0.7)
		C.ok, C.warn, C.bad, C.dotGreen = rgb(52, 211, 153), rgb(251, 158, 11), rgb(241, 69, 67), rgb(26, 178, 129)
		C.winT = Glass
		C.topT = Glass * 0.9
		C.cardT = Glass * 0.8
		C.btnT = Glass * 0.75
	end
	local function loadPalette(name)
		ThemeName = name
		for k, v in pairs(THEMES[name]) do C[k] = v end
		derive()
	end
	do
		local saved
		if CFG.SaveTheme then
			pcall(function() if isfile and isfile(THEME_FILE) then saved = readfile(THEME_FILE) end end)
		end
		loadPalette(THEMES[CFG.Theme or ""] and CFG.Theme or (THEMES[saved or ""] and saved) or "Zenith")
	end

	local old = getParent():FindFirstChild(GUI_NAME)
	if old then old:Destroy() end

	local function set(inst, props, instant)
		if instant then for k, v in pairs(props) do inst[k] = v end else tween(inst, 0.25, props) end
	end
	local reg = {}
	local function themed(fn) table.insert(reg, fn); fn(true) end
	local function paint(inst, prop, key)
		themed(function(instant)
			if instant or not inst.Parent then inst[prop] = C[key] else tween(inst, 0.25, {[prop] = C[key]}) end
		end)
	end
	local PAINT = {Bg = "BackgroundColor3", Tx = "TextColor3", Ic = "ImageColor3", Co = "Color", Tr = "BackgroundTransparency"}
	local function new(class, props, kids)
		local o = Instance.new(class)
		local parent
		local paints = {}
		for k, v in pairs(props or {}) do
			if k == "Parent" then parent = v
			elseif PAINT[k] then paints[PAINT[k]] = v
			else o[k] = v end
		end
		for prop, key in pairs(paints) do paint(o, prop, key) end
		for _, c in ipairs(kids or {}) do c.Parent = o end
		if parent then o.Parent = parent end
		return o
	end
	local function stroke(col, th, tr)
		local p = {Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}
		if type(col) == "string" then p.Co = col else p.Color = col end
		return new("UIStroke", p)
	end
	local function T(p)
		local props = {
			BackgroundTransparency = 1, Text = p.t, FontFace = p.f or sans(), TextSize = p.s or 12,
			TextXAlignment = p.xa or Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
			Size = p.sz or UDim2.fromScale(1, 1), Position = p.pos or UDim2.new(), AnchorPoint = p.ap or Vector2.new(), Parent = p.p,
		}
		if type(p.c) == "string" then props.Tx = p.c elseif p.c then props.TextColor3 = p.c else props.Tx = "text" end
		return new("TextLabel", props)
	end
	local function icon(parent, name, size, color, pos)
		local d = LUCIDE[name] or LUCIDE["zap"]
		local props = {
			BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size), Position = pos or UDim2.new(),
			Image = "rbxassetid://" .. d[1], ImageRectSize = Vector2.new(48, 48), ImageRectOffset = Vector2.new(d[2], d[3]), Parent = parent,
		}
		if type(color) == "string" then props.Ic = color else props.ImageColor3 = color end
		return new("ImageLabel", props)
	end
	local function setIcon(img, name)
		local d = LUCIDE[name]
		if d then img.Image = "rbxassetid://" .. d[1]; img.ImageRectOffset = Vector2.new(d[2], d[3]) end
	end
	local function chevron(parent, xFromRight, open)
		local ic = icon(parent, "chevron-right", 12, "mute")
		ic.AnchorPoint = Vector2.new(0.5, 0.5)
		ic.Position = UDim2.new(1, -xFromRight, 0.5, 0)
		ic.Rotation = open and 90 or 0
		return ic
	end
	local function hoverStroke(obj, st, fromKey, toKey)
		obj.MouseEnter:Connect(function() tween(st, 0.15, {Color = C[toKey]}) end)
		obj.MouseLeave:Connect(function() tween(st, 0.15, {Color = C[fromKey]}) end)
	end

	----------------------------------------------------------------
	-- ROOT  (Root > Main[พื้นหลัง+ตัดขอบ] > Inner[ขนาดคงที่])
	----------------------------------------------------------------
	local Gui = new("ScreenGui", {Name = GUI_NAME, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true, DisplayOrder = 999})
	Gui.Parent = getParent()
	local conns = {}
	local function bind(sig, fn) local c = sig:Connect(fn); table.insert(conns, c); return c end
	Gui.Destroying:Connect(function() for _, c in ipairs(conns) do c:Disconnect() end end)

	local Root = new("Frame", {
		Name = "Root", Size = UDim2.fromOffset(L.W, L.H), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = Gui,
	})
	local Scale = new("UIScale", {Parent = Root})
	local function autoScale()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local maxS = TOUCH and 1.2 or 1
		return math.clamp(math.min(vp.X * 0.94 / L.W, vp.Y * 0.9 / L.H, maxS) * CFG.Scale, 0.5, 2)
	end
	Scale.Scale = CFG.AutoScale and autoScale() or CFG.Scale
	if CFG.AutoScale and workspace.CurrentCamera then
		bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
			if CFG.AutoScale then Scale.Scale = autoScale() end
		end)
	end
	local mirrors = {}
	local function mirrorScale(inst)
		local u = new("UIScale", {Scale = Scale.Scale, Parent = inst})
		table.insert(mirrors, u)
		return u
	end
	Scale:GetPropertyChangedSignal("Scale"):Connect(function() for _, u in ipairs(mirrors) do u.Scale = Scale.Scale end end)

	-- ขนาดเฉพาะข้างในฟังก์ชัน: ปรับ UIScale ของพื้นที่คอนเทนต์เท่านั้น กรอบหน้าต่าง/แท็บ/แถบบนไม่ขยายตาม
	local CSV = {v = contentScale}
	local function uiS() return Scale.Scale * CSV.v end
	local ScrollerList, contentHosts = {}, {}
	local uiLive = false
	local function lockScroll(lock)
		for _, sc in ipairs(ScrollerList) do if sc.Parent then sc.ScrollingEnabled = not lock end end
	end
	local function setContentScale(v, silent)
		v = math.clamp(math.floor((tonumber(v) or 1) * 100 + 0.5) / 100, 0.6, 1.6)
		CSV.v = v
		for _, fn in ipairs(contentHosts) do pcall(fn, v) end
		State.contentScale = v
		if not silent then saveState() end
	end

	local glowOn = true
	local glowRings = {}
	for i, tr in ipairs({0.84, 0.91, 0.96}) do
		local g = i * 3
		table.insert(glowRings, new("Frame", {
			Size = UDim2.new(1, g * 2, 1, g * 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1, Parent = Root,
		}, {round(L.R_WIN + g), stroke("glow", 1.5, tr)}))
	end
	local function ringsVisible(v) for _, g in ipairs(glowRings) do g.Visible = v and glowOn end end

	local Main = new("Frame", {
		Name = "Main", Size = UDim2.fromScale(1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1), Tr = "winT", BorderSizePixel = 0, ClipsDescendants = true, Parent = Root,
	}, {round(L.R_WIN)})
	do
		local wg = new("UIGradient", {Rotation = 90, Parent = Main})
		themed(function() wg.Color = ColorSequence.new(C.winA, C.winB) end)
	end
	----------------------------------------------------------------
	-- WINTER FX (สร้างพื้นหลังก่อน Inner และให้ ZIndex ต่ำกว่า Inner เสมอ)
	----------------------------------------------------------------
	local snowOn, decoOn, bgOn = true, true, true
	local BgHasImage = CFG.WinterBackground ~= nil and CFG.WinterBackground ~= ""
	local BgImage = new("ImageLabel", {
		Name = "WinterBg", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ImageTransparency = 1, Image = "",
		ScaleType = Enum.ScaleType.Crop, ZIndex = 0, Visible = false, BorderSizePixel = 0, Parent = Main,
	}, {round(L.R_WIN)})
	local BgShade = new("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(5, 12, 26), BackgroundTransparency = 0.3, BorderSizePixel = 0, ZIndex = 0, Visible = false, Parent = Main,
	}, {round(L.R_WIN), new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.62), NumberSequenceKeypoint.new(0.45, 0.34), NumberSequenceKeypoint.new(1, 0.12),
	})})})
	local Inner = new("Frame", {
		Name = "Inner", ZIndex = 2, Size = UDim2.fromOffset(L.W, L.H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1, Parent = Main,
	})
	if BgHasImage then
		resolveImage(CFG.WinterBackground, function(u) BgImage.Image = u; tween(BgImage, 0.5, {ImageTransparency = 0.08}) end)
	end
	-- ธีมขาวดำ: แสงนวลไล่จากมุมบนซ้าย
	local SheenLayer = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0, Visible = true, Parent = Inner})
	for i = 1, 6 do
		local d = 420 * (1 - (i - 1) * 0.14)
		new("Frame", {
			Size = UDim2.fromOffset(d, d), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(70, -10),
			BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.982, BorderSizePixel = 0, ZIndex = 0, Parent = SheenLayer,
		}, {round("full")})
	end
	new("Frame", {Size = UDim2.new(1, -80, 0, 1), Position = UDim2.fromOffset(40, L.TOP), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 1, Parent = SheenLayer},
		{new("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.7), NumberSequenceKeypoint.new(1, 1)})})})
	local AuroraLayer = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0, Visible = false, Parent = Inner})
	local SnowLayer = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0, Visible = false, Parent = Inner})
	local FrostLayer = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1, Visible = false, Parent = Inner})
	local function blob(cx, cy, r, col)
		for i = 1, 5 do
			local d = r * 2 * (1 - (i - 1) * 0.16)
			new("Frame", {
				Size = UDim2.fromOffset(d, d), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy),
				BackgroundColor3 = col, BackgroundTransparency = 0.96, BorderSizePixel = 0, ZIndex = 0, Parent = AuroraLayer,
			}, {round("full")})
		end
	end
	blob(210, 100, 140, rgb(80, 205, 240))
	blob(500, 330, 150, rgb(110, 140, 255))
	new("Frame", {Size = UDim2.new(1, 0, 0, 64), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = FrostLayer},
		{round(L.R_WIN), new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new(0.94, 1)})})
	new("Frame", {Size = UDim2.new(1, -60, 0, 1), Position = UDim2.fromOffset(30, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = FrostLayer},
		{new("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1)})})})
	local flakes = {}
	for i = 1, 30 do
		local near = i > 23
		local sz = near and 4 or math.random(2, 3)
		local f = new("Frame", {
			Size = UDim2.fromOffset(sz, sz), BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = near and 0.78 or 0.5 + math.random() * 0.25, BorderSizePixel = 0, Parent = SnowLayer,
		}, {round("full")})
		flakes[i] = {f = f, x = math.random(0, L.W), y = math.random(0, L.H), v = near and math.random(12, 20) or math.random(6, 12), ph = math.random() * 6, amp = math.random(4, 10)}
	end
	local function fxUpdate()
		local w = ThemeName == "Winter"
		SnowLayer.Visible = snowOn and w
		AuroraLayer.Visible = decoOn and w
		FrostLayer.Visible = decoOn and w
		SheenLayer.Visible = decoOn and ThemeName == "Zenith"
		BgImage.Visible = bgOn and w and BgHasImage
		BgShade.Visible = BgImage.Visible
	end
	bind(RunService.Heartbeat, function(dt)
		if not SnowLayer.Visible or not Root.Visible then return end
		local t = os.clock()
		for _, s in ipairs(flakes) do
			s.y += s.v * dt
			if s.y > L.H + 6 then s.y = -6; s.x = math.random(0, L.W) end
			s.f.Position = UDim2.fromOffset(s.x + math.sin(t * 0.8 + s.ph) * s.amp, s.y)
		end
	end)

	----------------------------------------------------------------
	-- TOP BAR
	----------------------------------------------------------------
	local Top = new("Frame", {Name = "Top", ZIndex = 5, Size = UDim2.new(1, 0, 0, L.TOP), Bg = "top", Tr = "topT", BorderSizePixel = 0, Active = true, Parent = Inner}, {round(L.R_WIN)})
	local TopFill = new("Frame", {Size = UDim2.new(1, 0, 0, L.R_WIN + 4), Position = UDim2.new(0, 0, 1, -(L.R_WIN + 4)), Bg = "top", Tr = "topT", BorderSizePixel = 0, Parent = Top})
	new("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), Bg = "topLine", BorderSizePixel = 0, ZIndex = 2, Parent = Top})

	local Logo = new("ImageLabel", {
		Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(L.PAD, 9), Bg = "tabOn",
		Image = CFG.Logo, ScaleType = Enum.ScaleType.Crop, BorderSizePixel = 0, Parent = Top,
	}, {round(8), stroke("btnLine", 1)})
	if CFG.Logo == "" then
		local lg = new("UIGradient", {Rotation = 45, Parent = Logo})
		themed(function() lg.Color = ColorSequence.new(C.logoA, C.logoB) end)
		T{p = Logo, t = string.sub(CFG.Title, 1, 1), f = mono(W_.Bold), s = 15, xa = Enum.TextXAlignment.Center}
	end
	T{p = Top, t = CFG.Title, f = mono(W_.Bold), s = 16, pos = UDim2.fromOffset(L.PAD + 38, 0), sz = UDim2.fromOffset(120, L.TOP)}

	-- ปุ่มควบคุมหน้าต่างแบบที่ 2 (เก็บในตารางเดียวเพื่อลดจำนวน local ใน CreateWindow)
	local TopBtns = {}
	local SearchBox
	do
		local sz = TOUCH and 32 or 28
		local step = sz + 4
		local function ctrlBtn(fromRight, iconName, hoverBg, hoverCol, isBar)
			local st = stroke(C.btnLine, 1, 1)
			local b = new("TextButton", {
				Size = UDim2.fromOffset(sz, sz), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -fromRight, 0.5, 0),
				BackgroundColor3 = hoverBg, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = Top,
			}, {round(8), st})
			local visual
			if isBar then
				visual = new("Frame", {
					Size = UDim2.fromOffset(12, 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
					Bg = "sub", BorderSizePixel = 0, Parent = b,
				}, {round("full")})
			else
				visual = icon(b, iconName, 15, "sub")
				visual.AnchorPoint = Vector2.new(0.5, 0.5)
				visual.Position = UDim2.fromScale(0.5, 0.5)
			end
			b.MouseEnter:Connect(function()
				tween(b, 0.12, {BackgroundTransparency = 0.2})
				tween(st, 0.12, {Color = hoverCol, Transparency = 0.45})
				if isBar then tween(visual, 0.12, {BackgroundColor3 = hoverCol})
				else tween(visual, 0.12, {ImageColor3 = hoverCol}) end
			end)
			b.MouseLeave:Connect(function()
				if b:GetAttribute("Armed") then return end
				tween(b, 0.12, {BackgroundTransparency = 1})
				tween(st, 0.12, {Transparency = 1})
				if isBar then tween(visual, 0.12, {BackgroundColor3 = C.sub})
				else tween(visual, 0.12, {ImageColor3 = C.sub}) end
			end)
			return b, visual, st
		end
		local rightBase = L.PAD + sz / 2
		TopBtns.red, TopBtns.redIco, TopBtns.redSt = ctrlBtn(rightBase, "x", rgb(56, 22, 26), rgb(252, 165, 165), false)
		TopBtns.amber = ctrlBtn(rightBase + step, nil, rgb(52, 38, 14), rgb(253, 224, 71), true)
		TopBtns.green, TopBtns.greenIco = ctrlBtn(rightBase + step * 2, "chevron-up", rgb(16, 46, 36), rgb(110, 231, 183), false)

		local divRight = L.PAD + step * 3 + 4
		new("Frame", {
			Size = UDim2.fromOffset(1, 16), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -divRight, 0.5, 0),
			Bg = "topLine", BorderSizePixel = 0, Parent = Top,
		})

		local function iconBtn(fromRight, name)
			local b = new("TextButton", {
				Size = UDim2.fromOffset(sz, sz), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -fromRight, 0.5, 0),
				BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = Top,
			}, {round(8)})
			local ic = icon(b, name, 16, "sub")
			ic.AnchorPoint = Vector2.new(0.5, 0.5)
			ic.Position = UDim2.fromScale(0.5, 0.5)
			b.MouseEnter:Connect(function() tween(b, 0.12, {BackgroundTransparency = 0.91}); tween(ic, 0.12, {ImageColor3 = C.text}) end)
			b.MouseLeave:Connect(function() tween(b, 0.12, {BackgroundTransparency = 1}); tween(ic, 0.12, {ImageColor3 = C.sub}) end)
			return b
		end
		local gearRight = divRight + 8 + sz / 2
		local searchRight = gearRight + step
		TopBtns.gear = iconBtn(gearRight, "settings")
		TopBtns.search = iconBtn(searchRight, "search")

		SearchBox = new("TextBox", {
			Size = UDim2.fromOffset(0, 26), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -(searchRight + sz / 2 + 8), 0.5, 0),
			Bg = "win", Tx = "text", Text = "", PlaceholderText = "Search...", ClearTextOnFocus = false,
			FontFace = sans(W_.Medium), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true,
			BorderSizePixel = 0, Visible = false, Parent = Top,
		}, {round(8), stroke("btnLine", 1), new("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})})
	end
	paint(SearchBox, "PlaceholderColor3", "mute")

	----------------------------------------------------------------
	-- FLOATING DOCK NAV (แบบที่ 3: ลอยกลางด้านล่าง + แบ่งหน้าอัตโนมัติเมื่อเกิน 5 แท็บ)
	----------------------------------------------------------------
	local Dock = {page = 1, size = 5}
	local NavHolder = new("Frame", {
		Name = "FloatingDock", ZIndex = 12,
		Size = UDim2.fromOffset(0, 50), AutomaticSize = Enum.AutomaticSize.X,
		AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12),
		Bg = "top", BackgroundTransparency = 0.14, BorderSizePixel = 0, Parent = Inner,
	}, {
		round(16), stroke("cardLine", 1, 0.45),
		new("UISizeConstraint", {MaxSize = Vector2.new(L.W - 24, 50)}),
		new("UIPadding", {PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7)}),
		new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}),
	})
	local NavScroll
	do
		local function dockArrow(order, icName)
			local b = new("TextButton", {
				LayoutOrder = order, Size = UDim2.fromOffset(26, 36),
				BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1,
				Text = "", AutoButtonColor = false, Visible = false, BorderSizePixel = 0, Parent = NavHolder,
			}, {round(9)})
			local ic = icon(b, icName, 14, "sub")
			ic.AnchorPoint = Vector2.new(0.5, 0.5)
			ic.Position = UDim2.fromScale(0.5, 0.5)
			b.MouseEnter:Connect(function() if b.Active then tween(b, 0.12, {BackgroundTransparency = 0.9}); tween(ic, 0.12, {ImageColor3 = C.text}) end end)
			b.MouseLeave:Connect(function() tween(b, 0.12, {BackgroundTransparency = 1}); tween(ic, 0.12, {ImageColor3 = b.Active and C.sub or C.mute}) end)
			return b, ic
		end
		Dock.prev, Dock.prevIco = dockArrow(1, "chevron-left")
		NavScroll = new("Frame", {
			LayoutOrder = 2, Size = UDim2.fromOffset(0, 50), AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1, BorderSizePixel = 0, Parent = NavHolder,
		}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}),
			new("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5)}),
		})
		Dock.lbl = new("TextLabel", {
			LayoutOrder = 3, Size = UDim2.fromOffset(28, 36), BackgroundTransparency = 1,
			Text = "1/1", FontFace = mono(W_.Medium), TextSize = 10, Tx = "mute",
			TextXAlignment = Enum.TextXAlignment.Center, Visible = false, Parent = NavHolder,
		})
		Dock.next, Dock.nextIco = dockArrow(4, "chevron-right")
		Dock.prev.MouseButton1Click:Connect(function()
			if Dock.page > 1 then Dock.page -= 1; if Dock.update then Dock.update() end end
		end)
		Dock.next.MouseButton1Click:Connect(function()
			if Dock.update then Dock.page += 1; Dock.update() end
		end)
	end

	local drag = {on = false, moved = false, sx = 0, sc = 0}
	local function navPress(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then
			drag.on, drag.moved, drag.sx, drag.sc = true, false, i.Position.X, 0
		end
	end
	bind(UIS.InputChanged, function(i)
		if i.UserInputType == Enum.UserInputType.MouseWheel then
			local m, p, s = UIS:GetMouseLocation(), NavHolder.AbsolutePosition, NavHolder.AbsoluteSize
			if m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y then
				if Dock.update then
					if i.Position.Z < 0 then Dock.page += 1
					elseif i.Position.Z > 0 then Dock.page -= 1 end
					Dock.update()
				end
			end
		end
	end)
	bind(UIS.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then drag.on = false end
	end)

	----------------------------------------------------------------
	-- CONTENT + FOOTER
	----------------------------------------------------------------
	local CONTENT_Y = L.TOP
	local Content = new("Frame", {
		Name = "Content", ZIndex = 5, Size = UDim2.new(1, 0, 1, -CONTENT_Y), Position = UDim2.fromOffset(0, CONTENT_Y),
		BackgroundTransparency = 1, ClipsDescendants = true, Parent = Inner,
	})
	local Foot = new("Frame", {ZIndex = 5, Size = UDim2.new(1, 0, 0, L.FOOT), Position = UDim2.new(0, 0, 1, -L.FOOT), BackgroundTransparency = 1, Visible = false, Parent = Inner})

	----------------------------------------------------------------
	-- TOOLTIP (?)
	----------------------------------------------------------------
	local Tip = new("Frame", {
		Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY, Bg = "card", BorderSizePixel = 0, ZIndex = 400, Visible = false, Parent = Gui,
	}, {round(8), stroke("btnHoverLine", 1), new("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 7), PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)})})
	mirrorScale(Tip)
	local TipText = new("TextLabel", {
		Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1, Text = "", FontFace = sans(W_.Regular),
		TextSize = 11, Tx = "sub", TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Parent = Tip,
	}, {new("UISizeConstraint", {MaxSize = Vector2.new(210, math.huge)})})
	local tipToken = 0
	local function hideTip() tipToken += 1; Tip.Visible = false end
	local function showTip(anchor, text)
		tipToken += 1
		local my = tipToken
		TipText.Text = text
		Tip.Position = UDim2.fromOffset(-500, -500)
		Tip.Visible = true
		task.spawn(function()
			RunService.Heartbeat:Wait()
			if my ~= tipToken then return end
			local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local sz, p = Tip.AbsoluteSize, anchor.AbsolutePosition
			local x = math.clamp(p.X - 8, 6, math.max(vp.X - sz.X - 6, 6))
			local y = p.Y + anchor.AbsoluteSize.Y + 6
			if y + sz.Y > vp.Y - 6 then y = p.Y - sz.Y - 6 end
			Tip.Position = UDim2.fromOffset(x, y)
		end)
	end
	local function helpIcon(parent, text, x, cy)
		local d = LUCIDE["circle-help"]
		local b = new("ImageButton", {
			Size = UDim2.fromOffset(12, 12), Position = UDim2.new(0, x, 0, cy - 6), BackgroundTransparency = 1, AutoButtonColor = false,
			Image = "rbxassetid://" .. d[1], ImageRectSize = Vector2.new(48, 48), ImageRectOffset = Vector2.new(d[2], d[3]), Ic = "mute", Parent = parent,
		})
		b.MouseEnter:Connect(function() showTip(b, text); tween(b, 0.1, {ImageColor3 = C.text}) end)
		b.MouseLeave:Connect(function() hideTip(); tween(b, 0.1, {ImageColor3 = C.mute}) end)
		b.MouseButton1Click:Connect(function()
			showTip(b, text)
			local t = tipToken
			task.delay(2.5, function() if t == tipToken then hideTip() end end)
		end)
		return b
	end
	local function nameLabel(row, name, help, x, y, h)
		local w = math.ceil(measure(name, sans(W_.Medium), 12)) + 2
		T{p = row, t = name, f = sans(W_.Medium), s = 12, pos = UDim2.fromOffset(x, y), sz = UDim2.fromOffset(w, h)}
		local ex = x + w
		if help then helpIcon(row, help, ex + 5, y + h / 2); ex += 19 end
		return ex
	end

	----------------------------------------------------------------
	-- ITEM GRID PICKER
	----------------------------------------------------------------
	local ModalLayer = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 150, Visible = false, Parent = Inner})
	local ModalBack = new("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = ModalLayer,
	}, {round(L.R_WIN)})
	local ModalPanel, ModalCb
	local function closeModal(instant)
		if not ModalLayer.Visible then return end
		local panel, cb = ModalPanel, ModalCb
		ModalPanel, ModalCb = nil, nil
		if instant or not panel then
			if panel then panel:Destroy() end
			ModalLayer.Visible = false
			ModalBack.BackgroundTransparency = 1
		else
			tween(ModalBack, 0.18, {BackgroundTransparency = 1})
			tween(panel, 0.18, {GroupTransparency = 1})
			local us = panel:FindFirstChildOfClass("UIScale")
			if us then tween(us, 0.18, {Scale = 0.95}) end
			task.delay(0.2, function()
				panel:Destroy()
				if not ModalPanel then ModalLayer.Visible = false end
			end)
		end
		if cb then cb() end
	end
	ModalBack.MouseButton1Click:Connect(function() closeModal() end)

	local function openModal(cfg)
		closeModal(true)
		hideTip()
		local opts, multi = cfg.options, cfg.multi
		local cellH, gap = 46, 8
		local pw = math.min(L.W - 60, 540)
		local y0 = 46
		local listY = y0 + (cfg.search and 42 or 0)
		local footStep = multi and 54 or 10
		local avail = L.H - 24 - (listY + footStep)
		local maxRows = math.max(math.floor((avail - 8) / (cellH + gap)), 2)
		local needRows = math.ceil(math.max(#opts, 1) / 2)
		local rows = math.min(needRows, maxRows)
		local listH = rows * (cellH + gap) + 8
		local ph = listY + listH + footStep

		ModalLayer.Visible = true
		local scaleObj = new("UIScale", {Scale = 0.94})
		local panel = new("CanvasGroup", {
			Size = UDim2.fromOffset(pw, ph), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			BackgroundColor3 = C.card, BorderSizePixel = 0, GroupTransparency = 1, Active = true, Parent = ModalLayer,
		}, {round(16), stroke(C.btnHoverLine, 1.5), scaleObj})
		ModalPanel, ModalCb = panel, cfg.onClose

		local title = cfg.title or "Select"
		local tw = measure(title, sans(W_.SemiBold), 16)
		T{p = panel, t = title, f = sans(W_.SemiBold), s = 16, c = C.text, pos = UDim2.fromOffset(18, 0), sz = UDim2.fromOffset(tw + 4, y0)}
		local countLbl = T{p = panel, t = "", f = sans(W_.Medium), s = 12, c = C.accent, pos = UDim2.fromOffset(18 + tw + 12, 0), sz = UDim2.fromOffset(140, y0)}
		local closeBtn = new("TextButton", {
			Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -40, 0, 8), BackgroundColor3 = C.btn, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = panel,
		}, {round(9)})
		icon(closeBtn, "x", 16, C.sub, UDim2.fromOffset(7, 7))
		closeBtn.MouseButton1Click:Connect(function() closeModal() end)

		local items = {}
		local function refresh()
			for _, it in ipairs(items) do
				local on = cfg.isSel(it.value)
				it.btn.BackgroundColor3 = on and C.card:Lerp(C.accent, 0.22) or C.btn
				it.st.Color = on and C.accent or C.btnLine
				it.st.Thickness = on and 1.6 or 1
				it.lbl.TextColor3 = on and C.accent or C.text
			end
			if cfg.count then countLbl.Text = cfg.count() or "" end
		end

		if multi then
			local function ghost(label, w, xFromRight, cb)
				local b = new("TextButton", {
					Size = UDim2.fromOffset(w, 26), Position = UDim2.new(1, -xFromRight, 0, 10), BackgroundColor3 = C.btn, Text = label, TextColor3 = C.sub,
					FontFace = sans(W_.Medium), TextSize = 12, AutoButtonColor = false, BorderSizePixel = 0, Parent = panel,
				}, {round(8), stroke(C.btnLine, 1)})
				b.MouseEnter:Connect(function() tween(b, 0.1, {TextColor3 = C.text}) end)
				b.MouseLeave:Connect(function() tween(b, 0.1, {TextColor3 = C.sub}) end)
				b.MouseButton1Click:Connect(function() cb(); refresh() end)
			end
			ghost("Clear", 56, 40 + 8 + 56, cfg.onNone)
			ghost("Select all", 78, 40 + 8 + 56 + 6 + 78, cfg.onAll)
		end

		local searchBox
		if cfg.search then
			searchBox = new("TextBox", {
				Size = UDim2.new(1, -28, 0, 32), Position = UDim2.fromOffset(14, y0 + 2), BackgroundColor3 = C.win, TextColor3 = C.text, PlaceholderColor3 = C.mute,
				PlaceholderText = "Search...", Text = "", ClearTextOnFocus = false, FontFace = sans(W_.Medium), TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, Parent = panel,
			}, {round(9), stroke(C.btnLine, 1), new("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)})})
		end

		local list = new("ScrollingFrame", {
			Size = UDim2.fromOffset(pw, listH), Position = UDim2.fromOffset(0, listY), BackgroundTransparency = 1, BorderSizePixel = 0,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollBarImageColor3 = C.btnLine, Parent = panel,
		}, {
			new("UIPadding", {PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4)}),
			new("UIGridLayout", {
				CellSize = UDim2.new(0.5, -gap / 2, 0, cellH), CellPadding = UDim2.fromOffset(gap, gap),
				FillDirectionMaxCells = 2, SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Left,
			}),
		})
		for i, opt in ipairs(opts) do
			local st = stroke(C.btnLine, 1)
			local b = new("TextButton", {LayoutOrder = i, BackgroundColor3 = C.btn, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = list}, {round(10), st})
			local x = 12
			if opt.image then
				new("ImageLabel", {
					Size = UDim2.fromOffset(34, 34), Position = UDim2.new(0, 6, 0.5, -17), BackgroundColor3 = C.win, BackgroundTransparency = 0.4,
					Image = opt.image, ScaleType = Enum.ScaleType.Fit, BorderSizePixel = 0, Parent = b,
				}, {round(8)})
				x = 48
			end
			local hasDesc = opt.desc ~= nil
			local lb = T{p = b, t = opt.name, f = sans(W_.Medium), s = 13, c = C.text, pos = UDim2.fromOffset(x, hasDesc and 5 or 0), sz = UDim2.new(1, -x - 8, 0, hasDesc and 20 or cellH)}
			lb.TextTruncate = Enum.TextTruncate.AtEnd
			if hasDesc then
				local dl = T{p = b, t = opt.desc, f = sans(W_.Regular), s = 10, c = C.mute, pos = UDim2.fromOffset(x, 25), sz = UDim2.new(1, -x - 8, 0, 14)}
				dl.TextTruncate = Enum.TextTruncate.AtEnd
			end
			items[i] = {btn = b, lbl = lb, st = st, value = opt.value, name = opt.name:lower(), desc = (opt.desc or ""):lower()}
			b.MouseEnter:Connect(function() if not cfg.isSel(opt.value) then tween(b, 0.1, {BackgroundColor3 = C.btnHover}) end end)
			b.MouseLeave:Connect(function() if not cfg.isSel(opt.value) then tween(b, 0.1, {BackgroundColor3 = C.btn}) end end)
			b.MouseButton1Click:Connect(function()
				cfg.onPick(opt.value)
				if multi then refresh() else closeModal() end
			end)
		end
		if multi then
			local done = new("TextButton", {
				Size = UDim2.new(1, -28, 0, 38), Position = UDim2.new(0, 14, 1, -48), BackgroundColor3 = C.card:Lerp(C.accent, 0.2), Text = "Done", TextColor3 = C.accent,
				FontFace = sans(W_.SemiBold), TextSize = 14, AutoButtonColor = false, BorderSizePixel = 0, Parent = panel,
			}, {round(11), stroke(C.card:Lerp(C.accent, 0.55), 1)})
			done.MouseButton1Click:Connect(function() closeModal() end)
		end
		refresh()
		if searchBox then
			searchBox:GetPropertyChangedSignal("Text"):Connect(function()
				local q = searchBox.Text:lower()
				for _, it in ipairs(items) do
					it.btn.Visible = q == "" or it.name:find(q, 1, true) ~= nil or it.desc:find(q, 1, true) ~= nil
				end
			end)
		end
		tween(ModalBack, 0.22, {BackgroundTransparency = 0.5})
		tweenE(panel, 0.26, {GroupTransparency = 0}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		tweenE(scaleObj, 0.32, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end

	----------------------------------------------------------------
	-- COMPONENT SYSTEM
	----------------------------------------------------------------
	local SearchQuery = ""
	local Listening = false
	local setTheme -- forward
	local flags = {}      -- Flag name -> {obj=, get=, set=}
	local flagObjs = {}   -- Flag name -> component object

	local function regFlag(o, obj, get, setFn)
		if o.Flag then
			flags[o.Flag] = {get = get, set = setFn}
			flagObjs[o.Flag] = obj
		end
	end

	local notify -- forward (กำหนดค่าด้านล่าง)
	local fsOK = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
	local function cfgFolder() return CFG.ConfigFolder or ("ZenithUI/" .. CFG.Name) end
	local function cfgPath(name) return cfgFolder() .. "/" .. tostring(name or "default") .. ".json" end
	local function ensureFolder(path)
		pcall(function()
			if not (makefolder and isfolder) then return end
			local acc = ""
			for part in tostring(path):gmatch("[^/\\]+") do
				acc = acc == "" and part or (acc .. "/" .. part)
				if not isfolder(acc) then makefolder(acc) end
			end
		end)
	end
	local function listFiles(folder, ext)
		local out = {}
		pcall(function()
			if listfiles and isfolder and isfolder(folder) then
				for _, f in ipairs(listfiles(folder)) do
					local name = tostring(f):match("([^/\\]+)$")
					if name and (not ext or name:sub(-#ext):lower() == ext:lower()) then
						table.insert(out, ext and name:sub(1, #name - #ext) or name)
					end
				end
			end
		end)
		table.sort(out)
		return out
	end
	local function cfgSave(name)
		if not fsOK then return false end
		local data = {}
		for k, e in pairs(flags) do
			local ok, v = pcall(e.get)
			if ok then data[k] = v end
		end
		local ok, json = pcall(function() return HttpService:JSONEncode(data) end)
		if not ok then return false end
		ensureFolder(cfgFolder())
		return (pcall(writefile, cfgPath(name), json))
	end
	local function cfgLoad(name)
		if not (fsOK and isfile(cfgPath(name))) then return false end
		local ok, data = pcall(function() return HttpService:JSONDecode(readfile(cfgPath(name))) end)
		if not ok or type(data) ~= "table" then return false end
		for k, v in pairs(data) do
			local e = flags[k]
			if e then pcall(e.set, v) end
		end
		return true
	end
	local function cfgDelete(name)
		if not (fsOK and delfile and isfile(cfgPath(name))) then return false end
		return (pcall(delfile, cfgPath(name)))
	end
	local function getAutoload()
		if type(State.autoloadFile) == "string" and State.autoloadFile ~= "" then return State.autoloadFile end
		return nil
	end
	local function setAutoload(name)
		if type(name) == "string" and name ~= "" then
			State.autoloadFile = name
		else
			State.autoloadFile = nil
		end
		saveState()
	end
	local function resolveAutoloadFile()
		if not fsOK then return nil end
		local pinned = getAutoload()
		if pinned and isfile(cfgPath(pinned)) then return pinned end
		if isfile(cfgPath("autosave")) then return "autosave" end
		return nil
	end

	local function exportCode(extraFn)
		local data = {v = 1, name = CFG.Name, flags = {}}
		for k, e in pairs(flags) do
			local ok, v = pcall(e.get)
			if ok then data.flags[k] = v end
		end
		if extraFn then
			local ok, ex = pcall(extraFn)
			if ok then data.extra = ex end
		end
		return Library.Encode(data)
	end
	local function importCode(code, importFn)
		local data, err = Library.Decode(code)
		if not data then return false, err end
		if type(data.flags) ~= "table" then return false, "โค้ดนี้ไม่มีข้อมูลค่าตั้ง" end
		local n = 0
		for k, v in pairs(data.flags) do
			local e = flags[k]
			if e and pcall(e.set, v) then n += 1 end
		end
		if data.extra ~= nil and importFn then pcall(importFn, data.extra) end
		return true, n
	end

	local function pal(style)
		if style == "primary" then
			return {bg = C.card:Lerp(C.accent, 0.16), line = C.card:Lerp(C.accent, 0.45), fg = C.accent, hbg = C.card:Lerp(C.accent, 0.26), hline = C.card:Lerp(C.accent, 0.75)}
		elseif style == "danger" then
			return {bg = rgb(48, 22, 26), line = rgb(116, 40, 46), fg = rgb(248, 113, 113), hbg = rgb(62, 27, 32), hline = rgb(160, 56, 62)}
		end
		return {bg = C.btn, line = C.btnLine, fg = C.text, hbg = C.btnHover, hline = C.btnHoverLine}
	end

	local function collapse(parent, order, open, body)
		local clip = new("Frame", {
			LayoutOrder = order, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
			ClipsDescendants = true, Visible = open, Parent = parent,
		})
		body.Parent = clip
		local token = 0
		local function setOpen(v, instant)
			token += 1
			local my = token
			if instant then
				clip.AutomaticSize = Enum.AutomaticSize.Y
				clip.Size = UDim2.new(1, 0, 0, 0)
				clip.Visible = v
				return
			end
			if v then
				clip.AutomaticSize = Enum.AutomaticSize.None
				clip.Size = UDim2.new(1, 0, 0, 0)
				clip.Visible = true
				task.spawn(function()
					RunService.Heartbeat:Wait()
					if my ~= token then return end
					local s = math.max(uiS(), 0.01)
					local h = body.AbsoluteSize.Y / s
					if h <= 0 then
						clip.AutomaticSize = Enum.AutomaticSize.Y
						clip.Size = UDim2.new(1, 0, 0, 0)
						return
					end
					tweenE(clip, 0.28, {Size = UDim2.new(1, 0, 0, h)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					task.wait(0.3)
					if my == token then clip.AutomaticSize = Enum.AutomaticSize.Y; clip.Size = UDim2.new(1, 0, 0, 0) end
				end)
			else
				local h = clip.AbsoluteSize.Y / math.max(uiS(), 0.01)
				clip.AutomaticSize = Enum.AutomaticSize.None
				clip.Size = UDim2.new(1, 0, 0, h)
				tweenE(clip, 0.24, {Size = UDim2.new(1, 0, 0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
				task.delay(0.26, function() if my == token then clip.Visible = false end end)
			end
		end
		return clip, setOpen
	end

	local function buildButton(parent, o, size, order, center)
		local style = o.Style or "default"
		local bh = o.Description and 38 or ROW
		local st = stroke(C.btnLine, 1)
		local b = new("TextButton", {
			LayoutOrder = order or 0, Size = size or UDim2.new(1, 0, 0, bh), BackgroundColor3 = C.btn, Text = "", AutoButtonColor = false,
			BorderSizePixel = 0, Parent = parent,
		}, {round(8), st})
		local sc = new("UIScale", {Parent = b})
		local x, ico = 10, nil
		if o.Icon and LUCIDE[o.Icon] then
			ico = icon(b, o.Icon, 14, C.text, o.Description and UDim2.new(0, 10, 0, 12) or UDim2.new(0, 10, 0.5, -7)); x = 30
		end
		local lbl = T{p = b, t = o.Name or "Button", f = sans(W_.Medium), s = 12, c = C.text,
			pos = UDim2.fromOffset(x, o.Description and 4 or 0), sz = UDim2.new(1, -x - 8, o.Description and 0 or 1, o.Description and 16 or 0),
			xa = (center and not o.Icon) and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left}
		if o.Description then
			T{p = b, t = o.Description, f = sans(W_.Regular), s = 10, c = "mute", pos = UDim2.fromOffset(x, 21), sz = UDim2.new(1, -x - 8, 0, 13)}
		end
		themed(function(instant)
			local p = pal(style)
			set(b, {BackgroundColor3 = p.bg, BackgroundTransparency = C.btnT}, instant); set(st, {Color = p.line}, instant)
			lbl.TextColor3 = p.fg
			if ico then ico.ImageColor3 = p.fg end
		end)
		b.MouseEnter:Connect(function() local p = pal(style); tween(b, 0.12, {BackgroundColor3 = p.hbg}); tween(st, 0.12, {Color = p.hline}) end)
		b.MouseLeave:Connect(function() local p = pal(style); tween(b, 0.12, {BackgroundColor3 = p.bg}); tween(st, 0.12, {Color = p.line}); tween(sc, 0.1, {Scale = 1}) end)
		b.MouseButton1Down:Connect(function() tween(sc, 0.08, {Scale = 0.97}) end)
		b.MouseButton1Up:Connect(function() tweenE(sc, 0.18, {Scale = 1}, Enum.EasingStyle.Back) end)
		local obj = {Instance = b}
		function obj.Fire() if o.Callback then task.spawn(pcall, o.Callback) end end
		function obj.SetText(t) lbl.Text = t end
		b.MouseButton1Click:Connect(obj.Fire)
		return obj
	end

	local function normOpts(list, resolver)
		local out = {}
		for _, o in ipairs(list or {}) do
			local name, value, desc, image
			if type(o) == "table" then
				name = tostring(o.Name or o[1] or "?")
				value = o.Value
				if value == nil then value = name end
				desc, image = o.Desc, o.Image
			else
				name = tostring(o); value = o
			end
			if image == nil and resolver then local ok, r = pcall(resolver, name); if ok then image = r end end
			if image == nil and CFG.ImageResolver then local ok, r = pcall(CFG.ImageResolver, name); if ok then image = r end end
			if type(image) == "number" then image = "rbxassetid://" .. image end
			if image == "" then image = nil end
			table.insert(out, {name = name, value = value, desc = desc, image = image})
		end
		return out
	end

	local function Container(host, onAdd, scope, factory)
		local self = {Frame = host}
		local order = 0
		local function nextOrder() order += 1; return order end
		local function added() if onAdd then onAdd() end end
		local function track(name, frame)
			if scope then
				table.insert(scope.items, {name = type(name) == "function" and name or tostring(name or ""):lower(), frame = frame})
			end
		end
		local function flatRow(class, h)
			local first = order == 0
			local f = new(class, {LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = host})
			if class == "TextButton" then
				f.Text = ""; f.AutoButtonColor = false
				f.MouseEnter:Connect(function() tween(f, 0.12, {BackgroundTransparency = 0.94}) end)
				f.MouseLeave:Connect(function() tween(f, 0.12, {BackgroundTransparency = 1}) end)
			end
			if CFG.RowDividers and not first then new("Frame", {Size = UDim2.new(1, 0, 0, 1), Bg = "cardLine", BackgroundTransparency = 0.6, BorderSizePixel = 0, Parent = f}) end
			return f
		end
		local function lineIf(first, parent)
			if CFG.RowDividers and not first then new("Frame", {Size = UDim2.new(1, 0, 0, 1), Bg = "cardLine", BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 2, Parent = parent}) end
		end
		local function field(parent, w, h)
			return new("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = w, Bg = "btn", Tr = "btnT", BorderSizePixel = 0, Parent = parent},
				{round(8), stroke("btnLine", 1)})
		end

		function self:Button(o)
			added()
			local h = o.Description and 38 or ROW
			local wrap = new("Frame", {LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, h + 10), BackgroundTransparency = 1, Parent = host})
			local obj = buildButton(wrap, o, UDim2.new(1, 0, 0, h), 0, false)
			obj.Instance.Position = UDim2.fromOffset(0, 5)
			track(o.Name, wrap)
			return obj
		end

		function self:ButtonRow(list)
			added()
			local n, gap = #list, 6
			local wrap = new("Frame", {LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, ROW + 10), BackgroundTransparency = 1, Parent = host})
			local row = new("Frame", {Size = UDim2.new(1, 0, 0, ROW), Position = UDim2.fromOffset(0, 5), BackgroundTransparency = 1, Parent = wrap},
				{new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder})})
			local objs, names = {}, {}
			for i, o in ipairs(list) do
				objs[i] = buildButton(row, o, UDim2.new(1 / n, -gap * (n - 1) / n, 1, 0), i, true)
				names[i] = o.Name or ""
			end
			track(table.concat(names, " "), wrap)
			return objs
		end

		function self:Toggle(o)
			added()
			local state = o.Default == true
			local h = o.Description and 40 or ROW + 2
			local row = flatRow("TextButton", h)
			nameLabel(row, o.Name or "Toggle", o.Help, 2, o.Description and 4 or 0, o.Description and 18 or h)
			if o.Description then
				T{p = row, t = o.Description, f = sans(W_.Regular), s = 10, c = "mute", pos = UDim2.fromOffset(2, 22), sz = UDim2.new(1, -56, 0, 13)}
			end
			local tr = new("Frame", {Size = UDim2.fromOffset(32, 18), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), BackgroundColor3 = C.off, BorderSizePixel = 0, Parent = row}, {round("full")})
			local knob = new("Frame", {Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = tr}, {round("full")})
			local function apply(instant)
				set(tr, {BackgroundColor3 = state and C.accent or C.off}, instant)
				set(knob, {BackgroundColor3 = state and (C.knobOn or Color3.new(1, 1, 1)) or Color3.new(1, 1, 1)}, instant)
				if instant then knob.Position = UDim2.new(0, state and 16 or 2, 0.5, 0)
				else tweenE(knob, 0.22, {Position = UDim2.new(0, state and 16 or 2, 0.5, 0)}, Enum.EasingStyle.Back) end
			end
			themed(apply)
			local obj = {Instance = row}
			function obj.Get() return state end
			function obj.Set(v, silent)
				state = v and true or false
				apply(false)
				if not silent and o.Callback then task.spawn(pcall, o.Callback, state) end
			end
			row.MouseButton1Click:Connect(function() obj.Set(not state) end)
			regFlag(o, obj, function() return obj.Get() end, function(v) obj.Set(v and true or false) end)
			track(o.Name, row)
			return obj
		end

		function self:Slider(o)
			added()
			local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
			local dec = (tostring(step):match("%.(%d+)") or ""):len()
			local val = math.clamp(o.Default or min, min, max)
			local row = flatRow("Frame", ROW + 18)
			nameLabel(row, o.Name or "Slider", o.Help, 2, 4, 20)
			local box = new("TextBox", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 4), Size = UDim2.fromOffset(74, 20), BackgroundTransparency = 1, Tx = "accent",
				Text = "", ClearTextOnFocus = false, FontFace = mono(W_.Medium), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, BorderSizePixel = 0, Parent = row,
			})
			local tr = new("Frame", {Size = UDim2.new(1, -4, 0, 4), Position = UDim2.fromOffset(2, ROW + 6), Bg = "off", BorderSizePixel = 0, Parent = row}, {round("full")})
			local fill = new("Frame", {Size = UDim2.fromScale(0, 1), Bg = "accent", BorderSizePixel = 0, Parent = tr}, {round("full"), new("UIGradient", {Color = ColorSequence.new(rgb(96, 96, 100), rgb(255, 255, 255))})})
			local knob = new("Frame", {Size = UDim2.fromOffset(11, 11), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2, Parent = tr}, {round("full"), stroke(rgb(12, 12, 14), 2)})
			local hit = new("TextButton", {Size = UDim2.new(1, 0, 0, 24), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundTransparency = 1, Text = "", ZIndex = 3, Parent = tr})
			local function render()
				local pct = (max == min) and 0 or ((val - min) / (max - min))
				fill.Size = UDim2.fromScale(pct, 1)
				knob.Position = UDim2.fromScale(pct, 0.5)
				box.Text = string.format("%." .. dec .. "f", val) .. (o.Suffix or "")
			end
			render()
			local obj = {Instance = row}
			local function setVal(v, silent)
				v = math.clamp(math.floor((v - min) / step + 0.5) * step + min, min, max)
				v = tonumber(string.format("%." .. dec .. "f", v))
				if v == val then return end
				val = v; render()
				if not silent and o.Callback then task.spawn(pcall, o.Callback, val) end
			end
			function obj.Get() return val end
			function obj.Set(v) setVal(v, true); render() end
			box.FocusLost:Connect(function()
				local n = tonumber(box.Text:match("-?%d+%.?%d*"))
				if n then setVal(n) end
				render()
			end)
			local dragging = false
			local function fromX(x)
				if tr.AbsoluteSize.X <= 0 then return end
				setVal(min + math.clamp((x - tr.AbsolutePosition.X) / tr.AbsoluteSize.X, 0, 1) * (max - min))
			end
			hit.InputBegan:Connect(function(i) if isPress(i) then dragging = true; lockScroll(true); fromX(i.Position.X); tween(knob, 0.1, {Size = UDim2.fromOffset(14, 14)}) end end)
			bind(UIS.InputChanged, function(i) if dragging and isMove(i) then fromX(i.Position.X) end end)
			bind(UIS.InputEnded, function(i) if isPress(i) and dragging then dragging = false; lockScroll(false); tween(knob, 0.12, {Size = UDim2.fromOffset(11, 11)}) end end)
			regFlag(o, obj, function() return obj.Get() end, function(v)
				if type(v) ~= "number" then return end
				obj.Set(v)
				if o.Callback then task.spawn(pcall, o.Callback, obj.Get()) end
			end)
			track(o.Name, row)
			return obj
		end

		function self:Dropdown(o)
			added()
			local multi = o.Multi == true
			local opts = normOpts(o.Options, o.ImageResolver)
			local nameOf = {}
			for _, x in ipairs(opts) do nameOf[x.value] = x.name end
			local sel, single = {}, nil
			if multi then
				for _, v in ipairs(o.Default or {}) do
					for _, x in ipairs(opts) do if x.value == v or x.name == v then sel[x.value] = true end end
				end
			else
				single = o.Default
				for _, x in ipairs(opts) do if x.name == o.Default then single = x.value end end
			end
			local row = flatRow("TextButton", ROW + 2)
			nameLabel(row, o.Name or "Dropdown", o.Help, 2, 0, ROW + 2)
			local fb = field(row, UDim2.new(0.44, 0, 0, ROW - 4))
			local valLbl = T{p = fb, t = "", f = sans(W_.Medium), s = 11, c = "sub", pos = UDim2.fromOffset(10, 0), sz = UDim2.new(1, -30, 1, 0)}
			valLbl.TextTruncate = Enum.TextTruncate.AtEnd
			icon(fb, "chevron-down", 12, "mute", UDim2.new(1, -20, 0.5, -6))
			local function selectedList()
				local r = {}
				for _, x in ipairs(opts) do if sel[x.value] then table.insert(r, x.value) end end
				return r
			end
			local function summary()
				if multi then
					local l = selectedList()
					if #l == 0 then valLbl.Text = "None"; valLbl.TextColor3 = C.mute
					else
						valLbl.TextColor3 = C.accent
						if #l <= 2 then
							local names = {}
							for _, v in ipairs(l) do table.insert(names, nameOf[v] or tostring(v)) end
							valLbl.Text = table.concat(names, ", ")
						else valLbl.Text = string.format(CFG.SelectedFmt, #l) end
					end
				else
					if single ~= nil then valLbl.Text = nameOf[single] or tostring(single); valLbl.TextColor3 = C.text
					else valLbl.Text = "Select"; valLbl.TextColor3 = C.mute end
				end
			end
			summary()
			themed(function() summary() end)
			local function fire()
				if not o.Callback then return end
				task.spawn(pcall, o.Callback, multi and selectedList() or single)
			end
			row.MouseButton1Click:Connect(function()
				if o.OnOpen then pcall(o.OnOpen) end
				openModal({
					title = o.Name or "Select", options = opts, multi = multi,
					search = multi or (o.Search ~= false and #opts > 6),
					isSel = function(v) if multi then return sel[v] == true end return single == v end,
					onPick = function(v)
						if multi then sel[v] = (not sel[v]) or nil else single = v end
						summary(); fire()
					end,
					onAll = function() for _, x in ipairs(opts) do sel[x.value] = true end summary(); fire() end,
					onNone = function() sel = {}; summary(); fire() end,
					count = function() if multi then return string.format(CFG.SelectedFmt, #selectedList()) end end,
				})
			end)
			local obj = {Instance = row}
			function obj.Get() if multi then return selectedList() end return single end
			function obj.Set(v)
				if multi then sel = {}; if type(v) == "table" then for _, x in ipairs(v) do sel[x] = true end end else single = v end
				summary()
			end
			function obj.Refresh(newOpts)
				opts = normOpts(newOpts, o.ImageResolver)
				nameOf = {}
				for _, x in ipairs(opts) do nameOf[x.value] = x.name end
				summary()
			end
			regFlag(o, obj, function() return obj.Get() end, function(v) obj.Set(v); fire() end)
			track(o.Name, row)
			return obj
		end

		function self:Input(o)
			added()
			local row = flatRow("Frame", ROW + 2)
			nameLabel(row, o.Name or "Input", o.Help, 2, 0, ROW + 2)
			local fb = field(row, UDim2.new(0.44, 0, 0, ROW - 4))
			local box = new("TextBox", {
				Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1, Tx = "text", Text = tostring(o.Default or ""),
				PlaceholderText = o.Placeholder or "Type...", ClearTextOnFocus = false, FontFace = mono(W_.Regular), TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true, BorderSizePixel = 0, Parent = fb,
			})
			paint(box, "PlaceholderColor3", "mute")
			local last = box.Text
			local obj = {Instance = row}
			function obj.Get() return o.Numeric and tonumber(box.Text) or box.Text end
			function obj.Set(v) box.Text = tostring(v); last = box.Text end
			local function commit()
				local t = box.Text
				if o.Numeric then
					local n = tonumber(t)
					if not n then box.Text = last; return end
					if o.Min then n = math.max(n, o.Min) end
					if o.Max then n = math.min(n, o.Max) end
					box.Text = tostring(n); last = box.Text
					if o.Callback then task.spawn(pcall, o.Callback, n) end
				else
					last = t
					if o.Callback then task.spawn(pcall, o.Callback, t) end
				end
			end
			box.FocusLost:Connect(commit)
			regFlag(o, obj, function() return obj.Get() end, function(v) obj.Set(v); commit() end)
			track(o.Name, row)
			return obj
		end

		function self:Keybind(o)
			added()
			local key = o.Default
			local listening = false
			local row = flatRow("Frame", ROW + 2)
			nameLabel(row, o.Name or "Keybind", o.Help, 2, 0, ROW + 2)
			local fb = field(row, UDim2.fromOffset(74, ROW - 4))
			local btn = new("TextButton", {
				Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Tx = "accent", Text = key and key.Name or "None",
				FontFace = mono(W_.Medium), TextSize = 11, AutoButtonColor = false, BorderSizePixel = 0, Parent = fb,
			})
			local obj = {Instance = row}
			function obj.Get() return key end
			function obj.Set(k) key = k; btn.Text = key and key.Name or "None" end
			btn.MouseButton1Click:Connect(function() listening = true; Listening = true; btn.Text = "..." end)
			bind(UIS.InputBegan, function(i, gp)
				if listening then
					if i.UserInputType == Enum.UserInputType.Keyboard then
						if i.KeyCode == Enum.KeyCode.Backspace then key = nil
						elseif i.KeyCode ~= Enum.KeyCode.Escape then key = i.KeyCode end
						listening = false
						btn.Text = key and key.Name or "None"
						if o.OnChange then task.spawn(pcall, o.OnChange, key) end
						task.delay(0.15, function() Listening = false end)
					end
					return
				end
				if not gp and key and i.KeyCode == key and o.Callback then task.spawn(pcall, o.Callback) end
			end)
			regFlag(o, obj, function() local k = obj.Get(); return k and k.Name or false end, function(n)
				local k
				if type(n) == "string" then pcall(function() k = Enum.KeyCode[n] end) end
				obj.Set(k)
				if o.OnChange then task.spawn(pcall, o.OnChange, k) end
			end)
			track(o.Name, row)
			return obj
		end

		function self:ColorPicker(o)
			added()
			local first = order == 0
			local col = o.Default or Color3.fromRGB(255, 255, 255)
			local h, s, v = col:ToHSV()
			local frame = new("Frame", {
				LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = host,
			}, {new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder})})
			local head = new("TextButton", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, ROW + 2), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = frame})
			lineIf(first, head)
			nameLabel(head, o.Name or "Color", o.Help, 2, 0, ROW + 2)
			local sw = new("Frame", {Size = UDim2.fromOffset(30, 16), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), BackgroundColor3 = col, BorderSizePixel = 0, Parent = head},
				{round(5), stroke(Color3.new(1, 1, 1), 1, 0.7)})
			local panelBody = new("Frame", {Size = UDim2.new(1, 0, 0, 100), BackgroundTransparency = 1})
			local sv = new("Frame", {Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 0, 70), BackgroundColor3 = Color3.fromHSV(h, 1, 1), BorderSizePixel = 0, Parent = panelBody}, {round(6)})
			new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = sv},
				{round(6), new("UIGradient", {Transparency = NumberSequence.new(0, 1)})})
			new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = sv},
				{round(6), new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new(1, 0)})})
			local svc = new("Frame", {Size = UDim2.fromOffset(8, 8), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(s, 1 - v), BackgroundTransparency = 1, ZIndex = 3, Parent = sv},
				{round("full"), stroke(Color3.new(1, 1, 1), 1.5)})
			local svHit = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 4, Parent = sv})
			local hue = new("Frame", {Position = UDim2.fromOffset(2, 78), Size = UDim2.new(1, -4, 0, 10), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = panelBody}, {
				round("full"),
				new("UIGradient", {Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, rgb(255, 0, 0)), ColorSequenceKeypoint.new(1 / 6, rgb(255, 255, 0)), ColorSequenceKeypoint.new(2 / 6, rgb(0, 255, 0)),
					ColorSequenceKeypoint.new(3 / 6, rgb(0, 255, 255)), ColorSequenceKeypoint.new(4 / 6, rgb(0, 0, 255)), ColorSequenceKeypoint.new(5 / 6, rgb(255, 0, 255)),
					ColorSequenceKeypoint.new(1, rgb(255, 0, 0)),
				})}),
			})
			local huec = new("Frame", {Size = UDim2.fromOffset(6, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(h, 0.5), BackgroundTransparency = 1, ZIndex = 3, Parent = hue},
				{round(3), stroke(Color3.new(1, 1, 1), 1.5)})
			local hueHit = new("TextButton", {Size = UDim2.new(1, 0, 0, 22), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundTransparency = 1, Text = "", ZIndex = 4, Parent = hue})
			local _, setPanel = collapse(frame, 2, false, panelBody)
			local function upd(fire)
				col = Color3.fromHSV(h, s, v)
				sw.BackgroundColor3 = col
				sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
				svc.Position = UDim2.fromScale(s, 1 - v)
				huec.Position = UDim2.fromScale(h, 0.5)
				if fire and o.Callback then task.spawn(pcall, o.Callback, col) end
			end
			local mode
			local function pick(x, y)
				if mode == "sv" then
					if sv.AbsoluteSize.X <= 0 or sv.AbsoluteSize.Y <= 0 then return end
					s = math.clamp((x - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
					v = 1 - math.clamp((y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
				elseif mode == "hue" then
					if hue.AbsoluteSize.X <= 0 then return end
					h = math.clamp((x - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 1)
				end
				upd(true)
			end
			svHit.InputBegan:Connect(function(i) if isPress(i) then mode = "sv"; lockScroll(true); pick(i.Position.X, i.Position.Y) end end)
			hueHit.InputBegan:Connect(function(i) if isPress(i) then mode = "hue"; lockScroll(true); pick(i.Position.X, i.Position.Y) end end)
			bind(UIS.InputChanged, function(i) if mode and isMove(i) then pick(i.Position.X, i.Position.Y) end end)
			bind(UIS.InputEnded, function(i) if isPress(i) then mode = nil; lockScroll(false) end end)
			local open = false
			head.MouseButton1Click:Connect(function() open = not open; setPanel(open) end)
			local obj = {Instance = frame}
			function obj.Get() return col end
			function obj.Set(c) h, s, v = c:ToHSV(); upd(false) end
			regFlag(o, obj,
				function() return {math.floor(col.R * 255 + 0.5), math.floor(col.G * 255 + 0.5), math.floor(col.B * 255 + 0.5)} end,
				function(t)
					if type(t) ~= "table" then return end
					obj.Set(Color3.fromRGB(t[1] or 255, t[2] or 255, t[3] or 255))
					if o.Callback then task.spawn(pcall, o.Callback, col) end
				end)
			track(o.Name, frame)
			return obj
		end

		function self:InfoRow(o)
			added()
			local row = flatRow("Frame", ROW)
			T{p = row, t = o.Name or "", f = sans(W_.Medium), s = 12, c = "sub", pos = UDim2.fromOffset(2, 0), sz = UDim2.new(0.5, -2, 1, 0)}
			local vl = T{p = row, t = tostring(o.Value or ""), f = mono(W_.Medium), s = 11, c = "text", xa = Enum.TextXAlignment.Right,
				pos = UDim2.new(1, -2, 0, 0), ap = Vector2.new(1, 0), sz = UDim2.new(0.5, -2, 1, 0)}
			local obj = {Instance = row}
			function obj.Set(v) vl.Text = tostring(v) end
			function obj.Get() return vl.Text end
			track(o.Name, row)
			return obj
		end

		function self:Hint(o)
			added()
			local first = order == 0
			local open = false
			local frame = new("Frame", {
				LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = host,
			}, {new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder})})
			local head = new("TextButton", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, ROW + 2), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = frame})
			lineIf(first, head)
			icon(head, "info", 14, "accent", UDim2.new(0, 2, 0.5, -7))
			T{p = head, t = o.Title or "How it works", f = sans(W_.Medium), s = 12, c = "accent", pos = UDim2.fromOffset(24, 0), sz = UDim2.new(0.5, 0, 1, 0)}
			T{p = head, t = "Tap to read", f = sans(W_.Regular), s = 10, c = "mute", xa = Enum.TextXAlignment.Right, pos = UDim2.new(1, -24, 0, 0), ap = Vector2.new(1, 0), sz = UDim2.new(0.4, 0, 1, 0)}
			local chev = chevron(head, 10, false)
			local body = new("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
				Text = o.Content or "", FontFace = sans(W_.Regular), TextSize = 11, Tx = "sub", TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
			}, {new("UIPadding", {PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2), PaddingBottom = UDim.new(0, 8)})})
			local _, setBody = collapse(frame, 2, false, body)
			head.MouseButton1Click:Connect(function()
				open = not open
				setBody(open)
				tweenE(chev, 0.26, {Rotation = open and 90 or 0}, Enum.EasingStyle.Quint)
			end)
			track((o.Title or "") .. " " .. (o.Content or ""), frame)
			return frame
		end

		function self:ThemePicker(o)
			o = o or {}
			added()
			local wrap = new("Frame", {LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1, Parent = host})
			local row = new("Frame", {Size = UDim2.new(1, 0, 0, 52), Position = UDim2.fromOffset(0, 5), BackgroundTransparency = 1, Parent = wrap},
				{new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder})})
			for i, name in ipairs(THEME_ORDER) do
				local th, meta = THEMES[name], THEME_META[name]
				local st = stroke(C.btnLine, 1)
				local b = new("TextButton", {
					LayoutOrder = i, Size = UDim2.new(1 / #THEME_ORDER, -6 * (#THEME_ORDER - 1) / #THEME_ORDER, 1, 0), Bg = "btn", Tr = "btnT",
					Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = row,
				}, {round(8), st})
				local sw = new("Frame", {Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(8, 9), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Parent = b},
					{round(8), stroke(th.border, 1), new("UIGradient", {Rotation = 90, Color = ColorSequence.new(th.winA, th.winB)})})
				icon(sw, meta[1], 16, th.accent, UDim2.fromOffset(9, 9))
				T{p = b, t = name, f = sans(W_.SemiBold), s = 12, pos = UDim2.fromOffset(50, 9), sz = UDim2.new(1, -54, 0, 16)}
				T{p = b, t = meta[2], f = sans(W_.Regular), s = 10, c = "mute", pos = UDim2.fromOffset(50, 26), sz = UDim2.new(1, -54, 0, 14)}
				themed(function(instant)
					local on = ThemeName == name
					set(st, {Color = on and C.accent or C.btnLine, Thickness = on and 1.5 or 1}, instant)
				end)
				b.MouseButton1Click:Connect(function() setTheme(name); if o.Callback then task.spawn(pcall, o.Callback, name) end end)
			end
			track("theme appearance", wrap)
			return wrap
		end

		function self:FilePicker(o)
			o = o or {}
			local folder = o.Folder or cfgFolder()
			local ext = o.Extension or ".json"
			local dd
			dd = self:Dropdown{
				Name = o.Name or "File", Help = o.Help, Flag = o.Flag, Search = true,
				Options = listFiles(folder, ext), Default = o.Default,
				OnOpen = function() if dd then dd.Refresh(listFiles(folder, ext)) end end,
				Callback = o.Callback,
			}
			local obj = {Instance = dd.Instance, Get = dd.Get, Set = dd.Set}
			function obj.Refresh() dd.Refresh(listFiles(folder, ext)) end
			function obj.GetPath() local n = dd.Get(); return n and (folder .. "/" .. n .. ext) end
			return obj
		end

		-- ชุดจัดการไฟล์ config: เลือกไฟล์ + ช่องพิมพ์ชื่อ + ปุ่ม Create / Load / Save / Delete / Auto-load
		function self:ConfigManager(o)
			o = o or {}
			if not fsOK then
				self:Label("Executor นี้ไม่รองรับระบบไฟล์ (writefile / readfile) จึงใช้ไฟล์ Config ไม่ได้ (ยังแชร์เป็นโค้ดได้)")
				if o.Share ~= false then self:ConfigShare{Export = o.Export, Import = o.Import} end
				return nil
			end
			local function clean(n)
				n = tostring(n or "")
				n = (n:gsub("^%s+", ""))
				n = (n:gsub("%s+$", ""))
				if n == "" or n:find('[/\\:*?"<>|]') then return nil end
				return n
			end
			local function exists(n)
				for _, f in ipairs(listFiles(cfgFolder(), ".json")) do if f == n then return true end end
				return false
			end
			local initialFile = nil
			if State.activeConfig and exists(State.activeConfig) then
				initialFile = State.activeConfig
			elseif getAutoload() and exists(getAutoload()) then
				initialFile = getAutoload()
			end
			local picker = self:FilePicker{Name = o.PickerName or "Config", Help = "เลือกไฟล์ที่เคยบันทึกไว้", Folder = cfgFolder(), Extension = ".json", Default = initialFile}
			local nameBox = self:Input{Name = o.InputName or "New name", Placeholder = "พิมพ์ชื่อไฟล์..."}
			local autoInfo = self:InfoRow{Name = "Auto-load file", Value = getAutoload() or "autosave (default)"}
			local function updateAutoInfo()
				local a = getAutoload()
				if a and exists(a) then
					autoInfo.Set(a)
				elseif a then
					autoInfo.Set(a .. " (missing)")
				else
					autoInfo.Set("autosave (default)")
				end
			end
			local function toast(msg, kind) notify{Title = "Config", Content = msg, Type = kind or "info", Duration = 2.5} end
			local function create()
				local n = clean(nameBox.Get())
				if not n then toast("ใส่ชื่อไฟล์ก่อน (ห้ามมี / \\ : * ? \" < > |)", "warning"); return end
				if exists(n) then toast("มีไฟล์ชื่อ " .. n .. " อยู่แล้ว", "warning"); return end
				if cfgSave(n) then
					State.activeConfig = n; saveState()
					toast("สร้างไฟล์ " .. n .. " แล้ว", "success")
					picker.Refresh(); picker.Set(n); nameBox.Set(""); updateAutoInfo()
					if o.OnCreate then task.spawn(pcall, o.OnCreate, n) end
				else
					toast("สร้างไฟล์ไม่สำเร็จ", "error")
				end
			end
			local function load()
				local n = picker.Get()
				if not n then toast("เลือกไฟล์ก่อน", "warning"); return end
				if cfgLoad(n) then
					State.activeConfig = n; saveState()
					toast("โหลด " .. n .. " แล้ว", "success")
					if o.OnLoad then task.spawn(pcall, o.OnLoad, n) end
				else
					toast("โหลดไม่สำเร็จ", "error")
				end
			end
			local function save()
				local n = picker.Get()
				local typed = clean(nameBox.Get())
				local createdNew = false
				if not n and typed then
					n = typed
					createdNew = not exists(n)
				end
				if not n then toast("เลือกไฟล์ที่จะบันทึกทับ หรือใส่ชื่อใหม่ก่อน", "warning"); return end
				if cfgSave(n) then
					State.activeConfig = n; saveState()
					if createdNew or (not picker.Get()) then
						picker.Refresh(); picker.Set(n); nameBox.Set("")
						toast("สร้างและบันทึกไฟล์ " .. n .. " แล้ว", "success")
					else
						toast("บันทึกทับ " .. n .. " แล้ว", "success")
					end
					updateAutoInfo()
					if o.OnSave then task.spawn(pcall, o.OnSave, n) end
				else
					toast("บันทึกไม่สำเร็จ", "error")
				end
			end
			local function delete()
				local n = picker.Get()
				if not n then toast("เลือกไฟล์ที่จะลบก่อน", "warning"); return end
				if cfgDelete(n) then
					if State.activeConfig == n then State.activeConfig = nil; saveState() end
					if getAutoload() == n then setAutoload(nil) end
					toast("ลบ " .. n .. " แล้ว", "success")
					picker.Refresh(); picker.Set(nil); updateAutoInfo()
					if o.OnDelete then task.spawn(pcall, o.OnDelete, n) end
				else
					toast("ลบไม่สำเร็จ", "error")
				end
			end
			local function setAuto()
				local n = picker.Get()
				if not n then toast("เลือกไฟล์ที่จะใช้ Auto-load ก่อน", "warning"); return end
				if not exists(n) then toast("ไม่พบไฟล์ " .. n, "error"); return end
				setAutoload(n); updateAutoInfo()
				toast("ตั้งให้โหลด " .. n .. " อัตโนมัติตอนเข้าเกมแล้ว", "success")
				if o.OnSetAutoload then task.spawn(pcall, o.OnSetAutoload, n) end
			end
			local function clearAuto()
				setAutoload(nil); updateAutoInfo()
				toast("กลับไปใช้ autosave อัตโนมัติตอนเข้าเกมแล้ว", "info")
			end
			self:ButtonRow{
				{Name = "Create", Icon = "check", Style = "primary", Callback = create},
				{Name = "Load", Icon = "refresh-cw", Callback = load},
			}
			self:ButtonRow{
				{Name = "Save", Callback = save},
				{Name = "Delete", Icon = "x", Style = "danger", Callback = delete},
			}
			self:ButtonRow{
				{Name = "Set Auto-load", Icon = "star", Callback = setAuto},
				{Name = "Reset Auto-load", Icon = "rotate-ccw", Callback = clearAuto},
			}
			if o.Share ~= false then self:ConfigShare{Export = o.Export, Import = o.Import} end
			return {Picker = picker, Input = nameBox, Status = autoInfo, SetAutoload = setAuto, GetAutoload = getAutoload}
		end

		function self:ConfigShare(o)
			o = o or {}
			self:Section(o.Title or "Share code")
			local codeBox = self:Input{Name = o.InputName or "Paste code", Placeholder = "วางโค้ดที่ได้รับ..."}
			local function toast(msg, kind) notify{Title = "Share", Content = msg, Type = kind or "info", Duration = 3.5} end
			self:ButtonRow{
				{Name = "Copy code", Icon = "check", Callback = function()
					local code = exportCode(o.Export)
					if copyText(code) then
						toast("คัดลอกโค้ดแล้ว (" .. #code .. " ตัวอักษร) ส่งให้คนอื่นวางแล้วกด Import ได้เลย", "success")
					else
						print("[ZenithUI] share code:\n" .. code)
						toast("Executor ไม่รองรับคลิปบอร์ด จึงพิมพ์โค้ดไว้ใน Console (F9)", "warning")
					end
				end},
				{Name = "Import", Icon = "refresh-cw", Style = "primary", Callback = function()
					local code = tostring(codeBox.Get() or "")
					if (code:gsub("%s", "")) == "" then toast("วางโค้ดในช่องก่อน", "warning"); return end
					local ok, res = importCode(code, o.Import)
					if ok then
						toast("นำเข้าสำเร็จ ตั้งค่าให้ " .. res .. " รายการ", "success")
						codeBox.Set("")
					else
						toast(tostring(res), "error")
					end
				end},
			}
			return {Input = codeBox}
		end

		function self:Label(text)
			added()
			local l = new("TextLabel", {
				LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
				Text = text, FontFace = sans(W_.Regular), TextSize = 11, Tx = "mute", TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = host,
			}, {new("UIPadding", {PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 4)})})
			track(text, l)
			return l
		end

		function self:Paragraph(o)
			added()
			local wrap = new("Frame", {LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = host},
				{new("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5)})})
			local box = new("Frame", {
				Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Bg = "btn", Tr = "btnT", BorderSizePixel = 0, Parent = wrap,
			}, {
				round(8), stroke("btnLine", 1),
				new("UIPadding", {PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}),
				new("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}),
			})
			new("TextLabel", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = o.Title or "", FontFace = sans(W_.SemiBold), TextSize = 12, Tx = "text", TextXAlignment = Enum.TextXAlignment.Left, Parent = box})
			new("TextLabel", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = o.Content or "", FontFace = sans(W_.Regular), TextSize = 11, Tx = "mute", TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = box})
			track((o.Title or "") .. " " .. (o.Content or ""), wrap)
			return wrap
		end

		function self:Section(title)
			added()
			local row = new("Frame", {LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Parent = host})
			local w = measure(string.upper(title), sans(W_.SemiBold), 10) + 8
			T{p = row, t = string.upper(title), f = sans(W_.SemiBold), s = 10, c = "mute", pos = UDim2.fromOffset(2, 6), sz = UDim2.new(0, w, 0, 18)}
			new("Frame", {Size = UDim2.new(1, -w - 8, 0, 1), Position = UDim2.new(0, w + 6, 0, 15), Bg = "cardLine", BackgroundTransparency = 0.45, BorderSizePixel = 0, Parent = row})
			track(title, row)
			return row
		end

		function self:Divider()
			added()
			local row = new("Frame", {LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 9), BackgroundTransparency = 1, Parent = host})
			new("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 4), Bg = "cardLine", BackgroundTransparency = 0.45, BorderSizePixel = 0, Parent = row})
			return row
		end

		function self:Raw(height)
			added()
			return factory(height)
		end

		function self:Group(title, iconName, opts)
			added()
			opts = opts or {}
			local nested = not factory
			local gscope = {items = {}}
			local headless = opts.Headless == true
			local gt = {title = tostring(title or ""):lower(), scope = gscope, open = headless or not opts.Closed}
			local card, content, head, body, chev, slot

			if nested then
				card = new("Frame", {LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = host},
					{new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder})})
				content = card
				head = new("TextButton", {LayoutOrder = 0, Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = content})
				local up = string.upper(title or "")
				local w = measure(up, sans(W_.SemiBold), 10) + 8
				T{p = head, t = up, f = sans(W_.SemiBold), s = 10, c = "sub", pos = UDim2.fromOffset(2, 2), sz = UDim2.new(0, w, 1, -2)}
				new("Frame", {Size = UDim2.new(1, -(w + 34), 0, 1), Position = UDim2.new(0, w + 6, 0.5, 1), Bg = "cardLine", BackgroundTransparency = 0.3, BorderSizePixel = 0, Parent = head})
				chev = chevron(head, 8, gt.open)
				body = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1},
					{new("UIPadding", {PaddingBottom = UDim.new(0, 4)}), new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder})})
			else
				local _st
				card, content, _st, slot = factory()
				if not headless then
					head = new("TextButton", {LayoutOrder = 0, Size = UDim2.new(1, 0, 0, ROW + 8), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = content})
					new("Frame", {Size = UDim2.fromOffset(3, 14), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Bg = "accent", BorderSizePixel = 0, Parent = head}, {round("full")})
					local tx = 24
					if iconName and LUCIDE[iconName] then icon(head, iconName, 14, "sub", UDim2.new(0, 24, 0.5, -7)); tx = 44 end
					T{p = head, t = title or "", f = sans(W_.SemiBold), s = 13, pos = UDim2.fromOffset(tx, 0), sz = UDim2.new(1, -tx - 28, 1, 0)}
					chev = chevron(head, 16, gt.open)
				end
				body = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, {
					new("UIPadding", {PaddingTop = UDim.new(0, headless and 8 or 0), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14)}),
					new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}),
				})
			end

			local setOpen = function() end
			if headless then
				body.LayoutOrder = 1
				body.Parent = content
			else
				local _, so = collapse(content, 1, gt.open, body)
				setOpen = so
			end
			gt.frame = card
			if slot and not headless then slot.collapsed = not gt.open end
			function gt.refresh()
				setOpen(gt.open or SearchQuery ~= "", true)
				if slot and not headless then slot.collapsed = not (gt.open or SearchQuery ~= ""); slot.sync() end
				if chev then chev.Rotation = gt.open and 90 or 0 end
			end
			if head then
				head.MouseButton1Click:Connect(function()
					gt.open = not gt.open
					if slot then
						slot.token = (slot.token or 0) + 1
						local my = slot.token
						slot.collapsed = true   -- ระหว่างพับ/กาง การ์ดหดตามเนื้อหา
						if gt.open then
							task.delay(0.35, function() if slot.token == my and gt.open then slot.collapsed = false; slot.sync() end end)
						end
						slot.sync()
					end
					setOpen(gt.open or SearchQuery ~= "")
					tweenE(chev, 0.26, {Rotation = gt.open and 90 or 0}, Enum.EasingStyle.Quint)
				end)
			end
			if scope and scope.groups and not nested then
				table.insert(scope.groups, gt)
			else
				track(function()
					local t = gt.title
					for _, it in ipairs(gscope.items) do t = t .. " " .. (type(it.name) == "function" and it.name() or it.name) end
					return t
				end, card)
			end
			local g = Container(body, onAdd, gscope)
			g.Card = card
			function g.SetOpen(v) gt.open = v; gt.refresh() end
			return g
		end

		-- ฝั่งของหน้า (Left/Right): เรียกคอมโพเนนต์ตรงๆ = ใส่ในการ์ดไม่มีหัวอัตโนมัติ
		if factory then
			local implicit
			local origGroup = self.Group
			for _, m in ipairs(LOOSE) do
				self[m] = function(_, ...)
					if not implicit then implicit = origGroup(self, nil, nil, {Headless = true}) end
					return implicit[m](implicit, ...)
				end
			end
			self.Group = function(s, ...) implicit = nil; return origGroup(s, ...) end
		end

		return self
	end

	----------------------------------------------------------------
	-- PAGES / TABS / SEARCH
	----------------------------------------------------------------
	local Tabs, Pages, TabOrder, Current = {}, {}, {}, nil

	local function makePage(name, iconName)
		local holder = new("Frame", {Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = Content})
		local scrollerLayout = new("UIListLayout", {FillDirection = Enum.FillDirection.Vertical, Padding = UDim.new(0, L.GAP), SortOrder = Enum.SortOrder.LayoutOrder})
		local scroller = new("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.None, ScrollBarThickness = 3,
			ScrollBarImageColor3 = Color3.fromRGB(110, 110, 118), ScrollingDirection = Enum.ScrollingDirection.Y,
			ElasticBehavior = Enum.ElasticBehavior.Never, Parent = holder,
		}, {
			new("UIPadding", {PaddingLeft = UDim.new(0, L.PAD), PaddingRight = UDim.new(0, L.PAD), PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 72)}),
			scrollerLayout,
		})
		table.insert(ScrollerList, scroller)
		local empty = new("Frame", {LayoutOrder = 999, Size = UDim2.new(1, 0, 0, 190), BackgroundTransparency = 1, Parent = scroller})
		icon(empty, iconName, 30, rgb(96, 96, 104), UDim2.new(0.5, -15, 0, 50))
		T{p = empty, t = name, f = sans(W_.SemiBold), s = 16, c = "sub", pos = UDim2.fromOffset(0, 92), sz = UDim2.new(1, 0, 0, 24), xa = Enum.TextXAlignment.Center}
		T{p = empty, t = "Empty", f = sans(W_.Medium), s = 12, c = "mute", pos = UDim2.fromOffset(0, 116), sz = UDim2.new(1, 0, 0, 20), xa = Enum.TextXAlignment.Center}
		local function onAdd() empty.Visible = false end

		-- Wrap (กินที่ตามขนาดจริง) > Host (UIScale = ขนาดฟังก์ชัน) > คอลัมน์ซ้าย/ขวา แยกอิสระ ไม่บังคับความสูงเท่ากัน
		local Wrap = new("Frame", {Name = "Wrap", LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, Parent = scroller})
		local hostScale = new("UIScale", {Scale = CSV.v})
		local Host = new("Frame", {
			Name = "Host", Size = UDim2.new(1 / CSV.v, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = Wrap,
		}, {
			hostScale,
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, L.GAP), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Top}),
		})
		local function syncWrap()
			local sc = math.max(Scale.Scale, 0.01)
			local h = math.ceil(Host.AbsoluteSize.Y / sc)
			Wrap.Size = UDim2.new(1, 0, 0, h)
			local contentH = math.ceil(scrollerLayout.AbsoluteContentSize.Y / sc) + 86
			scroller.CanvasSize = UDim2.fromOffset(0, contentH)
		end
		Host:GetPropertyChangedSignal("AbsoluteSize"):Connect(syncWrap)
		scrollerLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncWrap)
		Scale:GetPropertyChangedSignal("Scale"):Connect(function() task.defer(syncWrap) end)
		table.insert(contentHosts, function(v)
			hostScale.Scale = v
			Host.Size = UDim2.new(1 / v, 0, 0, 0)
			task.defer(syncWrap)
		end)
		task.defer(syncWrap)

		local cols = {}
		for idx, which in ipairs({"L", "R"}) do
			cols[which] = new("Frame", {
				Name = which == "L" and "Left" or "Right", LayoutOrder = idx, Size = UDim2.new(0.5, -L.GAP / 2, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = Host,
			}, {new("UIListLayout", {Padding = UDim.new(0, L.GAP), SortOrder = Enum.SortOrder.LayoutOrder})})
		end

		local scope = {items = {}, groups = {}}
		local page = {Name = name, Holder = holder, Frame = scroller, Scope = scope, Rows = {}, Sync = syncWrap}
		local function makeSlot(which, count, fixedH)
			local st = stroke("cardLine", 1)
			local card = new("Frame", {
				LayoutOrder = count, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
				Bg = "card", Tr = "cardT", BorderSizePixel = 0, Parent = cols[which],
			}, {round(L.R_CARD), st})
			local inner = new("Frame", {
				Size = UDim2.new(1, 0, 0, fixedH or 0), AutomaticSize = fixedH and Enum.AutomaticSize.None or Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = card,
			}, fixedH and {} or {new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder})})
			local slot = {card = card, inner = inner, collapsed = false, sync = function() end}
			return card, inner, st, slot
		end
		local function sideFactory(which)
			local count = 0
			return function(fixedH) count += 1; return makeSlot(which, count, fixedH) end
		end
		page.Left = Container(nil, onAdd, scope, sideFactory("L"))
		page.Right = Container(nil, onAdd, scope, sideFactory("R"))
		Pages[name] = page
		return page
	end

	local function nm(it) return type(it.name) == "function" and it.name() or it.name end
	local function filterPage(page, q)
		q = (q or ""):lower()
		local searching = q ~= ""
		local function match(s) return s:find(q, 1, true) ~= nil end
		for _, it in ipairs(page.Scope.items) do it.frame.Visible = (not searching) or match(nm(it)) end
		for _, g in ipairs(page.Scope.groups) do
			local any, titleHit = false, searching and g.title ~= "" and match(g.title)
			for _, it in ipairs(g.scope.items) do
				local vis = (not searching) or titleHit or match(nm(it))
				it.frame.Visible = vis
				any = any or vis
			end
			g.frame.Visible = (not searching) or titleHit or any
			g.refresh()
		end
		if page.Sync then task.defer(page.Sync) end
	end

	local function paintTabs(instant)
		local d = instant and 0 or 0.18
		for n, t in pairs(Tabs) do
			local on = n == Current
			tween(t.btn, d, {BackgroundTransparency = on and 0.86 or 1, BackgroundColor3 = C.accent})
			tween(t.ico, d, {ImageColor3 = on and C.text or C.sub})
			if t.lbl then tween(t.lbl, d, {TextColor3 = on and C.text or C.sub}) end
			t.line.Color = C.accent
			t.line.Transparency = on and 0.68 or 1
			t.line.Enabled = on
			if t.dot then
				t.dot.BackgroundColor3 = C.accent
				tween(t.dot, d, {BackgroundTransparency = on and 0 or 1, Size = on and UDim2.fromOffset(4, 4) or UDim2.fromOffset(0, 0)})
			end
		end
	end
	themed(function(instant) paintTabs(instant) end)

	-- แบ่งหน้า Floating Dock อัตโนมัติ (สูงสุด 5 แท็บต่อหน้า)
	function Dock.update()
		local total = #TabOrder
		local pages = math.max(1, math.ceil(total / Dock.size))
		Dock.page = math.clamp(Dock.page, 1, pages)
		local paged = total > Dock.size
		Dock.prev.Visible = paged
		Dock.next.Visible = paged
		Dock.lbl.Visible = paged
		if paged then
			Dock.lbl.Text = tostring(Dock.page) .. "/" .. tostring(pages)
			local canPrev, canNext = Dock.page > 1, Dock.page < pages
			Dock.prev.Active = canPrev
			Dock.next.Active = canNext
			Dock.prevIco.ImageColor3 = canPrev and C.sub or C.mute
			Dock.prevIco.ImageTransparency = canPrev and 0 or 0.55
			Dock.nextIco.ImageColor3 = canNext and C.sub or C.mute
			Dock.nextIco.ImageTransparency = canNext and 0 or 0.55
		end
		local first = (Dock.page - 1) * Dock.size + 1
		local last = Dock.page * Dock.size
		for idx, n in ipairs(TabOrder) do
			local t = Tabs[n]
			if t and t.btn then t.btn.Visible = (idx >= first and idx <= last) end
		end
	end
	local function reveal(nameOrBtn)
		if type(nameOrBtn) == "string" then
			for idx, n in ipairs(TabOrder) do
				if n == nameOrBtn then
					Dock.page = math.floor((idx - 1) / Dock.size) + 1
					break
				end
			end
		end
		Dock.update()
	end

	local function select_(name)
		if Current == name or not Tabs[name] then return end
		local prev = Current
		Current = name
		if uiLive then State.tab = name; saveState() end
		closeModal(true)
		if prev and Pages[prev] then filterPage(Pages[prev], "") end
		for n in pairs(Tabs) do Pages[n].Holder.Visible = (n == name) end
		paintTabs(false)
		local h = Pages[name].Holder
		h.Position = UDim2.fromOffset(0, 10)
		tweenE(h, 0.28, {Position = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		if Pages[name].Sync then
			Pages[name].Sync()
			task.defer(Pages[name].Sync)
		end
		if SearchBox.Visible and SearchBox.Text ~= "" then filterPage(Pages[name], SearchBox.Text) end
		reveal(name)
	end

	local function addTab(name, ic)
		if Tabs[name] then return Pages[name] end
		ic = (ic and LUCIDE[ic]) and ic or "list"
		local btn = new("TextButton", {
			Name = name, LayoutOrder = #TabOrder + 1, Size = UDim2.fromOffset(42, 40),
			BackgroundColor3 = C.accent, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = NavScroll,
		}, {round(11)})
		local line = stroke(C.accent, 1, 1); line.Enabled = false; line.Parent = btn
		local ico = icon(btn, ic, 17, C.sub)
		ico.AnchorPoint = Vector2.new(0.5, 0.5)
		ico.Position = UDim2.new(0.5, 0, 0.5, -2)
		local ind = new("Frame", {
			Size = UDim2.fromOffset(0, 0), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4),
			Bg = "accent", BackgroundTransparency = 1, BorderSizePixel = 0, Parent = btn,
		}, {round("full")})
		Tabs[name] = {btn = btn, ico = ico, line = line, dot = ind}
		table.insert(TabOrder, name)
		local page = makePage(name, ic)
		btn.InputBegan:Connect(navPress)
		btn.MouseButton1Click:Connect(function()
			if drag.moved then return end
			select_(name)
		end)
		btn.MouseEnter:Connect(function()
			showTip(btn, name)
			if Current ~= name then
				tween(btn, 0.12, {BackgroundTransparency = 0.92, BackgroundColor3 = C.text})
				tween(ico, 0.12, {ImageColor3 = C.text})
			end
		end)
		btn.MouseLeave:Connect(function()
			hideTip()
			if Current ~= name then
				tween(btn, 0.12, {BackgroundTransparency = 1})
				tween(ico, 0.12, {ImageColor3 = C.sub})
			end
		end)
		Dock.update()
		paintTabs(true)
		if not Current then select_(name) end
		return page
	end

	local searchOpen = false
	local function setSearch(open)
		searchOpen = open
		if open then
			SearchBox.Visible = true
			tweenE(SearchBox, 0.28, {Size = UDim2.fromOffset(150, 24)}, Enum.EasingStyle.Quint)
			SearchBox:CaptureFocus()
		else
			SearchBox.Text = ""
			tweenE(SearchBox, 0.2, {Size = UDim2.fromOffset(0, 24)}, Enum.EasingStyle.Quint)
			task.delay(0.22, function() if not searchOpen then SearchBox.Visible = false end end)
		end
	end
	TopBtns.search.MouseButton1Click:Connect(function() setSearch(not searchOpen) end)
	SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
		SearchQuery = SearchBox.Text
		if Current then filterPage(Pages[Current], SearchQuery) end
	end)
	SearchBox.FocusLost:Connect(function() if SearchBox.Text == "" then setSearch(false) end end)

	----------------------------------------------------------------
	-- NOTIFY
	----------------------------------------------------------------
	local ToastHost = new("Frame", {
		Size = UDim2.fromOffset(240, 0), AutomaticSize = Enum.AutomaticSize.Y, AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16), BackgroundTransparency = 1, Parent = Gui,
	}, {new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom})})
	local toastN = 0
	local NOTIFY_ICON = {info = "info", success = "check", warning = "bell", error = "x"}
	function notify(o)
		o = o or {}
		toastN += 1
		local kind = o.Type or "info"
		local col = (kind == "success" and C.ok) or (kind == "warning" and C.warn) or (kind == "error" and C.bad) or C.accent
		local g = new("CanvasGroup", {
			LayoutOrder = toastN, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.card,
			BorderSizePixel = 0, GroupTransparency = 1, Parent = ToastHost,
		}, {round(10), stroke(C.cardLine, 1)})
		new("Frame", {Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = col, BorderSizePixel = 0, Parent = g})
		local inner = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = g}, {
			new("UIPadding", {PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 12)}),
			new("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local head = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Parent = inner})
		icon(head, NOTIFY_ICON[kind] or "info", 14, col, UDim2.fromOffset(0, 1))
		T{p = head, t = o.Title or CFG.Brand, f = sans(W_.SemiBold), s = 12, c = col, pos = UDim2.fromOffset(20, 0), sz = UDim2.new(1, -20, 1, 0)}
		if o.Content then
			new("TextLabel", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = o.Content, FontFace = sans(W_.Regular), TextSize = 11, TextColor3 = C.sub, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = inner})
		end
		local hit = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 5, Parent = g})
		local dead = false
		local function dismiss()
			if dead then return end
			dead = true
			tween(g, 0.3, {GroupTransparency = 1})
			task.wait(0.35)
			g:Destroy()
		end
		hit.MouseButton1Click:Connect(function() task.spawn(dismiss) end)
		tweenE(g, 0.3, {GroupTransparency = 0}, Enum.EasingStyle.Quint)
		task.delay(o.Duration or 3, function() task.spawn(dismiss) end)
	end

	----------------------------------------------------------------
	-- THEME / GLASS
	----------------------------------------------------------------
	function setTheme(name)
		if not THEMES[name] then return end
		closeModal(true)
		loadPalette(name)
		for _, f in ipairs(reg) do pcall(f, false) end
		fxUpdate()
		if CFG.SaveTheme then pcall(function() if writefile then writefile(THEME_FILE, name) end end) end
	end
	local function setGlass(g)
		Glass = math.clamp(g, 0, 0.85)
		derive()
		for _, f in ipairs(reg) do pcall(f, true) end
	end

	----------------------------------------------------------------
	-- LIVE STATS (ใช้กับ Window:AddHome)
	----------------------------------------------------------------
	local StatLabels = {}
	local function setStat(key, text)
		local s = StatLabels[key]
		if not s then return end
		s.label.Text = tostring(text)
		s.place()
	end

	----------------------------------------------------------------
	-- MINIMIZE PILL / FOLD / SHADE / CLOSE
	----------------------------------------------------------------
	local Pill = new("TextButton", {
		Size = UDim2.new(0, 0, 0, 26), AutomaticSize = Enum.AutomaticSize.X, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8),
		Bg = "top", BackgroundTransparency = 0.4, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Visible = false, Parent = Gui,
	}, {
		round("full"), stroke("cardLine", 1),
		new("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 14)}),
		new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 7), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}),
	})
	local PillLabel
	do
		new("Frame", {LayoutOrder = 1, Size = UDim2.fromOffset(7, 7), Bg = "accent", BorderSizePixel = 0, Parent = Pill}, {round("full")})
		PillLabel = new("TextLabel", {
			LayoutOrder = 2, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = CFG.Brand,
			FontFace = sans(W_.SemiBold), TextSize = 12, Tx = "text", TextTransparency = 0.25, Parent = Pill,
		})
		Pill.MouseEnter:Connect(function() tween(Pill, 0.15, {BackgroundTransparency = 0.05}); tween(PillLabel, 0.15, {TextTransparency = 0}) end)
		Pill.MouseLeave:Connect(function() tween(Pill, 0.15, {BackgroundTransparency = 0.4}); tween(PillLabel, 0.15, {TextTransparency = 0.25}) end)
	end
	local function pillShow(v)
		if v then
			Pill.Visible = true
			Pill.BackgroundTransparency = 1
			PillLabel.TextTransparency = 1
			Pill.Position = UDim2.new(0.5, 0, 0, -6)
			tweenE(Pill, 0.35, {BackgroundTransparency = 0.4, Position = UDim2.new(0.5, 0, 0, 8)}, Enum.EasingStyle.Quint)
			tween(PillLabel, 0.35, {TextTransparency = 0.25})
		else
			Pill.Visible = false
		end
	end

	local shaded = false
	local SHADE_OFF = (L.H - L.TOP) / 2
	local function setShade(v, instant)
		if shaded == v then return end
		shaded = v
		closeModal(true)
		TopFill.Visible = not v
		NavHolder.Visible = not v
		ringsVisible(not v)
		tweenE(TopBtns.greenIco, 0.25, {Rotation = v and 180 or 0}, Enum.EasingStyle.Quint)
		local gm = {Size = v and UDim2.new(1, 0, 0, L.TOP) or UDim2.fromScale(1, 1), Position = UDim2.new(0.5, 0, 0.5, v and -SHADE_OFF or 0)}
		local gi = {Position = UDim2.new(0.5, 0, 0.5, v and SHADE_OFF or 0)}
		if instant then
			for k, val in pairs(gm) do Main[k] = val end
			for k, val in pairs(gi) do Inner[k] = val end
		else
			tweenE(Main, 0.4, gm, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
			tweenE(Inner, 0.4, gi, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
		end
	end

	local ready = false   -- เปลี่ยนเป็น true หลังหน้าโหลดจบ (กันกดปุ่มซ่อน/แสดงตอนกำลังโหลด)
	local folding = false
	local function foldClose(toPill)
		if folding or not Root.Visible then return end
		folding = true
		closeModal(true); hideTip()
		if shaded then setShade(false, true) end
		ringsVisible(false)
		local t1 = TweenService:Create(Main, TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {Size = UDim2.new(1, 0, 0, 2)})
		t1:Play(); t1.Completed:Wait()
		local t2 = TweenService:Create(Main, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 2)})
		t2:Play(); t2.Completed:Wait()
		Root.Visible = false
		if toPill then pillShow(true) end
		folding = false
	end
	local function foldOpen()
		if folding or Root.Visible then return end
		folding = true
		pillShow(false)
		Main.Size = UDim2.new(0, 0, 0, 2)
		Root.Visible = true
		if Current and Pages[Current] and Pages[Current].Sync then task.defer(Pages[Current].Sync) end
		local t1 = TweenService:Create(Main, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 2)})
		t1:Play(); t1.Completed:Wait()
		if not Gui.Parent then folding = false; return end
		local t2 = TweenService:Create(Main, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.fromScale(1, 1)})
		t2:Play(); t2.Completed:Wait()
		if not Gui.Parent then folding = false; return end
		for _, pg in pairs(Pages) do if pg.Sync then pg.Sync() end end
		ringsVisible(true)
		folding = false
	end
	Pill.MouseButton1Click:Connect(function() task.spawn(foldOpen) end)

	do
		local armed, tok = false, 0
		TopBtns.red.MouseButton1Click:Connect(function()
			if TOUCH and not armed then
				armed, tok = true, tok + 1
				local my = tok
				TopBtns.red:SetAttribute("Armed", true)
				tween(TopBtns.red, 0.12, {BackgroundTransparency = 0.08})
				tween(TopBtns.redSt, 0.12, {Color = rgb(248, 113, 113), Transparency = 0})
				tween(TopBtns.redIco, 0.12, {ImageColor3 = Color3.new(1, 1, 1)})
				notify{Title = "ปิดหน้าต่าง", Content = "แตะปุ่มปิดอีกครั้งเพื่อยืนยัน", Type = "warning", Duration = 2.4}
				task.delay(2.5, function()
					if my == tok and armed then
						armed = false
						TopBtns.red:SetAttribute("Armed", nil)
						tween(TopBtns.red, 0.15, {BackgroundTransparency = 1})
						tween(TopBtns.redSt, 0.15, {Transparency = 1})
						tween(TopBtns.redIco, 0.15, {ImageColor3 = C.sub})
					end
				end)
				return
			end
			armed = false
			task.spawn(function() foldClose(false); Gui:Destroy() end)
		end)
	end
	TopBtns.amber.MouseButton1Click:Connect(function() task.spawn(foldClose, true) end)
	TopBtns.green.MouseButton1Click:Connect(function() setShade(not shaded) end)
	TopBtns.gear.MouseButton1Click:Connect(function() if Tabs[CFG.SettingsTab] then select_(CFG.SettingsTab) end end)

	bind(UIS.InputBegan, function(i, gp)
		if gp or Listening or not ready or i.UserInputType ~= Enum.UserInputType.Keyboard or i.KeyCode ~= CFG.ToggleKey then return end
		if Root.Visible then task.spawn(foldClose, false) else task.spawn(foldOpen) end
	end)

	-- ตำแหน่งหน้าต่าง: จำค่าไว้ และกันหน้าต่างหลุดออกนอกจอ
	local function clampOffset(ox, oy)
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local sc = Scale.Scale
		local hw, hh = L.W * sc / 2, L.H * sc / 2
		local cx = math.clamp(vp.X / 2 + ox, 90 - hw, vp.X - 90 + hw)
		local cy = math.clamp(vp.Y / 2 + oy, hh, math.max(vp.Y - L.TOP * sc + hh, hh))
		return cx - vp.X / 2, cy - vp.Y / 2
	end
	local function placeRoot(ox, oy)
		ox, oy = clampOffset(ox, oy)
		Root.Position = UDim2.new(0.5, ox, 0.5, oy)
	end
	if type(State.pos) == "table" then placeRoot(tonumber(State.pos[1]) or 0, tonumber(State.pos[2]) or 0) end
	if workspace.CurrentCamera then
		bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
			task.defer(function() placeRoot(Root.Position.X.Offset, Root.Position.Y.Offset) end)
		end)
	end

	-- ปุ่มลอย (ลากย้ายได้) กดเปิด/ปิดหน้าต่าง: จำเป็นบนมือถือที่ไม่มีคีย์บอร์ด
	local floatOn = CFG.FloatButton
	if floatOn == nil then floatOn = TOUCH end
	if State.float ~= nil then floatOn = State.float == true end
	local FloatBtn
	local function buildFloat()
		if FloatBtn then return end
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local fp = State.floatPos
		FloatBtn = new("TextButton", {
			Name = "FloatButton", Size = UDim2.fromOffset(42, 42),
			Position = type(fp) == "table" and UDim2.fromOffset(tonumber(fp[1]) or 10, tonumber(fp[2]) or 200) or UDim2.fromOffset(10, math.floor(vp.Y * 0.42)),
			Bg = "card", BackgroundTransparency = 0.06, Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 300, Visible = false, Parent = Gui,
		}, {round("full"), stroke("btnHoverLine", 1.5)})
		if CFG.Logo ~= "" then
			new("ImageLabel", {Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundTransparency = 1, Image = CFG.Logo, ScaleType = Enum.ScaleType.Crop, Parent = FloatBtn}, {round("full")})
		else
			T{p = FloatBtn, t = string.sub(CFG.Title, 1, 1), f = mono(W_.Bold), s = 17, xa = Enum.TextXAlignment.Center}
		end
		local down, moved, sp, sPos
		FloatBtn.InputBegan:Connect(function(i)
			if isPress(i) then down, moved, sp, sPos = true, false, i.Position, FloatBtn.Position end
		end)
		bind(UIS.InputChanged, function(i)
			if not (down and isMove(i)) then return end
			local d = i.Position - sp
			if d.Magnitude > 8 then moved = true end
			if moved then
				local v = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
				FloatBtn.Position = UDim2.fromOffset(math.clamp(sPos.X.Offset + d.X, 0, v.X - 42), math.clamp(sPos.Y.Offset + d.Y, 0, v.Y - 42))
			end
		end)
		bind(UIS.InputEnded, function(i)
			if not (down and isPress(i)) then return end
			down = false
			if moved then
				State.floatPos = {FloatBtn.Position.X.Offset, FloatBtn.Position.Y.Offset}
				saveState()
			elseif Root.Visible then task.spawn(foldClose, false)
			else task.spawn(foldOpen) end
		end)
	end
	local function setFloat(v)
		floatOn = v and true or false
		State.float = floatOn
		saveState()
		if floatOn and uiLive then buildFloat() end
		if FloatBtn then FloatBtn.Visible = floatOn and uiLive end
	end

	do
		local dragging, start, startPos
		bind(Top.InputBegan, function(i)
			if not isPress(i) then return end
			if SearchBox.Visible then
				local p, sz = SearchBox.AbsolutePosition, SearchBox.AbsoluteSize
				if i.Position.X >= p.X and i.Position.X <= p.X + sz.X and i.Position.Y >= p.Y and i.Position.Y <= p.Y + sz.Y then return end
			end
			dragging, start, startPos = true, i.Position, Root.Position
		end)
		bind(UIS.InputEnded, function(i)
			if isPress(i) and dragging then
				dragging = false
				State.pos = {Root.Position.X.Offset, Root.Position.Y.Offset}
				saveState()
			end
		end)
		bind(UIS.InputChanged, function(i)
			if dragging and isMove(i) then
				local d = i.Position - start
				placeRoot(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
			end
		end)
	end

	new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 100, Parent = Main}, {round(L.R_WIN), stroke("border", 1)})
	fxUpdate()

	----------------------------------------------------------------
	-- WINDOW OBJECT
	----------------------------------------------------------------
	local loader
	local finishRequested = false
	local Window = {Gui = Gui, Root = Root, Tabs = Pages, Colors = C, Flags = flagObjs, Config = CFG}

	function Window:AddTab(name, iconName) return addTab(name, iconName) end
	function Window:Select(name) select_(name) end
	function Window:SetTheme(name) setTheme(name) end
	function Window:SetGlass(g) setGlass(g) end
	function Window:SetScale(s) CFG.AutoScale = false; Scale.Scale = s end
	function Window:SetContentScale(v) setContentScale(v) end
	function Window:GetContentScale() return CSV.v end
	function Window:SetFloatButton(v) setFloat(v) end
	function Window:Notify(o) notify(o or {}) end
	function Window:SetStat(key, text) setStat(key, text) end
	function Window:Show() task.spawn(foldOpen) end
	function Window:Hide() task.spawn(foldClose, false) end
	function Window:Toggle() if Root.Visible then task.spawn(foldClose, false) else task.spawn(foldOpen) end end
	function Window:Destroy() Gui:Destroy() end
	function Window:GetFlag(name) local o = flagObjs[name]; return o and o.Get and o.Get() end
	function Window:SetFlag(name, value) local e = flags[name]; if e then pcall(e.set, value) end end

	-- config (บันทึก/โหลดค่าของทุกคอมโพเนนต์ที่ตั้ง Flag)
	function Window:SaveConfig(name) return cfgSave(name) end
	function Window:LoadConfig(name) return cfgLoad(name) end
	function Window:DeleteConfig(name) return cfgDelete(name) end
	function Window:ListConfigs() return listFiles(cfgFolder(), ".json") end
	function Window:SetAutoload(name) setAutoload(name) end
	function Window:GetAutoload() return getAutoload() end
	function Window:ExportCode(extraFn) return exportCode(extraFn) end
	function Window:ImportCode(code, importFn) return importCode(code, importFn) end
	function Window:SetLoading(progress, text) if loader then loader.set(progress, text) end end
	function Window:FinishLoading() finishRequested = true end

	-- หน้า Home สำเร็จรูป: การ์ดสถิติ + Current Game
	function Window:AddHome(opts)
		opts = opts or {}
		local name = opts.Name or "Home"
		local Home = addTab(name, opts.Icon or "home")
		local stats = opts.Stats or {
			{Key = "Session", Caption = "Session Time", Value = "00:00:00", Mono = true, Auto = "timer"},
			{Key = "Equipped", Caption = "Equipped", Value = "0"},
			{Key = "Units", Caption = "Units", Value = "0", Tag = "Unlocked"},
			{Key = "Ping", Caption = "Ping", Value = "--", Green = true, Dot = true, Auto = "ping"},
		}
		local n = #stats
		if CFG.Cover ~= nil and CFG.Cover ~= "" and opts.Banner ~= false then
			local ban = new("Frame", {LayoutOrder = -1, Size = UDim2.new(1, 0, 0, 92), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ClipsDescendants = true, Parent = Home.Frame},
				{round(L.R_CARD), stroke("cardLine", 1)})
			local bgg = new("UIGradient", {Rotation = 20, Parent = ban})
			themed(function() bgg.Color = ColorSequence.new(C.coverA, C.coverB) end)
			local bimg = new("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1, Image = "", Parent = ban})
			resolveImage(CFG.Cover, function(u) bimg.Image = u; tween(bimg, 0.4, {ImageTransparency = 0}) end)
			new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = ban},
				{new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0.1)})})})
			T{p = ban, t = CFG.Brand, f = sans(W_.Bold), s = 20, c = Color3.new(1, 1, 1), pos = UDim2.fromOffset(16, 52), sz = UDim2.new(1, -32, 0, 28)}
		end
		local row = new("Frame", {LayoutOrder = 0, Size = UDim2.new(1, 0, 0, 76), BackgroundTransparency = 1, Parent = Home.Frame},
			{new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, L.GAP)})})
		for _, s in ipairs(stats) do
			local st = stroke("cardLine", 1)
			local card = new("Frame", {Size = UDim2.new(1 / n, -L.GAP * (n - 1) / n, 1, 0), Bg = "card", Tr = "cardT", BorderSizePixel = 0, Active = true, Parent = row}, {round(L.R_CARD), st})
			hoverStroke(card, st, "cardLine", "btnHoverLine")
			T{p = card, t = s.Caption or s.Key, f = sans(W_.Medium), s = 11, c = "mute", pos = UDim2.fromOffset(14, 11), sz = UDim2.new(1, -20, 0, 14)}
			local x, dotObj = 14, nil
			if s.Dot then
				dotObj = new("Frame", {Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(14, 45), Bg = "accent", BorderSizePixel = 0, Parent = card}, {round("full")})
				x = 31
			end
			local face = s.Mono and mono(W_.Bold) or sans(W_.Bold)
			local v = T{p = card, t = tostring(s.Value or ""), f = face, s = 24, c = s.Green and "accent" or "text", pos = UDim2.fromOffset(x, 33), sz = UDim2.new(1, -x - 8, 0, 32)}
			local tag
			local function place() if tag then tag.Position = UDim2.fromOffset(x + measure(v.Text, face, 24) + 8, 44) end end
			if s.Tag then
				tag = T{p = card, t = s.Tag, f = sans(W_.Medium), s = 10, c = "accent", sz = UDim2.fromOffset(60, 14)}
				place()
			end
			StatLabels[s.Key] = {label = v, dot = dotObj, place = place}
			if s.Auto == "timer" then
				local t0 = os.clock()
				task.spawn(function()
					while Gui.Parent do
						local sec = math.floor(os.clock() - t0)
						setStat(s.Key, string.format("%02d:%02d:%02d", sec // 3600, (sec // 60) % 60, sec % 60))
						task.wait(1)
					end
				end)
			elseif s.Auto == "ping" then
				task.spawn(function()
					while Gui.Parent do
						local ok, ping = pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
						if ok and ping then
							ping = math.floor(ping + 0.5)
							local col = ping < 80 and C.ok or (ping < 160 and C.warn or C.bad)
							local sl = StatLabels[s.Key]
							sl.label.Text = tostring(ping); sl.label.TextColor3 = col
							if sl.dot then sl.dot.BackgroundColor3 = col end
						end
						task.wait(1)
					end
				end)
			end
		end

		if opts.Game ~= false then
			local GameSlot, GameCard, gcLine = Home.Left:Raw(218)
			hoverStroke(GameSlot, gcLine, "cardLine", "btnHoverLine")
			icon(GameCard, "gamepad-2", 16, "sub", UDim2.fromOffset(14, 18))
			T{p = GameCard, t = "Current Game", f = sans(W_.SemiBold), s = 13, pos = UDim2.fromOffset(38, 14), sz = UDim2.fromOffset(150, 24)}
			local Badge = new("Frame", {Size = UDim2.fromOffset(86, 22), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 15), Bg = "badgeBg", BorderSizePixel = 0, Parent = GameCard},
				{round("full"), stroke("badgeLine", 1)})
			local BDot = new("Frame", {Size = UDim2.fromOffset(6, 6), Position = UDim2.fromOffset(12, 8), Bg = "accent", BorderSizePixel = 0, Parent = Badge}, {round("full")})
			T{p = Badge, t = "Attached", f = mono(W_.Medium), s = 11, c = "accent", pos = UDim2.fromOffset(25, 0), sz = UDim2.new(1, -28, 1, 0)}
			task.spawn(function()
				while BDot.Parent do
					tween(BDot, 1, {BackgroundTransparency = 0.65}); task.wait(1)
					tween(BDot, 1, {BackgroundTransparency = 0}); task.wait(1)
				end
			end)
			local Cover = new("ImageLabel", {
				Size = UDim2.new(1, -28, 0, 156), Position = UDim2.fromOffset(14, 48), BackgroundColor3 = Color3.new(1, 1, 1),
				Image = opts.GameImage or ("rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=512&h=512"),
				ScaleType = Enum.ScaleType.Crop, BorderSizePixel = 0, ClipsDescendants = true, Parent = GameCard,
			}, {round(L.R_COVER)})
			local cg = new("UIGradient", {Rotation = 90, Parent = Cover})
			themed(function() cg.Color = ColorSequence.new(C.coverA, C.coverB) end)
			new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = Cover},
				{round(L.R_COVER), new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 0.88), NumberSequenceKeypoint.new(1, 0.1),
				})})})
			local Tag = new("Frame", {Size = UDim2.fromOffset(56, 18), Position = UDim2.fromOffset(12, 96), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.3, BorderSizePixel = 0, Parent = Cover},
				{round(5), stroke(Color3.new(1, 1, 1), 1, 0.9)})
			T{p = Tag, t = "ROBLOX", f = mono(W_.Medium), s = 10, c = rgb(232, 235, 242), xa = Enum.TextXAlignment.Center}
			local GameTitle = T{p = Cover, t = opts.GameName or "Loading...", f = sans(W_.Bold), s = 20, c = Color3.new(1, 1, 1), pos = UDim2.fromOffset(12, 118), sz = UDim2.new(1, -24, 0, 28)}
			if not opts.GameName then
				task.spawn(function()
					local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
					GameTitle.Text = (ok and info and info.Name) or "Unknown Game"
				end)
			end
		end
		return Home
	end

	-- หน้า Settings สำเร็จรูป: ธีม / ความโปร่ง / ขนาด / ปุ่มลอย / Config / เครื่องมือช่วย
	function Window:AddSettings(opts)
		opts = opts or {}
		local name = opts.Name or CFG.SettingsTab
		CFG.SettingsTab = name
		local st = addTab(name, opts.Icon or "settings")

		-- ซ้าย: หน้าตา + Config
		local ap = st.Left:Group("Appearance", "palette")
		ap:ThemePicker()
		ap:Slider{Name = "Transparency", Flag = "__ui_glass", Help = "ความโปร่งของพื้นหลัง การ์ด และปุ่ม", Min = 0, Max = 80, Step = 5, Default = math.floor(Glass * 100 + 0.5), Suffix = "%",
			Callback = function(v) setGlass(v / 100) end}
		ap:Toggle{Name = "Snowfall", Flag = "__ui_snow", Help = "หิมะตกช้าๆ (เฉพาะธีม Winter)", Default = true, Callback = function(v) snowOn = v; fxUpdate() end}
		ap:Toggle{Name = "Winter background", Flag = "__ui_bg", Help = "ภาพพื้นหลังของธีม Winter", Default = true, Callback = function(v) bgOn = v; fxUpdate() end}
		ap:Toggle{Name = "Frost effects", Flag = "__ui_deco", Help = "แสงออโรร่า/ขอบกระจก (Winter) และแสงนวลขาวดำ (Zenith)", Default = true, Callback = function(v) decoOn = v; fxUpdate() end}
		ap:Toggle{Name = "Window glow", Flag = "__ui_glow", Default = true, Callback = function(v) glowOn = v; ringsVisible(true) end}

		local cf = st.Left:Group("Config", "book-open")
		cf:Toggle{Name = "Auto-save settings", Help = "บันทึกค่าตั้งอัตโนมัติทุก 10 วินาที และตอนปิดหน้าต่าง (ไฟล์ autosave)", Default = State.autosave ~= false,
			Callback = function(v) State.autosave = v; saveState() end}
		cf:Toggle{Name = "Auto-load on start", Help = "โหลดไฟล์ Auto-load ที่ตั้งไว้ (หรือ autosave) ให้อัตโนมัติเมื่อเข้าเกมใหม่", Default = State.autoload ~= false,
			Callback = function(v) State.autoload = v; saveState() end}
		cf:ConfigManager{}

		-- ขวา: หน้าต่าง + เครื่องมือช่วย
		local win = st.Right:Group("Window", "sliders-horizontal")
		win:Slider{Name = "Window size", Flag = "__ui_scale", Help = "ขยาย/ย่อทั้งหน้าต่าง", Min = 0.6, Max = 1.5, Step = 0.05, Default = math.floor(Scale.Scale * 20 + 0.5) / 20,
			Callback = function(v) CFG.AutoScale = false; Scale.Scale = v; placeRoot(Root.Position.X.Offset, Root.Position.Y.Offset) end}
		local csInfo = win:InfoRow{Name = "Content size", Value = math.floor(CSV.v * 100 + 0.5) .. "%"}
		win:Label("ปรับเฉพาะข้างในฟังก์ชัน (ตัวอักษร ปุ่ม สไลเดอร์) กรอบหน้าต่างไม่ขยายตาม")
		local function showCS() csInfo.Set(math.floor(CSV.v * 100 + 0.5) .. "%") end
		win:ButtonRow{
			{Name = "เล็กลง", Icon = "chevron-down", Callback = function() setContentScale(CSV.v - 0.1); showCS() end},
			{Name = "ปกติ", Icon = "rotate-ccw", Callback = function() setContentScale(1); showCS() end},
			{Name = "ใหญ่ขึ้น", Icon = "chevron-up", Callback = function() setContentScale(CSV.v + 0.1); showCS() end},
		}
		win:Toggle{Name = "Floating button", Flag = "__ui_float", Help = "ปุ่มวงกลมลอย ลากย้ายได้ กดเพื่อเปิด/ปิดหน้าต่าง", Default = floatOn, Callback = function(v) setFloat(v) end}
		win:Keybind{Name = "Toggle key", Flag = "__ui_togglekey", Help = "ปุ่มซ่อน/แสดงหน้าต่าง", Default = CFG.ToggleKey, OnChange = function(k) if k then CFG.ToggleKey = k end end}
		win:ButtonRow{
			{Name = "Reset position", Icon = "rotate-ccw", Callback = function() Root.Position = UDim2.fromScale(0.5, 0.5); State.pos = nil; saveState() end},
			{Name = "Unload", Icon = "power", Style = "danger", Callback = function() Gui:Destroy() end},
		}

		local LP = Players.LocalPlayer
		local afkConn, rejoinConn, fpsSaved
		local function rejoin()
			pcall(function()
				local TS = game:GetService("TeleportService")
				if #Players:GetPlayers() <= 1 then
					LP:Kick("\nRejoining...")
					task.wait()
					TS:Teleport(game.PlaceId, LP)
				else
					TS:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
				end
			end)
		end
		local function setAntiAfk(v)
			if afkConn then afkConn:Disconnect(); afkConn = nil end
			if v then
				afkConn = LP.Idled:Connect(function()
					pcall(function()
						local vu = game:GetService("VirtualUser")
						vu:CaptureController()
						vu:ClickButton2(Vector2.new())
					end)
				end)
				table.insert(conns, afkConn)
			end
		end
		local function setAutoRejoin(v)
			if rejoinConn then rejoinConn:Disconnect(); rejoinConn = nil end
			if v then
				local ok = pcall(function()
					local overlay = game:GetService("CoreGui").RobloxPromptGui.promptOverlay
					rejoinConn = overlay.ChildAdded:Connect(function(c)
						if c.Name == "ErrorPrompt" then task.wait(2); rejoin() end
					end)
					table.insert(conns, rejoinConn)
				end)
				if not ok then notify{Title = "Auto-rejoin", Content = "Executor นี้เข้าถึง CoreGui ไม่ได้ ใช้ฟีเจอร์นี้ไม่ได้", Type = "warning"} end
			end
		end
		local function setBoost(v)
			pcall(function()
				local Lighting = game:GetService("Lighting")
				if v then
					fpsSaved = fpsSaved or {shadows = Lighting.GlobalShadows, q = settings().Rendering.QualityLevel}
					Lighting.GlobalShadows = false
					settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
				elseif fpsSaved then
					Lighting.GlobalShadows = fpsSaved.shadows
					settings().Rendering.QualityLevel = fpsSaved.q
				end
			end)
		end
		local function hop()
			notify{Title = "Server hop", Content = "กำลังหาเซิร์ฟเวอร์ใหม่...", Duration = 2}
			task.spawn(function()
				local ok, data = pcall(function()
					return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
				end)
				if ok and type(data) == "table" and type(data.data) == "table" then
					for _, sv in ipairs(data.data) do
						if sv.id ~= game.JobId and sv.playing and sv.maxPlayers and sv.playing < sv.maxPlayers - 1 then
							pcall(function() game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, sv.id, LP) end)
							return
						end
					end
				end
				notify{Title = "Server hop", Content = "หาเซิร์ฟเวอร์ที่ว่างไม่เจอ ลองใหม่อีกครั้ง", Type = "warning"}
			end)
		end
		local ut = st.Right:Group("Utilities", "zap")
		ut:Toggle{Name = "Anti-AFK", Flag = "__ui_antiafk", Description = "กันโดนเตะเพราะไม่ขยับ", Default = true, Callback = setAntiAfk}
		ut:Toggle{Name = "Auto-rejoin", Flag = "__ui_autorejoin", Description = "เข้าเกมใหม่เองเมื่อหลุด/โดนเตะ", Default = false, Callback = setAutoRejoin}
		ut:Toggle{Name = "FPS boost", Flag = "__ui_fpsboost", Description = "ปิดเงา ลดคุณภาพกราฟิก", Default = false, Callback = setBoost}
		ut:ButtonRow{
			{Name = "Rejoin", Icon = "refresh-cw", Callback = rejoin},
			{Name = "Server hop", Icon = "play", Callback = hop},
		}
		ut:ButtonRow{
			{Name = "Copy JobId", Callback = function() notify{Title = "Copy", Content = copyText(tostring(game.JobId)) and "คัดลอก JobId แล้ว" or "Executor ไม่รองรับการคัดลอก", Duration = 2} end},
			{Name = "Copy PlaceId", Callback = function() notify{Title = "Copy", Content = copyText(tostring(game.PlaceId)) and "คัดลอก PlaceId แล้ว" or "Executor ไม่รองรับการคัดลอก", Duration = 2} end},
		}
		setAntiAfk(true)
		return st
	end

	-- หน้าโหลดตอนเริ่มสคริปต์
	local function buildLoader()
		local back = new("TextButton", {
			Name = "LoaderBack", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1,
			Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 480, Parent = Gui,
		})
		local blur
		pcall(function()
			blur = Instance.new("BlurEffect")
			blur.Name = "ZenithUIBlur"; blur.Size = 0
			blur.Parent = game:GetService("Lighting")
		end)
		Gui.Destroying:Connect(function() if blur then pcall(function() blur:Destroy() end) end end)
		tween(back, 0.35, {BackgroundTransparency = 0.45})
		if blur then tween(blur, 0.4, {Size = 14}) end

		local PW, PH = 360, 232
		local panel = new("CanvasGroup", {
			Size = UDim2.fromOffset(PW, PH), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Bg = "card", BorderSizePixel = 0, GroupTransparency = 1, ZIndex = 500, Parent = Gui,
		}, {round(18), stroke("btnHoverLine", 1.2)})
		local us = mirrorScale(panel)
		local base = us.Scale
		us.Scale = base * 0.94

		-- ปกค่าย
		local cover = new("Frame", {Size = UDim2.new(1, 0, 0, 110), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ClipsDescendants = true, Parent = panel})
		local cg = new("UIGradient", {Rotation = 35, Parent = cover})
		themed(function() cg.Color = ColorSequence.new(C.coverA, C.coverB) end)
		local coverImg = new("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 1, Image = "", Parent = cover})
		if CFG.Cover ~= nil and CFG.Cover ~= "" then
			resolveImage(CFG.Cover, function(u) coverImg.Image = u; tween(coverImg, 0.5, {ImageTransparency = 0}) end)
		end
		new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = cover},
			{new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.82), NumberSequenceKeypoint.new(0.55, 0.5), NumberSequenceKeypoint.new(1, 0.04),
			})})})

		local box = new("ImageLabel", {
			Size = UDim2.fromOffset(46, 46), Position = UDim2.fromOffset(18, 86), Bg = "tabOn", Image = CFG.Logo,
			ScaleType = Enum.ScaleType.Crop, BorderSizePixel = 0, Parent = panel,
		}, {round(12), stroke("btnHoverLine", 1.5)})
		if CFG.Logo == "" then
			local lg = new("UIGradient", {Rotation = 45, Parent = box})
			themed(function() lg.Color = ColorSequence.new(C.logoA, C.logoB) end)
			T{p = box, t = string.sub(CFG.Title, 1, 1), f = mono(W_.Bold), s = 19, xa = Enum.TextXAlignment.Center}
		end
		local brand = T{p = panel, t = CFG.Brand, f = sans(W_.Bold), s = 17, pos = UDim2.fromOffset(76, 94), sz = UDim2.fromOffset(266, 24)}
		new("UIGradient", {Color = ColorSequence.new(rgb(255, 255, 255), rgb(150, 150, 158)), Rotation = 0, Parent = brand})
		local status = T{p = panel, t = "Loading...", f = sans(W_.Medium), s = 11, c = "mute", pos = UDim2.fromOffset(76, 118), sz = UDim2.fromOffset(266, 16)}

		local track = new("Frame", {Size = UDim2.fromOffset(PW - 36, 6), Position = UDim2.fromOffset(18, 158), Bg = "off", BorderSizePixel = 0, ClipsDescendants = true, Parent = panel}, {round("full")})
		local fill = new("Frame", {Size = UDim2.fromScale(0, 1), Bg = "accent", BorderSizePixel = 0, Parent = track},
			{round("full"), new("UIGradient", {Color = ColorSequence.new(rgb(104, 104, 110), rgb(255, 255, 255))})})
		local shine = new("Frame", {Size = UDim2.new(0, 70, 1, 0), Position = UDim2.new(0, -80, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 2, Parent = track},
			{new("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)})})})
		local pct = T{p = panel, t = "0%", f = mono(W_.Medium), s = 11, c = "sub", xa = Enum.TextXAlignment.Right, pos = UDim2.fromOffset(PW - 18 - 60, 170), sz = UDim2.fromOffset(60, 16)}
		local tips = CFG.LoadingTips or {
			"ลากแถบด้านบนเพื่อย้ายหน้าต่าง",
			"ปุ่มวงกลมสีเหลืองย่อหน้าต่างเป็นแถบเล็ก",
			"ปรับขนาดข้างในฟังก์ชันได้ที่ Settings > Content size",
			"กดไอคอนค้นหาด้านบนเพื่อหาฟังก์ชันได้เร็ว",
		}
		local tip = T{p = panel, t = tips[1], f = sans(W_.Regular), s = 10, c = "mute", pos = UDim2.fromOffset(18, 170), sz = UDim2.fromOffset(PW - 36 - 66, 16)}
		tip.TextTruncate = Enum.TextTruncate.AtEnd
		new("Frame", {Size = UDim2.new(1, -36, 0, 1), Position = UDim2.fromOffset(18, 196), Bg = "cardLine", BackgroundTransparency = 0.5, BorderSizePixel = 0, Parent = panel})
		T{p = panel, t = "Zenith UI v" .. Library.Version, f = mono(W_.Medium), s = 9, c = "mute", pos = UDim2.fromOffset(18, 204), sz = UDim2.fromOffset(160, 16)}
		T{p = panel, t = CFG.Title, f = mono(W_.Bold), s = 9, c = "mute", xa = Enum.TextXAlignment.Right, pos = UDim2.fromOffset(PW - 18 - 120, 204), sz = UDim2.fromOffset(120, 16)}

		local alive = true
		task.spawn(function()
			while alive and panel.Parent do
				shine.Position = UDim2.new(0, -80, 0, 0)
				tweenE(shine, 1.1, {Position = UDim2.new(1, 10, 0, 0)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
				task.wait(1.4)
			end
		end)
		task.spawn(function()
			local n = 1
			while alive and panel.Parent do
				task.wait(1.8)
				if not alive then break end
				n = n % #tips + 1
				tip.Text = tips[n]
			end
		end)

		tweenE(panel, 0.3, {GroupTransparency = 0}, Enum.EasingStyle.Quint)
		tweenE(us, 0.35, {Scale = base}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		local obj = {}
		function obj.set(p, text)
			p = math.clamp(p or 0, 0, 1)
			tweenE(fill, 0.3, {Size = UDim2.fromScale(p, 1)}, Enum.EasingStyle.Quint)
			pct.Text = math.floor(p * 100 + 0.5) .. "%"
			if text then status.Text = text end
		end
		function obj.hide()
			alive = false
			tween(panel, 0.3, {GroupTransparency = 1})
			tween(us, 0.3, {Scale = base * 0.96})
			tween(back, 0.35, {BackgroundTransparency = 1})
			if blur then tween(blur, 0.35, {Size = 0}) end
			task.delay(0.45, function()
				pcall(function() panel:Destroy() end)
				pcall(function() back:Destroy() end)
				if blur then pcall(function() blur:Destroy() end) end
			end)
		end
		return obj
	end

	-- เปิดตัวแบบนุ่มๆ: (หน้าโหลด) แล้วหน้าต่างกางออกจากกึ่งกลาง
	task.spawn(function()
		Root.Visible = false
		if CFG.Loading then
			loader = buildLoader()
			if CFG.LoadingManual then
				while not finishRequested and Gui.Parent do task.wait(0.05) end
			else
				local steps = CFG.LoadingSteps or {"Loading assets", "Building interface", "Applying settings", "Almost ready"}
				for idx, text in ipairs(steps) do
					if not Gui.Parent then return end
					loader.set(idx / (#steps + 1), text)
					task.wait((CFG.LoadingTime or 1.6) / #steps)
				end
			end
			if not Gui.Parent then return end
			loader.set(1, "Ready")
			task.wait(0.35)
			loader.hide()
			task.wait(0.3)
			loader = nil
		end
		if not Gui.Parent then return end
		ready = true
		uiLive = true
		if State.autoload ~= false then
			local target = resolveAutoloadFile()
			if target and cfgLoad(target) then
				notify{Title = CFG.Brand, Content = "โหลดค่าตั้ง " .. target .. " แล้ว", Type = "success", Duration = 2.5}
			end
		end
		Gui.Destroying:Connect(function()
			if State.autosave ~= false and uiLive then pcall(cfgSave, "autosave") end
		end)
		if savedTab and Tabs[savedTab] then select_(savedTab) end
		for _, pg in pairs(Pages) do if pg.Sync then pg.Sync() end end
		foldOpen()
		if floatOn then buildFloat(); FloatBtn.Visible = true end
		task.spawn(function()
			while Gui.Parent do
				task.wait(10)
				if State.autosave ~= false and uiLive then pcall(cfgSave, "autosave") end
			end
		end)
	end)

	return Window
end

return Library
