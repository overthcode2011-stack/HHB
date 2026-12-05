local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local TITLE = "Hexacompiler"
local CREATOR = "by replicatedman"
local TOGGLE_KEY = Enum.KeyCode.H
local ICON_MAIN = "rbxassetid://95454628041423"

local CODE_FALLBACK = Enum.Font.Code

local uiRegular, uiBold, uiMedium
pcall(function()
	uiRegular = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	uiBold = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
	uiMedium = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
end)

local codeFontFace = nil
pcall(function()
	codeFontFace = Font.new("rbxasset://fonts/families/Inconsolata.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
end)
if not codeFontFace then
	pcall(function()
		codeFontFace = Font.fromName("Inconsolata", Enum.FontWeight.Medium)
	end)
end

local function setCodeFont(obj)
	if not obj then return end
	if codeFontFace then
		local ok = pcall(function() obj.FontFace = codeFontFace end)
		if ok then return end
	end
	pcall(function() obj.Font = CODE_FALLBACK end)
end

local function setUIFont(obj, bold)
	if not obj then return end
	local face = uiRegular
	if bold == true then face = uiBold or uiRegular
	elseif bold == "medium" then face = uiMedium or uiRegular end
	if face then
		local ok = pcall(function() obj.FontFace = face end)
		if ok then return end
	end
	if bold == true then
		pcall(function() obj.Font = Enum.Font.BuilderSansBold end)
	elseif bold == "medium" then
		pcall(function() obj.Font = Enum.Font.BuilderSansMedium end)
	else
		pcall(function() obj.Font = Enum.Font.BuilderSans end)
	end
end

local env = typeof(getgenv) == "function" and getgenv() or _G
if env.__Hexacompiler then
	pcall(function() env.__Hexacompiler:Destroy() end)
end

local col = {
	bg = Color3.fromRGB(10, 10, 12),
	head = Color3.fromRGB(16, 16, 18),
	panel = Color3.fromRGB(14, 14, 16),
	panelHi = Color3.fromRGB(22, 22, 26),
	button = Color3.fromRGB(28, 28, 34),
	buttonHi = Color3.fromRGB(40, 40, 48),
	border = Color3.fromRGB(32, 32, 38),
	text = Color3.fromRGB(230, 230, 235),
	dim = Color3.fromRGB(120, 120, 130),
	accent = Color3.fromRGB(90, 130, 255),
	green = Color3.fromRGB(80, 200, 120),
	red = Color3.fromRGB(220, 70, 70),
	yellow = Color3.fromRGB(220, 180, 70),
	selected = Color3.fromRGB(30, 50, 90),
	script = Color3.fromRGB(160, 130, 230),
}

local ASSETS = {
	Script = "rbxassetid://129118857922530",
	LocalScript = "rbxassetid://83057587181903",
	ModuleScript = "rbxassetid://110222964026650",
	Workspace = "rbxassetid://99346494037526",
	Players = "rbxassetid://139869266684764",
	Lighting = "rbxassetid://132913436825910",
	ReplicatedFirst = "rbxassetid://126822117638767",
	ReplicatedStorage = "rbxassetid://104031931767443",
	ServerScriptService = "rbxassetid://136735518411436",
	ServerStorage = "rbxassetid://118652639044352",
	StarterGui = "rbxassetid://107595899015921",
	StarterPack = "rbxassetid://76258185633408",
	StarterPlayer = "rbxassetid://86266969042913",
	Teams = "rbxassetid://128789373169090",
	SoundService = "rbxassetid://72897093236513",
	Chat = "rbxassetid://114955412654347",
	TextChatService = "rbxassetid://87416935361316",
	Folder = "rbxassetid://128561269842092",
	Model = "rbxassetid://87933729590726",
	Part = "rbxassetid://112743888320890",
	MeshPart = "rbxassetid://90426896344819",
	UnionOperation = "rbxassetid://95378857664701",
	Camera = "rbxassetid://93810147512862",
	Terrain = "rbxassetid://85329496083885",
	Humanoid = "rbxassetid://114453557731385",
	ScreenGui = "rbxassetid://92538057547145",
	Frame = "rbxassetid://131450547753387",
	TextLabel = "rbxassetid://86434362178693",
	TextButton = "rbxassetid://80520564949404",
	ScrollingFrame = "rbxassetid://127224443412162",
	RemoteEvent = "rbxassetid://105729402823534",
	RemoteFunction = "rbxassetid://93095931138753",
	BindableEvent = "rbxassetid://87711770888806",
	BindableFunction = "rbxassetid://134420617216723",
	Sound = "rbxassetid://115372837569798",
	Accessory = "rbxassetid://86413944384376",
	Animation = "rbxassetid://110469987384644",
	Animator = "rbxassetid://93863552340828",
	Attachment = "rbxassetid://129743641267801",
	Backpack = "rbxassetid://115093791223976",
	BillboardGui = "rbxassetid://139169626836400",
	BloomEffect = "rbxassetid://91004658707794",
	BlurEffect = "rbxassetid://113622165938733",
	BodyColors = "rbxassetid://128167572411026",
	BoolValue = "rbxassetid://97246559132245",
	CanvasGroup = "rbxassetid://82113553330251",
	ClientReplicator = "rbxassetid://89076020594839",
	ColorCorrectionEffect = "rbxassetid://75473331268913",
	CoreGui = "rbxassetid://124541609145020",
	DepthOfFieldEffect = "rbxassetid://127468279080662",
	ImageLabel = "rbxassetid://135936040356714",
	PackageLink = "rbxassetid://104431825614148",
	Pants = "rbxassetid://76447906950943",
	ParticleEmitter = "rbxassetid://106345605887323",
	Player = "rbxassetid://104882972170217",
	ProximityPrompt = "rbxassetid://85643271212908",
	Shirt = "rbxassetid://97933688854228",
	Sky = "rbxassetid://133965557581877",
	Sparkles = "rbxassetid://89553499472089",
	SpawnLocation = "rbxassetid://72509093573001",
	SunRaysEffect = "rbxassetid://80836453320262",
	SurfaceGui = "rbxassetid://137662120206066",
	Team = "rbxassetid://91839602956511",
	TextBox = "rbxassetid://134658960812968",
	Tool = "rbxassetid://97872752884264",
	UIAspectRatioConstraint = "rbxassetid://97497300794946",
	UICorner = "rbxassetid://79093275894945",
	UIGradient = "rbxassetid://128458541656945",
	UIListLayout = "rbxassetid://91328344404811",
	UIPadding = "rbxassetid://73384600397797",
	UIScale = "rbxassetid://81102129855737",
	UIStroke = "rbxassetid://110710028005473",
	WorldModel = "rbxassetid://104680585937770",
}

local C = Color3.fromRGB
local STYLE = {
	Script = { C(90, 169, 230), "S" }, LocalScript = { C(108, 192, 112), "L" }, ModuleScript = { C(181, 138, 230), "M" },
	Folder = { C(230, 195, 90), "F" }, Model = { C(140, 160, 184), "M" }, Workspace = { C(86, 156, 214), "W" },
	Players = { C(120, 180, 240), "P" }, Lighting = { C(255, 214, 102), "L" },
	ReplicatedFirst = { C(110, 200, 190), "R" }, ReplicatedStorage = { C(110, 200, 190), "R" },
	ServerScriptService = { C(235, 120, 100), "S" }, ServerStorage = { C(235, 120, 100), "S" },
	StarterGui = { C(120, 160, 240), "G" }, StarterPack = { C(200, 150, 90), "P" }, StarterPlayer = { C(120, 180, 240), "P" },
	Teams = { C(220, 120, 160), "T" }, SoundService = { C(230, 130, 170), "S" }, Chat = { C(150, 200, 120), "C" },
	Camera = { C(170, 170, 170), "C" }, Terrain = { C(120, 190, 120), "T" }, Humanoid = { C(240, 170, 110), "H" },
	RemoteEvent = { C(240, 200, 90), "E" }, RemoteFunction = { C(240, 160, 90), "F" },
	BindableEvent = { C(200, 200, 120), "E" }, BindableFunction = { C(200, 170, 120), "F" },
	Part = { C(160, 165, 170), "P" }, MeshPart = { C(160, 165, 170), "P" },
	ScreenGui = { C(120, 160, 240), "G" }, Frame = { C(100, 170, 240), "U" },
	TextLabel = { C(100, 170, 240), "T" }, TextButton = { C(100, 170, 240), "B" },
	Sound = { C(230, 130, 170), "S" }, Player = { C(120, 180, 240), "P" }, Tool = { C(200, 150, 90), "T" },
	Accessory = { C(180, 140, 200), "A" }, Animation = { C(190, 130, 210), "A" }, BoolValue = { C(120, 200, 160), "B" },
}

local FAMILIES = {
	{ "LuaSourceContainer", C(90, 169, 230), "S" }, { "BasePart", C(160, 165, 170), "P" },
	{ "ScreenGui", C(120, 160, 240), "G" }, { "GuiObject", C(100, 170, 240), "U" },
	{ "UIComponent", C(150, 130, 220), "U" }, { "ValueBase", C(120, 200, 160), "V" },
	{ "Model", C(140, 160, 184), "M" }, { "Folder", C(230, 195, 90), "F" },
	{ "Sound", C(230, 130, 170), "S" }, { "PostEffect", C(200, 160, 100), "FX" },
}

local iconCache = {}
local function getIconStyle(inst)
	local cn = inst.ClassName
	if iconCache[cn] then return iconCache[cn] end
	local color, letter = C(150, 150, 150), string.sub(cn, 1, 1)
	local exact = STYLE[cn]
	if exact then color, letter = exact[1], exact[2]
	else
		for _, fam in ipairs(FAMILIES) do
			if inst:IsA(fam[1]) then color, letter = fam[2], fam[3] break end
		end
	end
	local id = ASSETS[cn]
	iconCache[cn] = { Image = (id and id ~= "") and id or nil, Color = color, Text = letter }
	return iconCache[cn]
end

local function create(class, props, children)
	local inst = Instance.new(class)
	local parent, fontFallback
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v
		elseif k == "Font" then fontFallback = v
		else pcall(function() inst[k] = v end) end
	end
	if fontFallback then
		if fontFallback == Enum.Font.Code or fontFallback == CODE_FALLBACK then
			setCodeFont(inst)
		elseif fontFallback == Enum.Font.GothamBold or fontFallback == Enum.Font.BuilderSansBold then
			setUIFont(inst, true)
		elseif fontFallback == Enum.Font.GothamMedium or fontFallback == Enum.Font.BuilderSansMedium then
			setUIFont(inst, "medium")
		else
			setUIFont(inst, false)
		end
	end
	for _, c in ipairs(children or {}) do if c then c.Parent = inst end end
	if parent then inst.Parent = parent end
	return inst
end

local function corner(r) return create("UICorner", { CornerRadius = UDim.new(0, r or 3) }) end
local function stroke(t, c) return create("UIStroke", { Color = c or col.border, Transparency = t or 0.4, Thickness = 1 }) end
local function tween(obj, t, props)
	local tw = TweenService:Create(obj, TweenInfo.new(t or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local connections = {}
local function bind(sig, fn)
	local c = sig:Connect(fn)
	table.insert(connections, c)
	return c
end

local function mount(gui)
	local parents = {}
	if typeof(gethui) == "function" then table.insert(parents, gethui) end
	table.insert(parents, function() return CoreGui end)
	table.insert(parents, function() return LocalPlayer:WaitForChild("PlayerGui") end)
	for _, get in ipairs(parents) do
		if pcall(function() gui.Parent = get() end) and gui.Parent then return end
	end
end

local function clipboard(text)
	text = tostring(text or "")
	if typeof(setclipboard) == "function" then
		pcall(setclipboard, text)
		return true
	elseif typeof(toclipboard) == "function" then
		pcall(toclipboard, text)
		return true
	end
	return false
end

local function smartDecompile(inst)
	if not inst or not inst:IsA("LuaSourceContainer") then return nil, "not a script" end
	local ok, src = pcall(function() return inst.Source end)
	if ok and type(src) == "string" and #src > 0 then
		return src, "Source"
	end
	if typeof(decompile) == "function" then
		local ok2, dec = pcall(decompile, inst)
		if ok2 and type(dec) == "string" and #dec > 0 then
			return "-- Decompiled\n" .. dec, "decompile"
		end
	end
	if typeof(getscriptbytecode) == "function" and typeof(getscriptclosure) == "function" then
		local ok3, dec = pcall(function()
			if typeof(decompile) == "function" then return decompile(inst) end
			return nil
		end)
		if ok3 and type(dec) == "string" and #dec > 0 then
			return "-- Decompiled\n" .. dec, "bytecode"
		end
	end
	local mirrors = {
		function()
			if typeof(getscriptbytecode) ~= "function" then return end
			local bc = getscriptbytecode(inst)
			if type(bc) ~= "string" or #bc == 0 then return end
			if typeof(v) == "table" and v.decompile then return v.decompile(bc) end
		end,
	}
	for _, fn in ipairs(mirrors) do
		local okm, res = pcall(fn)
		if okm and type(res) == "string" and #res > 0 then
			return "-- Decompiled\n" .. res, "mirror"
		end
	end
	return nil, "unavailable"
end

local function findRequires(source)
	local found = {}
	if not source then return found end
	for mod in source:gmatch("require%s*%(%s*([%w%._]+)%s*%)") do
		table.insert(found, mod)
	end
	for mod in source:gmatch('require%s*%(%s*["\']([^"\']+)["\']%s*%)') do
		table.insert(found, mod)
	end
	for mod in source:gmatch("require%s*%(%s*script%.Parent([%w%._]*)%s*%)") do
		table.insert(found, "script.Parent" .. mod)
	end
	return found
end

local function resolveRequire(path, from)
	local ok, res = pcall(function()
		if path:match("^game") or path:match("^workspace") then
			local cur = game
			for part in path:gmatch("[^%.]+") do
				if part ~= "game" then cur = cur[part] end
			end
			return cur
		end
		if from and path:find("script%.Parent") then
			local cur = from
			local rest = path:gsub("script%.Parent%.?", "")
			if rest == "" then return from.Parent end
			cur = from.Parent
			for part in rest:gmatch("[^%.]+") do cur = cur[part] end
			return cur
		end
		if from then
			local parent = from.Parent
			while parent do
				local child = parent:FindFirstChild(path)
				if child then return child end
				parent = parent.Parent
			end
		end
		return game:GetService("ReplicatedStorage"):FindFirstChild(path, true)
	end)
	if ok then return res end
	return nil
end

local ScreenGui = create("ScreenGui", {
	Name = "Hexacompiler",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
})
mount(ScreenGui)

local Main = create("Frame", {
	Name = "Main",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(860, 520),
	BackgroundColor3 = col.bg,
	BorderSizePixel = 0,
	Visible = false,
	ClipsDescendants = true,
	Parent = ScreenGui,
}, { corner(4), stroke(0.35) })

local TopBar = create("Frame", {
	Size = UDim2.new(1, 0, 0, 34),
	BackgroundColor3 = col.head,
	BorderSizePixel = 0,
	Parent = Main,
})

create("ImageLabel", {
	Size = UDim2.fromOffset(18, 18),
	Position = UDim2.new(0, 10, 0.5, -9),
	BackgroundTransparency = 1,
	Image = ICON_MAIN,
	Parent = TopBar,
})

create("TextLabel", {
	Size = UDim2.new(0, 160, 1, 0),
	Position = UDim2.new(0, 34, 0, 0),
	BackgroundTransparency = 1,
	Text = TITLE,
	TextColor3 = col.text,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = TopBar,
})

create("TextLabel", {
	Size = UDim2.new(0, 140, 1, 0),
	Position = UDim2.new(0, 170, 0, 0),
	BackgroundTransparency = 1,
	Text = CREATOR,
	TextColor3 = col.dim,
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = TopBar,
})

local SpyToggleBtn = create("TextButton", {
	Size = UDim2.fromOffset(88, 22),
	Position = UDim2.new(1, -200, 0.5, -11),
	BackgroundColor3 = col.button,
	BorderSizePixel = 0,
	Text = "Remotes: OFF",
	TextColor3 = col.dim,
	Font = Enum.Font.GothamBold,
	TextSize = 10,
	Parent = TopBar,
}, { corner(3) })

create("TextLabel", {
	Size = UDim2.new(0, 90, 1, 0),
	Position = UDim2.new(1, -100, 0, 0),
	BackgroundTransparency = 1,
	Text = "H to hide",
	TextColor3 = col.dim,
	Font = Enum.Font.Gotham,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Right,
	Parent = TopBar,
})

local Toast = create("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -12),
	Size = UDim2.fromOffset(0, 28),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = col.panelHi,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Font = Enum.Font.Gotham,
	TextSize = 12,
	TextColor3 = col.text,
	TextTransparency = 1,
	Text = "",
	ZIndex = 50,
	Parent = Main,
}, {
	corner(6),
	create("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }),
})

local toastId = 0
local function notify(text, color)
	toastId += 1
	local id = toastId
	Toast.Text = text
	Toast.TextColor3 = color or col.text
	tween(Toast, 0.2, { BackgroundTransparency = 0.1, TextTransparency = 0 })
	task.delay(2.2, function()
		if id == toastId then
			tween(Toast, 0.25, { BackgroundTransparency = 1, TextTransparency = 1 })
		end
	end)
end

local Content = create("Frame", {
	Size = UDim2.new(1, -12, 1, -44),
	Position = UDim2.new(0, 6, 0, 38),
	BackgroundTransparency = 1,
	Parent = Main,
})

local Left = create("Frame", {
	Size = UDim2.new(0.28, -4, 1, 0),
	BackgroundColor3 = col.panel,
	BorderSizePixel = 0,
	Parent = Content,
}, { corner(3), stroke(0.5) })

local ExplorerHeader = create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 26),
	BackgroundColor3 = col.panelHi,
	BorderSizePixel = 0,
	Text = "  Explorer",
	TextColor3 = col.text,
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = Left,
}, { corner(3) })

create("Frame", {
	Size = UDim2.new(1, 0, 0, 8),
	Position = UDim2.new(0, 0, 1, -8),
	BackgroundColor3 = col.panelHi,
	BorderSizePixel = 0,
	Parent = ExplorerHeader,
})

local SearchBox = create("TextBox", {
	Size = UDim2.new(1, -10, 0, 24),
	Position = UDim2.new(0, 5, 0, 30),
	BackgroundColor3 = col.button,
	BorderSizePixel = 0,
	PlaceholderText = "Search name / class...",
	PlaceholderColor3 = col.dim,
	Text = "",
	TextColor3 = col.text,
	Font = Enum.Font.Code,
	TextSize = 11,
	ClearTextOnFocus = false,
	Parent = Left,
}, {
	corner(3),
	create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
})

local ExplorerScroll = create("ScrollingFrame", {
	Size = UDim2.new(1, -6, 1, -62),
	Position = UDim2.new(0, 3, 0, 58),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = col.button,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	Parent = Left,
}, {
	create("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }),
	create("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 4) }),
})

local SearchScroll = create("ScrollingFrame", {
	Size = UDim2.new(1, -6, 1, -62),
	Position = UDim2.new(0, 3, 0, 58),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = col.button,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	Visible = false,
	Parent = Left,
}, {
	create("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }),
	create("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 4) }),
})

local Mid = create("Frame", {
	Size = UDim2.new(0.30, -4, 1, 0),
	Position = UDim2.new(0.28, 4, 0, 0),
	BackgroundColor3 = col.panel,
	BorderSizePixel = 0,
	Parent = Content,
}, { corner(3), stroke(0.5) })

local PropsHeader = create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 26),
	BackgroundColor3 = col.panelHi,
	BorderSizePixel = 0,
	Text = "  Properties",
	TextColor3 = col.text,
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = Mid,
}, { corner(3) })

create("Frame", {
	Size = UDim2.new(1, 0, 0, 8),
	Position = UDim2.new(0, 0, 1, -8),
	BackgroundColor3 = col.panelHi,
	BorderSizePixel = 0,
	Parent = PropsHeader,
})

local PropsScroll = create("ScrollingFrame", {
	Size = UDim2.new(1, -6, 1, -32),
	Position = UDim2.new(0, 3, 0, 28),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = col.button,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	Parent = Mid,
}, {
	create("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }),
	create("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 4) }),
})

local Right = create("Frame", {
	Size = UDim2.new(0.42, 0, 1, 0),
	Position = UDim2.new(0.58, 4, 0, 0),
	BackgroundColor3 = col.panel,
	BorderSizePixel = 0,
	Parent = Content,
}, { corner(3), stroke(0.5) })

local ViewerHeader = create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 26),
	BackgroundColor3 = col.panelHi,
	BorderSizePixel = 0,
	Text = "  Script / Info",
	TextColor3 = col.text,
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = Right,
}, { corner(3) })

create("Frame", {
	Size = UDim2.new(1, 0, 0, 8),
	Position = UDim2.new(0, 0, 1, -8),
	BackgroundColor3 = col.panelHi,
	BorderSizePixel = 0,
	Parent = ViewerHeader,
})

local ViewerScroll = create("ScrollingFrame", {
	Size = UDim2.new(1, -6, 1, -140),
	Position = UDim2.new(0, 3, 0, 28),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = col.button,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	Parent = Right,
})

local ViewerText = create("TextLabel", {
	Size = UDim2.new(1, -4, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	Text = "Select an instance",
	TextColor3 = col.dim,
	Font = Enum.Font.Code,
	TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	TextWrapped = true,
	RichText = true,
	Parent = ViewerScroll,
})

local RemoteScroll = create("ScrollingFrame", {
	Size = UDim2.new(1, -6, 1, -140),
	Position = UDim2.new(0, 3, 0, 28),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = col.button,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	Visible = false,
	Parent = Right,
}, {
	create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
	create("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 4) }),
})

local Bottom = create("Frame", {
	Size = UDim2.new(1, -6, 0, 106),
	Position = UDim2.new(0, 3, 1, -110),
	BackgroundTransparency = 1,
	Parent = Right,
})

local PathBox = create("TextBox", {
	Size = UDim2.new(1, 0, 0, 24),
	BackgroundColor3 = col.button,
	BorderSizePixel = 0,
	PlaceholderText = "Path",
	PlaceholderColor3 = col.dim,
	Text = "",
	TextColor3 = col.text,
	Font = Enum.Font.Code,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
	ClearTextOnFocus = false,
	Parent = Bottom,
}, {
	corner(3),
	create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }),
})

local function smallBtn(text, xScale, xOff, parent)
	return create("TextButton", {
		Size = UDim2.new(0.24, -3, 0, 24),
		Position = UDim2.new(xScale, xOff, 0, 30),
		BackgroundColor3 = col.button,
		BorderSizePixel = 0,
		Text = text,
		TextColor3 = col.text,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		Parent = parent,
	}, { corner(3) })
end

local CopyPathBtn = smallBtn("Copy Path", 0, 0, Bottom)
local CopySrcBtn = smallBtn("Copy Source", 0.25, 1, Bottom)
local DumpModBtn = smallBtn("Dump Modules", 0.50, 2, Bottom)
local ClearSpyBtn = smallBtn("Clear Spy", 0.75, 3, Bottom)

local SaveObjBtn = create("TextButton", {
	Size = UDim2.new(0.48, -2, 0, 24),
	Position = UDim2.new(0, 0, 0, 60),
	BackgroundColor3 = col.accent,
	BorderSizePixel = 0,
	Text = "Save Object",
	TextColor3 = col.text,
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	Parent = Bottom,
}, { corner(3) })

local SaveFullBtn = create("TextButton", {
	Size = UDim2.new(0.48, -2, 0, 24),
	Position = UDim2.new(0.52, 2, 0, 60),
	BackgroundColor3 = col.button,
	BorderSizePixel = 0,
	Text = "Save Full",
	TextColor3 = col.text,
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	Parent = Bottom,
}, { corner(3) })

local StatusLabel = create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 14),
	Position = UDim2.new(0, 0, 0, 90),
	BackgroundTransparency = 1,
	Text = "Ready",
	TextColor3 = col.dim,
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = Bottom,
})

local selectedInstance = nil
local currentSource = ""
local expanded = {}
local nodeRows = {}
local nodeBlocks = {}
local nodeConns = {}
local nodeMeta = {}
local built = false
local spyOn = false
local spyHooked = false
local spyLogs = 0
local rightMode = "viewer"

local function disconnectNode(inst)
	local list = nodeConns[inst]
	if list then
		for _, c in ipairs(list) do pcall(function() c:Disconnect() end) end
		nodeConns[inst] = nil
	end
end

local function trackConn(inst, conn)
	if not nodeConns[inst] then nodeConns[inst] = {} end
	table.insert(nodeConns[inst], conn)
end

local function destroyNodeTree(inst)
	if not inst then return end
	local meta = nodeMeta[inst]
	if meta and meta.kidsFrame then
		for _, child in ipairs(meta.kidsFrame:GetChildren()) do
			if child:IsA("Frame") then
				local linked
				for obj, blk in pairs(nodeBlocks) do
					if blk == child then linked = obj break end
				end
				if linked then destroyNodeTree(linked) end
			end
		end
	end
	disconnectNode(inst)
	if nodeBlocks[inst] then nodeBlocks[inst]:Destroy() end
	nodeBlocks[inst] = nil
	nodeRows[inst] = nil
	nodeMeta[inst] = nil
	expanded[inst] = nil
end

local function clearProps()
	for _, c in ipairs(PropsScroll:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
end

local function createPropRow(name, value, order)
	local row = create("Frame", {
		Size = UDim2.new(1, -2, 0, 20),
		BackgroundColor3 = col.button,
		BorderSizePixel = 0,
		LayoutOrder = order,
		Parent = PropsScroll,
	}, { corner(2) })
	create("TextLabel", {
		Size = UDim2.new(0.40, 0, 1, 0),
		Position = UDim2.new(0, 5, 0, 0),
		BackgroundTransparency = 1,
		Text = name,
		TextColor3 = col.dim,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	create("TextLabel", {
		Size = UDim2.new(0.58, -6, 1, 0),
		Position = UDim2.new(0.40, 0, 0, 0),
		BackgroundTransparency = 1,
		Text = tostring(value):sub(1, 55),
		TextColor3 = col.text,
		Font = Enum.Font.Code,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
end

local IMPORTANT = {
	"Name", "ClassName", "Parent", "Archivable",
	"Size", "Position", "CFrame", "Color", "BrickColor", "Material", "Transparency", "Anchored", "CanCollide",
	"Text", "TextColor3", "BackgroundColor3", "Image", "ImageColor3", "Enabled", "Value",
	"AnimationId", "SoundId", "Texture", "MeshId", "Source",
}

local function updateProperties(inst)
	clearProps()
	if not inst then createPropRow("—", "No selection", 0) return end
	local order = 0
	local function add(n, v) order += 1 createPropRow(n, v, order) end
	add("Name", inst.Name)
	add("ClassName", inst.ClassName)
	pcall(function() add("Parent", inst.Parent and inst.Parent:GetFullName() or "nil") end)
	for _, prop in ipairs(IMPORTANT) do
		if prop ~= "Name" and prop ~= "ClassName" and prop ~= "Parent" then
			local ok, val = pcall(function() return inst[prop] end)
			if ok and val ~= nil then
				local str = tostring(val)
				if typeof(val) == "Instance" then str = val:GetFullName()
				elseif typeof(val) == "Color3" then str = string.format("rgb(%d,%d,%d)", val.R * 255, val.G * 255, val.B * 255)
				elseif typeof(val) == "Vector3" then str = string.format("%.2f, %.2f, %.2f", val.X, val.Y, val.Z)
				elseif typeof(val) == "UDim2" then str = string.format("{%.2f,%d},{%.2f,%d}", val.X.Scale, val.X.Offset, val.Y.Scale, val.Y.Offset)
				elseif typeof(val) == "CFrame" then local p = val.Position str = string.format("%.1f,%.1f,%.1f", p.X, p.Y, p.Z) end
				if #str > 0 then add(prop, str) end
			end
		end
	end
	for name, val in pairs(inst:GetAttributes()) do add("[A] " .. name, val) end
end

local KEYWORDS = {
	["and"] = true, ["break"] = true, ["do"] = true, ["else"] = true, ["elseif"] = true,
	["end"] = true, ["false"] = true, ["for"] = true, ["function"] = true, ["if"] = true,
	["in"] = true, ["local"] = true, ["nil"] = true, ["not"] = true, ["or"] = true,
	["repeat"] = true, ["return"] = true, ["then"] = true, ["true"] = true, ["until"] = true,
	["while"] = true, ["continue"] = true, ["export"] = true, ["type"] = true,
}

local function escapeRich(s) return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end

local function highlight(source)
	if not source or source == "" then return "" end
	local lines = {}
	for line in (source .. "\n"):gmatch("(.-)\n") do
		local out = {}
		local i = 1
		while i <= #line do
			local ch = line:sub(i, i)
			if ch == "-" and line:sub(i, i + 1) == "--" then
				table.insert(out, '<font color="#6A9955">' .. escapeRich(line:sub(i)) .. "</font>")
				break
			elseif ch == '"' or ch == "'" then
				local q, j = ch, i + 1
				while j <= #line do
					if line:sub(j, j) == "\\" then j += 2
					elseif line:sub(j, j) == q then j += 1 break
					else j += 1 end
				end
				table.insert(out, '<font color="#CE9178">' .. escapeRich(line:sub(i, j - 1)) .. "</font>")
				i = j
			elseif ch:match("[%a_]") then
				local j = i
				while j <= #line and line:sub(j, j):match("[%w_]") do j += 1 end
				local word = line:sub(i, j - 1)
				if KEYWORDS[word] then table.insert(out, '<font color="#569CD6">' .. word .. "</font>")
				else table.insert(out, escapeRich(word)) end
				i = j
			elseif ch:match("%d") then
				local j = i
				while j <= #line and line:sub(j, j):match("[%d%.]") do j += 1 end
				table.insert(out, '<font color="#B5CEA8">' .. line:sub(i, j - 1) .. "</font>")
				i = j
			else
				table.insert(out, escapeRich(ch))
				i += 1
			end
		end
		table.insert(lines, table.concat(out))
	end
	return table.concat(lines, "\n")
end

local function showViewer()
	rightMode = "viewer"
	ViewerScroll.Visible = true
	RemoteScroll.Visible = false
end

local function showRemotes()
	rightMode = "remotes"
	ViewerScroll.Visible = false
	RemoteScroll.Visible = true
	ViewerHeader.Text = "  Remote Spy"
end

local function updateViewer(inst)
	showViewer()
	currentSource = ""
	if not inst then
		ViewerText.Text = "Select an instance"
		ViewerText.TextColor3 = col.dim
		ViewerHeader.Text = "  Script / Info"
		return
	end
	if inst:IsA("LuaSourceContainer") then
		local source, method = smartDecompile(inst)
		if source then
			currentSource = source
			ViewerText.Text = highlight(source)
			ViewerHeader.Text = "  " .. inst.ClassName .. "  ·  " .. inst.Name .. "  [" .. method .. "]"
		else
			currentSource = ""
			ViewerText.Text = "-- Source unavailable (" .. tostring(method) .. ")"
			ViewerHeader.Text = "  " .. inst.ClassName .. "  ·  " .. inst.Name
		end
		ViewerText.TextColor3 = col.text
	else
		ViewerText.Text = table.concat({
			"Name: " .. inst.Name,
			"Class: " .. inst.ClassName,
			"Path: " .. inst:GetFullName(),
			"",
			"Children: " .. #inst:GetChildren(),
			"Descendants: " .. #inst:GetDescendants(),
		}, "\n")
		ViewerText.TextColor3 = col.text
		ViewerHeader.Text = "  Instance Info"
	end
end

local function selectInstance(inst)
	selectedInstance = inst
	if inst then PathBox.Text = inst:GetFullName() end
	updateProperties(inst)
	updateViewer(inst)
	for inst2, row in pairs(nodeRows) do
		if row and row.Parent then
			row.BackgroundColor3 = (inst2 == inst) and col.selected or col.panel
		end
	end
end

local function makeIcon(parent, inst, x)
	local style = getIconStyle(inst)
	if style.Image then
		create("ImageLabel", {
			Size = UDim2.fromOffset(14, 14),
			Position = UDim2.new(0, x, 0.5, -7),
			BackgroundTransparency = 1,
			Image = style.Image,
			Parent = parent,
		})
	else
		local badge = create("Frame", {
			Size = UDim2.fromOffset(14, 14),
			Position = UDim2.new(0, x, 0.5, -7),
			BackgroundColor3 = style.Color,
			BorderSizePixel = 0,
			Parent = parent,
		}, { corner(3) })
		create("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = style.Text,
			TextColor3 = Color3.new(1, 1, 1),
			Font = Enum.Font.GothamBold,
			TextSize = 9,
			Parent = badge,
		})
	end
end

local function createNode(inst, depth, parentFrame)
	if not inst or nodeBlocks[inst] then return end
	local hasChildren = false
	pcall(function() hasChildren = #inst:GetChildren() > 0 end)

	local block = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = parentFrame,
	}, { create("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }) })
	nodeBlocks[inst] = block

	local row = create("TextButton", {
		Size = UDim2.new(1, -2, 0, 20),
		BackgroundColor3 = col.panel,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = 0,
		Parent = block,
	}, { corner(2) })
	nodeRows[inst] = row

	local pad = depth * 12
	local expandBtn = create("TextButton", {
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.new(0, pad + 2, 0.5, -7),
		BackgroundTransparency = 1,
		Text = hasChildren and "▶" or " ",
		TextColor3 = col.dim,
		Font = Enum.Font.Gotham,
		TextSize = 9,
		Parent = row,
	})
	makeIcon(row, inst, pad + 18)

	local nameLabel = create("TextLabel", {
		Size = UDim2.new(1, -(pad + 38), 1, 0),
		Position = UDim2.new(0, pad + 34, 0, 0),
		BackgroundTransparency = 1,
		Text = inst.Name,
		TextColor3 = inst:IsA("LuaSourceContainer") and col.script or col.text,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})

	local kidsFrame = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Visible = false,
		LayoutOrder = 1,
		Parent = block,
	}, { create("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }) })

	nodeMeta[inst] = { depth = depth, expandBtn = expandBtn, kidsFrame = kidsFrame, nameLabel = nameLabel, row = row }

	local function refreshExpandGlyph()
		local count = 0
		pcall(function() count = #inst:GetChildren() end)
		expandBtn.Text = expanded[inst] and (count > 0 and "▼" or " ") or (count > 0 and "▶" or " ")
	end

	local function populateKids()
		local children = {}
		pcall(function() for _, c in ipairs(inst:GetChildren()) do table.insert(children, c) end end)
		table.sort(children, function(a, b) return a.Name:lower() < b.Name:lower() end)
		for _, c in ipairs(children) do createNode(c, depth + 1, kidsFrame) end
	end

	local function clearKids()
		for _, child in ipairs(kidsFrame:GetChildren()) do
			if child:IsA("Frame") then
				local linked
				for obj, blk in pairs(nodeBlocks) do if blk == child then linked = obj break end end
				if linked then destroyNodeTree(linked) else child:Destroy() end
			end
		end
	end

	row.MouseEnter:Connect(function()
		if selectedInstance ~= inst then tween(row, 0.08, { BackgroundColor3 = col.panelHi }) end
	end)
	row.MouseLeave:Connect(function()
		if selectedInstance ~= inst then tween(row, 0.08, { BackgroundColor3 = col.panel }) end
	end)
	row.MouseButton1Click:Connect(function() selectInstance(inst) end)

	expandBtn.MouseButton1Click:Connect(function()
		local count = 0
		pcall(function() count = #inst:GetChildren() end)
		if count == 0 and not expanded[inst] then return end
		if expanded[inst] then
			expanded[inst] = false
			expandBtn.Text = count > 0 and "▶" or " "
			kidsFrame.Visible = false
			clearKids()
		else
			expanded[inst] = true
			expandBtn.Text = "▼"
			kidsFrame.Visible = true
			populateKids()
		end
	end)

	trackConn(inst, inst:GetPropertyChangedSignal("Name"):Connect(function()
		if nameLabel and nameLabel.Parent then nameLabel.Text = inst.Name end
		if selectedInstance == inst then
			PathBox.Text = inst:GetFullName()
			updateProperties(inst)
		end
	end))
	trackConn(inst, inst.ChildAdded:Connect(function(child)
		refreshExpandGlyph()
		if expanded[inst] and kidsFrame.Visible then createNode(child, depth + 1, kidsFrame) end
	end))
	trackConn(inst, inst.ChildRemoved:Connect(function(child)
		refreshExpandGlyph()
		if nodeBlocks[child] then destroyNodeTree(child) end
		if selectedInstance == child then selectInstance(nil) end
	end))
	trackConn(inst, inst.AncestryChanged:Connect(function(_, parent)
		if parent == nil then
			if selectedInstance == inst then selectInstance(nil) end
			destroyNodeTree(inst)
		end
	end))
end

local function buildRoots()
	for inst in pairs(nodeConns) do disconnectNode(inst) end
	for _, child in ipairs(ExplorerScroll:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end
	nodeRows, nodeBlocks, nodeMeta, nodeConns, expanded = {}, {}, {}, {}, {}

	local serviceNames = {
		"Workspace", "Players", "Lighting", "MaterialService", "ReplicatedFirst", "ReplicatedStorage",
		"ServerScriptService", "ServerStorage", "StarterGui", "StarterPack", "StarterPlayer", "Teams",
		"SoundService", "TextChatService", "Chat", "VoiceChatService", "LocalizationService", "TestService",
		"PathfindingService", "CollectionService", "HttpService", "InsertService", "MarketplaceService",
		"RunService", "UserInputService", "GuiService", "CoreGui", "Stats", "TweenService", "Debris",
		"LogService", "ScriptContext", "ContentProvider", "ProximityPromptService", "SocialService",
		"PhysicsService", "ContextActionService",
	}
	local seen, roots = {}, {}
	local function add(inst)
		if inst and not seen[inst] then seen[inst] = true table.insert(roots, inst) end
	end
	add(workspace)
	for _, name in ipairs(serviceNames) do pcall(function() add(game:GetService(name)) end) end
	pcall(function()
		for _, child in ipairs(game:GetChildren()) do add(child) end
	end)
	table.sort(roots, function(a, b)
		local order = {
			Workspace = 1, Players = 2, Lighting = 3, MaterialService = 4,
			ReplicatedFirst = 5, ReplicatedStorage = 6, ServerScriptService = 7, ServerStorage = 8,
			StarterGui = 9, StarterPack = 10, StarterPlayer = 11, Teams = 12,
			SoundService = 13, TextChatService = 14, Chat = 15,
		}
		local oa = order[a.ClassName] or order[a.Name] or 100
		local ob = order[b.ClassName] or order[b.Name] or 100
		if oa ~= ob then return oa < ob end
		return a.Name:lower() < b.Name:lower()
	end)
	for _, root in ipairs(roots) do createNode(root, 0, ExplorerScroll) end
	trackConn(game, game.ChildAdded:Connect(function(child)
		if not nodeBlocks[child] then createNode(child, 0, ExplorerScroll) end
	end))
	built = true
end

local function runSearch(query)
	for _, c in ipairs(SearchScroll:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	query = (query or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
	if query == "" then
		SearchScroll.Visible = false
		ExplorerScroll.Visible = true
		return
	end
	ExplorerScroll.Visible = false
	SearchScroll.Visible = true
	local results, n = {}, 0
	local function scan(root)
		pcall(function()
			for _, d in ipairs(root:GetDescendants()) do
				if n >= 200 then return end
				local name, cn = d.Name:lower(), d.ClassName:lower()
				if name:find(query, 1, true) or cn:find(query, 1, true) then
					table.insert(results, d)
					n += 1
				end
			end
		end)
	end
	for _, svc in ipairs({ workspace, game:GetService("Players"), game:GetService("ReplicatedStorage"),
		game:GetService("ReplicatedFirst"), game:GetService("StarterGui"), game:GetService("StarterPlayer"),
		game:GetService("Lighting"), game:GetService("Teams") }) do
		if svc then
			local name, cn = svc.Name:lower(), svc.ClassName:lower()
			if name:find(query, 1, true) or cn:find(query, 1, true) then
				table.insert(results, svc)
			end
			scan(svc)
		end
	end
	for i, inst in ipairs(results) do
		local btn = create("TextButton", {
			Size = UDim2.new(1, -2, 0, 22),
			BackgroundColor3 = col.panel,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = i,
			Parent = SearchScroll,
		}, { corner(2) })
		makeIcon(btn, inst, 4)
		create("TextLabel", {
			Size = UDim2.new(1, -24, 1, 0),
			Position = UDim2.new(0, 22, 0, 0),
			BackgroundTransparency = 1,
			Text = inst.ClassName .. "  " .. inst.Name,
			TextColor3 = inst:IsA("LuaSourceContainer") and col.script or col.text,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = btn,
		})
		btn.MouseButton1Click:Connect(function() selectInstance(inst) end)
		btn.MouseEnter:Connect(function() tween(btn, 0.08, { BackgroundColor3 = col.panelHi }) end)
		btn.MouseLeave:Connect(function() tween(btn, 0.08, { BackgroundColor3 = col.panel }) end)
	end
	if #results == 0 then
		create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			Text = "  No results",
			TextColor3 = col.dim,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = SearchScroll,
		})
	end
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	runSearch(SearchBox.Text)
end)

local function addSpyLog(kind, remote, args)
	if not spyOn then return end
	spyLogs += 1
	if spyLogs > 150 then
		for _, c in ipairs(RemoteScroll:GetChildren()) do
			if c:IsA("TextLabel") then c:Destroy() break end
		end
	end
	local argStr = ""
	pcall(function()
		local parts = {}
		for i, a in ipairs(args or {}) do
			local t = typeof(a)
			if t == "Instance" then parts[i] = a:GetFullName()
			elseif t == "string" then parts[i] = '"' .. a:sub(1, 40) .. '"'
			else parts[i] = tostring(a):sub(1, 40) end
		end
		argStr = table.concat(parts, ", ")
	end)
	local name = "?"
	pcall(function() name = remote:GetFullName() end)
	local line = string.format("[%s] %s(%s)", kind, name, argStr)
	create("TextLabel", {
		Size = UDim2.new(1, -4, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = line,
		TextColor3 = kind == "FireServer" and col.yellow or col.text,
		Font = Enum.Font.Code,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		LayoutOrder = spyLogs,
		Parent = RemoteScroll,
	})
end

local function ensureSpyHook()
	if spyHooked then return true end
	local ok = pcall(function()
		local mt = getrawmetatable(game)
		local old = mt.__namecall
		if typeof(setreadonly) == "function" then setreadonly(mt, false) end
		mt.__namecall = newcclosure(function(self, ...)
			local method = getnamecallmethod()
			if spyOn and typeof(self) == "Instance" then
				if method == "FireServer" or method == "InvokeServer" or method == "FireClient" or method == "InvokeClient" then
					local args = { ... }
					task.defer(addSpyLog, method, self, args)
				end
			end
			return old(self, ...)
		end)
		if typeof(setreadonly) == "function" then setreadonly(mt, true) end
	end)
	if ok then
		spyHooked = true
		return true
	end
	ok = pcall(function()
		local oldFire = Instance.new("RemoteEvent").FireServer
		local oldInvoke = Instance.new("RemoteFunction").InvokeServer
	end)
	return spyHooked
end

SpyToggleBtn.MouseButton1Click:Connect(function()
	if not spyOn then
		if ensureSpyHook() then
			spyOn = true
			SpyToggleBtn.Text = "Remotes: ON"
			SpyToggleBtn.TextColor3 = col.green
			showRemotes()
			notify("Remote spy ON", col.green)
		else
			notify("Hook failed (executor)", col.red)
		end
	else
		spyOn = false
		SpyToggleBtn.Text = "Remotes: OFF"
		SpyToggleBtn.TextColor3 = col.dim
		showViewer()
		if selectedInstance then updateViewer(selectedInstance) end
		notify("Remote spy OFF", col.dim)
	end
end)

ClearSpyBtn.MouseButton1Click:Connect(function()
	for _, c in ipairs(RemoteScroll:GetChildren()) do
		if c:IsA("TextLabel") then c:Destroy() end
	end
	spyLogs = 0
	notify("Spy cleared", col.dim)
end)

CopyPathBtn.MouseButton1Click:Connect(function()
	local path = selectedInstance and selectedInstance:GetFullName() or PathBox.Text
	if path == "" then notify("No path", col.red) return end
	if clipboard(path) then notify("Path copied", col.green) else notify("No clipboard API", col.red) end
end)

CopySrcBtn.MouseButton1Click:Connect(function()
	if currentSource == "" and selectedInstance and selectedInstance:IsA("LuaSourceContainer") then
		local src = smartDecompile(selectedInstance)
		currentSource = src or ""
	end
	if currentSource == "" then notify("No source", col.red) return end
	if clipboard(currentSource) then notify("Source copied", col.green) else notify("No clipboard API", col.red) end
end)

DumpModBtn.MouseButton1Click:Connect(function()
	if not selectedInstance or not selectedInstance:IsA("LuaSourceContainer") then
		notify("Select a script", col.red)
		return
	end
	local source = currentSource
	if source == "" then source = smartDecompile(selectedInstance) or "" end
	local reqs = findRequires(source)
	local lines = { "-- Module dump for " .. selectedInstance:GetFullName(), "-- Requires found: " .. #reqs, "" }
	local visited = {}
	local function dumpOne(modInst, depth)
		if not modInst or visited[modInst] then return end
		visited[modInst] = true
		local src = select(1, smartDecompile(modInst)) or "-- unavailable"
		table.insert(lines, string.rep("--", depth) .. " [" .. modInst.ClassName .. "] " .. modInst:GetFullName())
		table.insert(lines, src)
		table.insert(lines, "")
		for _, r in ipairs(findRequires(src)) do
			local resolved = resolveRequire(r, modInst)
			if resolved and resolved:IsA("LuaSourceContainer") then
				dumpOne(resolved, depth + 1)
			else
				table.insert(lines, string.rep("--", depth + 1) .. " unresolved: " .. tostring(r))
			end
		end
	end
	dumpOne(selectedInstance, 0)
	for _, r in ipairs(reqs) do
		local resolved = resolveRequire(r, selectedInstance)
		if resolved and resolved:IsA("LuaSourceContainer") then
			dumpOne(resolved, 1)
		else
			table.insert(lines, "-- unresolved require: " .. tostring(r))
		end
	end
	local out = table.concat(lines, "\n")
	currentSource = out
	ViewerText.Text = highlight(out)
	ViewerHeader.Text = "  Module Dump  ·  " .. selectedInstance.Name
	showViewer()
	if clipboard(out) then notify("Modules dumped + copied", col.green)
	else notify("Modules dumped", col.green) end
	pcall(function()
		if not isfolder("hexacompiler") then makefolder("hexacompiler") end
		writefile("hexacompiler/dump_" .. selectedInstance.Name .. ".lua", out)
	end)
end)

local saveinstance, saveLoaded = nil, false
local function loadSaveInstance()
	if saveLoaded then return true end
	local sources = {
		"https://codeberg.org/phoriah/UniversalSynSaveInstance/raw/branch/main/saveinstance.luau",
		"https://raw.githubusercontent.com/rbxlx/UniversalSynSaveInstance/main/saveinstance.luau",
	}
	for _, url in ipairs(sources) do
		local success, result = pcall(function()
			local src = game:HttpGet(url, true)
			local fn = loadstring(src)
			return fn()
		end)
		if success and type(result) == "function" then
			saveinstance = result
			saveLoaded = true
			return true
		end
	end
	return false
end

pcall(function()
	if not isfolder("hexacompiler") then makefolder("hexacompiler") end
end)

local function doSave(obj, isFull)
	StatusLabel.Text = "Loading..."
	StatusLabel.TextColor3 = col.yellow
	notify("Loading SaveInstance...", col.yellow)
	if not loadSaveInstance() then
		StatusLabel.Text = "Load failed"
		StatusLabel.TextColor3 = col.red
		notify("SaveInstance failed", col.red)
		return
	end
	StatusLabel.Text = "Saving..."
	local fileName = isFull and ("Place_" .. tostring(game.PlaceId)) or ((obj and obj.Name or "Object"):gsub("[^%w%-_]", "_"))
	local fullPath = "hexacompiler/" .. fileName
	local ok, err = pcall(function()
		if isFull then
			saveinstance({ FilePath = fullPath, noscripts = true, Decompile = false, ShowStatus = false })
		else
			saveinstance({ Object = obj, IsModel = true, FilePath = fullPath, noscripts = true, Decompile = false, ShowStatus = false })
		end
	end)
	if ok then
		StatusLabel.Text = "Saved: " .. fileName .. ".rbxmx"
		StatusLabel.TextColor3 = col.green
		notify("Saved " .. fileName .. ".rbxmx", col.green)
	else
		StatusLabel.Text = "Error"
		StatusLabel.TextColor3 = col.red
		notify("Error saving", col.red)
		warn("[hexacompiler]", err)
	end
end

SaveObjBtn.MouseButton1Click:Connect(function()
	local obj = selectedInstance
	if not obj then
		local path = PathBox.Text:gsub("^%s*(.-)%s*$", "%1")
		if path ~= "" then
			local ok, result = pcall(function()
				local current = game
				for part in path:gmatch("[^%.]+") do current = current[part] end
				return current
			end)
			if ok and typeof(result) == "Instance" then obj = result end
		end
	end
	if not obj then
		notify("No object selected", col.red)
		return
	end
	task.spawn(doSave, obj, false)
end)

SaveFullBtn.MouseButton1Click:Connect(function()
	task.spawn(doSave, nil, true)
end)

SaveObjBtn.MouseEnter:Connect(function() tween(SaveObjBtn, 0.12, { BackgroundColor3 = Color3.fromRGB(110, 150, 255) }) end)
SaveObjBtn.MouseLeave:Connect(function() tween(SaveObjBtn, 0.12, { BackgroundColor3 = col.accent }) end)
SaveFullBtn.MouseEnter:Connect(function() tween(SaveFullBtn, 0.12, { BackgroundColor3 = col.buttonHi }) end)
SaveFullBtn.MouseLeave:Connect(function() tween(SaveFullBtn, 0.12, { BackgroundColor3 = col.button }) end)

do
	local dragging, dragStart, startPos
	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = Main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	bind(UserInputService.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

local UI = {}
local isOpen = false

function UI.Toggle()
	if isOpen then
		isOpen = false
		Main.Visible = false
		notify("Hidden (H to show)", col.dim)
	else
		isOpen = true
		Main.Visible = true
		if not built then buildRoots() end
	end
end

function UI.Destroy()
	spyOn = false
	for _, c in ipairs(connections) do c:Disconnect() end
	for inst in pairs(nodeConns) do disconnectNode(inst) end
	ScreenGui:Destroy()
	env.__Hexacompiler = nil
end

bind(UserInputService.InputBegan, function(input, gpe)
	if not gpe and input.KeyCode == TOGGLE_KEY then
		UI.Toggle()
	end
end)

env.__Hexacompiler = UI
UI.Toggle()
if codeFont then
	notify("Hexacompiler loaded · JetBrains OK", col.green)
else
	notify("Hexacompiler loaded · font fallback", col.yellow)
end
