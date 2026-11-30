--!nocheck
--[[
	Milenium UI (визуал Millenium) с API Blossom.
	local Lib = loadstring(game:HttpGet("..."))()
	local Window = Lib.new({ Title = "Necro", Script = "necro.lua", Build = "release" })
	Window:Category("Combat")
	local Tab = Window:Tab({ Name = "Rage", Icon = "target" })
	local Sec = Tab:Section({ Name = "Main", Icon = "bot", Side = 1 })
	Sec:Toggle({ Name = "Enabled", Keybind = Enum.KeyCode.C, Color = Color3.new(1,0,0), Gear = true, Callback = print })

	Элементы: Toggle, Slider, RangeSlider, Dropdown, Colorpicker, Keybind, Button, Textbox, Label, Divider, Listbox
	У каждого: .Value, :Set(value, silent), :OnChanged(fn), :SetValue(v)
	Window: Category, Tab, Notify, BuildSettings(tab), SaveConfig/LoadConfig/..., ApplyTheme, SetVisible/Toggle, Destroy, OnUnload
	Obsidian-стиль: Window:AddTab, Tab:AddGroupbox, Groupbox:AddToggle("Index", {Text=...}), Window.Toggles / Window.Options
	Саб-вкладки не используются (Tab:SubTab возвращает саму вкладку).
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local INTER = "rbxassetid://12187365364"
local Vec2, Dim2, Offset, RGB = Vector2.new, UDim2.new, UDim2.fromOffset, Color3.fromRGB
local floor, round, abs = math.floor, math.round, math.abs
local FULL, ROW = 99, 20

local Metrics = { Pad = 10, Gap = 6, Row = ROW, WindowW = 700, WindowH = 565, MinWindowW = 560, MinWindowH = 420, SidebarW = 170 }

-------------------------------------------------------------------------------
-- Themes
-------------------------------------------------------------------------------
local KEYS = { "Background", "Tab", "Outline", "Inline", "Text", "InactiveText", "Accent", "Element", "Gradient", "Shadow", "HoveredElement" }
local function th(...)
	local a, t = { ... }, {}
	for i, k in KEYS do local c = a[i]; t[k] = RGB(c[1], c[2], c[3]) end
	return t
end
local Z = { 0, 0, 0 }
local Themes = {
	Blossom = th({42,44,52},{48,50,58},{65,68,80},{56,58,68},{232,234,245},{126,130,148},{113,159,226},{54,57,68},{172,187,209},Z,{72,77,90}),
	Afterglow = th({34,28,25},{30,23,20},{60,46,38},{42,33,29},{240,232,226},{140,122,110},{255,145,60},{49,34,27},{172,167,163},Z,{70,51,42}),
	Frostbite = th({22,30,38},{16,25,32},{42,58,72},{27,38,47},{228,240,248},{114,136,152},{86,219,255},{28,39,52},{164,172,178},Z,{44,60,74}),
	Volt = th({24,24,20},{18,18,14},{54,54,40},{32,32,26},{242,242,226},{134,134,112},{255,250,76},{32,32,26},{170,170,158},Z,{58,58,44}),
	Obsidian = th({16,16,18},{12,11,14},{44,42,52},{24,24,29},{234,232,244},{118,114,134},{159,109,255},{24,23,31},{166,164,175},Z,{236,240,248}),
	["Sakura Drift"] = th({38,28,34},{32,23,29},{70,50,62},{48,35,43},{248,234,242},{150,122,138},{255,155,205},{44,46,48},{176,166,172},Z,{77,53,67}),
	["Neon Mirage"] = th({22,16,34},{17,12,28},{54,40,82},{32,23,48},{238,232,252},{128,114,160},{255,86,255},{30,21,46},{144,163,182},Z,{56,39,84}),
	["Copper Dust"] = th({39,30,25},{34,25,20},{72,54,42},{49,36,28},{244,232,220},{148,124,104},{243,152,86},{51,34,22},{173,164,155},Z,{77,56,42}),
	Abyss = th({12,20,28},{8,15,22},{30,48,62},{18,30,40},{222,236,246},{100,128,148},{52,176,238},{16,28,38},{158,169,176},Z,{32,51,67}),
	Porcelain = th({250,248,244},{236,234,230},{214,212,208},{255,255,255},{44,46,54},{140,142,150},{133,176,255},{255,255,255},{214,218,226},{120,120,120},{255,255,255}),
	Graphite = th({32,30,30},{40,40,40},{58,60,62},{42,45,46},{236,236,250},{128,128,134},{105,159,237},{44,46,46},{190,190,190},Z,{67,70,72}),
}
local ThemeOrder = { "Blossom", "Afterglow", "Frostbite", "Volt", "Obsidian", "Sakura Drift", "Neon Mirage", "Copper Dust", "Abyss", "Porcelain", "Graphite" }

local BuiltInThemeJSON = {
	{ "Necro", [[{"Background":"1c1824","Tab":"16121d","Outline":"3a304a","Inline":"251f30","Text":"ece8f4","InactiveText":"827896","Accent":"78d6a0","Element":"221d2d","Gradient":"a8a6b0","Shadow":"000000","HoveredElement":"383048"}]] },
	{ "Crypt", [[{"Background":"181c22","Tab":"12161c","Outline":"303a46","Inline":"1f252d","Text":"e6ecf0","InactiveText":"768492","Accent":"68c4c8","Element":"1c222a","Gradient":"a4aab0","Shadow":"000000","HoveredElement":"2e3945"}]] },
	{ "Grave Moss", [[{"Background":"181e1a","Tab":"121814","Outline":"2e3c32","Inline":"1e2621","Text":"e8f0e6","InactiveText":"788a7a","Accent":"9ed068","Element":"1c241f","Gradient":"a6aea6","Shadow":"000000","HoveredElement":"2e3c32"}]] },
	{ "Wraith", [[{"Background":"1e1b28","Tab":"181521","Outline":"3e3856","Inline":"282436","Text":"eeeaf8","InactiveText":"8880a2","Accent":"ac8eec","Element":"242032","Gradient":"aaa8b4","Shadow":"000000","HoveredElement":"3c3652"}]] },
	{ "Blood Moon", [[{"Background":"22181c","Tab":"1c1216","Outline":"442e36","Inline":"2c1f24","Text":"f4e8ea","InactiveText":"92787e","Accent":"de5c70","Element":"281c21","Gradient":"b0a6a8","Shadow":"000000","HoveredElement":"463038"}]] },
}

local function themeFromJSON(json)
	local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
	if not ok or type(data) ~= "table" then return nil end
	local theme, found = table.clone(Themes.Blossom), 0
	for key, hex in data do
		if theme[key] ~= nil and type(hex) == "string" then
			local valid, color = pcall(Color3.fromHex, hex)
			if valid then theme[key], found = color, found + 1 end
		end
	end
	return found > 0 and theme or nil
end

local function sameTheme(a, b)
	for key, color in a do if b[key] ~= color then return false end end
	return true
end

local function addThemeJSON(name, json, front)
	if type(name) ~= "string" or name == "" or Themes[name] then return false end
	local theme = themeFromJSON(json)
	if not theme then return false end
	for _, existing in Themes do if sameTheme(theme, existing) then return false end end
	Themes[name] = theme
	table.insert(ThemeOrder, front and 1 or #ThemeOrder + 1, name)
	return true
end

for i = #BuiltInThemeJSON, 1, -1 do addThemeJSON(BuiltInThemeJSON[i][1], BuiltInThemeJSON[i][2], true) end
do
	local i = table.find(ThemeOrder, "Blood Moon")
	if i then table.remove(ThemeOrder, i); table.insert(ThemeOrder, 1, "Blood Moon") end
end

local ThemeKeys = {
	{ "Background", "Background" }, { "Tab", "Tab" }, { "Outline", "Outline" }, { "Inline", "Inline" },
	{ "Text", "Text" }, { "Inactive Text", "InactiveText" }, { "Accent", "Accent" }, { "Element", "Element" },
	{ "Gradient", "Gradient" }, { "Shadow", "Shadow" }, { "Hovered Element", "HoveredElement" },
}
local Casings = { "Normal", "Lower Case", "Upper Case", "Bold Case" }
local Fonts = {
	Inter = INTER,
	["Builder Sans"] = "rbxasset://fonts/families/BuilderSans.json",
	Roboto = "rbxasset://fonts/families/Roboto.json",
	Montserrat = "rbxasset://fonts/families/Montserrat.json",
	["Source Sans Pro"] = "rbxasset://fonts/families/SourceSansPro.json",
	Ubuntu = "rbxasset://fonts/families/Ubuntu.json",
	Nunito = "rbxasset://fonts/families/Nunito.json",
	Arimo = "rbxasset://fonts/families/Arimo.json",
}
local FontOrder = { "Inter", "Builder Sans", "Roboto", "Montserrat", "Source Sans Pro", "Ubuntu", "Nunito", "Arimo" }
local WeightOrder = { "Regular", "Medium", "SemiBold", "Bold" }

local Current = table.clone(Themes["Blood Moon"] or Themes.Blossom)
local Casing, FontFamily, BodyWeight = "Normal", INTER, Enum.FontWeight.SemiBold
local WatermarkOptions = { "Script", "Build", "Name", "FPS", "Ping", "Time", "Session" }
local WatermarkDefaults = { "Script", "Build", "Name", "FPS", "Ping" }

-------------------------------------------------------------------------------
-- Animation / theme binding / text helpers
-------------------------------------------------------------------------------
local Tw = setmetatable({}, { __mode = "k" })
local function animate(target, prop, goal, _, opts)
	local map = Tw[target]
	if not map then map = {}; Tw[target] = map end
	if map[prop] then map[prop]:Cancel() end
	local tw = TweenService:Create(target, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { [prop] = goal })
	map[prop] = tw
	if opts and opts.Done then
		tw.Completed:Once(function(state) if state == Enum.PlaybackState.Completed then opts.Done() end end)
	end
	tw:Play()
end
local function snap(target, prop, value)
	local map = Tw[target]
	if map and map[prop] then map[prop]:Cancel(); map[prop] = nil end
	target[prop] = value
end
local function place(target, prop, value, animated)
	if animated then animate(target, prop, value) else snap(target, prop, value) end
end

-- strong refs on purpose: weak Instance keys get collected while the instance is still alive,
-- which silently drops it from theme / font updates
local Bound, Texts = {}, {}
local Tracked = {}
local function track(inst)
	if Tracked[inst] then return end
	Tracked[inst] = inst.Destroying:Connect(function()
		Bound[inst], Texts[inst], Tracked[inst] = nil, nil, nil
	end)
end

local function resolve(source)
	if type(source) == "function" then return source() end
	return Current[source]
end
local function bind(inst, prop, source)
	local b = Bound[inst]
	if not b then b = {}; Bound[inst] = b; track(inst) end
	b[prop] = source
	inst[prop] = resolve(source)
end
local function refresh(inst, animated)
	local b = Bound[inst]
	if not b then return end
	for prop, source in b do
		local value = resolve(source)
		if animated then animate(inst, prop, value) else snap(inst, prop, value) end
	end
end
local function refreshAll()
	for inst in Bound do refresh(inst, false) end
end

local function applyCase(text)
	if Casing == "Lower Case" then return string.lower(text) end
	if Casing == "Upper Case" or Casing == "Bold Case" then return string.upper(text) end
	return text
end
local function fontOf(weight)
	if Casing == "Bold Case" then weight = Enum.FontWeight.Bold end
	return Font.new(FontFamily, weight or BodyWeight, Enum.FontStyle.Normal)
end
local function setText(inst, text, prop)
	prop = prop or "Text"
	local e = Texts[inst]
	if not e then e = {}; Texts[inst] = e; track(inst) end
	e[prop] = text
	inst[prop] = applyCase(text)
end
local function applyTextSettings()
	for inst, e in Texts do
		inst.FontFace = fontOf(e.Weight)
		if e.Text then inst.Text = applyCase(e.Text) end
		if e.PlaceholderText then inst.PlaceholderText = applyCase(e.PlaceholderText) end
	end
end

local TEXT = { TextLabel = true, TextButton = true, TextBox = true }
local function new(class, props, parent)
	local inst = Instance.new(class)
	if inst:IsA("GuiObject") then inst.BorderSizePixel = 0; inst.BackgroundTransparency = 1 end
	if class == "TextButton" then inst.AutoButtonColor = false; inst.Text = "" end
	if class == "ImageButton" then inst.AutoButtonColor = false end
	if TEXT[class] then
		Texts[inst] = {}
		track(inst)
		inst.FontFace = fontOf(nil)
		inst.TextSize = 14
		inst.TextXAlignment = Enum.TextXAlignment.Left
	end
	local bg, fg, radius, border
	if props then
		for key, value in props do
			if key == "Bg" then bg = value
			elseif key == "Fg" then fg = value
			elseif key == "Radius" then radius = value
			elseif key == "Border" then border = value
			elseif key == "Weight" then Texts[inst].Weight = value; inst.FontFace = fontOf(value)
			elseif TEXT[class] and ((key == "Text" and class ~= "TextBox") or key == "PlaceholderText") then setText(inst, value, key)
			else inst[key] = value end
		end
	end
	if bg then
		if not (props and props.BackgroundTransparency) then inst.BackgroundTransparency = 0 end
		bind(inst, "BackgroundColor3", bg)
	end
	if fg then bind(inst, "TextColor3", fg) end
	if radius then
		local c = Instance.new("UICorner")
		c.CornerRadius = radius >= FULL and UDim.new(0.5, 0) or UDim.new(0, radius)
		c.Parent = inst
	end
	if border then
		local s = Instance.new("UIStroke")
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Thickness = 1
		bind(s, "Color", border)
		s.Parent = inst
	end
	if parent then inst.Parent = parent end
	return inst
end

local function listLayout(parent, pad, extra)
	local l = Instance.new("UIListLayout")
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, pad or 0)
	if extra then for k, v in extra do l[k] = v end end
	l.Parent = parent
	return l
end
local function padding(parent, top, right, bottom, left)
	local p = Instance.new("UIPadding")
	p.PaddingTop, p.PaddingRight, p.PaddingBottom, p.PaddingLeft = UDim.new(0, top or 0), UDim.new(0, right or 0), UDim.new(0, bottom or 0), UDim.new(0, left or 0)
	p.Parent = parent
	return p
end

local function label(parent, o)
	local rowH, x = o.RowH or ROW, o.X or 0
	return new("TextLabel", {
		Fg = o.Fg or "Text", Text = o.Text or "", TextSize = o.TextSize or 14, Weight = o.Weight,
		TextTruncate = o.Truncate or Enum.TextTruncate.None, TextTransparency = o.TextTransparency, ZIndex = o.ZIndex or 1,
		Position = Offset(x, o.Y or 0), Size = o.W and Offset(o.W, rowH) or Dim2(1, -x - (o.Right or 0), 0, rowH),
	}, parent)
end

local function fire(callback, ...)
	if callback then task.spawn(callback, ...) end
end
local function clamp01(n) return math.clamp(n, 0, 1) end
local function isClick(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end
local function mousePos() return UserInputService:GetMouseLocation() end
local function inside(frame, point, margin)
	margin = margin or 0
	local p, s = frame.AbsolutePosition, frame.AbsoluteSize
	return point.X >= p.X - margin and point.X <= p.X + s.X + margin and point.Y >= p.Y - margin and point.Y <= p.Y + s.Y + margin
end
local function beginDrag(onMove, onEnd)
	local last
	local conn = RunService.RenderStepped:Connect(function()
		local p = mousePos()
		if p ~= last then last = p; if onMove then onMove(p) end end
	end)
	local ended
	ended = UserInputService.InputEnded:Connect(function(input)
		if isClick(input) then
			ended:Disconnect(); conn:Disconnect()
			local p = mousePos()
			if onMove and p ~= last then onMove(p) end
			if onEnd then onEnd(p) end
		end
	end)
end
local function hoverable(inst, onEnter, onLeave)
	inst.MouseEnter:Connect(onEnter)
	inst.MouseLeave:Connect(onLeave)
end

-------------------------------------------------------------------------------
-- Icons (Lucide svg -> frames)
-------------------------------------------------------------------------------
local IconBase = {
	"https://raw.githubusercontent.com/lucide-icons/lucide/main/icons/",
	"https://cdn.jsdelivr.net/gh/lucide-icons/lucide@main/icons/",
}
local IconStroke = 2
local IconAliases = { robot = "bot", gear = "settings", layout = "layout-template", cube = "box", reset = "rotate-ccw", logo = "flower", bullet = "crosshair" }
local IconSVG = { ["blossom-resize"] = '<path d="M21 15l-6 6"/><path d="M21 8L8 21"/>' }
local IconGeometry, IconPending = {}, {}

local function pathPolylines(d, out)
	local pos, len = 1, #d
	local function skip() pos = string.find(d, "[^%s,]", pos) or len + 1 end
	local function number()
		skip()
		local first, last = string.find(d, "^[-+]?%d*%.?%d*", pos)
		if not first or last < first then return nil end
		local exponent = select(2, string.find(d, "^[eE][-+]?%d+", last + 1))
		if exponent then last = exponent end
		local value = tonumber(string.sub(d, first, last))
		if not value then return nil end
		pos = last + 1
		return value
	end
	local function flag()
		skip()
		local c = string.sub(d, pos, pos)
		if c == "0" or c == "1" then pos += 1; return tonumber(c) end
		return nil
	end
	local function args(count)
		local list = {}
		for i = 1, count do
			local v = number()
			if not v then return nil end
			list[i] = v
		end
		return list
	end
	local cx, cy, sx, sy = 0, 0, 0, 0
	local cubicX, cubicY, quadX, quadY
	local cur
	local function lineTo(x, y)
		if not cur then cur = { cx, cy }; table.insert(out, cur) end
		cx, cy = x, y
		table.insert(cur, x); table.insert(cur, y)
	end
	local function cubic(x1, y1, x2, y2, x, y)
		local x0, y0 = cx, cy
		for step = 1, 8 do
			local t = step / 8
			local u = 1 - t
			lineTo(u*u*u*x0 + 3*u*u*t*x1 + 3*u*t*t*x2 + t*t*t*x, u*u*u*y0 + 3*u*u*t*y1 + 3*u*t*t*y2 + t*t*t*y)
		end
		cubicX, cubicY = x2, y2
	end
	local function quad(x1, y1, x, y)
		local x0, y0 = cx, cy
		for step = 1, 6 do
			local t = step / 6
			local u = 1 - t
			lineTo(u*u*x0 + 2*u*t*x1 + t*t*x, u*u*y0 + 2*u*t*y1 + t*t*y)
		end
		quadX, quadY = x1, y1
	end
	local function arc(rx, ry, degrees, large, sweep, x, y)
		local x0, y0 = cx, cy
		if x0 == x and y0 == y then return end
		rx, ry = abs(rx), abs(ry)
		if rx == 0 or ry == 0 then lineTo(x, y) return end
		local phi = math.rad(degrees)
		local cosP, sinP = math.cos(phi), math.sin(phi)
		local dx, dy = (x0 - x) / 2, (y0 - y) / 2
		local x1 = cosP * dx + sinP * dy
		local y1 = -sinP * dx + cosP * dy
		local lambda = x1*x1 / (rx*rx) + y1*y1 / (ry*ry)
		if lambda > 1 then local g = math.sqrt(lambda); rx, ry = rx * g, ry * g end
		local sign = large == sweep and -1 or 1
		local numerator = rx*rx*ry*ry - rx*rx*y1*y1 - ry*ry*x1*x1
		local denominator = rx*rx*y1*y1 + ry*ry*x1*x1
		local coef = sign * math.sqrt(math.max(0, numerator / denominator))
		local cxp, cyp = coef * rx * y1 / ry, -coef * ry * x1 / rx
		local centerX = cosP * cxp - sinP * cyp + (x0 + x) / 2
		local centerY = sinP * cxp + cosP * cyp + (y0 + y) / 2
		local start = math.atan2((y1 - cyp) / ry, (x1 - cxp) / rx)
		local delta = math.atan2((-y1 - cyp) / ry, (-x1 - cxp) / rx) - start
		if sweep == 0 and delta > 0 then delta -= math.pi * 2 elseif sweep == 1 and delta < 0 then delta += math.pi * 2 end
		local steps = math.max(1, math.ceil(abs(delta) / math.rad(18)))
		for step = 1, steps do
			if step == steps then lineTo(x, y)
			else
				local a = start + delta * step / steps
				local ca, sa = math.cos(a), math.sin(a)
				lineTo(centerX + rx * ca * cosP - ry * sa * sinP, centerY + rx * ca * sinP + ry * sa * cosP)
			end
		end
	end
	local cmd
	while true do
		skip()
		if pos > len then break end
		local c = string.sub(d, pos, pos)
		if string.find(c, "%a") then
			cmd = c
			pos += 1
			if cmd == "z" or cmd == "Z" then
				if cur then lineTo(sx, sy) end
				cx, cy, cur, cmd = sx, sy, nil, nil
				continue
			end
		elseif not cmd or not string.find(c, "[%d%.%-%+]") then
			break
		end
		local relative = cmd == string.lower(cmd)
		local op = string.upper(cmd)
		local ox, oy = relative and cx or 0, relative and cy or 0
		if op ~= "C" and op ~= "S" then cubicX = nil end
		if op ~= "Q" and op ~= "T" then quadX = nil end
		if op == "M" then
			local v = args(2); if not v then break end
			cx, cy = v[1] + ox, v[2] + oy
			sx, sy, cur = cx, cy, nil
			cmd = relative and "l" or "L"
		elseif op == "L" then
			local v = args(2); if not v then break end
			lineTo(v[1] + ox, v[2] + oy)
		elseif op == "H" then
			local v = args(1); if not v then break end
			lineTo(v[1] + ox, cy)
		elseif op == "V" then
			local v = args(1); if not v then break end
			lineTo(cx, v[1] + oy)
		elseif op == "C" then
			local v = args(6); if not v then break end
			cubic(v[1] + ox, v[2] + oy, v[3] + ox, v[4] + oy, v[5] + ox, v[6] + oy)
		elseif op == "S" then
			local v = args(4); if not v then break end
			local x1, y1 = cx, cy
			if cubicX then x1, y1 = 2 * cx - cubicX, 2 * cy - cubicY end
			cubic(x1, y1, v[1] + ox, v[2] + oy, v[3] + ox, v[4] + oy)
		elseif op == "Q" then
			local v = args(4); if not v then break end
			quad(v[1] + ox, v[2] + oy, v[3] + ox, v[4] + oy)
		elseif op == "T" then
			local v = args(2); if not v then break end
			local x1, y1 = cx, cy
			if quadX then x1, y1 = 2 * cx - quadX, 2 * cy - quadY end
			quad(x1, y1, v[1] + ox, v[2] + oy)
		elseif op == "A" then
			local rx, ry, rotation = number(), number(), number()
			local large, sweep = flag(), flag()
			local x, y = number(), number()
			if not (rx and ry and rotation and large and sweep and x and y) then break end
			arc(rx, ry, rotation, large, sweep, x + ox, y + oy)
		else
			break
		end
	end
end

local function parseSVG(text)
	local out = {}
	for tag, attrs in string.gmatch(text, "<(%a+)%s([^>]*)>") do
		local a = {}
		for key, value in string.gmatch(attrs, '([%w%-:]+)%s*=%s*"([^"]*)"') do a[key] = value end
		local function n(key) return tonumber(a[key]) or 0 end
		if tag == "path" and a.d then
			pathPolylines(a.d, out)
		elseif tag == "circle" or tag == "ellipse" then
			local x, y = n("cx"), n("cy")
			local rx = tag == "circle" and n("r") or n("rx")
			local ry = tag == "circle" and n("r") or n("ry")
			pathPolylines(string.format("M%f %fa%f %f 0 1 0 %f 0a%f %f 0 1 0 %f 0z", x - rx, y, rx, ry, rx * 2, rx, ry, -rx * 2), out)
		elseif tag == "rect" then
			local x, y, w, h = n("x"), n("y"), n("width"), n("height")
			local rx = a.rx and n("rx") or n("ry")
			local ry = a.ry and n("ry") or rx
			rx, ry = math.min(rx, w / 2), math.min(ry, h / 2)
			if rx > 0 and ry > 0 then
				pathPolylines(string.format("M%f %fH%fA%f %f 0 0 1 %f %fV%fA%f %f 0 0 1 %f %fH%fA%f %f 0 0 1 %f %fV%fA%f %f 0 0 1 %f %fZ",
					x + rx, y, x + w - rx, rx, ry, x + w, y + ry, y + h - ry, rx, ry, x + w - rx, y + h,
					x + rx, rx, ry, x, y + h - ry, y + ry, rx, ry, x + rx, y), out)
			else
				pathPolylines(string.format("M%f %fH%fV%fH%fZ", x, y, x + w, y + h, x), out)
			end
		elseif tag == "line" then
			pathPolylines(string.format("M%f %fL%f %f", n("x1"), n("y1"), n("x2"), n("y2")), out)
		elseif (tag == "polyline" or tag == "polygon") and a.points then
			local d, index = "", 0
			for number in string.gmatch(a.points, "[-+]?%d*%.?%d+") do
				index += 1
				d = d .. (index == 1 and "M" or (index == 2 and " " or (index % 2 == 1 and "L" or " "))) .. number
			end
			pathPolylines(d .. (tag == "polygon" and "Z" or ""), out)
		end
	end
	return out
end

local function httpGet(url)
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if ok and type(body) == "string" then return body end
	ok, body = pcall(HttpService.GetAsync, HttpService, url)
	if ok and type(body) == "string" then return body end
	return nil
end

local function iconSource(name)
	if IconSVG[name] then return IconSVG[name] end
	local path = "Blossom/icons/" .. name .. ".svg"
	if typeof(isfile) == "function" and typeof(readfile) == "function" and isfile(path) then
		local ok, text = pcall(readfile, path)
		if ok and type(text) == "string" and string.find(text, "<svg", 1, true) then return text end
	end
	for _, base in IconBase do
		local text = httpGet(base .. name .. ".svg")
		if text and string.find(text, "<svg", 1, true) then
			if typeof(writefile) == "function" then
				if typeof(makefolder) == "function" then pcall(makefolder, "Blossom"); pcall(makefolder, "Blossom/icons") end
				pcall(writefile, path, text)
			end
			return text
		end
	end
	return nil
end

local function loadIcon(name, callback)
	local ready = IconGeometry[name]
	if ready then callback(ready) return end
	local waiting = IconPending[name]
	if waiting then table.insert(waiting, callback) return end
	IconPending[name] = { callback }
	task.spawn(function()
		local text = string.match(name, "^[%w%-_]+$") and iconSource(name)
		local polylines = text and parseSVG(text) or {}
		IconGeometry[name] = polylines
		local list = IconPending[name]
		IconPending[name] = nil
		for _, fn in list do fn(polylines) end
	end)
end

local function drawIcon(root, icon, polylines, size, color)
	local scale = size / 24
	local thick = IconStroke * scale
	local minStep = math.max(thick * 0.45, 0.3)
	for _, poly in polylines do
		local points = { poly[1] * scale, poly[2] * scale }
		for i = 3, #poly, 2 do
			local x, y = poly[i] * scale, poly[i + 1] * scale
			local last = #points
			local dx, dy = x - points[last - 1], y - points[last]
			if i + 1 >= #poly or dx * dx + dy * dy >= minStep * minStep then
				table.insert(points, x); table.insert(points, y)
			end
		end
		for i = 1, #points - 2, 2 do
			local x1, y1, x2, y2 = points[i], points[i + 1], points[i + 2], points[i + 3]
			local dx, dy = x2 - x1, y2 - y1
			local length = math.sqrt(dx * dx + dy * dy)
			local frame = new("Frame", {
				Bg = color, AnchorPoint = Vec2(0.5, 0.5), Radius = FULL,
				Position = Dim2((x1 + x2) / 2 / size, 0, (y1 + y2) / 2 / size, 0),
				Size = Dim2((length + thick) / size, 0, thick / size, 0),
				Rotation = math.deg(math.atan2(dy, dx)),
			}, root)
			table.insert(icon.Parts, frame)
		end
	end
end

local function makeIcon(parent, name, size, color, _, props)
	props = props or {}
	-- CanvasGroup: dozens of rotated segments are rendered once and moved as a single quad
	local root = new("CanvasGroup", { Name = "Icon", Size = Offset(size, size), Position = props.Position, AnchorPoint = props.AnchorPoint, ZIndex = props.ZIndex }, parent)
	local icon = { Root = root, Parts = {} }
	function icon.Update(animated)
		for _, part in icon.Parts do refresh(part, animated) end
	end
	if type(name) == "string" and (string.find(name, "rbxasset", 1, true) or string.find(name, "http", 1, true)) then
		local image = new("ImageLabel", { Size = Dim2(1, 0, 1, 0), Image = name }, root)
		bind(image, "ImageColor3", color)
		table.insert(icon.Parts, image)
	else
		local key = string.lower(tostring(name or "box"))
		key = IconAliases[key] or key
		loadIcon(key, function(polylines)
			if root.Parent then drawIcon(root, icon, polylines, size, color) end
		end)
	end
	return icon
end

local function interactive(target, base, hover, press, handle)
	local state = { Hover = false, Press = false }
	local source = handle or target
	bind(target, "BackgroundColor3", function()
		if state.Press and press then return Current[press] end
		if state.Hover then return Current[hover or "HoveredElement"] end
		return Current[base]
	end)
	hoverable(source, function() state.Hover = true; refresh(target, true) end, function() state.Hover, state.Press = false, false; refresh(target, true) end)
	if source:IsA("GuiButton") then
		source.MouseButton1Down:Connect(function() state.Press = true; refresh(target, true) end)
		source.MouseButton1Up:Connect(function() state.Press = false; refresh(target, true) end)
	end
	return state
end

-------------------------------------------------------------------------------
-- Classes
-------------------------------------------------------------------------------
local Window, Tab, Section = {}, {}, {}
Window.__index, Tab.__index, Section.__index = Window, Tab, Section

local function formatNumber(value, decimals)
	if decimals and decimals > 0 then return string.format("%." .. decimals .. "f", value) end
	return tostring(floor(value + 0.5))
end

local function keyName(key)
	if key == nil then return "-" end
	local short = {
		LeftShift = "LS", RightShift = "RS", LeftControl = "LC", RightControl = "RC", LeftAlt = "LA", RightAlt = "RA",
		MouseButton1 = "M1", MouseButton2 = "M2", MouseButton3 = "M3", Return = "Ent", Backspace = "Bk",
		One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0",
	}
	return short[key.Name] or key.Name
end

local function makeChip(parent, text, height)
	local chip = new("Frame", { Bg = "Element", Size = Offset(18, height or 16), Radius = 4 }, parent)
	local caption = new("TextLabel", { Fg = "InactiveText", Text = text, TextSize = 12, Size = Dim2(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center }, chip)
	return chip, caption
end

local function fitChip(chip, text, minimum, onFit)
	local function fit()
		local w = math.max(minimum or 18, math.ceil(text.TextBounds.X) + 12)
		chip.Size = Offset(w, chip.Size.Y.Offset)
		if onFit then onFit(w) end
	end
	text:GetPropertyChangedSignal("TextBounds"):Connect(fit)
	fit()
end

local function layoutSlots(item)
	local x = 0
	for _, slot in item.Slots do
		x += slot.Gap
		slot.Frame.Position = Dim2(1, -x, 0, floor((ROW - slot.Height) / 2))
		x += slot.Width
	end
	if item.Label then item.Label.Size = Dim2(1, -(x + Metrics.Gap), 0, ROW) end
end
local function addSlot(item, frame, width, height, gap)
	local slot = { Frame = frame, Width = width, Height = height, Gap = #item.Slots == 0 and 0 or gap }
	frame.AnchorPoint = Vec2(1, 0)
	table.insert(item.Slots, slot)
	layoutSlots(item)
	return slot
end

function Section:_item(height, kind, name)
	self.Count = (self.Count or 0) + 1
	local frame = new("Frame", { Size = Dim2(1, 0, 0, height), LayoutOrder = self.Count }, self.Body)
	local item = { Frame = frame, Height = height, Kind = kind, Name = name, Section = self, Slots = {}, Visible = true }
	table.insert(self.Items, item)
	return item
end

function Section:Layout()
	for _, item in self.Items do item.Frame.Visible = item.Visible ~= false end
end

-- Keybind modes
local ModeOrder = { "Toggle", "Hold", "Press" }
local function allowedModes(list)
	if type(list) == "string" then list = { list } end
	if type(list) ~= "table" then return nil end
	local set, any = {}, false
	for _, mode in list do
		if table.find(ModeOrder, mode) then set[mode], any = true, true end
	end
	return any and set or nil
end

local function attachKeybind(section, item, options)
	local win = section.Window
	local object = {
		Key = options.Key, Mode = "Toggle", Modes = allowedModes(options.Modes), Listening = false,
		OnPress = options.OnPress, OnRelease = options.OnRelease, Name = options.Name,
	}
	if table.find(ModeOrder, options.Mode) and (not object.Modes or object.Modes[options.Mode]) then
		object.Mode = options.Mode
	elseif object.Modes then
		for _, mode in ModeOrder do
			if object.Modes[mode] then object.Mode = mode break end
		end
	end
	local chip, text = makeChip(item.Frame, keyName(object.Key), 16)
	local button = new("TextButton", { Size = Dim2(1, 0, 1, 0), ZIndex = 2 }, chip)
	local slot = addSlot(item, chip, 18, 16, Metrics.Gap + 2)
	chip.Parent = item.Frame
	chip.LayoutOrder = 0
	fitChip(chip, text, 18, function(width) slot.Width = width; layoutSlots(item) end)
	interactive(chip, "Element", nil, nil, button)
	bind(text, "TextColor3", function() return object.Listening and Current.Accent or Current.InactiveText end)
	function object.Refresh()
		setText(text, object.Listening and "..." or keyName(object.Key))
		refresh(text, true)
		if object.OnKeyChanged then object.OnKeyChanged() end
	end
	function object:Set(key)
		object.Key = key
		object.Refresh()
	end
	function object:SetMode(mode)
		if not table.find(ModeOrder, mode) or (object.Modes and not object.Modes[mode]) then return false end
		object.Mode = mode
		if object.OnModeChanged then fire(object.OnModeChanged, mode) end
		return true
	end
	button.MouseButton1Click:Connect(function()
		object.Listening = true
		win.Listening = object
		object.Refresh()
	end)
	button.MouseButton2Click:Connect(function() win:OpenKeybindMenu(chip, object) end)
	object.Chip, object.Label = chip, text
	table.insert(win.Binds, object)
	return object
end

local function attachColor(section, item, options)
	local win = section.Window
	local color = {
		Value = options.Default or Color3.new(1, 1, 1), Alpha = options.Alpha or 0, Animation = "None",
		Callback = options.Callback, Flag = options.Flag, Phase = 0,
	}
	color.Base = color.Value
	local swatch = new("TextButton", { Size = Offset(16, 16), Radius = 4, BackgroundTransparency = 0, BackgroundColor3 = color.Value, Border = "Outline" }, item.Frame)
	addSlot(item, swatch, 16, 16, Metrics.Gap + 2)
	color.Swatch = swatch
	function color:Set(value, alpha, silent)
		if type(alpha) == "boolean" then alpha, silent = nil, alpha end
		color.Value = value
		if not color.Animating then color.Base = value end
		if alpha ~= nil then color.Alpha = alpha end
		swatch.BackgroundColor3 = value
		if win.ActivePopup == win.Picker and win.Picker.Target == color and not win.Picker.Dragging then win.Picker.Sync(true) end
		if not silent then fire(color.Callback, value, color.Alpha) end
	end
	function color:SetAnimation(mode)
		mode = mode or "None"
		if mode == color.Animation then return end
		color.Animation, color.Phase = mode, 0
		if mode == "None" then color:Set(color.Base) end
	end
	function color:Step(dt)
		color.Phase += dt
		local h, s, v = color.Base:ToHSV()
		local ease = math.min(color.Phase / 0.8, 1)
		if color.Animation == "Rainbow" then
			s += (math.max(s, 0.6) - s) * ease
			v += (math.max(v, 0.75) - v) * ease
			h = (h + color.Phase * 0.1) % 1
		else
			v += (math.max(v, 0.6) - v) * ease
			v *= 0.55 + 0.45 * (0.5 + 0.5 * math.cos(color.Phase * 2.2))
		end
		color.Animating = true
		color:Set(Color3.fromHSV(h, s, v), nil, true)
		color.Animating = false
		color.FireClock = (color.FireClock or 0) + dt
		if color.FireClock >= 1 / 20 then
			color.FireClock = 0
			fire(color.Callback, color.Value, color.Alpha)
		end
	end
	swatch.MouseButton1Click:Connect(function() win:OpenPicker(swatch, color) end)
	table.insert(win.Colors, color)
	return color
end

-- Gear: popup with the same elements as a Section
local Gear = setmetatable({}, { __index = Section })
Gear.__index = Gear

local TRACKED_KINDS = { "Toggle", "Slider", "RangeSlider", "Dropdown", "Colorpicker", "Textbox", "Listbox" }
local function trackGear(gear)
	gear.Tracked = {}
	for _, kind in TRACKED_KINDS do
		local make = Section[kind]
		if make then
			gear[kind] = function(self, options)
				local object = make(self, options)
				if type(object) == "table" then
					local value = object.Value
					if type(value) == "table" then value = table.clone(value) end
					table.insert(self.Tracked, { Object = object, Value = value, Alpha = object.Alpha })
				end
				return object
			end
		end
	end
end

function Gear:ResetButton(name)
	local button = self:Button({
		Name = name or "Reset to Default",
		Callback = function()
			for _, entry in self.Tracked do
				local object, value = entry.Object, entry.Value
				if type(value) == "table" then value = table.clone(value) end
				pcall(function()
					if entry.Alpha ~= nil then object:Set(value, entry.Alpha) else object:Set(value) end
				end)
			end
		end,
	})
	local item = self.Items[#self.Items]
	if item then item.Frame.LayoutOrder = 100000 end
	return button
end

local function attachGear(section, item, name)
	local win = section.Window
	local frame = win:_popupFrame(220)
	listLayout(frame, 8)
	padding(frame, 10, 10, 10, 10)
	local popup = { Frame = frame }
	local gear = setmetatable({
		Window = win, Tab = section.Tab, Name = section.Name .. "/" .. tostring(name), Popup = popup, Items = {}, Body = frame,
	}, Gear)
	trackGear(gear)
	local button = new("TextButton", { Size = Offset(ROW, ROW) }, item.Frame)
	local hovering = false
	local icon = makeIcon(button, "gear", 15, function() return hovering and Current.Text or Current.InactiveText end, nil, { Position = Offset(2, 2) })
	addSlot(item, button, ROW, ROW, Metrics.Gap + 2)
	hoverable(button, function() hovering = true; icon.Update(true) end, function() hovering = false; icon.Update(true) end)
	local turns = 0
	button.MouseButton1Click:Connect(function()
		turns += 1
		animate(icon.Root, "Rotation", turns * 180)
		local p, s = button.AbsolutePosition, button.AbsoluteSize
		win:_openPopup(popup, button, Vec2(p.X - 8, p.Y + s.Y + Metrics.Pad))
	end)
	return gear
end

local function addInlineControls(section, item, options, name)
	local keybind, color, gear
	if options.Color then
		color = attachColor(section, item, { Default = options.Color, Alpha = options.ColorAlpha, Callback = options.ColorCallback })
	end
	if options.Keybind ~= nil then
		keybind = attachKeybind(section, item, { Key = options.Keybind, Mode = options.KeybindMode, Modes = options.KeybindModes, Name = options.KeybindName or name })
	end
	if options.Gear then
		gear = attachGear(section, item, options.Name or name)
		if options.Reset then gear:ResetButton() end
	end
	return keybind, color, gear
end

local function register(section, object, options, item)
	local win = section.Window
	function object:SetValue(...) return self:Set(...) end
	function object:OnChanged(callback)
		local key = self.Chip and "OnKeyChanged" or "Callback"
		local previous = self[key]
		self[key] = previous and function(...) previous(...); fire(callback, ...) end or callback
	end
	if options.NoSave then return nil end
	local base = options.Flag or (section.Tab.Name .. "/" .. section.Name .. "/" .. tostring(options.Name or item.Kind))
	local flag, count = base, 1
	while win.Flags[flag] do
		count += 1
		flag = base .. "#" .. count
	end
	win.Flags[flag] = object
	local registry = item.Kind == "Toggle" and win.Toggles or win.Options
	registry[flag] = object
	object.Flag = flag
	return flag
end

-------------------------------------------------------------------------------
-- Elements
-------------------------------------------------------------------------------
function Section:Toggle(options)
	local win, name = self.Window, options.Name
	local item = self:_item(ROW, "Toggle", name)
	local toggle = { Value = options.Default == true, Item = item, Callback = options.Callback }
	local hit = new("TextButton", { Size = Dim2(1, 0, 1, 0) }, item.Frame)
	local hovering = false
	local text = label(item.Frame, {
		Text = name, Truncate = Enum.TextTruncate.AtEnd,
		Fg = function()
			if toggle.Value then return Current.Text end
			return hovering and Current.InactiveText:Lerp(Current.Text, 0.45) or Current.InactiveText
		end,
	})
	item.Label = text
	local track = new("Frame", { Bg = function() return toggle.Value and Current.Accent or Current.Element end, Size = Offset(34, 18), Radius = FULL }, item.Frame)
	local knob = new("Frame", { Bg = function() return toggle.Value and Current.Text or Current.InactiveText end, Size = Offset(12, 12), Radius = FULL }, track)
	addSlot(item, track, 34, 18, 0)

	local function render(animated)
		place(knob, "Position", Offset(toggle.Value and 19 or 3, 3), animated)
		refresh(track, animated); refresh(knob, animated); refresh(text, animated)
	end
	local function syncHotkey()
		if toggle.Keybind then win:SetHotkeyActive(toggle.Keybind, toggle.Value) end
	end
	function toggle:Set(value, silent)
		value = value == true
		if value == toggle.Value then return end
		toggle.Value = value
		if not value and toggle.Always then toggle.Always = false end
		render(true)
		syncHotkey()
		if not silent then fire(toggle.Callback, value) end
	end
	toggle.Always = false
	function toggle:SetAlways(value)
		value = value == true
		if toggle.Always == value then return end
		toggle.Always = value
		toggle:Set(value)
		toggle.Always = value
		syncHotkey()
	end
	hoverable(hit, function() hovering = true; refresh(text, true) end, function() hovering = false; refresh(text, true) end)
	hit.MouseButton1Click:Connect(function() toggle:Set(not toggle.Value) end)

	local hotkeyName = options.KeybindName or (name == "Enabled" and self.Name) or name
	toggle.Keybind, toggle.Color, toggle.Gear = addInlineControls(self, item, options, hotkeyName)
	if toggle.Keybind then
		toggle.Keybind.OnPress = function()
			local mode = toggle.Keybind.Mode
			if mode == "Press" then
				local entry = win.HotkeyEntries[toggle.Keybind]
				if entry then entry.Pulse() end
			elseif toggle.Always then
				return
			end
			if mode == "Hold" then toggle:Set(true)
			elseif mode == "Press" then fire(options.PressCallback or toggle.Callback, true)
			else toggle:Set(not toggle.Value) end
		end
		toggle.Keybind.OnRelease = function()
			if toggle.Keybind.Mode == "Hold" and not toggle.Always then toggle:Set(false) end
		end
		toggle.Keybind.OnKeyChanged = syncHotkey
		toggle.Keybind.OnModeChanged = function(mode)
			if mode == "Press" and toggle.Always then toggle:SetAlways(false) end
			syncHotkey()
		end
		win:RegisterHotkey(toggle.Keybind, toggle)
	end
	render(false)
	syncHotkey()
	local flag = register(self, toggle, options, item)
	if flag and toggle.Keybind then win.Flags[flag .. "/Key"] = toggle.Keybind end
	if flag and toggle.Color then win.Flags[flag .. "/Color"] = toggle.Color end
	return toggle
end

function Section:Label(options)
	local name = options.Name or options.Text
	local item = self:_item(ROW, "Label", name)
	local text = label(item.Frame, { Text = name, Truncate = Enum.TextTruncate.AtEnd })
	item.Label = text
	local object = { Item = item, Instance = text }
	function object:Set(value) setText(text, value) end
	object.Keybind, object.Color, object.Gear = addInlineControls(self, item, options, name)
	return object
end

function Section:Divider()
	local item = self:_item(9, "Divider", nil)
	new("Frame", { Bg = "Outline", Position = Offset(0, 4), Size = Dim2(1, 0, 0, 1) }, item.Frame)
	return item
end

function Section:Keybind(options)
	local item = self:_item(ROW, "Keybind", options.Name)
	item.Label = label(item.Frame, { Text = options.Name, Truncate = Enum.TextTruncate.AtEnd })
	local object = attachKeybind(self, item, { Key = options.Default, Mode = options.Mode, Modes = options.Modes, Name = options.Name })
	object.Item, object.Callback, object.State = item, options.Callback, false
	object.OnPress = function()
		if object.Mode == "Press" then
			local entry = self.Window.HotkeyEntries[object]
			if entry then entry.Pulse() end
			fire(object.Callback, true)
		elseif object.Mode == "Hold" then
			object.State = true
			fire(object.Callback, true)
		else
			object.State = not object.State
			fire(object.Callback, object.State)
		end
	end
	object.OnRelease = function()
		if object.Mode == "Hold" and object.State then
			object.State = false
			fire(object.Callback, false)
		end
	end
	register(self, object, options, item)
	if options.Hotkey ~= false then self.Window:RegisterHotkey(object, nil) end
	return object
end

function Section:Colorpicker(options)
	local item = self:_item(ROW, "Colorpicker", options.Name)
	item.Label = label(item.Frame, { Text = options.Name, Truncate = Enum.TextTruncate.AtEnd })
	local object = attachColor(self, item, options)
	object.Item = item
	register(self, object, options, item)
	return object
end

local function sliderTrack(parent)
	local track = new("Frame", { Bg = "Element", Position = Offset(5, 25), Size = Dim2(1, -10, 0, 4), Radius = FULL }, parent)
	local fill = new("Frame", { Bg = "Accent", Size = Dim2(0, 0, 1, 0), Radius = FULL }, track)
	local hit = new("TextButton", { Position = Offset(0, 18), Size = Dim2(1, 0, 0, 18), ZIndex = 4 }, parent)
	return track, fill, hit
end
local function sliderKnob(track)
	return new("Frame", { Bg = "Text", AnchorPoint = Vec2(0.5, 0.5), Size = Offset(10, 10), Radius = FULL, ZIndex = 3 }, track)
end
local function alphaAt(track, point)
	return clamp01((point.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X))
end

function Section:Slider(options)
	local item = self:_item(36, "Slider", options.Name)
	local caption = label(item.Frame, { Text = options.Name, Truncate = Enum.TextTruncate.AtEnd, Right = 70, RowH = 18 })
	local minimum, maximum = options.Min or 0, options.Max or 100
	local decimals, suffix = options.Decimals or 0, options.Suffix or ""
	local slider = { Value = minimum, Item = item, Callback = options.Callback }
	local box = new("TextBox", {
		Fg = "InactiveText", TextSize = 13, Text = "", Size = Offset(70, 18), Position = Dim2(1, -70, 0, 0),
		TextXAlignment = Enum.TextXAlignment.Right, ClearTextOnFocus = false,
	}, item.Frame)
	local track, fill, hit = sliderTrack(item.Frame)
	local knob = sliderKnob(track)
	local scale = 10 ^ decimals

	function slider:Set(value, silent)
		value = math.clamp(floor(value * scale + 0.5) / scale, minimum, maximum)
		local changed = value ~= slider.Value
		slider.Value = value
		box.Text = applyCase(formatNumber(value, decimals) .. suffix)
		local alpha = maximum == minimum and 0 or (value - minimum) / (maximum - minimum)
		fill.Size = Dim2(alpha, 0, 1, 0)
		knob.Position = Dim2(alpha, 0, 0.5, 0)
		if changed and not silent then fire(slider.Callback, value) end
	end
	box.Focused:Connect(function()
		box.Text = formatNumber(slider.Value, decimals)
		bind(box, "TextColor3", "Text")
	end)
	box.FocusLost:Connect(function()
		bind(box, "TextColor3", "InactiveText")
		local number = tonumber(string.match(box.Text, "%-?%d*%.?%d+") or "")
		if number then slider:Set(number) else slider:Set(slider.Value, true) end
	end)
	local function fromMouse(point) slider:Set(minimum + (maximum - minimum) * alphaAt(track, point)) end
	hit.InputBegan:Connect(function(input)
		if not isClick(input) then return end
		fromMouse(mousePos())
		beginDrag(fromMouse)
	end)
	slider:Set(options.Default or minimum, true)
	register(self, slider, options, item)
	return slider
end

function Section:RangeSlider(options)
	local item = self:_item(36, "Range Slider", options.Name)
	label(item.Frame, { Text = options.Name, Truncate = Enum.TextTruncate.AtEnd, Right = 100, RowH = 18 })
	local minimum, maximum = options.Min or 0, options.Max or 100
	local decimals, suffix = options.Decimals or 0, options.Suffix or ""
	local default = options.Default or { minimum, maximum }
	local range = { Value = { default[1], default[2] }, Item = item, Callback = options.Callback }
	local valueText = new("TextLabel", {
		Fg = "InactiveText", TextSize = 13, Size = Offset(100, 18), Position = Dim2(1, -100, 0, 0), TextXAlignment = Enum.TextXAlignment.Right,
	}, item.Frame)
	local track, fill, hit = sliderTrack(item.Frame)
	local lowKnob, highKnob = sliderKnob(track), sliderKnob(track)
	local scale = 10 ^ decimals
	local function snapped(v) return math.clamp(floor(v * scale + 0.5) / scale, minimum, maximum) end
	local function alphaOf(v) return maximum == minimum and 0 or (v - minimum) / (maximum - minimum) end

	function range:Set(value, silent)
		local low, high = snapped(math.min(value[1], value[2])), snapped(math.max(value[1], value[2]))
		local changed = low ~= range.Value[1] or high ~= range.Value[2]
		range.Value = { low, high }
		setText(valueText, formatNumber(low, decimals) .. suffix .. " - " .. formatNumber(high, decimals) .. suffix)
		local a, b = alphaOf(low), alphaOf(high)
		lowKnob.Position, highKnob.Position = Dim2(a, 0, 0.5, 0), Dim2(b, 0, 0.5, 0)
		fill.Position, fill.Size = Dim2(a, 0, 0, 0), Dim2(b - a, 0, 1, 0)
		if changed and not silent then fire(range.Callback, range.Value) end
	end
	local active = 1
	local function valueAt(point) return snapped(minimum + (maximum - minimum) * alphaAt(track, point)) end
	local function fromMouse(point)
		local value, nextValue = valueAt(point), { range.Value[1], range.Value[2] }
		if active == 1 then nextValue[1] = math.min(value, nextValue[2]) else nextValue[2] = math.max(value, nextValue[1]) end
		range:Set(nextValue)
	end
	hit.InputBegan:Connect(function(input)
		if not isClick(input) then return end
		local point = mousePos()
		local value = valueAt(point)
		local low, high = range.Value[1], range.Value[2]
		active = (low == high and value >= low or low ~= high and abs(value - low) > abs(value - high)) and 2 or 1
		fromMouse(point)
		beginDrag(fromMouse)
	end)
	range:Set(range.Value, true)
	register(self, range, options, item)
	return range
end

function Section:Dropdown(options)
	local win = self.Window
	local item = self:_item(ROW, "Dropdown", options.Name)
	item.Label = label(item.Frame, { Text = options.Name, Truncate = Enum.TextTruncate.AtEnd })
	local dropdown = {
		Options = options.Options or {}, Multi = options.Multi == true, Open = false, Item = item,
		Value = options.Multi and {} or options.Default, Callback = options.Callback,
	}
	if options.Multi and options.Default then
		for _, v in options.Default do dropdown.Value[v] = true end
	end
	local width = options.Width or 130
	local input = new("TextButton", { Size = Offset(width, 18), Radius = 4, BackgroundTransparency = 0 }, item.Frame)
	interactive(input, "Element")
	local stroke = new("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 1 }, input)
	bind(stroke, "Color", function() return dropdown.Open and Current.Accent or Current.Element end)
	local value = label(input, { Fg = "InactiveText", TextSize = 13, X = 6, RowH = 18, Right = 22, Truncate = Enum.TextTruncate.AtEnd })
	makeIcon(input, "chevron-down", 12, "InactiveText", nil, { AnchorPoint = Vec2(1, 0), Position = Dim2(1, -5, 0, 3) })
	addSlot(item, input, width, 18, 0)

	local panel = new("Frame", { Bg = "Element", Radius = 4, Border = "Outline", Visible = false, Size = Offset(10, 0), Active = true }, win.Dropdowns)
	local list = new("ScrollingFrame", { Position = Offset(0, 3), Size = Dim2(1, 0, 1, -6), ScrollBarThickness = 0, CanvasSize = Offset(0, 0) }, panel)
	local rows, panelH = {}, 0
	local RH = 22

	local function isSelected(option)
		if dropdown.Multi then return dropdown.Value[option] == true end
		return dropdown.Value == option
	end
	local function caption()
		if not dropdown.Multi then return dropdown.Value and tostring(dropdown.Value) or "None" end
		local names = {}
		for _, option in dropdown.Options do
			if dropdown.Value[option] then table.insert(names, tostring(option)) end
		end
		return #names > 0 and table.concat(names, ", ") or "None"
	end
	local function paint(animated)
		for _, row in rows do refresh(row.Text, animated) end
		setText(value, caption())
	end
	local function rebuild()
		for _, row in rows do row.Button:Destroy() end
		rows = {}
		for index, option in dropdown.Options do
			local row = { Option = option }
			row.Button = new("TextButton", { Position = Offset(0, (index - 1) * RH), Size = Dim2(1, 0, 0, RH) }, list)
			row.Text = label(row.Button, {
				Text = tostring(option), X = 8, TextSize = 13, RowH = RH, Right = 8, Truncate = Enum.TextTruncate.AtEnd,
				Fg = function() return isSelected(option) and Current.Accent or Current.InactiveText end,
			})
			row.Button.MouseButton1Click:Connect(function()
				if dropdown.Multi then
					dropdown.Value[option] = not dropdown.Value[option] or nil
					paint(true)
					fire(dropdown.Callback, dropdown.Value)
				else
					dropdown:Set(option)
					dropdown:Toggle(false)
				end
			end)
			table.insert(rows, row)
		end
		list.CanvasSize = Offset(0, #dropdown.Options * RH)
		paint(false)
	end
	local function follow()
		local p, s = input.AbsolutePosition, input.AbsoluteSize
		local screen = win.Screen.AbsoluteSize
		local flipped = p.Y + s.Y + 4 + panelH > screen.Y - 8 and p.Y - 4 - panelH > 8
		panel.Size = Offset(s.X, panelH)
		panel.Position = Offset(p.X, flipped and p.Y - 4 - panelH or p.Y + s.Y + 4)
	end
	dropdown.Follow = follow
	function dropdown:Toggle(open)
		if open == nil then open = not dropdown.Open end
		if open == dropdown.Open then return end
		dropdown.Open = open
		refresh(stroke, true)
		if open then
			if win.OpenDropdown and win.OpenDropdown ~= dropdown then win.OpenDropdown:Toggle(false) end
			win.OpenDropdown = dropdown
			panelH = math.clamp(#dropdown.Options, 1, options.MaxRows or 8) * RH + 6
			follow()
			panel.Visible = true
		else
			if win.OpenDropdown == dropdown then win.OpenDropdown = nil end
			panel.Visible = false
		end
	end
	function dropdown:Set(newValue, silent)
		if dropdown.Multi then
			dropdown.Value = {}
			for key, option in newValue do
				if option then dropdown.Value[type(key) == "string" and key or option] = true end
			end
		else
			dropdown.Value = newValue
		end
		paint(true)
		if not silent then fire(dropdown.Callback, dropdown.Multi and dropdown.Value or newValue) end
	end
	function dropdown:SetOptions(newOptions)
		dropdown.Options = newOptions
		rebuild()
		if dropdown.Open then
			panelH = math.clamp(#dropdown.Options, 1, options.MaxRows or 8) * RH + 6
			follow()
		end
	end
	dropdown.Input, dropdown.Panel = input, panel
	input.MouseButton1Click:Connect(function()
		if win.DropdownClosedBy == input and os.clock() - win.DropdownClosedAt < 0.25 then return end
		dropdown:Toggle()
	end)
	rebuild()
	register(self, dropdown, options, item)
	return dropdown
end

function Section:Button(options)
	local item = self:_item(28, "Button", options.Name)
	local button = new("TextButton", { Size = Dim2(1, 0, 1, 0), Radius = 4, BackgroundTransparency = 0 }, item.Frame)
	interactive(button, "Element", "HoveredElement", "Inline")
	local armed
	local text = label(button, {
		Text = options.Name, TextSize = 14, RowH = 28, X = 6, Right = 6, Truncate = Enum.TextTruncate.AtEnd,
		Fg = function() return armed and Current.Accent or Current.Text end,
	})
	text.TextXAlignment = Enum.TextXAlignment.Center
	local object = { Item = item, Instance = button, Callback = options.Callback }
	local confirm = options.Confirm or options.DoubleClick
	local function setArmed(state)
		armed = state
		setText(text, state and (options.ConfirmText or "Are you sure?") or options.Name)
		refresh(text, true)
	end
	button.MouseButton1Click:Connect(function()
		if not confirm then fire(object.Callback); return end
		if armed then setArmed(nil); fire(object.Callback); return end
		local mark = {}
		setArmed(mark)
		task.delay(options.ConfirmTime or 3, function() if armed == mark then setArmed(nil) end end)
	end)
	return object
end

function Section:Textbox(options)
	local item = self:_item(28, "Textbox", options.Name or options.Placeholder)
	local frame = new("Frame", { Bg = "Element", Size = Dim2(1, 0, 1, 0), Radius = 4, Border = "Outline" }, item.Frame)
	local box = new("TextBox", {
		Fg = "Text", PlaceholderText = options.Placeholder or options.Name or "", Text = options.Default or "", TextSize = 14,
		Position = Offset(8, 0), Size = Dim2(1, -16, 1, 0), ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd,
	}, frame)
	bind(box, "PlaceholderColor3", "InactiveText")
	local object = { Item = item, Instance = box, Value = box.Text, Callback = options.Callback }
	function object:Set(text, silent)
		box.Text = text
		object.Value = text
		if not silent then fire(object.Callback, text) end
	end
	local stroke = frame:FindFirstChildOfClass("UIStroke")
	local focused = false
	bind(stroke, "Color", function() return focused and Current.Accent or Current.Outline end)
	box.Focused:Connect(function() focused = true; refresh(stroke, true) end)
	box.FocusLost:Connect(function()
		focused = false
		refresh(stroke, true)
		object:Set(box.Text)
	end)
	register(self, object, options, item)
	return object
end

function Section:Listbox(options)
	local height = options.Height or 177
	local item = self:_item(height, "Listbox", options.Name)
	local frame = new("ScrollingFrame", { Bg = "Element", Size = Dim2(1, 0, 1, 0), Radius = 4, Border = "Outline", ScrollBarThickness = 0, CanvasSize = Offset(0, 0) }, item.Frame)
	local listbox = { Options = {}, Value = nil, Item = item, Callback = options.Callback }
	local rows = {}
	local emptyText = label(frame, { Fg = "InactiveText", Text = options.Empty or "Nothing here yet", TextSize = 13, X = 10, Y = 2, RowH = 24, Right = 8 })
	local function paint(animated)
		for _, row in rows do refresh(row.Text, animated) end
	end
	function listbox:Set(value, silent)
		listbox.Value = value
		paint(true)
		if not silent then fire(listbox.Callback, value) end
	end
	function listbox:SetOptions(list)
		for _, row in rows do row.Button:Destroy() end
		rows, listbox.Options = {}, list
		for index, option in list do
			local row = { Option = option }
			row.Button = new("TextButton", { Bg = "HoveredElement", BackgroundTransparency = 1, Position = Offset(2, 2 + (index - 1) * 24), Size = Dim2(1, -4, 0, 24), Radius = 3 }, frame)
			row.Text = label(row.Button, {
				Text = option, X = 8, TextSize = 13, RowH = 24, Right = 8, Truncate = Enum.TextTruncate.AtEnd,
				Fg = function() return listbox.Value == option and Current.Accent or Current.InactiveText end,
			})
			hoverable(row.Button, function() animate(row.Button, "BackgroundTransparency", 0.4) end, function() animate(row.Button, "BackgroundTransparency", 1) end)
			row.Button.MouseButton1Click:Connect(function() listbox:Set(option) end)
			table.insert(rows, row)
		end
		frame.CanvasSize = Offset(0, 4 + #list * 24)
		emptyText.Visible = #list == 0
		paint(false)
	end
	listbox:SetOptions(options.Options or {})
	return listbox
end

-------------------------------------------------------------------------------
-- Tab / Section
-------------------------------------------------------------------------------
local function sideOf(side)
	if side == 2 or (type(side) == "string" and string.lower(side) == "right") then return 2 end
	return 1
end

function Tab:Section(options)
	local win = self.Window
	local column = self.Columns[sideOf(options.Side)]
	self.Order = (self.Order or 0) + 1
	local outline = new("Frame", { Name = options.Name, Bg = "Outline", Size = Dim2(1, 0, 0, 59), Radius = 7, LayoutOrder = self.Order }, column)
	local inline = new("Frame", { Bg = "Background", Position = Offset(1, 1), Size = Dim2(1, -2, 1, -2), Radius = 6 }, outline)
	local header = new("TextButton", { Bg = "Tab", Size = Dim2(1, 0, 0, 35), Radius = 6 }, inline)
	new("Frame", { Bg = "Tab", AnchorPoint = Vec2(0, 1), Position = Dim2(0, 0, 1, 0), Size = Dim2(1, 0, 0, 6) }, header)
	new("Frame", { Bg = "Outline", AnchorPoint = Vec2(0, 1), Position = Dim2(0, 0, 1, 0), Size = Dim2(1, 0, 0, 1), ZIndex = 2 }, header)
	makeIcon(header, options.Icon or "box", 18, "Accent", nil, { Position = Offset(10, 8) })
	label(header, { Text = options.Name, X = 38, RowH = 35, TextSize = 15, Right = 10, Truncate = Enum.TextTruncate.AtEnd })
	local body = new("Frame", { Position = Offset(0, 35), Size = Dim2(1, 0, 0, 22) }, inline)
	local layout = listLayout(body, 10)
	padding(body, 10, 10, 12, 10)
	local function resize()
		-- AbsoluteContentSize is in screen pixels, so undo the DPI scale
		local height = math.ceil(layout.AbsoluteContentSize.Y / win.Scale.Scale - 0.01) + 22
		body.Size = Dim2(1, 0, 0, height)
		outline.Size = Dim2(1, 0, 0, height + 37)
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resize)
	resize()
	local section = setmetatable({ Window = win, Tab = self, Name = options.Name, Root = outline, Body = body, Items = {} }, Section)
	table.insert(win.Sections, section)
	return section
end

function Tab:SubTab() return self end
Section.Section = nil

function Window:Category(name)
	self.Order += 1
	local holder = new("Frame", { Size = Dim2(1, 0, 0, 20), LayoutOrder = self.Order }, self.TabList)
	label(holder, { Fg = "InactiveText", Text = name, TextSize = 11, X = 5, RowH = 20, Y = 4 })
end

function Window:Tab(options)
	self.Order += 1
	local tab = setmetatable({ Window = self, Name = options.Name, Order = 0 }, Tab)
	local button = new("TextButton", { Bg = "Background", Size = Dim2(1, 0, 0, 35), Radius = 7, LayoutOrder = self.Order }, self.TabList)
	tab.Button = button
	local hovering = false
	local isActive = function() return self.CurrentTab == tab end
	local color = function() return isActive() and Current.Accent or ((hovering and Current.Text) or Current.InactiveText) end
	local textColor = function() return (isActive() or hovering) and Current.Text or Current.InactiveText end
	tab.Icon = makeIcon(button, options.Icon or "box", 18, color, nil, { Position = Offset(10, 8) })
	tab.Label = label(button, { Text = options.Name, X = 40, RowH = 35, TextSize = 15, Fg = textColor, Right = 6, Truncate = Enum.TextTruncate.AtEnd })
	button.BackgroundTransparency = 1

	tab.Page = new("Frame", { Name = options.Name, Size = Dim2(1, 0, 1, 0), Visible = false })
	tab.Columns = {}
	for i = 1, 2 do
		local scroll = new("ScrollingFrame", {
			Position = i == 1 and Dim2(0, 10, 0, 10) or Dim2(0.5, 5, 0, 10), Size = Dim2(0.5, -15, 1, -20),
			ScrollBarThickness = 0, CanvasSize = Offset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ClipsDescendants = true,
		}, tab.Page)
		listLayout(scroll, 10)
		tab.Columns[i] = scroll
	end
	function tab.Paint()
		tab.Icon.Update(true)
		refresh(tab.Label, true)
		animate(button, "BackgroundTransparency", isActive() and 0 or 1)
	end
	hoverable(button, function() hovering = true; tab.Paint() end, function() hovering = false; tab.Paint() end)
	button.MouseButton1Click:Connect(function() self:SelectTab(tab) end)
	table.insert(self.Tabs, tab)
	if not self.CurrentTab then self:SelectTab(tab, true) end
	return tab
end

function Window:SelectTab(tab, instant)
	if tab.Parent then tab = tab.Parent end
	if self.CurrentTab == tab then return end
	local previous = self.CurrentTab
	self.CurrentTab = tab
	self:CloseFloating()
	if previous then previous.Page.Visible = false; previous.Page.Parent = nil; previous.Paint() end
	tab.Page.Parent = self.Pages
	tab.Page.Visible = true
	tab.Paint()
	if not instant then
		self.Veil.BackgroundTransparency = 0
		animate(self.Veil, "BackgroundTransparency", 1)
	end
end

-------------------------------------------------------------------------------
-- Popups, picker, keybind menu
-------------------------------------------------------------------------------
function Window:_popupFrame(width, height)
	local wrapper = new("Frame", { Bg = "Background", Size = Offset(width, height or 0), Visible = false, Active = true, Radius = 6, Border = "Outline" }, self.Popups)
	if not height then wrapper.AutomaticSize = Enum.AutomaticSize.Y end
	return wrapper
end

local function hidePopup(win, popup)
	win.LastPopupAnchor, win.LastPopupTime = popup.Anchor, os.clock()
	if popup.OnClose then popup.OnClose() end
	popup.Frame.Visible = false
end

function Window:ClosePopup(toParent)
	local popup = self.ActivePopup
	if not popup then return end
	local stack = self.PopupStack
	hidePopup(self, popup)
	self.ActivePopup = toParent and table.remove(stack) or nil
	if not toParent then
		for i = #stack, 1, -1 do hidePopup(self, table.remove(stack, i)) end
	end
end

function Window:CloseFloating()
	if self.OpenDropdown then self.OpenDropdown:Toggle(false) end
	self:ClosePopup()
end

function Window:_openPopup(popup, anchor, absolute)
	if self.LastPopupAnchor == anchor and os.clock() - self.LastPopupTime < 0.2 then return false end
	local stack = self.PopupStack
	while self.ActivePopup and not anchor:IsDescendantOf(self.ActivePopup.Frame) do
		hidePopup(self, self.ActivePopup)
		self.ActivePopup = table.remove(stack)
	end
	if self.ActivePopup then table.insert(stack, self.ActivePopup) end
	popup.Frame.ZIndex = #stack + 1
	popup.Frame.Visible = true
	local viewport, size = self.Screen.AbsoluteSize, popup.Frame.AbsoluteSize
	local x = math.clamp(floor(absolute.X), 8, math.max(8, viewport.X - size.X - 8))
	local y = math.clamp(floor(absolute.Y), 8, math.max(8, viewport.Y - size.Y - 8))
	popup.Anchor = anchor
	popup.Frame.Position = Offset(x, y)
	self.ActivePopup = popup
	return true
end

function Window:OpenKeybindMenu(chip, object)
	local menu = self.KeybindMenu
	menu.Target = object
	menu.Paint()
	local p, s = chip.AbsolutePosition, chip.AbsoluteSize
	self:_openPopup(menu, chip, Vec2(p.X, p.Y + s.Y + Metrics.Gap))
end

function Window:_buildKeybindMenu()
	local frame = self:_popupFrame(190, 78)
	local menu = { Frame = frame, Target = nil }
	local buttons = {}
	for i, mode in ModeOrder do
		local button = new("TextButton", { Bg = "Element", Position = Offset(10 + (i - 1) * 57, 10), Size = Offset(53, 24), Radius = 4 }, frame)
		interactive(button, "Element")
		local text = label(button, {
			Text = mode, TextSize = 13, RowH = 24,
			Fg = function() return (menu.Target and menu.Target.Mode == mode) and Current.Accent or Current.InactiveText end,
		})
		text.TextXAlignment = Enum.TextXAlignment.Center
		buttons[mode] = { Button = button, Text = text }
		button.MouseButton1Click:Connect(function()
			if menu.Target and menu.Target:SetMode(mode) then menu.Paint() end
		end)
	end
	local reset = new("TextButton", { Position = Offset(10, 44), Size = Offset(170, 24), Radius = 4, BackgroundTransparency = 0 }, frame)
	interactive(reset, "Element", "HoveredElement", "Inline")
	local rt = label(reset, { Text = "Reset", TextSize = 13, RowH = 24 })
	rt.TextXAlignment = Enum.TextXAlignment.Center
	function menu.Paint()
		local target = menu.Target
		if not target then return end
		for _, mode in ModeOrder do
			local entry = buttons[mode]
			entry.Button.Visible = not target.Modes or target.Modes[mode] == true
			refresh(entry.Text, true)
		end
	end
	reset.MouseButton1Click:Connect(function()
		if menu.Target then menu.Target:Set(nil) end
		self:ClosePopup()
	end)
	self.KeybindMenu = menu
end

local ColorClipboard

function Window:OpenPicker(swatch, color)
	local picker = self.Picker
	if self.LastPopupAnchor == swatch and os.clock() - self.LastPopupTime < 0.2 then return end
	local p, s = swatch.AbsolutePosition, swatch.AbsoluteSize
	picker.Target = color
	picker.Sync()
	self:_openPopup(picker, swatch, Vec2(p.X - 8, p.Y + s.Y + Metrics.Pad))
end

function Window:_buildPicker()
	local W = 190
	local frame = self:_popupFrame(W, 272)
	local picker = { Frame = frame, Target = nil, H = 0, S = 0, V = 1, Alpha = 0, Dragging = false }
	local barW = W - 20

	local sv = new("Frame", { BackgroundTransparency = 0, Position = Offset(10, 10), Size = Offset(barW, 130), Radius = 4 }, frame)
	local white = new("Frame", { BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1), Size = Dim2(1, 0, 1, 0), Radius = 4 }, sv)
	new("UIGradient", { Transparency = NumberSequence.new(0, 1) }, white)
	local black = new("Frame", { BackgroundTransparency = 0, BackgroundColor3 = Color3.new(0, 0, 0), Size = Dim2(1, 0, 1, 0), Radius = 4 }, sv)
	new("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, black)

	local function knobOf(parent)
		local knob = new("Frame", { BackgroundTransparency = 0, AnchorPoint = Vec2(0.5, 0.5), Size = Offset(10, 10), Radius = FULL, ZIndex = 3 }, parent)
		local ring = new("UIStroke", { Thickness = 2 }, knob)
		bind(ring, "Color", "Text")
		return knob
	end
	local svKnob = knobOf(sv)

	local hue = new("Frame", { BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1), Position = Offset(10, 150), Size = Offset(barW, 10), Radius = 5 }, frame)
	local keys = {}
	for i = 0, 6 do table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i / 6) % 1, 1, 1))) end
	new("UIGradient", { Color = ColorSequence.new(keys) }, hue)
	local hueKnob = knobOf(hue)

	local alphaBar = new("Frame", { BackgroundTransparency = 0, BackgroundColor3 = RGB(70, 70, 74), Position = Offset(10, 168), Size = Offset(barW, 10), Radius = 5 }, frame)
	local alphaFill = new("Frame", { BackgroundTransparency = 0, Size = Dim2(1, 0, 1, 0), Radius = 5 }, alphaBar)
	new("UIGradient", { Transparency = NumberSequence.new(0, 1) }, alphaFill)
	local alphaKnob = knobOf(alphaBar)

	local hexBox = new("TextBox", {
		Fg = "Text", Text = "", TextSize = 13, ClearTextOnFocus = false, Bg = "Element", Radius = 4,
		Position = Offset(10, 186), Size = Offset(barW, 22), TextXAlignment = Enum.TextXAlignment.Center,
	}, frame)

	local modes = { "None", "Rainbow", "Pulse" }
	local modeButtons = {}
	for i, mode in modes do
		local b = new("TextButton", { Bg = "Element", Position = Offset(10 + (i - 1) * 57, 214), Size = Offset(53, 22), Radius = 4 }, frame)
		interactive(b, "Element")
		local t = label(b, { Text = mode, TextSize = 12, RowH = 22, Fg = function() return (picker.Target and picker.Target.Animation == mode) and Current.Accent or Current.InactiveText end })
		t.TextXAlignment = Enum.TextXAlignment.Center
		modeButtons[mode] = t
		b.MouseButton1Click:Connect(function()
			if picker.Target then picker.Target:SetAnimation(mode) end
			for _, tx in modeButtons do refresh(tx, true) end
		end)
	end
	local function actionButton(text, x, click)
		local b = new("TextButton", { Position = Offset(x, 242), Size = Offset(83, 22), Radius = 4, BackgroundTransparency = 0 }, frame)
		interactive(b, "Element", "HoveredElement", "Inline")
		local t = label(b, { Text = text, TextSize = 13, RowH = 22 })
		t.TextXAlignment = Enum.TextXAlignment.Center
		b.MouseButton1Click:Connect(click)
	end
	actionButton("Copy", 10, function()
		local target = picker.Target
		if not target then return end
		ColorClipboard = { Value = target.Value, Alpha = target.Alpha }
		if typeof(setclipboard) == "function" then pcall(setclipboard, "#" .. target.Value:ToHex()) end
		self:Notify("Copied #" .. target.Value:ToHex())
	end)
	actionButton("Paste", 97, function()
		local saved = ColorClipboard
		if not saved and typeof(getclipboard) == "function" then
			local ok, text = pcall(getclipboard)
			local hex = ok and string.match(tostring(text), "#?(%x%x%x%x%x%x)")
			if hex then saved = { Value = Color3.fromHex(hex), Alpha = 0 } end
		end
		if not saved or not picker.Target then return end
		picker.Target:Set(saved.Value, saved.Alpha)
		picker.Sync()
	end)

	local function paint()
		local color = Color3.fromHSV(picker.H, picker.S, picker.V)
		local pure = Color3.fromHSV(picker.H, 1, 1)
		sv.BackgroundColor3 = pure
		svKnob.BackgroundColor3 = color
		svKnob.Position = Dim2(picker.S, 0, 1 - picker.V, 0)
		hueKnob.Position = Dim2(picker.H, 0, 0.5, 0)
		hueKnob.BackgroundColor3 = pure
		alphaFill.BackgroundColor3 = color
		alphaKnob.Position = Dim2(1 - picker.Alpha, 0, 0.5, 0)
		alphaKnob.BackgroundColor3 = color
		hexBox.Text = string.format("#%s  a:%.2f", color:ToHex(), 1 - picker.Alpha)
	end
	local function commit()
		paint()
		if picker.Target then picker.Target:Set(Color3.fromHSV(picker.H, picker.S, picker.V), picker.Alpha) end
	end
	function picker.Sync(keepAnimation)
		local target = picker.Target
		if not target then return end
		local source = (keepAnimation and target.Animation ~= "None") and target.Value or target.Base
		local h, s, v = source:ToHSV()
		if s > 0 and v > 0 then picker.H = h end
		picker.S, picker.V, picker.Alpha = s, v, target.Alpha or 0
		paint()
		for _, tx in modeButtons do refresh(tx, false) end
	end
	hexBox.FocusLost:Connect(function()
		local hex = string.match(hexBox.Text, "#?(%x%x%x%x%x%x)")
		if hex and picker.Target then
			local c = Color3.fromHex(hex)
			picker.Target:Set(c)
			picker.Sync()
		else
			paint()
		end
	end)
	local function dragArea(area, update)
		local hit = new("TextButton", { Position = Offset(-6, -6), Size = Dim2(1, 12, 1, 12), ZIndex = 5 }, area)
		hit.InputBegan:Connect(function(input)
			if not isClick(input) then return end
			picker.Dragging = true
			update(mousePos())
			beginDrag(update, function() picker.Dragging = false end)
		end)
	end
	dragArea(sv, function(point)
		picker.S = clamp01((point.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X)
		picker.V = 1 - clamp01((point.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y)
		commit()
	end)
	dragArea(hue, function(point)
		picker.H = math.min(clamp01((point.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X), 0.9999)
		commit()
	end)
	dragArea(alphaBar, function(point)
		picker.Alpha = 1 - clamp01((point.X - alphaBar.AbsolutePosition.X) / alphaBar.AbsoluteSize.X)
		commit()
	end)
	self.Picker = picker
end

-------------------------------------------------------------------------------
-- Hotkeys / watermark / notifications
-------------------------------------------------------------------------------
local function hotkeyAssigned(object)
	return object.Key ~= nil and object.Key ~= Enum.KeyCode.Unknown
end

function Window:_layoutHotkeys()
	for _, object in self.HotkeyOrder do
		local entry = self.HotkeyEntries[object]
		if entry then
			local want = true
			if self.HotkeyOnlyAssigned and not hotkeyAssigned(object) then want = false end
			if self.HotkeyOnlyEnabled and not entry.IsOn() then want = false end
			entry.Frame.Visible = want
		end
	end
end

function Window:SetHotkeyFilter(onlyAssigned, onlyEnabled)
	if onlyAssigned ~= nil then self.HotkeyOnlyAssigned = onlyAssigned == true end
	if onlyEnabled ~= nil then self.HotkeyOnlyEnabled = onlyEnabled == true end
	self:_layoutHotkeys()
end

function Window:RegisterHotkey(object, toggle)
	if self.HotkeyEntries[object] then return end
	local entry = { Object = object, Toggle = toggle, Flash = false }
	local row = new("Frame", { Bg = "Background", Size = Dim2(1, 0, 0, 22), Radius = 5, Border = "Outline", LayoutOrder = #self.HotkeyOrder + 2, Visible = false }, self.HotkeyList)
	entry.Frame = row
	local function isOn()
		if toggle then return toggle.Value == true end
		return object.State == true
	end
	entry.IsOn = isOn
	local function active()
		if object.Mode == "Press" then return entry.Flash end
		return isOn()
	end
	local name = label(row, {
		Text = object.Name or "Key", TextSize = 12, X = 8, RowH = 22, Right = 44, Truncate = Enum.TextTruncate.AtEnd,
		Fg = function() return active() and Current.Accent or Current.InactiveText end,
	})
	local keyLabel = new("TextLabel", { Fg = "InactiveText", TextSize = 12, Size = Offset(38, 22), Position = Dim2(1, -44, 0, 0), TextXAlignment = Enum.TextXAlignment.Right }, row)
	function entry.Update()
		setText(keyLabel, keyName(object.Key))
		refresh(name, true)
	end
	function entry.Pulse()
		entry.Flash = true
		entry.Update()
		task.delay(0.18, function()
			entry.Flash = false
			if row.Parent then entry.Update() end
		end)
	end
	local lastKey, lastMode, lastOn = object.Key, object.Mode, isOn()
	self.HotkeyPolls = self.HotkeyPolls or {}
	table.insert(self.HotkeyPolls, function()
		if not row.Parent then return end
		local on = isOn()
		if object.Key ~= lastKey or object.Mode ~= lastMode or on ~= lastOn then
			lastKey, lastMode, lastOn = object.Key, object.Mode, on
			entry.Update()
			self:_layoutHotkeys()
		end
	end)
	if not self.HotkeyPollConnection then
		local accumulated = 0
		self.HotkeyPollConnection = RunService.Heartbeat:Connect(function(dt)
			accumulated += dt
			if accumulated < 1 / 15 then return end
			accumulated = 0
			for _, step in self.HotkeyPolls do step() end
		end)
		table.insert(self.Connections, self.HotkeyPollConnection)
	end
	self.HotkeyEntries[object] = entry
	table.insert(self.HotkeyOrder, object)
	entry.Update()
	self:_layoutHotkeys()
end

function Window:SetHotkeyActive(object)
	local entry = self.HotkeyEntries[object]
	if not entry then return end
	entry.Update()
	self:_layoutHotkeys()
end

function Window:Notify(options)
	if type(options) == "string" then options = { Text = options } end
	local text = options.Text or (options.Title and options.Description and options.Title .. ": " .. options.Description) or options.Description or options.Title or ""
	local duration = options.Duration or options.Time or 3
	local frame = new("Frame", { Bg = "Background", Size = Offset(0, 0), AutomaticSize = Enum.AutomaticSize.XY, Radius = 6, Border = "Outline" }, self.Notifications)
	padding(frame, 0, 12, 0, 12)
	local bar = new("Frame", { Bg = "Accent", Size = Offset(3, 14), Position = Offset(-8, 0), AnchorPoint = Vec2(0, 0), Radius = FULL }, frame)
	bar.Position = Dim2(0, -6, 0.5, -7)
	local lbl = new("TextLabel", { Fg = "Text", Text = text, TextSize = 13, Size = Offset(0, 28), AutomaticSize = Enum.AutomaticSize.X, TextXAlignment = Enum.TextXAlignment.Left }, frame)
	task.delay(duration, function()
		if not frame.Parent then return end
		animate(frame, "BackgroundTransparency", 1)
		animate(lbl, "TextTransparency", 1)
		animate(bar, "BackgroundTransparency", 1)
		local stroke = frame:FindFirstChildOfClass("UIStroke")
		if stroke then animate(stroke, "Transparency", 1) end
		task.delay(0.25, function() frame:Destroy() end)
	end)
	if #self.Notifications:GetChildren() > 8 then
		for _, child in self.Notifications:GetChildren() do
			if child:IsA("Frame") then child:Destroy() break end
		end
	end
end

function Window:_buildWatermark(options)
	local player = Players.LocalPlayer
	local frame = new("Frame", { Bg = "Background", Size = Offset(0, 28), AutomaticSize = Enum.AutomaticSize.X, Radius = 6, Border = "Outline", Active = true }, self.Screen)
	padding(frame, 0, 12, 0, 12)
	local text = new("TextLabel", { Fg = "Text", Text = "", TextSize = 13, Size = Offset(0, 28), AutomaticSize = Enum.AutomaticSize.X, RichText = true }, frame)
	self.Watermark = frame
	local show = {}
	for _, key in WatermarkDefaults do show[key] = true end
	local started, fps = os.clock(), 60
	local function ping()
		local ok, value = pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
		return ok and value or 0
	end
	local producers = {
		Script = function() return options.Script or "script" end,
		Build = function() return options.Build or "release" end,
		Name = function() return ("%s (@%s)"):format(player.DisplayName, player.Name) end,
		FPS = function() return fps .. " fps" end,
		Ping = function() return floor(ping()) .. " ms" end,
		Time = function() return os.date("%H:%M") end,
		Session = function()
			local s = floor(os.clock() - started)
			return ("%d:%02d:%02d"):format(s // 3600, s % 3600 // 60, s % 60)
		end,
	}
	local function update()
		local parts = {}
		for _, key in WatermarkOptions do
			if show[key] then table.insert(parts, producers[key]()) end
		end
		text.Text = applyCase(table.concat(parts, "  |  "))
	end
	function self:SetWatermarkItems(set)
		table.clear(show)
		for key, on in set do
			if on == true and producers[key] then show[key] = true
			elseif type(on) == "string" and producers[on] then show[on] = true end
		end
		update()
	end
	local accumulated, frames = 0, 0
	table.insert(self.Connections, RunService.Heartbeat:Connect(function(dt)
		accumulated += dt
		frames += 1
		if accumulated < 0.5 then return end
		fps, accumulated, frames = round(frames / accumulated), 0, 0
		update()
	end))
	update()
	self:_makeDraggable(frame, frame)
end

function Window:_buildHotkeys()
	local holder = new("Frame", { Size = Offset(160, 0), AutomaticSize = Enum.AutomaticSize.Y }, self.Screen)
	listLayout(holder, 4)
	local head = new("Frame", { Bg = "Background", Size = Dim2(1, 0, 0, 24), Radius = 6, Border = "Outline", Active = true, LayoutOrder = 1 }, holder)
	makeIcon(head, "keyboard", 14, "Accent", nil, { Position = Offset(8, 5) })
	label(head, { Text = "Hotkeys", TextSize = 12, X = 28, RowH = 24 })
	self.Hotkeys, self.HotkeyList = holder, holder
	self:_makeDraggable(head, holder)
end

function Window:_fadeOverlay(frame, show)
	frame.Visible = show and self.Visible
	self.OverlayWanted[frame] = show
end

-------------------------------------------------------------------------------
-- Window behaviour
-------------------------------------------------------------------------------
local function guiParent(screen)
	local ok = false
	if typeof(gethui) == "function" then ok = pcall(function() screen.Parent = gethui() end) end
	if not ok then ok = pcall(function() screen.Parent = game:GetService("CoreGui") end) end
	if not ok or not screen.Parent then screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end
end

-- The window itself stays still while dragging: only an outline in its own ScreenGui moves,
-- so the big UI tree is repositioned once, on release.
function Window:_ghost()
	if self.Ghost then return self.Ghost end
	local screen = new("ScreenGui", { Name = "\0", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 101 })
	guiParent(screen)
	local frame = new("Frame", { Visible = false, Radius = 10 }, screen)
	local stroke = new("UIStroke", { Thickness = 2 }, frame)
	bind(stroke, "Color", "Accent")
	self.Ghost, self.GhostScreen = frame, screen
	return frame
end

function Window:_makeDraggable(handle, target)
	handle.InputBegan:Connect(function(input)
		if not isClick(input) or self.Dragging then return end
		self.Dragging = true
		self:CloseFloating()
		local start, origin = mousePos(), target.Position
		local goal = origin
		local ghost = self.OutlineDrag and target == self.Holder and self:_ghost() or nil
		if ghost then
			ghost.Size = Offset(target.AbsoluteSize.X, target.AbsoluteSize.Y)
			ghost.Position = origin
			ghost.Visible = true
		end
		beginDrag(function(point)
			local d = point - start
			local screen = self.Screen.AbsoluteSize
			goal = Offset(
				round(math.clamp(origin.X.Offset + d.X, -target.AbsoluteSize.X + 60, screen.X - 60)),
				round(math.clamp(origin.Y.Offset + d.Y, 0, screen.Y - 30)))
			local moving = ghost or target
			moving.Position = goal
		end, function()
			self.Dragging = false
			if ghost then
				ghost.Visible = false
				target.Position = goal
			end
		end)
	end)
end

function Window:SetVisible(visible)
	if self.Visible == visible then return end
	self.Visible = visible
	self:CloseFloating()
	self.Holder.Visible = visible
end
function Window:Toggle() self:SetVisible(not self.Visible) end
function Window:toggle_menu(v) self:SetVisible(v) end

function Window:SetSize(width, height)
	width = math.max(width, self.MinSize.X)
	height = math.max(height, self.MinSize.Y)
	self.Width, self.Height = width, height
	self.Holder.Size = Offset(width, height)
end

function Window:SetDPI(value)
	value = math.clamp(floor(value * 100 + 0.5) / 100, 0.5, 1.5)
	if value == self.DPI then return end
	self:CloseFloating()
	self.DPI = value
	self.Scale.Scale = value
end

local PresetOrder = { "Default", "Compact", "Large", "Mobile" }
local PresetData = {
	Default = { Size = Vec2(Metrics.WindowW, Metrics.WindowH), DPI = 1 },
	Compact = { Size = Vec2(Metrics.MinWindowW, Metrics.MinWindowH), DPI = 0.9 },
	Large = { Size = Vec2(820, 640), DPI = 1.1 },
}
function Window:ApplyPreset(name)
	local preset = PresetData[name]
	if name == "Mobile" then
		local view = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vec2(800, 360)
		preset = { Size = Vec2(math.clamp(view.X - 40, 400, 560), math.clamp(view.Y - 40, 260, 420)), DPI = 1 }
		self.MinSize = Vec2(400, 260)
	elseif preset then
		self.MinSize = self.BaseMinSize
	end
	if not preset then return end
	self:CloseFloating()
	self:SetDPI(preset.DPI)
	self:SetSize(preset.Size.X, preset.Size.Y)
end

function Window:_syncThemeRows()
	self.ThemePending = false
	for _, row in self.ThemeRows do
		row.Color:Set(Current[row.Key], nil, true)
		row.Color.Base = Current[row.Key]
	end
	refreshAll()
end

function Window:ApplyTheme(name, silent)
	local theme = Themes[name]
	if not theme then return end
	for _, row in self.ThemeRows do
		row.Color.Animation = "None"
	end
	for key, value in theme do Current[key] = value end
	self.ThemeName = name
	self:_syncThemeRows()
	if not silent then self:Notify(('Applied "%s" theme.'):format(name)) end
end

function Window:SetThemeColor(key, color)
	Current[key] = color
	self.ThemePending = true
end

function Window:SetCasing(name, silent)
	Casing = name
	applyTextSettings()
	if not silent then self:Notify(('Set casing to "%s".'):format(name)) end
end
function Window:SetFont(name)
	FontFamily = Fonts[name] or name
	applyTextSettings()
end
function Window:SetTextWeight(name)
	BodyWeight = Enum.FontWeight[name]
	applyTextSettings()
end

function Window:OnUnload(callback) table.insert(self.UnloadCallbacks, callback) end
function Window:AddTab(name, icon) return self:Tab({ Name = name, Icon = icon }) end

-------------------------------------------------------------------------------
-- Configs / themes (same files and format as Blossom)
-------------------------------------------------------------------------------
local ConfigMemory = {}
local function configPath(name) return "Blossom/" .. name .. ".json" end

local function roundNumbers(value)
	if type(value) == "number" then return math.round(value * 10000) / 10000 end
	if type(value) == "table" then
		local copy = {}
		for k, v in value do copy[k] = roundNumbers(v) end
		return copy
	end
	return value
end

local function encodeValue(object)
	if object.Swatch then
		local value = { Color = "#" .. object.Base:ToHex(), Alpha = roundNumbers(object.Alpha) }
		if object.Animation ~= "None" then value.Animation = object.Animation end
		return value
	elseif object.Chip then
		return { Key = object.Key and object.Key.Name or "None", Mode = object.Mode }
	elseif object.Multi then
		local list = {}
		for option, enabled in object.Value do if enabled then table.insert(list, option) end end
		table.sort(list)
		return list
	end
	return roundNumbers(object.Value)
end

local function applyValue(object, value)
	if object.Swatch then
		local isTable = type(value) == "table"
		object:Set(Color3.fromHex(isTable and value.Color or value), isTable and value.Alpha or nil)
		object:SetAnimation(isTable and value.Animation or nil)
	elseif object.Chip then
		if value.Mode then object:SetMode(value.Mode) end
		local key = nil
		if value.Key and value.Key ~= "None" and value.Key ~= false then
			key = string.find(value.Key, "MouseButton", 1, true) and Enum.UserInputType[value.Key] or Enum.KeyCode[value.Key]
		end
		object:Set(key)
	else
		object:Set(value)
	end
end

function Window:_snapshot()
	local data = { _format = "Blossom config", _version = 2 }
	for flag, object in self.Flags do
		local value = encodeValue(object)
		if value ~= nil then
			local tab, section, name = string.match(flag, "^([^/]+)/([^/]+)/(.+)$")
			if tab then
				data[tab] = data[tab] or {}
				data[tab][section] = data[tab][section] or {}
				data[tab][section][name] = value
			else
				data._custom = data._custom or {}
				data._custom[flag] = value
			end
		end
	end
	return data
end
function Window:ExportConfig() return HttpService:JSONEncode(self:_snapshot()) end
function Window:_serialize() return self:ExportConfig() end

function Window:_deserialize(json)
	local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
	if not ok or type(data) ~= "table" then return false, 0 end
	local applied = 0
	local function apply(flag, value)
		local object = self.Flags[flag]
		if object and pcall(applyValue, object, value) then applied += 1 end
	end
	for key, value in data do
		if string.sub(key, 1, 1) ~= "_" or key == "_custom" then
			if self.Flags[key] then apply(key, value)
			elseif type(value) == "table" then
				for inner, item in value do
					if key == "_custom" then apply(inner, item)
					elseif type(item) == "table" then
						for name, entry in item do apply(key .. "/" .. inner .. "/" .. name, entry) end
					end
				end
			end
		end
	end
	return applied > 0, applied
end
function Window:ImportConfig(text) return self:_deserialize(text) end

function Window:ListConfigs()
	local names = {}
	if typeof(listfiles) == "function" and typeof(isfolder) == "function" and isfolder("Blossom") then
		for _, path in listfiles("Blossom") do
			local name = string.match(path, "([^/\\]+)%.json$")
			if name then table.insert(names, name) end
		end
	else
		for name in ConfigMemory do table.insert(names, name) end
	end
	table.sort(names)
	return names
end
function Window:SearchConfigs(query)
	query = string.lower(query or "")
	if query == "" then return self:ListConfigs() end
	local found = {}
	for _, name in self:ListConfigs() do
		if string.find(string.lower(name), query, 1, true) then table.insert(found, name) end
	end
	return found
end
function Window:GetConfigText(name)
	if typeof(readfile) == "function" and typeof(isfile) == "function" and isfile(configPath(name)) then return readfile(configPath(name)) end
	return ConfigMemory[name]
end
function Window:SaveConfig(name)
	local json = self:_serialize()
	if typeof(writefile) == "function" then
		if typeof(isfolder) == "function" and not isfolder("Blossom") then makefolder("Blossom") end
		writefile(configPath(name), json)
	else
		ConfigMemory[name] = json
	end
end
function Window:LoadConfig(name)
	local json = self:GetConfigText(name)
	if json then return self:_deserialize(json) end
	return false
end
function Window:DeleteConfig(name)
	if typeof(delfile) == "function" and typeof(isfile) == "function" and isfile(configPath(name)) then delfile(configPath(name)) end
	ConfigMemory[name] = nil
end

local THEME_DIR = "Blossom/Themes"
local ThemeMemory, UserThemes = {}, {}
local function cleanName(text)
	return (string.gsub(text, '[\\/:*?"<>|]', ""):match("^%s*(.-)%s*$"))
end

function Window:ListThemes()
	local names = {}
	if typeof(listfiles) == "function" and typeof(isfolder) == "function" and isfolder(THEME_DIR) then
		for _, path in listfiles(THEME_DIR) do
			local name = string.match(path, "([^/\\]+)%.json$")
			if name then table.insert(names, name) end
		end
	else
		for name in ThemeMemory do table.insert(names, name) end
	end
	table.sort(names)
	return names
end

function Window:SaveTheme(name)
	local data = {}
	for key, color in Current do data[key] = color:ToHex() end
	local json = HttpService:JSONEncode(data)
	if typeof(writefile) == "function" then
		if typeof(isfolder) == "function" then
			if not isfolder("Blossom") then makefolder("Blossom") end
			if not isfolder(THEME_DIR) then makefolder(THEME_DIR) end
		end
		writefile(THEME_DIR .. "/" .. name .. ".json", json)
	else
		ThemeMemory[name] = json
	end
	Themes[name], UserThemes[name], self.ThemeName = table.clone(Current), true, name
	if not table.find(ThemeOrder, name) then table.insert(ThemeOrder, name) end
end

function Window:ExportTheme(name)
	local theme = name and Themes[name] or Current
	if not theme then return nil end
	local data = {}
	for key in Current do
		local color = theme[key]
		if typeof(color) == "Color3" then data[key] = color:ToHex() end
	end
	return HttpService:JSONEncode(data)
end

function Window:ImportTheme(json, name)
	if type(json) ~= "string" or json == "" then return false, 0 end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
	if not ok or type(data) ~= "table" then return false, 0 end
	local theme, applied = table.clone(Current), 0
	for key, hex in data do
		if theme[key] ~= nil and type(hex) == "string" then
			local valid, color = pcall(Color3.fromHex, hex)
			if valid then theme[key] = color; applied += 1 end
		end
	end
	if applied == 0 then return false, 0 end
	local themeName = cleanName(name or "")
	if themeName ~= "" then
		if Themes[themeName] and not UserThemes[themeName] then return false, 0 end
		Themes[themeName], UserThemes[themeName] = theme, true
		if not table.find(ThemeOrder, themeName) then table.insert(ThemeOrder, themeName) end
		self.ThemeName = themeName
	else
		self.ThemeName = "Custom"
	end
	for _, row in self.ThemeRows do
		row.Color.Animation = "None"
	end
	for key, color in theme do Current[key] = color end
	self:_syncThemeRows()
	if themeName ~= "" then self:SaveTheme(themeName) end
	return true, applied
end

function Window:LoadTheme(name, apply)
	local path, json = THEME_DIR .. "/" .. name .. ".json", nil
	if typeof(readfile) == "function" and typeof(isfile) == "function" and isfile(path) then json = readfile(path) else json = ThemeMemory[name] end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, json or "")
	if not ok or type(data) ~= "table" then return false end
	local theme = table.clone(Current)
	for key, hex in data do
		if theme[key] ~= nil then pcall(function() theme[key] = Color3.fromHex(hex) end) end
	end
	Themes[name], UserThemes[name] = theme, true
	if not table.find(ThemeOrder, name) then table.insert(ThemeOrder, name) end
	if apply ~= false then self:ApplyTheme(name, true) end
	return true
end

function Window:DeleteTheme(name)
	local path = THEME_DIR .. "/" .. name .. ".json"
	if typeof(delfile) == "function" and typeof(isfile) == "function" and isfile(path) then delfile(path) end
	ThemeMemory[name] = nil
	if UserThemes[name] then
		UserThemes[name], Themes[name] = nil, nil
		local i = table.find(ThemeOrder, name)
		if i then table.remove(ThemeOrder, i) end
	end
end

local AUTOLOAD_PATH = "Blossom/autoload.txt"
local AutoloadMemory
local function readAutoload()
	if typeof(readfile) == "function" and typeof(isfile) == "function" then
		return isfile(AUTOLOAD_PATH) and readfile(AUTOLOAD_PATH) or nil
	end
	return AutoloadMemory
end
local function writeAutoload(name)
	if typeof(writefile) ~= "function" then AutoloadMemory = name
	elseif name then
		if typeof(isfolder) == "function" and not isfolder("Blossom") then makefolder("Blossom") end
		writefile(AUTOLOAD_PATH, name)
	elseif typeof(delfile) == "function" and isfile(AUTOLOAD_PATH) then
		delfile(AUTOLOAD_PATH)
	end
end

-- Settings tab (init)
function Window:BuildSettings(tab)
	local selected
	local saved = readAutoload()
	local autoloadOn, autoloadName = saved ~= nil, saved
	local autoloadList
	local menu = tab:Section({ Name = "Menu", Icon = "box", Side = 1 })
	local menuBind = menu:Keybind({ Name = "Menu Key", Default = self.MenuKey, NoSave = true, Hotkey = false })
	menuBind.OnKeyChanged = function() self.MenuKey = menuBind.Key end
	local watermark = menu:Toggle({ Name = "Watermark", Default = true, NoSave = true, Gear = true, Callback = function(v) self:_fadeOverlay(self.Watermark, v) end })
	watermark.Gear:Dropdown({ Name = "Show", Options = WatermarkOptions, Default = WatermarkDefaults, Multi = true, MaxRows = #WatermarkOptions, Callback = function(set) self:SetWatermarkItems(set) end })
	local hotkeyList = menu:Toggle({ Name = "Hotkey List", Default = true, Gear = true, Callback = function(v) self:_fadeOverlay(self.Hotkeys, v) end })
	hotkeyList.Gear:Toggle({ Name = "Only Assigned", Default = self.HotkeyOnlyAssigned, Callback = function(v) self:SetHotkeyFilter(v, nil) end })
	hotkeyList.Gear:Toggle({ Name = "Only Enabled", Default = self.HotkeyOnlyEnabled, Callback = function(v) self:SetHotkeyFilter(nil, v) end })
	local fontName = "Inter"
	for name, family in Fonts do if family == FontFamily then fontName = name end end
	menu:Dropdown({ Name = "Font", Options = FontOrder, Default = fontName, Callback = function(v) self:SetFont(v) end })
	menu:Dropdown({ Name = "Text Weight", Options = WeightOrder, Default = BodyWeight.Name, Callback = function(v) self:SetTextWeight(v) end })
	local dpiSlider
	menu:Dropdown({ Name = "Preset", Options = PresetOrder, Default = "Default", NoSave = true, Callback = function(v)
		self:ApplyPreset(v)
		if dpiSlider then dpiSlider:Set(self.DPI * 100, true) end
	end })
	local dpiToken = 0
	dpiSlider = menu:Slider({ Name = "DPI Scale", Min = 50, Max = 150, Default = 100, Suffix = "%", NoSave = true, Callback = function(v)
		dpiToken += 1
		local token = dpiToken
		task.spawn(function()
			task.wait(0.3)
			while token == dpiToken and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do task.wait(0.1) end
			if token == dpiToken then self:SetDPI(v / 100) end
		end)
	end })
	menu:Toggle({ Name = "Outline Drag", Default = self.OutlineDrag, Callback = function(v) self.OutlineDrag = v end })
	if not self.HideUnload then menu:Button({ Name = "Unload", Confirm = true, Callback = function() self:Destroy() end }) end

	local profiles = tab:Section({ Name = "Profiles", Icon = "box", Side = 1 })
	profiles:Label({ Name = "Configs" })
	local searchBox = profiles:Textbox({ Placeholder = "Search configs", NoSave = true })
	local listbox = profiles:Listbox({ Height = 177, Empty = "No configs yet", Options = self:ListConfigs(), Callback = function(v) selected = v end })
	local nameBox = profiles:Textbox({ Placeholder = "Config name", NoSave = true })
	local function refreshList()
		listbox:SetOptions(self:SearchConfigs(searchBox.Instance.Text))
		autoloadList:SetOptions(self:ListConfigs())
	end
	searchBox.Instance:GetPropertyChangedSignal("Text"):Connect(function()
		listbox:SetOptions(self:SearchConfigs(searchBox.Instance.Text))
	end)
	profiles:Button({ Name = "Create", Callback = function()
		local name = cleanName(nameBox.Instance.Text)
		if name == "" then self:Notify({ Text = "Enter a config name first." }); return end
		self:SaveConfig(name)
		refreshList()
		self:Notify(('Created "%s".'):format(name))
	end })
	profiles:Button({ Name = "Load", Callback = function()
		if not selected then return end
		self:Notify((self:LoadConfig(selected) and 'Loaded "%s".' or 'Could not load "%s".'):format(selected))
	end })
	profiles:Button({ Name = "Delete", Callback = function()
		if selected then
			self:DeleteConfig(selected)
			if selected == autoloadName then autoloadName = nil; autoloadList:Set(nil, true); writeAutoload(nil) end
			self:Notify(('Deleted "%s".'):format(selected))
			selected = nil
			refreshList()
		end
	end })
	profiles:Button({ Name = "Overwrite", Callback = function()
		if selected then
			self:SaveConfig(selected)
			self:Notify(('Overwrote "%s".'):format(selected))
		end
	end })
	local importBox = profiles:Textbox({ Placeholder = "Paste config JSON", NoSave = true })
	profiles:Button({ Name = "Export", Callback = function()
		local copy = setclipboard or toclipboard
		if typeof(copy) ~= "function" then self:Notify({ Text = "Clipboard is not available here." }); return end
		copy(selected and self:GetConfigText(selected) or self:ExportConfig())
		self:Notify(selected and ('Copied "%s" to the clipboard.'):format(selected) or "Copied the current settings to the clipboard.")
	end })
	profiles:Button({ Name = "Import", Callback = function()
		local text = importBox.Instance.Text
		if text == "" and typeof(getclipboard) == "function" then text = getclipboard() end
		local ok, count = self:ImportConfig(text)
		if not ok then self:Notify({ Text = "That is not a valid config." }); return end
		importBox:Set("", true)
		local name = cleanName(nameBox.Instance.Text)
		if name ~= "" then self:SaveConfig(name); refreshList() end
		self:Notify(("Imported %d settings."):format(count))
	end })

	local function storeAutoload() writeAutoload(autoloadOn and autoloadName or nil) end
	local autoload = tab:Section({ Name = "Autoload", Icon = "box", Side = 1 })
	autoload:Toggle({ Name = "Load on start", Default = autoloadOn, NoSave = true, Callback = function(v) autoloadOn = v; storeAutoload() end })
	autoloadList = autoload:Dropdown({ Name = "Config", Options = self:ListConfigs(), Default = saved, NoSave = true, Callback = function(v) autoloadName = v; storeAutoload() end })

	local theming = tab:Section({ Name = "Theming", Icon = "box", Side = 2 })
	for _, name in self:ListThemes() do self:LoadTheme(name, false) end
	local themeDropdown = theming:Dropdown({ Name = "Theme", Options = ThemeOrder, Default = self.ThemeName, MaxRows = 11, NoSave = true, Callback = function(v) self:ApplyTheme(v) end })
	theming:Dropdown({ Name = "Casing", Options = Casings, Default = Casing, NoSave = true, Callback = function(v) self:SetCasing(v) end })
	theming:Divider()
	for _, pair in ThemeKeys do
		local key = pair[2]
		local color = theming:Colorpicker({ Name = pair[1], Default = Current[key], NoSave = true, Callback = function(v) self:SetThemeColor(key, v) end })
		table.insert(self.ThemeRows, { Key = key, Color = color })
	end
	theming:Divider()
	local themeName = theming:Textbox({ Placeholder = "Theme name", NoSave = true })
	local themeList = theming:Dropdown({ Name = "Saved themes", Options = self:ListThemes(), NoSave = true })
	local function refreshThemes()
		themeList:SetOptions(self:ListThemes())
		themeDropdown:SetOptions(ThemeOrder)
	end
	theming:Button({ Name = "Save Theme", Callback = function()
		local name = cleanName(themeName.Instance.Text)
		if name == "" then name = themeList.Value or "" end
		if name == "" then self:Notify("Enter a theme name first."); return end
		if Themes[name] and not UserThemes[name] then self:Notify("That name belongs to a built-in theme."); return end
		self:SaveTheme(name)
		refreshThemes()
		themeDropdown:Set(name, true)
		self:Notify(('Saved theme "%s".'):format(name))
	end })
	theming:Button({ Name = "Load Theme", Callback = function()
		local name = themeList.Value
		if not name then return end
		if self:LoadTheme(name) then
			themeDropdown:Set(name, true)
			self:Notify(('Loaded theme "%s".'):format(name))
		else
			self:Notify(('Could not load "%s".'):format(name))
		end
	end })
	theming:Button({ Name = "Delete Theme", Callback = function()
		local name = themeList.Value
		if not name then return end
		self:DeleteTheme(name)
		themeList:Set(nil, true)
		refreshThemes()
		self:Notify(('Deleted theme "%s".'):format(name))
	end })
	local themeImportBox = theming:Textbox({ Placeholder = "Paste theme JSON", NoSave = true })
	theming:Button({ Name = "Export Theme JSON", Callback = function()
		local name = themeList.Value
		local json = self:ExportTheme(name)
		local copy = setclipboard or toclipboard
		if typeof(copy) ~= "function" then self:Notify("Clipboard is not available here."); return end
		if not json then self:Notify("Select a saved theme or use the active theme."); return end
		self:Notify(pcall(copy, json) and (name and ('Copied theme "%s" JSON.'):format(name) or "Copied the active theme JSON.") or "Could not copy theme JSON.")
	end })
	theming:Button({ Name = "Import Theme JSON", Callback = function()
		local json = themeImportBox.Instance.Text
		if json == "" and typeof(getclipboard) == "function" then
			local ok, value = pcall(getclipboard)
			if ok and type(value) == "string" then json = value end
		end
		local name = cleanName(themeName.Instance.Text)
		local ok, count = self:ImportTheme(json, name)
		if not ok then self:Notify("That is not a valid theme JSON."); return end
		themeImportBox:Set("", true)
		refreshThemes()
		if name ~= "" then themeList:Set(name, true); themeDropdown:Set(name, true) end
		self:Notify(("Imported %d theme colours."):format(count))
	end })

	if saved then
		task.defer(function()
			if self:LoadConfig(saved) then self:Notify(('Autoloaded "%s".'):format(saved)) end
		end)
	end
end

-------------------------------------------------------------------------------
-- Destroy
-------------------------------------------------------------------------------
local Ghost
Ghost = setmetatable({}, { __index = function() return Ghost end, __call = function() return Ghost end })
local DeadMeta = {
	__index = function(_, key)
		if key == "Destroyed" then return true end
		if key == "IsDestroyed" then return function() return true end end
		return Ghost
	end,
}
function Window:IsDestroyed() return self.Destroyed == true end

local LastWindow, Focus
function Window:Destroy()
	if self.Destroyed then return end
	self.Destroyed = true
	for _, callback in self.UnloadCallbacks do pcall(callback) end
	for _, connection in self.Connections do connection:Disconnect() end
	if self.Loop then self.Loop:Disconnect() end
	if Focus == self then Focus = nil end
	for _, tab in self.Tabs do tab.Page:Destroy() end
	if self.GhostScreen then self.GhostScreen:Destroy() end
	self.Screen:Destroy()
	for _, list in { self.Tabs, self.Sections } do
		for _, object in list do if type(object) == "table" then setmetatable(object, DeadMeta) end end
	end
	setmetatable(self, DeadMeta)
end
Window.Unload = Window.Destroy


-------------------------------------------------------------------------------
-- Constructor
-------------------------------------------------------------------------------
local Blossom = { Themes = Themes, ThemeOrder = ThemeOrder, Metrics = Metrics, Fonts = Fonts,
	AddThemeJSON = function(name, json, front) return addThemeJSON(name, json, front) end,
	GetThemeColor = function(key) return Current[key] end }

function Blossom.AddIcon(name, svg)
	IconSVG[string.lower(name)] = svg
	IconGeometry[string.lower(name)] = nil
end

function Blossom.new(options)
	options = options or {}
	local globalEnv = typeof(getgenv) == "function" and getgenv() or nil
	local previous = LastWindow or (globalEnv and globalEnv.__BlossomWindow)
	if previous then pcall(previous.Destroy, previous) end
	if options.Theme and Themes[options.Theme] then
		for key, value in Themes[options.Theme] do Current[key] = value end
	end
	if options.Font then FontFamily = Fonts[options.Font] or options.Font end
	if options.IconBase then IconBase = type(options.IconBase) == "table" and options.IconBase or { options.IconBase } end
	if options.IconStroke then IconStroke = options.IconStroke end

	local minSize = options.MinSize or Vec2(Metrics.MinWindowW, Metrics.MinWindowH)
	local startSize = options.Size or Vec2(Metrics.WindowW, Metrics.WindowH)
	local camera = workspace.CurrentCamera
	local view = camera and camera.ViewportSize or Vec2(1280, 720)
	local width = math.clamp(startSize.X, minSize.X, math.max(minSize.X, view.X - 20))
	local height = math.clamp(startSize.Y, minSize.Y, math.max(minSize.Y, view.Y - 20))
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		minSize = Vec2(math.min(minSize.X, view.X - 20), math.min(minSize.Y, view.Y - 20))
		width, height = math.min(width, view.X - 20), math.min(height, view.Y - 20)
	end

	local win = setmetatable({
		Width = width, Height = height, MinSize = minSize, BaseMinSize = minSize, Title = options.Title or "Milenium",
		Tabs = {}, Sections = {}, Binds = {}, Colors = {}, Flags = {}, ThemeRows = {}, HotkeyEntries = {}, HotkeyOrder = {},
		Connections = {}, Options = {}, Toggles = {}, UnloadCallbacks = {}, Order = 0, DPI = 1,
		Visible = true, HideUnload = options.HideUnload == true, ThemeName = options.Theme or (Themes["Blood Moon"] and "Blood Moon" or "Blossom"),
		MenuKey = options.MenuKey or Enum.KeyCode.RightShift, LastPopupTime = 0, DropdownClosedAt = 0, PopupStack = {},
		OutlineDrag = options.OutlineDrag ~= false,
		OverlayWanted = {}, HotkeyOnlyAssigned = options.HotkeyOnlyAssigned == true, HotkeyOnlyEnabled = options.HotkeyOnlyEnabled == true,
	}, Window)
	LastWindow, Focus = win, win
	Blossom.Options, Blossom.Toggles = win.Options, win.Toggles
	if globalEnv then globalEnv.__BlossomWindow = win end

	local screen = new("ScreenGui", { Name = "\0", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100 })
	guiParent(screen)
	win.Screen = screen

	local holder = new("Frame", {
		Name = "Window", Bg = "Tab", Size = Offset(width, height), Radius = 10, Border = "Outline",
		Position = Offset(floor((view.X - width) / 2), floor((view.Y - height) / 2)), ZIndex = 1,
	}, screen)
	win.Holder = holder
	win.Scale = Instance.new("UIScale")
	win.Scale.Parent = holder
	local shadow = new("ImageLabel", {
		ScaleType = Enum.ScaleType.Slice, AnchorPoint = Vec2(0.5, 0.5), Image = "rbxassetid://112971167999062",
		Position = Dim2(0.5, 0, 0.5, 0), Size = Dim2(1, 75, 1, 75), SliceScale = 0.75, ZIndex = -100,
		SliceCenter = Rect.new(Vec2(112, 112), Vec2(147, 147)),
	}, holder)
	bind(shadow, "ImageColor3", "Shadow")
	win.ModalButton = new("TextButton", { Modal = true, Size = Offset(1, 1) }, holder)

	local SB = Metrics.SidebarW
	local sidebar = new("Frame", { Size = Dim2(0, SB, 1, -25) }, holder)
	new("Frame", { Bg = "Outline", AnchorPoint = Vec2(1, 0), Position = Dim2(1, 0, 0, 0), Size = Dim2(0, 1, 1, 0) }, sidebar)
	local titleButton = new("TextButton", { Size = Dim2(1, 0, 0, 60) }, sidebar)
	local title = new("TextLabel", { Fg = "Accent", Text = win.Title, TextSize = 26, Weight = Enum.FontWeight.Bold, Size = Dim2(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center }, titleButton)
	title.TextTruncate = Enum.TextTruncate.AtEnd
	win.TabList = new("ScrollingFrame", {
		Position = Offset(0, 60), Size = Dim2(1, 0, 1, -60), ScrollBarThickness = 0, CanvasSize = Offset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, sidebar)
	listLayout(win.TabList, 5)
	padding(win.TabList, 12, 11, 12, 10)

	local info = new("Frame", { Bg = "Background", AnchorPoint = Vec2(0, 1), Position = Dim2(0, 0, 1, 0), Size = Dim2(1, 0, 0, 25), Radius = 10 }, holder)
	new("Frame", { Bg = "Background", Size = Dim2(1, 0, 0, 6) }, info)
	label(info, { Fg = "InactiveText", Text = win.Title .. (options.Build and ("  |  " .. options.Build) or ""), TextSize = 13, X = 10, RowH = 25 })
	local right = label(info, { Fg = "Accent", Text = options.Script or "", TextSize = 13, RowH = 25, Right = 22 })
	right.TextXAlignment = Enum.TextXAlignment.Right
	win:_makeDraggable(info, holder)
	win:_makeDraggable(titleButton, holder)

	win.Pages = new("Frame", { Position = Offset(SB, 0), Size = Dim2(1, -SB, 1, -25), ClipsDescendants = true }, holder)
	win.Veil = new("Frame", { Bg = "Tab", BackgroundTransparency = 1, Size = Dim2(1, 0, 1, 0), ZIndex = 5, Active = false }, win.Pages)

	if options.Resizable ~= false then
		local grip = new("TextButton", { AnchorPoint = Vec2(1, 1), Position = Dim2(1, 0, 1, 0), Size = Offset(16, 16), ZIndex = 6 }, holder)
		local gripIcon = makeIcon(grip, "blossom-resize", 12, "InactiveText", nil, { Position = Offset(2, 2) })
		grip.MouseButton1Down:Connect(function()
			win:CloseFloating()
			local start, startW, startH = mousePos(), win.Width, win.Height
			beginDrag(function(point)
				local d = (point - start) / win.DPI
				win:SetSize(floor(startW + d.X), floor(startH + d.Y))
			end)
		end)
	end

	win.Popups = new("Frame", { Name = "Popups", Size = Dim2(1, 0, 1, 0), ZIndex = 10 }, screen)
	win.Dropdowns = new("Frame", { Name = "Dropdowns", Size = Dim2(1, 0, 1, 0), ZIndex = 20 }, screen)
	win.Notifications = new("Frame", { Name = "Notifications", Position = Offset(16, 16), Size = Offset(400, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 30 }, screen)
	listLayout(win.Notifications, 6)

	task.defer(function() win:Notify("ui r3 loaded") end)
	win:_buildWatermark(options)
	win:_buildHotkeys()
	win:_buildKeybindMenu()
	win:_buildPicker()
	win.Watermark.Position = Offset(floor((view.X - 300) / 2), 14)
	win.Hotkeys.Position = Offset(14, floor(view.Y * 0.4))

	table.insert(win.Connections, UserInputService.InputBegan:Connect(function(input, processed)
		if isClick(input) then
			local point = mousePos()
			local dropdown = win.OpenDropdown
			local overDropdown = dropdown and inside(dropdown.Panel, point)
			if dropdown and not overDropdown then
				if inside(dropdown.Input, point) then win.DropdownClosedBy, win.DropdownClosedAt = dropdown.Input, os.clock() end
				dropdown:Toggle(false)
			end
			while win.ActivePopup and not overDropdown and not inside(win.ActivePopup.Frame, point, 6) do
				local overParent = false
				for _, parent in win.PopupStack do
					if inside(parent.Frame, point, 6) then overParent = true end
				end
				win:ClosePopup(overParent)
			end
		end
		local listening = win.Listening
		if listening then
			local isKey = input.UserInputType == Enum.UserInputType.Keyboard
			local isMouse = input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.MouseButton3
			if isKey or isMouse then
				win.Listening = nil
				listening.Listening = false
				if isKey and input.KeyCode == Enum.KeyCode.Escape then listening.Key = nil
				else listening.Key = isKey and input.KeyCode or input.UserInputType end
				listening.Refresh()
			elseif isClick(input) then
				win.Listening = nil
				listening.Listening = false
				listening.Refresh()
			end
			return
		end
		if processed then return end
		if input.KeyCode == win.MenuKey or input.UserInputType == win.MenuKey then win:Toggle() end
		for _, object in win.Binds do
			if object.Key and (object.Key == input.KeyCode or object.Key == input.UserInputType) and object.OnPress then
				fire(object.OnPress)
			end
		end
	end))
	table.insert(win.Connections, UserInputService.InputEnded:Connect(function(input)
		for _, object in win.Binds do
			if object.Key and (object.Key == input.KeyCode or object.Key == input.UserInputType) and object.OnRelease then
				fire(object.OnRelease)
			end
		end
	end))

	local themeClock = 0
	win.Loop = RunService.RenderStepped:Connect(function(dt)
		themeClock += dt
		if win.ThemePending and themeClock >= 1 / 30 then themeClock, win.ThemePending = 0, false; refreshAll() end
		if win.OpenDropdown then win.OpenDropdown.Follow() end
		for _, color in win.Colors do
			if color.Animation ~= "None" then color:Step(dt) end
		end
	end)

	return win
end

-------------------------------------------------------------------------------
-- Obsidian / Linoria style API
-------------------------------------------------------------------------------
local function keyOf(name)
	if name == "MB2" then return Enum.UserInputType.MouseButton2 end
	if name == "MB3" then return Enum.UserInputType.MouseButton3 end
	local ok, key = pcall(function() return Enum.KeyCode[name] end)
	return ok and key or nil
end

function Tab:AddGroupbox(o) return self:Section({ Name = o.Name, Icon = o.IconName or o.Icon, Description = o.Description, Side = sideOf(o.Side) }) end
function Tab:AddLeftGroupbox(name, icon) return self:Section({ Name = name, Icon = icon, Side = 1 }) end
function Tab:AddRightGroupbox(name, icon) return self:Section({ Name = name, Icon = icon, Side = 2 }) end
function Tab:AddSubTab() return self end

local function chainable(section, object)
	function object:AddColorPicker(index, o)
		local color = attachColor(section, object.Item, { Default = o.Default, Alpha = o.Transparency, Callback = o.Callback })
		color.Item = object.Item
		register(section, color, { Flag = index, Name = o.Title or index }, object.Item)
		object.Color = color
		return object
	end
	function object:AddKeyPicker(index, o)
		local callback = o.Callback
		local key = attachKeybind(section, object.Item, { Key = keyOf(o.Default), Mode = o.Mode, Modes = o.Modes, Name = o.Text or index, OnPress = callback and function() callback(true) end or nil })
		key.Item = object.Item
		register(section, key, { Flag = index, Name = o.Text or index }, object.Item)
		object.Keybind = key
		return object
	end
	return object
end

function Section:AddToggle(index, o) return chainable(self, self:Toggle({ Name = o.Text, Default = o.Default, Callback = o.Callback, Flag = index })) end
Section.AddCheckbox = Section.AddToggle
function Section:AddSlider(index, o)
	return self:Slider({ Name = o.Text, Min = o.Min, Max = o.Max, Default = o.Default, Decimals = o.Rounding, Suffix = o.Suffix, Callback = o.Callback, Flag = index })
end
function Section:AddInput(index, o)
	return self:Textbox({ Name = o.Text, Placeholder = o.Placeholder, Default = o.Default, Callback = o.Callback, Flag = index })
end
function Section:AddDropdown(index, o)
	local values, default = o.Values or {}, o.Default
	if type(default) == "number" then default = values[default] end
	if o.Multi and default ~= nil and type(default) ~= "table" then default = { default } end
	return self:Dropdown({ Name = o.Text, Options = values, Default = default, Multi = o.Multi, Callback = o.Callback, Flag = index })
end
function Section:AddButton(o, func)
	if type(o) == "string" then o = { Text = o, Func = func } end
	return self:Button({ Name = o.Text, Callback = o.Func, Confirm = o.Confirm or o.DoubleClick, ConfirmText = o.ConfirmText })
end
function Section:AddLabel(text, extra)
	return chainable(self, self:Label({ Name = type(extra) == "table" and extra.Text or text }))
end
Section.AddDivider = Section.Divider

return Blossom
