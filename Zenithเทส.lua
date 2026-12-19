--[[
	Zenith Lite UI Library v2.0 (Built from scratch)
	- Clean Studio Design (single outer group card + flat hairline-divided rows)
	- 2 Switchable UI Styles: "Studio" (3 dots + icon+text tabs) / "Icons" (^ — × + icon-only tabs)
	- Auto-hide Tab Bar on scroll down, auto-reveal on scroll up
	- Big Centered Modal Picker (Visual Card Grid) with Search, Select All, Clear All, Done
	- 4 Built-in Themes: Classic, Halloween, Christmas, Hacker + Live Accent Color Dots
	- Built-in Window:AddHome() & Window:AddSettings() + Local Config / Auto-load
	- Safe Live ESP Preview widget for Visuals tab
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer
local TOUCH = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function new(cls, props, kids)
	local o = Instance.new(cls)
	for k, v in pairs(props or {}) do o[k] = v end
	for _, c in ipairs(kids or {}) do c.Parent = o end
	return o
end
local function corner(r) return new("UICorner", {CornerRadius = UDim.new(0, r)}) end
local function stroke(col, th, tr) return new("UIStroke", {Color = col, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}) end
local function pad(l, r, t, b) return new("UIPadding", {PaddingLeft = UDim.new(0, l), PaddingRight = UDim.new(0, r or l), PaddingTop = UDim.new(0, t or l), PaddingBottom = UDim.new(0, b or t or l)}) end
local function tw(o, t, props, style)
	local tr = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	tr:Play()
	return tr
end
local function sans(w) return Font.new("rbxasset://fonts/families/GothamSSm.json", w or Enum.FontWeight.Medium) end
local function mono(w) return Font.new("rbxasset://fonts/families/RobotoMono.json", w or Enum.FontWeight.Medium) end

-- Lucide 48px sprite sheets
local LUCIDE = {
	["home"] = {16898613509, 820, 147}, ["users"] = {16898613869, 967, 98}, ["eye"] = {16898613353, 771, 563},
	["bot"] = {16898612819, 869, 98}, ["sparkles"] = {16898613777, 918, 49}, ["swords"] = {16898613777, 967, 759},
	["settings"] = {16898613777, 771, 257}, ["search"] = {16898613699, 918, 857}, ["gamepad-2"] = {16898613353, 710, 967},
	["chevron-down"] = {16898612819, 196, 918}, ["chevron-up"] = {16898612819, 710, 918}, ["chevron-right"] = {16898612819, 869, 759},
	["play"] = {16898613699, 918, 257}, ["zap"] = {16898613869, 918, 906}, ["rotate-ccw"] = {16898613699, 967, 355},
	["sliders-horizontal"] = {16898613777, 820, 355}, ["crosshair"] = {16898613044, 453, 869}, ["shield"] = {16898613777, 869, 0},
	["refresh-cw"] = {16898613699, 404, 869}, ["mouse-pointer-click"] = {16898613613, 771, 710}, ["power"] = {16898613699, 820, 147},
	["target"] = {16898613869, 514, 771}, ["snowflake"] = {16898613777, 771, 661}, ["palette"] = {16898613613, 453, 918},
	["check"] = {16898612819, 710, 869}, ["x"] = {16898613869, 869, 906}, ["info"] = {16898613509, 612, 869},
	["bell"] = {16898612819, 820, 257}, ["star"] = {16898613777, 967, 147}, ["circle-help"] = {16898613044, 820, 257},
	["list"] = {16898613509, 869, 808}, ["book-open"] = {16898612819, 820, 355},
}

local function makeIcon(parent, name, size, color, pos, ap)
	local d = LUCIDE[name] or LUCIDE["list"]
	return new("ImageLabel", {
		Size = UDim2.fromOffset(size, size),
		Position = pos or UDim2.fromOffset(0, 0),
		AnchorPoint = ap or Vector2.new(0, 0),
		BackgroundTransparency = 1,
		Image = "rbxassetid://" .. d[1],
		ImageRectSize = Vector2.new(48, 48),
		ImageRectOffset = Vector2.new(d[2], d[3]),
		ImageColor3 = color or rgb(200, 200, 208),
		Parent = parent,
	})
end

-- Exact 4 Built-in Themes matching our web preview
local THEMES = {
	Classic = {
		win = rgb(12, 14, 17), top = rgb(16, 18, 22), card = rgb(20, 22, 27), cardTr = 0.25,
		line = rgb(44, 48, 56), lineSoft = rgb(34, 38, 45), tabOn = rgb(28, 32, 40),
		text = rgb(243, 244, 246), sub = rgb(158, 166, 179), mute = rgb(97, 105, 118),
		accent = rgb(229, 231, 235), accentFg = rgb(11, 13, 16), ok = rgb(52, 211, 153),
		off = rgb(48, 52, 60),
	},
	Halloween = {
		win = rgb(18, 14, 26), top = rgb(22, 17, 32), card = rgb(26, 20, 38), cardTr = 0.25,
		line = rgb(78, 54, 92), lineSoft = rgb(54, 38, 66), tabOn = rgb(44, 30, 56),
		text = rgb(250, 245, 255), sub = rgb(184, 168, 207), mute = rgb(118, 102, 143),
		accent = rgb(251, 146, 60), accentFg = rgb(28, 13, 3), ok = rgb(74, 222, 128),
		off = rgb(58, 44, 72),
	},
	Christmas = {
		win = rgb(14, 23, 20), top = rgb(17, 27, 24), card = rgb(20, 32, 28), cardTr = 0.25,
		line = rgb(56, 84, 74), lineSoft = rgb(40, 62, 54), tabOn = rgb(30, 46, 40),
		text = rgb(242, 251, 246), sub = rgb(158, 189, 176), mute = rgb(93, 126, 112),
		accent = rgb(243, 210, 122), accentFg = rgb(26, 21, 6), ok = rgb(74, 222, 128),
		off = rgb(46, 64, 57),
	},
	Hacker = {
		win = rgb(7, 15, 10), top = rgb(9, 19, 13), card = rgb(12, 25, 17), cardTr = 0.22,
		line = rgb(34, 92, 56), lineSoft = rgb(22, 62, 38), tabOn = rgb(18, 42, 28),
		text = rgb(236, 253, 245), sub = rgb(134, 239, 172), mute = rgb(66, 130, 90),
		accent = rgb(34, 197, 94), accentFg = rgb(3, 21, 9), ok = rgb(74, 222, 128),
		off = rgb(26, 56, 38),
	},
}
local THEME_ORDER = {"Classic", "Halloween", "Christmas", "Hacker"}
local ACCENT_DOTS = {
	rgb(216, 180, 254), rgb(96, 165, 250), rgb(52, 211, 153),
	rgb(243, 210, 122), rgb(251, 146, 60), rgb(244, 114, 182), rgb(229, 231, 235),
}

local Library = {
	Version = "2.0.0",
	Themes = THEMES,
	Icons = LUCIDE,
}

local function safeParent()
	local ok, h = pcall(function() return gethui and gethui() end)
	if ok and h then return h end
	local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
	if ok2 and cg then return cg end
	return LP:WaitForChild("PlayerGui")
end

-- Local FS helpers (safe on any executor)
local function fsOk() return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function" end
local function ensureFolder(dir)
	if type(isfolder) == "function" and type(makefolder) == "function" then
		pcall(function() if not isfolder(dir) then makefolder(dir) end end)
	end
end

function Library:CreateWindow(opts)
	opts = opts or {}
	local CFG = {
		Title = opts.Title or "ZENITH",
		Badge = opts.Badge or "Lite",
		Brand = opts.Brand or "Zenith Lite",
		Folder = opts.Folder or "ZenithLite",
		Theme = THEMES[opts.Theme] and opts.Theme or "Classic",
		Style = (opts.Style == "Icons" or opts.Style == "icons") and "Icons" or "Studio",
		ToggleKey = opts.ToggleKey or Enum.KeyCode.RightControl,
	}
	ensureFolder(CFG.Folder)

	local C = {}
	for k, v in pairs(THEMES[CFG.Theme]) do C[k] = v end

	local UI = {
		theme = CFG.Theme,
		style = CFG.Style, -- "Studio" | "Icons"
		tabNames = (CFG.Style == "Studio"),
		autoHide = true,
		tabsHidden = false,
		shaded = false,
		hidden = false,
		armedClose = false,
		flags = {},
		flagSetters = {},
		themeListeners = {},
		autoload = "",
		autosave = true,
		tab = nil,
		conns = {},
		searchOpen = false,
	}

	local function bind(sig, fn)
		local c = sig:Connect(fn)
		table.insert(UI.conns, c)
		return c
	end
	local function onTheme(fn)
		table.insert(UI.themeListeners, fn)
	end
	local function notifyTheme()
		for _, fn in ipairs(UI.themeListeners) do pcall(fn) end
	end

	-- Root ScreenGui
	local Gui = new("ScreenGui", {
		Name = "ZenithLite_" .. HttpService:GenerateGUID(false):sub(1, 6),
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		Parent = safeParent(),
	})

	local W, H = TOUCH and 580 or 720, TOUCH and 360 or 470
	local TOP_H, NAV_H, FOOT_H = 48, 40, 34

	local Root = new("Frame", {
		Name = "Root", Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = C.win, BorderSizePixel = 0,
		ClipsDescendants = true, Parent = Gui,
	}, {corner(16), stroke(C.line, 1, 0.15)})
	local rootStroke = Root:FindFirstChildOfClass("UIStroke")
	local Scale = new("UIScale", {Scale = 1, Parent = Root})
	do
		local cam = workspace.CurrentCamera
		if cam then
			local vp = cam.ViewportSize
			local fit = math.min((vp.X - 24) / W, (vp.Y - 24) / H, 1)
			Scale.Scale = math.clamp(fit, 0.62, 1)
		end
	end

	-- Ambient top glow strip (for Halloween/Christmas/Hacker)
	local TopGlow = new("Frame", {
		Size = UDim2.new(1, 0, 0, 2), Position = UDim2.fromOffset(0, 0),
		BackgroundColor3 = C.accent, BackgroundTransparency = 0.65, BorderSizePixel = 0, ZIndex = 20, Parent = Root,
	})

	-- Dragging via header
	local Header = new("Frame", {
		Name = "Header", Size = UDim2.new(1, 0, 0, TOP_H), BackgroundColor3 = C.top,
		BorderSizePixel = 0, ZIndex = 10, Parent = Root,
	})
	do
		local dragOn, dragStart, startPos
		Header.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragOn, dragStart, startPos = true, i.Position, Root.Position
			end
		end)
		bind(UserInputService.InputChanged, function(i)
			if dragOn and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				local d = i.Position - dragStart
				Root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X / Scale.Scale, startPos.Y.Scale, startPos.Y.Offset + d.Y / Scale.Scale)
			end
		end)
		bind(UserInputService.InputEnded, function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragOn = false
			end
		end)
	end

	-- Brand Logo + Wordmark + Lite Badge
	local Brand = new("Frame", {Size = UDim2.fromOffset(220, TOP_H), Position = UDim2.fromOffset(18, 0), BackgroundTransparency = 1, Parent = Header})
	local LogoBox = new("Frame", {
		Size = UDim2.fromOffset(24, 24), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
		BackgroundColor3 = C.tabOn, BorderSizePixel = 0, Parent = Brand,
	}, {corner(7), stroke(C.accent, 1, 0.55)})
	local logoLbl = new("TextLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = CFG.Title:sub(1, 1),
		FontFace = mono(Enum.FontWeight.Bold), TextSize = 13, TextColor3 = C.accent, Parent = LogoBox,
	})
	local brandLbl = new("TextLabel", {
		Size = UDim2.fromOffset(0, TOP_H), AutomaticSize = Enum.AutomaticSize.X, Position = UDim2.fromOffset(33, 0),
		BackgroundTransparency = 1, Text = CFG.Title, FontFace = sans(Enum.FontWeight.Bold), TextSize = 14,
		TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Parent = Brand,
	})
	local Badge = new("Frame", {
		Size = UDim2.fromOffset(0, 17), AutomaticSize = Enum.AutomaticSize.X, AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 102, 0.5, 0), BackgroundColor3 = C.accent, BorderSizePixel = 0, Parent = Brand,
	}, {corner(999), pad(7, 7, 0, 0)})
	local badgeLbl = new("TextLabel", {
		Size = UDim2.fromOffset(0, 17), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1,
		Text = CFG.Badge, FontFace = sans(Enum.FontWeight.Bold), TextSize = 9, TextColor3 = C.accentFg, Parent = Badge,
	})
	task.defer(function()
		Badge.Position = UDim2.new(0, 33 + brandLbl.AbsoluteSize.X / Scale.Scale + 8, 0.5, 0)
	end)

	-- Header Right Controls (supports BOTH "Studio" 3 dots and "Icons" ^ — ×)
	local Ctrl = {}
	do
		local sz = TOUCH and 30 or 26
		local function mkBtn(fromR, icName, dotCol, isBar)
			local b = new("TextButton", {
				Size = UDim2.fromOffset(sz, sz), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -fromR, 0.5, 0),
				BackgroundColor3 = rgb(255, 255, 255), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = Header,
			}, {corner(7)})
			local dot = dotCol and new("Frame", {
				Size = UDim2.fromOffset(10, 10), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
				BackgroundColor3 = dotCol, BorderSizePixel = 0, Parent = b,
			}, {corner(999)}) or nil
			local vis
			if isBar then
				vis = new("Frame", {
					Size = UDim2.fromOffset(11, 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
					BackgroundColor3 = C.sub, BorderSizePixel = 0, Parent = b,
				}, {corner(999)})
			elseif icName then
				vis = makeIcon(b, icName, 15, C.sub, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
			end
			b.MouseEnter:Connect(function() tw(b, 0.12, {BackgroundTransparency = 0.92}) end)
			b.MouseLeave:Connect(function() tw(b, 0.12, {BackgroundTransparency = 1}) end)
			return {btn = b, dot = dot, vis = vis, isBar = isBar}
		end
		Ctrl.close = mkBtn(24, "x", rgb(239, 68, 68), false)
		Ctrl.min = mkBtn(24 + sz + 2, nil, rgb(245, 158, 11), true)
		Ctrl.shade = mkBtn(24 + (sz + 2) * 2, "chevron-up", rgb(34, 197, 94), false)
		Ctrl.gear = mkBtn(24 + (sz + 2) * 3 + 10, "settings", nil, false)
		Ctrl.search = mkBtn(24 + (sz + 2) * 4 + 10, "search", nil, false)
		Ctrl.searchBox = new("TextBox", {
			Size = UDim2.fromOffset(0, 26), AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -(24 + (sz + 2) * 5 + 14), 0.5, 0),
			BackgroundColor3 = C.win, TextColor3 = C.text, PlaceholderColor3 = C.mute,
			Text = "", PlaceholderText = "Search...", FontFace = sans(Enum.FontWeight.Medium), TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Visible = false,
			ClipsDescendants = true, BorderSizePixel = 0, Parent = Header,
		}, {corner(7), stroke(C.line, 1, 0.2), pad(8, 8, 0, 0)})
	end

	local function applyStyle(mode)
		UI.style = (mode == "Icons" or mode == "icons") and "Icons" or "Studio"
		local dots = (UI.style == "Studio")
		for _, k in ipairs({"close", "min", "shade"}) do
			local c = Ctrl[k]
			if c.dot then c.dot.Visible = dots end
			if c.vis then c.vis.Visible = not dots end
		end
	end
	applyStyle(UI.style)

	-- Tab Bar (with Auto-Hide on Scroll!)
	local NavHolder = new("Frame", {
		Name = "NavHolder", Size = UDim2.new(1, 0, 0, NAV_H), Position = UDim2.fromOffset(0, TOP_H),
		BackgroundColor3 = C.top, BackgroundTransparency = 0.35, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 9, Parent = Root,
	})
	local NavLine = new("Frame", {
		Size = UDim2.new(1, 0, 0, 1), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
		BackgroundColor3 = C.lineSoft, BorderSizePixel = 0, Parent = NavHolder,
	})
	local NavScroll = new("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
		ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X, Parent = NavHolder,
	}, {
		pad(18, 18, 5, 5),
		new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}),
	})

	-- Content Host
	local Content = new("Frame", {
		Name = "Content", Size = UDim2.new(1, 0, 1, -(TOP_H + NAV_H + FOOT_H)),
		Position = UDim2.fromOffset(0, TOP_H + NAV_H), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 5, Parent = Root,
	})

	-- Footer with Real Roblox Avatar + Username
	local Foot = new("Frame", {
		Name = "Footer", Size = UDim2.new(1, 0, 0, FOOT_H), AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1), BackgroundColor3 = C.top, BorderSizePixel = 0, ZIndex = 9, Parent = Root,
	})
	local FootLine = new("Frame", {Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.lineSoft, BorderSizePixel = 0, Parent = Foot})
	local AvaImg = new("ImageLabel", {
		Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 18, 0.5, 0),
		BackgroundColor3 = C.tabOn, BorderSizePixel = 0, Parent = Foot,
	}, {corner(999)})
	task.spawn(function()
		local ok, url = pcall(function() return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48) end)
		if ok and url then AvaImg.Image = url end
	end)
	local footUser = new("TextLabel", {
		Size = UDim2.fromOffset(220, FOOT_H), Position = UDim2.fromOffset(44, 0), BackgroundTransparency = 1,
		Text = LP.DisplayName, FontFace = sans(Enum.FontWeight.SemiBold), TextSize = 11, TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left, Parent = Foot,
	})
	local footRight = new("TextLabel", {
		Size = UDim2.fromOffset(240, FOOT_H), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 0),
		BackgroundTransparency = 1, Text = CFG.Brand .. " · " .. CFG.ToggleKey.Name,
		FontFace = mono(Enum.FontWeight.Medium), TextSize = 10, TextColor3 = C.mute,
		TextXAlignment = Enum.TextXAlignment.Right, Parent = Foot,
	})

	-- Floating Reopen Button when minimized
	local Reopen = new("TextButton", {
		Size = UDim2.fromOffset(42, 42), Position = UDim2.new(0, 18, 0.5, -21),
		BackgroundColor3 = C.card, Text = CFG.Title:sub(1, 1), FontFace = mono(Enum.FontWeight.Bold),
		TextSize = 16, TextColor3 = C.accent, Visible = false, AutoButtonColor = false, Parent = Gui,
	}, {corner(999), stroke(C.accent, 1.5, 0.35)})
	Reopen.MouseButton1Click:Connect(function()
		UI.hidden = false
		Root.Visible = true
		Reopen.Visible = false
	end)

	-- Auto-hide TabBar Helper
	local function setTabsHidden(hide)
		if not UI.autoHide then hide = false end
		if UI.tabsHidden == hide then return end
		UI.tabsHidden = hide
		local nh = hide and 0 or NAV_H
		local cy = TOP_H + nh
		tw(NavHolder, 0.22, {Size = UDim2.new(1, 0, 0, nh)})
		tw(Content, 0.22, {Position = UDim2.fromOffset(0, cy), Size = UDim2.new(1, 0, 1, -(cy + FOOT_H))})
	end

	-- Tooltip
	local Tip = new("Frame", {
		Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY, BackgroundColor3 = C.card,
		BorderSizePixel = 0, ZIndex = 400, Visible = false, Parent = Gui,
	}, {corner(8), stroke(C.line, 1, 0.1), pad(9, 9, 5, 5)})
	local TipLbl = new("TextLabel", {
		Size = UDim2.fromOffset(0, 0), AutomaticSize = Enum.AutomaticSize.XY, BackgroundTransparency = 1,
		Text = "", FontFace = sans(Enum.FontWeight.Medium), TextSize = 11, TextColor3 = C.text, Parent = Tip,
	})
	local function showTip(anchor, txt)
		TipLbl.Text = txt
		Tip.Visible = true
		task.defer(function()
			local p = anchor.AbsolutePosition
			local s = anchor.AbsoluteSize
			Tip.Position = UDim2.fromOffset(math.max(8, p.X + s.X / 2 - Tip.AbsoluteSize.X / 2), p.Y + s.Y + 6)
		end)
	end
	local function hideTip() Tip.Visible = false end

	-- Toast Notify
	local ToastHost = new("Frame", {
		Size = UDim2.fromOffset(240, 0), AutomaticSize = Enum.AutomaticSize.Y, AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16), BackgroundTransparency = 1, ZIndex = 500, Parent = Gui,
	}, {new("UIListLayout", {Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder})})
	local function notify(o)
		o = o or {}
		local f = new("CanvasGroup", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.card,
			BorderSizePixel = 0, GroupTransparency = 1, Parent = ToastHost,
		}, {corner(10), stroke(C.accent, 1, 0.55), pad(12, 12, 9, 10)})
		local lay = new("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = f})
		new("TextLabel", {
			LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = o.Title or CFG.Brand,
			FontFace = sans(Enum.FontWeight.Bold), TextSize = 12, TextColor3 = C.accent, TextXAlignment = Enum.TextXAlignment.Left, Parent = f,
		})
		if o.Content then
			new("TextLabel", {
				LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
				Text = o.Content, FontFace = sans(Enum.FontWeight.Regular), TextSize = 11, TextColor3 = C.sub,
				TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Parent = f,
			})
		end
		tw(f, 0.22, {GroupTransparency = 0})
		task.delay(o.Duration or 2.8, function()
			tw(f, 0.25, {GroupTransparency = 1})
			task.wait(0.28)
			pcall(function() f:Destroy() end)
		end)
	end

	-- BIG CENTERED MODAL PICKER (Design 05: Visual Card Grid!)
	local ModalBg = new("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(4, 6, 10), BackgroundTransparency = 1,
		Text = "", AutoButtonColor = false, Visible = false, ZIndex = 300, Parent = Root,
	})
	local ModalCard = new("Frame", {
		Size = UDim2.fromOffset(math.min(500, W - 40), math.min(390, H - 40)), AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.52), BackgroundColor3 = C.card, BorderSizePixel = 0, ZIndex = 301, Parent = ModalBg,
	}, {corner(16), stroke(C.line, 1, 0.08), pad(14, 14, 14, 14)})
	local modalScale = new("UIScale", {Scale = 0.94, Parent = ModalCard})
	local modalTitle = new("TextLabel", {
		Size = UDim2.new(1, -120, 0, 24), BackgroundTransparency = 1, Text = "Select",
		FontFace = sans(Enum.FontWeight.Bold), TextSize = 15, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Parent = ModalCard,
	})
	local modalCount = new("TextLabel", {
		Size = UDim2.fromOffset(72, 20), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -34, 0, 2),
		BackgroundColor3 = C.tabOn, Text = "0/0", FontFace = mono(Enum.FontWeight.Bold), TextSize = 10,
		TextColor3 = C.accent, Parent = ModalCard,
	}, {corner(999), stroke(C.accent, 1, 0.55)})
	local modalClose = new("TextButton", {
		Size = UDim2.fromOffset(26, 26), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, -1),
		BackgroundColor3 = C.tabOn, Text = "×", FontFace = sans(Enum.FontWeight.Bold), TextSize = 16,
		TextColor3 = C.sub, AutoButtonColor = false, Parent = ModalCard,
	}, {corner(8)})
	local modalSearch = new("TextBox", {
		Size = UDim2.new(1, 0, 0, 32), Position = UDim2.fromOffset(0, 32),
		BackgroundColor3 = C.win, TextColor3 = C.text, PlaceholderColor3 = C.mute,
		Text = "", PlaceholderText = "Search items...", FontFace = sans(Enum.FontWeight.Medium), TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, BorderSizePixel = 0, Parent = ModalCard,
	}, {corner(9), stroke(C.line, 1, 0.2), pad(10, 10, 0, 0)})
	local modalScroll = new("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, -114), Position = UDim2.fromOffset(0, 72),
		BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, Parent = ModalCard,
	}, {
		new("UIGridLayout", {CellSize = UDim2.new(0.5, -5, 0, 58), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder}),
		pad(1, 4, 2, 4),
	})
	local modalFoot = new("Frame", {
		Size = UDim2.new(1, 0, 0, 32), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
		BackgroundTransparency = 1, Parent = ModalCard,
	}, {new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder})})
	local btnAll = new("TextButton", {
		LayoutOrder = 1, Size = UDim2.new(0.33, -5, 1, 0), BackgroundColor3 = C.tabOn, Text = "Select All",
		FontFace = sans(Enum.FontWeight.SemiBold), TextSize = 11, TextColor3 = C.text, AutoButtonColor = false, Parent = modalFoot,
	}, {corner(8), stroke(C.line, 1, 0.3)})
	local btnClr = new("TextButton", {
		LayoutOrder = 2, Size = UDim2.new(0.33, -5, 1, 0), BackgroundColor3 = C.tabOn, Text = "Clear All",
		FontFace = sans(Enum.FontWeight.SemiBold), TextSize = 11, TextColor3 = C.sub, AutoButtonColor = false, Parent = modalFoot,
	}, {corner(8), stroke(C.line, 1, 0.3)})
	local btnDone = new("TextButton", {
		LayoutOrder = 3, Size = UDim2.new(0.34, -5, 1, 0), BackgroundColor3 = C.accent, Text = "Done",
		FontFace = sans(Enum.FontWeight.Bold), TextSize = 11, TextColor3 = C.accentFg, AutoButtonColor = false, Parent = modalFoot,
	}, {corner(8)})

	local modalState = {open = false, onClose = nil}
	local function closeModal()
		if not modalState.open then return end
		modalState.open = false
		tw(ModalBg, 0.16, {BackgroundTransparency = 1})
		tw(modalScale, 0.16, {Scale = 0.94})
		task.delay(0.17, function()
			if not modalState.open then ModalBg.Visible = false end
		end)
		if modalState.onClose then modalState.onClose() end
	end
	ModalBg.MouseButton1Click:Connect(closeModal)
	modalClose.MouseButton1Click:Connect(closeModal)
	btnDone.MouseButton1Click:Connect(closeModal)

	local function openModal(cfg)
		modalState.open = true
		modalState.onClose = cfg.OnClose
		modalTitle.Text = cfg.Title or "Select"
		modalSearch.Text = ""
		ModalBg.BackgroundColor3 = rgb(4, 6, 10)
		ModalCard.BackgroundColor3 = C.card
		modalSearch.BackgroundColor3 = C.win
		modalSearch.TextColor3 = C.text
		btnAll.Visible = not not cfg.Multi
		btnClr.Visible = not not cfg.Multi
		btnDone.Size = cfg.Multi and UDim2.new(0.34, -5, 1, 0) or UDim2.fromScale(1, 1)
		btnDone.BackgroundColor3 = C.accent
		btnDone.TextColor3 = C.accentFg
		modalCount.TextColor3 = C.accent

		local selected = {}
		if cfg.Multi then
			for _, v in ipairs(cfg.Selected or {}) do selected[v] = true end
		elseif cfg.Selected ~= nil then
			selected[cfg.Selected] = true
		end

		local function emit()
			if cfg.Multi then
				local out = {}
				for _, opt in ipairs(cfg.Options or {}) do
					local nm = type(opt) == "table" and opt.Name or tostring(opt)
					if selected[nm] then table.insert(out, nm) end
				end
				modalCount.Text = #out .. "/" .. #(cfg.Options or {})
				if cfg.OnChange then cfg.OnChange(out) end
			else
				modalCount.Text = "1 select"
			end
		end

		local function rebuildCards()
			for _, ch in ipairs(modalScroll:GetChildren()) do
				if ch:IsA("TextButton") then ch:Destroy() end
			end
			local q = modalSearch.Text:lower()
			local order = 0
			for _, opt in ipairs(cfg.Options or {}) do
				local nm = type(opt) == "table" and opt.Name or tostring(opt)
				local desc = type(opt) == "table" and opt.Desc or "Option"
				local ic = type(opt) == "table" and opt.Icon or "star"
				if q == "" or nm:lower():find(q, 1, true) or desc:lower():find(q, 1, true) then
					order += 1
					local on = not not selected[nm]
					local card = new("TextButton", {
						LayoutOrder = order, BackgroundColor3 = on and C.tabOn or C.win,
						BorderSizePixel = 0, Text = "", AutoButtonColor = false, Parent = modalScroll,
					}, {corner(11), stroke(on and C.accent or C.line, 1, on and 0.15 or 0.4)})
					local icoBox = new("Frame", {
						Size = UDim2.fromOffset(26, 26), Position = UDim2.fromOffset(9, 9),
						BackgroundColor3 = on and C.accent or C.tabOn, BorderSizePixel = 0, Parent = card,
					}, {corner(7)})
					makeIcon(icoBox, ic, 13, on and C.accentFg or C.sub, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
					new("TextLabel", {
						Size = UDim2.new(1, -46, 0, 18), Position = UDim2.fromOffset(42, 8), BackgroundTransparency = 1,
						Text = nm, FontFace = sans(Enum.FontWeight.Bold), TextSize = 12, TextColor3 = C.text,
						TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card,
					})
					new("TextLabel", {
						Size = UDim2.new(1, -46, 0, 16), Position = UDim2.fromOffset(42, 26), BackgroundTransparency = 1,
						Text = desc, FontFace = sans(Enum.FontWeight.Regular), TextSize = 10, TextColor3 = C.mute,
						TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card,
					})
					card.MouseButton1Click:Connect(function()
						if cfg.Multi then
							selected[nm] = not selected[nm]
							emit()
							rebuildCards()
						else
							selected = {[nm] = true}
							if cfg.OnChange then cfg.OnChange(nm) end
							closeModal()
						end
					end)
				end
			end
		end

		local sConn, aConn, cConn
		sConn = modalSearch:GetPropertyChangedSignal("Text"):Connect(rebuildCards)
		aConn = btnAll.MouseButton1Click:Connect(function()
			for _, opt in ipairs(cfg.Options or {}) do
				local nm = type(opt) == "table" and opt.Name or tostring(opt)
				selected[nm] = true
			end
			emit()
			rebuildCards()
		end)
		cConn = btnClr.MouseButton1Click:Connect(function()
			selected = {}
			emit()
			rebuildCards()
		end)
		modalState.onClose = function()
			if sConn then sConn:Disconnect() end
			if aConn then aConn:Disconnect() end
			if cConn then cConn:Disconnect() end
			if cfg.OnClose then cfg.OnClose() end
		end

		emit()
		rebuildCards()
		ModalBg.Visible = true
		tw(ModalBg, 0.18, {BackgroundTransparency = 0.42})
		tw(modalScale, 0.22, {Scale = 1})
	end

	-- Theme Switcher
	local function setTheme(name)
		if not THEMES[name] then return end
		UI.theme = name
		for k, v in pairs(THEMES[name]) do C[k] = v end
		Root.BackgroundColor3 = C.win
		rootStroke.Color = C.line
		Header.BackgroundColor3 = C.top
		NavHolder.BackgroundColor3 = C.top
		NavLine.BackgroundColor3 = C.lineSoft
		Foot.BackgroundColor3 = C.top
		FootLine.BackgroundColor3 = C.lineSoft
		LogoBox.BackgroundColor3 = C.tabOn
		logoLbl.TextColor3 = C.accent
		brandLbl.TextColor3 = C.text
		Badge.BackgroundColor3 = C.accent
		badgeLbl.TextColor3 = C.accentFg
		TopGlow.BackgroundColor3 = C.accent
		footUser.TextColor3 = C.text
		footRight.TextColor3 = C.mute
		Reopen.BackgroundColor3 = C.card
		Reopen.TextColor3 = C.accent
		notifyTheme()
	end
	local function setAccent(col)
		C.accent = col
		LogoBox:FindFirstChildOfClass("UIStroke").Color = col
		logoLbl.TextColor3 = col
		Badge.BackgroundColor3 = col
		TopGlow.BackgroundColor3 = col
		Reopen.TextColor3 = col
		notifyTheme()
	end

	-- Window Header Button Actions
	Ctrl.shade.btn.MouseButton1Click:Connect(function()
		UI.shaded = not UI.shaded
		NavHolder.Visible = not UI.shaded
		Content.Visible = not UI.shaded
		Foot.Visible = not UI.shaded
		tw(Root, 0.22, {Size = UDim2.fromOffset(W, UI.shaded and TOP_H or H)})
	end)
	Ctrl.min.btn.MouseButton1Click:Connect(function()
		UI.hidden = true
		Root.Visible = false
		Reopen.Visible = true
	end)
	Ctrl.close.btn.MouseButton1Click:Connect(function()
		if not UI.armedClose then
			UI.armedClose = true
			notify{Title = "Confirm Close", Content = "Tap close again to unload UI", Duration = 2}
			task.delay(2.2, function() UI.armedClose = false end)
		else
			Gui:Destroy()
		end
	end)
	bind(UserInputService.InputBegan, function(i, gp)
		if gp then return end
		if i.KeyCode == CFG.ToggleKey then
			UI.hidden = not UI.hidden
			Root.Visible = not UI.hidden
		end
	end)

	-- Local Config Save / Load / Delete / Auto-load
	local function cfgPath(name) return CFG.Folder .. "/" .. tostring(name) .. ".json" end
	local function metaPath() return CFG.Folder .. "/_meta.json" end
	local function saveMeta()
		if not fsOk() then return end
		pcall(writefile, metaPath(), HttpService:JSONEncode({autoload = UI.autoload, autosave = UI.autosave, theme = UI.theme, style = UI.style}))
	end
	local function loadMeta()
		if not fsOk() then return end
		pcall(function()
			if isfile(metaPath()) then
				local d = HttpService:JSONDecode(readfile(metaPath()))
				if type(d) == "table" then
					UI.autoload = d.autoload or ""
					if d.autosave ~= nil then UI.autosave = d.autosave end
					if d.theme and THEMES[d.theme] then setTheme(d.theme) end
					if d.style then applyStyle(d.style); UI.tabNames = (d.style == "Studio") end
				end
			end
		end)
	end
	local function saveConfig(name)
		if not fsOk() then return false end
		local ok = pcall(writefile, cfgPath(name), HttpService:JSONEncode(UI.flags))
		return ok
	end
	local function loadConfig(name)
		if not fsOk() then return false end
		local ok, raw = pcall(function() return isfile(cfgPath(name)) and readfile(cfgPath(name)) or nil end)
		if not ok or not raw then return false end
		local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
		if not ok2 or type(data) ~= "table" then return false end
		for k, v in pairs(data) do
			UI.flags[k] = v
			if UI.flagSetters[k] then pcall(UI.flagSetters[k], v) end
		end
		return true
	end
	local function listConfigs()
		if type(listfiles) ~= "function" then return {"default"} end
		local out = {}
		pcall(function()
			for _, fp in ipairs(listfiles(CFG.Folder)) do
				local nm = fp:match("([^/\\]+)%.json$")
				if nm and nm ~= "_meta" then table.insert(out, nm) end
			end
		end)
		if #out == 0 then table.insert(out, "default") end
		return out
	end

	-- Tab & Page System
	local Tabs, Pages, TabOrder = {}, {}, {}
	local function paintTabs()
		for n, t in pairs(Tabs) do
			local on = (n == UI.tab)
			tw(t.btn, 0.16, {BackgroundTransparency = on and 0 or 1, BackgroundColor3 = C.tabOn})
			tw(t.ico, 0.16, {ImageColor3 = on and C.accent or C.sub})
			t.lbl.TextColor3 = on and C.text or C.sub
			t.st.Color = C.accent
			t.st.Transparency = on and 0.45 or 1
		end
	end
	local function rebuildTabs()
		for n, t in pairs(Tabs) do
			if UI.tabNames then
				t.btn.Size = UDim2.fromOffset(0, 28)
				t.btn.AutomaticSize = Enum.AutomaticSize.X
				t.ico.AnchorPoint = Vector2.new(0, 0.5)
				t.ico.Position = UDim2.new(0, -20, 0.5, 0)
				t.lbl.Visible = true
				t.pad.PaddingLeft = UDim.new(0, 30)
				t.pad.PaddingRight = UDim.new(0, 12)
			else
				t.btn.AutomaticSize = Enum.AutomaticSize.None
				t.btn.Size = UDim2.fromOffset(34, 28)
				t.ico.AnchorPoint = Vector2.new(0.5, 0.5)
				t.ico.Position = UDim2.fromScale(0.5, 0.5)
				t.lbl.Visible = false
				t.pad.PaddingLeft = UDim.new(0, 0)
				t.pad.PaddingRight = UDim.new(0, 0)
			end
		end
		paintTabs()
	end
	onTheme(paintTabs)

	local function selectTab(name)
		if not Tabs[name] then return end
		UI.tab = name
		setTabsHidden(false)
		for n, p in pairs(Pages) do p.Holder.Visible = (n == name) end
		paintTabs()
	end
	Ctrl.gear.btn.MouseButton1Click:Connect(function()
		if Pages["Settings"] then selectTab("Settings") end
	end)

	-- Section / Component Builder (Single clean outer card + flat hairline-divided rows!)
	local function makeSection(parent, title, icName, order)
		local collapsed = false
		local card = new("Frame", {
			LayoutOrder = order, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = C.card, BackgroundTransparency = C.cardTr, BorderSizePixel = 0, Parent = parent,
		}, {corner(12), stroke(C.line, 1, 0.35), pad(13, 13, 11, 8)})
		local cardSt = card:FindFirstChildOfClass("UIStroke")
		onTheme(function()
			card.BackgroundColor3 = C.card
			cardSt.Color = C.line
		end)
		new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0), Parent = card})

		local head = new("TextButton", {
			LayoutOrder = 0, Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = card,
		})
		local hIco = makeIcon(head, icName or "list", 13, C.accent, UDim2.new(0, 0, 0.5, 0), Vector2.new(0, 0.5))
		local hLbl = new("TextLabel", {
			Size = UDim2.new(1, -48, 1, 0), Position = UDim2.fromOffset(20, 0), BackgroundTransparency = 1,
			Text = title, FontFace = sans(Enum.FontWeight.SemiBold), TextSize = 12, TextColor3 = C.text,
			TextXAlignment = Enum.TextXAlignment.Left, Parent = head,
		})
		local chev = makeIcon(head, "chevron-down", 13, C.mute, UDim2.new(1, -14, 0.5, 0), Vector2.new(0.5, 0.5))
		local hLine = new("Frame", {
			Size = UDim2.new(1, 0, 0, 1), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
			BackgroundColor3 = C.lineSoft, BorderSizePixel = 0, Parent = head,
		})
		local body = new("Frame", {
			LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = card,
		}, {new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0)})})
		onTheme(function()
			hIco.ImageColor3 = C.accent
			hLbl.TextColor3 = C.text
			hLine.BackgroundColor3 = C.lineSoft
		end)
		head.MouseButton1Click:Connect(function()
			collapsed = not collapsed
			body.Visible = not collapsed
			hLine.Visible = not collapsed
			tw(chev, 0.16, {Rotation = collapsed and -90 or 0})
		end)

		local rowN = 0
		local function newRow(h)
			rowN += 1
			local r = new("Frame", {
				LayoutOrder = rowN, Size = UDim2.new(1, 0, 0, h or 36), BackgroundTransparency = 1, Parent = body,
			})
			local sep = new("Frame", {
				Size = UDim2.new(1, 0, 0, 1), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
				BackgroundColor3 = C.lineSoft, BackgroundTransparency = 0.45, BorderSizePixel = 0, Parent = r,
			})
			onTheme(function() sep.BackgroundColor3 = C.lineSoft end)
			return r
		end

		local S = {Frame = card, Body = body}

		function S:Toggle(o)
			local r = newRow(36)
			local lbl = new("TextLabel", {
				Size = UDim2.new(1, -54, 1, 0), BackgroundTransparency = 1, Text = o.Name or "Toggle",
				FontFace = sans(Enum.FontWeight.Medium), TextSize = 11.5, TextColor3 = C.text,
				TextXAlignment = Enum.TextXAlignment.Left, Parent = r,
			})
			local track = new("TextButton", {
				Size = UDim2.fromOffset(36, 19), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
				BackgroundColor3 = C.off, Text = "", AutoButtonColor = false, Parent = r,
			}, {corner(999)})
			local knob = new("Frame", {
				Size = UDim2.fromOffset(13, 13), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
				BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0, Parent = track,
			}, {corner(999)})
			local val = not not o.Default
			local function paint(inst)
				local d = inst and 0 or 0.16
				tw(track, d, {BackgroundColor3 = val and C.accent or C.off})
				tw(knob, d, {Position = val and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)})
				lbl.TextColor3 = C.text
			end
			local function set(v, quiet)
				val = not not v
				if o.Flag then UI.flags[o.Flag] = val end
				paint(false)
				if not quiet and o.Callback then task.spawn(pcall, o.Callback, val) end
			end
			if o.Flag then UI.flags[o.Flag] = val; UI.flagSetters[o.Flag] = function(v) set(v, false) end end
			track.MouseButton1Click:Connect(function() set(not val) end)
			onTheme(function() paint(true) end)
			paint(true)
			return {Set = set, Get = function() return val end}
		end

		function S:Slider(o)
			local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
			local val = math.clamp(o.Default or min, min, max)
			local r = newRow(48)
			local lbl = new("TextLabel", {
				Size = UDim2.new(1, -80, 0, 20), Position = UDim2.fromOffset(0, 5), BackgroundTransparency = 1,
				Text = o.Name or "Slider", FontFace = sans(Enum.FontWeight.Medium), TextSize = 11.5, TextColor3 = C.text,
				TextXAlignment = Enum.TextXAlignment.Left, Parent = r,
			})
			local pill = new("TextLabel", {
				Size = UDim2.fromOffset(62, 18), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 6),
				BackgroundColor3 = C.tabOn, Text = tostring(val) .. (o.Suffix or ""),
				FontFace = mono(Enum.FontWeight.Bold), TextSize = 10, TextColor3 = C.accent, Parent = r,
			}, {corner(6), stroke(C.line, 1, 0.35)})
			local bar = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 4), Position = UDim2.fromOffset(0, 32),
				BackgroundColor3 = C.off, Text = "", AutoButtonColor = false, Parent = r,
			}, {corner(999)})
			local fill = new("Frame", {
				Size = UDim2.fromScale((val - min) / math.max(max - min, 0.001), 1),
				BackgroundColor3 = C.accent, BorderSizePixel = 0, Parent = bar,
			}, {corner(999)})
			local thumb = new("Frame", {
				Size = UDim2.fromOffset(11, 11), AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale((val - min) / math.max(max - min, 0.001), 0.5),
				BackgroundColor3 = rgb(255, 255, 255), BorderSizePixel = 0, Parent = bar,
			}, {corner(999)})
			local function set(v, quiet)
				v = math.floor((math.clamp(v, min, max) - min) / step + 0.5) * step + min
				val = v
				local pct = (val - min) / math.max(max - min, 0.001)
				fill.Size = UDim2.fromScale(pct, 1)
				thumb.Position = UDim2.fromScale(pct, 0.5)
				pill.Text = tostring(val) .. (o.Suffix or "")
				if o.Flag then UI.flags[o.Flag] = val end
				if not quiet and o.Callback then task.spawn(pcall, o.Callback, val) end
			end
			local drag = false
			local function update(x)
				local pct = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
				set(min + (max - min) * pct)
			end
			bar.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					drag = true; update(i.Position.X)
				end
			end)
			bind(UserInputService.InputChanged, function(i)
				if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
					update(i.Position.X)
				end
			end)
			bind(UserInputService.InputEnded, function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
			end)
			if o.Flag then UI.flags[o.Flag] = val; UI.flagSetters[o.Flag] = function(v) set(tonumber(v) or val, false) end end
			onTheme(function()
				lbl.TextColor3 = C.text; pill.BackgroundColor3 = C.tabOn; pill.TextColor3 = C.accent
				bar.BackgroundColor3 = C.off; fill.BackgroundColor3 = C.accent
			end)
			return {Set = set, Get = function() return val end}
		end

		function S:Dropdown(o)
			local multi = not not o.Multi
			local val = multi and (type(o.Default) == "table" and o.Default or {}) or (o.Default or "")
			local r = newRow(38)
			local lbl = new("TextLabel", {
				Size = UDim2.new(0.46, 0, 1, 0), BackgroundTransparency = 1, Text = o.Name or "Select",
				FontFace = sans(Enum.FontWeight.Medium), TextSize = 11.5, TextColor3 = C.text,
				TextXAlignment = Enum.TextXAlignment.Left, Parent = r,
			})
			local btn = new("TextButton", {
				Size = UDim2.new(0.52, 0, 0, 26), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
				BackgroundColor3 = C.win, Text = "", AutoButtonColor = false, Parent = r,
			}, {corner(7), stroke(C.line, 1, 0.25)})
			local valTxt = new("TextLabel", {
				Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(9, 0), BackgroundTransparency = 1,
				Text = multi and (#val > 0 and table.concat(val, ", ") or "Select...") or tostring(val),
				FontFace = sans(Enum.FontWeight.Medium), TextSize = 11, TextColor3 = C.sub,
				TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = btn,
			})
			makeIcon(btn, "chevron-down", 12, C.mute, UDim2.new(1, -12, 0.5, 0), Vector2.new(0.5, 0.5))
			local function set(v, quiet)
				val = v
				valTxt.Text = multi and (type(v) == "table" and #v > 0 and table.concat(v, ", ") or "Select...") or tostring(v)
				if o.Flag then UI.flags[o.Flag] = val end
				if not quiet and o.Callback then task.spawn(pcall, o.Callback, val) end
			end
			btn.MouseButton1Click:Connect(function()
				openModal{
					Title = o.Name or "Select",
					Multi = multi,
					Options = o.Options or {},
					Selected = val,
					OnChange = function(nv) set(nv) end,
				}
			end)
			if o.Flag then UI.flags[o.Flag] = val; UI.flagSetters[o.Flag] = function(v) set(v, false) end end
			onTheme(function() lbl.TextColor3 = C.text; btn.BackgroundColor3 = C.win; valTxt.TextColor3 = C.sub end)
			return {Set = set, Get = function() return val end}
		end

		function S:Button(o)
			local r = newRow(40)
			local b = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 28), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
				BackgroundColor3 = o.Primary and C.accent or C.tabOn, Text = o.Name or "Button",
				FontFace = sans(Enum.FontWeight.SemiBold), TextSize = 11.5,
				TextColor3 = o.Primary and C.accentFg or C.text, AutoButtonColor = false, Parent = r,
			}, {corner(8), stroke(o.Primary and C.accent or C.line, 1, o.Primary and 0.2 or 0.35)})
			b.MouseButton1Click:Connect(function() if o.Callback then task.spawn(pcall, o.Callback) end end)
			onTheme(function()
				b.BackgroundColor3 = o.Primary and C.accent or C.tabOn
				b.TextColor3 = o.Primary and C.accentFg or C.text
			end)
			return b
		end

		function S:ThemeGrid()
			local r = newRow(92)
			local g = new("Frame", {Size = UDim2.new(1, 0, 0, 76), Position = UDim2.fromOffset(0, 8), BackgroundTransparency = 1, Parent = r}, {
				new("UIGridLayout", {CellSize = UDim2.new(0.5, -4, 0, 34), CellPadding = UDim2.fromOffset(8, 8)}),
			})
			local cards = {}
			local function paint()
				for nm, info in pairs(cards) do
					local on = (UI.theme == nm)
					info.st.Color = on and C.accent or C.line
					info.st.Transparency = on and 0.1 or 0.45
					info.btn.BackgroundColor3 = on and C.tabOn or C.win
					info.chk.Visible = on
				end
			end
			for _, nm in ipairs(THEME_ORDER) do
				local st = stroke(C.line, 1, 0.45)
				local b = new("TextButton", {
					BackgroundColor3 = C.win, Text = "", AutoButtonColor = false, Parent = g,
				}, {corner(9), st})
				new("TextLabel", {
					Size = UDim2.new(1, -28, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
					Text = nm, FontFace = sans(Enum.FontWeight.SemiBold), TextSize = 11.5, TextColor3 = C.text,
					TextXAlignment = Enum.TextXAlignment.Left, Parent = b,
				})
				local chk = makeIcon(b, "check", 12, C.accent, UDim2.new(1, -14, 0.5, 0), Vector2.new(0.5, 0.5))
				b.MouseButton1Click:Connect(function() setTheme(nm); saveMeta() end)
				cards[nm] = {btn = b, st = st, chk = chk}
			end
			onTheme(paint)
			paint()
		end

		function S:AccentDots()
			local r = newRow(38)
			local row = new("Frame", {Size = UDim2.new(1, 0, 0, 20), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundTransparency = 1, Parent = r}, {
				new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center}),
			})
			for _, col in ipairs(ACCENT_DOTS) do
				local d = new("TextButton", {
					Size = UDim2.fromOffset(16, 16), BackgroundColor3 = col, Text = "", AutoButtonColor = false, Parent = row,
				}, {corner(999)})
				d.MouseButton1Click:Connect(function() setAccent(col) end)
			end
		end

		function S:LivePreview(cfg)
			cfg = cfg or {}
			local r = newRow(148)
			local box = new("Frame", {
				Size = UDim2.new(1, 0, 0, 134), Position = UDim2.fromOffset(0, 7),
				BackgroundColor3 = C.win, BorderSizePixel = 0, Parent = r,
			}, {corner(10), stroke(C.line, 1, 0.35)})
			new("TextLabel", {
				Size = UDim2.fromOffset(90, 16), Position = UDim2.fromOffset(10, 7), BackgroundTransparency = 1,
				Text = "LIVE PREVIEW", FontFace = mono(Enum.FontWeight.Bold), TextSize = 9, TextColor3 = C.mute,
				TextXAlignment = Enum.TextXAlignment.Left, Parent = box,
			})
			local rig = new("Frame", {
				Size = UDim2.fromOffset(56, 78), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52),
				BackgroundTransparency = 1, Parent = box,
			})
			local esp = new("Frame", {Size = UDim2.fromOffset(66, 86), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = rig}, {stroke(C.accent, 1.5, 0.1)})
			local hp = new("Frame", {Size = UDim2.fromOffset(3, 76), Position = UDim2.fromOffset(-9, 1), BackgroundColor3 = C.ok, BorderSizePixel = 0, Parent = rig}, {corner(99)})
			new("Frame", {Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(19, 0), BackgroundColor3 = rgb(191, 181, 155), BorderSizePixel = 0, Parent = rig}, {corner(4)})
			new("Frame", {Size = UDim2.fromOffset(24, 28), Position = UDim2.fromOffset(16, 20), BackgroundColor3 = rgb(90, 93, 88), BorderSizePixel = 0, Parent = rig}, {corner(3)})
			new("Frame", {Size = UDim2.fromOffset(9, 26), Position = UDim2.fromOffset(5, 20), BackgroundColor3 = rgb(156, 148, 128), BorderSizePixel = 0, Parent = rig}, {corner(3)})
			new("Frame", {Size = UDim2.fromOffset(9, 26), Position = UDim2.fromOffset(42, 20), BackgroundColor3 = rgb(156, 148, 128), BorderSizePixel = 0, Parent = rig}, {corner(3)})
			new("Frame", {Size = UDim2.fromOffset(10, 26), Position = UDim2.fromOffset(16, 50), BackgroundColor3 = rgb(74, 76, 73), BorderSizePixel = 0, Parent = rig}, {corner(3)})
			new("Frame", {Size = UDim2.fromOffset(10, 26), Position = UDim2.fromOffset(30, 50), BackgroundColor3 = rgb(74, 76, 73), BorderSizePixel = 0, Parent = rig}, {corner(3)})
			local nmL = new("TextLabel", {Size = UDim2.fromOffset(90, 14), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -4), BackgroundTransparency = 1, Text = LP.DisplayName, FontFace = mono(Enum.FontWeight.Medium), TextSize = 9, TextColor3 = C.text, Parent = rig})
			local dL = new("TextLabel", {Size = UDim2.fromOffset(60, 14), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 5), BackgroundTransparency = 1, Text = "28m", FontFace = mono(Enum.FontWeight.Medium), TextSize = 9, TextColor3 = C.sub, Parent = rig})
			onTheme(function() box.BackgroundColor3 = C.win; esp:FindFirstChildOfClass("UIStroke").Color = C.accent; nmL.TextColor3 = C.text; dL.TextColor3 = C.sub end)
			return {
				SetBox = function(v) esp.Visible = not not v end,
				SetHealth = function(v) hp.Visible = not not v end,
				SetNames = function(v) nmL.Visible = not not v end,
				SetDist = function(v) dL.Visible = not not v end,
			}
		end

		return S
	end

	-- Window Public API
	local Window = {}

	function Window:AddTab(name, ic)
		if Pages[name] then return Pages[name] end
		local st = stroke(C.accent, 1, 1)
		local pd = pad(UI.tabNames and 30 or 0, UI.tabNames and 12 or 0, 0, 0)
		local btn = new("TextButton", {
			Name = name, LayoutOrder = #TabOrder + 1,
			Size = UI.tabNames and UDim2.fromOffset(0, 28) or UDim2.fromOffset(34, 28),
			AutomaticSize = UI.tabNames and Enum.AutomaticSize.X or Enum.AutomaticSize.None,
			BackgroundColor3 = C.tabOn, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = NavScroll,
		}, {corner(8), st, pd})
		local ico = makeIcon(btn, ic or "list", 14, C.sub, UI.tabNames and UDim2.new(0, -20, 0.5, 0) or UDim2.fromScale(0.5, 0.5), UI.tabNames and Vector2.new(0, 0.5) or Vector2.new(0.5, 0.5))
		local lbl = new("TextLabel", {
			Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1,
			Text = name, FontFace = sans(Enum.FontWeight.Medium), TextSize = 11.5, TextColor3 = C.sub,
			Visible = UI.tabNames, Parent = btn,
		})
		Tabs[name] = {btn = btn, ico = ico, lbl = lbl, st = st, pad = pd}
		table.insert(TabOrder, name)

		local holder = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = Content})
		local scroller = new("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
			ScrollBarImageColor3 = C.line, ScrollingDirection = Enum.ScrollingDirection.Y, Parent = holder,
		}, {
			pad(18, 18, 14, 18),
			new("UIListLayout", {FillDirection = Enum.FillDirection.Vertical, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local lastY = 0
		scroller:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			local y = scroller.CanvasPosition.Y
			if y > 20 and y > lastY + 4 then setTabsHidden(true)
			elseif y < lastY - 4 or y <= 10 then setTabsHidden(false) end
			lastY = y
		end)

		local headBox = new("Frame", {LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, Parent = scroller})
		local tLbl = new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Text = name,
			FontFace = sans(Enum.FontWeight.Bold), TextSize = 18, TextColor3 = C.text,
			TextXAlignment = Enum.TextXAlignment.Left, Parent = headBox,
		})
		local sLbl = new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 24), BackgroundTransparency = 1,
			Text = "Configure " .. name:lower(), FontFace = sans(Enum.FontWeight.Regular), TextSize = 11,
			TextColor3 = C.mute, TextXAlignment = Enum.TextXAlignment.Left, Parent = headBox,
		})
		onTheme(function() tLbl.TextColor3 = C.text; sLbl.TextColor3 = C.mute end)

		local cols = new("Frame", {LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = scroller}, {
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), VerticalAlignment = Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder}),
		})
		local leftCol = new("Frame", {LayoutOrder = 1, Size = UDim2.new(0.5, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = cols}, {new("UIListLayout", {Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder})})
		local rightCol = new("Frame", {LayoutOrder = 2, Size = UDim2.new(0.5, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = cols}, {new("UIListLayout", {Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder})})

		local lCount, rCount = 0, 0
		local page = {
			Holder = holder, Scroller = scroller,
			SetHeader = function(title, sub) tLbl.Text = title; sLbl.Text = sub or "" end,
			Left = {Group = function(_, t, i) lCount += 1; return makeSection(leftCol, t, i, lCount) end},
			Right = {Group = function(_, t, i) rCount += 1; return makeSection(rightCol, t, i, rCount) end},
		}
		Pages[name] = page

		btn.MouseButton1Click:Connect(function() selectTab(name) end)
		btn.MouseEnter:Connect(function() if not UI.tabNames then showTip(btn, name) end end)
		btn.MouseLeave:Connect(hideTip)

		if not UI.tab then selectTab(name) end
		rebuildTabs()
		return page
	end

	-- Built-in Home Tab
	function Window:AddHome(o)
		o = o or {}
		local pg = self:AddTab(o.Name or "Home", o.Icon or "home")
		pg.SetHeader(o.Greeting or ("Good morning, " .. LP.DisplayName), o.Subtitle or "Ready to play")

		local kpiRow = new("Frame", {LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 66), BackgroundTransparency = 1, Parent = pg.Scroller}, {
			new("UIGridLayout", {CellSize = UDim2.new(0.25, -8, 1, 0), CellPadding = UDim2.fromOffset(10, 0)}),
		})
		local function mkKpi(label, val, isOk)
			local c = new("Frame", {BackgroundColor3 = C.card, BackgroundTransparency = C.cardTr, BorderSizePixel = 0, Parent = kpiRow}, {corner(11), stroke(C.line, 1, 0.35)})
			new("TextLabel", {Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 12), BackgroundTransparency = 1, Text = label, FontFace = sans(Enum.FontWeight.Medium), TextSize = 10, TextColor3 = C.mute, Parent = c})
			local v = new("TextLabel", {Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 30), BackgroundTransparency = 1, Text = val, FontFace = mono(Enum.FontWeight.Bold), TextSize = 16, TextColor3 = isOk and C.ok or C.text, Parent = c})
			onTheme(function() c.BackgroundColor3 = C.card; v.TextColor3 = isOk and C.ok or C.text end)
			return v
		end
		local kTime = mkKpi("Playtime", "00:00:00", false)
		local kPlayers = mkKpi("Players", tostring(#Players:GetPlayers()), false)
		local kFps = mkKpi("FPS", "60", false)
		local kPing = mkKpi("Ping (ms)", "—", true)

		local startT = os.clock()
		local frames, acc = 0, 0
		bind(RunService.RenderStepped, function(dt)
			frames += 1; acc += dt
			if acc >= 0.5 then
				kFps.Text = tostring(math.floor(frames / acc + 0.5))
				frames, acc = 0, 0
				local el = math.floor(os.clock() - startT)
				kTime.Text = string.format("%02d:%02d:%02d", el // 3600, (el % 3600) // 60, el % 60)
				kPlayers.Text = tostring(#Players:GetPlayers())
				pcall(function() kPing.Text = tostring(math.floor(LP:GetNetworkPing() * 1000)) end)
			end
		end)

		local np = pg.Right:Group("Nearby Players", "users")
		local function refreshPlayers()
			for _, ch in ipairs(np.Body:GetChildren()) do
				if ch:IsA("Frame") then ch:Destroy() end
			end
			local count = 0
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl ~= LP and count < 4 then
					count += 1
					local r = new("Frame", {LayoutOrder = count, Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Parent = np.Body})
					new("TextLabel", {Size = UDim2.new(1, -50, 1, 0), BackgroundTransparency = 1, Text = pl.DisplayName, FontFace = sans(Enum.FontWeight.Medium), TextSize = 11.5, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Parent = r})
					new("TextLabel", {Size = UDim2.fromOffset(48, 32), AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), BackgroundTransparency = 1, Text = "Online", FontFace = mono(Enum.FontWeight.Medium), TextSize = 10, TextColor3 = C.mute, TextXAlignment = Enum.TextXAlignment.Right, Parent = r})
				end
			end
		end
		refreshPlayers()
		bind(Players.PlayerAdded, refreshPlayers)
		bind(Players.PlayerRemoving, refreshPlayers)

		local cg = pg.Left:Group("Current Game", "gamepad-2")
		cg:Button{Name = "Attached · Place " .. tostring(game.PlaceId), Primary = false, Callback = function() notify{Title = "Game Info", Content = "PlaceId: " .. tostring(game.PlaceId)} end}
		return pg
	end

	-- Built-in Settings Tab (Theme 2x2, Accent Dots, 2 UI Styles, Auto-hide Tabs, Local Config)
	function Window:AddSettings(o)
		o = o or {}
		local pg = self:AddTab(o.Name or "Settings", o.Icon or "settings")
		pg.SetHeader("Settings", "Make it yours")

		local ap = pg.Left:Group("Appearance", "palette")
		ap:ThemeGrid()
		ap:AccentDots()
		ap:Dropdown{
			Name = "UI Style", Flag = "__zl_style",
			Options = {
				{Name = "Studio", Desc = "3 dots + icon & text tabs", Icon = "sparkles"},
				{Name = "Icons", Desc = "^ — × controls + icon-only tabs", Icon = "sliders-horizontal"},
			},
			Default = UI.style,
			Callback = function(v)
				applyStyle(v)
				UI.tabNames = (v == "Studio")
				rebuildTabs()
				saveMeta()
			end,
		}
		ap:Toggle{Name = "Show tab names", Flag = "__zl_tabnames", Default = UI.tabNames, Callback = function(v) UI.tabNames = v; rebuildTabs() end}
		ap:Toggle{Name = "Auto-hide tabs", Flag = "__zl_autohide", Default = UI.autoHide, Callback = function(v) UI.autoHide = v; if not v then setTabsHidden(false) end end}

		local op = pg.Right:Group("Options", "sliders-horizontal")
		op:Toggle{Name = "Auto-save", Flag = "__zl_autosave", Default = UI.autosave, Callback = function(v) UI.autosave = v; saveMeta() end}
		local cfgPick = op:Dropdown{Name = "Config File", Options = listConfigs(), Default = (UI.autoload ~= "" and UI.autoload or "default")}
		op:Button{Name = "Save Config", Primary = true, Callback = function()
			local nm = cfgPick.Get()
			if nm == "" then nm = "default" end
			local ok = saveConfig(nm)
			notify{Title = "Config", Content = ok and ("Saved: " .. nm) or "Executor does not support file saving"}
		end}
		op:Button{Name = "Load Config", Callback = function()
			local nm = cfgPick.Get()
			local ok = loadConfig(nm)
			notify{Title = "Config", Content = ok and ("Loaded: " .. nm) or ("Not found: " .. tostring(nm))}
		end}
		op:Button{Name = "Unload UI", Callback = function() Gui:Destroy() end}
		return pg
	end

	function Window:SetUIStyle(mode)
		applyStyle(mode)
		UI.tabNames = (UI.style == "Studio")
		rebuildTabs()
	end
	function Window:SetTheme(name) setTheme(name) end
	function Window:Notify(o) notify(o) end
	function Window:SelectTab(name) selectTab(name) end
	function Window:Destroy() Gui:Destroy() end

	-- Cleanup + autosave on destroy
	Gui.Destroying:Connect(function()
		if UI.autosave then pcall(saveConfig, "autosave") end
		for _, c in ipairs(UI.conns) do pcall(function() c:Disconnect() end) end
	end)

	loadMeta()
	if UI.autoload ~= "" then pcall(loadConfig, UI.autoload) end

	return Window
end

return Library
