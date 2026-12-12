--[[
	Zenith Key UI  v1.0.0
	หน้าต่าง Get Key สไตล์เดียวกับ ZenithUI (ไม่รวมหน้าต่างหลัก)

	local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_NAME/ZenithUI/main/ZenithUI.lua"))()
	local KeyUI   = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_NAME/ZenithUI/main/ZenithKey.lua"))()

	local ks = KeyUI.new{
		Library  = Library,                         -- ใส่แล้วจะใช้ธีม/ไอคอนจาก ZenithUI (ไม่ใส่ก็ใช้ได้)
		Title    = "ZS", Brand = "My Hub",
		KeyLink  = "https://your-site.com/getkey",  -- ลิงก์ที่คัดลอกเมื่อกด Get Key
		Discord  = "https://discord.gg/xxxx",       -- ไม่ใส่ = ไม่มีปุ่ม Discord
		Validate = function(key) return key == "ABC123", "คีย์ไม่ถูกต้อง" end,  -- คืน true/false, ข้อความ(ไม่บังคับ)
		-- Keys  = {"KEY1", "KEY2"},                -- ทางเลือกแทน Validate
	}
	if not ks:Wait() then return end                -- รอจนใส่คีย์ผ่าน (false = ผู้ใช้ปิดหน้าต่าง)
	-- ...โหลดหน้าต่างหลักต่อจากตรงนี้

	ตัวเลือกอื่น: Name, Logo, Theme, Glass, AutoScale, Scale, SaveKey(true), OnSuccess(key), Text = {...แก้ข้อความ}
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")

local Module = {Version = "1.0.0"}

----------------------------------------------------------------
-- SHARED (ค่าเดียวกับ ZenithUI)
----------------------------------------------------------------
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

local FALLBACK_THEMES = {
	Zenith = {
		win = rgb(16, 17, 21), winA = rgb(19, 20, 25), winB = rgb(12, 13, 17),
		top = rgb(17, 22, 28), card = rgb(19, 24, 30), cardLine = rgb(40, 51, 58),
		topLine = rgb(30, 42, 50), footLine = rgb(32, 34, 38), tabOn = rgb(27, 31, 40),
		text = rgb(246, 248, 252), sub = rgb(164, 169, 181), mute = rgb(124, 132, 146),
		accent = rgb(52, 211, 153), glow = rgb(34, 190, 170), border = rgb(40, 56, 62),
		btn = rgb(26, 32, 43), btnLine = rgb(48, 57, 72), btnHover = rgb(33, 41, 54), btnHoverLine = rgb(84, 96, 118), off = rgb(48, 54, 66),
		logoA = rgb(72, 82, 100), logoB = rgb(30, 35, 46),
	},
}

local FALLBACK_ICONS = {
	["shield"] = {16898613777, 869, 0}, ["check"] = {16898612819, 710, 869}, ["x"] = {16898613869, 869, 906},
	["keyboard"] = {16898613509, 453, 820}, ["zap"] = {16898613869, 918, 906}, ["users"] = {16898613869, 967, 98},
	["info"] = {16898613509, 612, 869}, ["refresh-cw"] = {16898613699, 404, 869},
}

local L = {W = 380, H = 350, TOP = 46, FOOT = 34, PAD = 18, R_WIN = 14, R_CARD = 12}
local TOUCH = UIS.TouchEnabled
local W_ = Enum.FontWeight
local function sans(w) return Font.new("rbxasset://fonts/families/BuilderSans.json", w or W_.Medium) end
local function mono(w) return Font.new("rbxasset://fonts/families/RobotoMono.json", w or W_.Regular) end

local function tweenE(o, t, p, style, dir)
	TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), p):Play()
end
local function tween(o, t, p) tweenE(o, t, p) end
local function round(r)
	local c = Instance.new("UICorner")
	c.CornerRadius = r == "full" and UDim.new(0.5, 0) or UDim.new(0, r)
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
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
local function getParent()
	local ok, ui = pcall(function() return gethui and gethui() end)
	if ok and ui then return ui end
	ok, ui = pcall(function() return game:GetService("CoreGui") end)
	if ok and ui then return ui end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end
local function copyText(t)
	local fn = setclipboard or toclipboard or (syn and syn.write_clipboard)
	if fn then return (pcall(fn, t)) end
	return false
end
local function trim(s) return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")) end

local function new(class, props, kids)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do if k ~= "Parent" then o[k] = v end end
	for _, c in ipairs(kids or {}) do c.Parent = o end
	if props and props.Parent then o.Parent = props.Parent end
	return o
end
local function stroke(col, th, tr)
	return new("UIStroke", {Color = col, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border})
end

----------------------------------------------------------------
-- NEW KEY WINDOW
----------------------------------------------------------------
function Module.new(user)
	local CFG = {
		Name = "Default", Title = "ZS", Brand = "Zenith UI", Logo = "", Theme = "Zenith",
		Glass = 0.5, AutoScale = true, Scale = 1,
		Library = nil, KeyLink = "", Discord = nil,
		Validate = nil, Keys = nil, OnSuccess = nil,
		SaveKey = true, Text = {},
	}
	for k, v in pairs(user or {}) do CFG[k] = v end

	local TXT = {
		Heading = "Key Required", Sub = "ต้องมีคีย์ก่อนใช้งานสคริปต์ ทำตาม 3 ขั้นตอนด้านล่าง",
		Step1 = "กด Get Key เพื่อคัดลอกลิงก์", Step2 = "เปิดลิงก์ในเบราว์เซอร์ แล้วทำตามขั้นตอนจนได้คีย์",
		Step3 = "วางคีย์ในช่องด้านล่าง แล้วกด Verify",
		Placeholder = "วางคีย์ที่นี่...", GetKey = "Get Key", Verify = "Verify", Discord = "Discord",
		Copied = "คัดลอกลิงก์แล้ว เปิดในเบราว์เซอร์ได้เลย", CopyFail = "คัดลอกไม่ได้ ลิงก์: ",
		DiscordCopied = "คัดลอกลิงก์ Discord แล้ว", NoLink = "ยังไม่ได้ตั้งค่าลิงก์รับคีย์",
		Empty = "กรุณาวางคีย์ก่อน", Checking = "กำลังตรวจสอบ...", Ok = "คีย์ถูกต้อง กำลังเข้าสู่สคริปต์",
		Bad = "คีย์ไม่ถูกต้อง", Error = "ตรวจสอบไม่สำเร็จ ลองใหม่อีกครั้ง", Saved = "พบคีย์ที่บันทึกไว้ กำลังตรวจสอบ...",
		Checking_Btn = "Checking...",
	}
	for k, v in pairs(CFG.Text or {}) do TXT[k] = v end

	-- palette
	local Library = CFG.Library
	local themes = (Library and Library.Themes) or FALLBACK_THEMES
	local C = {}
	for k, v in pairs(FALLBACK_THEMES.Zenith) do C[k] = v end
	for k, v in pairs(themes[CFG.Theme] or themes.Zenith or {}) do C[k] = v end
	local Glass = math.clamp(CFG.Glass, 0, 0.85)
	C.badgeBg = C.card:Lerp(C.accent, 0.13)
	C.badgeLine = C.card:Lerp(C.accent, 0.32)
	C.ok, C.warn, C.bad = rgb(52, 211, 153), rgb(251, 158, 11), rgb(241, 69, 67)
	C.winT, C.topT, C.cardT, C.btnT = Glass, Glass * 0.9, Glass * 0.8, Glass * 0.75

	local ICONS = {}
	for k, v in pairs(FALLBACK_ICONS) do ICONS[k] = v end
	if Library and Library.Icons then for k, v in pairs(Library.Icons) do ICONS[k] = v end end
	local function icon(parent, name, size, color, pos)
		local d = ICONS[name] or ICONS["info"]
		return new("ImageLabel", {
			BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size), Position = pos or UDim2.new(), ImageColor3 = color,
			Image = "rbxassetid://" .. d[1], ImageRectSize = Vector2.new(48, 48), ImageRectOffset = Vector2.new(d[2], d[3]), Parent = parent,
		})
	end
	local function T(p)
		return new("TextLabel", {
			BackgroundTransparency = 1, Text = p.t, FontFace = p.f or sans(), TextSize = p.s or 12, TextColor3 = p.c or C.text,
			TextXAlignment = p.xa or Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
			Size = p.sz or UDim2.fromScale(1, 1), Position = p.pos or UDim2.new(), AnchorPoint = p.ap or Vector2.new(), Parent = p.p,
		})
	end

	local GUI_NAME = "ZenithKey_" .. CFG.Name
	local KEY_FILE = "ZenithUI/Key_" .. CFG.Name .. ".txt"
	local parentGui = getParent()
	local old = parentGui:FindFirstChild(GUI_NAME)
	if old then old:Destroy() end

	local Gui = new("ScreenGui", {Name = GUI_NAME, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true, DisplayOrder = 1000})
	Gui.Parent = parentGui
	local conns = {}
	local function bind(sig, fn) local c = sig:Connect(fn); table.insert(conns, c); return c end
	Gui.Destroying:Connect(function() for _, c in ipairs(conns) do c:Disconnect() end end)

	local obj = {Gui = Gui, Passed = false, Key = nil, Closed = false}

	----------------------------------------------------------------
	-- ROOT / GLOW / MAIN
	----------------------------------------------------------------
	local Root = new("Frame", {
		Name = "Root", Size = UDim2.fromOffset(L.W, L.H), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false, Parent = Gui,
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
		bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function() Scale.Scale = autoScale() end)
	end

	local glowRings = {}
	for i, tr in ipairs({0.84, 0.91, 0.96}) do
		local g = i * 3
		table.insert(glowRings, new("Frame", {
			Size = UDim2.new(1, g * 2, 1, g * 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1, Parent = Root,
		}, {round(L.R_WIN + g), stroke(C.glow, 1.5, tr)}))
	end
	local function ringsVisible(v) for _, g in ipairs(glowRings) do g.Visible = v end end

	local Main = new("Frame", {
		Name = "Main", Size = UDim2.fromScale(1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = C.winT, BorderSizePixel = 0, ClipsDescendants = true, Parent = Root,
	}, {round(L.R_WIN), new("UIGradient", {Rotation = 90, Color = ColorSequence.new(C.winA, C.winB)})})
	local Inner = new("Frame", {
		Name = "Inner", Size = UDim2.fromOffset(L.W, L.H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1, Parent = Main,
	})

	----------------------------------------------------------------
	-- TOP BAR
	----------------------------------------------------------------
	local Top = new("Frame", {Name = "Top", Size = UDim2.new(1, 0, 0, L.TOP), BackgroundColor3 = C.top, BackgroundTransparency = C.topT, BorderSizePixel = 0, Active = true, Parent = Inner}, {round(L.R_WIN)})
	new("Frame", {Size = UDim2.new(1, 0, 0, L.R_WIN + 4), Position = UDim2.new(0, 0, 1, -(L.R_WIN + 4)), BackgroundColor3 = C.top, BackgroundTransparency = C.topT, BorderSizePixel = 0, Parent = Top})
	new("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = C.topLine, BorderSizePixel = 0, ZIndex = 2, Parent = Top})

	local Logo = new("ImageLabel", {
		Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(L.PAD, 9), BackgroundColor3 = C.tabOn,
		Image = CFG.Logo, ScaleType = Enum.ScaleType.Crop, BorderSizePixel = 0, Parent = Top,
	}, {round(8), stroke(C.btnLine, 1)})
	if CFG.Logo == "" then
		new("UIGradient", {Rotation = 45, Color = ColorSequence.new(C.logoA, C.logoB), Parent = Logo})
		T{p = Logo, t = string.sub(CFG.Title, 1, 1), f = mono(W_.Bold), s = 15, xa = Enum.TextXAlignment.Center}
	end
	local titleW = math.ceil(measure(CFG.Title, mono(W_.Bold), 16)) + 2
	T{p = Top, t = CFG.Title, f = mono(W_.Bold), s = 16, pos = UDim2.fromOffset(L.PAD + 38, 0), sz = UDim2.fromOffset(titleW, L.TOP)}
	local KeyTag = new("Frame", {
		Size = UDim2.fromOffset(36, 18), Position = UDim2.fromOffset(L.PAD + 38 + titleW + 8, 14), BackgroundColor3 = C.badgeBg, BorderSizePixel = 0, Parent = Top,
	}, {round("full"), stroke(C.badgeLine, 1)})
	T{p = KeyTag, t = "KEY", f = mono(W_.Medium), s = 10, c = C.accent, xa = Enum.TextXAlignment.Center}

	local BtnClose = new("TextButton", {
		Size = UDim2.fromOffset(11, 11), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -(L.PAD + 6), 0.5, 0),
		BackgroundColor3 = C.bad, Text = "", AutoButtonColor = false, Parent = Top,
	}, {round("full")})

	----------------------------------------------------------------
	-- HEADER
	----------------------------------------------------------------
	icon(Inner, "shield", 18, C.accent, UDim2.fromOffset(L.PAD, 60))
	T{p = Inner, t = TXT.Heading, f = sans(W_.SemiBold), s = 15, pos = UDim2.fromOffset(L.PAD + 26, 58), sz = UDim2.new(1, -(L.PAD * 2 + 26), 0, 22)}
	T{p = Inner, t = TXT.Sub, f = sans(W_.Regular), s = 11, c = C.mute, pos = UDim2.fromOffset(L.PAD, 82), sz = UDim2.new(1, -L.PAD * 2, 0, 14)}

	----------------------------------------------------------------
	-- STEPS CARD
	----------------------------------------------------------------
	local Steps = new("Frame", {
		Size = UDim2.new(1, -L.PAD * 2, 0, 92), Position = UDim2.fromOffset(L.PAD, 106), BackgroundColor3 = C.card, BackgroundTransparency = C.cardT,
		BorderSizePixel = 0, Parent = Inner,
	}, {round(L.R_CARD), stroke(C.cardLine, 1)})
	for i, text in ipairs({TXT.Step1, TXT.Step2, TXT.Step3}) do
		local y = 10 + (i - 1) * 24
		local badge = new("Frame", {Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(14, y + 3), BackgroundColor3 = C.badgeBg, BorderSizePixel = 0, Parent = Steps},
			{round("full"), stroke(C.badgeLine, 1)})
		T{p = badge, t = tostring(i), f = mono(W_.Bold), s = 10, c = C.accent, xa = Enum.TextXAlignment.Center}
		T{p = Steps, t = text, f = sans(W_.Medium), s = 11, c = C.sub, pos = UDim2.fromOffset(42, y), sz = UDim2.new(1, -54, 0, 24)}
	end

	----------------------------------------------------------------
	-- KEY INPUT
	----------------------------------------------------------------
	local Field = new("Frame", {
		Size = UDim2.new(1, -L.PAD * 2, 0, 34), Position = UDim2.fromOffset(L.PAD, 208), BackgroundColor3 = C.btn, BackgroundTransparency = C.btnT,
		BorderSizePixel = 0, Parent = Inner,
	}, {round(8)})
	local FieldStroke = stroke(C.btnLine, 1)
	FieldStroke.Parent = Field
	icon(Field, "keyboard", 14, C.mute, UDim2.fromOffset(12, 10))
	local Box = new("TextBox", {
		Size = UDim2.new(1, -66, 1, 0), Position = UDim2.fromOffset(34, 0), BackgroundTransparency = 1, TextColor3 = C.text, Text = "",
		PlaceholderText = TXT.Placeholder, PlaceholderColor3 = C.mute, ClearTextOnFocus = false, FontFace = mono(W_.Regular), TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true, BorderSizePixel = 0, Parent = Field,
	})
	local StateIcon = icon(Field, "check", 14, C.ok, UDim2.new(1, -26, 0, 10))
	StateIcon.Visible = false

	local fieldState = "idle"
	local function setField(state)
		fieldState = state
		local col = state == "ok" and C.ok or state == "bad" and C.bad or state == "focus" and C.accent or C.btnLine
		tween(FieldStroke, 0.15, {Color = col})
		StateIcon.Visible = state == "ok" or state == "bad"
		if state == "ok" then
			StateIcon.Image = "rbxassetid://" .. ICONS["check"][1]
			StateIcon.ImageRectOffset = Vector2.new(ICONS["check"][2], ICONS["check"][3])
			StateIcon.ImageColor3 = C.ok
		elseif state == "bad" then
			StateIcon.Image = "rbxassetid://" .. ICONS["x"][1]
			StateIcon.ImageRectOffset = Vector2.new(ICONS["x"][2], ICONS["x"][3])
			StateIcon.ImageColor3 = C.bad
		end
	end
	Box.Focused:Connect(function() if fieldState ~= "ok" then setField("focus") end end)
	Box.FocusLost:Connect(function() if fieldState == "focus" then setField("idle") end end)
	Box:GetPropertyChangedSignal("Text"):Connect(function()
		if fieldState == "bad" then setField(Box:IsFocused() and "focus" or "idle") end
	end)

	local Status = T{p = Inner, t = "", f = sans(W_.Medium), s = 11, c = C.mute, pos = UDim2.fromOffset(L.PAD + 2, 248), sz = UDim2.new(1, -(L.PAD * 2 + 4), 0, 16)}
	local function setStatus(text, kind)
		Status.Text = text or ""
		Status.TextColor3 = kind == "ok" and C.ok or kind == "bad" and C.bad or kind == "warn" and C.warn or C.mute
	end

	----------------------------------------------------------------
	-- BUTTONS
	----------------------------------------------------------------
	local function stylePal(style)
		if style == "primary" then
			return {bg = C.card:Lerp(C.accent, 0.16), line = C.card:Lerp(C.accent, 0.45), fg = C.accent, hbg = C.card:Lerp(C.accent, 0.26), hline = C.card:Lerp(C.accent, 0.75)}
		end
		return {bg = C.btn, line = C.btnLine, fg = C.text, hbg = C.btnHover, hline = C.btnHoverLine}
	end

	local BtnRow = new("Frame", {
		Size = UDim2.new(1, -L.PAD * 2, 0, 32), Position = UDim2.fromOffset(L.PAD, 270), BackgroundTransparency = 1, Parent = Inner,
	}, {new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder})})

	local function button(o, order, n)
		local p = stylePal(o.Style)
		local st = stroke(p.line, 1)
		local gap = 6
		local b = new("TextButton", {
			LayoutOrder = order, Size = UDim2.new(1 / n, -gap * (n - 1) / n, 1, 0), BackgroundColor3 = p.bg, BackgroundTransparency = C.btnT,
			Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = BtnRow,
		}, {round(8), st})
		local sc = new("UIScale", {Parent = b})
		local ico = icon(b, o.Icon, 14, p.fg, UDim2.new(0, 10, 0.5, -7))
		local lbl = T{p = b, t = o.Name, f = sans(W_.Medium), s = 12, c = p.fg, pos = UDim2.fromOffset(30, 0), sz = UDim2.new(1, -38, 1, 0)}
		local enabled = true
		b.MouseEnter:Connect(function() if enabled then tween(b, 0.12, {BackgroundColor3 = p.hbg}); tween(st, 0.12, {Color = p.hline}) end end)
		b.MouseLeave:Connect(function() tween(b, 0.12, {BackgroundColor3 = p.bg}); tween(st, 0.12, {Color = p.line}); tween(sc, 0.1, {Scale = 1}) end)
		b.MouseButton1Down:Connect(function() if enabled then tween(sc, 0.08, {Scale = 0.97}) end end)
		b.MouseButton1Up:Connect(function() tweenE(sc, 0.18, {Scale = 1}, Enum.EasingStyle.Back) end)
		b.MouseButton1Click:Connect(function() if enabled and o.Callback then task.spawn(pcall, o.Callback) end end)
		return {
			SetText = function(t) lbl.Text = t end,
			SetEnabled = function(v)
				enabled = v
				tween(lbl, 0.12, {TextTransparency = v and 0 or 0.5})
				tween(ico, 0.12, {ImageTransparency = v and 0 or 0.5})
			end,
		}
	end

	----------------------------------------------------------------
	-- FOOTER + BORDER
	----------------------------------------------------------------
	local Foot = new("Frame", {Size = UDim2.new(1, 0, 0, L.FOOT), Position = UDim2.new(0, 0, 1, -L.FOOT), BackgroundTransparency = 1, Parent = Inner})
	new("Frame", {Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.footLine, BorderSizePixel = 0, Parent = Foot})
	T{p = Foot, t = CFG.Title, f = mono(W_.Bold), s = 12, pos = UDim2.fromOffset(L.PAD, 0), sz = UDim2.fromOffset(120, L.FOOT)}
	T{p = Foot, t = CFG.Brand, f = sans(W_.Medium), s = 11, c = C.mute, xa = Enum.TextXAlignment.Right, pos = UDim2.new(1, -L.PAD, 0, 0), ap = Vector2.new(1, 0), sz = UDim2.fromOffset(240, L.FOOT)}
	new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 100, Parent = Main}, {round(L.R_WIN), stroke(C.border, 1)})

	----------------------------------------------------------------
	-- OPEN / CLOSE / DRAG (เหมือนหน้าต่างหลัก)
	----------------------------------------------------------------
	local folding = false
	local function foldClose()
		if folding or not Root.Visible then return end
		folding = true
		ringsVisible(false)
		local t1 = TweenService:Create(Main, TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut), {Size = UDim2.new(1, 0, 0, 2)})
		t1:Play(); t1.Completed:Wait()
		local t2 = TweenService:Create(Main, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 2)})
		t2:Play(); t2.Completed:Wait()
		Root.Visible = false
		folding = false
	end
	local function foldOpen()
		if folding or Root.Visible then return end
		folding = true
		Main.Size = UDim2.new(0, 0, 0, 2)
		Root.Visible = true
		local t1 = TweenService:Create(Main, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 2)})
		t1:Play(); t1.Completed:Wait()
		local t2 = TweenService:Create(Main, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.fromScale(1, 1)})
		t2:Play(); t2.Completed:Wait()
		ringsVisible(true)
		folding = false
	end

	do
		local dragging, start, startPos
		bind(Top.InputBegan, function(i)
			if not isPress(i) then return end
			dragging, start, startPos = true, i.Position, Root.Position
		end)
		bind(UIS.InputEnded, function(i) if isPress(i) then dragging = false end end)
		bind(UIS.InputChanged, function(i)
			if dragging and isMove(i) then
				local d = i.Position - start
				Root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end)
	end

	local function shake()
		local p = Root.Position
		for _, dx in ipairs({-8, 8, -5, 5, 0}) do
			tween(Root, 0.05, {Position = UDim2.new(p.X.Scale, p.X.Offset + dx, p.Y.Scale, p.Y.Offset)})
			task.wait(0.05)
		end
	end

	----------------------------------------------------------------
	-- KEY LOGIC
	----------------------------------------------------------------
	local function checkKey(key)
		if CFG.Validate then
			local ok, res, msg = pcall(CFG.Validate, key)
			if not ok then return false, TXT.Error, true end
			return res and true or false, msg
		end
		if type(CFG.Keys) == "table" then
			for _, k in ipairs(CFG.Keys) do if k == key then return true end end
			return false
		end
		return key ~= ""
	end
	if not CFG.Validate and type(CFG.Keys) ~= "table" then
		warn("[ZenithKey] ยังไม่ได้ตั้ง Validate หรือ Keys: คีย์อะไรก็ผ่าน (ใช้ตอนทดสอบเท่านั้น)")
	end

	local function saveKey(key)
		if not CFG.SaveKey then return end
		pcall(function()
			if makefolder and isfolder and not isfolder("ZenithUI") then makefolder("ZenithUI") end
			if writefile then writefile(KEY_FILE, key) end
		end)
	end
	local function loadSaved()
		if not CFG.SaveKey then return nil end
		local ok, data = pcall(function() if isfile and isfile(KEY_FILE) then return readfile(KEY_FILE) end end)
		data = ok and trim(data) or ""
		return data ~= "" and data or nil
	end

	local function finish(key)
		obj.Passed, obj.Key = true, key
		if CFG.OnSuccess then task.spawn(pcall, CFG.OnSuccess, key) end
	end

	local busy, done = false, false
	local VerifyBtn
	local function verify()
		if busy or done then return end
		local key = trim(Box.Text)
		if key == "" then
			setField("bad"); setStatus(TXT.Empty, "warn"); task.spawn(shake)
			return
		end
		busy = true
		VerifyBtn.SetEnabled(false); VerifyBtn.SetText(TXT.Checking_Btn)
		setStatus(TXT.Checking, "mute")
		local ok, msg, isErr = checkKey(key)
		busy = false
		VerifyBtn.SetEnabled(true); VerifyBtn.SetText(TXT.Verify)
		if ok then
			done = true
			setField("ok"); setStatus(TXT.Ok, "ok")
			saveKey(key)
			task.wait(0.8)
			foldClose()
			Gui:Destroy()
			finish(key)
		else
			setField("bad"); setStatus(msg or TXT.Bad, isErr and "warn" or "bad")
			shake()
		end
	end

	local buttons = {
		{Name = TXT.GetKey, Icon = "zap", Callback = function()
			if CFG.KeyLink == "" then setStatus(TXT.NoLink, "warn") return end
			if copyText(CFG.KeyLink) then setStatus(TXT.Copied, "ok") else setStatus(TXT.CopyFail .. CFG.KeyLink, "warn") end
		end},
	}
	if CFG.Discord and CFG.Discord ~= "" then
		table.insert(buttons, {Name = TXT.Discord, Icon = "users", Callback = function()
			if copyText(CFG.Discord) then setStatus(TXT.DiscordCopied, "ok") else setStatus(TXT.CopyFail .. CFG.Discord, "warn") end
		end})
	end
	table.insert(buttons, {Name = TXT.Verify, Icon = "check", Style = "primary", Callback = verify})
	for i, o in ipairs(buttons) do
		local b = button(o, i, #buttons)
		if o.Name == TXT.Verify and o.Style == "primary" then VerifyBtn = b end
	end
	Box.FocusLost:Connect(function(enter) if enter then task.spawn(verify) end end)

	BtnClose.MouseButton1Click:Connect(function()
		task.spawn(function()
			obj.Closed = true
			foldClose()
			Gui:Destroy()
		end)
	end)

	----------------------------------------------------------------
	-- PUBLIC API
	----------------------------------------------------------------
	function obj:Wait()
		while not obj.Passed and not obj.Closed and Gui.Parent do task.wait(0.1) end
		return obj.Passed, obj.Key
	end
	function obj:Destroy() obj.Closed = true; Gui:Destroy() end
	function obj:SetStatus(text, kind) setStatus(text, kind) end

	-- ถ้ามีคีย์ที่บันทึกไว้และยังใช้ได้ ข้ามหน้าต่างไปเลย
	task.spawn(function()
		local saved = loadSaved()
		if saved then
			local ok = checkKey(saved)
			if ok then
				Gui:Destroy()
				finish(saved)
				return
			end
		end
		if Gui.Parent then foldOpen() end
	end)

	return obj
end

return Module
