local function ResolveRobloxRuntime()
	local donorEnv = nil
	local foundGame = nil

	local function ProbeEnv(tbl)
		if type(tbl) ~= "table" then
			return nil
		end
		local okG, g = pcall(function()
			return rawget(tbl, "game") or rawget(tbl, "Game") or tbl.game or tbl.Game
		end)
		if okG and g ~= nil then
			return g, tbl
		end
		local okW, w = pcall(function()
			return rawget(tbl, "workspace") or rawget(tbl, "Workspace") or tbl.workspace or tbl.Workspace
		end)
		if okW and w ~= nil then
			local okP, p = pcall(function()
				return w.Parent
			end)
			if okP and p ~= nil then
				return p, tbl
			end
		end
		local okS, sc = pcall(function()
			return rawget(tbl, "script") or tbl.script
		end)
		if okS and sc ~= nil then
			local okA, dm = pcall(function()
				return sc:FindFirstAncestorOfClass("DataModel")
			end)
			if okA and dm ~= nil then
				return dm, tbl
			end
		end
		return nil
	end

	if type(getfenv) == "function" then
		local okCur, curEnv = pcall(getfenv, 0)
		if okCur and type(curEnv) == "table" then
			foundGame, donorEnv = ProbeEnv(curEnv)
		end
	end
	if not foundGame and type(game) ~= "nil" then
		foundGame = game
	end
	if not foundGame and type(Game) ~= "nil" then
		foundGame = Game
	end
	if not foundGame and type(workspace) ~= "nil" then
		local okP, p = pcall(function()
			return workspace.Parent
		end)
		if okP and p ~= nil then
			foundGame = p
		end
	end
	if not foundGame and type(script) ~= "nil" then
		local okA, dm = pcall(function()
			return script:FindFirstAncestorOfClass("DataModel")
		end)
		if okA and dm ~= nil then
			foundGame = dm
		end
	end
	if not foundGame and type(getgenv) == "function" then
		local ok, ge = pcall(getgenv)
		if ok then
			foundGame, donorEnv = ProbeEnv(ge)
		end
	end
	if not foundGame and type(getrenv) == "function" then
		local ok, re = pcall(getrenv)
		if ok then
			foundGame, donorEnv = ProbeEnv(re)
		end
	end
	if not foundGame and type(_G) == "table" then
		foundGame, donorEnv = ProbeEnv(_G)
	end
	if not foundGame and type(shared) == "table" then
		foundGame, donorEnv = ProbeEnv(shared)
	end
	if not foundGame and type(getfenv) == "function" then
		for lvl = 1, 32 do
			local ok, fEnv = pcall(getfenv, lvl)
			if ok and type(fEnv) == "table" then
				local g, d = ProbeEnv(fEnv)
				if g ~= nil then
					foundGame, donorEnv = g, d
					break
				end
			end
		end
	end
	if not foundGame and type(debug) == "table" and type(debug.info) == "function" and type(getfenv) == "function" then
		for lvl = 1, 32 do
			local okF, fn = pcall(debug.info, lvl, "f")
			if okF and type(fn) == "function" then
				local okE, fEnv = pcall(getfenv, fn)
				if okE and type(fEnv) == "table" then
					local g, d = ProbeEnv(fEnv)
					if g ~= nil then
						foundGame, donorEnv = g, d
						break
					end
				end
			end
		end
	end

	if not donorEnv then
		if type(getrenv) == "function" then
			local ok, re = pcall(getrenv)
			if ok and type(re) == "table" then
				donorEnv = re
			end
		end
		if not donorEnv and type(getgenv) == "function" then
			local ok, ge = pcall(getgenv)
			if ok and type(ge) == "table" then
				donorEnv = ge
			end
		end
	end

	return foundGame, donorEnv or {}
end

local game, _donorEnv = ResolveRobloxRuntime()
local function _FromEnv(cur, key)
	if cur ~= nil then
		return cur
	end
	local ok, val = pcall(function()
		return _donorEnv[key]
	end)
	if ok then
		return val
	end
	return nil
end

local Instance = _FromEnv(Instance, "Instance")
local Color3 = _FromEnv(Color3, "Color3")
local UDim2 = _FromEnv(UDim2, "UDim2")
local UDim = _FromEnv(UDim, "UDim")
local Vector2 = _FromEnv(Vector2, "Vector2")
local Enum = _FromEnv(Enum, "Enum")
local TweenInfo = _FromEnv(TweenInfo, "TweenInfo")
local NumberSequence = _FromEnv(NumberSequence, "NumberSequence")
local NumberSequenceKeypoint = _FromEnv(NumberSequenceKeypoint, "NumberSequenceKeypoint")
local ColorSequence = _FromEnv(ColorSequence, "ColorSequence")
local ColorSequenceKeypoint = _FromEnv(ColorSequenceKeypoint, "ColorSequenceKeypoint")
local Rect = _FromEnv(Rect, "Rect")
local Font = _FromEnv(Font, "Font")
local task = _FromEnv(task, "task")
local typeof = _FromEnv(typeof, "typeof") or type
local getgenv = _FromEnv(getgenv, "getgenv")
local gethui = _FromEnv(gethui, "gethui")
local function GetExecEnv()
	local cur = nil
	if type(getfenv) == "function" then
		local ok, e = pcall(getfenv, 0)
		if ok and type(e) == "table" then
			cur = e
		end
	end
	if cur and (cur.gethui ~= nil or cur.writefile ~= nil or cur.setclipboard ~= nil) then
		return cur
	end
	if type(getgenv) == "function" then
		local ok, ge = pcall(getgenv)
		if ok and type(ge) == "table" then
			return ge
		end
	end
	return _donorEnv or cur or {}
end

local function SafeGetService(serviceName)
	if game == nil then
		return nil
	end
	local ok, svc = pcall(function()
		return game:GetService(serviceName)
	end)
	if ok and svc ~= nil then
		return svc
	end
	local okFind, found = pcall(function()
		return game:FindService(serviceName) or game:FindFirstChild(serviceName)
	end)
	if okFind and found ~= nil then
		return found
	end
	return nil
end

local ContentProvider = SafeGetService("ContentProvider")
local HttpService = SafeGetService("HttpService")
local MarketplaceService = SafeGetService("MarketplaceService")
local Players = SafeGetService("Players")
local RbxAnalyticsService = SafeGetService("RbxAnalyticsService")
local RunService = SafeGetService("RunService")
local Stats = SafeGetService("Stats")
local TeleportService = SafeGetService("TeleportService")
local TextService = SafeGetService("TextService")
local TweenService = SafeGetService("TweenService")
local UserInputService = SafeGetService("UserInputService")

--// fusion: no spinning and no WaitForChild here, a yield before the window
--// exists is what makes executors strip our capabilities
local LocalPlayer = Players and Players.LocalPlayer or nil
local PlayerGui = nil
if LocalPlayer then
	PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
end

local function GetPlayerDisplayName()
	return LocalPlayer and LocalPlayer.DisplayName or "Player"
end

local function GetPlayerName()
	return LocalPlayer and LocalPlayer.Name or "player"
end

local function GetPlayerUserId()
	return LocalPlayer and LocalPlayer.UserId or 0
end

local IsTouchDevice = UserInputService ~= nil and UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local ThemePresets = {
	["Fusion Nebula"] = {
		WindowBg = Color3.fromRGB(8, 7, 14),
		WindowGradA = Color3.fromRGB(22, 15, 42),
		WindowGradB = Color3.fromRGB(5, 5, 10),
		SidebarBg = Color3.fromRGB(6, 5, 12),
		CardBg = Color3.fromRGB(15, 13, 27),
		ElementBg = Color3.fromRGB(24, 20, 42),
		ElementHover = Color3.fromRGB(41, 33, 68),
		Border = Color3.fromRGB(56, 40, 102),
		BorderLight = Color3.fromRGB(139, 92, 246),
		Accent = Color3.fromRGB(139, 92, 246),
		AccentSecondary = Color3.fromRGB(34, 211, 238),
		AccentText = Color3.fromRGB(247, 245, 255),
	},
	["Fusion Ember"] = {
		WindowBg = Color3.fromRGB(12, 8, 6),
		WindowGradA = Color3.fromRGB(34, 17, 9),
		WindowGradB = Color3.fromRGB(7, 5, 4),
		SidebarBg = Color3.fromRGB(9, 6, 5),
		CardBg = Color3.fromRGB(23, 15, 11),
		ElementBg = Color3.fromRGB(35, 23, 17),
		ElementHover = Color3.fromRGB(58, 36, 24),
		Border = Color3.fromRGB(96, 52, 26),
		BorderLight = Color3.fromRGB(245, 158, 66),
		Accent = Color3.fromRGB(245, 158, 66),
		AccentSecondary = Color3.fromRGB(239, 68, 68),
		AccentText = Color3.fromRGB(255, 248, 240),
	},
	["Fusion Mint"] = {
		WindowBg = Color3.fromRGB(6, 12, 11),
		WindowGradA = Color3.fromRGB(11, 30, 27),
		WindowGradB = Color3.fromRGB(4, 8, 8),
		SidebarBg = Color3.fromRGB(5, 10, 10),
		CardBg = Color3.fromRGB(12, 24, 22),
		ElementBg = Color3.fromRGB(18, 36, 33),
		ElementHover = Color3.fromRGB(28, 56, 51),
		Border = Color3.fromRGB(28, 84, 76),
		BorderLight = Color3.fromRGB(45, 212, 191),
		Accent = Color3.fromRGB(45, 212, 191),
		AccentSecondary = Color3.fromRGB(163, 230, 53),
		AccentText = Color3.fromRGB(240, 255, 252),
	},
	["Fusion Crimson"] = {
		WindowBg = Color3.fromRGB(6, 6, 9),
		WindowGradA = Color3.fromRGB(14, 7, 11),
		WindowGradB = Color3.fromRGB(4, 4, 6),
		SidebarBg = Color3.fromRGB(4, 4, 7),
		CardBg = Color3.fromRGB(11, 11, 15),
		ElementBg = Color3.fromRGB(18, 17, 22),
		ElementHover = Color3.fromRGB(32, 20, 26),
		Border = Color3.fromRGB(54, 24, 34),
		BorderLight = Color3.fromRGB(178, 42, 66),
		Accent = Color3.fromRGB(255, 59, 82),
		AccentSecondary = Color3.fromRGB(145, 22, 46),
		AccentText = Color3.fromRGB(255, 255, 255),
	},
	["Pure Black"] = {
		WindowBg = Color3.fromRGB(4, 4, 6),
		WindowGradA = Color3.fromRGB(11, 11, 15),
		WindowGradB = Color3.fromRGB(3, 3, 5),
		SidebarBg = Color3.fromRGB(3, 3, 5),
		CardBg = Color3.fromRGB(9, 9, 12),
		ElementBg = Color3.fromRGB(16, 16, 21),
		ElementHover = Color3.fromRGB(26, 26, 34),
		Border = Color3.fromRGB(38, 38, 48),
		BorderLight = Color3.fromRGB(112, 118, 138),
		Accent = Color3.fromRGB(152, 162, 188),
		AccentSecondary = Color3.fromRGB(72, 78, 98),
		AccentText = Color3.fromRGB(12, 12, 16),
	},
	["Dark Glass"] = {
		WindowBg = Color3.fromRGB(6, 6, 9),
		WindowGradA = Color3.fromRGB(14, 14, 20),
		WindowGradB = Color3.fromRGB(5, 5, 8),
		SidebarBg = Color3.fromRGB(4, 4, 7),
		CardBg = Color3.fromRGB(12, 12, 17),
		ElementBg = Color3.fromRGB(20, 20, 27),
		ElementHover = Color3.fromRGB(32, 32, 42),
		Border = Color3.fromRGB(52, 52, 68),
		BorderLight = Color3.fromRGB(132, 138, 164),
		Accent = Color3.fromRGB(165, 174, 198),
		AccentSecondary = Color3.fromRGB(84, 90, 114),
		AccentText = Color3.fromRGB(14, 14, 18),
	},
	["Sakura"] = {
		WindowBg = Color3.fromRGB(8, 5, 8),
		WindowGradA = Color3.fromRGB(18, 8, 16),
		WindowGradB = Color3.fromRGB(5, 4, 6),
		SidebarBg = Color3.fromRGB(5, 3, 6),
		CardBg = Color3.fromRGB(14, 9, 14),
		ElementBg = Color3.fromRGB(23, 15, 23),
		ElementHover = Color3.fromRGB(38, 23, 37),
		Border = Color3.fromRGB(72, 36, 64),
		BorderLight = Color3.fromRGB(185, 86, 142),
		Accent = Color3.fromRGB(255, 118, 180),
		AccentSecondary = Color3.fromRGB(138, 44, 94),
		AccentText = Color3.fromRGB(20, 10, 18),
	},
	["Amethyst"] = {
		WindowBg = Color3.fromRGB(6, 5, 10),
		WindowGradA = Color3.fromRGB(15, 10, 26),
		WindowGradB = Color3.fromRGB(4, 4, 8),
		SidebarBg = Color3.fromRGB(4, 3, 7),
		CardBg = Color3.fromRGB(11, 10, 18),
		ElementBg = Color3.fromRGB(19, 17, 30),
		ElementHover = Color3.fromRGB(31, 27, 48),
		Border = Color3.fromRGB(60, 48, 96),
		BorderLight = Color3.fromRGB(134, 104, 210),
		Accent = Color3.fromRGB(172, 132, 255),
		AccentSecondary = Color3.fromRGB(92, 62, 168),
		AccentText = Color3.fromRGB(16, 12, 26),
	},
	["Midnight"] = {
		WindowBg = Color3.fromRGB(5, 7, 11),
		WindowGradA = Color3.fromRGB(10, 16, 28),
		WindowGradB = Color3.fromRGB(4, 5, 9),
		SidebarBg = Color3.fromRGB(3, 5, 8),
		CardBg = Color3.fromRGB(9, 12, 19),
		ElementBg = Color3.fromRGB(16, 22, 34),
		ElementHover = Color3.fromRGB(25, 34, 52),
		Border = Color3.fromRGB(42, 64, 98),
		BorderLight = Color3.fromRGB(82, 136, 208),
		Accent = Color3.fromRGB(96, 168, 255),
		AccentSecondary = Color3.fromRGB(44, 88, 162),
		AccentText = Color3.fromRGB(10, 16, 28),
	},
	["Emerald"] = {
		WindowBg = Color3.fromRGB(5, 8, 7),
		WindowGradA = Color3.fromRGB(9, 20, 15),
		WindowGradB = Color3.fromRGB(4, 6, 5),
		SidebarBg = Color3.fromRGB(3, 6, 5),
		CardBg = Color3.fromRGB(9, 15, 12),
		ElementBg = Color3.fromRGB(15, 24, 20),
		ElementHover = Color3.fromRGB(23, 38, 31),
		Border = Color3.fromRGB(36, 72, 56),
		BorderLight = Color3.fromRGB(64, 158, 116),
		Accent = Color3.fromRGB(72, 220, 154),
		AccentSecondary = Color3.fromRGB(32, 118, 82),
		AccentText = Color3.fromRGB(10, 22, 16),
	},
}

local StaticColors = {
	TextPrimary = Color3.fromRGB(255, 255, 255),
	TextSecondary = Color3.fromRGB(223, 224, 236),
	TextMuted = Color3.fromRGB(158, 160, 182),
	ToggleOffBg = Color3.fromRGB(46, 45, 62),
	ToggleOffKnob = Color3.fromRGB(226, 227, 238),
	OnlineGreen = Color3.fromRGB(52, 211, 153),
	WarnYellow = Color3.fromRGB(251, 191, 36),
	BadRed = Color3.fromRGB(248, 113, 113),
	DotRed = Color3.fromRGB(255, 68, 88),
	DotYellow = Color3.fromRGB(255, 196, 64),
	DotGreen = Color3.fromRGB(245, 245, 248),
	LogoAccentHex = "#A78BFA",
	HubWhiteHex = "#FFFFFF",
	FusionAccentHex = "#8B5CF6",
	FusionSecondaryHex = "#22D3EE",
	FusionMutedHex = "#7C7A96",
}
--// fusion: the facade palette follows whatever theme the window switches to
local GlobalThemeListeners = {}

local function OnGlobalThemeUpdate(fn)
	table.insert(GlobalThemeListeners, fn)
	return fn
end

local function FireGlobalThemeUpdate(activeTheme)
	for _, fn in ipairs(GlobalThemeListeners) do
		pcall(fn, activeTheme)
	end
end


local Assets = {
	Shadow = "rbxassetid://6014261993",
	Glow = "rbxassetid://8992230677",
	Logo = "rbxassetid://100583583313009",
}

local LucideIcons = {
	["home"] = "rbxassetid://98755624629571",
	["house"] = "rbxassetid://98755624629571",
	["crosshair"] = "rbxassetid://134242818164054",
	["target"] = "rbxassetid://87563802520297",
	["swords"] = "rbxassetid://81872698913435",
	["sword"] = "rbxassetid://124448418211665",
	["eye"] = "rbxassetid://100033680381365",
	["eye-off"] = "rbxassetid://135928786788378",
	["package"] = "rbxassetid://97261141732706",
	["layers"] = "rbxassetid://81973586053257",
	["sparkles"] = "rbxassetid://138635884129147",
	["user"] = "rbxassetid://81589895647169",
	["users"] = "rbxassetid://115398113982385",
	["settings"] = "rbxassetid://80758916183665",
	["settings-2"] = "rbxassetid://135684703553372",
	["sliders-horizontal"] = "rbxassetid://85538382643347",
	["shield"] = "rbxassetid://110987169760162",
	["shield-check"] = "rbxassetid://87354736164608",
	["search"] = "rbxassetid://121018724060431",
	["chevron-down"] = "rbxassetid://134243273101015",
	["chevron-right"] = "rbxassetid://92473583511724",
	["chevron-left"] = "rbxassetid://73780377692148",
	["chevron-up"] = "rbxassetid://122444883127455",
	["rotate-ccw"] = "rbxassetid://110116685948665",
	["refresh-cw"] = "rbxassetid://138133190015277",
	["copy"] = "rbxassetid://78979572434545",
	["fingerprint"] = "rbxassetid://112173305232811",
	["hash"] = "rbxassetid://82890331678520",
	["globe"] = "rbxassetid://114238209622913",
	["server"] = "rbxassetid://92188766517878",
	["clock"] = "rbxassetid://121808839832144",
	["cpu"] = "rbxassetid://77549309870247",
	["activity"] = "rbxassetid://94212016861936",
	["wifi"] = "rbxassetid://104669375183960",
	["palette"] = "rbxassetid://86350350950064",
	["keyboard"] = "rbxassetid://121474456068237",
	["save"] = "rbxassetid://126116963775616",
	["folder"] = "rbxassetid://80846616596607",
	["folder-open"] = "rbxassetid://76018996254888",
	["trash-2"] = "rbxassetid://109843431391323",
	["download"] = "rbxassetid://134814648082393",
	["upload"] = "rbxassetid://138212042425501",
	["check"] = "rbxassetid://93898873302694",
	["x"] = "rbxassetid://110786993356448",
	["minus"] = "rbxassetid://118026365011536",
	["maximize-2"] = "rbxassetid://73085922906397",
	["power"] = "rbxassetid://96479131758775",
	["bell"] = "rbxassetid://97392696311902",
	["info"] = "rbxassetid://124560466474914",
	["menu"] = "rbxassetid://77021539815611",
	["move"] = "rbxassetid://116138709011735",
	["list"] = "rbxassetid://113179976918783",
	["flame"] = "rbxassetid://98218034436456",
	["star"] = "rbxassetid://136141469398409",
	["crown"] = "rbxassetid://127843403295538",
	["zap"] = "rbxassetid://130551565616516",
	["gamepad-2"] = "rbxassetid://92483947987410",
	["compass"] = "rbxassetid://115123411028382",
	["terminal"] = "rbxassetid://106783148545356",
	["lock"] = "rbxassetid://134724289526879",
	["link"] = "rbxassetid://131607023382430",
	["arrow-up-right"] = "rbxassetid://129280608535523",
	["gameplay"] = "rbxassetid://134242818164054",
	["aim"] = "rbxassetid://134242818164054",
	["combat"] = "rbxassetid://81872698913435",
	["visuals"] = "rbxassetid://100033680381365",
	["inventory"] = "rbxassetid://97261141732706",
	["player"] = "rbxassetid://81589895647169",
	["sliders"] = "rbxassetid://85538382643347",
	["rejoin"] = "rbxassetid://110116685948665",
	["refresh"] = "rbxassetid://138133190015277",
	["hwid"] = "rbxassetid://112173305232811",
	["key"] = "rbxassetid://96510194465420",
	["dot"] = "rbxassetid://82947033619201",
}

local externalLucideCache = nil
local function ResolveIconAsset(iconName)
	if type(iconName) ~= "string" or iconName == "" then
		return nil
	end
	if string.find(iconName, "rbxassetid://", 1, true)
		or string.find(iconName, "rbxthumb://", 1, true)
		or string.find(iconName, "rbxasset://", 1, true) then
		return iconName
	end
	local clean = string.lower((string.gsub(iconName, "^lucide:", "")))
	if LucideIcons[clean] then
		return LucideIcons[clean]
	end
	if externalLucideCache == nil then
		--// fusion: the bundled glyph table is enough, nothing is fetched at runtime
		externalLucideCache = false
	end
	if type(externalLucideCache) == "table" then
		local entry = externalLucideCache[clean] or (externalLucideCache.Icons and externalLucideCache.Icons[clean])
		if type(entry) == "string" then
			return entry
		end
	end
	return nil
end

local function MakeTricolorSequence(c1, c2)
	local mid = c1:Lerp(c2, 0.42)
	local peak = c1:Lerp(c2, 0.94)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, c1),
		ColorSequenceKeypoint.new(0.26, c1),
		ColorSequenceKeypoint.new(0.41, mid),
		ColorSequenceKeypoint.new(0.50, peak),
		ColorSequenceKeypoint.new(0.59, mid),
		ColorSequenceKeypoint.new(0.74, c1),
		ColorSequenceKeypoint.new(1, c1),
	})
end

local Easing = {
	Snap = TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Fast = TweenInfo.new(0.18, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
	Smooth = TweenInfo.new(0.28, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
	Glide = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	DragFollow = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Pop = TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	Spring = TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	Ripple = TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}

local UILibrary = {}
UILibrary.__index = UILibrary
UILibrary.ThemePresets = ThemePresets

local FontFaces = nil
pcall(function()
	local baseCodeFont = Font.fromEnum(Enum.Font.Code)
	FontFaces = {
		[Enum.Font.Gotham] = baseCodeFont,
		[Enum.Font.GothamMedium] = Font.new(baseCodeFont.Family, Enum.FontWeight.Medium),
		[Enum.Font.GothamBold] = Font.new(baseCodeFont.Family, Enum.FontWeight.Bold),
	}
end)

local function Create(className, props, children)
	local inst = Instance.new(className)
	for k, v in pairs(props) do
		if k == "Font" then
			if FontFaces and FontFaces[v] then
				inst.FontFace = FontFaces[v]
			else
				inst.Font = Enum.Font.Code
			end
		else
			inst[k] = v
		end
	end
	if children then
		for _, child in ipairs(children) do
			child.Parent = inst
		end
	end
	return inst
end

local ActiveTweens = setmetatable({}, { __mode = "k" })

local function Tween(obj, info, props)
	local prev = ActiveTweens[obj]
	if prev then
		prev:Cancel()
	end
	local t = TweenService:Create(obj, info, props)
	ActiveTweens[obj] = t
	t.Completed:Once(function()
		if ActiveTweens[obj] == t then
			ActiveTweens[obj] = nil
		end
	end)
	t:Play()
	return t
end

local function PlayTween(obj, info, props)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

local function IsPointerDown(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function IsPointerMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
end

local RipplePool = {}
local function AcquireRipple()
	local r = table.remove(RipplePool)
	if r then
		return r
	end
	return Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BorderSizePixel = 0,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
end

local function PlayRipple(button, inputPos, color)
	local relX = inputPos.X - button.AbsolutePosition.X
	local relY = inputPos.Y - button.AbsolutePosition.Y
	local maxSize = math.max(button.AbsoluteSize.X, button.AbsoluteSize.Y) * 2.2

	local ripple = AcquireRipple()
	ripple.Position = UDim2.fromOffset(relX, relY)
	ripple.Size = UDim2.fromOffset(0, 0)
	ripple.BackgroundColor3 = color or Color3.new(1, 1, 1)
	ripple.BackgroundTransparency = 0.78
	ripple.ZIndex = button.ZIndex + 5
	ripple.Visible = true
	ripple.Parent = button

	local t = Tween(ripple, Easing.Ripple, {
		Size = UDim2.fromOffset(maxSize, maxSize),
		BackgroundTransparency = 1,
	})
	t.Completed:Once(function()
		ripple.Visible = false
		ripple.Parent = nil
		if #RipplePool < 8 then
			table.insert(RipplePool, ripple)
		else
			ripple:Destroy()
		end
	end)
end

local function CopyToClipboard(text)
	local env = GetExecEnv()
	local fn = env.setclipboard or env.toclipboard
	if type(fn) == "function" then
		local ok = pcall(fn, text)
		if ok then
			return true
		end
	end
	return false
end

local function FormatDuration(sec)
	sec = math.max(0, math.floor(sec))
	if sec < 60 then
		return tostring(sec) .. "s"
	elseif sec < 3600 then
		return string.format("%dm %ds", math.floor(sec / 60), sec % 60)
	else
		return string.format("%dh %dm", math.floor(sec / 3600), math.floor((sec % 3600) / 60))
	end
end

local function FormatHubRichTitle(title)
	local head, tail = string.match(tostring(title or ""), "^(.-)//(.+)$")
	if head and tail then
		return string.format(
			'<font color="%s">%s</font> <font color="%s">//</font> <font color="%s">%s</font>',
			StaticColors.FusionAccentHex,
			head:match("^%s*(.-)%s*$"),
			StaticColors.FusionMutedHex,
			StaticColors.FusionSecondaryHex,
			tail:match("^%s*(.-)%s*$")
		)
	end
	return title
end

local function CreateVectorIcon(parent, iconName, initialColor)
	local name = string.lower(iconName or "dot")
	local root = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.new(0, 20, 0.5, 0),
		BackgroundTransparency = 1,
		Parent = parent,
	})
	local scale = Create("UIScale", { Scale = 1, Parent = root })

	local fills = {}
	local strokes = {}
	local imageIcon = nil

	local function AddLine(x, y, w, h, rot, rounded)
		local f = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(w, h),
			Rotation = rot or 0,
			BackgroundColor3 = initialColor,
			BorderSizePixel = 0,
			Parent = root,
		})
		if rounded ~= false then
			Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
		end
		table.insert(fills, f)
		return f
	end

	local function AddOutline(x, y, w, h, corner, thickness)
		local f = Create("Frame", {
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(w, h),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Parent = root,
		}, {
			Create("UICorner", { CornerRadius = corner }),
		})
		local s = Create("UIStroke", {
			Color = initialColor,
			Thickness = thickness or 1.5,
			Parent = f,
		})
		table.insert(strokes, s)
		return f
	end

	local resolvedAsset = ResolveIconAsset(iconName)
	if resolvedAsset then
		imageIcon = Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			Image = resolvedAsset,
			ImageColor3 = initialColor,
			Parent = root,
		})
	elseif name == "discord" then
		imageIcon = Create("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			Image = "rbxassetid://86699749765447",
			ImageRectOffset = Vector2.new(256, 0),
			ImageRectSize = Vector2.new(128, 128),
			ImageColor3 = initialColor,
			Parent = root,
		})
	elseif name == "home" or name == "house" then
		AddLine(5.2, 5, 8, 1.6, -40)
		AddLine(10.8, 5, 8, 1.6, 40)
		AddOutline(3.5, 7, 9, 7, UDim.new(0, 1), 1.4)
		AddOutline(6.5, 10, 3, 4, UDim.new(0, 1), 1.2)
	elseif name == "crosshair" or name == "gameplay" or name == "aim" then
		AddOutline(2, 2, 12, 12, UDim.new(1, 0), 1.5)
		AddLine(8, 2, 1.5, 3, 0)
		AddLine(8, 14, 1.5, 3, 0)
		AddLine(2, 8, 3, 1.5, 0)
		AddLine(14, 8, 3, 1.5, 0)
		AddLine(8, 8, 2.5, 2.5, 0)
	elseif name == "eye" or name == "visuals" then
		AddOutline(1, 4, 14, 8, UDim.new(1, 0), 1.5)
		AddOutline(6, 6, 4, 4, UDim.new(1, 0), 1.5)
	elseif name == "message-square" or name == "chat" then
		AddOutline(2, 2.5, 12, 9.5, UDim.new(0, 3), 1.4)
		AddLine(5, 13, 4, 1.5, -35)
		AddLine(8, 6, 6, 1.3, 0)
		AddLine(7.2, 8.8, 4.4, 1.3, 0)
	elseif name == "send" then
		AddLine(8, 5.5, 9.5, 1.5, 25)
		AddLine(8, 10.5, 9.5, 1.5, -25)
		AddLine(5.5, 8, 5, 1.4, 0)
	elseif name == "pin" then
		AddLine(8, 5, 6, 1.5, 0)
		AddLine(8, 7.5, 1.8, 5, 0)
		AddLine(8, 10, 8, 1.5, 0)
		AddLine(8, 13, 1.5, 4, 0)
	elseif name == "image" then
		AddOutline(2, 3, 12, 10, UDim.new(0, 2), 1.4)
		AddLine(5.5, 6, 2, 2, 0)
		AddLine(7, 10.5, 5, 1.4, -35)
		AddLine(10.5, 9.5, 4.5, 1.4, 35)
	elseif name == "plus" then
		AddLine(8, 8, 9, 1.6, 0)
		AddLine(8, 8, 1.6, 9, 0)
	elseif name == "smile" or name == "smile-plus" then
		AddOutline(2, 2, 12, 12, UDim.new(1, 0), 1.4)
		AddLine(6, 6.5, 1.6, 1.6, 0)
		AddLine(10, 6.5, 1.6, 1.6, 0)
		AddLine(8, 10.5, 5, 1.3, 0)
	elseif name == "settings" or name == "sliders" then
		AddLine(8, 3, 12, 1.5, 0)
		AddLine(5, 3, 3.5, 3.5, 0)
		AddLine(8, 8, 12, 1.5, 0)
		AddLine(11, 8, 3.5, 3.5, 0)
		AddLine(8, 13, 12, 1.5, 0)
		AddLine(6.5, 13, 3.5, 3.5, 0)
	else
		AddOutline(4, 4, 8, 8, UDim.new(1, 0), 1.5)
	end

	local function SetColor(color, animated)
		if animated then
			for _, f in ipairs(fills) do
				Tween(f, Easing.Fast, { BackgroundColor3 = color })
			end
			for _, s in ipairs(strokes) do
				Tween(s, Easing.Fast, { Color = color })
			end
			if imageIcon then
				Tween(imageIcon, Easing.Fast, { ImageColor3 = color })
			end
		else
			for _, f in ipairs(fills) do
				f.BackgroundColor3 = color
			end
			for _, s in ipairs(strokes) do
				s.Color = color
			end
			if imageIcon then
				imageIcon.ImageColor3 = color
			end
		end
	end

	local function SetZIndex(z)
		root.ZIndex = z
		for _, f in ipairs(fills) do
			f.ZIndex = z
		end
		if imageIcon then
			imageIcon.ZIndex = z
		end
	end

	return {
		Root = root,
		Scale = scale,
		SetColor = SetColor,
		SetZIndex = SetZIndex,
		Image = imageIcon,
	}
end

local function CreateChevronIcon(parent, color)
	local holder = Create("ImageLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.new(1, -10, 0.5, 0),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		Image = LucideIcons["chevron-right"],
		ImageColor3 = color,
		Parent = parent,
	})
	return holder, holder, holder
end

local function CreateListIcon(parent)
	local box = Create("Frame", {
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = Color3.fromRGB(70, 34, 46),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -7, 0.5, 0),
		Parent = parent,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
	})
	Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(13, 13),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		Image = LucideIcons["chevron-right"],
		ImageColor3 = StaticColors.TextSecondary,
		Parent = box,
	})
	return box
end

local function RandomNodeName()
	if HttpService then
		local ok, raw = pcall(function()
			return HttpService:GenerateGUID(false)
		end)
		if ok and type(raw) == "string" then
			return string.gsub(raw, "-", "")
		end
	end
	return tostring(math.random(100000, 999999)) .. tostring(math.floor((os.clock() or 0) * 100000))
end

local function ShortKeyName(key)
	if typeof(key) ~= "EnumItem" then
		return "None"
	end
	local map = {
		RightShift = "RShift",
		LeftShift = "LShift",
		RightControl = "RCtrl",
		LeftControl = "LCtrl",
		RightAlt = "RAlt",
		LeftAlt = "LAlt",
		Backspace = "Bksp",
		Return = "Enter",
		CapsLock = "Caps",
	}
	return map[key.Name] or key.Name
end

local function IsInsideGuiObject(obj, pos)
	local p = obj.AbsolutePosition
	local s = obj.AbsoluteSize
	return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
end

local function SerializeValue(v)
	if typeof(v) == "Color3" then
		return { __type = "Color3", r = v.R, g = v.G, b = v.B }
	elseif typeof(v) == "EnumItem" then
		return { __type = "KeyCode", name = v.Name }
	end
	return v
end

local function DeserializeValue(v)
	if type(v) == "table" then
		if v.__type == "Color3" then
			return Color3.new(v.r or 1, v.g or 1, v.b or 1)
		elseif v.__type == "KeyCode" then
			local ok, keyItem = pcall(function()
				return Enum.KeyCode[v.name]
			end)
			if ok and keyItem then
				return keyItem
			end
			return Enum.KeyCode.RightShift
		end
	end
	return v
end

local function ResolveLogoImage(customLogo)
	if type(customLogo) == "string" and customLogo ~= "" then
		return customLogo
	end
	local env = GetExecEnv()
	local isfileFn = env.isfile
	local getCustomAssetFn = env.getcustomasset or env.getsynasset
	if type(isfileFn) == "function" and type(getCustomAssetFn) == "function" then
		for _, candidate in ipairs({ "MontereyFusion/logo.png", "MontereyFusion/logo.jpg", "MontereyFusion/logo.jpeg" }) do
			local okExists, exists = pcall(isfileFn, candidate)
			if okExists and exists then
				local okAsset, assetUrl = pcall(getCustomAssetFn, candidate)
				if okAsset and type(assetUrl) == "string" and assetUrl ~= "" then
					return assetUrl
				end
			end
		end
	end
	return Assets.Logo
end

local function AttachLogoVisual(parent, logoImage, fallbackText, cornerRadius, insetPx, fontSize, zIndex, richRed)
	local z = zIndex or 2
	local fallback = Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		RichText = richRed == true,
		Text = richRed and string.format('<font color="%s">%s</font>', StaticColors.LogoAccentHex, fallbackText or "N") or (fallbackText or "N"),
		Font = Enum.Font.GothamBold,
		TextSize = fontSize or 16,
		TextColor3 = StaticColors.TextPrimary,
		ZIndex = z,
		Parent = parent,
	})
	if type(logoImage) ~= "string" or logoImage == "" then
		return
	end
	local pad = insetPx or 0
	local img = Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = pad > 0 and UDim2.new(1, -pad, 1, -pad) or UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = logoImage,
		ScaleType = Enum.ScaleType.Crop,
		ImageTransparency = 0,
		ZIndex = z + 1,
		Parent = parent,
	}, {
		Create("UICorner", { CornerRadius = cornerRadius or UDim.new(0, 8) }),
	})
	local function SyncLoaded()
		if img.Parent and img.IsLoaded then
			fallback.Visible = false
		end
	end
	img:GetPropertyChangedSignal("IsLoaded"):Connect(SyncLoaded)
	task.spawn(function()
		if ContentProvider then
			pcall(function()
				ContentProvider:PreloadAsync({ img })
			end)
		end
		SyncLoaded()
	end)
end

local function PlayIntroSplash(ctx)
	local LoaderHost = Create("CanvasGroup", {
		Name = RandomNodeName(),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(304, 102),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 90,
		Parent = ctx.ScreenGui,
	})
	local LoaderScale = Create("UIScale", { Scale = 0.90, Parent = LoaderHost })

	local LoaderCard = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = ctx.Theme.WindowBg,
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
		ZIndex = 91,
		Parent = LoaderHost,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, 12) }),
	})
	Create("UIGradient", {
		Color = ColorSequence.new(ctx.Theme.WindowGradA, ctx.Theme.WindowGradB),
		Rotation = 135,
		Parent = LoaderCard,
	})
	Create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 36, 1, 36),
		BackgroundTransparency = 1,
		Image = Assets.Shadow,
		ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 0.40,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		ZIndex = 89,
		Parent = LoaderHost,
	})
	Create("UIStroke", {
		Color = ctx.Theme.Border,
		Thickness = 1,
		Transparency = 0.25,
		Parent = LoaderCard,
	})

	local LoaderBadge = Create("Frame", {
		Position = UDim2.fromOffset(16, 16),
		Size = UDim2.fromOffset(36, 36),
		BackgroundColor3 = ctx.Theme.ElementBg,
		BorderSizePixel = 0,
		ZIndex = 92,
		Parent = LoaderCard,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, 9) }),
	})
	AttachLogoVisual(LoaderBadge, ResolveLogoImage(ctx.LogoImage), ctx.LogoText, UDim.new(0, 8), 2, 16, 93, false)

	Create("TextLabel", {
		Position = UDim2.fromOffset(62, 17),
		Size = UDim2.new(1, -78, 0, 20),
		BackgroundTransparency = 1,
		RichText = true,
		Text = ctx.RichTitle,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = StaticColors.TextPrimary,
		ZIndex = 92,
		Parent = LoaderCard,
	})

	local LoaderStatus = Create("TextLabel", {
		Position = UDim2.fromOffset(62, 37),
		Size = UDim2.new(1, -78, 0, 14),
		BackgroundTransparency = 1,
		Text = tostring(ctx.Subtitle or "Loading..."),
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = StaticColors.TextMuted,
		ZIndex = 92,
		Parent = LoaderCard,
	})

	local LoaderTrack = Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 16, 1, -16),
		Size = UDim2.new(1, -32, 0, 4),
		BackgroundColor3 = ctx.Theme.ElementBg,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 92,
		Parent = LoaderCard,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
	local LoaderFill = Create("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 93,
		Parent = LoaderTrack,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
	Create("UIGradient", {
		Color = ColorSequence.new(ctx.Theme.Accent, ctx.Theme.Accent:Lerp(Color3.new(1, 1, 1), 0.14)),
		Parent = LoaderFill,
	})

	Tween(LoaderScale, Easing.Pop, { Scale = 1 })
	Tween(LoaderHost, Easing.Smooth, { GroupTransparency = 0 })

	task.spawn(function()
		local fillTween = Tween(LoaderFill, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(1, 0, 1, 0),
		})
		fillTween.Completed:Wait()
		if not ctx.IsAlive() then
			return
		end
		task.wait(0.12)
		if not ctx.IsAlive() then
			return
		end
		Tween(LoaderScale, Easing.Fast, { Scale = 0.94 })
		local outTween = Tween(LoaderHost, Easing.Fast, { GroupTransparency = 1 })
		outTween.Completed:Wait()
		if LoaderHost.Parent then
			LoaderHost:Destroy()
		end
		if ctx.IsAlive() and ctx.OnFinished then
			ctx.OnFinished()
		end
	end)
end

local function BuildWindowRays(windowBgLayer, activeTheme, rayEntries, mainStrokeGrad, onThemeUpdate)
	local windowBgGradient = Create("UIGradient", {
		Color = MakeTricolorSequence(activeTheme.WindowGradA, activeTheme.WindowGradB),
		Rotation = 135,
		Parent = windowBgLayer,
	})
	local windowRaysLayer = Create("Frame", {
		Name = "WindowRaysLayer",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = windowBgLayer,
	})
	local glowSpecs = {
		{ x = 0.12, y = 0.08, w = 520, h = 420, alpha = 0.85, speed = 0.7, phase = 0, primary = true },
		{ x = 0.88, y = 0.92, w = 480, h = 380, alpha = 0.87, speed = 0.55, phase = 2.1, primary = false },
	}
	for _, gs in ipairs(glowSpecs) do
		local gl = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(gs.x, gs.y),
			Size = UDim2.fromOffset(gs.w, gs.h),
			BackgroundTransparency = 1,
			Image = Assets.Glow,
			ImageColor3 = gs.primary and activeTheme.Accent or activeTheme.AccentSecondary,
			ImageTransparency = gs.alpha,
			ZIndex = 0,
			Parent = windowRaysLayer,
		})
		table.insert(rayEntries, {
			Obj = gl,
			IsGlow = true,
			Primary = gs.primary,
			BaseAlpha = gs.alpha,
			Speed = gs.speed,
			Phase = gs.phase,
		})
	end
	local raySpecs = {
		{ x = 0.18, w = 136, rot = -27, alpha = 0.82, speed = 0.42, amp = 0.13, phase = 0.0, primary = true },
		{ x = 0.42, w = 58, rot = -27, alpha = 0.78, speed = -0.52, amp = 0.16, phase = 1.4, primary = false },
		{ x = 0.58, w = 24, rot = -27, alpha = 0.74, speed = 0.68, amp = 0.15, phase = 2.6, primary = true },
		{ x = 0.74, w = 96, rot = -27, alpha = 0.84, speed = -0.34, amp = 0.14, phase = 3.8, primary = false },
		{ x = 0.90, w = 158, rot = -27, alpha = 0.87, speed = 0.28, amp = 0.11, phase = 5.0, primary = true },
	}
	local function makeRayColorSeq(primary)
		local c = primary and activeTheme.Accent or activeTheme.AccentSecondary
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, activeTheme.WindowBg),
			ColorSequenceKeypoint.new(0.5, c),
			ColorSequenceKeypoint.new(1, activeTheme.WindowBg),
		})
	end
	for _, rs in ipairs(raySpecs) do
		local beam = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(rs.x, 0.5),
			Size = UDim2.new(0, rs.w, 2.4, 0),
			Rotation = rs.rot,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = rs.alpha,
			BorderSizePixel = 0,
			ZIndex = 0,
			Parent = windowRaysLayer,
		})
		local grad = Create("UIGradient", {
			Color = makeRayColorSeq(rs.primary),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.24, 0.78),
				NumberSequenceKeypoint.new(0.50, 0.08),
				NumberSequenceKeypoint.new(0.76, 0.78),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Rotation = 0,
			Parent = beam,
		})
		table.insert(rayEntries, {
			Obj = beam,
			Grad = grad,
			IsGlow = false,
			Primary = rs.primary,
			BaseX = rs.x,
			BaseAlpha = rs.alpha,
			Speed = rs.speed,
			Amp = rs.amp,
			Phase = rs.phase,
		})
	end
	onThemeUpdate(function()
		local tri = MakeTricolorSequence(activeTheme.Accent, activeTheme.AccentSecondary)
		windowBgGradient.Color = MakeTricolorSequence(activeTheme.WindowGradA, activeTheme.WindowGradB)
		mainStrokeGrad.Color = tri
		for _, rEntry in ipairs(rayEntries) do
			if rEntry.IsGlow and rEntry.Obj and rEntry.Obj.Parent then
				rEntry.Obj.ImageColor3 = rEntry.Primary and activeTheme.Accent or activeTheme.AccentSecondary
			elseif rEntry.Grad and rEntry.Grad.Parent then
				rEntry.Grad.Color = makeRayColorSeq(rEntry.Primary)
			end
		end
	end)
end

function UILibrary.CreateWindow(config)
	local cfg = config or {}
	local windowTitle = cfg.Title or "monterey fusion"
	local windowSubtitle = cfg.Subtitle
	local logoText = cfg.LogoText or "M"
	local toggleKey = cfg.ToggleKey or Enum.KeyCode.RightShift
	local initialThemeName = cfg.Theme and ThemePresets[cfg.Theme] and cfg.Theme or "Fusion Nebula"
	local baseGlassAlpha = math.clamp(cfg.Transparency or 0.12, 0.05, 0.78)
	local baseCornerRadius = math.clamp(cfg.CornerRadius or 12, 4, 22)
	local userUIScale = math.clamp(cfg.UIScale or 1, 0.7, 1.35)
	local initialSize = cfg.Size or Vector2.new(780, 520)
	local showHeaderStats = (cfg.ShowStatsInHeader ~= false)
	local showWatermark = (cfg.ShowWatermark ~= false)

	local ActiveTheme = table.clone(ThemePresets[initialThemeName])

	local RootFolderName = "MontereyFusion"
	local ConfigFolderPath = "MontereyFusion/Configs"
	local env = GetExecEnv()
	if type(env.isfolder) == "function" and type(env.makefolder) == "function" then
		pcall(function()
			if not env.isfolder(RootFolderName) then
				env.makefolder(RootFolderName)
			end
			if not env.isfolder(ConfigFolderPath) then
				env.makefolder(ConfigFolderPath)
			end
		end)
	end

	local stateStore = (type(env.getgenv) == "function" and env.getgenv()) or shared
	if type(stateStore) == "table" and stateStore.__MF_ACTIVE_GUI then
		pcall(function()
			if typeof(stateStore.__MF_ACTIVE_GUI) == "Instance" then
				stateStore.__MF_ACTIVE_GUI:Destroy()
			end
		end)
		stateStore.__MF_ACTIVE_GUI = nil
	end

	local baseHost = PlayerGui
	local canNestFolders = false

	if type(env.gethui) == "function" then
		local okHui, hui = pcall(env.gethui)
		if okHui and typeof(hui) == "Instance" then
			baseHost = hui
			canNestFolders = true
		end
	end

	--// fusion: the stock build probed CoreGui with a folder write on the main
	--// thread, which is exactly the yield that costs us instance access later.
	--// gethui() above already gave us a host, otherwise PlayerGui is fine.

	local mountTarget = baseHost
	local rootMount = nil

	if canNestFolders then
		local current = baseHost
		for depth = 1, 5 do
			local sub = Create("Folder", {
				Name = RandomNodeName(),
				Parent = current,
			})
			if depth == 1 then
				rootMount = sub
			end
			current = sub
		end
		mountTarget = current
	end

	local manualDestroy = false
	local ScreenGui = Create("ScreenGui", {
		Name = RandomNodeName(),
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 100,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = mountTarget,
	})
	if type(stateStore) == "table" then
		stateStore.__MF_ACTIVE_GUI = rootMount or ScreenGui
	end

	local function EnsureGuiAlive()
		if manualDestroy then
			return
		end
		if not ScreenGui:IsDescendantOf(game) then
			if canNestFolders and mountTarget and mountTarget:IsDescendantOf(game) then
				pcall(function()
					ScreenGui.Parent = mountTarget
				end)
				if ScreenGui:IsDescendantOf(game) then
					return
				end
			end
			local pg = LocalPlayer and (LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)) or nil
			if pg then
				pcall(function()
					ScreenGui.Parent = pg
				end)
			end
		end
	end

	local connections = {}
	local function TrackConn(conn)
		table.insert(connections, conn)
		return conn
	end

	TrackConn(ScreenGui.AncestryChanged:Connect(function()
		if not manualDestroy and not ScreenGui:IsDescendantOf(game) then
			task.defer(EnsureGuiAlive)
		end
	end))
	if LocalPlayer then
		TrackConn(LocalPlayer.CharacterAdded:Connect(function()
			task.defer(EnsureGuiAlive)
		end))
	end

	local themeCallbacks = {}
	local function OnThemeUpdate(fn)
		table.insert(themeCallbacks, fn)
	end

	local activeMoveCallback = nil
	local activeEndCallback = nil
	local activePointerInput = nil
	local claimedInput = nil
	local smoothGlides = {}

	local function ClaimPointer(input)
		claimedInput = input
	end

	local function StartPointerDrag(input, onMove, onEnd, isControl)
		if isControl then
			claimedInput = input
		end
		activePointerInput = input
		activeMoveCallback = onMove
		activeEndCallback = onEnd
	end

	TrackConn(UserInputService.InputChanged:Connect(function(input)
		if not activeMoveCallback then
			return
		end
		if IsPointerMove(input) and (input.UserInputType == Enum.UserInputType.MouseMovement or input == activePointerInput) then
			activeMoveCallback(input)
		end
	end))

	TrackConn(UserInputService.InputEnded:Connect(function(input)
		if input == claimedInput then
			claimedInput = nil
		end
		if activePointerInput and (input == activePointerInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			local cb = activeEndCallback
			activePointerInput = nil
			activeMoveCallback = nil
			activeEndCallback = nil
			if cb then
				cb()
			end
		end
	end))

	local currentFPS = 60
	local currentPing = 0
	local telemetry = {
		minFPS = 999,
		maxFPS = 0,
		minPing = 9999,
		maxPing = 0,
		fpsSum = 0,
		fpsSamples = 0,
		pingSum = 0,
		pingSamples = 0,
		fpsHistory = {},
		pingHistory = {},
		frameCount = 0,
		smoothDt = 0,
		sessionStart = os.clock(),
		lastSampleTime = os.clock(),
	}
	local alive = true

	local gameName = "Roblox Place"
	local gameCreator = "Creator"
	local gameIconUrl = ""
	if game.GameId > 0 then
		gameIconUrl = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=150&h=150"
	elseif game.PlaceId > 0 then
		gameIconUrl = "rbxthumb://type=Asset&id=" .. tostring(game.PlaceId) .. "&w=150&h=150"
	end

	if game.PlaceId > 0 then
		task.spawn(function()
			local ok, info = pcall(function()
				return MarketplaceService:GetProductInfo(game.PlaceId)
			end)
			if not ok or type(info) ~= "table" then
				ok, info = pcall(function()
					return MarketplaceService:GetProductInfoAsync(game.PlaceId)
				end)
			end
			if ok and type(info) == "table" then
				if type(info.Name) == "string" and info.Name ~= "" then
					gameName = info.Name
					if not windowSubtitle and telemetry.brandSubtitleLabel then
						telemetry.brandSubtitleLabel.Text = gameName
					end
					if telemetry.footerGameLabel then
						telemetry.footerGameLabel.Text = gameName
					end
				end
				if type(info.Creator) == "table" and type(info.Creator.Name) == "string" and info.Creator.Name ~= "" then
					gameCreator = info.Creator.Name
				end
				if game.GameId <= 0 and type(info.IconImageAssetId) == "number" and info.IconImageAssetId > 0 then
					gameIconUrl = "rbxassetid://" .. tostring(info.IconImageAssetId)
				end
			end
		end)
	else
		gameName = game.Name ~= "" and game.Name or "Studio Place"
		gameCreator = GetPlayerDisplayName()
	end

	local clientHWID = "Unavailable"
	pcall(function()
		local cid = RbxAnalyticsService:GetClientId()
		if type(cid) == "string" and cid ~= "" then
			clientHWID = cid
		end
	end)

	local formattedRichTitle = FormatHubRichTitle(windowTitle)
	local skipIntro = cfg.SkipIntro == true
	local introPlaying = not skipIntro
	local isWindowOpen = skipIntro
	local isMinimized = false
	local pendingNotifyQueue = {}

	local shimmerTime = 0
	local shimmerAccum = 0
	local shimmerEntries = {}
	local rayEntries = {}
	local watermarkRef = nil
	local circleBtnRef = nil
	local keybindRef = nil

	local function RegisterShimmer(grad, scopeType, scopeObj)
		table.insert(shimmerEntries, {
			Grad = grad,
			Scope = scopeType,
			Obj = scopeObj,
		})
	end

	TrackConn(RunService.RenderStepped:Connect(function(dt)
		telemetry.frameCount += 1
		if dt > 0 and dt < 0.5 then
			telemetry.smoothDt = telemetry.smoothDt == 0 and dt or (telemetry.smoothDt * 0.82 + dt * 0.18)
		end
		local gAlpha = math.clamp(1 - math.exp(-dt * 24), 0.14, 1)
		for gKey, gEntry in pairs(smoothGlides) do
			local obj = gEntry.Obj
			if obj and obj.Parent then
				if gEntry.TargetPos then
					local cur = obj.Position
					local tgt = gEntry.TargetPos
					local dx = math.abs(tgt.X.Offset - cur.X.Offset) + math.abs(tgt.X.Scale - cur.X.Scale) * 1000
					local dy = math.abs(tgt.Y.Offset - cur.Y.Offset) + math.abs(tgt.Y.Scale - cur.Y.Scale) * 1000
					if dx < 0.35 and dy < 0.35 then
						obj.Position = tgt
						gEntry.TargetPos = nil
					else
						obj.Position = cur:Lerp(tgt, gAlpha)
					end
				end
				if gEntry.TargetSize then
					local curS = obj.Size
					local tgtS = gEntry.TargetSize
					local dw = math.abs(tgtS.X.Offset - curS.X.Offset)
					local dh = math.abs(tgtS.Y.Offset - curS.Y.Offset)
					if dw < 0.5 and dh < 0.5 then
						obj.Size = tgtS
						gEntry.TargetSize = nil
					else
						obj.Size = curS:Lerp(tgtS, gAlpha)
					end
				end
				if not gEntry.TargetPos and not gEntry.TargetSize then
					smoothGlides[gKey] = nil
				end
			else
				smoothGlides[gKey] = nil
			end
		end
		local wmVis = watermarkRef and watermarkRef.Visible
		local cbVis = circleBtnRef and circleBtnRef.Visible
		local kbVis = keybindRef and keybindRef.Visible
		if cbVis and telemetry.circlePulse then
			local tNow = os.clock()
			local cp = telemetry.circlePulse
			if cp.Glow and cp.Glow.Parent then
				local breathe = math.sin(tNow * 2.5)
				cp.Glow.ImageTransparency = 0.52 + breathe * 0.14
				local gSz = 1.62 + breathe * 0.08
				cp.Glow.Size = UDim2.fromScale(gSz, gSz)
			end
			for _, ring in ipairs(cp.Rings) do
				if ring.Frame and ring.Frame.Parent then
					local p = (tNow * 0.62 + ring.Phase) % 1
					local sc = 1.0 + p * 0.68
					ring.Frame.Size = UDim2.fromScale(sc, sc)
					ring.Stroke.Transparency = 0.25 + p * 0.75
				end
			end
		end
		if not isWindowOpen and not introPlaying and not wmVis and not cbVis and not kbVis then
			return
		end
		shimmerAccum += dt
		if shimmerAccum >= 0.05 then
			shimmerTime += shimmerAccum
			shimmerAccum = 0
			local glideVec = Vector2.new(math.sin(shimmerTime * 1.15) * 0.72, 0)
			local winActive = isWindowOpen and not isMinimized
			if telemetry.smoothDt > 0 then
				currentFPS = math.max(1, math.round(1 / telemetry.smoothDt))
			end
			if winActive and telemetry.onLiveFps then
				telemetry.onLiveFps(currentFPS)
			end
			local count = #shimmerEntries
			local i = 1
			while i <= count do
				local entry = shimmerEntries[i]
				local grad = entry.Grad
				if grad.Parent then
					local sc = entry.Scope
					local active = (sc == "win" and isWindowOpen)
						or (sc == "wm" and wmVis)
						or (sc == "circle" and cbVis)
						or (sc == "kb" and kbVis)
						or (sc == "page" and winActive and entry.Obj and entry.Obj.Visible)
					if active then
						grad.Offset = glideVec
					end
					i += 1
				else
					shimmerEntries[i] = shimmerEntries[count]
					shimmerEntries[count] = nil
					count -= 1
				end
			end
			if winActive then
				for _, rEntry in ipairs(rayEntries) do
					local obj = rEntry.Obj
					if obj and obj.Parent then
						if rEntry.IsGlow then
							obj.ImageTransparency = rEntry.BaseAlpha + math.sin(shimmerTime * rEntry.Speed + rEntry.Phase) * 0.04
						else
							local nx = rEntry.BaseX + math.sin(shimmerTime * rEntry.Speed + rEntry.Phase) * rEntry.Amp
							obj.Position = UDim2.fromScale(nx, 0.5)
							obj.BackgroundTransparency = rEntry.BaseAlpha + math.sin(shimmerTime * (rEntry.Speed * 1.4) + rEntry.Phase) * 0.06
						end
					end
				end
			end
		end
	end))

	ScreenGui.Destroying:Connect(function()
		alive = false
		for _, c in ipairs(connections) do
			if c.Connected then
				c:Disconnect()
			end
		end
		table.clear(connections)
		table.clear(themeCallbacks)
		table.clear(shimmerEntries)
		for _, r in ipairs(RipplePool) do
			r:Destroy()
		end
		table.clear(RipplePool)
	end)

	local NotifyContainer = Create("Frame", {
		Name = RandomNodeName(),
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -14, 1, -14),
		Size = UDim2.fromOffset(270, 360),
		BackgroundTransparency = 1,
		ZIndex = 50,
		Parent = ScreenGui,
	}, {
		Create("UIListLayout", {
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local WatermarkFrame = Create("TextButton", {
		Name = RandomNodeName(),
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -14, 0, 10),
		Size = UDim2.fromOffset(230, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.16,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Visible = showWatermark and skipIntro,
		ZIndex = 45,
		Parent = ScreenGui,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
		Create("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }),
	})
	watermarkRef = WatermarkFrame
	local showWatermarkName = cfg.ShowWatermarkName ~= false
	local wmPrivacyHide = false
	local UpdateWatermarkText

	do
		local WatermarkGradient = Create("UIGradient", {
			Color = ColorSequence.new(ActiveTheme.WindowGradA, ActiveTheme.WindowGradB),
			Rotation = 25,
			Parent = WatermarkFrame,
		})
		local WatermarkStroke = Create("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 1.2,
			Transparency = 0.16,
			Parent = WatermarkFrame,
		})
		local WatermarkStrokeGrad = Create("UIGradient", {
			Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary),
			Rotation = 20,
			Parent = WatermarkStroke,
		})
		RegisterShimmer(WatermarkStrokeGrad, "wm", WatermarkFrame)

		local WatermarkLabel = Create("TextLabel", {
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			RichText = true,
			Text = "",
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextColor3 = StaticColors.TextPrimary,
			Parent = WatermarkFrame,
		})

		UpdateWatermarkText = function()
			if showWatermarkName then
				local displayNick = wmPrivacyHide and "Hidden User" or GetPlayerDisplayName()
				WatermarkLabel.Text = string.format("%s  |  %s  |  %d FPS  |  %d ms", formattedRichTitle, displayNick, currentFPS, currentPing)
			else
				WatermarkLabel.Text = string.format("%s  |  %d FPS  |  %d ms", formattedRichTitle, currentFPS, currentPing)
			end
		end
		UpdateWatermarkText()

		WatermarkFrame.InputBegan:Connect(function(input)
			if not IsPointerDown(input) then
				return
			end
			local dragStart = input.Position
			local startPos = WatermarkFrame.Position
			Tween(WatermarkStroke, Easing.Fast, { Transparency = 0.02 })
			StartPointerDrag(input, function(moveInput)
				local delta = moveInput.Position - dragStart
				smoothGlides.Wm = {
					Obj = WatermarkFrame,
					TargetPos = UDim2.new(
						startPos.X.Scale,
						startPos.X.Offset + delta.X,
						startPos.Y.Scale,
						startPos.Y.Offset + delta.Y
					),
				}
			end, function()
				Tween(WatermarkStroke, Easing.Fast, { Transparency = 0.16 })
			end, true)
		end)

		OnThemeUpdate(function()
			WatermarkGradient.Color = ColorSequence.new(ActiveTheme.WindowGradA, ActiveTheme.WindowGradB)
			WatermarkStrokeGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
		end)
	end

	local showKeybindList = cfg.ShowKeybinds == true
	local keybindItems = {}
	local registeredBindables = {}
	local bindableListeners = {}
	local kbOverlayListeners = {}
	local RefreshKeybindList
	local RegisterKeybindEntry

	local KeybindListFrame = Create("TextButton", {
		Name = RandomNodeName(),
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0, 14, 0.5, -90),
		Size = UDim2.fromOffset(228, 68),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.14,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ClipsDescendants = false,
		Visible = showKeybindList and skipIntro,
		ZIndex = 44,
		Parent = ScreenGui,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
	})
	keybindRef = KeybindListFrame

	do
		local KeybindShadow = Create("ImageLabel", {
		Name = "Shadow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 28, 1, 28),
		BackgroundTransparency = 1,
		Image = Assets.Shadow,
		ImageColor3 = Color3.new(0, 0, 0),
		ImageTransparency = 0.48,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		ZIndex = 43,
		Parent = KeybindListFrame,
	})

	local KeybindGradient = Create("UIGradient", {
		Color = ColorSequence.new(ActiveTheme.WindowGradA, ActiveTheme.WindowGradB),
		Rotation = 28,
		Parent = KeybindListFrame,
	})
	local KeybindStroke = Create("UIStroke", {
		Color = Color3.new(1, 1, 1),
		Thickness = 1.2,
		Transparency = 0.16,
		Parent = KeybindListFrame,
	})
	local KeybindStrokeGrad = Create("UIGradient", {
		Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary),
		Rotation = 22,
		Parent = KeybindStroke,
	})
	RegisterShimmer(KeybindStrokeGrad, "kb", KeybindListFrame)

	local KBHeader = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundTransparency = 1,
		ZIndex = 45,
		Parent = KeybindListFrame,
	})

	local KBIconCtrl = CreateVectorIcon(KBHeader, "keyboard", ActiveTheme.Accent)
	KBIconCtrl.Root.Position = UDim2.new(0, 18, 0.5, 0)
	KBIconCtrl.Root.Size = UDim2.fromOffset(14, 14)
	KBIconCtrl.SetZIndex(46)

	local KBTitleLabel = Create("TextLabel", {
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -102, 1, 0),
		BackgroundTransparency = 1,
		Text = "Keybinds",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = StaticColors.TextPrimary,
		ZIndex = 46,
		Parent = KBHeader,
	})

	local KBCountPill = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(58, 18),
		BackgroundColor3 = ActiveTheme.ElementBg,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		ZIndex = 46,
		Parent = KBHeader,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
	local KBCountStroke = Create("UIStroke", {
		Color = ActiveTheme.Accent,
		Thickness = 1,
		Transparency = 0.45,
		Parent = KBCountPill,
	})
	local KBCountLabel = Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "0 active",
		Font = Enum.Font.GothamMedium,
		TextSize = 10,
		TextColor3 = StaticColors.TextPrimary,
		ZIndex = 47,
		Parent = KBCountPill,
	})

	local KBDivider = Create("Frame", {
		Position = UDim2.fromOffset(10, 32),
		Size = UDim2.new(1, -20, 0, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 45,
		Parent = KeybindListFrame,
	})
	local KBDividerGrad = Create("UIGradient", {
		Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary),
		Parent = KBDivider,
	})

	local KBContainer = Create("Frame", {
		Position = UDim2.fromOffset(8, 38),
		Size = UDim2.new(1, -16, 0, 24),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		ZIndex = 45,
		Parent = KeybindListFrame,
	})
	local KBListLayout = Create("UIListLayout", {
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = KBContainer,
	})

	local KBEmptyLabel = Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		Text = "No active keybinds",
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = StaticColors.TextMuted,
		Visible = false,
		ZIndex = 46,
		Parent = KBContainer,
	})

	RefreshKeybindList = function()
		local visibleCount = 0
		local activeCount = 0
		for idx, item in ipairs(keybindItems) do
			if item.Active then
				activeCount += 1
			end
			local hasKey = typeof(item.Key) == "EnumItem"
			local shouldShow = hasKey
			item.Row.Visible = shouldShow
			item.Row.LayoutOrder = item.Active and idx or (1000 + idx)
			if shouldShow then
				visibleCount += 1
			end
		end
		KBCountLabel.Text = tostring(activeCount) .. " active"
		KBEmptyLabel.Visible = (visibleCount == 0)
		local bodyRows = math.max(1, visibleCount)
		local contentH = bodyRows * 24 + math.max(0, bodyRows - 1) * 4
		KBContainer.Size = UDim2.new(1, -16, 0, contentH)
		local targetH = 38 + contentH + 8
		Tween(KeybindListFrame, Easing.Smooth, { Size = UDim2.fromOffset(228, targetH) })
	end

	RegisterKeybindEntry = function(opts)
		local Row = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 24),
			BackgroundColor3 = ActiveTheme.ElementBg,
			BackgroundTransparency = opts.Active and 0.42 or 0.78,
			BorderSizePixel = 0,
			ZIndex = 46,
			Parent = KBContainer,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
		})
		local RowStroke = Create("UIStroke", {
			Color = opts.Active and ActiveTheme.Accent or ActiveTheme.Border,
			Thickness = 1,
			Transparency = opts.Active and 0.45 or 0.85,
			Parent = Row,
		})
		local Dot = Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = opts.Active and ActiveTheme.Accent or StaticColors.TextMuted,
			BorderSizePixel = 0,
			ZIndex = 47,
			Parent = Row,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		local NameLbl = Create("TextLabel", {
			Position = UDim2.fromOffset(20, 0),
			Size = UDim2.new(1, -90, 1, 0),
			BackgroundTransparency = 1,
			Text = opts.Title,
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextColor3 = opts.Active and StaticColors.TextPrimary or StaticColors.TextSecondary,
			ZIndex = 47,
			Parent = Row,
		})
		local KeyPill = Create("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -5, 0.5, 0),
			Size = UDim2.fromOffset(62, 18),
			BackgroundColor3 = opts.Active and ActiveTheme.Accent or ActiveTheme.ElementBg,
			BackgroundTransparency = opts.Active and 0.18 or 0.25,
			BorderSizePixel = 0,
			ZIndex = 47,
			Parent = Row,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
		})
		local PillStroke = Create("UIStroke", {
			Color = opts.Active and ActiveTheme.Accent or ActiveTheme.Border,
			Thickness = 1,
			Transparency = opts.Active and 0.22 or 0.55,
			Parent = KeyPill,
		})
		local KeyText = Create("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			TextColor3 = opts.Active and ActiveTheme.AccentText or StaticColors.TextSecondary,
			ZIndex = 48,
			Parent = KeyPill,
		})

		local entry = {
			Title = opts.Title,
			Key = opts.Key,
			Mode = opts.Mode or "Toggle",
			Active = opts.Active == true,
			Row = Row,
			SetActive = opts.SetActive,
			RowStroke = RowStroke,
			Dot = Dot,
			NameLbl = NameLbl,
			KeyPill = KeyPill,
			PillStroke = PillStroke,
			KeyText = KeyText,
		}

		local function FitPill()
			local pillW = math.clamp(KeyText.TextBounds.X + 12, 36, 76)
			KeyPill.Size = UDim2.fromOffset(pillW, 18)
			NameLbl.Size = UDim2.new(1, -(pillW + 28), 1, 0)
		end
		KeyText:GetPropertyChangedSignal("TextBounds"):Connect(FitPill)

		local function SyncVisual(animate)
			local isAct = entry.Active
			local shortK = ShortKeyName(entry.Key)
			local modeTag = (entry.Mode == "Hold") and " H" or ""
			KeyText.Text = "[" .. shortK .. modeTag .. "]"
			FitPill()

			if animate then
				Tween(Row, Easing.Fast, {
					BackgroundTransparency = isAct and 0.42 or 0.78,
				})
				Tween(RowStroke, Easing.Fast, {
					Color = isAct and ActiveTheme.Accent or ActiveTheme.Border,
					Transparency = isAct and 0.45 or 0.85,
				})
				Tween(Dot, Easing.Spring, {
					BackgroundColor3 = isAct and ActiveTheme.Accent or StaticColors.TextMuted,
					Size = isAct and UDim2.fromOffset(7, 7) or UDim2.fromOffset(5, 5),
				})
				Tween(NameLbl, Easing.Fast, {
					TextColor3 = isAct and StaticColors.TextPrimary or StaticColors.TextSecondary,
				})
				Tween(KeyPill, Easing.Fast, {
					BackgroundColor3 = isAct and ActiveTheme.Accent or ActiveTheme.ElementBg,
					BackgroundTransparency = isAct and 0.18 or 0.25,
				})
				Tween(PillStroke, Easing.Fast, {
					Color = isAct and ActiveTheme.Accent or ActiveTheme.Border,
					Transparency = isAct and 0.22 or 0.55,
				})
				Tween(KeyText, Easing.Fast, {
					TextColor3 = isAct and ActiveTheme.AccentText or StaticColors.TextSecondary,
				})
			else
				Row.BackgroundTransparency = isAct and 0.42 or 0.78
				RowStroke.Color = isAct and ActiveTheme.Accent or ActiveTheme.Border
				RowStroke.Transparency = isAct and 0.45 or 0.85
				Dot.BackgroundColor3 = isAct and ActiveTheme.Accent or StaticColors.TextMuted
				NameLbl.TextColor3 = isAct and StaticColors.TextPrimary or StaticColors.TextSecondary
				KeyPill.BackgroundColor3 = isAct and ActiveTheme.Accent or ActiveTheme.ElementBg
				KeyPill.BackgroundTransparency = isAct and 0.18 or 0.25
				PillStroke.Color = isAct and ActiveTheme.Accent or ActiveTheme.Border
				PillStroke.Transparency = isAct and 0.22 or 0.55
				KeyText.TextColor3 = isAct and ActiveTheme.AccentText or StaticColors.TextSecondary
			end
		end

		entry.UpdateState = function(newActive)
			entry.Active = newActive == true
			SyncVisual(true)
			RefreshKeybindList()
		end
		entry.UpdateKey = function(newKey)
			entry.Key = newKey
			SyncVisual(true)
			RefreshKeybindList()
		end
		entry.UpdateMode = function(newMode)
			entry.Mode = newMode or "Toggle"
			SyncVisual(true)
			RefreshKeybindList()
		end
		entry.RefreshTheme = function()
			Row.BackgroundColor3 = ActiveTheme.ElementBg
			SyncVisual(false)
		end

		table.insert(keybindItems, entry)
		SyncVisual(false)
		RefreshKeybindList()
		return entry
	end

	KeybindListFrame.InputBegan:Connect(function(input)
		if not IsPointerDown(input) then
			return
		end
		local dragStart = input.Position
		local startPos = KeybindListFrame.Position
		Tween(KeybindStroke, Easing.Fast, { Transparency = 0.02 })
		StartPointerDrag(input, function(moveInput)
			local delta = moveInput.Position - dragStart
			smoothGlides.Kb = {
				Obj = KeybindListFrame,
				TargetPos = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				),
			}
		end, function()
			Tween(KeybindStroke, Easing.Fast, { Transparency = 0.16 })
		end, true)
	end)

	OnThemeUpdate(function()
		KeybindGradient.Color = ColorSequence.new(ActiveTheme.WindowGradA, ActiveTheme.WindowGradB)
		KeybindStrokeGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
		KBDividerGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
		KBIconCtrl.SetColor(ActiveTheme.Accent)
		KBCountPill.BackgroundColor3 = ActiveTheme.ElementBg
		KBCountStroke.Color = ActiveTheme.Accent
		for _, entry in ipairs(keybindItems) do
			entry.RefreshTheme()
		end
	end)
	end

	local CircleToggleBtn = Create("TextButton", {
		Name = RandomNodeName(),
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(44, 44),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.12,
		Text = "",
		AutoButtonColor = false,
		Visible = IsTouchDevice and skipIntro,
		ZIndex = 45,
		Parent = ScreenGui,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
	local CircleScale = Create("UIScale", { Scale = 1, Parent = CircleToggleBtn })
	circleBtnRef = CircleToggleBtn
	do
		local CircleGradient = Create("UIGradient", {
			Color = ColorSequence.new(ActiveTheme.WindowGradA, ActiveTheme.WindowGradB),
			Rotation = 45,
			Parent = CircleToggleBtn,
		})
		local CircleStroke = Create("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 1.3,
			Transparency = 0.14,
			Parent = CircleToggleBtn,
		})
		local CircleStrokeGrad = Create("UIGradient", {
			Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary),
			Rotation = 0,
			Parent = CircleStroke,
		})
		RegisterShimmer(CircleStrokeGrad, "circle", CircleToggleBtn)

		local PulseGlow = Create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1.62, 1.62),
			BackgroundTransparency = 1,
			Image = Assets.Glow,
			ImageColor3 = ActiveTheme.Accent,
			ImageTransparency = 0.54,
			ZIndex = 0,
			Parent = CircleToggleBtn,
		})
		local pulseRings = {}
		for _, ph in ipairs({ 0, 0.5 }) do
			local rFrame = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 0,
				Parent = CircleToggleBtn,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
			})
			local rStroke = Create("UIStroke", {
				Color = ActiveTheme.Accent,
				Thickness = 1.6,
				Transparency = 0.35,
				Parent = rFrame,
			})
			table.insert(pulseRings, { Frame = rFrame, Stroke = rStroke, Phase = ph })
		end
		telemetry.circlePulse = { Glow = PulseGlow, Rings = pulseRings }

		AttachLogoVisual(CircleToggleBtn, ResolveLogoImage(cfg.LogoImage), logoText, UDim.new(1, 0), 3, 19, 2, true)
		CircleToggleBtn.MouseEnter:Connect(function()
			Tween(CircleScale, Easing.Spring, { Scale = 1.10 })
			Tween(CircleStroke, Easing.Fast, { Transparency = 0.02 })
		end)
		CircleToggleBtn.MouseLeave:Connect(function()
			Tween(CircleScale, Easing.Fast, { Scale = 1 })
			Tween(CircleStroke, Easing.Fast, { Transparency = 0.14 })
		end)
		OnThemeUpdate(function()
			CircleGradient.Color = ColorSequence.new(ActiveTheme.WindowGradA, ActiveTheme.WindowGradB)
			CircleStrokeGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
			PulseGlow.ImageColor3 = ActiveTheme.Accent
			for _, ring in ipairs(pulseRings) do
				ring.Stroke.Color = ActiveTheme.Accent
			end
		end)
	end

	local MainFrame = Create("Frame", {
		Name = RandomNodeName(),
		Size = UDim2.fromOffset(initialSize.X, initialSize.Y),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = skipIntro,
		Parent = ScreenGui,
	})
	Create("ImageLabel", {
		Name = "DropShadow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 44, 1, 44),
		BackgroundTransparency = 1,
		Image = Assets.Shadow,
		ImageColor3 = Color3.fromRGB(14, 4, 8),
		ImageTransparency = 0.45,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(49, 49, 450, 450),
		ZIndex = 0,
		Parent = MainFrame,
	})
	local MainCorner = Create("UICorner", {
		CornerRadius = UDim.new(0, baseCornerRadius),
		Parent = MainFrame,
	})
	local MainStroke = Create("UIStroke", {
		Color = Color3.new(1, 1, 1),
		Thickness = 1.4,
		Transparency = 0.12,
		Parent = MainFrame,
	})
	local MainStrokeGradient = Create("UIGradient", {
		Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary),
		Rotation = 35,
		Parent = MainStroke,
	})
	RegisterShimmer(MainStrokeGradient, "win", MainFrame)

	local WindowScale = Create("UIScale", {
		Scale = 0.90 * userUIScale,
		Parent = MainFrame,
	})

	local ClipGroup = Create("CanvasGroup", {
		Name = "ClipGroup",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = MainFrame,
	})
	local ClipCorner = Create("UICorner", {
		CornerRadius = UDim.new(0, baseCornerRadius),
		Parent = ClipGroup,
	})

	local WindowBgLayer = Create("Frame", {
		Name = "WindowBgLayer",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = baseGlassAlpha,
		BorderSizePixel = 0,
		ZIndex = 0,
		Parent = ClipGroup,
	})
	BuildWindowRays(WindowBgLayer, ActiveTheme, rayEntries, MainStrokeGradient, OnThemeUpdate)

	if skipIntro then
		Tween(WindowScale, Easing.Pop, { Scale = userUIScale })
		Tween(ClipGroup, Easing.Smooth, { GroupTransparency = 0 })
	end

	local Sidebar = Create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, 200, 1, 0),
		BackgroundColor3 = ActiveTheme.SidebarBg,
		BackgroundTransparency = math.clamp(baseGlassAlpha + 0.14, 0.1, 0.85),
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = ClipGroup,
	})

	local SidebarDivider = Create("Frame", {
		Size = UDim2.new(0, 1, 1, 0),
		Position = UDim2.fromOffset(200, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.42,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = ClipGroup,
	})
	do
		local SidebarDividerGrad = Create("UIGradient", {
			Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary),
			Rotation = 90,
			Parent = SidebarDivider,
		})
		OnThemeUpdate(function()
			SidebarDividerGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
			Tween(Sidebar, Easing.Fast, { BackgroundColor3 = ActiveTheme.SidebarBg })
		end)
	end

	local isMaximized = false
	local customWidth = initialSize.X
	local customHeight = initialSize.Y
	local lastCompactState = nil
	local isListeningKeybind = false
	local privacyHideName = false
	local privacyHideAvatar = false

	local TrafficHolder = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundTransparency = 1,
		Parent = Sidebar,
	})

	local function MakeDot(kind, xOffset, onClick)
		local isClose = kind == "close"
		local btn = Create("TextButton", {
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.fromOffset(24, 22),
			Position = UDim2.fromOffset(xOffset, 23),
			BackgroundColor3 = ActiveTheme.ElementBg,
			BackgroundTransparency = 0.28,
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
			Parent = TrafficHolder,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
		})
		local btnScale = Create("UIScale", { Scale = 1, Parent = btn })
		local btnStroke = Create("UIStroke", {
			Color = ActiveTheme.Border,
			Thickness = 1,
			Transparency = 0.45,
			Parent = btn,
		})
		local glyphParts = {}
		if kind == "min" then
			local bar = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(9, 2),
				BackgroundColor3 = StaticColors.TextSecondary,
				BorderSizePixel = 0,
				Parent = btn,
			}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
			table.insert(glyphParts, bar)
		elseif kind == "max" then
			local sq = Create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(9, 9),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Parent = btn,
			}, { Create("UICorner", { CornerRadius = UDim.new(0, 2) }) })
			local sqStroke = Create("UIStroke", {
				Color = StaticColors.TextSecondary,
				Thickness = 1.4,
				Parent = sq,
			})
			table.insert(glyphParts, sqStroke)
		else
			for _, rot in ipairs({ 45, -45 }) do
				local arm = Create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(11, 2),
					Rotation = rot,
					BackgroundColor3 = StaticColors.TextSecondary,
					BorderSizePixel = 0,
					Parent = btn,
				}, { Create("UICorner", { CornerRadius = UDim.new(1, 0) }) })
				table.insert(glyphParts, arm)
			end
		end
		local function SetGlyphColor(c)
			for _, gp in ipairs(glyphParts) do
				if gp:IsA("UIStroke") then
					Tween(gp, Easing.Fast, { Color = c })
				else
					Tween(gp, Easing.Fast, { BackgroundColor3 = c })
				end
			end
		end
		btn.MouseEnter:Connect(function()
			Tween(btnScale, Easing.Spring, { Scale = 1.08 })
			Tween(btn, Easing.Fast, {
				BackgroundColor3 = isClose and StaticColors.BadRed or ActiveTheme.ElementHover,
				BackgroundTransparency = isClose and 0.22 or 0.08,
			})
			Tween(btnStroke, Easing.Fast, {
				Color = isClose and StaticColors.BadRed or ActiveTheme.Accent,
				Transparency = 0.18,
			})
			SetGlyphColor(StaticColors.TextPrimary)
		end)
		btn.MouseLeave:Connect(function()
			Tween(btnScale, Easing.Fast, { Scale = 1 })
			Tween(btn, Easing.Fast, {
				BackgroundColor3 = ActiveTheme.ElementBg,
				BackgroundTransparency = 0.28,
			})
			Tween(btnStroke, Easing.Fast, {
				Color = ActiveTheme.Border,
				Transparency = 0.45,
			})
			SetGlyphColor(StaticColors.TextSecondary)
		end)
		btn.Activated:Connect(function()
			btnScale.Scale = 0.90
			Tween(btnScale, Easing.Spring, { Scale = 1 })
			onClick()
		end)
		OnThemeUpdate(function()
			btn.BackgroundColor3 = ActiveTheme.ElementBg
			btnStroke.Color = ActiveTheme.Border
		end)
	end

	local BrandHeader = Create("Frame", {
		Size = UDim2.new(1, -20, 0, 42),
		Position = UDim2.fromOffset(10, 48),
		BackgroundTransparency = 1,
		Parent = Sidebar,
	})

	do
		local LogoBadge = Create("Frame", {
			Size = UDim2.fromOffset(30, 30),
			Position = UDim2.fromOffset(2, 6),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			Parent = BrandHeader,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
		})
		local LogoGrad = Create("UIGradient", {
			Color = MakeTricolorSequence(ActiveTheme.Accent, Color3.fromRGB(255, 170, 182)),
			Rotation = 45,
			Parent = LogoBadge,
		})
		RegisterShimmer(LogoGrad, "win", MainFrame)
		local LogoStroke = Create("UIStroke", {
			Color = ActiveTheme.AccentSecondary,
			Thickness = 1,
			Transparency = 0.4,
			Parent = LogoBadge,
		})
		AttachLogoVisual(LogoBadge, ResolveLogoImage(cfg.LogoImage), logoText, UDim.new(0, 8), 2, 16, 2, false)
		OnThemeUpdate(function()
			LogoGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary:Lerp(ActiveTheme.Accent, 0.35))
			Tween(LogoStroke, Easing.Fast, { Color = ActiveTheme.BorderLight })
		end)
	end

	Create("TextLabel", {
		Size = UDim2.new(1, -64, 0, 16),
		Position = UDim2.fromOffset(40, 6),
		BackgroundTransparency = 1,
		RichText = true,
		Text = FormatHubRichTitle(windowTitle),
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = StaticColors.TextPrimary,
		Parent = BrandHeader,
	})

	telemetry.brandSubtitleLabel = Create("TextLabel", {
		Size = UDim2.new(1, -64, 0, 14),
		Position = UDim2.fromOffset(40, 22),
		BackgroundTransparency = 1,
		Text = windowSubtitle or gameName,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = StaticColors.TextSecondary,
		Parent = BrandHeader,
	})

	local GearBtn = Create("TextButton", {
		Size = UDim2.fromOffset(26, 26),
		Position = UDim2.new(1, -24, 0.5, -13),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Parent = BrandHeader,
	})
	local GearIcon = CreateVectorIcon(GearBtn, "settings", StaticColors.TextSecondary)
	GearIcon.Root.Position = UDim2.fromScale(0.5, 0.5)
	GearBtn.MouseEnter:Connect(function()
		GearIcon.SetColor(ActiveTheme.Accent, true)
		Tween(GearIcon.Scale, Easing.Spring, { Scale = 1.18 })
		Tween(GearIcon.Root, Easing.Spring, { Rotation = 45 })
	end)
	GearBtn.MouseLeave:Connect(function()
		GearIcon.SetColor(StaticColors.TextSecondary, true)
		Tween(GearIcon.Scale, Easing.Fast, { Scale = 1 })
		Tween(GearIcon.Root, Easing.Fast, { Rotation = 0 })
	end)

	local TabList = Create("ScrollingFrame", {
		Size = UDim2.new(1, -14, 1, -158),
		Position = UDim2.fromOffset(7, 98),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		Parent = Sidebar,
	}, {
		Create("UIListLayout", {
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	local UserFooter = Create("Frame", {
		Size = UDim2.new(1, -16, 0, 44),
		Position = UDim2.new(0, 8, 1, -52),
		BackgroundColor3 = ActiveTheme.CardBg,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Parent = Sidebar,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
	})
	do
		local UserFooterStroke = Create("UIStroke", {
			Color = ActiveTheme.Border,
			Thickness = 1,
			Transparency = 0.4,
			Parent = UserFooter,
		})
		OnThemeUpdate(function()
			Tween(UserFooter, Easing.Fast, { BackgroundColor3 = ActiveTheme.CardBg })
			Tween(UserFooterStroke, Easing.Fast, { Color = ActiveTheme.Border })
		end)
	end

	local Avatar = Create("ImageLabel", {
		Size = UDim2.fromOffset(28, 28),
		Position = UDim2.fromOffset(8, 8),
		BackgroundColor3 = ActiveTheme.ElementBg,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Image = "",
		Parent = UserFooter,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Create("UIStroke", { Color = ActiveTheme.BorderLight, Thickness = 1, Transparency = 0.4 }),
	})

	Create("Frame", {
		Size = UDim2.fromOffset(8, 8),
		Position = UDim2.fromOffset(29, 29),
		BackgroundColor3 = StaticColors.OnlineGreen,
		BorderSizePixel = 0,
		Parent = UserFooter,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Create("UIStroke", { Color = ActiveTheme.CardBg, Thickness = 2 }),
	})

	local FooterNameLabel = Create("TextLabel", {
		Size = UDim2.new(1, -44, 0, 15),
		Position = UDim2.fromOffset(42, 8),
		BackgroundTransparency = 1,
		Text = GetPlayerDisplayName(),
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = StaticColors.TextPrimary,
		Parent = UserFooter,
	})

	local FooterGameLabel = Create("TextLabel", {
		Size = UDim2.new(1, -44, 0, 12),
		Position = UDim2.fromOffset(42, 24),
		BackgroundTransparency = 1,
		Text = gameName,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = StaticColors.TextSecondary,
		Parent = UserFooter,
	})
	telemetry.footerGameLabel = FooterGameLabel

	local ContentArea = Create("Frame", {
		Name = "ContentArea",
		Size = UDim2.new(1, -201, 1, 0),
		Position = UDim2.fromOffset(201, 0),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = ClipGroup,
	})

	local TopBar = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundTransparency = 1,
		Parent = ContentArea,
	})

	local TopBarLeft = Create("Frame", {
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, -306, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = TopBar,
	}, {
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	telemetry.topBarLeft = TopBarLeft

	local TopBarTitle = Create("TextLabel", {
		LayoutOrder = 1,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = "",
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = StaticColors.TextPrimary,
		Parent = TopBarLeft,
	})

	do
		local discordColor = Color3.fromRGB(88, 101, 242)
		local DiscordBtn = Create("TextButton", {
			LayoutOrder = 2,
			Size = UDim2.fromOffset(0, 27),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = discordColor,
			BackgroundTransparency = 0.72,
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = TopBarLeft,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 11) }),
			Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})
		local DiscordScale = Create("UIScale", { Scale = 1, Parent = DiscordBtn })
		local DiscordStroke = Create("UIStroke", {
			Color = Color3.fromRGB(132, 144, 255),
			Thickness = 1,
			Transparency = 0.42,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = DiscordBtn,
		})
		local DiscordIconHolder = Create("Frame", {
			LayoutOrder = 1,
			Size = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 1,
			Parent = DiscordBtn,
		})
		local DiscordIconCtrl = CreateVectorIcon(DiscordIconHolder, "discord", Color3.fromRGB(224, 230, 255))
		DiscordIconCtrl.Root.Position = UDim2.fromScale(0.5, 0.5)
		DiscordIconCtrl.Root.Size = UDim2.fromOffset(16, 16)
		local DiscordLbl = Create("TextLabel", {
			LayoutOrder = 2,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Text = "Discord",
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = Color3.fromRGB(238, 241, 255),
			Parent = DiscordBtn,
		})
		telemetry.discordBtn = DiscordBtn
		--// fusion: our build carries no invite
		DiscordBtn.Visible = false
		DiscordBtn.InputBegan:Connect(function(input)
			if IsPointerDown(input) then
				ClaimPointer(input)
			end
		end)
		DiscordBtn.MouseEnter:Connect(function()
			Tween(DiscordBtn, Easing.Fast, { BackgroundTransparency = 0.56 })
			Tween(DiscordStroke, Easing.Fast, { Transparency = 0.15 })
			Tween(DiscordScale, Easing.Spring, { Scale = 1.04 })
		end)
		DiscordBtn.MouseLeave:Connect(function()
			Tween(DiscordBtn, Easing.Fast, { BackgroundTransparency = 0.72 })
			Tween(DiscordStroke, Easing.Fast, { Transparency = 0.42 })
			Tween(DiscordScale, Easing.Fast, { Scale = 1 })
		end)
		DiscordBtn.Activated:Connect(function()
			DiscordScale.Scale = 0.93
			Tween(DiscordScale, Easing.Spring, { Scale = 1 })
			--// fusion: nothing to copy
			DiscordLbl.Text = "Copied!"
			Tween(DiscordStroke, Easing.Fast, { Color = StaticColors.OnlineGreen, Transparency = 0.1 })
			task.delay(1.3, function()
				if DiscordLbl.Parent then
					DiscordLbl.Text = "Discord"
					Tween(DiscordStroke, Easing.Fast, { Color = Color3.fromRGB(132, 144, 255), Transparency = 0.42 })
				end
			end)
			Window:Notify({
				Title = "monterey",
				Text = "",
				Duration = 3,
			})
		end)
	end

	local SearchBox = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -162, 0.5, 0),
		Size = UDim2.fromOffset(124, 26),
		BackgroundColor3 = ActiveTheme.ElementBg,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Parent = TopBar,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
	})
	local SearchInput
	do
		local SearchStroke = Create("UIStroke", {
			Color = ActiveTheme.Border,
			Thickness = 1,
			Transparency = 0.4,
			Parent = SearchBox,
		})
		local SearchIcon = CreateVectorIcon(SearchBox, "search", StaticColors.TextMuted)
		SearchIcon.Root.Position = UDim2.new(0, 12, 0.5, 0)
		SearchInput = Create("TextBox", {
			Size = UDim2.new(1, -26, 1, 0),
			Position = UDim2.fromOffset(24, 0),
			BackgroundTransparency = 1,
			Text = "",
			PlaceholderText = "Search...",
			PlaceholderColor3 = StaticColors.TextMuted,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			TextColor3 = StaticColors.TextPrimary,
			Parent = SearchBox,
		})
		SearchInput.InputBegan:Connect(function(input)
			if IsPointerDown(input) then
				ClaimPointer(input)
			end
		end)
		SearchInput.Focused:Connect(function()
			Tween(SearchBox, Easing.Spring, { Size = UDim2.fromOffset(156, 26) })
			Tween(SearchStroke, Easing.Fast, { Color = ActiveTheme.Accent, Transparency = 0.12 })
			SearchIcon.SetColor(ActiveTheme.Accent, true)
			Tween(SearchIcon.Scale, Easing.Spring, { Scale = 1.15 })
		end)
		SearchInput.FocusLost:Connect(function()
			Tween(SearchBox, Easing.Smooth, { Size = UDim2.fromOffset(124, 26) })
			Tween(SearchStroke, Easing.Fast, { Color = ActiveTheme.Border, Transparency = 0.4 })
			SearchIcon.SetColor(StaticColors.TextMuted, true)
			Tween(SearchIcon.Scale, Easing.Fast, { Scale = 1 })
		end)
		SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
			if SearchInput:IsFocused() then
				SearchIcon.Scale.Scale = 1.28
				Tween(SearchIcon.Scale, Easing.Spring, { Scale = 1.15 })
				SearchStroke.Transparency = 0.02
				Tween(SearchStroke, Easing.Fast, { Transparency = 0.14 })
			end
		end)
		OnThemeUpdate(function()
			Tween(SearchBox, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg })
			Tween(SearchStroke, Easing.Fast, { Color = ActiveTheme.Border })
		end)
	end

	local StatsPill = Create("Frame", {
		Name = "StatsPill",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(142, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = ActiveTheme.ElementBg,
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		Visible = showHeaderStats,
		Parent = TopBar,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
		Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	do
		local StatsPillStroke = Create("UIStroke", {
			Color = ActiveTheme.Border,
			Thickness = 1,
			Transparency = 0.4,
			Parent = StatsPill,
		})
		OnThemeUpdate(function()
			Tween(StatsPill, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg })
			Tween(StatsPillStroke, Easing.Fast, { Color = ActiveTheme.Border })
		end)
	end

	local StatsDot = Create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = StaticColors.OnlineGreen,
		BorderSizePixel = 0,
		Parent = StatsPill,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})

	local StatsText = Create("TextLabel", {
		LayoutOrder = 2,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = "60 FPS  |  0 ms",
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		TextColor3 = StaticColors.TextSecondary,
		Parent = StatsPill,
	})

	local TopDivider = Create("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.fromOffset(0, 46),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.42,
		BorderSizePixel = 0,
		Parent = ContentArea,
	})
	do
		local TopDividerGrad = Create("UIGradient", {
			Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary),
			Rotation = 0,
			Parent = TopDivider,
		})
		OnThemeUpdate(function()
			TopDividerGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
		end)
	end

	local PagesContainer = Create("Frame", {
		Size = UDim2.new(1, 0, 1, -47),
		Position = UDim2.fromOffset(0, 47),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = ContentArea,
	})

	local ResizeHandle = Create("TextButton", {
		Name = "ResizeHandle",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -3, 1, -3),
		Size = UDim2.fromOffset(22, 22),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 20,
		Parent = ClipGroup,
	})

	do
		local GripLine1 = Create("Frame", {
			Size = UDim2.fromOffset(12, 2),
			Position = UDim2.fromOffset(6, 13),
			Rotation = -45,
			BackgroundColor3 = StaticColors.TextMuted,
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			Parent = ResizeHandle,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		local GripLine2 = Create("Frame", {
			Size = UDim2.fromOffset(7, 2),
			Position = UDim2.fromOffset(11, 15),
			Rotation = -45,
			BackgroundColor3 = StaticColors.TextMuted,
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			Parent = ResizeHandle,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		ResizeHandle.MouseEnter:Connect(function()
			Tween(GripLine1, Easing.Fast, { BackgroundColor3 = ActiveTheme.Accent, BackgroundTransparency = 0.1 })
			Tween(GripLine2, Easing.Fast, { BackgroundColor3 = ActiveTheme.AccentSecondary, BackgroundTransparency = 0.1 })
		end)
		ResizeHandle.MouseLeave:Connect(function()
			Tween(GripLine1, Easing.Fast, { BackgroundColor3 = StaticColors.TextMuted, BackgroundTransparency = 0.35 })
			Tween(GripLine2, Easing.Fast, { BackgroundColor3 = StaticColors.TextMuted, BackgroundTransparency = 0.35 })
		end)
	end



	local telemetryListeners = {}
	local privacyListeners = {}
	local searchableEntries = {}

	local lastSearchQuery = ""
	SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
		local q = string.lower(SearchInput.Text)
		if q == lastSearchQuery then
			return
		end
		lastSearchQuery = q
		for _, entry in ipairs(searchableEntries) do
			local nextVis = (q == "") or (string.find(entry.SearchKey, q, 1, true) ~= nil)
			if entry.Element.Visible ~= nextVis then
				entry.Element.Visible = nextVis
			end
		end
	end)

	task.spawn(function()
		if not Players or GetPlayerUserId() <= 0 then
			return
		end
		local thumbOk, thumb = pcall(function()
			return Players:GetUserThumbnailAsync(
				GetPlayerUserId(),
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size100x100
			)
		end)
		if thumbOk and thumb and Avatar.Parent then
			Avatar.Image = thumb
		end
	end)

	local telemetryPayload = {
		fps = 60,
		minFPS = 60,
		avgFPS = 60,
		maxFPS = 60,
		ping = 0,
		minPing = 0,
		avgPing = 0,
		maxPing = 0,
		fpsHistory = telemetry.fpsHistory,
		pingHistory = telemetry.pingHistory,
		players = "1/1",
		session = "0s",
		gameName = gameName,
		gameIconUrl = gameIconUrl,
	}

	telemetry.playerCount = #Players:GetPlayers()
	telemetry.playersStr = string.format("%d/%d", telemetry.playerCount, Players.MaxPlayers)
	TrackConn(Players.PlayerAdded:Connect(function()
		telemetry.playerCount += 1
		telemetry.playersStr = string.format("%d/%d", telemetry.playerCount, Players.MaxPlayers)
	end))
	TrackConn(Players.PlayerRemoving:Connect(function()
		telemetry.playerCount = math.max(0, telemetry.playerCount - 1)
		telemetry.playersStr = string.format("%d/%d", telemetry.playerCount, Players.MaxPlayers)
	end))

	local function FlushTelemetry(nowTime)
		local now = nowTime or os.clock()
		telemetryPayload.fps = currentFPS
		telemetryPayload.minFPS = (telemetry.minFPS == 999) and currentFPS or telemetry.minFPS
		telemetryPayload.avgFPS = math.round(telemetry.fpsSum / math.max(1, telemetry.fpsSamples))
		telemetryPayload.maxFPS = telemetry.maxFPS
		telemetryPayload.ping = currentPing
		telemetryPayload.minPing = (telemetry.minPing == 9999) and currentPing or telemetry.minPing
		telemetryPayload.avgPing = math.round(telemetry.pingSum / math.max(1, telemetry.pingSamples))
		telemetryPayload.maxPing = telemetry.maxPing
		telemetryPayload.fpsHistory = telemetry.fpsHistory
		telemetryPayload.pingHistory = telemetry.pingHistory
		telemetryPayload.players = telemetry.playersStr
		local secNow = math.floor(now - telemetry.sessionStart)
		if secNow ~= telemetry.lastSessionSec then
			telemetry.lastSessionSec = secNow
			telemetryPayload.session = FormatDuration(secNow)
		end
		telemetryPayload.gameName = gameName
		telemetryPayload.gameIconUrl = gameIconUrl
		for _, fn in ipairs(telemetryListeners) do
			fn(telemetryPayload)
		end
	end

	task.spawn(function()
		local pingStatItem = nil
		pcall(function()
			local net = Stats:FindFirstChild("Network")
			local items = net and net:FindFirstChild("ServerStatsItem")
			pingStatItem = items and items:FindFirstChild("Data Ping")
		end)
		local lastDrawnFPS = -1
		local lastDrawnPing = -1
		local lastWmFPS = -1
		local lastWmPing = -1

		while alive do
			task.wait(0.10)
			if not alive then
				break
			end

			local now = os.clock()
			local dt = math.max(0.03, now - telemetry.lastSampleTime)
			local instFps = telemetry.smoothDt > 0 and math.max(1, math.round(1 / telemetry.smoothDt)) or math.max(1, math.round(telemetry.frameCount / dt))
			currentFPS = instFps
			telemetry.frameCount = 0
			telemetry.lastSampleTime = now

			if not pingStatItem then
				pcall(function()
					local net = Stats:FindFirstChild("Network")
					local items = net and net:FindFirstChild("ServerStatsItem")
					pingStatItem = items and items:FindFirstChild("Data Ping")
				end)
			end
			local rawPing = nil
			if pingStatItem then
				local ok, val = pcall(pingStatItem.GetValue, pingStatItem)
				if ok and type(val) == "number" then
					rawPing = val
				end
			end
			if rawPing ~= nil then
				currentPing = math.max(0, math.round(rawPing))
			else
				currentPing = LocalPlayer and math.max(0, math.round(LocalPlayer:GetNetworkPing() * 1000)) or 0
			end

			if currentFPS < telemetry.minFPS then
				telemetry.minFPS = currentFPS
			end
			if currentFPS > telemetry.maxFPS then
				telemetry.maxFPS = currentFPS
			end
			telemetry.fpsSum += currentFPS
			telemetry.fpsSamples += 1

			if currentPing < telemetry.minPing then
				telemetry.minPing = currentPing
			end
			if currentPing > telemetry.maxPing then
				telemetry.maxPing = currentPing
			end
			telemetry.pingSum += currentPing
			telemetry.pingSamples += 1

			local fHist = telemetry.fpsHistory
			if #fHist >= 12 then
				table.move(fHist, 2, 12, 1)
				fHist[12] = currentFPS
			else
				fHist[#fHist + 1] = currentFPS
			end
			local pHist = telemetry.pingHistory
			if #pHist >= 12 then
				table.move(pHist, 2, 12, 1)
				pHist[12] = currentPing
			else
				pHist[#pHist + 1] = currentPing
			end

			if isWindowOpen and not isMinimized and StatsPill.Visible and (currentFPS ~= lastDrawnFPS or currentPing ~= lastDrawnPing) then
				lastDrawnFPS = currentFPS
				lastDrawnPing = currentPing
				local statusColor = StaticColors.OnlineGreen
				if currentFPS < 25 or currentPing > 180 then
					statusColor = StaticColors.BadRed
				elseif currentFPS < 45 or currentPing > 95 then
					statusColor = StaticColors.WarnYellow
				end
				StatsDot.BackgroundColor3 = statusColor
				StatsText.Text = string.format("%d FPS  |  %d ms", currentFPS, currentPing)
			end
			if WatermarkFrame.Visible and (currentFPS ~= lastWmFPS or currentPing ~= lastWmPing) then
				lastWmFPS = currentFPS
				lastWmPing = currentPing
				UpdateWatermarkText()
			end

			if isWindowOpen and not isMinimized and activeTabName == "Home" then
				FlushTelemetry(now)
			end
		end
	end)

	local tabs = {}
	local activeTabName = ""

	local function GetScreenBounds()
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local scaledX = (vp.X - 24) / userUIScale
		local scaledY = (vp.Y - 64) / userUIScale
		return math.max(320, scaledX), math.max(240, scaledY)
	end

	local function ApplyWindowLayout(animate, targetWOverride, targetHOverride)
		local maxW, maxH = GetScreenBounds()
		local w = targetWOverride or (isMaximized and maxW or math.clamp(customWidth, 320, maxW))
		local h = targetHOverride or (isMaximized and maxH or math.clamp(customHeight, 240, maxH))

		if isMinimized then
			h = 46
		end

		local isCompact = w < 580
		local sidebarW = isCompact and 136 or 200

		local showBody = not isMinimized
		BrandHeader.Visible = showBody
		TabList.Visible = showBody
		UserFooter.Visible = showBody
		TopDivider.Visible = showBody
		PagesContainer.Visible = showBody
		ResizeHandle.Visible = showBody

		if animate then
			Tween(MainFrame, Easing.Smooth, { Size = UDim2.fromOffset(w, h) })
			Tween(Sidebar, Easing.Smooth, { Size = UDim2.new(0, sidebarW, 1, 0) })
			Tween(SidebarDivider, Easing.Smooth, { Position = UDim2.fromOffset(sidebarW, 0) })
			Tween(ContentArea, Easing.Smooth, {
				Size = UDim2.new(1, -(sidebarW + 1), 1, 0),
				Position = UDim2.fromOffset(sidebarW + 1, 0),
			})
		else
			MainFrame.Size = UDim2.fromOffset(w, h)
			Sidebar.Size = UDim2.new(0, sidebarW, 1, 0)
			SidebarDivider.Position = UDim2.fromOffset(sidebarW, 0)
			ContentArea.Size = UDim2.new(1, -(sidebarW + 1), 1, 0)
			ContentArea.Position = UDim2.fromOffset(sidebarW + 1, 0)
		end

		SearchBox.Visible = (not isCompact) and (not isMinimized)
		if telemetry.discordBtn then
			telemetry.discordBtn.Visible = not isCompact
		end
		if telemetry.topBarLeft then
			telemetry.topBarLeft.Size = isCompact and UDim2.new(1, -150, 1, 0) or UDim2.new(1, -306, 1, 0)
		end

		if lastCompactState ~= isCompact then
			lastCompactState = isCompact
			for _, t in ipairs(tabs) do
				if not t.SingleColumn then
					if isCompact then
						t.PageLayout.FillDirection = Enum.FillDirection.Vertical
						t.LeftCol.Size = UDim2.new(1, 0, 0, 0)
						t.RightCol.Size = UDim2.new(1, 0, 0, 0)
					else
						t.PageLayout.FillDirection = Enum.FillDirection.Horizontal
						t.LeftCol.Size = UDim2.new(0.5, -6, 0, 0)
						t.RightCol.Size = UDim2.new(0.5, -6, 0, 0)
					end
				end
			end
		end
	end

	local function SetWindowVisible(visible)
		if isWindowOpen == visible then
			return
		end
		isWindowOpen = visible
		if visible then
			MainFrame.Visible = true
			WindowScale.Scale = 0.90 * userUIScale
			ClipGroup.GroupTransparency = 1
			Tween(WindowScale, Easing.Pop, { Scale = userUIScale })
			Tween(ClipGroup, Easing.Smooth, { GroupTransparency = 0 })
			if activeTabName == "Home" then
				FlushTelemetry()
			end
			if not IsTouchDevice then
				CircleToggleBtn.Visible = false
			end
		else
			Tween(WindowScale, Easing.Fast, { Scale = 0.90 * userUIScale })
			local fadeOut = Tween(ClipGroup, Easing.Fast, { GroupTransparency = 1 })
			fadeOut.Completed:Once(function()
				if not isWindowOpen then
					MainFrame.Visible = false
				end
			end)
			CircleToggleBtn.Visible = true
			CircleScale.Scale = 0.6
			Tween(CircleScale, Easing.Pop, { Scale = 1 })
		end
	end

	do
		local moved = false
		CircleToggleBtn.InputBegan:Connect(function(input)
			if not IsPointerDown(input) then
				return
			end
			moved = false
			local dragStart = input.Position
			local startPos = CircleToggleBtn.Position
			Tween(CircleScale, Easing.Fast, { Scale = 0.93 })
			StartPointerDrag(input, function(moveInput)
				local delta = moveInput.Position - dragStart
				if delta.Magnitude > 3 then
					moved = true
					smoothGlides.Circle = {
						Obj = CircleToggleBtn,
						TargetPos = UDim2.new(
							startPos.X.Scale,
							startPos.X.Offset + delta.X,
							startPos.Y.Scale,
							startPos.Y.Offset + delta.Y
						),
					}
				end
			end, function()
				Tween(CircleScale, Easing.Spring, { Scale = 1 })
			end, true)
		end)
		CircleToggleBtn.Activated:Connect(function()
			if not moved then
				CircleScale.Scale = 0.86
				Tween(CircleScale, Easing.Spring, { Scale = 1 })
				SetWindowVisible(not isWindowOpen)
			end
		end)
	end

	MakeDot("close", 12, function()
		SetWindowVisible(false)
	end)

	MakeDot("min", 40, function()
		isMinimized = not isMinimized
		ApplyWindowLayout(true)
	end)

	MakeDot("max", 68, function()
		isMinimized = false
		isMaximized = not isMaximized
		ApplyWindowLayout(true)
	end)

	local function BeginWindowDrag(input)
		if not IsPointerDown(input) then
			return
		end
		if claimedInput == input or activePointerInput ~= nil or UserInputService:GetFocusedTextBox() ~= nil then
			return
		end
		local touchInPages = IsTouchDevice and IsInsideGuiObject(PagesContainer, input.Position)
		local dragStart = input.Position
		local startPos = MainFrame.Position
		local draggingWindow = false
		local dropShadow = MainFrame:FindFirstChild("DropShadow")

		StartPointerDrag(input, function(moveInput)
			if claimedInput == input or UserInputService:GetFocusedTextBox() ~= nil then
				if draggingWindow then
					Tween(MainStroke, Easing.Fast, { Transparency = 0.12 })
					Tween(WindowScale, Easing.Spring, { Scale = userUIScale })
					if dropShadow then
						Tween(dropShadow, Easing.Smooth, { Size = UDim2.new(1, 44, 1, 44), ImageTransparency = 0.45 })
					end
				end
				activePointerInput = nil
				activeMoveCallback = nil
				activeEndCallback = nil
				return
			end
			local delta = moveInput.Position - dragStart
			if not draggingWindow then
				if delta.Magnitude <= 4 then
					return
				end
				if touchInPages and math.abs(delta.Y) > math.abs(delta.X) then
					activePointerInput = nil
					activeMoveCallback = nil
					activeEndCallback = nil
					return
				end
				draggingWindow = true
				Tween(MainStroke, Easing.Fast, { Transparency = 0.02 })
				Tween(WindowScale, Easing.Fast, { Scale = 0.985 * userUIScale })
				if dropShadow then
					Tween(dropShadow, Easing.Fast, { Size = UDim2.new(1, 56, 1, 56), ImageTransparency = 0.28 })
				end
			end
			smoothGlides.Main = {
				Obj = MainFrame,
				TargetPos = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				),
			}
		end, function()
			if draggingWindow then
				Tween(MainStroke, Easing.Fast, { Transparency = 0.12 })
				Tween(WindowScale, Easing.Spring, { Scale = userUIScale })
				if dropShadow then
					Tween(dropShadow, Easing.Smooth, { Size = UDim2.new(1, 44, 1, 44), ImageTransparency = 0.45 })
				end
			end
		end, false)
	end



	ResizeHandle.InputBegan:Connect(function(input)
		if not IsPointerDown(input) or isMinimized then
			return
		end
		isMaximized = false
		local dragStart = input.Position
		local startW = MainFrame.Size.X.Offset
		local startH = MainFrame.Size.Y.Offset
		local startPos = MainFrame.Position
		local maxW, maxH = GetScreenBounds()
		Tween(MainStroke, Easing.Fast, { Transparency = 0.02 })

		local lastResizeRelayout = 0
		StartPointerDrag(input, function(moveInput)
			local delta = (moveInput.Position - dragStart) / userUIScale
			local newW = math.clamp(math.floor(startW + delta.X + 0.5), 320, maxW)
			local newH = math.clamp(math.floor(startH + delta.Y + 0.5), 240, maxH)
			customWidth = newW
			customHeight = newH

			local dW = (newW - startW) * userUIScale
			local dH = (newH - startH) * userUIScale
			smoothGlides.Main = {
				Obj = MainFrame,
				TargetPos = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + dW * 0.5,
					startPos.Y.Scale,
					startPos.Y.Offset + dH * 0.5
				),
				TargetSize = UDim2.fromOffset(newW, newH),
			}
			local tNow = os.clock()
			if tNow - lastResizeRelayout >= 0.03 then
				lastResizeRelayout = tNow
				ApplyWindowLayout(false, newW, newH)
			end
		end, function()
			ApplyWindowLayout(false, customWidth, customHeight)
			Tween(MainStroke, Easing.Fast, { Transparency = 0.12 })
		end, true)
	end)

	local camConn = nil
	local function HookCameraResize()
		if camConn and camConn.Connected then
			camConn:Disconnect()
		end
		local cam = workspace.CurrentCamera
		if cam then
			camConn = TrackConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				ApplyWindowLayout(false)
			end))
		end
	end
	HookCameraResize()
	TrackConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(HookCameraResize))

	TrackConn(UserInputService.InputBegan:Connect(function(input)
		if IsPointerDown(input) then
			if isWindowOpen and MainFrame.Visible and IsInsideGuiObject(MainFrame, input.Position) then
				if not ((not isMinimized and ResizeHandle.Visible and IsInsideGuiObject(ResizeHandle, input.Position))
					or (WatermarkFrame.Visible and IsInsideGuiObject(WatermarkFrame, input.Position))
					or (KeybindListFrame.Visible and IsInsideGuiObject(KeybindListFrame, input.Position))
					or (CircleToggleBtn.Visible and IsInsideGuiObject(CircleToggleBtn, input.Position))
					or IsInsideGuiObject(SearchBox, input.Position)) then
					BeginWindowDrag(input)
				end
			end
			return
		end
		if telemetry.pendingBindCapture then
			if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
				local cb = telemetry.pendingBindCapture
				telemetry.pendingBindCapture = nil
				cb(input.KeyCode)
				task.delay(0.15, function()
					isListeningKeybind = false
				end)
			end
			return
		end
		if isListeningKeybind or introPlaying then
			return
		end
		if UserInputService:GetFocusedTextBox() ~= nil then
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode == toggleKey then
				SetWindowVisible(not isWindowOpen)
			end
			for _, entry in ipairs(keybindItems) do
				if typeof(entry.Key) == "EnumItem" and input.KeyCode == entry.Key and entry.SetActive then
					if entry.Mode == "Hold" then
						entry.SetActive(true)
					else
						entry.SetActive(not entry.Active)
					end
				end
			end
		end
	end))

	TrackConn(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Keyboard then
			for _, entry in ipairs(keybindItems) do
				if entry.Mode == "Hold" and typeof(entry.Key) == "EnumItem" and input.KeyCode == entry.Key and entry.SetActive then
					entry.SetActive(false)
				end
			end
		end
	end))

	local ConfigRegistry = {}
	local SavedConfigs = {}

	local function LoadConfigsFromStorage()
		local attr = LocalPlayer and LocalPlayer:GetAttribute("MontereyFusion_ConfigsJSON") or nil
		if type(attr) == "string" and attr ~= "" then
			local ok, decoded = pcall(function()
				return HttpService:JSONDecode(attr)
			end)
			if ok and type(decoded) == "table" then
				SavedConfigs = decoded
			end
		end
		if type(env.isfolder) == "function" and type(env.listfiles) == "function" and type(env.readfile) == "function" then
			pcall(function()
				if env.isfolder(ConfigFolderPath) then
					for _, path in ipairs(env.listfiles(ConfigFolderPath)) do
						if string.sub(path, -5) == ".json" then
							local name = string.match(path, "([^/\\]+)%.json$")
							if name then
								local ok, data = pcall(function()
									return HttpService:JSONDecode(env.readfile(path))
								end)
								if ok and type(data) == "table" then
									SavedConfigs[name] = data
								end
							end
						end
					end
				end
			end)
		end
	end
	LoadConfigsFromStorage()

	local function PersistAllConfigs()
		local okJson, encoded = pcall(function()
			return HttpService:JSONEncode(SavedConfigs)
		end)
		if okJson and type(encoded) == "string" then
			if LocalPlayer then
				LocalPlayer:SetAttribute("MontereyFusion_ConfigsJSON", encoded)
			end
		end
	end

	local Window = {}

	function Window:SaveConfig(name)
		if not name or name == "" then
			name = "default"
		end
		local payload = {}
		for flag, item in pairs(ConfigRegistry) do
			payload[flag] = SerializeValue(item.Get())
		end
		SavedConfigs[name] = payload
		PersistAllConfigs()

		if type(env.writefile) == "function" then
			pcall(function()
				if type(env.isfolder) == "function" and type(env.makefolder) == "function" then
					if not env.isfolder(RootFolderName) then
						env.makefolder(RootFolderName)
					end
					if not env.isfolder(ConfigFolderPath) then
						env.makefolder(ConfigFolderPath)
					end
				end
				env.writefile(ConfigFolderPath .. "/" .. name .. ".json", HttpService:JSONEncode(payload))
			end)
		end
	end

	function Window:LoadConfig(name)
		local payload = SavedConfigs[name]
		if type(payload) ~= "table" then
			return false
		end
		for flag, raw in pairs(payload) do
			local item = ConfigRegistry[flag]
			if item and item.Set then
				pcall(function()
					item.Set(DeserializeValue(raw))
				end)
			end
		end
		return true
	end

	function Window:DeleteConfig(name)
		SavedConfigs[name] = nil
		PersistAllConfigs()
		if type(env.delfile) == "function" and type(env.isfile) == "function" then
			pcall(function()
				local path = ConfigFolderPath .. "/" .. name .. ".json"
				if env.isfile(path) then
					env.delfile(path)
				end
			end)
		end
	end

	function Window:GetConfigNames()
		local list = {}
		for k in pairs(SavedConfigs) do
			table.insert(list, k)
		end
		table.sort(list)
		if #list == 0 then
			table.insert(list, "default")
		end
		return list
	end

	function Window:SetPrivacy(hideName, hideAvatar)
		privacyHideName = hideName
		privacyHideAvatar = hideAvatar
		wmPrivacyHide = hideName
		FooterNameLabel.Text = hideName and "Hidden User" or GetPlayerDisplayName()
		Avatar.ImageTransparency = hideAvatar and 1 or 0
		UpdateWatermarkText()
		for _, fn in ipairs(privacyListeners) do
			fn(hideName, hideAvatar)
		end
	end

	function Window:SetTheme(presetName)
		local preset = ThemePresets[presetName]
		if not preset then
			return
		end
		for k, v in pairs(preset) do
			ActiveTheme[k] = v
		end
		for _, fn in ipairs(themeCallbacks) do
			fn()
		end
		FireGlobalThemeUpdate(ActiveTheme)
	end

	function Window:SetAccentColor(color)
		ActiveTheme.Accent = color
		ActiveTheme.AccentSecondary = color:Lerp(Color3.new(0, 0, 0), 0.44)
		ActiveTheme.BorderLight = color:Lerp(ActiveTheme.WindowBg, 0.25)
		local brightness = color.R * 0.299 + color.G * 0.587 + color.B * 0.114
		ActiveTheme.AccentText = (brightness > 0.58) and Color3.fromRGB(20, 20, 24) or Color3.fromRGB(255, 255, 255)
		for _, fn in ipairs(themeCallbacks) do
			fn()
		end
		FireGlobalThemeUpdate(ActiveTheme)
	end

	function Window:SetGlassTransparency(alpha)
		baseGlassAlpha = math.clamp(alpha, 0.05, 0.78)
		WindowBgLayer.BackgroundTransparency = baseGlassAlpha
		Sidebar.BackgroundTransparency = math.clamp(baseGlassAlpha + 0.14, 0.1, 0.85)
	end

	function Window:SetCornerRadius(px)
		local r = UDim.new(0, math.clamp(math.round(px), 4, 22))
		MainCorner.CornerRadius = r
		ClipCorner.CornerRadius = r
	end

	function Window:SetUIScale(scale)
		userUIScale = math.clamp(scale, 0.7, 1.35)
		if isWindowOpen then
			Tween(WindowScale, Easing.Smooth, { Scale = userUIScale })
		end
		ApplyWindowLayout(false)
	end

	function Window:SetSize(width, height)
		local maxW, maxH = GetScreenBounds()
		customWidth = math.clamp(width, 320, maxW)
		customHeight = math.clamp(height, 240, maxH)
		isMaximized = false
		isMinimized = false
		ApplyWindowLayout(true)
	end

	function Window:SetToggleKey(key)
		toggleKey = key
	end

	function Window:SetStatsVisible(visible)
		StatsPill.Visible = visible
	end

	function Window:SetWatermarkVisible(visible)
		showWatermark = visible == true
		if not introPlaying then
			WatermarkFrame.Visible = showWatermark
		end
	end

	function Window:SetWatermarkNameVisible(visible)
		showWatermarkName = visible == true
		UpdateWatermarkText()
	end

	function Window:SetKeybindListVisible(visible)
		local nextVal = visible == true
		if showKeybindList == nextVal then
			return
		end
		showKeybindList = nextVal
		if not introPlaying then
			KeybindListFrame.Visible = showKeybindList
		end
		if showKeybindList then
			RefreshKeybindList()
		end
		for _, fn in ipairs(kbOverlayListeners) do
			fn(showKeybindList)
		end
	end

	function Window:OnKeybindOverlayChanged(fn)
		table.insert(kbOverlayListeners, fn)
	end

	function Window:Destroy()
		manualDestroy = true
		ScreenGui:Destroy()
		if rootMount and rootMount.Parent then
			rootMount:Destroy()
		end
	end

	local function SelectTab(targetName)
		if activeTabName == targetName then
			return
		end
		activeTabName = targetName

		TopBarTitle.TextTransparency = 1
		TopBarTitle.Position = UDim2.fromOffset(8, 0)
		TopBarTitle.Text = targetName
		Tween(TopBarTitle, Easing.Smooth, {
			TextTransparency = 0,
			Position = UDim2.fromOffset(16, 0),
		})

		for _, t in ipairs(tabs) do
			local active = (t.Name == targetName)
			if active then
				t.Page.Visible = true
				t.Page.Position = UDim2.fromOffset(0, 14)
				Tween(t.Page, Easing.Glide, { Position = UDim2.fromOffset(0, 0) })
				if t.Cards then
					for idx, cardScale in ipairs(t.Cards) do
						cardScale.Scale = 0.96
						task.delay((idx - 1) * 0.03, function()
							if cardScale.Parent and activeTabName == targetName then
								Tween(cardScale, Easing.Spring, { Scale = 1 })
							end
						end)
					end
				end
				Tween(t.Button, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg, BackgroundTransparency = 0.18 })
				Tween(t.BtnStroke, Easing.Fast, { Transparency = 0.35 })
				Tween(t.Indicator, Easing.Spring, { Size = UDim2.fromOffset(3, 18), BackgroundTransparency = 0 })
				Tween(t.Inner, Easing.Smooth, { Position = UDim2.fromOffset(6, 0) })
				Tween(t.Label, Easing.Fast, { TextColor3 = StaticColors.TextPrimary })
				t.IconCtrl.SetColor(ActiveTheme.Accent, true)
				t.IconCtrl.Scale.Scale = 0.80
				Tween(t.IconCtrl.Scale, Easing.Pop, { Scale = 1.12 })
			else
				t.Page.Visible = false
				Tween(t.Button, Easing.Fast, { BackgroundTransparency = 1 })
				Tween(t.BtnStroke, Easing.Fast, { Transparency = 1 })
				Tween(t.Indicator, Easing.Fast, { Size = UDim2.fromOffset(3, 0), BackgroundTransparency = 1 })
				Tween(t.Inner, Easing.Smooth, { Position = UDim2.fromOffset(0, 0) })
				Tween(t.Label, Easing.Fast, { TextColor3 = StaticColors.TextSecondary })
				t.IconCtrl.SetColor(StaticColors.TextSecondary, true)
				Tween(t.IconCtrl.Scale, Easing.Fast, { Scale = 1 })
			end
		end

		if targetName == "Home" then
			FlushTelemetry()
		end
	end

	GearBtn.Activated:Connect(function()
		GearIcon.Root.Rotation = 0
		Tween(GearIcon.Root, Easing.Smooth, { Rotation = 360 })
		Tween(GearIcon.Scale, Easing.Pop, { Scale = 1.24 })
		task.delay(0.18, function()
			if GearIcon.Scale.Parent then
				Tween(GearIcon.Scale, Easing.Fast, { Scale = 1 })
			end
		end)
		for _, t in ipairs(tabs) do
			if string.lower(t.Name) == "settings" then
				SelectTab(t.Name)
				break
			end
		end
	end)

	function Window:Notify(opts)
		if introPlaying then
			table.insert(pendingNotifyQueue, opts)
			return
		end
		local duration = opts.Duration or 3.5

		local Wrapper = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 70),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			Parent = NotifyContainer,
		}, {
			Create("UIPadding", {
				PaddingTop = UDim.new(0, 2),
				PaddingBottom = UDim.new(0, 2),
				PaddingLeft = UDim.new(0, 2),
				PaddingRight = UDim.new(0, 2),
			}),
		})

		local Toast = Create("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.fromOffset(300, 0),
			BackgroundColor3 = ActiveTheme.CardBg,
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = Wrapper,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
		})
		local ToastStroke = Create("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 1.1,
			Transparency = 0.28,
			Parent = Toast,
		})
		Create("UIGradient", {
			Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary),
			Rotation = 20,
			Parent = ToastStroke,
		})

		Create("TextLabel", {
			Size = UDim2.new(1, -24, 0, 18),
			Position = UDim2.fromOffset(12, 8),
			BackgroundTransparency = 1,
			Text = opts.Title,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = StaticColors.TextPrimary,
			Parent = Toast,
		})

		Create("TextLabel", {
			Size = UDim2.new(1, -24, 0, 24),
			Position = UDim2.fromOffset(12, 26),
			BackgroundTransparency = 1,
			Text = opts.Text,
			Font = Enum.Font.Gotham,
			TextSize = 11,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextColor3 = StaticColors.TextSecondary,
			Parent = Toast,
		})

		local ProgressTrack = Create("Frame", {
			Size = UDim2.new(1, -24, 0, 3),
			Position = UDim2.new(0, 12, 1, -8),
			BackgroundColor3 = ActiveTheme.ElementBg,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			Parent = Toast,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})

		local ProgressBar = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.02,
			BorderSizePixel = 0,
			Parent = ProgressTrack,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
			Create("UIGradient", { Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary) }),
		})

		Tween(Toast, Easing.Pop, { Position = UDim2.fromOffset(0, 0) })
		PlayTween(ProgressBar, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) })

		task.delay(duration, function()
			if not Toast.Parent then
				return
			end
			local out = Tween(Toast, Easing.Smooth, { Position = UDim2.fromOffset(300, 0) })
			out.Completed:Once(function()
				if Wrapper.Parent then
					local shrink = Tween(Wrapper, Easing.Fast, { Size = UDim2.new(1, 0, 0, 0) })
					shrink.Completed:Once(function()
						Wrapper:Destroy()
					end)
				end
			end)
		end)
	end

	function Window:CreateTab(tabName, iconName, singleColumn)
		local TabButton = Create("TextButton", {
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = ActiveTheme.ElementBg,
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = TabList,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
		})

		local BtnStroke = Create("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 1,
			Transparency = 1,
			Parent = TabButton,
		})
		local BtnStrokeGrad = Create("UIGradient", {
			Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary),
			Rotation = 15,
			Parent = BtnStroke,
		})

		local Indicator = Create("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 4, 0.5, 0),
			Size = UDim2.fromOffset(3, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Parent = TabButton,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		local IndGrad = Create("UIGradient", {
			Color = ColorSequence.new(ActiveTheme.Accent, ActiveTheme.AccentSecondary),
			Rotation = 90,
			Parent = Indicator,
		})

		local Inner = Create("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Parent = TabButton,
		})

		local IconCtrl = CreateVectorIcon(Inner, iconName or "dot", StaticColors.TextSecondary)

		local NameLabel = Create("TextLabel", {
			Size = UDim2.new(1, -42, 1, 0),
			Position = UDim2.fromOffset(38, 0),
			BackgroundTransparency = 1,
			Text = tabName,
			Font = Enum.Font.GothamMedium,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextColor3 = StaticColors.TextSecondary,
			Parent = Inner,
		})

		local Page = Create("ScrollingFrame", {
			Name = tabName .. "Page",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = ActiveTheme.BorderLight,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			Visible = false,
			Parent = PagesContainer,
		}, {
			Create("UIPadding", {
				PaddingTop = UDim.new(0, 12),
				PaddingBottom = UDim.new(0, 14),
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
			}),
		})

		local PageLayout = Create("UIListLayout", {
			FillDirection = singleColumn and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = Page,
		})

		local LeftColumn = Create("Frame", {
			Name = "LeftColumn",
			LayoutOrder = 1,
			Size = singleColumn and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -6, 0, 0),
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Parent = Page,
		}, {
			Create("UIListLayout", {
				Padding = UDim.new(0, 12),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})

		local RightColumn = Create("Frame", {
			Name = "RightColumn",
			LayoutOrder = 2,
			Size = singleColumn and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -6, 0, 0),
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Visible = not singleColumn,
			Parent = Page,
		}, {
			Create("UIListLayout", {
				Padding = UDim.new(0, 12),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})

		OnThemeUpdate(function()
			local tri = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
			IndGrad.Color = tri
			BtnStrokeGrad.Color = tri
			Page.ScrollBarImageColor3 = ActiveTheme.BorderLight
			if activeTabName == tabName then
				TabButton.BackgroundColor3 = ActiveTheme.ElementBg
				IconCtrl.SetColor(ActiveTheme.Accent, true)
			end
		end)

		local tabCards = {}
		local tabRecord = {
			Name = tabName,
			Cards = tabCards,
			Button = TabButton,
			BtnStroke = BtnStroke,
			Indicator = Indicator,
			Inner = Inner,
			IconCtrl = IconCtrl,
			Label = NameLabel,
			Page = Page,
			PageLayout = PageLayout,
			LeftCol = LeftColumn,
			RightCol = RightColumn,
			SingleColumn = singleColumn == true,
		}
		table.insert(tabs, tabRecord)

		TabButton.MouseEnter:Connect(function()
			if activeTabName ~= tabName then
				Tween(TabButton, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg, BackgroundTransparency = 0.55 })
				Tween(Inner, Easing.Fast, { Position = UDim2.fromOffset(3, 0) })
				Tween(IconCtrl.Scale, Easing.Spring, { Scale = 1.1 })
			end
		end)

		TabButton.MouseLeave:Connect(function()
			if activeTabName ~= tabName then
				Tween(TabButton, Easing.Fast, { BackgroundTransparency = 1 })
				Tween(Inner, Easing.Fast, { Position = UDim2.fromOffset(0, 0) })
				Tween(IconCtrl.Scale, Easing.Fast, { Scale = 1 })
			end
		end)

		TabButton.InputBegan:Connect(function(input)
			if IsPointerDown(input) then
				PlayRipple(TabButton, input.Position, ActiveTheme.Accent)
			end
		end)

		TabButton.Activated:Connect(function()
			SelectTab(tabName)
		end)

		lastCompactState = nil
		ApplyWindowLayout(false)

		if #tabs == 1 then
			SelectTab(tabName)
		end

		local TabAPI = {}

		function TabAPI:BuildHomeDashboard()
			local WelcomeCard = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 134),
				BackgroundColor3 = ActiveTheme.CardBg,
				BackgroundTransparency = 0.28,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Parent = LeftColumn,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
			})
			local WelcomeStroke = Create("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Thickness = 1,
				Transparency = 0.52,
				Parent = WelcomeCard,
			})
			local WelcomeStrokeGrad = Create("UIGradient", {
				Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight),
				Rotation = 25,
				Parent = WelcomeStroke,
			})
			RegisterShimmer(WelcomeStrokeGrad, "page", Page)
			table.insert(tabCards, Create("UIScale", { Scale = 1, Parent = WelcomeCard }))

			Create("TextLabel", {
				Position = UDim2.fromOffset(18, 16),
				Size = UDim2.new(1, -150, 0, 14),
				BackgroundTransparency = 1,
				Text = "WELCOME BACK,",
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = StaticColors.TextMuted,
				Parent = WelcomeCard,
			})

			local BigNameLabel = Create("TextLabel", {
				Position = UDim2.fromOffset(18, 32),
				Size = UDim2.new(1, -150, 0, 26),
				BackgroundTransparency = 1,
				Text = GetPlayerDisplayName(),
				Font = Enum.Font.GothamBold,
				TextSize = 20,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = StaticColors.TextPrimary,
				Parent = WelcomeCard,
			})

			local BigUserLabel = Create("TextLabel", {
				Position = UDim2.fromOffset(18, 58),
				Size = UDim2.new(1, -150, 0, 16),
				BackgroundTransparency = 1,
				Text = "@" .. GetPlayerName() .. "  •  ID: " .. tostring(GetPlayerUserId()),
				Font = Enum.Font.Gotham,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = StaticColors.TextSecondary,
				Parent = WelcomeCard,
			})

			local PillsRow = Create("Frame", {
				Position = UDim2.fromOffset(18, 86),
				Size = UDim2.new(1, -140, 0, 28),
				BackgroundTransparency = 1,
				Parent = WelcomeCard,
			}, {
				Create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 6),
					VerticalAlignment = Enum.VerticalAlignment.Center,
				}),
			})

			local function MakePill(text, accentPill, onClick)
				local pill = Create("TextButton", {
					Size = UDim2.fromOffset(0, 26),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundColor3 = ActiveTheme.ElementBg,
					BackgroundTransparency = 0.12,
					Text = "",
					AutoButtonColor = false,
					BorderSizePixel = 0,
					Parent = PillsRow,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
					Create("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11) }),
				})
				local st = Create("UIStroke", {
					Color = Color3.new(1, 1, 1),
					Thickness = 1,
					Transparency = accentPill and 0.25 or 0.48,
					Parent = pill,
				})
				local stGrad = Create("UIGradient", {
					Color = MakeTricolorSequence(accentPill and ActiveTheme.Accent or ActiveTheme.Border, ActiveTheme.BorderLight),
					Rotation = 18,
					Parent = st,
				})
				local lbl = Create("TextLabel", {
					Size = UDim2.new(0, 0, 1, 0),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					Text = text,
					Font = Enum.Font.GothamMedium,
					TextSize = 11,
					TextColor3 = accentPill and ActiveTheme.Accent or StaticColors.TextSecondary,
					Parent = pill,
				})
				OnThemeUpdate(function()
					pill.BackgroundColor3 = ActiveTheme.ElementBg
					stGrad.Color = MakeTricolorSequence(accentPill and ActiveTheme.Accent or ActiveTheme.Border, ActiveTheme.BorderLight)
					if accentPill then
						lbl.TextColor3 = ActiveTheme.Accent
					end
				end)
				if onClick then
					pill.MouseEnter:Connect(function()
						Tween(pill, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementHover, BackgroundTransparency = 0.05 })
						Tween(st, Easing.Fast, { Transparency = 0.20 })
						Tween(lbl, Easing.Fast, { TextColor3 = StaticColors.TextPrimary })
					end)
					pill.MouseLeave:Connect(function()
						Tween(pill, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg, BackgroundTransparency = 0.12 })
						Tween(st, Easing.Fast, { Transparency = 0.48 })
						Tween(lbl, Easing.Fast, { TextColor3 = accentPill and ActiveTheme.Accent or StaticColors.TextSecondary })
					end)
					pill.Activated:Connect(onClick)
				end
				return pill, lbl
			end

			local _, namePillLbl = MakePill("Hide Name", false, function()
				Window:SetPrivacy(not privacyHideName, privacyHideAvatar)
			end)
			local _, avatarPillLbl = MakePill("Hide Avatar", false, function()
				Window:SetPrivacy(privacyHideName, not privacyHideAvatar)
			end)

			local BustImage = Create("ImageLabel", {
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -14, 1, 0),
				Size = UDim2.fromOffset(118, 126),
				BackgroundTransparency = 1,
				ScaleType = Enum.ScaleType.Fit,
				Image = "",
				Parent = WelcomeCard,
			})

			local lastHomeCompact = nil
			local function SyncHomeCompact()
				local compact = MainFrame.Size.X.Offset < 580
				if compact == lastHomeCompact then
					return
				end
				lastHomeCompact = compact
				BustImage.Visible = not compact
				local textW = compact and -28 or -150
				BigNameLabel.Size = UDim2.new(1, textW, 0, 26)
				BigUserLabel.Size = UDim2.new(1, textW, 0, 16)
				PillsRow.Size = UDim2.new(1, compact and -28 or -140, 0, 28)
			end
			SyncHomeCompact()
			MainFrame:GetPropertyChangedSignal("Size"):Connect(SyncHomeCompact)

			task.spawn(function()
				local ok, bust = pcall(function()
					return Players:GetUserThumbnailAsync(
						GetPlayerUserId(),
						Enum.ThumbnailType.AvatarBust,
						Enum.ThumbnailSize.Size180x180
					)
				end)
				if ok and bust and BustImage.Parent then
					BustImage.Image = bust
				end
			end)

			table.insert(privacyListeners, function(hideName, hideAvatar)
				BigNameLabel.Text = hideName and "Hidden User" or GetPlayerDisplayName()
				BigUserLabel.Text = hideName and "@hidden  •  ID: Hidden" or ("@" .. GetPlayerName() .. "  •  ID: " .. tostring(GetPlayerUserId()))
				BustImage.ImageTransparency = hideAvatar and 1 or 0
				namePillLbl.Text = hideName and "Show Name" or "Hide Name"
				avatarPillLbl.Text = hideAvatar and "Show Avatar" or "Hide Avatar"
			end)

			local StatsCard = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 146),
				BackgroundColor3 = ActiveTheme.CardBg,
				BackgroundTransparency = 0.28,
				BorderSizePixel = 0,
				Parent = LeftColumn,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
				Create("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
			})
			local StatsStroke = Create("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Thickness = 1,
				Transparency = 0.52,
				Parent = StatsCard,
			})
			local StatsStrokeGrad = Create("UIGradient", {
				Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight),
				Rotation = 25,
				Parent = StatsStroke,
			})
			RegisterShimmer(StatsStrokeGrad, "page", Page)
			table.insert(tabCards, Create("UIScale", { Scale = 1, Parent = StatsCard }))

			local TopGraphs = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 74),
				BackgroundTransparency = 1,
				Parent = StatsCard,
			})

			local function BuildMetricGraph(sideOffset, titleText, unitText)
				local box = Create("Frame", {
					Position = UDim2.fromScale(sideOffset, 0),
					Size = UDim2.new(0.5, -8, 1, 0),
					BackgroundTransparency = 1,
					Parent = TopGraphs,
				})
				Create("TextLabel", {
					Size = UDim2.fromOffset(40, 14),
					BackgroundTransparency = 1,
					Text = titleText,
					Font = Enum.Font.GothamMedium,
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = StaticColors.TextSecondary,
					Parent = box,
				})
				local minMaxLbl = Create("TextLabel", {
					Position = UDim2.fromOffset(44, 0),
					Size = UDim2.new(1, -44, 0, 14),
					BackgroundTransparency = 1,
					Text = "min 0  avg 0  max 0",
					Font = Enum.Font.Gotham,
					TextSize = 10,
					TextXAlignment = Enum.TextXAlignment.Right,
					TextColor3 = StaticColors.TextMuted,
					Parent = box,
				})
				local bigVal = Create("TextLabel", {
					Position = UDim2.fromOffset(0, 18),
					Size = UDim2.fromOffset(100, 26),
					BackgroundTransparency = 1,
					Text = "0 " .. unitText,
					Font = Enum.Font.GothamBold,
					TextSize = 19,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = StaticColors.TextPrimary,
					Parent = box,
				})
				local barsRow = Create("Frame", {
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.new(1, 0, 1, -12),
					Size = UDim2.fromOffset(72, 26),
					BackgroundTransparency = 1,
					Parent = box,
				}, {
					Create("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Right,
						VerticalAlignment = Enum.VerticalAlignment.Bottom,
						Padding = UDim.new(0, 2),
					}),
				})
				local bars = {}
				for _ = 1, 12 do
					local b = Create("Frame", {
						Size = UDim2.fromOffset(4, 4),
						BackgroundColor3 = StaticColors.OnlineGreen,
						BorderSizePixel = 0,
						Parent = barsRow,
					}, {
						Create("UICorner", { CornerRadius = UDim.new(0, 2) }),
					})
					table.insert(bars, b)
				end
				Create("Frame", {
					Position = UDim2.new(0, 0, 1, -4),
					Size = UDim2.new(1, 0, 0, 1),
					BackgroundColor3 = ActiveTheme.Border,
					BackgroundTransparency = 0.5,
					BorderSizePixel = 0,
					Parent = box,
				})
				return minMaxLbl, bigVal, bars
			end

			local fpsMinMax, fpsBig, fpsBars = BuildMetricGraph(0, "FPS", "fps")
			local pingMinMax, pingBig, pingBars = BuildMetricGraph(0.51, "Ping", "ms")

			local BottomInfo = Create("Frame", {
				Position = UDim2.fromOffset(0, 82),
				Size = UDim2.new(1, 0, 0, 40),
				BackgroundTransparency = 1,
				Parent = StatsCard,
			}, {
				Create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 8),
				}),
			})

			local function BuildStatCol(subTitle)
				local col = Create("Frame", {
					Size = UDim2.new(0.25, -6, 1, 0),
					BackgroundTransparency = 1,
					Parent = BottomInfo,
				})
				local valLbl = Create("TextLabel", {
					Size = UDim2.new(1, 0, 0, 18),
					BackgroundTransparency = 1,
					Text = "...",
					Font = Enum.Font.GothamBold,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = StaticColors.TextPrimary,
					Parent = col,
				})
				Create("TextLabel", {
					Position = UDim2.fromOffset(0, 20),
					Size = UDim2.new(1, 0, 0, 14),
					BackgroundTransparency = 1,
					Text = subTitle,
					Font = Enum.Font.Gotham,
					TextSize = 10,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = StaticColors.TextMuted,
					Parent = col,
				})
				return valLbl
			end

			local colPlayers = BuildStatCol("Players")
			local colSession = BuildStatCol("Session")
			local colGame = BuildStatCol("Game")
			local colDevice = BuildStatCol("Platform")
			colDevice.Text = IsTouchDevice and "Mobile" or "Desktop"

			local fpsBarH, fpsBarC = {}, {}
			local pingBarH, pingBarC = {}, {}
			local lastFpsVal, lastPingVal = -1, -1
			local lastFpsSummary, lastPingSummary = "", ""

			telemetry.onLiveFps = function(liveFps)
				if not StatsCard.Parent then
					return
				end
				if liveFps ~= lastFpsVal then
					lastFpsVal = liveFps
					fpsBig.Text = tostring(liveFps) .. " fps"
				end
			end

			table.insert(telemetryListeners, function(data)
				if not StatsCard.Parent then
					return
				end
				if data.fps ~= lastFpsVal then
					lastFpsVal = data.fps
					fpsBig.Text = tostring(data.fps) .. " fps"
				end
				local fSum = string.format("min %d  avg %d  max %d", data.minFPS, data.avgFPS, data.maxFPS)
				if fSum ~= lastFpsSummary then
					lastFpsSummary = fSum
					fpsMinMax.Text = fSum
				end
				if data.ping ~= lastPingVal then
					lastPingVal = data.ping
					pingBig.Text = tostring(data.ping) .. " ms"
				end
				local pSum = string.format("min %d  avg %d  max %d", data.minPing, data.avgPing, data.maxPing)
				if pSum ~= lastPingSummary then
					lastPingSummary = pSum
					pingMinMax.Text = pSum
				end

				local fCount = #data.fpsHistory
				local fWinMin, fWinMax = 99999, 0
				for j = 1, fCount do
					local fv = data.fpsHistory[j]
					if fv < fWinMin then fWinMin = fv end
					if fv > fWinMax then fWinMax = fv end
				end
				if fCount == 0 then fWinMin, fWinMax = 0, 60 end
				local fSpread = math.max(10, fWinMax - fWinMin)
				local fLo = math.max(0, fWinMin - fSpread * 0.25)
				local fSpan = math.max(12, fWinMax - fLo + 2)
				for i, bar in ipairs(fpsBars) do
					local idx = fCount - (12 - i)
					local h = 3
					local c = StaticColors.OnlineGreen
					if idx >= 1 then
						local v = data.fpsHistory[idx]
						h = math.clamp(math.round(4 + ((v - fLo) / fSpan) * 20), 4, 24)
						c = (v < 25 and StaticColors.BadRed) or (v < 45 and StaticColors.WarnYellow) or StaticColors.OnlineGreen
					end
					if fpsBarH[i] ~= h then
						fpsBarH[i] = h
						bar.Size = UDim2.fromOffset(4, h)
					end
					if fpsBarC[i] ~= c then
						fpsBarC[i] = c
						bar.BackgroundColor3 = c
					end
				end

				local pCount = #data.pingHistory
				local pWinMin, pWinMax = 99999, 0
				for j = 1, pCount do
					local pv = data.pingHistory[j]
					if pv < pWinMin then pWinMin = pv end
					if pv > pWinMax then pWinMax = pv end
				end
				if pCount == 0 then pWinMin, pWinMax = 0, 100 end
				local pSpread = math.max(4, pWinMax - pWinMin)
				local pLo = math.max(0, pWinMin - pSpread * 0.25)
				local pSpan = math.max(8, pWinMax - pLo + 1)
				for i, bar in ipairs(pingBars) do
					local idx = pCount - (12 - i)
					local h = 3
					local c = StaticColors.OnlineGreen
					if idx >= 1 then
						local v = data.pingHistory[idx]
						h = math.clamp(math.round(4 + ((v - pLo) / pSpan) * 20), 4, 24)
						c = (v > 180 and StaticColors.BadRed) or (v > 95 and StaticColors.WarnYellow) or StaticColors.OnlineGreen
					end
					if pingBarH[i] ~= h then
						pingBarH[i] = h
						bar.Size = UDim2.fromOffset(4, h)
					end
					if pingBarC[i] ~= c then
						pingBarC[i] = c
						bar.BackgroundColor3 = c
					end
				end

				if colPlayers.Text ~= data.players then
					colPlayers.Text = data.players
				end
				if colSession.Text ~= data.session then
					colSession.Text = data.session
				end
				if colGame.Text ~= data.gameName then
					colGame.Text = data.gameName
				end
			end)

			local ServerCard = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = ActiveTheme.CardBg,
				BackgroundTransparency = 0.28,
				BorderSizePixel = 0,
				Parent = LeftColumn,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
				Create("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
				Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			local ServerStroke = Create("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Thickness = 1,
				Transparency = 0.52,
				Parent = ServerCard,
			})
			local ServerStrokeGrad = Create("UIGradient", {
				Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight),
				Rotation = 25,
				Parent = ServerStroke,
			})
			RegisterShimmer(ServerStrokeGrad, "page", Page)
			table.insert(tabCards, Create("UIScale", { Scale = 1, Parent = ServerCard }))

			local GameHeader = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 44),
				BackgroundTransparency = 1,
				Parent = ServerCard,
			})
			local GameThumb = Create("ImageLabel", {
				Size = UDim2.fromOffset(42, 42),
				BackgroundColor3 = ActiveTheme.ElementBg,
				Image = gameIconUrl,
				ScaleType = Enum.ScaleType.Crop,
				BorderSizePixel = 0,
				Parent = GameHeader,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
				Create("UIStroke", { Color = ActiveTheme.BorderLight, Thickness = 1, Transparency = 0.45 }),
			})
			local GameTitleLbl = Create("TextLabel", {
				Position = UDim2.fromOffset(52, 3),
				Size = UDim2.new(1, -56, 0, 18),
				BackgroundTransparency = 1,
				Text = gameName,
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = StaticColors.TextPrimary,
				Parent = GameHeader,
			})
			local GameSubLbl = Create("TextLabel", {
				Position = UDim2.fromOffset(52, 22),
				Size = UDim2.new(1, -56, 0, 16),
				BackgroundTransparency = 1,
				Text = "by " .. gameCreator,
				Font = Enum.Font.Gotham,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = StaticColors.TextSecondary,
				Parent = GameHeader,
			})

			table.insert(telemetryListeners, function(data)
				if GameTitleLbl.Parent then
					GameTitleLbl.Text = data.gameName
					GameSubLbl.Text = "by " .. gameCreator .. "  •  " .. data.players .. " players"
					if data.gameIconUrl ~= "" and GameThumb.Image ~= data.gameIconUrl then
						GameThumb.Image = data.gameIconUrl
					end
				end
			end)

			local QuickActionsRow = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 56),
				BackgroundTransparency = 1,
				Parent = ServerCard,
			}, {
				Create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 8),
				}),
			})

			local function MakeActionTile(title, iconName, onClick)
				local tile = Create("TextButton", {
					Size = UDim2.new(0.25, -6, 1, 0),
					BackgroundColor3 = ActiveTheme.ElementBg,
					BackgroundTransparency = 0.26,
					Text = "",
					AutoButtonColor = false,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					Parent = QuickActionsRow,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
				})
				local st = Create("UIStroke", {
					Color = ActiveTheme.Border,
					Thickness = 1,
					Transparency = 0.45,
					Parent = tile,
				})
				local tileScale = Create("UIScale", { Scale = 1, Parent = tile })
				local ic = CreateVectorIcon(tile, iconName, StaticColors.TextSecondary)
				ic.Root.Position = UDim2.new(0.5, 0, 0, 18)
				local lbl = Create("TextLabel", {
					Position = UDim2.new(0, 4, 0, 32),
					Size = UDim2.new(1, -8, 0, 16),
					BackgroundTransparency = 1,
					Text = title,
					Font = Enum.Font.GothamMedium,
					TextSize = 11,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = StaticColors.TextSecondary,
					Parent = tile,
				})
				OnThemeUpdate(function()
					tile.BackgroundColor3 = ActiveTheme.ElementBg
					st.Color = ActiveTheme.Border
				end)
				tile.MouseEnter:Connect(function()
					Tween(tile, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementHover, BackgroundTransparency = 0.14 })
					Tween(lbl, Easing.Fast, { TextColor3 = StaticColors.TextPrimary })
					ic.SetColor(ActiveTheme.Accent, true)
					Tween(ic.Scale, Easing.Spring, { Scale = 1.15 })
				end)
				tile.MouseLeave:Connect(function()
					Tween(tile, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg, BackgroundTransparency = 0.26 })
					Tween(lbl, Easing.Fast, { TextColor3 = StaticColors.TextSecondary })
					ic.SetColor(StaticColors.TextSecondary, true)
					Tween(ic.Scale, Easing.Fast, { Scale = 1 })
				end)
				tile.InputBegan:Connect(function(input)
					if IsPointerDown(input) then
						PlayRipple(tile, input.Position, ActiveTheme.Accent)
						local press = Tween(tileScale, Easing.Snap, { Scale = 0.94 })
						press.Completed:Once(function()
							Tween(tileScale, Easing.Spring, { Scale = 1 })
						end)
					end
				end)
				tile.Activated:Connect(onClick)
			end

			MakeActionTile("Rejoin", "rejoin", function()
				Window:Notify({
					Title = "Rejoin Server",
					Text = "Attempting to rejoin current server...",
					Duration = 3,
				})
				local ok, err = pcall(function()
					if not TeleportService or not LocalPlayer then
						error("TeleportService unavailable in this environment")
					elseif game.JobId ~= "" then
						TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
					elseif game.PlaceId > 0 then
						TeleportService:Teleport(game.PlaceId, LocalPlayer)
					else
						error("Cannot teleport inside unpublished Studio session")
					end
				end)
				if not ok then
					Window:Notify({
						Title = "Rejoin Notice",
						Text = tostring(err),
						Duration = 3.5,
					})
				end
			end)

			MakeActionTile("Copy ID", "copy", function()
				local idStr = tostring(GetPlayerUserId())
				local copied = CopyToClipboard(idStr)
				Window:Notify({
					Title = copied and "User ID Copied" or "Your User ID",
					Text = "ID: " .. idStr,
					Duration = 3.5,
				})
			end)

			MakeActionTile("Copy HWID", "hwid", function()
				local copied = CopyToClipboard(clientHWID)
				Window:Notify({
					Title = copied and "Client HWID Copied" or "Client HWID",
					Text = clientHWID,
					Duration = 4,
				})
			end)

			MakeActionTile("Job ID", "server", function()
				local jid = game.JobId ~= "" and game.JobId or "Studio-Session"
				local copied = CopyToClipboard(jid)
				Window:Notify({
					Title = copied and "Job ID Copied" or "Server Job ID",
					Text = jid,
					Duration = 3.5,
				})
			end)


			OnThemeUpdate(function()
				local borderTri = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight)
				Tween(WelcomeCard, Easing.Fast, { BackgroundColor3 = ActiveTheme.CardBg })
				WelcomeStrokeGrad.Color = borderTri
				Tween(StatsCard, Easing.Fast, { BackgroundColor3 = ActiveTheme.CardBg })
				StatsStrokeGrad.Color = borderTri
				Tween(ServerCard, Easing.Fast, { BackgroundColor3 = ActiveTheme.CardBg })
				ServerStrokeGrad.Color = borderTri
			end)
		end

		function TabAPI:CreateSection(sectionTitle, side)
			local targetColumn = (not singleColumn and side == "Right") and RightColumn or LeftColumn

			local Card = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = ActiveTheme.CardBg,
				BackgroundTransparency = 0.30,
				BorderSizePixel = 0,
				ClipsDescendants = false,
				Parent = targetColumn,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 9) }),
				Create("UIPadding", {
					PaddingTop = UDim.new(0, 10),
					PaddingBottom = UDim.new(0, 12),
					PaddingLeft = UDim.new(0, 12),
					PaddingRight = UDim.new(0, 12),
				}),
				Create("UIListLayout", {
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
			})

			local CardStroke = Create("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Thickness = 1,
				Transparency = 0.52,
				Parent = Card,
			})
			local CardStrokeGrad = Create("UIGradient", {
				Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight),
				Rotation = 25,
				Parent = CardStroke,
			})
			RegisterShimmer(CardStrokeGrad, "page", Page)
			table.insert(tabCards, Create("UIScale", { Scale = 1, Parent = Card }))

			OnThemeUpdate(function()
				Tween(Card, Easing.Fast, { BackgroundColor3 = ActiveTheme.CardBg })
				CardStrokeGrad.Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight)
			end)

			Card.MouseEnter:Connect(function()
				Tween(Card, Easing.Fast, { BackgroundTransparency = 0.22 })
				Tween(CardStroke, Easing.Fast, { Transparency = 0.22 })
			end)
			Card.MouseLeave:Connect(function()
				Tween(Card, Easing.Fast, { BackgroundTransparency = 0.30 })
				Tween(CardStroke, Easing.Fast, { Transparency = 0.52 })
			end)

			local SectionHeader = Create("TextButton", {
				Size = UDim2.new(1, 0, 0, 22),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				Parent = Card,
			})
			Create("TextLabel", {
				Size = UDim2.new(1, -24, 1, 0),
				BackgroundTransparency = 1,
				Text = sectionTitle,
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = StaticColors.TextPrimary,
				Parent = SectionHeader,
			})
			local SecChevron = CreateChevronIcon(SectionHeader, StaticColors.TextMuted)
			SecChevron.Rotation = 90

			local ItemsClipper = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				ClipsDescendants = false,
				Parent = Card,
			})

			local ItemsHost = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Parent = ItemsClipper,
			}, {
				Create("UIPadding", {
					PaddingTop = UDim.new(0, 2),
					PaddingBottom = UDim.new(0, 2),
					PaddingLeft = UDim.new(0, 2),
					PaddingRight = UDim.new(0, 2),
				}),
				Create("UIListLayout", {
					Padding = UDim.new(0, 8),
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
			})

			local sectionCollapsed = false
			local cachedSectionH = 0
			SectionHeader.Activated:Connect(function()
				sectionCollapsed = not sectionCollapsed
				Tween(SecChevron, Easing.Spring, { Rotation = sectionCollapsed and 0 or 90 })
				if sectionCollapsed then
					local curH = ItemsHost.AbsoluteSize.Y
					if curH > 0 then
						cachedSectionH = curH
					end
					ItemsClipper.ClipsDescendants = true
					ItemsClipper.AutomaticSize = Enum.AutomaticSize.None
					ItemsClipper.Size = UDim2.new(1, 0, 0, curH)
					Tween(ItemsClipper, Easing.Smooth, { Size = UDim2.new(1, 0, 0, 0) })
				else
					local targetH = math.max(cachedSectionH, ItemsHost.AbsoluteSize.Y)
					ItemsClipper.ClipsDescendants = true
					ItemsClipper.AutomaticSize = Enum.AutomaticSize.None
					ItemsClipper.Size = UDim2.new(1, 0, 0, 0)
					local openT = Tween(ItemsClipper, Easing.Smooth, { Size = UDim2.new(1, 0, 0, targetH) })
					openT.Completed:Once(function()
						if not sectionCollapsed then
							ItemsClipper.ClipsDescendants = false
							ItemsClipper.AutomaticSize = Enum.AutomaticSize.Y
							ItemsClipper.Size = UDim2.new(1, 0, 0, 0)
						end
					end)
				end
			end)

			local function RegisterSearch(element, titleText)
				table.insert(searchableEntries, {
					Element = element,
					SearchKey = string.lower(sectionTitle .. " " .. titleText),
				})
			end

			local function RegisterFlag(opts, getter, setter)
				local flag = opts.Flag or (tabName .. "/" .. sectionTitle .. "/" .. opts.Title)
				ConfigRegistry[flag] = {
					Get = getter,
					Set = setter,
				}
			end

			local SectionAPI = {}

			function SectionAPI:AddDropdown(opts)
				local current = opts.Default or (opts.Items[1] or "Select")
				local opened = false
				local itemsList = opts.Items or {}

				local Container = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Parent = ItemsHost,
				}, {
					Create("UIListLayout", {
						Padding = UDim.new(0, 4),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
				})
				RegisterSearch(Container, opts.Title)

				local HeaderBtn = Create("TextButton", {
					Size = UDim2.new(1, 0, 0, 34),
					BackgroundColor3 = ActiveTheme.ElementBg,
					BackgroundTransparency = 0.3,
					Text = "",
					AutoButtonColor = false,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					Parent = Container,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
				})

				local HeaderStroke = Create("UIStroke", {
					Color = ActiveTheme.Border,
					Thickness = 1,
					Transparency = 0.42,
					Parent = HeaderBtn,
				})

				local ValueLabel = Create("TextLabel", {
					Size = UDim2.new(1, -40, 1, 0),
					Position = UDim2.fromOffset(10, 0),
					BackgroundTransparency = 1,
					Text = opts.Title .. " • " .. current,
					Font = Enum.Font.Gotham,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = StaticColors.TextSecondary,
					Parent = HeaderBtn,
				})

				local IconBox = CreateListIcon(HeaderBtn)

				local OptionsHolder = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					BackgroundColor3 = ActiveTheme.ElementBg,
					BackgroundTransparency = 0.22,
					ClipsDescendants = true,
					Visible = false,
					BorderSizePixel = 0,
					Parent = Container,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
				})
				local OptionsStroke = Create("UIStroke", {
					Color = ActiveTheme.Border,
					Thickness = 1,
					Transparency = 0.42,
					Parent = OptionsHolder,
				})

				local OptionsScroll = Create("ScrollingFrame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ScrollBarThickness = 2,
					ScrollBarImageColor3 = ActiveTheme.BorderLight,
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.new(0, 0, 0, 0),
					Parent = OptionsHolder,
				}, {
					Create("UIPadding", {
						PaddingTop = UDim.new(0, 4),
						PaddingBottom = UDim.new(0, 4),
						PaddingLeft = UDim.new(0, 4),
						PaddingRight = UDim.new(0, 4),
					}),
					Create("UIListLayout", {
						Padding = UDim.new(0, 2),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
				})

				OnThemeUpdate(function()
					HeaderBtn.BackgroundColor3 = ActiveTheme.ElementBg
					HeaderStroke.Color = ActiveTheme.Border
					OptionsHolder.BackgroundColor3 = ActiveTheme.ElementBg
					OptionsStroke.Color = ActiveTheme.Border
					OptionsScroll.ScrollBarImageColor3 = ActiveTheme.BorderLight
				end)

				local function ToggleDropdown(forceState)
					if forceState ~= nil then
						opened = forceState
					else
						opened = not opened
					end
					local targetH = math.min(148, math.max(1, #itemsList) * 28 + 8)
					if opened then
						OptionsHolder.Visible = true
						Tween(OptionsHolder, Easing.Smooth, { Size = UDim2.new(1, 0, 0, targetH) })
						Tween(IconBox, Easing.Spring, { Rotation = 90 })
						Tween(HeaderStroke, Easing.Fast, { Color = ActiveTheme.BorderLight, Transparency = 0.2 })
						local itemIdx = 0
						for _, child in ipairs(OptionsScroll:GetChildren()) do
							if child:IsA("TextButton") then
								local lbl = child:FindFirstChildOfClass("TextLabel")
								if lbl then
									itemIdx += 1
									lbl.Position = UDim2.fromOffset(0, 0)
									task.delay((itemIdx - 1) * 0.018, function()
										if lbl.Parent and opened then
											Tween(lbl, Easing.Fast, { Position = UDim2.fromOffset(8, 0) })
										end
									end)
								end
							end
						end
					else
						Tween(IconBox, Easing.Smooth, { Rotation = 0 })
						Tween(HeaderStroke, Easing.Fast, { Color = ActiveTheme.Border, Transparency = 0.42 })
						local closeT = Tween(OptionsHolder, Easing.Smooth, { Size = UDim2.new(1, 0, 0, 0) })
						closeT.Completed:Once(function()
							if not opened then
								OptionsHolder.Visible = false
							end
						end)
					end
				end

				local function SelectValue(val, silent)
					current = val
					ValueLabel.Text = opts.Title .. " • " .. current
					for _, child in ipairs(OptionsScroll:GetChildren()) do
						if child:IsA("TextButton") then
							local lbl = child:FindFirstChildOfClass("TextLabel")
							if lbl then
								lbl.TextColor3 = (lbl.Text == current) and StaticColors.TextPrimary or StaticColors.TextSecondary
							end
						end
					end
					if not silent and opts.Callback then
						opts.Callback(current)
					end
				end

				local function RebuildItems(newItems)
					itemsList = newItems
					for _, child in ipairs(OptionsScroll:GetChildren()) do
						if child:IsA("TextButton") then
							child:Destroy()
						end
					end
					for _, item in ipairs(itemsList) do
						local ItemBtn = Create("TextButton", {
							Size = UDim2.new(1, 0, 0, 26),
							BackgroundColor3 = ActiveTheme.ElementHover,
							BackgroundTransparency = 1,
							Text = "",
							AutoButtonColor = false,
							ClipsDescendants = true,
							Parent = OptionsScroll,
						}, {
							Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
						})

						local ItemText = Create("TextLabel", {
							Size = UDim2.new(1, -12, 1, 0),
							Position = UDim2.fromOffset(8, 0),
							BackgroundTransparency = 1,
							Text = item,
							Font = Enum.Font.Gotham,
							TextSize = 12,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextColor3 = (item == current) and StaticColors.TextPrimary or StaticColors.TextSecondary,
							Parent = ItemBtn,
						})

						ItemBtn.MouseEnter:Connect(function()
							Tween(ItemBtn, Easing.Fast, { BackgroundTransparency = 0.25, BackgroundColor3 = ActiveTheme.ElementHover })
							Tween(ItemText, Easing.Spring, { Position = UDim2.fromOffset(12, 0), TextColor3 = StaticColors.TextPrimary })
						end)
						ItemBtn.MouseLeave:Connect(function()
							Tween(ItemBtn, Easing.Fast, { BackgroundTransparency = 1 })
							Tween(ItemText, Easing.Fast, {
								Position = UDim2.fromOffset(8, 0),
								TextColor3 = (item == current) and StaticColors.TextPrimary or StaticColors.TextSecondary,
							})
						end)

						ItemBtn.InputBegan:Connect(function(input)
							if IsPointerDown(input) then
								PlayRipple(ItemBtn, input.Position, ActiveTheme.Accent)
							end
						end)

						ItemBtn.Activated:Connect(function()
							ToggleDropdown(false)
							SelectValue(item, false)
						end)
					end
				end

				RebuildItems(itemsList)

				HeaderBtn.MouseEnter:Connect(function()
					Tween(HeaderBtn, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementHover, BackgroundTransparency = 0.2 })
				end)
				HeaderBtn.MouseLeave:Connect(function()
					Tween(HeaderBtn, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg, BackgroundTransparency = 0.3 })
				end)
				HeaderBtn.InputBegan:Connect(function(input)
					if IsPointerDown(input) then
						PlayRipple(HeaderBtn, input.Position, ActiveTheme.Accent)
					end
				end)
				HeaderBtn.Activated:Connect(function()
					ToggleDropdown()
				end)

				RegisterFlag(opts, function()
					return current
				end, function(val)
					SelectValue(tostring(val), false)
				end)

				return {
					Get = function()
						return current
					end,
					Set = function(val)
						SelectValue(tostring(val), false)
					end,
					Refresh = function(newItems, newDefault)
						if newDefault then
							current = newDefault
							ValueLabel.Text = opts.Title .. " • " .. current
						end
						RebuildItems(newItems)
					end,
				}
			end

			function SectionAPI:AddToggle(opts)
				local state = opts.Default == true
				local hasInlineKeybind = opts.Keybind ~= nil or opts.AllowKeybind == true
				local canBind = opts.NoBindManager ~= true
				local currentKey = opts.Keybind
				local keyMode = opts.KeyMode or "Toggle"
				local kbEntry = nil
				local keySyncCallbacks = {}
				local toggleAnimSeq = 0

				local Row = Create("TextButton", {
					Size = UDim2.new(1, 0, 0, 32),
					BackgroundColor3 = ActiveTheme.ElementHover,
					BackgroundTransparency = 1,
					Text = "",
					AutoButtonColor = false,
					Parent = ItemsHost,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
				})
				RegisterSearch(Row, opts.Title)

				local TitleLabel = Create("TextLabel", {
					Size = UDim2.new(1, hasInlineKeybind and -112 or -50, 1, 0),
					Position = UDim2.fromOffset(4, 0),
					BackgroundTransparency = 1,
					Text = opts.Title,
					Font = Enum.Font.Gotham,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = state and StaticColors.TextPrimary or StaticColors.TextSecondary,
					Parent = Row,
				})

				local Track = Create("Frame", {
					Size = UDim2.fromOffset(38, 20),
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -2, 0.5, 0),
					BackgroundColor3 = state and ActiveTheme.Accent or StaticColors.ToggleOffBg,
					BackgroundTransparency = state and 0.05 or 0.2,
					BorderSizePixel = 0,
					Parent = Row,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				})

				local Knob = Create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.fromOffset(14, 14),
					Position = state and UDim2.new(1, -10, 0.5, 0) or UDim2.new(0, 10, 0.5, 0),
					BackgroundColor3 = state and ActiveTheme.AccentText or StaticColors.ToggleOffKnob,
					BorderSizePixel = 0,
					Parent = Track,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				})

				local KeyBtn, KeyStroke
				if hasInlineKeybind then
					KeyBtn = Create("TextButton", {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -46, 0.5, 0),
						Size = UDim2.fromOffset(56, 20),
						BackgroundColor3 = ActiveTheme.ElementBg,
						BackgroundTransparency = 0.25,
						Text = typeof(currentKey) == "EnumItem" and ShortKeyName(currentKey) or "None",
						Font = Enum.Font.GothamMedium,
						TextSize = 10,
						TextColor3 = typeof(currentKey) == "EnumItem" and StaticColors.TextPrimary or StaticColors.TextMuted,
						AutoButtonColor = false,
						BorderSizePixel = 0,
						Parent = Row,
					}, {
						Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
					})
					KeyStroke = Create("UIStroke", {
						Color = ActiveTheme.Border,
						Thickness = 1,
						Transparency = 0.45,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Parent = KeyBtn,
					})
				end

				OnThemeUpdate(function()
					Row.BackgroundColor3 = ActiveTheme.ElementHover
					if KeyBtn then
						KeyBtn.BackgroundColor3 = ActiveTheme.ElementBg
						KeyStroke.Color = ActiveTheme.Border
					end
					if state then
						Tween(Track, Easing.Fast, { BackgroundColor3 = ActiveTheme.Accent })
						Tween(Knob, Easing.Fast, { BackgroundColor3 = ActiveTheme.AccentText })
					end
				end)

				local function SetState(newState)
					state = newState == true
					Tween(TitleLabel, Easing.Fast, {
						TextColor3 = state and StaticColors.TextPrimary or StaticColors.TextSecondary,
					})
					Tween(Track, Easing.Fast, {
						BackgroundColor3 = state and ActiveTheme.Accent or StaticColors.ToggleOffBg,
						BackgroundTransparency = state and 0.05 or 0.2,
					})
					toggleAnimSeq = toggleAnimSeq + 1
					local animSeq = toggleAnimSeq
					local stretch = PlayTween(Knob, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Size = UDim2.fromOffset(18, 12),
					})
					stretch.Completed:Once(function()
						if toggleAnimSeq == animSeq and Knob.Parent then
							PlayTween(Knob, Easing.Fast, { Size = UDim2.fromOffset(14, 14) })
						end
					end)
					Tween(Knob, Easing.Spring, {
						Position = state and UDim2.new(1, -10, 0.5, 0) or UDim2.new(0, 10, 0.5, 0),
						BackgroundColor3 = state and ActiveTheme.AccentText or StaticColors.ToggleOffKnob,
					})
					if kbEntry then
						kbEntry.UpdateState(state)
					end
					if opts.Callback then
						opts.Callback(state)
					end
				end

				local function SetToggleKey(newKey)
					if typeof(newKey) == "EnumItem" then
						currentKey = newKey
					else
						currentKey = nil
					end
					if KeyBtn then
						KeyBtn.Text = typeof(currentKey) == "EnumItem" and ShortKeyName(currentKey) or "None"
						KeyBtn.TextColor3 = typeof(currentKey) == "EnumItem" and StaticColors.TextPrimary or StaticColors.TextMuted
					end
					if kbEntry then
						kbEntry.UpdateKey(currentKey)
					elseif typeof(currentKey) == "EnumItem" then
						kbEntry = RegisterKeybindEntry({
							Title = opts.Title,
							Key = currentKey,
							Mode = keyMode,
							Active = state,
							SetActive = SetState,
						})
					end
					for _, cb in ipairs(keySyncCallbacks) do
						cb()
					end
				end

				local function SetToggleMode(newMode)
					keyMode = (newMode == "Hold") and "Hold" or "Toggle"
					if kbEntry and kbEntry.UpdateMode then
						kbEntry.UpdateMode(keyMode)
					end
					for _, cb in ipairs(keySyncCallbacks) do
						cb()
					end
				end

				if canBind then
					if typeof(currentKey) == "EnumItem" then
						kbEntry = RegisterKeybindEntry({
							Title = opts.Title,
							Key = currentKey,
							Mode = keyMode,
							Active = state,
							SetActive = SetState,
						})
					end
					if hasInlineKeybind and KeyBtn then
						KeyBtn.Activated:Connect(function()
							if isListeningKeybind then
								return
							end
							isListeningKeybind = true
							KeyBtn.Text = "..."
							Tween(KeyStroke, Easing.Fast, { Color = ActiveTheme.Accent, Transparency = 0.05 })
							telemetry.pendingBindCapture = function(keyCode)
								Tween(KeyStroke, Easing.Fast, { Color = ActiveTheme.Border, Transparency = 0.45 })
								if keyCode == Enum.KeyCode.Escape then
									KeyBtn.Text = typeof(currentKey) == "EnumItem" and ShortKeyName(currentKey) or "None"
								elseif keyCode == Enum.KeyCode.Backspace or keyCode == Enum.KeyCode.Delete then
									SetToggleKey(nil)
								else
									SetToggleKey(keyCode)
								end
							end
						end)
					end
					if opts.Flag and opts.Flag ~= "" then
						ConfigRegistry[opts.Flag .. "/Key"] = {
							Get = function()
								return currentKey or "__NONE__"
							end,
							Set = function(val)
								if typeof(val) == "EnumItem" then
									SetToggleKey(val)
								else
									SetToggleKey(nil)
								end
							end,
						}
						ConfigRegistry[opts.Flag .. "/Mode"] = {
							Get = function()
								return keyMode
							end,
							Set = function(val)
								SetToggleMode(val)
							end,
						}
					end
					local bindRecord = {
						Title = opts.Title,
						TabName = tabName,
						Flag = opts.Flag,
						GetKey = function()
							return currentKey
						end,
						SetKey = SetToggleKey,
						GetMode = function()
							return keyMode
						end,
						SetMode = SetToggleMode,
						GetActive = function()
							return state
						end,
						SetActive = SetState,
						OnSync = function(fn)
							table.insert(keySyncCallbacks, fn)
						end,
					}
					table.insert(registeredBindables, bindRecord)
					for _, listener in ipairs(bindableListeners) do
						listener(bindRecord)
					end
				end

				Row.MouseEnter:Connect(function()
					Tween(Row, Easing.Fast, { BackgroundTransparency = 0.65 })
					Tween(TitleLabel, Easing.Fast, { TextColor3 = StaticColors.TextPrimary, Position = UDim2.fromOffset(6, 0) })
				end)
				Row.MouseLeave:Connect(function()
					Tween(Row, Easing.Fast, { BackgroundTransparency = 1 })
					Tween(TitleLabel, Easing.Fast, {
						TextColor3 = state and StaticColors.TextPrimary or StaticColors.TextSecondary,
						Position = UDim2.fromOffset(4, 0),
					})
				end)

				Row.Activated:Connect(function()
					if isListeningKeybind then
						return
					end
					SetState(not state)
				end)

				RegisterFlag(opts, function()
					return state
				end, SetState)

				return {
					Set = SetState,
					Get = function()
						return state
					end,
					SetKey = SetToggleKey,
					GetKey = function()
						return currentKey
					end,
				}
			end

			function SectionAPI:AddButton(opts)
				local Btn = Create("TextButton", {
					Size = UDim2.new(1, 0, 0, 34),
					BackgroundColor3 = ActiveTheme.ElementBg,
					BackgroundTransparency = 0.35,
					Text = "",
					AutoButtonColor = false,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					Parent = ItemsHost,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
				})
				RegisterSearch(Btn, opts.Title)

				local BtnStroke = Create("UIStroke", {
					Color = ActiveTheme.Border,
					Thickness = 1,
					Transparency = 0.42,
					Parent = Btn,
				})
				local BtnScale = Create("UIScale", { Scale = 1, Parent = Btn })

				local hasBtnIcon = type(opts.Icon) == "string" and opts.Icon ~= ""
				local BtnIconCtrl = hasBtnIcon and CreateVectorIcon(Btn, opts.Icon, StaticColors.TextSecondary) or nil
				if BtnIconCtrl then
					BtnIconCtrl.Root.Position = UDim2.new(0, 16, 0.5, 0)
					BtnIconCtrl.Root.Size = UDim2.fromOffset(14, 14)
				end
				local labelBaseX = hasBtnIcon and 30 or 10
				local Label = Create("TextLabel", {
					Size = UDim2.new(1, -(labelBaseX + 20), 1, 0),
					Position = UDim2.fromOffset(labelBaseX, 0),
					BackgroundTransparency = 1,
					Text = opts.Title,
					Font = Enum.Font.Gotham,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = StaticColors.TextSecondary,
					Parent = Btn,
				})

				local Chevron, cLine1, cLine2 = CreateChevronIcon(Btn, StaticColors.TextSecondary)

				OnThemeUpdate(function()
					Btn.BackgroundColor3 = ActiveTheme.ElementBg
					BtnStroke.Color = ActiveTheme.Border
				end)

				Btn.MouseEnter:Connect(function()
					Tween(Btn, Easing.Fast, { BackgroundTransparency = 0.18, BackgroundColor3 = ActiveTheme.ElementHover })
					Tween(Label, Easing.Fast, { TextColor3 = StaticColors.TextPrimary, Position = UDim2.fromOffset(labelBaseX + 2, 0) })
					Tween(Chevron, Easing.Spring, { Position = UDim2.new(1, -7, 0.5, 0) })
					Tween(cLine1, Easing.Fast, { ImageColor3 = ActiveTheme.Accent })
					if BtnIconCtrl then
						BtnIconCtrl.SetColor(ActiveTheme.Accent, true)
					end
				end)

				Btn.MouseLeave:Connect(function()
					Tween(Btn, Easing.Fast, { BackgroundTransparency = 0.35, BackgroundColor3 = ActiveTheme.ElementBg })
					Tween(Label, Easing.Fast, { TextColor3 = StaticColors.TextSecondary, Position = UDim2.fromOffset(labelBaseX, 0) })
					Tween(Chevron, Easing.Fast, { Position = UDim2.new(1, -10, 0.5, 0) })
					Tween(cLine1, Easing.Fast, { ImageColor3 = StaticColors.TextSecondary })
					if BtnIconCtrl then
						BtnIconCtrl.SetColor(StaticColors.TextSecondary, true)
					end
				end)

				Btn.InputBegan:Connect(function(input)
					if IsPointerDown(input) then
						PlayRipple(Btn, input.Position, ActiveTheme.Accent)
						local press = Tween(BtnScale, Easing.Snap, { Scale = 0.97 })
						press.Completed:Once(function()
							Tween(BtnScale, Easing.Spring, { Scale = 1 })
						end)
					end
				end)

				Btn.Activated:Connect(function()
					if opts.Callback then
						opts.Callback()
					end
				end)
			end

			function SectionAPI:AddSlider(opts)
				local suffix = opts.Suffix or ""
				local decimals = opts.Decimals or 0
				local factor = 10 ^ decimals
				local value = math.clamp(opts.Default or opts.Min, opts.Min, opts.Max)

				local Holder = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 48),
					BackgroundTransparency = 1,
					Parent = ItemsHost,
				})
				RegisterSearch(Holder, opts.Title)

				Create("TextLabel", {
					Size = UDim2.new(1, -56, 0, 18),
					Position = UDim2.fromOffset(2, 0),
					BackgroundTransparency = 1,
					Text = opts.Title,
					Font = Enum.Font.Gotham,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = StaticColors.TextSecondary,
					Parent = Holder,
				})

				local ValueText = Create("TextLabel", {
					Size = UDim2.fromOffset(54, 18),
					Position = UDim2.new(1, -54, 0, 0),
					BackgroundTransparency = 1,
					Text = tostring(value) .. suffix,
					Font = Enum.Font.GothamMedium,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Right,
					TextColor3 = StaticColors.TextPrimary,
					Parent = Holder,
				})

				local HitArea = Create("TextButton", {
					Size = UDim2.new(1, -20, 0, 24),
					Position = UDim2.fromOffset(10, 20),
					BackgroundTransparency = 1,
					Text = "",
					AutoButtonColor = false,
					Parent = Holder,
				})

				local BarBg = Create("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					Size = UDim2.new(1, 0, 0, 6),
					Position = UDim2.fromScale(0, 0.5),
					BackgroundColor3 = ActiveTheme.ElementBg,
					BackgroundTransparency = 0.2,
					BorderSizePixel = 0,
					Parent = HitArea,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				})

				local initialPercent = (value - opts.Min) / math.max(0.0001, opts.Max - opts.Min)
				local Fill = Create("Frame", {
					Size = UDim2.fromScale(initialPercent, 1),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0,
					Parent = BarBg,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				})
				local FillGrad = Create("UIGradient", {
					Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary),
					Parent = Fill,
				})
				RegisterShimmer(FillGrad, "page", Page)

				local Thumb = Create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(1, 0.5),
					Size = UDim2.fromOffset(12, 12),
					BackgroundColor3 = ActiveTheme.AccentSecondary,
					BorderSizePixel = 0,
					Parent = Fill,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
					Create("UIStroke", { Color = ActiveTheme.Accent, Thickness = 2 }),
				})

				OnThemeUpdate(function()
					BarBg.BackgroundColor3 = ActiveTheme.ElementBg
					FillGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
					Tween(Thumb, Easing.Fast, { BackgroundColor3 = ActiveTheme.AccentSecondary })
				end)

				local function SetValue(newValue)
					local clamped = math.clamp(tonumber(newValue) or opts.Min, opts.Min, opts.Max)
					value = math.floor(clamped * factor + 0.5) / factor
					local rel = (value - opts.Min) / math.max(0.0001, opts.Max - opts.Min)
					Tween(Fill, Easing.Fast, { Size = UDim2.fromScale(rel, 1) })
					ValueText.Text = tostring(value) .. suffix
					if opts.Callback then
						opts.Callback(value)
					end
				end

				local function UpdateFromX(pointerX)
					local rel = math.clamp((pointerX - BarBg.AbsolutePosition.X) / math.max(1, BarBg.AbsoluteSize.X), 0, 1)
					local raw = opts.Min + (opts.Max - opts.Min) * rel
					local newValue = math.floor(raw * factor + 0.5) / factor
					Fill.Size = UDim2.fromScale(rel, 1)
					if newValue ~= value then
						value = newValue
						ValueText.Text = tostring(value) .. suffix
						if opts.Callback then
							opts.Callback(value)
						end
					end
				end

				HitArea.InputBegan:Connect(function(input)
					if IsPointerDown(input) then
						ClaimPointer(input)
						Tween(Thumb, Easing.Spring, { Size = UDim2.fromOffset(16, 16) })
						Tween(ValueText, Easing.Fast, { TextColor3 = ActiveTheme.Accent })
						UpdateFromX(input.Position.X)
						StartPointerDrag(input, function(moveInput)
							UpdateFromX(moveInput.Position.X)
						end, function()
							Tween(Thumb, Easing.Fast, { Size = UDim2.fromOffset(12, 12) })
							Tween(ValueText, Easing.Fast, { TextColor3 = StaticColors.TextPrimary })
						end, true)
					end
				end)

				RegisterFlag(opts, function()
					return value
				end, SetValue)

				return {
					Get = function()
						return value
					end,
					Set = SetValue,
				}
			end

			function SectionAPI:AddInput(opts)
				local Box = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 34),
					BackgroundColor3 = ActiveTheme.ElementBg,
					BackgroundTransparency = 0.3,
					BorderSizePixel = 0,
					Parent = ItemsHost,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
				})
				RegisterSearch(Box, opts.Title)
				local BoxScale = Create("UIScale", { Scale = 1, Parent = Box })

				local Stroke = Create("UIStroke", {
					Color = ActiveTheme.Border,
					Thickness = 1,
					Transparency = 0.42,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Parent = Box,
				})

				OnThemeUpdate(function()
					Box.BackgroundColor3 = ActiveTheme.ElementBg
					Stroke.Color = ActiveTheme.Border
				end)

				local Input = Create("TextBox", {
					Size = UDim2.new(1, -20, 1, 0),
					Position = UDim2.fromOffset(10, 0),
					BackgroundTransparency = 1,
					Text = opts.Default or "",
					PlaceholderText = opts.Placeholder or opts.Title,
					PlaceholderColor3 = StaticColors.TextMuted,
					Font = Enum.Font.Gotham,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					ClearTextOnFocus = false,
					TextColor3 = StaticColors.TextPrimary,
					Parent = Box,
				})

				Box.MouseEnter:Connect(function()
					if not Input:IsFocused() then
						Tween(Box, Easing.Fast, { BackgroundTransparency = 0.22 })
						Tween(Stroke, Easing.Fast, { Transparency = 0.28 })
					end
				end)
				Box.MouseLeave:Connect(function()
					if not Input:IsFocused() then
						Tween(Box, Easing.Fast, { BackgroundTransparency = 0.3 })
						Tween(Stroke, Easing.Fast, { Transparency = 0.42 })
					end
				end)
				Input.InputBegan:Connect(function(input)
					if IsPointerDown(input) then
						ClaimPointer(input)
					end
				end)
				Input.Focused:Connect(function()
					Tween(BoxScale, Easing.Spring, { Scale = 1.015 })
					Tween(Box, Easing.Fast, { BackgroundTransparency = 0.16 })
					Tween(Stroke, Easing.Fast, { Color = ActiveTheme.Accent, Transparency = 0.12 })
				end)
				Input:GetPropertyChangedSignal("Text"):Connect(function()
					if Input:IsFocused() then
						BoxScale.Scale = 1.024
						Tween(BoxScale, Easing.Spring, { Scale = 1.015 })
						Stroke.Transparency = 0.02
						Tween(Stroke, Easing.Fast, { Transparency = 0.14 })
					end
				end)

				Input.FocusLost:Connect(function(enterPressed)
					Tween(BoxScale, Easing.Fast, { Scale = 1 })
					Tween(Box, Easing.Fast, { BackgroundTransparency = 0.3 })
					Tween(Stroke, Easing.Fast, { Color = ActiveTheme.Border, Transparency = 0.42 })
					if opts.Callback and (enterPressed or Input.Text ~= "") then
						opts.Callback(Input.Text)
					end
				end)

				RegisterFlag(opts, function()
					return Input.Text
				end, function(val)
					Input.Text = tostring(val)
				end)

				return {
					Get = function()
						return Input.Text
					end,
					Set = function(val)
						Input.Text = tostring(val)
					end,
				}
			end

			function SectionAPI:AddKeybind(opts)
				local currentKey = opts.Default or Enum.KeyCode.RightShift

				local Row = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 32),
					BackgroundTransparency = 1,
					Parent = ItemsHost,
				})
				RegisterSearch(Row, opts.Title)

				Create("TextLabel", {
					Size = UDim2.new(1, -104, 1, 0),
					Position = UDim2.fromOffset(4, 0),
					BackgroundTransparency = 1,
					Text = opts.Title,
					Font = Enum.Font.Gotham,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = StaticColors.TextSecondary,
					Parent = Row,
				})

				local KeyBtn = Create("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -2, 0.5, 0),
					Size = UDim2.fromOffset(94, 24),
					BackgroundColor3 = ActiveTheme.ElementBg,
					BackgroundTransparency = 0.22,
					Text = currentKey.Name,
					Font = Enum.Font.GothamMedium,
					TextSize = 11,
					TextColor3 = StaticColors.TextPrimary,
					AutoButtonColor = false,
					BorderSizePixel = 0,
					Parent = Row,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
				})

				local KeyStroke = Create("UIStroke", {
					Color = ActiveTheme.Border,
					Thickness = 1,
					Transparency = 0.35,
					Parent = KeyBtn,
				})

				OnThemeUpdate(function()
					KeyBtn.BackgroundColor3 = ActiveTheme.ElementBg
					KeyStroke.Color = ActiveTheme.Border
				end)

				local kbEntry = nil
				local kbActive = opts.DefaultActive == true
				if opts.ShowInList then
					kbEntry = RegisterKeybindEntry({
						Title = opts.Title,
						Key = currentKey,
						Mode = opts.Mode or "Toggle",
						Active = kbActive,
						SetActive = function(act)
							kbActive = act == true
							if kbEntry then
								kbEntry.UpdateState(kbActive)
							end
							if opts.OnTrigger then
								opts.OnTrigger(kbActive)
							end
						end,
					})
				end

				local function SetKey(k)
					if typeof(k) == "EnumItem" then
						currentKey = k
						KeyBtn.Text = currentKey.Name
						if kbEntry then
							kbEntry.UpdateKey(currentKey)
						end
						if opts.Callback then
							opts.Callback(currentKey)
						end
					end
				end

				KeyBtn.Activated:Connect(function()
					if isListeningKeybind then
						return
					end
					isListeningKeybind = true
					KeyBtn.Text = "Press key..."
					Tween(KeyStroke, Easing.Fast, { Color = ActiveTheme.Accent, Transparency = 0.05 })

					telemetry.pendingBindCapture = function(keyCode)
						Tween(KeyStroke, Easing.Fast, { Color = ActiveTheme.Border, Transparency = 0.35 })
						if keyCode == Enum.KeyCode.Escape then
							KeyBtn.Text = currentKey.Name
						else
							SetKey(keyCode)
						end
					end
				end)

				RegisterFlag(opts, function()
					return currentKey
				end, SetKey)

				return {
					Get = function()
						return currentKey
					end,
					Set = SetKey,
				}
			end

			function SectionAPI:AddColorPicker(opts)
				local currentColor = opts.Default or ActiveTheme.Accent
				local opened = false

				local Container = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Parent = ItemsHost,
				}, {
					Create("UIListLayout", {
						Padding = UDim.new(0, 4),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
				})
				RegisterSearch(Container, opts.Title)

				local Header = Create("TextButton", {
					Size = UDim2.new(1, 0, 0, 32),
					BackgroundTransparency = 1,
					Text = "",
					AutoButtonColor = false,
					Parent = Container,
				})

				Create("TextLabel", {
					Size = UDim2.new(1, -46, 1, 0),
					Position = UDim2.fromOffset(4, 0),
					BackgroundTransparency = 1,
					Text = opts.Title,
					Font = Enum.Font.Gotham,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = StaticColors.TextSecondary,
					Parent = Header,
				})

				local Swatch = Create("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -2, 0.5, 0),
					Size = UDim2.fromOffset(34, 18),
					BackgroundColor3 = currentColor,
					BorderSizePixel = 0,
					Parent = Header,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
					Create("UIStroke", { Color = ActiveTheme.BorderLight, Thickness = 1, Transparency = 0.3 }),
				})

				local PickerPanel = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					BackgroundColor3 = ActiveTheme.ElementBg,
					BackgroundTransparency = 0.25,
					ClipsDescendants = true,
					Visible = false,
					BorderSizePixel = 0,
					Parent = Container,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
				})
				local PanelStroke = Create("UIStroke", {
					Color = ActiveTheme.Border,
					Thickness = 1,
					Transparency = 0.42,
					Parent = PickerPanel,
				})

				OnThemeUpdate(function()
					PickerPanel.BackgroundColor3 = ActiveTheme.ElementBg
					PanelStroke.Color = ActiveTheme.Border
				end)

				local InnerPad = Create("Frame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Parent = PickerPanel,
				}, {
					Create("UIPadding", {
						PaddingTop = UDim.new(0, 8),
						PaddingBottom = UDim.new(0, 8),
						PaddingLeft = UDim.new(0, 8),
						PaddingRight = UDim.new(0, 8),
					}),
					Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
				})

				local SwatchesRow = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 20),
					BackgroundTransparency = 1,
					Parent = InnerPad,
				}, {
					Create("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						Padding = UDim.new(0, 6),
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
				})

				local rVal = math.round(currentColor.R * 255)
				local gVal = math.round(currentColor.G * 255)
				local bVal = math.round(currentColor.B * 255)

				local rgbUpdaters = {}
				local function ApplyRGB()
					currentColor = Color3.fromRGB(rVal, gVal, bVal)
					Swatch.BackgroundColor3 = currentColor
					if opts.Callback then
						opts.Callback(currentColor)
					end
				end

				local function SetColor(col)
					if typeof(col) == "Color3" then
						rVal = math.round(col.R * 255)
						gVal = math.round(col.G * 255)
						bVal = math.round(col.B * 255)
						for _, upd in ipairs(rgbUpdaters) do
							upd()
						end
						ApplyRGB()
					end
				end

				local quickPalette = {
					Color3.fromRGB(255, 59, 82),
					Color3.fromRGB(255, 255, 255),
					Color3.fromRGB(255, 148, 194),
					Color3.fromRGB(182, 148, 255),
					Color3.fromRGB(110, 182, 255),
					Color3.fromRGB(86, 232, 168),
					Color3.fromRGB(251, 191, 36),
				}

				for _, col in ipairs(quickPalette) do
					local qBtn = Create("TextButton", {
						Size = UDim2.fromOffset(18, 18),
						BackgroundColor3 = col,
						Text = "",
						AutoButtonColor = false,
						BorderSizePixel = 0,
						Parent = SwatchesRow,
					}, {
						Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
					})
					qBtn.Activated:Connect(function()
						SetColor(col)
					end)
				end

				local function AddChannelSlider(labelText, barColor, getComp, setComp)
					local row = Create("Frame", {
						Size = UDim2.new(1, 0, 0, 18),
						BackgroundTransparency = 1,
						Parent = InnerPad,
					})
					Create("TextLabel", {
						Size = UDim2.fromOffset(14, 18),
						BackgroundTransparency = 1,
						Text = labelText,
						Font = Enum.Font.GothamBold,
						TextSize = 10,
						TextColor3 = StaticColors.TextSecondary,
						Parent = row,
					})
					local hit = Create("TextButton", {
						Size = UDim2.new(1, -20, 1, 0),
						Position = UDim2.fromOffset(18, 0),
						BackgroundTransparency = 1,
						Text = "",
						AutoButtonColor = false,
						Parent = row,
					})
					local bg = Create("Frame", {
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.fromScale(0, 0.5),
						Size = UDim2.new(1, 0, 0, 6),
						BackgroundColor3 = Color3.fromRGB(20, 14, 18),
						BorderSizePixel = 0,
						Parent = hit,
					}, {
						Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
					})
					local fill = Create("Frame", {
						Size = UDim2.fromScale(getComp() / 255, 1),
						BackgroundColor3 = barColor,
						BorderSizePixel = 0,
						Parent = bg,
					}, {
						Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
					})

					table.insert(rgbUpdaters, function()
						Tween(fill, Easing.Fast, { Size = UDim2.fromScale(getComp() / 255, 1) })
					end)

					local function Update(px)
						local rel = math.clamp((px - bg.AbsolutePosition.X) / math.max(1, bg.AbsoluteSize.X), 0, 1)
						setComp(math.round(rel * 255))
						fill.Size = UDim2.fromScale(rel, 1)
						ApplyRGB()
					end

					hit.InputBegan:Connect(function(input)
						if IsPointerDown(input) then
							ClaimPointer(input)
							Update(input.Position.X)
							StartPointerDrag(input, function(moveInput)
								Update(moveInput.Position.X)
							end, nil, true)
						end
					end)
				end

				AddChannelSlider("R", Color3.fromRGB(255, 92, 92), function() return rVal end, function(v) rVal = v end)
				AddChannelSlider("G", Color3.fromRGB(86, 224, 138), function() return gVal end, function(v) gVal = v end)
				AddChannelSlider("B", Color3.fromRGB(96, 165, 250), function() return bVal end, function(v) bVal = v end)

				Header.Activated:Connect(function()
					opened = not opened
					if opened then
						PickerPanel.Visible = true
						Tween(PickerPanel, Easing.Smooth, { Size = UDim2.new(1, 0, 0, 108) })
					else
						local closeT = Tween(PickerPanel, Easing.Smooth, { Size = UDim2.new(1, 0, 0, 0) })
						closeT.Completed:Once(function()
							if not opened then
								PickerPanel.Visible = false
							end
						end)
					end
				end)

				RegisterFlag(opts, function()
					return currentColor
				end, SetColor)

				return {
					Get = function()
						return currentColor
					end,
					Set = SetColor,
				}
			end

			function SectionAPI:AddParagraph(opts)
				local Box = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundColor3 = ActiveTheme.ElementBg,
					BackgroundTransparency = 0.45,
					BorderSizePixel = 0,
					Parent = ItemsHost,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
					Create("UIPadding", {
						PaddingTop = UDim.new(0, 8),
						PaddingBottom = UDim.new(0, 8),
						PaddingLeft = UDim.new(0, 10),
						PaddingRight = UDim.new(0, 10),
					}),
					Create("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }),
				})
				RegisterSearch(Box, opts.Title)

				OnThemeUpdate(function()
					Box.BackgroundColor3 = ActiveTheme.ElementBg
				end)

				Create("TextLabel", {
					Size = UDim2.new(1, 0, 0, 16),
					BackgroundTransparency = 1,
					Text = opts.Title,
					Font = Enum.Font.GothamBold,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = StaticColors.TextPrimary,
					Parent = Box,
				})

				local Body = Create("TextLabel", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Text = opts.Content,
					Font = Enum.Font.Gotham,
					TextSize = 11,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = StaticColors.TextSecondary,
					Parent = Box,
				})

				return {
					SetContent = function(newText)
						Body.Text = newText
					end,
				}
			end

			function SectionAPI.GetHost()
				return ItemsHost
			end

			return SectionAPI
		end

		function TabAPI:CreateConfigManager(opts)
			local cfgOpts = opts or {}
			local side = cfgOpts.Side or "Left"
			local sec = TabAPI:CreateSection(cfgOpts.Name or "Configs", side)

			local configName = "default"
			local nameInput = sec:AddInput({
				Title = "Config Name",
				Placeholder = "Enter config name...",
				Default = "default",
				Callback = function(text)
					if text ~= "" then
						configName = text
					end
				end,
			})

			local listDrop = sec:AddDropdown({
				Title = "Saved Config",
				Items = Window:GetConfigNames(),
				Default = Window:GetConfigNames()[1],
				Callback = function(selected)
					configName = selected
					nameInput.Set(selected)
				end,
			})

			sec:AddButton({
				Title = "Save Config",
				Icon = "save",
				Callback = function()
					local target = nameInput.Get()
					if target == "" then
						target = listDrop.Get()
					end
					if target == "" then
						target = "default"
					end
					Window:SaveConfig(target)
					listDrop.Refresh(Window:GetConfigNames(), target)
					Window:Notify({
						Title = "Config Saved",
						Text = "Saved profile: " .. target,
						Duration = 2.5,
					})
				end,
			})

			sec:AddButton({
				Title = "Load Config",
				Icon = "download",
				Callback = function()
					local target = listDrop.Get()
					local ok = Window:LoadConfig(target)
					Window:Notify({
						Title = ok and "Config Loaded" or "Config Missing",
						Text = ok and ("Applied profile: " .. target) or ("No saved data for: " .. target),
						Duration = 2.5,
					})
				end,
			})

			sec:AddButton({
				Title = "Delete Config",
				Icon = "trash-2",
				Callback = function()
					local target = listDrop.Get()
					Window:DeleteConfig(target)
					local names = Window:GetConfigNames()
					listDrop.Refresh(names, names[1])
					Window:Notify({
						Title = "Config Deleted",
						Text = "Removed profile: " .. target,
						Duration = 2.5,
					})
				end,
			})

			sec:AddToggle({
				Title = "Auto Load Default",
				Flag = "__AutoLoadDefault",
				NoBindManager = true,
				Default = false,
			})

			return sec
		end

		function TabAPI:CreateKeybindManager(opts)
			local kbOpts = opts or {}
			local ctrlSec = TabAPI:CreateSection(kbOpts.ControlsName or "Keybind Overlay", "Left")
			local listSec = TabAPI:CreateSection(kbOpts.Name or "Function Keybinds", "Left")

			local overlayToggle = ctrlSec:AddToggle({
				Title = "Show Keybinds Overlay",
				NoBindManager = true,
				Default = showKeybindList,
				Callback = function(on)
					Window:SetKeybindListVisible(on)
				end,
			})

			ctrlSec:AddButton({
				Title = "Clear All Keybinds",
				Icon = "trash-2",
				Callback = function()
					for _, rec in ipairs(registeredBindables) do
						rec.SetKey(nil)
					end
					Window:Notify({
						Title = "Keybinds Cleared",
						Text = "All function keybinds were reset to None.",
						Duration = 2.5,
					})
				end,
			})

			table.insert(kbOverlayListeners, function(on)
				if overlayToggle.Get() ~= on then
					overlayToggle.Set(on)
				end
			end)
			local rowsHolder = nil
			local function BuildBindRow(rec)
				if not rowsHolder then
					return
				end
				local Row = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 36),
					BackgroundColor3 = ActiveTheme.ElementBg,
					BackgroundTransparency = 0.42,
					BorderSizePixel = 0,
					Parent = rowsHolder,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
				})
				local RowStroke = Create("UIStroke", {
					Color = ActiveTheme.Border,
					Thickness = 1,
					Transparency = 0.5,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Parent = Row,
				})
				table.insert(searchableEntries, {
					Element = Row,
					SearchKey = string.lower("keybinds " .. rec.Title .. " " .. (rec.TabName or "")),
				})

				local NameLabel = Create("TextLabel", {
					Position = UDim2.fromOffset(10, 3),
					Size = UDim2.new(1, -162, 0, 16),
					BackgroundTransparency = 1,
					Text = rec.Title,
					Font = Enum.Font.GothamMedium,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = StaticColors.TextPrimary,
					Parent = Row,
				})
				local SubLabel = Create("TextLabel", {
					Position = UDim2.fromOffset(10, 19),
					Size = UDim2.new(1, -162, 0, 12),
					BackgroundTransparency = 1,
					Text = rec.TabName or "Feature",
					Font = Enum.Font.Gotham,
					TextSize = 10,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = StaticColors.TextMuted,
					Parent = Row,
				})

				local ModeBtn = Create("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -94, 0.5, 0),
					Size = UDim2.fromOffset(52, 24),
					BackgroundColor3 = ActiveTheme.CardBg,
					BackgroundTransparency = 0.2,
					Text = rec.GetMode(),
					Font = Enum.Font.GothamMedium,
					TextSize = 10,
					TextColor3 = StaticColors.TextSecondary,
					AutoButtonColor = false,
					BorderSizePixel = 0,
					Parent = Row,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
				})
				local ModeStroke = Create("UIStroke", {
					Color = ActiveTheme.Border,
					Thickness = 1,
					Transparency = 0.45,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Parent = ModeBtn,
				})

				local KeyBtn = Create("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -6, 0.5, 0),
					Size = UDim2.fromOffset(82, 24),
					BackgroundColor3 = ActiveTheme.CardBg,
					BackgroundTransparency = 0.15,
					Text = "None",
					Font = Enum.Font.GothamBold,
					TextSize = 11,
					TextColor3 = StaticColors.TextMuted,
					AutoButtonColor = false,
					BorderSizePixel = 0,
					Parent = Row,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
				})
				local KeyStroke = Create("UIStroke", {
					Color = ActiveTheme.Border,
					Thickness = 1,
					Transparency = 0.4,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Parent = KeyBtn,
				})

				local function SyncRow()
					local k = rec.GetKey()
					local hasK = typeof(k) == "EnumItem"
					KeyBtn.Text = hasK and ShortKeyName(k) or "None"
					KeyBtn.TextColor3 = hasK and ActiveTheme.AccentSecondary or StaticColors.TextMuted
					KeyStroke.Color = hasK and ActiveTheme.Accent or ActiveTheme.Border
					KeyStroke.Transparency = hasK and 0.25 or 0.45
					ModeBtn.Text = rec.GetMode()
					ModeBtn.TextColor3 = (rec.GetMode() == "Hold") and ActiveTheme.Accent or StaticColors.TextSecondary
				end
				SyncRow()
				rec.OnSync(SyncRow)

				OnThemeUpdate(function()
					Row.BackgroundColor3 = ActiveTheme.ElementBg
					RowStroke.Color = ActiveTheme.Border
					ModeBtn.BackgroundColor3 = ActiveTheme.CardBg
					ModeStroke.Color = ActiveTheme.Border
					KeyBtn.BackgroundColor3 = ActiveTheme.CardBg
					SyncRow()
				end)

				ModeBtn.Activated:Connect(function()
					local nextMode = (rec.GetMode() == "Toggle") and "Hold" or "Toggle"
					rec.SetMode(nextMode)
				end)

				KeyBtn.Activated:Connect(function()
					if isListeningKeybind then
						return
					end
					isListeningKeybind = true
					KeyBtn.Text = "Press..."
					Tween(KeyStroke, Easing.Fast, { Color = ActiveTheme.Accent, Transparency = 0.05 })
					telemetry.pendingBindCapture = function(keyCode)
						if keyCode == Enum.KeyCode.Escape then
							SyncRow()
						elseif keyCode == Enum.KeyCode.Backspace or keyCode == Enum.KeyCode.Delete then
							rec.SetKey(nil)
						else
							rec.SetKey(keyCode)
						end
					end
				end)
			end

			local container = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Parent = listSec.GetHost(),
			}, {
				Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			rowsHolder = container

			for _, rec in ipairs(registeredBindables) do
				BuildBindRow(rec)
			end
			table.insert(bindableListeners, BuildBindRow)

			return {
				SetOverlayToggle = function(val)
					overlayToggle.Set(val)
				end,
			}
		end

		return TabAPI
	end

	if not skipIntro then
		PlayIntroSplash({
			ScreenGui = ScreenGui,
			Theme = ActiveTheme,
			LogoText = logoText,
			LogoImage = ResolveLogoImage(cfg.LogoImage),
			RichTitle = formattedRichTitle,
			Subtitle = windowSubtitle or gameName,
			RegisterShimmer = RegisterShimmer,
			IsAlive = function()
				return alive and not manualDestroy
			end,
			OnFinished = function()
				introPlaying = false
				isWindowOpen = true
				MainFrame.Visible = true
				WindowScale.Scale = 0.86 * userUIScale
				ClipGroup.GroupTransparency = 1
				Tween(WindowScale, Easing.Pop, { Scale = userUIScale })
				Tween(ClipGroup, Easing.Smooth, { GroupTransparency = 0 })
				if activeTabName == "Home" then
					FlushTelemetry()
				end
				if showWatermark then
					WatermarkFrame.Visible = true
				end
				if showKeybindList then
					KeybindListFrame.Visible = true
					RefreshKeybindList()
				end
				if IsTouchDevice then
					CircleToggleBtn.Visible = true
					CircleScale.Scale = 0.6
					Tween(CircleScale, Easing.Pop, { Scale = 1 })
				end
				for _, queued in ipairs(pendingNotifyQueue) do
					Window:Notify(queued)
				end
				table.clear(pendingNotifyQueue)
			end,
		})
	end

	--// fusion hooks, the facade drives the window through these
	function Window:SetVisible(visible)
		SetWindowVisible(visible)
	end

	function Window:GetVisible()
		return isWindowOpen
	end

	function Window:SelectTabByName(name)
		SelectTab(name)
	end

	function Window:GetScreenGui()
		return ScreenGui
	end

	function Window:GetMainFrame()
		return MainFrame
	end

	function Window:GetTheme()
		return ActiveTheme
	end

	function Window:GetThemeNames()
		local names = {}
		for name in pairs(ThemePresets) do
			table.insert(names, name)
		end
		table.sort(names)
		return names
	end

	--// if the intro splash ever stalls, the window still opens on its own
	task.spawn(function()
		task.wait(9)
		if introPlaying and alive and not manualDestroy then
			introPlaying = false
			isWindowOpen = true
			MainFrame.Visible = true
			WindowScale.Scale = userUIScale
			ClipGroup.GroupTransparency = 0
			for _, queued in ipairs(pendingNotifyQueue) do
				Window:Notify(queued)
			end
			table.clear(pendingNotifyQueue)
		end
	end)

	return Window
end
--// ==========================================================================
--// fusion facade
--//
--// the engine above draws the window; this is the monterey shaped api our
--// scripts are written against, mapped onto it. nothing in here yields the
--// thread that builds the menu, and nothing in here reaches the network.
--// ==========================================================================

local FUSION_DEFAULT_THEME = "Fusion Nebula"

--// monterey tabs carry repo icon paths, we draw lucide glyphs instead
local FUSION_ICONS = {
	actions = "zap",
	configs = "save",
	fusion = "palette",
	assist = "crosshair",
	binds = "keyboard",
	combat = "swords",
	effects = "sparkles",
	esp = "eye",
	farm = "activity",
	fun = "flame",
	info = "info",
	["local"] = "user",
	misc = "sliders-horizontal",
	movement = "move",
	overlay = "layers",
	player = "user",
	rage = "swords",
	saved = "save",
	session = "clock",
	settings = "settings",
	skins = "palette",
	spectators = "users",
	utility = "sliders",
	visuals = "eye",
	whitelist = "shield-check",
	world = "globe",
}

local FUSION_ICON_FALLBACK = {
	combat = "swords",
	render = "eye",
	movement = "move",
	utility = "sliders",
}

local function fusionIcon(iconPath, name)
	local key = string.lower(tostring(name or ""))
	if FUSION_ICONS[key] then
		return FUSION_ICONS[key]
	end
	for token, icon in pairs(FUSION_ICONS) do
		if string.find(key, token, 1, true) then
			return icon
		end
	end
	local asset = string.lower(tostring(iconPath or ""))
	for token, icon in pairs(FUSION_ICON_FALLBACK) do
		if string.find(asset, token, 1, true) then
			return icon
		end
	end
	return "dot"
end

local function fusionTitle(name)
	local text = tostring(name or "page")
	return (string.gsub(text, "^%l", string.upper))
end

function UILibrary.Fusion(opts)
	opts = opts or {}

	local themeName = (opts.Theme and ThemePresets[opts.Theme]) and opts.Theme or FUSION_DEFAULT_THEME
	local theme = ThemePresets[themeName]

	local library = {
		Fusion = true,
		Name = opts.Title or "monterey fusion",
		Theme = themeName,
		Bind = opts.ToggleKey or Enum.KeyCode.RightShift,
		Loaded = false,
		Visible = false,
		Profile = opts.Profile or "default",
		screenGui = nil,
		windowapi = nil,
		connections = {},
	}

	--// monterey exposed its palette, our hand built widgets read it
	local baseFont = Font.fromEnum(Enum.Font.Code)
	local weights = {
		Light = Enum.FontWeight.Light,
		Regular = Enum.FontWeight.Regular,
		Medium = Enum.FontWeight.Medium,
		SemiBold = Enum.FontWeight.SemiBold,
		Bold = Enum.FontWeight.Bold,
	}

	local pallet = {
		font = baseFont,
		gradientTop = theme.Accent,
		gradientBottom = theme.AccentSecondary,
		accent = theme.Accent,
		accentSecondary = theme.AccentSecondary,
		text = StaticColors.TextPrimary,
		subText = StaticColors.TextSecondary,
		muted = StaticColors.TextMuted,
		card = theme.CardBg,
		element = theme.ElementBg,
	}

	function pallet.fontFace(weight)
		return Font.new(baseFont.Family, weights[weight] or Enum.FontWeight.Regular)
	end

	library.pallet = pallet

	--// the engine keeps the live theme, the palette follows it
	OnGlobalThemeUpdate(function(nextTheme)
		pallet.gradientTop = nextTheme.Accent
		pallet.gradientBottom = nextTheme.AccentSecondary
		pallet.accent = nextTheme.Accent
		pallet.accentSecondary = nextTheme.AccentSecondary
		pallet.card = nextTheme.CardBg
		pallet.element = nextTheme.ElementBg
	end)

	local function makeSignal()
		local signal = {}
		local connections = {}

		function signal:Connect(fn)
			local conn = { Connected = true, fn = fn }
			function conn:Disconnect()
				conn.Connected = false
				for index, entry in ipairs(connections) do
					if entry == conn then
						table.remove(connections, index)
						break
					end
				end
			end
			table.insert(connections, conn)
			return conn
		end

		function signal:Once(fn)
			local conn
			conn = signal:Connect(function(...)
				if conn then
					conn:Disconnect()
				end
				fn(...)
			end)
			return conn
		end

		function signal:Fire(...)
			for _, conn in ipairs(table.clone(connections)) do
				if conn.Connected then
					task.spawn(conn.fn, ...)
				end
			end
		end

		return signal
	end

	library.unload = makeSignal()

	--// toasts: queued until the window exists, then handed to the engine
	local window = nil
	local notifyQueue = {}
	local notifyMuted = false

	function library.Notify(title, description, duration)
		if notifyMuted then
			return
		end
		local payload = {
			Title = tostring(title == nil and "monterey" or title),
			Text = tostring(description == nil and "" or description),
			Duration = duration or 4,
		}
		if window then
			window:Notify(payload)
		else
			table.insert(notifyQueue, payload)
		end
	end

	function library.CreateNotification(self, args)
		if type(self) == "table" and self ~= library then
			args = self
		end
		args = args or {}
		library.Notify(args.Title, args.Description, args.Time)
	end

	function library.MuteNotifications(muted)
		notifyMuted = muted == true
	end

	function library:Clean(connection)
		table.insert(library.connections, connection)
		return connection
	end

	--// --------------------------------------------------------------- pages
	local function buildPage(tabApi, name, flagPrefix, description)
		local page = {
			Name = name,
			Tab = tabApi,
			FlagPrefix = flagPrefix,
			Toggles = {},
			Sliders = {},
			Dropdowns = {},
			ColorPickers = {},
			Buttons = {},
			Pages = {},
		}

		local section = tabApi:CreateSection(name, "Left")
		page.Section = section

		if description and description ~= "" then
			section:AddParagraph({ Title = fusionTitle(name), Content = tostring(description) })
		end

		--// hand built widgets (session cards, action grids) live in this frame
		local container = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 500,
			Parent = section.GetHost(),
		})
		page.optionsContainer = container

		local function makeHandle(element, kind, title)
			local handle = {
				Name = title,
				Kind = kind,
				Element = element,
				Page = page,
				connections = {},
			}

			function handle:Get()
				if element and element.Get then
					return element.Get()
				end
				return nil
			end

			function handle:Set(value)
				if element and element.Set then
					element.Set(value)
				end
			end

			function handle:Destroy()
				handle.Destroyed = true
				for _, conn in ipairs(handle.connections) do
					pcall(function()
						conn:Disconnect()
					end)
				end
				table.clear(handle.connections)
			end

			--// nested options keep monterey's chaining, they just render under
			--// their parent in the same card
			function handle:CreateToggle(args) return page:CreateToggle(args) end
			function handle:CreateOptionToggle(args) return page:CreateOptionToggle(args) end
			function handle:CreateSlider(args) return page:CreateSlider(args) end
			function handle:CreateDropdown(args) return page:CreateDropdown(args) end
			function handle:CreateColorPicker(args) return page:CreateColorPicker(args) end
			function handle:CreateButton(args) return page:CreateButton(args) end
			function handle:CreateTextbox(args) return page:CreateTextbox(args) end
			function handle:CreateKeybind(args) return page:CreateKeybind(args) end
			function handle:CreateCustomPage(args) return page:CreateCustomPage(args) end
			function handle:CreateNotification(args) library.Notify(args and args.Title, args and args.Description, args and args.Time) end

			return handle
		end

		function page:CreateToggle(args)
			args = args or {}
			local title = tostring(args.Name or "toggle")
			local enabled = args.Enabled == true
			local handle

			local element = section:AddToggle({
				Title = title,
				Flag = flagPrefix .. title,
				Default = enabled,
				NoBindManager = args.NoBindManager == true,
				Callback = function(state)
					if handle then
						handle.Enabled = state == true
					end
					if args.Callback then
						task.spawn(args.Callback, state == true)
					end
				end,
			})

			handle = makeHandle(element, "toggle", title)
			handle.Enabled = enabled
			handle.ShortDescription = args.ShortDescription
			handle.Options = {}

			--// monterey fires the callback once when the default is on
			function handle:Toggle(bool, unload)
				local target = bool
				if target == nil then
					target = not handle.Enabled
				end
				target = target == true
				if target == handle.Enabled then
					return
				end
				handle.Enabled = target
				if element and element.Set then
					element.Set(target)
				end
				if args.Callback then
					task.spawn(args.Callback, target, unload)
				end
			end

			function handle:Set(bool)
				handle:Toggle(bool)
			end

			function handle:Select(bool)
				handle:Toggle(bool)
			end

			function handle:Get()
				return handle.Enabled
			end

			if enabled and args.Callback then
				task.spawn(args.Callback, true)
			end

			table.insert(page.Toggles, handle)
			return handle
		end

		--// monterey's compact sub toggle, same element, flagged as an option
		function page:CreateOptionToggle(args)
			local handle = page:CreateToggle(args)
			handle.IsOption = true
			return handle
		end

		function page:CreateSlider(args)
			args = args or {}
			local title = tostring(args.Name or "slider")
			local min = tonumber(args.Min) or 0
			local max = tonumber(args.Max) or 100
			local default = tonumber(args.Default) or min
			local handle

			local element = section:AddSlider({
				Title = title,
				Flag = flagPrefix .. title,
				Min = min,
				Max = max,
				Default = default,
				Decimals = tonumber(args.Decimals) or 0,
				Suffix = args.Suffix or "",
				Callback = function(value)
					if handle then
						handle.Value = value
					end
					if args.Callback then
						task.spawn(args.Callback, value)
					end
				end,
			})

			handle = makeHandle(element, "slider", title)
			handle.Value = element and element.Get and element.Get() or default
			handle.Min = min
			handle.Max = max

			function handle:Set(value)
				if element and element.Set then
					element.Set(value)
				end
			end

			if args.Callback then
				task.spawn(args.Callback, handle.Value)
			end

			table.insert(page.Sliders, handle)
			return handle
		end

		function page:CreateDropdown(args)
			args = args or {}
			local title = tostring(args.Name or "dropdown")
			local items = {}
			for _, item in ipairs(args.List or args.Items or {}) do
				table.insert(items, tostring(item))
			end
			local default = tostring(args.Default or items[1] or "")
			local handle

			local element = section:AddDropdown({
				Title = title,
				Flag = flagPrefix .. title,
				Items = items,
				Default = default,
				Callback = function(value)
					if handle then
						handle.Value = value
					end
					if args.Callback then
						task.spawn(args.Callback, value)
					end
				end,
			})

			handle = makeHandle(element, "dropdown", title)
			handle.Value = element and element.Get and element.Get() or default
			handle.List = items

			--// monterey grows dropdowns at runtime, the engine rebuilds its list
			function handle:CreateOption(name)
				local text = tostring(name)
				if table.find(items, text) then
					return text
				end
				table.insert(items, text)
				if element and element.Refresh then
					element.Refresh(items)
				end
				return text
			end

			handle.Add = handle.CreateOption

			function handle:Refresh(list)
				table.clear(items)
				for _, item in ipairs(list or {}) do
					table.insert(items, tostring(item))
				end
				if element and element.Refresh then
					element.Refresh(items)
				end
			end

			function handle:Set(value)
				if element and element.Set then
					element.Set(tostring(value))
				end
			end

			if args.Callback and default ~= "" then
				task.spawn(args.Callback, default)
			end

			table.insert(page.Dropdowns, handle)
			return handle
		end

		function page:CreateColorPicker(args)
			args = args or {}
			local title = tostring(args.Name or "color")
			local default = args.Default or theme.Accent
			local handle

			local element = section:AddColorPicker({
				Title = title,
				Flag = flagPrefix .. title,
				Default = default,
				Callback = function(color)
					if handle then
						handle.Value = color
					end
					if args.Callback then
						task.spawn(args.Callback, color)
					end
				end,
			})

			handle = makeHandle(element, "colorpicker", title)
			handle.Value = element and element.Get and element.Get() or default

			if args.Callback then
				task.spawn(args.Callback, handle.Value)
			end

			table.insert(page.ColorPickers, handle)
			return handle
		end

		function page:CreateButton(args)
			args = args or {}
			local title = tostring(args.Name or args.Title or "button")

			local element = section:AddButton({
				Title = title,
				Icon = args.Icon or fusionIcon(nil, title),
				Callback = function()
					if args.Callback then
						task.spawn(args.Callback)
					end
				end,
			})

			local handle = makeHandle(element, "button", title)
			table.insert(page.Buttons, handle)
			return handle
		end

		function page:CreateTextbox(args)
			args = args or {}
			local title = tostring(args.Name or "text")

			local element = section:AddInput({
				Title = title,
				Placeholder = args.Placeholder or args.ShortDescription or title,
				Default = args.Default or "",
				Callback = function(text)
					if args.Callback then
						task.spawn(args.Callback, text)
					end
				end,
			})

			return makeHandle(element, "textbox", title)
		end

		function page:CreateKeybind(args)
			args = args or {}
			local title = tostring(args.Name or "keybind")

			local element = section:AddKeybind({
				Title = title,
				Flag = flagPrefix .. title,
				Default = args.Default or args.Key,
				Callback = function(key)
					if args.Callback then
						task.spawn(args.Callback, key)
					end
				end,
			})

			return makeHandle(element, "keybind", title)
		end

		function page:CreateNotification(args)
			args = args or {}
			library.Notify(args.Title, args.Description, args.Time)
		end

		--// monterey hides sub pages behind a button, we give them their own card
		function page:CreateCustomPage(args)
			args = args or {}
			local subName = tostring(args.Name or "page")
			local sub = buildPage(tabApi, subName, flagPrefix .. subName .. "/", args.ShortDescription)
			table.insert(page.Pages, sub)
			return sub
		end

		return page
	end

	--// -------------------------------------------------------------- window
	local settingsBuilt = false

	local function buildSettingsPage(windowapi)
		if settingsBuilt then
			return
		end
		settingsBuilt = true

		local page = windowapi:CreateTab({ Name = "fusion", Icon = "palette" })
		local look = page.Section

		local themeNames = {}
		for name in pairs(ThemePresets) do
			table.insert(themeNames, name)
		end
		table.sort(themeNames)

		look:AddDropdown({
			Title = "Theme",
			Flag = "fusion/theme",
			Items = themeNames,
			Default = themeName,
			Callback = function(name)
				if window and window.SetTheme then
					window:SetTheme(name)
					themeName = name
					library.Theme = name
				end
			end,
		})

		look:AddColorPicker({
			Title = "Accent Color",
			Flag = "fusion/accent",
			Default = theme.Accent,
			Callback = function(color)
				if window and window.SetAccentColor then
					window:SetAccentColor(color)
				end
			end,
		})

		look:AddSlider({
			Title = "Glass",
			Flag = "fusion/glass",
			Min = 5,
			Max = 78,
			Default = math.round((opts.Transparency or 0.14) * 100),
			Suffix = "%",
			Callback = function(value)
				if window and window.SetGlassTransparency then
					window:SetGlassTransparency(value / 100)
				end
			end,
		})

		look:AddSlider({
			Title = "Corner Radius",
			Flag = "fusion/corner",
			Min = 4,
			Max = 22,
			Default = opts.CornerRadius or 13,
			Suffix = "px",
			Callback = function(value)
				if window and window.SetCornerRadius then
					window:SetCornerRadius(value)
				end
			end,
		})

		look:AddSlider({
			Title = "Interface Scale",
			Flag = "fusion/scale",
			Min = 70,
			Max = 135,
			Default = math.round((opts.UIScale or 1) * 100),
			Suffix = "%",
			Callback = function(value)
				if window and window.SetUIScale then
					window:SetUIScale(value / 100)
				end
			end,
		})

		look:AddToggle({
			Title = "Watermark",
			Flag = "fusion/watermark",
			Default = opts.ShowWatermark ~= false,
			Callback = function(state)
				if window and window.SetWatermarkVisible then
					window:SetWatermarkVisible(state)
				end
			end,
		})

		look:AddToggle({
			Title = "Header Stats",
			Flag = "fusion/stats",
			Default = opts.ShowStatsInHeader ~= false,
			Callback = function(state)
				if window and window.SetStatsVisible then
					window:SetStatsVisible(state)
				end
			end,
		})

		look:AddToggle({
			Title = "Keybind Overlay",
			Flag = "fusion/keybinds",
			Default = opts.ShowKeybinds ~= false,
			Callback = function(state)
				if window and window.SetKeybindListVisible then
					window:SetKeybindListVisible(state)
				end
			end,
		})

		look:AddKeybind({
			Title = "Menu Toggle Key",
			Flag = "fusion/togglekey",
			Default = library.Bind,
			Callback = function(key)
				if typeof(key) ~= "EnumItem" then
					return
				end
				library.Bind = key
				if window and window.SetToggleKey then
					window:SetToggleKey(key)
				end
			end,
		})

		--// saved flag sets live in MontereyFusion/Configs
		if page.Tab and page.Tab.CreateConfigManager then
			page.Tab:CreateConfigManager({ Name = "configs", Side = "Left" })
		end

		look:AddButton({
			Title = "Unload",
			Icon = "power",
			Callback = function()
				library:Destruct()
			end,
		})
	end

	function library:CreateWindow(title)
		if window then
			return library.windowapi
		end

		window = UILibrary.CreateWindow({
			Title = title or library.Name,
			LogoText = opts.LogoText or "M",
			LogoImage = opts.LogoImage,
			Subtitle = opts.Subtitle,
			ToggleKey = library.Bind,
			Theme = themeName,
			Transparency = opts.Transparency or 0.14,
			CornerRadius = opts.CornerRadius or 13,
			UIScale = opts.UIScale or 1,
			Size = opts.Size or Vector2.new(840, 545),
			ShowStatsInHeader = opts.ShowStatsInHeader ~= false,
			ShowWatermark = opts.ShowWatermark ~= false,
			ShowWatermarkName = opts.ShowWatermarkName ~= false,
			ShowKeybinds = opts.ShowKeybinds ~= false,
			SkipIntro = opts.SkipIntro == true,
		})

		library.screenGui = window.GetScreenGui and window:GetScreenGui() or nil
		library.Visible = true

		local windowapi = {
			Name = tostring(title or library.Name),
			Tabs = {},
			Sections = {},
			Window = window,
		}

		--// monterey groups tabs into sidebar sections, this sidebar is flat, so
		--// the group is kept as a record and tab order decides placement
		function windowapi:CreateSection(args)
			local record = {
				Name = tostring((args and args.Name) or "section"),
				Tabs = {},
			}
			table.insert(windowapi.Sections, record)
			return record
		end

		function windowapi:CreateTab(args)
			args = args or {}
			local name = tostring(args.Name or "tab")
			local tabApi = window:CreateTab(name, fusionIcon(args.Icon, name), true)
			local page = buildPage(tabApi, name, name .. "/", args.ShortDescription)

			if args.Section and type(args.Section) == "table" and args.Section.Tabs then
				table.insert(args.Section.Tabs, page)
			end

			table.insert(windowapi.Tabs, page)

			if args.Default == true and window.SelectTabByName then
				window:SelectTabByName(name)
			end

			return page
		end

		function windowapi:Save()
			library:SaveProfile(library.Profile)
		end

		function windowapi:Hide(bool)
			library:Hide(bool)
		end

		function windowapi:CreateNotification(args)
			args = args or {}
			library.Notify(args.Title, args.Description, args.Time)
		end

		library.windowapi = windowapi

		for _, payload in ipairs(notifyQueue) do
			window:Notify(payload)
		end
		table.clear(notifyQueue)

		return windowapi
	end

	--// monterey's Hide(bool) sets visibility, Hide(true) shows the window
	function library.Hide(self, bool)
		if type(self) == "boolean" then
			bool = self
		end
		if not window then
			return
		end
		local visible = bool
		if visible == nil then
			visible = not library.Visible
		end
		library.Visible = visible == true
		if window.SetVisible then
			window:SetVisible(library.Visible)
		end
	end

	function library:SaveProfile(profile)
		local name = tostring(profile or library.Profile or "default")
		library.Profile = name
		if not window or not window.SaveConfig then
			return
		end
		local ok, err = pcall(function()
			window:SaveConfig(name)
		end)
		if not ok then
			library.Notify("monterey", "config save broke: " .. tostring(err))
		end
	end

	function library:LoadProfile(profile)
		local name = tostring(profile or library.Profile or "default")
		library.Profile = name
		if not window or not window.LoadConfig then
			return false
		end
		local loaded = false
		pcall(function()
			loaded = window:LoadConfig(name) == true
		end)
		return loaded
	end

	function library:StartSaveLoop(profile)
		--// the menu is complete at this point, so the settings card goes last
		buildSettingsPage(library.windowapi)

		if library.SaveLoopStarted then
			return
		end
		library.SaveLoopStarted = true

		task.spawn(function()
			while library.Loaded do
				task.wait(20)
				if not library.Loaded then
					break
				end
				pcall(function()
					library:SaveProfile(profile or library.Profile)
				end)
			end
		end)
	end

	function library:Destruct(self)
		local target = self or library
		if target ~= library and type(target) ~= "table" then
			target = library
		end

		target.Loaded = false
		pcall(function()
			target.unload:Fire()
		end)
		pcall(function()
			target:SaveProfile(target.Profile)
		end)

		for _, connection in ipairs(target.connections or {}) do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(target.connections or {})

		if window then
			local dying = window
			window = nil
			task.spawn(function()
				pcall(function()
					dying:Destroy()
				end)
			end)
		end
	end

	library.DestructWindow = library.Destruct

	function library:Toggle(bool)
		library:Hide(bool)
	end

	return library
end

return UILibrary
