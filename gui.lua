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

local LocalPlayer = Players and Players.LocalPlayer or nil
if Players and not LocalPlayer and RunService and RunService:IsClient() then
	local waitStart = os.clock()
	while not Players.LocalPlayer and (os.clock() - waitStart) < 5 do
		task.wait(0.05)
	end
	LocalPlayer = Players.LocalPlayer
end
local PlayerGui = nil
if LocalPlayer then
	PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5)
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
	["Classic Red & White"] = {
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
	["Fusion Violet"] = {
		WindowBg = Color3.fromRGB(9, 6, 17),
		WindowGradA = Color3.fromRGB(34, 16, 66),
		WindowGradB = Color3.fromRGB(6, 4, 12),
		SidebarBg = Color3.fromRGB(7, 5, 14),
		CardBg = Color3.fromRGB(20, 12, 38),
		ElementBg = Color3.fromRGB(30, 18, 56),
		ElementHover = Color3.fromRGB(43, 26, 78),
		Border = Color3.fromRGB(58, 22, 122),
		BorderLight = Color3.fromRGB(155, 48, 232),
		Accent = Color3.fromRGB(124, 22, 208),
		AccentSecondary = Color3.fromRGB(52, 16, 150),
		AccentText = Color3.fromRGB(246, 240, 255),
	},
	["Ice Slate"] = {
		WindowBg = Color3.fromRGB(8, 10, 14),
		WindowGradA = Color3.fromRGB(14, 18, 26),
		WindowGradB = Color3.fromRGB(5, 6, 9),
		SidebarBg = Color3.fromRGB(6, 8, 11),
		CardBg = Color3.fromRGB(13, 16, 22),
		ElementBg = Color3.fromRGB(20, 24, 33),
		ElementHover = Color3.fromRGB(30, 36, 48),
		Border = Color3.fromRGB(40, 52, 70),
		BorderLight = Color3.fromRGB(96, 140, 190),
		Accent = Color3.fromRGB(56, 189, 248),
		AccentSecondary = Color3.fromRGB(23, 92, 138),
		AccentText = Color3.fromRGB(8, 12, 18),
	},
}

local StaticColors = {
	TextPrimary = Color3.fromRGB(255, 255, 255),
	TextSecondary = Color3.fromRGB(228, 212, 220),
	TextMuted = Color3.fromRGB(174, 150, 160),
	ToggleOffBg = Color3.fromRGB(40, 33, 56),
	ToggleOffKnob = Color3.fromRGB(205, 196, 226),
	OnlineGreen = Color3.fromRGB(52, 211, 153),
	WarnYellow = Color3.fromRGB(251, 191, 36),
	BadRed = Color3.fromRGB(248, 113, 113),
	DotRed = Color3.fromRGB(255, 68, 88),
	DotYellow = Color3.fromRGB(255, 196, 64),
	DotGreen = Color3.fromRGB(245, 245, 248),
	NullsRedHex = "#C084FC",
	HubWhiteHex = "#FFFFFF",
}

local function BoostPreset(preset)
	if type(preset) == "table" and preset.WindowGradA and preset.WindowGradB then
		preset.WindowGradA = preset.WindowGradA:Lerp(Color3.new(1, 1, 1), 0.22)
		preset.WindowGradB = preset.WindowGradB:Lerp(Color3.new(0, 0, 0), 0.30)
	end
end
for _, preset in pairs(ThemePresets) do
	BoostPreset(preset)
end

local Assets = {
	Shadow = "rbxassetid://6014261993",
	Glow = "rbxassetid://8992230677",
	Logo = "rbxassetid://134913889668944",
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
	["a-arrow-down"] = "rbxassetid://92867583610071",
	["a-arrow-up"] = "rbxassetid://132318504999733",
	["a-large-small"] = "rbxassetid://111491496660216",
	["accessibility"] = "rbxassetid://114029945302017",
	["air-vent"] = "rbxassetid://81517226012329",
	["airplay"] = "rbxassetid://115020759309179",
	["alarm-clock-check"] = "rbxassetid://76437352099157",
	["alarm-clock-minus"] = "rbxassetid://77364179863205",
	["alarm-clock-off"] = "rbxassetid://97904885874823",
	["alarm-clock-plus"] = "rbxassetid://80468822979214",
	["alarm-clock"] = "rbxassetid://126259032907535",
	["alarm-smoke"] = "rbxassetid://96965448419685",
	["album"] = "rbxassetid://127358331163602",
	["align-center-horizontal"] = "rbxassetid://81570549209434",
	["align-center-vertical"] = "rbxassetid://118470463752466",
	["align-end-horizontal"] = "rbxassetid://139502909745427",
	["align-end-vertical"] = "rbxassetid://96528869059554",
	["align-horizontal-distribute-center"] = "rbxassetid://97220086126656",
	["align-horizontal-distribute-end"] = "rbxassetid://106128590702022",
	["align-horizontal-distribute-start"] = "rbxassetid://76074660002997",
	["align-horizontal-justify-center"] = "rbxassetid://75732302772427",
	["align-horizontal-justify-end"] = "rbxassetid://129167626402283",
	["align-horizontal-justify-start"] = "rbxassetid://130161830325281",
	["align-horizontal-space-around"] = "rbxassetid://91646106782950",
	["align-horizontal-space-between"] = "rbxassetid://103886093046990",
	["align-start-horizontal"] = "rbxassetid://125674804697729",
	["align-start-vertical"] = "rbxassetid://105020230154823",
	["align-vertical-distribute-center"] = "rbxassetid://93791183635525",
	["align-vertical-distribute-end"] = "rbxassetid://139354223511433",
	["align-vertical-distribute-start"] = "rbxassetid://74961997822126",
	["align-vertical-justify-center"] = "rbxassetid://134754696166569",
	["align-vertical-justify-end"] = "rbxassetid://92569381441969",
	["align-vertical-justify-start"] = "rbxassetid://99692844572718",
	["align-vertical-space-around"] = "rbxassetid://96206012459190",
	["align-vertical-space-between"] = "rbxassetid://124998077349706",
	["ambulance"] = "rbxassetid://78599995190651",
	["ampersand"] = "rbxassetid://75272915739209",
	["ampersands"] = "rbxassetid://126947193455996",
	["amphora"] = "rbxassetid://137370389604364",
	["anchor"] = "rbxassetid://92181172123618",
	["angry"] = "rbxassetid://74237056000103",
	["annoyed"] = "rbxassetid://80064369052011",
	["antenna"] = "rbxassetid://99628923540956",
	["anvil"] = "rbxassetid://100203029845919",
	["aperture"] = "rbxassetid://83396154449972",
	["app-window-mac"] = "rbxassetid://79587216113811",
	["app-window"] = "rbxassetid://93142176757189",
	["apple"] = "rbxassetid://104349242902442",
	["archive-restore"] = "rbxassetid://78956681942188",
	["archive-x"] = "rbxassetid://75830115088395",
	["archive"] = "rbxassetid://122180020814574",
	["armchair"] = "rbxassetid://105384358373973",
	["arrow-big-down-dash"] = "rbxassetid://137987229582002",
	["arrow-big-down"] = "rbxassetid://81081164158885",
	["arrow-big-left-dash"] = "rbxassetid://97827621354677",
	["arrow-big-left"] = "rbxassetid://85973092492641",
	["arrow-big-right-dash"] = "rbxassetid://117825834972403",
	["arrow-big-right"] = "rbxassetid://82960676755590",
	["arrow-big-up-dash"] = "rbxassetid://99260194327483",
	["arrow-big-up"] = "rbxassetid://93136954756149",
	["arrow-down-0-1"] = "rbxassetid://120961896217875",
	["arrow-down-1-0"] = "rbxassetid://93474255891850",
	["arrow-down-a-z"] = "rbxassetid://99554596207900",
	["arrow-down-from-line"] = "rbxassetid://132045845807798",
	["arrow-down-left"] = "rbxassetid://102899325237364",
	["arrow-down-narrow-wide"] = "rbxassetid://129105261655061",
	["arrow-down-right"] = "rbxassetid://123109928624974",
	["arrow-down-to-dot"] = "rbxassetid://101675355931221",
	["arrow-down-to-line"] = "rbxassetid://87050478931254",
	["arrow-down-up"] = "rbxassetid://85780258549577",
	["arrow-down-wide-narrow"] = "rbxassetid://88461733425991",
	["arrow-down-z-a"] = "rbxassetid://76115279362232",
	["arrow-down"] = "rbxassetid://98764963621439",
	["arrow-left-from-line"] = "rbxassetid://87857914437603",
	["arrow-left-right"] = "rbxassetid://131324733048447",
	["arrow-left-to-line"] = "rbxassetid://118645136026970",
	["arrow-left"] = "rbxassetid://102531941843733",
	["arrow-right-from-line"] = "rbxassetid://74073639809355",
	["arrow-right-left"] = "rbxassetid://77015754304300",
	["arrow-right-to-line"] = "rbxassetid://78632510329852",
	["arrow-right"] = "rbxassetid://113692007244654",
	["arrow-up-0-1"] = "rbxassetid://105257823943016",
	["arrow-up-1-0"] = "rbxassetid://134175521693798",
	["arrow-up-a-z"] = "rbxassetid://77763416595160",
	["arrow-up-down"] = "rbxassetid://81019887641527",
	["arrow-up-from-dot"] = "rbxassetid://124408496673275",
	["arrow-up-from-line"] = "rbxassetid://95777664626453",
	["arrow-up-left"] = "rbxassetid://123490598231261",
	["arrow-up-narrow-wide"] = "rbxassetid://73006024672636",
	["arrow-up-to-line"] = "rbxassetid://108818207813537",
	["arrow-up-wide-narrow"] = "rbxassetid://87437426951568",
	["arrow-up-z-a"] = "rbxassetid://107546173611884",
	["arrow-up"] = "rbxassetid://89282378235317",
	["arrows-up-from-line"] = "rbxassetid://133710016938621",
	["asterisk"] = "rbxassetid://88552752106723",
	["at-sign"] = "rbxassetid://79059152889146",
	["atom"] = "rbxassetid://73167696981648",
	["audio-lines"] = "rbxassetid://70930641819242",
	["audio-waveform"] = "rbxassetid://86462036665209",
	["award"] = "rbxassetid://132740088158419",
	["axe"] = "rbxassetid://132405197863294",
	["axis-3d"] = "rbxassetid://122438676546804",
	["baby"] = "rbxassetid://93472926933440",
	["backpack"] = "rbxassetid://140420225386018",
	["badge-alert"] = "rbxassetid://101829200081951",
	["badge-cent"] = "rbxassetid://133345018873154",
	["badge-check"] = "rbxassetid://76078495178149",
	["badge-dollar-sign"] = "rbxassetid://127139803581141",
	["badge-euro"] = "rbxassetid://120016477674659",
	["badge-indian-rupee"] = "rbxassetid://75659682309981",
	["badge-info"] = "rbxassetid://131995373201472",
	["badge-japanese-yen"] = "rbxassetid://99081574588615",
	["badge-minus"] = "rbxassetid://140321561183881",
	["badge-percent"] = "rbxassetid://121359224294885",
	["badge-plus"] = "rbxassetid://100325578561866",
	["badge-pound-sterling"] = "rbxassetid://119688217279444",
	["badge-question-mark"] = "rbxassetid://121464963737502",
	["badge-russian-ruble"] = "rbxassetid://108839463659864",
	["badge-swiss-franc"] = "rbxassetid://91447608372740",
	["badge-turkish-lira"] = "rbxassetid://137839965873529",
	["badge-x"] = "rbxassetid://122931434733842",
	["badge"] = "rbxassetid://116620312917084",
	["baggage-claim"] = "rbxassetid://86922213051957",
	["ban"] = "rbxassetid://90767043015246",
	["banana"] = "rbxassetid://140713420056179",
	["bandage"] = "rbxassetid://129660129590770",
	["banknote-arrow-down"] = "rbxassetid://139366449345199",
	["banknote-arrow-up"] = "rbxassetid://133758343082529",
	["banknote-x"] = "rbxassetid://95348701438065",
	["banknote"] = "rbxassetid://104840231536668",
	["barcode"] = "rbxassetid://118473018143689",
	["barrel"] = "rbxassetid://130647115622774",
	["baseline"] = "rbxassetid://124677132511270",
	["bath"] = "rbxassetid://76031400297942",
	["battery-charging"] = "rbxassetid://80139357470047",
	["battery-full"] = "rbxassetid://70906718268972",
	["battery-low"] = "rbxassetid://139659256984314",
	["battery-medium"] = "rbxassetid://105934079398915",
	["battery-plus"] = "rbxassetid://91931341486966",
	["battery-warning"] = "rbxassetid://115230083817257",
	["battery"] = "rbxassetid://70765800346189",
	["beaker"] = "rbxassetid://80902539995520",
	["bean-off"] = "rbxassetid://98164436608714",
	["bean"] = "rbxassetid://89491967076869",
	["bed-double"] = "rbxassetid://73820193212911",
	["bed-single"] = "rbxassetid://113423940880634",
	["bed"] = "rbxassetid://97726529032925",
	["beef"] = "rbxassetid://105850162318915",
	["beer-off"] = "rbxassetid://120333134736361",
	["beer"] = "rbxassetid://116404978807744",
	["bell-dot"] = "rbxassetid://93161277118810",
	["bell-electric"] = "rbxassetid://100277767266983",
	["bell-minus"] = "rbxassetid://126334890449727",
	["bell-off"] = "rbxassetid://78560046118930",
	["bell-plus"] = "rbxassetid://77014333795836",
	["bell-ring"] = "rbxassetid://94612128913941",
	["between-horizontal-end"] = "rbxassetid://81602774794322",
	["between-horizontal-start"] = "rbxassetid://76112384929846",
	["between-vertical-end"] = "rbxassetid://72817612571631",
	["between-vertical-start"] = "rbxassetid://85278312190301",
	["biceps-flexed"] = "rbxassetid://82004462003936",
	["bike"] = "rbxassetid://102930322246035",
	["binary"] = "rbxassetid://91751953950088",
	["binoculars"] = "rbxassetid://101460003267896",
	["biohazard"] = "rbxassetid://95956532900432",
	["bird"] = "rbxassetid://132284145117371",
	["birdhouse"] = "rbxassetid://83999157401433",
	["bitcoin"] = "rbxassetid://95459240442938",
	["blend"] = "rbxassetid://111679612185257",
	["blinds"] = "rbxassetid://71164165283925",
	["blocks"] = "rbxassetid://72212693357737",
	["bluetooth-connected"] = "rbxassetid://96315134002985",
	["bluetooth-off"] = "rbxassetid://80600044218117",
	["bluetooth-searching"] = "rbxassetid://100673019606426",
	["bluetooth"] = "rbxassetid://90506573139443",
	["bold"] = "rbxassetid://116141470019166",
	["bolt"] = "rbxassetid://102881251417484",
	["bomb"] = "rbxassetid://139223800924636",
	["bone"] = "rbxassetid://111242153474115",
	["book-a"] = "rbxassetid://104067275658465",
	["book-alert"] = "rbxassetid://124159928044853",
	["book-audio"] = "rbxassetid://109208148317037",
	["book-check"] = "rbxassetid://115999656081696",
	["book-copy"] = "rbxassetid://108543407492005",
	["book-dashed"] = "rbxassetid://127430784795958",
	["book-down"] = "rbxassetid://101011730128222",
	["book-headphones"] = "rbxassetid://108670200799574",
	["book-heart"] = "rbxassetid://112788845135284",
	["book-image"] = "rbxassetid://80808285757226",
	["book-key"] = "rbxassetid://116024426170705",
	["book-lock"] = "rbxassetid://118765061220571",
	["book-marked"] = "rbxassetid://73211024251780",
	["book-minus"] = "rbxassetid://112724962046282",
	["book-open-check"] = "rbxassetid://130848362492667",
	["book-open-text"] = "rbxassetid://100629528672195",
	["book-open"] = "rbxassetid://129845326810392",
	["book-plus"] = "rbxassetid://140267785051233",
	["book-text"] = "rbxassetid://94011772484232",
	["book-type"] = "rbxassetid://97817304725443",
	["book-up-2"] = "rbxassetid://130161620853665",
	["book-up"] = "rbxassetid://98640174079190",
	["book-user"] = "rbxassetid://128489189240523",
	["book-x"] = "rbxassetid://118754548186537",
	["book"] = "rbxassetid://125383279695672",
	["bookmark-check"] = "rbxassetid://93940443347986",
	["bookmark-minus"] = "rbxassetid://96807096039910",
	["bookmark-plus"] = "rbxassetid://121469724491615",
	["bookmark-x"] = "rbxassetid://112272342584706",
	["bookmark"] = "rbxassetid://121093149326239",
	["boom-box"] = "rbxassetid://99901322535868",
	["bot-message-square"] = "rbxassetid://96145330292478",
	["bot-off"] = "rbxassetid://140417690560013",
	["bot"] = "rbxassetid://80451686744860",
	["bottle-wine"] = "rbxassetid://131675403196921",
	["bow-arrow"] = "rbxassetid://124089655150375",
	["box"] = "rbxassetid://101768155599700",
	["boxes"] = "rbxassetid://136372617578355",
	["braces"] = "rbxassetid://117761094704041",
	["brackets"] = "rbxassetid://74368995728099",
	["brain-circuit"] = "rbxassetid://70547962410202",
	["brain-cog"] = "rbxassetid://132039205501538",
	["brain"] = "rbxassetid://92424107303177",
	["brick-wall-fire"] = "rbxassetid://92980588705520",
	["brick-wall-shield"] = "rbxassetid://75954432775071",
	["brick-wall"] = "rbxassetid://112878522258821",
	["briefcase-business"] = "rbxassetid://129135125207283",
	["briefcase-conveyor-belt"] = "rbxassetid://108665725653714",
	["briefcase-medical"] = "rbxassetid://119917756334087",
	["briefcase"] = "rbxassetid://96754188164225",
	["bring-to-front"] = "rbxassetid://132975903553748",
	["brush-cleaning"] = "rbxassetid://71728977448805",
	["brush"] = "rbxassetid://127035535799640",
	["bubbles"] = "rbxassetid://106183424168227",
	["bug-off"] = "rbxassetid://88020025049245",
	["bug-play"] = "rbxassetid://80107955888092",
	["bug"] = "rbxassetid://83626408925438",
	["building-2"] = "rbxassetid://77873775611951",
	["building"] = "rbxassetid://110616258983082",
	["bus-front"] = "rbxassetid://89863432456045",
	["bus"] = "rbxassetid://133798469717463",
	["cable-car"] = "rbxassetid://128643682205596",
	["cable"] = "rbxassetid://128449944504901",
	["cake-slice"] = "rbxassetid://136769828413242",
	["cake"] = "rbxassetid://103131590503275",
	["calculator"] = "rbxassetid://74915716529646",
	["calendar-1"] = "rbxassetid://98458364171044",
	["calendar-arrow-down"] = "rbxassetid://108415736543437",
	["calendar-arrow-up"] = "rbxassetid://70574654109118",
	["calendar-check-2"] = "rbxassetid://120231170248276",
	["calendar-check"] = "rbxassetid://71551019465748",
	["calendar-clock"] = "rbxassetid://119132152594595",
	["calendar-cog"] = "rbxassetid://122402172360287",
	["calendar-days"] = "rbxassetid://99072017568595",
	["calendar-fold"] = "rbxassetid://117368871270394",
	["calendar-heart"] = "rbxassetid://88839008103676",
	["calendar-minus-2"] = "rbxassetid://98846170279891",
	["calendar-minus"] = "rbxassetid://137354318924383",
	["calendar-off"] = "rbxassetid://109726151749217",
	["calendar-plus-2"] = "rbxassetid://112264562093883",
	["calendar-plus"] = "rbxassetid://125266115249843",
	["calendar-range"] = "rbxassetid://103641849247576",
	["calendar-search"] = "rbxassetid://92010083223634",
	["calendar-sync"] = "rbxassetid://78082218499697",
	["calendar-x-2"] = "rbxassetid://107518051061147",
	["calendar-x"] = "rbxassetid://106703374806500",
	["calendar"] = "rbxassetid://114792700814035",
	["camera-off"] = "rbxassetid://81057636835256",
	["camera"] = "rbxassetid://79950339943067",
	["candy-cane"] = "rbxassetid://71689468772492",
	["candy-off"] = "rbxassetid://110232752314832",
	["candy"] = "rbxassetid://107812129154678",
	["cannabis"] = "rbxassetid://98792006538601",
	["captions-off"] = "rbxassetid://105223545364193",
	["captions"] = "rbxassetid://104960225031445",
	["car-front"] = "rbxassetid://87380942739063",
	["car-taxi-front"] = "rbxassetid://122455403384057",
	["car"] = "rbxassetid://121065933462582",
	["caravan"] = "rbxassetid://120070979471783",
	["card-sim"] = "rbxassetid://134490550095771",
	["carrot"] = "rbxassetid://119118221444304",
	["case-lower"] = "rbxassetid://129303130603241",
	["case-sensitive"] = "rbxassetid://125410273293056",
	["case-upper"] = "rbxassetid://111633433531325",
	["cassette-tape"] = "rbxassetid://137065788934157",
	["cast"] = "rbxassetid://98202245922071",
	["castle"] = "rbxassetid://119275077187784",
	["cat"] = "rbxassetid://124252153404931",
	["cctv"] = "rbxassetid://99979894766624",
	["chart-area"] = "rbxassetid://123446436762366",
	["chart-bar-big"] = "rbxassetid://72336824986044",
	["chart-bar-decreasing"] = "rbxassetid://107217459044963",
	["chart-bar-increasing"] = "rbxassetid://88268905998571",
	["chart-bar-stacked"] = "rbxassetid://98478751113024",
	["chart-bar"] = "rbxassetid://105389816384108",
	["chart-candlestick"] = "rbxassetid://125676898615697",
	["chart-column-big"] = "rbxassetid://98598733210787",
	["chart-column-decreasing"] = "rbxassetid://73586137373563",
	["chart-column-increasing"] = "rbxassetid://120421615068601",
	["chart-column-stacked"] = "rbxassetid://86031449675105",
	["chart-column"] = "rbxassetid://97915995538580",
	["chart-gantt"] = "rbxassetid://88811660555940",
	["chart-line"] = "rbxassetid://101833156055618",
	["chart-network"] = "rbxassetid://104027882693561",
	["chart-no-axes-column-decreasing"] = "rbxassetid://123371717192542",
	["chart-no-axes-column-increasing"] = "rbxassetid://140383830943049",
	["chart-no-axes-column"] = "rbxassetid://94078751170351",
	["chart-no-axes-combined"] = "rbxassetid://121424233161912",
	["chart-no-axes-gantt"] = "rbxassetid://131936541106368",
	["chart-pie"] = "rbxassetid://113412261630136",
	["chart-scatter"] = "rbxassetid://108217585014571",
	["chart-spline"] = "rbxassetid://90307460742494",
	["check-check"] = "rbxassetid://95183312173858",
	["check-line"] = "rbxassetid://115122343485290",
	["chef-hat"] = "rbxassetid://121744015002573",
	["cherry"] = "rbxassetid://139519182403183",
	["chess-bishop"] = "rbxassetid://121701705580238",
	["chess-king"] = "rbxassetid://90885687223462",
	["chess-knight"] = "rbxassetid://96467707042169",
	["chess-pawn"] = "rbxassetid://111318574652751",
	["chess-queen"] = "rbxassetid://98304702099749",
	["chess-rook"] = "rbxassetid://76223925830262",
	["chevron-first"] = "rbxassetid://105243363790238",
	["chevron-last"] = "rbxassetid://89268452603731",
	["chevrons-down-up"] = "rbxassetid://139404716013205",
	["chevrons-down"] = "rbxassetid://100524612205956",
	["chevrons-left-right-ellipsis"] = "rbxassetid://125035817741526",
	["chevrons-left-right"] = "rbxassetid://87910685945204",
	["chevrons-left"] = "rbxassetid://82617201744347",
	["chevrons-right-left"] = "rbxassetid://87149546686569",
	["chevrons-right"] = "rbxassetid://139121276490483",
	["chevrons-up-down"] = "rbxassetid://131833120209646",
	["chevrons-up"] = "rbxassetid://100467452364672",
	["chromium"] = "rbxassetid://128165143739006",
	["church"] = "rbxassetid://113714744350666",
	["cigarette-off"] = "rbxassetid://77797883078452",
	["circle-alert"] = "rbxassetid://83898160590116",
	["circle-arrow-down"] = "rbxassetid://95901860261344",
	["circle-arrow-left"] = "rbxassetid://102148876968988",
	["circle-arrow-out-down-left"] = "rbxassetid://140598097856694",
	["circle-arrow-out-down-right"] = "rbxassetid://119952801379305",
	["circle-arrow-out-up-left"] = "rbxassetid://132858212688303",
	["circle-arrow-out-up-right"] = "rbxassetid://81783743753173",
	["circle-arrow-right"] = "rbxassetid://70786767999559",
	["circle-arrow-up"] = "rbxassetid://84395128546494",
	["circle-check-big"] = "rbxassetid://93202927221730",
	["circle-check"] = "rbxassetid://85262178816537",
	["circle-chevron-down"] = "rbxassetid://137069490345718",
	["circle-chevron-left"] = "rbxassetid://130250009740827",
	["circle-chevron-right"] = "rbxassetid://125943696958495",
	["circle-chevron-up"] = "rbxassetid://111223574026321",
	["circle-dashed"] = "rbxassetid://126799443883746",
	["circle-divide"] = "rbxassetid://106398997754208",
	["circle-dollar-sign"] = "rbxassetid://91106238890387",
	["circle-dot-dashed"] = "rbxassetid://111451232827180",
	["circle-dot"] = "rbxassetid://82947033619201",
	["circle-ellipsis"] = "rbxassetid://91687150884779",
	["circle-equal"] = "rbxassetid://95133963751438",
	["circle-fading-arrow-up"] = "rbxassetid://104648212910336",
	["circle-fading-plus"] = "rbxassetid://91847890443490",
	["circle-gauge"] = "rbxassetid://108157549473765",
	["circle-minus"] = "rbxassetid://133556159576809",
	["circle-off"] = "rbxassetid://97923456918886",
	["circle-parking-off"] = "rbxassetid://128369410981252",
	["circle-parking"] = "rbxassetid://124034962915196",
	["circle-pause"] = "rbxassetid://139337739700879",
	["circle-percent"] = "rbxassetid://133311912860256",
	["circle-play"] = "rbxassetid://120408917249739",
	["circle-plus"] = "rbxassetid://113157136350384",
	["circle-pound-sterling"] = "rbxassetid://105476153083828",
	["circle-power"] = "rbxassetid://140676030155098",
	["circle-question-mark"] = "rbxassetid://97516698664325",
	["circle-slash-2"] = "rbxassetid://136766902186549",
	["circle-slash"] = "rbxassetid://125206439913049",
	["circle-small"] = "rbxassetid://73685402843600",
	["circle-star"] = "rbxassetid://120318414957104",
	["circle-stop"] = "rbxassetid://87400503942659",
	["circle-user-round"] = "rbxassetid://95489465399880",
	["circle-user"] = "rbxassetid://136220511671311",
	["circle-x"] = "rbxassetid://76821953846248",
	["circle"] = "rbxassetid://130359823580534",
	["circuit-board"] = "rbxassetid://107695264369312",
	["citrus"] = "rbxassetid://139018222976433",
	["clapperboard"] = "rbxassetid://132660667070200",
	["clipboard-check"] = "rbxassetid://92649798577170",
	["clipboard-clock"] = "rbxassetid://123957515687745",
	["clipboard-copy"] = "rbxassetid://125851897718493",
	["clipboard-list"] = "rbxassetid://96460215958908",
	["clipboard-minus"] = "rbxassetid://107968008485671",
	["clipboard-paste"] = "rbxassetid://74382068849983",
	["clipboard-pen-line"] = "rbxassetid://77711589791615",
	["clipboard-pen"] = "rbxassetid://75290966822953",
	["clipboard-plus"] = "rbxassetid://134285318675662",
	["clipboard-type"] = "rbxassetid://89949374318028",
	["clipboard-x"] = "rbxassetid://102222456890103",
	["clipboard"] = "rbxassetid://89601995828423",
	["clock-1"] = "rbxassetid://129363225422045",
	["clock-10"] = "rbxassetid://104332695855541",
	["clock-11"] = "rbxassetid://119023205186105",
	["clock-12"] = "rbxassetid://117789618723068",
	["clock-2"] = "rbxassetid://134710777209413",
	["clock-3"] = "rbxassetid://136385631189327",
	["clock-4"] = "rbxassetid://121808839832144",
	["clock-5"] = "rbxassetid://85082019959457",
	["clock-6"] = "rbxassetid://71009733505593",
	["clock-7"] = "rbxassetid://103111188546225",
	["clock-8"] = "rbxassetid://110059272125337",
	["clock-9"] = "rbxassetid://77610027126437",
	["clock-alert"] = "rbxassetid://97157344465162",
	["clock-arrow-down"] = "rbxassetid://92349314416042",
	["clock-arrow-up"] = "rbxassetid://111484286332629",
	["clock-check"] = "rbxassetid://85231630218857",
	["clock-fading"] = "rbxassetid://93205297285245",
	["clock-plus"] = "rbxassetid://93367709263150",
	["closed-caption"] = "rbxassetid://99832644030788",
	["cloud-alert"] = "rbxassetid://91967273658626",
	["cloud-check"] = "rbxassetid://97318598202432",
	["cloud-cog"] = "rbxassetid://96497764065749",
	["cloud-download"] = "rbxassetid://121435581993566",
	["cloud-drizzle"] = "rbxassetid://139525315752605",
	["cloud-fog"] = "rbxassetid://76650233148776",
	["cloud-hail"] = "rbxassetid://72320462748242",
	["cloud-lightning"] = "rbxassetid://133517088924849",
	["cloud-moon-rain"] = "rbxassetid://127667837827018",
	["cloud-moon"] = "rbxassetid://71938114737914",
	["cloud-off"] = "rbxassetid://131907154501444",
	["cloud-rain-wind"] = "rbxassetid://107414583736721",
	["cloud-rain"] = "rbxassetid://105547081967408",
	["cloud-snow"] = "rbxassetid://72307126270226",
	["cloud-sun-rain"] = "rbxassetid://99041604425705",
	["cloud-sun"] = "rbxassetid://86114208148727",
	["cloud-upload"] = "rbxassetid://93307473217005",
	["cloud"] = "rbxassetid://121226497050352",
	["cloudy"] = "rbxassetid://105360479023346",
	["clover"] = "rbxassetid://74925550436750",
	["club"] = "rbxassetid://108490365816628",
	["code-xml"] = "rbxassetid://130150477351734",
	["code"] = "rbxassetid://107380207681249",
	["codepen"] = "rbxassetid://135643965971885",
	["codesandbox"] = "rbxassetid://106911852964823",
	["coffee"] = "rbxassetid://106864403231093",
	["cog"] = "rbxassetid://116544501716299",
	["coins"] = "rbxassetid://116510979641930",
	["columns-2"] = "rbxassetid://113004100221850",
	["columns-3-cog"] = "rbxassetid://121589691981064",
	["columns-3"] = "rbxassetid://115223357399375",
	["columns-4"] = "rbxassetid://130807991968419",
	["combine"] = "rbxassetid://79908476334048",
	["command"] = "rbxassetid://93648221906330",
	["component"] = "rbxassetid://110027788875080",
	["computer"] = "rbxassetid://77480056459407",
	["concierge-bell"] = "rbxassetid://140384259310436",
	["cone"] = "rbxassetid://97759550688437",
	["construction"] = "rbxassetid://106539489968173",
	["contact-round"] = "rbxassetid://71907624112229",
	["contact"] = "rbxassetid://75868297719012",
	["container"] = "rbxassetid://91507237573499",
	["contrast"] = "rbxassetid://112796643981497",
	["cookie"] = "rbxassetid://73159504540002",
	["cooking-pot"] = "rbxassetid://94959783129799",
	["copy-check"] = "rbxassetid://91177247988892",
	["copy-minus"] = "rbxassetid://109524509933035",
	["copy-plus"] = "rbxassetid://113618379616952",
	["copy-slash"] = "rbxassetid://93805787810390",
	["copy-x"] = "rbxassetid://106557557978061",
	["copyleft"] = "rbxassetid://78559055698593",
	["copyright"] = "rbxassetid://129433635747111",
	["corner-down-left"] = "rbxassetid://90473561177832",
	["corner-down-right"] = "rbxassetid://86512767702085",
	["corner-left-down"] = "rbxassetid://139876989150630",
	["corner-left-up"] = "rbxassetid://126228268096099",
	["corner-right-down"] = "rbxassetid://89237035551302",
	["corner-right-up"] = "rbxassetid://112851237026705",
	["corner-up-left"] = "rbxassetid://84669279763024",
	["corner-up-right"] = "rbxassetid://115099889693145",
	["creative-commons"] = "rbxassetid://90408210735312",
	["credit-card"] = "rbxassetid://99163352872346",
	["croissant"] = "rbxassetid://130710485559420",
	["crop"] = "rbxassetid://116344601101413",
	["cross"] = "rbxassetid://101833377863588",
	["cuboid"] = "rbxassetid://75618807946111",
	["cup-soda"] = "rbxassetid://121098640829562",
	["currency"] = "rbxassetid://90551250119972",
	["cylinder"] = "rbxassetid://90569677179169",
	["dam"] = "rbxassetid://76874486231393",
	["database-backup"] = "rbxassetid://103403210984699",
	["database-zap"] = "rbxassetid://131199921258418",
	["database"] = "rbxassetid://126791525623846",
	["decimals-arrow-left"] = "rbxassetid://120198500638749",
	["decimals-arrow-right"] = "rbxassetid://118263047146797",
	["delete"] = "rbxassetid://126279426372342",
	["dessert"] = "rbxassetid://71508133278830",
	["diameter"] = "rbxassetid://97429051503783",
	["diamond-minus"] = "rbxassetid://128989071438290",
	["diamond-percent"] = "rbxassetid://107717860105959",
	["diamond-plus"] = "rbxassetid://134701163723675",
	["diamond"] = "rbxassetid://105846996304890",
	["dice-1"] = "rbxassetid://112650149591038",
	["dice-2"] = "rbxassetid://112278274566793",
	["dice-3"] = "rbxassetid://118526270626312",
	["dice-4"] = "rbxassetid://113365650364004",
	["dice-5"] = "rbxassetid://72768312430593",
	["dice-6"] = "rbxassetid://85376239182543",
	["dices"] = "rbxassetid://81268120302865",
	["diff"] = "rbxassetid://135052708609715",
	["disc-2"] = "rbxassetid://91419420404185",
	["disc-3"] = "rbxassetid://135470554736048",
	["disc-album"] = "rbxassetid://74693460404344",
	["disc"] = "rbxassetid://101908120120777",
	["divide"] = "rbxassetid://136678191878278",
	["dna-off"] = "rbxassetid://89612426361540",
	["dna"] = "rbxassetid://74007982981741",
	["dock"] = "rbxassetid://121997427160252",
	["dog"] = "rbxassetid://71920105558570",
	["dollar-sign"] = "rbxassetid://127320961224019",
	["donut"] = "rbxassetid://72204922742657",
	["door-closed-locked"] = "rbxassetid://74027613267551",
	["door-closed"] = "rbxassetid://136249099949073",
	["door-open"] = "rbxassetid://91306356501736",
	["drafting-compass"] = "rbxassetid://99701976182841",
	["drama"] = "rbxassetid://110297795801577",
	["dribbble"] = "rbxassetid://80231809663849",
	["drill"] = "rbxassetid://108644821412796",
	["drone"] = "rbxassetid://117299095794783",
	["droplet-off"] = "rbxassetid://119365002225172",
	["droplet"] = "rbxassetid://100597455015098",
	["droplets"] = "rbxassetid://140111846025180",
	["drum"] = "rbxassetid://136979060344890",
	["drumstick"] = "rbxassetid://104662462521709",
	["dumbbell"] = "rbxassetid://80277236776212",
	["ear-off"] = "rbxassetid://87421916192807",
	["ear"] = "rbxassetid://121894949934209",
	["earth-lock"] = "rbxassetid://88814147073745",
	["earth"] = "rbxassetid://76231597751076",
	["eclipse"] = "rbxassetid://114829622118222",
	["egg-fried"] = "rbxassetid://90622538210545",
	["egg-off"] = "rbxassetid://92288321309285",
	["egg"] = "rbxassetid://117851493400222",
	["ellipsis-vertical"] = "rbxassetid://117978708573781",
	["ellipsis"] = "rbxassetid://140019550645825",
	["equal-approximately"] = "rbxassetid://105382689698323",
	["equal-not"] = "rbxassetid://76864449458032",
	["equal"] = "rbxassetid://123467780715624",
	["eraser"] = "rbxassetid://133957773112410",
	["ethernet-port"] = "rbxassetid://75391715149314",
	["euro"] = "rbxassetid://72229646524456",
	["ev-charger"] = "rbxassetid://97906158859623",
	["expand"] = "rbxassetid://137492887754537",
	["external-link"] = "rbxassetid://129331830773832",
	["eye-closed"] = "rbxassetid://111063268625789",
	["facebook"] = "rbxassetid://72098528632192",
	["factory"] = "rbxassetid://102170024318039",
	["fan"] = "rbxassetid://78391400440696",
	["fast-forward"] = "rbxassetid://121615540167909",
	["feather"] = "rbxassetid://91872927606406",
	["fence"] = "rbxassetid://123451565578029",
	["ferris-wheel"] = "rbxassetid://79729205796176",
	["figma"] = "rbxassetid://134182122852301",
	["file-archive"] = "rbxassetid://77018106869967",
	["file-axis-3d"] = "rbxassetid://133912328009885",
	["file-badge"] = "rbxassetid://74564895394477",
	["file-box"] = "rbxassetid://119264004071690",
	["file-braces-corner"] = "rbxassetid://77253337986109",
	["file-braces"] = "rbxassetid://95314128621234",
	["file-chart-column-increasing"] = "rbxassetid://134449481172067",
	["file-chart-column"] = "rbxassetid://82048481252560",
	["file-chart-line"] = "rbxassetid://71954360551345",
	["file-chart-pie"] = "rbxassetid://81072193564497",
	["file-check-corner"] = "rbxassetid://76295552859171",
	["file-check"] = "rbxassetid://82604001452455",
	["file-clock"] = "rbxassetid://102325208830990",
	["file-code-corner"] = "rbxassetid://78293841184371",
	["file-code"] = "rbxassetid://130978036895504",
	["file-cog"] = "rbxassetid://101385347151368",
	["file-diff"] = "rbxassetid://96147216772241",
	["file-digit"] = "rbxassetid://89220220354580",
	["file-down"] = "rbxassetid://120650154178290",
	["file-exclamation-point"] = "rbxassetid://102821865889635",
	["file-headphone"] = "rbxassetid://100533735901986",
	["file-heart"] = "rbxassetid://132214916401696",
	["file-image"] = "rbxassetid://123334057511782",
	["file-input"] = "rbxassetid://124728604166044",
	["file-key"] = "rbxassetid://118790255921100",
	["file-lock"] = "rbxassetid://72170228691242",
	["file-minus-corner"] = "rbxassetid://119263271735124",
	["file-minus"] = "rbxassetid://111014798459222",
	["file-music"] = "rbxassetid://134948051536671",
	["file-output"] = "rbxassetid://92146832572911",
	["file-pen-line"] = "rbxassetid://104622936345006",
	["file-pen"] = "rbxassetid://79556179730240",
	["file-play"] = "rbxassetid://89006821567838",
	["file-plus-corner"] = "rbxassetid://76544604043974",
	["file-plus"] = "rbxassetid://78881710800060",
	["file-question-mark"] = "rbxassetid://127617422859576",
	["file-scan"] = "rbxassetid://129480105228213",
	["file-search-corner"] = "rbxassetid://90974165234008",
	["file-search"] = "rbxassetid://97780235974933",
	["file-signal"] = "rbxassetid://122070252538165",
	["file-sliders"] = "rbxassetid://85787771732439",
	["file-spreadsheet"] = "rbxassetid://134501869359270",
	["file-stack"] = "rbxassetid://138929929862605",
	["file-symlink"] = "rbxassetid://91865722036510",
	["file-terminal"] = "rbxassetid://116757454755476",
	["file-text"] = "rbxassetid://90496405707281",
	["file-type-corner"] = "rbxassetid://124902230275209",
	["file-type"] = "rbxassetid://115272552799361",
	["file-up"] = "rbxassetid://131173039312748",
	["file-user"] = "rbxassetid://99552018455009",
	["file-video-camera"] = "rbxassetid://81719056173960",
	["file-volume"] = "rbxassetid://111264764438958",
	["file-x-corner"] = "rbxassetid://87554136773609",
	["file-x"] = "rbxassetid://107333775515154",
	["file"] = "rbxassetid://74748492079329",
	["files"] = "rbxassetid://102806336233202",
	["film"] = "rbxassetid://120978945609706",
	["fire-extinguisher"] = "rbxassetid://111643493006960",
	["fish-off"] = "rbxassetid://89756724887508",
	["fish-symbol"] = "rbxassetid://118475177681618",
	["fish"] = "rbxassetid://124360663785796",
	["flag-off"] = "rbxassetid://112944528856799",
	["flag-triangle-left"] = "rbxassetid://88045221285272",
	["flag-triangle-right"] = "rbxassetid://108292480304566",
	["flag"] = "rbxassetid://78183383236196",
	["flame-kindling"] = "rbxassetid://139728976917928",
	["flashlight-off"] = "rbxassetid://79780362871740",
	["flashlight"] = "rbxassetid://100286985600444",
	["flask-conical-off"] = "rbxassetid://112597970025298",
	["flask-conical"] = "rbxassetid://128406680901165",
	["flask-round"] = "rbxassetid://127508287324940",
	["flip-horizontal-2"] = "rbxassetid://103726993598186",
	["flip-horizontal"] = "rbxassetid://122937530107837",
	["flip-vertical-2"] = "rbxassetid://103836358956328",
	["flip-vertical"] = "rbxassetid://108003917346888",
	["flower-2"] = "rbxassetid://72934574245145",
	["flower"] = "rbxassetid://86129438272762",
	["focus"] = "rbxassetid://87493973153317",
	["fold-horizontal"] = "rbxassetid://92835712442240",
	["fold-vertical"] = "rbxassetid://108873727253656",
	["folder-archive"] = "rbxassetid://97312009460206",
	["folder-check"] = "rbxassetid://128492920904557",
	["folder-clock"] = "rbxassetid://111964836738545",
	["folder-closed"] = "rbxassetid://118286209350843",
	["folder-code"] = "rbxassetid://70624096349370",
	["folder-cog"] = "rbxassetid://85299519462846",
	["folder-dot"] = "rbxassetid://138687772725278",
	["folder-down"] = "rbxassetid://118044108459225",
	["folder-git-2"] = "rbxassetid://101394054141166",
	["folder-git"] = "rbxassetid://121885778095158",
	["folder-heart"] = "rbxassetid://79104747211105",
	["folder-input"] = "rbxassetid://90699920697871",
	["folder-kanban"] = "rbxassetid://78313285104072",
	["folder-key"] = "rbxassetid://85270407596791",
	["folder-lock"] = "rbxassetid://119201572260567",
	["folder-minus"] = "rbxassetid://85648718999010",
	["folder-open-dot"] = "rbxassetid://74741494767354",
	["folder-output"] = "rbxassetid://101532447937612",
	["folder-pen"] = "rbxassetid://112770491173911",
	["folder-plus"] = "rbxassetid://91865663406119",
	["folder-root"] = "rbxassetid://103333751154693",
	["folder-search-2"] = "rbxassetid://71276453442655",
	["folder-search"] = "rbxassetid://110568075123861",
	["folder-symlink"] = "rbxassetid://127485747227189",
	["folder-sync"] = "rbxassetid://91544602659796",
	["folder-tree"] = "rbxassetid://85577554337861",
	["folder-up"] = "rbxassetid://72008269765857",
	["folder-x"] = "rbxassetid://91699618247635",
	["folders"] = "rbxassetid://110351216219061",
	["footprints"] = "rbxassetid://139192589041315",
	["forklift"] = "rbxassetid://72030930983101",
	["forward"] = "rbxassetid://97545944739523",
	["frame"] = "rbxassetid://109080612832751",
	["framer"] = "rbxassetid://108384807262391",
	["frown"] = "rbxassetid://124407301067982",
	["fuel"] = "rbxassetid://106447647274511",
	["fullscreen"] = "rbxassetid://77793665526178",
	["funnel-plus"] = "rbxassetid://100780233821928",
	["funnel-x"] = "rbxassetid://70984385812555",
	["funnel"] = "rbxassetid://108829540827529",
	["gallery-horizontal-end"] = "rbxassetid://74672430161161",
	["gallery-horizontal"] = "rbxassetid://80004001442122",
	["gallery-thumbnails"] = "rbxassetid://136219289862706",
	["gallery-vertical-end"] = "rbxassetid://106461402088317",
	["gallery-vertical"] = "rbxassetid://119299431466725",
	["gamepad-directional"] = "rbxassetid://84342305212226",
	["gamepad"] = "rbxassetid://121607283959010",
	["gauge"] = "rbxassetid://110273524101447",
	["gavel"] = "rbxassetid://78952298198456",
	["gem"] = "rbxassetid://112904952151156",
	["georgian-lari"] = "rbxassetid://98084432591687",
	["ghost"] = "rbxassetid://113822048130017",
	["gift"] = "rbxassetid://109855212076373",
	["git-branch-minus"] = "rbxassetid://97385010649411",
	["git-branch-plus"] = "rbxassetid://125944221134316",
	["git-branch"] = "rbxassetid://90490195516649",
	["git-commit-horizontal"] = "rbxassetid://133646041800147",
	["git-commit-vertical"] = "rbxassetid://122098032990350",
	["git-compare-arrows"] = "rbxassetid://84874426520216",
	["git-compare"] = "rbxassetid://91945124438792",
	["git-fork"] = "rbxassetid://89954992404765",
	["git-graph"] = "rbxassetid://86166832019304",
	["git-merge"] = "rbxassetid://131833355158059",
	["git-pull-request-arrow"] = "rbxassetid://94507974577439",
	["git-pull-request-closed"] = "rbxassetid://78070600389091",
	["git-pull-request-create-arrow"] = "rbxassetid://127422677061091",
	["git-pull-request-create"] = "rbxassetid://105929577383926",
	["git-pull-request-draft"] = "rbxassetid://76173459869943",
	["git-pull-request"] = "rbxassetid://138463010991471",
	["github"] = "rbxassetid://120349554354380",
	["gitlab"] = "rbxassetid://114054627192933",
	["glass-water"] = "rbxassetid://115526102400988",
	["glasses"] = "rbxassetid://87936407455373",
	["globe-lock"] = "rbxassetid://134065526704402",
	["goal"] = "rbxassetid://120517954878160",
	["gpu"] = "rbxassetid://95577823614219",
	["graduation-cap"] = "rbxassetid://93771896340220",
	["grape"] = "rbxassetid://134760640415561",
	["grid-2x2-check"] = "rbxassetid://138468840220821",
	["grid-2x2-plus"] = "rbxassetid://91811610580247",
	["grid-2x2-x"] = "rbxassetid://72407303981388",
	["grid-2x2"] = "rbxassetid://99050491897640",
	["grid-3x2"] = "rbxassetid://95528684210010",
	["grid-3x3"] = "rbxassetid://70419024781206",
	["grip-horizontal"] = "rbxassetid://136255899715930",
	["grip-vertical"] = "rbxassetid://137183678565296",
	["grip"] = "rbxassetid://109058783556768",
	["group"] = "rbxassetid://107643418926671",
	["guitar"] = "rbxassetid://75915531867926",
	["ham"] = "rbxassetid://74465607934635",
	["hamburger"] = "rbxassetid://93086916815495",
	["hammer"] = "rbxassetid://83545120140895",
	["hand-coins"] = "rbxassetid://126990543175462",
	["hand-fist"] = "rbxassetid://83341608917591",
	["hand-grab"] = "rbxassetid://88867162163985",
	["hand-heart"] = "rbxassetid://117507367668412",
	["hand-helping"] = "rbxassetid://89897738419446",
	["hand-metal"] = "rbxassetid://113619498548713",
	["hand-platter"] = "rbxassetid://88594727743168",
	["hand"] = "rbxassetid://130703864968637",
	["handbag"] = "rbxassetid://135675846264061",
	["handshake"] = "rbxassetid://78442115255814",
	["hard-drive-download"] = "rbxassetid://73913801230614",
	["hard-drive-upload"] = "rbxassetid://85762133615118",
	["hard-drive"] = "rbxassetid://88183305858463",
	["hard-hat"] = "rbxassetid://128050846767382",
	["hat-glasses"] = "rbxassetid://101165538224815",
	["haze"] = "rbxassetid://108857561768901",
	["hdmi-port"] = "rbxassetid://103693661037020",
	["heading-1"] = "rbxassetid://118129315662110",
	["heading-2"] = "rbxassetid://110209069670094",
	["heading-3"] = "rbxassetid://90267885237062",
	["heading-4"] = "rbxassetid://129625620307602",
	["heading-5"] = "rbxassetid://120386663181267",
	["heading-6"] = "rbxassetid://90959079775093",
	["heading"] = "rbxassetid://129254312067735",
	["headphone-off"] = "rbxassetid://85038251615641",
	["headphones"] = "rbxassetid://118833729589183",
	["headset"] = "rbxassetid://129269236787694",
	["heart-crack"] = "rbxassetid://110987638564119",
	["heart-handshake"] = "rbxassetid://111483078692002",
	["heart-minus"] = "rbxassetid://96827380163326",
	["heart-off"] = "rbxassetid://89748414415617",
	["heart-plus"] = "rbxassetid://94877796283249",
	["heart-pulse"] = "rbxassetid://129352925579546",
	["heart"] = "rbxassetid://116559368303288",
	["heater"] = "rbxassetid://140478466880916",
	["helicopter"] = "rbxassetid://111557171735930",
	["hexagon"] = "rbxassetid://127592089339199",
	["highlighter"] = "rbxassetid://77411555641113",
	["history"] = "rbxassetid://123980022019922",
	["hop-off"] = "rbxassetid://103386036934034",
	["hop"] = "rbxassetid://82778923997672",
	["hospital"] = "rbxassetid://105868763850707",
	["hotel"] = "rbxassetid://132283390859718",
	["hourglass"] = "rbxassetid://86160434939203",
	["house-heart"] = "rbxassetid://136054771868597",
	["house-plug"] = "rbxassetid://71438263712075",
	["house-plus"] = "rbxassetid://118495165208309",
	["house-wifi"] = "rbxassetid://126495519725698",
	["ice-cream-bowl"] = "rbxassetid://124867218454386",
	["ice-cream-cone"] = "rbxassetid://90751397288639",
	["id-card-lanyard"] = "rbxassetid://90761480469224",
	["id-card"] = "rbxassetid://75354294622640",
	["image-down"] = "rbxassetid://78972295741235",
	["image-minus"] = "rbxassetid://101066016918565",
	["image-off"] = "rbxassetid://81934811700938",
	["image-play"] = "rbxassetid://129501806784210",
	["image-plus"] = "rbxassetid://70391970623917",
	["image-up"] = "rbxassetid://126610009605241",
	["image-upscale"] = "rbxassetid://106963545024679",
	["images"] = "rbxassetid://79350649395557",
	["import"] = "rbxassetid://116545008906029",
	["inbox"] = "rbxassetid://112591360302868",
	["indian-rupee"] = "rbxassetid://113038778381805",
	["infinity"] = "rbxassetid://98083086936965",
	["inspection-panel"] = "rbxassetid://70905313146088",
	["instagram"] = "rbxassetid://119864798614855",
	["italic"] = "rbxassetid://96220378864282",
	["iteration-ccw"] = "rbxassetid://140221832794083",
	["iteration-cw"] = "rbxassetid://95534489554662",
	["japanese-yen"] = "rbxassetid://106362863465813",
	["joystick"] = "rbxassetid://99416790224739",
	["kanban"] = "rbxassetid://125934100055431",
	["kayak"] = "rbxassetid://136107544609389",
	["key-round"] = "rbxassetid://83619031955390",
	["key-square"] = "rbxassetid://94621420033649",
	["keyboard-music"] = "rbxassetid://121058541758636",
	["keyboard-off"] = "rbxassetid://92466375369772",
	["lamp-ceiling"] = "rbxassetid://80032758469141",
	["lamp-desk"] = "rbxassetid://85290686983238",
	["lamp-floor"] = "rbxassetid://104585881375892",
	["lamp-wall-down"] = "rbxassetid://91271394132073",
	["lamp-wall-up"] = "rbxassetid://132141464337445",
	["lamp"] = "rbxassetid://110730830653382",
	["land-plot"] = "rbxassetid://96449039620294",
	["landmark"] = "rbxassetid://76885079756393",
	["languages"] = "rbxassetid://90816903776498",
	["laptop-minimal-check"] = "rbxassetid://114352019833865",
	["laptop-minimal"] = "rbxassetid://136705765566068",
	["laptop"] = "rbxassetid://111387063244975",
	["lasso-select"] = "rbxassetid://105609719912753",
	["lasso"] = "rbxassetid://121072936884007",
	["laugh"] = "rbxassetid://104491311361166",
	["layers-2"] = "rbxassetid://70536710516357",
	["layout-dashboard"] = "rbxassetid://139929981863901",
	["layout-grid"] = "rbxassetid://81344910161871",
	["layout-list"] = "rbxassetid://87462136296578",
	["layout-panel-left"] = "rbxassetid://125092469751491",
	["layout-panel-top"] = "rbxassetid://91943941515944",
	["layout-template"] = "rbxassetid://115564446417985",
	["leaf"] = "rbxassetid://119951075637174",
	["leafy-green"] = "rbxassetid://105146290493154",
	["lectern"] = "rbxassetid://106166425183862",
	["library-big"] = "rbxassetid://106794530191412",
	["library"] = "rbxassetid://114334671982047",
	["life-buoy"] = "rbxassetid://81168450671956",
	["ligature"] = "rbxassetid://111397873269411",
	["lightbulb-off"] = "rbxassetid://83795722296178",
	["lightbulb"] = "rbxassetid://103871245626488",
	["line-squiggle"] = "rbxassetid://109555164424447",
	["link-2-off"] = "rbxassetid://76885956296867",
	["link-2"] = "rbxassetid://86072351557466",
	["linkedin"] = "rbxassetid://132842789255788",
	["list-check"] = "rbxassetid://72374358471156",
	["list-checks"] = "rbxassetid://99809353635593",
	["list-chevrons-down-up"] = "rbxassetid://137409641500711",
	["list-chevrons-up-down"] = "rbxassetid://81825351389084",
	["list-collapse"] = "rbxassetid://124505247702401",
	["list-end"] = "rbxassetid://77650610048119",
	["list-filter-plus"] = "rbxassetid://96385120752336",
	["list-filter"] = "rbxassetid://103321376129527",
	["list-indent-decrease"] = "rbxassetid://137879979228193",
	["list-indent-increase"] = "rbxassetid://79051053161201",
	["list-minus"] = "rbxassetid://138507965142671",
	["list-music"] = "rbxassetid://126380635781840",
	["list-ordered"] = "rbxassetid://83212528113913",
	["list-plus"] = "rbxassetid://112384738137814",
	["list-restart"] = "rbxassetid://91703153577421",
	["list-start"] = "rbxassetid://84828348299727",
	["list-todo"] = "rbxassetid://132980603752108",
	["list-tree"] = "rbxassetid://97685396239010",
	["list-video"] = "rbxassetid://93648525452489",
	["list-x"] = "rbxassetid://113025303988861",
	["loader-circle"] = "rbxassetid://116535712789945",
	["loader-pinwheel"] = "rbxassetid://108513357940900",
	["loader"] = "rbxassetid://78408734580845",
	["locate-fixed"] = "rbxassetid://137367361548433",
	["locate-off"] = "rbxassetid://73729216338137",
	["locate"] = "rbxassetid://84467676590391",
	["lock-keyhole-open"] = "rbxassetid://110863509313073",
	["lock-keyhole"] = "rbxassetid://78672912777756",
	["lock-open"] = "rbxassetid://93597915325122",
	["log-in"] = "rbxassetid://103768533135201",
	["log-out"] = "rbxassetid://84895399304975",
	["logs"] = "rbxassetid://89772091251787",
	["lollipop"] = "rbxassetid://84681611583044",
	["luggage"] = "rbxassetid://76619236486400",
	["magnet"] = "rbxassetid://135162361226972",
	["mail-check"] = "rbxassetid://86921536259917",
	["mail-minus"] = "rbxassetid://81989813236553",
	["mail-open"] = "rbxassetid://122785416858638",
	["mail-plus"] = "rbxassetid://104886401588341",
	["mail-question-mark"] = "rbxassetid://126540170949819",
	["mail-search"] = "rbxassetid://135616173775287",
	["mail-warning"] = "rbxassetid://81495303676089",
	["mail-x"] = "rbxassetid://74607841705644",
	["mail"] = "rbxassetid://103945161245599",
	["mailbox"] = "rbxassetid://82765503320335",
	["mails"] = "rbxassetid://90673453450080",
	["map-minus"] = "rbxassetid://129525760577747",
	["map-pin-check-inside"] = "rbxassetid://107130529843809",
	["map-pin-check"] = "rbxassetid://118110914690154",
	["map-pin-house"] = "rbxassetid://80546885029816",
	["map-pin-minus-inside"] = "rbxassetid://79005529692964",
	["map-pin-minus"] = "rbxassetid://74518762643623",
	["map-pin-off"] = "rbxassetid://82474689391020",
	["map-pin-pen"] = "rbxassetid://113515395277504",
	["map-pin-plus-inside"] = "rbxassetid://134639656514430",
	["map-pin-plus"] = "rbxassetid://91875228967029",
	["map-pin-x-inside"] = "rbxassetid://126235934252379",
	["map-pin-x"] = "rbxassetid://101085273547316",
	["map-pin"] = "rbxassetid://84279202219901",
	["map-pinned"] = "rbxassetid://103963788475034",
	["map-plus"] = "rbxassetid://129388826743495",
	["map"] = "rbxassetid://95107167260947",
	["mars-stroke"] = "rbxassetid://131973193186828",
	["mars"] = "rbxassetid://111287112372511",
	["martini"] = "rbxassetid://82977695401058",
	["maximize"] = "rbxassetid://76045941763188",
	["medal"] = "rbxassetid://79016002264450",
	["megaphone-off"] = "rbxassetid://124280774193935",
	["megaphone"] = "rbxassetid://118759541854879",
	["meh"] = "rbxassetid://132197867028557",
	["memory-stick"] = "rbxassetid://93212591343119",
	["merge"] = "rbxassetid://126201866476775",
	["message-circle-code"] = "rbxassetid://112865244991651",
	["message-circle-dashed"] = "rbxassetid://81525157881897",
	["message-circle-heart"] = "rbxassetid://101990756073677",
	["message-circle-more"] = "rbxassetid://92856823884663",
	["message-circle-off"] = "rbxassetid://134955643890328",
	["message-circle-plus"] = "rbxassetid://106562979649273",
	["message-circle-question-mark"] = "rbxassetid://107700302759934",
	["message-circle-reply"] = "rbxassetid://137071749508334",
	["message-circle-warning"] = "rbxassetid://119020096067894",
	["message-circle-x"] = "rbxassetid://126843387725536",
	["message-circle"] = "rbxassetid://127255077587058",
	["message-square-code"] = "rbxassetid://110968863152123",
	["message-square-dashed"] = "rbxassetid://107653455516238",
	["message-square-diff"] = "rbxassetid://75472190472625",
	["message-square-dot"] = "rbxassetid://127806382463916",
	["message-square-heart"] = "rbxassetid://75612811742074",
	["message-square-lock"] = "rbxassetid://81268215619563",
	["message-square-more"] = "rbxassetid://120139782405970",
	["message-square-off"] = "rbxassetid://99961019005789",
	["message-square-plus"] = "rbxassetid://76934450256199",
	["message-square-quote"] = "rbxassetid://116670768629340",
	["message-square-reply"] = "rbxassetid://130985622754637",
	["message-square-share"] = "rbxassetid://131017005324026",
	["message-square-text"] = "rbxassetid://94899503194205",
	["message-square-warning"] = "rbxassetid://138432903962261",
	["message-square-x"] = "rbxassetid://137285463279462",
	["message-square"] = "rbxassetid://83881670383280",
	["messages-square"] = "rbxassetid://97532166733358",
	["mic-off"] = "rbxassetid://82123034444822",
	["mic-vocal"] = "rbxassetid://99082286164362",
	["mic"] = "rbxassetid://89640799126523",
	["microchip"] = "rbxassetid://73937907669903",
	["microscope"] = "rbxassetid://116875530102782",
	["microwave"] = "rbxassetid://108411735353008",
	["milestone"] = "rbxassetid://101618292325920",
	["milk-off"] = "rbxassetid://72388480962742",
	["milk"] = "rbxassetid://96221903896918",
	["minimize-2"] = "rbxassetid://116269596042539",
	["minimize"] = "rbxassetid://121304296213645",
	["monitor-check"] = "rbxassetid://86651948439229",
	["monitor-cloud"] = "rbxassetid://85931096038318",
	["monitor-cog"] = "rbxassetid://94345128715799",
	["monitor-dot"] = "rbxassetid://130394010063680",
	["monitor-down"] = "rbxassetid://97466933743423",
	["monitor-off"] = "rbxassetid://74395526657953",
	["monitor-pause"] = "rbxassetid://76002184067562",
	["monitor-play"] = "rbxassetid://133018824306217",
	["monitor-smartphone"] = "rbxassetid://84335680433378",
	["monitor-speaker"] = "rbxassetid://81744810060380",
	["monitor-stop"] = "rbxassetid://98708958984757",
	["monitor-up"] = "rbxassetid://96035360858377",
	["monitor-x"] = "rbxassetid://126265210441423",
	["monitor"] = "rbxassetid://72664649203050",
	["moon-star"] = "rbxassetid://82782200506348",
	["moon"] = "rbxassetid://83380517901735",
	["motorbike"] = "rbxassetid://94580787368233",
	["mountain-snow"] = "rbxassetid://105315495740588",
	["mountain"] = "rbxassetid://73269957566415",
	["mouse-off"] = "rbxassetid://75267871697595",
	["mouse-pointer-2-off"] = "rbxassetid://104701076865632",
	["mouse-pointer-2"] = "rbxassetid://117093892862228",
	["mouse-pointer-ban"] = "rbxassetid://106849413057133",
	["mouse-pointer-click"] = "rbxassetid://107150227368485",
	["mouse-pointer"] = "rbxassetid://72322454962935",
	["mouse"] = "rbxassetid://73096068864710",
	["move-3d"] = "rbxassetid://103365982054003",
	["move-diagonal-2"] = "rbxassetid://117298577948096",
	["move-diagonal"] = "rbxassetid://101433481954184",
	["move-down-left"] = "rbxassetid://102819433534567",
	["move-down-right"] = "rbxassetid://101479760041877",
	["move-down"] = "rbxassetid://70510115135583",
	["move-horizontal"] = "rbxassetid://88513523439149",
	["move-left"] = "rbxassetid://137614740247980",
	["move-right"] = "rbxassetid://132455779472989",
	["move-up-left"] = "rbxassetid://139079815540148",
	["move-up-right"] = "rbxassetid://105885140592646",
	["move-up"] = "rbxassetid://84505444262658",
	["move-vertical"] = "rbxassetid://86234730730899",
	["music-2"] = "rbxassetid://134397426600888",
	["music-3"] = "rbxassetid://94466120066498",
	["music-4"] = "rbxassetid://132459323665838",
	["music"] = "rbxassetid://113343203848535",
	["navigation-2-off"] = "rbxassetid://116569611780763",
	["navigation-2"] = "rbxassetid://81889066747907",
	["navigation-off"] = "rbxassetid://87003270290777",
	["navigation"] = "rbxassetid://79308213542922",
	["network"] = "rbxassetid://127410729922644",
	["newspaper"] = "rbxassetid://123479530460544",
	["nfc"] = "rbxassetid://76822396542242",
	["non-binary"] = "rbxassetid://78442360386235",
	["notebook-pen"] = "rbxassetid://140380614761023",
	["notebook-tabs"] = "rbxassetid://127371085570083",
	["notebook-text"] = "rbxassetid://93061585217270",
	["notebook"] = "rbxassetid://136132108664987",
	["notepad-text-dashed"] = "rbxassetid://135793446376219",
	["notepad-text"] = "rbxassetid://93404682958966",
	["nut-off"] = "rbxassetid://78795397311573",
	["nut"] = "rbxassetid://127146410705656",
	["octagon-alert"] = "rbxassetid://140438367956051",
	["octagon-minus"] = "rbxassetid://74720436795421",
	["octagon-pause"] = "rbxassetid://103161463909039",
	["octagon-x"] = "rbxassetid://90498161006311",
	["octagon"] = "rbxassetid://120803515514852",
	["omega"] = "rbxassetid://70414080018786",
	["option"] = "rbxassetid://100776883894054",
	["orbit"] = "rbxassetid://108926136860562",
	["origami"] = "rbxassetid://136020626667101",
	["package-2"] = "rbxassetid://70394974762575",
	["package-check"] = "rbxassetid://102374216055130",
	["package-minus"] = "rbxassetid://114492858789692",
	["package-open"] = "rbxassetid://132890233237818",
	["package-plus"] = "rbxassetid://129261988138366",
	["package-search"] = "rbxassetid://95465120894145",
	["package-x"] = "rbxassetid://70818501607442",
	["paint-bucket"] = "rbxassetid://124275586663284",
	["paint-roller"] = "rbxassetid://115248074358348",
	["paintbrush-vertical"] = "rbxassetid://105151296591292",
	["paintbrush"] = "rbxassetid://125572663700289",
	["panda"] = "rbxassetid://132509022802512",
	["panel-bottom-close"] = "rbxassetid://74287004071159",
	["panel-bottom-dashed"] = "rbxassetid://131084651621603",
	["panel-bottom-open"] = "rbxassetid://107768659586540",
	["panel-bottom"] = "rbxassetid://132127145048511",
	["panel-left-close"] = "rbxassetid://126579818823552",
	["panel-left-dashed"] = "rbxassetid://75536606374585",
	["panel-left-open"] = "rbxassetid://111075816195767",
	["panel-left-right-dashed"] = "rbxassetid://110100707973959",
	["panel-left"] = "rbxassetid://97419752870313",
	["panel-right-close"] = "rbxassetid://139528655524132",
	["panel-right-dashed"] = "rbxassetid://94959793877311",
	["panel-right-open"] = "rbxassetid://118114419142794",
	["panel-right"] = "rbxassetid://116365035443156",
	["panel-top-bottom-dashed"] = "rbxassetid://134737235653344",
	["panel-top-close"] = "rbxassetid://83578325777808",
	["panel-top-dashed"] = "rbxassetid://70522913169237",
	["panel-top-open"] = "rbxassetid://137959875507454",
	["panel-top"] = "rbxassetid://75838479462875",
	["panels-left-bottom"] = "rbxassetid://72996856149149",
	["panels-right-bottom"] = "rbxassetid://90659068960726",
	["panels-top-left"] = "rbxassetid://79858853850600",
	["paperclip"] = "rbxassetid://92088291163453",
	["parentheses"] = "rbxassetid://78950955173096",
	["parking-meter"] = "rbxassetid://84652733960568",
	["party-popper"] = "rbxassetid://111626795712193",
	["pause"] = "rbxassetid://74873705394436",
	["paw-print"] = "rbxassetid://112218825427601",
	["pc-case"] = "rbxassetid://122978648019101",
	["pen-line"] = "rbxassetid://109108135755303",
	["pen-off"] = "rbxassetid://84807123119438",
	["pen-tool"] = "rbxassetid://106145404953445",
	["pen"] = "rbxassetid://72037878096321",
	["pencil-line"] = "rbxassetid://88392917053533",
	["pencil-off"] = "rbxassetid://103330927652832",
	["pencil-ruler"] = "rbxassetid://110120288284597",
	["pencil"] = "rbxassetid://137986121120732",
	["pentagon"] = "rbxassetid://79184802179890",
	["percent"] = "rbxassetid://130155041032013",
	["person-standing"] = "rbxassetid://125020872044147",
	["philippine-peso"] = "rbxassetid://91173798254675",
	["phone-call"] = "rbxassetid://70555587592860",
	["phone-forwarded"] = "rbxassetid://113269614319737",
	["phone-incoming"] = "rbxassetid://82863576359288",
	["phone-missed"] = "rbxassetid://130156165198376",
	["phone-off"] = "rbxassetid://133318623553383",
	["phone-outgoing"] = "rbxassetid://104576478735825",
	["phone"] = "rbxassetid://128804946640049",
	["pi"] = "rbxassetid://74936036243146",
	["piano"] = "rbxassetid://85008880789520",
	["pickaxe"] = "rbxassetid://105888023317688",
	["picture-in-picture-2"] = "rbxassetid://112803319544468",
	["picture-in-picture"] = "rbxassetid://80579597835123",
	["piggy-bank"] = "rbxassetid://79498575790721",
	["pilcrow-left"] = "rbxassetid://103803000849583",
	["pilcrow-right"] = "rbxassetid://104881733911870",
	["pilcrow"] = "rbxassetid://139512780392871",
	["pill-bottle"] = "rbxassetid://118394692404597",
	["pill"] = "rbxassetid://73280534813448",
	["pin-off"] = "rbxassetid://127696372451750",
	["pin"] = "rbxassetid://120978111007514",
	["pipette"] = "rbxassetid://133167932934404",
	["pizza"] = "rbxassetid://126964453193501",
	["plane-landing"] = "rbxassetid://122555692211889",
	["plane-takeoff"] = "rbxassetid://117179478829575",
	["plane"] = "rbxassetid://126985561580989",
	["play"] = "rbxassetid://135609604299893",
	["plug-2"] = "rbxassetid://97912386476366",
	["plug-zap"] = "rbxassetid://74506269884055",
	["plug"] = "rbxassetid://99782373064495",
	["plus"] = "rbxassetid://111774323017047",
	["pocket-knife"] = "rbxassetid://134075428063965",
	["pocket"] = "rbxassetid://136686762542964",
	["podcast"] = "rbxassetid://109577075549215",
	["pointer-off"] = "rbxassetid://95488389312794",
	["pointer"] = "rbxassetid://92615117311099",
	["popcorn"] = "rbxassetid://139446511232750",
	["popsicle"] = "rbxassetid://112696318077073",
	["pound-sterling"] = "rbxassetid://127482649469130",
	["power-off"] = "rbxassetid://118768311012214",
	["presentation"] = "rbxassetid://106134583757890",
	["printer-check"] = "rbxassetid://130273549443689",
	["printer"] = "rbxassetid://76080649734247",
	["projector"] = "rbxassetid://103281856385283",
	["proportions"] = "rbxassetid://130046855997237",
	["puzzle"] = "rbxassetid://136837798892463",
	["pyramid"] = "rbxassetid://107811442374127",
	["qr-code"] = "rbxassetid://105329945723350",
	["quote"] = "rbxassetid://103271711590001",
	["rabbit"] = "rbxassetid://98580518804206",
	["radar"] = "rbxassetid://138528222906635",
	["radiation"] = "rbxassetid://104499586848433",
	["radical"] = "rbxassetid://132758286926047",
	["radio-receiver"] = "rbxassetid://129598303378835",
	["radio-tower"] = "rbxassetid://93958663130054",
	["radio"] = "rbxassetid://85611589536956",
	["radius"] = "rbxassetid://89814505307129",
	["rail-symbol"] = "rbxassetid://134295386306962",
	["rainbow"] = "rbxassetid://132488862841895",
	["rat"] = "rbxassetid://127400975953159",
	["ratio"] = "rbxassetid://126369423897295",
	["receipt-cent"] = "rbxassetid://91557573925201",
	["receipt-euro"] = "rbxassetid://94015722210295",
	["receipt-indian-rupee"] = "rbxassetid://89718170439990",
	["receipt-japanese-yen"] = "rbxassetid://132472560758851",
	["receipt-pound-sterling"] = "rbxassetid://73934967569625",
	["receipt-russian-ruble"] = "rbxassetid://105164576936853",
	["receipt-swiss-franc"] = "rbxassetid://72503668620116",
	["receipt-text"] = "rbxassetid://138483536013737",
	["receipt-turkish-lira"] = "rbxassetid://91950765836342",
	["receipt"] = "rbxassetid://77877895901792",
	["rectangle-circle"] = "rbxassetid://100642423153903",
	["rectangle-ellipsis"] = "rbxassetid://112919953980965",
	["rectangle-goggles"] = "rbxassetid://98605436666727",
	["rectangle-horizontal"] = "rbxassetid://90224199814966",
	["rectangle-vertical"] = "rbxassetid://117277050590967",
	["recycle"] = "rbxassetid://140417023381961",
	["redo-2"] = "rbxassetid://70451039017914",
	["redo-dot"] = "rbxassetid://94252981719732",
	["redo"] = "rbxassetid://116150342119054",
	["refresh-ccw-dot"] = "rbxassetid://106702246753270",
	["refresh-ccw"] = "rbxassetid://117913330389477",
	["refresh-cw-off"] = "rbxassetid://140179498843054",
	["refrigerator"] = "rbxassetid://102614042652753",
	["regex"] = "rbxassetid://100727200791841",
	["remove-formatting"] = "rbxassetid://112833162022628",
	["repeat-1"] = "rbxassetid://130144534857095",
	["repeat-2"] = "rbxassetid://85927537182704",
	["repeat"] = "rbxassetid://121886242955173",
	["replace-all"] = "rbxassetid://127862728198635",
	["replace"] = "rbxassetid://128404082279430",
	["reply-all"] = "rbxassetid://71723137343562",
	["reply"] = "rbxassetid://109788633497028",
	["rewind"] = "rbxassetid://95205297521988",
	["ribbon"] = "rbxassetid://94265331526851",
	["rocket"] = "rbxassetid://87412317685854",
	["rocking-chair"] = "rbxassetid://110420269495360",
	["roller-coaster"] = "rbxassetid://112426178972099",
	["rose"] = "rbxassetid://126336840238769",
	["rotate-3d"] = "rbxassetid://76300551576392",
	["rotate-ccw-key"] = "rbxassetid://74976035240976",
	["rotate-ccw-square"] = "rbxassetid://90515853170424",
	["rotate-cw-square"] = "rbxassetid://77095448159303",
	["rotate-cw"] = "rbxassetid://84183336178654",
	["route-off"] = "rbxassetid://106350402024079",
	["route"] = "rbxassetid://89968303228953",
	["router"] = "rbxassetid://102130331994471",
	["rows-2"] = "rbxassetid://112556185960101",
	["rows-3"] = "rbxassetid://117215586961375",
	["rows-4"] = "rbxassetid://125646021959055",
	["rss"] = "rbxassetid://131789058984793",
	["ruler-dimension-line"] = "rbxassetid://70673861371412",
	["ruler"] = "rbxassetid://81432445547423",
	["russian-ruble"] = "rbxassetid://126357936542156",
	["sailboat"] = "rbxassetid://87110567187540",
	["salad"] = "rbxassetid://128864507821603",
	["sandwich"] = "rbxassetid://104573187458917",
	["satellite-dish"] = "rbxassetid://136742443888305",
	["satellite"] = "rbxassetid://134967053164645",
	["saudi-riyal"] = "rbxassetid://102282769104635",
	["save-all"] = "rbxassetid://116946975799440",
	["save-off"] = "rbxassetid://87085435778560",
	["scale-3d"] = "rbxassetid://72414199620352",
	["scale"] = "rbxassetid://108203682317477",
	["scaling"] = "rbxassetid://122360365318466",
	["scan-barcode"] = "rbxassetid://96889457154761",
	["scan-eye"] = "rbxassetid://99244790601968",
	["scan-face"] = "rbxassetid://109959345069668",
	["scan-heart"] = "rbxassetid://106280819776142",
	["scan-line"] = "rbxassetid://126544908146540",
	["scan-qr-code"] = "rbxassetid://105409149549927",
	["scan-search"] = "rbxassetid://80009010551347",
	["scan-text"] = "rbxassetid://73702396787766",
	["scan"] = "rbxassetid://123104789658180",
	["school"] = "rbxassetid://76351530290068",
	["scissors-line-dashed"] = "rbxassetid://122237447974173",
	["scissors"] = "rbxassetid://118665510911274",
	["screen-share-off"] = "rbxassetid://107677572669805",
	["screen-share"] = "rbxassetid://85137895705653",
	["scroll-text"] = "rbxassetid://97321022666868",
	["scroll"] = "rbxassetid://74072101474951",
	["search-check"] = "rbxassetid://75442076191356",
	["search-code"] = "rbxassetid://117114794592802",
	["search-slash"] = "rbxassetid://96483932261041",
	["search-x"] = "rbxassetid://137319957522951",
	["section"] = "rbxassetid://91732188298948",
	["send-horizontal"] = "rbxassetid://111734392411664",
	["send-to-back"] = "rbxassetid://75340312862253",
	["send"] = "rbxassetid://127751956873796",
	["separator-horizontal"] = "rbxassetid://84864453699927",
	["separator-vertical"] = "rbxassetid://84031801478581",
	["server-cog"] = "rbxassetid://138470287250966",
	["server-crash"] = "rbxassetid://132810618000212",
	["server-off"] = "rbxassetid://114048751507723",
	["shapes"] = "rbxassetid://129989433311409",
	["share-2"] = "rbxassetid://71210767962065",
	["share"] = "rbxassetid://87340985053299",
	["sheet"] = "rbxassetid://134902122480171",
	["shell"] = "rbxassetid://140212943563599",
	["shield-alert"] = "rbxassetid://114995877719925",
	["shield-ban"] = "rbxassetid://108765041044649",
	["shield-ellipsis"] = "rbxassetid://114794739892123",
	["shield-half"] = "rbxassetid://117842634172647",
	["shield-minus"] = "rbxassetid://89965059528921",
	["shield-off"] = "rbxassetid://133426959132690",
	["shield-plus"] = "rbxassetid://100664857995498",
	["shield-question-mark"] = "rbxassetid://135722075265150",
	["shield-user"] = "rbxassetid://124832775645347",
	["shield-x"] = "rbxassetid://73370117343811",
	["ship-wheel"] = "rbxassetid://130797795829448",
	["ship"] = "rbxassetid://83995100553930",
	["shirt"] = "rbxassetid://106579555405966",
	["shopping-bag"] = "rbxassetid://71885477293226",
	["shopping-basket"] = "rbxassetid://138646411956433",
	["shopping-cart"] = "rbxassetid://128420521375441",
	["shovel"] = "rbxassetid://102465000512056",
	["shower-head"] = "rbxassetid://75884944024117",
	["shredder"] = "rbxassetid://122125164414463",
	["shrimp"] = "rbxassetid://102625900815307",
	["shrink"] = "rbxassetid://90953687918880",
	["shrub"] = "rbxassetid://127326280714343",
	["shuffle"] = "rbxassetid://132382786975101",
	["sigma"] = "rbxassetid://126884244870899",
	["signal-high"] = "rbxassetid://130436670012270",
	["signal-low"] = "rbxassetid://73674683500458",
	["signal-medium"] = "rbxassetid://125003021367019",
	["signal-zero"] = "rbxassetid://130045332414754",
	["signal"] = "rbxassetid://78424889355261",
	["signature"] = "rbxassetid://114402748013000",
	["signpost-big"] = "rbxassetid://115780185675001",
	["signpost"] = "rbxassetid://106584743791433",
	["siren"] = "rbxassetid://134210267818039",
	["skip-back"] = "rbxassetid://70466132711334",
	["skip-forward"] = "rbxassetid://124844823753990",
	["skull"] = "rbxassetid://137726256442333",
	["slack"] = "rbxassetid://96089719516736",
	["slash"] = "rbxassetid://117792185664263",
	["slice"] = "rbxassetid://95810504278179",
	["sliders-vertical"] = "rbxassetid://101190569086853",
	["smartphone-charging"] = "rbxassetid://102837532613995",
	["smartphone-nfc"] = "rbxassetid://82326425754446",
	["smartphone"] = "rbxassetid://96623008834511",
	["smile-plus"] = "rbxassetid://131981881472144",
	["smile"] = "rbxassetid://105880397565283",
	["snail"] = "rbxassetid://70904536548363",
	["snowflake"] = "rbxassetid://101235206534566",
	["soap-dispenser-droplet"] = "rbxassetid://77258480479465",
	["sofa"] = "rbxassetid://114427687218324",
	["solar-panel"] = "rbxassetid://132448188047921",
	["soup"] = "rbxassetid://115092551871618",
	["space"] = "rbxassetid://87072088914178",
	["spade"] = "rbxassetid://131444449466462",
	["sparkle"] = "rbxassetid://111044800239623",
	["speaker"] = "rbxassetid://96227183003618",
	["speech"] = "rbxassetid://87013139446349",
	["spell-check-2"] = "rbxassetid://81556731785534",
	["spell-check"] = "rbxassetid://91913483031334",
	["spline-pointer"] = "rbxassetid://84842840956804",
	["spline"] = "rbxassetid://129406685807412",
	["split"] = "rbxassetid://105112438805988",
	["spool"] = "rbxassetid://124541981347743",
	["spotlight"] = "rbxassetid://77571742539344",
	["spray-can"] = "rbxassetid://128372039366326",
	["sprout"] = "rbxassetid://100091687832508",
	["square-activity"] = "rbxassetid://89496630185293",
	["square-arrow-down-left"] = "rbxassetid://108194680296901",
	["square-arrow-down-right"] = "rbxassetid://99403846801050",
	["square-arrow-down"] = "rbxassetid://135962519626588",
	["square-arrow-left"] = "rbxassetid://111671474549238",
	["square-arrow-out-down-left"] = "rbxassetid://125714881756353",
	["square-arrow-out-down-right"] = "rbxassetid://89971003001390",
	["square-arrow-out-up-left"] = "rbxassetid://103759986579087",
	["square-arrow-out-up-right"] = "rbxassetid://91221896066807",
	["square-arrow-right"] = "rbxassetid://113920471701361",
	["square-arrow-up-left"] = "rbxassetid://112424670290693",
	["square-arrow-up-right"] = "rbxassetid://76602291406940",
	["square-arrow-up"] = "rbxassetid://106998604646718",
	["square-asterisk"] = "rbxassetid://89186832353625",
	["square-bottom-dashed-scissors"] = "rbxassetid://79076980104803",
	["square-chart-gantt"] = "rbxassetid://104034017316411",
	["square-check-big"] = "rbxassetid://115320390907184",
	["square-check"] = "rbxassetid://134682053539509",
	["square-chevron-down"] = "rbxassetid://91032307924592",
	["square-chevron-left"] = "rbxassetid://73143404829510",
	["square-chevron-right"] = "rbxassetid://90612077729930",
	["square-chevron-up"] = "rbxassetid://85565910197337",
	["square-code"] = "rbxassetid://81604576616881",
	["square-dashed-bottom-code"] = "rbxassetid://100354801563230",
	["square-dashed-bottom"] = "rbxassetid://101102319625624",
	["square-dashed-kanban"] = "rbxassetid://90388067649847",
	["square-dashed-mouse-pointer"] = "rbxassetid://121016142178467",
	["square-dashed-top-solid"] = "rbxassetid://117157577548540",
	["square-dashed"] = "rbxassetid://136905537847606",
	["square-divide"] = "rbxassetid://99894657101970",
	["square-dot"] = "rbxassetid://116613421354866",
	["square-equal"] = "rbxassetid://110283363706707",
	["square-function"] = "rbxassetid://86075219551088",
	["square-kanban"] = "rbxassetid://114537101260131",
	["square-library"] = "rbxassetid://73810931222081",
	["square-m"] = "rbxassetid://117662700410577",
	["square-menu"] = "rbxassetid://104067089444415",
	["square-minus"] = "rbxassetid://116764432015770",
	["square-mouse-pointer"] = "rbxassetid://76141850603920",
	["square-parking-off"] = "rbxassetid://100857293535141",
	["square-parking"] = "rbxassetid://133116656122387",
	["square-pause"] = "rbxassetid://86608552787615",
	["square-pen"] = "rbxassetid://120239476110475",
	["square-percent"] = "rbxassetid://87111930314567",
	["square-pi"] = "rbxassetid://75383328781618",
	["square-pilcrow"] = "rbxassetid://131854284699367",
	["square-play"] = "rbxassetid://108186325238481",
	["square-plus"] = "rbxassetid://114713264461873",
	["square-power"] = "rbxassetid://129240437805187",
	["square-radical"] = "rbxassetid://132645931868292",
	["square-round-corner"] = "rbxassetid://104592745113567",
	["square-scissors"] = "rbxassetid://110601255612411",
	["square-sigma"] = "rbxassetid://113231244246816",
	["square-slash"] = "rbxassetid://105477013908757",
	["square-split-horizontal"] = "rbxassetid://76095370148660",
	["square-split-vertical"] = "rbxassetid://88589192032058",
	["square-square"] = "rbxassetid://136555087357875",
	["square-stack"] = "rbxassetid://100463396619394",
	["square-star"] = "rbxassetid://94506958703720",
	["square-stop"] = "rbxassetid://80018708472943",
	["square-terminal"] = "rbxassetid://83969264476798",
	["square-user-round"] = "rbxassetid://86484997229302",
	["square-user"] = "rbxassetid://70771214183445",
	["square-x"] = "rbxassetid://125136183850190",
	["square"] = "rbxassetid://86304921356806",
	["squares-exclude"] = "rbxassetid://102345385822324",
	["squares-intersect"] = "rbxassetid://120869602570119",
	["squares-subtract"] = "rbxassetid://131484650948795",
	["squares-unite"] = "rbxassetid://96673080107843",
	["squircle-dashed"] = "rbxassetid://129936702532522",
	["squircle"] = "rbxassetid://82426632573807",
	["squirrel"] = "rbxassetid://112864252085343",
	["stamp"] = "rbxassetid://92370779813368",
	["star-half"] = "rbxassetid://117449275562979",
	["star-off"] = "rbxassetid://75742832732503",
	["step-back"] = "rbxassetid://108672750005121",
	["step-forward"] = "rbxassetid://126131872136145",
	["stethoscope"] = "rbxassetid://122331031702148",
	["sticker"] = "rbxassetid://79938203791608",
	["sticky-note"] = "rbxassetid://111894074643919",
	["store"] = "rbxassetid://90338129673705",
	["stretch-horizontal"] = "rbxassetid://87665042192343",
	["stretch-vertical"] = "rbxassetid://95265463417122",
	["strikethrough"] = "rbxassetid://103417324549613",
	["subscript"] = "rbxassetid://74553514785183",
	["sun-dim"] = "rbxassetid://129141645592715",
	["sun-medium"] = "rbxassetid://130278807964710",
	["sun-moon"] = "rbxassetid://75752898854559",
	["sun-snow"] = "rbxassetid://112791898014579",
	["sun"] = "rbxassetid://110150589884127",
	["sunrise"] = "rbxassetid://134705665494098",
	["sunset"] = "rbxassetid://75904872203588",
	["superscript"] = "rbxassetid://96887696590118",
	["swatch-book"] = "rbxassetid://126786244872453",
	["swiss-franc"] = "rbxassetid://113497920041625",
	["switch-camera"] = "rbxassetid://76841154349737",
	["syringe"] = "rbxassetid://123891270479254",
	["table-2"] = "rbxassetid://95751552281545",
	["table-cells-merge"] = "rbxassetid://95363715175258",
	["table-cells-split"] = "rbxassetid://114799086088649",
	["table-columns-split"] = "rbxassetid://111011625447949",
	["table-of-contents"] = "rbxassetid://135044763275414",
	["table-properties"] = "rbxassetid://125062886015372",
	["table-rows-split"] = "rbxassetid://96443733673997",
	["table"] = "rbxassetid://109109148250737",
	["tablet-smartphone"] = "rbxassetid://133680859813404",
	["tablet"] = "rbxassetid://128403991264386",
	["tablets"] = "rbxassetid://80835787970735",
	["tag"] = "rbxassetid://129104970103940",
	["tags"] = "rbxassetid://107179263080798",
	["tally-1"] = "rbxassetid://115301298241643",
	["tally-2"] = "rbxassetid://110363186864027",
	["tally-3"] = "rbxassetid://97655344572540",
	["tally-4"] = "rbxassetid://102633494371890",
	["tally-5"] = "rbxassetid://88031817475886",
	["tangent"] = "rbxassetid://123263132981724",
	["telescope"] = "rbxassetid://91755049143647",
	["tent-tree"] = "rbxassetid://76698322463977",
	["tent"] = "rbxassetid://109779587826330",
	["test-tube-diagonal"] = "rbxassetid://75662704378840",
	["test-tube"] = "rbxassetid://98801015650164",
	["test-tubes"] = "rbxassetid://92555361447433",
	["text-align-center"] = "rbxassetid://84051028246390",
	["text-align-end"] = "rbxassetid://130041738343555",
	["text-align-justify"] = "rbxassetid://80279880143030",
	["text-align-start"] = "rbxassetid://134489585487649",
	["text-cursor-input"] = "rbxassetid://107551944047171",
	["text-cursor"] = "rbxassetid://115984654447300",
	["text-initial"] = "rbxassetid://129458097472087",
	["text-quote"] = "rbxassetid://139278366448736",
	["text-search"] = "rbxassetid://92345384671606",
	["text-select"] = "rbxassetid://117087320884956",
	["text-wrap"] = "rbxassetid://114804318314018",
	["theater"] = "rbxassetid://108558145549163",
	["thermometer-snowflake"] = "rbxassetid://121876188028425",
	["thermometer-sun"] = "rbxassetid://106693240074310",
	["thermometer"] = "rbxassetid://106546011492311",
	["thumbs-down"] = "rbxassetid://87794009914015",
	["thumbs-up"] = "rbxassetid://111137070767020",
	["ticket-check"] = "rbxassetid://105428777212507",
	["ticket-minus"] = "rbxassetid://78966299769328",
	["ticket-percent"] = "rbxassetid://80834774406405",
	["ticket-plus"] = "rbxassetid://110086734392189",
	["ticket-slash"] = "rbxassetid://89045681172265",
	["ticket-x"] = "rbxassetid://88674114109926",
	["ticket"] = "rbxassetid://126527071492145",
	["tickets-plane"] = "rbxassetid://100367018248695",
	["tickets"] = "rbxassetid://135268612687833",
	["timer-off"] = "rbxassetid://110916370767271",
	["timer-reset"] = "rbxassetid://110052125369932",
	["timer"] = "rbxassetid://85473888890506",
	["toggle-left"] = "rbxassetid://85887872573050",
	["toggle-right"] = "rbxassetid://90411952142550",
	["toilet"] = "rbxassetid://80930782432931",
	["tool-case"] = "rbxassetid://87533537832522",
	["tornado"] = "rbxassetid://88358291515768",
	["torus"] = "rbxassetid://70855707283051",
	["touchpad-off"] = "rbxassetid://78784008075456",
	["touchpad"] = "rbxassetid://74882354908014",
	["tower-control"] = "rbxassetid://95937619060532",
	["toy-brick"] = "rbxassetid://86293483924633",
	["tractor"] = "rbxassetid://103376704722051",
	["traffic-cone"] = "rbxassetid://74110220470369",
	["train-front-tunnel"] = "rbxassetid://105194827005114",
	["train-front"] = "rbxassetid://125237934215370",
	["train-track"] = "rbxassetid://77451032453723",
	["tram-front"] = "rbxassetid://93315182364998",
	["transgender"] = "rbxassetid://135530817673639",
	["trash"] = "rbxassetid://106723740584310",
	["tree-deciduous"] = "rbxassetid://123124389219004",
	["tree-palm"] = "rbxassetid://103846705893963",
	["tree-pine"] = "rbxassetid://124662547202594",
	["trees"] = "rbxassetid://121203841375919",
	["trello"] = "rbxassetid://130987241149527",
	["trending-down"] = "rbxassetid://139309232226438",
	["trending-up-down"] = "rbxassetid://85083293981691",
	["trending-up"] = "rbxassetid://81819858538839",
	["triangle-alert"] = "rbxassetid://125920361880643",
	["triangle-dashed"] = "rbxassetid://124324079103935",
	["triangle-right"] = "rbxassetid://116930791412791",
	["triangle"] = "rbxassetid://126330486745540",
	["trophy"] = "rbxassetid://131545003268773",
	["truck-electric"] = "rbxassetid://111873446387359",
	["truck"] = "rbxassetid://86662707764771",
	["turkish-lira"] = "rbxassetid://114589876174070",
	["turntable"] = "rbxassetid://129870346487856",
	["turtle"] = "rbxassetid://118295081560334",
	["tv-minimal-play"] = "rbxassetid://99201833426972",
	["tv-minimal"] = "rbxassetid://100382201729427",
	["tv"] = "rbxassetid://135687724791776",
	["twitch"] = "rbxassetid://71383308134888",
	["twitter"] = "rbxassetid://88791703276842",
	["type-outline"] = "rbxassetid://80108627791690",
	["type"] = "rbxassetid://133543553793564",
	["umbrella-off"] = "rbxassetid://72395143739955",
	["umbrella"] = "rbxassetid://127502210274589",
	["underline"] = "rbxassetid://123709229216544",
	["undo-2"] = "rbxassetid://113885292059932",
	["undo-dot"] = "rbxassetid://132055277744844",
	["undo"] = "rbxassetid://111258459077271",
	["unfold-horizontal"] = "rbxassetid://117128358526398",
	["unfold-vertical"] = "rbxassetid://116593025265499",
	["ungroup"] = "rbxassetid://106674800451003",
	["university"] = "rbxassetid://84652528263642",
	["unlink-2"] = "rbxassetid://128131898892572",
	["unlink"] = "rbxassetid://139835795227752",
	["unplug"] = "rbxassetid://90171381619874",
	["usb"] = "rbxassetid://117230058949613",
	["user-check"] = "rbxassetid://81775205032725",
	["user-cog"] = "rbxassetid://92795491530865",
	["user-lock"] = "rbxassetid://78892639693821",
	["user-minus"] = "rbxassetid://126976941957511",
	["user-pen"] = "rbxassetid://87445472574836",
	["user-plus"] = "rbxassetid://118514469915884",
	["user-round-check"] = "rbxassetid://118794737621941",
	["user-round-cog"] = "rbxassetid://78239503290053",
	["user-round-minus"] = "rbxassetid://98944176636447",
	["user-round-pen"] = "rbxassetid://108155244324878",
	["user-round-plus"] = "rbxassetid://113301899567470",
	["user-round-search"] = "rbxassetid://71565774381870",
	["user-round-x"] = "rbxassetid://122367980560930",
	["user-round"] = "rbxassetid://136485052187963",
	["user-search"] = "rbxassetid://101335649828115",
	["user-star"] = "rbxassetid://98777846316000",
	["user-x"] = "rbxassetid://139748155894754",
	["users-round"] = "rbxassetid://103005444008339",
	["utensils-crossed"] = "rbxassetid://109520762270383",
	["utensils"] = "rbxassetid://139952569804235",
	["utility-pole"] = "rbxassetid://101965541238242",
	["variable"] = "rbxassetid://104743088438151",
	["vault"] = "rbxassetid://108049164599845",
	["vector-square"] = "rbxassetid://86713728565344",
	["vegan"] = "rbxassetid://119489190688082",
	["venetian-mask"] = "rbxassetid://102636443033920",
	["venus-and-mars"] = "rbxassetid://120227752103771",
	["venus"] = "rbxassetid://82891342220859",
	["vibrate-off"] = "rbxassetid://113446447326246",
	["vibrate"] = "rbxassetid://108330910738733",
	["video-off"] = "rbxassetid://132239189859305",
	["video"] = "rbxassetid://107587444636945",
	["videotape"] = "rbxassetid://114816894323398",
	["view"] = "rbxassetid://118717253976805",
	["voicemail"] = "rbxassetid://134313454010227",
	["volleyball"] = "rbxassetid://83889351124153",
	["volume-1"] = "rbxassetid://98514588731639",
	["volume-2"] = "rbxassetid://89344380902620",
	["volume-off"] = "rbxassetid://103047478058767",
	["volume-x"] = "rbxassetid://139252359189540",
	["volume"] = "rbxassetid://103236289817396",
	["vote"] = "rbxassetid://89409762851246",
	["wallet-cards"] = "rbxassetid://129728715308337",
	["wallet-minimal"] = "rbxassetid://137800448816116",
	["wallet"] = "rbxassetid://132331555762628",
	["wallpaper"] = "rbxassetid://74682121235494",
	["wand-sparkles"] = "rbxassetid://82546429942392",
	["wand"] = "rbxassetid://114580617777835",
	["warehouse"] = "rbxassetid://78388887451080",
	["washing-machine"] = "rbxassetid://104194127573858",
	["watch"] = "rbxassetid://130544621618405",
	["waves-ladder"] = "rbxassetid://101808619355514",
	["waves"] = "rbxassetid://96340135183647",
	["waypoints"] = "rbxassetid://102450133666017",
	["webcam"] = "rbxassetid://104148487911129",
	["webhook-off"] = "rbxassetid://96370548093471",
	["webhook"] = "rbxassetid://112812457747322",
	["weight"] = "rbxassetid://103860559844854",
	["wheat-off"] = "rbxassetid://133294844612307",
	["wheat"] = "rbxassetid://85261952080359",
	["whole-word"] = "rbxassetid://90111083954485",
	["wifi-cog"] = "rbxassetid://110500263326209",
	["wifi-high"] = "rbxassetid://81954601342139",
	["wifi-low"] = "rbxassetid://138217335635913",
	["wifi-off"] = "rbxassetid://74113634330106",
	["wifi-pen"] = "rbxassetid://91290205064712",
	["wifi-sync"] = "rbxassetid://84043971055177",
	["wifi-zero"] = "rbxassetid://124286465246123",
	["wind-arrow-down"] = "rbxassetid://127753987414870",
	["wind"] = "rbxassetid://114551690399915",
	["wine-off"] = "rbxassetid://108294164302317",
	["wine"] = "rbxassetid://115743721332829",
	["workflow"] = "rbxassetid://99186544029189",
	["worm"] = "rbxassetid://115752311548091",
	["wrench"] = "rbxassetid://112148279212860",
	["youtube"] = "rbxassetid://123663668456341",
	["zap-off"] = "rbxassetid://81385483183652",
	["zoom-in"] = "rbxassetid://127956924984803",
	["zoom-out"] = "rbxassetid://108334162607319",
	["balloon"] = "rbxassetid://97489111621526",
	["beef-off"] = "rbxassetid://99869959725200",
	["book-search"] = "rbxassetid://132585409504950",
	["calendars"] = "rbxassetid://130944763042289",
	["cannabis-off"] = "rbxassetid://101938500363812",
	["cctv-off"] = "rbxassetid://75925370187295",
	["cigarette"] = "rbxassetid://137149549886852",
	["circle-pile"] = "rbxassetid://116353155251541",
	["cloud-backup"] = "rbxassetid://111649579696132",
	["cloud-sync"] = "rbxassetid://79393911188593",
	["database-search"] = "rbxassetid://92017137080138",
	["ellipse"] = "rbxassetid://71559658267482",
	["fingerprint-pattern"] = "rbxassetid://80934710831288",
	["fishing-hook"] = "rbxassetid://121038780855899",
	["fishing-rod"] = "rbxassetid://71754848048049",
	["form"] = "rbxassetid://72999643971000",
	["git-merge-conflict"] = "rbxassetid://85677801675703",
	["globe-off"] = "rbxassetid://77775243585824",
	["globe-x"] = "rbxassetid://109268097029296",
	["hd"] = "rbxassetid://71682790698278",
	["image"] = "rbxassetid://112751259236831",
	["layers-plus"] = "rbxassetid://77587765623057",
	["lens-concave"] = "rbxassetid://94819631937027",
	["lens-convex"] = "rbxassetid://74736504195474",
	["line-dot-right-horizontal"] = "rbxassetid://104718593155221",
	["line-style"] = "rbxassetid://90176717785772",
	["map-pin-search"] = "rbxassetid://89065012915078",
	["message-circle-check"] = "rbxassetid://132772297689418",
	["message-square-check"] = "rbxassetid://125789987055668",
	["metronome"] = "rbxassetid://101991829345965",
	["mirror-rectangular"] = "rbxassetid://109046769760336",
	["mirror-round"] = "rbxassetid://121534049429097",
	["mouse-left"] = "rbxassetid://99144293708743",
	["mouse-right"] = "rbxassetid://88331710212594",
	["printer-x"] = "rbxassetid://103002721801548",
	["radio-off"] = "rbxassetid://80359258046586",
	["road"] = "rbxassetid://120251329173530",
	["scooter"] = "rbxassetid://100035452787934",
	["search-alert"] = "rbxassetid://127597984617505",
	["shelving-unit"] = "rbxassetid://80116568514793",
	["shield-cog-corner"] = "rbxassetid://111694066132698",
	["shield-cog"] = "rbxassetid://129235695057857",
	["sport-shoe"] = "rbxassetid://120495992692630",
	["square-arrow-right-enter"] = "rbxassetid://138867831495334",
	["square-arrow-right-exit"] = "rbxassetid://133688575845430",
	["square-centerline-dashed-horizontal"] = "rbxassetid://77780104374341",
	["square-centerline-dashed-vertical"] = "rbxassetid://107878435803525",
	["stone"] = "rbxassetid://135161057497830",
	["toolbox"] = "rbxassetid://85341033903792",
	["towel-rack"] = "rbxassetid://125223915620991",
	["user-key"] = "rbxassetid://105403041782190",
	["user-round-key"] = "rbxassetid://124547549008939",
	["van"] = "rbxassetid://122066377022942",
	["waves-arrow-down"] = "rbxassetid://129215220911792",
	["waves-arrow-up"] = "rbxassetid://102314705716217",
	["weight-tilde"] = "rbxassetid://112081212176951",
	["x-line-top"] = "rbxassetid://140592656289509",
	["zodiac-aquarius"] = "rbxassetid://74560047770362",
	["zodiac-aries"] = "rbxassetid://73255859670234",
	["zodiac-cancer"] = "rbxassetid://131985162532947",
	["zodiac-capricorn"] = "rbxassetid://97859568140652",
	["zodiac-gemini"] = "rbxassetid://80997588122992",
	["zodiac-leo"] = "rbxassetid://75509406718106",
	["zodiac-libra"] = "rbxassetid://113222735060218",
	["zodiac-ophiuchus"] = "rbxassetid://129180108892480",
	["zodiac-pisces"] = "rbxassetid://95845819440327",
	["zodiac-sagittarius"] = "rbxassetid://82651026742181",
	["zodiac-scorpio"] = "rbxassetid://113640924054631",
	["zodiac-taurus"] = "rbxassetid://123053219704400",
	["zodiac-virgo"] = "rbxassetid://99462994613661",
}

local externalLucideCache = nil

local IconSourceURL = ""
local ThemeSourceURL = ""
local remoteThemesLoaded = false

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
		externalLucideCache = false
		pcall(function()
			if IconSourceURL ~= "" and type(game.HttpGet) == "function" and type(loadstring) == "function" then
				local raw = game and game:HttpGet(IconSourceURL)
				local tbl = loadstring(raw)()
				if type(tbl) == "table" then
					externalLucideCache = tbl
				end
			end
		end)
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
	Snap = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Fast = TweenInfo.new(0.12, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
	Smooth = TweenInfo.new(0.16, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
	Glide = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	DragFollow = TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Pop = TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	Spring = TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	Ripple = TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}

local UILibrary = {}
UILibrary.__index = UILibrary
UILibrary.ThemePresets = ThemePresets

function UILibrary.RegisterIcons(tbl)
	if type(tbl) ~= "table" then
		return 0
	end
	local added = 0
	for name, asset in pairs(tbl) do
		if type(name) == "string" and type(asset) == "string" and LucideIcons[name] == nil then
			LucideIcons[name] = asset
			added = added + 1
		end
	end
	return added
end

function UILibrary.RegisterThemes(tbl)
	if type(tbl) ~= "table" then
		return 0
	end
	local added = 0
	for name, preset in pairs(tbl) do
		if type(name) == "string" and type(preset) == "table" and ThemePresets[name] == nil then
			BoostPreset(preset)
			ThemePresets[name] = preset
			added = added + 1
		end
	end
	remoteThemesLoaded = true
	return added
end

function UILibrary.SetIconURL(url)
	if type(url) == "string" and url ~= "" then
		IconSourceURL = url
		externalLucideCache = nil
	end
end

function UILibrary.SetThemesURL(url)
	if type(url) == "string" and url ~= "" then
		ThemeSourceURL = url
		remoteThemesLoaded = false
	end
end

task.spawn(function()
	pcall(function()
		if IconSourceURL ~= "" and externalLucideCache == nil and type(game.HttpGet) == "function" and type(loadstring) == "function" then
			local tbl = loadstring(game:HttpGet(IconSourceURL))()
			if type(tbl) == "table" then
				UILibrary.RegisterIcons(tbl)
				externalLucideCache = tbl
			end
		end
	end)
	pcall(function()
		if ThemeSourceURL ~= "" and not remoteThemesLoaded and type(game.HttpGet) == "function" and type(loadstring) == "function" then
			local tbl = loadstring(game:HttpGet(ThemeSourceURL))()
			if type(tbl) == "table" then
				UILibrary.RegisterThemes(tbl)
			end
		end
	end)
end)

local FontFaces = nil
pcall(function()
	local baseCodeFont = Font.fromEnum(Enum.Font.Code)
	FontFaces = {
		[Enum.Font.Gotham] = baseCodeFont,
		[Enum.Font.GothamMedium] = Font.new(baseCodeFont.Family, Enum.FontWeight.Medium),
		[Enum.Font.GothamBold] = Font.new(baseCodeFont.Family, Enum.FontWeight.Bold),
	}
end)

local GradientRegistry = {}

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
	if (className == "Frame" or className == "ScrollingFrame") and props and props.BackgroundColor3 ~= nil and (props.BackgroundTransparency == nil or props.BackgroundTransparency <= 0.5) and not (props.Size and props.Size.Y.Scale == 0 and props.Size.Y.Offset <= 8) then
		pcall(function()
			local shade = Instance.new("UIGradient")
			shade.Rotation = 90
			shade.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.52, 0.5, 0.6))
			shade:SetAttribute("ShadeGrad", true)
			shade.Parent = inst
		end)
	end
	if className == "UIGradient" and props and props.Color ~= nil and props.Transparency == nil then
		pcall(function()
			inst:SetAttribute("Customizable", true)
		end)
		pcall(function()
			local par = inst.Parent
			if par then
				for _, sib in ipairs(par:GetChildren()) do
					if sib:IsA("UIGradient") and sib ~= inst and sib:GetAttribute("ShadeGrad") then
						sib:Destroy()
					end
				end
			end
		end)
		table.insert(GradientRegistry, inst)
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
	if title == "Project Monterey" then
		return string.format(
			'<font color="%s">Project</font> <font color="%s">Monterey</font>',
			StaticColors.NullsRedHex,
			StaticColors.HubWhiteHex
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

local EmbeddedLogoB64 = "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"

local LocalLogoCandidates = { "ProjectMonterey/logo.png", "ProjectMonterey/logo.jpg", "ProjectMonterey/logo.jpeg", "NullsHub/logo.png", "NullsHub/logo.jpg", "NullsHub/logo.jpeg" }

local function DecodeBase64(data)
	local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local index = {}
	for i = 1, 64 do
		index[alphabet:sub(i, i)] = i - 1
	end
	local out = {}
	local buffer, bits = 0, 0
	for i = 1, #data do
		local ch = data:sub(i, i)
		if ch == "=" then
			break
		end
		local v = index[ch]
		if v then
			buffer = buffer * 64 + v
			bits = bits + 6
			if bits >= 8 then
				bits = bits - 8
				local byte = math.floor(buffer / (2 ^ bits))
				buffer = buffer % (2 ^ bits)
				out[#out + 1] = string.char(byte)
			end
		end
	end
	return table.concat(out)
end

local function EnsureLocalLogo()
	local env = GetExecEnv()
	local isfileFn = env.isfile
	local writefileFn = env.writefile
	if type(isfileFn) ~= "function" or type(writefileFn) ~= "function" then
		return
	end
	local okExists, exists = pcall(isfileFn, LocalLogoCandidates[1])
	if okExists and exists then
		return
	end
	pcall(function()
		writefileFn(LocalLogoCandidates[1], DecodeBase64(EmbeddedLogoB64))
	end)
end

task.spawn(EnsureLocalLogo)

local SessionLogo = nil

local function ResolveLogoImage(customLogo)
	if SessionLogo then
		return SessionLogo
	end
	local chosen = nil
	if type(customLogo) == "string" and customLogo ~= "" then
		chosen = customLogo
	else
		local env = GetExecEnv()
		local isfileFn = env.isfile
		local getCustomAssetFn = env.getcustomasset or env.getsynasset
		if type(isfileFn) == "function" and type(getCustomAssetFn) == "function" then
			for _, candidate in ipairs(LocalLogoCandidates) do
				local okExists, exists = pcall(isfileFn, candidate)
				if okExists and exists then
					local okAsset, assetUrl = pcall(getCustomAssetFn, candidate)
					if okAsset and type(assetUrl) == "string" and assetUrl ~= "" then
						chosen = assetUrl
						break
					end
				end
			end
		end
		if not chosen then
			chosen = Assets.Logo
		end
	end
	SessionLogo = chosen
	return chosen
end

local function AttachLogoVisual(parent, logoImage, fallbackText, cornerRadius, insetPx, fontSize, zIndex, richRed)
	local z = zIndex or 2
	local fallback = Create("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		RichText = richRed == true,
		Text = richRed and string.format('<font color="%s">%s</font>', StaticColors.NullsRedHex, fallbackText or "N") or (fallbackText or "N"),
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
	SyncLoaded()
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
		{ x = 0.12, y = 0.08, w = 520, h = 420, alpha = 0.62, speed = 0.7, phase = 0, primary = true },
		{ x = 0.88, y = 0.92, w = 480, h = 380, alpha = 0.68, speed = 0.55, phase = 2.1, primary = false },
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
	onThemeUpdate(function()
		local tri = MakeTricolorSequence(activeTheme.Accent, activeTheme.AccentSecondary)
		windowBgGradient.Color = MakeTricolorSequence(activeTheme.WindowGradA, activeTheme.WindowGradB)
		mainStrokeGrad.Color = tri
		for _, rEntry in ipairs(rayEntries) do
			if rEntry.IsGlow and rEntry.Obj and rEntry.Obj.Parent then
				rEntry.Obj.ImageColor3 = rEntry.Primary and activeTheme.Accent or activeTheme.AccentSecondary
			end
		end
	end)
end

local function NormalizeOpts(opts)
	if type(opts) ~= "table" then
		return {}
	end
	local o = {}
	for k, v in pairs(opts) do
		o[k] = v
	end
	if o.Title == nil and o.Name ~= nil then
		o.Title = o.Name
	end
	if o.Default == nil and o.Enabled ~= nil then
		o.Default = o.Enabled
	end
	if o.Items == nil and o.List ~= nil then
		o.Items = o.List
	end
	if o.Decimals == nil and o.Decimal ~= nil then
		o.Decimals = o.Decimal
	end
	if o.Suffix == nil and o.SuffixEnding ~= nil then
		o.Suffix = o.SuffixEnding
	end
	if o.Description == nil and o.ShortDescription ~= nil then
		o.Description = o.ShortDescription
	end
	return o
end

local function ArgShift(a, b)
	if type(a) == "table" and (type(a.Set) == "function" or type(a.SetVisible) == "function" or type(a.Get) == "function") then
		return b
	end
	return a
end

function UILibrary.CreateWindow(config)
	local cfg = type(config) == "string" and { Title = config } or (config or {})
	local windowTitle = cfg.Title or "Project Monterey"
	local windowSubtitle = cfg.Subtitle
	local logoText = cfg.LogoText or "M"
	local toggleKey = cfg.ToggleKey or Enum.KeyCode.RightShift
	local initialThemeName = cfg.Theme and ThemePresets[cfg.Theme] and cfg.Theme or "Fusion Violet"
	local baseGlassAlpha = math.clamp(cfg.Transparency or 0.12, 0.05, 0.78)
	local baseCornerRadius = math.clamp(cfg.CornerRadius or 12, 4, 22)
	local userUIScale = math.clamp(cfg.UIScale or 1, 0.7, 1.35)
	local initialSize = cfg.Size or Vector2.new(780, 520)
	local showHeaderStats = (cfg.ShowStatsInHeader == true)
	local showWatermark = (cfg.ShowWatermark ~= false)

	local ActiveTheme = table.clone(ThemePresets[initialThemeName])

	local RootFolderName = "ProjectMonterey"
	local ConfigFolderPath = "ProjectMonterey/Configs"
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
	if type(stateStore) == "table" and stateStore.__NH_ACTIVE_GUI then
		pcall(function()
			if typeof(stateStore.__NH_ACTIVE_GUI) == "Instance" then
				stateStore.__NH_ACTIVE_GUI:Destroy()
			end
		end)
		stateStore.__NH_ACTIVE_GUI = nil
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

	if not canNestFolders then
		local okCore, coreGui = pcall(function()
			return game:GetService("CoreGui")
		end)
		if okCore and coreGui then
			local okTest = pcall(function()
				local probe = Instance.new("Folder")
				probe.Parent = coreGui
				probe:Destroy()
			end)
			if okTest then
				canNestFolders = true
				local deepAnchor = coreGui
				local robloxGui = coreGui:FindFirstChild("RobloxGui")
				if robloxGui then
					deepAnchor = robloxGui
					local modules = robloxGui:FindFirstChild("Modules")
					if modules then
						deepAnchor = modules
						local common = modules:FindFirstChild("Common") or modules:FindFirstChild("Settings")
						if common then
							deepAnchor = common
						end
					end
				end
				baseHost = deepAnchor
			end
		end
	end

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
		stateStore.__NH_ACTIVE_GUI = rootMount or ScreenGui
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
	local modeName = (type(cfg.Mode) == "string" and cfg.Mode ~= "") and cfg.Mode or gameName
	local featureCount = 0
	local executorName = "Unknown"
	local executorVersion = ""
	do
		local probes = {
			function() return identifyexecutor() end,
			function() return getexecutorname() end,
			function()
				local fn = rawget(_G, "identifyexecutor")
				if type(fn) == "function" then return fn() end
				return nil
			end,
			function()
				local fn = rawget(_G, "getexecutorname")
				if type(fn) == "function" then return fn() end
				return nil
			end,
		}
		for _, probe in ipairs(probes) do
			local ok, name, ver = pcall(probe)
			if ok and type(name) == "string" and name ~= "" then
				executorName = name
				if type(ver) == "string" or type(ver) == "number" then
					executorVersion = tostring(ver)
				end
				break
			end
		end
	end
	local ExecutorProbe = { groups = {}, present = {} }
	do
		ExecutorProbe.present = {
			request = request, http_request = http_request, queue_on_teleport = queue_on_teleport,
			getgenv = getgenv, getrenv = getrenv, hookfunction = hookfunction, hookmetamethod = hookmetamethod,
			getrawmetatable = getrawmetatable, setreadonly = setreadonly, fireclickdetector = fireclickdetector,
			firetouchinterest = firetouchinterest, getconnections = getconnections, getgc = getgc,
			readfile = readfile, writefile = writefile, appendfile = appendfile, makefolder = makefolder,
			isfile = isfile, isfolder = isfolder, listfiles = listfiles, delfile = delfile,
			loadstring = loadstring, setfpscap = setfpscap, getfpscap = getfpscap,
			gethiddenproperty = gethiddenproperty, sethiddenproperty = sethiddenproperty,
			checkcaller = checkcaller, clonefunction = clonefunction, replaceclosure = replaceclosure,
			rconsoleprint = rconsoleprint, Drawing = Drawing, crypt = crypt,
		}
		ExecutorProbe.groups = {
			{ Name = "Networking", Items = { "request", "http_request" } },
			{ Name = "Teleport Queue", Items = { "queue_on_teleport" } },
			{ Name = "Memory & Hooks", Items = { "getgenv", "hookfunction", "hookmetamethod", "getrawmetatable", "setreadonly" } },
			{ Name = "Filesystem", Items = { "readfile", "writefile", "makefolder", "isfile", "listfiles" } },
			{ Name = "Console & Drawing", Items = { "rconsoleprint", "Drawing", "crypt" } },
			{ Name = "Introspection", Items = { "getconnections", "getgc", "setfpscap", "gethiddenproperty", "checkcaller" } },
		}
	end
	local probeTotal, probeSupported = 0, 0
	do
		local seen = {}
		for _, g in ipairs(ExecutorProbe.groups) do
			for _, k in ipairs(g.Items) do
				if not seen[k] then
					seen[k] = true
					probeTotal += 1
					if ExecutorProbe.present[k] ~= nil then
						probeSupported += 1
					end
				end
			end
		end
	end
	local footerCompatMsg = probeSupported .. "/" .. probeTotal .. " API functions supported"
	local footerDotColor = (probeSupported / math.max(1, probeTotal)) >= 0.6 and StaticColors.OnlineGreen or Color3.fromRGB(232, 133, 42)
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
					modeName = (type(cfg.Mode) == "string" and cfg.Mode ~= "") and cfg.Mode or gameName
					if not windowSubtitle and telemetry.brandSubtitleLabel then
						telemetry.brandSubtitleLabel.Text = gameName
					end
					if telemetry.footerGameLabel then
						telemetry.footerGameLabel.Text = gameName
					end
					if telemetry.gamePillLabel then
						telemetry.gamePillLabel.Text = gameName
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
		for gKey, gEntry in pairs(smoothGlides) do
			local obj = gEntry.Obj
			if obj and obj.Parent then
				local gAlpha = math.clamp(1 - math.exp(-dt * (gEntry.Rate or 24)), 0.14, 1)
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
				Tween(Dot, Easing.Smooth, {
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
			Tween(CircleScale, Easing.Smooth, { Scale = 1.10 })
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
		ClipsDescendants = true,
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
	local ApplyWindowLayout
	local sidebarCollapsed = false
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

	local trafficBtns = {}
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
		table.insert(trafficBtns, btn)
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
			Tween(btnScale, Easing.Smooth, { Scale = 1.08 })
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
			Tween(btnScale, Easing.Smooth, { Scale = 1 })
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
		Tween(GearIcon.Scale, Easing.Smooth, { Scale = 1.18 })
		Tween(GearIcon.Root, Easing.Smooth, { Rotation = 45 })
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
	local TopBarUnderline = Create("Frame", {
		Position = UDim2.new(0, 0, 1, -1),
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = ActiveTheme.Accent,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		Parent = TopBar,
	}, {
		Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.15, 0),
				NumberSequenceKeypoint.new(0.85, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	})
	OnThemeUpdate(function()
		TopBarUnderline.BackgroundColor3 = ActiveTheme.Accent
	end)

	local TopBarLeft = Create("Frame", {
		Position = UDim2.fromOffset(16, 0),
		Size = UDim2.new(1, showHeaderStats and -348 or -198, 1, 0),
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
		local gamePill = Create("Frame", {
			LayoutOrder = 2,
			Size = UDim2.fromOffset(0, 27),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = ActiveTheme.ElementBg,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
			Parent = TopBarLeft,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 10) }),
			Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Create("UIStroke", { Color = ActiveTheme.Border, Thickness = 1, Transparency = 0.5 }),
		})
		if gameIconUrl ~= "" then
			Create("ImageLabel", {
				LayoutOrder = 1,
				Size = UDim2.fromOffset(16, 16),
				BackgroundTransparency = 1,
				Image = gameIconUrl,
				ScaleType = Enum.ScaleType.Crop,
				Parent = gamePill,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
			})
		end
		telemetry.gamePillLabel = Create("TextLabel", {
			LayoutOrder = 2,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Text = gameName,
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextColor3 = StaticColors.TextPrimary,
			Parent = gamePill,
		})
		telemetry.gamePillConstraint = Create("UISizeConstraint", {
			MaxSize = Vector2.new(190, 27),
			Parent = telemetry.gamePillLabel,
		})
		OnThemeUpdate(function()
			gamePill.BackgroundColor3 = ActiveTheme.ElementBg
		end)
	end

	do
		local keyPill = Create("Frame", {
			LayoutOrder = 3,
			Size = UDim2.fromOffset(0, 27),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(232, 133, 42),
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			Parent = TopBarLeft,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
			Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 10) }),
			Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Create("UIStroke", { Color = Color3.fromRGB(255, 176, 102), Thickness = 1, Transparency = 0.35 }),
		})
		Create("ImageLabel", {
			LayoutOrder = 1,
			Size = UDim2.fromOffset(14, 14),
			BackgroundTransparency = 1,
			Image = ResolveIconAsset("key-round") or "",
			Parent = keyPill,
		})
		Create("TextLabel", {
			LayoutOrder = 2,
			Size = UDim2.new(0, 0, 1, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Text = "Key system",
			Font = Enum.Font.GothamMedium,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = StaticColors.TextPrimary,
			Parent = keyPill,
		})
	end

	do
		local discordColor = Color3.fromRGB(88, 101, 242)
		local DiscordBtn = Create("TextButton", {
			LayoutOrder = 4,
			Size = UDim2.fromOffset(98, 27),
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
			Size = UDim2.new(0, 46, 1, 0),
			BackgroundTransparency = 1,
			Text = "Discord",
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = Color3.fromRGB(238, 241, 255),
			Parent = DiscordBtn,
		})
		telemetry.discordBtn = DiscordBtn
		DiscordBtn.InputBegan:Connect(function(input)
			if IsPointerDown(input) then
				ClaimPointer(input)
			end
		end)
		DiscordBtn.MouseEnter:Connect(function()
			Tween(DiscordBtn, Easing.Fast, { BackgroundTransparency = 0.56 })
			Tween(DiscordStroke, Easing.Fast, { Transparency = 0.15 })
			Tween(DiscordScale, Easing.Smooth, { Scale = 1.04 })
		end)
		DiscordBtn.MouseLeave:Connect(function()
			Tween(DiscordBtn, Easing.Fast, { BackgroundTransparency = 0.72 })
			Tween(DiscordStroke, Easing.Fast, { Transparency = 0.42 })
			Tween(DiscordScale, Easing.Fast, { Scale = 1 })
		end)
		DiscordBtn.Activated:Connect(function()
			DiscordScale.Scale = 0.93
			Tween(DiscordScale, Easing.Smooth, { Scale = 1 })
			CopyToClipboard("https://discord.gg/EjgsNR2jeb")
			DiscordLbl.Text = "Copied!"
			Tween(DiscordStroke, Easing.Fast, { Color = StaticColors.OnlineGreen, Transparency = 0.1 })
			task.delay(1.3, function()
				if DiscordLbl.Parent then
					DiscordLbl.Text = "Discord"
					Tween(DiscordStroke, Easing.Fast, { Color = Color3.fromRGB(132, 144, 255), Transparency = 0.42 })
				end
			end)
			Window:Notify({
				Title = "Discord Copied",
				Text = "https://discord.gg/EjgsNR2jeb",
				Duration = 3,
			})
		end)
	end

	local SearchBox = Create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = showHeaderStats and UDim2.new(1, -198, 0.5, 0) or UDim2.new(1, -48, 0.5, 0),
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
			Tween(SearchBox, Easing.Smooth, { Size = UDim2.fromOffset(156, 26) })
			Tween(SearchStroke, Easing.Fast, { Color = ActiveTheme.Accent, Transparency = 0.12 })
			SearchIcon.SetColor(ActiveTheme.Accent, true)
			Tween(SearchIcon.Scale, Easing.Smooth, { Scale = 1.15 })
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
				Tween(SearchIcon.Scale, Easing.Smooth, { Scale = 1.15 })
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
		Position = UDim2.new(1, -180, 0.5, 0),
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

	local CollapseBtn = Create("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(28, 26),
		BackgroundColor3 = ActiveTheme.ElementBg,
		BackgroundTransparency = 0.35,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Parent = TopBar,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
	})
	local CollapseStroke = Create("UIStroke", {
		Color = ActiveTheme.Border,
		Thickness = 1,
		Transparency = 0.4,
		Parent = CollapseBtn,
	})
	local CollapseIconShrink = CreateVectorIcon(CollapseBtn, "shrink", StaticColors.TextSecondary)
	local CollapseIconExpand = CreateVectorIcon(CollapseBtn, "expand", StaticColors.TextSecondary)
	CollapseIconShrink.Root.Position = UDim2.new(0.5, 0, 0.5, 0)
	CollapseIconExpand.Root.Position = UDim2.new(0.5, 0, 0.5, 0)
	CollapseIconExpand.Root.Visible = false
	OnThemeUpdate(function()
		Tween(CollapseBtn, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg })
		Tween(CollapseStroke, Easing.Fast, { Color = ActiveTheme.Border })
	end)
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
		Size = UDim2.new(1, 0, 1, -73),
		Position = UDim2.fromOffset(0, 47),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = ContentArea,
	})

	local FooterBar = Create("Frame", {
		Position = UDim2.new(0, 0, 1, -26),
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundColor3 = ActiveTheme.CardBg,
		BackgroundTransparency = 0.42,
		BorderSizePixel = 0,
		Parent = ContentArea,
	}, {
		Create("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }),
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	local FooterDot = Create("Frame", {
		LayoutOrder = 1,
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = footerDotColor,
		BorderSizePixel = 0,
		Parent = FooterBar,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
	})
	local FooterExecLbl = Create("TextLabel", {
		LayoutOrder = 2,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = executorName,
		Font = Enum.Font.GothamMedium,
		TextSize = 10,
		TextColor3 = StaticColors.TextPrimary,
		Parent = FooterBar,
	})
	local FooterMsgLbl = Create("TextLabel", {
		LayoutOrder = 3,
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = footerCompatMsg,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextColor3 = StaticColors.TextSecondary,
		Parent = FooterBar,
	})
	OnThemeUpdate(function()
		FooterBar.BackgroundColor3 = ActiveTheme.CardBg
	end)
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
			local okFn, fnErr = pcall(fn, telemetryPayload)
			if not okFn then
				warn("[Project Monterey] telemetry listener error: " .. tostring(fnErr))
			end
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
			task.wait(0.5)
			if not alive then
				break
			end

			local okTick, tickErr = pcall(function()
				local now = os.clock()
				local dt = math.max(0.03, now - telemetry.lastSampleTime)
				local instFps = math.max(1, math.round(telemetry.frameCount / dt))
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
				if #fHist == 0 then
					for s = 1, 12 do
						fHist[s] = currentFPS
					end
				else
					table.move(fHist, 2, 12, 1)
					fHist[12] = currentFPS
				end
				local pHist = telemetry.pingHistory
				if #pHist == 0 then
					for s = 1, 12 do
						pHist[s] = currentPing
					end
				else
					table.move(pHist, 2, 12, 1)
					pHist[12] = currentPing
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

				if telemetry.gamePillLabel and telemetry.gamePillLabel.Parent and telemetry.gamePillLabel.Text ~= gameName then
					telemetry.gamePillLabel.Text = gameName
				end
				if telemetry.footerGameLabel and telemetry.footerGameLabel.Parent and telemetry.footerGameLabel.Text ~= gameName then
					telemetry.footerGameLabel.Text = gameName
				end
				if isWindowOpen and not isMinimized and activeTabName == "Home" then
					FlushTelemetry(now)
				end
			end)
			if not okTick then
				warn("[Project Monterey] telemetry tick error: " .. tostring(tickErr))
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

	ApplyWindowLayout = function(animate, targetWOverride, targetHOverride)
		local maxW, maxH = GetScreenBounds()
		local w = targetWOverride or (isMaximized and maxW or math.clamp(customWidth, 320, maxW))
		local h = targetHOverride or (isMaximized and maxH or math.clamp(customHeight, 240, maxH))

		if isMinimized then
			h = 46
		end

		local isCompact = w < 580
		local sidebarW = isCompact and 136 or 200
		if sidebarCollapsed then
			sidebarW = 0
		end

		local showBody = not isMinimized
		BrandHeader.Visible = showBody
		TabList.Visible = showBody
		UserFooter.Visible = showBody
		TopDivider.Visible = showBody
		PagesContainer.Visible = showBody
		ResizeHandle.Visible = showBody
		FooterBar.Visible = showBody
		SidebarDivider.Visible = showBody and not sidebarCollapsed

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
			telemetry.topBarLeft.Size = isCompact and UDim2.new(1, showHeaderStats and -216 or -66, 1, 0) or UDim2.new(1, showHeaderStats and -348 or -198, 1, 0)
			if telemetry.gamePillLabel then
				local reserve = showHeaderStats and 348 or 198
				local avail = w - sidebarW - 1 - reserve - 16 - 340
				if telemetry.gamePillConstraint then
					telemetry.gamePillConstraint.MaxSize = Vector2.new(math.clamp(avail, 56, 190), 27)
				end
			end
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

	CollapseBtn.Activated:Connect(function()
		sidebarCollapsed = not sidebarCollapsed
		CollapseIconShrink.Root.Visible = not sidebarCollapsed
		CollapseIconExpand.Root.Visible = sidebarCollapsed
		ApplyWindowLayout(true)
	end)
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
				Tween(CircleScale, Easing.Smooth, { Scale = 1 })
			end, true)
		end)
		CircleToggleBtn.Activated:Connect(function()
			if not moved then
				CircleScale.Scale = 0.86
				Tween(CircleScale, Easing.Smooth, { Scale = 1 })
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

	local function SpawnRipple(obj, worldPos)
		if not obj or not obj.Parent then
			return
		end
		local relX = worldPos.X - obj.AbsolutePosition.X
		local relY = worldPos.Y - obj.AbsolutePosition.Y
		local span = math.max(obj.AbsoluteSize.X, obj.AbsoluteSize.Y) * 2.2 + 40
		local rip = Create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(relX, relY),
			Size = UDim2.fromOffset(0, 0),
			BackgroundColor3 = ActiveTheme.Accent,
			BackgroundTransparency = 0.55,
			BorderSizePixel = 0,
			ZIndex = 8,
			Parent = obj,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		Tween(rip, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(span, span),
			BackgroundTransparency = 1,
		})
		task.delay(0.5, function()
			if rip.Parent then
				rip:Destroy()
			end
		end)
	end

	local function AttachRipple(obj)
		if not obj then
			return
		end
		obj.ClipsDescendants = true
		obj.InputBegan:Connect(function(inp)
			if IsPointerDown(inp) then
				SpawnRipple(obj, inp.Position)
			end
		end)
	end

	local function AttachPress(obj)
		if not obj then
			return
		end
		local pressScale = Create("UIScale", { Name = "PressScale", Scale = 1, Parent = obj })
		local held = false
		local function release()
			if held then
				held = false
				Tween(pressScale, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1 })
			end
		end
		obj.InputBegan:Connect(function(inp)
			if IsPointerDown(inp) then
				held = true
				Tween(pressScale, TweenInfo.new(0.08, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 0.955 })
			end
		end)
		obj.InputEnded:Connect(function(inp)
			if IsPointerDown(inp) then
				release()
			end
		end)
		obj.MouseLeave:Connect(release)
	end
	AttachRipple(telemetry.discordBtn)
	AttachPress(telemetry.discordBtn)
	for _, trafficBtn in ipairs(trafficBtns) do
		AttachRipple(trafficBtn)
		AttachPress(trafficBtn)
	end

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
				Rate = 17,
			}
			local tNow = os.clock()
			if tNow - lastResizeRelayout >= 0.02 then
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
		local attr = LocalPlayer and LocalPlayer:GetAttribute("ProjectMonterey_ConfigsJSON") or nil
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
				LocalPlayer:SetAttribute("ProjectMonterey_ConfigsJSON", encoded)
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
		Tween(TopBarTitle, Easing.Fast, {
			TextTransparency = 0,
			Position = UDim2.fromOffset(16, 0),
		})

		for _, t in ipairs(tabs) do
			local active = (t.Name == targetName)
			if active then
				t.Page.Visible = true
				t.Page.Position = UDim2.fromOffset(0, 14)
				Tween(t.Page, Easing.Fast, { Position = UDim2.fromOffset(0, 0) })
				Tween(t.Button, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg, BackgroundTransparency = 0.18 })
				Tween(t.BtnStroke, Easing.Fast, { Transparency = 0.35 })
				Tween(t.Indicator, Easing.Smooth, { Size = UDim2.fromOffset(3, 18), BackgroundTransparency = 0 })
				Tween(t.Inner, Easing.Smooth, { Position = UDim2.fromOffset(6, 0) })
				Tween(t.Label, Easing.Fast, { TextColor3 = StaticColors.TextPrimary })
				t.IconCtrl.SetColor(ActiveTheme.Accent, true)
				t.IconCtrl.Scale.Scale = 1.12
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
			Text = opts.Title or "Notice",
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
			Text = opts.Text or "",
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
		if telemetry.refreshFeatureSub then
			pcall(telemetry.refreshFeatureSub)
		end

		AttachRipple(TabButton)
		AttachPress(TabButton)
		TabButton.MouseEnter:Connect(function()
			if activeTabName ~= tabName then
				Tween(TabButton, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg, BackgroundTransparency = 0.55 })
				Tween(Inner, Easing.Fast, { Position = UDim2.fromOffset(3, 0) })
				Tween(IconCtrl.Scale, Easing.Smooth, { Scale = 1.1 })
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

		function TabAPI:Select()
			SelectTab(tabName)
		end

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

			local function MakePill(text, accentPill, onClick, iconName)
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
				local iconCtrl = nil
				if iconName then
					iconCtrl = CreateVectorIcon(pill, iconName, accentPill and ActiveTheme.Accent or StaticColors.TextSecondary)
					iconCtrl.Root.Position = UDim2.fromOffset(15, 13)
				end
				local lbl = Create("TextLabel", {
					Position = iconName and UDim2.fromOffset(27, 0) or UDim2.new(0, 0, 0, 0),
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

			local namePill, namePillLbl = MakePill("Name", false, function()
				Window:SetPrivacy(not privacyHideName, privacyHideAvatar)
			end, "eye-off")
			local avatarPill, avatarPillLbl = MakePill("Avatar", false, function()
				Window:SetPrivacy(privacyHideName, not privacyHideAvatar)
			end, "image")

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
				namePillLbl.Text = "Name"
				avatarPillLbl.Text = "Avatar"
				Tween(namePill, Easing.Fast, { BackgroundTransparency = hideName and 0.02 or 0.12 })
				Tween(avatarPill, Easing.Fast, { BackgroundTransparency = hideAvatar and 0.02 or 0.12 })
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
						Size = UDim2.fromOffset(4, 12),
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
			local colDevice = BuildStatCol("Executor")
			colDevice.Text = executorName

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
				local fMin, fMaxW, fTot = 99999, 0, 0
				local fN = #data.fpsHistory
				for j = 1, fN do
					local fv = data.fpsHistory[j]
					if fv < fMin then fMin = fv end
					if fv > fMaxW then fMaxW = fv end
					fTot += fv
				end
				if fN == 0 then
					fMin, fMaxW = 0, 0
				end
				local fSum = string.format("min %d  avg %d  max %d", fMin, fN > 0 and math.round(fTot / fN) or 0, fMaxW)
				if fSum ~= lastFpsSummary then
					lastFpsSummary = fSum
					fpsMinMax.Text = fSum
				end
				if data.ping ~= lastPingVal then
					lastPingVal = data.ping
					pingBig.Text = tostring(data.ping) .. " ms"
				end
				local pMin, pMaxW, pTot = 99999, 0, 0
				local pN = #data.pingHistory
				for j = 1, pN do
					local pv = data.pingHistory[j]
					if pv < pMin then pMin = pv end
					if pv > pMaxW then pMaxW = pv end
					pTot += pv
				end
				if pN == 0 then
					pMin, pMaxW = 0, 0
				end
				local pSum = string.format("min %d  avg %d  max %d", pMin, pN > 0 and math.round(pTot / pN) or 0, pMaxW)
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
				for i, bar in ipairs(fpsBars) do
					local idx = fCount - (12 - i)
					local h = 12
					local c = StaticColors.OnlineGreen
					if idx >= 1 then
						local v = data.fpsHistory[idx]
						h = math.clamp(math.round(4 + (v / math.max(60, fWinMax)) * 20), 4, 24)
						c = (v < 25 and StaticColors.BadRed) or (v < 45 and StaticColors.WarnYellow) or StaticColors.OnlineGreen
					end
					if fpsBarH[i] ~= h then
						fpsBarH[i] = h
						Tween(bar, Easing.Fast, { Size = UDim2.fromOffset(4, h) })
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
				for i, bar in ipairs(pingBars) do
					local idx = pCount - (12 - i)
					local h = 12
					local c = StaticColors.OnlineGreen
					if idx >= 1 then
						local v = data.pingHistory[idx]
						h = math.clamp(math.round(4 + (v / math.max(120, pWinMax)) * 20), 4, 24)
						c = (v > 180 and StaticColors.BadRed) or (v > 95 and StaticColors.WarnYellow) or StaticColors.OnlineGreen
					end
					if pingBarH[i] ~= h then
						pingBarH[i] = h
						Tween(bar, Easing.Fast, { Size = UDim2.fromOffset(4, h) })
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
				if colGame.Text ~= gameName then
					colGame.Text = gameName
				end
				if telemetry.gamePillLabel and telemetry.gamePillLabel.Parent and telemetry.gamePillLabel.Text ~= gameName then
					telemetry.gamePillLabel.Text = gameName
				end
				if telemetry.footerGameLabel and telemetry.footerGameLabel.Parent and telemetry.footerGameLabel.Text ~= gameName then
					telemetry.footerGameLabel.Text = gameName
				end
			end)

			local HomeSplitRow = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Parent = LeftColumn,
			})
			local splitLayout = Create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 12),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = HomeSplitRow,
			})
			local LeftHalf = Create("Frame", {
				LayoutOrder = 1,
				Size = UDim2.new(0.5, -6, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Parent = HomeSplitRow,
			}, {
				Create("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			local RightHalf = Create("Frame", {
				LayoutOrder = 2,
				Size = UDim2.new(0.5, -6, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Parent = HomeSplitRow,
			}, {
				Create("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			local lastSplitCompact = nil
			local function SyncSplitCompact()
				local compact = MainFrame.Size.X.Offset < 580
				if compact == lastSplitCompact then
					return
				end
				lastSplitCompact = compact
				splitLayout.FillDirection = compact and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
				LeftHalf.Size = compact and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -6, 0, 0)
				RightHalf.Size = compact and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -6, 0, 0)
			end
			SyncSplitCompact()
			MainFrame:GetPropertyChangedSignal("Size"):Connect(SyncSplitCompact)
			local LinksCard = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = ActiveTheme.CardBg,
				BackgroundTransparency = 0.28,
				BorderSizePixel = 0,
				Parent = RightHalf,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
				Create("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
				Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			local LinksStroke = Create("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Thickness = 1,
				Transparency = 0.52,
				Parent = LinksCard,
			})
			local LinksStrokeGrad = Create("UIGradient", {
				Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight),
				Rotation = 25,
				Parent = LinksStroke,
			})
			RegisterShimmer(LinksStrokeGrad, "page", Page)
			Create("TextLabel", {
				Size = UDim2.new(1, 0, 0, 14),
				BackgroundTransparency = 1,
				Text = "LINKS",
				Font = Enum.Font.GothamMedium,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = StaticColors.TextMuted,
				Parent = LinksCard,
			})
			local function MakeLinkRow(iconName, title, subText, onClick)
				local row = Create("TextButton", {
					Size = UDim2.new(1, 0, 0, 46),
					BackgroundColor3 = ActiveTheme.ElementBg,
					BackgroundTransparency = 0.26,
					Text = "",
					AutoButtonColor = false,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					Parent = LinksCard,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
				})
				local rst = Create("UIStroke", { Color = ActiveTheme.Border, Thickness = 1, Transparency = 0.45, Parent = row })
				local rowScale = Create("UIScale", { Scale = 1, Parent = row })
				local ric = CreateVectorIcon(row, iconName, StaticColors.TextSecondary)
				ric.Root.Position = UDim2.fromOffset(21, 23)
				local rtitle = Create("TextLabel", {
					Position = UDim2.fromOffset(38, 7),
					Size = UDim2.new(1, -74, 0, 16),
					BackgroundTransparency = 1,
					Text = title,
					Font = Enum.Font.GothamMedium,
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = StaticColors.TextPrimary,
					Parent = row,
				})
				local rsub = Create("TextLabel", {
					Position = UDim2.fromOffset(38, 24),
					Size = UDim2.new(1, -74, 0, 14),
					BackgroundTransparency = 1,
					Text = subText,
					Font = Enum.Font.Gotham,
					TextSize = 10,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = StaticColors.TextSecondary,
					Parent = row,
				})
				local chev = CreateVectorIcon(row, "chevron-right", StaticColors.TextMuted)
				chev.Root.Position = UDim2.new(1, -18, 0, 23)
				OnThemeUpdate(function()
					row.BackgroundColor3 = ActiveTheme.ElementBg
					rst.Color = ActiveTheme.Border
				end)
				row.MouseEnter:Connect(function()
					Tween(row, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementHover, BackgroundTransparency = 0.14 })
					Tween(rtitle, Easing.Fast, { TextColor3 = StaticColors.TextPrimary })
					ric.SetColor(ActiveTheme.Accent, true)
				end)
				row.MouseLeave:Connect(function()
					Tween(row, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg, BackgroundTransparency = 0.26 })
					ric.SetColor(StaticColors.TextSecondary, true)
				end)
				row.InputBegan:Connect(function(inp)
					if IsPointerDown(inp) then
						PlayRipple(row, inp.Position, ActiveTheme.Accent)
						local press = Tween(rowScale, Easing.Snap, { Scale = 0.96 })
						press.Completed:Once(function()
							Tween(rowScale, Easing.Smooth, { Scale = 1 })
						end)
					end
				end)
				row.Activated:Connect(onClick)
				return row, rsub
			end
			local _, featureSubLbl = MakeLinkRow("list-checks", "Feature list", "Counting features...", function()
				Window:Notify({
					Title = "Feature list",
					Text = featureCount .. " features across " .. #tabs .. " tabs",
					Duration = 3,
				})
			end)
			MakeLinkRow("message-circle", "Discord server", "Copy invite link", function()
				local copied = CopyToClipboard("https://discord.gg/EjgsNR2jeb")
				Window:Notify({
					Title = copied and "Discord Invite Copied" or "Discord Invite",
					Text = "https://discord.gg/EjgsNR2jeb",
					Duration = 3.5,
				})
			end)
			local function RefreshFeatureSub()
				if featureSubLbl.Parent then
					featureSubLbl.Text = featureCount .. " features across " .. #tabs .. " tabs"
				end
			end
			telemetry.refreshFeatureSub = RefreshFeatureSub
			task.delay(0.4, function()
				RefreshFeatureSub()
			end)

			local CompatCard = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = ActiveTheme.CardBg,
				BackgroundTransparency = 0.28,
				BorderSizePixel = 0,
				Parent = RightHalf,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
				Create("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
				Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			local CompatStroke = Create("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Thickness = 1,
				Transparency = 0.52,
				Parent = CompatCard,
			})
			local CompatStrokeGrad = Create("UIGradient", {
				Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight),
				Rotation = 25,
				Parent = CompatStroke,
			})
			RegisterShimmer(CompatStrokeGrad, "page", Page)
			Create("TextLabel", {
				Size = UDim2.new(1, 0, 0, 14),
				BackgroundTransparency = 1,
				Text = "EXECUTOR COMPATIBILITY",
				Font = Enum.Font.GothamMedium,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = StaticColors.TextMuted,
				Parent = CompatCard,
			})
			local CompatNameLbl = Create("TextLabel", {
				Size = UDim2.new(1, 0, 0, 16),
				BackgroundTransparency = 1,
				Text = executorName .. (executorVersion ~= "" and "  " .. executorVersion or ""),
				Font = Enum.Font.GothamBold,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = StaticColors.TextPrimary,
				Parent = CompatCard,
			})
			local CompatScoreLbl = Create("TextLabel", {
				Size = UDim2.new(1, 0, 0, 14),
				BackgroundTransparency = 1,
				Text = "weao.xyz status: checking...",
				Font = Enum.Font.Gotham,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = StaticColors.TextSecondary,
				Parent = CompatCard,
			})
			for _, group in ipairs(ExecutorProbe.groups) do
				local crow = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 16),
					BackgroundTransparency = 1,
					Parent = CompatCard,
				}, {
					Create("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 7),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
				})
				local sup, tot = 0, #group.Items
				for _, k in ipairs(group.Items) do
					if ExecutorProbe.present[k] ~= nil then
						sup += 1
					end
				end
				local dotColor = sup == tot and StaticColors.OnlineGreen or (sup > 0 and Color3.fromRGB(232, 133, 42) or Color3.fromRGB(240, 90, 90))
				Create("Frame", {
					LayoutOrder = 1,
					Size = UDim2.fromOffset(6, 6),
					BackgroundColor3 = dotColor,
					BorderSizePixel = 0,
					Parent = crow,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				})
				Create("TextLabel", {
					LayoutOrder = 2,
					Size = UDim2.new(1, -60, 1, 0),
					BackgroundTransparency = 1,
					Text = group.Name,
					Font = Enum.Font.Gotham,
					TextSize = 10,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = StaticColors.TextSecondary,
					Parent = crow,
				})
				Create("TextLabel", {
					LayoutOrder = 3,
					Size = UDim2.new(0, 46, 1, 0),
					BackgroundTransparency = 1,
					Text = sup .. "/" .. tot,
					Font = Enum.Font.GothamMedium,
					TextSize = 10,
					TextXAlignment = Enum.TextXAlignment.Right,
					TextColor3 = StaticColors.TextPrimary,
					Parent = crow,
				})
			end
			task.spawn(function()
				local ok, lines = pcall(function()
					local http = game:GetService("HttpService")
					local body = nil
					local okReq, reqRes = pcall(function()
						return http:RequestAsync({
							Url = "https://weao.xyz/api/status/exploits",
							Method = "GET",
							Headers = { ["User-Agent"] = "WEAO-3PService" },
						})
					end)
					if okReq and type(reqRes) == "table" and reqRes.Success then
						body = reqRes.Body
					else
						body = game:HttpGet("https://weao.xyz/api/status/exploits")
					end
					return http:JSONDecode(body)
				end)
				if not ok or type(lines) ~= "table" then
					if CompatScoreLbl.Parent then
						CompatScoreLbl.Text = "weao.xyz status: unavailable offline"
					end
					return
				end
				local target = string.lower(executorName)
				for _, entry in ipairs(lines) do
					if type(entry) == "table" and type(entry.title) == "string" and string.lower(entry.title) == target then
						if CompatNameLbl.Parent and type(entry.version) == "string" then
							CompatNameLbl.Text = entry.title .. "  " .. entry.version
						end
						if CompatScoreLbl.Parent then
							local bits = {}
							if type(entry.uncPercentage) == "number" then
								table.insert(bits, "UNC " .. entry.uncPercentage .. "%")
							end
							if type(entry.suncPercentage) == "number" then
								table.insert(bits, "sUNC " .. entry.suncPercentage .. "%")
							end
							table.insert(bits, entry.updateStatus == true and "updated" or "outdated")
							table.insert(bits, entry.detected == true and "detected" or "undetected")
							CompatScoreLbl.Text = "weao.xyz: " .. table.concat(bits, " \u{00B7} ")
						end
						break
					end
				end
			end)
			local ServerCard = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = ActiveTheme.CardBg,
				BackgroundTransparency = 0.28,
				BorderSizePixel = 0,
				Parent = LeftHalf,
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
					GameTitleLbl.Text = gameName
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
					Tween(ic.Scale, Easing.Smooth, { Scale = 1.15 })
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
							Tween(tileScale, Easing.Smooth, { Scale = 1 })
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

			MakeActionTile("Hop", "shuffle", function()
				Window:Notify({
					Title = "Server Hop",
					Text = "Teleporting to a fresh server...",
					Duration = 3,
				})
				local ok, err = pcall(function()
					if not TeleportService or not LocalPlayer then
						error("TeleportService unavailable in this environment")
					elseif game.PlaceId > 0 then
						TeleportService:Teleport(game.PlaceId, LocalPlayer)
					else
						error("Cannot teleport inside unpublished Studio session")
					end
				end)
				if not ok then
					Window:Notify({
						Title = "Hop Notice",
						Text = tostring(err),
						Duration = 3.5,
					})
				end
			end)

			MakeActionTile("Lowest", "trending-down", function()
				Window:Notify({
					Title = "Lowest Server",
					Text = "Searching for the least populated server...",
					Duration = 3,
				})
				task.spawn(function()
					local ok, err = pcall(function()
						if not TeleportService or not LocalPlayer then
							error("TeleportService unavailable in this environment")
						end
						if game.PlaceId <= 0 then
							error("Cannot teleport inside unpublished Studio session")
						end
						local http = game:GetService("HttpService")
						local resp = game:HttpGet("https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=2&limit=20")
						local data = http:JSONDecode(resp)
						local bestId, bestCount = nil, math.huge
						if type(data) == "table" and type(data.data) == "table" then
							for _, srv in ipairs(data.data) do
								if type(srv) == "table" and type(srv.id) == "string" and srv.id ~= game.JobId then
									local playing = type(srv.playing) == "number" and srv.playing or math.huge
									if playing < bestCount then
										bestCount = playing
										bestId = srv.id
									end
								end
							end
						end
						if bestId then
							TeleportService:TeleportToPlaceInstance(game.PlaceId, bestId, LocalPlayer)
						else
							TeleportService:Teleport(game.PlaceId, LocalPlayer)
						end
					end)
					if not ok then
						Window:Notify({
							Title = "Lowest Server Notice",
							Text = tostring(err),
							Duration = 3.5,
						})
					end
				end)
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

			local jobShort = "Studio-Session"
			if type(game.JobId) == "string" and game.JobId ~= "" then
				jobShort = string.sub(game.JobId, 1, 12) .. "..."
			end
			Create("TextLabel", {
				Size = UDim2.new(1, 0, 0, 14),
				BackgroundTransparency = 1,
				Text = "Job " .. jobShort .. "   \u{00B7}   Place " .. tostring(game.PlaceId),
				Font = Enum.Font.Gotham,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = StaticColors.TextMuted,
				Parent = ServerCard,
			})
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
			local cardScale = Create("UIScale", { Scale = 1, Parent = Card })
			table.insert(tabCards, cardScale)

			OnThemeUpdate(function()
				Tween(Card, Easing.Fast, { BackgroundColor3 = ActiveTheme.CardBg })
				CardStrokeGrad.Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight)
			end)

			Card.MouseEnter:Connect(function()
				Tween(Card, Easing.Fast, { BackgroundTransparency = 0.22 })
				Tween(CardStroke, Easing.Fast, { Transparency = 0.22 })
				Tween(cardScale, Easing.Smooth, { Scale = 1.006 })
			end)
			Card.MouseLeave:Connect(function()
				Tween(Card, Easing.Fast, { BackgroundTransparency = 0.30 })
				Tween(CardStroke, Easing.Fast, { Transparency = 0.52 })
				Tween(cardScale, Easing.Smooth, { Scale = 1 })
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
			if sectionTitle == nil or tostring(sectionTitle) == "" then
				SectionHeader.Visible = false
			end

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
				Tween(SecChevron, Easing.Smooth, { Rotation = sectionCollapsed and 0 or 90 })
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
				if type(opts.Items) ~= "table" then
					opts.Items = {}
				end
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
						Tween(IconBox, Easing.Smooth, { Rotation = 90 })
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
							Text = tostring(item),
							Font = Enum.Font.Gotham,
							TextSize = 12,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextColor3 = (item == current) and StaticColors.TextPrimary or StaticColors.TextSecondary,
							Parent = ItemBtn,
						})

						ItemBtn.MouseEnter:Connect(function()
							Tween(ItemBtn, Easing.Fast, { BackgroundTransparency = 0.25, BackgroundColor3 = ActiveTheme.ElementHover })
							Tween(ItemText, Easing.Smooth, { Position = UDim2.fromOffset(12, 0), TextColor3 = StaticColors.TextPrimary })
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

				AttachRipple(HeaderBtn)
				AttachPress(HeaderBtn)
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
					SetVisible = function(a, b) local v = ArgShift(a, b)
						Container.Visible = v ~= false
					end,
					Get = function()
						return current
					end,
					Set = function(a, b) local val = ArgShift(a, b)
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
					Create("ImageLabel", {
						Name = "KnobGlow",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						Size = UDim2.fromOffset(36, 36),
						BackgroundTransparency = 1,
						Image = Assets.Glow,
						ImageColor3 = ActiveTheme.Accent,
						ImageTransparency = state and 0.45 or 1,
						ZIndex = 0,
					}),
				})
				local KnobGlow = Knob:FindFirstChild("KnobGlow")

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
					Tween(Knob, Easing.Smooth, {
						Position = state and UDim2.new(1, -10, 0.5, 0) or UDim2.new(0, 10, 0.5, 0),
						BackgroundColor3 = state and ActiveTheme.AccentText or StaticColors.ToggleOffKnob,
					})
					if KnobGlow then
						Tween(KnobGlow, Easing.Smooth, { ImageTransparency = state and 0.45 or 1, ImageColor3 = ActiveTheme.Accent })
					end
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
							Set = function(a, b) local val = ArgShift(a, b)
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
							Set = function(a, b) local val = ArgShift(a, b)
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
						SetKey = function(a, b) SetToggleKey(ArgShift(a, b)) end,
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

				AttachRipple(Row)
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
					SetVisible = function(a, b) local v = ArgShift(a, b)
						Row.Visible = v ~= false
					end,
					CreateDropdown = function(_, o)
						return SectionAPI:AddDropdown(o)
					end,
					CreateSlider = function(_, o)
						return SectionAPI:AddSlider(o)
					end,
					CreateColorPicker = function(_, o)
						return SectionAPI:AddColorPicker(o)
					end,
					CreateOptionToggle = function(_, o)
						return SectionAPI:AddToggle(o)
					end,
					Set = function(a, b) SetState(ArgShift(a, b)) end,
					Get = function()
						return state
					end,
					SetKey = function(a, b) SetToggleKey(ArgShift(a, b)) end,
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
				local BtnShine = Create("UIGradient", {
					Color = ColorSequence.new(Color3.new(1, 1, 1)),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.42, 1),
						NumberSequenceKeypoint.new(0.5, 0.55),
						NumberSequenceKeypoint.new(0.58, 1),
						NumberSequenceKeypoint.new(1, 1),
					}),
					Offset = Vector2.new(-0.8, 0),
					Parent = Btn,
				})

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

				AttachRipple(Btn)
				AttachPress(Btn)
				Btn.MouseEnter:Connect(function()
					Tween(Btn, Easing.Fast, { BackgroundTransparency = 0.18, BackgroundColor3 = ActiveTheme.ElementHover })
					BtnShine.Offset = Vector2.new(-0.8, 0)
					Tween(BtnShine, Easing.Smooth, { Offset = Vector2.new(0.8, 0) })
					Tween(Label, Easing.Fast, { TextColor3 = StaticColors.TextPrimary, Position = UDim2.fromOffset(labelBaseX + 2, 0) })
					Tween(Chevron, Easing.Smooth, { Position = UDim2.new(1, -7, 0.5, 0) })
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
							Tween(BtnScale, Easing.Smooth, { Scale = 1 })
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
					BackgroundColor3 = ActiveTheme.Accent,
					BorderSizePixel = 0,
					Parent = BarBg,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				})
				local FillGrad = Create("UIGradient", {
					Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary),
					Parent = Fill,
				})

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
						Tween(Thumb, Easing.Smooth, { Size = UDim2.fromOffset(16, 16) })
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
					SetVisible = function(a, b) local v = ArgShift(a, b)
						Holder.Visible = v ~= false
					end,
					Get = function()
						return value
					end,
					Set = function(a, b) SetValue(ArgShift(a, b)) end,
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
				RegisterSearch(Box, opts.Title or opts.Content or "")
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
					Text = tostring(opts.Default or ""),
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
					Tween(BoxScale, Easing.Smooth, { Scale = 1.015 })
					Tween(Box, Easing.Fast, { BackgroundTransparency = 0.16 })
					Tween(Stroke, Easing.Fast, { Color = ActiveTheme.Accent, Transparency = 0.12 })
				end)
				Input:GetPropertyChangedSignal("Text"):Connect(function()
					if Input:IsFocused() then
						BoxScale.Scale = 1.024
						Tween(BoxScale, Easing.Smooth, { Scale = 1.015 })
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
					SetVisible = function(a, b) local v = ArgShift(a, b)
						Box.Visible = v ~= false
					end,
					Get = function()
						return Input.Text
					end,
					Set = function(a, b) local val = ArgShift(a, b)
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
					Text = typeof(currentKey) == "EnumItem" and currentKey.Name or "None",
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
						KeyBtn.Text = typeof(currentKey) == "EnumItem" and currentKey.Name or "None"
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
							KeyBtn.Text = typeof(currentKey) == "EnumItem" and currentKey.Name or "None"
						else
							SetKey(keyCode)
						end
					end
				end)

				RegisterFlag(opts, function()
					return currentKey
				end, SetKey)

				return {
					SetVisible = function(a, b) local v = ArgShift(a, b)
						Row.Visible = v ~= false
					end,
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
					SetVisible = function(a, b) local v = ArgShift(a, b)
						Container.Visible = v ~= false
					end,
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
				RegisterSearch(Box, opts.Title or opts.Content or "")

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
					Text = tostring(opts.Content or ""),
					Font = Enum.Font.Gotham,
					TextSize = 11,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = StaticColors.TextSecondary,
					Parent = Box,
				})

				return {
					SetVisible = function(a, b) local v = ArgShift(a, b)
						Box.Visible = v ~= false
					end,
					SetContent = function(newText)
						Body.Text = newText
					end,
				}
			end

						do
				local wrapped = { "AddToggle", "AddSlider", "AddDropdown", "AddButton", "AddInput", "AddKeybind", "AddColorPicker", "AddParagraph" }
				for _, mName in ipairs(wrapped) do
					local orig = SectionAPI[mName]
					SectionAPI[mName] = function(self, opts)
						return orig(self, NormalizeOpts(opts))
					end
				end
				function SectionAPI:CreateToggle(opts)
					return self:AddToggle(opts)
				end
				function SectionAPI:CreateSlider(opts)
					return self:AddSlider(opts)
				end
				function SectionAPI:CreateDropdown(opts)
					return self:AddDropdown(opts)
				end
				function SectionAPI:CreateColorPicker(opts)
					return self:AddColorPicker(opts)
				end
				function SectionAPI:CreateButton(opts)
					return self:AddButton(opts)
				end
				function SectionAPI:CreateTextbox(opts)
					return self:AddInput(opts)
				end
				function SectionAPI:CreateLabel(opts)
					if type(opts) == "table" and opts.Content == nil then
						opts.Content = opts.Name or opts.Text or opts.Title or ""
					end
					return self:AddParagraph(opts)
				end
				function SectionAPI:CreateKeybind(opts)
					return self:AddKeybind(opts)
				end
			end

			function SectionAPI.GetHost()
				return ItemsHost
			end

			do
				local wrapNames = { "CreateToggle", "CreateSlider", "CreateDropdown", "CreateColorPicker", "CreateButton", "CreateTextbox", "CreateLabel", "CreateKeybind" }
				for _, wn in ipairs(wrapNames) do
					local orig = SectionAPI[wn]
					if type(orig) == "function" then
						SectionAPI[wn] = function(...)
							featureCount += 1
							return orig(...)
						end
					end
				end
			end
			return SectionAPI
		end

				function TabAPI:CreateToggle(opts)
			local sec = TabAPI:CreateSection("", "Left")
			return sec:AddToggle(opts)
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

	return Window
end


local pmSections = {}
local pmToggleRegistry = {}
local pmCleanList = {}
local pmLastWindow = nil

local function PMNormalize(o)
	if type(o) ~= "table" then
		o = { Title = tostring(o) }
	end
	if o.Title == nil and o.Name ~= nil then
		o.Title = o.Name
	end
	if o.Default == nil and o.Current ~= nil then
		o.Default = o.Current
	end
	if o.Items == nil and o.List ~= nil then
		o.Items = o.List
	end
	if o.Items == nil and o.Options ~= nil then
		o.Items = o.Options
	end
	if o.Rounding == nil and o.Decimal ~= nil then
		o.Rounding = o.Decimal
	end
	if o.Desc == nil and o.ShortDescription ~= nil then
		o.Desc = o.ShortDescription
	end
	return o
end

local function PMHostSection(host)
	if type(host.CreateSlider) == "function" then
		return host
	end
	if host.__pmSection then
		return host.__pmSection
	end
	local sec = host:CreateSection("", "Left")
	host.__pmSection = sec
	return sec
end

local PMToggle, PMSlider, PMDropdown

PMToggle = function(host, opts)
	opts = PMNormalize(opts)
	local rec
	local userCb = opts.Callback
	opts.Callback = function(v)
		if rec then
			rec.Enabled = v and true or false
		end
		if userCb then
			userCb(v)
		end
	end
	rec = host:CreateToggle(opts)
	rec.Enabled = opts.Default == true
	if opts.Title ~= nil then
		pmToggleRegistry[tostring(opts.Title)] = rec
	end
	rec.Toggle = function()
		rec:Set(not rec.Enabled)
	end
	rec.CreateSlider = function(_, o)
		return PMSlider(PMHostSection(host), o)
	end
	rec.CreateDropdown = function(_, o)
		return PMDropdown(PMHostSection(host), o)
	end
	rec.CreateOptionToggle = function(_, o)
		return PMToggle(PMHostSection(host), o)
	end
	rec.CreateTextbox = function(_, o)
		return PMHostSection(host):CreateTextbox(PMNormalize(o))
	end
	rec.CreateKeybind = function(_, o)
		return PMHostSection(host):CreateKeybind(PMNormalize(o))
	end
	rec.CreateColorPicker = function(_, o)
		return PMHostSection(host):CreateColorPicker(PMNormalize(o))
	end
	rec.CreateButton = function(_, o)
		return PMHostSection(host):CreateButton(PMNormalize(o))
	end
	rec.CreateLabel = function(_, o)
		return PMHostSection(host):CreateLabel(PMNormalize(o))
	end
	return rec
end

PMSlider = function(host, opts)
	opts = PMNormalize(opts)
	local rec
	local userCb = opts.Callback or opts.OnChanged
	opts.Callback = function(v)
		if rec then
			rec.Value = v
		end
		if userCb then
			userCb(v)
		end
	end
	rec = host:CreateSlider(opts)
	rec.Value = type(opts.Default) == "number" and opts.Default or 0
	if type(rec.Set) == "function" then
		rec.SetValue = function(_, v)
			rec:Set(v)
		end
	end
	return rec
end

PMDropdown = function(host, opts)
	opts = PMNormalize(opts)
	local rec
	local userCb = opts.Callback
	opts.Callback = function(v)
		if rec then
			rec.Value = v
		end
		if userCb then
			userCb(v)
		end
	end
	rec = host:CreateDropdown(opts)
	rec.Value = opts.Default
	return rec
end

local function PMTab(tabOpts, hostWin)
	tabOpts = tabOpts or {}
	local iconName = "box"
	if type(tabOpts.Icon) == "string" and LucideIcons[string.lower(tabOpts.Icon)] then
		iconName = string.lower(tabOpts.Icon)
	end
	local host = hostWin or pmLastWindow
	local real = host and host:CreateTab(tabOpts.Name or "Tab", iconName) or nil
	if tabOpts.Default and real and type(real.Select) == "function" then
		pcall(function()
			real:Select()
		end)
	end
	local pm = { Name = tabOpts.Name, Section = tabOpts.Section, real = real }
	pm.CreateToggle = function(_, o)
		return PMToggle(real, o)
	end
	pm.CreateSlider = function(_, o)
		return PMSlider(PMHostSection(real), o)
	end
	pm.CreateDropdown = function(_, o)
		return PMDropdown(PMHostSection(real), o)
	end
	pm.CreateOptionToggle = function(_, o)
		return PMToggle(PMHostSection(real), o)
	end
	pm.CreateButton = function(_, o)
		return PMHostSection(real):CreateButton(PMNormalize(o))
	end
	pm.CreateLabel = function(_, o)
		o = o or {}
		if type(o) == "table" and o.Content == nil then
			o.Content = o.Name or o.Text or o.Title or ""
		end
		return PMHostSection(real):CreateLabel(PMNormalize(o))
	end
	pm.CreateColorPicker = function(_, o)
		return PMHostSection(real):CreateColorPicker(PMNormalize(o))
	end
	pm.CreateTextbox = function(_, o)
		return PMHostSection(real):CreateTextbox(PMNormalize(o))
	end
	pm.CreateKeybind = function(_, o)
		return PMHostSection(real):CreateKeybind(PMNormalize(o))
	end
	pm.CreateSection = function(_, o)
		return real:CreateSection((o and o.Name) or "", (o and o.Side) or "Left")
	end
	pm.Select = function(_)
		if real and type(real.Select) == "function" then
			pcall(function()
				real:Select()
			end)
		end
	end
	return pm
end

local function PMEnsureWindow()
	if not pmLastWindow then
		pcall(function()
			UILibrary.CreateWindow(nil)
		end)
	end
end
local windowapi = {}
function windowapi.CreateSection(self, opts)
	PMEnsureWindow()
	local sec = { Name = (opts and opts.Name) or "Section", Tabs = {} }
	pmSections[sec.Name] = sec
	return sec
end
function windowapi.CreateTab(self, opts)
	PMEnsureWindow()
	opts = opts or {}
	local pm = PMTab(opts)
	if type(opts.Section) == "table" and type(opts.Section.Tabs) == "table" then
		table.insert(opts.Section.Tabs, pm)
	end
	return pm
end

local notifications = {}
function notifications.CreateNotification(self, opts)
	PMEnsureWindow()
	opts = opts or {}
	if pmLastWindow then
		pmLastWindow:Notify({
			Title = opts.Title or "Notice",
			Text = opts.Description or opts.Text or "",
			Duration = opts.Time or opts.Duration or 3,
		})
	end
end
notifications.Notify = notifications.CreateNotification
notifications.Create = notifications.CreateNotification

local signalLibrary = {}
function signalLibrary.createSignal()
	local conns = {}
	local sig = {}
	function sig.Connect(self, fn)
		local c = { fn = fn, disc = false }
		function c.Disconnect(cc)
			cc.disc = true
		end
		c.disconnect = c.Disconnect
		table.insert(conns, c)
		return c
	end
	sig.connect = sig.Connect
	function sig.Fire(self, ...)
		for _, c in ipairs(conns) do
			if not c.disc then
				pcall(c.fn, ...)
			end
		end
	end
	sig.fire = sig.Fire
	function sig.Disconnect(self)
		for _, c in ipairs(conns) do
			c.disc = true
		end
	end
	return sig
end
signalLibrary.CreateSignal = signalLibrary.createSignal

local entity = setmetatable({}, {
	__index = function(_, k)
		local lp = Players and Players.LocalPlayer or nil
		if k == "character" then
			return lp and lp.Character or nil
		end
		local char = lp and lp.Character
		if k == "humanoid" then
			return char and char:FindFirstChildOfClass("Humanoid") or nil
		end
		if k == "root" then
			return char and char:FindFirstChild("HumanoidRootPart") or nil
		end
		if k == "head" then
			return char and char:FindFirstChild("Head") or nil
		end
		if k == "alive" then
			local h = char and char:FindFirstChildOfClass("Humanoid")
			return h ~= nil and h.Health > 0
		end
		if k == "characterAdded" then
			return lp and lp.CharacterAdded or nil
		end
		return nil
	end,
})

function UILibrary.RemoveToggle(self, name)
	local rec = pmToggleRegistry[tostring(name)]
	if not rec then
		return false
	end
	pcall(function()
		rec:Set(false)
	end)
	pcall(function()
		rec:SetVisible(false)
	end)
	pmToggleRegistry[tostring(name)] = nil
	return true
end

function UILibrary.Clean(self, obj)
	if obj == nil then
		for _, c in ipairs(pmCleanList) do
			pcall(function()
				if type(c) == "table" and type(c.Disconnect) == "function" then
					c:Disconnect()
				elseif typeof(c) == "Instance" then
					c:Destroy()
				end
			end)
		end
		pmCleanList = {}
		return nil
	end
	table.insert(pmCleanList, obj)
	return obj
end

UILibrary.windowapi = windowapi
UILibrary.notifications = notifications
UILibrary.signalLibrary = signalLibrary
UILibrary.entity = entity
UILibrary.sections = pmSections

local function PMPublishShared()
	pcall(function()
		if type(shared) == "table" then
			shared.projectMonterey = {
				library = UILibrary,
				windowapi = windowapi,
				notifications = notifications,
				signalLibrary = signalLibrary,
				entity = entity,
				sections = pmSections,
			}
			shared.montereyNotifications = notifications
		end
	end)
end
PMPublishShared()

local pmElements = { uiGradients = GradientRegistry }
local pallet = {
	gradientTop = Color3.fromHSV(0.258, 0.869, 0.53),
	gradientBottom = Color3.fromHSV(0.427, 0.4319, 0.673),
}
pcall(function()
	pallet.font = Font.new("rbxassetid://12187365364")
end)
function pallet.fontFace(weight)
	local f = pallet.font
	local wt = Enum.FontWeight and Enum.FontWeight[weight or "Regular"] or nil
	if f and wt then
		f.Weight = wt
	end
	return f
end
function pallet:refreshGradients()
	for _, gradient in next, pmElements.uiGradients do
		pcall(function()
			if gradient:GetAttribute("Customizable") then
				gradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, pallet.gradientTop),
					ColorSequenceKeypoint.new(1, pallet.gradientBottom),
				})
			end
		end)
	end
end
UILibrary.pallet = pallet
UILibrary.elements = pmElements
local origCreateWindow = UILibrary.CreateWindow
UILibrary.CreateWindow = function(a, b)
	local config = (a == UILibrary) and b or a
	if type(config) == "string" then
		config = { Title = config }
	end
	local w = origCreateWindow(config)
	pmLastWindow = w
	if type(w) == "table" and not w.__pmPatched then
		w.__pmPatched = true
		local origTab = w.CreateTab
		w.CreateTab = function(self, ta, tb)
			if type(ta) == "table" then
				local pm = PMTab(ta, self)
				if type(ta.Section) == "table" and type(ta.Section.Tabs) == "table" then
					table.insert(ta.Section.Tabs, pm)
				end
				return pm
			end
			return origTab(self, ta, tb)
		end
		w.CreateSection = function(self, opts)
			local sec = { Name = (opts and opts.Name) or "Section", Tabs = {} }
			pmSections[sec.Name] = sec
			return sec
		end
	end
	local origDestroy = w.Destroy
	w.Destroy = function(self, ...)
		if origDestroy then
			origDestroy(self, ...)
		end
		for _, c in ipairs(pmCleanList) do
			pcall(function()
				if type(c) == "table" and type(c.Disconnect) == "function" then
					c:Disconnect()
				elseif typeof(c) == "Instance" then
					c:Destroy()
				end
			end)
		end
		pcall(function()
			if type(shared) == "table" then
				shared.projectMonterey = nil
				shared.montereyNotifications = nil
			end
		end)
	end
	PMPublishShared()
	return w
end

UILibrary.buildTag = "monterey-2026-10-11-violet"
return UILibrary
