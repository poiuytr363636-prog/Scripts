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
local function DetectLowPerfDevice()
	if IsTouchDevice then
		return true
	end
	local ok, level = pcall(function()
		return UserSettings():GetService("UserGameSettings").SavedQualityLevel
	end)
	if ok and level ~= nil and level ~= Enum.SavedQualitySetting.Automatic then
		return level.Value <= 4
	end
	return false
end

local brandName = "Project Monterey"
local brandVersion = "v1.0.0"
local defaultDiscordUrl = "https://discord.gg/fcuaQF6qV3"
local brandMonogram = "M"

local ThemePresets = {
	["Violet"] = {
		WindowBg = Color3.fromRGB(10, 8, 11),
		WindowGradA = Color3.fromRGB(31, 24, 43),
		WindowGradB = Color3.fromRGB(6, 5, 7),
		SidebarBg = Color3.fromRGB(6, 5, 8),
		CardBg = Color3.fromRGB(15, 13, 20),
		ElementBg = Color3.fromRGB(26, 21, 34),
		ElementHover = Color3.fromRGB(43, 37, 55),
		Border = Color3.fromRGB(67, 53, 92),
		BorderLight = Color3.fromRGB(132, 102, 186),
		Accent = Color3.fromRGB(168, 120, 255),
		AccentSecondary = Color3.fromRGB(114, 84, 168),
		AccentText = Color3.fromRGB(19, 15, 26),
	},
	["Amethyst"] = {
		WindowBg = Color3.fromRGB(10, 9, 11),
		WindowGradA = Color3.fromRGB(35, 27, 43),
		WindowGradB = Color3.fromRGB(6, 5, 7),
		SidebarBg = Color3.fromRGB(7, 6, 8),
		CardBg = Color3.fromRGB(17, 14, 20),
		ElementBg = Color3.fromRGB(28, 23, 34),
		ElementHover = Color3.fromRGB(47, 39, 55),
		Border = Color3.fromRGB(75, 59, 92),
		BorderLight = Color3.fromRGB(150, 115, 186),
		Accent = Color3.fromRGB(196, 140, 255),
		AccentSecondary = Color3.fromRGB(131, 96, 168),
		AccentText = Color3.fromRGB(20, 15, 26),
	},
	["Orchid"] = {
		WindowBg = Color3.fromRGB(11, 9, 11),
		WindowGradA = Color3.fromRGB(41, 26, 43),
		WindowGradB = Color3.fromRGB(7, 5, 7),
		SidebarBg = Color3.fromRGB(7, 6, 8),
		CardBg = Color3.fromRGB(19, 13, 20),
		ElementBg = Color3.fromRGB(33, 22, 34),
		ElementHover = Color3.fromRGB(52, 38, 55),
		Border = Color3.fromRGB(87, 56, 92),
		BorderLight = Color3.fromRGB(175, 110, 186),
		Accent = Color3.fromRGB(216, 120, 232),
		AccentSecondary = Color3.fromRGB(143, 83, 153),
		AccentText = Color3.fromRGB(24, 15, 26),
	},
	["Indigo"] = {
		WindowBg = Color3.fromRGB(9, 8, 11),
		WindowGradA = Color3.fromRGB(26, 24, 43),
		WindowGradB = Color3.fromRGB(5, 5, 7),
		SidebarBg = Color3.fromRGB(6, 5, 8),
		CardBg = Color3.fromRGB(13, 13, 20),
		ElementBg = Color3.fromRGB(22, 21, 34),
		ElementHover = Color3.fromRGB(38, 37, 55),
		Border = Color3.fromRGB(56, 53, 92),
		BorderLight = Color3.fromRGB(110, 102, 186),
		Accent = Color3.fromRGB(132, 120, 255),
		AccentSecondary = Color3.fromRGB(91, 84, 168),
		AccentText = Color3.fromRGB(16, 15, 26),
	},
	["Sakura"] = {
		WindowBg = Color3.fromRGB(11, 9, 10),
		WindowGradA = Color3.fromRGB(43, 26, 33),
		WindowGradB = Color3.fromRGB(7, 5, 6),
		SidebarBg = Color3.fromRGB(8, 6, 7),
		CardBg = Color3.fromRGB(20, 13, 16),
		ElementBg = Color3.fromRGB(34, 22, 27),
		ElementHover = Color3.fromRGB(55, 38, 46),
		Border = Color3.fromRGB(92, 56, 72),
		BorderLight = Color3.fromRGB(186, 110, 143),
		Accent = Color3.fromRGB(255, 132, 186),
		AccentSecondary = Color3.fromRGB(168, 91, 125),
		AccentText = Color3.fromRGB(26, 15, 20),
	},
	["Crimson"] = {
		WindowBg = Color3.fromRGB(11, 8, 8),
		WindowGradA = Color3.fromRGB(43, 19, 22),
		WindowGradB = Color3.fromRGB(7, 5, 5),
		SidebarBg = Color3.fromRGB(8, 5, 5),
		CardBg = Color3.fromRGB(20, 11, 12),
		ElementBg = Color3.fromRGB(34, 17, 20),
		ElementHover = Color3.fromRGB(55, 32, 35),
		Border = Color3.fromRGB(92, 43, 50),
		BorderLight = Color3.fromRGB(186, 81, 96),
		Accent = Color3.fromRGB(255, 86, 110),
		AccentSecondary = Color3.fromRGB(168, 62, 77),
		AccentText = Color3.fromRGB(26, 15, 17),
	},
	["Ember"] = {
		WindowBg = Color3.fromRGB(11, 9, 7),
		WindowGradA = Color3.fromRGB(43, 26, 17),
		WindowGradB = Color3.fromRGB(7, 5, 4),
		SidebarBg = Color3.fromRGB(8, 6, 5),
		CardBg = Color3.fromRGB(20, 14, 10),
		ElementBg = Color3.fromRGB(34, 23, 16),
		ElementHover = Color3.fromRGB(55, 39, 31),
		Border = Color3.fromRGB(92, 58, 40),
		BorderLight = Color3.fromRGB(186, 114, 74),
		Accent = Color3.fromRGB(255, 138, 74),
		AccentSecondary = Color3.fromRGB(168, 95, 55),
		AccentText = Color3.fromRGB(26, 19, 15),
	},
	["Amber"] = {
		WindowBg = Color3.fromRGB(11, 10, 7),
		WindowGradA = Color3.fromRGB(43, 34, 17),
		WindowGradB = Color3.fromRGB(7, 6, 4),
		SidebarBg = Color3.fromRGB(8, 7, 5),
		CardBg = Color3.fromRGB(20, 16, 10),
		ElementBg = Color3.fromRGB(34, 28, 16),
		ElementHover = Color3.fromRGB(55, 46, 30),
		Border = Color3.fromRGB(92, 73, 39),
		BorderLight = Color3.fromRGB(186, 146, 73),
		Accent = Color3.fromRGB(255, 190, 72),
		AccentSecondary = Color3.fromRGB(168, 128, 54),
		AccentText = Color3.fromRGB(26, 22, 15),
	},
	["Emerald"] = {
		WindowBg = Color3.fromRGB(8, 11, 10),
		WindowGradA = Color3.fromRGB(20, 43, 33),
		WindowGradB = Color3.fromRGB(5, 7, 6),
		SidebarBg = Color3.fromRGB(5, 8, 6),
		CardBg = Color3.fromRGB(11, 20, 16),
		ElementBg = Color3.fromRGB(18, 34, 27),
		ElementHover = Color3.fromRGB(34, 55, 45),
		Border = Color3.fromRGB(46, 92, 71),
		BorderLight = Color3.fromRGB(87, 186, 142),
		Accent = Color3.fromRGB(82, 220, 158),
		AccentSecondary = Color3.fromRGB(59, 145, 106),
		AccentText = Color3.fromRGB(15, 26, 21),
	},
	["Ice"] = {
		WindowBg = Color3.fromRGB(8, 11, 11),
		WindowGradA = Color3.fromRGB(24, 37, 43),
		WindowGradB = Color3.fromRGB(5, 7, 7),
		SidebarBg = Color3.fromRGB(5, 7, 8),
		CardBg = Color3.fromRGB(13, 18, 20),
		ElementBg = Color3.fromRGB(21, 30, 34),
		ElementHover = Color3.fromRGB(37, 49, 55),
		Border = Color3.fromRGB(53, 80, 92),
		BorderLight = Color3.fromRGB(102, 161, 186),
		Accent = Color3.fromRGB(120, 214, 255),
		AccentSecondary = Color3.fromRGB(84, 143, 168),
		AccentText = Color3.fromRGB(15, 22, 26),
	},
	["Azure"] = {
		WindowBg = Color3.fromRGB(8, 9, 11),
		WindowGradA = Color3.fromRGB(20, 29, 43),
		WindowGradB = Color3.fromRGB(5, 6, 7),
		SidebarBg = Color3.fromRGB(5, 6, 8),
		CardBg = Color3.fromRGB(11, 15, 20),
		ElementBg = Color3.fromRGB(18, 25, 34),
		ElementHover = Color3.fromRGB(34, 42, 55),
		Border = Color3.fromRGB(46, 64, 92),
		BorderLight = Color3.fromRGB(87, 126, 186),
		Accent = Color3.fromRGB(96, 158, 255),
		AccentSecondary = Color3.fromRGB(69, 107, 168),
		AccentText = Color3.fromRGB(15, 19, 26),
	},
	["Steel"] = {
		WindowBg = Color3.fromRGB(10, 11, 11),
		WindowGradA = Color3.fromRGB(35, 38, 43),
		WindowGradB = Color3.fromRGB(6, 7, 7),
		SidebarBg = Color3.fromRGB(7, 7, 8),
		CardBg = Color3.fromRGB(17, 18, 20),
		ElementBg = Color3.fromRGB(29, 31, 34),
		ElementHover = Color3.fromRGB(47, 50, 55),
		Border = Color3.fromRGB(75, 81, 92),
		BorderLight = Color3.fromRGB(151, 164, 186),
		Accent = Color3.fromRGB(152, 168, 196),
		AccentSecondary = Color3.fromRGB(102, 112, 129),
		AccentText = Color3.fromRGB(15, 19, 26),
	},
	["Obsidian"] = {
		WindowBg = Color3.fromRGB(10, 9, 11),
		WindowGradA = Color3.fromRGB(32, 27, 43),
		WindowGradB = Color3.fromRGB(6, 5, 7),
		SidebarBg = Color3.fromRGB(6, 6, 8),
		CardBg = Color3.fromRGB(16, 14, 20),
		ElementBg = Color3.fromRGB(27, 23, 34),
		ElementHover = Color3.fromRGB(45, 40, 55),
		Border = Color3.fromRGB(70, 60, 92),
		BorderLight = Color3.fromRGB(139, 117, 186),
		Accent = Color3.fromRGB(150, 120, 214),
		AccentSecondary = Color3.fromRGB(101, 82, 141),
		AccentText = Color3.fromRGB(19, 15, 26),
	},
	["Mono"] = {
		WindowBg = Color3.fromRGB(11, 11, 11),
		WindowGradA = Color3.fromRGB(42, 42, 43),
		WindowGradB = Color3.fromRGB(7, 7, 7),
		SidebarBg = Color3.fromRGB(7, 7, 8),
		CardBg = Color3.fromRGB(19, 19, 20),
		ElementBg = Color3.fromRGB(33, 33, 34),
		ElementHover = Color3.fromRGB(53, 53, 55),
		Border = Color3.fromRGB(89, 89, 92),
		BorderLight = Color3.fromRGB(179, 179, 186),
		Accent = Color3.fromRGB(226, 226, 236),
		AccentSecondary = Color3.fromRGB(149, 149, 156),
		AccentText = Color3.fromRGB(15, 15, 26),
	},
}

local StaticColors = {
	TextPrimary = Color3.fromRGB(246, 242, 255),
	TextSecondary = Color3.fromRGB(214, 204, 238),
	TextMuted = Color3.fromRGB(152, 140, 180),
	ToggleOffBg = Color3.fromRGB(54, 44, 78),
	ToggleOffKnob = Color3.fromRGB(230, 222, 248),
	OnlineGreen = Color3.fromRGB(52, 211, 153),
	WarnYellow = Color3.fromRGB(251, 191, 36),
	BadRed = Color3.fromRGB(248, 113, 113),
	DotRed = Color3.fromRGB(255, 68, 88),
	DotYellow = Color3.fromRGB(255, 196, 64),
	DotGreen = Color3.fromRGB(245, 245, 248),
	BrandAccentHex = "#B183FF",
	BrandTextHex = "#F6F1FF",
}

local Assets = {
	Shadow = "rbxassetid://6014261993",
	Glow = "rbxassetid://8992230677",
	Logo = "rbxassetid://134913889668944",
	Avatar = "rbxassetid://108763111653125",
}

local WeaoStatus = {
	endpoint = "https://weao.xyz/api/status/exploits",
	userAgent = "WEAO-3PService",
	cachePath = "Monterey/Cache/weao-status.json",
	cacheAge = 600,
	entries = nil,
	fetchedAt = 0,
	fetching = false,
	errorText = nil,
	listeners = {},
}

function WeaoStatus.Emit()
	for _, listener in ipairs(WeaoStatus.listeners) do
		pcall(listener, WeaoStatus)
	end
end

function WeaoStatus.Decode(rawBody)
	if type(rawBody) ~= "string" or rawBody == "" then
		return nil
	end
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(rawBody)
	end)
	if ok and type(decoded) == "table" then
		return decoded
	end
	return nil
end

function WeaoStatus.RequestFn()
	local env = GetExecEnv()
	if type(env.request) == "function" then
		return env.request
	end
	if type(env.http_request) == "function" then
		return env.http_request
	end
	if type(env.http) == "table" and type(env.http.request) == "function" then
		return env.http.request
	end
	if type(env.syn) == "table" and type(env.syn.request) == "function" then
		return env.syn.request
	end
	return nil
end

function WeaoStatus.LoadCache()
	local env = GetExecEnv()
	if type(env.readfile) ~= "function" then
		return false
	end
	local ok, rawBody = pcall(function()
		if type(env.isfile) == "function" and not env.isfile(WeaoStatus.cachePath) then
			return nil
		end
		return env.readfile(WeaoStatus.cachePath)
	end)
	local decoded = ok and WeaoStatus.Decode(rawBody) or nil
	if type(decoded) ~= "table" or type(decoded.error) == "string" then
		return false
	end
	WeaoStatus.entries = decoded
	WeaoStatus.fetchedAt = os.clock()
	return true
end

function WeaoStatus.Fetch(force)
	if WeaoStatus.fetching then
		return
	end
	if not force and WeaoStatus.entries ~= nil and (os.clock() - WeaoStatus.fetchedAt) < WeaoStatus.cacheAge then
		return
	end
	WeaoStatus.fetching = true
	WeaoStatus.Emit()
	task.spawn(function()
		local rawBody = nil
		local requestFn = WeaoStatus.RequestFn()
		if requestFn then
			local ok, response = pcall(requestFn, {
				Url = WeaoStatus.endpoint,
				Method = "GET",
				Headers = {
					["User-Agent"] = WeaoStatus.userAgent,
					["Accept"] = "application/json",
				},
			})
			if ok and type(response) == "table" then
				rawBody = response.Body or response.body
			end
		elseif type(game.HttpGet) == "function" then
			local ok, body = pcall(function()
				return game:HttpGet(WeaoStatus.endpoint)
			end)
			if ok and type(body) == "string" then
				rawBody = body
			end
		end
		local decoded = WeaoStatus.Decode(rawBody)
		if type(decoded) == "table" and type(decoded.error) ~= "string" and #decoded > 0 then
			WeaoStatus.entries = decoded
			WeaoStatus.fetchedAt = os.clock()
			WeaoStatus.errorText = nil
			local env = GetExecEnv()
			if type(env.writefile) == "function" then
				pcall(function()
					if type(env.isfolder) == "function" and type(env.makefolder) == "function" then
						if not env.isfolder("Monterey") then
							env.makefolder("Monterey")
						end
						if not env.isfolder("Monterey/Cache") then
							env.makefolder("Monterey/Cache")
						end
					end
					env.writefile(WeaoStatus.cachePath, HttpService:JSONEncode(decoded))
				end)
			end
		else
			if type(decoded) == "table" and type(decoded.error) == "string" then
				WeaoStatus.errorText = decoded.error
			else
				WeaoStatus.errorText = "WEAO is unreachable"
			end
			if WeaoStatus.entries == nil then
				WeaoStatus.LoadCache()
			end
		end
		WeaoStatus.fetching = false
		WeaoStatus.Emit()
	end)
end

function WeaoStatus.FindEntry(name)
	if type(name) ~= "string" or name == "" then
		return nil
	end
	local target = string.lower(name)
	local source = WeaoStatus.entries or {}
	for index = 1, #source do
		local entry = source[index]
		if type(entry) == "table" then
			local title = string.lower(tostring(entry.title or ""))
			if title ~= "" and (string.find(title, target, 1, true) or string.find(target, title, 1, true)) then
				return entry
			end
		end
	end
	return nil
end

function WeaoStatus.Describe(entry)
	if entry.updateStatus == false then
		return "Outdated", StaticColors.WarnYellow
	end
	if entry.detected == true then
		return "Detected", StaticColors.BadRed
	end
	return "Undetected", StaticColors.OnlineGreen
end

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
	local lowerName = string.lower(iconName)
	if string.find(lowerName, "%.[pd][na][tg]$") or string.find(lowerName, "%.jpeg$") then
		local assetEnv = GetExecEnv()
		if type(assetEnv.getcustomasset) == "function" then
			local okAsset, assetId = pcall(assetEnv.getcustomasset, iconName)
			if okAsset and type(assetId) == "string" then
				return assetId
			end
		end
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
			if type(game.HttpGet) == "function" and type(loadstring) == "function" then
				local raw = game and game:HttpGet("https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/lucide/dist/Icons.lua")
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
	Press = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Hover = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Release = TweenInfo.new(0.22, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
	Fast = TweenInfo.new(0.18, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
	Smooth = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Exit = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
	Glide = TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Pop = TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	PageIn = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	PageOut = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	WindowIn = TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	WindowOut = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Ripple = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
}

local UILibrary = {}
UILibrary.__index = UILibrary
UILibrary.ThemePresets = ThemePresets
UILibrary.elements = { uiGradients = {} }

UILibrary.FunctionChecks = {}

local functionCheckListeners = {}

local function ResolveCheckDetector(def)
	if type(def.Detector) == "function" then
		return def.Detector
	end
	if type(def.Check) == "function" then
		return def.Check
	end
	local name = def.Name or def.Title
	if type(name) ~= "string" then
		return function()
			return false, "Missing"
		end
	end
	local tokens = {}
	for token in string.gmatch(name, "[^/%s,]+") do
		if token ~= "" and token ~= "and" then
			table.insert(tokens, token)
		end
	end
	return function()
		local env = GetExecEnv()
		for _, token in ipairs(tokens) do
			local owner, member = string.match(token, "^([^:]+):(.+)$")
			if owner ~= nil then
				local target = nil
				if owner == "game" then
					target = game
				else
					target = env[owner]
				end
				if target == nil then
					return false, "Missing"
				end
				local okCall, value = pcall(function()
					return target[member]
				end)
				if not okCall or type(value) ~= "function" then
					return false, "Missing"
				end
			elseif type(env[token]) ~= "function" then
				return false, "Missing"
			end
		end
		return true, "Working"
	end
end

local function AddFunctionCheck(def)
	local entry = nil
	if type(def) == "string" then
		entry = { Name = def, Title = def, Usage = "custom" }
	elseif type(def) == "table" then
		entry = table.clone(def)
		entry.Name = entry.Name or entry.Title or "Check"
		entry.Title = entry.Title or entry.Name
		entry.Usage = entry.Usage or entry.UsageText or "custom"
	end
	if entry == nil then
		return nil
	end
	entry.Detector = ResolveCheckDetector(entry)
	table.insert(UILibrary.FunctionChecks, entry)
	for _, listener in ipairs(functionCheckListeners) do
		pcall(listener)
	end
	return entry
end

function UILibrary.AddFunctionCheck(def)
	return AddFunctionCheck(def)
end

function UILibrary.AddFunctionChecks(list)
	if type(list) ~= "table" then
		return UILibrary.FunctionChecks
	end
	for _, def in ipairs(list) do
		AddFunctionCheck(def)
	end
	return UILibrary.FunctionChecks
end

local defaultFunctionChecks = {
	{ Name = "writefile / readfile", Usage = "configs" },
	{ Name = "isfile / delfile", Usage = "config list" },
	{ Name = "makefolder / listfiles", Usage = "folders" },
	{ Name = "setclipboard", Usage = "copy keys" },
	{ Name = "getgenv", Usage = "state store" },
	{ Name = "gethui", Usage = "gui mount" },
	{ Name = "getcustomasset", Usage = "icons" },
	{ Name = "loadstring", Usage = "icons" },
	{ Name = "identifyexecutor", Usage = "weao" },
	{
		Name = "request / http_request",
		Usage = "weao",
		Detector = function()
			if WeaoStatus.RequestFn() ~= nil then
				return true, "Working"
			end
			return false, "Missing"
		end,
	},
	{
		Name = "game:HttpGet",
		Usage = "fallback",
		Detector = function()
			if type(game.HttpGet) == "function" then
				return true, "Working"
			end
			return false, "Missing"
		end,
	},
}

for _, def in ipairs(defaultFunctionChecks) do
	AddFunctionCheck(def)
end

local Base64Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local Base64Lookup = {}
for idx = 1, #Base64Alphabet do
	Base64Lookup[string.sub(Base64Alphabet, idx, idx)] = idx - 1
end

local function Base64Encode(data)
	local out = {}
	local n = #data
	local o = 1
	for i = 1, n, 3 do
		local a = string.byte(data, i)
		local b = i + 1 <= n and string.byte(data, i + 1) or 0
		local c = i + 2 <= n and string.byte(data, i + 2) or 0
		local v = a * 65536 + b * 256 + c
		out[o] = string.sub(Base64Alphabet, (math.floor(v / 262144) % 64) + 1, (math.floor(v / 262144) % 64) + 1)
		out[o + 1] = string.sub(Base64Alphabet, (math.floor(v / 4096) % 64) + 1, (math.floor(v / 4096) % 64) + 1)
		out[o + 2] = i + 1 <= n and string.sub(Base64Alphabet, (math.floor(v / 64) % 64) + 1, (math.floor(v / 64) % 64) + 1) or "="
		out[o + 3] = i + 2 <= n and string.sub(Base64Alphabet, (v % 64) + 1, (v % 64) + 1) or "="
		o += 4
	end
	return table.concat(out)
end

local function Base64Decode(input)
	if type(input) ~= "string" then
		return nil
	end
	local clean = string.gsub(input, "%s+", "")
	local n = #clean
	if n == 0 or (n % 4) ~= 0 then
		return nil
	end
	local out = {}
	local o = 1
	for i = 1, n, 4 do
		local c1 = string.sub(clean, i, i)
		local c2 = string.sub(clean, i + 1, i + 1)
		local c3 = string.sub(clean, i + 2, i + 2)
		local c4 = string.sub(clean, i + 3, i + 3)
		local v1 = Base64Lookup[c1]
		local v2 = Base64Lookup[c2]
		local v3 = c3 == "=" and 0 or Base64Lookup[c3]
		local v4 = c4 == "=" and 0 or Base64Lookup[c4]
		if v1 == nil or v2 == nil or v3 == nil or v4 == nil then
			return nil
		end
		local v = v1 * 262144 + v2 * 4096 + v3 * 64 + v4
		out[o] = string.char(math.floor(v / 65536) % 256)
		o += 1
		if c3 ~= "=" then
			out[o] = string.char(math.floor(v / 256) % 256)
			o += 1
		end
		if c4 ~= "=" then
			out[o] = string.char(v % 256)
			o += 1
		end
	end
	return table.concat(out)
end
UILibrary.WeaoStatus = WeaoStatus
UILibrary.IsTouchDevice = IsTouchDevice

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
	local fn = env.setclipboard or env.toclipboard or env.set_clipboard
		or (type(setclipboard) == "function" and setclipboard)
		or (type(toclipboard) == "function" and toclipboard)
	if type(fn) == "function" then
		local ok = pcall(fn, text)
		if ok then
			return true
		end
	end
	return false
end

local function OpenDiscord(invite)
	if type(invite) ~= "string" or invite == "" or not HttpService then
		return false
	end
	local code = string.match(invite, "discord%.gg/([%w%-_]+)")
		or string.match(invite, "discord%.com/invite/([%w%-_]+)")
		or string.match(invite, "discordapp%.com/invite/([%w%-_]+)")
	local http = WeaoStatus.RequestFn()
		or (typeof(request) == "function" and request)
		or (typeof(http_request) == "function" and http_request)
	if not (code and http) then
		return false
	end
	local okBody, body = pcall(function()
		return HttpService:JSONEncode({
			cmd = "INVITE_BROWSER",
			args = { code = code },
			nonce = HttpService:GenerateGUID(false),
		})
	end)
	if not okBody or type(body) ~= "string" then
		return false
	end
	task.spawn(pcall, http, {
		Url = "http://127.0.0.1:6463/rpc?v=1",
		Method = "POST",
		Headers = {
			["Content-Type"] = "application/json",
			["Origin"] = "https://discord.com",
		},
		Body = body,
	})
	return true
end

local function NormalizeSearchText(value)
	local text = string.lower(tostring(value or ""))
	text = string.gsub(text, "\208([\129\144-\175])", function(ch)
		local b = string.byte(ch)
		if b == 129 then
			return "\209\145"
		elseif b <= 159 then
			return "\208" .. string.char(b + 32)
		end
		return "\209" .. string.char(b - 32)
	end)
	text = string.gsub(text, "%s+", " ")
	text = string.gsub(text, "^%s+", "")
	text = string.gsub(text, "%s+$", "")
	return text
end

local function SplitSearchTerms(query)
	local terms = {}
	for word in string.gmatch(query, "%S+") do
		table.insert(terms, word)
	end
	return terms
end

local function ScoreSearchEntry(entry, query, terms)
	local haystack = entry.SearchKey
	for _, term in ipairs(terms) do
		if string.find(haystack, term, 1, true) == nil then
			return nil
		end
	end
	local title = entry.TitleLower
	local score = 0
	if title == query then
		score += 1000
	elseif #query > 0 and string.sub(title, 1, #query) == query then
		score += 600
	elseif #query > 0 and string.find(title, query, 1, true) ~= nil then
		score += 400
	end
	for _, term in ipairs(terms) do
		local pos = string.find(title, term, 1, true)
		if pos then
			score += 80
			if pos == 1 or string.sub(title, pos - 1, pos - 1) == " " then
				score += 35
			end
		end
	end
	if #query > 0 and entry.SectionTitleLower ~= "" and string.find(entry.SectionTitleLower, query, 1, true) ~= nil then
		score += 120
	end
	if #query > 0 and entry.TabNameLower ~= "" and string.find(entry.TabNameLower, query, 1, true) ~= nil then
		score += 90
	end
	if entry.IsTab then
		score += 40
	end
	score -= math.min(#title, 60) * 0.5
	return score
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

local function ToHex(color)
	return string.format("#%02X%02X%02X", math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255))
end

local function FormatRichTitle(title, accentColor)
	if title ~= brandName then
		return title
	end
	local accentHex = accentColor and ToHex(accentColor) or StaticColors.BrandAccentHex
	return string.format('<font color="%s">Project</font> <font color="%s">Monterey</font>', accentHex, StaticColors.BrandTextHex)
end

local function FormatBrandTitle(title, accentColor)
	return FormatRichTitle(title, accentColor)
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
		for _, candidate in ipairs({ "Monterey/logo.png", "Monterey/logo.jpg", "Monterey/logo.jpeg" }) do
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
		Text = richRed and string.format('<font color="%s">%s</font>', StaticColors.BrandAccentHex, fallbackText or brandMonogram) or (fallbackText or brandMonogram),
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
	local theme = ctx.Theme
	local accent = theme.Accent
	local accentSecondary = theme.AccentSecondary
	local pureWhite = Color3.new(1, 1, 1)
	local ink = Color3.fromRGB(6, 5, 8)

	local requestedSize = ctx.Size or Vector2.new(780, 520)
	local plateWidth = math.clamp(math.floor(requestedSize.X), 340, 880)
	local plateHeight = math.clamp(math.floor(requestedSize.Y), 250, 600)
	local plateRadius = math.clamp(math.floor(ctx.CornerRadius or 20), 0, 26)
	local shortSide = math.min(plateWidth, plateHeight)
	local uiBase = math.clamp(shortSide / 520, 0.72, 1.15)
	local badgeSize = math.clamp(math.floor(84 * uiBase), 52, 108)
	local titleSize = math.clamp(math.floor(34 * uiBase), 20, 42)
	local contentGap = math.clamp(math.floor(22 * uiBase), 14, 30)
	local badgeCorner = math.max(10, math.floor(badgeSize * 0.26))
	local logoSize = math.max(12, math.floor(badgeSize * 0.44))

	local Root = Create("CanvasGroup", {
		Name = RandomNodeName(),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 90,
		Parent = ctx.ScreenGui,
	})

	local Backdrop = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = ink,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 90,
		Parent = Root,
	})

	local Vignette = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = ink,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 91,
		Parent = Root,
	})
	Create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.45, 1),
			NumberSequenceKeypoint.new(1, 0.5),
		}),
		Rotation = 90,
		Parent = Vignette,
	})

	local GlassHost = Create("CanvasGroup", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 16),
		Size = UDim2.fromOffset(plateWidth + 26, plateHeight + 26),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 92,
		Parent = Root,
	})
	local GlassScale = Create("UIScale", { Scale = 1.02, Parent = GlassHost })

	local Glass = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(plateWidth, plateHeight),
		BackgroundColor3 = pureWhite,
		BackgroundTransparency = 0.9,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 93,
		Parent = GlassHost,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, plateRadius) }),
	})
	Create("UIGradient", {
		Color = ColorSequence.new(pureWhite, accent),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.8),
			NumberSequenceKeypoint.new(0.55, 0.88),
			NumberSequenceKeypoint.new(1, 0.96),
		}),
		Rotation = 112,
		Parent = Glass,
	})

	local BandOverlay = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = pureWhite,
		BackgroundTransparency = 0.94,
		BorderSizePixel = 0,
		ZIndex = 94,
		Parent = Glass,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, plateRadius) }),
	})
	Create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.18, 1),
			NumberSequenceKeypoint.new(0.24, 0.86),
			NumberSequenceKeypoint.new(0.30, 1),
			NumberSequenceKeypoint.new(0.44, 1),
			NumberSequenceKeypoint.new(0.50, 0.86),
			NumberSequenceKeypoint.new(0.56, 1),
			NumberSequenceKeypoint.new(0.70, 1),
			NumberSequenceKeypoint.new(0.76, 0.86),
			NumberSequenceKeypoint.new(0.82, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 17,
		Parent = BandOverlay,
	})

	local BottomReflection = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = pureWhite,
		BackgroundTransparency = 0.9,
		BorderSizePixel = 0,
		ZIndex = 94,
		Parent = Glass,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, plateRadius) }),
	})
	Create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.66, 1),
			NumberSequenceKeypoint.new(1, 0.72),
		}),
		Rotation = 90,
		Parent = BottomReflection,
	})

	local InnerShadow = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = ink,
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		ZIndex = 93,
		Parent = Glass,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, plateRadius) }),
	})
	Create("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.60, 1),
			NumberSequenceKeypoint.new(1, 0.35),
		}),
		Rotation = 90,
		Parent = InnerShadow,
	})

	Create("Frame", {
		Position = UDim2.fromOffset(plateRadius, 0),
		Size = UDim2.new(1, -plateRadius * 2, 0, 1),
		BackgroundColor3 = pureWhite,
		BackgroundTransparency = 0.42,
		BorderSizePixel = 0,
		ZIndex = 95,
		Parent = Glass,
	})

	Create("Frame", {
		Position = UDim2.fromOffset(0, plateRadius),
		Size = UDim2.new(0, 2, 1, -plateRadius * 2),
		BackgroundColor3 = accent,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		ZIndex = 95,
		Parent = Glass,
	})
	Create("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, plateRadius),
		Size = UDim2.new(0, 2, 1, -plateRadius * 2),
		BackgroundColor3 = accentSecondary,
		BackgroundTransparency = 0.62,
		BorderSizePixel = 0,
		ZIndex = 95,
		Parent = Glass,
	})

	local Bevel = Create("Frame", {
		Position = UDim2.fromOffset(1, 1),
		Size = UDim2.new(1, -2, 1, -2),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 95,
		Parent = Glass,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, math.max(0, plateRadius - 1)) }),
	})
	Create("UIStroke", {
		Color = pureWhite,
		Thickness = 1,
		Transparency = 0.52,
		Parent = Bevel,
	})
	Create("UIStroke", {
		Color = accentSecondary,
		Thickness = 1.4,
		Transparency = 0.68,
		Parent = Glass,
	})

	local Specular = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = pureWhite,
		BackgroundTransparency = 0.72,
		BorderSizePixel = 0,
		ZIndex = 96,
		Parent = Glass,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, plateRadius) }),
	})
	local SpecularGradient = Create("UIGradient", {
		Color = ColorSequence.new(pureWhite, accent),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.34, 1),
			NumberSequenceKeypoint.new(0.5, 0.08),
			NumberSequenceKeypoint.new(0.66, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 17,
		Offset = Vector2.new(-0.95, 0),
		Parent = Specular,
	})

	local Content = Create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		ZIndex = 95,
		Parent = Glass,
	}, {
		Create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, contentGap),
		}),
	})

	local Badge = Create("Frame", {
		Size = UDim2.fromOffset(badgeSize, badgeSize),
		LayoutOrder = 1,
		BackgroundColor3 = theme.ElementBg,
		BorderSizePixel = 0,
		ZIndex = 95,
		Parent = Content,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, badgeCorner) }),
	})
	Create("UIGradient", {
		Color = ColorSequence.new(accent, accentSecondary),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55),
			NumberSequenceKeypoint.new(1, 0.9),
		}),
		Rotation = 135,
		Parent = Badge,
	})
	local BadgeStroke = Create("UIStroke", {
		Color = pureWhite,
		Thickness = 1.2,
		Transparency = 0.35,
		Parent = Badge,
	})
	Create("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, accent),
			ColorSequenceKeypoint.new(0.5, pureWhite),
			ColorSequenceKeypoint.new(1, accentSecondary),
		}),
		Parent = BadgeStroke,
	})
	AttachLogoVisual(Badge, ResolveLogoImage(ctx.LogoImage), ctx.LogoText, UDim.new(0, badgeCorner), 4, logoSize, 96, false)

	local TitleLabel = Create("TextLabel", {
		Size = UDim2.fromOffset(0, 0),
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		RichText = true,
		Text = ctx.RichTitle or brandName,
		Font = Enum.Font.GothamBold,
		TextSize = titleSize,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextColor3 = StaticColors.TextPrimary,
		ZIndex = 95,
		Parent = Content,
	})
	Create("UIStroke", {
		Color = ink,
		Thickness = 1,
		Transparency = 0.72,
		Parent = TitleLabel,
	})

	Tween(Root, Easing.Smooth, { GroupTransparency = 0 })
	Tween(Backdrop, Easing.Smooth, { BackgroundTransparency = 0.58 })
	Tween(Vignette, Easing.Smooth, { BackgroundTransparency = 0.72 })
	Tween(GlassHost, TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.fromScale(0.5, 0.5) })
	Tween(GlassScale, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1 })
	Tween(SpecularGradient, TweenInfo.new(0.78, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Offset = Vector2.new(0.95, 0),
	})

	task.spawn(function()
		local isAlive = function()
			return ctx.IsAlive() and Root.Parent ~= nil
		end

		task.wait(0.92)

		if not isAlive() then
			if Root.Parent then
				Root:Destroy()
			end
			return
		end

		Tween(GlassHost, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			GroupTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, -12),
		})
		Tween(GlassScale, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1.035 })
		Tween(Backdrop, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
		Tween(Vignette, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })

		task.delay(0.14, function()
			if ctx.IsAlive() and ctx.OnFinished then
				ctx.OnFinished()
			end
		end)

		task.wait(0.42)

		if Root.Parent then
			local rootOut = Tween(Root, TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = 1 })
			rootOut.Completed:Once(function()
				if Root.Parent then
					Root:Destroy()
				end
			end)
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

local function RegisterCustomizableGradient(gradient)
	if gradient == nil then
		return gradient
	end
	local registry = UILibrary.elements
	if type(registry) ~= "table" or type(registry.uiGradients) ~= "table" then
		return gradient
	end
	pcall(function()
		gradient:SetAttribute("Customizable", true)
	end)
	table.insert(registry.uiGradients, gradient)
	return gradient
end

local function NormalizeElementArgs(opts)
	if type(opts) ~= "table" then
		return { Title = tostring(opts or "") }
	end
	local normalized = table.clone(opts)
	if normalized.Title == nil and normalized.Name ~= nil then
		normalized.Title = normalized.Name
	end
	if normalized.Default == nil and normalized.Enabled ~= nil then
		normalized.Default = normalized.Enabled
	end
	if normalized.Items == nil and normalized.List ~= nil then
		normalized.Items = normalized.List
	end
	if normalized.Decimals == nil and normalized.Decimal ~= nil then
		normalized.Decimals = normalized.Decimal
	end
	if normalized.Description == nil then
		normalized.Description = normalized.ShortDescription or normalized.LongDescription
	end
	if normalized.Content == nil and normalized.Text ~= nil then
		normalized.Content = normalized.Text
	end
	if normalized.Suffix == true then
		normalized.Suffix = ""
	end
	return normalized
end

local function CreateWindowInternal(config)
	local cfg = config or {}
	local windowTitle = cfg.Title or brandName
	local windowSubtitle = cfg.Subtitle
	local logoText = cfg.LogoText or brandMonogram
	local toggleKey = cfg.ToggleKey or Enum.KeyCode.RightShift
	local initialThemeName = cfg.Theme and ThemePresets[cfg.Theme] and cfg.Theme or "Violet"
	local baseGlassAlpha = math.clamp(cfg.Transparency or 0.12, 0.05, 0.78)
	local lowPerfMode = (cfg.PerformanceMode == true) or ((cfg.PerformanceMode == nil or cfg.PerformanceMode == "auto") and DetectLowPerfDevice())
	local baseCornerRadius = math.clamp(cfg.CornerRadius or 12, 4, 22)
	local userUIScale = math.clamp(cfg.UIScale or 1, 0.7, 1.35)
	local initialSize = cfg.Size or Vector2.new(780, 520)
	local showHeaderStats = (cfg.ShowStatsInHeader ~= false)
	local showWatermark = (cfg.ShowWatermark ~= false)
	if type(cfg.Version) == "string" and cfg.Version ~= "" then
		brandVersion = cfg.Version
	end
	local discordUrl = cfg.Discord or defaultDiscordUrl

	local ActiveTheme = table.clone(ThemePresets[initialThemeName])

	local RootFolderName = "Monterey"
	local Window = {}
	local activeTabName = ""
	local homeTabName = "Home"
	local ConfigFolderPath = "Monterey/Configs"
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
	if type(stateStore) == "table" and stateStore.__MONTEREY_ACTIVE_GUI then
		pcall(function()
			if typeof(stateStore.__MONTEREY_ACTIVE_GUI) == "Instance" then
				stateStore.__MONTEREY_ACTIVE_GUI:Destroy()
			end
		end)
		stateStore.__MONTEREY_ACTIVE_GUI = nil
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
		stateStore.__MONTEREY_ACTIVE_GUI = rootMount or ScreenGui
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
		liveHooks = {},
		sessionStart = os.clock(),
		lastSampleTime = os.clock(),
		sampleInterval = 0.75,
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

	local formattedRichTitle = FormatBrandTitle(windowTitle, ActiveTheme.Accent)
	OnThemeUpdate(function()
		formattedRichTitle = FormatBrandTitle(windowTitle, ActiveTheme.Accent)
	end)
	local skipIntro = cfg.SkipIntro == true
	local introPlaying = not skipIntro
	local isWindowOpen = skipIntro
	local isMinimized = false
	local pendingNotifyQueue = {}

	local shimmerTime = 0
	local shimmerEntries = {}
	local rayEntries = {}
	local fxAccum = 0
	local chartAccum = 0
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

		local glideBlend = math.clamp(1 - math.exp(-dt * 26), 0, 1)
		for glideKey, glideEntry in pairs(smoothGlides) do
			local glideObject = glideEntry.Obj
			if not glideObject or not glideObject.Parent then
				smoothGlides[glideKey] = nil
			else
				local targetPosition = glideEntry.TargetPos
				if targetPosition then
					local currentPosition = glideObject.Position
					local positionDelta = math.abs(targetPosition.X.Offset - currentPosition.X.Offset) + math.abs(targetPosition.Y.Offset - currentPosition.Y.Offset) + math.abs(targetPosition.X.Scale - currentPosition.X.Scale) * 1000 + math.abs(targetPosition.Y.Scale - currentPosition.Y.Scale) * 1000
					if positionDelta < 0.4 then
						glideObject.Position = targetPosition
						glideEntry.TargetPos = nil
					else
						glideObject.Position = currentPosition:Lerp(targetPosition, glideBlend)
					end
				end
				local targetSize = glideEntry.TargetSize
				if targetSize then
					local currentSize = glideObject.Size
					local sizeDelta = math.abs(targetSize.X.Offset - currentSize.X.Offset) + math.abs(targetSize.Y.Offset - currentSize.Y.Offset)
					if sizeDelta < 0.5 then
						glideObject.Size = targetSize
						glideEntry.TargetSize = nil
					else
						glideObject.Size = currentSize:Lerp(targetSize, glideBlend)
					end
				end
				if not glideEntry.TargetPos and not glideEntry.TargetSize then
					smoothGlides[glideKey] = nil
				end
			end
		end

		local winActive = isWindowOpen and not isMinimized
		local watermarkVisible = watermarkRef ~= nil and watermarkRef.Visible
		local circleVisible = circleBtnRef ~= nil and circleBtnRef.Visible
		local keybindVisible = keybindRef ~= nil and keybindRef.Visible
		if not winActive and not watermarkVisible and not circleVisible and not keybindVisible then
			return
		end

		chartAccum += dt
		local chartInterval = lowPerfMode and 0.125 or 0.05
		if winActive and activeTabName == homeTabName and chartAccum >= chartInterval then
			local stepDt = chartAccum
			chartAccum = 0
			for _, liveHook in ipairs(telemetry.liveHooks) do
				liveHook(stepDt)
			end
		end

		fxAccum += dt
		local fxInterval = lowPerfMode and 0.1 or 0.042
		if fxAccum < fxInterval then
			return
		end
		shimmerTime += fxAccum
		fxAccum = 0

		local pulse = telemetry.circlePulse
		if pulse and circleVisible then
			local breathe = math.sin(shimmerTime * 2.2)
			if pulse.Glow and pulse.Glow.Parent then
				local glowScale = 1.58 + breathe * 0.06
				pulse.Glow.ImageTransparency = 0.54 + breathe * 0.10
				pulse.Glow.Size = UDim2.fromScale(glowScale, glowScale)
			end
			for _, ring in ipairs(pulse.Rings) do
				if ring.Frame.Parent then
					local progress = (shimmerTime * 0.55 + ring.Phase) % 1
					local ringScale = 1 + (1 - (1 - progress) ^ 2) * 0.62
					ring.Frame.Size = UDim2.fromScale(ringScale, ringScale)
					ring.Stroke.Transparency = 1 - math.sin(progress * math.pi) * 0.78
				end
			end
		end

		if lowPerfMode then
			return
		end

		local shimmerOffset = Vector2.new(math.sin(shimmerTime * 1.15) * 0.72, 0)
		local entryIndex = 1
		while entryIndex <= #shimmerEntries do
			local entry = shimmerEntries[entryIndex]
			if not entry.Grad.Parent then
				shimmerEntries[entryIndex] = shimmerEntries[#shimmerEntries]
				shimmerEntries[#shimmerEntries] = nil
			else
				local scope = entry.Scope
				local scopeActive = (scope == "win" and winActive)
					or (scope == "wm" and watermarkVisible)
					or (scope == "circle" and circleVisible)
					or (scope == "kb" and keybindVisible)
					or (scope == "page" and winActive and entry.Obj.Visible)
				if scopeActive then
					entry.Grad.Offset = shimmerOffset
				end
				entryIndex += 1
			end
		end

		if winActive then
			for _, rayEntry in ipairs(rayEntries) do
				local rayObject = rayEntry.Obj
				if rayObject and rayObject.Parent then
					local wave = math.sin(shimmerTime * rayEntry.Speed + rayEntry.Phase)
					if rayEntry.IsGlow then
						rayObject.ImageTransparency = rayEntry.BaseAlpha + wave * 0.05
					else
						rayObject.Position = UDim2.fromScale(rayEntry.BaseX + wave * rayEntry.Amp, 0.5)
						rayObject.BackgroundTransparency = rayEntry.BaseAlpha + math.sin(shimmerTime * rayEntry.Speed * 1.4 + rayEntry.Phase) * 0.06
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
				Tween(Dot, Easing.Hover, {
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
			Tween(CircleScale, Easing.Hover, { Scale = 1.04 })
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
	local blurGlowLayers = {}
	local ApplyBlurGlow
	do
		local BlurGlowHost = Create("Frame", {
			Name = "WindowBlurGlow",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 0,
			Parent = MainFrame,
		})
		local glowSpecs = {
			{ Thickness = 3, BaseAlpha = 0.87, Lite = true },
			{ Thickness = 6, BaseAlpha = 0.90, Lite = false },
			{ Thickness = 11, BaseAlpha = 0.92, Lite = true },
			{ Thickness = 16, BaseAlpha = 0.95, Lite = false },
			{ Thickness = 22, BaseAlpha = 0.972, Lite = true },
		}
		for idx, spec in ipairs(glowSpecs) do
			local layer = Create("Frame", {
				Name = "BlurLayer" .. idx,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Active = false,
				Visible = (not lowPerfMode) or spec.Lite,
				ZIndex = 0,
				Parent = BlurGlowHost,
			})
			local corner = Create("UICorner", {
				CornerRadius = UDim.new(0, baseCornerRadius),
				Parent = layer,
			})
			local stroke = Create("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Thickness = spec.Thickness,
				Transparency = skipIntro and spec.BaseAlpha or 1,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				LineJoinMode = Enum.LineJoinMode.Round,
				Parent = layer,
			})
			local grad = Create("UIGradient", {
				Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary),
				Rotation = 35,
				Parent = stroke,
			})
			table.insert(blurGlowLayers, {
				Frame = layer,
				Corner = corner,
				Stroke = stroke,
				Grad = grad,
				BaseAlpha = spec.BaseAlpha,
				Lite = spec.Lite,
			})
		end
		OnThemeUpdate(function()
			local tri = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
			for _, entry in ipairs(blurGlowLayers) do
				entry.Grad.Color = tri
			end
		end)
		ApplyBlurGlow = function(mode, animate)
			for _, entry in ipairs(blurGlowLayers) do
				local targetAlpha = entry.BaseAlpha
				if mode == "hidden" then
					targetAlpha = 1
				elseif mode == "drag" then
					targetAlpha = math.max(0.84, entry.BaseAlpha - 0.025)
				end
				if animate then
					Tween(entry.Stroke, mode == "hidden" and Easing.WindowOut or Easing.Fast, { Transparency = targetAlpha })
				else
					entry.Stroke.Transparency = targetAlpha
				end
			end
		end
	end
	local MainCorner = Create("UICorner", {
		CornerRadius = UDim.new(0, baseCornerRadius),
		Parent = MainFrame,
	})
	local MainStroke = Create("UIStroke", {
		Color = Color3.new(1, 1, 1),
		Thickness = 1.4,
		Transparency = 0.18,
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
		Tween(WindowScale, Easing.WindowIn, { Scale = userUIScale })
		Tween(ClipGroup, Easing.Smooth, { GroupTransparency = 0 })
	end

	local Sidebar = Create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, 200, 1, 0),
		BackgroundColor3 = ActiveTheme.SidebarBg,
		BackgroundTransparency = math.clamp(baseGlassAlpha * 0.42 + 0.06, 0.08, 0.38),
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
		RegisterCustomizableGradient(SidebarDividerGrad)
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
			Tween(btnScale, Easing.Hover, { Scale = 1.03 })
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
			btnScale.Scale = 0.94
			Tween(btnScale, Easing.Release, { Scale = 1 })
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

	local BrandTitleLabel = Create("TextLabel", {
		Size = UDim2.new(1, -44, 0, 17),
		Position = UDim2.fromOffset(40, 5),
		BackgroundTransparency = 1,
		RichText = true,
		Text = FormatBrandTitle(windowTitle, ActiveTheme.Accent),
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.None,
		TextColor3 = StaticColors.TextPrimary,
		Parent = BrandHeader,
	}, {
		Create("UITextSizeConstraint", { MaxTextSize = 14, MinTextSize = 9 }),
	})
	OnThemeUpdate(function()
		BrandTitleLabel.Text = FormatBrandTitle(windowTitle, ActiveTheme.Accent)
	end)

	telemetry.brandSubtitleLabel = Create("TextLabel", {
		Size = UDim2.new(1, -44, 0, 14),
		Position = UDim2.fromOffset(40, 23),
		BackgroundTransparency = 1,
		Text = windowSubtitle or brandVersion,
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = StaticColors.TextSecondary,
		Parent = BrandHeader,
	})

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
		Image = Assets.Avatar,
		ScaleType = Enum.ScaleType.Crop,
		Parent = UserFooter,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		Create("UIStroke", { Color = ActiveTheme.BorderLight, Thickness = 1, Transparency = 0.4 }),
	})

	task.spawn(function()
		if not Players or GetPlayerUserId() <= 0 then
			return
		end
		local ok, thumbnail = pcall(function()
			return Players:GetUserThumbnailAsync(GetPlayerUserId(), Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok and thumbnail and Avatar.Parent then
			Avatar.Image = thumbnail
		end
	end)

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
		DiscordBtn.InputBegan:Connect(function(input)
			if IsPointerDown(input) then
				ClaimPointer(input)
			end
		end)
		DiscordBtn.MouseEnter:Connect(function()
			Tween(DiscordBtn, Easing.Fast, { BackgroundTransparency = 0.56 })
			Tween(DiscordStroke, Easing.Fast, { Transparency = 0.15 })
			Tween(DiscordScale, Easing.Hover, { Scale = 1.02 })
		end)
		DiscordBtn.MouseLeave:Connect(function()
			Tween(DiscordBtn, Easing.Fast, { BackgroundTransparency = 0.72 })
			Tween(DiscordStroke, Easing.Fast, { Transparency = 0.42 })
			Tween(DiscordScale, Easing.Fast, { Scale = 1 })
		end)
		local discordResetSeq = 0
		DiscordBtn.Activated:Connect(function()
			DiscordScale.Scale = 0.93
			Tween(DiscordScale, Easing.Release, { Scale = 1 })
			local copied = CopyToClipboard(discordUrl)
			local opened = OpenDiscord(discordUrl)
			discordResetSeq += 1
			local mySeq = discordResetSeq
			if copied then
				DiscordLbl.Text = "Copied!"
			elseif opened then
				DiscordLbl.Text = "Opening..."
			else
				DiscordLbl.Text = "Failed"
			end
			Tween(DiscordStroke, Easing.Fast, {
				Color = (copied or opened) and StaticColors.OnlineGreen or StaticColors.BadRed,
				Transparency = 0.1,
			})
			task.delay(1.5, function()
				if mySeq == discordResetSeq and DiscordLbl.Parent then
					DiscordLbl.Text = "Discord"
					Tween(DiscordStroke, Easing.Fast, { Color = Color3.fromRGB(132, 144, 255), Transparency = 0.42 })
				end
			end)
			local notifyTitle = "Discord"
			local notifyText = discordUrl
			if copied and opened then
				notifyText = "Link copied & opening in Discord: " .. discordUrl
			elseif copied then
				notifyTitle = "Discord Copied"
				notifyText = discordUrl
			elseif opened then
				notifyText = "Opening invite in Discord: " .. discordUrl
			else
				notifyText = "Clipboard & Discord RPC unavailable: " .. discordUrl
			end
			Window:Notify({
				Title = notifyTitle,
				Text = notifyText,
				Duration = (copied and not opened) and 3 or 3.5,
			})
		end)
	end

	local searchExpanded = false
	local SearchToggleBtn = Create("TextButton", {
		Name = "SearchToggleBtn",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -162, 0.5, 0),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = ActiveTheme.ElementBg,
		BackgroundTransparency = 0.42,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Parent = TopBar,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
	})
	local SearchBox = Create("Frame", {
		Name = "SearchBox",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -162, 0.5, 0),
		Size = UDim2.fromOffset(172, 26),
		BackgroundColor3 = ActiveTheme.ElementBg,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Visible = false,
		Parent = TopBar,
	}, {
		Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
	})
	local SearchInput
	local SetSearchExpanded
	local UpdateTopBarLayout
	do
		local ToggleStroke = Create("UIStroke", {
			Color = ActiveTheme.Border,
			Thickness = 1,
			Transparency = 0.42,
			Parent = SearchToggleBtn,
		})
		local ToggleIcon = CreateVectorIcon(SearchToggleBtn, "search", ActiveTheme.Accent)
		ToggleIcon.Root.Position = UDim2.fromScale(0.5, 0.5)
		ToggleIcon.Root.Size = UDim2.fromOffset(13, 13)

		local SearchStroke = Create("UIStroke", {
			Color = ActiveTheme.Accent,
			Thickness = 1.2,
			Transparency = 0.2,
			Parent = SearchBox,
		})
		local SearchIcon = CreateVectorIcon(SearchBox, "search", ActiveTheme.Accent)
		SearchIcon.Root.Position = UDim2.new(0, 13, 0.5, 0)
		SearchIcon.Root.Size = UDim2.fromOffset(13, 13)
		SearchInput = Create("TextBox", {
			Size = UDim2.new(1, -50, 1, 0),
			Position = UDim2.fromOffset(27, 0),
			BackgroundTransparency = 1,
			Text = "",
			PlaceholderText = "Search...",
			PlaceholderColor3 = StaticColors.TextMuted,
			Font = Enum.Font.Gotham,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ClipsDescendants = true,
			TextColor3 = StaticColors.TextPrimary,
			Parent = SearchBox,
		})
		local ClearSearchBtn = Create("TextButton", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -4, 0.5, 0),
			Size = UDim2.fromOffset(18, 18),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Visible = true,
			ZIndex = 3,
			Parent = SearchBox,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
		})
		local ClearIcon = CreateVectorIcon(ClearSearchBtn, "x", StaticColors.TextMuted)
		ClearIcon.Root.Position = UDim2.fromScale(0.5, 0.5)
		ClearIcon.Root.Size = UDim2.fromOffset(11, 11)

		SetSearchExpanded = function(open, autoFocus)
			local nextOpen = open == true
			searchExpanded = nextOpen
			if not nextOpen then
				SearchInput.Text = ""
				if SearchInput:IsFocused() then
					SearchInput:ReleaseFocus()
				end
			end
			if UpdateTopBarLayout then
				UpdateTopBarLayout(true)
			end
			if nextOpen and autoFocus then
				task.defer(function()
					if searchExpanded and SearchBox.Visible and SearchInput.Parent then
						SearchInput:CaptureFocus()
					end
				end)
			end
		end

		SearchToggleBtn.InputBegan:Connect(function(input)
			if IsPointerDown(input) then
				ClaimPointer(input)
			end
		end)
		SearchToggleBtn.MouseEnter:Connect(function()
			Tween(SearchToggleBtn, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementHover, BackgroundTransparency = 0.2 })
			Tween(ToggleStroke, Easing.Fast, { Color = ActiveTheme.Accent, Transparency = 0.22 })
			Tween(ToggleIcon.Scale, Easing.Hover, { Scale = 1.08 })
		end)
		SearchToggleBtn.MouseLeave:Connect(function()
			Tween(SearchToggleBtn, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg, BackgroundTransparency = 0.42 })
			Tween(ToggleStroke, Easing.Fast, { Color = ActiveTheme.Border, Transparency = 0.42 })
			Tween(ToggleIcon.Scale, Easing.Fast, { Scale = 1 })
		end)
		SearchToggleBtn.Activated:Connect(function()
			SetSearchExpanded(true, true)
		end)

		ClearSearchBtn.InputBegan:Connect(function(input)
			if IsPointerDown(input) then
				ClaimPointer(input)
			end
		end)
		ClearSearchBtn.MouseEnter:Connect(function()
			ClearIcon.SetColor(StaticColors.TextPrimary, true)
			Tween(ClearSearchBtn, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementHover, BackgroundTransparency = 0.2 })
		end)
		ClearSearchBtn.MouseLeave:Connect(function()
			ClearIcon.SetColor(StaticColors.TextMuted, true)
			Tween(ClearSearchBtn, Easing.Fast, { BackgroundTransparency = 1 })
		end)
		ClearSearchBtn.Activated:Connect(function()
			if SearchInput.Text ~= "" then
				SearchInput.Text = ""
				SearchInput:CaptureFocus()
			else
				SetSearchExpanded(false, false)
			end
		end)
		SearchInput.InputBegan:Connect(function(input)
			if IsPointerDown(input) then
				ClaimPointer(input)
			end
		end)
		SearchInput.Focused:Connect(function()
			Tween(SearchStroke, Easing.Fast, { Color = ActiveTheme.Accent, Transparency = 0.08 })
			SearchIcon.SetColor(ActiveTheme.Accent, true)
			Tween(SearchIcon.Scale, Easing.Hover, { Scale = 1.08 })
		end)
		SearchInput.FocusLost:Connect(function()
			Tween(SearchStroke, Easing.Fast, { Color = ActiveTheme.Accent, Transparency = 0.28 })
			Tween(SearchIcon.Scale, Easing.Fast, { Scale = 1 })
		end)
		SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
			if SearchInput:IsFocused() then
				SearchIcon.Scale.Scale = 1.2
				Tween(SearchIcon.Scale, Easing.Hover, { Scale = 1.08 })
				SearchStroke.Transparency = 0.02
				Tween(SearchStroke, Easing.Fast, { Transparency = 0.1 })
			end
		end)
		OnThemeUpdate(function()
			Tween(SearchToggleBtn, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg })
			Tween(ToggleStroke, Easing.Fast, { Color = ActiveTheme.Border })
			ToggleIcon.SetColor(ActiveTheme.Accent, true)
			Tween(SearchBox, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg })
			Tween(SearchStroke, Easing.Fast, { Color = ActiveTheme.Accent })
			SearchIcon.SetColor(ActiveTheme.Accent, true)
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

	UpdateTopBarLayout = function(animate, compactOverride)
		local isCompact = compactOverride
		if isCompact == nil then
			isCompact = lastCompactState == true
		end
		local canSearch = not isMinimized
		local showExpanded = canSearch and searchExpanded
		local statsVisible = StatsPill.Visible and (not isCompact)
		local rawStatsW = StatsPill.AbsoluteSize.X
		local scaledStatsW = rawStatsW > 0 and (rawStatsW / math.max(0.01, userUIScale)) or 142
		local statsWidth = statsVisible and math.max(142, math.ceil(scaledStatsW)) or 0
		local searchRight = statsVisible and (statsWidth + 20) or 12
		local rawContentW = ContentArea.AbsoluteSize.X
		local contentW = rawContentW > 0 and (rawContentW / math.max(0.01, userUIScale)) or 579
		local maxSearchW = math.max(96, contentW - searchRight - (isCompact and 60 or 100))
		local searchWidth = math.clamp(176, 96, maxSearchW)
		local reservedSearchW = showExpanded and searchWidth or (canSearch and 26 or 0)
		local topBarLeftSub = 16 + 12 + (statsVisible and (statsWidth + 8) or 0) + (canSearch and (reservedSearchW + 8) or 0)
		SearchToggleBtn.Visible = canSearch and not showExpanded
		SearchBox.Visible = showExpanded
		if animate then
			Tween(SearchToggleBtn, Easing.Smooth, {
				Position = UDim2.new(1, -searchRight, 0.5, 0),
			})
			Tween(SearchBox, Easing.Smooth, {
				Position = UDim2.new(1, -searchRight, 0.5, 0),
				Size = UDim2.fromOffset(searchWidth, 26),
			})
			Tween(TopBarLeft, Easing.Smooth, {
				Size = UDim2.new(1, -topBarLeftSub, 1, 0),
			})
		else
			SearchToggleBtn.Position = UDim2.new(1, -searchRight, 0.5, 0)
			SearchBox.Position = UDim2.new(1, -searchRight, 0.5, 0)
			SearchBox.Size = UDim2.fromOffset(searchWidth, 26)
			TopBarLeft.Size = UDim2.new(1, -topBarLeftSub, 1, 0)
		end
	end
	StatsPill:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if StatsPill.Visible then
			UpdateTopBarLayout(false)
		end
	end)
	StatsPill:GetPropertyChangedSignal("Visible"):Connect(function()
		UpdateTopBarLayout(true)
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
	local SelectTab
	local searchResultsOpen = false
	local SearchResultsFrame
	local CloseSearchResults

	local function AddSearchEntry(spec)
		local title = tostring(spec.Title or "")
		local tabTitle = tostring(spec.TabName or "")
		local secTitle = tostring(spec.SectionTitle or "")
		local kind = tostring(spec.Kind or "Item")
		local desc = spec.Description and tostring(spec.Description) or ""
		local extra = spec.Extra and tostring(spec.Extra) or ""
		local parts = { title, tabTitle, secTitle, kind }
		if desc ~= "" then
			table.insert(parts, desc)
		end
		if extra ~= "" then
			table.insert(parts, extra)
		end
		table.insert(searchableEntries, {
			Element = spec.Element,
			Title = title,
			TitleLower = NormalizeSearchText(title),
			Kind = kind,
			TabName = tabTitle,
			TabNameLower = NormalizeSearchText(tabTitle),
			SectionTitle = secTitle,
			SectionTitleLower = NormalizeSearchText(secTitle),
			TabSection = spec.TabSection,
			Description = desc,
			SearchKey = NormalizeSearchText(table.concat(parts, " ")),
			ExpandFn = spec.ExpandFn,
			ScrollTarget = spec.ScrollTarget,
			HighlightTarget = spec.HighlightTarget or spec.Element,
			IsTab = spec.IsTab == true,
			Order = #searchableEntries + 1,
		})
	end

	do
		local maxRenderedResults = 24
		local currentResults = {}
		local activeHighlightConn = nil
		local activeHighlightBox = nil
		local highlightSeq = 0

		SearchResultsFrame = Create("Frame", {
			Name = "SearchResults",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -12, 0, 48),
			Size = UDim2.fromOffset(316, 0),
			BackgroundColor3 = ActiveTheme.CardBg,
			BackgroundTransparency = 0.06,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Visible = false,
			ZIndex = 45,
			Parent = ContentArea,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
		})
		local ResultsStroke = Create("UIStroke", {
			Color = ActiveTheme.BorderLight,
			Thickness = 1,
			Transparency = 0.3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = SearchResultsFrame,
		})
		local ResultsHeader = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundTransparency = 1,
			ZIndex = 46,
			Parent = SearchResultsFrame,
		})
		local ResultsCountLabel = Create("TextLabel", {
			Position = UDim2.fromOffset(11, 0),
			Size = UDim2.new(1, -108, 1, 0),
			BackgroundTransparency = 1,
			Text = "0 results",
			Font = Enum.Font.GothamMedium,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextColor3 = StaticColors.TextSecondary,
			ZIndex = 46,
			Parent = ResultsHeader,
		})
		local ResultsHintLabel = Create("TextLabel", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -11, 0, 0),
			Size = UDim2.fromOffset(90, 26),
			BackgroundTransparency = 1,
			Text = "Enter · Esc",
			Font = Enum.Font.Gotham,
			TextSize = 9,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextColor3 = StaticColors.TextMuted,
			ZIndex = 46,
			Parent = ResultsHeader,
		})
		local ResultsDivider = Create("Frame", {
			Position = UDim2.fromOffset(0, 26),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = ActiveTheme.Border,
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			ZIndex = 46,
			Parent = SearchResultsFrame,
		})
		local ResultsScroll = Create("ScrollingFrame", {
			Position = UDim2.fromOffset(0, 27),
			Size = UDim2.new(1, 0, 1, -27),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = ActiveTheme.BorderLight,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			ZIndex = 46,
			Parent = SearchResultsFrame,
		}, {
			Create("UIPadding", {
				PaddingTop = UDim.new(0, 5),
				PaddingBottom = UDim.new(0, 6),
				PaddingLeft = UDim.new(0, 6),
				PaddingRight = UDim.new(0, 6),
			}),
			Create("UIListLayout", {
				Padding = UDim.new(0, 4),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})
		SearchResultsFrame.InputBegan:Connect(function(input)
			if IsPointerDown(input) then
				ClaimPointer(input)
			end
		end)
		ResultsScroll.InputBegan:Connect(function(input)
			if IsPointerDown(input) then
				ClaimPointer(input)
			end
		end)
		OnThemeUpdate(function()
			SearchResultsFrame.BackgroundColor3 = ActiveTheme.CardBg
			ResultsStroke.Color = ActiveTheme.BorderLight
			ResultsDivider.BackgroundColor3 = ActiveTheme.Border
			ResultsScroll.ScrollBarImageColor3 = ActiveTheme.BorderLight
		end)

		local function ClearResultRows()
			for _, child in ipairs(ResultsScroll:GetChildren()) do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end
		end

		local function ClearHighlight()
			if activeHighlightConn then
				activeHighlightConn:Disconnect()
				activeHighlightConn = nil
			end
			if activeHighlightBox then
				activeHighlightBox:Destroy()
				activeHighlightBox = nil
			end
		end

		local function PulseSearchTarget(entry)
			local target = entry.HighlightTarget
			if not target or not target.Parent then
				return
			end
			local host = entry.IsTab and ClipGroup or PagesContainer
			if not host or not host.Parent then
				return
			end
			ClearHighlight()
			highlightSeq += 1
			local mySeq = highlightSeq
			local box = Create("Frame", {
				Name = "SearchHighlight",
				BackgroundColor3 = ActiveTheme.Accent,
				BackgroundTransparency = 0.80,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 25,
				Parent = host,
			}, {
				Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
			})
			local stroke = Create("UIStroke", {
				Color = ActiveTheme.Accent,
				Thickness = 1.6,
				Transparency = 0.08,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Parent = box,
			})
			activeHighlightBox = box

			local function SyncBounds()
				if not target.Parent or not host.Parent or not box.Parent then
					ClearHighlight()
					return
				end
				local s = math.max(0.01, userUIScale)
				local relX = (target.AbsolutePosition.X - host.AbsolutePosition.X) / s
				local relY = (target.AbsolutePosition.Y - host.AbsolutePosition.Y) / s
				local relW = target.AbsoluteSize.X / s
				local relH = target.AbsoluteSize.Y / s
				if entry.IsTab and TabList.Parent then
					box.Visible = (target.AbsolutePosition.Y + target.AbsoluteSize.Y > TabList.AbsolutePosition.Y) and (target.AbsolutePosition.Y < TabList.AbsolutePosition.Y + TabList.AbsoluteSize.Y)
				else
					box.Visible = true
				end
				box.Position = UDim2.fromOffset(relX - 2, relY - 2)
				box.Size = UDim2.fromOffset(relW + 4, relH + 4)
			end
			SyncBounds()
			if RunService then
				activeHighlightConn = RunService.RenderStepped:Connect(SyncBounds)
			end

			task.delay(0.35, function()
				if mySeq ~= highlightSeq or not box.Parent then
					return
				end
				local fade = Tween(box, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
				Tween(stroke, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 })
				fade.Completed:Once(function()
					if mySeq == highlightSeq then
						ClearHighlight()
					end
				end)
			end)
		end

		CloseSearchResults = function()
			if not searchResultsOpen then
				return
			end
			searchResultsOpen = false
			SearchResultsFrame.Visible = false
		end

		local function GetDropdownWidth()
			local rawW = ContentArea.AbsoluteSize.X
			if rawW > 0 then
				local unscaledW = rawW / math.max(0.01, userUIScale)
				return math.clamp(320, 220, math.max(220, math.floor(unscaledW - 24)))
			end
			return 316
		end

		local function JumpToSearchEntry(entry)
			if not entry then
				return
			end
			CloseSearchResults()
			if SetSearchExpanded then
				SetSearchExpanded(false, false)
			elseif SearchInput:IsFocused() then
				SearchInput:ReleaseFocus()
			end
			if entry.TabSection and type(entry.TabSection.Expand) == "function" then
				entry.TabSection:Expand(true)
			end
			if entry.TabName ~= "" and SelectTab then
				SelectTab(entry.TabName)
			end
			if entry.ExpandFn then
				entry.ExpandFn(true)
			end
			task.spawn(function()
				if RunService then
					RunService.Heartbeat:Wait()
					RunService.Heartbeat:Wait()
				else
					task.wait(0.05)
				end
				local page = entry.ScrollTarget
				local target = entry.HighlightTarget
				if not entry.IsTab and page and page.Parent and target and target.Parent then
					local s = math.max(0.01, userUIScale)
					local elemTop = ((target.AbsolutePosition.Y - page.AbsolutePosition.Y) / s) + page.CanvasPosition.Y
					local pageH = page.AbsoluteSize.Y / s
					local targetH = target.AbsoluteSize.Y / s
					local desiredY = math.max(0, elemTop - math.max(20, (pageH - targetH) * 0.3))
					local maxY = math.max(0, (page.AbsoluteCanvasSize.Y - page.AbsoluteSize.Y) / s)
					desiredY = math.min(desiredY, maxY)
					Tween(page, Easing.Smooth, { CanvasPosition = Vector2.new(0, desiredY) })
				end
				PulseSearchTarget(entry)
			end)
		end

		local function RenderSearchResults()
			local rawText = SearchInput.Text
			local query = NormalizeSearchText(rawText)
			if query == "" or isMinimized or not isWindowOpen then
				currentResults = {}
				ClearResultRows()
				CloseSearchResults()
				return
			end

			local terms = SplitSearchTerms(query)
			local matched = {}
			for _, entry in ipairs(searchableEntries) do
				if entry.Element and entry.Element.Parent ~= nil then
					local score = ScoreSearchEntry(entry, query, terms)
					if score ~= nil then
						table.insert(matched, { Entry = entry, Score = score })
					end
				end
			end

			table.sort(matched, function(a, b)
				if a.Score ~= b.Score then
					return a.Score > b.Score
				end
				return a.Entry.Order < b.Entry.Order
			end)

			currentResults = matched
			ClearResultRows()
			ResultsScroll.CanvasPosition = Vector2.new(0, 0)

			local total = #matched
			local dropW = GetDropdownWidth()
			if total == 0 then
				ResultsCountLabel.Text = "No results"
				ResultsHintLabel.Visible = false
				local EmptyState = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 62),
					BackgroundTransparency = 1,
					ZIndex = 47,
					Parent = ResultsScroll,
				})
				Create("TextLabel", {
					Position = UDim2.fromOffset(0, 12),
					Size = UDim2.new(1, 0, 0, 18),
					BackgroundTransparency = 1,
					Text = "Nothing found",
					Font = Enum.Font.GothamMedium,
					TextSize = 12,
					TextColor3 = StaticColors.TextSecondary,
					ZIndex = 47,
					Parent = EmptyState,
				})
				Create("TextLabel", {
					Position = UDim2.fromOffset(0, 31),
					Size = UDim2.new(1, 0, 0, 15),
					BackgroundTransparency = 1,
					Text = "Try another keyword or tab name",
					Font = Enum.Font.Gotham,
					TextSize = 10,
					TextColor3 = StaticColors.TextMuted,
					ZIndex = 47,
					Parent = EmptyState,
				})
				SearchResultsFrame.Size = UDim2.fromOffset(dropW, 100)
			else
				local showCount = math.min(total, maxRenderedResults)
				if total > showCount then
					ResultsCountLabel.Text = string.format("%d of %d results", showCount, total)
				elseif total == 1 then
					ResultsCountLabel.Text = "1 result"
				else
					ResultsCountLabel.Text = string.format("%d results", total)
				end
				ResultsHintLabel.Visible = true

				for i = 1, showCount do
					local entry = matched[i].Entry
					local isTop = i == 1
					local subParts = {}
					if entry.TabName ~= "" then
						table.insert(subParts, entry.TabName)
					end
					if entry.SectionTitle ~= "" and entry.SectionTitle ~= entry.TabName and not entry.IsTab then
						table.insert(subParts, entry.SectionTitle)
					end
					local subtitle = table.concat(subParts, " › ")
					if entry.Description ~= "" and #subtitle < 34 then
						subtitle = (subtitle ~= "" and (subtitle .. "  ·  ") or "") .. entry.Description
					end
					if subtitle == "" then
						subtitle = entry.Kind
					end

					local RowBtn = Create("TextButton", {
						LayoutOrder = i,
						Size = UDim2.new(1, 0, 0, 40),
						BackgroundColor3 = isTop and ActiveTheme.ElementHover or ActiveTheme.ElementBg,
						BackgroundTransparency = isTop and 0.32 or 0.62,
						Text = "",
						AutoButtonColor = false,
						BorderSizePixel = 0,
						ClipsDescendants = true,
						ZIndex = 47,
						Parent = ResultsScroll,
					}, {
						Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
					})
					local RowStroke = Create("UIStroke", {
						Color = isTop and ActiveTheme.Accent or ActiveTheme.Border,
						Thickness = 1,
						Transparency = isTop and 0.45 or 0.72,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Parent = RowBtn,
					})
					Create("TextLabel", {
						Position = UDim2.fromOffset(10, 5),
						Size = UDim2.new(1, -76, 0, 16),
						BackgroundTransparency = 1,
						Text = entry.Title,
						Font = Enum.Font.GothamMedium,
						TextSize = 12,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextColor3 = StaticColors.TextPrimary,
						ZIndex = 48,
						Parent = RowBtn,
					})
					Create("TextLabel", {
						Position = UDim2.fromOffset(10, 21),
						Size = UDim2.new(1, -76, 0, 14),
						BackgroundTransparency = 1,
						Text = subtitle,
						Font = Enum.Font.Gotham,
						TextSize = 10,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextColor3 = StaticColors.TextMuted,
						ZIndex = 48,
						Parent = RowBtn,
					})
					local KindPill = Create("Frame", {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -8, 0.5, 0),
						Size = UDim2.fromOffset(56, 18),
						BackgroundColor3 = ActiveTheme.CardBg,
						BackgroundTransparency = 0.15,
						BorderSizePixel = 0,
						ZIndex = 48,
						Parent = RowBtn,
					}, {
						Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
					})
					Create("TextLabel", {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Text = entry.Kind,
						Font = Enum.Font.GothamMedium,
						TextSize = 9,
						TextColor3 = isTop and ActiveTheme.Accent or StaticColors.TextSecondary,
						ZIndex = 49,
						Parent = KindPill,
					})

					RowBtn.InputBegan:Connect(function(input)
						if IsPointerDown(input) then
							ClaimPointer(input)
						end
					end)
					RowBtn.MouseEnter:Connect(function()
						Tween(RowBtn, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementHover, BackgroundTransparency = 0.16 })
						Tween(RowStroke, Easing.Fast, { Color = ActiveTheme.Accent, Transparency = 0.3 })
					end)
					RowBtn.MouseLeave:Connect(function()
						Tween(RowBtn, Easing.Fast, {
							BackgroundColor3 = isTop and ActiveTheme.ElementHover or ActiveTheme.ElementBg,
							BackgroundTransparency = isTop and 0.32 or 0.62,
						})
						Tween(RowStroke, Easing.Fast, {
							Color = isTop and ActiveTheme.Accent or ActiveTheme.Border,
							Transparency = isTop and 0.45 or 0.72,
						})
					end)
					RowBtn.Activated:Connect(function()
						JumpToSearchEntry(entry)
					end)
				end

				local bodyH = (showCount * 40) + (math.max(0, showCount - 1) * 4) + 11
				local totalH = math.min(276, 27 + bodyH)
				SearchResultsFrame.Size = UDim2.fromOffset(dropW, totalH)
			end

			searchResultsOpen = true
			SearchResultsFrame.Visible = true
		end

		SearchInput:GetPropertyChangedSignal("Text"):Connect(RenderSearchResults)
		SearchInput.Focused:Connect(function()
			if NormalizeSearchText(SearchInput.Text) ~= "" then
				RenderSearchResults()
			end
		end)
		SearchInput.FocusLost:Connect(function(enterPressed)
			if enterPressed and #currentResults > 0 then
				JumpToSearchEntry(currentResults[1].Entry)
			end
		end)
	end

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

	local tabs = {}
	local sidebarSectionOrder = 0
	local sidebarTabOrder = 0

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
			task.wait(telemetry.sampleInterval)
			if not alive then
				break
			end

			local now = os.clock()
			local elapsed = math.max(0.1, now - telemetry.lastSampleTime)
			currentFPS = math.max(1, math.round(telemetry.frameCount / elapsed))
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

			if isWindowOpen and not isMinimized and activeTabName == homeTabName then
				if telemetry.onLiveFps then
					telemetry.onLiveFps(currentFPS)
				end
				FlushTelemetry(now)
			end
		end
	end)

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

		if telemetry.discordBtn then
			telemetry.discordBtn.Visible = not isCompact
		end
		if (isCompact or isMinimized) then
			if CloseSearchResults then
				CloseSearchResults()
			end
			if searchExpanded and SetSearchExpanded then
				SetSearchExpanded(false, false)
			end
		end
		if UpdateTopBarLayout then
			UpdateTopBarLayout(animate, isCompact)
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

		if not visible then
			if CloseSearchResults then
				CloseSearchResults()
			end
			ApplyBlurGlow("hidden", true)
			Tween(WindowScale, Easing.WindowOut, { Scale = 0.94 * userUIScale })
			local fadeOut = Tween(ClipGroup, Easing.WindowOut, { GroupTransparency = 1 })
			fadeOut.Completed:Once(function()
				if not isWindowOpen then
					MainFrame.Visible = false
				end
			end)
			CircleToggleBtn.Visible = true
			CircleScale.Scale = 0.82
			Tween(CircleScale, Easing.Pop, { Scale = 1 })
			return
		end

		MainFrame.Visible = true
		WindowScale.Scale = 0.94 * userUIScale
		ClipGroup.GroupTransparency = 1
		ApplyBlurGlow("hidden", false)
		ApplyBlurGlow("normal", true)
		Tween(WindowScale, Easing.WindowIn, { Scale = userUIScale })
		Tween(ClipGroup, Easing.WindowIn, { GroupTransparency = 0 })
		if activeTabName == homeTabName then
			FlushTelemetry()
		end
		if not IsTouchDevice then
			CircleToggleBtn.Visible = false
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
				Tween(CircleScale, Easing.Release, { Scale = 1 })
			end, true)
		end)
		CircleToggleBtn.Activated:Connect(function()
			if not moved then
				CircleScale.Scale = 0.86
				Tween(CircleScale, Easing.Release, { Scale = 1 })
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

		StartPointerDrag(input, function(moveInput)
			if claimedInput == input or UserInputService:GetFocusedTextBox() ~= nil then
				if draggingWindow then
					Tween(MainStroke, Easing.Fast, { Transparency = 0.18 })
					ApplyBlurGlow("normal", true)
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
				Tween(MainStroke, Easing.Fast, { Transparency = 0.10 })
				ApplyBlurGlow("drag", true)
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
				Tween(MainStroke, Easing.Fast, { Transparency = 0.18 })
				ApplyBlurGlow("normal", true)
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
		Tween(MainStroke, Easing.Fast, { Transparency = 0.10 })
		ApplyBlurGlow("drag", true)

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
			Tween(MainStroke, Easing.Fast, { Transparency = 0.18 })
			ApplyBlurGlow("normal", true)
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
			if (searchResultsOpen or searchExpanded)
				and not IsInsideGuiObject(SearchBox, input.Position)
				and not IsInsideGuiObject(SearchToggleBtn, input.Position)
				and not IsInsideGuiObject(SearchResultsFrame, input.Position) then
				CloseSearchResults()
				if SetSearchExpanded then
					SetSearchExpanded(false, false)
				end
			end
			if isWindowOpen and MainFrame.Visible and IsInsideGuiObject(MainFrame, input.Position) then
				if not ((not isMinimized and ResizeHandle.Visible and IsInsideGuiObject(ResizeHandle, input.Position))
					or (WatermarkFrame.Visible and IsInsideGuiObject(WatermarkFrame, input.Position))
					or (KeybindListFrame.Visible and IsInsideGuiObject(KeybindListFrame, input.Position))
					or (CircleToggleBtn.Visible and IsInsideGuiObject(CircleToggleBtn, input.Position))
					or (SearchResultsFrame.Visible and IsInsideGuiObject(SearchResultsFrame, input.Position))
					or IsInsideGuiObject(SearchBox, input.Position)
					or IsInsideGuiObject(SearchToggleBtn, input.Position)) then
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
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.Escape and (searchResultsOpen or searchExpanded) then
			CloseSearchResults()
			if SetSearchExpanded then
				SetSearchExpanded(false, false)
			end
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

	local function IsReservedConfigName(name)
		return type(name) ~= "string" or name == "" or string.lower(name) == "weao-status"
	end

	local function SanitizeConfigName(raw)
		if type(raw) ~= "string" then
			return ""
		end
		local cleaned = string.gsub(raw, '[/\\:%*%?"<>|]', "")
		cleaned = string.gsub(cleaned, "^%s+", "")
		cleaned = string.gsub(cleaned, "%s+$", "")
		if string.lower(cleaned) == "weao-status" then
			return ""
		end
		return string.sub(cleaned, 1, 48)
	end

	local function LoadConfigsFromStorage()
		local attr = LocalPlayer and LocalPlayer:GetAttribute("Monterey_ConfigsJSON") or nil
		if type(attr) == "string" and attr ~= "" then
			local ok, decoded = pcall(function()
				return HttpService:JSONDecode(attr)
			end)
			if ok and type(decoded) == "table" then
				for cfgKey, cfgVal in pairs(decoded) do
					if not IsReservedConfigName(cfgKey) and type(cfgVal) == "table" then
						SavedConfigs[cfgKey] = cfgVal
					end
				end
			end
		end
		if type(env.isfolder) == "function" and type(env.listfiles) == "function" and type(env.readfile) == "function" then
			pcall(function()
				if env.isfolder(ConfigFolderPath) then
					for _, path in ipairs(env.listfiles(ConfigFolderPath)) do
						if string.sub(path, -5) == ".json" then
							local name = string.match(path, "([^/\\]+)%.json$")
							if name and not IsReservedConfigName(name) then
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
				LocalPlayer:SetAttribute("Monterey_ConfigsJSON", encoded)
			end
		end
	end

	function Window:SaveConfig(name)
		local cleanName = SanitizeConfigName(name)
		if cleanName == "" then
			cleanName = "default"
		end
		local payload = {}
		for flag, item in pairs(ConfigRegistry) do
			payload[flag] = SerializeValue(item.Get())
		end
		SavedConfigs[cleanName] = payload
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
				env.writefile(ConfigFolderPath .. "/" .. cleanName .. ".json", HttpService:JSONEncode(payload))
			end)
		end
		return cleanName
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

	function Window:ExportConfig(configName)
		local cleanName = SanitizeConfigName(configName)
		local payload = nil
		if cleanName ~= "" and type(SavedConfigs[cleanName]) == "table" then
			payload = SavedConfigs[cleanName]
		else
			payload = {}
			for flag, item in pairs(ConfigRegistry) do
				payload[flag] = SerializeValue(item.Get())
			end
			if cleanName == "" then
				cleanName = "shared"
			end
		end
		local envelope = {
			v = 1,
			n = cleanName,
			d = payload,
		}
		local okJson, json = pcall(function()
			return HttpService:JSONEncode(envelope)
		end)
		if not okJson or type(json) ~= "string" then
			return nil, "JSON encode failed"
		end
		return "PMCFG1:" .. Base64Encode(json), cleanName
	end

	function Window:ImportConfig(rawCode, saveAsName)
		if type(rawCode) ~= "string" then
			return false, "Empty share code"
		end
		local trimmed = string.gsub(rawCode, "^%s+", "")
		trimmed = string.gsub(trimmed, "%s+$", "")
		if trimmed == "" then
			return false, "Empty share code"
		end
		local jsonStr = trimmed
		if string.sub(trimmed, 1, 7) == "PMCFG1:" then
			local decoded = Base64Decode(string.sub(trimmed, 8))
			if not decoded then
				return false, "Invalid share code"
			end
			jsonStr = decoded
		end
		local okJson, decodedObj = pcall(function()
			return HttpService:JSONDecode(jsonStr)
		end)
		if not okJson or type(decodedObj) ~= "table" then
			return false, "Invalid config JSON"
		end
		local payload = decodedObj
		local embeddedName = nil
		if decodedObj.v == 1 and type(decodedObj.d) == "table" then
			payload = decodedObj.d
			embeddedName = SanitizeConfigName(decodedObj.n)
		end
		local applied = 0
		for flag, raw in pairs(payload) do
			local item = ConfigRegistry[flag]
			if item and item.Set then
				local okSet = pcall(function()
					item.Set(DeserializeValue(raw))
				end)
				if okSet then
					applied += 1
				end
			end
		end
		local targetName = SanitizeConfigName(saveAsName)
		if targetName == "" then
			targetName = (embeddedName and embeddedName ~= "") and embeddedName or "imported"
		end
		SavedConfigs[targetName] = payload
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
				env.writefile(ConfigFolderPath .. "/" .. targetName .. ".json", HttpService:JSONEncode(payload))
			end)
		end
		return true, applied, targetName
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
			if not IsReservedConfigName(k) then
				table.insert(list, k)
			end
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
		Sidebar.BackgroundTransparency = math.clamp(baseGlassAlpha * 0.42 + 0.06, 0.08, 0.38)
	end

	function Window:SetCornerRadius(px)
		local r = UDim.new(0, math.clamp(math.round(px), 4, 22))
		MainCorner.CornerRadius = r
		ClipCorner.CornerRadius = r
		for _, entry in ipairs(blurGlowLayers) do
			entry.Corner.CornerRadius = r
		end
	end

	function Window:SetPerformanceMode(enabled)
		lowPerfMode = enabled == true
		for _, entry in ipairs(blurGlowLayers) do
			if entry.Frame then
				entry.Frame.Visible = (not lowPerfMode) or entry.Lite
			end
		end
		if lowPerfMode then
			for _, entry in ipairs(shimmerEntries) do
				if entry.Grad and entry.Grad.Parent then
					entry.Grad.Offset = Vector2.zero
				end
			end
			for _, rayEntry in ipairs(rayEntries) do
				local rayObject = rayEntry.Obj
				if rayObject and rayObject.Parent then
					if rayEntry.IsGlow then
						rayObject.ImageTransparency = rayEntry.BaseAlpha
					else
						rayObject.Position = UDim2.fromScale(rayEntry.BaseX, 0.5)
						rayObject.BackgroundTransparency = rayEntry.BaseAlpha
					end
				end
			end
		end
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

	SelectTab = function(targetName)
		if activeTabName == targetName then
			return
		end
		local previousTabName = activeTabName
		activeTabName = targetName

		TopBarTitle.TextTransparency = 1
		TopBarTitle.Position = UDim2.fromOffset(10, 0)
		TopBarTitle.Text = targetName
		Tween(TopBarTitle, Easing.Glide, { TextTransparency = 0, Position = UDim2.fromOffset(16, 0) })

		for _, tab in ipairs(tabs) do
			if tab.Name == targetName then
				tab.Page.Visible = true
				tab.Host.Visible = true
				tab.Host.GroupTransparency = 1
				tab.Page.Position = UDim2.fromOffset(0, 12)
				Tween(tab.Page, Easing.PageIn, { Position = UDim2.fromOffset(0, 0) })
				Tween(tab.Host, Easing.PageIn, { GroupTransparency = 0 })
				if tab.Cards then
					for cardIndex, cardScale in ipairs(tab.Cards) do
						cardScale.Scale = 0.97
						task.delay((cardIndex - 1) * 0.025, function()
							if cardScale.Parent and activeTabName == targetName then
								Tween(cardScale, Easing.Release, { Scale = 1 })
							end
						end)
					end
				end
				Tween(tab.Button, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg, BackgroundTransparency = 0.18 })
				Tween(tab.BtnStroke, Easing.Fast, { Transparency = 0.35 })
				Tween(tab.Indicator, Easing.Glide, { Size = UDim2.fromOffset(3, 18), BackgroundTransparency = 0 })
				Tween(tab.Inner, Easing.Smooth, { Position = UDim2.fromOffset(6, 0) })
				Tween(tab.Label, Easing.Fast, { TextColor3 = StaticColors.TextPrimary })
				tab.IconCtrl.SetColor(ActiveTheme.Accent, true)
				tab.IconCtrl.Scale.Scale = 0.86
				Tween(tab.IconCtrl.Scale, Easing.Hover, { Scale = 1.06 })
			elseif tab.Name == previousTabName then
				local fadeOut = Tween(tab.Host, Easing.PageOut, { GroupTransparency = 1 })
				fadeOut.Completed:Once(function()
					if activeTabName ~= tab.Name then
						tab.Host.Visible = false
						tab.Page.Visible = false
					end
				end)
				Tween(tab.Button, Easing.Fast, { BackgroundTransparency = 0.62 })
				Tween(tab.BtnStroke, Easing.Fast, { Transparency = 0.86 })
				Tween(tab.Indicator, Easing.Fast, { Size = UDim2.fromOffset(3, 0), BackgroundTransparency = 1 })
				Tween(tab.Inner, Easing.Smooth, { Position = UDim2.fromOffset(0, 0) })
				Tween(tab.Label, Easing.Fast, { TextColor3 = StaticColors.TextSecondary })
				tab.IconCtrl.SetColor(StaticColors.TextSecondary, true)
				Tween(tab.IconCtrl.Scale, Easing.Fast, { Scale = 1 })
			else
				tab.Host.Visible = false
				tab.Host.GroupTransparency = 1
				tab.Page.Visible = false
				tab.Button.BackgroundTransparency = 0.62
				tab.BtnStroke.Transparency = 0.86
				tab.Indicator.Size = UDim2.fromOffset(3, 0)
				tab.Indicator.BackgroundTransparency = 1
				tab.Inner.Position = UDim2.fromOffset(0, 0)
				tab.Label.TextColor3 = StaticColors.TextSecondary
				tab.IconCtrl.SetColor(StaticColors.TextSecondary, false)
				tab.IconCtrl.Scale.Scale = 1
			end
		end

		if targetName == homeTabName then
			FlushTelemetry()
		end
	end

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
			local out = Tween(Toast, Easing.Exit, { Position = UDim2.fromOffset(300, 0) })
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

	function Window:CreateSection(sectionOpts)
		local sectionName = "Section"
		local sectionExpanded = true
		if type(sectionOpts) == "table" then
			sectionName = sectionOpts.Name or sectionOpts.Title or sectionName
			sectionExpanded = sectionOpts.Expanded ~= false
		elseif type(sectionOpts) == "string" then
			sectionName = sectionOpts
		end

		sidebarSectionOrder += 1
		local sectionLayoutOrder = nil
		if type(sectionOpts) == "table" then
			sectionLayoutOrder = sectionOpts.LayoutOrder
		end
		if sectionLayoutOrder == nil then
			sectionLayoutOrder = sidebarSectionOrder * 10
		end

		local Wrapper = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = sectionLayoutOrder,
			Parent = TabList,
		}, {
			Create("UIListLayout", {
				Padding = UDim.new(0, 4),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})

		local Header = Create("TextButton", {
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Parent = Wrapper,
		})
		local HeaderLabel = Create("TextLabel", {
			Size = UDim2.new(1, -24, 1, 0),
			Position = UDim2.fromOffset(8, 0),
			BackgroundTransparency = 1,
			Text = string.upper(sectionName),
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextColor3 = StaticColors.TextSecondary,
			Parent = Header,
		})
		Create("UIStroke", {
			Color = Color3.fromRGB(6, 5, 10),
			Thickness = 1,
			Transparency = 0.65,
			Parent = HeaderLabel,
		})
		local HeaderChevron = CreateChevronIcon(Header, StaticColors.TextSecondary)
		HeaderChevron.Position = UDim2.new(1, -14, 0.5, 0)
		HeaderChevron.Rotation = sectionExpanded and 90 or 0

		local Body = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Visible = sectionExpanded,
			Parent = Wrapper,
		}, {
			Create("UIListLayout", {
				Padding = UDim.new(0, 4),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})

		local SectionRecord = {
			__SidebarSection = true,
			Name = sectionName,
			Expanded = sectionExpanded,
			Tabs = {},
			Body = Body,
			Header = Header,
			Wrapper = Wrapper,
			LayoutOrder = sectionLayoutOrder,
		}

		function SectionRecord:SetLayoutOrder(order)
			if type(order) ~= "number" then
				return
			end
			SectionRecord.LayoutOrder = order
			Wrapper.LayoutOrder = order
		end

		function SectionRecord:Expand(state)
			local nextState = state
			if nextState == nil then
				nextState = not SectionRecord.Expanded
			end
			SectionRecord.Expanded = nextState and true or false
			Body.Visible = SectionRecord.Expanded
			Tween(HeaderChevron, Easing.Smooth, { Rotation = SectionRecord.Expanded and 90 or 0 })
		end

		Header.Activated:Connect(function()
			SectionRecord:Expand()
		end)

		OnThemeUpdate(function()
			HeaderLabel.TextColor3 = StaticColors.TextMuted
		end)

		return SectionRecord
	end

	function Window:CreateTab(tabNameOrOpts, iconName, singleColumn)
		local opts = type(tabNameOrOpts) == "table" and tabNameOrOpts or nil
		local tabName = opts and (opts.Name or opts.Title) or tabNameOrOpts
		local tabIcon = opts and (opts.Icon ~= nil and opts.Icon or iconName) or iconName
		local tabSectionRef = opts and opts.Section or nil
		local tabIsDefault = opts and opts.Default == true or false
		local tabButtonParent = TabList
		if type(tabSectionRef) == "table" and tabSectionRef.__SidebarSection and tabSectionRef.Body then
			tabButtonParent = tabSectionRef.Body
		end
		iconName = (tabIcon ~= nil and tabIcon ~= "") and tabIcon or nil
		if opts then
			singleColumn = (opts.Scrollable == true) or (opts.SingleColumn == true)
		end

		sidebarTabOrder += 1
		local tabLayoutOrder = nil
		if opts and opts.LayoutOrder ~= nil then
			tabLayoutOrder = opts.LayoutOrder
		elseif tabButtonParent == TabList then
			tabLayoutOrder = 5000 + sidebarTabOrder
		else
			tabLayoutOrder = sidebarTabOrder
		end

		local TabButton = Create("TextButton", {
			Size = UDim2.new(1, 0, 0, 36),
			LayoutOrder = tabLayoutOrder,
			BackgroundColor3 = ActiveTheme.ElementBg,
			BackgroundTransparency = 0.62,
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = tabButtonParent,
		}, {
			Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
		})

		local BtnStroke = Create("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 1,
			Transparency = 0.86,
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
		if opts and opts.IconSize ~= nil then
			IconCtrl.Root.Size = opts.IconSize
		end

		local NameLabel = Create("TextLabel", {
			Size = UDim2.new(1, -42, 1, 0),
			Position = UDim2.fromOffset(38, 0),
			BackgroundTransparency = 1,
			Text = tabName,
			Font = Enum.Font.GothamSemibold,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextColor3 = StaticColors.TextSecondary,
			Parent = Inner,
		})
		Create("UIStroke", {
			Color = Color3.fromRGB(6, 5, 10),
			Thickness = 1,
			Transparency = 0.62,
			Parent = NameLabel,
		})

		local PageHost = Create("CanvasGroup", {
			Name = tabName .. "Host",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			GroupTransparency = 1,
			Visible = false,
			Parent = PagesContainer,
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
			Parent = PageHost,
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
			TabButton.BackgroundColor3 = ActiveTheme.ElementBg
			if activeTabName == tabName then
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
			Host = PageHost,
			PageLayout = PageLayout,
			LeftCol = LeftColumn,
			RightCol = RightColumn,
			SingleColumn = singleColumn == true,
		}
		tabRecord.Section = tabSectionRef
		table.insert(tabs, tabRecord)
		if type(tabSectionRef) == "table" and tabSectionRef.Tabs then
			table.insert(tabSectionRef.Tabs, tabRecord)
		end

		TabButton.MouseEnter:Connect(function()
			if activeTabName ~= tabName then
				Tween(TabButton, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg, BackgroundTransparency = 0.42 })
				Tween(BtnStroke, Easing.Fast, { Transparency = 0.68 })
				Tween(Inner, Easing.Fast, { Position = UDim2.fromOffset(3, 0) })
				Tween(IconCtrl.Scale, Easing.Hover, { Scale = 1.05 })
			end
		end)

		TabButton.MouseLeave:Connect(function()
			if activeTabName ~= tabName then
				Tween(TabButton, Easing.Fast, { BackgroundTransparency = 0.62 })
				Tween(BtnStroke, Easing.Fast, { Transparency = 0.86 })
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

		AddSearchEntry({
			Element = TabButton,
			HighlightTarget = TabButton,
			ScrollTarget = Page,
			Title = tabName,
			Kind = "Tab",
			TabName = tabName,
			SectionTitle = tabSectionRef and tabSectionRef.Name or "",
			TabSection = tabSectionRef,
			IsTab = true,
		})

		lastCompactState = nil
		ApplyWindowLayout(false)

		if #tabs == 1 or tabIsDefault then
			SelectTab(tabName)
		end

		local TabAPI = {}

		function TabAPI:BuildHomeDashboard()
			homeTabName = tabName
			task.defer(function()
				if alive and not manualDestroy and isWindowOpen and not isMinimized and activeTabName == homeTabName then
					FlushTelemetry()
				end
			end)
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
				Image = Assets.Avatar,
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
				if not Players or GetPlayerUserId() <= 0 then
					return
				end
				local ok, bust = pcall(function()
					return Players:GetUserThumbnailAsync(GetPlayerUserId(), Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size180x180)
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
				Size = UDim2.new(1, 0, 0, 174),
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
				local statusDot = Create("Frame", {
					Position = UDim2.fromOffset(0, 4),
					Size = UDim2.fromOffset(6, 6),
					BackgroundColor3 = StaticColors.OnlineGreen,
					BorderSizePixel = 0,
					Parent = box,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
				})
				Create("TextLabel", {
					Position = UDim2.fromOffset(11, 0),
					Size = UDim2.fromOffset(64, 14),
					BackgroundTransparency = 1,
					Text = titleText,
					Font = Enum.Font.GothamMedium,
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = StaticColors.TextSecondary,
					Parent = box,
				})
				local statsColumn = Create("Frame", {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, 0, 0, 0),
					Size = UDim2.fromOffset(52, 30),
					BackgroundTransparency = 1,
					Parent = box,
				})
				local function AddStatsLine(lineOffset, prefix)
					return Create("TextLabel", {
						Position = UDim2.fromOffset(0, lineOffset),
						Size = UDim2.new(1, 0, 0, 10),
						BackgroundTransparency = 1,
						Text = prefix .. " 0",
						Font = Enum.Font.Gotham,
						TextSize = 10,
						TextXAlignment = Enum.TextXAlignment.Right,
						TextColor3 = StaticColors.TextMuted,
						Parent = statsColumn,
					})
				end
				local statsLabels = {
					Min = AddStatsLine(0, "min"),
					Avg = AddStatsLine(10, "avg"),
					Max = AddStatsLine(20, "max"),
				}
				local bigVal = Create("TextLabel", {
					Position = UDim2.fromOffset(0, 18),
					Size = UDim2.fromOffset(0, 26),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					Text = "0 " .. unitText,
					Font = Enum.Font.GothamBold,
					TextSize = 19,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = StaticColors.TextPrimary,
					Parent = box,
				})
				local plotGrid = Create("Frame", {
					Position = UDim2.fromOffset(0, 44),
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundTransparency = 1,
					Parent = box,
				})
				for gridIndex = 1, 3 do
					Create("Frame", {
						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.new(0, 0, 1 - gridIndex * 0.25, 0),
						Size = UDim2.new(1, 0, 0, 1),
						BackgroundColor3 = StaticColors.TextMuted,
						BackgroundTransparency = 0.88,
						BorderSizePixel = 0,
						Parent = plotGrid,
					})
				end
				local plot = Create("Frame", {
					Position = UDim2.fromOffset(0, 44),
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					Parent = box,
				})
				local sliceCount = 32
				local sliceWidth = 1 / (sliceCount - 1) + 0.004
				local slices = table.create(sliceCount)
				local shownHeights = table.create(sliceCount, 3)
				local targetHeights = table.create(sliceCount, 3)
				local shownPixels = table.create(sliceCount, 3)
				local shownColors = table.create(sliceCount, StaticColors.OnlineGreen)
				local chartSeeded = false
				for sliceIndex = 1, sliceCount do
					slices[sliceIndex] = Create("Frame", {
						AnchorPoint = Vector2.new(0, 1),
						Position = UDim2.fromScale((sliceIndex - 1) / (sliceCount - 1), 1),
						Size = UDim2.new(sliceWidth, 0, 0, 3),
						BackgroundColor3 = StaticColors.OnlineGreen,
						BorderSizePixel = 0,
						Parent = plot,
					}, {
						Create("UICorner", { CornerRadius = UDim.new(0, 1) }),
						Create("UIGradient", {
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(0.45, 0.26),
								NumberSequenceKeypoint.new(1, 0.74),
							}),
							Rotation = 90,
						}),
					})
				end

				local chart = {}

				function chart.SetSeries(values, colorOf, floorSpan)
					local sampleCount = #values
					if sampleCount == 0 then
						return
					end
					local lowest, highest, total = values[1], values[1], 0
					for valueIndex = 1, sampleCount do
						local value = values[valueIndex]
						total = total + value
						if value < lowest then
							lowest = value
						end
						if value > highest then
							highest = value
						end
					end
					local average = total / sampleCount
					local rawSpan = math.max(highest - lowest, math.max(floorSpan or 4, average * 0.08))
					local baseLine = lowest - rawSpan * 0.55
					local fullSpan = math.max(highest - baseLine, 0.001)
					for sliceIndex = 1, sliceCount do
						local position = (sliceIndex - 1) / (sliceCount - 1) * (sampleCount - 1) + 1
						local leftIndex = math.clamp(math.floor(position), 1, sampleCount)
						local rightIndex = math.min(sampleCount, leftIndex + 1)
						local weight = position - leftIndex
						local value = values[leftIndex] * (1 - weight) + values[rightIndex] * weight
						local ratio = (value - baseLine) / fullSpan
						targetHeights[sliceIndex] = math.clamp(ratio * 26, 3, 26)
						local color = colorOf(value)
						if shownColors[sliceIndex] ~= color then
							shownColors[sliceIndex] = color
							slices[sliceIndex].BackgroundColor3 = color
						end
					end
					if not chartSeeded then
						chartSeeded = true
						for sliceIndex = 1, sliceCount do
							local height = targetHeights[sliceIndex]
							shownHeights[sliceIndex] = height
							shownPixels[sliceIndex] = height
							slices[sliceIndex].Size = UDim2.new(sliceWidth, 0, 0, height)
						end
					end
				end

				table.insert(telemetry.liveHooks, function(dt)
					if not chartSeeded or not plot.Parent or activeTabName ~= homeTabName then
						return
					end
					local blend = math.clamp(1 - math.exp(-dt * 18), 0, 1)
					for sliceIndex = 1, sliceCount do
						local target = targetHeights[sliceIndex]
						local current = shownHeights[sliceIndex]
						if target ~= current then
							local nextHeight = current + (target - current) * blend
							if math.abs(target - nextHeight) < 0.35 then
								nextHeight = target
							end
							shownHeights[sliceIndex] = nextHeight
							local pixels = math.floor(nextHeight + 0.5)
							if pixels ~= shownPixels[sliceIndex] then
								shownPixels[sliceIndex] = pixels
								slices[sliceIndex].Size = UDim2.new(sliceWidth, 0, 0, pixels)
							end
						end
					end
				end)

				return statsLabels, bigVal, chart, statusDot
			end

			local fpsStats, fpsBig, fpsChart, fpsDot = BuildMetricGraph(0, "FPS", "fps")
			local pingStats, pingBig, pingChart, pingDot = BuildMetricGraph(0.51, "Ping", "ms")

			local BottomInfo = Create("Frame", {
				Position = UDim2.fromOffset(0, 82),
				Size = UDim2.new(1, 0, 0, 34),
				BackgroundTransparency = 1,
				Parent = StatsCard,
			}, {
				Create("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 8),
				}),
			})

			local function BuildStatCol(widthScale, subTitle)
				local col = Create("Frame", {
					Size = UDim2.new(widthScale, -6, 1, 0),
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
					TextColor3 = StaticColors.TextPrimary,
					Parent = col,
				})
				Create("TextLabel", {
					Position = UDim2.fromOffset(0, 18),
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

			local colPlayers = BuildStatCol(0.28, "Players")
			local colSession = BuildStatCol(0.24, "Session")
			local colDevice = BuildStatCol(0.46, "Platform")
			colDevice.Text = IsTouchDevice and "Mobile" or "Desktop"

			local GameInfo = Create("Frame", {
				Position = UDim2.fromOffset(0, 120),
				Size = UDim2.new(1, 0, 0, 30),
				BackgroundTransparency = 1,
				Parent = StatsCard,
			})
			local colGame = Create("TextLabel", {
				Size = UDim2.new(1, 0, 0, 18),
				BackgroundTransparency = 1,
				Text = "...",
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = StaticColors.TextPrimary,
				Parent = GameInfo,
			})
			Create("TextLabel", {
				Position = UDim2.fromOffset(0, 18),
				Size = UDim2.new(1, 0, 0, 10),
				BackgroundTransparency = 1,
				Text = "Game",
				Font = Enum.Font.Gotham,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = StaticColors.TextMuted,
				Parent = GameInfo,
			})

			local lastFpsVal, lastPingVal = -1, -1
			local lastFpsSummary, lastPingSummary = "", ""

			local function GetFpsStatusColor(value)
				return (value < 25 and StaticColors.BadRed) or (value < 45 and StaticColors.WarnYellow) or StaticColors.OnlineGreen
			end

			local function GetPingStatusColor(value)
				return (value > 180 and StaticColors.BadRed) or (value > 95 and StaticColors.WarnYellow) or StaticColors.OnlineGreen
			end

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
				local fpsSummary = string.format("%d/%d/%d", data.minFPS, data.avgFPS, data.maxFPS)
				if fpsSummary ~= lastFpsSummary then
					lastFpsSummary = fpsSummary
					fpsStats.Min.Text = "min " .. data.minFPS
					fpsStats.Avg.Text = "avg " .. data.avgFPS
					fpsStats.Max.Text = "max " .. data.maxFPS
				end
				if data.ping ~= lastPingVal then
					lastPingVal = data.ping
					pingBig.Text = tostring(data.ping) .. " ms"
				end
				local pingSummary = string.format("%d/%d/%d", data.minPing, data.avgPing, data.maxPing)
				if pingSummary ~= lastPingSummary then
					lastPingSummary = pingSummary
					pingStats.Min.Text = "min " .. data.minPing
					pingStats.Avg.Text = "avg " .. data.avgPing
					pingStats.Max.Text = "max " .. data.maxPing
				end

				fpsChart.SetSeries(data.fpsHistory, GetFpsStatusColor, 10)
				pingChart.SetSeries(data.pingHistory, GetPingStatusColor, 6)

				local fpsColor = GetFpsStatusColor(data.fps)
				if fpsDot.BackgroundColor3 ~= fpsColor then
					fpsDot.BackgroundColor3 = fpsColor
				end
				local pingColor = GetPingStatusColor(data.ping)
				if pingDot.BackgroundColor3 ~= pingColor then
					pingDot.BackgroundColor3 = pingColor
				end

				fpsDot.BackgroundTransparency = 0.55
				Tween(fpsDot, Easing.Fast, { BackgroundTransparency = 0 })
				pingDot.BackgroundTransparency = 0.55
				Tween(pingDot, Easing.Fast, { BackgroundTransparency = 0 })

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
					Tween(ic.Scale, Easing.Hover, { Scale = 1.06 })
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
						local press = Tween(tileScale, Easing.Press, { Scale = 0.97 })
						press.Completed:Once(function()
							Tween(tileScale, Easing.Release, { Scale = 1 })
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

		function TabAPI:BuildExecutorPanel()
			local executorName, executorVersion = nil, nil
			local panelEnv = GetExecEnv()
			if type(panelEnv.identifyexecutor) == "function" then
				local ok, detectedName, detectedVersion = pcall(panelEnv.identifyexecutor)
				if ok and type(detectedName) == "string" and detectedName ~= "" then
					executorName = detectedName
					executorVersion = type(detectedVersion) == "string" and detectedVersion or nil
				end
			end

			local function MakeCard()
				local card = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundColor3 = ActiveTheme.CardBg,
					BackgroundTransparency = 0.28,
					BorderSizePixel = 0,
					Parent = LeftColumn,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
					Create("UIPadding", {
						PaddingTop = UDim.new(0, 12),
						PaddingBottom = UDim.new(0, 12),
						PaddingLeft = UDim.new(0, 14),
						PaddingRight = UDim.new(0, 14),
					}),
					Create("UIListLayout", {
						Padding = UDim.new(0, 7),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
				})
				local stroke = Create("UIStroke", {
					Color = Color3.new(1, 1, 1),
					Thickness = 1,
					Transparency = 0.52,
					Parent = card,
				})
				local strokeGrad = Create("UIGradient", {
					Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight),
					Rotation = 25,
					Parent = stroke,
				})
				OnThemeUpdate(function()
					card.BackgroundColor3 = ActiveTheme.CardBg
					strokeGrad.Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight)
				end)
				return card
			end

			local function MakeTitle(card, titleText)
				return Create("TextLabel", {
					Size = UDim2.new(1, 0, 0, 16),
					BackgroundTransparency = 1,
					Text = titleText,
					Font = Enum.Font.GothamBold,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = StaticColors.TextPrimary,
					Parent = card,
				})
			end

			local function MakeBody(card, textValue, textSize, textColor)
				return Create("TextLabel", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Text = textValue,
					Font = Enum.Font.Gotham,
					TextSize = textSize,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextColor3 = textColor,
					Parent = card,
				})
			end

			local function HasEnvFn(fnName)
				return type(panelEnv[fnName]) == "function"
			end

			local RunnerCard = MakeCard()
			MakeTitle(RunnerCard, "Your Executor")
			local RunnerName = MakeBody(RunnerCard, executorName or "Unknown executor", 15, StaticColors.TextPrimary)
			RunnerName.Font = Enum.Font.GothamBold
			local RunnerMeta = MakeBody(RunnerCard, "Waiting for WEAO data…", 10, StaticColors.TextMuted)

			local CheckCard = MakeCard()
			MakeTitle(CheckCard, "Function Check")
			local CheckSummary = MakeBody(CheckCard, "Checking the APIs Project Monterey actually calls…", 10, StaticColors.TextMuted)

			local CheckHost = Create("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Parent = CheckCard,
			}, {
				Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
			})

			local function AddCheckRow(titleText, usageText)
				local row = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 15),
					BackgroundTransparency = 1,
					Parent = CheckHost,
				})
				Create("TextLabel", {
					Size = UDim2.new(1, -142, 1, 0),
					BackgroundTransparency = 1,
					Text = titleText,
					Font = Enum.Font.Gotham,
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = StaticColors.TextSecondary,
					Parent = row,
				})
				Create("TextLabel", {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -70, 0, 0),
					Size = UDim2.fromOffset(64, 15),
					BackgroundTransparency = 1,
					Text = usageText,
					Font = Enum.Font.Gotham,
					TextSize = 9,
					TextXAlignment = Enum.TextXAlignment.Right,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextColor3 = StaticColors.TextMuted,
					Parent = row,
				})
				return Create("TextLabel", {
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, 0, 0, 0),
					Size = UDim2.fromOffset(62, 15),
					BackgroundTransparency = 1,
					Text = "—",
					Font = Enum.Font.GothamMedium,
					TextSize = 10,
					TextXAlignment = Enum.TextXAlignment.Right,
					TextColor3 = StaticColors.TextMuted,
					Parent = row,
				})
			end

			local function ClearCheckRows()
				for _, row in ipairs(CheckHost:GetChildren()) do
					if row:IsA("Frame") then
						row:Destroy()
					end
				end
			end

			local function RenderFunctionChecks()
				if CheckCard.Parent == nil then
					return
				end
				ClearCheckRows()
				local checks = UILibrary.FunctionChecks
				local workingCount = 0
				for index = 1, #checks do
					local entry = checks[index]
					local isWorking = false
					local stateText = nil
					if type(entry.Detector) == "function" then
						local okCall, result, label = pcall(entry.Detector)
						if okCall then
							isWorking = result == true
							stateText = label
						end
					end
					local valueLabel = AddCheckRow(entry.Title, entry.Usage or "custom")
					if isWorking then
						workingCount += 1
						valueLabel.Text = stateText or "Working"
						valueLabel.TextColor3 = StaticColors.OnlineGreen
					else
						valueLabel.Text = stateText or "Missing"
						valueLabel.TextColor3 = StaticColors.BadRed
					end
				end
				CheckSummary.Text = string.format("%d of %d working  ·  add your own: Monterey:AddFunctionCheck({ Name = \"myFunc\" })", workingCount, #checks)
				CheckSummary.TextColor3 = workingCount == #checks and StaticColors.OnlineGreen or StaticColors.WarnYellow
			end

			RenderFunctionChecks()
			table.insert(functionCheckListeners, RenderFunctionChecks)


			local function RenderPanel()
				local currentEntry = WeaoStatus.FindEntry(executorName)
				if currentEntry == nil and WeaoStatus.errorText ~= nil then
					RunnerMeta.Text = "WEAO: " .. tostring(WeaoStatus.errorText)
					RunnerMeta.TextColor3 = StaticColors.WarnYellow
					return
				end
				if currentEntry ~= nil then
					local statusText, statusColor = WeaoStatus.Describe(currentEntry)
					RunnerMeta.Text = string.format(
						"%s  ·  v%s  ·  UNC %s%%  ·  sUNC %s%%  ·  %s",
						statusText,
						tostring(currentEntry.version or "?"),
						tostring(currentEntry.uncPercentage or 0),
						tostring(currentEntry.suncPercentage or 0),
						currentEntry.free == true and "Free" or "Paid"
					)
					RunnerMeta.TextColor3 = statusColor
				elseif executorName ~= nil then
					RunnerMeta.Text = "Not tracked by WEAO  ·  local function check below still applies"
					RunnerMeta.TextColor3 = StaticColors.TextMuted
				else
					RunnerMeta.Text = "Executor not detected  ·  run this script inside an executor"
					RunnerMeta.TextColor3 = StaticColors.TextMuted
				end
			end

			table.insert(WeaoStatus.listeners, RenderPanel)
			RenderPanel()
			WeaoStatus.Fetch(false)

			task.spawn(function()
				while CheckCard.Parent ~= nil do
					task.wait(60)
					if CheckCard.Parent ~= nil then
						WeaoStatus.Fetch(false)
					end
				end
			end)
		end

		local defaultSection = nil

		function TabAPI:GetDefaultSection()
			if defaultSection == nil then
				defaultSection = TabAPI:CreateSection({ Name = "Options", Side = "Left" })
			end
			return defaultSection
		end

		function TabAPI:AddToggle(elementOpts)
			return TabAPI:GetDefaultSection():AddToggle(elementOpts)
		end

		function TabAPI:AddSlider(elementOpts)
			return TabAPI:GetDefaultSection():AddSlider(elementOpts)
		end

		function TabAPI:AddDropdown(elementOpts)
			return TabAPI:GetDefaultSection():AddDropdown(elementOpts)
		end

		function TabAPI:AddColorPicker(elementOpts)
			return TabAPI:GetDefaultSection():AddColorPicker(elementOpts)
		end

		function TabAPI:AddButton(elementOpts)
			return TabAPI:GetDefaultSection():AddButton(elementOpts)
		end

		function TabAPI:AddInput(elementOpts)
			return TabAPI:GetDefaultSection():AddInput(elementOpts)
		end

		function TabAPI:AddKeybind(elementOpts)
			return TabAPI:GetDefaultSection():AddKeybind(elementOpts)
		end

		function TabAPI:AddParagraph(elementOpts)
			return TabAPI:GetDefaultSection():AddParagraph(elementOpts)
		end

		TabAPI.CreateToggle = TabAPI.AddToggle
		TabAPI.CreateSlider = TabAPI.AddSlider
		TabAPI.CreateDropdown = TabAPI.AddDropdown
		TabAPI.CreateColorPicker = TabAPI.AddColorPicker
		TabAPI.CreateButton = TabAPI.AddButton
		TabAPI.CreateInput = TabAPI.AddInput
		TabAPI.CreateKeybind = TabAPI.AddKeybind
		TabAPI.CreateParagraph = TabAPI.AddParagraph

		function TabAPI:CreateSection(sectionTitle, side)
			if type(sectionTitle) == "table" then
				local sectionOpts = sectionTitle
				side = sectionOpts.Side or side
				sectionTitle = sectionOpts.Name or sectionOpts.Title or "Section"
			end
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
			local function SetSectionCollapsed(collapsed, instant)
				if sectionCollapsed == collapsed and not instant then
					return
				end
				sectionCollapsed = collapsed
				if instant then
					SecChevron.Rotation = collapsed and 0 or 90
					if collapsed then
						local curH = ItemsHost.AbsoluteSize.Y
						if curH > 0 then
							cachedSectionH = curH
						end
						ItemsClipper.ClipsDescendants = true
						ItemsClipper.AutomaticSize = Enum.AutomaticSize.None
						ItemsClipper.Size = UDim2.new(1, 0, 0, 0)
					else
						ItemsClipper.ClipsDescendants = false
						ItemsClipper.AutomaticSize = Enum.AutomaticSize.Y
						ItemsClipper.Size = UDim2.new(1, 0, 0, 0)
					end
					return
				end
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
			end
			SectionHeader.Activated:Connect(function()
				SetSectionCollapsed(not sectionCollapsed, false)
			end)

			local function ExpandParentSection(instant)
				SetSectionCollapsed(false, instant)
			end

			local function RegisterSearch(element, kind, optsOrTitle, extraText)
				local isTbl = type(optsOrTitle) == "table"
				local titleText = isTbl and (optsOrTitle.Title or optsOrTitle.Name or "") or tostring(optsOrTitle or "")
				local descText = isTbl and (optsOrTitle.Description or optsOrTitle.ShortDescription or optsOrTitle.Content or optsOrTitle.Placeholder or "") or ""
				local extraParts = {}
				if isTbl and type(optsOrTitle.LongDescription) == "string" and optsOrTitle.LongDescription ~= descText then
					table.insert(extraParts, optsOrTitle.LongDescription)
				end
				if extraText ~= nil and tostring(extraText) ~= "" then
					table.insert(extraParts, tostring(extraText))
				end
				AddSearchEntry({
					Element = element,
					HighlightTarget = element,
					Title = titleText,
					Kind = kind or "Item",
					TabName = tabName,
					SectionTitle = sectionTitle,
					TabSection = tabSectionRef,
					Description = descText,
					Extra = table.concat(extraParts, " "),
					ExpandFn = ExpandParentSection,
					ScrollTarget = Page,
					IsTab = false,
				})
			end

			RegisterSearch(Card, "Section", sectionTitle)

			local function RegisterFlag(opts, getter, setter)
				local flag = opts.Flag or (tabName .. "/" .. sectionTitle .. "/" .. opts.Title)
				ConfigRegistry[flag] = {
					Get = getter,
					Set = setter,
				}
			end

			local SectionAPI = {
				__Expand = ExpandParentSection,
				__Title = sectionTitle,
			}

			function SectionAPI:AddDropdown(opts)
				opts = NormalizeElementArgs(opts)
				local current = opts.Default or (opts.Items[1] or "Select")
				local opened = false
				local itemsList = opts.Items or {}
				local accentFor = opts.Accent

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
				local dropdownSearchItems = {}
				if type(itemsList) == "table" then
					for idx = 1, math.min(#itemsList, 60) do
						table.insert(dropdownSearchItems, tostring(itemsList[idx]))
					end
				end
				RegisterSearch(Container, "Dropdown", opts, table.concat(dropdownSearchItems, " "))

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
					local targetH = math.min(268, math.max(1, #itemsList) * 26 + 8)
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
											Tween(lbl, Easing.Fast, { Position = UDim2.fromOffset(lbl:GetAttribute("ItemInset") or 8, 0) })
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
						local itemAccent = accentFor and accentFor(item)
						local textInset = itemAccent and 24 or 8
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

						if itemAccent then
							Create("Frame", {
								AnchorPoint = Vector2.new(0, 0.5),
								Position = UDim2.new(0, 10, 0.5, 0),
								Size = UDim2.fromOffset(8, 8),
								BackgroundColor3 = itemAccent,
								BorderSizePixel = 0,
								Parent = ItemBtn,
							}, {
								Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
							})
						end

						local ItemText = Create("TextLabel", {
							Size = UDim2.new(1, -(textInset + 8), 1, 0),
							Position = UDim2.fromOffset(textInset, 0),
							BackgroundTransparency = 1,
							Text = item,
							Font = Enum.Font.Gotham,
							TextSize = 12,
							TextXAlignment = Enum.TextXAlignment.Left,
							TextColor3 = (item == current) and StaticColors.TextPrimary or StaticColors.TextSecondary,
							Parent = ItemBtn,
						})
						ItemText:SetAttribute("ItemInset", textInset)

						ItemBtn.MouseEnter:Connect(function()
							Tween(ItemBtn, Easing.Fast, { BackgroundTransparency = 0.25, BackgroundColor3 = ActiveTheme.ElementHover })
							Tween(ItemText, Easing.Hover, { Position = UDim2.fromOffset(textInset + 4, 0), TextColor3 = StaticColors.TextPrimary })
						end)
						ItemBtn.MouseLeave:Connect(function()
							Tween(ItemBtn, Easing.Fast, { BackgroundTransparency = 1 })
							Tween(ItemText, Easing.Fast, {
								Position = UDim2.fromOffset(textInset, 0),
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
				opts = NormalizeElementArgs(opts)
				local state = opts.Default == true
				local hasInlineKeybind = opts.Keybind ~= nil or opts.AllowKeybind == true
				local canBind = opts.NoBindManager ~= true
				local currentKey = opts.Keybind
				local keyMode = opts.KeyMode or "Toggle"
				local kbEntry = nil
				local keySyncCallbacks = {}
				local toggleAnimSeq = 0

				local hasDescription = type(opts.Description) == "string" and opts.Description ~= ""
				local Row = Create("TextButton", {
					Size = UDim2.new(1, 0, 0, hasDescription and 42 or 32),
					BackgroundColor3 = ActiveTheme.ElementHover,
					BackgroundTransparency = 1,
					Text = "",
					AutoButtonColor = false,
					Parent = ItemsHost,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
				})
				RegisterSearch(Row, "Toggle", opts)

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

				if hasDescription then
					TitleLabel.Size = UDim2.new(1, hasInlineKeybind and -112 or -50, 0, 14)
					TitleLabel.Position = UDim2.fromOffset(4, 5)
					Create("TextLabel", {
						Size = UDim2.new(1, hasInlineKeybind and -112 or -50, 0, 12),
						Position = UDim2.fromOffset(4, 21),
						BackgroundTransparency = 1,
						Text = opts.Description,
						Font = Enum.Font.Gotham,
						TextSize = 10,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextColor3 = StaticColors.TextMuted,
						Parent = Row,
					})
				end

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
					toggleAnimSeq += 1
					local animationId = toggleAnimSeq
					Tween(Knob, Easing.Hover, {
						Position = state and UDim2.new(1, -10, 0.5, 0) or UDim2.new(0, 10, 0.5, 0),
						BackgroundColor3 = state and ActiveTheme.AccentText or StaticColors.ToggleOffKnob,
					})
					PlayTween(Knob, Easing.Release, { Size = UDim2.fromOffset(16, 13) })
					task.delay(0.12, function()
						if toggleAnimSeq == animationId and Knob.Parent then
							PlayTween(Knob, Easing.Release, { Size = UDim2.fromOffset(14, 14) })
						end
					end)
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

				local ToggleAPI = setmetatable({
					Name = opts.Title,
					Options = {},
					Callback = opts.Callback,
					Set = SetState,
					Get = function()
						return state
					end,
					SetKey = SetToggleKey,
					GetKey = function()
						return currentKey
					end,
				}, {
					__index = function(_, key)
						if key == "Enabled" then
							return state
						end
						return nil
					end,
					__newindex = function(tbl, key, value)
						if key == "Enabled" then
							SetState(value == true)
							return
					end
						rawset(tbl, key, value)
					end,
				})

				function ToggleAPI:Toggle(value)
					local nextState = value
					if nextState == nil then
						nextState = not state
					end
					SetState(nextState == true)
				end

				function ToggleAPI:Select(value)
					ToggleAPI:Toggle(value)
				end

				function ToggleAPI:CreateDropdown(elementOpts)
					return SectionAPI:AddDropdown(elementOpts)
				end

				function ToggleAPI:CreateSlider(elementOpts)
					return SectionAPI:AddSlider(elementOpts)
				end

				function ToggleAPI:CreateColorPicker(elementOpts)
					return SectionAPI:AddColorPicker(elementOpts)
				end

				function ToggleAPI:CreateOptionToggle(elementOpts)
					return SectionAPI:AddToggle(elementOpts)
				end

				return ToggleAPI
			end

			function SectionAPI:AddButton(opts)
				opts = NormalizeElementArgs(opts)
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
				RegisterSearch(Btn, "Button", opts)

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
					Tween(Chevron, Easing.Hover, { Position = UDim2.new(1, -7, 0.5, 0) })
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
						local press = Tween(BtnScale, Easing.Press, { Scale = 0.985 })
						press.Completed:Once(function()
							Tween(BtnScale, Easing.Release, { Scale = 1 })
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
				opts = NormalizeElementArgs(opts)
				local suffix = opts.Suffix or ""
				local decimals = opts.Decimals or 0
				local factor = 10 ^ decimals
				local value = math.clamp(opts.Default or opts.Min, opts.Min, opts.Max)

				local Holder = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 48),
					BackgroundTransparency = 1,
					Parent = ItemsHost,
				})
				RegisterSearch(Holder, "Slider", opts, suffix)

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
						Tween(Thumb, Easing.Hover, { Size = UDim2.fromOffset(16, 16) })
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
				opts = NormalizeElementArgs(opts)
				local Box = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 34),
					BackgroundColor3 = ActiveTheme.ElementBg,
					BackgroundTransparency = 0.3,
					BorderSizePixel = 0,
					Parent = ItemsHost,
				}, {
					Create("UICorner", { CornerRadius = UDim.new(0, 7) }),
				})
				RegisterSearch(Box, "Input", opts, opts.Placeholder)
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
					ClipsDescendants = true,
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
					Tween(BoxScale, Easing.Release, { Scale = 1.015 })
					Tween(Box, Easing.Fast, { BackgroundTransparency = 0.16 })
					Tween(Stroke, Easing.Fast, { Color = ActiveTheme.Accent, Transparency = 0.12 })
				end)
				Input:GetPropertyChangedSignal("Text"):Connect(function()
					if not Input:IsFocused() then
						return
					end
					local accentFlash = PlayTween(Stroke, Easing.Press, { Transparency = 0.02 })
					accentFlash.Completed:Once(function()
						if Input:IsFocused() then
							Tween(Stroke, Easing.Release, { Transparency = 0.14 })
						end
					end)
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
				opts = NormalizeElementArgs(opts)
				local currentKey = opts.Default or Enum.KeyCode.RightShift

				local Row = Create("Frame", {
					Size = UDim2.new(1, 0, 0, 32),
					BackgroundTransparency = 1,
					Parent = ItemsHost,
				})
				RegisterSearch(Row, "Keybind", opts)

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
				opts = NormalizeElementArgs(opts)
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
				RegisterSearch(Container, "Color", opts)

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
				opts = NormalizeElementArgs(opts)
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
				RegisterSearch(Box, "Paragraph", opts, opts.Content)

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

			SectionAPI.CreateToggle = SectionAPI.AddToggle
			SectionAPI.CreateSlider = SectionAPI.AddSlider
			SectionAPI.CreateDropdown = SectionAPI.AddDropdown
			SectionAPI.CreateColorPicker = SectionAPI.AddColorPicker
			SectionAPI.CreateButton = SectionAPI.AddButton
			SectionAPI.CreateInput = SectionAPI.AddInput
			SectionAPI.CreateKeybind = SectionAPI.AddKeybind
			SectionAPI.CreateParagraph = SectionAPI.AddParagraph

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
					local savedName = Window:SaveConfig(target)
					nameInput.Set(savedName)
					listDrop.Refresh(Window:GetConfigNames(), savedName)
					Window:Notify({
						Title = "Config Saved",
						Text = "Saved profile: " .. savedName,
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

			local shareInput = sec:AddInput({
				Title = "Share Code",
				Placeholder = "Paste PMCFG1:... or JSON...",
			})

			sec:AddButton({
				Title = "Share Selected Config",
				Icon = "copy",
				Callback = function()
					local selected = listDrop.Get()
					local code, exportedName = Window:ExportConfig(selected)
					if not code then
						Window:Notify({
							Title = "Share Failed",
							Text = tostring(exportedName or "Unable to encode config"),
							Duration = 3,
						})
						return
					end
					shareInput.Set(code)
					local copied = CopyToClipboard(code)
					Window:Notify({
						Title = copied and "Config Shared & Copied" or "Config Exported",
						Text = copied and ("Copied code for '" .. tostring(exportedName) .. "'. Send it to a friend!") or "Clipboard unavailable — copy from Share Code box.",
						Duration = 3.5,
					})
				end,
			})

			sec:AddButton({
				Title = "Export Current State",
				Icon = "copy",
				Callback = function()
					local code, exportedName = Window:ExportConfig(nil)
					if not code then
						Window:Notify({
							Title = "Export Failed",
							Text = tostring(exportedName or "Unable to encode config"),
							Duration = 3,
						})
						return
					end
					shareInput.Set(code)
					local copied = CopyToClipboard(code)
					Window:Notify({
						Title = copied and "State Exported & Copied" or "State Exported",
						Text = copied and "Live settings copied! Anyone can import this code." or "Copy the code from the Share Code field.",
						Duration = 3.5,
					})
				end,
			})

			sec:AddButton({
				Title = "Import Code",
				Icon = "download",
				Callback = function()
					local code = shareInput.Get()
					if (not code or code == "") and type(env.getclipboard) == "function" then
						local okClip, clipText = pcall(env.getclipboard)
						if okClip and type(clipText) == "string" then
							code = clipText
						end
					end
					local customName = nameInput.Get()
					if customName == "default" then
						customName = ""
					end
					local okImport, result, savedName = Window:ImportConfig(code, customName)
					if okImport then
						nameInput.Set(savedName)
						listDrop.Refresh(Window:GetConfigNames(), savedName)
						Window:Notify({
							Title = "Config Imported",
							Text = string.format("Applied %d setting(s) as '%s'.", tonumber(result) or 0, tostring(savedName)),
							Duration = 3.5,
						})
					else
						Window:Notify({
							Title = "Import Failed",
							Text = tostring(result or "Invalid share code"),
							Duration = 3.5,
						})
					end
				end,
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
				AddSearchEntry({
					Element = Row,
					HighlightTarget = Row,
					Title = rec.Title,
					Kind = "Bind",
					TabName = tabName,
					SectionTitle = listSec.__Title or (kbOpts.Name or "Function Keybinds"),
					TabSection = tabSectionRef,
					Description = rec.TabName or "Feature",
					Extra = "keybind bind " .. (rec.TabName or ""),
					ExpandFn = listSec.__Expand,
					ScrollTarget = Page,
					IsTab = false,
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
			Size = initialSize,
			CornerRadius = cfg.CornerRadius or 20,
			RegisterShimmer = RegisterShimmer,
			IsAlive = function()
				return alive and not manualDestroy
			end,
			OnFinished = function()
				introPlaying = false
				isWindowOpen = true
				MainFrame.Visible = true
				WindowScale.Scale = 0.58 * userUIScale
				ClipGroup.GroupTransparency = 1
				ApplyBlurGlow("normal", true)
				Tween(WindowScale, TweenInfo.new(0.54, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = userUIScale })
				Tween(ClipGroup, TweenInfo.new(0.36, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = 0 })
				if activeTabName == homeTabName then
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
					CircleScale.Scale = 0.82
					Tween(CircleScale, Easing.Pop, { Scale = 1 })
				end
				for _, queued in ipairs(pendingNotifyQueue) do
					Window:Notify(queued)
				end
				table.clear(pendingNotifyQueue)
			end,
		})
	end

	function Window:BuildSettingsPanel(sidebarSection)
		if type(sidebarSection) == "table" and type(sidebarSection.SetLayoutOrder) == "function" then
			sidebarSection:SetLayoutOrder(9000)
		end
		local SettingsTab = Window:CreateTab({
			Name = "Settings",
			Icon = "settings",
			Section = sidebarSection,
			LayoutOrder = 9000,
		})
		SettingsTab:CreateConfigManager({ Name = "Configs", Side = "Left" })

		local ThemeSec = SettingsTab:CreateSection("Theme & Style", "Right")
		ThemeSec:AddDropdown({
			Title = "Colorway",
			Flag = "UI/ThemePreset",
			Items = { "Violet", "Amethyst", "Orchid", "Indigo", "Sakura", "Crimson", "Ember", "Amber", "Emerald", "Ice", "Azure", "Steel", "Obsidian", "Mono" },
			Default = "Violet",
			Accent = function(presetName)
				local preset = ThemePresets[presetName]
				return preset and preset.Accent or nil
			end,
			Callback = function(preset)
				Window:SetTheme(preset)
				Window:Notify({ Title = "Theme Applied", Text = "Active theme: " .. preset, Duration = 2 })
			end,
		})
		ThemeSec:AddColorPicker({
			Title = "Accent Color",
			Flag = "UI/AccentColor",
			Default = Color3.fromRGB(168, 120, 255),
			Callback = function(color)
				Window:SetAccentColor(color)
			end,
		})
		ThemeSec:AddSlider({
			Title = "Window Transparency",
			Flag = "UI/Transparency",
			Min = 5,
			Max = 75,
			Default = 75,
			Suffix = "%",
			Callback = function(pct)
				Window:SetGlassTransparency(pct / 100)
			end,
		})
		ThemeSec:AddSlider({
			Title = "Corner Radius",
			Flag = "UI/CornerRadius",
			Min = 4,
			Max = 20,
			Default = 20,
			Suffix = " px",
			Callback = function(px)
				Window:SetCornerRadius(px)
			end,
		})

		local LayoutSec = SettingsTab:CreateSection("Layout & Controls", "Right")
		LayoutSec:AddSlider({
			Title = "UI Scale",
			Flag = "UI/Scale",
			Min = 0.75,
			Max = 1.25,
			Default = 1,
			Decimals = 2,
			Suffix = "x",
			Callback = function(sc)
				Window:SetUIScale(sc)
			end,
		})
		LayoutSec:AddDropdown({
			Title = "Size Preset",
			Items = { "Compact (560x400)", "Default (780x520)", "Large (920x600)" },
			Default = "Default (780x520)",
			Callback = function(preset)
				if preset == "Compact (560x400)" then
					Window:SetSize(560, 400)
				elseif preset == "Default (780x520)" then
					Window:SetSize(780, 520)
				else
					Window:SetSize(920, 600)
				end
			end,
		})
		LayoutSec:AddToggle({
			Title = "FPS & Ping in Header",
			Flag = "UI/HeaderStats",
			NoBindManager = true,
			Default = true,
			Callback = function(state)
				Window:SetStatsVisible(state)
			end,
		})
		LayoutSec:AddToggle({
			Title = "Floating Watermark",
			Flag = "UI/Watermark",
			NoBindManager = true,
			Default = true,
			Callback = function(state)
				Window:SetWatermarkVisible(state)
			end,
		})
		LayoutSec:AddToggle({
			Title = "Nickname in Watermark",
			Flag = "UI/WatermarkName",
			NoBindManager = true,
			Default = true,
			Callback = function(state)
				Window:SetWatermarkNameVisible(state)
			end,
		})
		LayoutSec:AddKeybind({
			Title = "Menu Toggle Key",
			Flag = "UI/ToggleKey",
			Default = Enum.KeyCode.RightShift,
			Callback = function(key)
				Window:SetToggleKey(key)
				Window:Notify({ Title = "Keybind Updated", Text = "Menu key set to " .. key.Name, Duration = 2.5 })
			end,
		})

		LayoutSec:AddButton({
			Title = "Unload / Destroy GUI",
			Icon = "power",
			Callback = function()
				Window:Destroy()
			end,
		})
		return SettingsTab
	end

	return Window
end

function UILibrary:CreateWindow(configOrTitle)
	local config = configOrTitle
	if self ~= UILibrary then
		config = self
	end
	if type(config) == "string" then
		config = { Title = config }
	end
	if type(config) ~= "table" then
		config = {}
	end
	return CreateWindowInternal(config)
end

local function BuildDefaultApp(UILibrary, cfg)
	local tabConfig = cfg.Tabs or {}

	local window = UILibrary.CreateWindow({
		Title = cfg.Title or "Project Monterey",
		LogoText = cfg.LogoText or "M",
		ToggleKey = Enum.KeyCode[cfg.ToggleKey or "RightShift"] or Enum.KeyCode.RightShift,
		Theme = cfg.Theme or "Violet",
		Transparency = cfg.Transparency or 0.75,
		CornerRadius = cfg.CornerRadius or 20,
		UIScale = cfg.UIScale or 1,
		Size = Vector2.new((cfg.Size and cfg.Size[1]) or 780, (cfg.Size and cfg.Size[2]) or 520),
		PerformanceMode = cfg.PerformanceMode,
		ShowStatsInHeader = cfg.ShowStatsInHeader ~= false,
		ShowWatermark = cfg.ShowWatermark ~= false,
		Version = cfg.Version,
		Discord = cfg.Discord,
	})

	if cfg.Weao and cfg.Weao.CacheMinutes then
		UILibrary.WeaoStatus.cacheAge = math.max(1, cfg.Weao.CacheMinutes) * 60
	end

	local mainSection = window:CreateSection({ Name = "Main", Expanded = true, LayoutOrder = 1 })
	local interfaceSection = window:CreateSection({ Name = "Interface", Expanded = true, LayoutOrder = 9000 })

	if tabConfig.Home ~= false then
		local homeTab = window:CreateTab({
			Name = "Home",
			Section = mainSection,
			Icon = "house",
			IconSize = UDim2.fromOffset(15, 15),
			LayoutOrder = 1,
			Scrollable = true,
			Default = true,
		})
		homeTab:BuildHomeDashboard()
	end

	if tabConfig.Executors ~= false then
		local executorsTab = window:CreateTab({
			Name = "Executors",
			Section = interfaceSection,
			Icon = "terminal",
			IconSize = UDim2.fromOffset(15, 15),
			LayoutOrder = 8999,
			Scrollable = true,
		})
		executorsTab:BuildExecutorPanel()
	end

	if tabConfig.Settings ~= false then
		window:BuildSettingsPanel(interfaceSection)
	end

	local Monterey = {
		Window = window,
		UILibrary = UILibrary,
		Config = cfg,
		ThemePresets = UILibrary.ThemePresets,
	}

	function Monterey:AddTab(tabName, iconName, singleColumn)
		return window:CreateTab(tabName, iconName, singleColumn)
	end

	function Monterey:Notify(opts)
		return window:Notify(opts)
	end

	function Monterey:AddSection(sectionOpts)
		return window:CreateSection(sectionOpts)
	end

	function Monterey:AddFunctionCheck(def)
		return UILibrary.AddFunctionCheck(def)
	end

	function Monterey:AddFunctionChecks(list)
		return UILibrary.AddFunctionChecks(list)
	end

	local execEnv = nil
	pcall(function()
		execEnv = getgenv and getgenv() or nil
	end)
	if type(execEnv) == "table" then
		execEnv.Monterey = Monterey
	end

	window:Notify({
		Title = (cfg.Title or "Project Monterey") .. " Ready",
		Text = UILibrary.IsTouchDevice and "Tap the circular button to toggle the menu." or ("Press " .. (cfg.ToggleKey or "RightShift") .. " to toggle the menu."),
		Duration = 4,
	})

	return Monterey
end

local AppInstance = nil

local function FetchRemoteConfig(url)
	local env = nil
	pcall(function()
		env = getgenv and getgenv() or nil
	end)
	env = type(env) == "table" and env or _G

	local raw = nil
	local requestFn = nil
	if type(env.request) == "function" then
		requestFn = env.request
	elseif type(env.http_request) == "function" then
		requestFn = env.http_request
	end
	if requestFn then
		local ok, response = pcall(requestFn, { Url = url, Method = "GET" })
		if ok and type(response) == "table" then
			local body = response.Body or response.body
			if type(body) == "string" and body ~= "" then
				raw = body
			end
		end
	end
	if type(raw) ~= "string" and type(env.game) == "table" and type(env.game.HttpGet) == "function" then
		local ok, body = pcall(function()
			return env.game:HttpGet(url)
		end)
		if ok and type(body) == "string" and body ~= "" then
			raw = body
		end
	end
	if type(raw) ~= "string" then
		return nil
	end
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if ok and type(decoded) == "table" then
		return decoded
	end
	return nil
end

local function MergeConfig(base, override)
	local merged = table.clone(base)
	for key, value in pairs(override) do
		if type(value) == "table" and type(merged[key]) == "table" then
			local nested = table.clone(merged[key])
			for nestedKey, nestedValue in pairs(value) do
				nested[nestedKey] = nestedValue
			end
			merged[key] = nested
		else
			merged[key] = value
		end
	end
	return merged
end

function UILibrary.Start(configOrSelf, maybeConfig)
	local cfg = maybeConfig
	if cfg == nil and type(configOrSelf) == "table" and configOrSelf ~= UILibrary then
		cfg = configOrSelf
	end
	if type(cfg) ~= "table" then
		cfg = {}
	end
	if AppInstance then
		return AppInstance
	end

	if type(cfg.ConfigUrl) == "string" and cfg.ConfigUrl ~= "" then
		local remote = FetchRemoteConfig(cfg.ConfigUrl)
		if remote then
			cfg = MergeConfig(remote, cfg)
		end
	end

	AppInstance = BuildDefaultApp(UILibrary, cfg)
	return AppInstance
end

UILibrary.BuildDefaultApp = BuildDefaultApp

return UILibrary
