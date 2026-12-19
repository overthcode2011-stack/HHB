local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
print("[hexacompiler] loading...")

local H = {
	Title = "Hexacompiler",
	Creator = "by replicatedman",
	ToggleKey = Enum.KeyCode.H,
	Icon = "rbxassetid://95454628041423",
	Root = "hexacompiler",
	Folders = {
		Places = "hexacompiler/rblxPlaces",
		Scripts = "hexacompiler/Scripts",
		Objects = "hexacompiler/rbxmxObjects",
		Configs = "hexacompiler/Configs",
	},
	ConfigFile = "hexacompiler/Configs/settings.json",
	State = {
		Open = false,
		Built = false,
		Tab = "Explorer",
		Selected = nil,
		Source = "",
		SpyOn = false,
		SpyHooked = false,
		SpyLogs = 0,
		Simplified = true,
		Theme = "Dark",
		BetaScripts = false,
		BetaRemotes = false,
		OriginalNamecall = nil,
		OriginalFireServer = nil,
		OriginalInvokeServer = nil,
		SpyBlocked = {},
		SpyCallbacks = {},
		SpyLogSeq = 0,
	},
	Icons = {
		Beta = "rbxassetid://123147486647056",
		Studio = "rbxassetid://85354860438238",
		Minimize = "rbxassetid://121763517224135",
	},
	Expanded = {},
	Rows = {},
	Blocks = {},
	Meta = {},
	Conns = {},
	Global = {},
	Nodes = {},
	Themes = {},
	Assets = {},
	Style = {},
	UI = {},
	Fn = {},
}

local env = typeof(getgenv) == "function" and getgenv() or _G
if env.__Hexacompiler then
	pcall(function() env.__Hexacompiler:Destroy() end)
end

H.Themes = {
	Dark = {
		bg = Color3.fromRGB(12, 12, 14),
		head = Color3.fromRGB(18, 18, 20),
		panel = Color3.fromRGB(16, 16, 18),
		panelHi = Color3.fromRGB(24, 24, 28),
		button = Color3.fromRGB(30, 30, 36),
		buttonHi = Color3.fromRGB(42, 42, 50),
		border = Color3.fromRGB(36, 36, 42),
		text = Color3.fromRGB(228, 228, 232),
		dim = Color3.fromRGB(120, 120, 128),
		accent = Color3.fromRGB(88, 128, 255),
		green = Color3.fromRGB(80, 196, 120),
		red = Color3.fromRGB(220, 72, 72),
		yellow = Color3.fromRGB(220, 180, 72),
		selected = Color3.fromRGB(32, 48, 88),
		script = Color3.fromRGB(168, 140, 232),
		tab = Color3.fromRGB(18, 18, 20),
		tabOn = Color3.fromRGB(28, 28, 34),
	},
	Midnight = {
		bg = Color3.fromRGB(8, 10, 16),
		head = Color3.fromRGB(12, 14, 22),
		panel = Color3.fromRGB(10, 12, 18),
		panelHi = Color3.fromRGB(16, 20, 30),
		button = Color3.fromRGB(22, 26, 38),
		buttonHi = Color3.fromRGB(32, 38, 54),
		border = Color3.fromRGB(28, 34, 48),
		text = Color3.fromRGB(220, 226, 240),
		dim = Color3.fromRGB(110, 118, 140),
		accent = Color3.fromRGB(96, 140, 255),
		green = Color3.fromRGB(72, 190, 130),
		red = Color3.fromRGB(220, 80, 90),
		yellow = Color3.fromRGB(220, 190, 80),
		selected = Color3.fromRGB(28, 44, 90),
		script = Color3.fromRGB(160, 150, 240),
		tab = Color3.fromRGB(12, 14, 22),
		tabOn = Color3.fromRGB(20, 26, 40),
	},
	Carbon = {
		bg = Color3.fromRGB(14, 14, 14),
		head = Color3.fromRGB(20, 20, 20),
		panel = Color3.fromRGB(18, 18, 18),
		panelHi = Color3.fromRGB(26, 26, 26),
		button = Color3.fromRGB(32, 32, 32),
		buttonHi = Color3.fromRGB(44, 44, 44),
		border = Color3.fromRGB(40, 40, 40),
		text = Color3.fromRGB(230, 230, 230),
		dim = Color3.fromRGB(130, 130, 130),
		accent = Color3.fromRGB(200, 200, 200),
		green = Color3.fromRGB(120, 190, 120),
		red = Color3.fromRGB(210, 90, 90),
		yellow = Color3.fromRGB(200, 180, 100),
		selected = Color3.fromRGB(45, 45, 50),
		script = Color3.fromRGB(180, 160, 220),
		tab = Color3.fromRGB(20, 20, 20),
		tabOn = Color3.fromRGB(30, 30, 30),
	},
}

H.Col = H.Themes.Dark

H.StudioRoots = {
	"Workspace", "Players", "Lighting", "MaterialService", "ReplicatedFirst", "ReplicatedStorage",
	"ServerScriptService", "ServerStorage", "StarterGui", "StarterPack", "StarterPlayer",
	"Teams", "SoundService", "TextChatService", "Chat", "CoreGui",
}

H.Assets = {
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
	Teams = "rbxassetid://117463935246755",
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
	TouchTransmitter = "rbxassetid://128866968952934",
	TouchInterest = "rbxassetid://128866968952934",
	IntValue = "rbxassetid://90513140302953",
	StringValue = "rbxassetid://90513140302953",
	NumberValue = "rbxassetid://90513140302953",
	ObjectValue = "rbxassetid://90513140302953",
	CFrameValue = "rbxassetid://90513140302953",
	Vector3Value = "rbxassetid://90513140302953",
	Color3Value = "rbxassetid://90513140302953",
	Beam = "rbxassetid://88447431228365",
	Trail = "rbxassetid://75991119864367",
	Fire = "rbxassetid://102803052930788",
	Smoke = "rbxassetid://109359951229664",
	Highlight = "rbxassetid://116303919869287",
	ClickDetector = "rbxassetid://119558992117195",
	Weld = "rbxassetid://81188246437569",
	WeldConstraint = "rbxassetid://120154879963280",
	Motor6D = "rbxassetid://82089661190601",
	SpecialMesh = "rbxassetid://85790740693570",
	BlockMesh = "rbxassetid://133779748861041",
	CharacterMesh = "rbxassetid://83599097909955",
	Decal = "rbxassetid://83184316604423",
	Texture = "rbxassetid://116048045527191",
	PointLight = "rbxassetid://73524061383285",
	SpotLight = "",
	SurfaceLight = "rbxassetid://86151850320917",
	ForceField = "rbxassetid://71592791960803",
	ShirtGraphic = "rbxassetid://80302090647763",
	VehicleSeat = "rbxassetid://73791780131514",
	Seat = "",
	ImageButton = "rbxassetid://87044266659330",
	ViewportFrame = "rbxassetid://104298524124060",
	VideoFrame = "rbxassetid://74205513949846",
	UIGridLayout = "rbxassetid://111442285057973",
	UITableLayout = "rbxassetid://72305665200094",
	UIPageLayout = "rbxassetid://104051306658652",
	Configuration = "",
	HopperBin = "",
	Message = "",
	Hint = "",
	PlayerGui = "rbxassetid://128866968952934",
	PlayerScripts = "rbxassetid://128866968952934",
	StarterGear = "rbxassetid://128866968952934",
}

do
	local C = Color3.fromRGB
	H.Style = {
		Script = { C(90, 169, 230), "S" }, LocalScript = { C(108, 192, 112), "L" },
		ModuleScript = { C(181, 138, 230), "M" }, Folder = { C(230, 195, 90), "F" },
		RemoteEvent = { C(240, 200, 90), "E" }, RemoteFunction = { C(240, 160, 90), "F" },
		BindableEvent = { C(200, 200, 120), "E" }, BindableFunction = { C(200, 170, 120), "F" },
		Model = { C(140, 160, 184), "M" }, Part = { C(160, 165, 170), "P" }, MeshPart = { C(160, 165, 170), "P" },
		Workspace = { C(86, 156, 214), "W" }, Players = { C(120, 180, 240), "P" }, Player = { C(120, 180, 240), "P" },
		Lighting = { C(255, 214, 102), "L" }, Teams = { C(220, 120, 160), "T" }, Team = { C(220, 120, 160), "T" },
		CoreGui = { C(120, 160, 240), "G" }, ScreenGui = { C(120, 160, 240), "G" },
		Frame = { C(100, 170, 240), "U" }, TextLabel = { C(100, 170, 240), "T" }, TextButton = { C(100, 170, 240), "B" },
		ImageButton = { C(100, 170, 240), "B" }, ImageLabel = { C(100, 170, 240), "I" },
		ViewportFrame = { C(100, 170, 240), "V" }, VideoFrame = { C(100, 170, 240), "V" },
		Humanoid = { C(240, 170, 110), "H" }, Tool = { C(200, 150, 90), "T" },
		ClickDetector = { C(100, 180, 220), "C" }, TouchInterest = { C(100, 180, 220), "T" },
		TouchTransmitter = { C(100, 180, 220), "T" }, ProximityPrompt = { C(100, 200, 180), "P" },
		Beam = { C(180, 200, 255), "B" }, Trail = { C(180, 200, 255), "T" },
		Fire = { C(255, 140, 80), "F" }, Smoke = { C(180, 180, 180), "S" }, ParticleEmitter = { C(240, 160, 120), "P" },
		Highlight = { C(255, 200, 80), "H" }, ForceField = { C(120, 200, 255), "F" },
		Weld = { C(150, 150, 160), "W" }, WeldConstraint = { C(150, 150, 160), "W" }, Motor6D = { C(150, 150, 160), "M" },
		PointLight = { C(255, 230, 120), "L" }, SurfaceLight = { C(255, 230, 120), "L" }, SpotLight = { C(255, 230, 120), "L" },
		Decal = { C(160, 140, 200), "D" }, Texture = { C(160, 140, 200), "T" },
		SpecialMesh = { C(140, 160, 200), "M" }, BlockMesh = { C(140, 160, 200), "M" }, CharacterMesh = { C(140, 160, 200), "M" },
		VehicleSeat = { C(180, 160, 100), "V" }, Seat = { C(180, 160, 100), "S" },
		BoolValue = { C(120, 200, 160), "B" }, IntValue = { C(120, 200, 160), "V" }, StringValue = { C(120, 200, 160), "V" },
		NumberValue = { C(120, 200, 160), "V" }, ObjectValue = { C(120, 200, 160), "V" },
		UICorner = { C(150, 130, 220), "U" }, UIListLayout = { C(150, 130, 220), "U" }, UIGridLayout = { C(150, 130, 220), "U" },
		UIPadding = { C(150, 130, 220), "U" }, UIStroke = { C(150, 130, 220), "U" }, UIGradient = { C(150, 130, 220), "U" },
		UIPageLayout = { C(150, 130, 220), "U" }, UITableLayout = { C(150, 130, 220), "U" }, UIScale = { C(150, 130, 220), "U" },
		Sound = { C(230, 130, 170), "S" }, Animation = { C(190, 130, 210), "A" }, Animator = { C(190, 130, 210), "A" },
		Accessory = { C(180, 140, 200), "A" }, Shirt = { C(180, 140, 200), "S" }, Pants = { C(180, 140, 200), "P" },
		ShirtGraphic = { C(180, 140, 200), "S" }, BodyColors = { C(180, 140, 200), "B" },
	}
end

local uiRegular, uiBold, codeFace
pcall(function()
	uiRegular = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
	uiBold = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
end)
pcall(function()
	codeFace = Font.new("rbxasset://fonts/families/Inconsolata.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
end)

H.Fn.uiFont = function(obj, bold)
	local face = bold and uiBold or uiRegular
	if face and pcall(function() obj.FontFace = face end) then return end
	pcall(function()
		if bold then
			obj.Font = Enum.Font.GothamBold
		else
			obj.Font = Enum.Font.Gotham
		end
	end)
end

H.Fn.codeFont = function(obj)
	if codeFace and pcall(function() obj.FontFace = codeFace end) then return end
	pcall(function() obj.Font = Enum.Font.Code end)
end

H.Fn.tween = function(obj, t, props)
	local tw = TweenService:Create(obj, TweenInfo.new(t or 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

H.Fn.hover = function(btn, base, hi)
	btn.MouseEnter:Connect(function()
		H.Fn.tween(btn, 0.1, { BackgroundColor3 = hi })
	end)
	btn.MouseLeave:Connect(function()
		H.Fn.tween(btn, 0.1, { BackgroundColor3 = base })
	end)
end

H.Fn.create = function(class, props, kids)
	local inst = Instance.new(class)
	local parent, fontKind
	for k, v in pairs(props or {}) do
		if k == "Parent" then parent = v
		elseif k == "FontKind" then fontKind = v
		else pcall(function() inst[k] = v end) end
	end
	if fontKind == "code" then H.Fn.codeFont(inst)
	elseif fontKind == "bold" then H.Fn.uiFont(inst, true)
	elseif fontKind == "ui" then H.Fn.uiFont(inst, false) end
	for _, c in ipairs(kids or {}) do if c then c.Parent = inst end end
	if parent then inst.Parent = parent end
	return inst
end

H.Fn.corner = function(r)
	return H.Fn.create("UICorner", { CornerRadius = UDim.new(0, r or 2) })
end

H.Fn.stroke = function(t, c)
	return H.Fn.create("UIStroke", { Color = c or H.Col.border, Transparency = t or 0.5, Thickness = 1 })
end

H.Fn.bind = function(sig, fn)
	local c = sig:Connect(fn)
	table.insert(H.Global, c)
	return c
end

H.Fn.mount = function(gui)
	local order = {}
	if typeof(gethui) == "function" then table.insert(order, gethui) end
	table.insert(order, function() return CoreGui end)
	table.insert(order, function() return LocalPlayer:WaitForChild("PlayerGui") end)
	for _, get in ipairs(order) do
		if pcall(function() gui.Parent = get() end) and gui.Parent then return end
	end
end

H.Fn.clipboard = function(text)
	text = tostring(text or "")
	if typeof(setclipboard) == "function" then return pcall(setclipboard, text) end
	if typeof(toclipboard) == "function" then return pcall(toclipboard, text) end
	return false
end

H.Fn.ensureFolders = function()
	if typeof(makefolder) ~= "function" then return end
	pcall(function()
		if not isfolder(H.Root) then makefolder(H.Root) end
		for _, path in pairs(H.Folders) do
			if not isfolder(path) then makefolder(path) end
		end
	end)
end

H.Fn.loadConfig = function()
	H.Fn.ensureFolders()
	if typeof(readfile) ~= "function" or typeof(isfile) ~= "function" then return end
	pcall(function()
		if isfile(H.ConfigFile) then
			local data = HttpService:JSONDecode(readfile(H.ConfigFile))
			if type(data) == "table" then
				if data.Theme and H.Themes[data.Theme] then
					H.State.Theme = data.Theme
					H.Col = H.Themes[data.Theme]
				end
				if data.Simplified ~= nil then H.State.Simplified = data.Simplified end
				if data.BetaScripts ~= nil then H.State.BetaScripts = data.BetaScripts end
				if data.BetaRemotes ~= nil then H.State.BetaRemotes = data.BetaRemotes end
				if data.SpyOn ~= nil and H.State.BetaRemotes then H.State.SpyOn = data.SpyOn end
			end
		end
	end)
end

H.Fn.saveConfig = function()
	H.Fn.ensureFolders()
	if typeof(writefile) ~= "function" then return end
	pcall(function()
		writefile(H.ConfigFile, HttpService:JSONEncode({
			Theme = H.State.Theme,
			Simplified = H.State.Simplified,
			BetaScripts = H.State.BetaScripts,
			BetaRemotes = H.State.BetaRemotes,
			SpyOn = H.State.SpyOn,
		}))
	end)
end

H.Fn.smartDecompile = function(inst)
	if not inst then return nil, "nil" end
	if not inst:IsA("LuaSourceContainer") then return nil, "not script" end
	local ok, src = pcall(function() return inst.Source end)
	if ok and type(src) == "string" and #src > 0 then return src, "Source" end
	if typeof(decompile) == "function" then
		local ok2, dec = pcall(decompile, inst)
		if ok2 and type(dec) == "string" and #dec > 0 then return "-- Decompiled\n" .. dec, "decompile" end
	end
	return nil, "unavailable"
end

H.Fn.isGameScript = function(s)
	if not s or not s:IsA("LuaSourceContainer") then return false end
	if s:IsDescendantOf(game) then
		local root = s:FindFirstAncestorOfClass("DataModel")
		return root == game
	end
	return false
end

H.Fn.collectGameScripts = function()
	local list = {}
	local seen = {}
	local function add(s)
		if s and not seen[s] and H.Fn.isGameScript(s) then
			seen[s] = true
			table.insert(list, s)
		end
	end
	pcall(function()
		if typeof(getscripts) == "function" then
			for _, s in ipairs(getscripts()) do add(s) end
		end
	end)
	pcall(function()
		if typeof(getrunningscripts) == "function" then
			for _, s in ipairs(getrunningscripts()) do add(s) end
		end
	end)
	if #list == 0 then
		pcall(function()
			for _, s in ipairs(game:GetDescendants()) do
				if s:IsA("LuaSourceContainer") then add(s) end
			end
		end)
	end
	return list
end

H.Fn.escape = function(s)
	return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

do
	local KW = {
		["and"] = true, ["break"] = true, ["do"] = true, ["else"] = true, ["elseif"] = true, ["end"] = true,
		["false"] = true, ["for"] = true, ["function"] = true, ["if"] = true, ["in"] = true, ["local"] = true,
		["nil"] = true, ["not"] = true, ["or"] = true, ["repeat"] = true, ["return"] = true, ["then"] = true,
		["true"] = true, ["until"] = true, ["while"] = true, ["continue"] = true,
	}
	H.Fn.highlight = function(source)
		if not source or source == "" then return "" end
		local lines = {}
		for line in (source .. "\n"):gmatch("(.-)\n") do
			local out, i = {}, 1
			while i <= #line do
				local ch = line:sub(i, i)
				if ch == "-" and line:sub(i, i + 1) == "--" then
					table.insert(out, '<font color="#6A9955">' .. H.Fn.escape(line:sub(i)) .. "</font>")
					break
				elseif ch == '"' or ch == "'" then
					local q, j = ch, i + 1
					while j <= #line do
						if line:sub(j, j) == "\\" then j += 2
						elseif line:sub(j, j) == q then j += 1 break
						else j += 1 end
					end
					table.insert(out, '<font color="#CE9178">' .. H.Fn.escape(line:sub(i, j - 1)) .. "</font>")
					i = j
				elseif ch:match("[%a_]") then
					local j = i
					while j <= #line and line:sub(j, j):match("[%w_]") do j += 1 end
					local w = line:sub(i, j - 1)
					if KW[w] then table.insert(out, '<font color="#569CD6">' .. w .. "</font>")
					else table.insert(out, H.Fn.escape(w)) end
					i = j
				elseif ch:match("%d") then
					local j = i
					while j <= #line and line:sub(j, j):match("[%d%.]") do j += 1 end
					table.insert(out, '<font color="#B5CEA8">' .. line:sub(i, j - 1) .. "</font>")
					i = j
				else
					table.insert(out, H.Fn.escape(ch))
					i += 1
				end
			end
			table.insert(lines, table.concat(out))
		end
		return table.concat(lines, "\n")
	end
end

H.Fn.loadConfig()

local ScreenGui = H.Fn.create("ScreenGui", {
	Name = "Hexacompiler", ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true, DisplayOrder = 999,
})
H.Fn.mount(ScreenGui)

local Main = H.Fn.create("Frame", {
	Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(900, 540), BackgroundColor3 = H.Col.bg, BorderSizePixel = 0,
	Visible = false, ClipsDescendants = true, Parent = ScreenGui,
}, { H.Fn.corner(3), H.Fn.stroke(0.35) })

local TopBar = H.Fn.create("Frame", {
	Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = H.Col.head, BorderSizePixel = 0, Parent = Main,
})

H.Fn.create("ImageLabel", {
	Size = UDim2.fromOffset(16, 16), Position = UDim2.new(0, 10, 0.5, -8),
	BackgroundTransparency = 1, Image = H.Icon, Parent = TopBar,
})

H.Fn.create("TextLabel", {
	Size = UDim2.new(0, 150, 1, 0), Position = UDim2.new(0, 32, 0, 0), BackgroundTransparency = 1,
	Text = H.Title, TextColor3 = H.Col.text, FontKind = "bold", TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left, Parent = TopBar,
})

H.Fn.create("TextLabel", {
	Size = UDim2.new(0, 120, 1, 0), Position = UDim2.new(0, 165, 0, 0), BackgroundTransparency = 1,
	Text = H.Creator, TextColor3 = H.Col.dim, FontKind = "ui", TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left, Parent = TopBar,
})

local MinBtn = H.Fn.create("ImageButton", {
	Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -32, 0.5, -11),
	BackgroundColor3 = H.Col.button, BorderSizePixel = 0, Image = H.Icons.Minimize,
	ImageColor3 = H.Col.dim, Parent = TopBar,
}, { H.Fn.corner(2) })
H.Fn.hover(MinBtn, H.Col.button, H.Col.buttonHi)
MinBtn.MouseButton1Click:Connect(function()
	if env.__Hexacompiler and env.__Hexacompiler.Toggle then
		env.__Hexacompiler.Toggle()
	end
end)

local Toast = H.Fn.create("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10),
	Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = H.Col.panelHi, BackgroundTransparency = 1, BorderSizePixel = 0,
	FontKind = "ui", TextSize = 12, TextColor3 = H.Col.text, TextTransparency = 1, Text = "",
	ZIndex = 60, Parent = Main,
}, { H.Fn.corner(4), H.Fn.create("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }) })

local toastSeq = 0
H.Fn.notify = function(msg, color)
	toastSeq += 1
	local id = toastSeq
	Toast.Text = msg
	Toast.TextColor3 = color or H.Col.text
	H.Fn.tween(Toast, 0.15, { BackgroundTransparency = 0.08, TextTransparency = 0 })
	task.delay(2, function()
		if id == toastSeq then
			H.Fn.tween(Toast, 0.2, { BackgroundTransparency = 1, TextTransparency = 1 })
		end
	end)
end

local TabBar = H.Fn.create("Frame", {
	Size = UDim2.new(1, 0, 0, 28), Position = UDim2.new(0, 0, 0, 32),
	BackgroundColor3 = H.Col.tab, BorderSizePixel = 0, Parent = Main,
})

local Body = H.Fn.create("Frame", {
	Size = UDim2.new(1, -12, 1, -68), Position = UDim2.new(0, 6, 0, 64),
	BackgroundTransparency = 1, Parent = Main,
})

local Pages = {}
local TabButtons = {}

H.Fn.makePage = function(name)
	local page = H.Fn.create("Frame", {
		Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Visible = false, Parent = Body,
	})
	Pages[name] = page
	return page
end

H.Fn.switchTab = function(name)
	H.State.Tab = name
	for n, page in pairs(Pages) do page.Visible = (n == name) end
	for n, btn in pairs(TabButtons) do
		btn.BackgroundColor3 = (n == name) and H.Col.tabOn or H.Col.tab
		btn.TextColor3 = (n == name) and H.Col.text or H.Col.dim
	end
end

H.Fn.makeTab = function(name)
	local btn = H.Fn.create("TextButton", {
		Size = UDim2.fromOffset(88, 22), Position = UDim2.new(0, 8, 0.5, -11),
		BackgroundColor3 = H.Col.tab, BorderSizePixel = 0, Text = name,
		TextColor3 = H.Col.dim, FontKind = "ui", TextSize = 12, Visible = true, Parent = TabBar,
	}, { H.Fn.corner(2) })
	TabButtons[name] = btn
	btn.MouseButton1Click:Connect(function() H.Fn.switchTab(name) end)
	H.Fn.hover(btn, H.Col.tab, H.Col.panelHi)
	return btn
end

H.Fn.refreshTabs = function()
	local order = { "Explorer" }
	if H.State.BetaScripts then table.insert(order, "Scripts") end
	if H.State.BetaRemotes then table.insert(order, "Remotes") end
	table.insert(order, "Settings")
	for name, btn in pairs(TabButtons) do
		btn.Visible = false
	end
	for i, name in ipairs(order) do
		local btn = TabButtons[name]
		if btn then
			btn.Visible = true
			btn.Position = UDim2.new(0, 8 + (i - 1) * 92, 0.5, -11)
		end
	end
	if H.State.Tab == "Scripts" and not H.State.BetaScripts then H.Fn.switchTab("Explorer") end
	if H.State.Tab == "Remotes" and not H.State.BetaRemotes then H.Fn.switchTab("Explorer") end
end

H.Fn.makeTab("Explorer")
H.Fn.makeTab("Scripts")
H.Fn.makeTab("Remotes")
H.Fn.makeTab("Settings")
H.Fn.refreshTabs()

local PageExplorer = H.Fn.makePage("Explorer")
local PageScripts = H.Fn.makePage("Scripts")
local PageRemotes = H.Fn.makePage("Remotes")
local PageSettings = H.Fn.makePage("Settings")

local Left = H.Fn.create("Frame", {
	Size = UDim2.new(0.30, -4, 1, 0), BackgroundColor3 = H.Col.panel, BorderSizePixel = 0, Parent = PageExplorer,
}, { H.Fn.corner(2), H.Fn.stroke(0.55) })

H.Fn.create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = H.Col.panelHi, BorderSizePixel = 0,
	Text = "  Explorer", TextColor3 = H.Col.text, FontKind = "bold", TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left, Parent = Left,
}, { H.Fn.corner(2) })

local SearchBox = H.Fn.create("TextBox", {
	Size = UDim2.new(1, -10, 0, 22), Position = UDim2.new(0, 5, 0, 28),
	BackgroundColor3 = H.Col.button, BorderSizePixel = 0, PlaceholderText = "Filter...",
	PlaceholderColor3 = H.Col.dim, Text = "", TextColor3 = H.Col.text, FontKind = "code", TextSize = 11,
	ClearTextOnFocus = false, Parent = Left,
}, { H.Fn.corner(2), H.Fn.create("UIPadding", { PaddingLeft = UDim.new(0, 6) }) })

local ExplorerScroll = H.Fn.create("ScrollingFrame", {
	Size = UDim2.new(1, -6, 1, -56), Position = UDim2.new(0, 3, 0, 54),
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
	ScrollBarImageColor3 = H.Col.button, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = Left,
}, {
	H.Fn.create("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }),
})

local Mid = H.Fn.create("Frame", {
	Size = UDim2.new(0.28, -4, 1, 0), Position = UDim2.new(0.30, 4, 0, 0),
	BackgroundColor3 = H.Col.panel, BorderSizePixel = 0, Parent = PageExplorer,
}, { H.Fn.corner(2), H.Fn.stroke(0.55) })

H.Fn.create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = H.Col.panelHi, BorderSizePixel = 0,
	Text = "  Properties", TextColor3 = H.Col.text, FontKind = "bold", TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left, Parent = Mid,
}, { H.Fn.corner(2) })

local PropsScroll = H.Fn.create("ScrollingFrame", {
	Size = UDim2.new(1, -6, 1, -28), Position = UDim2.new(0, 3, 0, 26),
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
	ScrollBarImageColor3 = H.Col.button, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = Mid,
}, {
	H.Fn.create("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }),
})

local Right = H.Fn.create("Frame", {
	Size = UDim2.new(0.42, 0, 1, 0), Position = UDim2.new(0.58, 4, 0, 0),
	BackgroundColor3 = H.Col.panel, BorderSizePixel = 0, Parent = PageExplorer,
}, { H.Fn.corner(2), H.Fn.stroke(0.55) })

local ViewerHeader = H.Fn.create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = H.Col.panelHi, BorderSizePixel = 0,
	Text = "  Viewer", TextColor3 = H.Col.text, FontKind = "bold", TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left, Parent = Right,
}, { H.Fn.corner(2) })

local ViewerScroll = H.Fn.create("ScrollingFrame", {
	Size = UDim2.new(1, -6, 1, -120), Position = UDim2.new(0, 3, 0, 26),
	BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
	ScrollBarImageColor3 = H.Col.button, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = Right,
})

local ViewerText = H.Fn.create("TextLabel", {
	Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
	Text = "Select an instance", TextColor3 = H.Col.dim, FontKind = "code", TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
	TextWrapped = true, RichText = true, Parent = ViewerScroll,
})

local Bottom = H.Fn.create("Frame", {
	Size = UDim2.new(1, -6, 0, 90), Position = UDim2.new(0, 3, 1, -94),
	BackgroundTransparency = 1, Parent = Right,
})

local PathBox = H.Fn.create("TextBox", {
	Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = H.Col.button, BorderSizePixel = 0,
	PlaceholderText = "Path", PlaceholderColor3 = H.Col.dim, Text = "", TextColor3 = H.Col.text,
	FontKind = "code", TextSize = 11, ClearTextOnFocus = false, Parent = Bottom,
}, { H.Fn.corner(2), H.Fn.create("UIPadding", { PaddingLeft = UDim.new(0, 6) }) })

local function actionBtn(text, x, parent, accent)
	local b = H.Fn.create("TextButton", {
		Size = UDim2.new(0.24, -3, 0, 22), Position = UDim2.new(x, 0, 0, 28),
		BackgroundColor3 = accent and H.Col.accent or H.Col.button, BorderSizePixel = 0,
		Text = text, TextColor3 = H.Col.text, FontKind = "bold", TextSize = 10, Parent = parent,
	}, { H.Fn.corner(2) })
	H.Fn.hover(b, accent and H.Col.accent or H.Col.button, accent and Color3.fromRGB(110, 145, 255) or H.Col.buttonHi)
	return b
end

local CopyPathBtn = actionBtn("Copy Path", 0, Bottom)
local CopySrcBtn = actionBtn("Copy Source", 0.25, Bottom)
local SaveObjBtn = actionBtn("Save Object", 0.50, Bottom, true)
local SaveFullBtn = actionBtn("Save Place", 0.75, Bottom)

local StatusLabel = H.Fn.create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 0, 56), BackgroundTransparency = 1,
	Text = "Ready", TextColor3 = H.Col.dim, FontKind = "ui", TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left, Parent = Bottom,
})

H.Fn.create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = H.Col.panelHi, BorderSizePixel = 0,
	Text = "  Hidden / Server Scripts (game only)", TextColor3 = H.Col.text, FontKind = "bold", TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left, Parent = PageScripts,
}, { H.Fn.corner(2) })

local ScriptsScroll = H.Fn.create("ScrollingFrame", {
	Size = UDim2.new(0.42, -6, 1, -60), Position = UDim2.new(0, 4, 0, 28),
	BackgroundColor3 = H.Col.panel, BorderSizePixel = 0, ScrollBarThickness = 3,
	ScrollBarImageColor3 = H.Col.button, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = PageScripts,
}, {
	H.Fn.corner(2), H.Fn.stroke(0.55),
	H.Fn.create("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }),
	H.Fn.create("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4) }),
})

local ScriptViewer = H.Fn.create("ScrollingFrame", {
	Size = UDim2.new(0.58, -8, 1, -60), Position = UDim2.new(0.42, 4, 0, 28),
	BackgroundColor3 = H.Col.panel, BorderSizePixel = 0, ScrollBarThickness = 3,
	ScrollBarImageColor3 = H.Col.button, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = PageScripts,
}, { H.Fn.corner(2), H.Fn.stroke(0.55) })

local ScriptViewerText = H.Fn.create("TextLabel", {
	Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
	Position = UDim2.new(0, 4, 0, 4), Text = "Scan for game scripts", TextColor3 = H.Col.dim,
	FontKind = "code", TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, RichText = true, Parent = ScriptViewer,
})

local ScanBtn = H.Fn.create("TextButton", {
	Size = UDim2.fromOffset(120, 24), Position = UDim2.new(0, 4, 1, -28),
	BackgroundColor3 = H.Col.accent, BorderSizePixel = 0, Text = "Scan Game Scripts",
	TextColor3 = H.Col.text, FontKind = "bold", TextSize = 11, Parent = PageScripts,
}, { H.Fn.corner(2) })
H.Fn.hover(ScanBtn, H.Col.accent, Color3.fromRGB(110, 145, 255))

local SaveScriptBtn = H.Fn.create("TextButton", {
	Size = UDim2.fromOffset(120, 24), Position = UDim2.new(0, 130, 1, -28),
	BackgroundColor3 = H.Col.button, BorderSizePixel = 0, Text = "Save Script",
	TextColor3 = H.Col.text, FontKind = "bold", TextSize = 11, Parent = PageScripts,
}, { H.Fn.corner(2) })
H.Fn.hover(SaveScriptBtn, H.Col.button, H.Col.buttonHi)

H.Fn.create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = H.Col.panelHi, BorderSizePixel = 0,
	Text = "  Remote Spy", TextColor3 = H.Col.text, FontKind = "bold", TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left, Parent = PageRemotes,
}, { H.Fn.corner(2) })

local RemoteScroll = H.Fn.create("ScrollingFrame", {
	Size = UDim2.new(1, -8, 1, -90), Position = UDim2.new(0, 4, 0, 28),
	BackgroundColor3 = H.Col.panel, BorderSizePixel = 0, ScrollBarThickness = 3,
	ScrollBarImageColor3 = H.Col.button, CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = PageRemotes,
}, {
	H.Fn.corner(2), H.Fn.stroke(0.55),
	H.Fn.create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
	H.Fn.create("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 6) }),
})

local SpyControlBar = H.Fn.create("Frame", {
	Size = UDim2.new(1, -8, 0, 26), Position = UDim2.new(0, 4, 0, 0),
	BackgroundColor3 = H.Col.panelHi, BorderSizePixel = 0, Parent = PageRemotes,
}, { H.Fn.corner(2) })

local SpyToggleBtn = H.Fn.create("TextButton", {
	Size = UDim2.fromOffset(80, 20), Position = UDim2.new(0, 4, 0.5, -10),
	BackgroundColor3 = H.State.SpyOn and H.Col.green or H.Col.button, BorderSizePixel = 0,
	Text = H.State.SpyOn and "Spy ON" or "Spy OFF", TextColor3 = H.Col.text,
	FontKind = "bold", TextSize = 10, Parent = SpyControlBar,
}, { H.Fn.corner(2) })
H.Fn.hover(SpyToggleBtn, H.State.SpyOn and H.Col.green or H.Col.button, H.Col.buttonHi)

local SpyBlockBtn = H.Fn.create("TextButton", {
	Size = UDim2.fromOffset(80, 20), Position = UDim2.new(0, 90, 0.5, -10),
	BackgroundColor3 = H.Col.button, BorderSizePixel = 0,
	Text = "Block Remote", TextColor3 = H.Col.text,
	FontKind = "bold", TextSize = 10, Parent = SpyControlBar,
}, { H.Fn.corner(2) })
H.Fn.hover(SpyBlockBtn, H.Col.button, H.Col.buttonHi)

local SpyClearBtn = H.Fn.create("TextButton", {
	Size = UDim2.fromOffset(70, 20), Position = UDim2.new(0, 176, 0.5, -10),
	BackgroundColor3 = H.Col.button, BorderSizePixel = 0, Text = "Clear",
	TextColor3 = H.Col.text, FontKind = "bold", TextSize = 10, Parent = SpyControlBar,
}, { H.Fn.corner(2) })
H.Fn.hover(SpyClearBtn, H.Col.button, H.Col.buttonHi)

local SpyStatus = H.Fn.create("TextLabel", {
	Size = UDim2.new(0, 250, 0, 20), Position = UDim2.new(0, 252, 0.5, -10), BackgroundTransparency = 1,
	Text = "Spy disabled", TextColor3 = H.Col.dim, FontKind = "ui", TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left, Parent = SpyControlBar,
})

H.Fn.create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = H.Col.panelHi, BorderSizePixel = 0,
	Text = "  Settings", TextColor3 = H.Col.text, FontKind = "bold", TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left, Parent = PageSettings,
}, { H.Fn.corner(2) })

local SettingsBody = H.Fn.create("Frame", {
	Size = UDim2.new(1, -12, 1, -36), Position = UDim2.new(0, 6, 0, 30),
	BackgroundTransparency = 1, Parent = PageSettings,
})

local function settingsRow(y, label)
	H.Fn.create("TextLabel", {
		Size = UDim2.new(0.45, 0, 0, 24), Position = UDim2.new(0, 0, 0, y), BackgroundTransparency = 1,
		Text = label, TextColor3 = H.Col.text, FontKind = "ui", TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left, Parent = SettingsBody,
	})
end

settingsRow(8, "Theme")
local themeOrder = { "Dark", "Midnight", "Carbon" }
for i, name in ipairs(themeOrder) do
	local b = H.Fn.create("TextButton", {
		Size = UDim2.fromOffset(90, 24), Position = UDim2.new(0, 140 + (i - 1) * 98, 0, 8),
		BackgroundColor3 = H.State.Theme == name and H.Col.accent or H.Col.button, BorderSizePixel = 0,
		Text = name, TextColor3 = H.Col.text, FontKind = "ui", TextSize = 11, Parent = SettingsBody,
	}, { H.Fn.corner(2) })
	b.MouseButton1Click:Connect(function()
		H.State.Theme = name
		H.Col = H.Themes[name]
		H.Fn.saveConfig()
		H.Fn.notify("Theme: " .. name .. " (reopen UI)", H.Col.accent)
	end)
	H.Fn.hover(b, H.State.Theme == name and H.Col.accent or H.Col.button, H.Col.buttonHi)
end

H.Fn.makeSwitch = function(y, on)
	local track = H.Fn.create("TextButton", {
		Size = UDim2.fromOffset(44, 22), Position = UDim2.new(0, 140, 0, y),
		BackgroundColor3 = on and H.Col.green or H.Col.button, BorderSizePixel = 0,
		Text = "", AutoButtonColor = false, Parent = SettingsBody,
	}, { H.Fn.create("UICorner", { CornerRadius = UDim.new(0.2, 0) }) })
	local knob = H.Fn.create("Frame", {
		Size = UDim2.fromOffset(16, 16),
		Position = on and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
		BackgroundColor3 = Color3.fromRGB(240, 240, 245), BorderSizePixel = 0, Parent = track,
	}, { H.Fn.create("UICorner", { CornerRadius = UDim.new(0.2, 0) }) })
	return track, knob
end

H.Fn.setSwitch = function(track, knob, on)
	track.BackgroundColor3 = on and H.Col.green or H.Col.button
	H.Fn.tween(knob, 0.12, {
		Position = on and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
	})
end

settingsRow(48, "Studio services only")
H.Fn.create("ImageLabel", {
	Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 118, 0, 53),
	BackgroundTransparency = 1, Image = H.Icons.Studio, Parent = SettingsBody,
})
local SimpleBtn, SimpleKnob = H.Fn.makeSwitch(48, H.State.Simplified)

local BetaHeader = H.Fn.create("Frame", {
	Size = UDim2.new(1, 0, 0, 26), Position = UDim2.new(0, 0, 0, 90),
	BackgroundColor3 = H.Col.panelHi, BorderSizePixel = 0, Parent = SettingsBody,
}, { H.Fn.corner(2) })

H.Fn.create("ImageLabel", {
	Size = UDim2.fromOffset(16, 16), Position = UDim2.new(0, 8, 0.5, -8),
	BackgroundTransparency = 1, Image = H.Icons.Beta, Parent = BetaHeader,
})

H.Fn.create("TextLabel", {
	Size = UDim2.new(1, -30, 1, 0), Position = UDim2.new(0, 30, 0, 0), BackgroundTransparency = 1,
	Text = "Beta features", TextColor3 = H.Col.text, FontKind = "bold", TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left, Parent = BetaHeader,
})

settingsRow(124, "Memory / server scripts")
local BetaScriptsBtn, BetaScriptsKnob = H.Fn.makeSwitch(124, H.State.BetaScripts)

settingsRow(160, "Remote spy tab")
local BetaRemotesBtn, BetaRemotesKnob = H.Fn.makeSwitch(160, H.State.BetaRemotes)

settingsRow(196, "Remote spy active")
local SpyCfgBtn, SpyKnob = H.Fn.makeSwitch(196, H.State.SpyOn and H.State.BetaRemotes)

H.Fn.create("TextLabel", {
	Size = UDim2.new(1, 0, 0, 70), Position = UDim2.new(0, 0, 0, 236), BackgroundTransparency = 1,
	Text = "Beta options are experimental.\nStorage:\n  hexacompiler/rblxPlaces - Scripts - rbxmxObjects - Configs",
	TextColor3 = H.Col.dim, FontKind = "code", TextSize = 12,
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = SettingsBody,
})

H.Fn.iconStyle = function(inst)
	local cn = inst.ClassName
	local st = H.Style[cn]
	local color, letter = Color3.fromRGB(150, 150, 150), string.sub(cn, 1, 1)
	if st then color, letter = st[1], st[2] end
	local img = H.Assets[cn]
	return { Image = (img and img ~= "") and img or nil, Color = color, Text = letter }
end

H.Fn.makeIcon = function(parent, inst, x)
	local st = H.Fn.iconStyle(inst)
	if st.Image then
		H.Fn.create("ImageLabel", {
			Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, x, 0.5, -7),
			BackgroundTransparency = 1, Image = st.Image, Parent = parent,
		})
	else
		local b = H.Fn.create("Frame", {
			Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, x, 0.5, -7),
			BackgroundColor3 = st.Color, BorderSizePixel = 0, Parent = parent,
		}, { H.Fn.corner(2) })
		H.Fn.create("TextLabel", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = st.Text,
			TextColor3 = Color3.new(1, 1, 1), FontKind = "bold", TextSize = 9, Parent = b,
		})
	end
end

H.Fn.clearProps = function()
	for _, c in ipairs(PropsScroll:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
end

H.Fn.propRow = function(name, value, order)
	local row = H.Fn.create("Frame", {
		Size = UDim2.new(1, -2, 0, 20), BackgroundColor3 = H.Col.button, BorderSizePixel = 0,
		LayoutOrder = order, Parent = PropsScroll,
	}, { H.Fn.corner(2) })
	H.Fn.create("TextLabel", {
		Size = UDim2.new(0.4, 0, 1, 0), Position = UDim2.new(0, 5, 0, 0), BackgroundTransparency = 1,
		Text = name, TextColor3 = H.Col.dim, FontKind = "ui", TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row,
	})
	H.Fn.create("TextLabel", {
		Size = UDim2.new(0.58, -6, 1, 0), Position = UDim2.new(0.4, 0, 0, 0), BackgroundTransparency = 1,
		Text = tostring(value):sub(1, 55), TextColor3 = H.Col.text, FontKind = "code", TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row,
	})
end

H.Fn.showProps = function(inst)
	H.Fn.clearProps()
	if not inst then H.Fn.propRow("-", "No selection", 0) return end
	local n = 0
	local function add(k, v) n += 1 H.Fn.propRow(k, v, n) end
	add("Name", inst.Name)
	add("ClassName", inst.ClassName)
	pcall(function() add("Parent", inst.Parent and inst.Parent:GetFullName() or "nil") end)
	for _, p in ipairs({ "Enabled", "Value", "Text", "Image", "Anchored", "Transparency", "Source" }) do
		local ok, val = pcall(function() return inst[p] end)
		if ok and val ~= nil then add(p, val) end
	end
end

H.Fn.showViewer = function(inst)
	H.State.Source = ""
	if not inst then
		ViewerText.Text = "Select an instance"
		ViewerText.TextColor3 = H.Col.dim
		ViewerHeader.Text = "  Viewer"
		return
	end
	if inst:IsA("LuaSourceContainer") then
		local src, method = H.Fn.smartDecompile(inst)
		if src then
			H.State.Source = src
			ViewerText.Text = H.Fn.highlight(src)
			ViewerHeader.Text = "  " .. inst.ClassName .. " - " .. inst.Name .. " [" .. method .. "]"
		else
			ViewerText.Text = "-- unavailable (" .. tostring(method) .. ")"
			ViewerHeader.Text = "  " .. inst.ClassName .. " - " .. inst.Name
		end
		ViewerText.TextColor3 = H.Col.text
	else
		ViewerText.Text = table.concat({
			"Name: " .. inst.Name,
			"Class: " .. inst.ClassName,
			"Path: " .. inst:GetFullName(),
			"Children: " .. #inst:GetChildren(),
		}, "\n")
		ViewerText.TextColor3 = H.Col.text
		ViewerHeader.Text = "  Instance Info"
	end
end

H.Fn.select = function(inst)
	H.State.Selected = inst
	if inst then PathBox.Text = inst:GetFullName() end
	H.Fn.showProps(inst)
	H.Fn.showViewer(inst)
	for obj, row in pairs(H.Rows) do
		if row and row.Parent then
			row.BackgroundColor3 = (obj == inst) and H.Col.selected or H.Col.panel
		end
	end
end

H.Fn.disconnect = function(inst)
	local list = H.Conns[inst]
	if list then
		for _, c in ipairs(list) do pcall(function() c:Disconnect() end) end
		H.Conns[inst] = nil
	end
end

H.Fn.track = function(inst, conn)
	if not H.Conns[inst] then H.Conns[inst] = {} end
	table.insert(H.Conns[inst], conn)
end

H.Fn.destroyNode = function(inst)
	if not inst then return end
	local meta = H.Meta[inst]
	if meta and meta.kids then
		for _, child in ipairs(meta.kids:GetChildren()) do
			if child:IsA("Frame") then
				local linked
				for obj, blk in pairs(H.Blocks) do
					if blk == child then linked = obj break end
				end
				if linked then H.Fn.destroyNode(linked) end
			end
		end
	end
	H.Fn.disconnect(inst)
	if H.Blocks[inst] then H.Blocks[inst]:Destroy() end
	H.Blocks[inst] = nil
	H.Rows[inst] = nil
	H.Meta[inst] = nil
	H.Expanded[inst] = nil
end

H.Fn.createNode = function(inst, depth, parentFrame)
	if not inst or H.Blocks[inst] then return end
	local hasKids = false
	pcall(function() hasKids = #inst:GetChildren() > 0 end)

	local block = H.Fn.create("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, Parent = parentFrame,
	}, { H.Fn.create("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }) })
	H.Blocks[inst] = block

	local row = H.Fn.create("TextButton", {
		Size = UDim2.new(1, -2, 0, 20), BackgroundColor3 = H.Col.panel, BorderSizePixel = 0,
		Text = "", AutoButtonColor = false, LayoutOrder = 0, Parent = block,
	}, { H.Fn.corner(2) })
	H.Rows[inst] = row

	local pad = depth * 12
	local exp = H.Fn.create("TextButton", {
		Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, pad + 2, 0.5, -7),
		BackgroundTransparency = 1, Text = hasKids and ">" or " ",
		TextColor3 = H.Col.dim, FontKind = "ui", TextSize = 9, Parent = row,
	})
	H.Fn.makeIcon(row, inst, pad + 18)
	local nameLabel = H.Fn.create("TextLabel", {
		Size = UDim2.new(1, -(pad + 38), 1, 0), Position = UDim2.new(0, pad + 34, 0, 0),
		BackgroundTransparency = 1, Text = inst.Name,
		TextColor3 = inst:IsA("LuaSourceContainer") and H.Col.script or H.Col.text,
		FontKind = "ui", TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, Parent = row,
	})

	local kids = H.Fn.create("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, Visible = false, LayoutOrder = 1, Parent = block,
	}, { H.Fn.create("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }) })

	H.Meta[inst] = { depth = depth, exp = exp, kids = kids, name = nameLabel }

	row.MouseEnter:Connect(function()
		if H.State.Selected ~= inst then H.Fn.tween(row, 0.08, { BackgroundColor3 = H.Col.panelHi }) end
	end)
	row.MouseLeave:Connect(function()
		if H.State.Selected ~= inst then H.Fn.tween(row, 0.08, { BackgroundColor3 = H.Col.panel }) end
	end)
	row.MouseButton1Click:Connect(function() H.Fn.select(inst) end)

	exp.MouseButton1Click:Connect(function()
		local count = 0
		pcall(function() count = #inst:GetChildren() end)
		if count == 0 and not H.Expanded[inst] then return end
		if H.Expanded[inst] then
			H.Expanded[inst] = false
			exp.Text = count > 0 and ">" or " "
			kids.Visible = false
			for _, child in ipairs(kids:GetChildren()) do
				if child:IsA("Frame") then
					local linked
					for obj, blk in pairs(H.Blocks) do if blk == child then linked = obj break end end
					if linked then H.Fn.destroyNode(linked) else child:Destroy() end
				end
			end
		else
			H.Expanded[inst] = true
			exp.Text = "v"
			kids.Visible = true
			local children = {}
			pcall(function() for _, c in ipairs(inst:GetChildren()) do table.insert(children, c) end end)
			table.sort(children, function(a, b) return a.Name:lower() < b.Name:lower() end)
			for _, c in ipairs(children) do H.Fn.createNode(c, depth + 1, kids) end
		end
	end)

	H.Fn.track(inst, inst:GetPropertyChangedSignal("Name"):Connect(function()
		if nameLabel.Parent then nameLabel.Text = inst.Name end
	end))
	H.Fn.track(inst, inst.ChildAdded:Connect(function(child)
		local count = 0
		pcall(function() count = #inst:GetChildren() end)
		exp.Text = H.Expanded[inst] and "v" or (count > 0 and ">" or " ")
		if H.Expanded[inst] and kids.Visible then H.Fn.createNode(child, depth + 1, kids) end
	end))
	H.Fn.track(inst, inst.ChildRemoved:Connect(function(child)
		if H.Blocks[child] then H.Fn.destroyNode(child) end
		if H.State.Selected == child then H.Fn.select(nil) end
	end))
	H.Fn.track(inst, inst.AncestryChanged:Connect(function(_, parent)
		if parent == nil then
			if H.State.Selected == inst then H.Fn.select(nil) end
			H.Fn.destroyNode(inst)
		end
	end))
end

H.Fn.buildRoots = function()
	for inst in pairs(H.Conns) do H.Fn.disconnect(inst) end
	for _, c in ipairs(ExplorerScroll:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
	H.Rows, H.Blocks, H.Meta, H.Conns, H.Expanded = {}, {}, {}, {}, {}

	local roots, seen = {}, {}
	local function add(inst)
		if inst and not seen[inst] then seen[inst] = true table.insert(roots, inst) end
	end

	if H.State.Simplified then
		for _, name in ipairs(H.StudioRoots) do
			pcall(function() add(game:GetService(name)) end)
		end
		add(workspace)
	else
		add(workspace)
		pcall(function()
			for _, child in ipairs(game:GetChildren()) do add(child) end
		end)
	end

	table.sort(roots, function(a, b)
		local order = {
			Workspace = 1, Players = 2, Lighting = 3, MaterialService = 4,
			ReplicatedFirst = 5, ReplicatedStorage = 6, ServerScriptService = 7,
			ServerStorage = 8, StarterGui = 9, StarterPack = 10, StarterPlayer = 11, Teams = 12,
		}
		local oa = order[a.Name] or order[a.ClassName] or 50
		local ob = order[b.Name] or order[b.ClassName] or 50
		if oa ~= ob then return oa < ob end
		return a.Name:lower() < b.Name:lower()
	end)

	for _, root in ipairs(roots) do H.Fn.createNode(root, 0, ExplorerScroll) end
	H.State.Built = true
end

H.Fn.scanScripts = function()
	for _, c in ipairs(ScriptsScroll:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	local list = H.Fn.collectGameScripts()
	table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
	for i, s in ipairs(list) do
		local parentName = "?"
		pcall(function() parentName = s.Parent and s.Parent.Name or "nil" end)
		local btn = H.Fn.create("TextButton", {
			Size = UDim2.new(1, -8, 0, 22), BackgroundColor3 = H.Col.button, BorderSizePixel = 0,
			Text = "", AutoButtonColor = false, LayoutOrder = i, Parent = ScriptsScroll,
		}, { H.Fn.corner(2) })
		H.Fn.create("TextLabel", {
			Size = UDim2.new(1, -8, 1, 0), Position = UDim2.new(0, 6, 0, 0), BackgroundTransparency = 1,
			Text = s.ClassName .. "  " .. s.Name .. "  [" .. parentName .. "]",
			TextColor3 = H.Col.script, FontKind = "ui", TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = btn,
		})
		btn.MouseButton1Click:Connect(function()
			H.Fn.select(s)
			local src, method = H.Fn.smartDecompile(s)
			if src then
				H.State.Source = src
				ScriptViewerText.Text = H.Fn.highlight(src)
				ScriptViewerText.TextColor3 = H.Col.text
			else
				ScriptViewerText.Text = "-- cannot decompile (" .. tostring(method) .. ")\n-- Parent: " .. parentName
				ScriptViewerText.TextColor3 = H.Col.dim
			end
		end)
		H.Fn.hover(btn, H.Col.button, H.Col.buttonHi)
	end
	H.Fn.notify("Found " .. #list .. " game scripts", H.Col.green)
	ScriptViewerText.Text = "Found " .. #list .. " game scripts.\nSelect one to decompile."
end

ScanBtn.MouseButton1Click:Connect(H.Fn.scanScripts)

SaveScriptBtn.MouseButton1Click:Connect(function()
	if H.State.Source == "" then H.Fn.notify("No source", H.Col.red) return end
	H.Fn.ensureFolders()
	local name = (H.State.Selected and H.State.Selected.Name or "script"):gsub("[^%w%-_]", "_")
	local path = H.Folders.Scripts .. "/" .. name .. ".lua"
	if typeof(writefile) == "function" then
		pcall(writefile, path, H.State.Source)
		H.Fn.notify("Saved " .. path, H.Col.green)
	else
		H.Fn.notify("writefile unavailable", H.Col.red)
	end
end)

H.Fn.serializeValue = function(v, depth)
	depth = depth or 0
	if depth > 3 then return "..." end
	local t = typeof(v)
	if t == "Instance" then
		local ok, path = pcall(function() return v:GetFullName() end)
		return path or v.Name
	elseif t == "string" then
		return string.format("%q", v:sub(1, 80))
	elseif t == "number" or t == "boolean" then
		return tostring(v)
	elseif t == "table" then
		local parts = {}
		local count = 0
		for k, val in pairs(v) do
			count += 1
			if count > 10 then
				table.insert(parts, "...")
				break
			end
			table.insert(parts, tostring(k) .. "=" .. H.Fn.serializeValue(val, depth + 1))
		end
		return "{" .. table.concat(parts, ", ") .. "}"
	elseif t == "Vector3" or t == "CFrame" or t == "Color3" or t == "UDim2" or t == "EnumItem" then
		return tostring(v)
	else
		return tostring(v)
	end
end

H.Fn.formatArgs = function(args)
	local parts = {}
	for i, a in ipairs(args or {}) do
		parts[i] = H.Fn.serializeValue(a, 0)
	end
	return table.concat(parts, ", ")
end

H.Fn.getCallerInfo = function()
	if typeof(debug) == "table" and typeof(debug.info) == "function" then
		local ok, src, line = pcall(function()
			return debug.info(3, "sl")
		end)
		if ok then
			local name = tostring(src)
			local ok2, script = pcall(function() return getscriptfromthread(debug.info(3, "t")) end)
			if ok2 and script then
				name = script:GetFullName()
			end
			return name, line
		end
	end
	return "?", 0
end

H.Fn.addSpyLog = function(kind, remote, args, caller)
	if not H.State.SpyOn then return end
	H.State.SpyLogs += 1
	H.State.SpyLogSeq += 1
	local seq = H.State.SpyLogSeq
	local argStr = H.Fn.formatArgs(args)
	local name = "?"
	pcall(function() name = remote:GetFullName() end)
	local callerText = caller and (caller .. ":" .. tostring(0)) or "?"
	local blocked = H.State.SpyBlocked[remote]
	local color = kind == "FireServer" and H.Col.yellow or H.Col.text
	if blocked then color = H.Col.red end

	local label = H.Fn.create("TextLabel", {
		Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
		Text = string.format("[%s] %s(%s)\n  Caller: %s%s", kind, name, argStr, callerText, blocked and " [BLOCKED]" or ""),
		TextColor3 = color, FontKind = "code", TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true,
		LayoutOrder = seq, Parent = RemoteScroll,
	})
	H.State.SpyCallbacks[seq] = label
end

H.Fn.ensureSpy = function()
	if H.State.SpyHooked then return true end
	local hooked = false

	if typeof(hookfunction) == "function" and typeof(clonefunction) == "function" then
		local ok, err = pcall(function()
			local tempRemote = Instance.new("RemoteEvent")
			local tempFunc = Instance.new("RemoteFunction")
			if tempRemote.FireServer then
				H.State.OriginalFireServer = hookfunction(tempRemote.FireServer, clonefunction(function(self, ...)
					if H.State.SpyOn then
						local callerName = H.Fn.getCallerInfo()
						task.defer(H.Fn.addSpyLog, "FireServer", self, {...}, callerName)
						if H.State.SpyBlocked[self] then
							return
						end
					end
					return H.State.OriginalFireServer(self, ...)
				end))
			end
			if tempFunc.InvokeServer then
				H.State.OriginalInvokeServer = hookfunction(tempFunc.InvokeServer, clonefunction(function(self, ...)
					if H.State.SpyOn then
						local callerName = H.Fn.getCallerInfo()
						task.defer(H.Fn.addSpyLog, "InvokeServer", self, {...}, callerName)
						if H.State.SpyBlocked[self] then
							return
						end
					end
					return H.State.OriginalInvokeServer(self, ...)
				end))
			end
			tempRemote:Destroy()
			tempFunc:Destroy()
			hooked = true
		end)
		if not ok then
			warn("[hexacompiler] hookfunction failed:", err)
		end
	end

	if not hooked and typeof(getrawmetatable) == "function" and typeof(setreadonly) == "function" then
		local ok, err = pcall(function()
			local mt = getrawmetatable(game)
			if not mt or not mt.__namecall then error("no namecall") end
			local old = mt.__namecall
			H.State.OriginalNamecall = old
			if typeof(setreadonly) == "function" then setreadonly(mt, false) end
			mt.__namecall = newcclosure(function(self, ...)
				local method = getnamecallmethod()
				if H.State.SpyOn and typeof(self) == "Instance" then
					if method == "FireServer" or method == "InvokeServer" then
						local args = { ... }
						local callerName = H.Fn.getCallerInfo()
						task.defer(H.Fn.addSpyLog, method, self, args, callerName)
						if H.State.SpyBlocked[self] then
							return
						end
					end
				end
				return old(self, ...)
			end)
			if typeof(setreadonly) == "function" then setreadonly(mt, true) end
			hooked = true
		end)
		if not ok then
			warn("[hexacompiler] namecall hook failed:", err)
		end
	end

	if hooked then
		H.State.SpyHooked = true
	end
	return hooked
end

H.Fn.toggleSpy = function()
	if H.State.SpyOn then
		H.State.SpyOn = false
		H.Fn.setSwitch(SpyCfgBtn, SpyKnob, false)
		SpyToggleBtn.Text = "Spy OFF"
		SpyToggleBtn.BackgroundColor3 = H.Col.button
		SpyStatus.Text = "Spy disabled"
		SpyStatus.TextColor3 = H.Col.dim
		H.Fn.saveConfig()
		H.Fn.notify("Remote spy OFF", H.Col.dim)
		return
	end
	if H.Fn.ensureSpy() then
		H.State.SpyOn = true
		H.Fn.setSwitch(SpyCfgBtn, SpyKnob, true)
		SpyToggleBtn.Text = "Spy ON"
		SpyToggleBtn.BackgroundColor3 = H.Col.green
		SpyStatus.Text = "Spy active"
		SpyStatus.TextColor3 = H.Col.green
		H.Fn.saveConfig()
		H.Fn.notify("Remote spy ON", H.Col.green)
	else
		H.Fn.notify("Hook failed (executor unsupported)", H.Col.red)
	end
end

SpyToggleBtn.MouseButton1Click:Connect(H.Fn.toggleSpy)

SpyBlockBtn.MouseButton1Click:Connect(function()
	if not H.State.Selected or not H.State.Selected:IsA("RemoteEvent") and not H.State.Selected:IsA("RemoteFunction") then
		H.Fn.notify("Select a RemoteEvent/RemoteFunction first", H.Col.yellow)
		return
	end
	local r = H.State.Selected
	if H.State.SpyBlocked[r] then
		H.State.SpyBlocked[r] = nil
		H.Fn.notify("Unblocked: " .. r.Name, H.Col.green)
	else
		H.State.SpyBlocked[r] = true
		H.Fn.notify("Blocked: " .. r.Name, H.Col.red)
	end
end)

SpyClearBtn.MouseButton1Click:Connect(function()
	for _, c in ipairs(RemoteScroll:GetChildren()) do
		if c:IsA("TextLabel") then c:Destroy() end
	end
	H.State.SpyLogs = 0
	H.State.SpyLogSeq = 0
	H.State.SpyCallbacks = {}
end)

SimpleBtn.MouseButton1Click:Connect(function()
	H.State.Simplified = not H.State.Simplified
	H.Fn.setSwitch(SimpleBtn, SimpleKnob, H.State.Simplified)
	H.Fn.saveConfig()
	H.Fn.buildRoots()
	H.Fn.notify(H.State.Simplified and "Studio services" or "All services", H.Col.accent)
end)

BetaScriptsBtn.MouseButton1Click:Connect(function()
	H.State.BetaScripts = not H.State.BetaScripts
	H.Fn.setSwitch(BetaScriptsBtn, BetaScriptsKnob, H.State.BetaScripts)
	H.Fn.refreshTabs()
	H.Fn.saveConfig()
	H.Fn.notify(H.State.BetaScripts and "Scripts tab enabled" or "Scripts tab disabled", H.Col.accent)
end)

BetaRemotesBtn.MouseButton1Click:Connect(function()
	H.State.BetaRemotes = not H.State.BetaRemotes
	H.Fn.setSwitch(BetaRemotesBtn, BetaRemotesKnob, H.State.BetaRemotes)
	if not H.State.BetaRemotes then
		H.State.SpyOn = false
		H.Fn.setSwitch(SpyCfgBtn, SpyKnob, false)
		SpyStatus.Text = "Spy disabled"
		SpyStatus.TextColor3 = H.Col.dim
	end
	H.Fn.refreshTabs()
	H.Fn.saveConfig()
	H.Fn.notify(H.State.BetaRemotes and "Remotes tab enabled" or "Remotes tab disabled", H.Col.accent)
end)

SpyCfgBtn.MouseButton1Click:Connect(function()
	if not H.State.BetaRemotes then
		H.Fn.notify("Enable Remote spy tab (Beta) first", H.Col.yellow)
		return
	end
	H.Fn.toggleSpy()
end)

CopyPathBtn.MouseButton1Click:Connect(function()
	local path = H.State.Selected and H.State.Selected:GetFullName() or PathBox.Text
	if path == "" then H.Fn.notify("No path", H.Col.red) return end
	if H.Fn.clipboard(path) then H.Fn.notify("Path copied", H.Col.green) else H.Fn.notify("No clipboard", H.Col.red) end
end)

CopySrcBtn.MouseButton1Click:Connect(function()
	if H.State.Source == "" and H.State.Selected then
		local src = H.Fn.smartDecompile(H.State.Selected)
		H.State.Source = src or ""
	end
	if H.State.Source == "" then H.Fn.notify("No source", H.Col.red) return end
	if H.Fn.clipboard(H.State.Source) then H.Fn.notify("Source copied", H.Col.green) else H.Fn.notify("No clipboard", H.Col.red) end
end)

local saveinstance, saveLoaded
H.Fn.loadSave = function()
	if saveLoaded then return true end
	local urls = {
		"https://codeberg.org/phoriah/UniversalSynSaveInstance/raw/branch/main/saveinstance.luau",
		"https://raw.githubusercontent.com/rbxlx/UniversalSynSaveInstance/main/saveinstance.luau",
	}
	for _, url in ipairs(urls) do
		local ok, res = pcall(function()
			return loadstring(game:HttpGet(url, true))()
		end)
		if ok and type(res) == "function" then
			saveinstance = res
			saveLoaded = true
			return true
		end
	end
	return false
end

H.Fn.doSave = function(obj, isPlace)
	StatusLabel.Text = "Saving..."
	StatusLabel.TextColor3 = H.Col.yellow
	if not H.Fn.loadSave() then
		StatusLabel.Text = "SaveInstance failed"
		StatusLabel.TextColor3 = H.Col.red
		return
	end
	H.Fn.ensureFolders()
	local folder = isPlace and H.Folders.Places or H.Folders.Objects
	local fileName = isPlace and ("Place_" .. tostring(game.PlaceId)) or ((obj and obj.Name or "Object"):gsub("[^%w%-_]", "_"))
	local path = folder .. "/" .. fileName
	local ok, err = pcall(function()
		if isPlace then
			saveinstance({ FilePath = path, noscripts = true, Decompile = false, ShowStatus = false })
		else
			saveinstance({ Object = obj, IsModel = true, FilePath = path, noscripts = true, Decompile = false, ShowStatus = false })
		end
	end)
	if ok then
		StatusLabel.Text = "Saved: " .. fileName
		StatusLabel.TextColor3 = H.Col.green
		H.Fn.notify("Saved " .. path, H.Col.green)
	else
		StatusLabel.Text = "Error"
		StatusLabel.TextColor3 = H.Col.red
		warn("[hexacompiler]", err)
	end
end

SaveObjBtn.MouseButton1Click:Connect(function()
	if not H.State.Selected then H.Fn.notify("No selection", H.Col.red) return end
	task.spawn(H.Fn.doSave, H.State.Selected, false)
end)

SaveFullBtn.MouseButton1Click:Connect(function()
	task.spawn(H.Fn.doSave, nil, true)
end)

do
	local drag, start, pos
	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			drag, start, pos = true, input.Position, Main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then drag = false end
			end)
		end
	end)
	H.Fn.bind(UserInputService.InputChanged, function(input)
		if drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - start
			Main.Position = UDim2.new(pos.X.Scale, pos.X.Offset + d.X, pos.Y.Scale, pos.Y.Offset + d.Y)
		end
	end)
end

local UI = {}

function UI.Toggle()
	H.State.Open = not H.State.Open
	Main.Visible = H.State.Open
	if H.State.Open and not H.State.Built then
		H.Fn.buildRoots()
	end
	if not H.State.Open then
		H.Fn.notify("Hidden", H.Col.dim)
	end
end

function UI.Destroy()
	H.State.SpyOn = false
	for _, c in ipairs(H.Global) do c:Disconnect() end
	for inst in pairs(H.Conns) do H.Fn.disconnect(inst) end
	ScreenGui:Destroy()
	env.__Hexacompiler = nil
end

H.Fn.bind(UserInputService.InputBegan, function(input, gpe)
	if not gpe and input.KeyCode == H.ToggleKey then UI.Toggle() end
end)

if H.State.SpyOn then
	task.defer(function()
		if H.Fn.ensureSpy() then
			SpyToggleBtn.Text = "Spy ON"
			SpyToggleBtn.BackgroundColor3 = H.Col.green
			SpyStatus.Text = "Spy active"
			SpyStatus.TextColor3 = H.Col.green
		end
	end)
end

env.__Hexacompiler = UI
local okInit, errInit = pcall(function()
	H.Fn.switchTab("Explorer")
	UI.Toggle()
end)
if okInit then
	print("[hexacompiler] ready")
	H.Fn.notify("Hexacompiler ready", H.Col.green)
else
	warn("[hexacompiler] init error:", errInit)
	print("[hexacompiler] init error:", errInit)
end
