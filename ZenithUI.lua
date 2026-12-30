--[[
	Zenith Lite UI Library — Exact 1:1 Pixel Port of zenith_altemis_v3.html
	Built on ZenithUI architecture (Root > Main > Inner + ZIndex 100 Border + glowRings)
	Every hex color, alpha, radius, height, padding & ratio matched directly to the website CSS.

	================================================================
	คู่มือการใช้งาน ZenithUI (อ่านบน GitHub)
	================================================================

	[การใช้งานหน้าต่าง UI]
	- เปิด / ปิดหน้าต่าง: กดปุ่ม RightControl บนคีย์บอร์ด (เปลี่ยนได้ด้วย opts.ToggleKey)
	  ส่วนมือถือให้ตั้ง FloatButton = true เพื่อให้มีปุ่มลอย
	- เปลี่ยนหน้า: แตะชื่อแท็บเพื่อสลับหน้า ถ้าแท็บถูกซ่อนตอนเลื่อนลง ให้เลื่อนกลับขึ้นด้านบน
	- ปรับหน้าตา: เปลี่ยนธีม ขนาด และรูปแบบยูไอได้ที่แท็บ Settings

	[สำหรับคนเขียนสคริปต์]
	1. โหลดไลบรารี
	   local Zenith = loadstring(game:HttpGet("ลิงก์ raw จาก GitHub"))()

	2. สร้างหน้าต่าง
	   local Window = Zenith:CreateWindow({
	       Name = "MyHub",
	       Title = "MY HUB",
	       -- Badge = "Lite",
	       -- Theme = "Classic", -- Classic | Halloween | Christmas | Hacker | Xianxia
	       -- ToggleKey = Enum.KeyCode.RightControl,
	       -- FloatButton = true,
	       -- AutoHome = true,
	       -- AutoSettings = true,
	   })

	3. สร้างแท็บและกล่อง (Section)
	   local Tab = Window:AddTab("ทั่วไป", "home")
	   local Box = Tab:AddSection("หลัก")

	4. เพิ่มคอนโทรลต่าง ๆ
	   - ข้อความ:
	     Box:AddLabel("ข้อความบรรทัดเดียวหรือหลายบรรทัด")
	     Box:AddParagraph("หัวข้อ", "รายละเอียด")

	   - ปุ่ม:
	     Box:AddButton({ Title = "กดฉัน", Callback = function() end })

	   - สวิตช์:
	     Box:AddToggle({ Title = "เปิดใช้", Default = false, Flag = "on", Callback = function(v) end })

	   - สไลเดอร์:
	     Box:AddSlider({ Title = "ค่า", Min = 0, Max = 100, Default = 50, Step = 1, Suffix = "", Callback = function(v) end })

	   - ตัวเลือก (Dropdown):
	     Box:AddDropdown({ Title = "โหมด", Options = {"A", "B"}, Default = "A", Multi = false, Callback = function(v) end })

	   - ช่องกรอกข้อความ:
	     Box:AddInput({ Title = "ชื่อ", Default = "", Placeholder = "พิมพ์ที่นี่...", Callback = function(text) end })

	   - ปุ่มลัด (Keybind):
	     Box:AddKeybind({ Title = "ปุ่มลัด", Default = Enum.KeyCode.F, Callback = function(key) end })

	   - แจ้งเตือน (Notify):
	     Window:Notify({ Title = "หัวข้อ", Content = "ข้อความ", Type = "info", Duration = 3 })
	     -- Type: "info" | "success" | "warning" | "error"

	[บันทึกค่าและปัญหาที่พบบ่อย]
	- บันทึกค่า: ใส่ Flag ที่ไม่ซ้ำกันให้แต่ละตัว แล้วใช้ Window:SaveConfig("ชื่อ") และ Window:LoadConfig("ชื่อ")
	  (ตัวรันต้องรองรับ writefile / readfile / isfile)
	- Callback ไม่ทำงานตอนเปิด: ค่า Default จะไม่เรียก Callback เอง จะเรียกเมื่อผู้ใช้เปลี่ยนค่า หรือโหลดคอนฟิก
	- โหลดไม่ขึ้น: ตรวจว่าลิงก์เป็น raw.githubusercontent.com และ repo เป็นสาธารณะ แล้วดูข้อความสีแดงในคอนโซล (F9)
	================================================================
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")

local LP = Players.LocalPlayer
local TOUCH = UIS.TouchEnabled and not UIS.KeyboardEnabled
local W_ = Enum.FontWeight

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function sans(w) return Font.new("rbxasset://fonts/families/BuilderSans.json", w or W_.Medium) end
local function mono(w) return Font.new("rbxasset://fonts/families/RobotoMono.json", w or W_.Medium) end

local function tweenE(o, t, p, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), p)
	tw:Play()
	return tw
end
local function tween(o, t, p) return tweenE(o, t, p) end

local function round(r)
	local c = Instance.new("UICorner")
	c.CornerRadius = (r == "full") and UDim.new(0.5, 0) or UDim.new(0, r)
	return c
end

local function measure(text, face, size)
	local ok, res = pcall(function()
		local p = Instance.new("GetTextBoundsParams")
		p.Text, p.Font, p.Size, p.Width = text, face, size, 10000
		return TextService:GetTextBoundsAsync(p).X
	end)
	return ok and res or (#text * size * 0.56)
end

local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function isMove(i)
	return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end
local function getParent()
	local ok, ui = pcall(function() return gethui and gethui() end)
	if ok and ui then return ui end
	ok, ui = pcall(function() return game:GetService("CoreGui") end)
	if ok and ui then return ui end
	return LP:WaitForChild("PlayerGui")
end

-- Lucide 48px sprite sheets (exact IDs from ZenithUI)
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
	["bell"] = {16898612819, 820, 257}, ["info"] = {16898613509, 612, 869}, ["star"] = {16898613777, 967, 147},
	["circle-help"] = {16898613044, 820, 257}, ["list"] = {16898613509, 869, 808}, ["book-open"] = {16898612819, 820, 355},
}

-- Exact 1:1 CSS palette from zenith_altemis_v3.html
local THEMES = {
	Classic = {
		winA = rgb(16, 18, 22), winB = rgb(11, 13, 16),       -- #101216 -> #0b0d10
		row = rgb(255, 255, 255), rowTr = 0.968,              -- rgba(255,255,255,0.032)
		sec = rgb(255, 255, 255), secTr = 0.975,              -- rgba(255,255,255,0.025)
		line = rgb(255, 255, 255), lineTr = 0.952,            -- rgba(255,255,255,0.065)
		divider = rgb(255, 255, 255), divTr = 0.955,          -- faded subtle divider
		tabOn = rgb(255, 255, 255), tabOnTr = 0.915,          -- rgba(255,255,255,0.085)
		tabLine = rgb(255, 255, 255), tabLineTr = 0.86,       -- rgba(255,255,255,0.14)
		border = rgb(255, 255, 255), borderTr = 0.91,         -- rgba(255,255,255,0.09)
		glow = rgb(255, 255, 255),
		text = rgb(243, 244, 246),                            -- #f3f4f6
		sub = rgb(158, 166, 179),                             -- #9ea6b3
		mute = rgb(97, 105, 118),                             -- #616976
		accent = rgb(229, 231, 235),                          -- #e5e7eb
		accentFg = rgb(11, 13, 16),                           -- #0b0d10
		ok = rgb(52, 211, 153),                               -- #34d399
		dotGreen = rgb(34, 197, 94), dotAmber = rgb(245, 158, 11), dotRed = rgb(239, 68, 68),
	},
	Halloween = {
		winA = rgb(20, 16, 30), winB = rgb(15, 12, 22),       -- #14101e -> #0f0c16
		row = rgb(255, 255, 255), rowTr = 0.962,
		sec = rgb(255, 255, 255), secTr = 0.97,
		line = rgb(255, 255, 255), lineTr = 0.925,
		divider = rgb(255, 255, 255), divTr = 0.92,
		tabOn = rgb(251, 146, 60), tabOnTr = 0.86,
		tabLine = rgb(251, 146, 60), tabLineTr = 0.58,
		border = rgb(255, 255, 255), borderTr = 0.91,
		glow = rgb(249, 115, 22),
		text = rgb(250, 245, 255), sub = rgb(184, 168, 207), mute = rgb(118, 102, 143),
		accent = rgb(251, 146, 60), accentFg = rgb(28, 13, 3), ok = rgb(74, 222, 128),
		dotGreen = rgb(34, 197, 94), dotAmber = rgb(245, 158, 11), dotRed = rgb(239, 68, 68),
	},
	Christmas = {
		winA = rgb(17, 27, 24), winB = rgb(12, 20, 18),       -- #111b18 -> #0c1412
		row = rgb(255, 255, 255), rowTr = 0.964,
		sec = rgb(255, 255, 255), secTr = 0.972,
		line = rgb(255, 255, 255), lineTr = 0.925,
		divider = rgb(255, 255, 255), divTr = 0.92,
		tabOn = rgb(243, 210, 122), tabOnTr = 0.87,
		tabLine = rgb(243, 210, 122), tabLineTr = 0.64,
		border = rgb(255, 255, 255), borderTr = 0.91,
		glow = rgb(74, 222, 128),
		text = rgb(242, 251, 246), sub = rgb(158, 189, 176), mute = rgb(93, 126, 112),
		accent = rgb(243, 210, 122), accentFg = rgb(26, 21, 6), ok = rgb(74, 222, 128),
		dotGreen = rgb(34, 197, 94), dotAmber = rgb(245, 158, 11), dotRed = rgb(239, 68, 68),
	},
	Hacker = {
		winA = rgb(9, 21, 14), winB = rgb(6, 14, 9),          -- #09150e -> #060e09
		row = rgb(34, 197, 94), rowTr = 0.955,
		sec = rgb(34, 197, 94), secTr = 0.968,
		line = rgb(34, 197, 94), lineTr = 0.84,
		divider = rgb(34, 197, 94), divTr = 0.86,
		tabOn = rgb(34, 197, 94), tabOnTr = 0.85,
		tabLine = rgb(34, 197, 94), tabLineTr = 0.55,
		border = rgb(34, 197, 94), borderTr = 0.82,
		glow = rgb(34, 197, 94),
		text = rgb(236, 253, 245), sub = rgb(134, 239, 172), mute = rgb(66, 130, 90),
		accent = rgb(34, 197, 94), accentFg = rgb(3, 21, 9), ok = rgb(74, 222, 128),
		dotGreen = rgb(34, 197, 94), dotAmber = rgb(245, 158, 11), dotRed = rgb(239, 68, 68),
	},
	Xianxia = {
		winA = rgb(22, 16, 18), winB = rgb(11, 8, 9),          -- Crimson Jade Obsidian (#161012 -> #0b0809)
		row = rgb(255, 240, 232), rowTr = 0.962,
		sec = rgb(255, 240, 232), secTr = 0.970,
		line = rgb(232, 198, 117), lineTr = 0.84,
		divider = rgb(232, 198, 117), divTr = 0.88,
		tabOn = rgb(232, 198, 117), tabOnTr = 0.85,
		tabLine = rgb(232, 198, 117), tabLineTr = 0.56,
		border = rgb(232, 198, 117), borderTr = 0.72,
		glow = rgb(190, 46, 56),
		text = rgb(250, 245, 240), sub = rgb(199, 181, 176), mute = rgb(138, 117, 112),
		accent = rgb(232, 198, 117), accentFg = rgb(20, 11, 12), ok = rgb(82, 209, 160),
		dotGreen = rgb(34, 197, 94), dotAmber = rgb(245, 158, 11), dotRed = rgb(239, 68, 68),
	},
}

-- Uploaded Roblox decal IDs (empty = still processing on Roblox Creator Hub)
-- Use rbxthumb://type=Asset so BOTH Decal IDs & Image IDs load cleanly in ImageLabel!
local function assetThumb(id, w, h)
	return string.format("rbxthumb://type=Asset&id=%s&w=%d&h=%d", tostring(id), w or 420, h or 420)
end
local THEME_ASSETS = {
	XianxiaBG = assetThumb("80605128057972", 420, 420),      -- Fang Yuan transparent cutout
	XianxiaLantern = assetThumb("112546958766207", 420, 420), -- Single crimson-gold palace lantern
	ClassicStar = assetThumb("138252695505516", 420, 420),    -- Metallic 4-point star sparkle
	ChristmasHolly = assetThumb("120165452790737", 420, 420), -- Holly sprig corner ornament
	HalloweenMoon = assetThumb("79912694756279", 420, 420),   -- Crescent moon & bats
	HackerDiamond = assetThumb("94938334593439", 420, 420),   -- Emerald neon cyber diamond
}

local THEME_META = {
	Classic = {"star", "Obsidian black & white"},
	Halloween = {"moon", "Amber glow & violet night"},
	Christmas = {"snowflake", "Pine green & warm gold"},
	Hacker = {"terminal", "Emerald Matrix cyber"},
	Xianxia = {"flame", "Crimson jade & gold"},
}
local THEME_ORDER = {"Classic", "Halloween", "Christmas", "Hacker", "Xianxia"}

local Library = {Version = "1.0.0", Themes = THEMES, ThemeMeta = THEME_META, ThemeOrder = THEME_ORDER, Assets = THEME_ASSETS, Icons = LUCIDE}
function Library.Lock()
	return Library
end
function Library.Unlock()
	return Library
end
function Library.ResolveUrl(url)
	local s = tostring(url or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if s ~= "" and not s:match("^https?://") then s = "https://" .. s end
	return s
end

-- Register custom theme (inherits missing keys from Classic)
function Library.AddTheme(name, palette, meta)
	local full = {}
	for k, v in pairs(THEMES.Classic) do full[k] = v end
	for k, v in pairs(palette or {}) do full[k] = v end
	if not THEMES[name] then table.insert(THEME_ORDER, name) end
	THEMES[name] = full
	THEME_META[name] = meta or {"star", "Custom theme"}
end

-- Cross-executor clipboard helper
function Library.CopyText(t)
	local fn = setclipboard or toclipboard or (syn and syn.write_clipboard)
	if fn then return (pcall(fn, tostring(t))) end
	return false
end

-- Config share codes: "ZUI1:" + Base64(JSON) (100% compatible with ZenithUI)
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
	code = tostring(code or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if code:sub(1, 5) ~= "ZUI1:" then return nil, "Invalid share code (must start with ZUI1:)" end
	local ok, data = pcall(function() return HttpService:JSONDecode(b64decode(code:sub(6))) end)
	if not ok or type(data) ~= "table" then return nil, "Could not decode share code (corrupted or incomplete)" end
	return data
end

-- Cached Decal/Image ID resolver (supports numeric IDs, rbxassetid://, rbxthumb://, http)
local imgCache = {}
function Library.ResolveImage(id, cb)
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

-- Exact website ratio: 800 x 530 = 1.509:1 -> scaled cleanly to 720 x 477 (or auto-fit on mobile)
local L = {
	W = 700, H = 450,
	TOP = 52,     -- dialed -4%
	NAV = 45,     -- dialed -5%
	FOOT = 34,
	PAD = 20,
	R_WIN = 15,
	R_TAB = 9,
	R_CARD = 11,
}

----------------------------------------------------------------
-- PUBLIC ELEMENT API
-- อยู่นอก CreateWindow เพื่อไม่ให้ชนลิมิต local ของ Luau
----------------------------------------------------------------
local function installElements(X)
	local Window, CFG, C = X.Window, X.CFG, X.C
	local new, T, stroke, icon, themed, bind = X.new, X.T, X.stroke, X.icon, X.themed, X.bind

	local function fire(cb, ...)
		if type(cb) ~= "function" then return end
		local args = table.pack(...)
		task.spawn(function()
			local ok, err = pcall(cb, table.unpack(args, 1, args.n))
			if not ok then warn("[ZenithUI Callback]", err) end
		end)
	end

	local function vlist(gap)
		return new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, gap)})
	end

	-- ข้อความหลายบรรทัด สูงตามเนื้อหา
	local function wrapText(parent, order, text, size, color)
		local l = T{p = parent, t = text, f = sans(W_.Regular), s = size, c = color, ya = Enum.TextYAlignment.Top, sz = UDim2.new(1, 0, 0, 0)}
		l.LayoutOrder = order
		l.AutomaticSize = Enum.AutomaticSize.Y
		l.TextWrapped = true
		return l
	end

	local function makeSection(page, title, iconName)
		page._order = (page._order or 0) + 1
		local card = new("Frame", {
			LayoutOrder = page._order, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			Bg = "sec", Tr = "secTr", BorderSizePixel = 0, Parent = page.Scroller,
		}, {
			round(L.R_CARD), stroke("line", 1, C.lineTr), vlist(6),
			new("UIPadding", {PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}),
		})
		local Sec, order = {Frame = card}, 0
		local function nextOrder() order += 1; return order end

		if title and title ~= "" then
			local head = new("Frame", {LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Parent = card})
			icon(head, iconName or "list", 14, "accent", UDim2.fromScale(0, 0.5), Vector2.new(0, 0.5))
			T{p = head, t = title, f = sans(W_.Bold), s = 12.5, c = "text", pos = UDim2.fromOffset(22, 0), sz = UDim2.new(1, -22, 1, 0)}
		end

		local function row(height, class)
			local props = {LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 1, Parent = card}
			if class == "TextButton" then props.Text = ""; props.AutoButtonColor = false end
			return new(class or "Frame", props)
		end

		local function register(o, obj)
			if o.Flag then Window.RegisterFlag(o.Flag, obj, obj.Get, obj.Set) end
			return obj
		end

		function Sec:AddLabel(text)
			local l = wrapText(card, nextOrder(), tostring(text or ""), 11.4, "text")
			return {Set = function(v) l.Text = tostring(v) end, Get = function() return l.Text end}
		end

		function Sec:AddParagraph(head, body)
			local box = new("Frame", {LayoutOrder = nextOrder(), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = card}, {vlist(3)})
			local h = wrapText(box, 1, tostring(head or ""), 11.8, "accent")
			h.FontFace = sans(W_.SemiBold)
			local b = wrapText(box, 2, tostring(body or ""), 11, "sub")
			return {Set = function(v) b.Text = tostring(v) end, Get = function() return b.Text end}
		end

		function Sec:AddButton(o)
			o = o or {}
			local b = row(32, "TextButton")
			b.BackgroundTransparency = 0.92
			b.BackgroundColor3 = Color3.new(1, 1, 1)
			round(8).Parent = b
			stroke("line", 1, C.lineTr).Parent = b
			local l = T{p = b, t = o.Title or "Button", f = sans(W_.SemiBold), s = 11.4, c = "text", xa = Enum.TextXAlignment.Center}
			b.MouseButton1Click:Connect(function() fire(o.Callback) end)
			return {SetTitle = function(v) l.Text = tostring(v) end, Fire = function() fire(o.Callback) end}
		end

		function Sec:AddToggle(o)
			o = o or {}
			local state = (o.Default == true)
			local b = row(36, "TextButton")
			T{p = b, t = o.Title or "Toggle", f = sans(W_.Medium), s = 11.5, c = "text", sz = UDim2.new(1, -52, 1, 0)}
			local tStr = stroke(state and C.accent or Color3.new(1, 1, 1), 1, state and 0.45 or 0.88)
			local track = new("Frame", {Size = UDim2.fromOffset(38, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), BorderSizePixel = 0, Parent = b}, {round("full"), tStr})
			local knob = new("Frame", {Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0, 0.5), BorderSizePixel = 0, Parent = track}, {round("full")})
			local function paintToggle(instant)
				local bg = state and C.accent or Color3.new(1, 1, 1)
				local bgTr = state and 0 or 0.90
				local kCol = state and C.accentFg or rgb(230, 234, 240)
				local kPos = UDim2.new(0, state and 21 or 3, 0.5, 0)
				tStr.Color = state and C.accent or Color3.new(1, 1, 1)
				tStr.Transparency = state and 0.45 or 0.88
				if instant then
					track.BackgroundColor3 = bg
					track.BackgroundTransparency = bgTr
					knob.BackgroundColor3 = kCol
					knob.Position = kPos
				else
					tween(track, 0.16, {BackgroundColor3 = bg, BackgroundTransparency = bgTr})
					tweenE(knob, 0.22, {Position = kPos, BackgroundColor3 = kCol}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				end
			end
			themed(function(instant) paintToggle(instant) end)
			local obj = {}
			function obj.Get() return state end
			function obj.Set(v, silent)
				state = v and true or false
				paintToggle(false)
				if not silent then fire(o.Callback, state) end
			end
			b.MouseButton1Click:Connect(function() obj.Set(not state) end)
			return register(o, obj)
		end

		function Sec:AddSlider(o)
			o = o or {}
			local minV, maxV = tonumber(o.Min) or 0, tonumber(o.Max) or 100
			local step = math.abs(tonumber(o.Step) or 1)
			if step == 0 then step = 1 end
			local suffix = o.Suffix or ""
			local function snap(v)
				v = math.floor((v - minV) / step + 0.5) * step + minV
				return math.clamp(tonumber(string.format("%.4f", v)), minV, maxV)
			end
			local value = snap(tonumber(o.Default) or minV)
			local box = row(46)
			T{p = box, t = o.Title or "Slider", f = sans(W_.Medium), s = 11.4, c = "text", sz = UDim2.new(1, -70, 0, 20)}
			local valLbl = T{p = box, f = mono(W_.Bold), s = 10.5, c = "sub", xa = Enum.TextXAlignment.Right, sz = UDim2.fromOffset(66, 20), ap = Vector2.new(1, 0), pos = UDim2.fromScale(1, 0)}
			local hit = new("TextButton", {Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 22), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = box})
			local bar = new("Frame", {Size = UDim2.new(1, -12, 0, 6), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88, BorderSizePixel = 0, Parent = hit}, {round("full")})
			local fill = new("Frame", {BorderSizePixel = 0, Bg = "accent", Parent = bar}, {round("full")})
			local function paintSlider()
				local pct = (value - minV) / math.max(maxV - minV, 1e-9)
				fill.Size = UDim2.fromScale(math.clamp(pct, 0, 1), 1)
				valLbl.Text = tostring(value) .. suffix
			end
			paintSlider()
			local obj = {}
			function obj.Get() return value end
			function obj.Set(v)
				local n = tonumber(v)
				if not n then return end
				n = snap(n)
				if n == value then return end
				value = n; paintSlider(); fire(o.Callback, value)
			end
			local dragging = false
			local function setX(x)
				local pct = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
				obj.Set(minV + pct * (maxV - minV))
			end
			hit.InputBegan:Connect(function(i)
				if isPress(i) then
					dragging = true
					page.Scroller.ScrollingEnabled = false -- กันหน้าเลื่อนตามนิ้วบนมือถือ
					setX(i.Position.X)
				end
			end)
			bind(UIS.InputChanged, function(i) if dragging and isMove(i) then setX(i.Position.X) end end)
			bind(UIS.InputEnded, function(i)
				if dragging and isPress(i) then dragging = false; page.Scroller.ScrollingEnabled = true end
			end)
			return register(o, obj)
		end

		function Sec:AddInput(o)
			o = o or {}
			local value = tostring(o.Default or "")
			local box = row(52)
			T{p = box, t = o.Title or "Input", f = sans(W_.Medium), s = 11.4, c = "text", sz = UDim2.new(1, 0, 0, 18)}
			local tb = new("TextBox", {
				Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 21), Text = value,
				PlaceholderText = o.Placeholder or "พิมพ์ที่นี่...", FontFace = sans(W_.Regular), TextSize = 11.2,
				Tx = "text", Bg = "row", Tr = "rowTr", ClearTextOnFocus = false, BorderSizePixel = 0, Parent = box,
			}, {round(8), stroke("line", 1, C.lineTr)})
			local obj = {}
			function obj.Get() return value end
			function obj.Set(v) value = tostring(v or ""); tb.Text = value; fire(o.Callback, value) end
			tb.FocusLost:Connect(function() if tb.Text ~= value then obj.Set(tb.Text) end end)
			return register(o, obj)
		end

		function Sec:AddDropdown(o)
			o = o or {}
			local multi = (o.Multi == true)
			local options = {}
			local function normalizeOpts(raw)
				table.clear(options)
				for _, it in ipairs(raw or {}) do
					if type(it) == "table" then
						options[#options + 1] = {
							name = tostring(it.name or it.label or it.value or ""),
							desc = tostring(it.desc or ""),
							ic = tostring(it.ic or it.icon or "list"),
						}
					else
						options[#options + 1] = { name = tostring(it), desc = "", ic = "list" }
					end
				end
			end
			local function findOpt(name)
				for _, it in ipairs(options) do if it.name == name then return it end end
				return nil
			end
			normalizeOpts(o.Options)
			local selected = {}
			local function choose(v)
				table.clear(selected)
				if type(v) == "table" then
					for k, x in pairs(v) do
						local nm = (type(k) == "number") and tostring(x) or (x == true and tostring(k) or nil)
						if nm and findOpt(nm) and not table.find(selected, nm) then
							table.insert(selected, nm)
							if not multi then break end
						end
					end
				elseif v ~= nil and findOpt(tostring(v)) then
					table.insert(selected, tostring(v))
				end
			end
			choose(o.Default)

			local rFrame = row(38)
			T{p = rFrame, t = o.Title or "Dropdown", f = sans(W_.Medium), s = 11.4, c = "text", sz = UDim2.new(1, -148, 1, 0)}
			local trig = new("TextButton", {
				Size = UDim2.fromOffset(138, 28), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
				BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.62, Text = "",
				AutoButtonColor = false, BorderSizePixel = 0, Parent = rFrame,
			}, {round(8), stroke("line", 1, C.lineTr)})
			local trSc = new("UIScale", {Parent = trig})
			trig.MouseButton1Down:Connect(function() tween(trSc, 0.08, {Scale = 0.96}) end)
			trig.MouseButton1Up:Connect(function() tweenE(trSc, 0.20, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out) end)
			trig.MouseLeave:Connect(function() tweenE(trSc, 0.16, {Scale = 1}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) end)
			local cur = T{p = trig, f = sans(W_.Medium), s = 10.8, c = "text", pos = UDim2.fromOffset(11, 0), sz = UDim2.new(1, -28, 1, 0)}
			cur.TextTruncate = Enum.TextTruncate.AtEnd
			icon(trig, "chevron-down", 12, "sub", UDim2.new(1, -9, 0.5, 0), Vector2.new(1, 0.5))

			local obj = {}
			function obj.Get()
				if multi then return table.clone(selected) end
				return selected[1]
			end
			local function paintDrop()
				if multi then
					cur.Text = (#selected > 0) and (tostring(#selected) .. " Selected") or "เลือก..."
				else
					cur.Text = selected[1] or "เลือก..."
				end
			end
			function obj.Set(v, silent)
				choose(v)
				paintDrop()
				if not silent then fire(o.Callback, obj.Get()) end
			end
			function obj.Refresh(newOptions)
				normalizeOpts(newOptions)
				choose(table.clone(selected))
				paintDrop()
			end
			paintDrop()
			themed(paintDrop)

			local function drawObsidianItemIcon(box, nameStr, col, z)
				local s = tostring(nameStr or ""):lower()
				local function ln(sz, pos, rot, bg, tr)
					local f = Instance.new("Frame")
					f.Size = sz; f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = pos
					f.Rotation = rot or 0; f.BackgroundColor3 = bg or col
					f.BackgroundTransparency = tr or 0; f.BorderSizePixel = 0; f.ZIndex = z
					f.Parent = box
					return f
				end
				if s:find("หีบ") or s:find("chest") or s:find("กล่อง") or s:find("loot") then
					local b = ln(UDim2.fromOffset(13, 11), UDim2.fromScale(0.5, 0.53), 0, col, 1)
					round(2).Parent = b; stroke(col, 1.4, 0.1).Parent = b
					ln(UDim2.fromOffset(13, 1.3), UDim2.fromScale(0.5, 0.42), 0, col, 0.1)
					ln(UDim2.fromOffset(3.2, 3.2), UDim2.fromScale(0.5, 0.42), 0, col, 0)
				elseif s:find("หิน") or s:find("stone") or s:find("rock") or s:find("แร่") or s:find("ore") or s:find("mine") then
					local d = ln(UDim2.fromOffset(11, 11), UDim2.fromScale(0.5, 0.5), 45, col, 1)
					round(2).Parent = d; stroke(col, 1.4, 0.1).Parent = d
					ln(UDim2.fromOffset(5, 5), UDim2.fromScale(0.5, 0.5), 45, col, 0.45)
				elseif s:find("ไม้") or s:find("wood") or s:find("tree") or s:find("ต้น") or s:find("ซุง") or s:find("chop") then
					local top = ln(UDim2.fromOffset(11, 11), UDim2.fromScale(0.5, 0.39), 0, col, 1)
					round("full").Parent = top; stroke(col, 1.4, 0.1).Parent = top
					ln(UDim2.fromOffset(1.6, 8), UDim2.fromScale(0.5, 0.67), 0, col, 0.1)
					ln(UDim2.fromOffset(6, 1.4), UDim2.fromScale(0.5, 0.80), 0, col, 0.35)
				elseif s:find("ล่า") or s:find("hunt") or s:find("ศัตรู") or s:find("target") or s:find("ผี") or s:find("สัตว์") or s:find("หัว") or s:find("aim") then
					local ring = ln(UDim2.fromOffset(12, 12), UDim2.fromScale(0.5, 0.5), 0, col, 1)
					round("full").Parent = ring; stroke(col, 1.3, 0.1).Parent = ring
					ln(UDim2.fromOffset(16, 1.2), UDim2.fromScale(0.5, 0.5), 0, col, 0.25)
					ln(UDim2.fromOffset(1.2, 16), UDim2.fromScale(0.5, 0.5), 0, col, 0.25)
					local dot = ln(UDim2.fromOffset(3, 3), UDim2.fromScale(0.5, 0.5), 0, col, 0)
					round("full").Parent = dot
				elseif s:find("tier") or s:find("หลุม") or s:find("dig") then
					local r = ln(UDim2.fromOffset(13, 8), UDim2.fromScale(0.5, 0.58), 0, col, 1)
					round("full").Parent = r; stroke(col, 1.4, 0.15).Parent = r
					ln(UDim2.fromOffset(1.8, 9), UDim2.fromScale(0.5, 0.35), 20, col, 0.1)
				else
					icon(box, "layers", 15, col, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)).ZIndex = z
				end
			end

			local function openPickerModal()
				local host = Window.Inner or Window.Root or Window.Gui
				local prev = host:FindFirstChild("ZenithObsidianModalOverlay")
				if prev then prev:Destroy() end
				local prev2 = host:FindFirstChild("ZenithPickerModalOverlay")
				if prev2 then prev2:Destroy() end

				local tempSet = {}
				for _, nm in ipairs(selected) do tempSet[nm] = true end
				local function countTemp()
					local c = 0; for _ in pairs(tempSet) do c += 1 end; return c
				end

				local tName = (Window.State and Window.State.theme) or "Classic"
				local surfTop = C.winA:Lerp(C.accent, 0.04)
				local surfBot = C.winB:Lerp(Color3.new(0, 0, 0), 0.12)
				local sparkTint2 = (tName == "Halloween" and rgb(168, 85, 247))
					or (tName == "Christmas" and rgb(255, 224, 150))
					or (tName == "Xianxia" and rgb(245, 198, 120))
					or (tName == "Hacker" and rgb(52, 211, 153))
					or rgb(185, 192, 204)

				local overlay = new("TextButton", {
					Name = "ZenithObsidianModalOverlay", Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.45,
					Text = "", AutoButtonColor = false, BorderSizePixel = 0,
					ZIndex = 180, Parent = host,
				}, {round(L.R_WIN)})

				local hostW = (host.AbsoluteSize.X > 0 and host.AbsoluteSize.X - 24) or 548
				local hostH = (host.AbsoluteSize.Y > 0 and host.AbsoluteSize.Y - 24) or 352
				local modalW = math.min(548, math.max(304, hostW))
				local modalH = math.min(352, math.max(258, hostH))

				local modal = new("Frame", {
					Size = UDim2.fromOffset(modalW, modalH), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
					BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 185, Parent = overlay,
				}, {
					round(16), stroke(C.accent, 1, 0.72),
					new("UIGradient", {Rotation = 90, Color = ColorSequence.new(surfTop, surfBot)}),
				})
				local sheen = new("Frame", {Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = C.accent, BackgroundTransparency = 0.42, BorderSizePixel = 0, ZIndex = 186, Parent = modal})
				new("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.5, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
					Parent = sheen,
				})

				local fxAlive = true
				local fxLayer = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 185, Parent = modal})
				do
					local mRng = Random.new()
					local starAsset = "rbxthumb://type=Asset&id=138252695505516&w=420&h=420"
					for i = 1, 8 do
						local sz = mRng:NextInteger(8, 14)
						local stImg = new("ImageLabel", {
							Size = UDim2.fromOffset(sz, sz), AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(mRng:NextNumber(0.06, 0.94), mRng:NextNumber(0.08, 0.92)),
							BackgroundTransparency = 1, Image = starAsset,
							ImageColor3 = (i % 2 == 0) and C.accent or sparkTint2,
							ImageTransparency = mRng:NextNumber(0.48, 0.85), ZIndex = 185, Parent = fxLayer,
						})
						task.spawn(function()
							while fxAlive and stImg.Parent do
								local d = mRng:NextNumber(1.2, 2.5)
								tween(stImg, d, {ImageTransparency = mRng:NextNumber(0.30, 0.58), Rotation = mRng:NextNumber(-20, 20)})
								task.wait(d)
								if not fxAlive or not stImg.Parent then break end
								tween(stImg, d, {ImageTransparency = mRng:NextNumber(0.76, 0.95), Rotation = 0})
								task.wait(d)
							end
						end)
					end
					local driftUp = (tName ~= "Christmas" and tName ~= "Hacker")
					for i = 1, 10 do
						local ps = mRng:NextInteger(2, 4)
						local sx = mRng:NextNumber(0.04, 0.96)
						local dot = new("Frame", {
							Size = UDim2.fromOffset(ps, (tName == "Hacker") and (ps + 5) or ps),
							Position = UDim2.fromScale(sx, mRng:NextNumber(0.05, 0.95)),
							BackgroundColor3 = (i % 3 == 0) and sparkTint2 or C.accent,
							BackgroundTransparency = mRng:NextNumber(0.55, 0.85), BorderSizePixel = 0, ZIndex = 185, Parent = fxLayer,
						}, {round("full")})
						task.spawn(function()
							while fxAlive and dot.Parent do
								local d = mRng:NextNumber(3.5, 6.5)
								local nx = math.clamp(sx + mRng:NextNumber(-0.08, 0.08), 0.03, 0.97)
								tween(dot, d, {Position = UDim2.fromScale(nx, driftUp and -0.05 or 1.05)})
								task.wait(d)
								if not fxAlive or not dot.Parent then break end
								sx = mRng:NextNumber(0.04, 0.96)
								dot.Position = UDim2.fromScale(sx, driftUp and 1.05 or -0.05)
							end
						end)
					end
				end

				local msc = new("UIScale", {Scale = 0.94, Parent = modal})
				tweenE(msc, 0.22, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

				local function closeModal()
					fxAlive = false
					tweenE(msc, 0.14, {Scale = 0.94}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
					tween(overlay, 0.14, {BackgroundTransparency = 1})
					task.delay(0.15, function() if overlay.Parent then overlay:Destroy() end end)
				end
				overlay.MouseButton1Click:Connect(closeModal)

				local headBar = new("Frame", {Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, ZIndex = 186, Parent = modal})
				local titleWrap = new("Frame", {Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -68, 1, 0), BackgroundTransparency = 1, ZIndex = 186, Parent = headBar}, {
					new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}),
				})
				local tLbl = T{p = titleWrap, t = o.Title or (multi and "Select Options" or "Choose Option"), f = sans(W_.Bold), s = 14.5, c = "text", sz = UDim2.fromOffset(0, 22)}
				tLbl.LayoutOrder = 1; tLbl.AutomaticSize = Enum.AutomaticSize.X; tLbl.ZIndex = 186

				local modePill = new("Frame", {
					LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 20),
					BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.93, BorderSizePixel = 0, ZIndex = 186, Parent = titleWrap,
				}, {round("full"), stroke(Color3.new(1, 1, 1), 1, 0.90), new("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})})
				local mpLbl = T{p = modePill, t = multi and "Multi-Select" or "Single-Select", f = sans(W_.Medium), s = 10, c = rgb(185, 192, 204), sz = UDim2.fromScale(0, 1)}
				mpLbl.AutomaticSize = Enum.AutomaticSize.X; mpLbl.ZIndex = 187

				local closeX = new("TextButton", {
					Size = UDim2.fromOffset(28, 28), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0),
					BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.94, Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 187, Parent = headBar,
				}, {round(8), stroke(Color3.new(1, 1, 1), 1, 0.90)})
				icon(closeX, "x", 13, rgb(190, 198, 212), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)).ZIndex = 188
				closeX.MouseButton1Click:Connect(closeModal)

				new("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 48), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.93, BorderSizePixel = 0, ZIndex = 186, Parent = modal})

				local searchWrap = new("Frame", {
					Size = UDim2.new(1, -36, 0, 36), Position = UDim2.fromOffset(18, 60),
					BackgroundColor3 = rgb(7, 9, 13), BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 186, Parent = modal,
				}, {round(10), stroke(Color3.new(1, 1, 1), 1, 0.90)})
				icon(searchWrap, "search", 13, rgb(130, 138, 152), UDim2.new(0, 12, 0.5, 0), Vector2.new(0, 0.5)).ZIndex = 187
				local searchBox = new("TextBox", {
					Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(32, 0),
					BackgroundTransparency = 1, Text = "", PlaceholderText = "ค้นหาตัวเลือก...",
					FontFace = sans(W_.Regular), TextSize = 12, TextColor3 = rgb(243, 244, 246), PlaceholderColor3 = rgb(115, 122, 136),
					TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, BorderSizePixel = 0, ZIndex = 187, Parent = searchWrap,
				})

				local gridH = modalH - 164
				local gridScroll = new("ScrollingFrame", {
					Size = UDim2.new(1, -30, 0, gridH), Position = UDim2.fromOffset(15, 106),
					BackgroundTransparency = 1, BorderSizePixel = 0,
					CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
					ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent, ScrollBarImageTransparency = 0.72,
					ZIndex = 186, Parent = modal,
				}, {
					new("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 7)}),
					new("UIGridLayout", {CellSize = UDim2.new(0.5, -5, 0, 58), CellPadding = UDim2.fromOffset(10, 9), SortOrder = Enum.SortOrder.LayoutOrder}),
				})

				local doneBtnRef
				local function renderGrid(q)
					for _, ch in ipairs(gridScroll:GetChildren()) do if ch:IsA("TextButton") then ch:Destroy() end end
					local ql = (q or ""):lower()
					for idx, it in ipairs(options) do
						local desc = (it.desc and it.desc ~= "") and it.desc or (multi and "รวมรายการนี้ในการเลือก" or "ตั้งเป็นตัวเลือกหลัก")
						if ql == "" or it.name:lower():find(ql, 1, true) or desc:lower():find(ql, 1, true) then
							local on = (tempSet[it.name] == true)
							local cBtn = new("TextButton", {
								LayoutOrder = idx, BackgroundColor3 = on and C.accent or Color3.new(1, 1, 1),
								BackgroundTransparency = on and 0.90 or 0.965, Text = "", AutoButtonColor = false,
								BorderSizePixel = 0, ZIndex = 187, Parent = gridScroll,
							}, {round(11), stroke(on and C.accent or Color3.new(1, 1, 1), 1, on and 0.52 or 0.91)})

							local ib = new("Frame", {
								Size = UDim2.fromOffset(34, 34), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 11, 0.5, 0),
								BackgroundColor3 = on and rgb(10, 12, 16) or Color3.new(1, 1, 1),
								BackgroundTransparency = on and 0.25 or 0.955,
								BorderSizePixel = 0, ZIndex = 188, Parent = cBtn,
							}, {round(8), stroke(Color3.new(1, 1, 1), 1, on and 0.80 or 0.92)})
							if it.ic and it.ic ~= "layers" then
								icon(ib, it.ic, 15, on and C.accent or rgb(158, 166, 179), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)).ZIndex = 189
							else
								drawObsidianItemIcon(ib, it.name, on and C.accent or rgb(158, 166, 179), 189)
							end

							local nameLbl = T{p = cBtn, t = it.name, f = sans(W_.SemiBold), s = 12, c = rgb(245, 246, 248), pos = UDim2.fromOffset(54, 12), sz = UDim2.new(1, -86, 0, 18)}
							nameLbl.ZIndex = 188; nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
							local dLbl = T{p = cBtn, t = desc, f = sans(W_.Regular), s = 10, c = rgb(132, 140, 154), pos = UDim2.fromOffset(54, 31), sz = UDim2.new(1, -86, 0, 15)}
							dLbl.ZIndex = 188; dLbl.TextTruncate = Enum.TextTruncate.AtEnd

							local ind = new("Frame", {
								Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
								BackgroundColor3 = on and C.accent or rgb(8, 10, 14), BackgroundTransparency = on and 0 or 0.45,
								BorderSizePixel = 0, ZIndex = 188, Parent = cBtn,
							}, {round(multi and 5 or "full"), stroke(on and C.accent or Color3.new(1, 1, 1), 1, on and 0.1 or 0.80)})
							if on then
								icon(ind, "check", 11, C.accentFg, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)).ZIndex = 189
							end

							cBtn.MouseButton1Click:Connect(function()
								if multi then
									tempSet[it.name] = (not tempSet[it.name]) or nil
									renderGrid(searchBox.Text)
									if doneBtnRef then doneBtnRef.Text = "Done (" .. tostring(countTemp()) .. ")" end
								else
									obj.Set(it.name)
									closeModal()
								end
							end)
						end
					end
				end
				renderGrid("")
				searchBox:GetPropertyChangedSignal("Text"):Connect(function() renderGrid(searchBox.Text) end)

				new("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, modalH - 52), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.93, BorderSizePixel = 0, ZIndex = 186, Parent = modal})
				local foot = new("Frame", {Size = UDim2.new(1, -36, 0, 32), Position = UDim2.fromOffset(18, modalH - 42), BackgroundTransparency = 1, ZIndex = 186, Parent = modal})
				if multi then
					local allB = new("TextButton", {Size = UDim2.fromOffset(86, 30), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.94, Text = "Select All", FontFace = sans(W_.SemiBold), TextSize = 10.8, TextColor3 = rgb(220, 224, 232), AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 187, Parent = foot}, {round(8), stroke(Color3.new(1, 1, 1), 1, 0.90)})
					allB.MouseButton1Click:Connect(function()
						for _, it in ipairs(options) do tempSet[it.name] = true end
						renderGrid(searchBox.Text)
						if doneBtnRef then doneBtnRef.Text = "Done (" .. tostring(countTemp()) .. ")" end
					end)
					local clrB = new("TextButton", {Size = UDim2.fromOffset(78, 30), Position = UDim2.fromOffset(92, 0), BackgroundTransparency = 1, Text = "Clear All", FontFace = sans(W_.SemiBold), TextSize = 10.8, TextColor3 = rgb(150, 158, 172), AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 187, Parent = foot})
					clrB.MouseButton1Click:Connect(function()
						table.clear(tempSet)
						renderGrid(searchBox.Text)
						if doneBtnRef then doneBtnRef.Text = "Done (0)" end
					end)
				end
				local doneB = new("TextButton", {
					Size = UDim2.fromOffset(102, 30), AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
					BackgroundColor3 = C.accent, Text = multi and ("Done (" .. tostring(countTemp()) .. ")") or "Done", FontFace = sans(W_.Bold), TextSize = 11.2,
					TextColor3 = C.accentFg, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 187, Parent = foot,
				}, {round(8)})
				doneBtnRef = doneB
				doneB.MouseButton1Click:Connect(function()
					if multi then
						local out = {}
						for _, it in ipairs(options) do if tempSet[it.name] then out[#out + 1] = it.name end end
						obj.Set(out)
					end
					closeModal()
				end)
			end

			trig.MouseButton1Click:Connect(openPickerModal)
			return register(o, obj)
		end

		function Sec:AddKeybind(o)
			o = o or {}
			local key = o.Default or Enum.KeyCode.F
			local waiting = false
			local box = row(32)
			T{p = box, t = o.Title or "Keybind", f = sans(W_.Medium), s = 11.4, c = "text", sz = UDim2.new(1, -96, 1, 0)}
			local b = new("TextButton", {Size = UDim2.fromOffset(88, 24), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Text = key.Name, FontFace = mono(W_.SemiBold), TextSize = 10.5, Tx = "text", Bg = "row", Tr = "rowTr", AutoButtonColor = false, BorderSizePixel = 0, Parent = box}, {round(7), stroke("line", 1, C.lineTr)})
			local obj = {}
			function obj.Get() return key end
			function obj.Set(v)
				if type(v) == "string" then
					local ok, k = pcall(function() return Enum.KeyCode[v] end)
					v = ok and k or nil
				end
				if typeof(v) ~= "EnumItem" then return end
				key = v; b.Text = key.Name
			end
			b.MouseButton1Click:Connect(function() waiting = true; b.Text = "กดปุ่ม..." end)
			bind(UIS.InputBegan, function(i, processed)
				if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
				if waiting then
					waiting = false; obj.Set(i.KeyCode)
				elseif not processed and i.KeyCode == key then
					fire(o.Callback, key)
				end
			end)
			return register(o, obj)
		end

		return Sec
	end

	local baseAddTab = Window.AddTab
	function Window:AddTab(name, iconName)
		local page = baseAddTab(self, name, iconName)
		if not page.AddSection then
			function page:AddSection(title, secIcon) return makeSection(page, title, secIcon) end
		end
		return page
	end
end

function Library:CreateWindow(opts)
	opts = opts or {}
	local CFG = {
		Name = opts.Name or "ZenithLite",
		Title = opts.Title or "ZENITH",
		Badge = opts.Badge or "Lite",
		Brand = opts.Brand or "Made for Zenith",
		Theme = opts.Theme or "Classic",
		UIStyle = opts.UIStyle or "Studio",        -- "Studio" (3 dots) | "Icons" (^ — ×)
		ShowTabNames = (opts.ShowTabNames ~= false),
		Glass = math.clamp(opts.Glass or 0.02, 0, 0.75), -- solid deep obsidian matching website
		ToggleKey = opts.ToggleKey or Enum.KeyCode.RightControl,
		AutoScale = (opts.AutoScale ~= false),
		Scale = opts.Scale or 1,
		FloatButton = false,
		Loading = (opts.Loading ~= false),
		LoadingTime = tonumber(opts.LoadingTime) or 1.65,
		LoadingSteps = opts.LoadingSteps,
		LoadingManual = (opts.LoadingManual == true),
		AutoHome = (opts.AutoHome ~= false),
		AutoSettings = (opts.AutoSettings ~= false),
	}

	local GUI_NAME = "ZenithLite_" .. CFG.Name
	local _env = (getgenv and getgenv()) or _G
	local isAuthorized = true
	_env.__ZenithLiteActive = _env.__ZenithLiteActive or {}
	local prevWin = _env.__ZenithLiteActive[GUI_NAME]
	if prevWin and type(prevWin.Destroy) == "function" then
		pcall(function() prevWin:Destroy() end)
	end
	local old = getParent():FindFirstChild(GUI_NAME)
	if old then old:Destroy() end

	-- Persistent state file (ZenithLite_<Name>_state.json) — sanitize illegal filename chars (e.g. | : * ? " < >)
	local SAFE_NAME = tostring(CFG.Name or "Zenith"):gsub('[/\\:*?"<>|%c]+', "_"):gsub("^%s+", ""):gsub("%s+$", "")
	if SAFE_NAME == "" then SAFE_NAME = "Zenith" end
	local STATE_FILE = "ZenithLite_" .. SAFE_NAME .. "_state.json"
	local AUTOLOAD_FILE = "ZenithLite_" .. SAFE_NAME .. "_autoload.json"
	local rawCfgFolder = opts.ConfigFolder or ("ZenithLite/" .. SAFE_NAME)
	local CFG_FOLDER = tostring(rawCfgFolder):gsub('[:*?"<>|%c]+', "_"):gsub("\\", "/"):gsub("/+", "/"):gsub("/$", "")
	if CFG_FOLDER == "" then CFG_FOLDER = "ZenithLite/" .. SAFE_NAME end
	local fsOK = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
	local State = {}
	if opts.PersistState ~= false and fsOK then
		pcall(function()
			if isfile(STATE_FILE) then
				local d = HttpService:JSONDecode(readfile(STATE_FILE))
				if type(d) == "table" then State = d end
			end
		end)
	end
	-- Always restore config profile / auto-load metadata even when PersistState = false
	if fsOK then
		pcall(function()
			if isfile(AUTOLOAD_FILE) then
				local a = HttpService:JSONDecode(readfile(AUTOLOAD_FILE))
				if type(a) == "table" then
					if a.autoload ~= nil then State.autoload = (a.autoload == true) end
					if type(a.autoloadFile) == "string" and a.autoloadFile ~= "" then State.autoloadFile = a.autoloadFile end
					if type(a.knownConfigs) == "table" then State.knownConfigs = a.knownConfigs end
					if type(a.activeConfig) == "string" and a.activeConfig ~= "" then State.activeConfig = a.activeConfig end
					if a.language == "th" or a.language == "en" then State.language = a.language end
					if type(a.autoHideOnRun) == "boolean" then State.autoHideOnRun = a.autoHideOnRun end
					if type(a.antiAfk) == "boolean" then State.antiAfk = a.antiAfk end
					if type(a.autoRejoin) == "boolean" then State.autoRejoin = a.autoRejoin end
					if type(a.fpsBoost) == "boolean" then State.fpsBoost = a.fpsBoost end
					if type(a.uiScaleV2) == "number" and a.uiScaleV2 == a.uiScaleV2 then State.uiScaleV2 = math.clamp(a.uiScaleV2, 0.55, 1.40) end
					if type(a.theme) == "string" and THEMES[a.theme] then State.theme = a.theme end
					if a.uiStyle == "Studio" or a.uiStyle == "Icons" then State.uiStyle = a.uiStyle end
					if type(a.showTabNames) == "boolean" then State.showTabNames = a.showTabNames end
					if type(a.ambientOn) == "boolean" then State.ambientOn = a.ambientOn end
					if type(a.textScale) == "number" and a.textScale == a.textScale then State.textScale = math.clamp(a.textScale, 0.85, 1.40) end
					if a.layoutMode == "new" or a.layoutMode == "old" then State.layoutMode = a.layoutMode end
				end
			end
		end)
	end
	local function saveState()
		if not fsOK then return end
		pcall(function()
			writefile(AUTOLOAD_FILE, HttpService:JSONEncode({
				autoload = State.autoload == true,
				autoloadFile = State.autoloadFile,
				knownConfigs = type(State.knownConfigs) == "table" and State.knownConfigs or {},
				activeConfig = State.activeConfig,
				language = State.language,
				autoHideOnRun = State.autoHideOnRun,
				antiAfk = State.antiAfk,
				autoRejoin = State.autoRejoin,
				fpsBoost = State.fpsBoost,
				uiScaleV2 = State.uiScaleV2,
				layoutMode = State.layoutMode,
				theme = ThemeName,
				uiStyle = uiStyle,
				showTabNames = showTabNames,
				ambientOn = ambientOn,
				textScale = textScale,
			}))
		end)
		if opts.PersistState == false then return end
		pcall(function() writefile(STATE_FILE, HttpService:JSONEncode(State)) end)
	end
	-- Always prefer the player's explicitly saved Settings over script defaults
	if type(State.theme) == "string" and THEMES[State.theme] then
		CFG.Theme = State.theme
	end
	if State.uiStyle == "Studio" or State.uiStyle == "Icons" then
		CFG.UIStyle = State.uiStyle
	end
	if type(State.showTabNames) == "boolean" then
		CFG.ShowTabNames = State.showTabNames
	end
	if type(State.glass) == "number" then
		CFG.Glass = math.clamp(State.glass, 0, 0.75)
	end
	local autoHideOnRun = (State.autoHideOnRun == true) or (State.autoHideOnRun == nil and opts.AutoHideOnRun == true)

	local C = {}
	local ThemeName = THEMES[CFG.Theme] and CFG.Theme or "Classic"
	local Glass = CFG.Glass
	local function derive()
		C.winT = Glass
		C.hoverText = C.sub:Lerp(C.text, 0.75)
	end
	local function loadPalette(name)
		ThemeName = name
		for k, v in pairs(THEMES[name]) do C[k] = v end
		derive()
	end
	loadPalette(ThemeName)

	local reg = {}
	local function themed(fn) table.insert(reg, fn); fn(true) end
	local function set(inst, props, instant)
		if instant then for k, v in pairs(props) do inst[k] = v end else tween(inst, 0.22, props) end
	end
	local function paint(inst, prop, key)
		themed(function(instant)
			if instant or not inst.Parent then inst[prop] = C[key] else tween(inst, 0.22, {[prop] = C[key]}) end
		end)
	end

	local PAINT = {Bg = "BackgroundColor3", Tx = "TextColor3", Ic = "ImageColor3", Co = "Color", Tr = "BackgroundTransparency"}
	local function new(class, props, kids)
		local o = Instance.new(class)
		local parent, paints = nil, {}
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
			BackgroundTransparency = 1, Text = p.t or "", FontFace = p.f or sans(), TextSize = p.s or 12,
			TextXAlignment = p.xa or Enum.TextXAlignment.Left, TextYAlignment = p.ya or Enum.TextYAlignment.Center,
			Size = p.sz or UDim2.fromScale(1, 1), Position = p.pos or UDim2.new(), AnchorPoint = p.ap or Vector2.new(),
			Parent = p.p,
		}
		if type(p.c) == "string" then props.Tx = p.c elseif p.c then props.TextColor3 = p.c else props.Tx = "text" end
		return new("TextLabel", props)
	end
	local function icon(parent, name, size, color, pos, ap)
		local d = LUCIDE[name] or LUCIDE["list"]
		local props = {
			BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size),
			Position = pos or UDim2.new(), AnchorPoint = ap or Vector2.new(),
			Image = "rbxassetid://" .. d[1], ImageRectSize = Vector2.new(48, 48), ImageRectOffset = Vector2.new(d[2], d[3]),
			Parent = parent,
		}
		if type(color) == "string" then props.Ic = color else props.ImageColor3 = color end
		return new("ImageLabel", props)
	end

	----------------------------------------------------------------
	-- ROOT > MAIN (1:1 .win) > INNER
	----------------------------------------------------------------
	local Gui = new("ScreenGui", {
		Name = GUI_NAME, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true, DisplayOrder = 999, Parent = getParent(),
	})
	local conns = {}
	local function bind(sig, fn) local c = sig:Connect(fn); table.insert(conns, c); return c end
	Gui.Destroying:Connect(function() for _, c in ipairs(conns) do c:Disconnect() end end)

	local Root = new("Frame", {
		Name = "Root", Size = UDim2.fromOffset(L.W, L.H), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = Gui,
	})
	local Scale = new("UIScale", {Parent = Root})
	local manualScaled = false
	local function autoScale()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local maxS = 1.08
		return math.clamp(math.min(vp.X * 0.85 / L.W, vp.Y * 0.83 / L.H, maxS) * CFG.Scale, 0.52, 1.25)
	end
	local uiScaleSyncFns = {}
	local function notifyUiScaleLabels()
		local pct = tostring(math.round(Scale.Scale * 100)) .. "%"
		for _, fn in ipairs(uiScaleSyncFns) do pcall(fn, pct) end
	end
	if type(State.uiScaleV2) == "number" then
		manualScaled = true
		Scale.Scale = math.clamp(State.uiScaleV2, 0.55, 1.40)
	else
		Scale.Scale = CFG.AutoScale and autoScale() or CFG.Scale
	end
	if CFG.AutoScale and workspace.CurrentCamera then
		bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
			if CFG.AutoScale and not manualScaled then
				Scale.Scale = autoScale()
				notifyUiScaleLabels()
			end
		end)
	end

	-- Soft drop shadow + subtle outer halo (exact .win box-shadow feel)
	local glowOn = true
	local glowRings = {}
	for _, s in ipairs({{pad = 8, tr = 0.72, col = rgb(0, 0, 0)}, {pad = 18, tr = 0.84, col = rgb(0, 0, 0)}, {pad = 30, tr = 0.92, col = rgb(0, 0, 0)}}) do
		table.insert(glowRings, new("Frame", {
			Size = UDim2.new(1, s.pad, 1, s.pad), AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 6), BackgroundColor3 = s.col,
			BackgroundTransparency = s.tr, BorderSizePixel = 0, ZIndex = 0, Parent = Root,
		}, {round(L.R_WIN + math.floor(s.pad / 2))}))
	end
	local function ringsVisible(v)
		for _, g in ipairs(glowRings) do g.Visible = v and glowOn end
	end

	local Main = new("Frame", {
		Name = "Main", Size = UDim2.fromScale(1, 1), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1),
		Tr = "winT", BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 1, Parent = Root,
	}, {round(L.R_WIN)})
	do
		local wg = new("UIGradient", {Rotation = 90, Parent = Main})
		themed(function() wg.Color = ColorSequence.new(C.winA, C.winB) end)
	end

	-- Inner subtle top inset highlight (exact inset 0 1px 0 rgba(255,255,255,0.055))
	new("Frame", {
		Size = UDim2.new(1, -32, 0, 1), AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.945, BorderSizePixel = 0, ZIndex = 15, Parent = Main,
	})

	local Inner = new("Frame", {
		Name = "Inner", ZIndex = 2, Size = UDim2.fromOffset(L.W, L.H),
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1, Parent = Main,
	})

	----------------------------------------------------------------
	-- HEADER (.header: 50px, NO bottom border line — matches website!)
	----------------------------------------------------------------
	local Top = new("Frame", {
		Name = "Top", ZIndex = 10, Size = UDim2.new(1, 0, 0, L.TOP),
		BackgroundTransparency = 1, BorderSizePixel = 0, Active = true, Parent = Inner,
	})

	-- Sharp geometric "Z" emblem (exact match to website)
	local Logo = new("Frame", {
		Size = UDim2.fromOffset(25, 20), AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, L.PAD, 0.5, 0), BackgroundTransparency = 1, Parent = Top,
	})
	new("Frame", {Size = UDim2.fromOffset(15.5, 2.8), Position = UDim2.fromOffset(1, 1.5), Bg = "text", BorderSizePixel = 0, Parent = Logo}, {round("full")})
	new("Frame", {Size = UDim2.fromOffset(20.5, 2.8), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(11.6, 9.6), Rotation = -43, Bg = "text", BorderSizePixel = 0, Parent = Logo}, {round("full")})
	new("Frame", {Size = UDim2.fromOffset(15.5, 2.8), Position = UDim2.fromOffset(6.6, 15), Bg = "text", BorderSizePixel = 0, Parent = Logo}, {round("full")})

	local spacedTitle = CFG.Title:upper()
	local titleX = L.PAD + 34
	local titleW = math.ceil(measure(spacedTitle, sans(W_.Bold), 17))
	T{
		p = Top, t = spacedTitle, f = sans(W_.Bold), s = 17, c = "text",
		pos = UDim2.fromOffset(titleX, 0), sz = UDim2.fromOffset(titleW + 4, L.TOP),
	}

	if CFG.Badge and CFG.Badge ~= "" then
		local bw = math.ceil(measure(CFG.Badge, sans(W_.Bold), 11.5)) + 15
		local Badge = new("Frame", {
			Size = UDim2.fromOffset(bw, 21), AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, titleX + titleW + 9, 0.5, 0),
			Bg = "accent", BorderSizePixel = 0, Parent = Top,
		}, {round("full")})
		T{p = Badge, t = CFG.Badge, f = sans(W_.Bold), s = 11.5, c = "accentFg", xa = Enum.TextXAlignment.Center}
	end

	-- Right Controls (.hdr-right: search, gear, 3 macOS dots 10px gap 7px)
	local uiStyle = (CFG.UIStyle == "Icons" or CFG.UIStyle == "icons") and "Icons" or "Studio"
	local Ctrl = {}
	do
		local function mkDot(fromR, col, icName, isBar)
			local b = new("TextButton", {
				Size = UDim2.fromOffset(17, 30), AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(1, -fromR, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = Top,
			}, {round(7)})
			local dot = new("Frame", {
				Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = col, BorderSizePixel = 0, Parent = b,
			}, {round("full")})
			local alt
			if isBar then
				alt = new("Frame", {
					Size = UDim2.fromOffset(12, 2.5), AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5), Bg = "text", BackgroundTransparency = 0.18, BorderSizePixel = 0, Parent = b,
				}, {round("full")})
			else
				alt = icon(b, icName, 15, "text", UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
				alt.ImageTransparency = 0.18
			end
			b.MouseEnter:Connect(function()
				if dot.Visible then
					tweenE(dot, 0.16, {Size = UDim2.fromOffset(14, 14)}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				else
					tween(b, 0.12, {BackgroundTransparency = 0.88})
					if isBar then tween(alt, 0.12, {BackgroundTransparency = 0}) else tween(alt, 0.12, {ImageTransparency = 0}) end
				end
			end)
			b.MouseLeave:Connect(function()
				if dot.Visible then
					tweenE(dot, 0.14, {Size = UDim2.fromOffset(12, 12)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				else
					tween(b, 0.12, {BackgroundTransparency = 1})
					if isBar then tween(alt, 0.12, {BackgroundTransparency = 0.18}) else tween(alt, 0.12, {ImageTransparency = 0.18}) end
				end
			end)
			b.MouseButton1Down:Connect(function()
				if dot.Visible then tween(dot, 0.08, {Size = UDim2.fromOffset(10, 10)}) end
			end)
			b.MouseButton1Up:Connect(function()
				if dot.Visible then tweenE(dot, 0.22, {Size = UDim2.fromOffset(12, 12)}, Enum.EasingStyle.Back, Enum.EasingDirection.Out) end
			end)
			return {btn = b, dot = dot, alt = alt}
		end
		local function mkIcon(fromR, name)
			local b = new("TextButton", {
				Size = UDim2.fromOffset(26, 26), AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(1, -fromR, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = Top,
			}, {round(7)})
			local ic = icon(b, name, 16, "sub", UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
			b.MouseEnter:Connect(function() tween(b, 0.14, {BackgroundTransparency = 0.94}); tween(ic, 0.14, {ImageColor3 = C.text}) end)
			b.MouseLeave:Connect(function() tween(b, 0.14, {BackgroundTransparency = 1}); tween(ic, 0.14, {ImageColor3 = C.sub}) end)
			return b
		end
		Ctrl.close = mkDot(L.PAD + 5, C.dotRed, "x", false)
		Ctrl.min = mkDot(L.PAD + 22, C.dotAmber, nil, true)
		Ctrl.shade = mkDot(L.PAD + 39, C.dotGreen, "chevron-up", false)
		Ctrl.gear = mkIcon(L.PAD + 68, "settings")
		Ctrl.search = mkIcon(L.PAD + 98, "search")
	end

	local function applyStyle(mode)
		uiStyle = (mode == "Icons" or mode == "icons") and "Icons" or "Studio"
		local dots = (uiStyle == "Studio")
		local posMap = {
			close = dots and (L.PAD + 5) or (L.PAD + 6),
			min   = dots and (L.PAD + 22) or (L.PAD + 30),
			shade = dots and (L.PAD + 39) or (L.PAD + 54),
		}
		for _, k in ipairs({"close", "min", "shade"}) do
			Ctrl[k].dot.Visible = dots
			Ctrl[k].alt.Visible = not dots
			Ctrl[k].btn.Size = dots and UDim2.fromOffset(17, 30) or UDim2.fromOffset(24, 28)
			Ctrl[k].btn.Position = UDim2.new(1, -posMap[k], 0.5, 0)
		end
		Ctrl.gear.Position = UDim2.new(1, -(dots and (L.PAD + 68) or (L.PAD + 84)), 0.5, 0)
		Ctrl.search.Position = UDim2.new(1, -(dots and (L.PAD + 98) or (L.PAD + 112)), 0.5, 0)
	end
	applyStyle(uiStyle)

	local SearchBox = new("TextBox", {
		Size = UDim2.fromOffset(0, 26), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -(L.PAD + 118), 0.5, 0), BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.62,
		Tx = "text", Text = "", PlaceholderText = "Search...", ClearTextOnFocus = false,
		FontFace = sans(W_.Medium), TextSize = 11.5, TextXAlignment = Enum.TextXAlignment.Left,
		ClipsDescendants = true, BorderSizePixel = 0, Visible = false, Parent = Top,
	}, {round(7), stroke("tabLine", 1, 0.86), new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)})})
	paint(SearchBox, "PlaceholderColor3", "mute")

	----------------------------------------------------------------
	-- TAB BAR (.tabbar: flush under header, 30px pills, 1px bottom divider)
	----------------------------------------------------------------
	local NavHolder = new("Frame", {
		Name = "NavHolder", ZIndex = 9, Size = UDim2.new(1, 0, 0, L.NAV),
		Position = UDim2.fromOffset(0, L.TOP), BackgroundTransparency = 1, ClipsDescendants = true, Parent = Inner,
	})
	new("Frame", {
		Size = UDim2.new(1, 0, 0, 1), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
		Bg = "divider", Tr = "divTr", BorderSizePixel = 0, Parent = NavHolder,
	})
	-- Responsive horizontal tab bar (active pill embedded inside each tab button so it can never drift/overlap)
	local NavScroll = new("ScrollingFrame", {
		ZIndex = 2, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X,
		ElasticBehavior = Enum.ElasticBehavior.Never, Parent = NavHolder,
	}, {
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5),
			VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		new("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 6)}),
	})
	local function navScale()
		return (Scale and Scale.Scale > 0) and Scale.Scale or 1
	end
	local function navMax()
		local s = navScale()
		return math.max((NavScroll.AbsoluteCanvasSize.X - NavScroll.AbsoluteWindowSize.X) / s, 0)
	end
	do
		local leftHint = new("TextButton", {
			ZIndex = 5, Size = UDim2.fromOffset(22, 34), Position = UDim2.fromOffset(2, 5),
			BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.52,
			Text = "<", FontFace = sans(W_.Bold), TextSize = 13, Tx = "text",
			AutoButtonColor = false, BorderSizePixel = 0, Visible = false, Parent = NavHolder,
		}, {round(7)})
		local rightHint = new("TextButton", {
			ZIndex = 5, Size = UDim2.fromOffset(22, 34), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 5),
			BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.52,
			Text = ">", FontFace = sans(W_.Bold), TextSize = 13, Tx = "text",
			AutoButtonColor = false, BorderSizePixel = 0, Visible = false, Parent = NavHolder,
		}, {round(7)})
		local function updateNavHints()
			local mx = navMax()
			local cx = NavScroll.CanvasPosition.X
			leftHint.Visible = (mx > 4 and cx > 3)
			rightHint.Visible = (mx > 4 and cx < mx - 3)
		end
		leftHint.MouseButton1Click:Connect(function()
			local tx = math.max(0, NavScroll.CanvasPosition.X - 150)
			tweenE(NavScroll, 0.22, {CanvasPosition = Vector2.new(tx, 0)}, Enum.EasingStyle.Quint)
		end)
		rightHint.MouseButton1Click:Connect(function()
			local tx = math.min(navMax(), NavScroll.CanvasPosition.X + 150)
			tweenE(NavScroll, 0.22, {CanvasPosition = Vector2.new(tx, 0)}, Enum.EasingStyle.Quint)
		end)
		NavScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(updateNavHints)
		NavScroll:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(updateNavHints)
		NavScroll:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(updateNavHints)
		task.defer(updateNavHints)
	end

	local navDrag = {on = false, moved = false, sx = 0, sc = 0}
	local function navPress(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then
			navDrag.on, navDrag.moved, navDrag.sx, navDrag.sc = true, false, i.Position.X, NavScroll.CanvasPosition.X
		end
	end
	NavScroll.InputBegan:Connect(navPress)
	bind(UIS.InputChanged, function(i)
		if i.UserInputType == Enum.UserInputType.MouseWheel then
			local m, p, s = UIS:GetMouseLocation(), NavHolder.AbsolutePosition, NavHolder.AbsoluteSize
			if m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y then
				NavScroll.CanvasPosition = Vector2.new(math.clamp(NavScroll.CanvasPosition.X - i.Position.Z * 80, 0, navMax()), 0)
			end
		elseif navDrag.on and i.UserInputType == Enum.UserInputType.MouseMovement then
			local dx = i.Position.X - navDrag.sx
			if math.abs(dx) > 5 then navDrag.moved = true end
			if navDrag.moved then NavScroll.CanvasPosition = Vector2.new(math.clamp(navDrag.sc - dx, 0, navMax()), 0) end
		end
	end)
	bind(UIS.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then navDrag.on = false end
	end)

	----------------------------------------------------------------
	-- CONTENT + FOOTER (.footer: 36px, bg rgba(0,0,0,0.18), 1px top divider)
	----------------------------------------------------------------
	local Content = new("Frame", {
		Name = "Content", ZIndex = 5, Size = UDim2.new(1, 0, 1, -(L.TOP + L.NAV + L.FOOT)),
		Position = UDim2.fromOffset(0, L.TOP + L.NAV), BackgroundTransparency = 1, ClipsDescendants = true, Parent = Inner,
	})

	-- Website Left Sidebar Layout (New: 880x560, Old: 700x450)
	local _lay = {
		cbs = {},
		mode = (State.layoutMode == "old" or opts.Layout == "old") and "old" or "new",
		sideW = 174,
		newW = 880, newH = 560,
		oldW = 700, oldH = 450,
	}
	_lay.side = new("Frame", {
		Name = "LeftSidebar", ZIndex = 9,
		Size = UDim2.new(0, _lay.sideW, 1, -(L.TOP + L.FOOT)),
		Position = UDim2.fromOffset(0, L.TOP),
		BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.86,
		BorderSizePixel = 0, Visible = (_lay.mode == "new"), Parent = Inner,
	})
	_lay.sideLine = new("Frame", {
		Size = UDim2.new(0, 1, 1, 0), AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
		Bg = "divider", Tr = "divTr", BorderSizePixel = 0, Parent = _lay.side,
	})
	_lay.sideList = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, -54), Position = UDim2.fromOffset(0, 0),
		BackgroundTransparency = 1, BorderSizePixel = 0,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2, ScrollBarImageTransparency = 0.82,
		ScrollingDirection = Enum.ScrollingDirection.Y, Parent = _lay.side,
	}, {
		new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8)}),
		new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}),
	})
	_lay.sideBottom = new("Frame", {
		Size = UDim2.new(1, 0, 0, 48), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
		BackgroundTransparency = 1, Parent = _lay.side,
	}, {
		new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8)}),
		new("UIListLayout", {VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}),
	})

	local Foot = new("Frame", {
		Name = "Footer", ZIndex = 9, Size = UDim2.new(1, 0, 0, L.FOOT),
		AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
		BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.82, BorderSizePixel = 0, Parent = Inner,
	})
	new("Frame", {
		Size = UDim2.new(1, 0, 0, 1), Bg = "divider", Tr = "divTr", BorderSizePixel = 0, Parent = Foot,
	})
	-- Bottom-left footer kept blank by default (enable only if opts.ShowKeyTimer == true)
	local showKeyTimer = (opts.ShowKeyTimer == true)
	local keyDot = new("Frame", {
		Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, L.PAD, 0.5, 0), BackgroundColor3 = C.ok,
		BorderSizePixel = 0, Visible = showKeyTimer, Parent = Foot,
	}, {round("full")})
	local keyTimeLbl = T{
		p = Foot, t = "", f = mono(W_.SemiBold), s = 10.4, c = "text",
		pos = UDim2.fromOffset(L.PAD + 12, 0), sz = UDim2.fromOffset(210, L.FOOT),
	}
	keyTimeLbl.Visible = showKeyTimer
	local keyRemaining = (type(opts.KeyExpiresIn) == "number") and opts.KeyExpiresIn or 86400
	local keyCustomText = (type(opts.KeyLabel) == "string" and opts.KeyLabel ~= "") and opts.KeyLabel or nil
	local function formatKeyTime(sec)
		if sec <= 0 then return "Key  Expired" end
		local d = math.floor(sec / 86400)
		local h = math.floor((sec % 86400) / 3600)
		local m = math.floor((sec % 3600) / 60)
		local s = math.floor(sec % 60)
		if d > 0 then
			return string.format("Key  %dd %02d:%02d:%02d", d, h, m, s)
		end
		return string.format("Key  %02d:%02d:%02d", h, m, s)
	end
	local function paintKeyTimer()
		if not showKeyTimer then
			keyDot.Visible = false
			keyTimeLbl.Visible = false
			keyTimeLbl.Text = ""
			return
		end
		keyDot.Visible = true
		keyTimeLbl.Visible = true
		if keyCustomText then
			keyTimeLbl.Text = keyCustomText
			keyDot.BackgroundColor3 = C.ok
			return
		end
		keyTimeLbl.Text = formatKeyTime(keyRemaining)
		if keyRemaining <= 0 then
			keyDot.BackgroundColor3 = C.dotRed
		elseif keyRemaining <= 3600 then
			keyDot.BackgroundColor3 = C.dotAmber
		else
			keyDot.BackgroundColor3 = C.ok
		end
	end
	-- Smart Website Key Timer Sync (ISO-8601 + Unix s/ms + duration strings + KeyFile + F9 diagnostics)
	if showKeyTimer and type(opts.KeyExpiresIn) ~= "number" and not keyCustomText and opts.AutoSyncKeyTimer ~= false then
		task.spawn(function()
			local function _parseIso8601(str)
				if type(str) ~= "string" then return nil end
				local y, mo, d, H, M, S, rest = str:match("(%d%d%d%d)%-(%d%d)%-(%d%d)[T ](%d%d):(%d%d):(%d%d)(.*)")
				if not y then return nil end
				local okDT, dt = pcall(function()
					return DateTime.fromUniversalTime(tonumber(y), tonumber(mo), tonumber(d), tonumber(H), tonumber(M), tonumber(S))
				end)
				if not (okDT and dt) then return nil end
				local unix = dt.UnixTimestamp
				local sign, oh, om = tostring(rest or ""):match("([%+%-])(%d%d):?(%d%d)")
				if sign then
					local off = tonumber(oh) * 3600 + tonumber(om) * 60
					unix = (sign == "+") and (unix - off) or (unix + off)
				end
				return math.max(0, math.floor(unix - os.time()))
			end
			local function _parseDurationStr(str)
				if type(str) ~= "string" then return nil end
				local s = str:gsub("^%s+", ""):gsub("%s+$", "")
				local dd, hh, mm, ss = s:match("^(%d+)d%s+(%d+):(%d+):(%d+)$")
				if dd then return tonumber(dd)*86400 + tonumber(hh)*3600 + tonumber(mm)*60 + tonumber(ss) end
				local h2, m2, s2 = s:match("^(%d+):(%d+):(%d+)$")
				if h2 then return tonumber(h2)*3600 + tonumber(m2)*60 + tonumber(s2) end
				local num, unit = s:match("^([%d%.]+)%s*([smhdSMHD])$")
				if num then
					local n = tonumber(num); unit = unit:lower()
					if unit == "s" then return math.floor(n) end
					if unit == "m" then return math.floor(n * 60) end
					if unit == "h" then return math.floor(n * 3600) end
					if unit == "d" then return math.floor(n * 86400) end
				end
				return nil
			end
			local function _extractKeyRemaining(data, depth)
				if type(data) ~= "table" or (depth or 0) > 4 then return nil end
				local relKeys = {
					"remaining_seconds", "remainingSeconds", "remaining",
					"remaining_ms", "remainingMs", "expiresIn", "expires_in",
					"timeLeft", "time_left", "timeRemaining", "time_remaining", "ttl",
				}
				for _, k in ipairs(relKeys) do
					local raw = data[k]
					if raw ~= nil then
						local v = tonumber(raw)
						if v and v == v then
							if k:lower():sub(-2) == "ms" then v = v / 1000 end
							return math.max(0, math.floor(v))
						end
						local ds = _parseDurationStr(raw)
						if ds ~= nil then return math.max(0, math.floor(ds)) end
						local iso = _parseIso8601(raw)
						if iso ~= nil then return iso end
					end
				end
				local tsKeys = {"expires_at", "expiresAt", "expire_at", "expireAt", "expired_at", "expiry", "exp", "validUntil", "valid_until", "endTime", "end_time"}
				for _, k in ipairs(tsKeys) do
					local raw = data[k]
					if raw ~= nil then
						local v = tonumber(raw)
						if v and v == v then
							if v > 1e12 then v = v / 1000 end
							return math.max(0, math.floor(v - os.time()))
						end
						local iso = _parseIso8601(raw)
						if iso ~= nil then return iso end
					end
				end
				for _, sub in ipairs({"data", "key", "license", "result", "session", "user"}) do
					if type(data[sub]) == "table" then
						local r = _extractKeyRemaining(data[sub], (depth or 0) + 1)
						if r ~= nil then return r end
					end
				end
				return nil
			end
			local env = (getgenv and getgenv()) or _G
			local key, keySrc = "", "none"
			local candidates = {
				{"opts.Key", opts.Key},
				{"getgenv.ZS_KEY", env.ZS_KEY},
				{"getgenv.ZenithKey", env.ZenithKey},
				{"getgenv.ZENITH_KEY", env.ZENITH_KEY},
				{"getgenv.SCRIPT_KEY", env.SCRIPT_KEY},
				{"_G.ZS_KEY", _G.ZS_KEY},
				{"_G.ZenithKey", _G.ZenithKey},
			}
			for _, pair in ipairs(candidates) do
				local v = (pair[2] ~= nil) and tostring(pair[2]):gsub("^%s+", ""):gsub("%s+$", "") or ""
				if v ~= "" and v ~= "YOUR_KEY_HERE" then
					key, keySrc = v, pair[1]
					break
				end
			end
			if key == "" and type(isfile) == "function" and type(readfile) == "function" then
				local files = {}
				if type(opts.KeyFile) == "string" and opts.KeyFile ~= "" then files[#files + 1] = opts.KeyFile end
				for _, fn in ipairs({"ZenithKey.txt", "ZS_KEY.txt", "zenith_key.txt", "key.txt"}) do files[#files + 1] = fn end
				for _, fn in ipairs(files) do
					local okF, exists = pcall(isfile, fn)
					if okF and exists then
						local okR, txt = pcall(readfile, fn)
						local v = (okR and type(txt) == "string") and txt:gsub("^%s+", ""):gsub("%s+$", "") or ""
						if v ~= "" and v ~= "YOUR_KEY_HERE" then
							key, keySrc = v, "file:" .. fn
							break
						end
					end
				end
			end
			if key == "" then
				warn("[ZenithUI KeySync] No key found in getgenv/opts/KeyFile -> using 24h fallback")
				return
			end
			local httpSvc = game:GetService("HttpService")
			local hwid = ""
			pcall(function()
				hwid = tostring((gethwid and gethwid()) or game:GetService("RbxAnalyticsService"):GetClientId() or "")
			end)
			local reqFn = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
			local function tryParse(tag, body, statusCode)
				if type(body) ~= "string" or body == "" then
					warn(("[ZenithUI KeySync] %s empty body (status=%s)"):format(tag, tostring(statusCode)))
					return false
				end
				local okJ, data = pcall(function() return httpSvc:JSONDecode(body) end)
				if not okJ or type(data) ~= "table" then
					warn(("[ZenithUI KeySync] %s non-JSON (status=%s): %s"):format(tag, tostring(statusCode), body:sub(1, 180)))
					return false
				end
				local sec = _extractKeyRemaining(data, 0)
				if sec ~= nil then
					keyRemaining = sec
					paintKeyTimer()
					print(("[ZenithUI KeySync] Synced from %s (%s): %ds"):format(tag, keySrc, sec))
					return true
				end
				local ks = {}
				for k in pairs(data) do ks[#ks + 1] = tostring(k) end
				warn(("[ZenithUI KeySync] %s no expiry field (keys: %s)"):format(tag, table.concat(ks, ", ")))
				return false
			end
			local verifyUrl = opts.KeyVerifyUrl or ("https://zenith-get-key.vercel.app/api/verify?key=" .. httpSvc:UrlEncode(key) .. "&hwid=" .. httpSvc:UrlEncode(hwid))
			local rawBody, stCode = nil, nil
			if reqFn then
				local ok, res = pcall(reqFn, {Url = verifyUrl, Method = "GET"})
				if ok and res then rawBody = res.Body; stCode = res.StatusCode end
			else
				local ok, b = pcall(function() return game:HttpGet(verifyUrl) end)
				if ok then rawBody = b; stCode = 200 end
			end
			if tryParse("/api/verify", rawBody, stCode) then return end
			if reqFn then
				local payload = httpSvc:JSONEncode({
					key = key, hwid = hwid,
					game_id = tostring(game.PlaceId),
					place_id = tostring(game.PlaceId),
					placeId = tostring(game.PlaceId),
					executor = (identifyexecutor and identifyexecutor()) or (getexecutorname and getexecutorname()) or "Unknown",
				})
				local shopUrl = opts.KeyScriptUrl or "https://zenith-soul-shop.vercel.app/api/script"
				local okS, resS = pcall(reqFn, {
					Url = shopUrl, Method = "POST",
					Headers = {["Content-Type"] = "application/json"}, Body = payload,
				})
				if okS and resS and tryParse("/api/script", resS.Body, resS.StatusCode) then return end
				local hbUrl = opts.KeyLiveStatusUrl or "https://zenith-soul-shop.vercel.app/api/live-status"
				local okH, resH = pcall(reqFn, {
					Url = hbUrl, Method = "POST",
					Headers = {["Content-Type"] = "application/json"}, Body = payload,
				})
				if okH and resH then tryParse("/api/live-status", resH.Body, resH.StatusCode) end
			end
		end)
	end
	paintKeyTimer()
	if showKeyTimer then
		task.spawn(function()
			while Gui.Parent do
				task.wait(1)
				if not keyCustomText and keyRemaining > 0 then
					keyRemaining = math.max(0, keyRemaining - 1)
					paintKeyTimer()
				end
			end
		end)
	end
	themed(function() paintKeyTimer() end)
	local prettyKey = CFG.ToggleKey.Name:gsub("RightControl", "Right Ctrl"):gsub("LeftControl", "Left Ctrl"):gsub("RightShift", "Right Shift")
	T{
		p = Foot, t = CFG.Brand .. "   " .. prettyKey, f = mono(W_.Medium), s = 10, c = "mute",
		xa = Enum.TextXAlignment.Right, ap = Vector2.new(1, 0),
		pos = UDim2.new(1, -L.PAD - 56, 0, 0), sz = UDim2.fromOffset(220, L.FOOT),
	}
	local navPrevBtn = new("TextButton", {
		Size = UDim2.fromOffset(22, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -L.PAD - 26, 0.5, 0),
		Bg = "row", Tr = "rowTr", Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = Foot,
	}, {round(6), stroke("line", 1, C.lineTr)})
	icon(navPrevBtn, "chevron-left", 11, "sub", UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
	local navNextBtn = new("TextButton", {
		Size = UDim2.fromOffset(22, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -L.PAD, 0.5, 0),
		Bg = "row", Tr = "rowTr", Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = Foot,
	}, {round(6), stroke("line", 1, C.lineTr)})
	icon(navNextBtn, "chevron-right", 11, "sub", UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
	for _, nb in ipairs({navPrevBtn, navNextBtn}) do
		local ns = new("UIScale", {Parent = nb})
		nb.MouseEnter:Connect(function() tween(nb, 0.12, {BackgroundTransparency = 0.91}) end)
		nb.MouseLeave:Connect(function() tween(nb, 0.12, {BackgroundTransparency = C.rowTr}) end)
		nb.MouseButton1Down:Connect(function() tween(ns, 0.08, {Scale = 0.90}) end)
		nb.MouseButton1Up:Connect(function() tweenE(ns, 0.20, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out) end)
	end

	-- Outer razor-sharp border (ZIndex 100, exact rgba(255,255,255,0.09))
	local outerBorder = new("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 100, Parent = Main,
	}, {round(L.R_WIN)})
	local outerStroke = stroke("border", 1, C.borderTr); outerStroke.Parent = outerBorder
	themed(function(instant) set(outerStroke, {Color = C.border, Transparency = C.borderTr}, instant) end)

	----------------------------------------------------------------
	-- TABS & AUTO-HIDE ON SCROLL
	----------------------------------------------------------------
	local Tabs, Pages, TabOrder, Current = {}, {}, {}, nil
	local showTabNames = CFG.ShowTabNames
	local tabsHidden = false
	local subPageLock = false
	local navTweens = {}
	local function setTabsHidden(hidden, force)
		if _lay.mode == "new" then return end
		if subPageLock and not force then hidden = true end
		if tabsHidden == hidden then return end
		tabsHidden = hidden
		for _, tw in ipairs(navTweens) do pcall(function() tw:Cancel() end) end
		table.clear(navTweens)
		if hidden then
			table.insert(navTweens, tweenE(NavHolder, 0.22, {Size = UDim2.new(1, 0, 0, 0)}, Enum.EasingStyle.Quint))
			table.insert(navTweens, tweenE(Content, 0.22, {Position = UDim2.fromOffset(0, L.TOP), Size = UDim2.new(1, 0, 1, -(L.TOP + L.FOOT))}, Enum.EasingStyle.Quint))
		else
			table.insert(navTweens, tweenE(NavHolder, 0.22, {Size = UDim2.new(1, 0, 0, L.NAV)}, Enum.EasingStyle.Quint))
			table.insert(navTweens, tweenE(Content, 0.22, {Position = UDim2.fromOffset(0, L.TOP + L.NAV), Size = UDim2.new(1, 0, 1, -(L.TOP + L.NAV + L.FOOT))}, Enum.EasingStyle.Quint))
		end
	end

	local function moveActivePill(_) end
	local function paintTabs(instant)
		local d = instant and 0 or 0.16
		for n, t in pairs(Tabs) do
			local on = (n == Current)
			t.btn.BackgroundColor3 = C.tabOn
			tween(t.btn, d, {BackgroundTransparency = on and C.tabOnTr or 1})
			t.line.Color = C.tabLine
			tween(t.line, d, {Transparency = on and C.tabLineTr or 1})
			tween(t.ico, d, {ImageColor3 = on and C.text or C.sub})
			tween(t.lbl, d, {TextColor3 = on and C.text or C.sub})
		end
	end
	themed(function(instant) paintTabs(instant) end)

	local function layoutTabs(instant)
		local isNew = (_lay.mode == "new")
		if isNew then
			local curW = showTabNames and _lay.sideW or 58
			local sSz = UDim2.new(0, curW, 1, -(L.TOP + L.FOOT))
			local cPos = UDim2.fromOffset(curW, L.TOP)
			local cSz = UDim2.new(1, -curW, 1, -(L.TOP + L.FOOT))
			if instant then
				_lay.side.Size = sSz
				Content.Position = cPos
				Content.Size = cSz
			else
				tweenE(_lay.side, 0.24, {Size = sSz}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				tweenE(Content, 0.24, {Position = cPos, Size = cSz}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			end
		end
		for n, t in pairs(Tabs) do
			local isSettings = (n == "Settings" or n == "ตั้งค่า" or t.pinBottom)
			if isNew then
				t.btn.Parent = isSettings and _lay.sideBottom or _lay.sideList
				t.btn.AutomaticSize = Enum.AutomaticSize.None
				t.btn.Size = UDim2.new(1, 0, 0, 34)
				t.lbl.Visible = showTabNames
				local layBtn = t.btn:FindFirstChildOfClass("UIListLayout")
				if layBtn then layBtn.HorizontalAlignment = showTabNames and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Center end
				local pBtn = t.btn:FindFirstChildOfClass("UIPadding")
				if pBtn then
					pBtn.PaddingLeft = UDim.new(0, showTabNames and 12 or 0)
					pBtn.PaddingRight = UDim.new(0, showTabNames and 10 or 0)
				end
			else
				t.btn.Parent = NavScroll
				local layBtn = t.btn:FindFirstChildOfClass("UIListLayout")
				if layBtn then layBtn.HorizontalAlignment = Enum.HorizontalAlignment.Center end
				local pBtn = t.btn:FindFirstChildOfClass("UIPadding")
				if pBtn then
					pBtn.PaddingLeft = UDim.new(0, 10)
					pBtn.PaddingRight = UDim.new(0, 10)
				end
				if showTabNames then
					t.btn.AutomaticSize = Enum.AutomaticSize.X
					t.btn.Size = UDim2.fromOffset(0, 34)
					t.lbl.Visible = true
				else
					t.btn.AutomaticSize = Enum.AutomaticSize.None
					t.btn.Size = UDim2.fromOffset(36, 34)
					t.lbl.Visible = false
				end
			end
		end
		paintTabs(true)
	end
	_lay.apply = function(mode, instant)
		_lay.mode = (mode == "old") and "old" or "new"
		State.layoutMode = _lay.mode
		local isNew = (_lay.mode == "new")
		L.W = isNew and _lay.newW or _lay.oldW
		L.H = isNew and _lay.newH or _lay.oldH
		local winSz = UDim2.fromOffset(L.W, L.H)
		local curW = showTabNames and _lay.sideW or 58
		local cPos = isNew and UDim2.fromOffset(curW, L.TOP) or UDim2.fromOffset(0, L.TOP + L.NAV)
		local cSz = isNew and UDim2.new(1, -curW, 1, -(L.TOP + L.FOOT)) or UDim2.new(1, 0, 1, -(L.TOP + L.NAV + L.FOOT))
		_lay.side.Visible = isNew
		NavHolder.Visible = not isNew
		if instant then
			Root.Size = winSz
			Inner.Size = winSz
			Content.Position = cPos
			Content.Size = cSz
			if isNew then _lay.side.Size = UDim2.new(0, curW, 1, -(L.TOP + L.FOOT)) end
		else
			tweenE(Root, 0.28, {Size = winSz}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			tweenE(Inner, 0.28, {Size = winSz}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			tweenE(Content, 0.28, {Position = cPos, Size = cSz}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			if isNew then
				tweenE(_lay.side, 0.26, {Size = UDim2.new(0, curW, 1, -(L.TOP + L.FOOT))}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			end
		end
		if not manualScaled then
			local targetSc = CFG.AutoScale and autoScale() or CFG.Scale
			if instant then
				Scale.Scale = targetSc
			else
				tweenE(Scale, 0.24, {Scale = targetSc}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			end
			notifyUiScaleLabels()
		end
		layoutTabs(instant)
		if type(_lay.cbs) == "table" then
			for _, fn in ipairs(_lay.cbs) do pcall(fn, _lay.mode) end
		end
		saveState()
	end

	local function reveal(btn)
		task.defer(function()
			local s = navScale()
			local w = NavScroll.AbsoluteWindowSize.X / s
			local left = (btn.AbsolutePosition.X - NavScroll.AbsolutePosition.X) / s
			local right = left + btn.AbsoluteSize.X / s
			local cur = NavScroll.CanvasPosition.X
			local margin = 18
			local target
			if left < margin then target = cur + left - margin
			elseif right > w - margin then target = cur + right - (w - margin) end
			if target then
				tweenE(NavScroll, 0.25, {CanvasPosition = Vector2.new(math.clamp(target, 0, navMax()), 0)}, Enum.EasingStyle.Quint)
			end
		end)
	end

	local slideToken = 0
	local function selectTab(name)
		if Current == name or not Tabs[name] then return end
		subPageLock = false
		setTabsHidden(false, true)
		local prev = Current
		local prevIdx = prev and Tabs[prev] and Tabs[prev].idx or 0
		local nextIdx = Tabs[name].idx or 0
		local dir = (prev == nil) and 0 or ((nextIdx >= prevIdx) and 1 or -1)
		Current = name
		slideToken += 1
		local myTok = slideToken
		setTabsHidden(false)
		paintTabs(false)
		-- Hide previous/other pages instantly so ZERO overlapping ghosting occurs
		for n, p in pairs(Pages) do
			if n ~= name then
				p.Holder.Visible = false
				p.Holder.Position = UDim2.fromOffset(0, 0)
			end
		end
		local nextH = Pages[name].Holder
		if dir ~= 0 then
			nextH.Position = UDim2.fromOffset(dir * 18, 0)
			nextH.Visible = true
			tweenE(nextH, 0.28, {Position = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		else
			nextH.Position = UDim2.fromOffset(0, 0)
			nextH.Visible = true
		end
		local _ = myTok
		reveal(Tabs[name].btn)
		task.defer(function() if Current == name then moveActivePill(prev == nil) end end)
	end

	local function addTab(name, ic)
		if Tabs[name] then return Pages[name] end
		ic = (ic and LUCIDE[ic]) and ic or "list"
		local btn = new("TextButton", {
			Name = name, LayoutOrder = #TabOrder + 1, Size = UDim2.fromOffset(0, 34),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = C.tabOn, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = NavScroll,
		}, {
			round(L.R_TAB),
			new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}),
			new("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
				VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})
		local line = stroke("tabLine", 1, 1); line.Parent = btn
		local ico = icon(btn, ic, 15, "sub")
		ico.LayoutOrder = 1
		local lbl = T{
			p = btn, t = name, f = sans(W_.Medium), s = 13.5, c = "sub",
			sz = UDim2.new(0, 0, 1, 0),
		}
		lbl.LayoutOrder = 2
		lbl.AutomaticSize = Enum.AutomaticSize.X
		lbl.TextTruncate = Enum.TextTruncate.None
		Tabs[name] = {btn = btn, lbl = lbl, ico = ico, line = line, idx = #TabOrder + 1}
		table.insert(TabOrder, name)

		local holder = new("Frame", {
			Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
			Visible = false, Parent = Content,
		})
		local scroller = new("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.new(1, 1, 1), ScrollBarImageTransparency = 0.88,
			ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.Never,
			Parent = holder,
		}, {
			new("UIPadding", {PaddingLeft = UDim.new(0, L.PAD), PaddingRight = UDim.new(0, L.PAD), PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 14)}),
			new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local lastY = 0
		scroller:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			local y = scroller.CanvasPosition.Y
			if y > 18 and y > lastY + 4 then setTabsHidden(true)
			elseif y < lastY - 4 or y <= 10 then setTabsHidden(false) end
			lastY = y
		end)
		local page = {Name = name, Holder = holder, Scroller = scroller}
		Pages[name] = page

		btn.InputBegan:Connect(navPress)
		btn.MouseButton1Click:Connect(function() if not navDrag.moved then selectTab(name) end end)
		btn.MouseEnter:Connect(function()
			if Current ~= name then tween(lbl, 0.12, {TextColor3 = C.text}); tween(ico, 0.12, {ImageColor3 = C.text}) end
		end)
		btn.MouseLeave:Connect(function()
			if Current ~= name then tween(lbl, 0.12, {TextColor3 = C.sub}); tween(ico, 0.12, {ImageColor3 = C.sub}) end
		end)

		layoutTabs()
		if not Current then selectTab(name) end
		return page
	end

	----------------------------------------------------------------
	-- AMBIENT THEME EFFECTS + THEME SWITCHER
	----------------------------------------------------------------
	local shaded = false
	local ambientOn = (State.ambientOn == nil) and true or (State.ambientOn == true)
	local activeThemeName = CFG.Theme or "Classic"
	local AmbientLayer = new("Frame", {
		Name = "AmbientLayer", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		ZIndex = 0, ClipsDescendants = true, Parent = Inner,
	}, {round(L.R_WIN)})
	-- Outer click-through decoration layer on Root (keeps ALL header buttons 100% locked!)
	local OuterDecoLayer = new("Frame", {
		Name = "OuterDecoLayer", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		ZIndex = 120, Active = false, Parent = Root,
	})
	local ThemeFlash = new("Frame", {
		Name = "ThemeFlash", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.accent,
		BackgroundTransparency = 1, ZIndex = 12, Parent = Inner,
	}, {round(L.R_WIN)})
	local ambientToken = 0

	local function rebuildAmbient(tName)
		ambientToken += 1
		local myTok = ambientToken
		for _, ch in ipairs(AmbientLayer:GetChildren()) do ch:Destroy() end
		for _, ch in ipairs(OuterDecoLayer:GetChildren()) do ch:Destroy() end
		if not ambientOn then return end

		local rng = Random.new()

		-- Shared helper: twinkling decal star/sparkle pool
		local function addTwinkleStars(count, cols, xMin, xMax, yMin, yMax, szLo, szHi, zIdx, brightLo, brightHi)
			if THEME_ASSETS.ClassicStar == "" then return end
			for sIdx = 1, count do
				local isHero = (sIdx % 3 == 0)
				local sz = isHero and rng:NextInteger(szLo + 4, szHi + 4) or rng:NextInteger(szLo, szHi)
				local sx = rng:NextNumber(xMin, xMax)
				local sy = rng:NextNumber(yMin, yMax)
				local col = cols[((sIdx - 1) % #cols) + 1]
				local st = new("ImageLabel", {
					Size = UDim2.fromOffset(sz, sz), AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(sx, sy), BackgroundTransparency = 1,
					Image = THEME_ASSETS.ClassicStar, ImageColor3 = col,
					ImageTransparency = rng:NextNumber(0.52, 0.88), ScaleType = Enum.ScaleType.Fit,
					ZIndex = zIdx, Parent = AmbientLayer,
				})
				task.spawn(function()
					task.wait(rng:NextNumber(0, 2.2))
					local bright = true
					while Gui.Parent and ambientToken == myTok and st.Parent do
						if not Root.Visible or shaded then task.wait(0.6); continue end
						bright = not bright
						local dur = rng:NextNumber(1.15, 2.45)
						tweenE(st, dur, {
							ImageTransparency = bright and rng:NextNumber(brightLo, brightHi) or rng:NextNumber(0.78, 0.96),
							Rotation = bright and rng:NextInteger(-16, 16) or rng:NextInteger(-34, 34),
						}, Enum.EasingStyle.Sine)
						task.wait(dur + rng:NextNumber(0.12, 0.52))
					end
				end)
			end
		end

		-- 1. CHRISTMAS: Clean deep pine glass + silky full-window gradients + fairy bulbs + swaying holly + gentle snow!
		if tName == "Christmas" then
			-- Full-window soft icy top fade (NO horizontal seam!)
			new("Frame", {
				Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(168, 224, 240),
				BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 0, Parent = AmbientLayer,
			}, {
				round(L.R_WIN),
				new("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0.00, 0.915),
						NumberSequenceKeypoint.new(0.42, 0.985),
						NumberSequenceKeypoint.new(1.00, 1.00),
					}),
				}),
			})
			-- Full-window subtle warm gold base glow (NO hard cutoff line!)
			new("Frame", {
				Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(243, 210, 122),
				BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 0, Parent = AmbientLayer,
			}, {
				round(L.R_WIN),
				new("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0.00, 1.00),
						NumberSequenceKeypoint.new(0.58, 0.985),
						NumberSequenceKeypoint.new(1.00, 0.92),
					}),
				}),
			})
			-- Clean single garland wire tucked softly along top edge
			new("Frame", {Size = UDim2.new(1, -44, 0, 1), Position = UDim2.fromOffset(22, 6), BackgroundColor3 = rgb(175, 210, 192), BackgroundTransparency = 0.74, BorderSizePixel = 0, ZIndex = 2, Parent = AmbientLayer})
			local bulbCols = {rgb(248, 113, 113), rgb(250, 204, 21), rgb(74, 222, 128), rgb(125, 211, 252)}
			local bulbRow = new("Frame", {Size = UDim2.new(1, -48, 0, 12), Position = UDim2.fromOffset(24, 2), BackgroundTransparency = 1, ZIndex = 3, Parent = AmbientLayer}, {
				new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 32)}),
			})
			for b = 1, 16 do
				local bc = bulbCols[((b - 1) % #bulbCols) + 1]
				local bulb = new("Frame", {Size = UDim2.fromOffset(4, 7), BackgroundColor3 = bc, BackgroundTransparency = 0.16, BorderSizePixel = 0, Parent = bulbRow}, {round("full")})
				new("Frame", {Size = UDim2.fromOffset(2, 2), Position = UDim2.fromOffset(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.30, BorderSizePixel = 0, Parent = bulb}, {round("full")})
				task.spawn(function()
					task.wait((b % 5) * 0.18)
					local dim = false
					while Gui.Parent and ambientToken == myTok and bulb.Parent do
						dim = not dim
						tween(bulb, 0.90, {BackgroundTransparency = dim and 0.72 or 0.12})
						task.wait(0.95)
					end
				end)
			end
			addTwinkleStars(6, {rgb(243, 210, 122), rgb(230, 248, 255)}, 0.06, 0.94, 0.10, 0.88, 8, 12, 1, 0.28, 0.48)
			if THEME_ASSETS.ChristmasHolly ~= "" then
				local holly = new("ImageLabel", {
					Name = "ChristmasHolly",
					Size = UDim2.fromOffset(56, 56), AnchorPoint = Vector2.new(0.45, 0.36),
					Position = UDim2.new(0, 6, 0, 2), BackgroundTransparency = 1,
					Image = THEME_ASSETS.ChristmasHolly, ScaleType = Enum.ScaleType.Fit,
					Active = false, ZIndex = 122, Parent = OuterDecoLayer,
				})
				task.spawn(function()
					local left = true
					while Gui.Parent and ambientToken == myTok and holly.Parent do
						left = not left
						tweenE(holly, 2.7, {Rotation = left and -3 or 3}, Enum.EasingStyle.Sine)
						task.wait(2.75)
					end
				end)
			end
		end

		-- 2. HALLOWEEN: Ultra-clean midnight violet + silky full-window amber glow (ZERO horizontal lines or boxy bands!)
		if tName == "Halloween" then
			-- Full-window smooth diagonal moonlight-amber glow
			new("Frame", {
				Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(245, 158, 11),
				BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 0, Parent = AmbientLayer,
			}, {
				round(L.R_WIN),
				new("UIGradient", {
					Rotation = 225,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0.00, 0.88),
						NumberSequenceKeypoint.new(0.38, 0.965),
						NumberSequenceKeypoint.new(0.75, 1.00),
						NumberSequenceKeypoint.new(1.00, 1.00),
					}),
				}),
			})
			-- Full-window smooth violet-ember dusk vignette (melts seamlessly edge-to-edge)
			new("Frame", {
				Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(107, 33, 168),
				BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 0, Parent = AmbientLayer,
			}, {
				round(L.R_WIN),
				new("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0.00, 1.00),
						NumberSequenceKeypoint.new(0.55, 0.98),
						NumberSequenceKeypoint.new(1.00, 0.90),
					}),
				}),
			})
			addTwinkleStars(7, {rgb(255, 224, 160), rgb(216, 180, 254)}, 0.06, 0.94, 0.10, 0.86, 8, 12, 1, 0.30, 0.50)
			if THEME_ASSETS.HalloweenMoon ~= "" then
				local moon = new("ImageLabel", {
					Name = "HalloweenMoon",
					Size = UDim2.fromOffset(76, 76), AnchorPoint = Vector2.new(0.5, 0.36),
					Position = UDim2.new(1, 16, 0, 8), BackgroundTransparency = 1,
					Image = THEME_ASSETS.HalloweenMoon, ImageColor3 = rgb(255, 232, 186),
					ScaleType = Enum.ScaleType.Fit, Active = false, ZIndex = 122, Parent = OuterDecoLayer,
				})
				task.spawn(function()
					local up = true
					while Gui.Parent and ambientToken == myTok and moon.Parent do
						up = not up
						tweenE(moon, 3.0, {Position = UDim2.new(1, 16, 0, up and 3 or 12), Rotation = up and -4 or 4}, Enum.EasingStyle.Sine)
						task.wait(3.05)
					end
				end)
			end
		end

		-- 3. HACKER: Clean matrix micro-grid + radar scanline + subtle falling glyphs + neon diamond holos!
		if tName == "Hacker" then
			new("Frame", {
				Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(34, 197, 94),
				BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 0, Parent = AmbientLayer,
			}, {
				round(L.R_WIN),
				new("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0.00, 0.915),
						NumberSequenceKeypoint.new(0.42, 0.985),
						NumberSequenceKeypoint.new(1.00, 1.00),
					}),
				}),
			})
			for gx = 1, 7 do
				new("Frame", {
					Size = UDim2.new(0, 1, 1, 0), Position = UDim2.fromScale(gx / 8, 0),
					BackgroundColor3 = rgb(74, 222, 128), BackgroundTransparency = 0.974,
					BorderSizePixel = 0, ZIndex = 0, Parent = AmbientLayer,
				})
			end
			for gy = 1, 4 do
				new("Frame", {
					Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromScale(0, gy / 5),
					BackgroundColor3 = rgb(74, 222, 128), BackgroundTransparency = 0.974,
					BorderSizePixel = 0, ZIndex = 0, Parent = AmbientLayer,
				})
			end
			local scan = new("Frame", {
				Size = UDim2.new(1, 0, 0, 2), Position = UDim2.fromScale(0, -0.05),
				BackgroundColor3 = rgb(74, 222, 128), BackgroundTransparency = 0.78,
				BorderSizePixel = 0, ZIndex = 2, Parent = AmbientLayer,
			}, {
				new("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0.00, 1.0),
						NumberSequenceKeypoint.new(0.50, 0.20),
						NumberSequenceKeypoint.new(1.00, 1.0),
					}),
				}),
			})
			task.spawn(function()
				while Gui.Parent and ambientToken == myTok and scan.Parent do
					if not Root.Visible or shaded then task.wait(0.6); continue end
					scan.Position = UDim2.fromScale(0, -0.04)
					local tw = TweenService:Create(scan, TweenInfo.new(4.6, Enum.EasingStyle.Linear), {Position = UDim2.fromScale(0, 1.04)})
					tw:Play(); tw.Completed:Wait()
					task.wait(1.6)
				end
			end)
			local glyphs = {"0", "1", "A", "F", "X", "<", ">", "#", "*", "7"}
			for c = 1, 7 do
				local cx = 0.05 + (c - 1) * 0.135 + rng:NextNumber(-0.015, 0.015)
				local lines = {}
				local lineCnt = rng:NextInteger(5, 7)
				for k = 1, lineCnt do
					lines[k] = glyphs[rng:NextInteger(1, #glyphs)]
				end
				local colLbl = new("TextLabel", {
					Size = UDim2.fromOffset(18, lineCnt * 14),
					Position = UDim2.fromScale(cx, rng:NextNumber(-0.35, 0.90)),
					BackgroundTransparency = 1, Font = Enum.Font.RobotoMono, TextSize = 11,
					Text = table.concat(lines, "\n"), TextColor3 = rgb(74, 222, 128),
					TextTransparency = rng:NextNumber(0.86, 0.93), LineHeight = 1.05,
					ZIndex = 1, Parent = AmbientLayer,
				})
				task.spawn(function()
					while Gui.Parent and ambientToken == myTok and colLbl.Parent do
						local dur = rng:NextNumber(5.8, 9.8)
						local tw = TweenService:Create(colLbl, TweenInfo.new(dur, Enum.EasingStyle.Linear), {Position = UDim2.fromScale(cx, 1.05)})
						tw:Play(); tw.Completed:Wait()
						if ambientToken ~= myTok or not colLbl.Parent then break end
						colLbl.Position = UDim2.fromScale(cx, -0.32)
					end
				end)
			end
			if THEME_ASSETS.HackerDiamond ~= "" then
				for d = 1, 8 do
					local sz = (d % 4 == 0) and rng:NextInteger(20, 26) or rng:NextInteger(12, 18)
					local sx = rng:NextNumber(0.06, 0.94)
					local sy = rng:NextNumber(0.08, 0.92)
					local diam = new("ImageLabel", {
						Size = UDim2.fromOffset(sz, sz), AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(sx, sy), BackgroundTransparency = 1,
						Image = THEME_ASSETS.HackerDiamond, ImageColor3 = (d % 2 == 0) and rgb(74, 222, 128) or rgb(134, 239, 172),
						ImageTransparency = rng:NextNumber(0.56, 0.84), ScaleType = Enum.ScaleType.Fit,
						ZIndex = 1, Parent = AmbientLayer,
					})
					task.spawn(function()
						task.wait(rng:NextNumber(0, 1.8))
						local up = true
						while Gui.Parent and ambientToken == myTok and diam.Parent do
							up = not up
							local dur = rng:NextNumber(2.0, 3.6)
							tweenE(diam, dur, {
								Position = UDim2.fromScale(sx, math.clamp(sy + (up and -0.04 or 0.04), 0.05, 0.95)),
								ImageTransparency = up and rng:NextNumber(0.36, 0.56) or rng:NextNumber(0.76, 0.90),
							}, Enum.EasingStyle.Sine)
							task.wait(dur + 0.08)
						end
					end)
				end
			end
		end

		-- 4. CLASSIC: Clean platinum obsidian glass + dual sheen beams + 14 twinkling stars!
		if tName == "Classic" then
			new("Frame", {
				Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(210, 222, 240),
				BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 0, Parent = AmbientLayer,
			}, {
				round(L.R_WIN),
				new("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0.00, 0.945),
						NumberSequenceKeypoint.new(0.38, 0.992),
						NumberSequenceKeypoint.new(1.00, 1.00),
					}),
				}),
			})
			local beam = new("Frame", {
				Size = UDim2.new(0, 170, 0.96, 0), Position = UDim2.new(-0.35, 0, 0.02, 0),
				Rotation = 22, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.964,
				BorderSizePixel = 0, ZIndex = 0, Parent = AmbientLayer,
			}, {
				new("UIGradient", {Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0.22),
					NumberSequenceKeypoint.new(1, 1),
				})}),
			})
			local beam2 = new("Frame", {
				Size = UDim2.new(0, 36, 0.96, 0), Position = UDim2.new(-0.22, 0, 0.02, 0),
				Rotation = 22, BackgroundColor3 = rgb(235, 242, 255), BackgroundTransparency = 0.950,
				BorderSizePixel = 0, ZIndex = 0, Parent = AmbientLayer,
			}, {
				new("UIGradient", {Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0.18),
					NumberSequenceKeypoint.new(1, 1),
				})}),
			})
			task.spawn(function()
				while Gui.Parent and ambientToken == myTok and beam.Parent do
					if not Root.Visible or shaded then task.wait(0.6); continue end
					beam.Position = UDim2.new(-0.35, 0, 0.02, 0)
					beam2.Position = UDim2.new(-0.22, 0, 0.02, 0)
					local tw1 = TweenService:Create(beam, TweenInfo.new(5.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Position = UDim2.new(1.25, 0, 0.02, 0)})
					local tw2 = TweenService:Create(beam2, TweenInfo.new(5.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Position = UDim2.new(1.38, 0, 0.02, 0)})
					tw1:Play(); tw2:Play(); tw1.Completed:Wait()
					task.wait(2.8)
				end
			end)
			addTwinkleStars(10, {rgb(245, 248, 255), rgb(214, 224, 242)}, 0.05, 0.95, 0.08, 0.92, 9, 15, 1, 0.20, 0.38)
		end

		-- 5. XIANXIA (PREMIUM): Seamless Fang Yuan + full-window warm lantern rim glow + golden stars + Qi motes!
		if tName == "Xianxia" then
			if THEME_ASSETS.XianxiaBG ~= "" then
				new("ImageLabel", {
					Name = "FangYuanBG",
					Size = UDim2.new(0, 415, 1.06, 0), AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
					Image = THEME_ASSETS.XianxiaBG, ImageColor3 = rgb(232, 208, 200),
					ImageTransparency = 0.34, ScaleType = Enum.ScaleType.Fit, ZIndex = 0, Parent = AmbientLayer,
				}, {round(L.R_WIN)})
				new("Frame", {
					Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(14, 9, 11),
					BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 1, Parent = AmbientLayer,
				}, {
					round(L.R_WIN),
					new("UIGradient", {
						Rotation = 0,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0.00, 0.02),
							NumberSequenceKeypoint.new(0.40, 0.16),
							NumberSequenceKeypoint.new(0.70, 0.62),
							NumberSequenceKeypoint.new(1.00, 0.84),
						}),
					}),
				})
				-- Full-window warm lantern corner glow (seamless, zero horizontal line)
				new("Frame", {
					Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(232, 152, 86),
					BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 2, Parent = AmbientLayer,
				}, {
					round(L.R_WIN),
					new("UIGradient", {
						Rotation = 225,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0.00, 0.86),
							NumberSequenceKeypoint.new(0.36, 0.965),
							NumberSequenceKeypoint.new(0.70, 1.00),
							NumberSequenceKeypoint.new(1.00, 1.00),
						}),
					}),
				})
				-- Smooth full-window crimson-jade mist rising from bottom
				new("Frame", {
					Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(88, 28, 34),
					BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 2, Parent = AmbientLayer,
				}, {
					round(L.R_WIN),
					new("UIGradient", {
						Rotation = 90,
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0.00, 1.00),
							NumberSequenceKeypoint.new(0.58, 0.96),
							NumberSequenceKeypoint.new(1.00, 0.72),
						}),
					}),
				})
			end
			addTwinkleStars(7, {rgb(240, 208, 128), rgb(232, 198, 117), rgb(134, 239, 198)}, 0.50, 0.96, 0.08, 0.88, 8, 13, 3, 0.24, 0.44)
			if THEME_ASSETS.XianxiaLantern ~= "" then
				local lantern = new("ImageLabel", {
					Name = "XianxiaLantern",
					Size = UDim2.fromOffset(66, 66), AnchorPoint = Vector2.new(0.5, 0.04),
					Position = UDim2.new(1, -34, 0, -4), BackgroundTransparency = 1,
					Image = THEME_ASSETS.XianxiaLantern, ImageColor3 = rgb(255, 236, 214),
					ImageTransparency = 0.12, ScaleType = Enum.ScaleType.Fit,
					Active = false, ZIndex = 3, Parent = AmbientLayer,
				})
				task.spawn(function()
					local left = true
					while Gui.Parent and ambientToken == myTok and lantern.Parent do
						left = not left
						tweenE(lantern, 2.4, {Rotation = left and -5 or 5}, Enum.EasingStyle.Sine)
						task.wait(2.45)
					end
				end)
			end
		end

		-- Layered drifting ambient specks for all 5 themes
		local count = (tName == "Xianxia") and 24 or ((tName == "Christmas") and 22 or ((tName == "Halloween") and 18 or 16))
		local baseCols = {
			Classic = {rgb(255, 255, 255), rgb(210, 220, 236), rgb(185, 198, 220)},
			Halloween = {rgb(251, 146, 60), rgb(245, 158, 11), rgb(192, 132, 252)},
			Christmas = {rgb(245, 250, 255), rgb(220, 240, 255), rgb(243, 210, 122)},
			Hacker = {rgb(34, 197, 94), rgb(74, 222, 128), rgb(134, 239, 172)},
			Xianxia = {rgb(232, 198, 117), rgb(239, 91, 99), rgb(82, 209, 160)},
		}
		local pal = baseCols[tName] or baseCols.Classic

		for i = 1, count do
			local col = pal[((i - 1) % #pal) + 1]
			local isStreak = (tName == "Hacker")
			local w = isStreak and 2 or ((i % 4 == 0) and rng:NextInteger(3, 4) or 2)
			local h = isStreak and rng:NextInteger(12, 24) or w
			local startX = rng:NextNumber(0.03, 0.97)
			local startY = rng:NextNumber(-0.08, 1.0)
			local baseTr = (tName == "Classic") and 0.56
				or ((tName == "Xianxia") and ((i % 3 == 0) and 0.28 or 0.52)
				or ((tName == "Christmas") and ((i % 4 == 0) and 0.30 or 0.44)
				or ((tName == "Halloween") and 0.42 or 0.48)))

			local dot = new("Frame", {
				Size = UDim2.fromOffset(w, h), Position = UDim2.fromScale(startX, startY),
				BackgroundColor3 = col, BackgroundTransparency = baseTr,
				BorderSizePixel = 0, ZIndex = 3, Parent = AmbientLayer,
			}, {round("full")})

			task.spawn(function()
				while Gui.Parent and ambientToken == myTok and dot.Parent do
					if not Root.Visible or shaded then task.wait(0.6); continue end
					local dur = isStreak and rng:NextNumber(3.4, 5.8) or rng:NextNumber(5.8, 9.8)
					local up = (tName == "Halloween" or tName == "Xianxia")
					local destY = up and -0.08 or 1.08
					local driftX = isStreak and startX or math.clamp(startX + rng:NextNumber(-0.06, 0.06), 0.03, 0.97)
					local tw = TweenService:Create(dot, TweenInfo.new(dur, Enum.EasingStyle.Linear), {Position = UDim2.fromScale(driftX, destY)})
					tw:Play()
					tw.Completed:Wait()
					if ambientToken ~= myTok or not dot.Parent then break end
					startX = rng:NextNumber(0.03, 0.97)
					dot.Position = UDim2.fromScale(startX, up and 1.06 or -0.06)
				end
			end)
		end
	end
	local function setTheme(name)
		if not THEMES[name] then return end
		activeThemeName = name
		loadPalette(name)
		-- Soft glowing pulse transition when switching themes
		ThemeFlash.BackgroundColor3 = C.accent
		ThemeFlash.BackgroundTransparency = 0.86
		tweenE(ThemeFlash, 0.45, {BackgroundTransparency = 1}, Enum.EasingStyle.Quint)
		for _, fn in ipairs(reg) do pcall(fn, false) end
		paintTabs(false)
		rebuildAmbient(name)
	end

	local function stepTab(delta)
		if #TabOrder == 0 then return end
		local idx = 1
		for i, n in ipairs(TabOrder) do if n == Current then idx = i; break end end
		local nxt = ((idx - 1 + delta) % #TabOrder) + 1
		selectTab(TabOrder[nxt])
	end
	navPrevBtn.MouseButton1Click:Connect(function() stepTab(-1) end)
	navNextBtn.MouseButton1Click:Connect(function() stepTab(1) end)
	task.defer(function() rebuildAmbient(activeThemeName) end)

	----------------------------------------------------------------
	-- HEADER SEARCH / GEAR
	----------------------------------------------------------------
	local searchOpen = false
	Ctrl.search.MouseButton1Click:Connect(function()
		searchOpen = not searchOpen
		if searchOpen then
			SearchBox.Visible = true
			tweenE(SearchBox, 0.2, {Size = UDim2.fromOffset(146, 26)}, Enum.EasingStyle.Quint)
			SearchBox:CaptureFocus()
		else
			SearchBox.Text = ""
			tweenE(SearchBox, 0.18, {Size = UDim2.fromOffset(0, 26)}, Enum.EasingStyle.Quint)
			task.delay(0.2, function() if not searchOpen then SearchBox.Visible = false end end)
		end
	end)
	Ctrl.gear.MouseButton1Click:Connect(function() if Tabs["Settings"] then selectTab("Settings") end end)

	----------------------------------------------------------------
	-- PILL / SHADE / FOLD
	----------------------------------------------------------------
	local PillStroke = stroke("tabLine", 1, 0.90)
	local Pill = new("TextButton", {
		Size = UDim2.new(0, 0, 0, 26), AutomaticSize = Enum.AutomaticSize.X,
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8),
		BackgroundColor3 = rgb(16, 18, 22), BackgroundTransparency = 0.44, Text = "", AutoButtonColor = false,
		BorderSizePixel = 0, Visible = false, Parent = Gui,
	}, {
		round("full"), PillStroke,
		new("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 14)}),
		new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 7), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}),
	})
	local PillDot = new("Frame", {LayoutOrder = 1, Size = UDim2.fromOffset(7, 7), Bg = "accent", BackgroundTransparency = 0.30, BorderSizePixel = 0, Parent = Pill}, {round("full")})
	local PillLbl = new("TextLabel", {
		LayoutOrder = 2, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1, Text = CFG.Title .. " " .. CFG.Badge, FontFace = sans(W_.SemiBold), TextSize = 12,
		Tx = "text", TextTransparency = 0.30, Parent = Pill,
	})
	Pill.MouseEnter:Connect(function()
		tween(Pill, 0.14, {BackgroundTransparency = 0.20})
		tween(PillDot, 0.14, {BackgroundTransparency = 0})
		tween(PillLbl, 0.14, {TextTransparency = 0})
		tween(PillStroke, 0.14, {Transparency = 0.80})
	end)
	Pill.MouseLeave:Connect(function()
		tween(Pill, 0.14, {BackgroundTransparency = 0.44})
		tween(PillDot, 0.14, {BackgroundTransparency = 0.30})
		tween(PillLbl, 0.14, {TextTransparency = 0.30})
		tween(PillStroke, 0.14, {Transparency = 0.90})
	end)
	local function pillShow(v)
		if v then
			Pill.Visible = true
			Pill.Position = UDim2.new(0.5, 0, 0, -6)
			tweenE(Pill, 0.28, {Position = UDim2.new(0.5, 0, 0, 10)}, Enum.EasingStyle.Quint)
		else Pill.Visible = false end
	end

	local ResizeGrip
	local outerShadeSc
	local shadeToken = 0
	local activeShadeTweens = {}
	local function cancelShadeTweens()
		for _, tw in ipairs(activeShadeTweens) do
			pcall(function() tw:Cancel() end)
		end
		table.clear(activeShadeTweens)
	end
	local function trackShadeTween(o, t, p, style, dir)
		local tw = tweenE(o, t, p, style, dir)
		table.insert(activeShadeTweens, tw)
		return tw
	end
	local function setShade(v, instant)
		if shaded == v and not instant then return end
		shaded = v
		shadeToken += 1
		local myTok = shadeToken
		cancelShadeTweens()
		ringsVisible(not v)
		if Ctrl.shade and Ctrl.shade.alt then
			if instant then
				Ctrl.shade.alt.Rotation = v and 180 or 0
			else
				trackShadeTween(Ctrl.shade.alt, 0.28, {Rotation = v and 180 or 0}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end
		end
		if Ctrl.shade and Ctrl.shade.dot and not instant then
			Ctrl.shade.dot.Size = UDim2.fromOffset(9, 9)
			trackShadeTween(Ctrl.shade.dot, 0.28, {Size = UDim2.fromOffset(12, 12)}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
		local curH = (Root.Size.Y.Offset > L.TOP) and Root.Size.Y.Offset or L.H
		local curShadeOff = (curH - L.TOP) / 2
		local gm = {Size = v and UDim2.new(1, 0, 0, L.TOP) or UDim2.fromScale(1, 1), Position = UDim2.new(0.5, 0, 0.5, v and -curShadeOff or 0)}
		local gi = {Position = UDim2.new(0.5, 0, 0.5, v and curShadeOff or 0)}
		if instant then
			for k, val in pairs(gm) do Main[k] = val end
			for k, val in pairs(gi) do Inner[k] = val end
			AmbientLayer.Visible = not v
			OuterDecoLayer.Visible = not v
			if outerShadeSc then outerShadeSc.Scale = v and 0.01 or 1 end
			if ResizeGrip then ResizeGrip.Visible = not v end
		else
			if v then
				trackShadeTween(Main, 0.30, gm, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
				trackShadeTween(Inner, 0.30, gi, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
				if outerShadeSc then trackShadeTween(outerShadeSc, 0.18, {Scale = 0.01}, Enum.EasingStyle.Back, Enum.EasingDirection.In) end
				task.delay(0.18, function()
					if shadeToken == myTok and shaded and Gui.Parent then
						OuterDecoLayer.Visible = false
						AmbientLayer.Visible = false
						if ResizeGrip then ResizeGrip.Visible = false end
					end
				end)
			else
				AmbientLayer.Visible = true
				OuterDecoLayer.Visible = true
				if ResizeGrip then ResizeGrip.Visible = true end
				if outerShadeSc then outerShadeSc.Scale = 0.01 end
				trackShadeTween(Main, 0.38, gm, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				trackShadeTween(Inner, 0.38, gi, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				task.delay(0.08, function()
					if shadeToken == myTok and not shaded and Gui.Parent and outerShadeSc then
						trackShadeTween(outerShadeSc, 0.30, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					end
				end)
			end
		end
	end

	local outerSc = new("UIScale", {Parent = OuterDecoLayer}); outerShadeSc = outerSc
	local winOpenSc = new("UIScale", {Scale = 1, Parent = Main})
	local folding = false
	local function foldClose(toPill)
		local waited = 0
		while folding and waited < 0.8 do
			task.wait(0.03)
			waited += 0.03
		end
		if folding or not Root.Visible then return end
		folding = true
		shadeToken += 1
		cancelShadeTweens()
		if shaded then setShade(false, true) end
		ringsVisible(false)
		trackShadeTween(outerSc, 0.16, {Scale = 0.85}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		trackShadeTween(winOpenSc, 0.18, {Scale = 0.93}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		local t = TweenService:Create(Main, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Position = UDim2.new(0.5, 0, 0.5, 16)})
		table.insert(activeShadeTweens, t)
		t:Play(); t.Completed:Wait()
		Root.Visible = false
		OuterDecoLayer.Visible = false
		Main.Size = UDim2.fromScale(1, 1)
		Main.Position = UDim2.fromScale(0.5, 0.5)
		Inner.Position = UDim2.fromScale(0.5, 0.5)
		winOpenSc.Scale = 1
		outerSc.Scale = 1
		if toPill then pillShow(true) end
		folding = false
	end
	local function foldOpen()
		if folding or Root.Visible then return end
		folding = true
		shadeToken += 1
		cancelShadeTweens()
		shaded = false
		pillShow(false)
		AmbientLayer.Visible = true
		if ResizeGrip then ResizeGrip.Visible = true end
		Main.Size = UDim2.fromScale(1, 1)
		Main.Position = UDim2.new(0.5, 0, 0.5, 18)
		Inner.Position = UDim2.fromScale(0.5, 0.5)
		winOpenSc.Scale = 0.93
		OuterDecoLayer.Visible = true
		outerSc.Scale = 0.85
		Root.Visible = true
		local t = TweenService:Create(Main, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = UDim2.fromScale(0.5, 0.5)})
		table.insert(activeShadeTweens, t)
		trackShadeTween(winOpenSc, 0.36, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		task.delay(0.06, function()
			if Gui.Parent and OuterDecoLayer.Visible and not shaded then
				trackShadeTween(outerSc, 0.32, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end
		end)
		t:Play(); t.Completed:Wait()
		ringsVisible(true)
		folding = false
	end

	Pill.MouseButton1Click:Connect(function() task.spawn(foldOpen) end)
	Ctrl.shade.btn.MouseButton1Click:Connect(function() setShade(not shaded) end)
	Ctrl.min.btn.MouseButton1Click:Connect(function() task.spawn(foldClose, true) end)
	Ctrl.close.btn.MouseButton1Click:Connect(function() task.spawn(function() foldClose(false); Gui:Destroy() end) end)
	bind(UIS.InputBegan, function(i, gp)
		if gp or i.UserInputType ~= Enum.UserInputType.Keyboard or i.KeyCode ~= CFG.ToggleKey then return end
		if Root.Visible then task.spawn(foldClose, false) else task.spawn(foldOpen) end
	end)

	-- Header dragging (clamped inside screen)
	local function placeRoot(ox, oy)
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local sc = Scale.Scale
		local hw, hh = L.W * sc / 2, L.H * sc / 2
		local cx = math.clamp(vp.X / 2 + ox, 90 - hw, vp.X - 90 + hw)
		local cy = math.clamp(vp.Y / 2 + oy, hh, math.max(vp.Y - L.TOP * sc + hh, hh))
		Root.Position = UDim2.new(0.5, cx - vp.X / 2, 0.5, cy - vp.Y / 2)
	end
	-- Strict bottom-right corner resize grip (ONLY activates when pressing directly on the corner handle!)
	ResizeGrip = new("TextButton", {
		Name = "ResizeGrip", Size = UDim2.fromOffset(20, 20),
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -2, 1, -2),
		BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
		Active = true, ZIndex = 60, Parent = Inner,
	})
	local gripLine1 = new("Frame", {
		Size = UDim2.fromOffset(10, 1.5), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(12, 12), Rotation = -45,
		Bg = "sub", BackgroundTransparency = 0.58, BorderSizePixel = 0, ZIndex = 61, Parent = ResizeGrip,
	}, {round("full")})
	local gripLine2 = new("Frame", {
		Size = UDim2.fromOffset(5.5, 1.5), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(14, 14), Rotation = -45,
		Bg = "sub", BackgroundTransparency = 0.58, BorderSizePixel = 0, ZIndex = 61, Parent = ResizeGrip,
	}, {round("full")})
	local resizing = false
	do
		local rStart, rStartScale
		local function paintGrip(active)
			tween(gripLine1, 0.14, {BackgroundColor3 = active and C.accent or C.sub, BackgroundTransparency = active and 0.12 or 0.58})
			tween(gripLine2, 0.14, {BackgroundColor3 = active and C.accent or C.sub, BackgroundTransparency = active and 0.12 or 0.58})
		end
		ResizeGrip.MouseEnter:Connect(function() if not resizing then paintGrip(true) end end)
		ResizeGrip.MouseLeave:Connect(function() if not resizing then paintGrip(false) end end)
		bind(ResizeGrip.InputBegan, function(i)
			if isPress(i) and not shaded and not folding then
				resizing = true
				manualScaled = true
				rStart = i.Position
				rStartScale = Scale.Scale
				paintGrip(true)
			end
		end)
		bind(UIS.InputEnded, function(i)
			if isPress(i) and resizing then
				resizing = false
				paintGrip(false)
				State.uiScaleV2 = math.round(Scale.Scale * 100) / 100
				saveState()
				notifyUiScaleLabels()
			end
		end)
		bind(UIS.InputChanged, function(i)
			if resizing and isMove(i) then
				local d = i.Position - rStart
				local delta = (d.X + d.Y) / 760
				Scale.Scale = math.clamp(rStartScale + delta, 0.55, 1.40)
				notifyUiScaleLabels()
			end
		end)
	end

	do
		local dragging, start, startPos
		bind(Top.InputBegan, function(i) if isPress(i) and not resizing then dragging, start, startPos = true, i.Position, Root.Position end end)
		bind(UIS.InputEnded, function(i) if isPress(i) then dragging = false end end)
		bind(UIS.InputChanged, function(i)
			if dragging and not resizing and isMove(i) then
				local d = i.Position - start
				placeRoot(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
			end
		end)
	end

	-- Floating Z reopen button removed per user preference

	Root.Visible = false
	if not CFG.Loading then
		task.spawn(foldOpen)
	end


	----------------------------------------------------------------
	-- NOTIFICATIONS / TOASTS (matched 1:1 to Zenith Lite obsidian glass)
	----------------------------------------------------------------
	local ToastHost = new("Frame", {
		Name = "ToastHost", Size = UDim2.fromOffset(260, 0), AutomaticSize = Enum.AutomaticSize.Y,
		AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -18),
		BackgroundTransparency = 1, ZIndex = 450, Parent = Gui,
	}, {
		new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom}),
	})
	local MAX_TOASTS = 4
	local activeToasts = 0
	local toastQueue = {}
	local toastSeq = 0
	local TOAST_META = {
		info = {ic = "info", col = rgb(148, 163, 184)},
		success = {ic = "check", col = rgb(52, 211, 153)},
		warning = {ic = "bell", col = rgb(251, 191, 36)},
		error = {ic = "x", col = rgb(248, 113, 113)},
	}
	local showToastNow
	local function flushToastQueue()
		while activeToasts < MAX_TOASTS and #toastQueue > 0 do
			local nextOpts = table.remove(toastQueue, 1)
			showToastNow(nextOpts)
		end
	end
	showToastNow = function(nOpts)
		nOpts = nOpts or {}
		activeToasts += 1
		toastSeq += 1
		local kind = nOpts.Type or "info"
		local meta = TOAST_META[kind] or TOAST_META.info
		-- Match UI style: sleek monochrome obsidian + glowing white/theme accent
		local col = (kind == "error") and rgb(248, 113, 113) or ((kind == "warning") and rgb(251, 191, 36) or C.accent)
		local dur = tonumber(nOpts.Duration) or 4.0

		local wrap = new("Frame", {
			LayoutOrder = toastSeq, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, Parent = ToastHost,
		})
		-- Obsidian glass card matching Zenith window (no CanvasGroup black bug!)
		local card = new("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			Position = UDim2.fromOffset(340, 0), BackgroundColor3 = C.winA,
			BackgroundTransparency = 0.03, BorderSizePixel = 0, ClipsDescendants = true, Parent = wrap,
		}, {
			round(13),
			stroke(Color3.new(1, 1, 1), 1, 0.85),
			new("UIGradient", {Rotation = 90, Color = ColorSequence.new(rgb(24, 27, 34), rgb(11, 13, 17))}),
		})
		-- Soft black-and-white / accent glowing spotlight wash from top-left
		new("Frame", {
			Size = UDim2.fromScale(1, 1), BackgroundColor3 = col, BackgroundTransparency = 0,
			BorderSizePixel = 0, ZIndex = 1, Parent = card,
		}, {
			round(13),
			new("UIGradient", {
				Rotation = 28,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.78),
					NumberSequenceKeypoint.new(0.45, 0.94),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}),
		})
		-- Razor-thin top inner sheen
		new("Frame", {
			Size = UDim2.new(1, -28, 0, 1), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 1),
			BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.86, BorderSizePixel = 0, ZIndex = 2, Parent = card,
		})

		local padBox = new("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, ZIndex = 3, Parent = card,
		}, {
			new("UIPadding", {PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 11), PaddingLeft = UDim.new(0, 13), PaddingRight = UDim.new(0, 13)}),
			new("UIListLayout", {Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder}),
		})

		-- Top row: glowing glass icon badge + bold title + subtle body
		local row = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 3, Parent = padBox})
		local icoSq = new("Frame", {
			Size = UDim2.fromOffset(30, 30), BackgroundColor3 = col, BackgroundTransparency = 0.86,
			BorderSizePixel = 0, ZIndex = 3, Parent = row,
		}, {round(9), stroke(col, 1, 0.58)})
		local ic = icon(icoSq, meta.ic, 14.5, col, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
		ic.ZIndex = 4

		local txtCol = new("Frame", {
			Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -40, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, ZIndex = 3, Parent = row,
		}, {
			new("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local ttl = T{p = txtCol, t = nOpts.Title or CFG.Title, f = sans(W_.Bold), s = 12.5, c = "text", sz = UDim2.new(1, 0, 0, 16)}
		ttl.ZIndex = 4
		if nOpts.Content and nOpts.Content ~= "" then
			new("TextLabel", {
				LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1, Text = nOpts.Content, FontFace = sans(W_.Regular), TextSize = 10.8,
				Tx = "sub", TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
				ZIndex = 4, Parent = txtCol,
			})
		end

		-- Bottom-right action pills: Dismiss & Okay (matching frosted glass style)
		local actRow = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, ZIndex = 3, Parent = padBox}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}),
		})

		local closed = false
		local function dismiss()
			if closed then return end
			closed = true
			tweenE(card, 0.24, {Position = UDim2.fromOffset(340, 0)}, Enum.EasingStyle.Quint)
			task.delay(0.26, function()
				if wrap.Parent then wrap:Destroy() end
				activeToasts = math.max(0, activeToasts - 1)
				flushToastQueue()
			end)
		end

		local disBtn = new("TextButton", {
			LayoutOrder = 1, Size = UDim2.fromOffset(56, 22), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.95,
			Text = nOpts.DismissText or "Dismiss", FontFace = sans(W_.SemiBold), TextSize = 10, Tx = "sub",
			AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 4, Parent = actRow,
		}, {round(6), stroke(Color3.new(1, 1, 1), 1, 0.88)})
		disBtn.MouseEnter:Connect(function() tween(disBtn, 0.12, {BackgroundTransparency = 0.90}) end)
		disBtn.MouseLeave:Connect(function() tween(disBtn, 0.12, {BackgroundTransparency = 0.95}) end)
		disBtn.MouseButton1Click:Connect(dismiss)

		local okBtn = new("TextButton", {
			LayoutOrder = 2, Size = UDim2.fromOffset(50, 22), BackgroundColor3 = col, BackgroundTransparency = 0.84,
			Text = nOpts.ActionText or "Okay", FontFace = sans(W_.SemiBold), TextSize = 10, TextColor3 = col,
			AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 4, Parent = actRow,
		}, {round(6), stroke(col, 1, 0.56)})
		okBtn.MouseEnter:Connect(function() tween(okBtn, 0.12, {BackgroundTransparency = 0.72}) end)
		okBtn.MouseLeave:Connect(function() tween(okBtn, 0.12, {BackgroundTransparency = 0.84}) end)
		okBtn.MouseButton1Click:Connect(function()
			if type(nOpts.Callback) == "function" then pcall(nOpts.Callback) end
			dismiss()
		end)

		-- Crisp slide-in from right
		tweenE(card, 0.30, {Position = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Quint)
		if dur > 0 then task.delay(dur, dismiss) end
	end
	local function notify(nOpts)
		nOpts = nOpts or {}
		if activeToasts >= MAX_TOASTS then
			table.insert(toastQueue, nOpts)
			return
		end
		showToastNow(nOpts)
	end

	-- Global Text / Font Size Scale (default 1.15x = +15%, range 0.85x - 1.40x)
	local textScale = math.clamp(tonumber(State.textScale) or 1.15, 0.85, 1.40)
	local baseTextSizes = setmetatable({}, {__mode = "k"})
	local textScaleLabels = {}
	local autoHideSyncFns = {}
	local function syncAutoHideUI()
		for _, fn in ipairs(autoHideSyncFns) do pcall(fn, autoHideOnRun) end
	end
	local function isTextObj(o)
		return o and (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox"))
	end
	local function applyTextScaleTo(o)
		if not isTextObj(o) then return end
		if o.TextScaled then return end
		local attr = o:GetAttribute("_zBaseTS")
		local base = (type(attr) == "number" and attr > 0) and attr or baseTextSizes[o]
		if not base then
			base = o.TextSize
			if base <= 0 then return end
			baseTextSizes[o] = base
			pcall(function() o:SetAttribute("_zBaseTS", base) end)
		else
			baseTextSizes[o] = base
		end
		local scaled = math.max(9, math.floor(base * textScale + 0.5))
		if o.TextSize ~= scaled then
			o.TextSize = scaled
		end
	end
	local function applyTextScaleAll()
		for _, d in ipairs(Gui:GetDescendants()) do
			applyTextScaleTo(d)
		end
		local pct = tostring(math.round(textScale * 100)) .. "%"
		for _, fn in ipairs(textScaleLabels) do
			pcall(fn, pct)
		end
		layoutTabs()
	end
	local function setTextScale(sc)
		textScale = math.clamp(math.round((tonumber(sc) or 1.15) * 20) / 20, 0.85, 1.40)
		State.textScale = textScale
		saveState()
		applyTextScaleAll()
	end

	-- Built-in Language Switcher ("en" / "th", persisted in State.language)
	local lang = (State.language == "th" or (State.language == nil and opts.Language == "th")) and "th" or "en"
	local langCallbacks = {}
	local I18N_TH = {
		["Home"] = "หน้าหลัก",
		["Settings"] = "ตั้งค่า",
		["Players"] = "ผู้เล่น",
		["Online roster in this server"] = "รายชื่อผู้เล่นในเซิร์ฟเวอร์นี้",
		["No player selected"] = "ยังไม่ได้เลือกผู้เล่น",
		["No other players in server"] = "ไม่มีผู้เล่นอื่นในเซิร์ฟเวอร์",
		["Themes, interface style & configuration"] = "ธีม รูปแบบหน้าตา และการตั้งค่า",
		["Search..."] = "ค้นหา...",
		["Theme"] = "ธีม",
		["Themes"] = "ธีม",
		["Interface"] = "หน้าตา UI",
		["Configuration"] = "การตั้งค่า",
		["Utilities"] = "เครื่องมือ",
		["Quick Actions"] = "คำสั่งด่วน",
		["Top Style"] = "สไตล์ปุ่มบน",
		["Show Tab Names"] = "แสดงชื่อแท็บ",
		["Ambient Effects"] = "เอฟเฟกต์พื้นหลัง",
		["Text Size"] = "ขนาดตัวอักษร",
		["Language"] = "ภาษา",
		["Auto Hide on Run"] = "ซ่อน UI อัตโนมัติ",
		["Auto Hide (Yellow Button)"] = "ซ่อนอัตโนมัติ (ปุ่มเหลือง)",
		["Profile"] = "โปรไฟล์",
		["Auto Load Profile"] = "โหลดโปรไฟล์อัตโนมัติ",
		["Save"] = "บันทึก",
		["Load"] = "โหลด",
		["Copy ZUI1 Code"] = "คัดลอกโค้ด",
		["Delete Profile"] = "ลบโปรไฟล์",
		["Ready to play"] = "พร้อมใช้งาน",
		["Anti-AFK"] = "กันหลุด (Anti-AFK)",
		["Auto-Rejoin"] = "เข้าเซิร์ฟใหม่อัตโนมัติ",
		["FPS Boost"] = "เพิ่ม FPS",
		["‹  Prev Tab"] = "‹  แท็บก่อนหน้า",
		["Next Tab  ›"] = "แท็บถัดไป  ›",
		["Test Notification"] = "ทดสอบแจ้งเตือน",
		["Auto"] = "อัตโนมัติ",
	}
	local I18N_EN = {}
	for en, th in pairs(I18N_TH) do I18N_EN[th] = en end
	local function applyLanguageToObj(o)
		if not o then return end
		if o:IsA("TextBox") and o.PlaceholderText ~= "" then
			local map = (lang == "th") and I18N_TH or I18N_EN
			if map[o.PlaceholderText] then o.PlaceholderText = map[o.PlaceholderText] end
		end
		if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text ~= "" then
			local map = (lang == "th") and I18N_TH or I18N_EN
			if map[o.Text] then o.Text = map[o.Text] end
		end
	end
	local function applyLanguageAll()
		for _, d in ipairs(Gui:GetDescendants()) do
			applyLanguageToObj(d)
		end
		for _, fn in ipairs(langCallbacks) do pcall(fn, lang) end
		layoutTabs()
	end
	local function setLanguage(code)
		local target = (code == "th" or code == "TH" or code == "Thai") and "th" or "en"
		lang = target
		State.language = lang
		saveState()
		applyLanguageAll()
	end
	Gui.DescendantAdded:Connect(function(d)
		if isTextObj(d) then
			task.defer(function()
				if d.Parent then
					applyTextScaleTo(d)
					applyLanguageToObj(d)
				end
			end)
		end
	end)

	local Window = {Gui = Gui, Root = Root, Main = Main, Inner = Inner, Tabs = Pages, Colors = C}
	function Window:Notify(nOpts) notify(nOpts) end
	function Window:AddTab(name, iconName) return addTab(name, iconName) end
	function Window:SelectTab(name) selectTab(name) end
	function Window:SetKeyTime(secOrText)
		if type(secOrText) == "string" then
			keyCustomText = secOrText
		else
			keyCustomText = nil
			keyRemaining = math.max(0, tonumber(secOrText) or 0)
		end
		paintKeyTimer()
	end

	-- ============================================================
	-- SPA SUB-PAGE DRILL-DOWN (e-commerce style full view swap!)
	-- Clicking a card completely hides the main tab content and shows
	-- ONLY the dedicated sub-page until the user presses "← Back".
	-- ============================================================
	function Window:AddCatalogTab(tOpts)
		tOpts = tOpts or {}
		local pg = addTab(tOpts.Name or "Catalog", tOpts.Icon or "grid")
		local sc = pg.Scroller

		-- Root host switching cleanly between Main Catalog view & Sub-Page view
		local mainView = new("Frame", {
			Name = "MainCatalogView", LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, Parent = sc,
		}, {
			new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12)}),
		})

		local subView = new("Frame", {
			Name = "SubPageView", LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, Visible = false, Parent = sc,
		}, {
			new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12)}),
		})

		-- Main header
		local headBox = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Parent = mainView})
		T{p = headBox, t = tOpts.Title or tOpts.Name or "", f = sans(W_.Bold), s = 19, c = "text", sz = UDim2.new(1, 0, 0, 22)}
		T{p = headBox, t = tOpts.Subtitle or "", f = sans(W_.Regular), s = 11.2, c = "mute", pos = UDim2.fromOffset(0, 23), sz = UDim2.new(1, 0, 0, 16)}

		-- Clean 2-column category card grid with padding so strokes never clip
		local grid = new("Frame", {
			LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, Parent = mainView,
		}, {
			new("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2)}),
			new("UIGridLayout", {CellSize = UDim2.new(0.5, -5, 0, 92), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder}),
		})

		local subConns = {}
		local function clearSubConns()
			for _, c in ipairs(subConns) do pcall(function() c:Disconnect() end) end
			table.clear(subConns)
		end
		local function bindSub(sig, fn)
			local c = sig:Connect(fn)
			table.insert(subConns, c)
			return c
		end
		Gui.Destroying:Connect(clearSubConns)

		-- Local helper to build controls inside a sub-page
		local function makeToggle(parent, order, label, defaultVal, onChange)
			local st = (defaultVal == true)
			local row = new("TextButton", {LayoutOrder = order, Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = parent})
			T{p = row, t = label, f = sans(W_.Medium), s = 11.4, c = "text", sz = UDim2.new(1, -54, 1, 0)}
			local track = new("Frame", {
				Size = UDim2.fromOffset(38, 21), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
				BackgroundColor3 = st and C.accent or Color3.new(1, 1, 1), BackgroundTransparency = st and 0 or 0.90,
				BorderSizePixel = 0, Parent = row,
			}, {round("full"), stroke("line", 1, C.lineTr)})
			local knob = new("Frame", {
				Size = UDim2.fromOffset(15, 15), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, st and 20 or 3, 0.5, 0),
				BackgroundColor3 = st and rgb(12, 14, 18) or rgb(230, 234, 240), BorderSizePixel = 0, Parent = track,
			}, {round("full")})
			local function apply(v)
				st = v
				tween(track, 0.16, {BackgroundColor3 = st and C.accent or Color3.new(1, 1, 1), BackgroundTransparency = st and 0 or 0.90})
				tweenE(knob, 0.22, {Position = UDim2.new(0, st and 20 or 3, 0.5, 0), BackgroundColor3 = st and rgb(12, 14, 18) or rgb(230, 234, 240)}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				if onChange then pcall(onChange, st) end
			end
			row.MouseButton1Click:Connect(function() apply(not st) end)
			return {Get = function() return st end, Set = apply}
		end

		local function makeSlider(parent, order, label, minV, maxV, defaultV, unit, onChange)
			local val = math.clamp(defaultV or minV, minV, maxV)
			local row = new("Frame", {LayoutOrder = order, Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, Parent = parent})
			T{p = row, t = label, f = sans(W_.Medium), s = 11.4, c = "text", pos = UDim2.fromOffset(0, 4), sz = UDim2.new(1, -74, 0, 18)}
			local pill = new("Frame", {Size = UDim2.fromOffset(58, 19), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 3), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.92, BorderSizePixel = 0, Parent = row}, {round(6), stroke("line", 1, C.lineTr)})
			local pillSc = new("UIScale", {Scale = 1, Parent = pill})
			local valTxt = T{p = pill, t = tostring(val) .. (unit or ""), f = mono(W_.Bold), s = 10, c = "text", xa = Enum.TextXAlignment.Center}
			local hit = new("TextButton", {Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 24), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = row})
			local pct0 = (val - minV) / math.max(maxV - minV, 1)
			local bg = new("Frame", {Size = UDim2.new(1, -20, 0, 5), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88, BorderSizePixel = 0, Parent = hit}, {round("full")})
			local fill = new("Frame", {Size = UDim2.fromScale(pct0, 1), BackgroundColor3 = C.accent, BorderSizePixel = 0, Parent = bg}, {round("full")})
			local halo = new("Frame", {Size = UDim2.fromOffset(11, 11), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(pct0, 0.5), BackgroundColor3 = C.accent, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1, Parent = bg}, {round("full")})
			local dot = new("Frame", {Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(pct0, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2, Parent = bg}, {round("full")})
			local dragging, lastV = false, val
			local function setX(x)
				local pct = math.clamp((x - bg.AbsolutePosition.X) / math.max(bg.AbsoluteSize.X, 1), 0, 1)
				val = math.floor(minV + pct * (maxV - minV) + 0.5)
				tweenE(fill, 0.06, {Size = UDim2.fromScale(pct, 1)}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				tweenE(dot, 0.08, {Position = UDim2.fromScale(pct, 0.5)}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				tweenE(halo, 0.09, {Position = UDim2.fromScale(pct, 0.5)}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				valTxt.Text = tostring(val) .. (unit or "")
				if val ~= lastV then
					lastV = val
					pillSc.Scale = 1.12
					tweenE(pillSc, 0.16, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					if onChange then pcall(onChange, val) end
				end
			end
			hit.InputBegan:Connect(function(i)
				if isPress(i) then
					dragging = true
					halo.BackgroundColor3 = C.accent
					tweenE(dot, 0.18, {Size = UDim2.fromOffset(16, 16)}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					tweenE(halo, 0.22, {Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 0.74}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
					tween(bg, 0.12, {Size = UDim2.new(1, -20, 0, 6)})
					setX(i.Position.X)
				end
			end)
			bindSub(UIS.InputChanged, function(i) if dragging and isMove(i) then setX(i.Position.X) end end)
			bindSub(UIS.InputEnded, function(i)
				if isPress(i) and dragging then
					dragging = false
					tweenE(dot, 0.26, {Size = UDim2.fromOffset(12, 12)}, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)
					tweenE(halo, 0.20, {Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					tween(bg, 0.16, {Size = UDim2.new(1, -20, 0, 5)})
				end
			end)
			return {Get = function() return val end}
		end

		local function makeButton(parent, order, label, primary, onClick)
			local b = new("TextButton", {
				LayoutOrder = order, Size = UDim2.new(1, 0, 0, 32),
				BackgroundColor3 = primary and C.accent or Color3.new(1, 1, 1),
				BackgroundTransparency = primary and 0 or 0.94,
				Text = label, FontFace = sans(W_.SemiBold), TextSize = 11.4,
				TextColor3 = primary and C.accentFg or C.text,
				AutoButtonColor = false, BorderSizePixel = 0, Parent = parent,
			}, {round(8), primary and nil or stroke("line", 1, C.lineTr)})
			local scB = new("UIScale", {Parent = b})
			b.MouseButton1Down:Connect(function() tween(scB, 0.08, {Scale = 0.96}) end)
			b.MouseButton1Up:Connect(function() tweenE(scB, 0.20, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out) end)
			b.MouseLeave:Connect(function() tweenE(scB, 0.16, {Scale = 1}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) end)
			b.MouseButton1Click:Connect(function() if onClick then pcall(onClick) end end)
			return b
		end

		local function closeSubPage()
			clearSubConns()
			subPageLock = false
			setTabsHidden(false, true)
			tweenE(subView, 0.16, {Position = UDim2.fromOffset(22, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			task.delay(0.11, function()
				subView.Visible = false
				subView.Position = UDim2.fromOffset(0, 0)
				mainView.Visible = true
				mainView.Position = UDim2.fromOffset(-14, 0)
				tweenE(mainView, 0.26, {Position = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				sc.CanvasPosition = Vector2.new(0, 0)
			end)
		end

		local function openSubPage(cat)
			clearSubConns()
			for _, ch in ipairs(subView:GetChildren()) do
				if not ch:IsA("UIListLayout") then ch:Destroy() end
			end
			-- Top Back Navigation Bar (nothing from main view is visible!)
			local navRow = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Parent = subView})
			local backBtn = new("TextButton", {
				Size = UDim2.fromOffset(82, 30), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
				Bg = "row", Tr = "rowTr", Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = navRow,
			}, {round(8), stroke("line", 1, C.lineTr)})
			icon(backBtn, "chevron-left", 14, "text", UDim2.new(0, 12, 0.5, 0), Vector2.new(0, 0.5))
			T{p = backBtn, t = "Back", f = sans(W_.SemiBold), s = 11.4, c = "text", pos = UDim2.fromOffset(30, 0), sz = UDim2.new(1, -34, 1, 0)}
			backBtn.MouseButton1Click:Connect(closeSubPage)
			T{p = navRow, t = (tOpts.Name or "Tab") .. "  /  " .. (cat.Title or ""), f = mono(W_.SemiBold), s = 10.5, c = "mute", xa = Enum.TextXAlignment.Right, sz = UDim2.new(1, -96, 1, 0), pos = UDim2.fromOffset(92, 0)}

			-- Dedicated Sub-Page Header
			local sh = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, Parent = subView})
			local icBox = new("Frame", {Size = UDim2.fromOffset(36, 36), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = C.accent, BackgroundTransparency = 0.86, BorderSizePixel = 0, Parent = sh}, {round(9), stroke(C.accent, 1, 0.60)})
			icon(icBox, cat.Icon or "layers", 17, "accent", UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
			T{p = sh, t = cat.Title or "Detail", f = sans(W_.Bold), s = 17, c = "text", pos = UDim2.fromOffset(48, 2), sz = UDim2.new(1, -48, 0, 22)}
			T{p = sh, t = cat.Desc or "", f = sans(W_.Regular), s = 11, c = "mute", pos = UDim2.fromOffset(48, 24), sz = UDim2.new(1, -48, 0, 16)}

			-- Spacious 2-column sub-page card body
			local bodyRow = new("Frame", {LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = subView})
			local leftCol = new("Frame", {Size = UDim2.new(0.5, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = bodyRow}, {new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10)})})
			local rightCol = new("Frame", {Position = UDim2.new(0.5, 6, 0, 0), Size = UDim2.new(0.5, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = bodyRow}, {new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10)})})

			local function makeCard(parent, order, icName, title)
				local card = new("Frame", {LayoutOrder = order, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Bg = "sec", Tr = "secTr", BorderSizePixel = 0, Parent = parent}, {round(11), stroke("line", 1, C.lineTr)})
				local pad = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = card}, {
					new("UIPadding", {PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}),
					new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2)}),
				})
				local hd = new("Frame", {LayoutOrder = 0, Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Parent = pad})
				icon(hd, icName, 14, "accent", UDim2.new(0, 0, 0.5, 0), Vector2.new(0, 0.5))
				T{p = hd, t = title, f = sans(W_.SemiBold), s = 11.8, c = "text", pos = UDim2.fromOffset(22, 0), sz = UDim2.new(1, -24, 1, 0)}
				new("Frame", {LayoutOrder = 0, Size = UDim2.new(1, 0, 0, 1), Bg = "divider", Tr = "divTr", BorderSizePixel = 0, Parent = pad})
				return pad
			end

			if cat.Build then
				cat.Build({
					Left = leftCol, Right = rightCol,
					Card = makeCard, Toggle = makeToggle, Slider = makeSlider, Button = makeButton,
					Back = closeSubPage,
				})
			end

			-- Swap view completely + hide top tab bar for true website sub-page feel!
			subPageLock = true
			setTabsHidden(true, true)
			mainView.Visible = false
			subView.Visible = true
			subView.Position = UDim2.fromOffset(0, 16)
			local svSc = subView:FindFirstChild("WebPageSc") or new("UIScale", {Name = "WebPageSc", Parent = subView})
			svSc.Scale = 0.97
			tweenE(subView, 0.28, {Position = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			tweenE(svSc, 0.30, {Scale = 1}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			local stDelay = 0
			for _, col in ipairs({leftCol, rightCol}) do
				for _, card in ipairs(col:GetChildren()) do
					if card:IsA("Frame") then
						local cs = new("UIScale", {Scale = 0.95, Parent = card})
						task.delay(stDelay, function()
							if card.Parent then
								tweenE(cs, 0.28, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
							end
						end)
						stDelay += 0.045
					end
				end
			end
			sc.CanvasPosition = Vector2.new(0, 0)
		end

		local cardIdx = 0
		local api = {Page = pg, OpenSubPage = openSubPage, Back = closeSubPage}
		function api:AddCategory(cat)
			cardIdx += 1
			local card = new("TextButton", {
				LayoutOrder = cardIdx, Bg = "row", Tr = "rowTr", Text = "", AutoButtonColor = false,
				BorderSizePixel = 0, Parent = grid,
			}, {round(11)})
			local cSt = stroke("line", 1, C.lineTr); cSt.Parent = card
			local cSc = new("UIScale", {Parent = card})

			local ib = new("Frame", {
				Size = UDim2.fromOffset(36, 36), AnchorPoint = Vector2.new(0, 0), Position = UDim2.fromOffset(14, 14),
				BackgroundColor3 = C.accent, BackgroundTransparency = 0.88, BorderSizePixel = 0, Parent = card,
			}, {round(9), stroke(C.accent, 1, 0.72)})
			icon(ib, cat.Icon or "layers", 17, "accent", UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

			-- Top-right badge pill
			if cat.Badge then
				local bp = new("Frame", {
					Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X,
					AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 14),
					BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.92,
					BorderSizePixel = 0, Parent = card,
				}, {round("full"), new("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})})
				T{p = bp, t = cat.Badge, f = mono(W_.SemiBold), s = 9.5, c = "sub", xa = Enum.TextXAlignment.Center, sz = UDim2.new(0, 0, 1, 0)}.AutomaticSize = Enum.AutomaticSize.X
			end

			T{p = card, t = cat.Title or "Category", f = sans(W_.Bold), s = 13, c = "text", pos = UDim2.fromOffset(60, 16), sz = UDim2.new(1, -124, 0, 18)}
			T{p = card, t = cat.Desc or "", f = sans(W_.Regular), s = 10.6, c = "mute", pos = UDim2.fromOffset(60, 36), sz = UDim2.new(1, -82, 0, 16)}

			-- Bottom open hint + chevron
			T{p = card, t = "Open page", f = sans(W_.SemiBold), s = 10.2, c = "sub", pos = UDim2.fromOffset(14, 66), sz = UDim2.fromOffset(100, 16)}
			local chev = icon(card, "chevron-right", 14, "sub", UDim2.new(1, -14, 1, -18), Vector2.new(1, 0.5))

			card.MouseEnter:Connect(function()
				tween(card, 0.14, {BackgroundTransparency = 0.90})
				tween(cSt, 0.14, {Color = C.accent, Transparency = 0.52})
				tween(chev, 0.14, {Position = UDim2.new(1, -10, 1, -18), ImageColor3 = C.accent})
			end)
			card.MouseLeave:Connect(function()
				tween(card, 0.14, {BackgroundTransparency = C.rowTr})
				tween(cSt, 0.14, {Color = C.line, Transparency = C.lineTr})
				tween(chev, 0.14, {Position = UDim2.new(1, -14, 1, -18), ImageColor3 = C.sub})
				tweenE(cSc, 0.16, {Scale = 1}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			end)
			card.MouseButton1Down:Connect(function() tween(cSc, 0.08, {Scale = 0.97}) end)
			card.MouseButton1Up:Connect(function() tweenE(cSc, 0.20, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out) end)
			card.MouseButton1Click:Connect(function() openSubPage(cat) end)
			return card
		end
		return api
	end

	-- ============================================================
	-- PRODUCTION BACKEND (Flags, Configs, Share Codes, Lifecycle)
	-- Ported from ZenithUI + upgraded with SafeLoop & OnUnload
	-- ============================================================
	local flags, flagObjs = {}, {}
	local pendingLoadedFlags = {}
	local unloadCallbacks, trackedConns, configLoadedCallbacks = {}, {}, {}
	local unloaded = false

	Window.Flags = flagObjs
	Window.Config = CFG
	Window.State = State

	local function registerFlag(flagName, obj, getFn, setFn)
		if not flagName or flagName == "" then return end
		flags[flagName] = {get = getFn, set = setFn}
		flagObjs[flagName] = obj
		if pendingLoadedFlags[flagName] ~= nil and type(setFn) == "function" then
			local v = pendingLoadedFlags[flagName]
			pendingLoadedFlags[flagName] = nil
			task.defer(function() pcall(setFn, v) end)
		end
	end
	Window.RegisterFlag = registerFlag

	function Window:GetFlag(name)
		local e = flags[name]
		if e and e.get then local ok, v = pcall(e.get); return ok and v or nil end
		return nil
	end
	function Window:SetFlag(name, value)
		local e = flags[name]
		if e and e.set then return (pcall(e.set, value)) end
		return false
	end
	function Window:GetAllFlags()
		local out = {}
		for k, e in pairs(flags) do
			local ok, v = pcall(e.get)
			if ok then out[k] = v end
		end
		return out
	end

	-- Lifecycle & leak protection
	function Window:OnUnload(fn)
		if type(fn) == "function" then table.insert(unloadCallbacks, fn) end
	end
	function Window:TrackConnection(conn)
		if conn then table.insert(trackedConns, conn) end
		return conn
	end
	function Window:DisconnectAll()
		for _, c in ipairs(trackedConns) do pcall(function() c:Disconnect() end) end
		table.clear(trackedConns)
	end
	function Window:SafeLoop(interval, fn)
		interval = tonumber(interval) or 0.1
		task.spawn(function()
			while not unloaded and Gui.Parent do
				local ok, err = pcall(fn)
				if not ok then warn("[ZenithLite SafeLoop]", err) end
				task.wait(interval)
			end
		end)
	end

	-- File Config Manager (JSON-safe + sanitized paths for Windows/Android executors)
	local function jsonSanitize(v, depth)
		depth = depth or 0
		if depth > 8 then return nil end
		local tv = typeof and typeof(v) or type(v)
		if tv == "boolean" or tv == "number" or tv == "string" then return v end
		if tv == "Color3" then
			return {__ztype = "Color3", r = v.R, g = v.G, b = v.B}
		elseif tv == "EnumItem" then
			return {__ztype = "EnumItem", enum = tostring(v.EnumType), name = v.Name}
		elseif tv == "Vector2" then
			return {__ztype = "Vector2", x = v.X, y = v.Y}
		elseif tv == "Vector3" then
			return {__ztype = "Vector3", x = v.X, y = v.Y, z = v.Z}
		elseif tv == "table" then
			local out = {}
			for k, item in pairs(v) do
				if type(k) == "string" or type(k) == "number" then
					local sv = jsonSanitize(item, depth + 1)
					if sv ~= nil then out[k] = sv end
				end
			end
			return out
		end
		return nil
	end
	local function jsonRestore(v, depth)
		depth = depth or 0
		if depth > 8 or type(v) ~= "table" then return v end
		if v.__ztype == "Color3" and type(v.r) == "number" then
			return Color3.new(v.r, v.g or 0, v.b or 0)
		elseif v.__ztype == "EnumItem" and type(v.enum) == "string" and type(v.name) == "string" then
			local ok, e = pcall(function() return Enum[v.enum][v.name] end)
			return ok and e or nil
		elseif v.__ztype == "Vector2" and type(v.x) == "number" then
			return Vector2.new(v.x, v.y or 0)
		elseif v.__ztype == "Vector3" and type(v.x) == "number" then
			return Vector3.new(v.x, v.y or 0, v.z or 0)
		end
		local out = {}
		for k, item in pairs(v) do
			out[k] = jsonRestore(item, depth + 1)
		end
		return out
	end
	local function ensureFolder(folderPath)
		if type(makefolder) ~= "function" then return false end
		local ok = pcall(function()
			local norm = tostring(folderPath):gsub("\\", "/")
			local acc = ""
			for part in norm:gmatch("[^/]+") do
				acc = (acc == "") and part or (acc .. "/" .. part)
				if type(isfolder) ~= "function" or not isfolder(acc) then
					makefolder(acc)
				end
			end
		end)
		return ok
	end
	local function cfgPath(name)
		local clean = tostring(name or "Default"):gsub('[/\\:*?"<>|%c]+', "_"):gsub("^%s+", ""):gsub("%s+$", "")
		if clean == "" then clean = "Default" end
		return CFG_FOLDER .. "/" .. clean .. ".json"
	end
	local function listConfigs()
		local out = {}
		if not (fsOK and type(listfiles) == "function") then return out end
		pcall(function()
			if type(isfolder) == "function" and not isfolder(CFG_FOLDER) then return end
			for _, f in ipairs(listfiles(CFG_FOLDER)) do
				local norm = tostring(f):gsub("\\", "/")
				local nm = norm:match("([^/]+)$")
				if nm and nm:sub(-5):lower() == ".json" then
					table.insert(out, nm:sub(1, #nm - 5))
				end
			end
		end)
		table.sort(out)
		return out
	end
	local function cfgGetDesc(name)
		if not (fsOK and isfile(cfgPath(name))) then return "" end
		local ok, data = pcall(function() return HttpService:JSONDecode(readfile(cfgPath(name))) end)
		if ok and type(data) == "table" and type(data.__meta) == "table" and type(data.__meta.description) == "string" then
			return data.__meta.description
		end
		return ""
	end
	local function cfgSave(name, desc)
		if not fsOK then return false, "Executor has no file API" end
		local cleanName = tostring(name or ""):gsub('[/\\:*?"<>|%c]+', "_"):gsub("^%s+", ""):gsub("%s+$", "")
		if cleanName == "" then return false, "Invalid file name" end
		local rawFlags = Window:GetAllFlags()
		local data = {}
		for k, v in pairs(rawFlags) do
			local sv = jsonSanitize(v)
			if sv ~= nil then data[tostring(k)] = sv end
		end
		local cleanDesc = tostring(desc or ""):gsub("^%s+", ""):gsub("%s+$", "")
		data.__meta = {
			theme = ThemeName,
			uiStyle = uiStyle,
			showTabNames = showTabNames,
			glass = Glass,
			ambientOn = ambientOn,
			textScale = textScale,
			language = lang,
			autoHideOnRun = autoHideOnRun,
			description = cleanDesc,
		}
		local ok, json = pcall(function() return HttpService:JSONEncode(data) end)
		if not ok then return false, "JSON encode failed: " .. tostring(json) end
		ensureFolder(CFG_FOLDER)
		local path = cfgPath(cleanName)
		local wok, werr = pcall(writefile, path, json)
		if not wok then
			-- Fallback: retry with flat filename if nested folder fails on this executor
			local flatPath = "ZenithLite_" .. SAFE_NAME .. "_" .. cleanName .. ".json"
			wok, werr = pcall(writefile, flatPath, json)
			if not wok then return false, tostring(werr or "writefile failed") end
		end
		State.activeConfig = cleanName
		if type(State.knownConfigs) ~= "table" then State.knownConfigs = {} end
		State.knownConfigs[cleanName] = true
		saveState()
		return true
	end
	local function cfgLoad(name)
		if not fsOK then return false, "Executor has no file API" end
		local cleanName = tostring(name or ""):gsub('[/\\:*?"<>|%c]+', "_"):gsub("^%s+", ""):gsub("%s+$", "")
		local path = cfgPath(cleanName)
		if not isfile(path) then
			local flatPath = "ZenithLite_" .. SAFE_NAME .. "_" .. cleanName .. ".json"
			if isfile(flatPath) then path = flatPath else return false, "Config not found" end
		end
		local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
		if not ok or type(data) ~= "table" then return false, "Corrupted JSON" end
		if type(data.__meta) == "table" then
			if data.__meta.theme and THEMES[data.__meta.theme] then setTheme(data.__meta.theme) end
			if data.__meta.uiStyle then applyStyle(data.__meta.uiStyle) end
			if type(data.__meta.showTabNames) == "boolean" then showTabNames = data.__meta.showTabNames; layoutTabs() end
			if type(data.__meta.glass) == "number" then Glass = math.clamp(data.__meta.glass, 0, 0.75); State.glass = Glass; derive(); for _, fn in ipairs(reg) do pcall(fn, true) end end
			if type(data.__meta.ambientOn) == "boolean" then ambientOn = data.__meta.ambientOn; State.ambientOn = ambientOn; rebuildAmbient(ThemeName) end
			if type(data.__meta.textScale) == "number" then setTextScale(data.__meta.textScale) end
			if type(data.__meta.language) == "string" then setLanguage(data.__meta.language) end
			if type(data.__meta.autoHideOnRun) == "boolean" then autoHideOnRun = data.__meta.autoHideOnRun; State.autoHideOnRun = autoHideOnRun; syncAutoHideUI() end
			if data.__meta.theme and THEMES[data.__meta.theme] then State.theme = data.__meta.theme end
			if data.__meta.uiStyle then State.uiStyle = data.__meta.uiStyle end
			if type(data.__meta.showTabNames) == "boolean" then State.showTabNames = data.__meta.showTabNames end
			for _, fn in ipairs(reg) do pcall(fn, true) end
		end
		-- Atomic 2-phase load: restore ALL flags silently first (2nd arg silent=true), then notify listeners once
		Window._isLoadingConfig = true
		table.clear(pendingLoadedFlags)
		local loadedMap = {}
		for k, v in pairs(data) do
			if k ~= "__meta" then
				local rv = jsonRestore(v)
				loadedMap[k] = rv
				if flags[k] then
					pcall(flags[k].set, rv, true)
				else
					pendingLoadedFlags[k] = rv
				end
			end
		end
		Window._isLoadingConfig = false
		for _, cb in ipairs(configLoadedCallbacks) do
			pcall(cb, cleanName, loadedMap)
		end
		State.activeConfig = cleanName
		saveState()
		return true
	end
	local function cfgDelete(name)
		if not (fsOK and type(delfile) == "function") then return false end
		local cleanName = tostring(name or ""):gsub('[/\\:*?"<>|%c]+', "_"):gsub("^%s+", ""):gsub("%s+$", "")
		local path = cfgPath(cleanName)
		local flatPath = "ZenithLite_" .. SAFE_NAME .. "_" .. cleanName .. ".json"
		local ok = false
		if isfile(path) then ok = pcall(delfile, path) end
		if isfile(flatPath) then local ok2 = pcall(delfile, flatPath); ok = ok or ok2 end
		if type(State.knownConfigs) == "table" then State.knownConfigs[cleanName] = nil end
		if State.autoloadFile == cleanName then State.autoloadFile = nil; State.autoload = false end
		saveState()
		return ok
	end
	local function exportCode(extraFn)
		local data = {v = 1, name = CFG.Name, flags = Window:GetAllFlags(), theme = ThemeName}
		if type(extraFn) == "function" then
			local ok, ex = pcall(extraFn)
			if ok then data.extra = ex end
		end
		return Library.Encode(data)
	end
	local function importCode(code, importFn)
		local data, err = Library.Decode(code)
		if not data then return false, err end
		if type(data.flags) ~= "table" then return false, "Share code has no flags" end
		local count = 0
		Window._isLoadingConfig = true
		local impMap = {}
		for k, v in pairs(data.flags) do
			local rv = jsonRestore(v)
			impMap[k] = rv
			if flags[k] and pcall(flags[k].set, rv, true) then count += 1 end
		end
		Window._isLoadingConfig = false
		if data.theme and THEMES[data.theme] then setTheme(data.theme) end
		if data.extra ~= nil and type(importFn) == "function" then pcall(importFn, data.extra) end
		for _, cb in ipairs(configLoadedCallbacks) do pcall(cb, data.name or "Import", impMap) end
		return true, count
	end

	Window.OnConfigLoaded = function(_, fn) if type(fn) == "function" then table.insert(configLoadedCallbacks, fn) end end
	Window.SaveConfig = function(_, name, desc) return cfgSave(name, desc) end
	Window.LoadConfig = function(_, name) return cfgLoad(name) end
	Window.DeleteConfig = function(_, name) return cfgDelete(name) end
	Window.ListConfigs = function(_) return listConfigs() end
	Window.SetAutoload = function(_, name) local nm = (type(name) == "string" and name ~= "") and name or nil; State.autoloadFile = nm; State.autoload = (nm ~= nil); saveState() end
	Window.GetAutoload = function(_) return State.autoloadFile end
	Window.ExportCode = function(_, extraFn) return exportCode(extraFn) end
	Window.ImportCode = function(_, code, importFn) return importCode(code, importFn) end

	-- Executor Utilities (Anti-AFK, Auto-rejoin, FPS boost, Rejoin, Server Hop)
	local afkConn, rejoinConn, fpsSaved
	local function doRejoin()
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
		if afkConn then pcall(function() afkConn:Disconnect() end); afkConn = nil end
		if v and LP then
			afkConn = LP.Idled:Connect(function()
				pcall(function()
					local vu = game:GetService("VirtualUser")
					vu:CaptureController()
					vu:ClickButton2(Vector2.new())
				end)
			end)
			table.insert(trackedConns, afkConn)
		end
	end
	local function setAutoRejoin(v)
		if rejoinConn then pcall(function() rejoinConn:Disconnect() end); rejoinConn = nil end
		if v then
			local ok = pcall(function()
				local overlay = game:GetService("CoreGui").RobloxPromptGui.promptOverlay
				rejoinConn = overlay.ChildAdded:Connect(function(ch)
					if ch.Name == "ErrorPrompt" then task.wait(2); doRejoin() end
				end)
				table.insert(trackedConns, rejoinConn)
			end)
			if not ok then
				notify{Title = "Auto-rejoin", Content = "Executor cannot access CoreGui prompts.", Type = "warning", Duration = 3}
			end
		end
	end
	local function setFpsBoost(v)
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
	local function doServerHop()
		notify{Title = "Server Hop", Content = "Searching for a new server...", Type = "info", Duration = 2.2}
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
			notify{Title = "Server Hop", Content = "No available server found.", Type = "warning", Duration = 2.6}
		end)
	end

	-- Cleanup on Destroy / re-execute
	Gui.Destroying:Connect(function()
		if unloaded then return end
		unloaded = true
		Window:DisconnectAll()
		for _, fn in ipairs(unloadCallbacks) do pcall(fn) end
		if _env.__ZenithLiteActive[GUI_NAME] == Window then
			_env.__ZenithLiteActive[GUI_NAME] = nil
		end
	end)
	_env.__ZenithLiteActive[GUI_NAME] = Window

	-- Standard Window API + ZenithUI aliases
	function Window:Select(name) selectTab(name) end
	function Window:Show() task.spawn(foldOpen) end
	function Window:Hide() task.spawn(foldClose, false) end
	function Window:Toggle() if Root.Visible then task.spawn(foldClose, false) else task.spawn(foldOpen) end end
	function Window:SetScale(s)
		local sc = Root:FindFirstChildOfClass("UIScale")
		if sc then sc.Scale = math.clamp(tonumber(s) or 1, 0.55, 1.45) end
	end
	function Window:SetTheme(name) setTheme(name); State.theme = name; saveState() end
	function Window:SetUIStyle(mode) applyStyle(mode); State.uiStyle = mode; saveState() end
	function Window:SetLayout(mode) _lay.apply(mode) end
	function Window:GetLayout() return _lay.mode end
	function Window:SetShowTabNames(v) showTabNames = v and true or false; State.showTabNames = showTabNames; saveState(); layoutTabs() end
	function Window:SetGlass(g) Glass = math.clamp(g, 0, 0.75); State.glass = Glass; saveState(); derive(); for _, fn in ipairs(reg) do pcall(fn, true) end end
	function Window:SetTextScale(s) setTextScale(s) end
	function Window:GetTextScale() return textScale end
	function Window:SetLanguage(code) setLanguage(code) end
	function Window:GetLanguage() return lang end
	function Window:OnLanguageChanged(fn)
		if type(fn) == "function" then table.insert(langCallbacks, fn) end
	end
	local function mkBounce(btn)
		local bs = new("UIScale", {Parent = btn})
		btn.MouseButton1Down:Connect(function() tween(bs, 0.08, {Scale = 0.94}) end)
		btn.MouseButton1Up:Connect(function() tweenE(bs, 0.22, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out) end)
		btn.MouseLeave:Connect(function() tweenE(bs, 0.18, {Scale = 1}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) end)
	end
	function Window:SetAutoHide(v)
		autoHideOnRun = v and true or false
		State.autoHideOnRun = autoHideOnRun
		saveState()
		syncAutoHideUI()
	end
	function Window:GetAutoHide() return autoHideOnRun end
	function Window:IsAuthorized() return true end
	function Window:CopyText(str) return Library.CopyText(str) end
	function Window:LayoutTabs() layoutTabs() end
	function Window:SetKeyExpiresIn(sec)
		local v = tonumber(sec)
		if not v or v ~= v then return end
		keyCustomText = nil
		keyRemaining = math.max(0, math.floor(v))
		paintKeyTimer()
	end
	function Window:AddWebsitePair(parent, order, wOpts)
		wOpts = wOpts or {}
		local url = Library.ResolveUrl(wOpts.Url or wOpts.Website or "")
		local row = new("Frame", {
			LayoutOrder = order or 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, Parent = parent,
		}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		-- Left: Website card
		local webCard = new("Frame", {
			LayoutOrder = 1, Size = UDim2.new(0.5, -5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			Bg = "sec", Tr = "secTr", BorderSizePixel = 0, Parent = row,
		}, {
			round(L.R_CARD), stroke("line", 1, C.lineTr),
			new("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10)}),
			new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		T{p = webCard, t = wOpts.Title or "Website", f = sans(W_.SemiBold), s = 12, c = "text", sz = UDim2.new(1, 0, 0, 16)}
		if type(wOpts.Description) == "string" and wOpts.Description ~= "" then
			new("TextLabel", {
				LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1, Text = wOpts.Description, FontFace = sans(W_.Regular), TextSize = 10.2,
				Tx = "sub", TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Parent = webCard,
			})
		end
		if url ~= "" then
			local uLbl = T{p = webCard, t = url, f = mono(W_.Medium), s = 9.8, c = "mute", sz = UDim2.new(1, 0, 0, 14)}
			uLbl.TextTruncate = Enum.TextTruncate.AtEnd
		end
		local wBtnRow = new("Frame", {LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Parent = webCard}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6)}),
		})
		local copyB = new("TextButton", {
			Size = UDim2.new(type(wOpts.OnOpen) == "function" and 0.5 or 1, type(wOpts.OnOpen) == "function" and -3 or 0, 1, 0),
			Bg = "row", Tr = "rowTr", Text = wOpts.CopyText or ((lang == "th") and "คัดลอกลิงก์" or "Copy URL"),
			FontFace = sans(W_.SemiBold), TextSize = 10.2, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = wBtnRow,
		}, {round(6), stroke("line", 1, C.lineTr)})
		mkBounce(copyB)
		copyB.MouseButton1Click:Connect(function()
			if url ~= "" then
				local ok = Library.CopyText(url)
				notify{Title = wOpts.Title or "Website", Content = ok and ("Copied: " .. url) or url, Type = ok and "success" or "info", Duration = 2.4}
			end
		end)
		if type(wOpts.OnOpen) == "function" then
			local openB = new("TextButton", {
				Size = UDim2.new(0.5, -3, 1, 0), BackgroundColor3 = C.accent, Text = wOpts.OpenText or ((lang == "th") and "เปิด" or "Open"),
				FontFace = sans(W_.SemiBold), TextSize = 10.2, TextColor3 = rgb(12, 14, 18), AutoButtonColor = false, BorderSizePixel = 0, Parent = wBtnRow,
			}, {round(6)})
			mkBounce(openB)
			openB.MouseButton1Click:Connect(function() pcall(wOpts.OnOpen, url) end)
		end
		-- Right: Partner slot for normal functions / toggles / buttons
		local rightCard = new("Frame", {
			LayoutOrder = 2, Size = UDim2.new(0.5, -5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			Bg = "sec", Tr = "secTr", BorderSizePixel = 0, Parent = row,
		}, {
			round(L.R_CARD), stroke("line", 1, C.lineTr),
			new("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10)}),
			new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		if wOpts.RightTitle then
			T{p = rightCard, t = wOpts.RightTitle, f = sans(W_.SemiBold), s = 12, c = "text", sz = UDim2.new(1, 0, 0, 16)}
		end
		if type(wOpts.RightDescription) == "string" and wOpts.RightDescription ~= "" then
			new("TextLabel", {
				LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1, Text = wOpts.RightDescription, FontFace = sans(W_.Regular), TextSize = 10.2,
				Tx = "sub", TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Parent = rightCard,
			})
		end
		if type(wOpts.RightCallback) == "function" then
			local rb = new("TextButton", {
				LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = rgb(232, 235, 240),
				Text = wOpts.RightButtonText or "Run", FontFace = sans(W_.SemiBold), TextSize = 10.4,
				TextColor3 = rgb(12, 14, 18), AutoButtonColor = false, BorderSizePixel = 0, Parent = rightCard,
			}, {round(6)})
			mkBounce(rb)
			rb.MouseButton1Click:Connect(function() pcall(wOpts.RightCallback) end)
		end
		return row, webCard, rightCard
	end
	function Window:SetKeyLabel(str) keyCustomText = (type(str) == "string" and str ~= "") and str or nil; paintKeyTimer() end
	function Window:Destroy() if Gui and Gui.Parent then Gui:Destroy() end end

	-- Apply default textScale immediately on next frame so UI never flashes small then jumps big
	task.defer(function()
		if not unloaded and Gui.Parent then
			applyTextScaleAll()
			if lang == "th" then applyLanguageAll() end
		end
	end)

	-- Manual config only (no background auto-save). Optional Auto-Load runs ONLY if user explicitly enables it.
	local autoHideFired = false
	local function tryAutoHideYellow()
		if autoHideFired or not autoHideOnRun or unloaded or not Gui.Parent then return end
		autoHideFired = true
		task.spawn(function()
			local waited = 0
			while (folding or not Root.Visible) and waited < 3.0 and not unloaded and Gui.Parent do
				task.wait(0.05)
				waited += 0.05
			end
			if not unloaded and Gui.Parent and Root.Visible and autoHideOnRun then
				foldClose(true)
				notify{
					Title = (lang == "th") and "ซ่อนอัตโนมัติ (ปุ่มเหลือง)" or "Auto-Minimized",
					Content = (lang == "th") and "กดปุ่ม ZENITH ด้านบนเพื่อเปิดหน้าต่างอีกครั้ง" or "Tap the top pill to reopen",
					Type = "info",
					Duration = 2.8,
				}
			end
		end)
	end
	local autoLoadNotified = false
	local function runAutoLoad()
		if State.autoload == false then return false end
		local target = (type(State.autoloadFile) == "string" and State.autoloadFile ~= "") and State.autoloadFile or nil
		local alClean = tostring(target or ""):gsub('[/\\:*?"<>|%c]+', "_"):gsub("^%s+", ""):gsub("%s+$", "")
		if not target or alClean == "" or not fsOK or not (isfile(cfgPath(alClean)) or isfile("ZenithLite_" .. SAFE_NAME .. "_" .. alClean .. ".json")) then return false end
		if cfgLoad(target) then
			if not autoLoadNotified then
				autoLoadNotified = true
				notify{
					Title = "Auto-Load",
					Content = ((lang == "th") and "โหลดไฟล์อัตโนมัติ: " or "Auto-loaded: ") .. target,
					Type = "success",
					Duration = 2.4,
				}
			end
			return true
		end
		return false
	end
	if opts.AntiAfk ~= false then setAntiAfk(true) end
	task.delay(0.45, function()
		if unloaded or not Gui.Parent then return end
		applyTextScaleAll()
		if lang == "th" then applyLanguageAll() end
		if opts.AutoLoad ~= false then runAutoLoad() end
		if autoHideOnRun then
			tryAutoHideYellow()
		end
	end)

	----------------------------------------------------------------
	-- HOME TAB — Exact 1:1 Port of zenith_altemis_v3.html
	----------------------------------------------------------------
	function Window:AddHome(hOpts)
		hOpts = hOpts or {}
		local hName = hOpts.Name or "Home"
		if Tabs[hName] then return Pages[hName] end
		local page = addTab(hName, hOpts.Icon or "home")
		local sc = page.Scroller

		-- Match tight website top/gap rhythm so everything fits cleanly above footer
		local pad = sc:FindFirstChildOfClass("UIPadding")
		if pad then pad.PaddingTop = UDim.new(0, 10); pad.PaddingBottom = UDim.new(0, 12) end
		local lay = sc:FindFirstChildOfClass("UIListLayout")
		if lay then lay.Padding = UDim.new(0, 9) end

		-- .heading (time-aware greeting like "Good morning, Naytnwv10" + "Ready to play")
		local hour = tonumber(os.date("%H")) or 12
		local greet = (hour < 12) and "Good morning" or ((hour < 18) and "Good afternoon" or "Good evening")
		local headBox = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Parent = sc})
		T{p = headBox, t = hOpts.Title or (greet .. ", " .. LP.DisplayName), f = sans(W_.Bold), s = 18.5, c = "text", sz = UDim2.new(1, 0, 0, 22)}
		T{p = headBox, t = hOpts.Subtitle or "Ready to play", f = sans(W_.Regular), s = 11.2, c = "mute", pos = UDim2.fromOffset(0, 22), sz = UDim2.new(1, 0, 0, 14)}

		-- .kpis (4 centered cards: Playtime, Players, FPS, Ping (ms) — true dead-center layout)
		local kpiRow = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1, Parent = sc}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local function makeKPI(order, icName, label, initVal, isGreen)
			local card = new("Frame", {LayoutOrder = order, Size = UDim2.new(0.25, -7.5, 1, 0), Bg = "row", Tr = "rowTr", BorderSizePixel = 0, Parent = kpiRow}, {
				round(L.R_CARD), stroke("line", 1, C.lineTr),
				new("UIListLayout", {FillDirection = Enum.FillDirection.Vertical, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}),
			})
			local lblRow = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, -12, 0, 14), BackgroundTransparency = 1, Parent = card}, {
				new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 5)}),
			})
			icon(lblRow, icName, 11.5, "mute")
			new("TextLabel", {Size = UDim2.fromOffset(0, 14), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = label, FontFace = sans(W_.Medium), TextSize = 10.5, Tx = "mute", Parent = lblRow})
			local valLbl = new("TextLabel", {
				LayoutOrder = 2, Size = UDim2.new(1, -12, 0, 22), BackgroundTransparency = 1,
				Text = initVal, FontFace = mono(W_.Bold), TextSize = 18.5,
				TextColor3 = isGreen and C.ok or C.text,
				TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
				Parent = card,
			})
			local kst = card:FindFirstChildOfClass("UIStroke")
			card.MouseEnter:Connect(function()
				tween(card, 0.14, {BackgroundTransparency = 0.942})
				if kst then tween(kst, 0.14, {Transparency = 0.84}) end
			end)
			card.MouseLeave:Connect(function()
				tween(card, 0.14, {BackgroundTransparency = C.rowTr})
				if kst then tween(kst, 0.14, {Transparency = C.lineTr}) end
			end)
			return valLbl
		end
		local kpiTime = makeKPI(1, "rotate-ccw", "Playtime", "00:00:00", false)
		local kpiPlr = makeKPI(2, "users", "Players", tostring(#Players:GetPlayers()), false)
		local kpiFps = makeKPI(3, "zap", "FPS", "60", false)
		local kpiPing = makeKPI(4, "info", "Ping (ms)", "--", true)

		-- .cols2 (1fr 1fr, gap 16px)
		local cols = new("Frame", {LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = sc}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 16), VerticalAlignment = Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local leftCol = new("Frame", {LayoutOrder = 1, Size = UDim2.new(0.5, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = cols}, {
			new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local rightCol = new("Frame", {LayoutOrder = 2, Size = UDim2.new(0.5, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = cols}, {
			new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}),
		})

		-- Helper: .sec outer group card with exact circular collapsible chevron (.sec-chev)
		local function makeSec(parent, order, icName, title)
			local sec = new("Frame", {LayoutOrder = order, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Bg = "sec", Tr = "secTr", BorderSizePixel = 0, Parent = parent}, {
				round(L.R_CARD), stroke("line", 1, C.lineTr),
				new("UIPadding", {PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10)}),
				new("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}),
			})
			local head = new("TextButton", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = sec})
			local divLine = new("Frame", {Size = UDim2.new(1, 0, 0, 1), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.95, BorderSizePixel = 0, Parent = head})
			icon(head, icName, 13, "accent", UDim2.new(0, 0, 0.5, -2), Vector2.new(0, 0.5))
			T{p = head, t = title, f = sans(W_.SemiBold), s = 12, c = "text", pos = UDim2.fromOffset(20, -2), sz = UDim2.new(1, -50, 1, 0)}

			-- Circular chevron button (.sec-chev: 20x20 rounded-full)
			local chevBtn = new("Frame", {
				Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, -2),
				BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.96, BorderSizePixel = 0, Parent = head,
			}, {round("full"), stroke(Color3.new(1, 1, 1), 1, 0.93)})
			local chevIco = icon(chevBtn, "chevron-down", 11, "sub", UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

			local body = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = sec}, {
				new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}),
			})

			local collapsed = false
			head.MouseEnter:Connect(function() tween(chevBtn, 0.14, {BackgroundTransparency = 0.91}) end)
			head.MouseLeave:Connect(function() tween(chevBtn, 0.14, {BackgroundTransparency = 0.96}) end)
			local accTok = 0
			local savedH = 0
			body.ClipsDescendants = true
			head.MouseButton1Click:Connect(function()
				collapsed = not collapsed
				accTok += 1
				local tok = accTok
				tween(divLine, 0.16, {BackgroundTransparency = collapsed and 1 or 0.95})
				tweenE(chevIco, 0.24, {Rotation = collapsed and -90 or 0}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				if collapsed then
					local h = body.AbsoluteSize.Y
					if h > 4 then savedH = h end
					body.AutomaticSize = Enum.AutomaticSize.None
					body.Size = UDim2.new(1, 0, 0, savedH)
					tweenE(body, 0.20, {Size = UDim2.new(1, 0, 0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					task.delay(0.21, function()
						if accTok == tok and body.Parent then body.Visible = false end
					end)
				else
					body.AutomaticSize = Enum.AutomaticSize.None
					body.Size = UDim2.new(1, 0, 0, 0)
					body.Visible = true
					local targetH = (savedH > 4) and savedH or 120
					tweenE(body, 0.24, {Size = UDim2.new(1, 0, 0, targetH)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					task.delay(0.25, function()
						if accTok == tok and body.Parent and not collapsed then
							body.Size = UDim2.new(1, 0, 0, 0)
							body.AutomaticSize = Enum.AutomaticSize.Y
						end
					end)
				end
			end)
			return head, body
		end

		-- LEFT: Current Game (clean 16:9 cover matching website — NO clutter over art!)
		local _, gcBody = makeSec(leftCol, 1, "gamepad-2", "Current Game")
		local gBox = new("Frame", {
			LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 130), BackgroundColor3 = rgb(13, 19, 32),
			BorderSizePixel = 0, ClipsDescendants = true, Parent = gcBody,
		}, {round(10), stroke(Color3.new(1, 1, 1), 1, 0.945)})
		local gImg = new("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = "rbxthumb://type=GameThumbnail&id=" .. tostring(game.PlaceId) .. "&w=768&h=432",
			ScaleType = Enum.ScaleType.Crop, BorderSizePixel = 0, Parent = gBox,
		}, {round(10)})
		new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(5, 8, 14), BorderSizePixel = 0, Parent = gBox}, {
			round(10),
			new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.50, 1),
				NumberSequenceKeypoint.new(0.78, 0.56),
				NumberSequenceKeypoint.new(1, 0.14),
			})}),
		})
		T{p = gBox, t = "Roblox", f = sans(W_.SemiBold), s = 9.5, c = rgb(235, 239, 246), pos = UDim2.fromOffset(13, 89), sz = UDim2.new(1, -26, 0, 13)}
		local gTitle = T{p = gBox, t = "Loading game...", f = sans(W_.ExtraBold), s = 17, c = Color3.new(1, 1, 1), pos = UDim2.fromOffset(13, 101), sz = UDim2.new(1, -26, 0, 22)}
		gTitle.TextTruncate = Enum.TextTruncate.AtEnd
		local gHit = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = gBox})
		gHit.MouseEnter:Connect(function() tween(gImg, 0.35, {Size = UDim2.fromScale(1.04, 1.04)}) end)
		gHit.MouseLeave:Connect(function() tween(gImg, 0.35, {Size = UDim2.fromScale(1, 1)}) end)
		task.spawn(function()
			local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
			gTitle.Text = (ok and info and info.Name) or ("Place " .. tostring(game.PlaceId))
		end)

		-- RIGHT: Nearby Players (4 crisp rows matching website height exactly!)
		local _, npBody = makeSec(rightCol, 1, "users", "Nearby Players")
		local AVA_COLORS = {rgb(99, 102, 241), rgb(236, 72, 153), rgb(16, 185, 129), rgb(245, 158, 11), rgb(59, 130, 246)}
		local function refreshPlayers()
			for _, ch in ipairs(npBody:GetChildren()) do
				if ch:IsA("Frame") or ch:IsA("TextButton") then ch:Destroy() end
			end
			local myChar = LP.Character
			local myPos = myChar and myChar:FindFirstChild("HumanoidRootPart") and myChar.HumanoidRootPart.Position
			local entries = {}
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LP then
					local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					local dist = (myPos and hrp) and math.floor((hrp.Position - myPos).Magnitude + 0.5) or 9999
					table.insert(entries, {p = p, dist = dist})
				end
			end
			table.sort(entries, function(a, b) return a.dist < b.dist end)
			kpiPlr.Text = tostring(#Players:GetPlayers())
			local shown = math.min(#entries, 4)
			if shown == 0 then
				local er = new("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Parent = npBody})
				T{p = er, t = "No other players in server", f = sans(W_.Regular), s = 11, c = "mute"}
				return
			end
			for i = 1, shown do
				local e = entries[i]
				local prow = new("TextButton", {LayoutOrder = i, Size = UDim2.new(1, 0, 0, 29), Bg = "row", Tr = "rowTr", Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = npBody}, {
					round(8),
					new("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 10)}),
				})
				local av = new("ImageLabel", {Size = UDim2.fromOffset(23, 23), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = AVA_COLORS[((i - 1) % #AVA_COLORS) + 1], BorderSizePixel = 0, Parent = prow}, {round(6)})
				local uid = e.p.UserId
				task.spawn(function()
					local ok, u = pcall(function() return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48) end)
					if ok and u and av.Parent then av.Image = u end
				end)
				local dn = T{p = prow, t = e.p.DisplayName, f = sans(W_.SemiBold), s = 11.5, c = "text", pos = UDim2.fromOffset(31, 0), sz = UDim2.new(1, -78, 1, 0)}
				dn.TextTruncate = Enum.TextTruncate.AtEnd
				local dTxt = (e.dist < 9000) and (e.dist .. "m") or "--"
				T{p = prow, t = dTxt, f = mono(W_.Medium), s = 10, c = "mute", xa = Enum.TextXAlignment.Right, ap = Vector2.new(1, 0.5), pos = UDim2.new(1, 0, 0.5, 0), sz = UDim2.fromOffset(44, 18)}
				local pStroke = stroke("line", 1, 1); pStroke.Parent = prow
				prow.MouseEnter:Connect(function() tween(prow, 0.12, {BackgroundTransparency = 0.942}) end)
				prow.MouseLeave:Connect(function() tween(prow, 0.12, {BackgroundTransparency = C.rowTr}) end)
				prow.MouseButton1Click:Connect(function()
					for _, sib in ipairs(npBody:GetChildren()) do
						if sib:IsA("TextButton") then
							local ss = sib:FindFirstChildOfClass("UIStroke")
							if ss then tween(ss, 0.12, {Transparency = 1}) end
							tween(sib, 0.12, {BackgroundTransparency = C.rowTr})
						end
					end
					tween(prow, 0.12, {BackgroundTransparency = 0.91})
					tween(pStroke, 0.12, {Transparency = 0.72})
					notify{Title = e.p.DisplayName, Content = "@" .. e.p.Name .. "  ·  " .. dTxt .. " away", Type = "info", Duration = 2.4}
				end)
			end
		end
		refreshPlayers()

		-- Clean invisible spacer so Quick Actions never peeks above the footer on initial load
		new("Frame", {LayoutOrder = 4, Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Parent = sc})
		-- Scroll-below Quick Actions bar (keeps initial viewport 100% clean like website!)
		local qaCard = new("Frame", {LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Bg = "sec", Tr = "secTr", BorderSizePixel = 0, Parent = sc}, {
			round(L.R_CARD), stroke("line", 1, C.lineTr),
			new("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10)}),
		})
		local btnRow = new("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Parent = qaCard}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local function mkAction(order, icName, text, fn)
			local b = new("TextButton", {
				LayoutOrder = order, Size = UDim2.new(1 / 3, -5.3, 1, 0), Bg = "row", Tr = "rowTr",
				Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = btnRow,
			}, {round(8), stroke("line", 1, C.lineTr)})
			local bIn = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = b}, {
				new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6)}),
			})
			icon(bIn, icName, 12.5, "sub")
			new("TextLabel", {Size = UDim2.fromOffset(0, 16), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = text, FontFace = sans(W_.SemiBold), TextSize = 11, Tx = "text", Parent = bIn})
			local bst = b:FindFirstChildOfClass("UIStroke")
			b.MouseEnter:Connect(function() tween(b, 0.14, {BackgroundTransparency = 0.91}); if bst then tween(bst, 0.14, {Transparency = 0.78}) end end)
			b.MouseLeave:Connect(function() tween(b, 0.14, {BackgroundTransparency = C.rowTr}); if bst then tween(bst, 0.14, {Transparency = C.lineTr}) end end)
			local bsc = new("UIScale", {Parent = b})
			b.MouseButton1Down:Connect(function() tween(bsc, 0.08, {Scale = 0.96}) end)
			b.MouseButton1Up:Connect(function() tweenE(bsc, 0.16, {Scale = 1}, Enum.EasingStyle.Back) end)
			b.MouseButton1Click:Connect(function() pcall(fn) end)
		end
		mkAction(1, "refresh-cw", "Rejoin", function()
			notify{Title = "Rejoining", Content = "Connecting back to current server...", Type = "info", Duration = 2.5}
			local TS = game:GetService("TeleportService")
			if #Players:GetPlayers() <= 1 then TS:Teleport(game.PlaceId, LP) else TS:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end
		end)
		mkAction(2, "play", "Server Hop", function()
			notify{Title = "Server Hop", Content = "Searching for an open server...", Type = "info", Duration = 2.5}
			task.spawn(function()
				local ok, data = pcall(function() return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")) end)
				if ok and type(data) == "table" and type(data.data) == "table" then
					for _, sv in ipairs(data.data) do
						if sv.id ~= game.JobId and sv.playing and sv.maxPlayers and sv.playing < sv.maxPlayers - 1 then
							game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, sv.id, LP); return
						end
					end
				end
			end)
		end)
		mkAction(3, "list", "Copy JobId", function()
			local fn = setclipboard or toclipboard or (syn and syn.write_clipboard)
			if fn then pcall(fn, tostring(game.JobId)) end
			notify{Title = "Copied JobId", Content = "Server JobId copied to clipboard", Type = "success", Duration = 2.4}
		end)

		-- Live updates (paused when hidden / shaded / on another tab to save FPS!)
		local t0 = os.clock()
		local frames, fLast = 0, os.clock()
		local StatsSvc = game:GetService("Stats")
		bind(RunService.RenderStepped, function()
			if not Root.Visible or shaded or not page.Holder.Visible then return end
			frames += 1
			local now = os.clock()
			if now - fLast >= 0.75 then
				kpiFps.Text = tostring(math.floor(frames / (now - fLast) + 0.5))
				frames, fLast = 0, now
			end
		end)
		task.spawn(function()
			while Gui.Parent do
				if Root.Visible and not shaded and page.Holder.Visible then
					local sec = math.floor(os.clock() - t0)
					kpiTime.Text = string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor(sec / 60) % 60, sec % 60)
					local ok, ping = pcall(function() return StatsSvc.Network.ServerStatsItem["Data Ping"]:GetValue() end)
					if ok and ping then
						ping = math.floor(ping + 0.5)
						kpiPing.Text = tostring(ping)
						kpiPing.TextColor3 = (ping < 80) and C.ok or ((ping < 160) and rgb(251, 191, 36) or rgb(248, 113, 113))
					end
					if sec % 4 == 0 then refreshPlayers() end
				end
				task.wait(1)
			end
		end)
		return page
	end

	----------------------------------------------------------------
	-- PLAYERS TAB — Exact 1:1 Port of Players Roster & Inspector
	----------------------------------------------------------------
	function Window:AddPlayers(pOpts)
		pOpts = pOpts or {}
		local page = addTab(pOpts.Name or "Players", pOpts.Icon or "users")
		local sc = page.Scroller

		local pad = sc:FindFirstChildOfClass("UIPadding")
		if pad then pad.PaddingTop = UDim.new(0, 10); pad.PaddingBottom = UDim.new(0, 12) end
		local lay = sc:FindFirstChildOfClass("UIListLayout")
		if lay then lay.Padding = UDim.new(0, 10) end

		-- .heading ("Players" / "Online roster in this server")
		local headBox = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Parent = sc})
		T{p = headBox, t = pOpts.Title or "Players", f = sans(W_.Bold), s = 18.5, c = "text", sz = UDim2.new(1, 0, 0, 22)}
		T{p = headBox, t = pOpts.Subtitle or "Online roster in this server", f = sans(W_.Regular), s = 11.2, c = "mute", pos = UDim2.fromOffset(0, 22), sz = UDim2.new(1, 0, 0, 14)}

		-- .cols2 (1fr 1fr, gap 16px)
		local cols = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = sc}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 16), VerticalAlignment = Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local leftCol = new("Frame", {LayoutOrder = 1, Size = UDim2.new(0.5, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = cols}, {
			new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local rightCol = new("Frame", {LayoutOrder = 2, Size = UDim2.new(0.5, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = cols}, {
			new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}),
		})

		-- Collapsible outer section card matching website CSS smoothly
		local function makeSecP(parent, order, icName, title)
			local sec = new("Frame", {LayoutOrder = order, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Bg = "sec", Tr = "secTr", BorderSizePixel = 0, Parent = parent}, {
				round(L.R_CARD), stroke("line", 1, C.lineTr),
				new("UIPadding", {PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 11)}),
				new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}),
			})
			local head = new("TextButton", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = sec})
			local divLine = new("Frame", {Size = UDim2.new(1, 0, 0, 1), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.96, BorderSizePixel = 0, Parent = head})
			icon(head, icName, 13, "accent", UDim2.new(0, 0, 0.5, -2), Vector2.new(0, 0.5))
			local titleLbl = T{p = head, t = title, f = sans(W_.SemiBold), s = 12, c = "text", pos = UDim2.fromOffset(20, -2), sz = UDim2.new(1, -50, 1, 0)}

			local chevBtn = new("Frame", {
				Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, -2),
				BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.96, BorderSizePixel = 0, Parent = head,
			}, {round("full"), stroke(Color3.new(1, 1, 1), 1, 0.94)})
			local chevIco = icon(chevBtn, "chevron-down", 11, "sub", UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

			local body = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = sec}, {
				new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}),
			})
			local collapsed = false
			head.MouseEnter:Connect(function() tween(chevBtn, 0.14, {BackgroundTransparency = 0.91}) end)
			head.MouseLeave:Connect(function() tween(chevBtn, 0.14, {BackgroundTransparency = 0.96}) end)
			local accTok = 0
			local savedH = 0
			body.ClipsDescendants = true
			head.MouseButton1Click:Connect(function()
				collapsed = not collapsed
				accTok += 1
				local tok = accTok
				tween(divLine, 0.16, {BackgroundTransparency = collapsed and 1 or 0.96})
				tweenE(chevIco, 0.24, {Rotation = collapsed and -90 or 0}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				if collapsed then
					local h = body.AbsoluteSize.Y
					if h > 4 then savedH = h end
					body.AutomaticSize = Enum.AutomaticSize.None
					body.Size = UDim2.new(1, 0, 0, savedH)
					tweenE(body, 0.20, {Size = UDim2.new(1, 0, 0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					task.delay(0.21, function()
						if accTok == tok and body.Parent then body.Visible = false end
					end)
				else
					body.AutomaticSize = Enum.AutomaticSize.None
					body.Size = UDim2.new(1, 0, 0, 0)
					body.Visible = true
					local targetH = (savedH > 4) and savedH or 120
					tweenE(body, 0.24, {Size = UDim2.new(1, 0, 0, targetH)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					task.delay(0.25, function()
						if accTok == tok and body.Parent and not collapsed then
							body.Size = UDim2.new(1, 0, 0, 0)
							body.AutomaticSize = Enum.AutomaticSize.Y
						end
					end)
				end
			end)
			return titleLbl, body
		end

		local listTitle, listBody = makeSecP(leftCol, 1, "users", "Nearby Players (0)")
		local _, inspBody = makeSecP(rightCol, 1, "users", "Inspector")

		local AVA_COLORS = {rgb(99, 102, 241), rgb(139, 92, 246), rgb(16, 185, 129), rgb(245, 158, 11), rgb(59, 130, 246)}
		local selectedPlayer = nil
		local spectatingPlayer = nil
		local highlighted = {}

		-- Right card: Inspector preview row
		local inspTop = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, Parent = inspBody})
		new("Frame", {Size = UDim2.new(1, 0, 0, 1), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.955, BorderSizePixel = 0, Parent = inspTop})
		local inspAv = new("ImageLabel", {
			Size = UDim2.fromOffset(36, 36), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
			BackgroundColor3 = rgb(75, 85, 108), BorderSizePixel = 0, Parent = inspTop,
		}, {round(9)})
		local inspName = T{p = inspTop, t = "No player selected", f = sans(W_.Bold), s = 12.5, c = "text", pos = UDim2.fromOffset(46, 5), sz = UDim2.new(1, -48, 0, 17)}
		inspName.TextTruncate = Enum.TextTruncate.AtEnd
		local inspMeta = T{p = inspTop, t = "--  ·  HP --%", f = sans(W_.Regular), s = 10.5, c = "mute", pos = UDim2.fromOffset(46, 23), sz = UDim2.new(1, -48, 0, 15)}

		-- 2x2 Action buttons matching screenshot exactly
		local actGrid = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 68), BackgroundTransparency = 1, Parent = inspBody}, {
			new("UIGridLayout", {CellSize = UDim2.new(0.5, -4, 0, 30), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local function mkInspBtn(order, label, isPrimary, onClick)
			local b = new("TextButton", {
				LayoutOrder = order, Text = label, FontFace = sans(W_.SemiBold), TextSize = 11.2,
				AutoButtonColor = false, BorderSizePixel = 0, Parent = actGrid,
				BackgroundColor3 = isPrimary and rgb(232, 235, 240) or C.row,
				BackgroundTransparency = isPrimary and 0 or C.rowTr,
				TextColor3 = isPrimary and rgb(12, 14, 18) or C.text,
			}, {
				round(7),
				stroke(isPrimary and rgb(255, 255, 255) or C.line, 1, isPrimary and 0.65 or C.lineTr),
			})
			local scB = new("UIScale", {Parent = b})
			b.MouseEnter:Connect(function()
				if isPrimary then tween(b, 0.12, {BackgroundColor3 = rgb(250, 251, 253)})
				else tween(b, 0.12, {BackgroundTransparency = 0.92}) end
			end)
			b.MouseLeave:Connect(function()
				if isPrimary then tween(b, 0.12, {BackgroundColor3 = rgb(232, 235, 240)})
				else tween(b, 0.12, {BackgroundTransparency = C.rowTr}) end
			end)
			b.MouseButton1Down:Connect(function() tween(scB, 0.08, {Scale = 0.96}) end)
			b.MouseButton1Up:Connect(function() tweenE(scB, 0.16, {Scale = 1}, Enum.EasingStyle.Back) end)
			b.MouseButton1Click:Connect(function() pcall(onClick, b) end)
			return b
		end

		local specBtn, hlBtn
		local function updateInspector(p, dist, hpPct)
			if not (p and p.Parent) then
				inspName.Text = "No player selected"
				inspMeta.Text = "--  ·  HP --%"
				inspAv.Image = ""
				return
			end
			inspName.Text = p.DisplayName
			local dTxt = (dist and dist < 9000) and (dist .. "m") or "--"
			inspMeta.Text = dTxt .. "  ·  HP " .. tostring(hpPct or 0) .. "%"
			local uid = p.UserId
			task.spawn(function()
				local ok, u = pcall(function() return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
				if ok and u and inspAv.Parent and selectedPlayer == p then inspAv.Image = u end
			end)
			if specBtn then specBtn.Text = (spectatingPlayer == p) and "Stop Spectate" or "Spectate" end
			if hlBtn then hlBtn.Text = highlighted[p] and "Unhighlight" or "Highlight" end
		end

		mkInspBtn(1, "Teleport", true, function()
			if not (selectedPlayer and selectedPlayer.Parent) then return end
			local tHrp = selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart")
			local mHrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
			if tHrp and mHrp then
				mHrp.CFrame = tHrp.CFrame * CFrame.new(0, 3, 4)
				notify{Title = "Teleported", Content = "Warped to " .. selectedPlayer.DisplayName, Type = "success", Duration = 2.6}
			else
				notify{Title = "Teleport Failed", Content = "Target character is not loaded", Type = "warning", Duration = 2.6}
			end
		end)
		specBtn = mkInspBtn(2, "Spectate", false, function(btn)
			local cam = workspace.CurrentCamera
			if not cam then return end
			if spectatingPlayer == selectedPlayer or not (selectedPlayer and selectedPlayer.Parent) then
				spectatingPlayer = nil
				local myHum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
				if myHum then cam.CameraSubject = myHum end
				btn.Text = "Spectate"
				notify{Title = "Spectate Off", Content = "Returned camera to your character", Type = "info", Duration = 2.4}
			else
				local tHum = selectedPlayer.Character and selectedPlayer.Character:FindFirstChildOfClass("Humanoid")
				if tHum then
					spectatingPlayer = selectedPlayer
					cam.CameraSubject = tHum
					btn.Text = "Stop Spectate"
					notify{Title = "Spectating", Content = "Viewing " .. selectedPlayer.DisplayName, Type = "info", Duration = 2.6}
				end
			end
		end)
		hlBtn = mkInspBtn(3, "Highlight", false, function(btn)
			if not (selectedPlayer and selectedPlayer.Parent) then return end
			local ch = selectedPlayer.Character
			if not ch then return end
			local existing = ch:FindFirstChild("ZenithPlayerHL")
			if existing or highlighted[selectedPlayer] then
				if existing then existing:Destroy() end
				highlighted[selectedPlayer] = nil
				btn.Text = "Highlight"
				notify{Title = "Highlight Off", Content = "Removed highlight from " .. selectedPlayer.DisplayName, Type = "info", Duration = 2.4}
			else
				local hl = Instance.new("Highlight")
				hl.Name = "ZenithPlayerHL"
				hl.FillColor = C.accent
				hl.FillTransparency = 0.72
				hl.OutlineColor = Color3.new(1, 1, 1)
				hl.OutlineTransparency = 0.25
				hl.Parent = ch
				highlighted[selectedPlayer] = true
				btn.Text = "Unhighlight"
				notify{Title = "Highlighted", Content = "Marked " .. selectedPlayer.DisplayName, Type = "success", Duration = 2.4}
			end
		end)
		mkInspBtn(4, "Copy Name", false, function()
			if not (selectedPlayer and selectedPlayer.Parent) then return end
			local fn = setclipboard or toclipboard or (syn and syn.write_clipboard)
			if fn then pcall(fn, tostring(selectedPlayer.Name)) end
			notify{Title = "Copied Name", Content = "@" .. selectedPlayer.Name .. " copied", Type = "success", Duration = 2.4}
		end)

		local function refreshRoster()
			for _, ch in ipairs(listBody:GetChildren()) do
				if ch:IsA("Frame") or ch:IsA("TextButton") then ch:Destroy() end
			end
			local myPos = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") and LP.Character.HumanoidRootPart.Position
			local entries = {}
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LP then
					local ch = p.Character
					local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
					local hum = ch and ch:FindFirstChildOfClass("Humanoid")
					local dist = (myPos and hrp) and math.floor((hrp.Position - myPos).Magnitude + 0.5) or 9999
					local hpPct = (hum and hum.MaxHealth > 0) and math.clamp(math.floor((hum.Health / hum.MaxHealth) * 100 + 0.5), 0, 100) or 0
					table.insert(entries, {p = p, dist = dist, hp = hpPct})
				end
			end
			table.sort(entries, function(a, b) return a.dist < b.dist end)
			listTitle.Text = "Nearby Players (" .. tostring(#entries) .. ")"

			if #entries == 0 then
				selectedPlayer = nil
				updateInspector(nil)
				local er = new("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Parent = listBody})
				T{p = er, t = "No other players in server", f = sans(W_.Regular), s = 11, c = "mute"}
				return
			end

			if not (selectedPlayer and selectedPlayer.Parent) then
				selectedPlayer = entries[1].p
			end
			for _, e in ipairs(entries) do
				if e.p == selectedPlayer then updateInspector(e.p, e.dist, e.hp) end
			end

			for i, e in ipairs(entries) do
				local isSel = (e.p == selectedPlayer)
				local prow = new("TextButton", {
					LayoutOrder = i, Size = UDim2.new(1, 0, 0, 42),
					BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = isSel and 0.915 or C.rowTr,
					Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = listBody,
				}, {
					round(8),
					stroke(Color3.new(1, 1, 1), 1, isSel and 0.86 or 1),
					new("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 10)}),
				})
				local av = new("ImageLabel", {
					Size = UDim2.fromOffset(26, 26), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
					BackgroundColor3 = AVA_COLORS[((i - 1) % #AVA_COLORS) + 1], BorderSizePixel = 0, Parent = prow,
				}, {round(7)})
				local uid = e.p.UserId
				task.spawn(function()
					local ok, u = pcall(function() return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48) end)
					if ok and u and av.Parent then av.Image = u end
				end)
				local dn = T{p = prow, t = e.p.DisplayName, f = sans(W_.SemiBold), s = 11.5, c = "text", pos = UDim2.fromOffset(35, 5), sz = UDim2.new(1, -80, 0, 16)}
				dn.TextTruncate = Enum.TextTruncate.AtEnd
				T{p = prow, t = "HP " .. tostring(e.hp) .. "%", f = sans(W_.Regular), s = 10, c = "mute", pos = UDim2.fromOffset(35, 22), sz = UDim2.new(1, -80, 0, 14)}
				local dTxt = (e.dist < 9000) and (e.dist .. "m") or "--"
				T{p = prow, t = dTxt, f = mono(W_.Medium), s = 10, c = "mute", xa = Enum.TextXAlignment.Right, ap = Vector2.new(1, 0.5), pos = UDim2.new(1, 0, 0.5, 0), sz = UDim2.fromOffset(42, 18)}
				prow.MouseEnter:Connect(function() if selectedPlayer ~= e.p then tween(prow, 0.12, {BackgroundTransparency = 0.945}) end end)
				prow.MouseLeave:Connect(function() if selectedPlayer ~= e.p then tween(prow, 0.12, {BackgroundTransparency = C.rowTr}) end end)
				prow.MouseButton1Click:Connect(function()
					selectedPlayer = e.p
					refreshRoster()
				end)
			end
		end

		refreshRoster()
		task.spawn(function()
			while Gui.Parent do
				task.wait(4.0)
				if Root.Visible and not shaded and page.Holder.Visible then refreshRoster() end
			end
		end)
		return page
	end

	----------------------------------------------------------------
	-- MENU SHOWCASE TAB ('เมนู') — 1 of every control design + Design 05 Modal Picker
	----------------------------------------------------------------
	function Window:AddMenuShowcase(mOpts)
		mOpts = mOpts or {}
		local page = addTab(mOpts.Name or "เมนู", mOpts.Icon or "list")
		local sc = page.Scroller

		local pad = sc:FindFirstChildOfClass("UIPadding")
		if pad then pad.PaddingTop = UDim.new(0, 10); pad.PaddingBottom = UDim.new(0, 14) end
		local lay = sc:FindFirstChildOfClass("UIListLayout")
		if lay then lay.Padding = UDim.new(0, 10) end

		local headBox = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Parent = sc})
		T{p = headBox, t = mOpts.Title or "เมนู", f = sans(W_.Bold), s = 18.5, c = "text", sz = UDim2.new(1, 0, 0, 22)}
		T{p = headBox, t = mOpts.Subtitle or "รวมดีไซน์ปุ่มและคอนโทรลทั้งหมดอย่างละ 1 ชิ้น", f = sans(W_.Regular), s = 11.2, c = "mute", pos = UDim2.fromOffset(0, 22), sz = UDim2.new(1, 0, 0, 14)}

		local cols = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = (_lay.mode == "old"), Parent = sc}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 16), VerticalAlignment = Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local leftCol = new("Frame", {LayoutOrder = 1, Size = UDim2.new(0.5, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = cols}, {
			new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local rightCol = new("Frame", {LayoutOrder = 2, Size = UDim2.new(0.5, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = cols}, {
			new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}),
		})

		local function makeSecM(parent, order, icName, title)
			local sec = new("Frame", {LayoutOrder = order, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Bg = "sec", Tr = "secTr", BorderSizePixel = 0, Parent = parent}, {
				round(L.R_CARD), stroke("line", 1, C.lineTr),
				new("UIPadding", {PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 11)}),
				new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}),
			})
			local head = new("TextButton", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = sec})
			local divLine = new("Frame", {Size = UDim2.new(1, 0, 0, 1), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.96, BorderSizePixel = 0, Parent = head})
			icon(head, icName, 13, "accent", UDim2.new(0, 0, 0.5, -2), Vector2.new(0, 0.5))
			T{p = head, t = title, f = sans(W_.SemiBold), s = 12, c = "text", pos = UDim2.fromOffset(20, -2), sz = UDim2.new(1, -50, 1, 0)}
			local chevBtn = new("Frame", {
				Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, -2),
				BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.96, BorderSizePixel = 0, Parent = head,
			}, {round("full"), stroke(Color3.new(1, 1, 1), 1, 0.94)})
			local chevIco = icon(chevBtn, "chevron-down", 11, "sub", UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
			local body = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = sec}, {
				new("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}),
			})
			local collapsed = false
			local accTok = 0
			local savedH = 0
			body.ClipsDescendants = true
			head.MouseButton1Click:Connect(function()
				collapsed = not collapsed
				accTok += 1
				local tok = accTok
				tween(divLine, 0.16, {BackgroundTransparency = collapsed and 1 or 0.96})
				tweenE(chevIco, 0.24, {Rotation = collapsed and -90 or 0}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				if collapsed then
					local h = body.AbsoluteSize.Y
					if h > 4 then savedH = h end
					body.AutomaticSize = Enum.AutomaticSize.None
					body.Size = UDim2.new(1, 0, 0, savedH)
					tweenE(body, 0.20, {Size = UDim2.new(1, 0, 0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					task.delay(0.21, function()
						if accTok == tok and body.Parent then body.Visible = false end
					end)
				else
					body.AutomaticSize = Enum.AutomaticSize.None
					body.Size = UDim2.new(1, 0, 0, 0)
					body.Visible = true
					local targetH = (savedH > 4) and savedH or 120
					tweenE(body, 0.24, {Size = UDim2.new(1, 0, 0, targetH)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					task.delay(0.25, function()
						if accTok == tok and body.Parent and not collapsed then
							body.Size = UDim2.new(1, 0, 0, 0)
							body.AutomaticSize = Enum.AutomaticSize.Y
						end
					end)
				end
			end)
			return body
		end

		local function hairline(parent, order)
			return new("Frame", {LayoutOrder = order, Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, Parent = parent})
		end

		-- LEFT CARD: Controls (1 Toggle, 1 Slider, 1 Keybind, 1 Color Swatch)
		local lBody = makeSecM(leftCol, 1, "sliders-horizontal", "Controls")

		-- 1. Toggle
		local tgOn = true
		local tgRow = new("TextButton", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = lBody})
		T{p = tgRow, t = "Toggle Switch", f = sans(W_.Medium), s = 11.5, c = "text", sz = UDim2.new(1, -50, 1, 0)}
		local tgTrack = new("Frame", {Size = UDim2.fromOffset(38, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = C.accent, BorderSizePixel = 0, Parent = tgRow}, {round("full"), stroke(C.accent, 1, 0.45)})
		local tgKnob = new("Frame", {Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 21, 0.5, 0), BackgroundColor3 = rgb(12, 14, 18), BorderSizePixel = 0, Parent = tgTrack}, {round("full")})
		tgRow.MouseButton1Click:Connect(function()
			tgOn = not tgOn
			tween(tgTrack, 0.16, {BackgroundColor3 = tgOn and C.accent or Color3.new(1, 1, 1), BackgroundTransparency = tgOn and 0 or 0.92})
			tweenE(tgKnob, 0.22, {Position = UDim2.new(0, tgOn and 21 or 3, 0.5, 0), BackgroundColor3 = tgOn and rgb(12, 14, 18) or rgb(230, 234, 240)}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			notify{Title = "Toggle Switch", Content = tgOn and "เปิดใช้งานแล้ว" or "ปิดใช้งานแล้ว", Type = "info", Duration = 2}
		end)

		hairline(lBody, 2)

		-- 2. Slider (value pill top-right)
		local slVal = 65
		local slRow = new("Frame", {LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, Parent = lBody})
		T{p = slRow, t = "Slider Bar", f = sans(W_.Medium), s = 11.5, c = "text", pos = UDim2.fromOffset(0, 4), sz = UDim2.new(1, -70, 0, 18)}
		local slPill = new("Frame", {Size = UDim2.fromOffset(52, 19), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 3), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.92, BorderSizePixel = 0, Parent = slRow}, {round(6), stroke("line", 1, C.lineTr)})
		local slPillSc = new("UIScale", {Scale = 1, Parent = slPill})
		local slTxt = T{p = slPill, t = "65%", f = mono(W_.Bold), s = 10, c = "text", xa = Enum.TextXAlignment.Center}
		local slHit = new("TextButton", {Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 24), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = slRow})
		local slBg = new("Frame", {Size = UDim2.new(1, -20, 0, 5), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88, BorderSizePixel = 0, Parent = slHit}, {round("full")})
		local slFill = new("Frame", {Size = UDim2.fromScale(0.65, 1), BackgroundColor3 = C.accent, BorderSizePixel = 0, Parent = slBg}, {round("full")})
		local slHalo = new("Frame", {Size = UDim2.fromOffset(11, 11), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.65, 0.5), BackgroundColor3 = C.accent, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1, Parent = slBg}, {round("full")})
		local slDot = new("Frame", {Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.65, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2, Parent = slBg}, {round("full")})
		local slDrag, lastSlVal = false, slVal
		local function setSl(x)
			local pct = math.clamp((x - slBg.AbsolutePosition.X) / math.max(slBg.AbsoluteSize.X, 1), 0, 1)
			slVal = math.floor(pct * 100 + 0.5)
			tweenE(slFill, 0.06, {Size = UDim2.fromScale(pct, 1)}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tweenE(slDot, 0.08, {Position = UDim2.fromScale(pct, 0.5)}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			tweenE(slHalo, 0.09, {Position = UDim2.fromScale(pct, 0.5)}, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			slTxt.Text = tostring(slVal) .. "%"
			if slVal ~= lastSlVal then
				lastSlVal = slVal
				slPillSc.Scale = 1.12
				tweenE(slPillSc, 0.16, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end
		end
		slHit.InputBegan:Connect(function(i)
			if isPress(i) then
				slDrag = true
				slHalo.BackgroundColor3 = C.accent
				tweenE(slDot, 0.18, {Size = UDim2.fromOffset(16, 16)}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				tweenE(slHalo, 0.22, {Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 0.74}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				tween(slBg, 0.12, {Size = UDim2.new(1, -20, 0, 6)})
				setSl(i.Position.X)
			end
		end)
		bind(UIS.InputChanged, function(i) if slDrag and isMove(i) then setSl(i.Position.X) end end)
		bind(UIS.InputEnded, function(i)
			if isPress(i) and slDrag then
				slDrag = false
				tweenE(slDot, 0.26, {Size = UDim2.fromOffset(12, 12)}, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)
				tweenE(slHalo, 0.20, {Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				tween(slBg, 0.16, {Size = UDim2.new(1, -20, 0, 5)})
			end
		end)

		hairline(lBody, 4)

		-- 3. Keybind Pill
		local listeningKey = false
		local kbRow = new("Frame", {LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Parent = lBody})
		T{p = kbRow, t = "Keybind Pill", f = sans(W_.Medium), s = 11.5, c = "text", sz = UDim2.new(1, -100, 1, 0)}
		local kbBtn = new("TextButton", {
			Size = UDim2.fromOffset(82, 24), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
			BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.66, Text = "RightShift",
			FontFace = mono(W_.SemiBold), TextSize = 10, Tx = "sub", AutoButtonColor = false, BorderSizePixel = 0, Parent = kbRow,
		}, {round(6), stroke("line", 1, C.lineTr)})
		kbBtn.MouseButton1Click:Connect(function()
			listeningKey = true; kbBtn.Text = "Press key..."
		end)
		bind(UIS.InputBegan, function(i, gp)
			if listeningKey and not gp and i.UserInputType == Enum.UserInputType.Keyboard then
				listeningKey = false; kbBtn.Text = i.KeyCode.Name
				notify{Title = "Keybind Set", Content = "Bound to " .. i.KeyCode.Name, Type = "success", Duration = 2}
			end
		end)

		hairline(lBody, 6)

		-- 4. Color Swatch Picker
		local SWATCHES = {rgb(229, 231, 235), rgb(52, 211, 153), rgb(96, 165, 250), rgb(251, 146, 60), rgb(248, 113, 113)}
		local swIdx = 1
		local cwRow = new("Frame", {LayoutOrder = 7, Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Parent = lBody})
		T{p = cwRow, t = "Color Swatch", f = sans(W_.Medium), s = 11.5, c = "text", sz = UDim2.new(1, -50, 1, 0)}
		local swBtn = new("TextButton", {
			Size = UDim2.fromOffset(26, 18), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
			BackgroundColor3 = SWATCHES[1], Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = cwRow,
		}, {round(5), stroke(Color3.new(1, 1, 1), 1, 0.7)})
		local swSc = new("UIScale", {Parent = swBtn})
		swBtn.MouseButton1Click:Connect(function()
			swIdx = (swIdx % #SWATCHES) + 1
			swSc.Scale = 0.86
			tweenE(swSc, 0.22, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			tween(swBtn, 0.18, {BackgroundColor3 = SWATCHES[swIdx]})
		end)

		-- RIGHT CARD: Buttons & Pickers (Primary, Secondary, Dropdown, Design 05 Modal Picker)
		local rBody = makeSecM(rightCol, 1, "mouse-pointer-click", "Buttons & Pickers")

		-- 1. Primary + Secondary Button pair
		local bpRow = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Parent = rBody}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center}),
		})
		local priBtn = new("TextButton", {
			Size = UDim2.new(0.5, -4, 0, 30), BackgroundColor3 = rgb(232, 235, 240), Text = "Primary",
			FontFace = sans(W_.SemiBold), TextSize = 11.2, TextColor3 = rgb(12, 14, 18),
			AutoButtonColor = false, BorderSizePixel = 0, Parent = bpRow,
		}, {round(7), stroke(Color3.new(1, 1, 1), 1, 0.65)})
		local priSc = new("UIScale", {Parent = priBtn})
		priBtn.MouseButton1Down:Connect(function() tween(priSc, 0.08, {Scale = 0.95}) end)
		priBtn.MouseButton1Up:Connect(function() tweenE(priSc, 0.22, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out) end)
		priBtn.MouseLeave:Connect(function() tweenE(priSc, 0.18, {Scale = 1}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) end)
		priBtn.MouseButton1Click:Connect(function() notify{Title = "Primary Button", Content = "Clicked main action button", Type = "success", Duration = 2.2} end)

		local secBtn = new("TextButton", {
			Size = UDim2.new(0.5, -4, 0, 30), Bg = "row", Tr = "rowTr", Text = "Secondary",
			FontFace = sans(W_.SemiBold), TextSize = 11.2, Tx = "text",
			AutoButtonColor = false, BorderSizePixel = 0, Parent = bpRow,
		}, {round(7), stroke("line", 1, C.lineTr)})
		local secSc = new("UIScale", {Parent = secBtn})
		secBtn.MouseButton1Down:Connect(function() tween(secSc, 0.08, {Scale = 0.95}) end)
		secBtn.MouseButton1Up:Connect(function() tweenE(secSc, 0.22, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out) end)
		secBtn.MouseLeave:Connect(function() tweenE(secSc, 0.18, {Scale = 1}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) end)
		secBtn.MouseButton1Click:Connect(function() notify{Title = "Secondary Button", Content = "Clicked glass button", Type = "info", Duration = 2.2} end)

		hairline(rBody, 2)

		-- 2. Unified Normal Dropdown Trigger -> Theme-Matched Obsidian Glass Cards Modal (Single & Multi)
		local pickerItems = {
			{name = "Balanced", desc = "Smooth everyday preset", ic = "sliders-horizontal"},
			{name = "Fast", desc = "Snappy high-speed response", ic = "zap"},
			{name = "Stealth", desc = "Minimal low-glare dark mode", ic = "shield"},
			{name = "Xianxia", desc = "Crimson jade & Fang Yuan art", ic = "flame"},
			{name = "Classic", desc = "Obsidian black & white glass", ic = "sparkles"},
			{name = "Halloween", desc = "Amber glow & violet night", ic = "star"},
			{name = "Christmas", desc = "Deep pine & warm gold", ic = "snowflake"},
			{name = "Hacker", desc = "Crisp neon matrix green", ic = "terminal"},
		}
		local singleVal = "Balanced"
		local multiSet = {Classic = true, Balanced = true}
		local function countMulti()
			local c = 0; for _ in pairs(multiSet) do c += 1 end; return c
		end
		local pickerMode = "multi"

		local function mkDropRow(order, titleTxt, initVal)
			local row = new("Frame", {LayoutOrder = order, Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, Parent = rBody})
			T{p = row, t = titleTxt, f = sans(W_.Medium), s = 11.5, c = "text", sz = UDim2.new(1, -148, 1, 0)}
			local b = new("TextButton", {
				Size = UDim2.fromOffset(138, 28), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
				BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.62, Text = "",
				AutoButtonColor = false, BorderSizePixel = 0, Parent = row,
			}, {round(8), stroke("line", 1, C.lineTr)})
			local sc = new("UIScale", {Parent = b})
			b.MouseButton1Down:Connect(function() tween(sc, 0.08, {Scale = 0.96}) end)
			b.MouseButton1Up:Connect(function() tweenE(sc, 0.20, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out) end)
			b.MouseLeave:Connect(function() tweenE(sc, 0.16, {Scale = 1}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) end)
			local lbl = T{p = b, t = initVal, f = sans(W_.Medium), s = 11, c = "text", pos = UDim2.fromOffset(11, 0), sz = UDim2.new(1, -30, 1, 0)}
			icon(b, "chevron-down", 12, "sub", UDim2.new(1, -9, 0.5, 0), Vector2.new(1, 0.5))
			return b, lbl
		end
		local sBtn, sLbl = mkDropRow(3, "Dropdown (Single)", singleVal)
		hairline(rBody, 4)
		local mpBtn, mpLbl = mkDropRow(5, "Dropdown (Multi)", tostring(countMulti()) .. " Selected")

		local function openCardModal(isMulti)
			pickerMode = isMulti and "multi" or "single"
			-- Use TRUE active theme colors (never override warm Halloween/Christmas/Xianxia/Hacker into cold gray!)
			local surfTop = C.winA:Lerp(C.accent, 0.04)
			local surfBot = C.winB:Lerp(Color3.new(0, 0, 0), 0.12)
			local tName = tostring(State.theme or "Classic")
			local sparkTint2 = (tName == "Halloween" and rgb(168, 85, 247))
				or (tName == "Christmas" and rgb(255, 224, 150))
				or (tName == "Xianxia" and rgb(245, 198, 120))
				or (tName == "Hacker" and rgb(52, 211, 153))
				or C.sub

			local overlay = new("Frame", {
				Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.48,
				ZIndex = 180, Parent = Inner,
			}, {round(L.R_WIN)})
			local modal = new("Frame", {
				Size = UDim2.fromOffset(548, 352), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
				BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 185, Parent = overlay,
			}, {
				round(16), stroke(C.accent, 1, 0.72),
				new("UIGradient", {Rotation = 90, Color = ColorSequence.new(surfTop, surfBot)}),
			})

			-- Top accent sheen line matching active theme
			new("Frame", {
				Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = C.accent, BackgroundTransparency = 0.42,
				BorderSizePixel = 0, ZIndex = 186, Parent = modal,
			}, {
				new("UIGradient", {Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(1, 1),
				})}),
			})

			-- Live ambient theme FX inside modal (twinkling stars + drifting sparks)
			local fxAlive = true
			local fxLayer = new("Frame", {
				Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
				ClipsDescendants = true, ZIndex = 185, Parent = modal,
			})
			if ambientOn then
				local mRng = Random.new()
				-- Soft radial corner glow tinted to theme accent
				new("Frame", {
					Size = UDim2.fromOffset(220, 140), Position = UDim2.fromOffset(-60, -50),
					BackgroundColor3 = C.accent, BackgroundTransparency = 0.955, BorderSizePixel = 0, ZIndex = 185, Parent = fxLayer,
				}, {round("full")})
				new("Frame", {
					Size = UDim2.fromOffset(200, 130), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 60, 1, 50),
					BackgroundColor3 = sparkTint2, BackgroundTransparency = 0.96, BorderSizePixel = 0, ZIndex = 185, Parent = fxLayer,
				}, {round("full")})

				-- Twinkling 4-point star sparkles
				for i = 1, 8 do
					local sz = mRng:NextInteger(8, 15)
					local stImg = new("ImageLabel", {
						Size = UDim2.fromOffset(sz, sz), AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(mRng:NextNumber(0.06, 0.94), mRng:NextNumber(0.08, 0.92)),
						BackgroundTransparency = 1, Image = THEME_ASSETS.ClassicStar,
						ImageColor3 = (i % 2 == 0) and C.accent or sparkTint2,
						ImageTransparency = mRng:NextNumber(0.45, 0.85), ZIndex = 185, Parent = fxLayer,
					})
					task.spawn(function()
						while fxAlive and stImg.Parent do
							local d = mRng:NextNumber(1.2, 2.5)
							tween(stImg, d, {ImageTransparency = mRng:NextNumber(0.28, 0.58), Rotation = mRng:NextNumber(-20, 20)})
							task.wait(d)
							if not fxAlive or not stImg.Parent then break end
							tween(stImg, d, {ImageTransparency = mRng:NextNumber(0.76, 0.95), Rotation = 0})
							task.wait(d)
						end
					end)
				end

				-- Drifting ambient theme specks
				local driftUp = (tName ~= "Christmas" and tName ~= "Hacker")
				for i = 1, 10 do
					local ps = mRng:NextInteger(2, 4)
					local sx = mRng:NextNumber(0.04, 0.96)
					local sy = mRng:NextNumber(0.05, 0.95)
					local dot = new("Frame", {
						Size = UDim2.fromOffset(ps, (tName == "Hacker") and (ps + 5) or ps),
						Position = UDim2.fromScale(sx, sy),
						BackgroundColor3 = (i % 3 == 0) and sparkTint2 or C.accent,
						BackgroundTransparency = mRng:NextNumber(0.55, 0.85),
						BorderSizePixel = 0, ZIndex = 185, Parent = fxLayer,
					}, {round("full")})
					task.spawn(function()
						while fxAlive and dot.Parent do
							local d = mRng:NextNumber(3.5, 6.5)
							local nx = math.clamp(sx + mRng:NextNumber(-0.08, 0.08), 0.03, 0.97)
							tween(dot, d, {Position = UDim2.fromScale(nx, driftUp and -0.05 or 1.05)})
							task.wait(d)
							if not fxAlive or not dot.Parent then break end
							sx = mRng:NextNumber(0.04, 0.96)
							dot.Position = UDim2.fromScale(sx, driftUp and 1.05 or -0.05)
						end
					end)
				end
			end

			local msc = new("UIScale", {Scale = 0.94, Parent = modal})
			local doneBtnRef = nil
			tweenE(msc, 0.22, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

			local function closeModal()
				fxAlive = false
				tweenE(msc, 0.14, {Scale = 0.94}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
				tween(overlay, 0.14, {BackgroundTransparency = 1})
				task.delay(0.15, function() if overlay.Parent then overlay:Destroy() end end)
			end

			-- Header: Title + Mode Badge Pill + Close X (Single & Multi strictly separated)
			local titleLbl = T{p = modal, t = isMulti and "Select Options" or "Choose Option", f = sans(W_.Bold), s = 14.5, c = "text", pos = UDim2.fromOffset(18, 13), sz = UDim2.fromOffset(145, 22)}
			titleLbl.ZIndex = 186
			local modePill = new("Frame", {
				Size = UDim2.fromOffset(isMulti and 82 or 86, 20), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(152, 24),
				BackgroundColor3 = C.accent, BackgroundTransparency = 0.86, BorderSizePixel = 0, ZIndex = 186, Parent = modal,
			}, {round("full"), stroke(C.accent, 1, 0.65)})
			local mpTxt = T{p = modePill, t = isMulti and "Multi-Select" or "Single-Select", f = sans(W_.SemiBold), s = 9.5, c = "accent", xa = Enum.TextXAlignment.Center, sz = UDim2.fromScale(1, 1)}
			mpTxt.ZIndex = 187

			local closeX = new("TextButton", {
				Size = UDim2.fromOffset(28, 28), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 10),
				Bg = "row", Tr = "rowTr", Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 187, Parent = modal,
			}, {round(8), stroke("line", 1, C.lineTr)})
			icon(closeX, "x", 13, "sub", UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)).ZIndex = 188
			closeX.MouseButton1Click:Connect(closeModal)

			new("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 48), BackgroundColor3 = C.accent, BackgroundTransparency = 0.86, BorderSizePixel = 0, ZIndex = 186, Parent = modal})

			-- Search Box matching active theme surface
			local searchWrap = new("Frame", {
				Size = UDim2.new(1, -36, 0, 36), Position = UDim2.fromOffset(18, 60),
				BackgroundColor3 = surfBot, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 186, Parent = modal,
			}, {round(10), stroke(C.accent, 1, 0.78)})
			icon(searchWrap, "search", 13, "mute", UDim2.new(0, 12, 0.5, 0), Vector2.new(0, 0.5)).ZIndex = 187
			local searchBox = new("TextBox", {
				Size = UDim2.new(1, -38, 1, 0), Position = UDim2.fromOffset(32, 0),
				BackgroundTransparency = 1, Text = "", PlaceholderText = "Search options...",
				FontFace = sans(W_.Regular), TextSize = 12, TextColor3 = C.text, PlaceholderColor3 = C.mute,
				TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, BorderSizePixel = 0, ZIndex = 187, Parent = searchWrap,
			})

			-- 2-Column 58px Theme-Matched Obsidian Glass Cards
			local gridScroll = new("ScrollingFrame", {
				Size = UDim2.new(1, -30, 0, 188), Position = UDim2.fromOffset(15, 106),
				BackgroundTransparency = 1, BorderSizePixel = 0,
				CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent, ScrollBarImageTransparency = 0.65,
				ZIndex = 186, Parent = modal,
			}, {
				new("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 7)}),
				new("UIGridLayout", {CellSize = UDim2.new(0.5, -5, 0, 58), CellPadding = UDim2.fromOffset(10, 9), SortOrder = Enum.SortOrder.LayoutOrder}),
			})

			local function renderGrid(q)
				for _, ch in ipairs(gridScroll:GetChildren()) do if ch:IsA("TextButton") then ch:Destroy() end end
				local ql = (q or ""):lower()
				for idx, it in ipairs(pickerItems) do
					if ql == "" or it.name:lower():find(ql, 1, true) or it.desc:lower():find(ql, 1, true) then
						local on = isMulti and (multiSet[it.name] == true) or (singleVal == it.name)
						local cBtn = new("TextButton", {
							LayoutOrder = idx, BackgroundColor3 = on and C.accent or surfTop:Lerp(Color3.new(1, 1, 1), 0.05), BackgroundTransparency = on and 0.87 or 0.35,
							Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 187, Parent = gridScroll,
						}, {round(11), stroke(on and C.accent or Color3.new(1, 1, 1), 1, on and 0.45 or 0.90)})

						local ib = new("Frame", {
							Size = UDim2.fromOffset(34, 34), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 11, 0.5, 0),
							BackgroundColor3 = surfBot, BackgroundTransparency = on and 0.15 or 0.35,
							BorderSizePixel = 0, ZIndex = 188, Parent = cBtn,
						}, {round(8), stroke(on and C.accent or Color3.new(1, 1, 1), 1, on and 0.65 or 0.90)})
						icon(ib, it.ic, 15, on and "accent" or "sub", UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)).ZIndex = 189

						T{p = cBtn, t = it.name, f = sans(W_.SemiBold), s = 12, c = "text", pos = UDim2.fromOffset(54, 12), sz = UDim2.new(1, -86, 0, 18)}.ZIndex = 188
						T{p = cBtn, t = it.desc, f = sans(W_.Regular), s = 10, c = "mute", pos = UDim2.fromOffset(54, 31), sz = UDim2.new(1, -86, 0, 15)}.ZIndex = 188

						local ind = new("Frame", {
							Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
							BackgroundColor3 = on and C.accent or surfBot, BackgroundTransparency = on and 0 or 0.30,
							BorderSizePixel = 0, ZIndex = 188, Parent = cBtn,
						}, {round(isMulti and 5 or "full"), stroke(on and C.accent or Color3.new(1, 1, 1), 1, on and 0.1 or 0.80)})
						if on then
							icon(ind, "check", 11, C.accentFg, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5)).ZIndex = 189
						end

						local cSc = new("UIScale", {Parent = cBtn})
						cBtn.MouseButton1Down:Connect(function() tween(cSc, 0.08, {Scale = 0.96}) end)
						cBtn.MouseButton1Up:Connect(function() tweenE(cSc, 0.20, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out) end)
						cBtn.MouseLeave:Connect(function() tweenE(cSc, 0.16, {Scale = 1}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out) end)
						cBtn.MouseButton1Click:Connect(function()
							if isMulti then
								multiSet[it.name] = not multiSet[it.name] or nil
								renderGrid(searchBox.Text)
								if doneBtnRef then doneBtnRef.Text = "Done (" .. tostring(countMulti()) .. ")" end
							else
								singleVal = it.name
								sLbl.Text = singleVal
								notify{Title = "Dropdown", Content = "Selected: " .. singleVal, Type = "success", Duration = 2.2}
								closeModal()
							end
						end)
					end
				end
			end
			renderGrid("")
			searchBox:GetPropertyChangedSignal("Text"):Connect(function() renderGrid(searchBox.Text) end)

			-- Footer
			new("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 300), BackgroundColor3 = C.accent, BackgroundTransparency = 0.86, BorderSizePixel = 0, ZIndex = 186, Parent = modal})
			local foot = new("Frame", {Size = UDim2.new(1, -36, 0, 32), Position = UDim2.fromOffset(18, 310), BackgroundTransparency = 1, ZIndex = 186, Parent = modal})
			if isMulti then
				local allB = new("TextButton", {Size = UDim2.fromOffset(86, 30), Bg = "row", Tr = "rowTr", Text = "Select All", FontFace = sans(W_.SemiBold), TextSize = 10.8, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 187, Parent = foot}, {round(8), stroke("line", 1, C.lineTr)})
				allB.MouseButton1Click:Connect(function() for _, it in ipairs(pickerItems) do multiSet[it.name] = true end; renderGrid(searchBox.Text); if doneBtnRef then doneBtnRef.Text = "Done (" .. tostring(countMulti()) .. ")" end end)
				local clrB = new("TextButton", {Size = UDim2.fromOffset(78, 30), Position = UDim2.fromOffset(92, 0), BackgroundTransparency = 1, Text = "Clear All", FontFace = sans(W_.SemiBold), TextSize = 10.8, Tx = "sub", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 187, Parent = foot})
				clrB.MouseButton1Click:Connect(function() multiSet = {}; renderGrid(searchBox.Text); if doneBtnRef then doneBtnRef.Text = "Done (0)" end end)
			end
			local doneB = new("TextButton", {
				Size = UDim2.fromOffset(102, 30), AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
				BackgroundColor3 = C.accent, Text = isMulti and ("Done (" .. tostring(countMulti()) .. ")") or "Done", FontFace = sans(W_.Bold), TextSize = 11.2,
				TextColor3 = C.accentFg, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 187, Parent = foot,
			}, {round(8)})
			doneBtnRef = doneB
			doneB.MouseButton1Click:Connect(function()
				if isMulti then
					local c = countMulti()
					mpLbl.Text = tostring(c) .. " Selected"
					notify{Title = "Dropdown (Multi)", Content = "Selected " .. tostring(c) .. " items", Type = "success", Duration = 2.2}
				else
					sLbl.Text = singleVal
					notify{Title = "Dropdown (Single)", Content = "Selected: " .. singleVal, Type = "success", Duration = 2.2}
				end
				closeModal()
			end)
		end
		sBtn.MouseButton1Click:Connect(function() openCardModal(false) end)
		mpBtn.MouseButton1Click:Connect(function() openCardModal(true) end)

		-- NEW LAYOUT: Website-style Functions tab (Automation, Visuals, Pickers & Actions, Custom Target — NO Status row)
		local newWrap = new("Frame", {
			LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, Visible = (_lay.mode == "new"), Parent = sc,
		}, {
			new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		do
			local nCols = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = newWrap}, {
				new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 14), VerticalAlignment = Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder}),
			})
			local nLeft = new("Frame", {LayoutOrder = 1, Size = UDim2.new(0.5, -7, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = nCols}, {
				new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}),
			})
			local nRight = new("Frame", {LayoutOrder = 2, Size = UDim2.new(0.5, -7, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = nCols}, {
				new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}),
			})

			local function mkSwRow(parent, order, label, initOn, onChange)
				local val = initOn == true
				local row = new("TextButton", {LayoutOrder = order, Size = UDim2.new(1, 0, 0, 31), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = parent})
				T{p = row, t = label, f = sans(W_.Medium), s = 11.2, c = "text", sz = UDim2.new(1, -48, 1, 0)}
				local pill = new("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(36, 19), BackgroundColor3 = val and C.accent or rgb(255, 255, 255), BackgroundTransparency = val and 0 or 0.90, BorderSizePixel = 0, Parent = row}, {round("full"), stroke("line", 1, val and 0.65 or C.lineTr)})
				local knob = new("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = val and UDim2.new(0, 19, 0.5, 0) or UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(15, 15), BackgroundColor3 = val and C.accentFg or C.text, BorderSizePixel = 0, Parent = pill}, {round("full")})
				local function paintSw(inst)
					local bg = val and C.accent or rgb(255, 255, 255)
					local bgTr = val and 0 or 0.90
					local kPos = val and UDim2.new(0, 19, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
					local kCol = val and C.accentFg or C.text
					if inst then
						pill.BackgroundColor3 = bg; pill.BackgroundTransparency = bgTr; knob.Position = kPos; knob.BackgroundColor3 = kCol
					else
						tween(pill, 0.14, {BackgroundColor3 = bg, BackgroundTransparency = bgTr})
						tween(knob, 0.14, {Position = kPos, BackgroundColor3 = kCol})
					end
				end
				row.MouseButton1Click:Connect(function()
					val = not val
					paintSw(false)
					if onChange then pcall(onChange, val) end
				end)
				themed(function() paintSw(true) end)
				return function() return val end
			end

			local function mkSlRow(parent, order, label, minV, maxV, initV, suffix)
				local val = math.clamp(initV, minV, maxV)
				local box = new("Frame", {LayoutOrder = order, Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Parent = parent})
				T{p = box, t = label, f = sans(W_.Medium), s = 11.0, c = "text", sz = UDim2.new(1, -60, 0, 18)}
				local vTag = new("Frame", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 1), Size = UDim2.fromOffset(44, 17), BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.92, BorderSizePixel = 0, Parent = box}, {round(5)})
				local vLbl = T{p = vTag, t = tostring(val) .. (suffix or ""), f = mono(W_.SemiBold), s = 9.6, c = "text", xa = Enum.TextXAlignment.Center}
				local track = new("TextButton", {Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 10), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = box})
				local bar = new("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.88, BorderSizePixel = 0, Parent = track}, {round("full")})
				local fill = new("Frame", {Size = UDim2.fromScale((val - minV) / math.max(1, maxV - minV), 1), BackgroundColor3 = C.accent, BorderSizePixel = 0, Parent = bar}, {round("full")})
				local dot = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale((val - minV) / math.max(1, maxV - minV), 0.5), Size = UDim2.fromOffset(11, 11), BackgroundColor3 = C.accent, BorderSizePixel = 0, Parent = bar}, {round("full")})
				local dragging = false
				local function setAt(px)
					local rel = math.clamp((px - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
					val = math.floor(minV + rel * (maxV - minV) + 0.5)
					local f = (val - minV) / math.max(1, maxV - minV)
					fill.Size = UDim2.fromScale(f, 1)
					dot.Position = UDim2.fromScale(f, 0.5)
					vLbl.Text = tostring(val) .. (suffix or "")
				end
				track.InputBegan:Connect(function(inp)
					if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
						dragging = true; setAt(inp.Position.X)
					end
				end)
				UIS.InputChanged:Connect(function(inp)
					if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
						setAt(inp.Position.X)
					end
				end)
				UIS.InputEnded:Connect(function(inp)
					if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = false end
				end)
				themed(function() fill.BackgroundColor3 = C.accent; dot.BackgroundColor3 = C.accent end)
			end

			-- LEFT 1: Automation
			local autoBody = makeSecM(nLeft, 1, "zap", "Automation")
			mkSwRow(autoBody, 1, "ทำของ", true)
			hairline(autoBody, 2)
			mkSwRow(autoBody, 3, "Auto Farm", true)
			hairline(autoBody, 4)
			mkSwRow(autoBody, 5, "Auto Collect", false)
			hairline(autoBody, 6)
			mkSwRow(autoBody, 7, "Safe Mode", false)
			hairline(autoBody, 8)
			mkSlRow(autoBody, 9, "WalkSpeed", 16, 100, 24, "")
			mkSlRow(autoBody, 10, "Farm Range", 0, 100, 65, "%")

			-- LEFT 2: Visuals
			local visBody = makeSecM(nLeft, 2, "eye", "Visuals")
			mkSwRow(visBody, 1, "Player ESP", false)
			hairline(visBody, 2)
			local swRow = new("Frame", {LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 31), BackgroundTransparency = 1, Parent = visBody})
			T{p = swRow, t = "Highlight Color", f = sans(W_.Medium), s = 11.2, c = "text", sz = UDim2.new(1, -44, 1, 0)}
			local swPalette = {rgb(229, 231, 235), rgb(96, 165, 250), rgb(52, 211, 153), rgb(251, 146, 60), rgb(192, 132, 252), rgb(248, 113, 113)}
			local swIdx = 1
			local swBtn = new("TextButton", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(30, 18), BackgroundColor3 = swPalette[swIdx], Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = swRow}, {round(5), stroke("line", 1, 0.5)})
			swBtn.MouseButton1Click:Connect(function()
				swIdx = (swIdx % #swPalette) + 1
				tween(swBtn, 0.14, {BackgroundColor3 = swPalette[swIdx]})
			end)

			-- RIGHT 1: Pickers & Actions
			local paBody = makeSecM(nRight, 1, "mouse-pointer-click", "Pickers & Actions")
			local function mkPickRow(parent, order, label, initText, onClick)
				local row = new("Frame", {LayoutOrder = order, Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Parent = parent})
				T{p = row, t = label, f = sans(W_.Medium), s = 11.1, c = "text", sz = UDim2.new(0.46, 0, 1, 0)}
				local btn = new("TextButton", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.new(0.52, 0, 0, 26), BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.94, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = row}, {round(7), stroke("line", 1, C.lineTr)})
				local lbl = T{p = btn, t = initText, f = sans(W_.Medium), s = 10.4, c = "text", pos = UDim2.fromOffset(9, 0), sz = UDim2.new(1, -24, 1, 0)}
				lbl.TextTruncate = Enum.TextTruncate.AtEnd
				icon(btn, "chevron-down", 10, "sub", UDim2.new(1, -8, 0.5, 0), Vector2.new(1, 0.5))
				btn.MouseButton1Click:Connect(function() if onClick then onClick(lbl) end end)
				return lbl
			end
			mkPickRow(paBody, 1, "Preset (Single)", "Balanced", function() openCardModal(false) end)
			hairline(paBody, 2)
			mkPickRow(paBody, 3, "Targets (Multi)", "2 Selected", function() openCardModal(true) end)
			hairline(paBody, 4)
			local kbRow = new("Frame", {LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Parent = paBody})
			T{p = kbRow, t = "Keybind", f = sans(W_.Medium), s = 11.1, c = "text", sz = UDim2.new(0.5, 0, 1, 0)}
			local kbBtn = new("TextButton", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(82, 24), BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.58, Text = "RightShift", FontFace = mono(W_.SemiBold), TextSize = 9.8, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = kbRow}, {round(6), stroke("line", 1, C.lineTr)})
			local kbListening = false
			kbBtn.MouseButton1Click:Connect(function()
				if kbListening then return end
				kbListening = true; kbBtn.Text = "..."
				local c; c = UIS.InputBegan:Connect(function(inp)
					if inp.UserInputType == Enum.UserInputType.Keyboard then
						kbBtn.Text = inp.KeyCode.Name; kbListening = false; c:Disconnect()
					end
				end)
			end)
			local actRow = new("Frame", {LayoutOrder = 6, Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Parent = paBody}, {
				new("UIPadding", {PaddingTop = UDim.new(0, 4)}),
				new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8)}),
			})
			local startBtn = new("TextButton", {Size = UDim2.new(0.5, -4, 1, 0), BackgroundColor3 = C.accent, Text = (lang == "th") and "เริ่มทำงาน" or "Start", FontFace = sans(W_.Bold), TextSize = 11, TextColor3 = C.accentFg, AutoButtonColor = false, BorderSizePixel = 0, Parent = actRow}, {round(8)})
			local stopBtn = new("TextButton", {Size = UDim2.new(0.5, -4, 1, 0), BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.94, Text = (lang == "th") and "หยุด" or "Stop", FontFace = sans(W_.SemiBold), TextSize = 11, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = actRow}, {round(8), stroke("line", 1, C.lineTr)})
			themed(function() startBtn.BackgroundColor3 = C.accent; startBtn.TextColor3 = C.accentFg end)
			mkBounce(startBtn); mkBounce(stopBtn)
			startBtn.MouseButton1Click:Connect(function() notify{Title = "ZENITH", Content = (lang == "th") and "เริ่มทำงานแล้ว" or "Started", Type = "success", Duration = 1.8} end)
			stopBtn.MouseButton1Click:Connect(function() notify{Title = "ZENITH", Content = (lang == "th") and "หยุดทำงานแล้ว" or "Stopped", Type = "info", Duration = 1.8} end)

			-- RIGHT 2: Custom Target (NO Status row)
			local ctBody = makeSecM(nRight, 2, "plus", "Custom Target")
			local ctRow = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Parent = ctBody})
			local ctIn = new("TextBox", {
				Size = UDim2.new(1, -74, 1, 0), BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.58,
				Text = "", PlaceholderText = (lang == "th") and "ชื่อเป้าหมาย..." or "Target name...",
				ClearTextOnFocus = false, FontFace = sans(W_.Medium), TextSize = 10.6, Tx = "text",
				TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, Parent = ctRow,
			}, {round(7), stroke("line", 1, C.lineTr), new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)})})
			paint(ctIn, "PlaceholderColor3", "mute")
			local ctAdd = new("TextButton", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.fromOffset(66, 30),
				BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.92,
				Text = (lang == "th") and "+ เพิ่ม" or "+ Add", FontFace = sans(W_.SemiBold), TextSize = 10.4,
				Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = ctRow,
			}, {round(7), stroke("line", 1, C.lineTr)})
			mkBounce(ctAdd)
			local ctChips = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = ctBody}, {
				new("UIPadding", {PaddingTop = UDim.new(0, 4)}),
				new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, 5)}),
			})
			local function addTargetChip(nm)
				nm = tostring(nm or ""):gsub("^%s+", ""):gsub("%s+$", "")
				if nm == "" then return end
				local chip = new("TextButton", {Size = UDim2.fromOffset(0, 22), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.accent, BackgroundTransparency = 0.86, Text = nm .. "  ×", FontFace = sans(W_.Medium), TextSize = 9.8, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = ctChips}, {
					round("full"), stroke("accent", 1, 0.55), new("UIPadding", {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)}),
				})
				chip.MouseButton1Click:Connect(function() chip:Destroy() end)
			end
			ctAdd.MouseButton1Click:Connect(function()
				local nm = ctIn.Text:gsub("^%s+", ""):gsub("%s+$", "")
				if nm == "" then return end
				addTargetChip(nm); ctIn.Text = ""
				notify{Title = (lang == "th") and "เพิ่มเป้าหมายแล้ว" or "Target Added", Content = nm, Type = "success", Duration = 1.6}
			end)

			table.insert(langCallbacks, function()
				if unloaded or not newWrap.Parent then return end
				startBtn.Text = (lang == "th") and "เริ่มทำงาน" or "Start"
				stopBtn.Text = (lang == "th") and "หยุด" or "Stop"
				ctIn.PlaceholderText = (lang == "th") and "ชื่อเป้าหมาย..." or "Target name..."
				ctAdd.Text = (lang == "th") and "+ เพิ่ม" or "+ Add"
			end)

			-- RIGHT 3: Buttons & Segmented (all original showcase controls in clean 2-col split)
			local bsBody = makeSecM(nRight, 3, "sparkles", "Buttons & Segmented")
			local bsRow1 = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Parent = bsBody}, {
				new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 7)}),
			})
			local priB = new("TextButton", {Size = UDim2.new(0.5, -3.5, 1, 0), BackgroundColor3 = C.accent, Text = "Primary", FontFace = sans(W_.Bold), TextSize = 10.6, TextColor3 = C.accentFg, AutoButtonColor = false, BorderSizePixel = 0, Parent = bsRow1}, {round(7)})
			local secB = new("TextButton", {Size = UDim2.new(0.5, -3.5, 1, 0), BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.94, Text = "Secondary", FontFace = sans(W_.SemiBold), TextSize = 10.6, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = bsRow1}, {round(7), stroke("line", 1, C.lineTr)})
			themed(function() priB.BackgroundColor3 = C.accent; priB.TextColor3 = C.accentFg end)
			mkBounce(priB); mkBounce(secB)
			priB.MouseButton1Click:Connect(function() notify{Title = "Primary", Content = (lang == "th") and "กดปุ่ม Primary แล้ว" or "Primary clicked", Type = "success", Duration = 1.6} end)
			secB.MouseButton1Click:Connect(function() notify{Title = "Secondary", Content = (lang == "th") and "กดปุ่ม Secondary แล้ว" or "Secondary clicked", Type = "info", Duration = 1.6} end)

			local segModes = {"Fast", "Balanced", "Safe"}
			local segIdx = 2
			local segFrame = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.62, BorderSizePixel = 0, Parent = bsBody}, {
				round(7), stroke("line", 1, C.lineTr),
				new("UIPadding", {PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2)}),
				new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 2)}),
			})
			local segBtns = {}
			local function paintSeg()
				for idx, b in ipairs(segBtns) do
					local on = (idx == segIdx)
					tween(b, 0.14, {BackgroundTransparency = on and 0.86 or 1, TextColor3 = on and C.text or C.sub})
				end
			end
			for idx, lbl in ipairs(segModes) do
				local b = new("TextButton", {
					LayoutOrder = idx, Size = UDim2.new(0.333, -1.5, 1, 0),
					BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = (idx == segIdx) and 0.86 or 1,
					Text = lbl, FontFace = sans(W_.SemiBold), TextSize = 9.8,
					Tx = (idx == segIdx) and "text" or "sub", AutoButtonColor = false, BorderSizePixel = 0, Parent = segFrame,
				}, {round(5)})
				segBtns[idx] = b
				b.MouseButton1Click:Connect(function() segIdx = idx; paintSeg() end)
			end

			local modBtn = new("TextButton", {LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.94, Text = (lang == "th") and "เปิด Modal Picker (Multi)" or "Open Modal Picker (Multi)", FontFace = sans(W_.SemiBold), TextSize = 10.2, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = bsBody}, {round(7), stroke("line", 1, C.lineTr)})
			mkBounce(modBtn)
			modBtn.MouseButton1Click:Connect(function() openCardModal(true) end)
			table.insert(langCallbacks, function() if modBtn.Parent then modBtn.Text = (lang == "th") and "เปิด Modal Picker (Multi)" or "Open Modal Picker (Multi)" end end)
		end

		table.insert(_lay.cbs, function(mode)
			if unloaded or not sc.Parent then return end
			local isN = (mode == "new")
			newWrap.Visible = isN
			cols.Visible = not isN
		end)

		return page
	end

	----------------------------------------------------------------
	-- SETTINGS TAB — Complete Theme, Layout, Config & Controls
	----------------------------------------------------------------
	function Window:AddSettings(sOpts)
		sOpts = sOpts or {}
		local sName = sOpts.Name or "Settings"
		if Tabs[sName] then return Pages[sName] end
		local page = addTab(sName, sOpts.Icon or "settings")
		if Tabs[sName] and Tabs[sName].btn then
			Tabs[sName].btn.LayoutOrder = 9999
			task.defer(function() paintTabs(true) end)
		end
		local sc = page.Scroller

		local pad = sc:FindFirstChildOfClass("UIPadding")
		if pad then pad.PaddingTop = UDim.new(0, 10); pad.PaddingBottom = UDim.new(0, 14) end
		local lay = sc:FindFirstChildOfClass("UIListLayout")
		if lay then lay.Padding = UDim.new(0, 10) end

		local headBox = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Parent = sc})
		T{p = headBox, t = sOpts.Title or "Settings", f = sans(W_.Bold), s = 18.5, c = "text", sz = UDim2.new(1, 0, 0, 22)}
		T{p = headBox, t = sOpts.Subtitle or "Themes, interface style & configuration", f = sans(W_.Regular), s = 11.2, c = "mute", pos = UDim2.fromOffset(0, 22), sz = UDim2.new(1, 0, 0, 14)}
		do
			local hdrLang = new("Frame", {
				Size = UDim2.fromOffset(92, 26), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
				BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.60, BorderSizePixel = 0, Parent = headBox,
			}, {round(8), stroke("line", 1, C.lineTr)})
			local hEN = new("TextButton", {Size = UDim2.new(0.5, -2, 1, -4), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = (lang == "en") and 0.86 or 1, Text = "EN", FontFace = sans(W_.SemiBold), TextSize = 10, Tx = (lang == "en") and "text" or "sub", AutoButtonColor = false, BorderSizePixel = 0, Parent = hdrLang}, {round(6)})
			local hTH = new("TextButton", {Size = UDim2.new(0.5, -2, 1, -4), Position = UDim2.new(0.5, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = (lang == "th") and 0.86 or 1, Text = "ไทย", FontFace = sans(W_.SemiBold), TextSize = 10, Tx = (lang == "th") and "text" or "sub", AutoButtonColor = false, BorderSizePixel = 0, Parent = hdrLang}, {round(6)})
			table.insert(langCallbacks, function()
				local isTH = (lang == "th")
				tween(hEN, 0.14, {BackgroundTransparency = isTH and 1 or 0.86, TextColor3 = isTH and C.sub or C.text})
				tween(hTH, 0.14, {BackgroundTransparency = isTH and 0.86 or 1, TextColor3 = isTH and C.text or C.sub})
			end)
			hEN.MouseButton1Click:Connect(function() setLanguage("en") end)
			hTH.MouseButton1Click:Connect(function() setLanguage("th") end)
		end

		local cols = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = sc}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 16), VerticalAlignment = Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local leftCol = new("Frame", {LayoutOrder = 1, Size = UDim2.new(0.5, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = cols}, {
			new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local rightCol = new("Frame", {LayoutOrder = 2, Size = UDim2.new(0.5, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = cols}, {
			new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}),
		})

		local function makeSecS(parent, order, icName, title)
			local sec = new("Frame", {LayoutOrder = order, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Bg = "sec", Tr = "secTr", BorderSizePixel = 0, Parent = parent}, {
				round(L.R_CARD), stroke("line", 1, C.lineTr),
				new("UIPadding", {PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14), PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 11)}),
				new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}),
			})
			local head = new("TextButton", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = sec})
			local divLine = new("Frame", {Size = UDim2.new(1, 0, 0, 1), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.96, BorderSizePixel = 0, Parent = head})
			icon(head, icName, 13, "accent", UDim2.new(0, 0, 0.5, -2), Vector2.new(0, 0.5))
			T{p = head, t = title, f = sans(W_.SemiBold), s = 12, c = "text", pos = UDim2.fromOffset(20, -2), sz = UDim2.new(1, -50, 1, 0)}
			local chevBtn = new("Frame", {Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, -2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.96, BorderSizePixel = 0, Parent = head}, {round("full"), stroke(Color3.new(1, 1, 1), 1, 0.94)})
			local chevIco = icon(chevBtn, "chevron-down", 11, "sub", UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
			local body = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = sec}, {
				new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}),
			})
			local collapsed = false
			local accTok = 0
			local savedH = 0
			body.ClipsDescendants = true
			head.MouseButton1Click:Connect(function()
				collapsed = not collapsed
				accTok += 1
				local tok = accTok
				tween(divLine, 0.16, {BackgroundTransparency = collapsed and 1 or 0.96})
				tweenE(chevIco, 0.24, {Rotation = collapsed and -90 or 0}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				if collapsed then
					local h = body.AbsoluteSize.Y
					if h > 4 then savedH = h end
					body.AutomaticSize = Enum.AutomaticSize.None
					body.Size = UDim2.new(1, 0, 0, savedH)
					tweenE(body, 0.20, {Size = UDim2.new(1, 0, 0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					task.delay(0.21, function()
						if accTok == tok and body.Parent then body.Visible = false end
					end)
				else
					body.AutomaticSize = Enum.AutomaticSize.None
					body.Size = UDim2.new(1, 0, 0, 0)
					body.Visible = true
					local targetH = (savedH > 4) and savedH or 120
					tweenE(body, 0.24, {Size = UDim2.new(1, 0, 0, targetH)}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					task.delay(0.25, function()
						if accTok == tok and body.Parent and not collapsed then
							body.Size = UDim2.new(1, 0, 0, 0)
							body.AutomaticSize = Enum.AutomaticSize.Y
						end
					end)
				end
			end)
			return body
		end

		local function mkToggleRow(parent, order, label, init, cb)
			local st = init and true or false
			local row = new("TextButton", {LayoutOrder = order, Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = parent})
			T{p = row, t = label, f = sans(W_.Medium), s = 11.4, c = "text", sz = UDim2.new(1, -50, 1, 0)}
			local tStr = stroke(st and C.accent or Color3.new(1, 1, 1), 1, st and 0.45 or 0.88)
			local track = new("Frame", {Size = UDim2.fromOffset(36, 19), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = st and C.accent or Color3.new(1, 1, 1), BackgroundTransparency = st and 0 or 0.91, BorderSizePixel = 0, Parent = row}, {round("full"), tStr})
			local knob = new("Frame", {Size = UDim2.fromOffset(13, 13), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, st and 20 or 3, 0.5, 0), BackgroundColor3 = st and C.accentFg or rgb(230, 234, 240), BorderSizePixel = 0, Parent = track}, {round("full")})
			local function applyVisual(v)
				st = v and true or false
				tween(track, 0.16, {BackgroundColor3 = st and C.accent or Color3.new(1, 1, 1), BackgroundTransparency = st and 0 or 0.91})
				tStr.Color = st and C.accent or Color3.new(1, 1, 1)
				tStr.Transparency = st and 0.45 or 0.88
				tweenE(knob, 0.22, {Position = UDim2.new(0, st and 20 or 3, 0.5, 0), BackgroundColor3 = st and C.accentFg or rgb(230, 234, 240)}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			end
			themed(function() applyVisual(st) end)
			row.MouseButton1Click:Connect(function()
				applyVisual(not st)
				if cb then pcall(cb, st) end
			end)
			return applyVisual
		end

		-- LEFT 1: 4 Animated Theme Cards (2x2 Grid)
		local thBody = makeSecS(leftCol, 1, "palette", "Themes")
		local thGrid = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 86), BackgroundTransparency = 1, Parent = thBody}, {
			new("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2)}),
			new("UIGridLayout", {CellSize = UDim2.new(0.333, -6, 0, 36), CellPadding = UDim2.fromOffset(7, 7), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local themeDefs = {
			{name = "Classic", dot = rgb(229, 231, 235)},
			{name = "Halloween", dot = rgb(251, 146, 60)},
			{name = "Christmas", dot = rgb(243, 210, 122)},
			{name = "Hacker", dot = rgb(34, 197, 94)},
			{name = "Xianxia", dot = rgb(232, 198, 117)},
		}
		local thBtns = {}
		local function paintThemeCards(instant)
			local cur = ThemeName or activeThemeName
			for tn, rec in pairs(thBtns) do
				local on = (cur == tn)
				local bgTr = on and 0.86 or C.rowTr
				local stCol = on and rec.dot or C.line
				local stTr = on and 0.35 or C.lineTr
				if instant then
					rec.b.BackgroundTransparency = bgTr
					rec.st.Color = stCol
					rec.st.Transparency = stTr
				else
					tween(rec.b, 0.18, {BackgroundTransparency = bgTr})
					tween(rec.st, 0.18, {Color = stCol, Transparency = stTr})
				end
			end
		end
		for i, td in ipairs(themeDefs) do
			local b = new("TextButton", {LayoutOrder = i, Bg = "row", Tr = "rowTr", Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = thGrid}, {round(8)})
			-- Raw UIStroke so global themed("line") never overwrites active theme border highlight!
			local st = new("UIStroke", {Color = C.line, Thickness = 1, Transparency = C.lineTr, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = b})
			new("Frame", {Size = UDim2.fromOffset(10, 10), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), BackgroundColor3 = td.dot, BorderSizePixel = 0, Parent = b}, {round("full")})
			T{p = b, t = td.name, f = sans(W_.SemiBold), s = 11.2, c = "text", pos = UDim2.fromOffset(27, 0), sz = UDim2.new(1, -32, 1, 0)}
			mkBounce(b)
			thBtns[td.name] = {b = b, st = st, dot = td.dot}
			b.MouseButton1Click:Connect(function()
				setTheme(td.name); State.theme = td.name; saveState()
				paintThemeCards(false)
				notify{Title = "Theme Applied", Content = "Switched to " .. td.name .. " theme", Type = "success", Duration = 2.2}
			end)
		end
		-- Keep theme cards synced whenever theme changes from State, cfgLoad, or Window:SetTheme
		themed(function(instant) paintThemeCards(instant) end)

		-- LEFT 2: Interface & Layout
		local uiBody = makeSecS(leftCol, 2, "sliders-horizontal", "Interface")
		local lyRow = new("Frame", {LayoutOrder = 0, Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Parent = uiBody})
		T{p = lyRow, t = (lang == "th") and "รูปแบบ UI" or "UI Layout", f = sans(W_.Medium), s = 11.4, c = "text", sz = UDim2.new(0.45, 0, 1, 0)}
		local lySeg = new("Frame", {Size = UDim2.fromOffset(118, 24), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.65, BorderSizePixel = 0, Parent = lyRow}, {round(7), stroke("line", 1, C.lineTr)})
		local isNewInit = (_lay.mode == "new")
		local bLyNew = new("TextButton", {Size = UDim2.new(0.5, -2, 1, -4), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = isNewInit and 0.88 or 1, Text = (lang == "th") and "ใหม่" or "New", FontFace = sans(W_.SemiBold), TextSize = 10, Tx = isNewInit and "text" or "sub", AutoButtonColor = false, BorderSizePixel = 0, Parent = lySeg}, {round(5)})
		local bLyOld = new("TextButton", {Size = UDim2.new(0.5, -2, 1, -4), Position = UDim2.new(0.5, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = isNewInit and 1 or 0.88, Text = (lang == "th") and "เก่า" or "Old", FontFace = sans(W_.SemiBold), TextSize = 10, Tx = isNewInit and "sub" or "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = lySeg}, {round(5)})
		bLyNew.MouseButton1Click:Connect(function()
			_lay.apply("new")
			tween(bLyNew, 0.14, {BackgroundTransparency = 0.88, TextColor3 = C.text})
			tween(bLyOld, 0.14, {BackgroundTransparency = 1, TextColor3 = C.sub})
		end)
		bLyOld.MouseButton1Click:Connect(function()
			_lay.apply("old")
			tween(bLyOld, 0.14, {BackgroundTransparency = 0.88, TextColor3 = C.text})
			tween(bLyNew, 0.14, {BackgroundTransparency = 1, TextColor3 = C.sub})
		end)
		local stRow = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Parent = uiBody})
		T{p = stRow, t = "Top Style", f = sans(W_.Medium), s = 11.4, c = "text", sz = UDim2.new(0.45, 0, 1, 0)}
		local stSeg = new("Frame", {Size = UDim2.fromOffset(118, 24), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.65, BorderSizePixel = 0, Parent = stRow}, {round(7), stroke("line", 1, C.lineTr)})
		local isStudioInit = (uiStyle == "Studio")
		local bStudio = new("TextButton", {Size = UDim2.new(0.5, -2, 1, -4), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = isStudioInit and 0.88 or 1, Text = "Studio", FontFace = sans(W_.SemiBold), TextSize = 10, Tx = isStudioInit and "text" or "sub", AutoButtonColor = false, BorderSizePixel = 0, Parent = stSeg}, {round(5)})
		local bIcons = new("TextButton", {Size = UDim2.new(0.5, -2, 1, -4), Position = UDim2.new(0.5, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = isStudioInit and 1 or 0.88, Text = "Icons", FontFace = sans(W_.SemiBold), TextSize = 10, Tx = isStudioInit and "sub" or "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = stSeg}, {round(5)})
		bStudio.MouseButton1Click:Connect(function() applyStyle("Studio"); State.uiStyle = "Studio"; saveState(); tween(bStudio, 0.14, {BackgroundTransparency = 0.88, TextColor3 = C.text}); tween(bIcons, 0.14, {BackgroundTransparency = 1, TextColor3 = C.sub}); layoutTabs() end)
		bIcons.MouseButton1Click:Connect(function() applyStyle("Icons"); State.uiStyle = "Icons"; saveState(); tween(bIcons, 0.14, {BackgroundTransparency = 0.88, TextColor3 = C.text}); tween(bStudio, 0.14, {BackgroundTransparency = 1, TextColor3 = C.sub}); layoutTabs() end)

		mkToggleRow(uiBody, 2, "Show Tab Names", showTabNames, function(v)
			showTabNames = v; State.showTabNames = v; saveState(); layoutTabs()
		end)
		mkToggleRow(uiBody, 3, "Ambient Effects", ambientOn, function(v)
			ambientOn = v; State.ambientOn = v; saveState(); rebuildAmbient(ThemeName)
		end)
		local tsRow = new("Frame", {LayoutOrder = 4, Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Parent = uiBody})
		T{p = tsRow, t = "Text Size", f = sans(W_.Medium), s = 11.4, c = "text", sz = UDim2.new(0.45, 0, 1, 0)}
		local tsSeg = new("Frame", {Size = UDim2.fromOffset(118, 24), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.65, BorderSizePixel = 0, Parent = tsRow}, {round(7), stroke("line", 1, C.lineTr)})
		local tsMinus = new("TextButton", {Size = UDim2.new(0, 30, 1, -4), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.94, Text = "A-", FontFace = sans(W_.SemiBold), TextSize = 10, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = tsSeg}, {round(5)})
		local tsVal = new("TextLabel", {Size = UDim2.new(1, -64, 1, 0), Position = UDim2.fromOffset(32, 0), BackgroundTransparency = 1, Text = tostring(math.round(textScale * 100)) .. "%", FontFace = sans(W_.SemiBold), TextSize = 10, Tx = "text", Parent = tsSeg})
		local tsPlus = new("TextButton", {Size = UDim2.new(0, 30, 1, -4), Position = UDim2.new(1, -32, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.94, Text = "A+", FontFace = sans(W_.SemiBold), TextSize = 10, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = tsSeg}, {round(5)})
		baseTextSizes[tsMinus] = 10; pcall(function() tsMinus:SetAttribute("_zBaseTS", 10) end)
		baseTextSizes[tsVal] = 10; pcall(function() tsVal:SetAttribute("_zBaseTS", 10) end)
		baseTextSizes[tsPlus] = 10; pcall(function() tsPlus:SetAttribute("_zBaseTS", 10) end)
		table.insert(textScaleLabels, function(pct) if tsVal.Parent then tsVal.Text = pct end end)
		mkBounce(tsMinus); mkBounce(tsPlus)
		tsMinus.MouseButton1Click:Connect(function() setTextScale(textScale - 0.05) end)
		tsPlus.MouseButton1Click:Connect(function() setTextScale(textScale + 0.05) end)
		local lgRow = new("Frame", {LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Parent = uiBody})
		T{p = lgRow, t = "Language", f = sans(W_.Medium), s = 11.4, c = "text", sz = UDim2.new(0.45, 0, 1, 0)}
		local lgSeg = new("Frame", {Size = UDim2.fromOffset(118, 24), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.65, BorderSizePixel = 0, Parent = lgRow}, {round(7), stroke("line", 1, C.lineTr)})
		local bEN = new("TextButton", {Size = UDim2.new(0.5, -2, 1, -4), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = (lang == "en") and 0.88 or 1, Text = "EN", FontFace = sans(W_.SemiBold), TextSize = 10, Tx = (lang == "en") and "text" or "sub", AutoButtonColor = false, BorderSizePixel = 0, Parent = lgSeg}, {round(5)})
		local bTH = new("TextButton", {Size = UDim2.new(0.5, -2, 1, -4), Position = UDim2.new(0.5, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = (lang == "th") and 0.88 or 1, Text = "ไทย", FontFace = sans(W_.SemiBold), TextSize = 10, Tx = (lang == "th") and "text" or "sub", AutoButtonColor = false, BorderSizePixel = 0, Parent = lgSeg}, {round(5)})
		local function paintLangBtns()
			local isTH = (lang == "th")
			tween(bEN, 0.14, {BackgroundTransparency = isTH and 1 or 0.88, TextColor3 = isTH and C.sub or C.text})
			tween(bTH, 0.14, {BackgroundTransparency = isTH and 0.88 or 1, TextColor3 = isTH and C.text or C.sub})
		end
		table.insert(langCallbacks, paintLangBtns)
		bEN.MouseButton1Click:Connect(function() setLanguage("en") end)
		bTH.MouseButton1Click:Connect(function() setLanguage("th") end)
		local setAutoHideVisual = mkToggleRow(uiBody, 6, (lang == "th") and "ซ่อนอัตโนมัติ (ปุ่มเหลือง)" or "Auto Hide (Yellow Button)", autoHideOnRun, function(v)
			autoHideOnRun = v and true or false
			State.autoHideOnRun = autoHideOnRun
			saveState()
			notify{
				Title = (lang == "th") and "ซ่อนอัตโนมัติ (ปุ่มเหลือง)" or "Auto Hide (Yellow Button)",
				Content = autoHideOnRun
					and ((lang == "th") and "เปิดแล้ว: รอบถัดไปจะกดปุ่มเหลืองซ่อนเป็น Pill อัตโนมัติ" or "Enabled: auto-minimizes to top pill on run")
					or ((lang == "th") and "ปิดแล้ว: เปิดหน้าต่างค้างไว้ตามปกติ" or "Disabled: keeps window open on run"),
				Type = "info",
				Duration = 2.4,
			}
		end)
		table.insert(autoHideSyncFns, setAutoHideVisual)
		do
			local wsRow = new("Frame", {LayoutOrder = 7, Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Parent = uiBody})
			local wsLbl = T{p = wsRow, t = (lang == "th") and "ขนาดหน้าต่าง UI" or "Window Size", f = sans(W_.Medium), s = 11.4, c = "text", sz = UDim2.new(0.46, 0, 1, 0)}
			local wsRight = new("Frame", {Size = UDim2.fromOffset(132, 24), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), BackgroundTransparency = 1, Parent = wsRow}, {
				new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center}),
			})
			local wsPct = new("TextLabel", {LayoutOrder = 1, Size = UDim2.fromOffset(42, 24), BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.65, Text = tostring(math.round(Scale.Scale * 100)) .. "%", FontFace = mono(W_.SemiBold), TextSize = 9.8, Tx = "sub", Parent = wsRight}, {round(6), stroke("line", 1, C.lineTr)})
			local wsResetB = new("TextButton", {LayoutOrder = 2, Size = UDim2.fromOffset(82, 24), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.90, Text = (lang == "th") and "คืนขนาด UI" or "Reset Size", FontFace = sans(W_.SemiBold), TextSize = 9.8, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = wsRight}, {round(6), stroke("line", 1, C.lineTr)})
			mkBounce(wsResetB)
			table.insert(uiScaleSyncFns, function(pct) if wsPct.Parent then wsPct.Text = pct end end)
			table.insert(langCallbacks, function()
				if wsLbl.Parent then wsLbl.Text = (lang == "th") and "ขนาดหน้าต่าง UI" or "Window Size" end
				if wsResetB.Parent then wsResetB.Text = (lang == "th") and "คืนขนาด UI" or "Reset Size" end
			end)
			wsResetB.MouseButton1Click:Connect(function()
				manualScaled = false
				State.uiScaleV2 = nil
				local target = CFG.AutoScale and autoScale() or CFG.Scale
				tweenE(Scale, 0.22, {Scale = target}, Enum.EasingStyle.Quint)
				saveState()
				task.defer(notifyUiScaleLabels)
				notify{
					Title = (lang == "th") and "คืนขนาด UI แล้ว" or "UI Size Reset",
					Content = ((lang == "th") and "ปรับเป็นขนาดอัตโนมัติ: " or "Reset to auto scale: ") .. tostring(math.round(target * 100)) .. "%",
					Type = "success",
					Duration = 2.0,
				}
			end)
		end

		-- RIGHT 1: Config Manager (Website-style Card List + Inline Create Drawer for "new", Classic for "old")
		local cfgBody = makeSecS(rightCol, 1, "book-open", "Configuration")
		local newCfgWrap = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = (_lay.mode == "new"), Parent = cfgBody}, {
			new("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local oldCfgWrap = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = (_lay.mode == "old"), Parent = cfgBody}, {
			new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		table.insert(_lay.cbs, function(mode)
			if unloaded or not cfgBody.Parent then return end
			local isN = (mode == "new")
			newCfgWrap.Visible = isN
			oldCfgWrap.Visible = not isN
		end)

		do
			local function cleanCfgName(raw)
				local s = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
				s = s:gsub("[%c\\/:*?\"<>|]+", "_")
				return s
			end
			local function readCfgTheme(nm)
				if not fsOK then return ThemeName end
				local p = cfgPath(nm)
				if not isfile(p) then
					local flat = "ZenithLite_" .. SAFE_NAME .. "_" .. nm .. ".json"
					if isfile(flat) then p = flat else return ThemeName end
				end
				local ok, data = pcall(function() return HttpService:JSONDecode(readfile(p)) end)
				if ok and type(data) == "table" and type(data.theme) == "string" and THEMES[data.theme] then
					return data.theme
				end
				return ThemeName
			end
			local function collectProfiles()
				local seen, out = {}, {}
				local function addP(nm)
					nm = cleanCfgName(nm)
					if nm ~= "" and not seen[nm] then seen[nm] = true; table.insert(out, nm) end
				end
				if type(listConfigs) == "function" then
					local ok, list = pcall(listConfigs)
					if ok and type(list) == "table" then for _, nm in ipairs(list) do addP(nm) end end
				end
				if fsOK and type(State.knownConfigs) == "table" then
					for nm, _ in pairs(State.knownConfigs) do
						local cn = cleanCfgName(nm)
						local flatPath = "ZenithLite_" .. SAFE_NAME .. "_" .. cn .. ".json"
						if isfile(cfgPath(cn)) or isfile(flatPath) then addP(cn) end
					end
				end
				if State.autoloadFile and State.autoloadFile ~= "" and fsOK then
					local cn = cleanCfgName(State.autoloadFile)
					local flatPath = "ZenithLite_" .. SAFE_NAME .. "_" .. cn .. ".json"
					if isfile(cfgPath(cn)) or isfile(flatPath) then addP(cn) end
				end
				table.sort(out)
				return out
			end

			local nProfiles = collectProfiles()
			local nActive = (State.autoloadFile and State.autoloadFile ~= "" and fsOK and (isfile(cfgPath(State.autoloadFile)) or isfile("ZenithLite_" .. SAFE_NAME .. "_" .. cleanCfgName(State.autoloadFile) .. ".json"))) and cleanCfgName(State.autoloadFile) or nProfiles[1]
			local nThemePick = ThemeName
			local nConfirmDel = false
			local nDrawerOpen = false
			local nImportOpen = false

			local THEME_DOTS = {
				Classic = rgb(229, 231, 235),
				Halloween = rgb(251, 146, 60),
				Christmas = rgb(245, 200, 92),
				Hacker = rgb(34, 197, 94),
				Xianxia = rgb(214, 174, 88),
			}
			local THEME_ORDER = {"Classic", "Halloween", "Christmas", "Hacker", "Xianxia"}

			-- Top Row: label + accent "+ สร้างไฟล์" button
			local topRow = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Parent = newCfgWrap})
			local savedLbl = T{p = topRow, t = (lang == "th") and "เลือกไฟล์โปรไฟล์" or "Saved profiles", f = sans(W_.Medium), s = 10.6, c = "sub", sz = UDim2.new(1, -94, 1, 0)}
			local togCreateB = new("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(82, 24),
				BackgroundColor3 = C.accent, Text = (lang == "th") and "+ สร้างไฟล์" or "+ Create",
				FontFace = sans(W_.Bold), TextSize = 9.8, TextColor3 = C.accentFg,
				AutoButtonColor = false, BorderSizePixel = 0, Parent = topRow,
			}, {round(7)})
			themed(function() togCreateB.BackgroundColor3 = C.accent; togCreateB.TextColor3 = C.accentFg end)
			mkBounce(togCreateB)

			-- Collapsible Inline Create Drawer
			local drawer = new("Frame", {
				LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.62,
				BorderSizePixel = 0, Visible = false, Parent = newCfgWrap,
			}, {
				round(9), stroke("line", 1, C.lineTr),
				new("UIPadding", {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)}),
				new("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}),
			})
			local dName = new("TextBox", {
				LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 28),
				BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.94,
				Text = "", PlaceholderText = (lang == "th") and "ตั้งชื่อไฟล์ใหม่..." or "Config name...",
				ClearTextOnFocus = false, FontFace = sans(W_.Medium), TextSize = 10.6, Tx = "text",
				TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, Parent = drawer,
			}, {round(7), stroke("line", 1, C.lineTr), new("UIPadding", {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)})})
			paint(dName, "PlaceholderColor3", "mute")

			local chipWrap = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 54), BackgroundTransparency = 1, Parent = drawer}, {
				new("UIGridLayout", {CellSize = UDim2.new(0.333, -4, 0, 24), CellPadding = UDim2.fromOffset(5, 5), SortOrder = Enum.SortOrder.LayoutOrder}),
			})
			local chipRefs = {}
			local function paintChips()
				for tName, ref in pairs(chipRefs) do
					local on = (tName == nThemePick)
					ref.btn.BackgroundTransparency = on and 0.84 or 0.95
					ref.st.Color = on and (THEME_DOTS[tName] or C.accent) or C.line
					ref.st.Transparency = on and 0.25 or C.lineTr
				end
			end
			for i, tName in ipairs(THEME_ORDER) do
				local cb = new("TextButton", {
					LayoutOrder = i, BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.95,
					Text = "", AutoButtonColor = false, BorderSizePixel = 0, ClipsDescendants = true, Parent = chipWrap,
				}, {round("full")})
				local cst = new("UIStroke", {Color = C.line, Thickness = 1, Transparency = C.lineTr, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = cb})
				new("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = THEME_DOTS[tName] or C.accent, BorderSizePixel = 0, Parent = cb}, {round("full")})
				local cl = T{p = cb, t = tName, f = sans(W_.Medium), s = 9.2, c = "text", pos = UDim2.fromOffset(19, 0), sz = UDim2.new(1, -24, 1, 0)}
				cl.TextTruncate = Enum.TextTruncate.AtEnd
				chipRefs[tName] = {btn = cb, st = cst}
				cb.MouseButton1Click:Connect(function() nThemePick = tName; paintChips() end)
			end
			paintChips()

			local dAct = new("Frame", {LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 27), BackgroundTransparency = 1, Parent = drawer}, {
				new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6)}),
			})
			local dCreateB = new("TextButton", {Size = UDim2.new(0.5, -3, 1, 0), BackgroundColor3 = C.accent, Text = (lang == "th") and "สร้างเลย" or "Create", FontFace = sans(W_.Bold), TextSize = 10.2, TextColor3 = C.accentFg, AutoButtonColor = false, BorderSizePixel = 0, Parent = dAct}, {round(7)})
			local dCancelB = new("TextButton", {Size = UDim2.new(0.5, -3, 1, 0), BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.94, Text = (lang == "th") and "ยกเลิก" or "Cancel", FontFace = sans(W_.Medium), TextSize = 10.2, Tx = "sub", AutoButtonColor = false, BorderSizePixel = 0, Parent = dAct}, {round(7), stroke("line", 1, C.lineTr)})
			themed(function() dCreateB.BackgroundColor3 = C.accent; dCreateB.TextColor3 = C.accentFg end)
			mkBounce(dCreateB); mkBounce(dCancelB)

			-- Card List
			local nList = new("ScrollingFrame", {
				LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 128),
				BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.72,
				BorderSizePixel = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.new(1, 1, 1), ScrollBarImageTransparency = 0.80,
				Parent = newCfgWrap,
			}, {
				round(9), stroke("line", 1, C.lineTr),
				new("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)}),
				new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}),
			})

			-- 3-button Action Row: Load | Save | Delete
			local actRow = new("Frame", {LayoutOrder = 4, Size = UDim2.new(1, 0, 0, 29), BackgroundTransparency = 1, Parent = newCfgWrap}, {
				new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6)}),
			})
			local nLoadB = new("TextButton", {Size = UDim2.new(0.333, -4, 1, 0), BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.92, Text = (lang == "th") and "โหลด" or "Load", FontFace = sans(W_.SemiBold), TextSize = 10.4, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = actRow}, {round(7), stroke("line", 1, C.lineTr)})
			local nSaveB = new("TextButton", {Size = UDim2.new(0.333, -4, 1, 0), BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.92, Text = (lang == "th") and "บันทึก" or "Save", FontFace = sans(W_.SemiBold), TextSize = 10.4, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = actRow}, {round(7), stroke("line", 1, C.lineTr)})
			local nDelB = new("TextButton", {Size = UDim2.new(0.334, -4, 1, 0), BackgroundColor3 = rgb(248, 113, 113), BackgroundTransparency = 0.90, Text = (lang == "th") and "ลบ" or "Delete", FontFace = sans(W_.SemiBold), TextSize = 10.4, TextColor3 = rgb(248, 113, 113), AutoButtonColor = false, BorderSizePixel = 0, Parent = actRow}, {round(7), stroke(rgb(248, 113, 113), 1, 0.68)})
			mkBounce(nLoadB); mkBounce(nSaveB); mkBounce(nDelB)

			-- Auto-load toggle row
			local alRow = new("TextButton", {LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = newCfgWrap})
			local alLbl = T{p = alRow, t = (lang == "th") and "โหลดอัตโนมัติ" or "Auto-load selected", f = sans(W_.Medium), s = 10.8, c = "text", sz = UDim2.new(1, -46, 1, 0)}
			local alOn = (State.autoload == true)
			local alPill = new("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(36, 19), BackgroundColor3 = alOn and C.accent or rgb(255, 255, 255), BackgroundTransparency = alOn and 0 or 0.90, BorderSizePixel = 0, Parent = alRow}, {round("full"), stroke("line", 1, alOn and 0.65 or C.lineTr)})
			local alKnob = new("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = alOn and UDim2.new(0, 19, 0.5, 0) or UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(15, 15), BackgroundColor3 = alOn and C.accentFg or C.text, BorderSizePixel = 0, Parent = alPill}, {round("full")})
			local function paintAL()
				local bg = alOn and C.accent or rgb(255, 255, 255)
				tween(alPill, 0.14, {BackgroundColor3 = bg, BackgroundTransparency = alOn and 0 or 0.90})
				tween(alKnob, 0.14, {Position = alOn and UDim2.new(0, 19, 0.5, 0) or UDim2.new(0, 2, 0.5, 0), BackgroundColor3 = alOn and C.accentFg or C.text})
			end
			themed(function() paintAL() end)

			-- Export / Import ZUI1 code buttons
			local codeRow = new("Frame", {LayoutOrder = 6, Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Parent = newCfgWrap}, {
				new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 6)}),
			})
			local nExpB = new("TextButton", {LayoutOrder = 1, Size = UDim2.fromOffset(82, 24), BackgroundTransparency = 1, Text = (lang == "th") and "คัดลอกโค้ด" or "Copy Code", FontFace = sans(W_.Medium), TextSize = 9.8, Tx = "sub", AutoButtonColor = false, BorderSizePixel = 0, Parent = codeRow}, {round(6), stroke("line", 1, C.lineTr)})
			local nImpB = new("TextButton", {LayoutOrder = 2, Size = UDim2.fromOffset(82, 24), BackgroundTransparency = 1, Text = (lang == "th") and "นำเข้าโค้ด" or "Import Code", FontFace = sans(W_.Medium), TextSize = 9.8, Tx = "sub", AutoButtonColor = false, BorderSizePixel = 0, Parent = codeRow}, {round(6), stroke("line", 1, C.lineTr)})

			-- Inline Import Code Drawer
			local impBox = new("Frame", {
				LayoutOrder = 7, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.62,
				BorderSizePixel = 0, Visible = false, Parent = newCfgWrap,
			}, {
				round(9), stroke("line", 1, C.lineTr),
				new("UIPadding", {PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7), PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7)}),
				new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}),
			})
			local impIn = new("TextBox", {
				LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 28),
				BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.94,
				Text = "", PlaceholderText = "ZUI1:...", ClearTextOnFocus = false,
				FontFace = mono(W_.Medium), TextSize = 9.6, Tx = "text",
				TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, Parent = impBox,
			}, {round(7), stroke("line", 1, C.lineTr), new("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8)})})
			paint(impIn, "PlaceholderColor3", "mute")
			local impAct = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Parent = impBox}, {
				new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6)}),
			})
			local impGo = new("TextButton", {Size = UDim2.new(0.5, -3, 1, 0), BackgroundColor3 = C.accent, Text = (lang == "th") and "นำเข้า" or "Import", FontFace = sans(W_.Bold), TextSize = 10, TextColor3 = C.accentFg, AutoButtonColor = false, BorderSizePixel = 0, Parent = impAct}, {round(6)})
			local impCan = new("TextButton", {Size = UDim2.new(0.5, -3, 1, 0), BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.94, Text = (lang == "th") and "ปิด" or "Close", FontFace = sans(W_.Medium), TextSize = 10, Tx = "sub", AutoButtonColor = false, BorderSizePixel = 0, Parent = impAct}, {round(6), stroke("line", 1, C.lineTr)})
			themed(function() impGo.BackgroundColor3 = C.accent; impGo.TextColor3 = C.accentFg end)

			local function renderNewCfg()
				nProfiles = collectProfiles()
				local exists = false
				for _, nm in ipairs(nProfiles) do if nm == nActive then exists = true; break end end
				if not exists then nActive = nProfiles[1] end

				savedLbl.Text = (lang == "th") and "เลือกไฟล์โปรไฟล์" or "Saved profiles"
				togCreateB.Text = (lang == "th") and "+ สร้างไฟล์" or "+ Create"
				dName.PlaceholderText = (lang == "th") and "ตั้งชื่อไฟล์ใหม่..." or "Config name..."
				dCreateB.Text = (lang == "th") and "สร้างเลย" or "Create"
				dCancelB.Text = (lang == "th") and "ยกเลิก" or "Cancel"
				nLoadB.Text = (lang == "th") and "โหลด" or "Load"
				nSaveB.Text = (lang == "th") and "บันทึก" or "Save"
				nDelB.Text = nConfirmDel and ((lang == "th") and "ยืนยัน?" or "Confirm?") or ((lang == "th") and "ลบ" or "Delete")
				alLbl.Text = (lang == "th") and "โหลดอัตโนมัติ" or "Auto-load selected"
				nExpB.Text = (lang == "th") and "คัดลอกโค้ด" or "Copy Code"
				nImpB.Text = (lang == "th") and "นำเข้าโค้ด" or "Import Code"
				impGo.Text = (lang == "th") and "นำเข้า" or "Import"
				impCan.Text = (lang == "th") and "ปิด" or "Close"

				for _, ch in ipairs(nList:GetChildren()) do
					if ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end
				end
				if #nProfiles == 0 then
					T{
						p = nList,
						t = (lang == "th") and "ยังไม่มีไฟล์ — กด \"+ สร้างไฟล์\" ด้านบน" or "No profiles — tap \"+ Create\" above",
						f = sans(W_.Regular), s = 10, c = "mute", xa = Enum.TextXAlignment.Center,
						sz = UDim2.new(1, 0, 0, 112),
					}
					return
				end
				for idx, nm in ipairs(nProfiles) do
					local isSel = (nm == nActive)
					local pTheme = readCfgTheme(nm)
					local dotCol = THEME_DOTS[pTheme] or C.accent
					local card = new("TextButton", {
						LayoutOrder = idx, Size = UDim2.new(1, 0, 0, 42),
						BackgroundColor3 = isSel and C.accent or rgb(255, 255, 255),
						BackgroundTransparency = isSel and 0.89 or 0.96,
						Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = nList,
					}, {round(8), stroke(isSel and C.accent or C.line, 1, isSel and 0.42 or C.lineTr)})

					new("Frame", {
						Size = UDim2.fromOffset(8, 8), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 11, 0.5, 0),
						BackgroundColor3 = dotCol, BorderSizePixel = 0, Parent = card,
					}, {round("full")})

					local nmLbl = T{p = card, t = nm, f = sans(isSel and W_.Bold or W_.SemiBold), s = 11, c = "text", pos = UDim2.fromOffset(27, 6), sz = UDim2.new(1, -56, 0, 16)}
					nmLbl.TextTruncate = Enum.TextTruncate.AtEnd
					local subTxt = ((lang == "th") and ("ธีม " .. pTheme) or ("Theme " .. pTheme)) .. ((isSel and alOn) and " · Auto-Load" or "")
					local subLbl = T{p = card, t = subTxt, f = sans(W_.Regular), s = 9.2, c = "mute", pos = UDim2.fromOffset(27, 22), sz = UDim2.new(1, -56, 0, 14)}
					subLbl.TextTruncate = Enum.TextTruncate.AtEnd

					if isSel then
						local ck = new("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -9, 0.5, 0), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = C.ok, BackgroundTransparency = 0.14, BorderSizePixel = 0, Parent = card}, {round("full")})
						icon(ck, "check", 10, rgb(6, 22, 12), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
					end

					card.MouseButton1Click:Connect(function()
						nActive = nm
						nConfirmDel = false
						if alOn then State.autoloadFile = nm; saveState() end
						renderNewCfg()
					end)
				end
			end

			togCreateB.MouseButton1Click:Connect(function()
				nThemePick = ThemeName; paintChips()
				nDrawerOpen = not nDrawerOpen
				drawer.Visible = nDrawerOpen
			end)
			dCancelB.MouseButton1Click:Connect(function()
				nDrawerOpen = false; drawer.Visible = false; dName.Text = ""
			end)
			dCreateB.MouseButton1Click:Connect(function()
				local nm = cleanCfgName(dName.Text)
				if nm == "" then
					local listNow = collectProfiles()
					local used = {}
					for _, x in ipairs(listNow) do used[x] = true end
					local k = #listNow + 1
					while used["Profile_" .. tostring(k)] do k += 1 end
					nm = "Profile_" .. tostring(k)
				end
				local prevTheme = ThemeName
				if nThemePick ~= ThemeName and THEMES[nThemePick] then setTheme(nThemePick) end
				local ok, err = cfgSave(nm, "")
				if not ok and prevTheme ~= ThemeName then setTheme(prevTheme) end
				if ok then
					nActive = nm; dName.Text = ""; nDrawerOpen = false; drawer.Visible = false; nConfirmDel = false
					if alOn then State.autoload = true; State.autoloadFile = nm; saveState() end
					renderNewCfg()
				end
				notify{Title = ok and ((lang == "th") and "สร้างไฟล์สำเร็จ" or "Created") or "Error", Content = ok and (nm .. " (" .. nThemePick .. ")") or tostring(err or "No file API"), Type = ok and "success" or "warning", Duration = 2.2}
			end)
			nLoadB.MouseButton1Click:Connect(function()
				if not nActive then notify{Title = (lang == "th") and "ยังไม่ได้เลือกไฟล์" or "No File", Content = (lang == "th") and "คลิกเลือกโปรไฟล์จากรายการ" or "Select a profile first", Type = "warning", Duration = 2.0}; return end
				local ok = cfgLoad(nActive)
				if ok and alOn then State.autoloadFile = nActive; saveState() end
				renderNewCfg()
				notify{Title = ok and ((lang == "th") and "โหลดไฟล์แล้ว" or "Loaded") or "Error", Content = nActive, Type = ok and "success" or "warning", Duration = 2.0}
			end)
			nSaveB.MouseButton1Click:Connect(function()
				if not nActive then notify{Title = (lang == "th") and "ยังไม่ได้เลือกไฟล์" or "No File", Content = (lang == "th") and "สร้างหรือเลือกไฟล์ก่อน" or "Create or select a file first", Type = "warning", Duration = 2.0}; return end
				local ok, err = cfgSave(nActive, "")
				if ok then renderNewCfg() end
				notify{Title = ok and ((lang == "th") and "บันทึกเรียบร้อย" or "Saved") or "Error", Content = ok and nActive or tostring(err or "No file API"), Type = ok and "success" or "warning", Duration = 2.0}
			end)
			nDelB.MouseButton1Click:Connect(function()
				if not nActive then return end
				if not nConfirmDel then
					nConfirmDel = true; renderNewCfg()
					task.delay(3.0, function() if nConfirmDel then nConfirmDel = false; if newCfgWrap.Parent then renderNewCfg() end end end)
					return
				end
				local target = nActive; nConfirmDel = false
				local ok = cfgDelete(target)
				nActive = nil; renderNewCfg()
				notify{Title = ok and ((lang == "th") and "ลบแล้ว" or "Deleted") or "Error", Content = target, Type = ok and "info" or "warning", Duration = 2.0}
			end)
			alRow.MouseButton1Click:Connect(function()
				alOn = not alOn
				State.autoload = alOn
				State.autoloadFile = (alOn and nActive) or nil
				saveState(); paintAL(); renderNewCfg()
			end)
			nExpB.MouseButton1Click:Connect(function()
				local code = exportCode()
				if setclipboard then pcall(setclipboard, code) end
				notify{Title = (lang == "th") and "คัดลอกโค้ดแล้ว" or "Copied Code", Content = nActive or "ZUI1", Type = "success", Duration = 2.0}
			end)
			nImpB.MouseButton1Click:Connect(function()
				nImportOpen = not nImportOpen; impBox.Visible = nImportOpen
			end)
			impCan.MouseButton1Click:Connect(function()
				nImportOpen = false; impBox.Visible = false; impIn.Text = ""
			end)
			impGo.MouseButton1Click:Connect(function()
				local raw = impIn.Text:gsub("^%s+", ""):gsub("%s+$", "")
				local ok, res = importCode(raw)
				if ok then
					nImportOpen = false; impBox.Visible = false; impIn.Text = ""
					renderNewCfg()
					notify{Title = (lang == "th") and "นำเข้าโค้ดแล้ว" or "Imported", Content = tostring(res) .. " flags", Type = "success", Duration = 2.2}
				else
					notify{Title = (lang == "th") and "โค้ดไม่ถูกต้อง" or "Invalid Code", Content = tostring(res or "ZUI1:..."), Type = "warning", Duration = 2.2}
				end
			end)

			table.insert(langCallbacks, function() if newCfgWrap.Parent then renderNewCfg() end end)
			renderNewCfg()
		end

		-- Classic Config Manager (kept intact strictly for "old" layout mode)
		do
		local function cleanCfgName(raw)
			local s = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
			s = s:gsub("[%c\\/:*?\"<>|]+", "_")
			return s
		end
		local function collectProfiles()
			local seen, out = {}, {}
			local function addP(nm)
				nm = cleanCfgName(nm)
				if nm ~= "" and not seen[nm] then
					seen[nm] = true
					table.insert(out, nm)
				end
			end
			if type(listConfigs) == "function" then
				local ok, list = pcall(listConfigs)
				if ok and type(list) == "table" then
					for _, nm in ipairs(list) do addP(nm) end
				end
			end
			if fsOK and type(State.knownConfigs) == "table" then
				for nm, _ in pairs(State.knownConfigs) do
					local cn = cleanCfgName(nm)
					local flatPath = "ZenithLite_" .. SAFE_NAME .. "_" .. cn .. ".json"
					if isfile(cfgPath(cn)) or isfile(flatPath) then addP(cn) end
				end
			end
			if State.autoloadFile and State.autoloadFile ~= "" and fsOK then
				local cn = cleanCfgName(State.autoloadFile)
				local flatPath = "ZenithLite_" .. SAFE_NAME .. "_" .. cn .. ".json"
				if isfile(cfgPath(cn)) or isfile(flatPath) then addP(cn) end
			end
			table.sort(out)
			return out
		end
		local profiles = collectProfiles()
		local activeProfile = (State.autoloadFile and State.autoloadFile ~= "" and fsOK and (isfile(cfgPath(State.autoloadFile)) or isfile("ZenithLite_" .. SAFE_NAME .. "_" .. cleanCfgName(State.autoloadFile) .. ".json"))) and cleanCfgName(State.autoloadFile) or nil
		local confirmDelOne = false
		local confirmDelAll = false


		-- Row 1: Name input + separate Create button
		local createRow = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Parent = oldCfgWrap})
		local nameBox = new("TextBox", {
			Size = UDim2.new(1, -86, 1, 0), BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.58,
			Text = "", PlaceholderText = (lang == "th") and "ชื่อไฟล์..." or "File name...",
			ClearTextOnFocus = false, FontFace = sans(W_.Medium), TextSize = 10.6, Tx = "text",
			TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0, Parent = createRow,
		}, {round(7), stroke("line", 1, C.lineTr), new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)})})
		paint(nameBox, "PlaceholderColor3", "mute")
		local createB = new("TextButton", {
			Size = UDim2.fromOffset(80, 30), AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0),
			BackgroundColor3 = C.accent, Text = (lang == "th") and "+ สร้างไฟล์" or "+ Create",
			FontFace = sans(W_.Bold), TextSize = 10.4, TextColor3 = C.accentFg,
			AutoButtonColor = false, BorderSizePixel = 0, Parent = createRow,
		}, {round(7)})
		themed(function() createB.BackgroundColor3 = C.accent; createB.TextColor3 = C.accentFg end)
		mkBounce(createB)

		-- Row 2: Clickable File List (selected file automatically auto-loads!)
		local listFrame = new("ScrollingFrame", {
			LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 126),
			BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.72,
			BorderSizePixel = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.new(1, 1, 1), ScrollBarImageTransparency = 0.80,
			Parent = oldCfgWrap,
		}, {
			round(8), stroke("line", 1, C.lineTr),
			new("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)}),
			new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}),
		})

		-- Row 3: Separate Save button (full width, super clear)
		local saveB = new("TextButton", {
			LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 32),
			BackgroundColor3 = C.accent,
			Text = (lang == "th") and "บันทึก" or "Save", FontFace = sans(W_.Bold), TextSize = 11.2,
			TextColor3 = C.accentFg, AutoButtonColor = false, BorderSizePixel = 0, Parent = oldCfgWrap,
		}, {round(7)})
		themed(function() saveB.BackgroundColor3 = C.accent; saveB.TextColor3 = C.accentFg end)
		mkBounce(saveB)

		-- Row 4: Delete Selected & Delete All
		local delRow = new("Frame", {LayoutOrder = 4, Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Parent = oldCfgWrap}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 7)}),
		})
		local delOneB = new("TextButton", {
			Size = UDim2.new(0.5, -3.5, 1, 0), BackgroundColor3 = rgb(248, 113, 113), BackgroundTransparency = 0.90,
			Text = (lang == "th") and "ลบที่เลือก" or "Delete Selected", FontFace = sans(W_.SemiBold), TextSize = 10.4,
			TextColor3 = rgb(248, 113, 113), AutoButtonColor = false, BorderSizePixel = 0, Parent = delRow,
		}, {round(7), stroke(rgb(248, 113, 113), 1, 0.68)})
		local delAllB = new("TextButton", {
			Size = UDim2.new(0.5, -3.5, 1, 0), BackgroundColor3 = rgb(248, 113, 113), BackgroundTransparency = 0.90,
			Text = (lang == "th") and "ลบทั้งหมด" or "Delete All", FontFace = sans(W_.SemiBold), TextSize = 10.4,
			TextColor3 = rgb(248, 113, 113), AutoButtonColor = false, BorderSizePixel = 0, Parent = delRow,
		}, {round(7), stroke(rgb(248, 113, 113), 1, 0.68)})
		mkBounce(delOneB); mkBounce(delAllB)

		local function refreshProfileUI()
			profiles = collectProfiles()
			local stillExists = false
			for _, nm in ipairs(profiles) do
				if nm == activeProfile then stillExists = true; break end
			end
			if not stillExists then activeProfile = nil end

			createB.Text = (lang == "th") and "+ สร้างไฟล์" or "+ Create"
			saveB.Text = (lang == "th") and "บันทึก" or "Save"
			delOneB.Text = confirmDelOne
				and ((lang == "th") and "ยืนยันลบ?" or "Confirm?")
				or ((lang == "th") and "ลบที่เลือก" or "Delete Selected")
			delAllB.Text = confirmDelAll
				and ((lang == "th") and "ยืนยันลบหมด?" or "Confirm All?")
				or ((lang == "th") and "ลบทั้งหมด" or "Delete All")

			for _, ch in ipairs(listFrame:GetChildren()) do
				if ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end
			end

			if #profiles == 0 then
				T{
					p = listFrame,
					t = (lang == "th") and "ยังไม่มีไฟล์ — ใส่ชื่อแล้วกด + สร้างไฟล์" or "No files — type a name & tap + Create",
					f = sans(W_.Regular), s = 10, c = "mute", xa = Enum.TextXAlignment.Center,
					sz = UDim2.new(1, 0, 0, 110),
				}
				return
			end

			for idx, nm in ipairs(profiles) do
				local isSel = (nm == activeProfile)
				local row = new("TextButton", {
					LayoutOrder = idx, Size = UDim2.new(1, 0, 0, 30),
					BackgroundColor3 = isSel and C.accent or rgb(255, 255, 255),
					BackgroundTransparency = isSel and 0.87 or 0.955,
					Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = listFrame,
				}, {round(7), stroke(isSel and C.accent or C.line, 1, isSel and 0.45 or C.lineTr)})

				local chk = new("Frame", {
					Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0),
					BackgroundColor3 = isSel and C.accent or rgb(255, 255, 255),
					BackgroundTransparency = isSel and 0 or 0.93, BorderSizePixel = 0, Parent = row,
				}, {round("full"), stroke(isSel and C.accent or C.line, 1, isSel and 0.2 or 0.72)})
				if isSel then
					icon(chk, "check", 9, C.accentFg, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
				end

				local nmLbl = T{
					p = row, t = nm, f = sans(isSel and W_.Bold or W_.Medium), s = 10.8, c = "text",
					pos = UDim2.fromOffset(28, 0), sz = UDim2.new(1, isSel and -74 or -34, 1, 0),
				}
				nmLbl.TextTruncate = Enum.TextTruncate.AtEnd

				if isSel then
					local badge = new("Frame", {
						Size = UDim2.fromOffset(38, 16), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0),
						BackgroundColor3 = C.ok, BackgroundTransparency = 0.82, BorderSizePixel = 0, Parent = row,
					}, {round("full"), stroke(C.ok, 1, 0.45)})
					T{p = badge, t = "Auto", f = mono(W_.Bold), s = 8.8, c = C.ok, xa = Enum.TextXAlignment.Center}
				end

				row.MouseButton1Click:Connect(function()
					confirmDelOne = false
					confirmDelAll = false
					activeProfile = nm
					State.autoload = true
					State.autoloadFile = nm
					saveState()
					local ok = cfgLoad(nm)
					refreshProfileUI()
					notify{
						Title = (lang == "th") and "เลือกไฟล์แล้ว" or "Selected",
						Content = ok and (((lang == "th") and "โหลดอัตโนมัติ: " or "Auto-Load: ") .. nm) or nm,
						Type = ok and "success" or "info",
						Duration = 2.0,
					}
				end)
			end
		end

		table.insert(langCallbacks, function()
			if unloaded or not oldCfgWrap.Parent then return end
			nameBox.PlaceholderText = (lang == "th") and "ชื่อไฟล์..." or "File name..."
			refreshProfileUI()
		end)

		createB.MouseButton1Click:Connect(function()
			local nm = cleanCfgName(nameBox.Text)
			if nm == "" then
				notify{Title = (lang == "th") and "กรุณาใส่ชื่อไฟล์" or "Name Required", Content = (lang == "th") and "พิมพ์ชื่อไฟล์ก่อนกดสร้าง" or "Type a file name first", Type = "warning", Duration = 2.0}
				return
			end
			confirmDelOne = false
			confirmDelAll = false
			local ok, err = cfgSave(nm, "")
			if ok then
				activeProfile = nm
				State.autoload = true
				State.autoloadFile = nm
				saveState()
				nameBox.Text = ""
				refreshProfileUI()
			end
			notify{
				Title = ok and ((lang == "th") and "สร้างไฟล์แล้ว" or "Created") or "Error",
				Content = ok and (((lang == "th") and "เลือกและโหลดอัตโนมัติ: " or "Auto-Load: ") .. nm) or tostring(err or "No file API"),
				Type = ok and "success" or "warning", Duration = 2.2,
			}
		end)

		saveB.MouseButton1Click:Connect(function()
			local target = activeProfile
			if (not target or target == "") and nameBox.Text ~= "" then
				target = cleanCfgName(nameBox.Text)
			end
			if not target or target == "" then
				notify{Title = (lang == "th") and "ยังไม่ได้เลือกไฟล์" or "No File Selected", Content = (lang == "th") and "สร้างหรือเลือกไฟล์ก่อน" or "Create or select a file first", Type = "warning", Duration = 2.0}
				return
			end
			local ok, err = cfgSave(target, "")
			if ok then
				activeProfile = target
				nameBox.Text = ""
				State.autoload = true
				State.autoloadFile = target
				saveState()
				refreshProfileUI()
			end
			notify{
				Title = ok and ((lang == "th") and "บันทึกแล้ว" or "Saved") or "Error",
				Content = ok and target or tostring(err or "No file API"),
				Type = ok and "success" or "warning", Duration = 2.0,
			}
		end)

		delOneB.MouseButton1Click:Connect(function()
			if not activeProfile then return end
			confirmDelAll = false
			if not confirmDelOne then
				confirmDelOne = true
				refreshProfileUI()
				task.delay(3.0, function()
					if confirmDelOne then confirmDelOne = false; if oldCfgWrap.Parent then refreshProfileUI() end end
				end)
				return
			end
			local target = activeProfile
			confirmDelOne = false
			local ok = cfgDelete(target)
			if State.autoloadFile == target then
				State.autoload = false
				State.autoloadFile = nil
				saveState()
			end
			activeProfile = nil
			refreshProfileUI()
			notify{Title = ok and ((lang == "th") and "ลบแล้ว" or "Deleted") or "Delete Failed", Content = target, Type = ok and "info" or "warning", Duration = 2.0}
		end)

		delAllB.MouseButton1Click:Connect(function()
			profiles = collectProfiles()
			if #profiles == 0 then return end
			confirmDelOne = false
			if not confirmDelAll then
				confirmDelAll = true
				refreshProfileUI()
				task.delay(3.0, function()
					if confirmDelAll then confirmDelAll = false; if oldCfgWrap.Parent then refreshProfileUI() end end
				end)
				return
			end
			confirmDelAll = false
			local n = 0
			for _, nm in ipairs(profiles) do
				if cfgDelete(nm) then n += 1 end
			end
			State.autoload = false
			State.autoloadFile = nil
			saveState()
			activeProfile = nil
			refreshProfileUI()
			notify{Title = (lang == "th") and "ลบทั้งหมดแล้ว" or "Deleted All", Content = tostring(n) .. ((lang == "th") and " ไฟล์" or " files"), Type = "info", Duration = 2.0}
		end)

		refreshProfileUI()

		-- RIGHT 3: Utilities (Anti-AFK, Auto-rejoin, FPS Boost, Rejoin, Server Hop, Copy IDs)
		local utilBody = makeSecS(rightCol, 3, "shield", "Utilities")
		local initAntiAfk = (State.antiAfk ~= nil) and State.antiAfk or (opts.AntiAfk ~= false)
		local initAutoRj = (State.autoRejoin == true)
		local initFpsBoost = (State.fpsBoost == true)
		if initAntiAfk then task.defer(function() setAntiAfk(true) end) end
		if initAutoRj then task.defer(function() setAutoRejoin(true) end) end
		if initFpsBoost then task.defer(function() setFpsBoost(true) end) end
		mkToggleRow(utilBody, 1, "Anti-AFK", initAntiAfk, function(v) State.antiAfk = v; saveState(); setAntiAfk(v) end)
		mkToggleRow(utilBody, 2, "Auto-Rejoin", initAutoRj, function(v) State.autoRejoin = v; saveState(); setAutoRejoin(v) end)
		mkToggleRow(utilBody, 3, "FPS Boost", initFpsBoost, function(v) State.fpsBoost = v; saveState(); setFpsBoost(v) end)
		local srvRow = new("Frame", {LayoutOrder = 4, Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Parent = utilBody}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8)}),
		})
		local rjB = new("TextButton", {Size = UDim2.new(0.5, -4, 1, 0), Bg = "row", Tr = "rowTr", Text = "Rejoin", FontFace = sans(W_.Medium), TextSize = 10.6, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = srvRow}, {round(7), stroke("line", 1, C.lineTr)})
		local hopB = new("TextButton", {Size = UDim2.new(0.5, -4, 1, 0), Bg = "row", Tr = "rowTr", Text = "Server Hop", FontFace = sans(W_.Medium), TextSize = 10.6, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = srvRow}, {round(7), stroke("line", 1, C.lineTr)})
		mkBounce(rjB); mkBounce(hopB)
		rjB.MouseButton1Click:Connect(doRejoin)
		hopB.MouseButton1Click:Connect(doServerHop)
		local idRow = new("Frame", {LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Parent = utilBody}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8)}),
		})
		local cjB = new("TextButton", {Size = UDim2.new(0.5, -4, 1, 0), Bg = "row", Tr = "rowTr", Text = "Copy JobId", FontFace = sans(W_.Medium), TextSize = 10.6, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = idRow}, {round(7), stroke("line", 1, C.lineTr)})
		local cpB = new("TextButton", {Size = UDim2.new(0.5, -4, 1, 0), Bg = "row", Tr = "rowTr", Text = "Copy PlaceId", FontFace = sans(W_.Medium), TextSize = 10.6, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = idRow}, {round(7), stroke("line", 1, C.lineTr)})
		mkBounce(cjB); mkBounce(cpB)
		cjB.MouseButton1Click:Connect(function()
			local ok = Library.CopyText(game.JobId)
			notify{Title = "Copy JobId", Content = ok and "Copied JobId to clipboard" or tostring(game.JobId), Type = ok and "success" or "info", Duration = 2.2}
		end)
		cpB.MouseButton1Click:Connect(function()
			local ok = Library.CopyText(game.PlaceId)
			notify{Title = "Copy PlaceId", Content = ok and ("Copied " .. tostring(game.PlaceId)) or tostring(game.PlaceId), Type = ok and "success" or "info", Duration = 2.2}
		end)

		end

		-- RIGHT 2: Quick Navigation & Test Toast
		local actBody = makeSecS(rightCol, 2, "zap", "Quick Actions")
		local pnRow = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Parent = actBody}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8)}),
		})
		local prevB = new("TextButton", {Size = UDim2.new(0.5, -4, 1, 0), Bg = "row", Tr = "rowTr", Text = "‹  Prev Tab", FontFace = sans(W_.SemiBold), TextSize = 10.8, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = pnRow}, {round(7), stroke("line", 1, C.lineTr)})
		local nextB = new("TextButton", {Size = UDim2.new(0.5, -4, 1, 0), Bg = "row", Tr = "rowTr", Text = "Next Tab  ›", FontFace = sans(W_.SemiBold), TextSize = 10.8, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = pnRow}, {round(7), stroke("line", 1, C.lineTr)})
		mkBounce(prevB); mkBounce(nextB)
		prevB.MouseButton1Click:Connect(function() stepTab(-1) end)
		nextB.MouseButton1Click:Connect(function() stepTab(1) end)

		local toastB = new("TextButton", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 30), Bg = "row", Tr = "rowTr", Text = "Test Notification", FontFace = sans(W_.SemiBold), TextSize = 11, Tx = "text", AutoButtonColor = false, BorderSizePixel = 0, Parent = actBody}, {round(7), stroke("line", 1, C.lineTr)})
		mkBounce(toastB)
		toastB.MouseButton1Click:Connect(function()
			notify{Title = "Zenith Lite (" .. activeThemeName .. ")", Content = "Glowing spotlight toast adapts to every theme!", Type = "success", Duration = 3.2}
		end)

		return page
	end

	-- ============================================================
	-- EMBEDDED CLASSIC SPLIT CINEMATIC LOADING SPLASH (Design 07)
	-- Plays automatically on CreateWindow (opts.Loading ~= false)
	-- ============================================================
	local loaderObj
	local finishLoadingReq = false
	function Window:SetLoading(p, text)
		if loaderObj then loaderObj.set(p, text) end
	end
	function Window:FinishLoading()
		finishLoadingReq = true
	end

	if CFG.Loading then
		local function _runLoadingSplash()
		Root.Visible = false
		local lw, lh, lfoot = 540, 224, 34
		local lAlive = true
		local lTok = 1
		local lRoot = new("Frame", {
			Name = "ZenithLoaderRoot", Size = UDim2.fromOffset(lw, lh),
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 16),
			BackgroundTransparency = 1, ZIndex = 490, Parent = Gui,
		})
		local camL = workspace.CurrentCamera
		local vpL = camL and camL.ViewportSize or Vector2.new(1280, 720)
		local baseLSc = math.clamp(math.min(vpL.X * 0.90 / lw, vpL.Y * 0.86 / lh, 1.05), 0.56, 1.05)
		local lScale = new("UIScale", {Scale = baseLSc * 0.94, Parent = lRoot})

		-- 3-layer rounded drop shadow
		for _, sh in ipairs({{pad = 8, tr = 0.72}, {pad = 18, tr = 0.84}, {pad = 30, tr = 0.92}}) do
			new("Frame", {
				Size = UDim2.new(1, sh.pad, 1, sh.pad), AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 6), BackgroundColor3 = rgb(0, 0, 0),
				BackgroundTransparency = sh.tr, BorderSizePixel = 0, ZIndex = 489, Parent = lRoot,
			}, {round(L.R_WIN + math.floor(sh.pad / 2))})
		end

		local lMain = new("Frame", {
			Name = "LoaderMain", Size = UDim2.fromScale(1, 1), AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.02, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 491, Parent = lRoot,
		}, {round(L.R_WIN), new("UIGradient", {Rotation = 90, Color = ColorSequence.new(rgb(16, 18, 22), rgb(11, 13, 16))}), new("UIStroke", {Color = rgb(255, 255, 255), Transparency = 0.91, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})})

		-- Classic theme ambient FX (wash + sweeping beam + twinkling stars + micro-dust)
		local lAmb = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 492, Parent = lMain}, {round(L.R_WIN)})
		new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(210, 222, 240), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 492, Parent = lAmb}, {
			round(L.R_WIN),
			new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.945), NumberSequenceKeypoint.new(0.4, 0.99), NumberSequenceKeypoint.new(1, 1)})}),
		})
		local lBeam = new("Frame", {
			Size = UDim2.new(0, 150, 1.15, 0), Position = UDim2.new(-0.35, 0, -0.07, 0),
			Rotation = 22, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.962,
			BorderSizePixel = 0, ZIndex = 492, Parent = lAmb,
		}, {new("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(1, 1)})})})
		task.spawn(function()
			while lAlive and lBeam.Parent do
				lBeam.Position = UDim2.new(-0.42, 0, -0.07, 0)
				tweenE(lBeam, 4.8, {Position = UDim2.new(1.25, 0, -0.07, 0)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
				task.wait(6.8)
			end
		end)
		local lRng = Random.new()
		if THEME_ASSETS.ClassicStar ~= "" then
			local cols = {rgb(255, 255, 255), rgb(220, 232, 248), rgb(198, 212, 234)}
			for si = 1, 7 do
				local sz = (si % 3 == 0) and lRng:NextInteger(14, 18) or lRng:NextInteger(8, 12)
				local star = new("ImageLabel", {
					Size = UDim2.fromOffset(sz, sz), AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(lRng:NextNumber(0.06, 0.94), lRng:NextNumber(0.10, 0.84)),
					BackgroundTransparency = 1, Image = THEME_ASSETS.ClassicStar,
					ImageColor3 = cols[((si - 1) % #cols) + 1], ImageTransparency = lRng:NextNumber(0.55, 0.88),
					ScaleType = Enum.ScaleType.Fit, ZIndex = 493, Parent = lAmb,
				})
				task.spawn(function()
					local bright = true
					while lAlive and star.Parent do
						bright = not bright
						local dur = lRng:NextNumber(1.1, 2.1)
						tweenE(star, dur, {ImageTransparency = bright and lRng:NextNumber(0.28, 0.52) or lRng:NextNumber(0.80, 0.96), Rotation = bright and lRng:NextInteger(-16, 16) or lRng:NextInteger(-32, 32)}, Enum.EasingStyle.Sine)
						task.wait(dur + lRng:NextNumber(0.1, 0.45))
					end
				end)
			end
		end
		for _ = 1, 10 do
			local sz = lRng:NextInteger(2, 3)
			local mote = new("Frame", {
				Size = UDim2.fromOffset(sz, sz), AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(lRng:NextNumber(0.05, 0.95), lRng:NextNumber(0.12, 0.95)),
				BackgroundColor3 = rgb(230, 236, 246), BackgroundTransparency = lRng:NextNumber(0.64, 0.86),
				BorderSizePixel = 0, ZIndex = 493, Parent = lAmb,
			}, {round("full")})
			task.spawn(function()
				while lAlive and mote.Parent do
					local sx, sy, ey, dur = lRng:NextNumber(0.05, 0.95), lRng:NextNumber(0.68, 0.96), lRng:NextNumber(0.08, 0.34), lRng:NextNumber(4.5, 8.2)
					mote.Position = UDim2.fromScale(sx, sy)
					mote.BackgroundTransparency = lRng:NextNumber(0.64, 0.86)
					tweenE(mote, dur, {Position = UDim2.fromScale(sx + lRng:NextNumber(-0.04, 0.04), ey), BackgroundTransparency = 1}, Enum.EasingStyle.Sine)
					task.wait(dur + lRng:NextNumber(0.2, 0.8))
				end
			end)
		end

		-- 1px top inset highlight
		new("Frame", {Size = UDim2.new(1, -32, 0, 1), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.945, BorderSizePixel = 0, ZIndex = 500, Parent = lMain})

		local lBodyH = lh - lfoot
		-- Left inset brand card
		local lLeft = new("Frame", {
			Position = UDim2.fromOffset(14, 14), Size = UDim2.new(0, 174, 0, lBodyH - 28),
			BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.975,
			BorderSizePixel = 0, ZIndex = 494, Parent = lMain,
		}, {round(L.R_CARD), new("UIStroke", {Color = rgb(255, 255, 255), Transparency = 0.935, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})})

		local lLogo = new("Frame", {Size = UDim2.fromOffset(29, 23), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(20, 28), BackgroundTransparency = 1, ZIndex = 496, Parent = lLeft})
		new("Frame", {Size = UDim2.fromOffset(17.8, 3.2), Position = UDim2.fromOffset(1.15, 1.7), BackgroundColor3 = rgb(243, 244, 246), BorderSizePixel = 0, ZIndex = 496, Parent = lLogo}, {round("full")})
		new("Frame", {Size = UDim2.fromOffset(23.5, 3.2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(13.3, 11.0), Rotation = -43, BackgroundColor3 = rgb(243, 244, 246), BorderSizePixel = 0, ZIndex = 496, Parent = lLogo}, {round("full")})
		new("Frame", {Size = UDim2.fromOffset(17.8, 3.2), Position = UDim2.fromOffset(7.6, 17.2), BackgroundColor3 = rgb(243, 244, 246), BorderSizePixel = 0, ZIndex = 496, Parent = lLogo}, {round("full")})

		new("TextLabel", {Position = UDim2.fromOffset(20, 58), Size = UDim2.fromOffset(136, 44), BackgroundTransparency = 1, Text = "Zenith\nSoul Hub", FontFace = sans(W_.Bold), TextSize = 19, LineHeight = 1.04, TextColor3 = rgb(243, 244, 246), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 496, Parent = lLeft})
		local lVer = new("Frame", {Position = UDim2.fromOffset(20, 114), Size = UDim2.fromOffset(66, 21), BackgroundColor3 = rgb(229, 231, 235), BorderSizePixel = 0, ZIndex = 496, Parent = lLeft}, {round("full")})
		new("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "v" .. tostring(Library.Version), FontFace = sans(W_.Bold), TextSize = 10.6, TextColor3 = rgb(11, 13, 16), ZIndex = 497, Parent = lVer})

		-- Right progress area
		local lRight = new("Frame", {Position = UDim2.fromOffset(206, 0), Size = UDim2.new(1, -220, 0, lBodyH), BackgroundTransparency = 1, ZIndex = 494, Parent = lMain})
		new("TextLabel", {Position = UDim2.fromOffset(0, 56), Size = UDim2.fromOffset(220, 22), BackgroundTransparency = 1, Text = "Preparing Workspace", FontFace = sans(W_.Bold), TextSize = 15, TextColor3 = rgb(243, 244, 246), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 496, Parent = lRight})
		local lPct = new("TextLabel", {Size = UDim2.fromOffset(56, 22), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, Text = "0%", FontFace = mono(W_.Bold), TextSize = 13, TextColor3 = rgb(229, 231, 235), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 496, Parent = lRight})

		local lBarBg = new("Frame", {Position = UDim2.fromOffset(0, 90), Size = UDim2.new(1, 0, 0, 7), BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.56, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 495, Parent = lRight}, {round("full"), new("UIStroke", {Color = rgb(255, 255, 255), Transparency = 0.935, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})})
		local lBarFill = new("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = rgb(229, 231, 235), BorderSizePixel = 0, ZIndex = 496, Parent = lBarBg}, {round("full")})
		local lBarShine = new("Frame", {Size = UDim2.new(0, 64, 1, 0), Position = UDim2.new(-0.3, 0, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 497, Parent = lBarBg}, {new("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)})})})
		task.spawn(function()
			while lAlive and lBarShine.Parent do
				lBarShine.Position = UDim2.new(-0.3, 0, 0, 0)
				tweenE(lBarShine, 1.25, {Position = UDim2.new(1.15, 0, 0, 0)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
				task.wait(1.65)
			end
		end)

		local lMsg = new("TextLabel", {Position = UDim2.fromOffset(0, 110), Size = UDim2.new(1, -92, 0, 18), BackgroundTransparency = 1, Text = "Initializing core engine...", FontFace = sans(W_.Regular), TextSize = 11.2, TextColor3 = rgb(158, 166, 179), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 496, Parent = lRight})
		local lMod = new("TextLabel", {Size = UDim2.fromOffset(88, 18), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 110), BackgroundTransparency = 1, Text = "1 / 4 modules", FontFace = mono(W_.Medium), TextSize = 10.2, TextColor3 = rgb(97, 105, 118), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 496, Parent = lRight})

		local lFoot = new("Frame", {Size = UDim2.new(1, 0, 0, lfoot), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), BackgroundColor3 = rgb(0, 0, 0), BackgroundTransparency = 0.82, BorderSizePixel = 0, ZIndex = 495, Parent = lMain})
		new("Frame", {Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 0.93, BorderSizePixel = 0, ZIndex = 496, Parent = lFoot})
		local lFDot = new("Frame", {Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 18, 0.5, 0), BackgroundColor3 = rgb(251, 191, 36), BorderSizePixel = 0, ZIndex = 496, Parent = lFoot}, {round("full")})
		local lFLbl = new("TextLabel", {Position = UDim2.fromOffset(31, 0), Size = UDim2.new(1, -160, 1, 0), BackgroundTransparency = 1, Text = "Loading " .. tostring(CFG.Title) .. "...", FontFace = mono(W_.Medium), TextSize = 10.4, TextColor3 = rgb(158, 166, 179), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 496, Parent = lFoot})
		new("TextLabel", {Size = UDim2.fromOffset(120, lfoot), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 0), BackgroundTransparency = 1, Text = tostring(CFG.Brand), FontFace = sans(W_.Medium), TextSize = 10.4, TextColor3 = rgb(97, 105, 118), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 496, Parent = lFoot})

		tweenE(lRoot, 0.30, {Position = UDim2.fromScale(0.5, 0.5)}, Enum.EasingStyle.Quint)
		tweenE(lScale, 0.34, {Scale = baseLSc}, Enum.EasingStyle.Back)

		loaderObj = {
			set = function(p, txt, modTxt)
				p = math.clamp(tonumber(p) or 0, 0, 1)
				tweenE(lBarFill, 0.32, {Size = UDim2.fromScale(p, 1)}, Enum.EasingStyle.Quint)
				lPct.Text = tostring(math.floor(p * 100 + 0.5)) .. "%"
				if txt then lMsg.Text = tostring(txt) end
				if modTxt then lMod.Text = tostring(modTxt) end
			end,
			hide = function()
				lAlive = false
				lFDot.BackgroundColor3 = rgb(52, 211, 153)
				lFLbl.Text = "Ready"
				tweenE(lScale, 0.22, {Scale = baseLSc * 0.92}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
				tweenE(lRoot, 0.22, {Position = UDim2.new(0.5, 0, 0.5, -12)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
				task.delay(0.24, function()
					if lRoot and lRoot.Parent then lRoot:Destroy() end
				end)
			end,
		}

		task.spawn(function()
			if CFG.LoadingManual then
				while not finishLoadingReq and Gui.Parent do task.wait(0.05) end
			else
				local steps = CFG.LoadingSteps or {
					"Initializing core engine...",
					"Loading themes & decals...",
					"Syncing interface...",
					"Ready — Zenith Lite loaded!",
				}
				local stepWait = math.max(CFG.LoadingTime / math.max(#steps, 1), 0.22)
				for idx, txt in ipairs(steps) do
					if not Gui.Parent then return end
					loaderObj.set(idx / #steps, txt, idx .. " / " .. #steps .. " modules")
					task.wait(stepWait)
				end
			end
			if not Gui.Parent then return end
			loaderObj.set(1, "Ready — Zenith Lite loaded!")
			task.wait(0.26)
			loaderObj.hide()
			task.wait(0.24)
			if Gui.Parent then
				runAutoLoad()
				foldOpen()
			end
		end)
		end
		_runLoadingSplash()
	end

	installElements({Window = Window, CFG = CFG, C = C, Tabs = Tabs, new = new, T = T, stroke = stroke, icon = icon, themed = themed, bind = bind})

	-- Ready-made built-in tabs (Home first, Settings pinned rightmost)
	-- Pass AutoHome = false / AutoSettings = false in CreateWindow to disable.
	if CFG.AutoHome then
		Window:AddHome(type(opts.HomeOpts) == "table" and opts.HomeOpts or nil)
	end
	if CFG.AutoSettings then
		Window:AddSettings(type(opts.SettingsOpts) == "table" and opts.SettingsOpts or nil)
	end
	_lay.apply(_lay.mode, true)
	if CFG.AutoHome and Tabs[(type(opts.HomeOpts) == "table" and opts.HomeOpts.Name) or "Home"] then
		selectTab((type(opts.HomeOpts) == "table" and opts.HomeOpts.Name) or "Home")
	end

	return Window
end

return Library
