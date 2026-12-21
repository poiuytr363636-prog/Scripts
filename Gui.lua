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
UILibrary.Build = "2026-12-21"
UILibrary.HasProfileApi = true

local CustomFontId = "rbxassetid://12187365364"
local function MakeUiFont(weight, fallbackEnum)
	local ok, font = pcall(Font.new, CustomFontId, weight)
	if ok and typeof(font) == "Font" then
		return font
	end
	return Font.fromEnum(fallbackEnum)
end
local UiFont = MakeUiFont(Enum.FontWeight.Regular, Enum.Font.Gotham)
local UiFontMedium = MakeUiFont(Enum.FontWeight.Medium, Enum.Font.GothamMedium)
local UiFontBold = MakeUiFont(Enum.FontWeight.Bold, Enum.Font.GothamBold)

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
	return (function()
		local _ui1 = Instance.new("Frame")
		_ui1.AnchorPoint = Vector2.new(0.5, 0.5)
		_ui1.BorderSizePixel = 0
		do
			local _ui2 = Instance.new("UICorner")
			_ui2.CornerRadius = UDim.new(1, 0)
			_ui2.Parent = _ui1
		end
		return _ui1
	end)()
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
	local root = Instance.new("Frame")
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Size = UDim2.fromOffset(16, 16)
	root.Position = UDim2.new(0, 20, 0.5, 0)
	root.BackgroundTransparency = 1
	root.Parent = parent
	local scale = Instance.new("UIScale")
	scale.Scale = 1
	scale.Parent = root

	local fills = {}
	local strokes = {}
	local imageIcon = nil

	local function AddLine(x, y, w, h, rot, rounded)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromOffset(x, y)
		f.Size = UDim2.fromOffset(w, h)
		f.Rotation = rot or 0
		f.BackgroundColor3 = initialColor
		f.BorderSizePixel = 0
		f.Parent = root
		if rounded ~= false then
			do
				local _ui6 = Instance.new("UICorner")
				_ui6.CornerRadius = UDim.new(1, 0)
				_ui6.Parent = f
			end
		end
		table.insert(fills, f)
		return f
	end

	local function AddOutline(x, y, w, h, corner, thickness)
		local f = Instance.new("Frame")
		f.Position = UDim2.fromOffset(x, y)
		f.Size = UDim2.fromOffset(w, h)
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Parent = root
		do
			local _ui8 = Instance.new("UICorner")
			_ui8.CornerRadius = corner
			_ui8.Parent = f
		end
		local s = Instance.new("UIStroke")
		s.Color = initialColor
		s.Thickness = thickness or 1.5
		s.Parent = f
		table.insert(strokes, s)
		return f
	end

	local resolvedAsset = ResolveIconAsset(iconName)
	if resolvedAsset then
		imageIcon = Instance.new("ImageLabel")
		imageIcon.Size = UDim2.fromScale(1, 1)
		imageIcon.BackgroundTransparency = 1
		imageIcon.ScaleType = Enum.ScaleType.Fit
		imageIcon.Image = resolvedAsset
		imageIcon.ImageColor3 = initialColor
		imageIcon.Parent = root
	elseif name == "discord" then
		imageIcon = Instance.new("ImageLabel")
		imageIcon.Size = UDim2.fromScale(1, 1)
		imageIcon.BackgroundTransparency = 1
		imageIcon.ScaleType = Enum.ScaleType.Fit
		imageIcon.Image = "rbxassetid://86699749765447"
		imageIcon.ImageRectOffset = Vector2.new(256, 0)
		imageIcon.ImageRectSize = Vector2.new(128, 128)
		imageIcon.ImageColor3 = initialColor
		imageIcon.Parent = root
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
	local holder = Instance.new("ImageLabel")
	holder.AnchorPoint = Vector2.new(1, 0.5)
	holder.Size = UDim2.fromOffset(14, 14)
	holder.Position = UDim2.new(1, -10, 0.5, 0)
	holder.BackgroundTransparency = 1
	holder.ScaleType = Enum.ScaleType.Fit
	holder.Image = LucideIcons["chevron-right"]
	holder.ImageColor3 = color
	holder.Parent = parent
	return holder, holder, holder
end

local function CreateListIcon(parent)
	local box = Instance.new("Frame")
	box.Size = UDim2.fromOffset(20, 20)
	box.BackgroundColor3 = Color3.fromRGB(70, 34, 46)
	box.BackgroundTransparency = 0.35
	box.BorderSizePixel = 0
	box.AnchorPoint = Vector2.new(1, 0.5)
	box.Position = UDim2.new(1, -7, 0.5, 0)
	box.Parent = parent
	do
		local _ui14 = Instance.new("UICorner")
		_ui14.CornerRadius = UDim.new(0, 5)
		_ui14.Parent = box
	end
	do
		local _ui15 = Instance.new("ImageLabel")
		_ui15.AnchorPoint = Vector2.new(0.5, 0.5)
		_ui15.Position = UDim2.fromScale(0.5, 0.5)
		_ui15.Size = UDim2.fromOffset(13, 13)
		_ui15.BackgroundTransparency = 1
		_ui15.ScaleType = Enum.ScaleType.Fit
		_ui15.Image = LucideIcons["chevron-right"]
		_ui15.ImageColor3 = StaticColors.TextSecondary
		_ui15.Parent = box
	end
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
	local fallback = Instance.new("TextLabel")
	fallback.Size = UDim2.fromScale(1, 1)
	fallback.BackgroundTransparency = 1
	fallback.RichText = richRed == true
	fallback.Text = richRed and string.format('<font color="%s">%s</font>', StaticColors.BrandAccentHex, fallbackText or brandMonogram) or (fallbackText or brandMonogram)
	fallback.FontFace = UiFontBold
	fallback.TextSize = fontSize or 16
	fallback.TextColor3 = StaticColors.TextPrimary
	fallback.ZIndex = z
	fallback.Parent = parent
	if type(logoImage) ~= "string" or logoImage == "" then
		return
	end
	local pad = insetPx or 0
	local img = Instance.new("ImageLabel")
	img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.Position = UDim2.fromScale(0.5, 0.5)
	img.Size = pad > 0 and UDim2.new(1, -pad, 1, -pad) or UDim2.fromScale(1, 1)
	img.BackgroundTransparency = 1
	img.Image = logoImage
	img.ScaleType = Enum.ScaleType.Crop
	img.ImageTransparency = 0
	img.ZIndex = z + 1
	img.Parent = parent
	do
		local _ui18 = Instance.new("UICorner")
		_ui18.CornerRadius = cornerRadius or UDim.new(0, 8)
		_ui18.Parent = img
	end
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

	local Root = Instance.new("CanvasGroup")
	Root.Name = RandomNodeName()
	Root.Size = UDim2.fromScale(1, 1)
	Root.BackgroundTransparency = 1
	Root.GroupTransparency = 1
	Root.BorderSizePixel = 0
	Root.ZIndex = 90
	Root.Parent = ctx.ScreenGui

	local Backdrop = Instance.new("Frame")
	Backdrop.Size = UDim2.fromScale(1, 1)
	Backdrop.BackgroundColor3 = ink
	Backdrop.BackgroundTransparency = 1
	Backdrop.BorderSizePixel = 0
	Backdrop.ZIndex = 90
	Backdrop.Parent = Root

	local Vignette = Instance.new("Frame")
	Vignette.Size = UDim2.fromScale(1, 1)
	Vignette.BackgroundColor3 = ink
	Vignette.BackgroundTransparency = 1
	Vignette.BorderSizePixel = 0
	Vignette.ZIndex = 91
	Vignette.Parent = Root
	do
		local _ui22 = Instance.new("UIGradient")
		_ui22.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.35),
			NumberSequenceKeypoint.new(0.45, 1),
			NumberSequenceKeypoint.new(1, 0.5),
		})
		_ui22.Rotation = 90
		_ui22.Parent = Vignette
	end

	local GlassHost = Instance.new("CanvasGroup")
	GlassHost.AnchorPoint = Vector2.new(0.5, 0.5)
	GlassHost.Position = UDim2.new(0.5, 0, 0.5, 16)
	GlassHost.Size = UDim2.fromOffset(plateWidth + 26, plateHeight + 26)
	GlassHost.BackgroundTransparency = 1
	GlassHost.BorderSizePixel = 0
	GlassHost.ZIndex = 92
	GlassHost.Parent = Root
	local GlassScale = Instance.new("UIScale")
	GlassScale.Scale = 1.02
	GlassScale.Parent = GlassHost

	local Glass = Instance.new("Frame")
	Glass.AnchorPoint = Vector2.new(0.5, 0.5)
	Glass.Position = UDim2.fromScale(0.5, 0.5)
	Glass.Size = UDim2.fromOffset(plateWidth, plateHeight)
	Glass.BackgroundColor3 = pureWhite
	Glass.BackgroundTransparency = 0.9
	Glass.BorderSizePixel = 0
	Glass.ClipsDescendants = true
	Glass.ZIndex = 93
	Glass.Parent = GlassHost
	do
		local _ui26 = Instance.new("UICorner")
		_ui26.CornerRadius = UDim.new(0, plateRadius)
		_ui26.Parent = Glass
	end
	do
		local _ui27 = Instance.new("UIGradient")
		_ui27.Color = ColorSequence.new(pureWhite, accent)
		_ui27.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.8),
			NumberSequenceKeypoint.new(0.55, 0.88),
			NumberSequenceKeypoint.new(1, 0.96),
		})
		_ui27.Rotation = 112
		_ui27.Parent = Glass
	end

	local BandOverlay = Instance.new("Frame")
	BandOverlay.Size = UDim2.fromScale(1, 1)
	BandOverlay.BackgroundColor3 = pureWhite
	BandOverlay.BackgroundTransparency = 0.94
	BandOverlay.BorderSizePixel = 0
	BandOverlay.ZIndex = 94
	BandOverlay.Parent = Glass
	do
		local _ui29 = Instance.new("UICorner")
		_ui29.CornerRadius = UDim.new(0, plateRadius)
		_ui29.Parent = BandOverlay
	end
	do
		local _ui30 = Instance.new("UIGradient")
		_ui30.Transparency = NumberSequence.new({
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
		})
		_ui30.Rotation = 17
		_ui30.Parent = BandOverlay
	end

	local BottomReflection = Instance.new("Frame")
	BottomReflection.Size = UDim2.fromScale(1, 1)
	BottomReflection.BackgroundColor3 = pureWhite
	BottomReflection.BackgroundTransparency = 0.9
	BottomReflection.BorderSizePixel = 0
	BottomReflection.ZIndex = 94
	BottomReflection.Parent = Glass
	do
		local _ui32 = Instance.new("UICorner")
		_ui32.CornerRadius = UDim.new(0, plateRadius)
		_ui32.Parent = BottomReflection
	end
	do
		local _ui33 = Instance.new("UIGradient")
		_ui33.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.66, 1),
			NumberSequenceKeypoint.new(1, 0.72),
		})
		_ui33.Rotation = 90
		_ui33.Parent = BottomReflection
	end

	local InnerShadow = Instance.new("Frame")
	InnerShadow.Size = UDim2.fromScale(1, 1)
	InnerShadow.BackgroundColor3 = ink
	InnerShadow.BackgroundTransparency = 0.88
	InnerShadow.BorderSizePixel = 0
	InnerShadow.ZIndex = 93
	InnerShadow.Parent = Glass
	do
		local _ui35 = Instance.new("UICorner")
		_ui35.CornerRadius = UDim.new(0, plateRadius)
		_ui35.Parent = InnerShadow
	end
	do
		local _ui36 = Instance.new("UIGradient")
		_ui36.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.60, 1),
			NumberSequenceKeypoint.new(1, 0.35),
		})
		_ui36.Rotation = 90
		_ui36.Parent = InnerShadow
	end

	do
		local _ui37 = Instance.new("Frame")
		_ui37.Position = UDim2.fromOffset(plateRadius, 0)
		_ui37.Size = UDim2.new(1, -plateRadius * 2, 0, 1)
		_ui37.BackgroundColor3 = pureWhite
		_ui37.BackgroundTransparency = 0.42
		_ui37.BorderSizePixel = 0
		_ui37.ZIndex = 95
		_ui37.Parent = Glass
	end

	do
		local _ui38 = Instance.new("Frame")
		_ui38.Position = UDim2.fromOffset(0, plateRadius)
		_ui38.Size = UDim2.new(0, 2, 1, -plateRadius * 2)
		_ui38.BackgroundColor3 = accent
		_ui38.BackgroundTransparency = 0.5
		_ui38.BorderSizePixel = 0
		_ui38.ZIndex = 95
		_ui38.Parent = Glass
	end
	do
		local _ui39 = Instance.new("Frame")
		_ui39.AnchorPoint = Vector2.new(1, 0)
		_ui39.Position = UDim2.new(1, 0, 0, plateRadius)
		_ui39.Size = UDim2.new(0, 2, 1, -plateRadius * 2)
		_ui39.BackgroundColor3 = accentSecondary
		_ui39.BackgroundTransparency = 0.62
		_ui39.BorderSizePixel = 0
		_ui39.ZIndex = 95
		_ui39.Parent = Glass
	end

	local Bevel = Instance.new("Frame")
	Bevel.Position = UDim2.fromOffset(1, 1)
	Bevel.Size = UDim2.new(1, -2, 1, -2)
	Bevel.BackgroundTransparency = 1
	Bevel.BorderSizePixel = 0
	Bevel.ZIndex = 95
	Bevel.Parent = Glass
	do
		local _ui41 = Instance.new("UICorner")
		_ui41.CornerRadius = UDim.new(0, math.max(0, plateRadius - 1))
		_ui41.Parent = Bevel
	end
	do
		local _ui42 = Instance.new("UIStroke")
		_ui42.Color = pureWhite
		_ui42.Thickness = 1
		_ui42.Transparency = 0.52
		_ui42.Parent = Bevel
	end
	do
		local _ui43 = Instance.new("UIStroke")
		_ui43.Color = accentSecondary
		_ui43.Thickness = 1.4
		_ui43.Transparency = 0.68
		_ui43.Parent = Glass
	end

	local Specular = Instance.new("Frame")
	Specular.Size = UDim2.fromScale(1, 1)
	Specular.BackgroundColor3 = pureWhite
	Specular.BackgroundTransparency = 0.72
	Specular.BorderSizePixel = 0
	Specular.ZIndex = 96
	Specular.Parent = Glass
	do
		local _ui45 = Instance.new("UICorner")
		_ui45.CornerRadius = UDim.new(0, plateRadius)
		_ui45.Parent = Specular
	end
	local SpecularGradient = Instance.new("UIGradient")
	SpecularGradient.Color = ColorSequence.new(pureWhite, accent)
	SpecularGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.34, 1),
			NumberSequenceKeypoint.new(0.5, 0.08),
			NumberSequenceKeypoint.new(0.66, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
	SpecularGradient.Rotation = 17
	SpecularGradient.Offset = Vector2.new(-0.95, 0)
	SpecularGradient.Parent = Specular

	local Content = Instance.new("Frame")
	Content.AnchorPoint = Vector2.new(0.5, 0.5)
	Content.Position = UDim2.fromScale(0.5, 0.5)
	Content.Size = UDim2.fromOffset(0, 0)
	Content.AutomaticSize = Enum.AutomaticSize.XY
	Content.BackgroundTransparency = 1
	Content.ZIndex = 95
	Content.Parent = Glass
	do
		local _ui48 = Instance.new("UIListLayout")
		_ui48.FillDirection = Enum.FillDirection.Horizontal
		_ui48.HorizontalAlignment = Enum.HorizontalAlignment.Center
		_ui48.VerticalAlignment = Enum.VerticalAlignment.Center
		_ui48.SortOrder = Enum.SortOrder.LayoutOrder
		_ui48.Padding = UDim.new(0, contentGap)
		_ui48.Parent = Content
	end

	local Badge = Instance.new("Frame")
	Badge.Size = UDim2.fromOffset(badgeSize, badgeSize)
	Badge.LayoutOrder = 1
	Badge.BackgroundColor3 = theme.ElementBg
	Badge.BorderSizePixel = 0
	Badge.ZIndex = 95
	Badge.Parent = Content
	do
		local _ui50 = Instance.new("UICorner")
		_ui50.CornerRadius = UDim.new(0, badgeCorner)
		_ui50.Parent = Badge
	end
	do
		local _ui51 = Instance.new("UIGradient")
		_ui51.Color = ColorSequence.new(accent, accentSecondary)
		_ui51.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55),
			NumberSequenceKeypoint.new(1, 0.9),
		})
		_ui51.Rotation = 135
		_ui51.Parent = Badge
	end
	local BadgeStroke = Instance.new("UIStroke")
	BadgeStroke.Color = pureWhite
	BadgeStroke.Thickness = 1.2
	BadgeStroke.Transparency = 0.35
	BadgeStroke.Parent = Badge
	do
		local _ui53 = Instance.new("UIGradient")
		_ui53.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, accent),
			ColorSequenceKeypoint.new(0.5, pureWhite),
			ColorSequenceKeypoint.new(1, accentSecondary),
		})
		_ui53.Parent = BadgeStroke
	end
	AttachLogoVisual(Badge, ResolveLogoImage(ctx.LogoImage), ctx.LogoText, UDim.new(0, badgeCorner), 4, logoSize, 96, false)

	local TitleLabel = Instance.new("TextLabel")
	TitleLabel.Size = UDim2.fromOffset(0, 0)
	TitleLabel.LayoutOrder = 2
	TitleLabel.AutomaticSize = Enum.AutomaticSize.XY
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.RichText = true
	TitleLabel.Text = ctx.RichTitle or brandName
	TitleLabel.FontFace = UiFontBold
	TitleLabel.TextSize = titleSize
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Center
	TitleLabel.TextYAlignment = Enum.TextYAlignment.Center
	TitleLabel.TextColor3 = StaticColors.TextPrimary
	TitleLabel.ZIndex = 95
	TitleLabel.Parent = Content
	do
		local _ui55 = Instance.new("UIStroke")
		_ui55.Color = ink
		_ui55.Thickness = 1
		_ui55.Transparency = 0.72
		_ui55.Parent = TitleLabel
	end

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
	local windowBgGradient = Instance.new("UIGradient")
	windowBgGradient.Color = MakeTricolorSequence(activeTheme.WindowGradA, activeTheme.WindowGradB)
	windowBgGradient.Rotation = 135
	windowBgGradient.Parent = windowBgLayer
	local windowRaysLayer = Instance.new("Frame")
	windowRaysLayer.Name = "WindowRaysLayer"
	windowRaysLayer.Size = UDim2.fromScale(1, 1)
	windowRaysLayer.BackgroundTransparency = 1
	windowRaysLayer.ClipsDescendants = true
	windowRaysLayer.BorderSizePixel = 0
	windowRaysLayer.ZIndex = 0
	windowRaysLayer.Parent = windowBgLayer
	local glowSpecs = {
		{ x = 0.12, y = 0.08, w = 520, h = 420, alpha = 0.85, speed = 0.7, phase = 0, primary = true },
		{ x = 0.88, y = 0.92, w = 480, h = 380, alpha = 0.87, speed = 0.55, phase = 2.1, primary = false },
	}
	for _, gs in ipairs(glowSpecs) do
		local gl = Instance.new("ImageLabel")
		gl.AnchorPoint = Vector2.new(0.5, 0.5)
		gl.Position = UDim2.fromScale(gs.x, gs.y)
		gl.Size = UDim2.fromOffset(gs.w, gs.h)
		gl.BackgroundTransparency = 1
		gl.Image = Assets.Glow
		gl.ImageColor3 = gs.primary and activeTheme.Accent or activeTheme.AccentSecondary
		gl.ImageTransparency = gs.alpha
		gl.ZIndex = 0
		gl.Parent = windowRaysLayer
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
		local beam = Instance.new("Frame")
		beam.AnchorPoint = Vector2.new(0.5, 0.5)
		beam.Position = UDim2.fromScale(rs.x, 0.5)
		beam.Size = UDim2.new(0, rs.w, 2.4, 0)
		beam.Rotation = rs.rot
		beam.BackgroundColor3 = Color3.new(1, 1, 1)
		beam.BackgroundTransparency = rs.alpha
		beam.BorderSizePixel = 0
		beam.ZIndex = 0
		beam.Parent = windowRaysLayer
		local grad = Instance.new("UIGradient")
		grad.Color = makeRayColorSeq(rs.primary)
		grad.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.24, 0.78),
				NumberSequenceKeypoint.new(0.50, 0.08),
				NumberSequenceKeypoint.new(0.76, 0.78),
				NumberSequenceKeypoint.new(1, 1),
			})
		grad.Rotation = 0
		grad.Parent = beam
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
	local lockState = { Locked = false, Main = nil, Interface = nil, Stub = nil }
	local currentThemeName = cfg.Theme or "Violet"
	local currentCornerRadius = math.clamp(math.round(cfg.CornerRadius or 12), 4, 22)
	local profileAutoSave = cfg.RememberProfile ~= false
	local profileLastSnapshot = ""
	local ProfileFolderPath = "Monterey/Profile"
	local ProfileFilePath = ProfileFolderPath .. "/ui-profile.json"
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
			local sub = Instance.new("Folder")
			sub.Name = RandomNodeName()
			sub.Parent = current
			if depth == 1 then
				rootMount = sub
			end
			current = sub
		end
		mountTarget = current
	end

	local manualDestroy = false
	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = RandomNodeName()
	ScreenGui.ResetOnSpawn = false
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.DisplayOrder = 100
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Parent = mountTarget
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

	local NotifyContainer = Instance.new("Frame")
	NotifyContainer.Name = RandomNodeName()
	NotifyContainer.AnchorPoint = Vector2.new(1, 1)
	NotifyContainer.Position = UDim2.new(1, -14, 1, -14)
	NotifyContainer.Size = UDim2.fromOffset(270, 360)
	NotifyContainer.BackgroundTransparency = 1
	NotifyContainer.ZIndex = 50
	NotifyContainer.Parent = ScreenGui
	do
		local _ui64 = Instance.new("UIListLayout")
		_ui64.VerticalAlignment = Enum.VerticalAlignment.Bottom
		_ui64.HorizontalAlignment = Enum.HorizontalAlignment.Right
		_ui64.Padding = UDim.new(0, 8)
		_ui64.SortOrder = Enum.SortOrder.LayoutOrder
		_ui64.Parent = NotifyContainer
	end

	local WatermarkFrame = Instance.new("TextButton")
	WatermarkFrame.Name = RandomNodeName()
	WatermarkFrame.AnchorPoint = Vector2.new(1, 0)
	WatermarkFrame.Position = UDim2.new(1, -14, 0, 10)
	WatermarkFrame.Size = UDim2.fromOffset(230, 30)
	WatermarkFrame.AutomaticSize = Enum.AutomaticSize.X
	WatermarkFrame.BackgroundColor3 = Color3.new(1, 1, 1)
	WatermarkFrame.BackgroundTransparency = 0.16
	WatermarkFrame.Text = ""
	WatermarkFrame.AutoButtonColor = false
	WatermarkFrame.BorderSizePixel = 0
	WatermarkFrame.Visible = showWatermark and skipIntro
	WatermarkFrame.ZIndex = 45
	WatermarkFrame.Parent = ScreenGui
	do
		local _ui66 = Instance.new("UICorner")
		_ui66.CornerRadius = UDim.new(0, 8)
		_ui66.Parent = WatermarkFrame
	end
	do
		local _ui67 = Instance.new("UIPadding")
		_ui67.PaddingLeft = UDim.new(0, 12)
		_ui67.PaddingRight = UDim.new(0, 12)
		_ui67.Parent = WatermarkFrame
	end
	watermarkRef = WatermarkFrame
	local showWatermarkName = cfg.ShowWatermarkName ~= false
	local wmPrivacyHide = false
	local UpdateWatermarkText

	do
		local WatermarkGradient = Instance.new("UIGradient")
		WatermarkGradient.Color = ColorSequence.new(ActiveTheme.WindowGradA, ActiveTheme.WindowGradB)
		WatermarkGradient.Rotation = 25
		WatermarkGradient.Parent = WatermarkFrame
		local WatermarkStroke = Instance.new("UIStroke")
		WatermarkStroke.Color = Color3.new(1, 1, 1)
		WatermarkStroke.Thickness = 1.2
		WatermarkStroke.Transparency = 0.16
		WatermarkStroke.Parent = WatermarkFrame
		local WatermarkStrokeGrad = Instance.new("UIGradient")
		WatermarkStrokeGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
		WatermarkStrokeGrad.Rotation = 20
		WatermarkStrokeGrad.Parent = WatermarkStroke
		RegisterShimmer(WatermarkStrokeGrad, "wm", WatermarkFrame)

		local WatermarkLabel = Instance.new("TextLabel")
		WatermarkLabel.Size = UDim2.new(0, 0, 1, 0)
		WatermarkLabel.AutomaticSize = Enum.AutomaticSize.X
		WatermarkLabel.BackgroundTransparency = 1
		WatermarkLabel.RichText = true
		WatermarkLabel.Text = ""
		WatermarkLabel.FontFace = UiFontMedium
		WatermarkLabel.TextSize = 11
		WatermarkLabel.TextColor3 = StaticColors.TextPrimary
		WatermarkLabel.Parent = WatermarkFrame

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

	local KeybindListFrame = Instance.new("TextButton")
	KeybindListFrame.Name = RandomNodeName()
	KeybindListFrame.AnchorPoint = Vector2.new(0, 0)
	KeybindListFrame.Position = UDim2.new(0, 14, 0.5, -90)
	KeybindListFrame.Size = UDim2.fromOffset(228, 68)
	KeybindListFrame.BackgroundColor3 = Color3.new(1, 1, 1)
	KeybindListFrame.BackgroundTransparency = 0.14
	KeybindListFrame.Text = ""
	KeybindListFrame.AutoButtonColor = false
	KeybindListFrame.BorderSizePixel = 0
	KeybindListFrame.ClipsDescendants = false
	KeybindListFrame.Visible = showKeybindList and skipIntro
	KeybindListFrame.ZIndex = 44
	KeybindListFrame.Parent = ScreenGui
	do
		local _ui73 = Instance.new("UICorner")
		_ui73.CornerRadius = UDim.new(0, 10)
		_ui73.Parent = KeybindListFrame
	end
	keybindRef = KeybindListFrame

	do
		local KeybindShadow = Instance.new("ImageLabel")
		KeybindShadow.Name = "Shadow"
		KeybindShadow.AnchorPoint = Vector2.new(0.5, 0.5)
		KeybindShadow.Position = UDim2.fromScale(0.5, 0.5)
		KeybindShadow.Size = UDim2.new(1, 28, 1, 28)
		KeybindShadow.BackgroundTransparency = 1
		KeybindShadow.Image = Assets.Shadow
		KeybindShadow.ImageColor3 = Color3.new(0, 0, 0)
		KeybindShadow.ImageTransparency = 0.48
		KeybindShadow.ScaleType = Enum.ScaleType.Slice
		KeybindShadow.SliceCenter = Rect.new(49, 49, 450, 450)
		KeybindShadow.ZIndex = 43
		KeybindShadow.Parent = KeybindListFrame

	local KeybindGradient = Instance.new("UIGradient")
	KeybindGradient.Color = ColorSequence.new(ActiveTheme.WindowGradA, ActiveTheme.WindowGradB)
	KeybindGradient.Rotation = 28
	KeybindGradient.Parent = KeybindListFrame
	local KeybindStroke = Instance.new("UIStroke")
	KeybindStroke.Color = Color3.new(1, 1, 1)
	KeybindStroke.Thickness = 1.2
	KeybindStroke.Transparency = 0.16
	KeybindStroke.Parent = KeybindListFrame
	local KeybindStrokeGrad = Instance.new("UIGradient")
	KeybindStrokeGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
	KeybindStrokeGrad.Rotation = 22
	KeybindStrokeGrad.Parent = KeybindStroke
	RegisterShimmer(KeybindStrokeGrad, "kb", KeybindListFrame)

	local KBHeader = Instance.new("Frame")
	KBHeader.Size = UDim2.new(1, 0, 0, 32)
	KBHeader.BackgroundTransparency = 1
	KBHeader.ZIndex = 45
	KBHeader.Parent = KeybindListFrame

	local KBIconCtrl = CreateVectorIcon(KBHeader, "keyboard", ActiveTheme.Accent)
	KBIconCtrl.Root.Position = UDim2.new(0, 18, 0.5, 0)
	KBIconCtrl.Root.Size = UDim2.fromOffset(14, 14)
	KBIconCtrl.SetZIndex(46)

	local KBTitleLabel = Instance.new("TextLabel")
	KBTitleLabel.Position = UDim2.fromOffset(32, 0)
	KBTitleLabel.Size = UDim2.new(1, -102, 1, 0)
	KBTitleLabel.BackgroundTransparency = 1
	KBTitleLabel.Text = "Keybinds"
	KBTitleLabel.FontFace = UiFontBold
	KBTitleLabel.TextSize = 12
	KBTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	KBTitleLabel.TextColor3 = StaticColors.TextPrimary
	KBTitleLabel.ZIndex = 46
	KBTitleLabel.Parent = KBHeader

	local KBCountPill = Instance.new("Frame")
	KBCountPill.AnchorPoint = Vector2.new(1, 0.5)
	KBCountPill.Position = UDim2.new(1, -10, 0.5, 0)
	KBCountPill.Size = UDim2.fromOffset(58, 18)
	KBCountPill.BackgroundColor3 = ActiveTheme.ElementBg
	KBCountPill.BackgroundTransparency = 0.2
	KBCountPill.BorderSizePixel = 0
	KBCountPill.ZIndex = 46
	KBCountPill.Parent = KBHeader
	do
		local _ui81 = Instance.new("UICorner")
		_ui81.CornerRadius = UDim.new(1, 0)
		_ui81.Parent = KBCountPill
	end
	local KBCountStroke = Instance.new("UIStroke")
	KBCountStroke.Color = ActiveTheme.Accent
	KBCountStroke.Thickness = 1
	KBCountStroke.Transparency = 0.45
	KBCountStroke.Parent = KBCountPill
	local KBCountLabel = Instance.new("TextLabel")
	KBCountLabel.Size = UDim2.fromScale(1, 1)
	KBCountLabel.BackgroundTransparency = 1
	KBCountLabel.Text = "0 active"
	KBCountLabel.FontFace = UiFontMedium
	KBCountLabel.TextSize = 10
	KBCountLabel.TextColor3 = StaticColors.TextPrimary
	KBCountLabel.ZIndex = 47
	KBCountLabel.Parent = KBCountPill

	local KBDivider = Instance.new("Frame")
	KBDivider.Position = UDim2.fromOffset(10, 32)
	KBDivider.Size = UDim2.new(1, -20, 0, 1)
	KBDivider.BackgroundColor3 = Color3.new(1, 1, 1)
	KBDivider.BackgroundTransparency = 0.35
	KBDivider.BorderSizePixel = 0
	KBDivider.ZIndex = 45
	KBDivider.Parent = KeybindListFrame
	local KBDividerGrad = Instance.new("UIGradient")
	KBDividerGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
	KBDividerGrad.Parent = KBDivider

	local KBContainer = Instance.new("Frame")
	KBContainer.Position = UDim2.fromOffset(8, 38)
	KBContainer.Size = UDim2.new(1, -16, 0, 24)
	KBContainer.BackgroundTransparency = 1
	KBContainer.ClipsDescendants = false
	KBContainer.ZIndex = 45
	KBContainer.Parent = KeybindListFrame
	local KBListLayout = Instance.new("UIListLayout")
	KBListLayout.Padding = UDim.new(0, 4)
	KBListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	KBListLayout.Parent = KBContainer

	local KBEmptyLabel = Instance.new("TextLabel")
	KBEmptyLabel.Size = UDim2.new(1, 0, 0, 22)
	KBEmptyLabel.BackgroundTransparency = 1
	KBEmptyLabel.Text = "No active keybinds"
	KBEmptyLabel.FontFace = UiFont
	KBEmptyLabel.TextSize = 11
	KBEmptyLabel.TextColor3 = StaticColors.TextMuted
	KBEmptyLabel.Visible = false
	KBEmptyLabel.ZIndex = 46
	KBEmptyLabel.Parent = KBContainer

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
		local Row = Instance.new("Frame")
		Row.Size = UDim2.new(1, 0, 0, 24)
		Row.BackgroundColor3 = ActiveTheme.ElementBg
		Row.BackgroundTransparency = opts.Active and 0.42 or 0.78
		Row.BorderSizePixel = 0
		Row.ZIndex = 46
		Row.Parent = KBContainer
		do
			local _ui90 = Instance.new("UICorner")
			_ui90.CornerRadius = UDim.new(0, 6)
			_ui90.Parent = Row
		end
		local RowStroke = Instance.new("UIStroke")
		RowStroke.Color = opts.Active and ActiveTheme.Accent or ActiveTheme.Border
		RowStroke.Thickness = 1
		RowStroke.Transparency = opts.Active and 0.45 or 0.85
		RowStroke.Parent = Row
		local Dot = Instance.new("Frame")
		Dot.AnchorPoint = Vector2.new(0, 0.5)
		Dot.Position = UDim2.new(0, 8, 0.5, 0)
		Dot.Size = UDim2.fromOffset(6, 6)
		Dot.BackgroundColor3 = opts.Active and ActiveTheme.Accent or StaticColors.TextMuted
		Dot.BorderSizePixel = 0
		Dot.ZIndex = 47
		Dot.Parent = Row
		do
			local _ui93 = Instance.new("UICorner")
			_ui93.CornerRadius = UDim.new(1, 0)
			_ui93.Parent = Dot
		end
		local NameLbl = Instance.new("TextLabel")
		NameLbl.Position = UDim2.fromOffset(20, 0)
		NameLbl.Size = UDim2.new(1, -90, 1, 0)
		NameLbl.BackgroundTransparency = 1
		NameLbl.Text = opts.Title
		NameLbl.FontFace = UiFontMedium
		NameLbl.TextSize = 11
		NameLbl.TextXAlignment = Enum.TextXAlignment.Left
		NameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		NameLbl.TextColor3 = opts.Active and StaticColors.TextPrimary or StaticColors.TextSecondary
		NameLbl.ZIndex = 47
		NameLbl.Parent = Row
		local KeyPill = Instance.new("Frame")
		KeyPill.AnchorPoint = Vector2.new(1, 0.5)
		KeyPill.Position = UDim2.new(1, -5, 0.5, 0)
		KeyPill.Size = UDim2.fromOffset(62, 18)
		KeyPill.BackgroundColor3 = opts.Active and ActiveTheme.Accent or ActiveTheme.ElementBg
		KeyPill.BackgroundTransparency = opts.Active and 0.18 or 0.25
		KeyPill.BorderSizePixel = 0
		KeyPill.ZIndex = 47
		KeyPill.Parent = Row
		do
			local _ui96 = Instance.new("UICorner")
			_ui96.CornerRadius = UDim.new(0, 5)
			_ui96.Parent = KeyPill
		end
		local PillStroke = Instance.new("UIStroke")
		PillStroke.Color = opts.Active and ActiveTheme.Accent or ActiveTheme.Border
		PillStroke.Thickness = 1
		PillStroke.Transparency = opts.Active and 0.22 or 0.55
		PillStroke.Parent = KeyPill
		local KeyText = Instance.new("TextLabel")
		KeyText.Size = UDim2.fromScale(1, 1)
		KeyText.BackgroundTransparency = 1
		KeyText.Text = ""
		KeyText.FontFace = UiFontBold
		KeyText.TextSize = 10
		KeyText.TextColor3 = opts.Active and ActiveTheme.AccentText or StaticColors.TextSecondary
		KeyText.ZIndex = 48
		KeyText.Parent = KeyPill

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

	local CircleToggleBtn = Instance.new("TextButton")
	CircleToggleBtn.Name = RandomNodeName()
	CircleToggleBtn.AnchorPoint = Vector2.new(0.5, 0)
	CircleToggleBtn.Position = UDim2.new(0.5, 0, 0, 10)
	CircleToggleBtn.Size = UDim2.fromOffset(44, 44)
	CircleToggleBtn.BackgroundColor3 = Color3.new(1, 1, 1)
	CircleToggleBtn.BackgroundTransparency = 0.12
	CircleToggleBtn.Text = ""
	CircleToggleBtn.AutoButtonColor = false
	CircleToggleBtn.Visible = IsTouchDevice and skipIntro
	CircleToggleBtn.ZIndex = 45
	CircleToggleBtn.Parent = ScreenGui
	do
		local _ui100 = Instance.new("UICorner")
		_ui100.CornerRadius = UDim.new(1, 0)
		_ui100.Parent = CircleToggleBtn
	end
	local CircleScale = Instance.new("UIScale")
	CircleScale.Scale = 1
	CircleScale.Parent = CircleToggleBtn
	circleBtnRef = CircleToggleBtn
	do
		local CircleGradient = Instance.new("UIGradient")
		CircleGradient.Color = ColorSequence.new(ActiveTheme.WindowGradA, ActiveTheme.WindowGradB)
		CircleGradient.Rotation = 45
		CircleGradient.Parent = CircleToggleBtn
		local CircleStroke = Instance.new("UIStroke")
		CircleStroke.Color = Color3.new(1, 1, 1)
		CircleStroke.Thickness = 1.3
		CircleStroke.Transparency = 0.14
		CircleStroke.Parent = CircleToggleBtn
		local CircleStrokeGrad = Instance.new("UIGradient")
		CircleStrokeGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
		CircleStrokeGrad.Rotation = 0
		CircleStrokeGrad.Parent = CircleStroke
		RegisterShimmer(CircleStrokeGrad, "circle", CircleToggleBtn)

		local PulseGlow = Instance.new("ImageLabel")
		PulseGlow.AnchorPoint = Vector2.new(0.5, 0.5)
		PulseGlow.Position = UDim2.fromScale(0.5, 0.5)
		PulseGlow.Size = UDim2.fromScale(1.62, 1.62)
		PulseGlow.BackgroundTransparency = 1
		PulseGlow.Image = Assets.Glow
		PulseGlow.ImageColor3 = ActiveTheme.Accent
		PulseGlow.ImageTransparency = 0.54
		PulseGlow.ZIndex = 0
		PulseGlow.Parent = CircleToggleBtn
		local pulseRings = {}
		for _, ph in ipairs({ 0, 0.5 }) do
			local rFrame = Instance.new("Frame")
			rFrame.AnchorPoint = Vector2.new(0.5, 0.5)
			rFrame.Position = UDim2.fromScale(0.5, 0.5)
			rFrame.Size = UDim2.fromScale(1, 1)
			rFrame.BackgroundTransparency = 1
			rFrame.BorderSizePixel = 0
			rFrame.ZIndex = 0
			rFrame.Parent = CircleToggleBtn
			do
				local _ui107 = Instance.new("UICorner")
				_ui107.CornerRadius = UDim.new(1, 0)
				_ui107.Parent = rFrame
			end
			local rStroke = Instance.new("UIStroke")
			rStroke.Color = ActiveTheme.Accent
			rStroke.Thickness = 1.6
			rStroke.Transparency = 0.35
			rStroke.Parent = rFrame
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

	local MainFrame = Instance.new("Frame")
	MainFrame.Name = RandomNodeName()
	MainFrame.Size = UDim2.fromOffset(initialSize.X, initialSize.Y)
	MainFrame.Position = UDim2.fromScale(0.5, 0.5)
	MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	MainFrame.BackgroundTransparency = 1
	MainFrame.BorderSizePixel = 0
	MainFrame.Visible = skipIntro
	MainFrame.Parent = ScreenGui
	local blurGlowLayers = {}
	local ApplyBlurGlow
	do
		local BlurGlowHost = Instance.new("Frame")
		BlurGlowHost.Name = "WindowBlurGlow"
		BlurGlowHost.AnchorPoint = Vector2.new(0.5, 0.5)
		BlurGlowHost.Position = UDim2.fromScale(0.5, 0.5)
		BlurGlowHost.Size = UDim2.fromScale(1, 1)
		BlurGlowHost.BackgroundTransparency = 1
		BlurGlowHost.BorderSizePixel = 0
		BlurGlowHost.Active = false
		BlurGlowHost.ZIndex = 0
		BlurGlowHost.Parent = MainFrame
		local glowSpecs = {
			{ Thickness = 3, BaseAlpha = 0.87, Lite = true },
			{ Thickness = 6, BaseAlpha = 0.90, Lite = false },
			{ Thickness = 11, BaseAlpha = 0.92, Lite = true },
			{ Thickness = 16, BaseAlpha = 0.95, Lite = false },
			{ Thickness = 22, BaseAlpha = 0.972, Lite = true },
		}
		for idx, spec in ipairs(glowSpecs) do
			local layer = Instance.new("Frame")
			layer.Name = "BlurLayer" .. idx
			layer.AnchorPoint = Vector2.new(0.5, 0.5)
			layer.Position = UDim2.fromScale(0.5, 0.5)
			layer.Size = UDim2.fromScale(1, 1)
			layer.BackgroundTransparency = 1
			layer.BorderSizePixel = 0
			layer.Active = false
			layer.Visible = (not lowPerfMode) or spec.Lite
			layer.ZIndex = 0
			layer.Parent = BlurGlowHost
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, baseCornerRadius)
			corner.Parent = layer
			local stroke = Instance.new("UIStroke")
			stroke.Color = Color3.new(1, 1, 1)
			stroke.Thickness = spec.Thickness
			stroke.Transparency = skipIntro and spec.BaseAlpha or 1
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.LineJoinMode = Enum.LineJoinMode.Round
			stroke.Parent = layer
			local grad = Instance.new("UIGradient")
			grad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
			grad.Rotation = 35
			grad.Parent = stroke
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
	local MainCorner = Instance.new("UICorner")
	MainCorner.CornerRadius = UDim.new(0, baseCornerRadius)
	MainCorner.Parent = MainFrame
	local MainStroke = Instance.new("UIStroke")
	MainStroke.Color = Color3.new(1, 1, 1)
	MainStroke.Thickness = 1.4
	MainStroke.Transparency = 0.18
	MainStroke.Parent = MainFrame
	local MainStrokeGradient = Instance.new("UIGradient")
	MainStrokeGradient.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
	MainStrokeGradient.Rotation = 35
	MainStrokeGradient.Parent = MainStroke
	RegisterShimmer(MainStrokeGradient, "win", MainFrame)

	local WindowScale = Instance.new("UIScale")
	WindowScale.Scale = 0.90 * userUIScale
	WindowScale.Parent = MainFrame

	local ClipGroup = Instance.new("CanvasGroup")
	ClipGroup.Name = "ClipGroup"
	ClipGroup.Size = UDim2.fromScale(1, 1)
	ClipGroup.BackgroundTransparency = 1
	ClipGroup.GroupTransparency = 1
	ClipGroup.BorderSizePixel = 0
	ClipGroup.ZIndex = 1
	ClipGroup.Parent = MainFrame
	local ClipCorner = Instance.new("UICorner")
	ClipCorner.CornerRadius = UDim.new(0, baseCornerRadius)
	ClipCorner.Parent = ClipGroup

	local WindowBgLayer = Instance.new("Frame")
	WindowBgLayer.Name = "WindowBgLayer"
	WindowBgLayer.Size = UDim2.fromScale(1, 1)
	WindowBgLayer.BackgroundColor3 = Color3.new(1, 1, 1)
	WindowBgLayer.BackgroundTransparency = baseGlassAlpha
	WindowBgLayer.BorderSizePixel = 0
	WindowBgLayer.ZIndex = 0
	WindowBgLayer.Parent = ClipGroup
	BuildWindowRays(WindowBgLayer, ActiveTheme, rayEntries, MainStrokeGradient, OnThemeUpdate)

	if skipIntro then
		Tween(WindowScale, Easing.WindowIn, { Scale = userUIScale })
		Tween(ClipGroup, Easing.Smooth, { GroupTransparency = 0 })
	end

	local Sidebar = Instance.new("Frame")
	Sidebar.Name = "Sidebar"
	Sidebar.Size = UDim2.new(0, 200, 1, 0)
	Sidebar.BackgroundColor3 = ActiveTheme.SidebarBg
	Sidebar.BackgroundTransparency = math.clamp(baseGlassAlpha * 0.42 + 0.06, 0.08, 0.38)
	Sidebar.BorderSizePixel = 0
	Sidebar.ZIndex = 2
	Sidebar.Parent = ClipGroup

	local SidebarDivider = Instance.new("Frame")
	SidebarDivider.Size = UDim2.new(0, 1, 1, 0)
	SidebarDivider.Position = UDim2.fromOffset(200, 0)
	SidebarDivider.BackgroundColor3 = Color3.new(1, 1, 1)
	SidebarDivider.BackgroundTransparency = 0.42
	SidebarDivider.BorderSizePixel = 0
	SidebarDivider.ZIndex = 2
	SidebarDivider.Parent = ClipGroup
	do
		local SidebarDividerGrad = Instance.new("UIGradient")
		SidebarDividerGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
		SidebarDividerGrad.Rotation = 90
		SidebarDividerGrad.Parent = SidebarDivider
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

	local TrafficHolder = Instance.new("Frame")
	TrafficHolder.Size = UDim2.new(1, 0, 0, 46)
	TrafficHolder.BackgroundTransparency = 1
	TrafficHolder.Parent = Sidebar

	local function MakeDot(kind, xOffset, onClick)
		local isClose = kind == "close"
		local btn = Instance.new("TextButton")
		btn.AnchorPoint = Vector2.new(0, 0.5)
		btn.Size = UDim2.fromOffset(24, 22)
		btn.Position = UDim2.fromOffset(xOffset, 23)
		btn.BackgroundColor3 = ActiveTheme.ElementBg
		btn.BackgroundTransparency = 0.28
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.BorderSizePixel = 0
		btn.Parent = TrafficHolder
		do
			local _ui127 = Instance.new("UICorner")
			_ui127.CornerRadius = UDim.new(0, 6)
			_ui127.Parent = btn
		end
		local btnScale = Instance.new("UIScale")
		btnScale.Scale = 1
		btnScale.Parent = btn
		local btnStroke = Instance.new("UIStroke")
		btnStroke.Color = ActiveTheme.Border
		btnStroke.Thickness = 1
		btnStroke.Transparency = 0.45
		btnStroke.Parent = btn
		local glyphParts = {}
		if kind == "min" then
			local bar = Instance.new("Frame")
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			bar.Position = UDim2.fromScale(0.5, 0.5)
			bar.Size = UDim2.fromOffset(9, 2)
			bar.BackgroundColor3 = StaticColors.TextSecondary
			bar.BorderSizePixel = 0
			bar.Parent = btn
			do
				local _ui131 = Instance.new("UICorner")
				_ui131.CornerRadius = UDim.new(1, 0)
				_ui131.Parent = bar
			end
			table.insert(glyphParts, bar)
		elseif kind == "max" then
			local sq = Instance.new("Frame")
			sq.AnchorPoint = Vector2.new(0.5, 0.5)
			sq.Position = UDim2.fromScale(0.5, 0.5)
			sq.Size = UDim2.fromOffset(9, 9)
			sq.BackgroundTransparency = 1
			sq.BorderSizePixel = 0
			sq.Parent = btn
			do
				local _ui133 = Instance.new("UICorner")
				_ui133.CornerRadius = UDim.new(0, 2)
				_ui133.Parent = sq
			end
			local sqStroke = Instance.new("UIStroke")
			sqStroke.Color = StaticColors.TextSecondary
			sqStroke.Thickness = 1.4
			sqStroke.Parent = sq
			table.insert(glyphParts, sqStroke)
		else
			for _, rot in ipairs({ 45, -45 }) do
				local arm = Instance.new("Frame")
				arm.AnchorPoint = Vector2.new(0.5, 0.5)
				arm.Position = UDim2.fromScale(0.5, 0.5)
				arm.Size = UDim2.fromOffset(11, 2)
				arm.Rotation = rot
				arm.BackgroundColor3 = StaticColors.TextSecondary
				arm.BorderSizePixel = 0
				arm.Parent = btn
				do
					local _ui136 = Instance.new("UICorner")
					_ui136.CornerRadius = UDim.new(1, 0)
					_ui136.Parent = arm
				end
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

	local BrandHeader = Instance.new("Frame")
	BrandHeader.Size = UDim2.new(1, -20, 0, 42)
	BrandHeader.Position = UDim2.fromOffset(10, 48)
	BrandHeader.BackgroundTransparency = 1
	BrandHeader.Parent = Sidebar

	do
		local LogoBadge = Instance.new("Frame")
		LogoBadge.Size = UDim2.fromOffset(30, 30)
		LogoBadge.Position = UDim2.fromOffset(2, 6)
		LogoBadge.BackgroundColor3 = Color3.new(1, 1, 1)
		LogoBadge.BackgroundTransparency = 0.35
		LogoBadge.BorderSizePixel = 0
		LogoBadge.Parent = BrandHeader
		do
			local _ui139 = Instance.new("UICorner")
			_ui139.CornerRadius = UDim.new(0, 8)
			_ui139.Parent = LogoBadge
		end
		local LogoGrad = Instance.new("UIGradient")
		LogoGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, Color3.fromRGB(255, 170, 182))
		LogoGrad.Rotation = 45
		LogoGrad.Parent = LogoBadge
		RegisterShimmer(LogoGrad, "win", MainFrame)
		local LogoStroke = Instance.new("UIStroke")
		LogoStroke.Color = ActiveTheme.AccentSecondary
		LogoStroke.Thickness = 1
		LogoStroke.Transparency = 0.4
		LogoStroke.Parent = LogoBadge
		AttachLogoVisual(LogoBadge, ResolveLogoImage(cfg.LogoImage), logoText, UDim.new(0, 8), 2, 16, 2, false)
		OnThemeUpdate(function()
			LogoGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary:Lerp(ActiveTheme.Accent, 0.35))
			Tween(LogoStroke, Easing.Fast, { Color = ActiveTheme.BorderLight })
		end)
	end

	local BrandTitleLabel = Instance.new("TextLabel")
	BrandTitleLabel.Size = UDim2.new(1, -44, 0, 17)
	BrandTitleLabel.Position = UDim2.fromOffset(40, 5)
	BrandTitleLabel.BackgroundTransparency = 1
	BrandTitleLabel.RichText = true
	BrandTitleLabel.Text = FormatBrandTitle(windowTitle, ActiveTheme.Accent)
	BrandTitleLabel.FontFace = UiFontBold
	BrandTitleLabel.TextSize = 14
	BrandTitleLabel.TextScaled = true
	BrandTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	BrandTitleLabel.TextTruncate = Enum.TextTruncate.None
	BrandTitleLabel.TextColor3 = StaticColors.TextPrimary
	BrandTitleLabel.Parent = BrandHeader
	do
		local _ui143 = Instance.new("UITextSizeConstraint")
		_ui143.MaxTextSize = 14
		_ui143.MinTextSize = 9
		_ui143.Parent = BrandTitleLabel
	end
	OnThemeUpdate(function()
		BrandTitleLabel.Text = FormatBrandTitle(windowTitle, ActiveTheme.Accent)
	end)

	telemetry.brandSubtitleLabel = Instance.new("TextLabel")
	telemetry.brandSubtitleLabel.Size = UDim2.new(1, -44, 0, 14)
	telemetry.brandSubtitleLabel.Position = UDim2.fromOffset(40, 23)
	telemetry.brandSubtitleLabel.BackgroundTransparency = 1
	telemetry.brandSubtitleLabel.Text = windowSubtitle or brandVersion
	telemetry.brandSubtitleLabel.FontFace = UiFont
	telemetry.brandSubtitleLabel.TextSize = 10
	telemetry.brandSubtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	telemetry.brandSubtitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	telemetry.brandSubtitleLabel.TextColor3 = StaticColors.TextSecondary
	telemetry.brandSubtitleLabel.Parent = BrandHeader

	local TabList = Instance.new("ScrollingFrame")
	TabList.Size = UDim2.new(1, -14, 1, -158)
	TabList.Position = UDim2.fromOffset(7, 98)
	TabList.BackgroundTransparency = 1
	TabList.BorderSizePixel = 0
	TabList.ScrollBarThickness = 0
	TabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
	TabList.CanvasSize = UDim2.new(0, 0, 0, 0)
	TabList.Parent = Sidebar
	do
		local _ui146 = Instance.new("UIListLayout")
		_ui146.Padding = UDim.new(0, 4)
		_ui146.SortOrder = Enum.SortOrder.LayoutOrder
		_ui146.Parent = TabList
	end

	local UserFooter = Instance.new("Frame")
	UserFooter.Size = UDim2.new(1, -16, 0, 44)
	UserFooter.Position = UDim2.new(0, 8, 1, -52)
	UserFooter.BackgroundColor3 = ActiveTheme.CardBg
	UserFooter.BackgroundTransparency = 0.35
	UserFooter.BorderSizePixel = 0
	UserFooter.Parent = Sidebar
	do
		local _ui148 = Instance.new("UICorner")
		_ui148.CornerRadius = UDim.new(0, 8)
		_ui148.Parent = UserFooter
	end
	do
		local UserFooterStroke = Instance.new("UIStroke")
		UserFooterStroke.Color = ActiveTheme.Border
		UserFooterStroke.Thickness = 1
		UserFooterStroke.Transparency = 0.4
		UserFooterStroke.Parent = UserFooter
		OnThemeUpdate(function()
			Tween(UserFooter, Easing.Fast, { BackgroundColor3 = ActiveTheme.CardBg })
			Tween(UserFooterStroke, Easing.Fast, { Color = ActiveTheme.Border })
		end)
	end

	local Avatar = Instance.new("ImageLabel")
	Avatar.Size = UDim2.fromOffset(28, 28)
	Avatar.Position = UDim2.fromOffset(8, 8)
	Avatar.BackgroundColor3 = ActiveTheme.ElementBg
	Avatar.BackgroundTransparency = 0.3
	Avatar.BorderSizePixel = 0
	Avatar.Image = Assets.Avatar
	Avatar.ScaleType = Enum.ScaleType.Crop
	Avatar.Parent = UserFooter
	do
		local _ui151 = Instance.new("UICorner")
		_ui151.CornerRadius = UDim.new(1, 0)
		_ui151.Parent = Avatar
	end
	do
		local _ui152 = Instance.new("UIStroke")
		_ui152.Color = ActiveTheme.BorderLight
		_ui152.Thickness = 1
		_ui152.Transparency = 0.4
		_ui152.Parent = Avatar
	end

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

	do
		local _ui153 = Instance.new("Frame")
		_ui153.Size = UDim2.fromOffset(8, 8)
		_ui153.Position = UDim2.fromOffset(29, 29)
		_ui153.BackgroundColor3 = StaticColors.OnlineGreen
		_ui153.BorderSizePixel = 0
		_ui153.Parent = UserFooter
		do
			local _ui154 = Instance.new("UICorner")
			_ui154.CornerRadius = UDim.new(1, 0)
			_ui154.Parent = _ui153
		end
		do
			local _ui155 = Instance.new("UIStroke")
			_ui155.Color = ActiveTheme.CardBg
			_ui155.Thickness = 2
			_ui155.Parent = _ui153
		end
	end

	local FooterNameLabel = Instance.new("TextLabel")
	FooterNameLabel.Size = UDim2.new(1, -44, 0, 15)
	FooterNameLabel.Position = UDim2.fromOffset(42, 8)
	FooterNameLabel.BackgroundTransparency = 1
	FooterNameLabel.Text = GetPlayerDisplayName()
	FooterNameLabel.FontFace = UiFontMedium
	FooterNameLabel.TextSize = 11
	FooterNameLabel.TextXAlignment = Enum.TextXAlignment.Left
	FooterNameLabel.TextTruncate = Enum.TextTruncate.AtEnd
	FooterNameLabel.TextColor3 = StaticColors.TextPrimary
	FooterNameLabel.Parent = UserFooter

	local FooterGameLabel = Instance.new("TextLabel")
	FooterGameLabel.Size = UDim2.new(1, -44, 0, 12)
	FooterGameLabel.Position = UDim2.fromOffset(42, 24)
	FooterGameLabel.BackgroundTransparency = 1
	FooterGameLabel.Text = gameName
	FooterGameLabel.FontFace = UiFont
	FooterGameLabel.TextSize = 10
	FooterGameLabel.TextXAlignment = Enum.TextXAlignment.Left
	FooterGameLabel.TextTruncate = Enum.TextTruncate.AtEnd
	FooterGameLabel.TextColor3 = StaticColors.TextSecondary
	FooterGameLabel.Parent = UserFooter
	telemetry.footerGameLabel = FooterGameLabel

	local ContentArea = Instance.new("Frame")
	ContentArea.Name = "ContentArea"
	ContentArea.Size = UDim2.new(1, -201, 1, 0)
	ContentArea.Position = UDim2.fromOffset(201, 0)
	ContentArea.BackgroundTransparency = 1
	ContentArea.ZIndex = 2
	ContentArea.Parent = ClipGroup

	local TopBar = Instance.new("Frame")
	TopBar.Size = UDim2.new(1, 0, 0, 46)
	TopBar.BackgroundTransparency = 1
	TopBar.Parent = ContentArea

	local TopBarLeft = Instance.new("Frame")
	TopBarLeft.Position = UDim2.fromOffset(16, 0)
	TopBarLeft.Size = UDim2.new(1, -306, 1, 0)
	TopBarLeft.BackgroundTransparency = 1
	TopBarLeft.ClipsDescendants = true
	TopBarLeft.Parent = TopBar
	do
		local _ui161 = Instance.new("UIListLayout")
		_ui161.FillDirection = Enum.FillDirection.Horizontal
		_ui161.VerticalAlignment = Enum.VerticalAlignment.Center
		_ui161.Padding = UDim.new(0, 10)
		_ui161.SortOrder = Enum.SortOrder.LayoutOrder
		_ui161.Parent = TopBarLeft
	end
	telemetry.topBarLeft = TopBarLeft

	local TopBarTitle = Instance.new("TextLabel")
	TopBarTitle.LayoutOrder = 1
	TopBarTitle.Size = UDim2.new(0, 0, 1, 0)
	TopBarTitle.AutomaticSize = Enum.AutomaticSize.X
	TopBarTitle.BackgroundTransparency = 1
	TopBarTitle.Text = ""
	TopBarTitle.FontFace = UiFontMedium
	TopBarTitle.TextSize = 14
	TopBarTitle.TextXAlignment = Enum.TextXAlignment.Left
	TopBarTitle.TextTruncate = Enum.TextTruncate.AtEnd
	TopBarTitle.TextColor3 = StaticColors.TextPrimary
	TopBarTitle.Parent = TopBarLeft

	do
		local discordColor = Color3.fromRGB(88, 101, 242)
		local DiscordBtn = Instance.new("TextButton")
		DiscordBtn.LayoutOrder = 2
		DiscordBtn.Size = UDim2.fromOffset(0, 27)
		DiscordBtn.AutomaticSize = Enum.AutomaticSize.X
		DiscordBtn.BackgroundColor3 = discordColor
		DiscordBtn.BackgroundTransparency = 0.72
		DiscordBtn.Text = ""
		DiscordBtn.AutoButtonColor = false
		DiscordBtn.BorderSizePixel = 0
		DiscordBtn.ClipsDescendants = true
		DiscordBtn.Parent = TopBarLeft
		do
			local _ui164 = Instance.new("UICorner")
			_ui164.CornerRadius = UDim.new(0, 7)
			_ui164.Parent = DiscordBtn
		end
		do
			local _ui165 = Instance.new("UIPadding")
			_ui165.PaddingLeft = UDim.new(0, 10)
			_ui165.PaddingRight = UDim.new(0, 11)
			_ui165.Parent = DiscordBtn
		end
		do
			local _ui166 = Instance.new("UIListLayout")
			_ui166.FillDirection = Enum.FillDirection.Horizontal
			_ui166.VerticalAlignment = Enum.VerticalAlignment.Center
			_ui166.Padding = UDim.new(0, 6)
			_ui166.SortOrder = Enum.SortOrder.LayoutOrder
			_ui166.Parent = DiscordBtn
		end
		local DiscordScale = Instance.new("UIScale")
		DiscordScale.Scale = 1
		DiscordScale.Parent = DiscordBtn
		local DiscordStroke = Instance.new("UIStroke")
		DiscordStroke.Color = Color3.fromRGB(132, 144, 255)
		DiscordStroke.Thickness = 1
		DiscordStroke.Transparency = 0.42
		DiscordStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		DiscordStroke.Parent = DiscordBtn
		local DiscordIconHolder = Instance.new("Frame")
		DiscordIconHolder.LayoutOrder = 1
		DiscordIconHolder.Size = UDim2.fromOffset(16, 16)
		DiscordIconHolder.BackgroundTransparency = 1
		DiscordIconHolder.Parent = DiscordBtn
		local DiscordIconCtrl = CreateVectorIcon(DiscordIconHolder, "discord", Color3.fromRGB(224, 230, 255))
		DiscordIconCtrl.Root.Position = UDim2.fromScale(0.5, 0.5)
		DiscordIconCtrl.Root.Size = UDim2.fromOffset(16, 16)
		local DiscordLbl = Instance.new("TextLabel")
		DiscordLbl.LayoutOrder = 2
		DiscordLbl.Size = UDim2.new(0, 0, 1, 0)
		DiscordLbl.AutomaticSize = Enum.AutomaticSize.X
		DiscordLbl.BackgroundTransparency = 1
		DiscordLbl.Text = "Discord"
		DiscordLbl.FontFace = UiFontBold
		DiscordLbl.TextSize = 12
		DiscordLbl.TextColor3 = Color3.fromRGB(238, 241, 255)
		DiscordLbl.Parent = DiscordBtn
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
	local SearchToggleBtn = Instance.new("TextButton")
	SearchToggleBtn.Name = "SearchToggleBtn"
	SearchToggleBtn.AnchorPoint = Vector2.new(1, 0.5)
	SearchToggleBtn.Position = UDim2.new(1, -162, 0.5, 0)
	SearchToggleBtn.Size = UDim2.fromOffset(26, 26)
	SearchToggleBtn.BackgroundColor3 = ActiveTheme.ElementBg
	SearchToggleBtn.BackgroundTransparency = 0.42
	SearchToggleBtn.Text = ""
	SearchToggleBtn.AutoButtonColor = false
	SearchToggleBtn.BorderSizePixel = 0
	SearchToggleBtn.Parent = TopBar
	do
		local _ui172 = Instance.new("UICorner")
		_ui172.CornerRadius = UDim.new(0, 7)
		_ui172.Parent = SearchToggleBtn
	end
	local SearchBox = Instance.new("Frame")
	SearchBox.Name = "SearchBox"
	SearchBox.AnchorPoint = Vector2.new(1, 0.5)
	SearchBox.Position = UDim2.new(1, -162, 0.5, 0)
	SearchBox.Size = UDim2.fromOffset(172, 26)
	SearchBox.BackgroundColor3 = ActiveTheme.ElementBg
	SearchBox.BackgroundTransparency = 0.2
	SearchBox.BorderSizePixel = 0
	SearchBox.Visible = false
	SearchBox.Parent = TopBar
	do
		local _ui174 = Instance.new("UICorner")
		_ui174.CornerRadius = UDim.new(0, 8)
		_ui174.Parent = SearchBox
	end
	local SearchInput
	local SetSearchExpanded
	local UpdateTopBarLayout
	do
		local ToggleStroke = Instance.new("UIStroke")
		ToggleStroke.Color = ActiveTheme.Border
		ToggleStroke.Thickness = 1
		ToggleStroke.Transparency = 0.42
		ToggleStroke.Parent = SearchToggleBtn
		local ToggleIcon = CreateVectorIcon(SearchToggleBtn, "search", ActiveTheme.Accent)
		ToggleIcon.Root.Position = UDim2.fromScale(0.5, 0.5)
		ToggleIcon.Root.Size = UDim2.fromOffset(13, 13)

		local SearchStroke = Instance.new("UIStroke")
		SearchStroke.Color = ActiveTheme.Accent
		SearchStroke.Thickness = 1.2
		SearchStroke.Transparency = 0.2
		SearchStroke.Parent = SearchBox
		local SearchIcon = CreateVectorIcon(SearchBox, "search", ActiveTheme.Accent)
		SearchIcon.Root.Position = UDim2.new(0, 13, 0.5, 0)
		SearchIcon.Root.Size = UDim2.fromOffset(13, 13)
		SearchInput = Instance.new("TextBox")
		SearchInput.Size = UDim2.new(1, -50, 1, 0)
		SearchInput.Position = UDim2.fromOffset(27, 0)
		SearchInput.BackgroundTransparency = 1
		SearchInput.Text = ""
		SearchInput.PlaceholderText = "Search..."
		SearchInput.PlaceholderColor3 = StaticColors.TextMuted
		SearchInput.FontFace = UiFont
		SearchInput.TextSize = 12
		SearchInput.TextXAlignment = Enum.TextXAlignment.Left
		SearchInput.ClearTextOnFocus = false
		SearchInput.ClipsDescendants = true
		SearchInput.TextColor3 = StaticColors.TextPrimary
		SearchInput.Parent = SearchBox
		local ClearSearchBtn = Instance.new("TextButton")
		ClearSearchBtn.AnchorPoint = Vector2.new(1, 0.5)
		ClearSearchBtn.Position = UDim2.new(1, -4, 0.5, 0)
		ClearSearchBtn.Size = UDim2.fromOffset(18, 18)
		ClearSearchBtn.BackgroundTransparency = 1
		ClearSearchBtn.Text = ""
		ClearSearchBtn.AutoButtonColor = false
		ClearSearchBtn.Visible = true
		ClearSearchBtn.ZIndex = 3
		ClearSearchBtn.Parent = SearchBox
		do
			local _ui179 = Instance.new("UICorner")
			_ui179.CornerRadius = UDim.new(1, 0)
			_ui179.Parent = ClearSearchBtn
		end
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

	local StatsPill = Instance.new("Frame")
	StatsPill.Name = "StatsPill"
	StatsPill.AnchorPoint = Vector2.new(1, 0.5)
	StatsPill.Position = UDim2.new(1, -12, 0.5, 0)
	StatsPill.Size = UDim2.fromOffset(142, 26)
	StatsPill.AutomaticSize = Enum.AutomaticSize.X
	StatsPill.BackgroundColor3 = ActiveTheme.ElementBg
	StatsPill.BackgroundTransparency = 0.35
	StatsPill.BorderSizePixel = 0
	StatsPill.Visible = showHeaderStats
	StatsPill.Parent = TopBar
	do
		local _ui181 = Instance.new("UICorner")
		_ui181.CornerRadius = UDim.new(0, 7)
		_ui181.Parent = StatsPill
	end
	do
		local _ui182 = Instance.new("UIPadding")
		_ui182.PaddingLeft = UDim.new(0, 8)
		_ui182.PaddingRight = UDim.new(0, 8)
		_ui182.Parent = StatsPill
	end
	do
		local _ui183 = Instance.new("UIListLayout")
		_ui183.FillDirection = Enum.FillDirection.Horizontal
		_ui183.VerticalAlignment = Enum.VerticalAlignment.Center
		_ui183.Padding = UDim.new(0, 6)
		_ui183.SortOrder = Enum.SortOrder.LayoutOrder
		_ui183.Parent = StatsPill
	end
	do
		local StatsPillStroke = Instance.new("UIStroke")
		StatsPillStroke.Color = ActiveTheme.Border
		StatsPillStroke.Thickness = 1
		StatsPillStroke.Transparency = 0.4
		StatsPillStroke.Parent = StatsPill
		OnThemeUpdate(function()
			Tween(StatsPill, Easing.Fast, { BackgroundColor3 = ActiveTheme.ElementBg })
			Tween(StatsPillStroke, Easing.Fast, { Color = ActiveTheme.Border })
		end)
	end

	local StatsDot = Instance.new("Frame")
	StatsDot.LayoutOrder = 1
	StatsDot.Size = UDim2.fromOffset(6, 6)
	StatsDot.BackgroundColor3 = StaticColors.OnlineGreen
	StatsDot.BorderSizePixel = 0
	StatsDot.Parent = StatsPill
	do
		local _ui186 = Instance.new("UICorner")
		_ui186.CornerRadius = UDim.new(1, 0)
		_ui186.Parent = StatsDot
	end

	local StatsText = Instance.new("TextLabel")
	StatsText.LayoutOrder = 2
	StatsText.Size = UDim2.new(0, 0, 1, 0)
	StatsText.AutomaticSize = Enum.AutomaticSize.X
	StatsText.BackgroundTransparency = 1
	StatsText.Text = "60 FPS  |  0 ms"
	StatsText.FontFace = UiFontMedium
	StatsText.TextSize = 11
	StatsText.TextColor3 = StaticColors.TextSecondary
	StatsText.Parent = StatsPill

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

	local TopDivider = Instance.new("Frame")
	TopDivider.Size = UDim2.new(1, 0, 0, 1)
	TopDivider.Position = UDim2.fromOffset(0, 46)
	TopDivider.BackgroundColor3 = Color3.new(1, 1, 1)
	TopDivider.BackgroundTransparency = 0.42
	TopDivider.BorderSizePixel = 0
	TopDivider.Parent = ContentArea
	do
		local TopDividerGrad = Instance.new("UIGradient")
		TopDividerGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
		TopDividerGrad.Rotation = 0
		TopDividerGrad.Parent = TopDivider
		OnThemeUpdate(function()
			TopDividerGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
		end)
	end

	local PagesContainer = Instance.new("Frame")
	PagesContainer.Size = UDim2.new(1, 0, 1, -47)
	PagesContainer.Position = UDim2.fromOffset(0, 47)
	PagesContainer.BackgroundTransparency = 1
	PagesContainer.ClipsDescendants = true
	PagesContainer.Parent = ContentArea

	local ResizeHandle = Instance.new("TextButton")
	ResizeHandle.Name = "ResizeHandle"
	ResizeHandle.AnchorPoint = Vector2.new(1, 1)
	ResizeHandle.Position = UDim2.new(1, -3, 1, -3)
	ResizeHandle.Size = UDim2.fromOffset(22, 22)
	ResizeHandle.BackgroundTransparency = 1
	ResizeHandle.Text = ""
	ResizeHandle.AutoButtonColor = false
	ResizeHandle.ZIndex = 20
	ResizeHandle.Parent = ClipGroup

	do
		local GripLine1 = Instance.new("Frame")
		GripLine1.Size = UDim2.fromOffset(12, 2)
		GripLine1.Position = UDim2.fromOffset(6, 13)
		GripLine1.Rotation = -45
		GripLine1.BackgroundColor3 = StaticColors.TextMuted
		GripLine1.BackgroundTransparency = 0.35
		GripLine1.BorderSizePixel = 0
		GripLine1.Parent = ResizeHandle
		do
			local _ui193 = Instance.new("UICorner")
			_ui193.CornerRadius = UDim.new(1, 0)
			_ui193.Parent = GripLine1
		end
		local GripLine2 = Instance.new("Frame")
		GripLine2.Size = UDim2.fromOffset(7, 2)
		GripLine2.Position = UDim2.fromOffset(11, 15)
		GripLine2.Rotation = -45
		GripLine2.BackgroundColor3 = StaticColors.TextMuted
		GripLine2.BackgroundTransparency = 0.35
		GripLine2.BorderSizePixel = 0
		GripLine2.Parent = ResizeHandle
		do
			local _ui195 = Instance.new("UICorner")
			_ui195.CornerRadius = UDim.new(1, 0)
			_ui195.Parent = GripLine2
		end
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

		SearchResultsFrame = Instance.new("Frame")
		SearchResultsFrame.Name = "SearchResults"
		SearchResultsFrame.AnchorPoint = Vector2.new(1, 0)
		SearchResultsFrame.Position = UDim2.new(1, -12, 0, 48)
		SearchResultsFrame.Size = UDim2.fromOffset(316, 0)
		SearchResultsFrame.BackgroundColor3 = ActiveTheme.CardBg
		SearchResultsFrame.BackgroundTransparency = 0.06
		SearchResultsFrame.BorderSizePixel = 0
		SearchResultsFrame.ClipsDescendants = true
		SearchResultsFrame.Visible = false
		SearchResultsFrame.ZIndex = 45
		SearchResultsFrame.Parent = ContentArea
		do
			local _ui197 = Instance.new("UICorner")
			_ui197.CornerRadius = UDim.new(0, 10)
			_ui197.Parent = SearchResultsFrame
		end
		local ResultsStroke = Instance.new("UIStroke")
		ResultsStroke.Color = ActiveTheme.BorderLight
		ResultsStroke.Thickness = 1
		ResultsStroke.Transparency = 0.3
		ResultsStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		ResultsStroke.Parent = SearchResultsFrame
		local ResultsHeader = Instance.new("Frame")
		ResultsHeader.Size = UDim2.new(1, 0, 0, 26)
		ResultsHeader.BackgroundTransparency = 1
		ResultsHeader.ZIndex = 46
		ResultsHeader.Parent = SearchResultsFrame
		local ResultsCountLabel = Instance.new("TextLabel")
		ResultsCountLabel.Position = UDim2.fromOffset(11, 0)
		ResultsCountLabel.Size = UDim2.new(1, -108, 1, 0)
		ResultsCountLabel.BackgroundTransparency = 1
		ResultsCountLabel.Text = "0 results"
		ResultsCountLabel.FontFace = UiFontMedium
		ResultsCountLabel.TextSize = 10
		ResultsCountLabel.TextXAlignment = Enum.TextXAlignment.Left
		ResultsCountLabel.TextTruncate = Enum.TextTruncate.AtEnd
		ResultsCountLabel.TextColor3 = StaticColors.TextSecondary
		ResultsCountLabel.ZIndex = 46
		ResultsCountLabel.Parent = ResultsHeader
		local ResultsHintLabel = Instance.new("TextLabel")
		ResultsHintLabel.AnchorPoint = Vector2.new(1, 0)
		ResultsHintLabel.Position = UDim2.new(1, -11, 0, 0)
		ResultsHintLabel.Size = UDim2.fromOffset(90, 26)
		ResultsHintLabel.BackgroundTransparency = 1
		ResultsHintLabel.Text = "Enter · Esc"
		ResultsHintLabel.FontFace = UiFont
		ResultsHintLabel.TextSize = 9
		ResultsHintLabel.TextXAlignment = Enum.TextXAlignment.Right
		ResultsHintLabel.TextColor3 = StaticColors.TextMuted
		ResultsHintLabel.ZIndex = 46
		ResultsHintLabel.Parent = ResultsHeader
		local ResultsDivider = Instance.new("Frame")
		ResultsDivider.Position = UDim2.fromOffset(0, 26)
		ResultsDivider.Size = UDim2.new(1, 0, 0, 1)
		ResultsDivider.BackgroundColor3 = ActiveTheme.Border
		ResultsDivider.BackgroundTransparency = 0.45
		ResultsDivider.BorderSizePixel = 0
		ResultsDivider.ZIndex = 46
		ResultsDivider.Parent = SearchResultsFrame
		local ResultsScroll = Instance.new("ScrollingFrame")
		ResultsScroll.Position = UDim2.fromOffset(0, 27)
		ResultsScroll.Size = UDim2.new(1, 0, 1, -27)
		ResultsScroll.BackgroundTransparency = 1
		ResultsScroll.BorderSizePixel = 0
		ResultsScroll.ScrollBarThickness = 3
		ResultsScroll.ScrollBarImageColor3 = ActiveTheme.BorderLight
		ResultsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		ResultsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		ResultsScroll.ZIndex = 46
		ResultsScroll.Parent = SearchResultsFrame
		do
			local _ui204 = Instance.new("UIPadding")
			_ui204.PaddingTop = UDim.new(0, 5)
			_ui204.PaddingBottom = UDim.new(0, 6)
			_ui204.PaddingLeft = UDim.new(0, 6)
			_ui204.PaddingRight = UDim.new(0, 6)
			_ui204.Parent = ResultsScroll
		end
		do
			local _ui205 = Instance.new("UIListLayout")
			_ui205.Padding = UDim.new(0, 4)
			_ui205.SortOrder = Enum.SortOrder.LayoutOrder
			_ui205.Parent = ResultsScroll
		end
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
			local box = Instance.new("Frame")
			box.Name = "SearchHighlight"
			box.BackgroundColor3 = ActiveTheme.Accent
			box.BackgroundTransparency = 0.80
			box.BorderSizePixel = 0
			box.Active = false
			box.ZIndex = 25
			box.Parent = host
			do
				local _ui207 = Instance.new("UICorner")
				_ui207.CornerRadius = UDim.new(0, 8)
				_ui207.Parent = box
			end
			local stroke = Instance.new("UIStroke")
			stroke.Color = ActiveTheme.Accent
			stroke.Thickness = 1.6
			stroke.Transparency = 0.08
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Parent = box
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
				local EmptyState = Instance.new("Frame")
				EmptyState.Size = UDim2.new(1, 0, 0, 62)
				EmptyState.BackgroundTransparency = 1
				EmptyState.ZIndex = 47
				EmptyState.Parent = ResultsScroll
				do
					local _ui210 = Instance.new("TextLabel")
					_ui210.Position = UDim2.fromOffset(0, 12)
					_ui210.Size = UDim2.new(1, 0, 0, 18)
					_ui210.BackgroundTransparency = 1
					_ui210.Text = "Nothing found"
					_ui210.FontFace = UiFontMedium
					_ui210.TextSize = 12
					_ui210.TextColor3 = StaticColors.TextSecondary
					_ui210.ZIndex = 47
					_ui210.Parent = EmptyState
				end
				do
					local _ui211 = Instance.new("TextLabel")
					_ui211.Position = UDim2.fromOffset(0, 31)
					_ui211.Size = UDim2.new(1, 0, 0, 15)
					_ui211.BackgroundTransparency = 1
					_ui211.Text = "Try another keyword or tab name"
					_ui211.FontFace = UiFont
					_ui211.TextSize = 10
					_ui211.TextColor3 = StaticColors.TextMuted
					_ui211.ZIndex = 47
					_ui211.Parent = EmptyState
				end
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

					local RowBtn = Instance.new("TextButton")
					RowBtn.LayoutOrder = i
					RowBtn.Size = UDim2.new(1, 0, 0, 40)
					RowBtn.BackgroundColor3 = isTop and ActiveTheme.ElementHover or ActiveTheme.ElementBg
					RowBtn.BackgroundTransparency = isTop and 0.32 or 0.62
					RowBtn.Text = ""
					RowBtn.AutoButtonColor = false
					RowBtn.BorderSizePixel = 0
					RowBtn.ClipsDescendants = true
					RowBtn.ZIndex = 47
					RowBtn.Parent = ResultsScroll
					do
						local _ui213 = Instance.new("UICorner")
						_ui213.CornerRadius = UDim.new(0, 7)
						_ui213.Parent = RowBtn
					end
					local RowStroke = Instance.new("UIStroke")
					RowStroke.Color = isTop and ActiveTheme.Accent or ActiveTheme.Border
					RowStroke.Thickness = 1
					RowStroke.Transparency = isTop and 0.45 or 0.72
					RowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					RowStroke.Parent = RowBtn
					do
						local _ui215 = Instance.new("TextLabel")
						_ui215.Position = UDim2.fromOffset(10, 5)
						_ui215.Size = UDim2.new(1, -76, 0, 16)
						_ui215.BackgroundTransparency = 1
						_ui215.Text = entry.Title
						_ui215.FontFace = UiFontMedium
						_ui215.TextSize = 12
						_ui215.TextXAlignment = Enum.TextXAlignment.Left
						_ui215.TextTruncate = Enum.TextTruncate.AtEnd
						_ui215.TextColor3 = StaticColors.TextPrimary
						_ui215.ZIndex = 48
						_ui215.Parent = RowBtn
					end
					do
						local _ui216 = Instance.new("TextLabel")
						_ui216.Position = UDim2.fromOffset(10, 21)
						_ui216.Size = UDim2.new(1, -76, 0, 14)
						_ui216.BackgroundTransparency = 1
						_ui216.Text = subtitle
						_ui216.FontFace = UiFont
						_ui216.TextSize = 10
						_ui216.TextXAlignment = Enum.TextXAlignment.Left
						_ui216.TextTruncate = Enum.TextTruncate.AtEnd
						_ui216.TextColor3 = StaticColors.TextMuted
						_ui216.ZIndex = 48
						_ui216.Parent = RowBtn
					end
					local KindPill = Instance.new("Frame")
					KindPill.AnchorPoint = Vector2.new(1, 0.5)
					KindPill.Position = UDim2.new(1, -8, 0.5, 0)
					KindPill.Size = UDim2.fromOffset(56, 18)
					KindPill.BackgroundColor3 = ActiveTheme.CardBg
					KindPill.BackgroundTransparency = 0.15
					KindPill.BorderSizePixel = 0
					KindPill.ZIndex = 48
					KindPill.Parent = RowBtn
					do
						local _ui218 = Instance.new("UICorner")
						_ui218.CornerRadius = UDim.new(0, 5)
						_ui218.Parent = KindPill
					end
					do
						local _ui219 = Instance.new("TextLabel")
						_ui219.Size = UDim2.fromScale(1, 1)
						_ui219.BackgroundTransparency = 1
						_ui219.Text = entry.Kind
						_ui219.FontFace = UiFontMedium
						_ui219.TextSize = 9
						_ui219.TextColor3 = isTop and ActiveTheme.Accent or StaticColors.TextSecondary
						_ui219.ZIndex = 49
						_ui219.Parent = KindPill
					end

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
		currentThemeName = presetName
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
		currentCornerRadius = math.clamp(math.round(px), 4, 22)
		local r = UDim.new(0, currentCornerRadius)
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
		showHeaderStats = visible == true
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

		local Wrapper = Instance.new("Frame")
		Wrapper.Size = UDim2.new(1, 0, 0, 70)
		Wrapper.BackgroundTransparency = 1
		Wrapper.ClipsDescendants = true
		Wrapper.Parent = NotifyContainer
		do
			local _ui221 = Instance.new("UIPadding")
			_ui221.PaddingTop = UDim.new(0, 2)
			_ui221.PaddingBottom = UDim.new(0, 2)
			_ui221.PaddingLeft = UDim.new(0, 2)
			_ui221.PaddingRight = UDim.new(0, 2)
			_ui221.Parent = Wrapper
		end

		local Toast = Instance.new("Frame")
		Toast.Size = UDim2.new(1, 0, 1, 0)
		Toast.Position = UDim2.fromOffset(300, 0)
		Toast.BackgroundColor3 = ActiveTheme.CardBg
		Toast.BackgroundTransparency = 0.12
		Toast.BorderSizePixel = 0
		Toast.ClipsDescendants = true
		Toast.Parent = Wrapper
		do
			local _ui223 = Instance.new("UICorner")
			_ui223.CornerRadius = UDim.new(0, 10)
			_ui223.Parent = Toast
		end
		local ToastStroke = Instance.new("UIStroke")
		ToastStroke.Color = Color3.new(1, 1, 1)
		ToastStroke.Thickness = 1.1
		ToastStroke.Transparency = 0.28
		ToastStroke.Parent = Toast
		do
			local _ui225 = Instance.new("UIGradient")
			_ui225.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
			_ui225.Rotation = 20
			_ui225.Parent = ToastStroke
		end

		do
			local _ui226 = Instance.new("TextLabel")
			_ui226.Size = UDim2.new(1, -24, 0, 18)
			_ui226.Position = UDim2.fromOffset(12, 8)
			_ui226.BackgroundTransparency = 1
			_ui226.Text = opts.Title
			_ui226.FontFace = UiFontBold
			_ui226.TextSize = 12
			_ui226.TextXAlignment = Enum.TextXAlignment.Left
			_ui226.TextColor3 = StaticColors.TextPrimary
			_ui226.Parent = Toast
		end

		do
			local _ui227 = Instance.new("TextLabel")
			_ui227.Size = UDim2.new(1, -24, 0, 24)
			_ui227.Position = UDim2.fromOffset(12, 26)
			_ui227.BackgroundTransparency = 1
			_ui227.Text = opts.Text
			_ui227.FontFace = UiFont
			_ui227.TextSize = 11
			_ui227.TextWrapped = true
			_ui227.TextXAlignment = Enum.TextXAlignment.Left
			_ui227.TextYAlignment = Enum.TextYAlignment.Top
			_ui227.TextColor3 = StaticColors.TextSecondary
			_ui227.Parent = Toast
		end

		local ProgressTrack = Instance.new("Frame")
		ProgressTrack.Size = UDim2.new(1, -24, 0, 3)
		ProgressTrack.Position = UDim2.new(0, 12, 1, -8)
		ProgressTrack.BackgroundColor3 = ActiveTheme.ElementBg
		ProgressTrack.BackgroundTransparency = 0.25
		ProgressTrack.BorderSizePixel = 0
		ProgressTrack.Parent = Toast
		do
			local _ui229 = Instance.new("UICorner")
			_ui229.CornerRadius = UDim.new(1, 0)
			_ui229.Parent = ProgressTrack
		end

		local ProgressBar = Instance.new("Frame")
		ProgressBar.Size = UDim2.fromScale(1, 1)
		ProgressBar.BackgroundColor3 = Color3.new(1, 1, 1)
		ProgressBar.BackgroundTransparency = 0.02
		ProgressBar.BorderSizePixel = 0
		ProgressBar.Parent = ProgressTrack
		do
			local _ui231 = Instance.new("UICorner")
			_ui231.CornerRadius = UDim.new(1, 0)
			_ui231.Parent = ProgressBar
		end
		do
			local _ui232 = Instance.new("UIGradient")
			_ui232.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
			_ui232.Parent = ProgressBar
		end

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
			sectionLayoutOrder = lockState.Locked and (10 + sidebarSectionOrder * 10) or (sidebarSectionOrder * 10)
		end
		if lockState.Locked then
			local lowerSec = string.lower(string.gsub(tostring(sectionName), "^%s*(.-)%s*$", "%1"))
			if lowerSec == "main" or lowerSec == "interface" then
				sectionName = sectionName .. " (Custom)"
			end
			sectionLayoutOrder = math.clamp(sectionLayoutOrder, 20, 8900)
		end

		local Wrapper = Instance.new("Frame")
		Wrapper.Size = UDim2.new(1, 0, 0, 0)
		Wrapper.AutomaticSize = Enum.AutomaticSize.Y
		Wrapper.BackgroundTransparency = 1
		Wrapper.LayoutOrder = sectionLayoutOrder
		Wrapper.Parent = TabList
		do
			local _ui234 = Instance.new("UIListLayout")
			_ui234.Padding = UDim.new(0, 4)
			_ui234.SortOrder = Enum.SortOrder.LayoutOrder
			_ui234.Parent = Wrapper
		end

		local Header = Instance.new("TextButton")
		Header.Size = UDim2.new(1, 0, 0, 20)
		Header.BackgroundTransparency = 1
		Header.Text = ""
		Header.AutoButtonColor = false
		Header.Parent = Wrapper
		local HeaderLabel = Instance.new("TextLabel")
		HeaderLabel.Size = UDim2.new(1, -24, 1, 0)
		HeaderLabel.Position = UDim2.fromOffset(8, 0)
		HeaderLabel.BackgroundTransparency = 1
		HeaderLabel.Text = string.upper(sectionName)
		HeaderLabel.FontFace = UiFontBold
		HeaderLabel.TextSize = 10
		HeaderLabel.TextXAlignment = Enum.TextXAlignment.Left
		HeaderLabel.TextTruncate = Enum.TextTruncate.AtEnd
		HeaderLabel.TextColor3 = StaticColors.TextSecondary
		HeaderLabel.Parent = Header
		do
			local _ui237 = Instance.new("UIStroke")
			_ui237.Color = Color3.fromRGB(6, 5, 10)
			_ui237.Thickness = 1
			_ui237.Transparency = 0.65
			_ui237.Parent = HeaderLabel
		end
		local HeaderChevron = CreateChevronIcon(Header, StaticColors.TextSecondary)
		HeaderChevron.Position = UDim2.new(1, -14, 0.5, 0)
		HeaderChevron.Rotation = sectionExpanded and 90 or 0

		local Body = Instance.new("Frame")
		Body.Size = UDim2.new(1, 0, 0, 0)
		Body.AutomaticSize = Enum.AutomaticSize.Y
		Body.BackgroundTransparency = 1
		Body.Visible = sectionExpanded
		Body.Parent = Wrapper
		do
			local _ui239 = Instance.new("UIListLayout")
			_ui239.Padding = UDim.new(0, 4)
			_ui239.SortOrder = Enum.SortOrder.LayoutOrder
			_ui239.Parent = Body
		end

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
			if lockState.Locked then
				if SectionRecord == lockState.Main or SectionRecord == lockState.Interface then
					return
				end
				order = math.clamp(order, 20, 8900)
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
		if lockState.Locked then
			local lowerName = string.lower(string.gsub(tostring(tabName or ""), "^%s*(.-)%s*$", "%1"))
			if lowerName == "home" or lowerName == "executors" or lowerName == "settings" then
				warn("[Project Monterey] Protected tab '" .. tostring(tabName) .. "' is locked and cannot be overridden or modified.")
				return lockState.Stub
			end
			if tabSectionRef == lockState.Main or tabSectionRef == lockState.Interface then
				tabSectionRef = nil
			end
			tabIsDefault = false
		end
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

		local TabButton = Instance.new("TextButton")
		TabButton.Size = UDim2.new(1, 0, 0, 36)
		TabButton.LayoutOrder = tabLayoutOrder
		TabButton.BackgroundColor3 = ActiveTheme.ElementBg
		TabButton.BackgroundTransparency = 0.62
		TabButton.Text = ""
		TabButton.AutoButtonColor = false
		TabButton.BorderSizePixel = 0
		TabButton.ClipsDescendants = true
		TabButton.Parent = tabButtonParent
		do
			local _ui241 = Instance.new("UICorner")
			_ui241.CornerRadius = UDim.new(0, 8)
			_ui241.Parent = TabButton
		end

		local BtnStroke = Instance.new("UIStroke")
		BtnStroke.Color = Color3.new(1, 1, 1)
		BtnStroke.Thickness = 1
		BtnStroke.Transparency = 0.86
		BtnStroke.Parent = TabButton
		local BtnStrokeGrad = Instance.new("UIGradient")
		BtnStrokeGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
		BtnStrokeGrad.Rotation = 15
		BtnStrokeGrad.Parent = BtnStroke

		local Indicator = Instance.new("Frame")
		Indicator.AnchorPoint = Vector2.new(0, 0.5)
		Indicator.Position = UDim2.new(0, 4, 0.5, 0)
		Indicator.Size = UDim2.fromOffset(3, 0)
		Indicator.BackgroundColor3 = Color3.new(1, 1, 1)
		Indicator.BackgroundTransparency = 1
		Indicator.BorderSizePixel = 0
		Indicator.Parent = TabButton
		do
			local _ui245 = Instance.new("UICorner")
			_ui245.CornerRadius = UDim.new(1, 0)
			_ui245.Parent = Indicator
		end
		local IndGrad = Instance.new("UIGradient")
		IndGrad.Color = ColorSequence.new(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
		IndGrad.Rotation = 90
		IndGrad.Parent = Indicator

		local Inner = Instance.new("Frame")
		Inner.Size = UDim2.fromScale(1, 1)
		Inner.BackgroundTransparency = 1
		Inner.Parent = TabButton

		local IconCtrl = CreateVectorIcon(Inner, iconName or "dot", StaticColors.TextSecondary)
		if opts and opts.IconSize ~= nil then
			IconCtrl.Root.Size = opts.IconSize
		end

		local NameLabel = Instance.new("TextLabel")
		NameLabel.Size = UDim2.new(1, -42, 1, 0)
		NameLabel.Position = UDim2.fromOffset(38, 0)
		NameLabel.BackgroundTransparency = 1
		NameLabel.Text = tabName
		NameLabel.FontFace = UiFontBold
		NameLabel.TextSize = 13
		NameLabel.TextXAlignment = Enum.TextXAlignment.Left
		NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
		NameLabel.TextColor3 = StaticColors.TextSecondary
		NameLabel.Parent = Inner
		do
			local _ui249 = Instance.new("UIStroke")
			_ui249.Color = Color3.fromRGB(6, 5, 10)
			_ui249.Thickness = 1
			_ui249.Transparency = 0.62
			_ui249.Parent = NameLabel
		end

		local PageHost = Instance.new("CanvasGroup")
		PageHost.Name = tabName .. "Host"
		PageHost.Size = UDim2.fromScale(1, 1)
		PageHost.BackgroundTransparency = 1
		PageHost.GroupTransparency = 1
		PageHost.Visible = false
		PageHost.Parent = PagesContainer

		local Page = Instance.new("ScrollingFrame")
		Page.Name = tabName .. "Page"
		Page.Size = UDim2.fromScale(1, 1)
		Page.BackgroundTransparency = 1
		Page.BorderSizePixel = 0
		Page.ScrollBarThickness = 3
		Page.ScrollBarImageColor3 = ActiveTheme.BorderLight
		Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Page.CanvasSize = UDim2.new(0, 0, 0, 0)
		Page.Visible = false
		Page.Parent = PageHost
		do
			local _ui252 = Instance.new("UIPadding")
			_ui252.PaddingTop = UDim.new(0, 12)
			_ui252.PaddingBottom = UDim.new(0, 14)
			_ui252.PaddingLeft = UDim.new(0, 12)
			_ui252.PaddingRight = UDim.new(0, 12)
			_ui252.Parent = Page
		end

		local PageLayout = Instance.new("UIListLayout")
		PageLayout.FillDirection = singleColumn and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
		PageLayout.Padding = UDim.new(0, 12)
		PageLayout.SortOrder = Enum.SortOrder.LayoutOrder
		PageLayout.Parent = Page

		local LeftColumn = Instance.new("Frame")
		LeftColumn.Name = "LeftColumn"
		LeftColumn.LayoutOrder = 1
		LeftColumn.Size = singleColumn and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -6, 0, 0)
		LeftColumn.BackgroundTransparency = 1
		LeftColumn.AutomaticSize = Enum.AutomaticSize.Y
		LeftColumn.Parent = Page
		do
			local _ui255 = Instance.new("UIListLayout")
			_ui255.Padding = UDim.new(0, 12)
			_ui255.SortOrder = Enum.SortOrder.LayoutOrder
			_ui255.Parent = LeftColumn
		end

		local RightColumn = Instance.new("Frame")
		RightColumn.Name = "RightColumn"
		RightColumn.LayoutOrder = 2
		RightColumn.Size = singleColumn and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -6, 0, 0)
		RightColumn.BackgroundTransparency = 1
		RightColumn.AutomaticSize = Enum.AutomaticSize.Y
		RightColumn.Visible = not singleColumn
		RightColumn.Parent = Page
		do
			local _ui257 = Instance.new("UIListLayout")
			_ui257.Padding = UDim.new(0, 12)
			_ui257.SortOrder = Enum.SortOrder.LayoutOrder
			_ui257.Parent = RightColumn
		end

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
			local WelcomeCard = Instance.new("Frame")
			WelcomeCard.Size = UDim2.new(1, 0, 0, 134)
			WelcomeCard.BackgroundColor3 = ActiveTheme.CardBg
			WelcomeCard.BackgroundTransparency = 0.28
			WelcomeCard.BorderSizePixel = 0
			WelcomeCard.ClipsDescendants = true
			WelcomeCard.Parent = LeftColumn
			do
				local _ui259 = Instance.new("UICorner")
				_ui259.CornerRadius = UDim.new(0, 10)
				_ui259.Parent = WelcomeCard
			end
			local WelcomeStroke = Instance.new("UIStroke")
			WelcomeStroke.Color = Color3.new(1, 1, 1)
			WelcomeStroke.Thickness = 1
			WelcomeStroke.Transparency = 0.52
			WelcomeStroke.Parent = WelcomeCard
			local WelcomeStrokeGrad = Instance.new("UIGradient")
			WelcomeStrokeGrad.Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight)
			WelcomeStrokeGrad.Rotation = 25
			WelcomeStrokeGrad.Parent = WelcomeStroke
			RegisterShimmer(WelcomeStrokeGrad, "page", Page)
			table.insert(tabCards, (function()
				local _ui262 = Instance.new("UIScale")
				_ui262.Scale = 1
				_ui262.Parent = WelcomeCard
				return _ui262
			end)())

			do
				local _ui263 = Instance.new("TextLabel")
				_ui263.Position = UDim2.fromOffset(18, 16)
				_ui263.Size = UDim2.new(1, -150, 0, 14)
				_ui263.BackgroundTransparency = 1
				_ui263.Text = "WELCOME BACK,"
				_ui263.FontFace = UiFontBold
				_ui263.TextSize = 10
				_ui263.TextXAlignment = Enum.TextXAlignment.Left
				_ui263.TextColor3 = StaticColors.TextMuted
				_ui263.Parent = WelcomeCard
			end

			local BigNameLabel = Instance.new("TextLabel")
			BigNameLabel.Position = UDim2.fromOffset(18, 32)
			BigNameLabel.Size = UDim2.new(1, -150, 0, 26)
			BigNameLabel.BackgroundTransparency = 1
			BigNameLabel.Text = GetPlayerDisplayName()
			BigNameLabel.FontFace = UiFontBold
			BigNameLabel.TextSize = 20
			BigNameLabel.TextXAlignment = Enum.TextXAlignment.Left
			BigNameLabel.TextTruncate = Enum.TextTruncate.AtEnd
			BigNameLabel.TextColor3 = StaticColors.TextPrimary
			BigNameLabel.Parent = WelcomeCard

			local BigUserLabel = Instance.new("TextLabel")
			BigUserLabel.Position = UDim2.fromOffset(18, 58)
			BigUserLabel.Size = UDim2.new(1, -150, 0, 16)
			BigUserLabel.BackgroundTransparency = 1
			BigUserLabel.Text = "@" .. GetPlayerName() .. "  •  ID: " .. tostring(GetPlayerUserId())
			BigUserLabel.FontFace = UiFont
			BigUserLabel.TextSize = 11
			BigUserLabel.TextXAlignment = Enum.TextXAlignment.Left
			BigUserLabel.TextTruncate = Enum.TextTruncate.AtEnd
			BigUserLabel.TextColor3 = StaticColors.TextSecondary
			BigUserLabel.Parent = WelcomeCard

			local PillsRow = Instance.new("Frame")
			PillsRow.Position = UDim2.fromOffset(18, 86)
			PillsRow.Size = UDim2.new(1, -140, 0, 28)
			PillsRow.BackgroundTransparency = 1
			PillsRow.Parent = WelcomeCard
			do
				local _ui267 = Instance.new("UIListLayout")
				_ui267.FillDirection = Enum.FillDirection.Horizontal
				_ui267.Padding = UDim.new(0, 6)
				_ui267.VerticalAlignment = Enum.VerticalAlignment.Center
				_ui267.Parent = PillsRow
			end

			local function MakePill(text, accentPill, onClick)
				local pill = Instance.new("TextButton")
				pill.Size = UDim2.fromOffset(0, 26)
				pill.AutomaticSize = Enum.AutomaticSize.X
				pill.BackgroundColor3 = ActiveTheme.ElementBg
				pill.BackgroundTransparency = 0.12
				pill.Text = ""
				pill.AutoButtonColor = false
				pill.BorderSizePixel = 0
				pill.Parent = PillsRow
				do
					local _ui269 = Instance.new("UICorner")
					_ui269.CornerRadius = UDim.new(0, 7)
					_ui269.Parent = pill
				end
				do
					local _ui270 = Instance.new("UIPadding")
					_ui270.PaddingLeft = UDim.new(0, 11)
					_ui270.PaddingRight = UDim.new(0, 11)
					_ui270.Parent = pill
				end
				local st = Instance.new("UIStroke")
				st.Color = Color3.new(1, 1, 1)
				st.Thickness = 1
				st.Transparency = accentPill and 0.25 or 0.48
				st.Parent = pill
				local stGrad = Instance.new("UIGradient")
				stGrad.Color = MakeTricolorSequence(accentPill and ActiveTheme.Accent or ActiveTheme.Border, ActiveTheme.BorderLight)
				stGrad.Rotation = 18
				stGrad.Parent = st
				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(0, 0, 1, 0)
				lbl.AutomaticSize = Enum.AutomaticSize.X
				lbl.BackgroundTransparency = 1
				lbl.Text = text
				lbl.FontFace = UiFontMedium
				lbl.TextSize = 11
				lbl.TextColor3 = accentPill and ActiveTheme.Accent or StaticColors.TextSecondary
				lbl.Parent = pill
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

			local BustImage = Instance.new("ImageLabel")
			BustImage.AnchorPoint = Vector2.new(1, 1)
			BustImage.Position = UDim2.new(1, -14, 1, 0)
			BustImage.Size = UDim2.fromOffset(118, 126)
			BustImage.BackgroundTransparency = 1
			BustImage.ScaleType = Enum.ScaleType.Fit
			BustImage.Image = Assets.Avatar
			BustImage.Parent = WelcomeCard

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

			local StatsCard = Instance.new("Frame")
			StatsCard.Size = UDim2.new(1, 0, 0, 174)
			StatsCard.BackgroundColor3 = ActiveTheme.CardBg
			StatsCard.BackgroundTransparency = 0.28
			StatsCard.BorderSizePixel = 0
			StatsCard.Parent = LeftColumn
			do
				local _ui276 = Instance.new("UICorner")
				_ui276.CornerRadius = UDim.new(0, 10)
				_ui276.Parent = StatsCard
			end
			do
				local _ui277 = Instance.new("UIPadding")
				_ui277.PaddingTop = UDim.new(0, 12)
				_ui277.PaddingBottom = UDim.new(0, 12)
				_ui277.PaddingLeft = UDim.new(0, 14)
				_ui277.PaddingRight = UDim.new(0, 14)
				_ui277.Parent = StatsCard
			end
			local StatsStroke = Instance.new("UIStroke")
			StatsStroke.Color = Color3.new(1, 1, 1)
			StatsStroke.Thickness = 1
			StatsStroke.Transparency = 0.52
			StatsStroke.Parent = StatsCard
			local StatsStrokeGrad = Instance.new("UIGradient")
			StatsStrokeGrad.Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight)
			StatsStrokeGrad.Rotation = 25
			StatsStrokeGrad.Parent = StatsStroke
			RegisterShimmer(StatsStrokeGrad, "page", Page)
			table.insert(tabCards, (function()
				local _ui280 = Instance.new("UIScale")
				_ui280.Scale = 1
				_ui280.Parent = StatsCard
				return _ui280
			end)())

			local TopGraphs = Instance.new("Frame")
			TopGraphs.Size = UDim2.new(1, 0, 0, 74)
			TopGraphs.BackgroundTransparency = 1
			TopGraphs.Parent = StatsCard

			local function BuildMetricGraph(sideOffset, titleText, unitText)
				local box = Instance.new("Frame")
				box.Position = UDim2.fromScale(sideOffset, 0)
				box.Size = UDim2.new(0.5, -8, 1, 0)
				box.BackgroundTransparency = 1
				box.Parent = TopGraphs
				local statusDot = Instance.new("Frame")
				statusDot.Position = UDim2.fromOffset(0, 4)
				statusDot.Size = UDim2.fromOffset(6, 6)
				statusDot.BackgroundColor3 = StaticColors.OnlineGreen
				statusDot.BorderSizePixel = 0
				statusDot.Parent = box
				do
					local _ui284 = Instance.new("UICorner")
					_ui284.CornerRadius = UDim.new(1, 0)
					_ui284.Parent = statusDot
				end
				do
					local _ui285 = Instance.new("TextLabel")
					_ui285.Position = UDim2.fromOffset(11, 0)
					_ui285.Size = UDim2.fromOffset(64, 14)
					_ui285.BackgroundTransparency = 1
					_ui285.Text = titleText
					_ui285.FontFace = UiFontMedium
					_ui285.TextSize = 11
					_ui285.TextXAlignment = Enum.TextXAlignment.Left
					_ui285.TextColor3 = StaticColors.TextSecondary
					_ui285.Parent = box
				end
				local statsColumn = Instance.new("Frame")
				statsColumn.AnchorPoint = Vector2.new(1, 0)
				statsColumn.Position = UDim2.new(1, 0, 0, 0)
				statsColumn.Size = UDim2.fromOffset(52, 30)
				statsColumn.BackgroundTransparency = 1
				statsColumn.Parent = box
				local function AddStatsLine(lineOffset, prefix)
					return (function()
						local _ui287 = Instance.new("TextLabel")
						_ui287.Position = UDim2.fromOffset(0, lineOffset)
						_ui287.Size = UDim2.new(1, 0, 0, 10)
						_ui287.BackgroundTransparency = 1
						_ui287.Text = prefix .. " 0"
						_ui287.FontFace = UiFont
						_ui287.TextSize = 10
						_ui287.TextXAlignment = Enum.TextXAlignment.Right
						_ui287.TextColor3 = StaticColors.TextMuted
						_ui287.Parent = statsColumn
						return _ui287
					end)()
				end
				local statsLabels = {
					Min = AddStatsLine(0, "min"),
					Avg = AddStatsLine(10, "avg"),
					Max = AddStatsLine(20, "max"),
				}
				local bigVal = Instance.new("TextLabel")
				bigVal.Position = UDim2.fromOffset(0, 18)
				bigVal.Size = UDim2.fromOffset(0, 26)
				bigVal.AutomaticSize = Enum.AutomaticSize.X
				bigVal.BackgroundTransparency = 1
				bigVal.Text = "0 " .. unitText
				bigVal.FontFace = UiFontBold
				bigVal.TextSize = 19
				bigVal.TextXAlignment = Enum.TextXAlignment.Left
				bigVal.TextColor3 = StaticColors.TextPrimary
				bigVal.Parent = box
				local plotGrid = Instance.new("Frame")
				plotGrid.Position = UDim2.fromOffset(0, 44)
				plotGrid.Size = UDim2.new(1, 0, 0, 28)
				plotGrid.BackgroundTransparency = 1
				plotGrid.Parent = box
				for gridIndex = 1, 3 do
					do
						local _ui290 = Instance.new("Frame")
						_ui290.AnchorPoint = Vector2.new(0, 0.5)
						_ui290.Position = UDim2.new(0, 0, 1 - gridIndex * 0.25, 0)
						_ui290.Size = UDim2.new(1, 0, 0, 1)
						_ui290.BackgroundColor3 = StaticColors.TextMuted
						_ui290.BackgroundTransparency = 0.88
						_ui290.BorderSizePixel = 0
						_ui290.Parent = plotGrid
					end
				end
				local plot = Instance.new("Frame")
				plot.Position = UDim2.fromOffset(0, 44)
				plot.Size = UDim2.new(1, 0, 0, 28)
				plot.BackgroundTransparency = 1
				plot.ClipsDescendants = true
				plot.Parent = box
				local sliceCount = 32
				local sliceWidth = 1 / (sliceCount - 1) + 0.004
				local slices = table.create(sliceCount)
				local shownHeights = table.create(sliceCount, 3)
				local targetHeights = table.create(sliceCount, 3)
				local shownPixels = table.create(sliceCount, 3)
				local shownColors = table.create(sliceCount, StaticColors.OnlineGreen)
				local chartSeeded = false
				for sliceIndex = 1, sliceCount do
					slices[sliceIndex] = Instance.new("Frame")
					slices[sliceIndex].AnchorPoint = Vector2.new(0, 1)
					slices[sliceIndex].Position = UDim2.fromScale((sliceIndex - 1) / (sliceCount - 1), 1)
					slices[sliceIndex].Size = UDim2.new(sliceWidth, 0, 0, 3)
					slices[sliceIndex].BackgroundColor3 = StaticColors.OnlineGreen
					slices[sliceIndex].BorderSizePixel = 0
					slices[sliceIndex].Parent = plot
					do
						local _ui293 = Instance.new("UICorner")
						_ui293.CornerRadius = UDim.new(0, 1)
						_ui293.Parent = slices[sliceIndex]
					end
					do
						local _ui294 = Instance.new("UIGradient")
						_ui294.Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(0.45, 0.26),
								NumberSequenceKeypoint.new(1, 0.74),
							})
						_ui294.Rotation = 90
						_ui294.Parent = slices[sliceIndex]
					end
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

			local BottomInfo = Instance.new("Frame")
			BottomInfo.Position = UDim2.fromOffset(0, 82)
			BottomInfo.Size = UDim2.new(1, 0, 0, 34)
			BottomInfo.BackgroundTransparency = 1
			BottomInfo.Parent = StatsCard
			do
				local _ui296 = Instance.new("UIListLayout")
				_ui296.FillDirection = Enum.FillDirection.Horizontal
				_ui296.Padding = UDim.new(0, 8)
				_ui296.Parent = BottomInfo
			end

			local function BuildStatCol(widthScale, subTitle)
				local col = Instance.new("Frame")
				col.Size = UDim2.new(widthScale, -6, 1, 0)
				col.BackgroundTransparency = 1
				col.Parent = BottomInfo
				local valLbl = Instance.new("TextLabel")
				valLbl.Size = UDim2.new(1, 0, 0, 18)
				valLbl.BackgroundTransparency = 1
				valLbl.Text = "..."
				valLbl.FontFace = UiFontBold
				valLbl.TextSize = 13
				valLbl.TextXAlignment = Enum.TextXAlignment.Left
				valLbl.TextColor3 = StaticColors.TextPrimary
				valLbl.Parent = col
				do
					local _ui299 = Instance.new("TextLabel")
					_ui299.Position = UDim2.fromOffset(0, 18)
					_ui299.Size = UDim2.new(1, 0, 0, 14)
					_ui299.BackgroundTransparency = 1
					_ui299.Text = subTitle
					_ui299.FontFace = UiFont
					_ui299.TextSize = 10
					_ui299.TextXAlignment = Enum.TextXAlignment.Left
					_ui299.TextColor3 = StaticColors.TextMuted
					_ui299.Parent = col
				end
				return valLbl
			end

			local colPlayers = BuildStatCol(0.28, "Players")
			local colSession = BuildStatCol(0.24, "Session")
			local colDevice = BuildStatCol(0.46, "Platform")
			colDevice.Text = IsTouchDevice and "Mobile" or "Desktop"

			local GameInfo = Instance.new("Frame")
			GameInfo.Position = UDim2.fromOffset(0, 120)
			GameInfo.Size = UDim2.new(1, 0, 0, 30)
			GameInfo.BackgroundTransparency = 1
			GameInfo.Parent = StatsCard
			local colGame = Instance.new("TextLabel")
			colGame.Size = UDim2.new(1, 0, 0, 18)
			colGame.BackgroundTransparency = 1
			colGame.Text = "..."
			colGame.FontFace = UiFontBold
			colGame.TextSize = 13
			colGame.TextXAlignment = Enum.TextXAlignment.Left
			colGame.TextTruncate = Enum.TextTruncate.AtEnd
			colGame.TextColor3 = StaticColors.TextPrimary
			colGame.Parent = GameInfo
			do
				local _ui302 = Instance.new("TextLabel")
				_ui302.Position = UDim2.fromOffset(0, 18)
				_ui302.Size = UDim2.new(1, 0, 0, 10)
				_ui302.BackgroundTransparency = 1
				_ui302.Text = "Game"
				_ui302.FontFace = UiFont
				_ui302.TextSize = 10
				_ui302.TextXAlignment = Enum.TextXAlignment.Left
				_ui302.TextColor3 = StaticColors.TextMuted
				_ui302.Parent = GameInfo
			end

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

			local ServerCard = Instance.new("Frame")
			ServerCard.Size = UDim2.new(1, 0, 0, 0)
			ServerCard.AutomaticSize = Enum.AutomaticSize.Y
			ServerCard.BackgroundColor3 = ActiveTheme.CardBg
			ServerCard.BackgroundTransparency = 0.28
			ServerCard.BorderSizePixel = 0
			ServerCard.Parent = LeftColumn
			do
				local _ui304 = Instance.new("UICorner")
				_ui304.CornerRadius = UDim.new(0, 10)
				_ui304.Parent = ServerCard
			end
			do
				local _ui305 = Instance.new("UIPadding")
				_ui305.PaddingTop = UDim.new(0, 12)
				_ui305.PaddingBottom = UDim.new(0, 12)
				_ui305.PaddingLeft = UDim.new(0, 14)
				_ui305.PaddingRight = UDim.new(0, 14)
				_ui305.Parent = ServerCard
			end
			do
				local _ui306 = Instance.new("UIListLayout")
				_ui306.Padding = UDim.new(0, 10)
				_ui306.SortOrder = Enum.SortOrder.LayoutOrder
				_ui306.Parent = ServerCard
			end
			local ServerStroke = Instance.new("UIStroke")
			ServerStroke.Color = Color3.new(1, 1, 1)
			ServerStroke.Thickness = 1
			ServerStroke.Transparency = 0.52
			ServerStroke.Parent = ServerCard
			local ServerStrokeGrad = Instance.new("UIGradient")
			ServerStrokeGrad.Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight)
			ServerStrokeGrad.Rotation = 25
			ServerStrokeGrad.Parent = ServerStroke
			RegisterShimmer(ServerStrokeGrad, "page", Page)
			table.insert(tabCards, (function()
				local _ui309 = Instance.new("UIScale")
				_ui309.Scale = 1
				_ui309.Parent = ServerCard
				return _ui309
			end)())

			local GameHeader = Instance.new("Frame")
			GameHeader.Size = UDim2.new(1, 0, 0, 44)
			GameHeader.BackgroundTransparency = 1
			GameHeader.Parent = ServerCard
			local GameThumb = Instance.new("ImageLabel")
			GameThumb.Size = UDim2.fromOffset(42, 42)
			GameThumb.BackgroundColor3 = ActiveTheme.ElementBg
			GameThumb.Image = gameIconUrl
			GameThumb.ScaleType = Enum.ScaleType.Crop
			GameThumb.BorderSizePixel = 0
			GameThumb.Parent = GameHeader
			do
				local _ui312 = Instance.new("UICorner")
				_ui312.CornerRadius = UDim.new(0, 8)
				_ui312.Parent = GameThumb
			end
			do
				local _ui313 = Instance.new("UIStroke")
				_ui313.Color = ActiveTheme.BorderLight
				_ui313.Thickness = 1
				_ui313.Transparency = 0.45
				_ui313.Parent = GameThumb
			end
			local GameTitleLbl = Instance.new("TextLabel")
			GameTitleLbl.Position = UDim2.fromOffset(52, 3)
			GameTitleLbl.Size = UDim2.new(1, -56, 0, 18)
			GameTitleLbl.BackgroundTransparency = 1
			GameTitleLbl.Text = gameName
			GameTitleLbl.FontFace = UiFontBold
			GameTitleLbl.TextSize = 13
			GameTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
			GameTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
			GameTitleLbl.TextColor3 = StaticColors.TextPrimary
			GameTitleLbl.Parent = GameHeader
			local GameSubLbl = Instance.new("TextLabel")
			GameSubLbl.Position = UDim2.fromOffset(52, 22)
			GameSubLbl.Size = UDim2.new(1, -56, 0, 16)
			GameSubLbl.BackgroundTransparency = 1
			GameSubLbl.Text = "by " .. gameCreator
			GameSubLbl.FontFace = UiFont
			GameSubLbl.TextSize = 11
			GameSubLbl.TextXAlignment = Enum.TextXAlignment.Left
			GameSubLbl.TextTruncate = Enum.TextTruncate.AtEnd
			GameSubLbl.TextColor3 = StaticColors.TextSecondary
			GameSubLbl.Parent = GameHeader

			table.insert(telemetryListeners, function(data)
				if GameTitleLbl.Parent then
					GameTitleLbl.Text = data.gameName
					GameSubLbl.Text = "by " .. gameCreator .. "  •  " .. data.players .. " players"
					if data.gameIconUrl ~= "" and GameThumb.Image ~= data.gameIconUrl then
						GameThumb.Image = data.gameIconUrl
					end
				end
			end)

			local QuickActionsRow = Instance.new("Frame")
			QuickActionsRow.Size = UDim2.new(1, 0, 0, 56)
			QuickActionsRow.BackgroundTransparency = 1
			QuickActionsRow.Parent = ServerCard
			do
				local _ui317 = Instance.new("UIListLayout")
				_ui317.FillDirection = Enum.FillDirection.Horizontal
				_ui317.Padding = UDim.new(0, 8)
				_ui317.Parent = QuickActionsRow
			end

			local function MakeActionTile(title, iconName, onClick)
				local tile = Instance.new("TextButton")
				tile.Size = UDim2.new(0.25, -6, 1, 0)
				tile.BackgroundColor3 = ActiveTheme.ElementBg
				tile.BackgroundTransparency = 0.26
				tile.Text = ""
				tile.AutoButtonColor = false
				tile.BorderSizePixel = 0
				tile.ClipsDescendants = true
				tile.Parent = QuickActionsRow
				do
					local _ui319 = Instance.new("UICorner")
					_ui319.CornerRadius = UDim.new(0, 8)
					_ui319.Parent = tile
				end
				local st = Instance.new("UIStroke")
				st.Color = ActiveTheme.Border
				st.Thickness = 1
				st.Transparency = 0.45
				st.Parent = tile
				local tileScale = Instance.new("UIScale")
				tileScale.Scale = 1
				tileScale.Parent = tile
				local ic = CreateVectorIcon(tile, iconName, StaticColors.TextSecondary)
				ic.Root.Position = UDim2.new(0.5, 0, 0, 18)
				local lbl = Instance.new("TextLabel")
				lbl.Position = UDim2.new(0, 4, 0, 32)
				lbl.Size = UDim2.new(1, -8, 0, 16)
				lbl.BackgroundTransparency = 1
				lbl.Text = title
				lbl.FontFace = UiFontMedium
				lbl.TextSize = 11
				lbl.TextTruncate = Enum.TextTruncate.AtEnd
				lbl.TextColor3 = StaticColors.TextSecondary
				lbl.Parent = tile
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
				local card = Instance.new("Frame")
				card.Size = UDim2.new(1, 0, 0, 0)
				card.AutomaticSize = Enum.AutomaticSize.Y
				card.BackgroundColor3 = ActiveTheme.CardBg
				card.BackgroundTransparency = 0.28
				card.BorderSizePixel = 0
				card.Parent = LeftColumn
				do
					local _ui324 = Instance.new("UICorner")
					_ui324.CornerRadius = UDim.new(0, 10)
					_ui324.Parent = card
				end
				do
					local _ui325 = Instance.new("UIPadding")
					_ui325.PaddingTop = UDim.new(0, 12)
					_ui325.PaddingBottom = UDim.new(0, 12)
					_ui325.PaddingLeft = UDim.new(0, 14)
					_ui325.PaddingRight = UDim.new(0, 14)
					_ui325.Parent = card
				end
				do
					local _ui326 = Instance.new("UIListLayout")
					_ui326.Padding = UDim.new(0, 7)
					_ui326.SortOrder = Enum.SortOrder.LayoutOrder
					_ui326.Parent = card
				end
				local stroke = Instance.new("UIStroke")
				stroke.Color = Color3.new(1, 1, 1)
				stroke.Thickness = 1
				stroke.Transparency = 0.52
				stroke.Parent = card
				local strokeGrad = Instance.new("UIGradient")
				strokeGrad.Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight)
				strokeGrad.Rotation = 25
				strokeGrad.Parent = stroke
				OnThemeUpdate(function()
					card.BackgroundColor3 = ActiveTheme.CardBg
					strokeGrad.Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight)
				end)
				return card
			end

			local function MakeTitle(card, titleText)
				return (function()
					local _ui329 = Instance.new("TextLabel")
					_ui329.Size = UDim2.new(1, 0, 0, 16)
					_ui329.BackgroundTransparency = 1
					_ui329.Text = titleText
					_ui329.FontFace = UiFontBold
					_ui329.TextSize = 13
					_ui329.TextXAlignment = Enum.TextXAlignment.Left
					_ui329.TextColor3 = StaticColors.TextPrimary
					_ui329.Parent = card
					return _ui329
				end)()
			end

			local function MakeBody(card, textValue, textSize, textColor)
				return (function()
					local _ui330 = Instance.new("TextLabel")
					_ui330.Size = UDim2.new(1, 0, 0, 0)
					_ui330.AutomaticSize = Enum.AutomaticSize.Y
					_ui330.BackgroundTransparency = 1
					_ui330.Text = textValue
					_ui330.FontFace = UiFont
					_ui330.TextSize = textSize
					_ui330.TextWrapped = true
					_ui330.TextXAlignment = Enum.TextXAlignment.Left
					_ui330.TextYAlignment = Enum.TextYAlignment.Top
					_ui330.TextColor3 = textColor
					_ui330.Parent = card
					return _ui330
				end)()
			end

			local function HasEnvFn(fnName)
				return type(panelEnv[fnName]) == "function"
			end

			local RunnerCard = MakeCard()
			MakeTitle(RunnerCard, "Your Executor")
			local RunnerName = MakeBody(RunnerCard, executorName or "Unknown executor", 15, StaticColors.TextPrimary)
			RunnerName.FontFace = UiFontBold
			local RunnerMeta = MakeBody(RunnerCard, "Waiting for WEAO data…", 10, StaticColors.TextMuted)

			local CheckCard = MakeCard()
			MakeTitle(CheckCard, "Function Check")
			local CheckSummary = MakeBody(CheckCard, "Checking the APIs Project Monterey actually calls…", 10, StaticColors.TextMuted)

			local CheckHost = Instance.new("Frame")
			CheckHost.Size = UDim2.new(1, 0, 0, 0)
			CheckHost.AutomaticSize = Enum.AutomaticSize.Y
			CheckHost.BackgroundTransparency = 1
			CheckHost.Parent = CheckCard
			do
				local _ui332 = Instance.new("UIListLayout")
				_ui332.Padding = UDim.new(0, 4)
				_ui332.SortOrder = Enum.SortOrder.LayoutOrder
				_ui332.Parent = CheckHost
			end

			local function AddCheckRow(titleText, usageText)
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, 0, 0, 15)
				row.BackgroundTransparency = 1
				row.Parent = CheckHost
				do
					local _ui334 = Instance.new("TextLabel")
					_ui334.Size = UDim2.new(1, -142, 1, 0)
					_ui334.BackgroundTransparency = 1
					_ui334.Text = titleText
					_ui334.FontFace = UiFont
					_ui334.TextSize = 11
					_ui334.TextXAlignment = Enum.TextXAlignment.Left
					_ui334.TextTruncate = Enum.TextTruncate.AtEnd
					_ui334.TextColor3 = StaticColors.TextSecondary
					_ui334.Parent = row
				end
				do
					local _ui335 = Instance.new("TextLabel")
					_ui335.AnchorPoint = Vector2.new(1, 0)
					_ui335.Position = UDim2.new(1, -70, 0, 0)
					_ui335.Size = UDim2.fromOffset(64, 15)
					_ui335.BackgroundTransparency = 1
					_ui335.Text = usageText
					_ui335.FontFace = UiFont
					_ui335.TextSize = 9
					_ui335.TextXAlignment = Enum.TextXAlignment.Right
					_ui335.TextTruncate = Enum.TextTruncate.AtEnd
					_ui335.TextColor3 = StaticColors.TextMuted
					_ui335.Parent = row
				end
				return (function()
					local _ui336 = Instance.new("TextLabel")
					_ui336.AnchorPoint = Vector2.new(1, 0)
					_ui336.Position = UDim2.new(1, 0, 0, 0)
					_ui336.Size = UDim2.fromOffset(62, 15)
					_ui336.BackgroundTransparency = 1
					_ui336.Text = "—"
					_ui336.FontFace = UiFontMedium
					_ui336.TextSize = 10
					_ui336.TextXAlignment = Enum.TextXAlignment.Right
					_ui336.TextColor3 = StaticColors.TextMuted
					_ui336.Parent = row
					return _ui336
				end)()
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
				CheckSummary.Text = string.format("%d of %d supported  ·  push checks via window:AddFunctionCheck({ Name = \"fn\", Usage = \"feature\" })", workingCount, #checks)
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

			local Card = Instance.new("Frame")
			Card.Size = UDim2.new(1, 0, 0, 0)
			Card.AutomaticSize = Enum.AutomaticSize.Y
			Card.BackgroundColor3 = ActiveTheme.CardBg
			Card.BackgroundTransparency = 0.30
			Card.BorderSizePixel = 0
			Card.ClipsDescendants = false
			Card.Parent = targetColumn
			do
				local _ui338 = Instance.new("UICorner")
				_ui338.CornerRadius = UDim.new(0, 9)
				_ui338.Parent = Card
			end
			do
				local _ui339 = Instance.new("UIPadding")
				_ui339.PaddingTop = UDim.new(0, 10)
				_ui339.PaddingBottom = UDim.new(0, 12)
				_ui339.PaddingLeft = UDim.new(0, 12)
				_ui339.PaddingRight = UDim.new(0, 12)
				_ui339.Parent = Card
			end
			do
				local _ui340 = Instance.new("UIListLayout")
				_ui340.Padding = UDim.new(0, 8)
				_ui340.SortOrder = Enum.SortOrder.LayoutOrder
				_ui340.Parent = Card
			end

			local CardStroke = Instance.new("UIStroke")
			CardStroke.Color = Color3.new(1, 1, 1)
			CardStroke.Thickness = 1
			CardStroke.Transparency = 0.52
			CardStroke.Parent = Card
			local CardStrokeGrad = Instance.new("UIGradient")
			CardStrokeGrad.Color = MakeTricolorSequence(ActiveTheme.Border, ActiveTheme.BorderLight)
			CardStrokeGrad.Rotation = 25
			CardStrokeGrad.Parent = CardStroke
			RegisterShimmer(CardStrokeGrad, "page", Page)
			table.insert(tabCards, (function()
				local _ui343 = Instance.new("UIScale")
				_ui343.Scale = 1
				_ui343.Parent = Card
				return _ui343
			end)())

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

			local SectionHeader = Instance.new("TextButton")
			SectionHeader.Size = UDim2.new(1, 0, 0, 22)
			SectionHeader.BackgroundTransparency = 1
			SectionHeader.Text = ""
			SectionHeader.AutoButtonColor = false
			SectionHeader.Parent = Card
			do
				local _ui345 = Instance.new("TextLabel")
				_ui345.Size = UDim2.new(1, -24, 1, 0)
				_ui345.BackgroundTransparency = 1
				_ui345.Text = sectionTitle
				_ui345.FontFace = UiFontBold
				_ui345.TextSize = 13
				_ui345.TextXAlignment = Enum.TextXAlignment.Left
				_ui345.TextColor3 = StaticColors.TextPrimary
				_ui345.Parent = SectionHeader
			end
			local SecChevron = CreateChevronIcon(SectionHeader, StaticColors.TextMuted)
			SecChevron.Rotation = 90

			local ItemsClipper = Instance.new("Frame")
			ItemsClipper.Size = UDim2.new(1, 0, 0, 0)
			ItemsClipper.AutomaticSize = Enum.AutomaticSize.Y
			ItemsClipper.BackgroundTransparency = 1
			ItemsClipper.ClipsDescendants = false
			ItemsClipper.Parent = Card

			local ItemsHost = Instance.new("Frame")
			ItemsHost.Size = UDim2.new(1, 0, 0, 0)
			ItemsHost.AutomaticSize = Enum.AutomaticSize.Y
			ItemsHost.BackgroundTransparency = 1
			ItemsHost.Parent = ItemsClipper
			do
				local _ui348 = Instance.new("UIPadding")
				_ui348.PaddingTop = UDim.new(0, 2)
				_ui348.PaddingBottom = UDim.new(0, 2)
				_ui348.PaddingLeft = UDim.new(0, 2)
				_ui348.PaddingRight = UDim.new(0, 2)
				_ui348.Parent = ItemsHost
			end
			do
				local _ui349 = Instance.new("UIListLayout")
				_ui349.Padding = UDim.new(0, 8)
				_ui349.SortOrder = Enum.SortOrder.LayoutOrder
				_ui349.Parent = ItemsHost
			end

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

				local Container = Instance.new("Frame")
				Container.Size = UDim2.new(1, 0, 0, 0)
				Container.AutomaticSize = Enum.AutomaticSize.Y
				Container.BackgroundTransparency = 1
				Container.Parent = ItemsHost
				do
					local _ui351 = Instance.new("UIListLayout")
					_ui351.Padding = UDim.new(0, 4)
					_ui351.SortOrder = Enum.SortOrder.LayoutOrder
					_ui351.Parent = Container
				end
				local dropdownSearchItems = {}
				if type(itemsList) == "table" then
					for idx = 1, math.min(#itemsList, 60) do
						table.insert(dropdownSearchItems, tostring(itemsList[idx]))
					end
				end
				RegisterSearch(Container, "Dropdown", opts, table.concat(dropdownSearchItems, " "))

				local HeaderBtn = Instance.new("TextButton")
				HeaderBtn.Size = UDim2.new(1, 0, 0, 34)
				HeaderBtn.BackgroundColor3 = ActiveTheme.ElementBg
				HeaderBtn.BackgroundTransparency = 0.3
				HeaderBtn.Text = ""
				HeaderBtn.AutoButtonColor = false
				HeaderBtn.BorderSizePixel = 0
				HeaderBtn.ClipsDescendants = true
				HeaderBtn.Parent = Container
				do
					local _ui353 = Instance.new("UICorner")
					_ui353.CornerRadius = UDim.new(0, 7)
					_ui353.Parent = HeaderBtn
				end

				local HeaderStroke = Instance.new("UIStroke")
				HeaderStroke.Color = ActiveTheme.Border
				HeaderStroke.Thickness = 1
				HeaderStroke.Transparency = 0.42
				HeaderStroke.Parent = HeaderBtn

				local ValueLabel = Instance.new("TextLabel")
				ValueLabel.Size = UDim2.new(1, -40, 1, 0)
				ValueLabel.Position = UDim2.fromOffset(10, 0)
				ValueLabel.BackgroundTransparency = 1
				ValueLabel.Text = opts.Title .. " • " .. current
				ValueLabel.FontFace = UiFont
				ValueLabel.TextSize = 12
				ValueLabel.TextXAlignment = Enum.TextXAlignment.Left
				ValueLabel.TextTruncate = Enum.TextTruncate.AtEnd
				ValueLabel.TextColor3 = StaticColors.TextSecondary
				ValueLabel.Parent = HeaderBtn

				local IconBox = CreateListIcon(HeaderBtn)

				local OptionsHolder = Instance.new("Frame")
				OptionsHolder.Size = UDim2.new(1, 0, 0, 0)
				OptionsHolder.BackgroundColor3 = ActiveTheme.ElementBg
				OptionsHolder.BackgroundTransparency = 0.22
				OptionsHolder.ClipsDescendants = true
				OptionsHolder.Visible = false
				OptionsHolder.BorderSizePixel = 0
				OptionsHolder.Parent = Container
				do
					local _ui357 = Instance.new("UICorner")
					_ui357.CornerRadius = UDim.new(0, 7)
					_ui357.Parent = OptionsHolder
				end
				local OptionsStroke = Instance.new("UIStroke")
				OptionsStroke.Color = ActiveTheme.Border
				OptionsStroke.Thickness = 1
				OptionsStroke.Transparency = 0.42
				OptionsStroke.Parent = OptionsHolder

				local OptionsScroll = Instance.new("ScrollingFrame")
				OptionsScroll.Size = UDim2.fromScale(1, 1)
				OptionsScroll.BackgroundTransparency = 1
				OptionsScroll.BorderSizePixel = 0
				OptionsScroll.ScrollBarThickness = 2
				OptionsScroll.ScrollBarImageColor3 = ActiveTheme.BorderLight
				OptionsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
				OptionsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
				OptionsScroll.Parent = OptionsHolder
				do
					local _ui360 = Instance.new("UIPadding")
					_ui360.PaddingTop = UDim.new(0, 4)
					_ui360.PaddingBottom = UDim.new(0, 4)
					_ui360.PaddingLeft = UDim.new(0, 4)
					_ui360.PaddingRight = UDim.new(0, 4)
					_ui360.Parent = OptionsScroll
				end
				do
					local _ui361 = Instance.new("UIListLayout")
					_ui361.Padding = UDim.new(0, 2)
					_ui361.SortOrder = Enum.SortOrder.LayoutOrder
					_ui361.Parent = OptionsScroll
				end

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
						local ItemBtn = Instance.new("TextButton")
						ItemBtn.Size = UDim2.new(1, 0, 0, 26)
						ItemBtn.BackgroundColor3 = ActiveTheme.ElementHover
						ItemBtn.BackgroundTransparency = 1
						ItemBtn.Text = ""
						ItemBtn.AutoButtonColor = false
						ItemBtn.ClipsDescendants = true
						ItemBtn.Parent = OptionsScroll
						do
							local _ui363 = Instance.new("UICorner")
							_ui363.CornerRadius = UDim.new(0, 5)
							_ui363.Parent = ItemBtn
						end

						if itemAccent then
							do
								local _ui364 = Instance.new("Frame")
								_ui364.AnchorPoint = Vector2.new(0, 0.5)
								_ui364.Position = UDim2.new(0, 10, 0.5, 0)
								_ui364.Size = UDim2.fromOffset(8, 8)
								_ui364.BackgroundColor3 = itemAccent
								_ui364.BorderSizePixel = 0
								_ui364.Parent = ItemBtn
								do
									local _ui365 = Instance.new("UICorner")
									_ui365.CornerRadius = UDim.new(1, 0)
									_ui365.Parent = _ui364
								end
							end
						end

						local ItemText = Instance.new("TextLabel")
						ItemText.Size = UDim2.new(1, -(textInset + 8), 1, 0)
						ItemText.Position = UDim2.fromOffset(textInset, 0)
						ItemText.BackgroundTransparency = 1
						ItemText.Text = item
						ItemText.FontFace = UiFont
						ItemText.TextSize = 12
						ItemText.TextXAlignment = Enum.TextXAlignment.Left
						ItemText.TextColor3 = (item == current) and StaticColors.TextPrimary or StaticColors.TextSecondary
						ItemText.Parent = ItemBtn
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
				local Row = Instance.new("TextButton")
				Row.Size = UDim2.new(1, 0, 0, hasDescription and 58 or 34)
				Row.BackgroundColor3 = ActiveTheme.ElementHover
				Row.BackgroundTransparency = 1
				Row.Text = ""
				Row.AutoButtonColor = false
				Row.Parent = ItemsHost
				do
					local _ui368 = Instance.new("UICorner")
					_ui368.CornerRadius = UDim.new(0, 6)
					_ui368.Parent = Row
				end
				RegisterSearch(Row, "Toggle", opts)

				local TitleLabel = Instance.new("TextLabel")
				TitleLabel.Size = UDim2.new(1, hasInlineKeybind and -112 or -50, 1, 0)
				TitleLabel.Position = UDim2.fromOffset(4, 0)
				TitleLabel.BackgroundTransparency = 1
				TitleLabel.Text = opts.Title
				TitleLabel.FontFace = UiFont
				TitleLabel.TextSize = 12
				TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
				TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
				TitleLabel.TextColor3 = state and StaticColors.TextPrimary or StaticColors.TextSecondary
				TitleLabel.Parent = Row

				if hasDescription then
					TitleLabel.Size = UDim2.new(1, hasInlineKeybind and -112 or -50, 0, 16)
					TitleLabel.Position = UDim2.fromOffset(4, 6)
					do
						local _ui370 = Instance.new("TextLabel")
						_ui370.Size = UDim2.new(1, hasInlineKeybind and -112 or -50, 0, 34)
						_ui370.Position = UDim2.fromOffset(4, 26)
						_ui370.BackgroundTransparency = 1
						_ui370.Text = opts.Description
						_ui370.FontFace = UiFont
						_ui370.TextSize = 11
						_ui370.TextWrapped = true
						_ui370.TextXAlignment = Enum.TextXAlignment.Left
						_ui370.TextTruncate = Enum.TextTruncate.None
						_ui370.TextColor3 = StaticColors.TextSecondary
						_ui370.Parent = Row
					end
				end

				local Track = Instance.new("Frame")
				Track.Size = UDim2.fromOffset(38, 20)
				Track.AnchorPoint = Vector2.new(1, 0.5)
				Track.Position = UDim2.new(1, -2, 0.5, 0)
				Track.BackgroundColor3 = state and ActiveTheme.Accent or StaticColors.ToggleOffBg
				Track.BackgroundTransparency = state and 0.05 or 0.2
				Track.BorderSizePixel = 0
				Track.Parent = Row
				do
					local _ui372 = Instance.new("UICorner")
					_ui372.CornerRadius = UDim.new(1, 0)
					_ui372.Parent = Track
				end

				local Knob = Instance.new("Frame")
				Knob.AnchorPoint = Vector2.new(0.5, 0.5)
				Knob.Size = UDim2.fromOffset(14, 14)
				Knob.Position = state and UDim2.new(1, -10, 0.5, 0) or UDim2.new(0, 10, 0.5, 0)
				Knob.BackgroundColor3 = state and ActiveTheme.AccentText or StaticColors.ToggleOffKnob
				Knob.BorderSizePixel = 0
				Knob.Parent = Track
				do
					local _ui374 = Instance.new("UICorner")
					_ui374.CornerRadius = UDim.new(1, 0)
					_ui374.Parent = Knob
				end

				local KeyBtn, KeyStroke
				if hasInlineKeybind then
					KeyBtn = Instance.new("TextButton")
					KeyBtn.AnchorPoint = Vector2.new(1, 0.5)
					KeyBtn.Position = UDim2.new(1, -46, 0.5, 0)
					KeyBtn.Size = UDim2.fromOffset(56, 20)
					KeyBtn.BackgroundColor3 = ActiveTheme.ElementBg
					KeyBtn.BackgroundTransparency = 0.25
					KeyBtn.Text = typeof(currentKey) == "EnumItem" and ShortKeyName(currentKey) or "None"
					KeyBtn.FontFace = UiFontMedium
					KeyBtn.TextSize = 10
					KeyBtn.TextColor3 = typeof(currentKey) == "EnumItem" and StaticColors.TextPrimary or StaticColors.TextMuted
					KeyBtn.AutoButtonColor = false
					KeyBtn.BorderSizePixel = 0
					KeyBtn.Parent = Row
					do
						local _ui376 = Instance.new("UICorner")
						_ui376.CornerRadius = UDim.new(0, 5)
						_ui376.Parent = KeyBtn
					end
					KeyStroke = Instance.new("UIStroke")
					KeyStroke.Color = ActiveTheme.Border
					KeyStroke.Thickness = 1
					KeyStroke.Transparency = 0.45
					KeyStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					KeyStroke.Parent = KeyBtn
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
				local Btn = Instance.new("TextButton")
				Btn.Size = UDim2.new(1, 0, 0, 34)
				Btn.BackgroundColor3 = ActiveTheme.ElementBg
				Btn.BackgroundTransparency = 0.35
				Btn.Text = ""
				Btn.AutoButtonColor = false
				Btn.BorderSizePixel = 0
				Btn.ClipsDescendants = true
				Btn.Parent = ItemsHost
				do
					local _ui379 = Instance.new("UICorner")
					_ui379.CornerRadius = UDim.new(0, 7)
					_ui379.Parent = Btn
				end
				RegisterSearch(Btn, "Button", opts)

				local BtnStroke = Instance.new("UIStroke")
				BtnStroke.Color = ActiveTheme.Border
				BtnStroke.Thickness = 1
				BtnStroke.Transparency = 0.42
				BtnStroke.Parent = Btn
				local BtnScale = Instance.new("UIScale")
				BtnScale.Scale = 1
				BtnScale.Parent = Btn

				local hasBtnIcon = type(opts.Icon) == "string" and opts.Icon ~= ""
				local BtnIconCtrl = hasBtnIcon and CreateVectorIcon(Btn, opts.Icon, StaticColors.TextSecondary) or nil
				if BtnIconCtrl then
					BtnIconCtrl.Root.Position = UDim2.new(0, 16, 0.5, 0)
					BtnIconCtrl.Root.Size = UDim2.fromOffset(14, 14)
				end
				local labelBaseX = hasBtnIcon and 30 or 10
				local Label = Instance.new("TextLabel")
				Label.Size = UDim2.new(1, -(labelBaseX + 20), 1, 0)
				Label.Position = UDim2.fromOffset(labelBaseX, 0)
				Label.BackgroundTransparency = 1
				Label.Text = opts.Title
				Label.FontFace = UiFont
				Label.TextSize = 12
				Label.TextXAlignment = Enum.TextXAlignment.Left
				Label.TextTruncate = Enum.TextTruncate.AtEnd
				Label.TextColor3 = StaticColors.TextSecondary
				Label.Parent = Btn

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

				local Holder = Instance.new("Frame")
				Holder.Size = UDim2.new(1, 0, 0, 48)
				Holder.BackgroundTransparency = 1
				Holder.Parent = ItemsHost
				RegisterSearch(Holder, "Slider", opts, suffix)

				do
					local _ui384 = Instance.new("TextLabel")
					_ui384.Size = UDim2.new(1, -56, 0, 18)
					_ui384.Position = UDim2.fromOffset(2, 0)
					_ui384.BackgroundTransparency = 1
					_ui384.Text = opts.Title
					_ui384.FontFace = UiFont
					_ui384.TextSize = 12
					_ui384.TextXAlignment = Enum.TextXAlignment.Left
					_ui384.TextTruncate = Enum.TextTruncate.AtEnd
					_ui384.TextColor3 = StaticColors.TextSecondary
					_ui384.Parent = Holder
				end

				local ValueText = Instance.new("TextLabel")
				ValueText.Size = UDim2.fromOffset(54, 18)
				ValueText.Position = UDim2.new(1, -54, 0, 0)
				ValueText.BackgroundTransparency = 1
				ValueText.Text = tostring(value) .. suffix
				ValueText.FontFace = UiFontMedium
				ValueText.TextSize = 12
				ValueText.TextXAlignment = Enum.TextXAlignment.Right
				ValueText.TextColor3 = StaticColors.TextPrimary
				ValueText.Parent = Holder

				local HitArea = Instance.new("TextButton")
				HitArea.Size = UDim2.new(1, -20, 0, 24)
				HitArea.Position = UDim2.fromOffset(10, 20)
				HitArea.BackgroundTransparency = 1
				HitArea.Text = ""
				HitArea.AutoButtonColor = false
				HitArea.Parent = Holder

				local BarBg = Instance.new("Frame")
				BarBg.AnchorPoint = Vector2.new(0, 0.5)
				BarBg.Size = UDim2.new(1, 0, 0, 6)
				BarBg.Position = UDim2.fromScale(0, 0.5)
				BarBg.BackgroundColor3 = ActiveTheme.ElementBg
				BarBg.BackgroundTransparency = 0.2
				BarBg.BorderSizePixel = 0
				BarBg.Parent = HitArea
				do
					local _ui388 = Instance.new("UICorner")
					_ui388.CornerRadius = UDim.new(1, 0)
					_ui388.Parent = BarBg
				end

				local initialPercent = (value - opts.Min) / math.max(0.0001, opts.Max - opts.Min)
				local Fill = Instance.new("Frame")
				Fill.Size = UDim2.fromScale(initialPercent, 1)
				Fill.BackgroundColor3 = Color3.new(1, 1, 1)
				Fill.BorderSizePixel = 0
				Fill.Parent = BarBg
				do
					local _ui390 = Instance.new("UICorner")
					_ui390.CornerRadius = UDim.new(1, 0)
					_ui390.Parent = Fill
				end
				local FillGrad = Instance.new("UIGradient")
				FillGrad.Color = MakeTricolorSequence(ActiveTheme.Accent, ActiveTheme.AccentSecondary)
				FillGrad.Parent = Fill
				RegisterShimmer(FillGrad, "page", Page)

				local Thumb = Instance.new("Frame")
				Thumb.AnchorPoint = Vector2.new(0.5, 0.5)
				Thumb.Position = UDim2.fromScale(1, 0.5)
				Thumb.Size = UDim2.fromOffset(12, 12)
				Thumb.BackgroundColor3 = ActiveTheme.AccentSecondary
				Thumb.BorderSizePixel = 0
				Thumb.Parent = Fill
				do
					local _ui393 = Instance.new("UICorner")
					_ui393.CornerRadius = UDim.new(1, 0)
					_ui393.Parent = Thumb
				end
				do
					local _ui394 = Instance.new("UIStroke")
					_ui394.Color = ActiveTheme.Accent
					_ui394.Thickness = 2
					_ui394.Parent = Thumb
				end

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
				local Box = Instance.new("Frame")
				Box.Size = UDim2.new(1, 0, 0, 34)
				Box.BackgroundColor3 = ActiveTheme.ElementBg
				Box.BackgroundTransparency = 0.3
				Box.BorderSizePixel = 0
				Box.Parent = ItemsHost
				do
					local _ui396 = Instance.new("UICorner")
					_ui396.CornerRadius = UDim.new(0, 7)
					_ui396.Parent = Box
				end
				RegisterSearch(Box, "Input", opts, opts.Placeholder)
				local BoxScale = Instance.new("UIScale")
				BoxScale.Scale = 1
				BoxScale.Parent = Box

				local Stroke = Instance.new("UIStroke")
				Stroke.Color = ActiveTheme.Border
				Stroke.Thickness = 1
				Stroke.Transparency = 0.42
				Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				Stroke.Parent = Box

				OnThemeUpdate(function()
					Box.BackgroundColor3 = ActiveTheme.ElementBg
					Stroke.Color = ActiveTheme.Border
				end)

				local Input = Instance.new("TextBox")
				Input.Size = UDim2.new(1, -20, 1, 0)
				Input.Position = UDim2.fromOffset(10, 0)
				Input.BackgroundTransparency = 1
				Input.Text = opts.Default or ""
				Input.PlaceholderText = opts.Placeholder or opts.Title
				Input.PlaceholderColor3 = StaticColors.TextMuted
				Input.FontFace = UiFont
				Input.TextSize = 12
				Input.TextXAlignment = Enum.TextXAlignment.Left
				Input.ClearTextOnFocus = false
				Input.ClipsDescendants = true
				Input.TextColor3 = StaticColors.TextPrimary
				Input.Parent = Box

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

				local Row = Instance.new("Frame")
				Row.Size = UDim2.new(1, 0, 0, 32)
				Row.BackgroundTransparency = 1
				Row.Parent = ItemsHost
				RegisterSearch(Row, "Keybind", opts)

				do
					local _ui401 = Instance.new("TextLabel")
					_ui401.Size = UDim2.new(1, -104, 1, 0)
					_ui401.Position = UDim2.fromOffset(4, 0)
					_ui401.BackgroundTransparency = 1
					_ui401.Text = opts.Title
					_ui401.FontFace = UiFont
					_ui401.TextSize = 12
					_ui401.TextXAlignment = Enum.TextXAlignment.Left
					_ui401.TextTruncate = Enum.TextTruncate.AtEnd
					_ui401.TextColor3 = StaticColors.TextSecondary
					_ui401.Parent = Row
				end

				local KeyBtn = Instance.new("TextButton")
				KeyBtn.AnchorPoint = Vector2.new(1, 0.5)
				KeyBtn.Position = UDim2.new(1, -2, 0.5, 0)
				KeyBtn.Size = UDim2.fromOffset(94, 24)
				KeyBtn.BackgroundColor3 = ActiveTheme.ElementBg
				KeyBtn.BackgroundTransparency = 0.22
				KeyBtn.Text = currentKey.Name
				KeyBtn.FontFace = UiFontMedium
				KeyBtn.TextSize = 11
				KeyBtn.TextColor3 = StaticColors.TextPrimary
				KeyBtn.AutoButtonColor = false
				KeyBtn.BorderSizePixel = 0
				KeyBtn.Parent = Row
				do
					local _ui403 = Instance.new("UICorner")
					_ui403.CornerRadius = UDim.new(0, 6)
					_ui403.Parent = KeyBtn
				end

				local KeyStroke = Instance.new("UIStroke")
				KeyStroke.Color = ActiveTheme.Border
				KeyStroke.Thickness = 1
				KeyStroke.Transparency = 0.35
				KeyStroke.Parent = KeyBtn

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

				local Container = Instance.new("Frame")
				Container.Size = UDim2.new(1, 0, 0, 0)
				Container.AutomaticSize = Enum.AutomaticSize.Y
				Container.BackgroundTransparency = 1
				Container.Parent = ItemsHost
				do
					local _ui406 = Instance.new("UIListLayout")
					_ui406.Padding = UDim.new(0, 4)
					_ui406.SortOrder = Enum.SortOrder.LayoutOrder
					_ui406.Parent = Container
				end
				RegisterSearch(Container, "Color", opts)

				local Header = Instance.new("TextButton")
				Header.Size = UDim2.new(1, 0, 0, 32)
				Header.BackgroundTransparency = 1
				Header.Text = ""
				Header.AutoButtonColor = false
				Header.Parent = Container

				do
					local _ui408 = Instance.new("TextLabel")
					_ui408.Size = UDim2.new(1, -46, 1, 0)
					_ui408.Position = UDim2.fromOffset(4, 0)
					_ui408.BackgroundTransparency = 1
					_ui408.Text = opts.Title
					_ui408.FontFace = UiFont
					_ui408.TextSize = 12
					_ui408.TextXAlignment = Enum.TextXAlignment.Left
					_ui408.TextTruncate = Enum.TextTruncate.AtEnd
					_ui408.TextColor3 = StaticColors.TextSecondary
					_ui408.Parent = Header
				end

				local Swatch = Instance.new("Frame")
				Swatch.AnchorPoint = Vector2.new(1, 0.5)
				Swatch.Position = UDim2.new(1, -2, 0.5, 0)
				Swatch.Size = UDim2.fromOffset(34, 18)
				Swatch.BackgroundColor3 = currentColor
				Swatch.BorderSizePixel = 0
				Swatch.Parent = Header
				do
					local _ui410 = Instance.new("UICorner")
					_ui410.CornerRadius = UDim.new(0, 5)
					_ui410.Parent = Swatch
				end
				do
					local _ui411 = Instance.new("UIStroke")
					_ui411.Color = ActiveTheme.BorderLight
					_ui411.Thickness = 1
					_ui411.Transparency = 0.3
					_ui411.Parent = Swatch
				end

				local PickerPanel = Instance.new("Frame")
				PickerPanel.Size = UDim2.new(1, 0, 0, 0)
				PickerPanel.BackgroundColor3 = ActiveTheme.ElementBg
				PickerPanel.BackgroundTransparency = 0.25
				PickerPanel.ClipsDescendants = true
				PickerPanel.Visible = false
				PickerPanel.BorderSizePixel = 0
				PickerPanel.Parent = Container
				do
					local _ui413 = Instance.new("UICorner")
					_ui413.CornerRadius = UDim.new(0, 7)
					_ui413.Parent = PickerPanel
				end
				local PanelStroke = Instance.new("UIStroke")
				PanelStroke.Color = ActiveTheme.Border
				PanelStroke.Thickness = 1
				PanelStroke.Transparency = 0.42
				PanelStroke.Parent = PickerPanel

				OnThemeUpdate(function()
					PickerPanel.BackgroundColor3 = ActiveTheme.ElementBg
					PanelStroke.Color = ActiveTheme.Border
				end)

				local InnerPad = Instance.new("Frame")
				InnerPad.Size = UDim2.fromScale(1, 1)
				InnerPad.BackgroundTransparency = 1
				InnerPad.Parent = PickerPanel
				do
					local _ui416 = Instance.new("UIPadding")
					_ui416.PaddingTop = UDim.new(0, 8)
					_ui416.PaddingBottom = UDim.new(0, 8)
					_ui416.PaddingLeft = UDim.new(0, 8)
					_ui416.PaddingRight = UDim.new(0, 8)
					_ui416.Parent = InnerPad
				end
				do
					local _ui417 = Instance.new("UIListLayout")
					_ui417.Padding = UDim.new(0, 6)
					_ui417.SortOrder = Enum.SortOrder.LayoutOrder
					_ui417.Parent = InnerPad
				end

				local SwatchesRow = Instance.new("Frame")
				SwatchesRow.Size = UDim2.new(1, 0, 0, 20)
				SwatchesRow.BackgroundTransparency = 1
				SwatchesRow.Parent = InnerPad
				do
					local _ui419 = Instance.new("UIListLayout")
					_ui419.FillDirection = Enum.FillDirection.Horizontal
					_ui419.Padding = UDim.new(0, 6)
					_ui419.VerticalAlignment = Enum.VerticalAlignment.Center
					_ui419.Parent = SwatchesRow
				end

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
					local qBtn = Instance.new("TextButton")
					qBtn.Size = UDim2.fromOffset(18, 18)
					qBtn.BackgroundColor3 = col
					qBtn.Text = ""
					qBtn.AutoButtonColor = false
					qBtn.BorderSizePixel = 0
					qBtn.Parent = SwatchesRow
					do
						local _ui421 = Instance.new("UICorner")
						_ui421.CornerRadius = UDim.new(1, 0)
						_ui421.Parent = qBtn
					end
					qBtn.Activated:Connect(function()
						SetColor(col)
					end)
				end

				local function AddChannelSlider(labelText, barColor, getComp, setComp)
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, 0, 0, 18)
					row.BackgroundTransparency = 1
					row.Parent = InnerPad
					do
						local _ui423 = Instance.new("TextLabel")
						_ui423.Size = UDim2.fromOffset(14, 18)
						_ui423.BackgroundTransparency = 1
						_ui423.Text = labelText
						_ui423.FontFace = UiFontBold
						_ui423.TextSize = 10
						_ui423.TextColor3 = StaticColors.TextSecondary
						_ui423.Parent = row
					end
					local hit = Instance.new("TextButton")
					hit.Size = UDim2.new(1, -20, 1, 0)
					hit.Position = UDim2.fromOffset(18, 0)
					hit.BackgroundTransparency = 1
					hit.Text = ""
					hit.AutoButtonColor = false
					hit.Parent = row
					local bg = Instance.new("Frame")
					bg.AnchorPoint = Vector2.new(0, 0.5)
					bg.Position = UDim2.fromScale(0, 0.5)
					bg.Size = UDim2.new(1, 0, 0, 6)
					bg.BackgroundColor3 = Color3.fromRGB(20, 14, 18)
					bg.BorderSizePixel = 0
					bg.Parent = hit
					do
						local _ui426 = Instance.new("UICorner")
						_ui426.CornerRadius = UDim.new(1, 0)
						_ui426.Parent = bg
					end
					local fill = Instance.new("Frame")
					fill.Size = UDim2.fromScale(getComp() / 255, 1)
					fill.BackgroundColor3 = barColor
					fill.BorderSizePixel = 0
					fill.Parent = bg
					do
						local _ui428 = Instance.new("UICorner")
						_ui428.CornerRadius = UDim.new(1, 0)
						_ui428.Parent = fill
					end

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
				local Box = Instance.new("Frame")
				Box.Size = UDim2.new(1, 0, 0, 0)
				Box.AutomaticSize = Enum.AutomaticSize.Y
				Box.BackgroundColor3 = ActiveTheme.ElementBg
				Box.BackgroundTransparency = 0.45
				Box.BorderSizePixel = 0
				Box.Parent = ItemsHost
				do
					local _ui430 = Instance.new("UICorner")
					_ui430.CornerRadius = UDim.new(0, 7)
					_ui430.Parent = Box
				end
				do
					local _ui431 = Instance.new("UIPadding")
					_ui431.PaddingTop = UDim.new(0, 8)
					_ui431.PaddingBottom = UDim.new(0, 8)
					_ui431.PaddingLeft = UDim.new(0, 10)
					_ui431.PaddingRight = UDim.new(0, 10)
					_ui431.Parent = Box
				end
				do
					local _ui432 = Instance.new("UIListLayout")
					_ui432.Padding = UDim.new(0, 3)
					_ui432.SortOrder = Enum.SortOrder.LayoutOrder
					_ui432.Parent = Box
				end
				RegisterSearch(Box, "Paragraph", opts, opts.Content)

				OnThemeUpdate(function()
					Box.BackgroundColor3 = ActiveTheme.ElementBg
				end)

				do
					local _ui433 = Instance.new("TextLabel")
					_ui433.Size = UDim2.new(1, 0, 0, 20)
					_ui433.BackgroundTransparency = 1
					_ui433.Text = opts.Title
					_ui433.FontFace = UiFontBold
					_ui433.TextSize = 14
					_ui433.TextXAlignment = Enum.TextXAlignment.Left
					_ui433.TextColor3 = StaticColors.TextPrimary
					_ui433.Parent = Box
				end

				local Body = Instance.new("TextLabel")
				Body.Size = UDim2.new(1, 0, 0, 0)
				Body.AutomaticSize = Enum.AutomaticSize.Y
				Body.BackgroundTransparency = 1
				Body.Text = opts.Content
				Body.FontFace = UiFont
				Body.TextSize = 13
				Body.LineHeight = 1.15
				Body.TextWrapped = true
				Body.TextXAlignment = Enum.TextXAlignment.Left
				Body.TextColor3 = StaticColors.TextSecondary
				Body.Parent = Box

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
				local Row = Instance.new("Frame")
				Row.Size = UDim2.new(1, 0, 0, 36)
				Row.BackgroundColor3 = ActiveTheme.ElementBg
				Row.BackgroundTransparency = 0.42
				Row.BorderSizePixel = 0
				Row.Parent = rowsHolder
				do
					local _ui436 = Instance.new("UICorner")
					_ui436.CornerRadius = UDim.new(0, 7)
					_ui436.Parent = Row
				end
				local RowStroke = Instance.new("UIStroke")
				RowStroke.Color = ActiveTheme.Border
				RowStroke.Thickness = 1
				RowStroke.Transparency = 0.5
				RowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				RowStroke.Parent = Row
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

				local NameLabel = Instance.new("TextLabel")
				NameLabel.Position = UDim2.fromOffset(10, 3)
				NameLabel.Size = UDim2.new(1, -162, 0, 16)
				NameLabel.BackgroundTransparency = 1
				NameLabel.Text = rec.Title
				NameLabel.FontFace = UiFontMedium
				NameLabel.TextSize = 12
				NameLabel.TextXAlignment = Enum.TextXAlignment.Left
				NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
				NameLabel.TextColor3 = StaticColors.TextPrimary
				NameLabel.Parent = Row
				local SubLabel = Instance.new("TextLabel")
				SubLabel.Position = UDim2.fromOffset(10, 19)
				SubLabel.Size = UDim2.new(1, -162, 0, 12)
				SubLabel.BackgroundTransparency = 1
				SubLabel.Text = rec.TabName or "Feature"
				SubLabel.FontFace = UiFont
				SubLabel.TextSize = 10
				SubLabel.TextXAlignment = Enum.TextXAlignment.Left
				SubLabel.TextTruncate = Enum.TextTruncate.AtEnd
				SubLabel.TextColor3 = StaticColors.TextMuted
				SubLabel.Parent = Row

				local ModeBtn = Instance.new("TextButton")
				ModeBtn.AnchorPoint = Vector2.new(1, 0.5)
				ModeBtn.Position = UDim2.new(1, -94, 0.5, 0)
				ModeBtn.Size = UDim2.fromOffset(52, 24)
				ModeBtn.BackgroundColor3 = ActiveTheme.CardBg
				ModeBtn.BackgroundTransparency = 0.2
				ModeBtn.Text = rec.GetMode()
				ModeBtn.FontFace = UiFontMedium
				ModeBtn.TextSize = 10
				ModeBtn.TextColor3 = StaticColors.TextSecondary
				ModeBtn.AutoButtonColor = false
				ModeBtn.BorderSizePixel = 0
				ModeBtn.Parent = Row
				do
					local _ui441 = Instance.new("UICorner")
					_ui441.CornerRadius = UDim.new(0, 6)
					_ui441.Parent = ModeBtn
				end
				local ModeStroke = Instance.new("UIStroke")
				ModeStroke.Color = ActiveTheme.Border
				ModeStroke.Thickness = 1
				ModeStroke.Transparency = 0.45
				ModeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				ModeStroke.Parent = ModeBtn

				local KeyBtn = Instance.new("TextButton")
				KeyBtn.AnchorPoint = Vector2.new(1, 0.5)
				KeyBtn.Position = UDim2.new(1, -6, 0.5, 0)
				KeyBtn.Size = UDim2.fromOffset(82, 24)
				KeyBtn.BackgroundColor3 = ActiveTheme.CardBg
				KeyBtn.BackgroundTransparency = 0.15
				KeyBtn.Text = "None"
				KeyBtn.FontFace = UiFontBold
				KeyBtn.TextSize = 11
				KeyBtn.TextColor3 = StaticColors.TextMuted
				KeyBtn.AutoButtonColor = false
				KeyBtn.BorderSizePixel = 0
				KeyBtn.Parent = Row
				do
					local _ui444 = Instance.new("UICorner")
					_ui444.CornerRadius = UDim.new(0, 6)
					_ui444.Parent = KeyBtn
				end
				local KeyStroke = Instance.new("UIStroke")
				KeyStroke.Color = ActiveTheme.Border
				KeyStroke.Thickness = 1
				KeyStroke.Transparency = 0.4
				KeyStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				KeyStroke.Parent = KeyBtn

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

			local container = Instance.new("Frame")
			container.Size = UDim2.new(1, 0, 0, 0)
			container.AutomaticSize = Enum.AutomaticSize.Y
			container.BackgroundTransparency = 1
			container.Parent = listSec.GetHost()
			do
				local _ui447 = Instance.new("UIListLayout")
				_ui447.Padding = UDim.new(0, 6)
				_ui447.SortOrder = Enum.SortOrder.LayoutOrder
				_ui447.Parent = container
			end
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

	function Window:AddFunctionCheck(def)
		return UILibrary.AddFunctionCheck(def)
	end

	function Window:AddFunctionChecks(list)
		return UILibrary.AddFunctionChecks(list)
	end

	local function GetProfileFileAddress()
		return ProfileFilePath
	end

	local function EnsureProfileFolder()
		local access = GetExecEnv()
		if type(access.writefile) ~= "function" then
			return nil
		end
		if type(access.isfolder) == "function" and type(access.makefolder) == "function" then
			pcall(function()
				if not access.isfolder(RootFolderName) then
					access.makefolder(RootFolderName)
				end
				if not access.isfolder(ProfileFolderPath) then
					access.makefolder(ProfileFolderPath)
				end
			end)
		end
		return access
	end

	local function CollectProfileValues()
		local values = {}
		for flag, item in pairs(ConfigRegistry) do
			if type(item.Get) == "function" then
				local okValue, value = pcall(item.Get)
				if okValue and value ~= nil then
					values[flag] = SerializeValue(value)
				end
			end
		end
		return values
	end

	local function CaptureProfile()
		local statsVisible = showHeaderStats
		pcall(function()
			statsVisible = StatsPill.Visible
		end)
		return {
			Version = 1,
			Theme = currentThemeName,
			Accent = SerializeValue(ActiveTheme.Accent),
			AccentSecondary = SerializeValue(ActiveTheme.AccentSecondary),
			Transparency = math.round(baseGlassAlpha * 100),
			CornerRadius = currentCornerRadius,
			UIScale = userUIScale,
			Width = customWidth,
			Height = customHeight,
			PerformanceMode = lowPerfMode,
			HeaderStats = statsVisible,
			Watermark = showWatermark,
			WatermarkName = showWatermarkName,
			ToggleKey = SerializeValue(toggleKey),
			Position = {
				math.round(MainFrame.Position.X.Scale * 10000) / 10000,
				math.round(MainFrame.Position.X.Offset),
				math.round(MainFrame.Position.Y.Scale * 10000) / 10000,
				math.round(MainFrame.Position.Y.Offset),
			},
			ActiveTab = activeTabName,
			AutoSave = profileAutoSave,
			Values = CollectProfileValues(),
		}
	end

	local function ApplyProfile(data)
		if type(data) ~= "table" then
			return 0
		end
		local applied = 0
		if type(data.Theme) == "string" and ThemePresets[data.Theme] then
			Window:SetTheme(data.Theme)
			applied += 1
		end
		local accent = DeserializeValue(data.Accent)
		if typeof(accent) == "Color3" then
			Window:SetAccentColor(accent)
			applied += 1
		end
		if type(data.Transparency) == "number" then
			Window:SetGlassTransparency(math.clamp(data.Transparency / 100, 0.05, 0.78))
			applied += 1
		end
		if type(data.CornerRadius) == "number" then
			Window:SetCornerRadius(data.CornerRadius)
			applied += 1
		end
		if type(data.UIScale) == "number" then
			Window:SetUIScale(data.UIScale)
			applied += 1
		end
		if type(data.Width) == "number" and type(data.Height) == "number" then
			Window:SetSize(data.Width, data.Height)
			applied += 1
		end
		if data.PerformanceMode ~= nil then
			Window:SetPerformanceMode(data.PerformanceMode == true)
			applied += 1
		end
		if data.HeaderStats ~= nil then
			Window:SetStatsVisible(data.HeaderStats == true)
			applied += 1
		end
		if data.Watermark ~= nil then
			Window:SetWatermarkVisible(data.Watermark == true)
			applied += 1
		end
		if data.WatermarkName ~= nil then
			Window:SetWatermarkNameVisible(data.WatermarkName == true)
			applied += 1
		end
		local savedPosition = data.Position
		if type(savedPosition) == "table" and type(savedPosition[1]) == "number" and type(savedPosition[3]) == "number" then
			local maxW, maxH = GetScreenBounds()
			MainFrame.Position = UDim2.new(
				savedPosition[1],
				math.clamp(savedPosition[2] or 0, -maxW * 0.5, maxW * 0.5),
				savedPosition[3],
				math.clamp(savedPosition[4] or 0, -maxH * 0.5, maxH * 0.5)
			)
			smoothGlides.Main = nil
			applied += 1
		end
		local savedKey = DeserializeValue(data.ToggleKey)
		if typeof(savedKey) == "EnumItem" then
			Window:SetToggleKey(savedKey)
			applied += 1
		end
		if type(data.Values) == "table" then
			for flag, raw in pairs(data.Values) do
				local item = ConfigRegistry[flag]
				if item and type(item.Set) == "function" then
					local okSet = pcall(item.Set, DeserializeValue(raw))
					if okSet then
						applied += 1
					end
				end
			end
		end
		if type(data.ActiveTab) == "string" and data.ActiveTab ~= "" and SelectTab then
			pcall(SelectTab, data.ActiveTab)
		end
		return applied
	end

	function Window:GetProfilePath()
		return GetProfileFileAddress()
	end

	function Window:SaveProfile(force)
		if not profileAutoSave and force ~= true then
			return false
		end
		local access = EnsureProfileFolder()
		if not access then
			return false
		end
		local okEncode, json = pcall(function()
			return HttpService:JSONEncode(CaptureProfile())
		end)
		if not okEncode or type(json) ~= "string" then
			return false
		end
		local okWrite = pcall(function()
			access.writefile(ProfileFilePath, json)
		end)
		if okWrite then
			profileLastSnapshot = json
		end
		return okWrite
	end

	function Window:LoadProfile()
		local access = GetExecEnv()
		if type(access.readfile) ~= "function" then
			return 0
		end
		local okRead, raw = pcall(access.readfile, ProfileFilePath)
		if not okRead or type(raw) ~= "string" or raw == "" then
			return 0
		end
		local okDecode, data = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if not okDecode or type(data) ~= "table" then
			return 0
		end
		if data.AutoSave ~= nil then
			profileAutoSave = data.AutoSave == true
		end
		local applied = ApplyProfile(data)
		local okSnap, snapshot = pcall(function()
			return HttpService:JSONEncode(CaptureProfile())
		end)
		if okSnap and type(snapshot) == "string" then
			profileLastSnapshot = snapshot
		end
		return applied
	end

	function Window:ResetProfile()
		local access = GetExecEnv()
		if type(access.delfile) == "function" then
			pcall(access.delfile, ProfileFilePath)
		end
		profileLastSnapshot = ""
		Window:SetTheme(cfg.Theme or "Violet")
		Window:SetAccentColor(ActiveTheme.Accent)
		Window:SetGlassTransparency(math.clamp(cfg.Transparency or 0.75, 0.05, 0.78))
		Window:SetCornerRadius(cfg.CornerRadius or 20)
		Window:SetUIScale(cfg.UIScale or 1)
		Window:SetPerformanceMode(cfg.PerformanceMode == true)
		Window:SetStatsVisible(cfg.ShowStatsInHeader ~= false)
		Window:SetWatermarkVisible(cfg.ShowWatermark ~= false)
		Window:SetWatermarkNameVisible(true)
		Window:SetToggleKey(Enum.KeyCode[cfg.ToggleKey or "RightShift"] or Enum.KeyCode.RightShift)
		Window:SetSize((cfg.Size and cfg.Size[1]) or 780, (cfg.Size and cfg.Size[2]) or 520)
		MainFrame.Position = UDim2.fromScale(0.5, 0.5)
		smoothGlides.Main = nil
		return true
	end

	function Window:SetProfileAutoSave(enabled)
		profileAutoSave = enabled == true
		if profileAutoSave then
			Window:SaveProfile(true)
		end
	end

	function Window:BuildSettingsPanel(sidebarSection)
		if lockState.Locked then
			warn("[Project Monterey] Settings tab is locked and cannot be rebuilt or modified.")
			return lockState.Stub
		end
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
			Default = (cfg.Theme and ThemePresets[cfg.Theme]) and cfg.Theme or "Violet",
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
			Default = math.clamp(math.round(baseGlassAlpha * 100), 5, 75),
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
			Default = math.clamp(math.round(baseCornerRadius), 4, 20),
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
			Default = math.clamp(userUIScale, 0.75, 1.25),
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
			Title = "Performance Mode",
			Description = "Lower effects for weak PCs and mobile",
			Flag = "UI/PerformanceMode",
			NoBindManager = true,
			Default = lowPerfMode,
			Callback = function(state)
				Window:SetPerformanceMode(state)
			end,
		})
		LayoutSec:AddToggle({
			Title = "FPS & Ping in Header",
			Flag = "UI/HeaderStats",
			NoBindManager = true,
			Default = showHeaderStats,
			Callback = function(state)
				Window:SetStatsVisible(state)
			end,
		})
		LayoutSec:AddToggle({
			Title = "Floating Watermark",
			Flag = "UI/Watermark",
			NoBindManager = true,
			Default = showWatermark,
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
			Default = toggleKey,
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
		local ProfileSec = SettingsTab:CreateSection("Personal Profile", "Right")
		ProfileSec:AddParagraph({
			Title = "Auto-Saved GUI",
			Content = "Theme, accent, transparency, window size, scale and every option you change are stored automatically in "
				.. ProfileFilePath
				.. " and restored the next time the script is executed.",
		})
		ProfileSec:AddToggle({
			Title = "Auto Save My GUI",
			Description = "Keep my personal setup and restore it on every launch",
			Flag = "UI/AutoSaveProfile",
			NoBindManager = true,
			Default = profileAutoSave,
			Callback = function(state)
				Window:SetProfileAutoSave(state)
			end,
		})
		ProfileSec:AddButton({
			Title = "Save Profile Now",
			Icon = "save",
			Callback = function()
				local saved = Window:SaveProfile(true)
				Window:Notify({
					Title = saved and "Profile Saved" or "Profile Not Saved",
					Text = saved and ("Stored at " .. ProfileFilePath) or "This executor has no filesystem access.",
					Duration = 3.2,
				})
			end,
		})
		ProfileSec:AddButton({
			Title = "Reload Saved Profile",
			Icon = "rotate-ccw",
			Callback = function()
				local applied = Window:LoadProfile()
				Window:Notify({
					Title = "Profile Reloaded",
					Text = applied > 0 and (tostring(applied) .. " setting(s) restored.") or "No saved profile found yet.",
					Duration = 3.2,
				})
			end,
		})
		ProfileSec:AddButton({
			Title = "Reset Personal Profile",
			Icon = "trash-2",
			Callback = function()
				Window:ResetProfile()
				Window:Notify({
					Title = "Profile Reset",
					Text = "GUI visuals and options are back to defaults.",
					Duration = 3.2,
				})
			end,
		})
		return SettingsTab
	end

	do
		local function Noop()
		end
		local lockedWidget = table.freeze({
			Get = function() return nil end,
			Set = Noop,
			SetContent = Noop,
			Refresh = Noop,
			Toggle = Noop,
			Select = Noop,
			CreateSlider = function() return nil end,
			CreateDropdown = function() return nil end,
			CreateColorPicker = function() return nil end,
			CreateOptionToggle = function() return nil end,
		})
		local function ReturnWidget()
			return lockedWidget
		end
		local lockedSectionStub = table.freeze({
			AddToggle = ReturnWidget,
			AddSlider = ReturnWidget,
			AddDropdown = ReturnWidget,
			AddColorPicker = ReturnWidget,
			AddButton = ReturnWidget,
			AddInput = ReturnWidget,
			AddKeybind = ReturnWidget,
			AddParagraph = ReturnWidget,
			CreateToggle = ReturnWidget,
			CreateSlider = ReturnWidget,
			CreateDropdown = ReturnWidget,
			CreateColorPicker = ReturnWidget,
			CreateButton = ReturnWidget,
			CreateInput = ReturnWidget,
			CreateKeybind = ReturnWidget,
			CreateParagraph = ReturnWidget,
		})
		lockState.Stub = table.freeze({
			Locked = true,
			AddToggle = ReturnWidget,
			AddSlider = ReturnWidget,
			AddDropdown = ReturnWidget,
			AddColorPicker = ReturnWidget,
			AddButton = ReturnWidget,
			AddInput = ReturnWidget,
			AddKeybind = ReturnWidget,
			AddParagraph = ReturnWidget,
			CreateToggle = ReturnWidget,
			CreateSlider = ReturnWidget,
			CreateDropdown = ReturnWidget,
			CreateColorPicker = ReturnWidget,
			CreateButton = ReturnWidget,
			CreateInput = ReturnWidget,
			CreateKeybind = ReturnWidget,
			CreateParagraph = ReturnWidget,
			CreateSection = function() return lockedSectionStub end,
			CreateConfigManager = function() return lockedSectionStub end,
			CreateKeybindManager = function() return lockedSectionStub end,
			BuildHomeDashboard = Noop,
			BuildExecutorPanel = Noop,
		})

		if type(cfg.FunctionChecks) == "table" then
			UILibrary.AddFunctionChecks(cfg.FunctionChecks)
		end

		local mainSec = Window:CreateSection({ Name = "Main", Expanded = true, LayoutOrder = 1 })
		local interfaceSec = Window:CreateSection({ Name = "Interface", Expanded = true, LayoutOrder = 9000 })
		lockState.Main = mainSec
		lockState.Interface = interfaceSec

		local homeTab = Window:CreateTab({
			Name = "Home",
			Section = mainSec,
			Icon = "house",
			IconSize = UDim2.fromOffset(15, 15),
			LayoutOrder = 1,
			Scrollable = true,
			Default = true,
		})
		homeTab:BuildHomeDashboard()

		local executorsTab = Window:CreateTab({
			Name = "Executors",
			Section = interfaceSec,
			Icon = "terminal",
			IconSize = UDim2.fromOffset(15, 15),
			LayoutOrder = 8999,
			Scrollable = true,
		})
		executorsTab:BuildExecutorPanel()

		Window:BuildSettingsPanel(interfaceSec)
		if cfg.RememberProfile ~= false then
			Window:LoadProfile()
			task.spawn(function()
				while not manualDestroy do
					task.wait(2)
					if profileAutoSave then
						local okSnap, snapshot = pcall(function()
							return HttpService:JSONEncode(CaptureProfile())
						end)
						if okSnap and type(snapshot) == "string" and snapshot ~= profileLastSnapshot then
							Window:SaveProfile(true)
						end
					end
				end
			end)
		end
		lockState.Locked = true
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
		FunctionChecks = cfg.FunctionChecks,
	})

	if cfg.Weao and cfg.Weao.CacheMinutes then
		UILibrary.WeaoStatus.cacheAge = math.max(1, cfg.Weao.CacheMinutes) * 60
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
