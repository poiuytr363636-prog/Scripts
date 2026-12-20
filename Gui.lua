local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Camera = workspace.CurrentCamera

local globalEnv = (getgenv and getgenv()) or _G or shared
if globalEnv.NeverloseCleanups then
	pcall(function()
		for _, cleanupFn in ipairs(globalEnv.NeverloseCleanups) do
			pcall(cleanupFn)
		end
	end)
end
globalEnv.NeverloseCleanups = {}

local function addCleanup(fn)
	table.insert(globalEnv.NeverloseCleanups, fn)
end

if not globalEnv.NeverloseScaleChanged then
	globalEnv.NeverloseScaleChanged = Instance.new("BindableEvent")
	addCleanup(function()
		pcall(function() globalEnv.NeverloseScaleChanged:Destroy() end)
		globalEnv.NeverloseScaleChanged = nil
	end)
end

local function setGlobalScale(newScale)
	globalEnv.NeverloseCurrentScale = newScale
	if globalEnv.NeverloseScaleChanged then
		pcall(function() globalEnv.NeverloseScaleChanged:Fire(newScale) end)
	end
end

local function getGlobalScale()
	return globalEnv.NeverloseCurrentScale or 1
end

for _, child in ipairs(Lighting:GetChildren()) do
	if child:IsA("DepthOfFieldEffect") and (child.Name:find("UIBlur_") or child.Name:find("Neverlose") or child.Name == "AtmosphericFocusEffect") then
		pcall(function() child:Destroy() end)
	end
end

if Camera then
	for _, child in ipairs(Camera:GetChildren()) do
		if child.Name == "UIBlurContainer" then
			pcall(function() child:Destroy() end)
		end
	end
end

local Blur = {}
Blur.__index = Blur
Blur.BlurEnabled = {}

function Blur.new(frame, blurIntensity)
	local self = setmetatable({
		blurIntensity = blurIntensity or 0.35,
		glassAlpha = 0,
		depthOfField = Instance.new("DepthOfFieldEffect"),
		root = Instance.new("Folder"),
		parts = {},
		parents = {},
		camera = workspace.CurrentCamera or Camera,
		bindId = "blur_effect_" .. tostring(math.random(100000, 999999)),
		frame = Instance.new("Frame"),
		folder = Instance.new("Folder"),
		owner = frame,
		visible = true,
		animValue = Instance.new("NumberValue"),
	}, Blur)

	table.insert(Blur.BlurEnabled, frame)

	self.depthOfField.Name = "AtmosphericFocusEffect"
	pcall(function()
		self.depthOfField.Parent = Lighting
		self.depthOfField.FarIntensity = 0
		self.depthOfField.FocusDistance = 51.6
		self.depthOfField.InFocusRadius = 50
		self.depthOfField.NearIntensity = self.blurIntensity
		self.depthOfField.Enabled = true
	end)

	self.animValue.Value = 0
	self.animValue.Changed:Connect(function(val)
		self.glassAlpha = math.clamp(val, 0, 1)
		if self.depthOfField and self.depthOfField.Parent then
			pcall(function()
				self.depthOfField.NearIntensity = (1 - self.glassAlpha) * self.blurIntensity
				self.depthOfField.Enabled = (self.glassAlpha < 0.999)
			end)
		end
	end)

	self.root.Name = "UIBlurContainer"
	pcall(function() self.root.Parent = self.camera end)

	self.frame.Name = "blurEffect"
	self.frame.Parent = frame
	self.frame.Size = UDim2.new(1, 0, 1, 0)
	self.frame.Position = UDim2.new(0.5, 0, 0.5, 0)
	self.frame.AnchorPoint = Vector2.new(0.5, 0.5)
	self.frame.BackgroundTransparency = 1

	self.folder.Parent = self.root
	self.folder.Name = self.frame.Name
	self.parents[#self.parents + 1] = self.frame

	self:bindToRenderStep()
	return self
end

function Blur:isNotNaN(x)
	return x == x
end

function Blur:updateOrientation(fetchProperties)
	if not self.frame or not self.frame.Parent then return end
	if not self.visible or not self.owner or not self.owner.Parent or not self.owner.Visible then
		for _, pt in pairs(self.parts) do
			pcall(function() pt.Transparency = 1 end)
		end
		return
	end

	if self.depthOfField then
		if self.depthOfField.Parent ~= Lighting then
			pcall(function() self.depthOfField.Parent = Lighting end)
		end
		if self.glassAlpha < 0.999 then
			if not self.depthOfField.Enabled or self.depthOfField.FocusDistance ~= 51.6 or self.depthOfField.InFocusRadius ~= 50 or self.depthOfField.FarIntensity ~= 0 then
				pcall(function()
					self.depthOfField.FocusDistance = 51.6
					self.depthOfField.InFocusRadius = 50
					self.depthOfField.FarIntensity = 0
					self.depthOfField.NearIntensity = (1 - self.glassAlpha) * self.blurIntensity
					self.depthOfField.Enabled = true
				end)
			end
		end
	end

	local actualTrans = math.clamp(0.98 + (1 - 0.98) * self.glassAlpha, 0.98, 1)
	local zIndex = (1 - 0.05 * self.frame.ZIndex)
	local tl, br = self.frame.AbsolutePosition, self.frame.AbsolutePosition + self.frame.AbsoluteSize
	local tr, bl = Vector2.new(br.x, tl.y), Vector2.new(tl.x, br.y)

	local rot = 0
	for _, v in ipairs(self.parents) do
		rot = rot + v.Rotation
	end

	if rot ~= 0 and rot % 180 ~= 0 then
		local mid = tl:lerp(br, 0.5)
		local s, c = math.sin(math.rad(rot)), math.cos(math.rad(rot))
		tl = Vector2.new(c * (tl.x - mid.x) - s * (tl.y - mid.y), s * (tl.x - mid.x) + c * (tl.y - mid.y)) + mid
		tr = Vector2.new(c * (tr.x - mid.x) - s * (tr.y - mid.y), s * (tr.x - mid.x) + c * (tr.y - mid.y)) + mid
		bl = Vector2.new(c * (bl.x - mid.x) - s * (bl.y - mid.y), s * (bl.x - mid.x) + c * (bl.y - mid.y)) + mid
		br = Vector2.new(c * (br.x - mid.x) - s * (br.y - mid.y), s * (br.x - mid.x) + c * (br.y - mid.y)) + mid
	end

	local cam = workspace.CurrentCamera or Camera
	if not cam then return end

	pcall(function()
		local ptl = cam:ScreenPointToRay(tl.x, tl.y, zIndex).Origin
		local ptr = cam:ScreenPointToRay(tr.x, tr.y, zIndex).Origin
		local pbl = cam:ScreenPointToRay(bl.x, bl.y, zIndex).Origin
		local pbr = cam:ScreenPointToRay(br.x, br.y, zIndex).Origin

		self:drawQuad(ptl, ptr, pbl, pbr, self.parts)
	end)

	local isTransparent = (self.glassAlpha >= 0.999)
	for _, pt in pairs(self.parts) do
		if typeof(pt) == "Instance" and pt:IsA("BasePart") then
			pt.Transparency = isTransparent and 1 or actualTrans
			if pt.Parent ~= self.folder then
				pt.Parent = self.folder
				pt.BrickColor = BrickColor.new("Institutional white")
			end
		end
	end
end

function Blur:drawQuad(v1, v2, v3, v4, parts)
	parts[1], parts[2] = self:drawTriangle(v1, v2, v3, parts[1], parts[2])
	parts[3], parts[4] = self:drawTriangle(v3, v2, v4, parts[3], parts[4])
end

local function ensureWedgePart(part)
	if not part or typeof(part) ~= "Instance" or not part:IsA("BasePart") then
		part = Instance.new("Part")
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Massless = true
		part.Material = Enum.Material.Glass
		part.Size = Vector3.new(0.2, 0.2, 0.2)
	end
	part.Archivable = true
	local mesh = part:FindFirstChild("WedgeMesh")
	if not mesh or not mesh:IsA("SpecialMesh") then
		mesh = part:FindFirstChildOfClass("SpecialMesh")
	end
	if not mesh or not mesh:IsA("SpecialMesh") then
		mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Wedge
		mesh.Name = "WedgeMesh"
		mesh.Archivable = true
		mesh.Parent = part
	else
		mesh.Name = "WedgeMesh"
		mesh.MeshType = Enum.MeshType.Wedge
	end
	return part, mesh
end

function Blur:drawTriangle(v1, v2, v3, p0, p1)
	local s1 = (v1 - v2).magnitude
	local s2 = (v2 - v3).magnitude
	local s3 = (v3 - v1).magnitude
	local smax = math.max(s1, s2, s3)
	if smax <= 0.001 then return p0, p1 end
	local A, B, C

	if s1 == smax then
		A, B, C = v1, v2, v3
	elseif s2 == smax then
		A, B, C = v2, v3, v1
	elseif s3 == smax then
		A, B, C = v3, v1, v2
	end

	local lenAB = (A - B).magnitude
	if lenAB <= 0.001 then return p0, p1 end

	local para = ((B - A).x * (C - A).x + (B - A).y * (C - A).y + (B - A).z * (C - A).z) / lenAB
	local perp = math.sqrt(math.max(0, (C - A).magnitude ^ 2 - para * para))
	local dif_para = lenAB - para

	local st = CFrame.new(B, A)
	local za = CFrame.Angles(math.pi / 2, 0, 0)
	local cf0 = st

	local Top_Look = (cf0 * za).lookVector
	local Mid_Point = A + CFrame.new(A, B).lookVector * para
	local Needed_Look = CFrame.new(Mid_Point, C).lookVector
	local dot = (Top_Look.x * Needed_Look.x + Top_Look.y * Needed_Look.y + Top_Look.z * Needed_Look.z)
	local ac = CFrame.Angles(0, 0, math.acos(math.clamp(dot, -1, 1)))

	cf0 = (cf0 * ac)
	if ((cf0 * za).lookVector - Needed_Look).magnitude > 0.01 then
		cf0 = cf0 * CFrame.Angles(0, 0, -2 * math.acos(math.clamp(dot, -1, 1)))
	end

	cf0 = (cf0 * CFrame.new(0, perp / 2, -(dif_para + para / 2)))
	local cf1 = st * ac * CFrame.Angles(0, math.pi, 0)
	if (((cf1 * za).lookVector - Needed_Look).magnitude > 0.01) then
		cf1 = cf1 * CFrame.Angles(0, 0, 2 * math.acos(math.clamp(dot, -1, 1)))
	end

	cf1 = cf1 * CFrame.new(0, perp / 2, dif_para / 2)

	local m0, m1
	p0, m0 = ensureWedgePart(p0)
	p1, m1 = ensureWedgePart(p1)

	local scale0 = Vector3.new(0, math.max(0.001, perp / 0.2), math.max(0.001, para / 0.2))
	local scale1 = Vector3.new(0, math.max(0.001, perp / 0.2), math.max(0.001, dif_para / 0.2))

	if m0 and m0.Parent then
		m0.Scale = scale0
	end
	p0.CFrame = cf0

	if m1 and m1.Parent then
		m1.Scale = scale1
	end
	p1.CFrame = cf1

	return p0, p1
end

function Blur:tween(targetAlpha, duration, easingStyle, easingDirection)
	local dur = duration or 0.22
	local style = easingStyle or Enum.EasingStyle.Quart
	local dir = easingDirection or Enum.EasingDirection.Out

	if targetAlpha < 1 then
		self.visible = true
		if self.depthOfField then self.depthOfField.Enabled = true end
	end

	local tween = TweenService:Create(self.animValue, TweenInfo.new(dur, style, dir), { Value = targetAlpha })
	tween:Play()

	if targetAlpha >= 1 then
		tween.Completed:Connect(function()
			if self.animValue.Value >= 0.99 then
				self.visible = false
				if self.depthOfField then self.depthOfField.Enabled = false end
				for _, pt in pairs(self.parts) do pt.Transparency = 1 end
			end
		end)
	end
	return tween
end

function Blur:bindToRenderStep()
	pcall(function() self:updateOrientation(true) end)
	RunService:BindToRenderStep(self.bindId, Enum.RenderPriority.Camera.Value + 1, function()
		if not self.frame or not self.frame.Parent or not self.owner or not self.owner.Parent then
			self:destroy()
			return
		end
		pcall(function() self:updateOrientation(false) end)
	end)
	addCleanup(function()
		pcall(function() RunService:UnbindFromRenderStep(self.bindId) end)
		if self.depthOfField then pcall(function() self.depthOfField:Destroy() end) end
		if self.root then pcall(function() self.root:Destroy() end) end
	end)
end

function Blur:destroy()
	pcall(function() RunService:UnbindFromRenderStep(self.bindId) end)
	if self.depthOfField then pcall(function() self.depthOfField:Destroy() end) end
	if self.root then pcall(function() self.root:Destroy() end) end
	if self.frame then pcall(function() self.frame:Destroy() end) end
	if self.animValue then pcall(function() self.animValue:Destroy() end) end
end

local CUSTOM_FONT_ASSET_ID = 11702779517
local function getMuseoFont(weight, style)
	weight = weight or Enum.FontWeight.Medium
	style = style or Enum.FontStyle.Normal
	local ok, fontFace = pcall(function()
		return Font.new("rbxassetid://" .. tostring(CUSTOM_FONT_ASSET_ID), weight, style)
	end)
	if ok and fontFace then return fontFace end
	if weight == Enum.FontWeight.Heavy or weight == Enum.FontWeight.ExtraBold or weight == Enum.FontWeight.Bold then
		return Font.fromEnum(Enum.Font.GothamBold)
	elseif weight == Enum.FontWeight.SemiBold or weight == Enum.FontWeight.Medium then
		return Font.fromEnum(Enum.Font.GothamMedium)
	else
		return Font.fromEnum(Enum.Font.Gotham)
	end
end

local FONT_MUSEO_900 = getMuseoFont(Enum.FontWeight.Heavy)
local FONT_MUSEO_700 = getMuseoFont(Enum.FontWeight.Bold)
local FONT_MUSEO_600 = getMuseoFont(Enum.FontWeight.SemiBold)
local FONT_MUSEO_500 = getMuseoFont(Enum.FontWeight.Medium)
local FONT_MUSEO_400 = getMuseoFont(Enum.FontWeight.Regular)

local function createTween(instance, time, props, style, direction)
	if not instance or typeof(props) ~= "table" then return nil end
	local tweenInfo = TweenInfo.new(time or 0.18, style or Enum.EasingStyle.Quart, direction or Enum.EasingDirection.Out)

	local ok, tween = pcall(function()
		return TweenService:Create(instance, tweenInfo, props)
	end)
	if ok and tween then
		pcall(function() tween:Play() end)
		return tween
	end

	local safeProps = {}
	for k, v in pairs(props) do
		pcall(function()
			local testTween = TweenService:Create(instance, tweenInfo, { [k] = v })
			if testTween then
				safeProps[k] = v
			end
		end)
	end

	local ok2, tween2 = pcall(function()
		return TweenService:Create(instance, tweenInfo, safeProps)
	end)
	if ok2 and tween2 then
		pcall(function() tween2:Play() end)
		return tween2
	end
	return nil
end

local function getSliderPrecision(opt, minVal, maxVal, defaultVal)
	if not opt then opt = {} end
	if opt.Precision ~= nil then return opt.Precision end
	if opt.Decimals ~= nil then return opt.Decimals end
	if opt.Step ~= nil then
		local s = string.format("%.6f", tonumber(opt.Step) or 0):gsub("0+$", "")
		local dec = s:match("%.(%d+)")
		if dec and #dec > 0 then return #dec end
	end
	local function countDec(n)
		if not n then return 0 end
		local s = string.format("%.6f", tonumber(n) or 0):gsub("0+$", "")
		local dec = s:match("%.(%d+)")
		return dec and #dec or 0
	end
	local p = math.max(countDec(minVal), countDec(maxVal), countDec(defaultVal))
	if p > 0 then return p end
	if (maxVal - minVal) <= 5 and (minVal % 1 ~= 0 or maxVal % 1 ~= 0 or (defaultVal and defaultVal % 1 ~= 0) or (maxVal - minVal <= 2)) then
		return 2
	end
	return 0
end

local function roundSliderValue(rawVal, precision, step)
	rawVal = tonumber(rawVal) or 0
	if step and step > 0 then
		local factor = 1 / step
		local rounded = math.floor(rawVal * factor + 0.5) / factor
		if precision and precision > 0 then
			local mult = 10 ^ precision
			return math.floor(rounded * mult + 0.5) / mult
		end
		return rounded
	end
	if precision and precision > 0 then
		local mult = 10 ^ precision
		return math.floor(rawVal * mult + 0.5) / mult
	end
	return math.floor(rawVal + 0.5)
end

local function formatSliderDisplay(val, suf, precision)
	suf = suf or ""
	val = tonumber(val) or 0
	if precision and precision > 0 then
		local fmt = string.format("%%.%df", precision)
		return string.format(fmt, val) .. suf
	end
	if val % 1 ~= 0 then
		local str = string.format("%.4f", val):gsub("0+$", ""):gsub("%%.$", "")
		return str .. suf
	end
	if suf == "°" then
		return string.format("%.1f°", val)
	elseif suf == "s" then
		return string.format("%.2fs", val)
	elseif suf == "%" then
		return string.format("%d%%", math.floor(val + 0.5))
	elseif suf:find("studs/s") or suf == " studs/s" then
		return string.format("%dst/s", math.floor(val + 0.5))
	elseif suf:find("studs") or suf == " studs" then
		return string.format("%dst", math.floor(val + 0.5))
	else
		return tostring(math.floor(val + 0.5)) .. suf
	end
end

local THEME = {
	MainBg = Color3.fromRGB(18, 10, 32),
	MainTransparency = 0.04,
	RightBg = Color3.fromRGB(24, 14, 42),
	RightTransparency = 0.15,
	Line = Color3.fromRGB(155, 48, 232),
	LineTransparency = 0.70,
	PanelDivider = Color3.fromRGB(70, 40, 110),
	CardBg = Color3.fromRGB(36, 22, 60),
	CardTransparency = 0.08,
	CardStroke = Color3.fromRGB(155, 48, 232),
	CardStrokeTransparency = 0.55,
	RowHover = Color3.fromRGB(56, 38, 88),
	RowHoverTransparency = 0.40,
	ButtonBg = Color3.fromRGB(52, 34, 82),
	ButtonActive = Color3.fromRGB(70, 46, 110),
	Accent = Color3.fromRGB(192, 132, 252),
	ToggleActive = Color3.fromRGB(192, 132, 252),
	ToggleOff = Color3.fromRGB(58, 44, 84),
	KnobOn = Color3.fromRGB(246, 240, 255),
	KnobOff = Color3.fromRGB(205, 196, 226),

	TopBarBg = Color3.fromRGB(22, 12, 38),
	TopBarTransparency = 0.04,
	TopBarStroke = Color3.fromRGB(155, 48, 232),
	TopBarStrokeTransparency = 0.60,

	ModalBg = Color3.fromRGB(30, 18, 50),
	ModalTransparency = 0.02,
	ModalPlateBg = Color3.fromRGB(30, 18, 50),
	ModalPlateTransparency = 0.02,
	PresetMenuBg = Color3.fromRGB(26, 15, 44),
	PresetSearchBg = Color3.fromRGB(34, 22, 56),
	PresetCardBg = Color3.fromRGB(28, 16, 46),
	PresetCardHover = Color3.fromRGB(40, 26, 64),

	DropdownBg = Color3.fromRGB(44, 28, 72),
	DropdownTransparency = 0.12,
	DropdownStroke = Color3.fromRGB(155, 48, 232),
	DropdownStrokeTransparency = 0.60,
	SliderBg = Color3.fromRGB(56, 38, 88),
	SliderFill = Color3.fromRGB(192, 132, 252),
	ValueBg = Color3.fromRGB(44, 28, 72),
	ValueStroke = Color3.fromRGB(155, 48, 232),
	ValueStrokeTransparency = 0.60,
	TextPrimary = Color3.fromRGB(246, 240, 255),
	TextSecondary = Color3.fromRGB(206, 194, 228),
	TextMuted = Color3.fromRGB(160, 148, 184),
}

local accentRefreshers = {}
local function registerAccentRefresher(fn)
	table.insert(accentRefreshers, fn)
	pcall(fn, THEME.Accent)
end

local function refreshAccentTheme()
	THEME.ToggleActive = THEME.Accent
	THEME.SliderFill = THEME.Accent
	for _, fn in ipairs(accentRefreshers) do
		pcall(fn, THEME.Accent)
	end
end

local function formatAssetId(icon)
	if not icon or icon == "" then return "" end
	if typeof(icon) == "number" then
		return "rbxassetid://" .. tostring(icon)
	end
	local str = tostring(icon)
	if str:find("^rbxasset") or str:find("^http") then
		return str
	end
	if tonumber(str) then
		return "rbxassetid://" .. str
	end
	return str
end

local function getAsset(filename, url, fallbackId)
	return fallbackId or ""
end

local mainShadowAsset = getAsset("neverlose_gui_shadow_v2.png", "", "rbxassetid://6014261993")
local logoAsset = getAsset("nl_main_logo_v2.png", "", "rbxassetid://134913889668944")
local notifyShadowAsset = getAsset("nl_notification_bg.png", "", "rbxassetid://6014261993")
local warnIconAsset = getAsset("nl_notification_warn_v5.png", "", "rbxassetid://124560466474914")

local shadowImageWM = getAsset("nl_watermark_shadow_v2.png", "", "rbxassetid://6014261993")
local logoImageWM = getAsset("nl_watermark_logo.png", "", logoAsset)
local userIconImage = getAsset("nl_watermark_usericon_v2.png", "", "rbxassetid://81589895647169")
local timeIconImage = getAsset("nl_watermark_timeicon_v2.png", "", "rbxassetid://121808839832144")
local statsIconImage = getAsset("nl_watermark_stats_v3.png", "", "rbxassetid://94212016861936")
local colorPickerSortAsset = getAsset("nl_colorpicker_sort.png", "", "rbxassetid://113179976918783")
local hotkeysIconAsset = getAsset("nl_hotkeys_icon.png", "", "rbxassetid://121474456068237")
local toggleIconAsset = getAsset("nl_toggle_icon.png", "", "rbxassetid://93898873302694")
local hkIconCreate = getAsset("nl_hk_create_v2.png", "", "rbxassetid://138635884129147")
local hkIconMode = getAsset("nl_hk_mode_v2.png", "", "rbxassetid://138133190015277")
local hkIconReset = getAsset("nl_hk_reset_v2.png", "", "rbxassetid://110116685948665")
local hkIconUnbound = getAsset("nl_hk_unbound_v2.png", "", "rbxassetid://110786993356448")
local hkIconValue = getAsset("nl_hk_value_v2.png", "", "rbxassetid://85538382643347")
local hkIconVisible = getAsset("nl_hk_visible_v2.png", "", "rbxassetid://93898873302694")

local TOP_DROPDOWN_ARROW_IMAGE_ID = 113104823049496
local TOP_SEARCH_IMAGE_ID = 88239346716427
local PROFILE_ARROW_IMAGE_ID = 99630341432099

local PRESET_ICONS = {
	Cloud = { url = "", file = "nl_cloud.png", fallback = "rbxassetid://114238209622913" },
	Save = { url = "", file = "nl_save.png", fallback = "rbxassetid://126116963775616" },
	SaveAlt = { url = "", file = "nl_save_alt.png", fallback = "rbxassetid://138212042425501" },
	Delete = { url = "", file = "nl_delete.png", fallback = "rbxassetid://109843431391323" },
	Plus = { url = "", file = "nl_plus.png", fallback = "rbxassetid://78979572434545" },
	SortAsc = { url = "", file = "nl_sort_asc.png", fallback = "rbxassetid://113179976918783" },
	SortDesc = { url = "", file = "nl_sort_desc.png", fallback = "rbxassetid://113179976918783" },
	Debug = { url = "", file = "nl_debug.png", fallback = "rbxassetid://106783148545356" },
}

local cachedCustomIcons = {}
local function getCustomIcon(iconKey)
	if not iconKey or iconKey == "" then return "" end
	local sKey = tostring(iconKey)
	if sKey:find("://") or sKey:find("asset") then return sKey end
	if cachedCustomIcons[sKey] then return cachedCustomIcons[sKey] end
	local info = PRESET_ICONS[sKey]
	if not info then
		if tonumber(sKey) then return "rbxassetid://" .. sKey end
		return sKey
	end

	local getAssetFn = getcustomasset or getsynasset or (syn and syn.get_custom_asset)
	if getAssetFn and writefile and readfile and isfile then
		local fileName = info.file
		pcall(function()
			if not isfile(fileName) and game and game.HttpGet then
				local res = game:HttpGet(info.url)
				if res and res ~= "" then writefile(fileName, res) end
			end
		end)
		if isfile(fileName) then
			local ok, asset = pcall(getAssetFn, fileName)
			if ok and asset and asset ~= "" then
				cachedCustomIcons[sKey] = asset
				return asset
			end
		end
	end
	cachedCustomIcons[sKey] = info.fallback or ""
	return cachedCustomIcons[sKey]
end

local function formatTitleCase(str)
	if not str or str == "" then return "" end
	if str:find("%l") and str:find("%u") then
		return str
	end
	return (str:lower():gsub("(%a)([%w_']*)", function(first, rest)
		return first:upper() .. rest
	end))
end

local globalActiveHotkeyEntries = {}
local activeHotkeysInstance = nil
local subMenuControlRegistry = {}
local subMenuStateCache = {}
local registeredControlsForHUD = {}
local isAnyHotkeyBindingActive = false
local closeActiveHotkeyMenus

local function syncControlHotkeyHUD(controlData)
	if not controlData then return end
	local dispName = controlData.DisplayName or controlData.Name or "Hotkey"
	if (tostring(dispName):lower() == "enabled" or tostring(dispName):lower() == "enable") and controlData.CardTitle and controlData.CardTitle ~= "" and controlData.CardTitle ~= "MODULE" then
		dispName = formatTitleCase(controlData.CardTitle)
	end
	local isBound = false
	local firstValidHk = nil
	if controlData.Hotkeys and #controlData.Hotkeys > 0 then
		for _, hk in ipairs(controlData.Hotkeys) do
			if hk.keyName and hk.keyName ~= "Unbound" and hk.keyName ~= "" and hk.keyName ~= "-" and hk.visible ~= false then
				isBound = true
				firstValidHk = hk
				break
			end
		end
	end

	local isEnabled = false
	if controlData.GetCurrentValue then
		local ok, val = pcall(controlData.GetCurrentValue)
		if ok then
			if typeof(val) == "boolean" then
				isEnabled = val
			elseif typeof(val) == "table" and val.Enabled ~= nil then
				isEnabled = (val.Enabled == true)
			end
		end
	end

	if activeHotkeysInstance and activeHotkeysInstance.AddHotkey then
		if isBound and isEnabled then
			local mode = firstValidHk and firstValidHk.mode or "Toggle"
			local keyName = firstValidHk and firstValidHk.keyName or ""
			activeHotkeysInstance:AddHotkey(dispName, true, mode, keyName)
		else
			activeHotkeysInstance:AddHotkey(dispName, false)
		end
	end
end

local function syncAllRegisteredHotkeysHUD()
	if not activeHotkeysInstance then return end
	for _, cData in ipairs(registeredControlsForHUD) do
		pcall(function() syncControlHotkeyHUD(cData) end)
	end
	if subMenuStateCache then
		for k, cData in pairs(subMenuStateCache) do
			if tostring(k):find("::__ControlData$") and typeof(cData) == "table" then
				pcall(function() syncControlHotkeyHUD(cData) end)
			end
		end
	end
end

local function createSubMenuToggleFn(cacheKey, controlName)
	return function()
		local cData = subMenuStateCache[cacheKey .. "::__ControlData"]
		local cur = subMenuStateCache[cacheKey]
		if cData and cData.GetCurrentValue then
			local ok, val = pcall(cData.GetCurrentValue)
			if ok and val ~= nil then cur = val end
		end
		local nextVal = not (cur == true)
		subMenuStateCache[cacheKey] = nextVal

		local tOpt = subMenuControlRegistry[cacheKey]
		if tOpt then
			tOpt.CurrentValue = nextVal
			if tOpt.Callback then
				pcall(function() tOpt.Callback(nextVal) end)
			end
		end

		if cData and cData.SetCurrentValue then
			pcall(function() cData.SetCurrentValue(nextVal, false) end)
		end
		if cData then
			syncControlHotkeyHUD(cData)
		else
			local hks = subMenuStateCache[cacheKey .. "::__Hotkeys"]
			local dispName = (tOpt and tOpt.DisplayName) or (cacheKey:gsub("::", " > "))
			local isBound = false
			local firstHk = nil
			if hks and #hks > 0 then
				for _, hk in ipairs(hks) do
					if hk.keyName and hk.keyName ~= "Unbound" and hk.keyName ~= "" and hk.keyName ~= "-" then
						isBound = true
						firstHk = hk
						break
					end
				end
			end
			if activeHotkeysInstance and activeHotkeysInstance.AddHotkey then
				if isBound and nextVal then
					activeHotkeysInstance:AddHotkey(dispName, true, firstHk and firstHk.mode or "Toggle", firstHk and firstHk.keyName or "")
				else
					activeHotkeysInstance:AddHotkey(dispName, false)
				end
			end
		end
	end
end

local function createSubMenuSetValFn(cacheKey, controlName)
	return function(val)
		local nextVal = (val == true)
		subMenuStateCache[cacheKey] = nextVal

		local tOpt = subMenuControlRegistry[cacheKey]
		if tOpt then
			tOpt.CurrentValue = nextVal
			if tOpt.Callback then
				pcall(function() tOpt.Callback(nextVal) end)
			end
		end

		local cData = subMenuStateCache[cacheKey .. "::__ControlData"]
		if cData and cData.SetCurrentValue then
			pcall(function() cData.SetCurrentValue(nextVal, false) end)
		end
		if cData then
			syncControlHotkeyHUD(cData)
		else
			local hks = subMenuStateCache[cacheKey .. "::__Hotkeys"]
			local dispName = (tOpt and tOpt.DisplayName) or (cacheKey:gsub("::", " > "))
			local isBound = false
			local firstHk = nil
			if hks and #hks > 0 then
				for _, hk in ipairs(hks) do
					if hk.keyName and hk.keyName ~= "Unbound" and hk.keyName ~= "" and hk.keyName ~= "-" then
						isBound = true
						firstHk = hk
						break
					end
				end
			end
			if activeHotkeysInstance and activeHotkeysInstance.AddHotkey then
				if isBound and nextVal then
					activeHotkeysInstance:AddHotkey(dispName, true, firstHk and firstHk.mode or "Toggle", firstHk and firstHk.keyName or "")
				else
					activeHotkeysInstance:AddHotkey(dispName, false)
				end
			end
		end
	end
end

local function preloadSubMenu(titleText, setupItemsFn)
	if not setupItemsFn or typeof(setupItemsFn) ~= "function" then return end
	local dummy = {
		SetMasterToggle = function(self, opt)
			if opt and opt.Name then
				local k = tostring(titleText or "SubMenu") .. "::" .. tostring(opt.Name)
				local isEnable = (tostring(opt.Name):lower() == "enabled" or tostring(opt.Name):lower() == "enable")
				local modalPathName = isEnable and formatTitleCase(titleText or "SubMenu") or (formatTitleCase(titleText or "SubMenu") .. " > " .. tostring(opt.Name))
				opt.DisplayName = modalPathName
				opt.CardTitle = titleText
				if subMenuStateCache[k] == nil then
					subMenuStateCache[k] = (opt.Default ~= nil) and opt.Default or true
				end
				subMenuControlRegistry[k] = opt
				if subMenuStateCache[k .. "::__Hotkeys"] == nil then
					subMenuStateCache[k .. "::__Hotkeys"] = opt.Hotkeys or {}
				end
			end
			return self
		end,
		AddMasterToggle = function(self, opt) return self:SetMasterToggle(opt) end,
		CreateGroup = function(self)
			local grp = {
				AddToggle = function(self, opt)
					if opt and opt.Name then
						local k = tostring(titleText or "SubMenu") .. "::" .. tostring(opt.Name)
						local isEnable = (tostring(opt.Name):lower() == "enabled" or tostring(opt.Name):lower() == "enable")
						local modalPathName = isEnable and formatTitleCase(titleText or "SubMenu") or (formatTitleCase(titleText or "SubMenu") .. " > " .. tostring(opt.Name))
						opt.DisplayName = modalPathName
						opt.CardTitle = titleText
						if subMenuStateCache[k] == nil then
							subMenuStateCache[k] = (opt.Default == true)
						end
						subMenuControlRegistry[k] = opt
						if subMenuStateCache[k .. "::__Hotkeys"] == nil then
							subMenuStateCache[k .. "::__Hotkeys"] = opt.Hotkeys or {}
						end
					end
					return self
				end,
				AddSlider = function(self, opt)
					if opt and opt.Name then
						local k = tostring(titleText or "SubMenu") .. "::" .. tostring(opt.Name)
						if subMenuStateCache[k] == nil then
							subMenuStateCache[k] = opt.Default or opt.Min or 0
						end
						subMenuControlRegistry[k] = opt
					end
					return self
				end,
				AddDivider = function(self) return self end,
			}
			return grp
		end,
		AddGroup = function(self) return self:CreateGroup() end,
		AddToggle = function(self, opt)
			if opt and opt.Name then
				local k = tostring(titleText or "SubMenu") .. "::" .. tostring(opt.Name)
				local isEnable = (tostring(opt.Name):lower() == "enabled" or tostring(opt.Name):lower() == "enable")
				local modalPathName = isEnable and formatTitleCase(titleText or "SubMenu") or (formatTitleCase(titleText or "SubMenu") .. " > " .. tostring(opt.Name))
				opt.DisplayName = modalPathName
				opt.CardTitle = titleText
				if subMenuStateCache[k] == nil then
					subMenuStateCache[k] = (opt.Default == true)
				end
				subMenuControlRegistry[k] = opt
				if subMenuStateCache[k .. "::__Hotkeys"] == nil then
					subMenuStateCache[k .. "::__Hotkeys"] = opt.Hotkeys or {}
				end
			end
			return self
		end,
		AddSlider = function(self, opt)
			if opt and opt.Name then
				local k = tostring(titleText or "SubMenu") .. "::" .. tostring(opt.Name)
				if subMenuStateCache[k] == nil then
					subMenuStateCache[k] = opt.Default or opt.Min or 0
				end
				subMenuControlRegistry[k] = opt
			end
			return self
		end,
		AddDivider = function(self) return self end,
	}
	pcall(function() setupItemsFn(dummy) end)
end

local function resolveKeyEnum(keyEnumStr, keyNameStr)
	if keyEnumStr and typeof(keyEnumStr) == "string" and keyEnumStr ~= "" then
		local enumType, enumName = keyEnumStr:match("^Enum%.([^%.]+)%.([^%.]+)$")
		if enumType and enumName then
			local ok, res = pcall(function()
				local t = Enum[enumType]
				if t then return t[enumName] end
				return nil
			end)
			if ok and res then return res end
		end
	end
	if keyNameStr and typeof(keyNameStr) == "string" and keyNameStr ~= "" and keyNameStr ~= "Unbound" and keyNameStr ~= "-" then
		if keyNameStr == "M1" then return Enum.UserInputType.MouseButton1 end
		if keyNameStr == "M2" then return Enum.UserInputType.MouseButton2 end
		if keyNameStr == "M3" then return Enum.UserInputType.MouseButton3 end
		local ok, res = pcall(function()
			return Enum.KeyCode[keyNameStr]
		end)
		if ok and res then return res end
	end
	return nil
end

local function registerGlobalHotkey(hk)
	if not hk then return end
	local found = false
	for _, existing in ipairs(globalActiveHotkeyEntries) do
		if existing == hk or (existing.id and hk.id and existing.id == hk.id) then
			found = true
			break
		end
	end
	if not found then
		table.insert(globalActiveHotkeyEntries, hk)
	end
	if hk.controlData then
		syncControlHotkeyHUD(hk.controlData)
	end
end

local function unregisterGlobalHotkey(hk)
	if not hk then return end
	for i = #globalActiveHotkeyEntries, 1, -1 do
		local existing = globalActiveHotkeyEntries[i]
		if existing == hk or (existing.id and hk.id and existing.id == hk.id) then
			table.remove(globalActiveHotkeyEntries, i)
		end
	end
	if hk.controlData then
		syncControlHotkeyHUD(hk.controlData)
	elseif activeHotkeysInstance and activeHotkeysInstance.AddHotkey then
		pcall(function()
			activeHotkeysInstance:AddHotkey(hk.displayName or hk.controlName or "", false)
		end)
	end
end

local function handleGlobalHotkeyInput(input, isBegan)
	if not input then return end
	if isAnyHotkeyBindingActive then return end
	local pCode = input.KeyCode
	local pType = input.UserInputType

	local triggeredControls = {}

	for _, hk in ipairs(globalActiveHotkeyEntries) do
		local isMatch = false
		if hk.key and (hk.key == pCode or hk.key == pType) then
			isMatch = true
		elseif hk.keyName and hk.keyName ~= "Unbound" and hk.keyName ~= "" and hk.keyName ~= "-" then
			if pCode and pCode.Name == hk.keyName then
				isMatch = true
			elseif pType == Enum.UserInputType.MouseButton1 and hk.keyName == "M1" then
				isMatch = true
			elseif pType == Enum.UserInputType.MouseButton2 and hk.keyName == "M2" then
				isMatch = true
			elseif pType == Enum.UserInputType.MouseButton3 and hk.keyName == "M3" then
				isMatch = true
			end
		end

		if isMatch then
			local ctrlId = hk.controlData or hk.controlName or tostring(hk.id or hk)
			if not triggeredControls[ctrlId] then
				triggeredControls[ctrlId] = true
				if hk.mode == "Toggle" and isBegan then
					if hk.toggleFn then
						pcall(hk.toggleFn)
					end
				elseif hk.mode == "Hold" then
					if isBegan then
						if hk.setValFn then pcall(function() hk.setValFn(true) end) end
					else
						if hk.setValFn then pcall(function() hk.setValFn(false) end) end
					end
				end
			end
		end
	end
end

UserInputService.InputBegan:Connect(function(input, gpe)
	if UserInputService:GetFocusedTextBox() then return end
	handleGlobalHotkeyInput(input, true)
end)

UserInputService.InputEnded:Connect(function(input, gpe)
	if UserInputService:GetFocusedTextBox() then return end
	handleGlobalHotkeyInput(input, false)
end)

local ConfigManager = {
	Controls = {},
	ActivePreset = "",
	MemoryConfigs = {},
	FolderRoot = "ProjectMonterey",
	FolderPath = "Neverlose/Configs",
	OnActivePresetChanged = nil,
	OnPresetListUpdated = nil,
}

local function ensureConfigFolder()
	pcall(function()
		if isfolder and makefolder then
			if not isfolder(ConfigManager.FolderRoot) then makefolder(ConfigManager.FolderRoot) end
			if not isfolder(ConfigManager.FolderPath) then makefolder(ConfigManager.FolderPath) end
		end
	end)
end

local function getControlPath(parent, textValue)
	local cardName = "General"
	local pageName = "Main"
	if parent then
		if parent.Parent and parent.Parent.Name ~= "" then
			cardName = parent.Parent.Name:gsub("Module$", "")
		elseif parent.Name ~= "" then
			cardName = parent.Name:gsub("Module$", "")
		end

		local cur = parent
		while cur and cur.Parent do
			if cur:IsA("ScrollingFrame") or cur:IsA("Frame") or cur:IsA("CanvasGroup") then
				local nm = cur.Name
				local clean = nm:gsub("Page$", ""):gsub("Wrapper$", ""):gsub("Holder$", "")
				if clean ~= "" and clean ~= "RightContent" and clean ~= "PagesHolder" and clean ~= "RightPanel" then
					pageName = clean
					break
				end
			end
			cur = cur.Parent
		end
	end
	return pageName .. "::" .. cardName .. "::" .. textValue
end

function ConfigManager.Register(parent, name, controller)
	local baseKey = getControlPath(parent, name)
	local key = baseKey
	local counter = 1
	while ConfigManager.Controls[key] do
		counter = counter + 1
		key = baseKey .. "_" .. tostring(counter)
	end
	controller.Key = key
	ConfigManager.Controls[key] = controller
	return key
end

function ConfigManager.GetStateTable()
	local state = {}
	for key, ctrl in pairs(ConfigManager.Controls) do
		if ctrl.Get then state[key] = ctrl.Get() end
		if ctrl.GetHotkeys then
			local hks = ctrl.GetHotkeys()
			if hks and #hks > 0 then
				state[key .. "::Hotkeys"] = hks
			end
		end
	end

	if subMenuStateCache then
		local subCacheData = {}
		for k, v in pairs(subMenuStateCache) do
			if tostring(k):find("::__Hotkeys$") and typeof(v) == "table" then
				local hks = {}
				for _, hk in ipairs(v) do
					if hk.keyName and hk.keyName ~= "Unbound" and hk.keyName ~= "" then
						local keyStr = nil
						if hk.key and typeof(hk.key) == "EnumItem" then
							keyStr = tostring(hk.key)
						end
						table.insert(hks, {
							keyName = hk.keyName,
							keyEnum = keyStr,
							mode = hk.mode or "Toggle",
							controlName = hk.controlName or "Toggle",
						})
					end
				end
				subCacheData[k] = hks
			elseif typeof(v) == "boolean" or typeof(v) == "number" or typeof(v) == "string" then
				subCacheData[k] = v
			end
		end
		state["__SubMenuCache"] = subCacheData
	end

	if THEME and THEME.Accent then
		state["Theme::Accent"] = {
			R = math.floor(THEME.Accent.R * 255),
			G = math.floor(THEME.Accent.G * 255),
			B = math.floor(THEME.Accent.B * 255)
		}
	end
	return state
end

function ConfigManager.ApplyStateTable(data, fireCallbacks)
	if typeof(data) ~= "table" then return end
	local dataMap = {}
	for k, v in pairs(data) do
		dataMap[k] = v
		local suffix = k:match("::(.*)$")
		if suffix and dataMap[suffix] == nil then dataMap[suffix] = v end
	end

	if dataMap["Theme::Accent"] and typeof(dataMap["Theme::Accent"]) == "table" then
		local c = dataMap["Theme::Accent"]
		if c.R and c.G and c.B then
			THEME.Accent = Color3.fromRGB(c.R, c.G, c.B)
			refreshAccentTheme()
		end
	end

	if subMenuStateCache then
		local newSubCache = (dataMap["__SubMenuCache"] and typeof(dataMap["__SubMenuCache"]) == "table") and dataMap["__SubMenuCache"] or {}

		for k, existingList in pairs(subMenuStateCache) do
			if tostring(k):find("::__Hotkeys$") and typeof(existingList) == "table" then
				if newSubCache[k] == nil or #newSubCache[k] == 0 then
					for i = #existingList, 1, -1 do
						unregisterGlobalHotkey(existingList[i])
						table.remove(existingList, i)
					end
					local cacheKey = tostring(k):gsub("::__Hotkeys$", "")
					local cData = subMenuStateCache[cacheKey .. "::__ControlData"]
					if cData then
						cData.Hotkeys = existingList
						if cData.RefreshBadges then
							pcall(cData.RefreshBadges)
						end
					end
				end
			end
		end

		for k, v in pairs(newSubCache) do
			if tostring(k):find("::__Hotkeys$") and typeof(v) == "table" then
				local existingList = subMenuStateCache[k] or {}
				for i = #existingList, 1, -1 do
					unregisterGlobalHotkey(existingList[i])
					table.remove(existingList, i)
				end
				local cacheKey = tostring(k):gsub("::__Hotkeys$", "")
				local modalPathName = cacheKey:gsub("::", " > ")
				for _, hkData in ipairs(v) do
					local resolvedKey = resolveKeyEnum(hkData.keyEnum, hkData.keyName)
					local newHk = {
						id = tick(),
						controlName = modalPathName,
						displayName = modalPathName,
						key = resolvedKey,
						keyName = hkData.keyName or "Unbound",
						mode = hkData.mode or "Toggle",
						visible = (hkData.visible ~= false),
						toggleFn = createSubMenuToggleFn(cacheKey, hkData.controlName or "Toggle"),
						setValFn = createSubMenuSetValFn(cacheKey, hkData.controlName or "Toggle"),
					}
					table.insert(existingList, newHk)
					if resolvedKey or (hkData.keyName and hkData.keyName ~= "Unbound" and hkData.keyName ~= "") then
						registerGlobalHotkey(newHk)
					end
				end
				subMenuStateCache[k] = existingList
				local cData = subMenuStateCache[cacheKey .. "::__ControlData"]
				if cData then
					cData.DisplayName = modalPathName
					cData.Hotkeys = existingList
					if cData.RefreshBadges then
						pcall(cData.RefreshBadges)
					end
				end
			else
				subMenuStateCache[k] = v
				local tOpt = subMenuControlRegistry[tostring(k)]
				if tOpt then
					tOpt.CurrentValue = v
					if fireCallbacks ~= false and tOpt.Callback then
						pcall(function() tOpt.Callback(v) end)
					end
				end
				local cData = subMenuStateCache[tostring(k) .. "::__ControlData"]
				if cData and cData.SetCurrentValue then
					pcall(function() cData.SetCurrentValue(v, false) end)
				end
			end
		end

		if closeActiveHotkeyMenus then
			pcall(closeActiveHotkeyMenus)
		end
	end

	for key, ctrl in pairs(ConfigManager.Controls) do
		if ctrl and ctrl.Set then
			local val = dataMap[key]
			if val == nil then
				local suffix = key:match("::(.*)$")
				if suffix and dataMap[suffix] ~= nil then val = dataMap[suffix] end
			end
			if val == nil then val = ctrl.Default end
			if val ~= nil then
				pcall(function() ctrl.Set(val, fireCallbacks ~= false) end)
			end
		end
		if ctrl and ctrl.SetHotkeys then
			local hkKey = key .. "::Hotkeys"
			local hkData = dataMap[hkKey]
			if hkData == nil then
				local suffix = key:match("::(.*)$")
				if suffix and dataMap[suffix .. "::Hotkeys"] ~= nil then
					hkData = dataMap[suffix .. "::Hotkeys"]
				end
			end
			if hkData and typeof(hkData) == "table" then
				pcall(function() ctrl.SetHotkeys(hkData) end)
			else
				pcall(function() ctrl.SetHotkeys({}) end)
			end
		end
	end

	task.defer(syncAllRegisteredHotkeysHUD)
end

function ConfigManager.GetPresetsList()
	local list = {}
	local seen = {}
	local function addPreset(name)
		if not seen[name] then
			seen[name] = true
			table.insert(list, { Name = name, IsActive = (name == ConfigManager.ActivePreset) })
		end
	end

	pcall(function()
		if listfiles and isfolder and isfolder(ConfigManager.FolderPath) then
			for _, file in ipairs(listfiles(ConfigManager.FolderPath)) do
				local name = file:match("([^/\\]+)%.json$")
				if name and name ~= "" then addPreset(name) end
			end
		end
	end)

	for name, _ in pairs(ConfigManager.MemoryConfigs) do addPreset(name) end
	return list
end

function ConfigManager.SaveConfig(name)
	if not name or name == "" then name = (ConfigManager.ActivePreset ~= "" and ConfigManager.ActivePreset) or "Default" end
	local state = ConfigManager.GetStateTable()
	ConfigManager.MemoryConfigs[name] = state
	local ok, json = pcall(function() return HttpService:JSONEncode(state) end)
	if ok and json then
		pcall(function()
			ensureConfigFolder()
			if writefile then writefile(ConfigManager.FolderPath .. "/" .. name .. ".json", json) end
		end)
	end
	ConfigManager.ActivePreset = name
	if ConfigManager.OnActivePresetChanged then ConfigManager.OnActivePresetChanged(name) end
	if ConfigManager.OnPresetListUpdated then ConfigManager.OnPresetListUpdated() end
end

function ConfigManager.LoadConfig(name)
	if not name or name == "" then return end
	local preloadedData = nil
	pcall(function()
		local path = ConfigManager.FolderPath .. "/" .. name .. ".json"
		if isfile and isfile(path) and readfile then
			local content = readfile(path)
			if content and content ~= "" then
				local ok, parsed = pcall(function() return HttpService:JSONDecode(content) end)
				if ok and typeof(parsed) == "table" then preloadedData = parsed end
			end
		end
	end)

	if not preloadedData and ConfigManager.MemoryConfigs[name] then
		preloadedData = ConfigManager.MemoryConfigs[name]
	end

	if preloadedData then
		ConfigManager.ActivePreset = name
		if ConfigManager.OnActivePresetChanged then ConfigManager.OnActivePresetChanged(name) end
		if ConfigManager.OnPresetListUpdated then ConfigManager.OnPresetListUpdated() end
		ConfigManager.ApplyStateTable(preloadedData, true)
	end
end

function ConfigManager.CreateConfig(name)
	if not name or name == "" then name = ConfigManager.GetNextDefaultName() end
	ConfigManager.SaveConfig(name)
end

function ConfigManager.GetNextDefaultName()
	local list = ConfigManager.GetPresetsList()
	local maxNum = 0
	for _, p in ipairs(list) do
		local num = p.Name:match("^Config (%d+)$")
		if num then
			maxNum = math.max(maxNum, tonumber(num) or 0)
		end
	end
	return "Config " .. tostring(maxNum + 1)
end

function ConfigManager.DeleteConfig(name)
	if not name or name == "" then return end
	ConfigManager.MemoryConfigs[name] = nil
	pcall(function()
		local path = ConfigManager.FolderPath .. "/" .. name .. ".json"
		if isfile and isfile(path) and delfile then
			delfile(path)
		end
	end)
	if ConfigManager.ActivePreset == name then
		ConfigManager.ActivePreset = ""
		if ConfigManager.OnActivePresetChanged then ConfigManager.OnActivePresetChanged("") end
	end
	if ConfigManager.OnPresetListUpdated then ConfigManager.OnPresetListUpdated() end
end

function ConfigManager.RenameConfig(oldName, newName)
	if not oldName or oldName == "" or not newName or newName == "" then return end
	local state = ConfigManager.MemoryConfigs[oldName]
	pcall(function()
		local oldPath = ConfigManager.FolderPath .. "/" .. oldName .. ".json"
		if isfile and isfile(oldPath) and readfile then
			local content = readfile(oldPath)
			local ok, parsed = pcall(function() return HttpService:JSONDecode(content) end)
			if ok and typeof(parsed) == "table" then state = parsed end
			if delfile then delfile(oldPath) end
		end
	end)
	ConfigManager.MemoryConfigs[oldName] = nil
	ConfigManager.MemoryConfigs[newName] = state or ConfigManager.GetStateTable()
	pcall(function()
		ensureConfigFolder()
		if writefile and state then
			writefile(ConfigManager.FolderPath .. "/" .. newName .. ".json", HttpService:JSONEncode(state))
		end
	end)
	if ConfigManager.ActivePreset == oldName then
		ConfigManager.ActivePreset = newName
		if ConfigManager.OnActivePresetChanged then ConfigManager.OnActivePresetChanged(newName) end
	end
	if ConfigManager.OnPresetListUpdated then ConfigManager.OnPresetListUpdated() end
end

function ConfigManager.ShareConfig(name)
	local state = ConfigManager.MemoryConfigs[name]
	if not state then
		pcall(function()
			local path = ConfigManager.FolderPath .. "/" .. name .. ".json"
			if isfile and isfile(path) and readfile then
				local content = readfile(path)
				if content and content ~= "" then
					state = HttpService:JSONDecode(content)
				end
			end
		end)
	end
	if not state then state = ConfigManager.GetStateTable() end
	local ok, json = pcall(function() return HttpService:JSONEncode(state) end)
	if ok and json then
		local setClip = setclipboard or toclipboard or (Clipboard and Clipboard.set) or (syn and syn.write_clipboard)
		if setClip then
			setClip(json)
		end
	end
end

local Neverlose = {
	Theme = THEME,
	ConfigManager = ConfigManager,
	Windows = {},
	Notifications = {},
	WatermarkInstance = nil,
	Enums = {
		Hitboxes = {
			Head = "Head",
			Chest = "Chest",
			Stomach = "Stomach",
			Arms = "Arms",
			Legs = "Legs"
		},
		TargetModes = {
			Nearest = "Nearest",
			LowestFov = "Lowest FOV",
			HighestDamage = "Highest Damage"
		},
		KeybindModes = {
			Toggle = "Toggle",
			Hold = "Hold",
			Always = "Always"
		},
		Chams = {
			Flat = "Flat",
			Glow = "Glow",
			Glass = "Glass",
			Wireframe = "Wireframe"
		},
		ChamsMaterials = {
			Flat = "Flat",
			Glow = "Glow",
			Glass = "Glass",
			Wireframe = "Wireframe"
		},
		TopBarModes = {
			Global = "Global",
			PerWeapon = "Per-Weapon",
			Matchmaking = "Matchmaking"
		},
		CornerTypes = {
			Top = "top",
			Bottom = "bottom",
			Round = "round",
			None = "none"
		},
		SortModes = {
			Ascending = "asc",
			Descending = "desc"
		},
		Easing = {
			Quart = Enum.EasingStyle.Quart,
			Quint = Enum.EasingStyle.Quint,
			Cubic = Enum.EasingStyle.Cubic,
			Exponential = Enum.EasingStyle.Exponential
		}
	}
}

pcall(function()
	if getgenv then
		getgenv().NeverloseEnums = Neverlose.Enums
	end
end)

local function createNotificationGui()
	local NotifyGui = Instance.new("ScreenGui")
	NotifyGui.Name = "NeverloseNotifications"
	NotifyGui.ResetOnSpawn = false
	NotifyGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	NotifyGui.DisplayOrder = 2147483647

	local success, hiddenContainer = pcall(function()
		return (gethui and gethui()) or CoreGui
	end)
	if not success or not hiddenContainer then
		hiddenContainer = CoreGui
	end

	if hiddenContainer:FindFirstChild("NeverloseNotifications") then
		hiddenContainer:FindFirstChild("NeverloseNotifications"):Destroy()
	end

	NotifyGui.Parent = hiddenContainer

	local Container = Instance.new("Frame")
	Container.Name = "Container"
	Container.Size = UDim2.new(0, 300, 1, -40)
	Container.Position = UDim2.new(0, 15, 0, 15)
	Container.BackgroundTransparency = 1
	Container.Parent = NotifyGui

	local UIListLayout = Instance.new("UIListLayout")
	UIListLayout.Parent = Container
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	UIListLayout.Padding = UDim.new(0, 10)

	addCleanup(function()
		pcall(function() NotifyGui:Destroy() end)
	end)

	return Container
end

local NotificationContainer = createNotificationGui()

local NotifyFunc = function(text, duration)
	text = tostring(text or "Notification")
	duration = duration or 3

	local Wrapper = Instance.new("Frame")
	Wrapper.Name = "Wrapper"
	Wrapper.BackgroundTransparency = 1
	Wrapper.Size = UDim2.new(0, 10, 0, 0)
	Wrapper.ClipsDescendants = false
	Wrapper.Parent = NotificationContainer

	local Notification = Instance.new("Frame")
	Notification.Name = "Notification"
	Notification.BackgroundTransparency = 1
	Notification.Parent = Wrapper

	local Shadow = Instance.new("ImageLabel")
	Shadow.Name = "Shadow"
	Shadow.BackgroundTransparency = 1
	Shadow.Size = UDim2.new(1, 16, 1, 16)
	Shadow.Position = UDim2.new(0, -10, 0, -10)
	Shadow.Image = notifyShadowAsset
	Shadow.ZIndex = 1
	Shadow.ScaleType = Enum.ScaleType.Slice
	Shadow.SliceCenter = Rect.new(30, 30, 734, 46)
	Shadow.Parent = Notification

	local UICorner = Instance.new("UICorner")
	UICorner.CornerRadius = UDim.new(0, 16)
	UICorner.Parent = Notification

	local NotifyFill = Instance.new("Frame")
	NotifyFill.Name = "NotifyFill"
	NotifyFill.Size = UDim2.new(1, 0, 1, 0)
	NotifyFill.BackgroundColor3 = THEME.ModalBg
	NotifyFill.BorderSizePixel = 0
	NotifyFill.ZIndex = 2
	NotifyFill.Parent = Notification

	local NotifyFillCorner = Instance.new("UICorner")
	NotifyFillCorner.CornerRadius = UDim.new(0, 8)
	NotifyFillCorner.Parent = NotifyFill

	local NotifyStroke = Instance.new("UIStroke")
	NotifyStroke.Color = Color3.fromRGB(155, 48, 232)
	NotifyStroke.Thickness = 1
	NotifyStroke.Transparency = 0.45
	NotifyStroke.Parent = NotifyFill

	local Indicator = Instance.new("Frame")
	Indicator.Name = "Indicator"
	Indicator.Size = UDim2.new(0, 2, 0, 14)
	Indicator.AnchorPoint = Vector2.new(0, 0.5)
	Indicator.Position = UDim2.new(0, 8, 0.5, 0)
	Indicator.BackgroundColor3 = THEME.Accent
	Indicator.BorderSizePixel = 0
	Indicator.ZIndex = 5
	Indicator.Parent = Notification

	local IndicatorCorner = Instance.new("UICorner")
	IndicatorCorner.CornerRadius = UDim.new(0, 10)
	IndicatorCorner.Parent = Indicator

	local IndicatorGradient = Instance.new("UIGradient")
	IndicatorGradient.Rotation = 90
	IndicatorGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0),
		NumberSequenceKeypoint.new(0.8, 0),
		NumberSequenceKeypoint.new(1, 1)
	})
	IndicatorGradient.Parent = Indicator

	local IconLabel = Instance.new("ImageLabel")
	IconLabel.Name = "Icon"
	IconLabel.Size = UDim2.new(0, 16, 0, 16)
	IconLabel.AnchorPoint = Vector2.new(0, 0.5)
	IconLabel.Position = UDim2.new(0, 14, 0.5, 0)
	IconLabel.BackgroundTransparency = 1
	IconLabel.Image = warnIconAsset
	IconLabel.ImageColor3 = THEME.Accent
	IconLabel.ScaleType = Enum.ScaleType.Fit
	IconLabel.ZIndex = 4
	IconLabel.Parent = Notification

	local TextLabel = Instance.new("TextLabel")
	TextLabel.Name = "Text"
	TextLabel.Size = UDim2.new(1, -43, 0, 16)
	TextLabel.AnchorPoint = Vector2.new(0, 0.5)
	TextLabel.Position = UDim2.new(0, 35, 0.5, 0)
	TextLabel.BackgroundTransparency = 1
	TextLabel.Text = text
	TextLabel.TextColor3 = THEME.TextPrimary
	TextLabel.TextSize = 12
	TextLabel.FontFace = FONT_MUSEO_500
	TextLabel.TextXAlignment = Enum.TextXAlignment.Left
	TextLabel.ZIndex = 4
	TextLabel.Parent = Notification

	local textBounds = TextService:GetTextSize(text, 12, Enum.Font.GothamMedium, Vector2.new(10000, 16))
	local textWidth = textBounds.X

	if textWidth < 150 then textWidth = 150 end
	local targetWidth = textWidth + 50

	Notification.Size = UDim2.new(0, targetWidth, 0, 22)
	Wrapper.Size = UDim2.new(0, targetWidth, 0, 0)

	local startOffset = -40
	Notification.Position = UDim2.new(0, startOffset, 0, 0)
	Shadow.ImageTransparency = 1
	Indicator.BackgroundTransparency = 1
	IconLabel.ImageTransparency = 1
	TextLabel.TextTransparency = 1

	local tweenWrapper = TweenService:Create(Wrapper, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(0, targetWidth, 0, 26) })
	tweenWrapper:Play()

	local slideInInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	TweenService:Create(Notification, slideInInfo, { Position = UDim2.new(0, 0, 0, 0) }):Play()
	TweenService:Create(Indicator, slideInInfo, { BackgroundTransparency = 0 }):Play()
	TweenService:Create(IconLabel, slideInInfo, { ImageTransparency = 0 }):Play()
	TweenService:Create(TextLabel, slideInInfo, { TextTransparency = 0 }):Play()

	task.delay(duration, function()
		local slideOutInfo = TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		local tweenOutPos = TweenService:Create(Notification, slideOutInfo, { Position = UDim2.new(0, startOffset, 0, 0) })

		tweenOutPos:Play()
		TweenService:Create(Shadow, slideOutInfo, { ImageTransparency = 1 }):Play()
		TweenService:Create(Indicator, slideOutInfo, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(IconLabel, slideOutInfo, { ImageTransparency = 1 }):Play()
		TweenService:Create(TextLabel, slideOutInfo, { TextTransparency = 1 }):Play()

		tweenOutPos.Completed:Connect(function()
			local tweenWrapperOut = TweenService:Create(Wrapper, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(0, targetWidth, 0, 0) })
			tweenWrapperOut:Play()
			tweenWrapperOut.Completed:Connect(function()
				Wrapper:Destroy()
			end)
		end)
	end)
end

pcall(function()
	if getgenv then
		getgenv().Notify = NotifyFunc
	end
	if _G then
		_G.Notify = NotifyFunc
	end
end)

function Neverlose:Notify(options)
	local msg = "Notification"
	local dur = 3
	if type(options) == "string" then
		msg = options
	elseif type(options) == "table" then
		msg = options.Text or options.Message or options.Title or "Notification"
		dur = options.Duration or options.Time or 3
	end
	pcall(function()
		NotifyFunc(msg, dur)
	end)
end

local function createWatermark(options)
	options = options or {}
	local success, hiddenContainer = pcall(function()
		return (gethui and gethui()) or CoreGui
	end)
	if not success or not hiddenContainer then
		hiddenContainer = CoreGui
	end

	if hiddenContainer:FindFirstChild("WatermarkGui") then
		hiddenContainer.WatermarkGui:Destroy()
	end

	local WatermarkGui = Instance.new("ScreenGui")
	WatermarkGui.Name = "WatermarkGui"
	WatermarkGui.ResetOnSpawn = false
	WatermarkGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	WatermarkGui.DisplayOrder = 2147483646
	WatermarkGui.IgnoreGuiInset = true
	WatermarkGui.Parent = hiddenContainer

	local Background = Instance.new("Frame")
	Background.Name = "Background"
	Background.Size = UDim2.new(0, 415, 0, 26)
	Background.AnchorPoint = Vector2.new(1, 0)
	Background.Position = UDim2.new(1, 65, 0, 10)
	Background.BackgroundTransparency = 1
	Background.BorderSizePixel = 0
	Background.ZIndex = 2
	Background.Parent = WatermarkGui

	local wmDragging = false
	local wmDragMoved = 0
	local function attachWmDrag(target)
		target.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		wmDragging = true
		wmDragMoved = 0
		local dragStartPos = input.Position
		local basePos = Background.Position
		local moveConn = UserInputService.InputChanged:Connect(function(chInput)
			if not wmDragging then
				return
			end
			if chInput.UserInputType ~= Enum.UserInputType.MouseMovement and chInput.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			local delta = chInput.Position - dragStartPos
			wmDragMoved = math.max(wmDragMoved, math.abs(delta.X) + math.abs(delta.Y))
			Background.Position = UDim2.new(basePos.X.Scale, basePos.X.Offset + delta.X, basePos.Y.Scale, basePos.Y.Offset + delta.Y)
		end)
		local endConn
		endConn = UserInputService.InputEnded:Connect(function(endInput)
			if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
				wmDragging = false
				moveConn:Disconnect()
				endConn:Disconnect()
			end
		end)
		end)
	end
	attachWmDrag(Background)

	local DragHit = Instance.new("TextButton")
	DragHit.Name = "DragHit"
	DragHit.Parent = Background
	DragHit.BackgroundTransparency = 1
	DragHit.Size = UDim2.new(1, 0, 1, 0)
	DragHit.Text = ""
	DragHit.AutoButtonColor = false
	DragHit.ZIndex = 9
	attachWmDrag(DragHit)

	local Shadow = Instance.new("ImageLabel")
	Shadow.Name = "Shadow"
	Shadow.BackgroundTransparency = 1
	Shadow.Size = UDim2.new(1, 15, 0, 26)
	Shadow.Position = UDim2.new(0, -100, 0, 0)
	Shadow.Image = shadowImageWM
	Shadow.ImageTransparency = 1
	Shadow.ZIndex = 1
	Shadow.ScaleType = Enum.ScaleType.Slice
	Shadow.SliceCenter = Rect.new(128, 128, 384, 384)
	Shadow.Parent = Background

	local UICorner = Instance.new("UICorner")
	UICorner.CornerRadius = UDim.new(0, 16)
	UICorner.Parent = Background

	local MonetFill = Instance.new("Frame")
	MonetFill.Name = "MonetFill"
	MonetFill.Size = UDim2.new(1, 0, 1, 0)
	MonetFill.BackgroundColor3 = Color3.fromRGB(20, 13, 32)
	MonetFill.BackgroundTransparency = 0
	MonetFill.BorderSizePixel = 0
	MonetFill.ZIndex = 0
	MonetFill.Parent = Shadow

	local MonetFillCorner = Instance.new("UICorner")
	MonetFillCorner.CornerRadius = UDim.new(0, 7)
	MonetFillCorner.Parent = MonetFill

	local MonetStroke = Instance.new("UIStroke")
	MonetStroke.Color = Color3.fromRGB(155, 48, 232)
	MonetStroke.Thickness = 1
	MonetStroke.Transparency = 0.35
	MonetStroke.Parent = MonetFill

	local localPlayer = Players.LocalPlayer
	local userId = localPlayer and localPlayer.UserId or 1
	local avatarUrl = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=48&h=48"

	local AvatarBackground = Instance.new("Frame")
	AvatarBackground.Name = "AvatarBackground"
	AvatarBackground.Size = UDim2.new(0, 20, 0, 20)
	AvatarBackground.AnchorPoint = Vector2.new(1, 0.5)
	AvatarBackground.Position = UDim2.new(1, -13, 0.5, 0)
	AvatarBackground.BackgroundColor3 = THEME.PresetCardBg
	AvatarBackground.BorderSizePixel = 0
	AvatarBackground.ZIndex = 3
	AvatarBackground.Parent = Shadow

	local AvatarBgCorner = Instance.new("UICorner")
	AvatarBgCorner.CornerRadius = UDim.new(1, 0)
	AvatarBgCorner.Parent = AvatarBackground

	local AvatarImage = Instance.new("ImageLabel")
	AvatarImage.Name = "AvatarImage"
	AvatarImage.Size = UDim2.new(1, 0, 1, 0)
	AvatarImage.BackgroundTransparency = 1
	AvatarImage.Image = avatarUrl
	AvatarImage.ZIndex = 4
	AvatarImage.Parent = AvatarBackground

	task.spawn(function()
		pcall(function()
			local content, isReady = Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
			if isReady and content and AvatarImage and AvatarImage.Parent then
				AvatarImage.Image = content
			end
		end)
	end)

	local AvatarCorner = Instance.new("UICorner")
	AvatarCorner.CornerRadius = UDim.new(1, 0)
	AvatarCorner.Parent = AvatarImage

	local LogoImage = Instance.new("ImageLabel")
	LogoImage.Name = "LogoImage"
	LogoImage.Size = UDim2.new(0, 15, 0, 15)
	LogoImage.AnchorPoint = Vector2.new(0, 0.5)
	LogoImage.Position = UDim2.new(0, 19, 0.5, 0)
	LogoImage.BackgroundTransparency = 1
	LogoImage.Image = logoImageWM
	LogoImage.ScaleType = Enum.ScaleType.Fit
	LogoImage.ZIndex = 4
	LogoImage.Parent = Shadow

	local StatsIcon = Instance.new("ImageLabel")
	StatsIcon.Name = "StatsIcon"
	StatsIcon.Size = UDim2.new(0, 13, 0, 13)
	StatsIcon.AnchorPoint = Vector2.new(0, 0.5)
	StatsIcon.Position = UDim2.new(0, 44, 0.5, 0)
	StatsIcon.BackgroundTransparency = 1
	StatsIcon.Image = statsIconImage
	StatsIcon.ImageColor3 = Color3.fromRGB(192, 132, 252)
	StatsIcon.ScaleType = Enum.ScaleType.Fit
	StatsIcon.ZIndex = 4
	StatsIcon.Parent = Shadow

	local StatsText = Instance.new("TextLabel")
	StatsText.Name = "StatsText"
	StatsText.Size = UDim2.new(0, 200, 0, 16)
	StatsText.AnchorPoint = Vector2.new(0, 0.5)
	StatsText.Position = UDim2.new(0, 66, 0.5, 0)
	StatsText.BackgroundTransparency = 1
	StatsText.Text = "244 FPS 127 (1%L)"
	StatsText.TextColor3 = THEME.TextPrimary
	StatsText.TextSize = 12
	StatsText.FontFace = FONT_MUSEO_500
	StatsText.TextXAlignment = Enum.TextXAlignment.Left
	StatsText.ZIndex = 4
	StatsText.Parent = Shadow

	local UserIcon = Instance.new("ImageLabel")
	UserIcon.Name = "UserIcon"
	UserIcon.Size = UDim2.new(0, 12, 0, 12)
	UserIcon.AnchorPoint = Vector2.new(0, 0.5)
	UserIcon.Position = UDim2.new(0, 180, 0.5, 0)
	UserIcon.BackgroundTransparency = 1
	UserIcon.Image = userIconImage
	UserIcon.ImageColor3 = Color3.fromRGB(192, 132, 252)
	UserIcon.ScaleType = Enum.ScaleType.Fit
	UserIcon.ZIndex = 4
	UserIcon.Parent = Shadow

	local UserText = Instance.new("TextLabel")
	UserText.Name = "UserText"
	UserText.Size = UDim2.new(0, 200, 0, 16)
	UserText.AnchorPoint = Vector2.new(0, 0.5)
	UserText.Position = UDim2.new(0, 200, 0.5, 0)
	UserText.BackgroundTransparency = 1
	UserText.Text = options.CustomText or (Players.LocalPlayer and Players.LocalPlayer.Name or "Player")
	UserText.TextColor3 = THEME.TextPrimary
	UserText.TextSize = 12
	UserText.FontFace = FONT_MUSEO_500
	UserText.TextXAlignment = Enum.TextXAlignment.Left
	UserText.ZIndex = 4
	UserText.Parent = Shadow

	local TimeIcon = Instance.new("ImageLabel")
	TimeIcon.Name = "TimeIcon"
	TimeIcon.Size = UDim2.new(0, 12, 0, 12)
	TimeIcon.AnchorPoint = Vector2.new(0, 0.5)
	TimeIcon.Position = UDim2.new(0, 295, 0.5, 0)
	TimeIcon.BackgroundTransparency = 1
	TimeIcon.Image = timeIconImage
	TimeIcon.ImageColor3 = Color3.fromRGB(192, 132, 252)
	TimeIcon.ScaleType = Enum.ScaleType.Fit
	TimeIcon.ZIndex = 4
	TimeIcon.Parent = Shadow

	local TimeText = Instance.new("TextLabel")
	TimeText.Name = "TimeText"
	TimeText.Size = UDim2.new(0, 100, 0, 16)
	TimeText.AnchorPoint = Vector2.new(0, 0.5)
	TimeText.Position = UDim2.new(0, 315, 0.5, 0)
	TimeText.BackgroundTransparency = 1
	TimeText.Text = os.date("%H:%M")
	TimeText.TextColor3 = THEME.TextPrimary
	TimeText.TextSize = 12
	TimeText.FontFace = FONT_MUSEO_500
	TimeText.TextXAlignment = Enum.TextXAlignment.Left
	TimeText.ZIndex = 4
	TimeText.Parent = Shadow

	local frames = 0
	local renderConn = RunService.RenderStepped:Connect(function()
		frames = frames + 1
	end)
	task.spawn(function()
		while task.wait(1) do
			if not StatsText.Parent then
				renderConn:Disconnect()
				break
			end
			local currentFrames = frames
			frames = 0
			local low = math.max(0, math.floor(currentFrames * 0.6))
			StatsText.Text = tostring(currentFrames) .. " FPS " .. tostring(low) .. " (1%L)"
			TimeText.Text = os.date("%H:%M")

			StatsIcon.ImageColor3 = THEME.Accent
			UserIcon.ImageColor3 = THEME.Accent
			TimeIcon.ImageColor3 = THEME.Accent

			local currentX = 19
			LogoImage.Position = UDim2.new(0, currentX, 0.5, 0)
			currentX = currentX + LogoImage.Size.X.Offset + 12

			StatsIcon.Position = UDim2.new(0, currentX, 0.5, 0)
			currentX = currentX + StatsIcon.Size.X.Offset + 5

			StatsText.Position = UDim2.new(0, currentX, 0.5, 0)
			currentX = currentX + StatsText.TextBounds.X + 15

			UserIcon.Position = UDim2.new(0, currentX, 0.5, 0)
			currentX = currentX + UserIcon.Size.X.Offset + 5

			UserText.Position = UDim2.new(0, currentX, 0.5, 0)
			currentX = currentX + UserText.TextBounds.X + 15

			TimeIcon.Position = UDim2.new(0, currentX, 0.5, 0)
			currentX = currentX + TimeIcon.Size.X.Offset + 5

			TimeText.Position = UDim2.new(0, currentX, 0.5, 0)
			currentX = currentX + TimeText.TextBounds.X

			local targetSize = UDim2.new(0, currentX + 45, 0, 26)
			if Background.Size ~= targetSize then
				local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				TweenService:Create(Background, tweenInfo, { Size = targetSize }):Play()
			end
		end
	end)

	local inst = {
		Gui = WatermarkGui,
		Background = Background,
		ResetPosition = function(self)
			Background.Position = UDim2.new(1, 65, 0, 10)
		end,
		SetText = function(self, newText) UserText.Text = tostring(newText) end,
		Destroy = function(self)
			renderConn:Disconnect()
			pcall(function() WatermarkGui:Destroy() end)
		end
	}
	addCleanup(function() inst:Destroy() end)
	return inst
end

function Neverlose:Watermark(options)
	options = options or {}
	if self.WatermarkInstance then
		pcall(function() self.WatermarkInstance:Destroy() end)
		self.WatermarkInstance = nil
	end

	if options.Enabled == false then return end
	self.WatermarkInstance = createWatermark(options)
	return self.WatermarkInstance
end

local function createHotkeys(options)
	options = options or {}
	local success, hiddenContainer = pcall(function()
		return (gethui and gethui()) or CoreGui
	end)
	if not success or not hiddenContainer then
		hiddenContainer = CoreGui
	end

	if hiddenContainer:FindFirstChild("NeverloseHotkeysGui") then
		pcall(function() hiddenContainer.NeverloseHotkeysGui:Destroy() end)
	end

	local HotkeysGui = Instance.new("ScreenGui")
	HotkeysGui.Name = "NeverloseHotkeysGui"
	HotkeysGui.ResetOnSpawn = false
	HotkeysGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	HotkeysGui.DisplayOrder = 2147483645
	HotkeysGui.IgnoreGuiInset = true
	HotkeysGui.Parent = hiddenContainer

	local MainContainer = Instance.new("Frame")
	MainContainer.Name = "HotkeysContainer"
	MainContainer.Size = UDim2.new(0, 160, 0, 0)
	MainContainer.Position = options.Position or UDim2.new(0, 40, 0.45, 0)
	MainContainer.BackgroundTransparency = 1
	MainContainer.BorderSizePixel = 0
	MainContainer.AutomaticSize = Enum.AutomaticSize.Y
	MainContainer.ZIndex = 10
	MainContainer.Parent = HotkeysGui

	local HeaderFrame = Instance.new("Frame")
	HeaderFrame.Name = "Header"
	HeaderFrame.Size = UDim2.new(0, 120, 0, 36)
	HeaderFrame.BackgroundTransparency = 1
	HeaderFrame.BorderSizePixel = 0
	HeaderFrame.ZIndex = 11
	HeaderFrame.Parent = MainContainer

	local HeaderShadow = Instance.new("ImageLabel")
	HeaderShadow.Name = "Shadow"
	HeaderShadow.BackgroundTransparency = 1
	HeaderShadow.Size = UDim2.new(1, 16, 1, 18)
	HeaderShadow.Position = UDim2.new(0, -8, 0, -9)
	HeaderShadow.Image = notifyShadowAsset
	HeaderShadow.ZIndex = 10
	HeaderShadow.ScaleType = Enum.ScaleType.Slice
	HeaderShadow.SliceCenter = Rect.new(30, 30, 734, 46)
	HeaderShadow.ImageTransparency = 1
	HeaderShadow.Parent = HeaderFrame

	local HeaderFill = Instance.new("Frame")
	HeaderFill.Name = "HeaderFill"
	HeaderFill.Size = UDim2.new(1, 0, 1, 0)
	HeaderFill.BackgroundColor3 = THEME.ModalBg
	HeaderFill.BorderSizePixel = 0
	HeaderFill.ZIndex = 10
	HeaderFill.Parent = HeaderFrame

	local HeaderFillCorner = Instance.new("UICorner")
	HeaderFillCorner.CornerRadius = UDim.new(0, 8)
	HeaderFillCorner.Parent = HeaderFill

	local HeaderFillStroke = Instance.new("UIStroke")
	HeaderFillStroke.Color = Color3.fromRGB(155, 48, 232)
	HeaderFillStroke.Thickness = 1
	HeaderFillStroke.Transparency = 0.45
	HeaderFillStroke.Parent = HeaderFill

	local HeaderContent = Instance.new("Frame")
	HeaderContent.Name = "Content"
	HeaderContent.Size = UDim2.new(1, 0, 1, 0)
	HeaderContent.Position = UDim2.new(0.5, 0, 0.5, 0)
	HeaderContent.AnchorPoint = Vector2.new(0.5, 0.5)
	HeaderContent.BackgroundTransparency = 1
	HeaderContent.BorderSizePixel = 0
	HeaderContent.ZIndex = 12
	HeaderContent.Parent = HeaderFrame

	local HeaderContentLayout = Instance.new("UIListLayout")
	HeaderContentLayout.Parent = HeaderContent
	HeaderContentLayout.FillDirection = Enum.FillDirection.Horizontal
	HeaderContentLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	HeaderContentLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	HeaderContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
	HeaderContentLayout.Padding = UDim.new(0, 8)

	local HeaderIcon = Instance.new("ImageLabel")
	HeaderIcon.Name = "HeaderIcon"
	HeaderIcon.Size = UDim2.new(0, 18, 0, 18)
	HeaderIcon.BackgroundTransparency = 1
	HeaderIcon.Image = hotkeysIconAsset
	HeaderIcon.ImageColor3 = options.Accent or THEME.Accent
	HeaderIcon.ScaleType = Enum.ScaleType.Fit
	HeaderIcon.LayoutOrder = 1
	HeaderIcon.ZIndex = 12
	HeaderIcon.Parent = HeaderContent

	registerAccentRefresher(function()
		if HeaderIcon and HeaderIcon.Parent then
			HeaderIcon.ImageColor3 = options.Accent or THEME.Accent
		end
	end)

	local HeaderTitle = Instance.new("TextLabel")
	HeaderTitle.Name = "Title"
	HeaderTitle.AutomaticSize = Enum.AutomaticSize.X
	HeaderTitle.Size = UDim2.new(0, 0, 1, 0)
	HeaderTitle.BackgroundTransparency = 1
	HeaderTitle.FontFace = FONT_MUSEO_600
	HeaderTitle.Text = options.Title or "Hotkeys"
	HeaderTitle.TextColor3 = Color3.fromRGB(245, 245, 250)
	HeaderTitle.TextSize = 15.5
	HeaderTitle.TextXAlignment = Enum.TextXAlignment.Center
	HeaderTitle.TextYAlignment = Enum.TextYAlignment.Center
	HeaderTitle.LayoutOrder = 2
	HeaderTitle.ZIndex = 12
	HeaderTitle.Parent = HeaderContent

	local ListContainer = Instance.new("Frame")
	ListContainer.Name = "List"
	ListContainer.Size = UDim2.new(1, 0, 0, 0)
	ListContainer.Position = UDim2.new(0, 0, 0, 48)
	ListContainer.BackgroundTransparency = 1
	ListContainer.BorderSizePixel = 0
	ListContainer.AutomaticSize = Enum.AutomaticSize.Y
	ListContainer.ZIndex = 11
	ListContainer.Parent = MainContainer

	local ListLayout = Instance.new("UIListLayout")
	ListLayout.Parent = ListContainer
	ListLayout.FillDirection = Enum.FillDirection.Vertical
	ListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ListLayout.Padding = UDim.new(0, 6)

	local dragging = false
	local dragStart = nil
	local startPos = nil

	local function onDragBegan(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = MainContainer.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end
	HeaderFrame.InputBegan:Connect(onDragBegan)
	HeaderShadow.InputBegan:Connect(onDragBegan)

	local dragConn = UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			MainContainer.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)

	local hotkeyEntries = {}

	local function recalculateWidth()
		for _, item in pairs(hotkeyEntries) do
			if item and item.Label and item.Row and item.Row.Parent then
				local b = TextService:GetTextSize(item.Label.Text, 15.5, Enum.Font.RobotoMono, Vector2.new(10000, 34))
				local badgeW = b.X + 24
				if item.TextBadge then
					item.TextBadge.Size = UDim2.new(0, badgeW, 0, 34)
				end
				local totalRowW = 34 + 6 + badgeW
				item.Row.Size = UDim2.new(0, totalRowW, 0, 34)
			end
		end
	end

	local function createHotkeyRow(name, mode, keyName)
		local initialBounds = TextService:GetTextSize(name, 15.5, Enum.Font.RobotoMono, Vector2.new(10000, 34))
		local initialBadgeW = initialBounds.X + 24
		local totalRowW = 34 + 6 + initialBadgeW

		local row = Instance.new("Frame")
		row.Name = name .. "_HotkeyRow"
		row.Size = UDim2.new(0, totalRowW, 0, 34)
		row.BackgroundTransparency = 1
		row.BorderSizePixel = 0
		row.ZIndex = 11
		row.Parent = ListContainer

		local rowLayout = Instance.new("UIListLayout")
		rowLayout.Parent = row
		rowLayout.FillDirection = Enum.FillDirection.Horizontal
		rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
		rowLayout.Padding = UDim.new(0, 6)

		local iconBadge = Instance.new("Frame")
		iconBadge.Name = "IconBadge"
		iconBadge.Size = UDim2.new(0, 34, 0, 34)
		iconBadge.BackgroundColor3 = Color3.fromRGB(15, 17, 24)
		iconBadge.BackgroundTransparency = 0.65
		iconBadge.BorderSizePixel = 0
		iconBadge.LayoutOrder = 1
		iconBadge.ZIndex = 11
		iconBadge.Parent = row

		local iconCorner = Instance.new("UICorner")
		iconCorner.CornerRadius = UDim.new(0, 8)
		iconCorner.Parent = iconBadge

		local toggleIcon = Instance.new("ImageLabel")
		toggleIcon.Name = "ToggleIcon"
		toggleIcon.Size = UDim2.new(0, 22, 0, 22)
		toggleIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		toggleIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
		toggleIcon.BackgroundTransparency = 1
		toggleIcon.Image = toggleIconAsset
		toggleIcon.ImageColor3 = Color3.fromRGB(225, 230, 240)
		toggleIcon.ScaleType = Enum.ScaleType.Fit
		toggleIcon.ZIndex = 12
		toggleIcon.Parent = iconBadge

		local textBadge = Instance.new("Frame")
		textBadge.Name = "TextBadge"
		textBadge.Size = UDim2.new(0, initialBadgeW, 0, 34)
		textBadge.BackgroundColor3 = Color3.fromRGB(15, 17, 24)
		textBadge.BackgroundTransparency = 0.65
		textBadge.BorderSizePixel = 0
		textBadge.LayoutOrder = 2
		textBadge.ZIndex = 11
		textBadge.Parent = row

		local textCorner = Instance.new("UICorner")
		textCorner.CornerRadius = UDim.new(0, 8)
		textCorner.Parent = textBadge

		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.Size = UDim2.new(1, -20, 1, 0)
		label.Position = UDim2.new(0, 10, 0, 0)
		label.BackgroundTransparency = 1
		label.FontFace = FONT_MUSEO_500
		label.Text = name
		label.TextColor3 = Color3.fromRGB(225, 230, 240)
		label.TextSize = 15.5
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextYAlignment = Enum.TextYAlignment.Center
		label.ZIndex = 12
		label.Parent = textBadge

		iconBadge.BackgroundTransparency = 1
		textBadge.BackgroundTransparency = 1
		label.TextTransparency = 1
		toggleIcon.ImageTransparency = 1

		createTween(iconBadge, 0.2, { BackgroundTransparency = 0.65 })
		createTween(textBadge, 0.2, { BackgroundTransparency = 0.65 })
		createTween(label, 0.2, { TextTransparency = 0 })
		createTween(toggleIcon, 0.2, { ImageTransparency = 0 })

		return {
			Row = row,
			IconBadge = iconBadge,
			TextBadge = textBadge,
			Label = label,
			Icon = toggleIcon,
			Mode = mode,
			Key = keyName,
			Destroy = function(self)
				createTween(iconBadge, 0.15, { BackgroundTransparency = 1 })
				createTween(textBadge, 0.15, { BackgroundTransparency = 1 })
				createTween(label, 0.15, { TextTransparency = 1 })
				createTween(toggleIcon, 0.15, { ImageTransparency = 1 })
				task.delay(0.15, function()
					pcall(function() row:Destroy() end)
					recalculateWidth()
				end)
			end
		}
	end

	local HotkeysObj = {
		Gui = HotkeysGui,
		Container = MainContainer,
		Header = HeaderFrame,
		List = ListContainer,
		SetVisible = function(self, visible)
			HotkeysGui.Enabled = (visible == true)
		end,
		Toggle = function(self)
			HotkeysGui.Enabled = not HotkeysGui.Enabled
		end,
		AddHotkey = function(self, name, state, mode, keyName)
			name = tostring(name or "Hotkey")
			if state == false then
				if hotkeyEntries[name] then
					hotkeyEntries[name]:Destroy()
					hotkeyEntries[name] = nil
				end
			else
				if not hotkeyEntries[name] then
					hotkeyEntries[name] = createHotkeyRow(name, mode, keyName)
				else
					hotkeyEntries[name].Label.Text = name
				end
			end
			recalculateWidth()
		end,
		RemoveHotkey = function(self, name)
			name = tostring(name or "")
			if hotkeyEntries[name] then
				hotkeyEntries[name]:Destroy()
				hotkeyEntries[name] = nil
			end
			recalculateWidth()
		end,
		UpdateHotkey = function(self, name, state, mode, keyName)
			return self:AddHotkey(name, state, mode, keyName)
		end,
		Clear = function(self)
			for k, v in pairs(hotkeyEntries) do
				v:Destroy()
				hotkeyEntries[k] = nil
			end
			recalculateWidth()
		end,
		Destroy = function(self)
			if dragConn then dragConn:Disconnect() end
			pcall(function() HotkeysGui:Destroy() end)
		end
	}

	if options.Visible == false then
		HotkeysGui.Enabled = false
	end

	HotkeysObj.Add = function(self, name, mode, keyName)
		return self:AddHotkey(name, true, mode, keyName)
	end
	HotkeysObj.Remove = function(self, name)
		return self:RemoveHotkey(name)
	end
	HotkeysObj.Update = function(self, name, mode, keyName)
		return self:AddHotkey(name, true, mode, keyName)
	end

	addCleanup(function() HotkeysObj:Destroy() end)
	return HotkeysObj
end

function Neverlose:Hotkeys(options)
	options = options or {}
	if self.HotkeysInstance then
		pcall(function() self.HotkeysInstance:Destroy() end)
		self.HotkeysInstance = nil
	end

	if options.Enabled == false then return end
	self.HotkeysInstance = createHotkeys(options)
	activeHotkeysInstance = self.HotkeysInstance
	pcall(syncAllRegisteredHotkeysHUD)
	return self.HotkeysInstance
end

function Neverlose:SetSubMenuState(modalTitle, controlName, value)
	local k = tostring(modalTitle) .. "::" .. tostring(controlName)
	subMenuStateCache[k] = value
end

local activeColorPickerBackdrop = nil
local closeActiveScaleMenu = nil
local function openColorPicker(sourceButton, initialColor, onColorChanged)
	if closeActiveScaleMenu then
		closeActiveScaleMenu()
	end
	if activeColorPickerBackdrop then
		pcall(function() activeColorPickerBackdrop:Destroy() end)
		activeColorPickerBackdrop = nil
	end

	local h, s, v = initialColor:ToHSV()
	local alpha = 1
	local currentColor = initialColor

	local PICKER_W = 188
	local PAD = 10
	local CONTENT_W = PICKER_W - PAD * 2
	local SV_H = 132
	local SLIDER_H = 8
	local SLIDER_GAP = 8
	local DIVIDER_H = 1
	local DIVIDER_GAP = 8
	local BOTTOM_H = 22

	local totalH = PAD + SV_H + SLIDER_GAP + SLIDER_H + SLIDER_GAP + SLIDER_H + DIVIDER_GAP + DIVIDER_H + DIVIDER_GAP + BOTTOM_H + PAD

	local backdrop = Instance.new("TextButton")
	backdrop.Name = "ColorPickerBackdrop"
	backdrop.Parent = sourceButton:FindFirstAncestorOfClass("ScreenGui") or CoreGui
	backdrop.BackgroundTransparency = 1
	backdrop.Size = UDim2.new(1, 0, 1, 0)
	backdrop.Position = UDim2.new(0, 0, 0, 0)
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Active = true
	backdrop.Modal = true
	backdrop.ZIndex = 150

	local posX = 0
	local posY = 0

	local function calculateColorPickerPos()
		local curScale = 1
		local windowFrame = sourceButton:FindFirstAncestor("NeverloseWindow") or sourceButton:FindFirstAncestor("MainFrame")
		if windowFrame then
			local sc = windowFrame:FindFirstChildOfClass("UIScale")
			if sc and sc.Scale > 0 then curScale = sc.Scale end
		end

		local curBtnPos = sourceButton.AbsolutePosition
		local curBtnSize = sourceButton.AbsoluteSize
		local curVp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)

		local px = curBtnPos.X + curBtnSize.X + (8 * curScale)
		local py = curBtnPos.Y - (6 * curScale)
		local scaledW = PICKER_W * curScale
		local scaledH = totalH * curScale

		if px + scaledW + 10 > curVp.X then
			px = curBtnPos.X - scaledW - (8 * curScale)
		end
		if py + scaledH + 10 > curVp.Y then
			py = curVp.Y - scaledH - 10
		end
		if py < 10 then py = 10 end

		posX = px
		posY = py
		local cX = px + math.floor(scaledW / 2)
		local cY = py + math.floor(scaledH / 2)
		return cX, cY, curScale
	end

	local centerPosX, centerPosY, curScale = calculateColorPickerPos()

	local pickerShadow = Instance.new("ImageLabel")
	pickerShadow.Name = "Shadow"
	pickerShadow.Parent = backdrop
	pickerShadow.AnchorPoint = Vector2.new(0.5, 0.5)
	pickerShadow.Position = UDim2.new(0, centerPosX, 0, centerPosY)
	pickerShadow.Size = UDim2.new(0, PICKER_W + 18, 0, totalH + 18)
	pickerShadow.BackgroundTransparency = 1
	pickerShadow.Image = mainShadowAsset
	pickerShadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
	pickerShadow.ImageTransparency = 1
	pickerShadow.ScaleType = Enum.ScaleType.Slice
	pickerShadow.SliceCenter = Rect.new(45, 45, 135, 135)
	pickerShadow.SliceScale = 0.82
	pickerShadow.ZIndex = 150

	local shadowScale = Instance.new("UIScale")
	shadowScale.Scale = curScale
	shadowScale.Parent = pickerShadow

	local picker = Instance.new("CanvasGroup")
	picker.Name = "NeverloseColorPicker"
	picker.Parent = backdrop
	picker.AnchorPoint = Vector2.new(0.5, 0.5)
	picker.Size = UDim2.new(0, PICKER_W, 0, totalH)
	picker.Position = UDim2.new(0, centerPosX, 0, centerPosY)
	picker.BackgroundColor3 = THEME.ModalBg
	picker.BackgroundTransparency = 0
	picker.GroupTransparency = 1
	picker.BorderSizePixel = 0
	picker.ZIndex = 151
	picker.ClipsDescendants = true

	local pickerScale = Instance.new("UIScale")
	pickerScale.Scale = curScale
	pickerScale.Parent = picker

	local pickerCorner = Instance.new("UICorner")
	pickerCorner.CornerRadius = UDim.new(0, 16)
	pickerCorner.Parent = picker

	local pickerStroke = Instance.new("UIStroke")
	pickerStroke.Parent = picker
	pickerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	pickerStroke.Color = THEME.CardStroke
	pickerStroke.Transparency = 1
	pickerStroke.Thickness = 1.0

	local function updateColorPickerPosition()
		if not sourceButton or not sourceButton.Parent or not backdrop or not backdrop.Parent then return end
		local cX, cY, s = calculateColorPickerPos()
		if pickerScale then pickerScale.Scale = s end
		if shadowScale then shadowScale.Scale = s end
		local newPos = UDim2.new(0, cX, 0, cY)
		if picker.Position ~= newPos then
			picker.Position = newPos
			if pickerShadow and pickerShadow.Parent then
				pickerShadow.Position = newPos
			end
		end
	end

	local posConn = RunService.RenderStepped:Connect(updateColorPickerPosition)

	local cursorY = PAD

	local svBox = Instance.new("CanvasGroup")
	svBox.Name = "SVCanvas"
	svBox.Parent = picker
	svBox.Size = UDim2.new(0, CONTENT_W, 0, SV_H)
	svBox.Position = UDim2.new(0, PAD, 0, cursorY)
	svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
	svBox.BorderSizePixel = 0
	svBox.ClipsDescendants = true
	svBox.ZIndex = 152

	local svCorner = Instance.new("UICorner")
	svCorner.CornerRadius = UDim.new(0, 6)
	svCorner.Parent = svBox

	local svStroke = Instance.new("UIStroke")
	svStroke.Parent = svBox
	svStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	svStroke.Color = THEME.CardStroke
	svStroke.Transparency = THEME.CardStrokeTransparency
	svStroke.Thickness = 1

	local whiteLayer = Instance.new("Frame")
	whiteLayer.Parent = svBox
	whiteLayer.Size = UDim2.new(1, 0, 1, 0)
	whiteLayer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	whiteLayer.BorderSizePixel = 0
	whiteLayer.ZIndex = 153

	local whiteGrad = Instance.new("UIGradient")
	whiteGrad.Parent = whiteLayer
	whiteGrad.Rotation = 0
	whiteGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 0.0),
		NumberSequenceKeypoint.new(1.0, 1.0)
	})

	local blackLayer = Instance.new("Frame")
	blackLayer.Parent = svBox
	blackLayer.Size = UDim2.new(1, 0, 1, 0)
	blackLayer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	blackLayer.BorderSizePixel = 0
	blackLayer.ZIndex = 154

	local blackGrad = Instance.new("UIGradient")
	blackGrad.Parent = blackLayer
	blackGrad.Rotation = 90
	blackGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0.0, 1.0),
		NumberSequenceKeypoint.new(1.0, 0.0)
	})

	local knobPad = 5
	local svKnob = Instance.new("Frame")
	svKnob.Name = "SVKnob"
	svKnob.Parent = svBox
	svKnob.AnchorPoint = Vector2.new(0.5, 0.5)
	svKnob.Size = UDim2.new(0, 10, 0, 10)
	svKnob.Position = UDim2.new(0, math.clamp(s * CONTENT_W, knobPad, CONTENT_W - knobPad), 0, math.clamp((1 - v) * SV_H, knobPad, SV_H - knobPad))
	svKnob.BackgroundColor3 = currentColor
	svKnob.BorderSizePixel = 0
	svKnob.ZIndex = 156

	local svKnobCorner = Instance.new("UICorner")
	svKnobCorner.CornerRadius = UDim.new(1, 0)
	svKnobCorner.Parent = svKnob

	local svKnobStroke = Instance.new("UIStroke")
	svKnobStroke.Parent = svKnob
	svKnobStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	svKnobStroke.Color = Color3.fromRGB(255, 255, 255)
	svKnobStroke.Thickness = 1

	cursorY = cursorY + SV_H + SLIDER_GAP

	local hueSlider = Instance.new("Frame")
	hueSlider.Name = "HueSlider"
	hueSlider.Parent = picker
	hueSlider.Size = UDim2.new(0, CONTENT_W, 0, SLIDER_H)
	hueSlider.Position = UDim2.new(0, PAD, 0, cursorY)
	hueSlider.BorderSizePixel = 0
	hueSlider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	hueSlider.ZIndex = 152

	local hueCorner = Instance.new("UICorner")
	hueCorner.CornerRadius = UDim.new(1, 0)
	hueCorner.Parent = hueSlider

	local hueGrad = Instance.new("UIGradient")
	hueGrad.Parent = hueSlider
	hueGrad.Rotation = 0
	hueGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
		ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
		ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
		ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
		ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0))
	})

	local hueKnob = Instance.new("Frame")
	hueKnob.Name = "HueKnob"
	hueKnob.Parent = hueSlider
	hueKnob.AnchorPoint = Vector2.new(0.5, 0.5)
	hueKnob.Size = UDim2.new(0, 6, 0, SLIDER_H + 4)
	hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
	hueKnob.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
	hueKnob.BorderSizePixel = 0
	hueKnob.ZIndex = 155

	local hueKnobCorner = Instance.new("UICorner")
	hueKnobCorner.CornerRadius = UDim.new(1, 0)
	hueKnobCorner.Parent = hueKnob

	local hueKnobStroke = Instance.new("UIStroke")
	hueKnobStroke.Parent = hueKnob
	hueKnobStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	hueKnobStroke.Color = Color3.fromRGB(255, 255, 255)
	hueKnobStroke.Thickness = 1

	cursorY = cursorY + SLIDER_H + SLIDER_GAP

	local alphaSlider = Instance.new("Frame")
	alphaSlider.Name = "AlphaSlider"
	alphaSlider.Parent = picker
	alphaSlider.Size = UDim2.new(0, CONTENT_W, 0, SLIDER_H)
	alphaSlider.Position = UDim2.new(0, PAD, 0, cursorY)
	alphaSlider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	alphaSlider.BorderSizePixel = 0
	alphaSlider.ZIndex = 152

	local alphaCorner = Instance.new("UICorner")
	alphaCorner.CornerRadius = UDim.new(1, 0)
	alphaCorner.Parent = alphaSlider

	local alphaGrad = Instance.new("UIGradient")
	alphaGrad.Parent = alphaSlider
	alphaGrad.Rotation = 0
	alphaGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.0, Color3.fromRGB(180, 185, 195)),
		ColorSequenceKeypoint.new(1.0, currentColor)
	})

	local alphaKnob = Instance.new("Frame")
	alphaKnob.Name = "AlphaKnob"
	alphaKnob.Parent = alphaSlider
	alphaKnob.AnchorPoint = Vector2.new(0.5, 0.5)
	alphaKnob.Size = UDim2.new(0, 6, 0, SLIDER_H + 4)
	alphaKnob.Position = UDim2.new(alpha, 0, 0.5, 0)
	alphaKnob.BackgroundColor3 = currentColor
	alphaKnob.BorderSizePixel = 0
	alphaKnob.ZIndex = 155

	local alphaKnobCorner = Instance.new("UICorner")
	alphaKnobCorner.CornerRadius = UDim.new(1, 0)
	alphaKnobCorner.Parent = alphaKnob

	local alphaKnobStroke = Instance.new("UIStroke")
	alphaKnobStroke.Parent = alphaKnob
	alphaKnobStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	alphaKnobStroke.Color = Color3.fromRGB(255, 255, 255)
	alphaKnobStroke.Thickness = 1

	cursorY = cursorY + SLIDER_H + DIVIDER_GAP

	local bottomDivider = Instance.new("Frame")
	bottomDivider.Name = "BottomDivider"
	bottomDivider.Parent = picker
	bottomDivider.Size = UDim2.new(0, CONTENT_W, 0, DIVIDER_H)
	bottomDivider.Position = UDim2.new(0, PAD, 0, cursorY)
	bottomDivider.BackgroundColor3 = THEME.Line
	bottomDivider.BackgroundTransparency = 0.88
	bottomDivider.BorderSizePixel = 0
	bottomDivider.ZIndex = 152

	cursorY = cursorY + DIVIDER_H + DIVIDER_GAP

	local bottomBar = Instance.new("Frame")
	bottomBar.Name = "BottomBar"
	bottomBar.Parent = picker
	bottomBar.Size = UDim2.new(0, CONTENT_W, 0, BOTTOM_H)
	bottomBar.Position = UDim2.new(0, PAD, 0, cursorY)
	bottomBar.BackgroundTransparency = 1
	bottomBar.ZIndex = 152

	local modePill = Instance.new("TextButton")
	modePill.Name = "ModePill"
	modePill.Parent = bottomBar
	modePill.Position = UDim2.new(0, 0, 0, 0)
	modePill.Size = UDim2.new(0, 36, 1, 0)
	modePill.BackgroundTransparency = 1
	modePill.BorderSizePixel = 0
	modePill.Text = ""
	modePill.AutoButtonColor = false
	modePill.ZIndex = 153

	local modeChevron = Instance.new("ImageLabel")
	modeChevron.Name = "Chevron"
	modeChevron.Parent = modePill
	modeChevron.BackgroundTransparency = 1
	modeChevron.AnchorPoint = Vector2.new(0, 0.5)
	modeChevron.Position = UDim2.new(0, 0, 0.5, 0)
	modeChevron.Size = UDim2.new(0, 8, 0, 8)
	modeChevron.Image = "rbxassetid://134243273101015"
	modeChevron.ImageColor3 = Color3.fromRGB(155, 165, 180)
	modeChevron.ScaleType = Enum.ScaleType.Fit
	modeChevron.ZIndex = 154

	local hexModeLabel = Instance.new("TextLabel")
	hexModeLabel.Name = "HexMode"
	hexModeLabel.Parent = modePill
	hexModeLabel.BackgroundTransparency = 1
	hexModeLabel.Position = UDim2.new(0, 11, 0, 0)
	hexModeLabel.Size = UDim2.new(1, -11, 1, 0)
	hexModeLabel.FontFace = FONT_MUSEO_700
	hexModeLabel.Text = "HEX"
	hexModeLabel.TextColor3 = Color3.fromRGB(155, 165, 180)
	hexModeLabel.TextSize = 11
	hexModeLabel.TextXAlignment = Enum.TextXAlignment.Left
	hexModeLabel.ZIndex = 154

	modePill.MouseEnter:Connect(function()
		createTween(modeChevron, 0.12, { ImageColor3 = Color3.fromRGB(240, 245, 255) })
		createTween(hexModeLabel, 0.12, { TextColor3 = Color3.fromRGB(240, 245, 255) })
	end)
	modePill.MouseLeave:Connect(function()
		createTween(modeChevron, 0.12, { ImageColor3 = Color3.fromRGB(155, 165, 180) })
		createTween(hexModeLabel, 0.12, { TextColor3 = Color3.fromRGB(155, 165, 180) })
	end)

	local hexPill = Instance.new("Frame")
	hexPill.Name = "HexPill"
	hexPill.Parent = bottomBar
	hexPill.Position = UDim2.new(0, 39, 0, 0)
	hexPill.Size = UDim2.new(0, 68, 1, 0)
	hexPill.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
	hexPill.BackgroundTransparency = 0.25
	hexPill.BorderSizePixel = 0
	hexPill.ZIndex = 153

	local hexPillCorner = Instance.new("UICorner")
	hexPillCorner.CornerRadius = UDim.new(0, 5)
	hexPillCorner.Parent = hexPill

	local miniPreview = Instance.new("Frame")
	miniPreview.Name = "MiniPreview"
	miniPreview.Parent = hexPill
	miniPreview.AnchorPoint = Vector2.new(0, 0.5)
	miniPreview.Position = UDim2.new(0, 5, 0.5, 0)
	miniPreview.Size = UDim2.new(0, 9, 0, 9)
	miniPreview.BackgroundColor3 = currentColor
	miniPreview.BorderSizePixel = 0
	miniPreview.ZIndex = 155

	local miniCorner = Instance.new("UICorner")
	miniCorner.CornerRadius = UDim.new(0, 2)
	miniCorner.Parent = miniPreview

	local function toHex(col, a)
		local r = math.round(col.R * 255)
		local g = math.round(col.G * 255)
		local b = math.round(col.B * 255)
		local alp = math.round((a or 1) * 255)
		return string.format("#%02X%02X%02X%02X", r, g, b, alp)
	end

	local hexText = Instance.new("TextLabel")
	hexText.Name = "HexText"
	hexText.Parent = hexPill
	hexText.BackgroundTransparency = 1
	hexText.Position = UDim2.new(0, 16, 0, 0)
	hexText.Size = UDim2.new(1, -18, 1, 0)
	hexText.FontFace = FONT_MUSEO_600
	hexText.Text = toHex(currentColor, alpha)
	hexText.TextColor3 = Color3.fromRGB(225, 230, 240)
	hexText.TextSize = 9.5
	hexText.TextXAlignment = Enum.TextXAlignment.Left
	hexText.ZIndex = 155

	local alphaPill = Instance.new("Frame")
	alphaPill.Name = "AlphaPill"
	alphaPill.Parent = bottomBar
	alphaPill.Position = UDim2.new(0, 111, 0, 0)
	alphaPill.Size = UDim2.new(0, 36, 1, 0)
	alphaPill.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
	alphaPill.BackgroundTransparency = 0.25
	alphaPill.BorderSizePixel = 0
	alphaPill.ZIndex = 153

	local alphaPillCorner = Instance.new("UICorner")
	alphaPillCorner.CornerRadius = UDim.new(0, 5)
	alphaPillCorner.Parent = alphaPill

	local percentText = Instance.new("TextLabel")
	percentText.Name = "PercentText"
	percentText.Parent = alphaPill
	percentText.BackgroundTransparency = 1
	percentText.Size = UDim2.new(1, 0, 1, 0)
	percentText.FontFace = FONT_MUSEO_600
	percentText.Text = string.format("%d%%", math.round(alpha * 100))
	percentText.TextColor3 = Color3.fromRGB(210, 218, 230)
	percentText.TextSize = 10
	percentText.TextXAlignment = Enum.TextXAlignment.Center
	percentText.ZIndex = 155

	local paletteBtn = Instance.new("TextButton")
	paletteBtn.Name = "PaletteBtn"
	paletteBtn.Parent = bottomBar
	paletteBtn.Position = UDim2.new(0, 151, 0, 0)
	paletteBtn.Size = UDim2.new(0, 17, 1, 0)
	paletteBtn.BackgroundTransparency = 1
	paletteBtn.BorderSizePixel = 0
	paletteBtn.Text = ""
	paletteBtn.AutoButtonColor = false
	paletteBtn.ZIndex = 153

	local paletteIcon = Instance.new("ImageLabel")
	paletteIcon.Name = "PaletteIcon"
	paletteIcon.Parent = paletteBtn
	paletteIcon.BackgroundTransparency = 1
	paletteIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	paletteIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
	paletteIcon.Size = UDim2.new(0, 14, 0, 14)
	paletteIcon.Image = colorPickerSortAsset
	paletteIcon.ImageColor3 = Color3.fromRGB(155, 165, 180)
	paletteIcon.ScaleType = Enum.ScaleType.Fit
	paletteIcon.ZIndex = 154

	paletteBtn.MouseEnter:Connect(function()
		createTween(paletteIcon, 0.12, { ImageColor3 = Color3.fromRGB(240, 245, 255) })
	end)
	paletteBtn.MouseLeave:Connect(function()
		createTween(paletteIcon, 0.12, { ImageColor3 = Color3.fromRGB(155, 165, 180) })
	end)

	local function updateColor(newH, newS, newV, newAlpha)
		h = math.clamp(newH or h, 0, 1)
		s = math.clamp(newS or s, 0, 1)
		v = math.clamp(newV or v, 0, 1)
		alpha = math.clamp(newAlpha or alpha, 0, 1)

		currentColor = Color3.fromHSV(h, s, v)
		local pureHue = Color3.fromHSV(h, 1, 1)

		svBox.BackgroundColor3 = pureHue
		svKnob.Position = UDim2.new(0, math.clamp(s * CONTENT_W, knobPad, CONTENT_W - knobPad), 0, math.clamp((1 - v) * SV_H, knobPad, SV_H - knobPad))
		svKnob.BackgroundColor3 = currentColor

		hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
		hueKnob.BackgroundColor3 = pureHue

		alphaKnob.Position = UDim2.new(alpha, 0, 0.5, 0)
		alphaKnob.BackgroundColor3 = currentColor
		alphaGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.0, Color3.fromRGB(180, 185, 195)),
			ColorSequenceKeypoint.new(1.0, currentColor)
		})

		miniPreview.BackgroundColor3 = currentColor
		hexText.Text = toHex(currentColor, alpha)
		percentText.Text = string.format("%d%%", math.round(alpha * 100))

		if onColorChanged then
			onColorChanged(currentColor, alpha)
		end
	end

	local isDraggingSV = false
	local isDraggingHue = false
	local isDraggingAlpha = false

	local function processSV(input)
		local absPos = svBox.AbsolutePosition
		local absSize = svBox.AbsoluteSize
		local relX = math.clamp((input.Position.X - absPos.X) / absSize.X, 0, 1)
		local relY = math.clamp((input.Position.Y - absPos.Y) / absSize.Y, 0, 1)
		updateColor(h, relX, 1 - relY, alpha)
	end

	local function processHue(input)
		local absPos = hueSlider.AbsolutePosition
		local absSize = hueSlider.AbsoluteSize
		local relX = math.clamp((input.Position.X - absPos.X) / absSize.X, 0, 1)
		updateColor(relX, s, v, alpha)
	end

	local function processAlpha(input)
		local absPos = alphaSlider.AbsolutePosition
		local absSize = alphaSlider.AbsoluteSize
		local relX = math.clamp((input.Position.X - absPos.X) / absSize.X, 0, 1)
		updateColor(h, s, v, relX)
	end

	svBox.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			isDraggingSV = true
			processSV(input)
		end
	end)

	hueSlider.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			isDraggingHue = true
			processHue(input)
		end
	end)

	alphaSlider.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			isDraggingAlpha = true
			processAlpha(input)
		end
	end)

	local inputConn = UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			if isDraggingSV then
				processSV(input)
			elseif isDraggingHue then
				processHue(input)
			elseif isDraggingAlpha then
				processAlpha(input)
			end
		end
	end)

	local endConn = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			isDraggingSV = false
			isDraggingHue = false
			isDraggingAlpha = false
		end
	end)

	local function isInsidePicker(x, y)
		return x >= posX and x <= posX + (PICKER_W * curScale) and y >= posY and y <= posY + (totalH * curScale)
	end

	local function closePicker()
		if isDraggingSV or isDraggingHue or isDraggingAlpha then return end
		if posConn then posConn:Disconnect() posConn = nil end
		if inputConn then inputConn:Disconnect() end
		if endConn then endConn:Disconnect() end
		if backdrop and backdrop.Parent then
			createTween(pickerShadow, 0.18, { ImageTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			createTween(pickerStroke, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			local t = createTween(picker, 0.18, { GroupTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			if t then
				t.Completed:Connect(function()
					pcall(function() backdrop:Destroy() end)
					if activeColorPickerBackdrop == backdrop then activeColorPickerBackdrop = nil end
				end)
			else
				pcall(function() backdrop:Destroy() end)
				if activeColorPickerBackdrop == backdrop then activeColorPickerBackdrop = nil end
			end
		end
	end

	backdrop.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			local mPos = input.Position
			if not isInsidePicker(mPos.X, mPos.Y) then
				closePicker()
			end
		end
	end)

	activeColorPickerBackdrop = backdrop

	updateColor(h, s, v, alpha)

	createTween(picker, 0.24, { GroupTransparency = 0 }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	createTween(pickerShadow, 0.24, { ImageTransparency = 0.20 }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	createTween(pickerStroke, 0.24, { Transparency = THEME.CardStrokeTransparency }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
end

local activeSubMenuBackdrop = nil
local activeSubMenuSource = nil
local activeSubMenuCloseFn = nil
local openHotkeyContextMenu

local function getTriggeringRow(sourceObj)
	if not sourceObj then return nil end
	local cur = sourceObj
	while cur and cur.Parent do
		if cur:IsA("GuiObject") and (cur.Name:match("Row$") or cur:FindFirstChild("HoverContainer")) then
			return cur
		end
		if cur.Name == "CardFrame" or cur.Name == "NeverloseWindow" then
			break
		end
		cur = cur.Parent
	end
	if sourceObj.Name == "DotsButton" then
		if sourceObj.Parent and sourceObj.Parent.Name == "ControlsHolder" and sourceObj.Parent.Parent then
			return sourceObj.Parent.Parent
		elseif sourceObj.Parent then
			return sourceObj.Parent
		end
	end
	return sourceObj:IsA("GuiObject") and sourceObj or nil
end

local function getParentCard(sourceObj)
	if not sourceObj then return nil end
	local cur = sourceObj
	while cur and cur.Parent do
		if cur.Name == "CardFrame" or (cur:IsA("GuiObject") and cur:GetAttribute("IsCard") == true) then
			return cur
		end
		if cur.Name == "NeverloseWindow" then
			break
		end
		cur = cur.Parent
	end
	return nil
end

local function openSubMenuModal(sourceButton, titleText, setupItemsFn, extraOpts)
	if activeSubMenuBackdrop and activeSubMenuSource == sourceButton then
		if activeSubMenuCloseFn then
			activeSubMenuCloseFn()
		else
			pcall(function() activeSubMenuBackdrop:Destroy() end)
			activeSubMenuBackdrop = nil
			activeSubMenuSource = nil
		end
		return
	end

	if activeSubMenuCloseFn then
		activeSubMenuCloseFn()
	elseif activeSubMenuBackdrop then
		pcall(function() activeSubMenuBackdrop:Destroy() end)
		activeSubMenuBackdrop = nil
		activeSubMenuSource = nil
	end

	activeSubMenuSource = sourceButton

	local triggeringRow = getTriggeringRow(sourceButton)
	local rowHoverFill = nil
	if triggeringRow then
		triggeringRow:SetAttribute("SubMenuOpen", true)
		local hc = triggeringRow:FindFirstChild("HoverContainer")
		rowHoverFill = hc and hc:FindFirstChild("HoverFill")
		if rowHoverFill then
			rowHoverFill.BackgroundColor3 = THEME.RowHover
			createTween(rowHoverFill, 0.18, { BackgroundTransparency = THEME.RowHoverTransparency }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		end
	end

	if sourceButton then
		sourceButton:SetAttribute("SubMenuOpen", true)
		if sourceButton.Name == "DotsButton" then
			createTween(sourceButton, 0.18, { TextColor3 = THEME.TextPrimary, BackgroundTransparency = 0 })
		end
	end

	local btnPos = sourceButton.AbsolutePosition
	local btnSize = sourceButton.AbsoluteSize
	local viewportSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)

	local HEADER_H = 34
	local ROW_H = 28
	local INNER_PAD = 3
	local GROUP_SPACING = 8

	local maxSubItemWidth = 0
	for _, grp in ipairs(rawGroups or {}) do
		for _, itm in ipairs(grp or {}) do
			if itm.Type == "Toggle" or itm.Type == "Slider" then
				local opt = itm.Opt or {}
				local name = opt.Name or ""
				local ok, sz = pcall(function()
					return TextService:GetTextSize(tostring(name), 13, Enum.Font.GothamMedium, Vector2.new(1000, 30))
				end)
				local tW = (ok and sz and sz.X) or (#tostring(name) * 7.5)
				if opt.Icon and opt.Icon ~= "" then tW = tW + 18 end
				if itm.Type == "Slider" then
					tW = tW + 104
				else
					tW = tW + 48
				end
				if tW > maxSubItemWidth then maxSubItemWidth = tW end
			end
		end
	end

	local okT, szT = pcall(function()
		return TextService:GetTextSize(tostring(titleText or "Options"), 13.5, Enum.Font.GothamBold, Vector2.new(1000, 30))
	end)
	local titleW = (okT and szT and szT.X) or (#tostring(titleText or "Options") * 8.0)

	local calculatedSubW = math.max(220, math.max(titleW + 40, maxSubItemWidth + (INNER_PAD * 2) + 32))
	local POPUP_W = math.ceil(math.min(calculatedSubW, 360))
	if POPUP_W % 2 ~= 0 then POPUP_W = POPUP_W + 1 end

	local rawGroups = {}
	local currentGroup = {}
	table.insert(rawGroups, currentGroup)

	local function addRawItem(itemType, opt)
		table.insert(currentGroup, { Type = itemType, Opt = opt })
	end

	local headerMasterToggleOpt = nil
	if extraOpts and (extraOpts.MasterToggle ~= nil or extraOpts.SubMenuMasterToggle ~= nil) then
		local mt = extraOpts.MasterToggle or extraOpts.SubMenuMasterToggle
		if typeof(mt) == "table" then
			headerMasterToggleOpt = mt
		elseif mt == true then
			headerMasterToggleOpt = {
				Name = titleText or "Master",
				Default = (extraOpts.Default ~= nil) and extraOpts.Default or true,
				Callback = extraOpts.Callback
			}
		end
	end

	local subCounter = {
		SetMasterToggle = function(self, opt)
			headerMasterToggleOpt = opt or {}
			return self
		end,
		AddMasterToggle = function(self, opt)
			headerMasterToggleOpt = opt or {}
			return self
		end,
		CreateGroup = function(self)
			if #currentGroup > 0 then
				currentGroup = {}
				table.insert(rawGroups, currentGroup)
			end
			local grp = {
				AddToggle = function(self, opt) addRawItem("Toggle", opt); return self end,
				AddSlider = function(self, opt) addRawItem("Slider", opt); return self end,
				AddDivider = function(self) addRawItem("Divider", {}); return self end,
			}
			return grp
		end,
		AddGroup = function(self)
			return self:CreateGroup()
		end,
		AddToggle = function(self, opt) addRawItem("Toggle", opt); return self end,
		AddSlider = function(self, opt) addRawItem("Slider", opt); return self end,
		AddDivider = function(self)
			if #currentGroup > 0 then
				currentGroup = {}
				table.insert(rawGroups, currentGroup)
			end
			return self
		end,
	}

	if setupItemsFn then setupItemsFn(subCounter) end

	local validGroups = {}
	for _, grp in ipairs(rawGroups) do
		if #grp > 0 then
			table.insert(validGroups, grp)
		end
	end
	if #validGroups == 0 then
		table.insert(validGroups, {})
	end

	local totalPlatesH = 0
	for gIdx, grp in ipairs(validGroups) do
		local grpH = (INNER_PAD * 2)
		local count = #grp
		for idx, itm in ipairs(grp) do
			if itm.Type == "Divider" then
				grpH = grpH + 5
			else
				grpH = grpH + ROW_H
			end
		end
		if count > 1 then
			grpH = grpH + ((count - 1) * 2)
		end
		totalPlatesH = totalPlatesH + math.max(grpH, 20)
	end
	totalPlatesH = totalPlatesH + ((#validGroups - 1) * GROUP_SPACING)
	local totalH = (HEADER_H + 2) + totalPlatesH + 8
	if totalH % 2 ~= 0 then totalH = totalH + 1 end

	local function calculateSubMenuScreenCenter()
		local curScale = 1
		local windowFrame = sourceButton:FindFirstAncestor("NeverloseWindow") or sourceButton:FindFirstAncestor("MainFrame")
		if windowFrame then
			local s = windowFrame:FindFirstChildOfClass("UIScale")
			if s and s.Scale > 0 then curScale = s.Scale end
		end

		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
		local curBtnPos = sourceButton.AbsolutePosition
		local curBtnSize = sourceButton.AbsoluteSize

		local btnCenterX = curBtnPos.X + (curBtnSize.X / 2)
		local btnCenterY = curBtnPos.Y + (curBtnSize.Y / 2)

		local modalW = POPUP_W * curScale
		local modalH = totalH * curScale

		local halfW = modalW / 2
		local halfH = modalH / 2

		local minCenterX = 10 + halfW
		local maxCenterX = vp.X - 10 - halfW
		local minCenterY = 10 + halfH
		local maxCenterY = vp.Y - 10 - halfH

		local curCenterX = btnCenterX
		local curCenterY = btnCenterY

		if maxCenterX >= minCenterX then
			curCenterX = math.clamp(curCenterX, minCenterX, maxCenterX)
		else
			curCenterX = vp.X / 2
		end

		if maxCenterY >= minCenterY then
			curCenterY = math.clamp(curCenterY, minCenterY, maxCenterY)
		else
			curCenterY = vp.Y / 2
		end

		return math.floor(curCenterX), math.floor(curCenterY), curScale
	end

	local centerX, centerY, curScale = calculateSubMenuScreenCenter()

	local modalRegisteredToggles = {}

	local backdrop = Instance.new("TextButton")
	backdrop.Name = "SubMenuBackdrop"
	backdrop.Parent = sourceButton:FindFirstAncestorOfClass("ScreenGui") or CoreGui
	backdrop.BackgroundTransparency = 1
	backdrop.Size = UDim2.new(1, 0, 1, 0)
	backdrop.Position = UDim2.new(0, 0, 0, 0)
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Active = true
	backdrop.Modal = true
	backdrop.ZIndex = 200

	local shadow = Instance.new("ImageLabel")
	shadow.Name = "Shadow"
	shadow.Parent = backdrop
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.Position = UDim2.new(0, centerX, 0, centerY)
	shadow.Size = UDim2.new(0, POPUP_W + 18, 0, totalH + 18)
	shadow.BackgroundTransparency = 1
	shadow.Image = mainShadowAsset
	shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
	shadow.ImageTransparency = 1
	shadow.ScaleType = Enum.ScaleType.Slice
	shadow.SliceCenter = Rect.new(45, 45, 135, 135)
	shadow.SliceScale = 0.82
	shadow.ZIndex = 201

	local shadowScale = Instance.new("UIScale")
	shadowScale.Scale = curScale
	shadowScale.Parent = shadow

	local popup = Instance.new("CanvasGroup")
	popup.Name = "NeverloseSubMenuPopup"
	popup.Parent = backdrop
	popup.AnchorPoint = Vector2.new(0.5, 0.5)
	popup.Size = UDim2.new(0, POPUP_W, 0, totalH)
	popup.Position = UDim2.new(0, centerX, 0, centerY)
	popup.BackgroundColor3 = THEME.ModalBg
	popup.BackgroundTransparency = 0
	popup.GroupTransparency = 1
	popup.BorderSizePixel = 0
	popup.ZIndex = 202
	popup.ClipsDescendants = true
	popup.Active = true

	local popupScale = Instance.new("UIScale")
	popupScale.Scale = curScale
	popupScale.Parent = popup

	local popupCorner = Instance.new("UICorner")
	popupCorner.CornerRadius = UDim.new(0, 16)
	popupCorner.Parent = popup

	local popupStroke = Instance.new("UIStroke")
	popupStroke.Parent = popup
	popupStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	popupStroke.Color = THEME.CardStroke
	popupStroke.Transparency = 1
	popupStroke.Thickness = 1.0

	local function updatePopupPosition()
		if not sourceButton or not sourceButton.Parent or not popup or not popup.Parent or not backdrop or not backdrop.Parent then return end
		local cX, cY, s = calculateSubMenuScreenCenter()
		if popupScale then popupScale.Scale = s end
		if shadowScale then shadowScale.Scale = s end
		local newPos = UDim2.new(0, cX, 0, cY)
		if popup.Position ~= newPos then
			popup.Position = newPos
			if shadow and shadow.Parent then
				shadow.Position = newPos
			end
		end
	end

	local posConn = RunService.RenderStepped:Connect(updatePopupPosition)

	local masterState = true
	local masterCacheKey = tostring(titleText or "SubMenu") .. "::__MasterToggle"
	if headerMasterToggleOpt ~= nil then
		local cachedM = subMenuStateCache[masterCacheKey]
		if cachedM ~= nil then
			masterState = cachedM
		elseif headerMasterToggleOpt.CurrentValue ~= nil then
			masterState = headerMasterToggleOpt.CurrentValue
		elseif headerMasterToggleOpt.Default ~= nil then
			masterState = headerMasterToggleOpt.Default
		else
			masterState = true
		end
		subMenuStateCache[masterCacheKey] = masterState
		headerMasterToggleOpt.CurrentValue = masterState
	end

	local itemDependencyUpdaters = {}
	local function refreshAllDependencies(animate)
		for _, fn in ipairs(itemDependencyUpdaters) do
			pcall(function() fn(animate) end)
		end
	end

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "HeaderTitle"
	titleLabel.Parent = popup
	titleLabel.BackgroundTransparency = 1
	titleLabel.Position = UDim2.new(0, 14, 0, 8)
	titleLabel.Size = UDim2.new(1, -28, 0, 18)
	titleLabel.FontFace = FONT_MUSEO_600
	titleLabel.Text = titleText or "Options"
	titleLabel.TextColor3 = THEME.TextPrimary
	titleLabel.TextSize = 13.5
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.TextYAlignment = Enum.TextYAlignment.Center
	titleLabel.ZIndex = 203

	local mainStack = Instance.new("Frame")
	mainStack.Name = "MainStack"
	mainStack.Parent = popup
	mainStack.BackgroundTransparency = 1
	mainStack.Position = UDim2.new(0, 8, 0, HEADER_H + 2)
	mainStack.Size = UDim2.new(1, -16, 1, -(HEADER_H + 10))
	mainStack.ZIndex = 203

	local stackList = Instance.new("UIListLayout")
	stackList.Parent = mainStack
	stackList.FillDirection = Enum.FillDirection.Vertical
	stackList.SortOrder = Enum.SortOrder.LayoutOrder
	stackList.Padding = UDim.new(0, GROUP_SPACING)

	local allInnerStrokes = {}

	local function createGroupPlate(parentGroup, items)
		local plate = Instance.new("Frame")
		plate.Name = "GroupPlate"
		plate.Parent = parentGroup
		plate.BackgroundColor3 = THEME.ModalPlateBg
		plate.BackgroundTransparency = THEME.ModalPlateTransparency
		plate.BorderSizePixel = 0
		plate.Size = UDim2.new(1, 0, 0, 0)
		plate.AutomaticSize = Enum.AutomaticSize.Y
		plate.ZIndex = 204
		plate.Active = true

		local plateCorner = Instance.new("UICorner")
		plateCorner.CornerRadius = UDim.new(0, 12)
		plateCorner.Parent = plate

		local plateStroke = Instance.new("UIStroke")
		plateStroke.Parent = plate
		plateStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		plateStroke.Color = THEME.CardStroke
		plateStroke.Transparency = 1
		plateStroke.Thickness = 1.0
		table.insert(allInnerStrokes, plateStroke)

		local plateList = Instance.new("UIListLayout")
		plateList.Parent = plate
		plateList.FillDirection = Enum.FillDirection.Vertical
		plateList.SortOrder = Enum.SortOrder.LayoutOrder
		plateList.Padding = UDim.new(0, 2)

		local platePad = Instance.new("UIPadding")
		platePad.Parent = plate
		platePad.PaddingLeft = UDim.new(0, INNER_PAD)
		platePad.PaddingRight = UDim.new(0, INNER_PAD)
		platePad.PaddingTop = UDim.new(0, INNER_PAD)
		platePad.PaddingBottom = UDim.new(0, INNER_PAD)

		local groupMasterToggleOpt = nil
		local groupMasterKey = nil
		local groupHasSliders = false
		for _, itm in ipairs(items) do
			if itm.Type == "Slider" then
				groupHasSliders = true
				break
			end
		end
		for idx, itm in ipairs(items) do
			if itm.Type == "Toggle" then
				if itm.Opt and (itm.Opt.Master == true or itm.Opt.IsMaster == true or (idx == 1 and groupHasSliders and itm.Opt.Standalone ~= true)) then
					groupMasterToggleOpt = itm.Opt
					local mName = itm.Opt.Name or "Toggle"
					groupMasterKey = tostring(titleText or "SubMenu") .. "::" .. tostring(mName)
					break
				end
			end
		end

		for _, itm in ipairs(items) do
			if itm.Type == "Toggle" then
				local opt = itm.Opt or {}
				local name = opt.Name or "Toggle"
				local cacheKey = tostring(titleText or "SubMenu") .. "::" .. tostring(name)
				local state = subMenuStateCache[cacheKey]
				if state == nil then
					state = (opt.CurrentValue ~= nil) and (opt.CurrentValue == true) or (opt.Default == true)
				end
				subMenuStateCache[cacheKey] = state
				opt.CurrentValue = state
				subMenuControlRegistry[cacheKey] = opt
				local callback = opt.Callback

				local row = Instance.new("TextButton")
				row.Name = name .. "Row"
				row.Parent = plate
				row.Size = UDim2.new(1, 0, 0, ROW_H)
				row.BackgroundColor3 = THEME.RowHover
				row.BackgroundTransparency = 1
				row.BorderSizePixel = 0
				row.Text = ""
				row.AutoButtonColor = false
				row.ZIndex = 205

				local rCorner = Instance.new("UICorner")
				rCorner.CornerRadius = UDim.new(0, 8)
				rCorner.Parent = row

				local subHasIcon = opt.Icon ~= nil and opt.Icon ~= ""
				if subHasIcon then
					local subIcon = Instance.new("ImageLabel")
					subIcon.Name = "SubIcon"
					subIcon.Parent = row
					subIcon.AnchorPoint = Vector2.new(0, 0.5)
					subIcon.Position = UDim2.new(0, 8, 0.5, 0)
					subIcon.Size = UDim2.new(0, 14, 0, 14)
					subIcon.BackgroundTransparency = 1
					subIcon.Image = formatAssetId(opt.Icon)
					subIcon.ImageColor3 = state and THEME.TextPrimary or THEME.TextSecondary
					subIcon.ScaleType = Enum.ScaleType.Fit
					subIcon.ZIndex = 206
				end

				local lbl = Instance.new("TextLabel")
				lbl.Name = "Label"
				lbl.Parent = row
				lbl.BackgroundTransparency = 1
				lbl.Size = UDim2.new(1, subHasIcon and -58 or -40, 1, 0)
				lbl.Position = UDim2.new(0, subHasIcon and 26 or 8, 0, 0)
				lbl.FontFace = FONT_MUSEO_500
				lbl.Text = name
				lbl.TextColor3 = state and THEME.TextPrimary or THEME.TextSecondary
				lbl.TextSize = 13
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.ZIndex = 206

				local subControlsHolder = Instance.new("Frame")
				subControlsHolder.Name = "ControlsHolder"
				subControlsHolder.Parent = row
				subControlsHolder.AnchorPoint = Vector2.new(1, 0.5)
				subControlsHolder.Position = UDim2.new(1, -6, 0.5, 0)
				subControlsHolder.Size = UDim2.new(0, 0, 0, 14)
				subControlsHolder.AutomaticSize = Enum.AutomaticSize.X
				subControlsHolder.BackgroundTransparency = 1
				subControlsHolder.ZIndex = 206

				local schList = Instance.new("UIListLayout")
				schList.Parent = subControlsHolder
				schList.FillDirection = Enum.FillDirection.Horizontal
				schList.HorizontalAlignment = Enum.HorizontalAlignment.Right
				schList.VerticalAlignment = Enum.VerticalAlignment.Center
				schList.SortOrder = Enum.SortOrder.LayoutOrder
				schList.Padding = UDim.new(0, 5)

				local subHkBadge = Instance.new("TextButton")
				subHkBadge.Name = "HotkeyBadge"
				subHkBadge.Parent = subControlsHolder
				subHkBadge.LayoutOrder = 1
				subHkBadge.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
				subHkBadge.BackgroundTransparency = 0.20
				subHkBadge.BorderSizePixel = 0
				subHkBadge.Size = UDim2.new(0, 0, 0, 14)
				subHkBadge.AutomaticSize = Enum.AutomaticSize.X
				subHkBadge.FontFace = FONT_MUSEO_700
				subHkBadge.Text = ""
				subHkBadge.TextColor3 = Color3.fromRGB(200, 205, 220)
				subHkBadge.TextSize = 9.5
				subHkBadge.Visible = false
				subHkBadge.AutoButtonColor = false
				subHkBadge.ZIndex = 207

				local shkCorner = Instance.new("UICorner")
				shkCorner.CornerRadius = UDim.new(0, 4)
				shkCorner.Parent = subHkBadge

				local shkStroke = Instance.new("UIStroke")
				shkStroke.Parent = subHkBadge
				shkStroke.Color = Color3.fromRGB(30, 35, 48)
				shkStroke.Thickness = 1.0

				local shkPad = Instance.new("UIPadding")
				shkPad.Parent = subHkBadge
				shkPad.PaddingLeft = UDim.new(0, 4)
				shkPad.PaddingRight = UDim.new(0, 4)

				local subHotkeysList = subMenuStateCache[cacheKey .. "::__Hotkeys"]
				if not subHotkeysList then
					subHotkeysList = opt.Hotkeys or {}
					subMenuStateCache[cacheKey .. "::__Hotkeys"] = subHotkeysList
				end

				local subControlData = nil

				local function refreshSubHkBadge()
					local primaryHk = nil
					local currentList = (subControlData and subControlData.Hotkeys) or subHotkeysList
					for _, hk in ipairs(currentList) do
						if hk.keyName and hk.keyName ~= "Unbound" and hk.keyName ~= "" then
							primaryHk = hk
							break
						end
					end
					if primaryHk then
						subHkBadge.Text = primaryHk.keyName
						subHkBadge.Visible = true
					else
						subHkBadge.Text = ""
						subHkBadge.Visible = false
					end
				end
				refreshSubHkBadge()

				local toggleBtn = Instance.new("Frame")
				toggleBtn.Name = "Toggle"
				toggleBtn.Parent = subControlsHolder
				toggleBtn.LayoutOrder = 2
				toggleBtn.Size = UDim2.new(0, 22, 0, 14)
				toggleBtn.BackgroundColor3 = state and THEME.ToggleActive or THEME.ToggleOff
				toggleBtn.BorderSizePixel = 0
				toggleBtn.ZIndex = 206

				local tCorner = Instance.new("UICorner")
				tCorner.CornerRadius = UDim.new(1, 0)
				tCorner.Parent = toggleBtn

				local knob = Instance.new("Frame")
				knob.Name = "Knob"
				knob.Parent = toggleBtn
				knob.AnchorPoint = Vector2.new(0.5, 0.5)
				knob.Size = UDim2.new(0, 10, 0, 10)
				knob.Position = state and UDim2.new(0, 15, 0.5, 0) or UDim2.new(0, 7, 0.5, 0)
				knob.BackgroundColor3 = state and THEME.KnobOn or THEME.KnobOff
				knob.BorderSizePixel = 0
				knob.ZIndex = 207

				local kCorner = Instance.new("UICorner")
				kCorner.CornerRadius = UDim.new(1, 0)
				kCorner.Parent = knob

				local isMasterOfThisGroup = (groupMasterToggleOpt == opt)

				local function isToggleActive()
					if isMasterOfThisGroup then return true end
					if groupMasterKey ~= nil and opt.IgnoreGroupMaster ~= true then
						if subMenuStateCache[groupMasterKey] == false then
							return false
						end
					end
					if opt.DependsOn ~= nil and opt.DependsOn ~= false then
						local depName = (opt.DependsOn == true) and (groupMasterToggleOpt and groupMasterToggleOpt.Name) or opt.DependsOn
						if depName then
							local depKey = tostring(titleText or "SubMenu") .. "::" .. tostring(depName)
							if subMenuStateCache[depKey] ~= true then
								return false
							end
						end
					end
					return true
				end

				local function updateToggle(animate)
					local active = isToggleActive()
					local targetColor = not active and Color3.fromRGB(22, 24, 32) or (state and THEME.ToggleActive or THEME.ToggleOff)
					local targetKnobColor = not active and Color3.fromRGB(70, 75, 90) or (state and THEME.KnobOn or THEME.KnobOff)
					local targetPos = state and UDim2.new(0, 15, 0.5, 0) or UDim2.new(0, 7, 0.5, 0)

					local targetTextColor
					if isMasterOfThisGroup then
						targetTextColor = state and Color3.fromRGB(245, 248, 255) or Color3.fromRGB(160, 165, 180)
					else
						targetTextColor = not active and Color3.fromRGB(65, 70, 85) or (state and Color3.fromRGB(210, 215, 230) or Color3.fromRGB(120, 126, 142))
					end

					if animate then
						createTween(toggleBtn, 0.16, { BackgroundColor3 = targetColor })
						createTween(knob, 0.16, { Position = targetPos, BackgroundColor3 = targetKnobColor })
						createTween(lbl, 0.16, { TextColor3 = targetTextColor })
					else
						toggleBtn.BackgroundColor3 = targetColor
						knob.Position = targetPos
						knob.BackgroundColor3 = targetKnobColor
						lbl.TextColor3 = targetTextColor
					end
				end

				table.insert(itemDependencyUpdaters, function(anim)
					updateToggle(anim)
				end)

				row.MouseEnter:Connect(function()
					if not isToggleActive() then return end
					createTween(row, 0.12, { BackgroundTransparency = 0.30 })
				end)
				row.MouseLeave:Connect(function()
					createTween(row, 0.12, { BackgroundTransparency = 1 })
				end)

				local isEnable = (tostring(name):lower() == "enabled" or tostring(name):lower() == "enable")
				local modalPathName = isEnable and formatTitleCase(titleText) or (formatTitleCase(titleText) .. " > " .. tostring(name))
				subControlData = {
					Name = name,
					DisplayName = modalPathName,
					CardTitle = titleText,
					ModalTitle = titleText,
					CacheKey = cacheKey,
					Default = (opt.Default == true),
					GetCurrentValue = function()
						local cached = subMenuStateCache[cacheKey]
						if cached ~= nil then return cached end
						return state
					end,
					SetCurrentValue = function(val, fireCb)
						state = (val == true)
						subMenuStateCache[cacheKey] = state
						opt.CurrentValue = state
						pcall(function() updateToggle(true) end)
						if fireCb ~= false and callback then
							pcall(function() callback(state) end)
						end
						pcall(function() refreshAllDependencies(true) end)
						syncControlHotkeyHUD(subControlData)
					end,
					Reset = function()
						state = (opt.Default == true)
						subMenuStateCache[cacheKey] = state
						opt.CurrentValue = state
						pcall(function() updateToggle(true) end)
						if callback then
							pcall(function() callback(state) end)
						end
						pcall(function() refreshAllDependencies(true) end)
						syncControlHotkeyHUD(subControlData)
					end,
					Hotkeys = subHotkeysList,
					RefreshBadges = refreshSubHkBadge,
				}
				subMenuStateCache[cacheKey .. "::__ControlData"] = subControlData
				table.insert(registeredControlsForHUD, subControlData)

				for _, hk in ipairs(subHotkeysList) do
					if not hk.key and hk.keyName then
						hk.key = resolveKeyEnum(hk.keyEnum, hk.keyName)
					end
					hk.controlData = subControlData
					hk.controlName = modalPathName
					hk.displayName = modalPathName
					hk.toggleFn = createSubMenuToggleFn(cacheKey, name)
					hk.setValFn = createSubMenuSetValFn(cacheKey, name)
					local alreadyInGlobal = false
					for _, gHk in ipairs(globalActiveHotkeyEntries) do
						if gHk == hk or (gHk.id and hk.id and gHk.id == hk.id) then
							alreadyInGlobal = true
							break
						end
					end
					if not alreadyInGlobal and (hk.key or (hk.keyName and hk.keyName ~= "Unbound")) then
						registerGlobalHotkey(hk)
					end
				end
				syncControlHotkeyHUD(subControlData)

				subHkBadge.MouseButton1Click:Connect(function()
					openHotkeyContextMenu(row, subControlData)
				end)

				row.MouseButton1Click:Connect(function()
					if not isToggleActive() then return end
					state = not state
					subMenuStateCache[cacheKey] = state
					opt.CurrentValue = state
					updateToggle(true)
					if callback then callback(state) end
					refreshAllDependencies(true)
					syncControlHotkeyHUD(subControlData)
				end)

				local function onSubMiddleClick(input)
					if input.UserInputType == Enum.UserInputType.MouseButton3 then
						if activeHotkeyContextMenu or activeColorPickerBackdrop or activeDropdownBackdrop then return end
						openHotkeyContextMenu(toggleBtn or row, subControlData)
					end
				end

				row.InputBegan:Connect(onSubMiddleClick)
			elseif itm.Type == "Slider" then
				local opt = itm.Opt or {}
				local name = opt.Name or "Slider"
				local min = opt.Min or 0
				local max = opt.Max or 100
				local def = math.clamp(opt.Default or min, min, max)
				local suffix = opt.Suffix or ""
				local precision = getSliderPrecision(opt, min, max, def)
				local step = opt.Step
				local cacheKey = tostring(titleText or "SubMenu") .. "::" .. tostring(name)
				local currentVal = subMenuStateCache[cacheKey]
				if currentVal == nil then
					currentVal = (opt.CurrentValue ~= nil) and opt.CurrentValue or def
				end
				currentVal = roundSliderValue(currentVal, precision, step)
				subMenuStateCache[cacheKey] = currentVal
				opt.CurrentValue = currentVal
				local callback = opt.Callback

				local row = Instance.new("Frame")
				row.Name = name .. "Row"
				row.Parent = plate
				row.Size = UDim2.new(1, 0, 0, ROW_H)
				row.BackgroundColor3 = THEME.RowHover
				row.BackgroundTransparency = 1
				row.BorderSizePixel = 0
				row.ZIndex = 205

				local rCorner = Instance.new("UICorner")
				rCorner.CornerRadius = UDim.new(0, 8)
				rCorner.Parent = row

				local subHasIcon = opt.Icon ~= nil and opt.Icon ~= ""
				if subHasIcon then
					local subIcon = Instance.new("ImageLabel")
					subIcon.Name = "SubIcon"
					subIcon.Parent = row
					subIcon.AnchorPoint = Vector2.new(0, 0.5)
					subIcon.Position = UDim2.new(0, 8, 0.5, 0)
					subIcon.Size = UDim2.new(0, 14, 0, 14)
					subIcon.BackgroundTransparency = 1
					subIcon.Image = formatAssetId(opt.Icon)
					subIcon.ImageColor3 = THEME.TextSecondary
					subIcon.ScaleType = Enum.ScaleType.Fit
					subIcon.ZIndex = 206
		end

				local lbl = Instance.new("TextLabel")
				lbl.Name = "Label"
				lbl.Parent = row
				lbl.BackgroundTransparency = 1
				lbl.Size = UDim2.new(0.48, subHasIcon and -22 or -4, 1, 0)
				lbl.Position = UDim2.new(0, subHasIcon and 26 or 8, 0, 0)
				lbl.FontFace = FONT_MUSEO_500
				lbl.Text = name
				lbl.TextColor3 = THEME.TextSecondary
				lbl.TextSize = 13
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.ZIndex = 206

				local barWidth = 86
				local sliderHitbox = Instance.new("TextButton")
				sliderHitbox.Name = "SliderHitbox"
				sliderHitbox.Parent = row
				sliderHitbox.AnchorPoint = Vector2.new(1, 0.5)
				sliderHitbox.Size = UDim2.new(0, barWidth + 8, 1, 0)
				sliderHitbox.Position = UDim2.new(1, -2, 0.5, 0)
				sliderHitbox.BackgroundTransparency = 1
				sliderHitbox.Text = ""
				sliderHitbox.AutoButtonColor = false
				sliderHitbox.ZIndex = 207

				local track = Instance.new("Frame")
				track.Name = "Track"
				track.Parent = sliderHitbox
				track.AnchorPoint = Vector2.new(0.5, 0.5)
				track.Size = UDim2.new(0, barWidth, 0, 5)
				track.Position = UDim2.new(0.5, 0, 0.5, 0)
				track.BackgroundColor3 = Color3.fromRGB(30, 35, 48)
				track.BorderSizePixel = 0
				track.ZIndex = 206

				local trackCorner = Instance.new("UICorner")
				trackCorner.CornerRadius = UDim.new(1, 0)
				trackCorner.Parent = track

				local pct = (currentVal - min) / math.max(max - min, 1)
				local fill = Instance.new("Frame")
				fill.Name = "Fill"
				fill.Parent = track
				fill.Size = UDim2.new(pct, 0, 1, 0)
				fill.BackgroundColor3 = THEME.Accent
				fill.BorderSizePixel = 0
				fill.ZIndex = 207

				local fillCorner = Instance.new("UICorner")
				fillCorner.CornerRadius = UDim.new(1, 0)
				fillCorner.Parent = fill

				local tooltip = Instance.new("Frame")
				tooltip.Name = "Tooltip"
				tooltip.Parent = row
				tooltip.AnchorPoint = Vector2.new(0.5, 1)
				tooltip.Size = UDim2.new(0, 38, 0, 17)
				tooltip.Position = UDim2.new(1, -6 - (barWidth * (1 - pct)), 0, -2)
				tooltip.BackgroundColor3 = THEME.ModalBg
				tooltip.BackgroundTransparency = 0.35
				tooltip.BorderSizePixel = 0
				tooltip.ZIndex = 210
				tooltip.Visible = false

				local tipCorner = Instance.new("UICorner")
				tipCorner.CornerRadius = UDim.new(0, 4)
				tipCorner.Parent = tooltip

				local tipStroke = Instance.new("UIStroke")
				tipStroke.Parent = tooltip
				tipStroke.Color = Color3.fromRGB(35, 42, 58)
				tipStroke.Thickness = 1
				tipStroke.Transparency = 0.45

				local tipText = Instance.new("TextLabel")
				tipText.Name = "TipText"
				tipText.Parent = tooltip
				tipText.BackgroundTransparency = 1
				tipText.Size = UDim2.new(1, 0, 1, 0)
				tipText.FontFace = FONT_MUSEO_700
				tipText.Text = formatSliderDisplay(currentVal, suffix, precision)
				tipText.TextColor3 = Color3.fromRGB(240, 245, 255)
				tipText.TextSize = 9.5
				tipText.TextXAlignment = Enum.TextXAlignment.Center
				tipText.ZIndex = 211

				local function isSliderActive()
					if groupMasterKey ~= nil and opt.IgnoreGroupMaster ~= true then
						if subMenuStateCache[groupMasterKey] == false then
							return false
						end
					end
					if opt.DependsOn ~= nil and opt.DependsOn ~= false then
						local depName = (opt.DependsOn == true) and (groupMasterToggleOpt and groupMasterToggleOpt.Name) or opt.DependsOn
						if depName then
							local depKey = tostring(titleText or "SubMenu") .. "::" .. tostring(depName)
							if subMenuStateCache[depKey] ~= true then
								return false
							end
						end
					end
					return true
				end

				local function updateSliderVisuals(animate)
					local active = isSliderActive()
					local targetTextColor = not active and Color3.fromRGB(65, 70, 85) or Color3.fromRGB(120, 126, 142)
					local targetFillColor = not active and Color3.fromRGB(38, 42, 54) or THEME.Accent
					local targetTrackColor = not active and Color3.fromRGB(18, 20, 26) or Color3.fromRGB(30, 35, 48)

					if animate then
						createTween(lbl, 0.16, { TextColor3 = targetTextColor })
						createTween(fill, 0.16, { BackgroundColor3 = targetFillColor })
						createTween(track, 0.16, { BackgroundColor3 = targetTrackColor })
					else
						lbl.TextColor3 = targetTextColor
						fill.BackgroundColor3 = targetFillColor
						track.BackgroundColor3 = targetTrackColor
					end
				end

				table.insert(itemDependencyUpdaters, function(anim)
					updateSliderVisuals(anim)
				end)

				local function updateSlider(absX, animate)
					if not isSliderActive() then return end
					local tPos = track.AbsolutePosition.X
					local tSize = track.AbsoluteSize.X
					if tSize <= 0 then tSize = barWidth end
					local rel = math.clamp((absX - tPos) / tSize, 0, 1)
					currentVal = min + (rel * (max - min))
					currentVal = roundSliderValue(currentVal, precision, step)
					subMenuStateCache[cacheKey] = currentVal
					opt.CurrentValue = currentVal
					local newPct = (max > min) and math.clamp((currentVal - min) / (max - min), 0, 1) or 0
					local targetFillSize = UDim2.new(newPct, 0, 1, 0)
					local targetTipPos = UDim2.new(1, -6 - (barWidth * (1 - newPct)), 0, -2)
					if animate ~= false then
						createTween(fill, 0.08, { Size = targetFillSize }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
						createTween(tooltip, 0.08, { Position = targetTipPos }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					else
						fill.Size = targetFillSize
						tooltip.Position = targetTipPos
					end
					tipText.Text = formatSliderDisplay(currentVal, suffix, precision)
					local tW = tipText.TextBounds.X
					if tW > 0 then tooltip.Size = UDim2.new(0, math.clamp(math.ceil(tW + 12), 34, 60), 0, 17) end
					if callback then callback(currentVal) end
				end

				local isDragging = false
				sliderHitbox.InputBegan:Connect(function(input)
					if not isSliderActive() then return end
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						isDragging = true
						tooltip.Visible = true
						createTween(row, 0.12, { BackgroundTransparency = 0.30 })
						createTween(lbl, 0.12, { TextColor3 = Color3.fromRGB(210, 215, 230) })
						local mousePos = UserInputService:GetMouseLocation()
						updateSlider(mousePos.X)
					end
				end)

				UserInputService.InputChanged:Connect(function(input)
					if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
						if not isSliderActive() then isDragging = false; tooltip.Visible = false; return end
						local mousePos = UserInputService:GetMouseLocation()
						updateSlider(mousePos.X)
					end
				end)

				UserInputService.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						if isDragging then
							isDragging = false
							tooltip.Visible = false
							createTween(row, 0.12, { BackgroundTransparency = 1 })
							createTween(lbl, 0.12, { TextColor3 = isSliderActive() and Color3.fromRGB(120, 126, 142) or Color3.fromRGB(65, 70, 85) })
						end
					end
				end)

				row.MouseEnter:Connect(function()
					if not isSliderActive() then return end
					createTween(row, 0.12, { BackgroundTransparency = 0.30 })
					createTween(lbl, 0.12, { TextColor3 = Color3.fromRGB(210, 215, 230) })
					tooltip.Visible = true
				end)
				row.MouseLeave:Connect(function()
					if not isDragging then
						createTween(row, 0.12, { BackgroundTransparency = 1 })
						createTween(lbl, 0.12, { TextColor3 = isSliderActive() and Color3.fromRGB(120, 126, 142) or Color3.fromRGB(65, 70, 85) })
						tooltip.Visible = false
					end
				end)
			elseif itm.Type == "Divider" then
				local divHolder = Instance.new("Frame")
				divHolder.Name = "DividerHolder"
				divHolder.Parent = plate
				divHolder.Size = UDim2.new(1, 0, 0, 7)
				divHolder.BackgroundTransparency = 1
				divHolder.ZIndex = 205

				local div = Instance.new("Frame")
				div.Name = "Line"
				div.Parent = divHolder
				div.AnchorPoint = Vector2.new(0.5, 0.5)
				div.Position = UDim2.new(0.5, 0, 0.5, 0)
				div.Size = UDim2.new(1, -20, 0, 1)
				div.BackgroundColor3 = Color3.fromRGB(30, 34, 46)
				div.BackgroundTransparency = 0.50
				div.BorderSizePixel = 0
				div.ZIndex = 205
			end
		end
	end

	for _, grp in ipairs(validGroups) do
		createGroupPlate(mainStack, grp)
	end

	local isClosing = false
	local function closeSubMenu()
		if isClosing then return end
		isClosing = true
		if posConn then
			posConn:Disconnect()
			posConn = nil
		end

		if triggeringRow then
			triggeringRow:SetAttribute("SubMenuOpen", nil)
			if rowHoverFill and rowHoverFill.Parent then
				createTween(rowHoverFill, 0.18, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			end
		end

		if sourceButton then
			sourceButton:SetAttribute("SubMenuOpen", nil)
			if sourceButton.Parent and sourceButton.Name == "DotsButton" then
				createTween(sourceButton, 0.18, { TextColor3 = THEME.TextSecondary, BackgroundTransparency = 1 })
			end
		end

		createTween(shadow, 0.18, { ImageTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		createTween(popupStroke, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		for _, s in ipairs(allInnerStrokes) do
			createTween(s, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		end
		local t = popup:IsA("CanvasGroup") and createTween(popup, 0.18, { GroupTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		if t then
			t.Completed:Connect(function()
				pcall(function() backdrop:Destroy() end)
				if activeSubMenuBackdrop == backdrop then activeSubMenuBackdrop = nil end
				if activeSubMenuSource == sourceButton then activeSubMenuSource = nil end
				if activeSubMenuCloseFn == closeSubMenu then activeSubMenuCloseFn = nil end
			end)
		else
			pcall(function() backdrop:Destroy() end)
			if activeSubMenuBackdrop == backdrop then activeSubMenuBackdrop = nil end
			if activeSubMenuSource == sourceButton then activeSubMenuSource = nil end
			if activeSubMenuCloseFn == closeSubMenu then activeSubMenuCloseFn = nil end
		end
	end

	activeSubMenuCloseFn = closeSubMenu
	backdrop.MouseButton1Click:Connect(closeSubMenu)
	activeSubMenuBackdrop = backdrop

	refreshAllDependencies(false)

	createTween(shadow, 0.24, { ImageTransparency = 0.20 }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	createTween(popupStroke, 0.24, { Transparency = THEME.CardStrokeTransparency }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	for _, s in ipairs(allInnerStrokes) do
		createTween(s, 0.24, { Transparency = THEME.CardStrokeTransparency }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	end
	if popup:IsA("CanvasGroup") then
		createTween(popup, 0.24, { GroupTransparency = 0 }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	end
end

local activeDropdownBackdrop = nil
local activeDropdownSource = nil
local activeDropdownCloseFn = nil

local function formatDropdownTitle(raw)
	if not raw or raw == "" or raw == "DropBox" or raw == "Option" then
		return "Settings"
	end
	local clean = tostring(raw):gsub("Row$", ""):gsub("^Selected%s*", "")
	return clean
end

local function openDropdown(sourceButton, sourceLabel, optionsList, isMulti, onSelectionChanged, customTitle, customIconsMap)
	if activeDropdownBackdrop and activeDropdownSource == sourceButton then
		if activeDropdownCloseFn then
			activeDropdownCloseFn()
		else
			pcall(function() activeDropdownBackdrop:Destroy() end)
			activeDropdownBackdrop = nil
			activeDropdownSource = nil
		end
		return
	end

	if activeDropdownCloseFn then
		activeDropdownCloseFn()
	elseif activeDropdownBackdrop then
		pcall(function() activeDropdownBackdrop:Destroy() end)
		activeDropdownBackdrop = nil
		activeDropdownSource = nil
	end

	activeDropdownSource = sourceButton

	local optionNames = {}
	local optionIcons = {}
	for i, rawItem in ipairs(optionsList or {}) do
		if typeof(rawItem) == "table" then
			local optName = rawItem.Name or rawItem.Text or rawItem[1] or tostring(rawItem)
			local optIcon = rawItem.Icon or rawItem[2]
			table.insert(optionNames, optName)
			if optIcon then optionIcons[optName] = formatAssetId(optIcon) end
		else
			local optName = tostring(rawItem)
			table.insert(optionNames, optName)
			if typeof(customIconsMap) == "table" and customIconsMap[optName] then
				optionIcons[optName] = formatAssetId(customIconsMap[optName])
			end
		end
	end

	local rawTitle = customTitle
	if not rawTitle or rawTitle == "" then
		local p = sourceButton.Parent
		if p and p:FindFirstChild("RowLabel") and p.RowLabel.Text ~= "" then
			rawTitle = p.RowLabel.Text
		elseif sourceButton.Name ~= "DropBox" and sourceButton.Name ~= "" then
			rawTitle = sourceButton.Name
		end
	end
	local headerTitle = formatDropdownTitle(rawTitle)

	local selectedSet = {}
	local currentSingle = sourceLabel.Text

	if isMulti then
		local storedAttr = sourceButton:GetAttribute("SelectedItems") or sourceLabel:GetAttribute("SelectedItems")
		if storedAttr and storedAttr ~= "" then
			local ok, decoded = pcall(function() return HttpService:JSONDecode(storedAttr) end)
			if ok and typeof(decoded) == "table" then
				for _, item in ipairs(decoded) do
					selectedSet[tostring(item)] = true
				end
			end
		else
			if typeof(currentSingle) == "string" then
				for item in string.gmatch(currentSingle, "[^,]+") do
					local trimmed = item:match("^%s*(.-)%s*$"):gsub("%.%.%.$", "")
					if #trimmed > 0 and trimmed ~= "None" and trimmed ~= "..." then
						selectedSet[trimmed] = true
					end
				end
			end
		end
	end

	local function checkHasAnySelected()
		for _, opt in ipairs(optionNames) do
			if selectedSet[opt] then
				return true
			end
		end
		return false
	end

	local initialHasAny = isMulti and checkHasAnySelected() or false

	local ITEM_H = 26
	local HEADER_H = 34
	local SIDE_INSET = 8
	local INNER_PAD = 3

	local maxContentWidth = 0
	local hasAnyIcon = false
	for _, optName in ipairs(optionNames) do
		if optionIcons[optName] ~= nil and optionIcons[optName] ~= "" then
			hasAnyIcon = true
		end
		local ok, sz = pcall(function()
			return TextService:GetTextSize(tostring(optName), 13, Enum.Font.GothamMedium, Vector2.new(1000, 30))
		end)
		local tW = (ok and sz and sz.X) or (#tostring(optName) * 7.5)
		if tW > maxContentWidth then maxContentWidth = tW end
	end

	local extraItemPad = 0
	if isMulti then extraItemPad = extraItemPad + 22 end
	if hasAnyIcon then extraItemPad = extraItemPad + 24 end

	local okT, szT = pcall(function()
		return TextService:GetTextSize(tostring(headerTitle), 13.5, Enum.Font.GothamBold, Vector2.new(1000, 30))
	end)
	local titleW = (okT and szT and szT.X) or (#tostring(headerTitle) * 8.0)

	local requiredWidth = math.max(168, math.max(titleW + 40, maxContentWidth + extraItemPad + (SIDE_INSET * 2) + 42))
	local POPUP_W = math.ceil(math.min(requiredWidth, 380))
	if POPUP_W % 2 ~= 0 then POPUP_W = POPUP_W + 1 end

	local innerListH = (INNER_PAD * 2) + (#optionNames * ITEM_H) + ((#optionNames - 1) * 2)
	local totalH = (HEADER_H + 2) + innerListH + 8
	if totalH % 2 ~= 0 then totalH = totalH + 1 end

	local function calculateDropdownScreenCenter()
		local curScale = 1
		local windowFrame = sourceButton:FindFirstAncestor("NeverloseWindow") or sourceButton:FindFirstAncestor("MainFrame")
		if windowFrame then
			local s = windowFrame:FindFirstChildOfClass("UIScale")
			if s and s.Scale > 0 then curScale = s.Scale end
		end

		local curBtnPos = sourceButton.AbsolutePosition
		local curBtnSize = sourceButton.AbsoluteSize
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)

		local btnCenterX = curBtnPos.X + (curBtnSize.X / 2)
		local btnCenterY = curBtnPos.Y + (curBtnSize.Y / 2)

		local modalW = POPUP_W * curScale
		local modalH = totalH * curScale

		local halfW = modalW / 2
		local halfH = modalH / 2

		local minCenterX = 10 + halfW
		local maxCenterX = vp.X - 10 - halfW
		local minCenterY = 10 + halfH
		local maxCenterY = vp.Y - 10 - halfH

		local curCenterX = btnCenterX
		local curCenterY = btnCenterY

		if maxCenterX >= minCenterX then
			curCenterX = math.clamp(curCenterX, minCenterX, maxCenterX)
		else
			curCenterX = vp.X / 2
		end

		if maxCenterY >= minCenterY then
			curCenterY = math.clamp(curCenterY, minCenterY, maxCenterY)
		else
			curCenterY = vp.Y / 2
		end

		return math.floor(curCenterX), math.floor(curCenterY), curScale
	end

	local centerX, centerY, curScale = calculateDropdownScreenCenter()

	local topGui = sourceButton:FindFirstAncestorOfClass("ScreenGui") or CoreGui:FindFirstChild("NeverloseLibraryGui") or CoreGui
	local backdrop = Instance.new("TextButton")
	backdrop.Name = "DropdownBackdrop"
	backdrop.Parent = topGui
	backdrop.Size = UDim2.new(1, 0, 1, 0)
	backdrop.Position = UDim2.new(0, 0, 0, 0)
	backdrop.BackgroundTransparency = 1
	backdrop.BorderSizePixel = 0
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.ZIndex = 200

	local shadow = Instance.new("ImageLabel")
	shadow.Name = "Shadow"
	shadow.Parent = backdrop
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.Position = UDim2.new(0, centerX, 0, centerY)
	shadow.Size = UDim2.new(0, POPUP_W + 18, 0, totalH + 18)
	shadow.BackgroundTransparency = 1
	shadow.Image = mainShadowAsset
	shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
	shadow.ImageTransparency = 1
	shadow.ScaleType = Enum.ScaleType.Slice
	shadow.SliceCenter = Rect.new(45, 45, 135, 135)
	shadow.SliceScale = 0.82
	shadow.ZIndex = 201

	local shadowScale = Instance.new("UIScale")
	shadowScale.Scale = curScale
	shadowScale.Parent = shadow

	local popup = Instance.new("CanvasGroup")
	popup.Name = "NeverloseDropdownPopup"
	popup.Parent = backdrop
	popup.AnchorPoint = Vector2.new(0.5, 0.5)
	popup.Size = UDim2.new(0, POPUP_W, 0, totalH)
	popup.Position = UDim2.new(0, centerX, 0, centerY)
	popup.BackgroundColor3 = THEME.ModalBg
	popup.BackgroundTransparency = 0
	popup.GroupTransparency = 1
	popup.BorderSizePixel = 0
	popup.ZIndex = 202
	popup.ClipsDescendants = true
	popup.Active = true

	local popupScale = Instance.new("UIScale")
	popupScale.Scale = curScale
	popupScale.Parent = popup

	local popupAnimScale = Instance.new("UIScale")
	popupAnimScale.Scale = 0.90
	popupAnimScale.Parent = popup

	local popupCorner = Instance.new("UICorner")
	popupCorner.CornerRadius = UDim.new(0, 16)
	popupCorner.Parent = popup

	local popupStroke = Instance.new("UIStroke")
	popupStroke.Parent = popup
	popupStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	popupStroke.Color = THEME.CardStroke
	popupStroke.Transparency = 1
	popupStroke.Thickness = 1.0

	local function updatePopupPosition()
		if not sourceButton or not sourceButton.Parent or not popup or not popup.Parent or not backdrop or not backdrop.Parent then return end
	local cX, cY, s = calculateDropdownScreenCenter()
		if popupScale then popupScale.Scale = s end
		if shadowScale then shadowScale.Scale = s end
		local newPos = UDim2.new(0, cX, 0, cY)
		if popup.Position ~= newPos then
			popup.Position = newPos
			if shadow and shadow.Parent then
				shadow.Position = newPos
			end
		end
	end

	local posConn = RunService.RenderStepped:Connect(updatePopupPosition)

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "HeaderTitle"
	titleLabel.Parent = popup
	titleLabel.BackgroundTransparency = 1
	titleLabel.Position = UDim2.new(0, 14, 0, 8)
	titleLabel.Size = UDim2.new(1, -28, 0, 18)
	titleLabel.FontFace = FONT_MUSEO_600
	titleLabel.Text = headerTitle
	titleLabel.TextColor3 = THEME.TextPrimary
	titleLabel.TextSize = 13.5
	titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.TextYAlignment = Enum.TextYAlignment.Center
	titleLabel.ZIndex = 203

	local innerPlate = Instance.new("Frame")
	innerPlate.Name = "InnerPlate"
	innerPlate.Parent = popup
	innerPlate.Position = UDim2.new(0, SIDE_INSET, 0, HEADER_H + 2)
	innerPlate.Size = UDim2.new(1, -(SIDE_INSET * 2), 0, innerListH)
	innerPlate.BackgroundColor3 = THEME.ModalPlateBg
	innerPlate.BackgroundTransparency = THEME.ModalPlateTransparency
	innerPlate.BorderSizePixel = 0
	innerPlate.ZIndex = 203

	local innerPlateCorner = Instance.new("UICorner")
	innerPlateCorner.CornerRadius = UDim.new(0, 12)
	innerPlateCorner.Parent = innerPlate

	local plateStroke = Instance.new("UIStroke")
	plateStroke.Parent = innerPlate
	plateStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	plateStroke.Color = THEME.CardStroke
	plateStroke.Transparency = 1
	plateStroke.Thickness = 1.0

	local platePad = Instance.new("UIPadding")
	platePad.Parent = innerPlate
	platePad.PaddingLeft = UDim.new(0, 4)
	platePad.PaddingRight = UDim.new(0, 4)
	platePad.PaddingTop = UDim.new(0, INNER_PAD)
	platePad.PaddingBottom = UDim.new(0, INNER_PAD)

	local innerContainer = Instance.new("Frame")
	innerContainer.Name = "ListContainer"
	innerContainer.Parent = innerPlate
	innerContainer.Position = UDim2.new(0, 0, 0, 0)
	innerContainer.Size = UDim2.new(1, 0, 1, 0)
	innerContainer.BackgroundTransparency = 1
	innerContainer.BorderSizePixel = 0
	innerContainer.ZIndex = 204

	local listLayout = Instance.new("UIListLayout")
	listLayout.Parent = innerContainer
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Padding = UDim.new(0, 2)

	local isClosing = false
	local function closePopup()
		if isClosing then return end
		isClosing = true
		if posConn then
			posConn:Disconnect()
			posConn = nil
		end
		createTween(popupAnimScale, 0.18, { Scale = 0.90 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		if shadowScale then
			createTween(shadowScale, 0.18, { Scale = curScale * 0.90 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		end
		createTween(shadow, 0.18, { ImageTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		createTween(popupStroke, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		createTween(plateStroke, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		local t = createTween(popup, 0.18, { GroupTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		if t then
			t.Completed:Connect(function()
				pcall(function() backdrop:Destroy() end)
				if activeDropdownBackdrop == backdrop then activeDropdownBackdrop = nil end
				if activeDropdownSource == sourceButton then activeDropdownSource = nil end
				if activeDropdownCloseFn == closePopup then activeDropdownCloseFn = nil end
			end)
		else
			pcall(function() backdrop:Destroy() end)
			if activeDropdownBackdrop == backdrop then activeDropdownBackdrop = nil end
			if activeDropdownSource == sourceButton then activeDropdownSource = nil end
			if activeDropdownCloseFn == closePopup then activeDropdownCloseFn = nil end
		end
	end

	activeDropdownCloseFn = closePopup
	backdrop.MouseButton1Click:Connect(closePopup)
	activeDropdownBackdrop = backdrop

	local function updateMultiSummary()
		local activeList = {}
		for _, opt in ipairs(optionNames) do
			if selectedSet[opt] then
				table.insert(activeList, opt)
			end
		end
		pcall(function()
			local encoded = HttpService:JSONEncode(activeList)
			sourceButton:SetAttribute("SelectedItems", encoded)
			sourceLabel:SetAttribute("SelectedItems", encoded)
		end)
		if #activeList == 0 then
			sourceLabel.Text = "None"
		else
			sourceLabel.Text = table.concat(activeList, ", ")
		end
		if onSelectionChanged then onSelectionChanged(activeList, selectedSet) end
	end

	local function createCheckmark(btnParent, initialActive)
		local checkHolder = Instance.new("Frame")
		checkHolder.Name = "VectorCheckmark"
		checkHolder.Parent = btnParent
		checkHolder.BackgroundTransparency = 1
		checkHolder.AnchorPoint = Vector2.new(0, 0.5)
		checkHolder.Position = UDim2.new(0, 6, 0.5, 0)
		checkHolder.Size = UDim2.new(0, 13, 0, 13)
		checkHolder.ZIndex = 205

		local checkScale = Instance.new("UIScale")
		checkScale.Scale = initialActive and 1.0 or 0.001
		checkScale.Parent = checkHolder

		local checkIcon = Instance.new("ImageLabel")
		checkIcon.Name = "CheckIcon"
		checkIcon.Parent = checkHolder
		checkIcon.BackgroundTransparency = 1
		checkIcon.Size = UDim2.new(1, 0, 1, 0)
		checkIcon.Image = "rbxassetid://93898873302694"
		checkIcon.ImageColor3 = THEME.TextPrimary
		checkIcon.ImageTransparency = initialActive and 0 or 1
		checkIcon.ScaleType = Enum.ScaleType.Fit
		checkIcon.ZIndex = 206

		local isState = initialActive
		checkHolder.Visible = initialActive

		local function setChecked(active, anim)
			isState = active
			if anim then
				if active then
					checkHolder.Visible = true
					checkScale.Scale = 0.2
					checkIcon.ImageTransparency = 1
					createTween(checkIcon, 0.22, { ImageTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					createTween(checkScale, 0.24, { Scale = 1.0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				else
					createTween(checkIcon, 0.20, { ImageTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					local t = createTween(checkScale, 0.20, { Scale = 0.001 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					if t then
						t.Completed:Connect(function()
							if not isState then checkHolder.Visible = false end
						end)
					else
						checkHolder.Visible = false
					end
				end
			else
				checkScale.Scale = active and 1.0 or 0.001
				checkIcon.ImageTransparency = active and 0 or 1
				checkHolder.Visible = active
		end
		end

		return setChecked
	end

	local function getTargetOffsets(hasAny, hasItemIcon)
		local iconX = (isMulti and hasAny) and 22 or 8
		local textX
		if isMulti and hasAny then
			textX = hasItemIcon and 40 or 22
		else
			textX = hasItemIcon and 26 or 8
		end
		local textW = -(textX + 6)
		return iconX, textX, textW
	end

	local optionItems = {}

	local function updateColumnLayout(anim)
		if not isMulti then return end
		local hasAny = checkHasAnySelected()

		for _, item in ipairs(optionItems) do
			local iconX, textX, textW = getTargetOffsets(hasAny, item.HasIcon)
			if anim then
				if item.Icon then
					createTween(item.Icon, 0.22, { Position = UDim2.new(0, iconX, 0.5, 0) }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				end
				createTween(item.Label, 0.22, {
					Position = UDim2.new(0, textX, 0, 0),
					Size = UDim2.new(1, textW, 1, 0)
				}, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			else
				if item.Icon then
					item.Icon.Position = UDim2.new(0, iconX, 0.5, 0)
				end
				item.Label.Position = UDim2.new(0, textX, 0, 0)
				item.Label.Size = UDim2.new(1, textW, 1, 0)
			end
		end
	end

	for i, optText in ipairs(optionNames) do
		local isSelected = isMulti and (selectedSet[optText] == true) or (currentSingle == optText)
		local itemIcon = optionIcons[optText]
		local hasItemIcon = itemIcon ~= nil and itemIcon ~= ""

		local optBtn = Instance.new("TextButton")
		optBtn.Name = "Option_" .. optText
		optBtn.Parent = innerContainer
		optBtn.LayoutOrder = i
		optBtn.Size = UDim2.new(1, 0, 0, ITEM_H)
		optBtn.BackgroundColor3 = THEME.RowHover
		optBtn.BackgroundTransparency = 1
		optBtn.BorderSizePixel = 0
		optBtn.Text = ""
		optBtn.AutoButtonColor = false
		optBtn.ZIndex = 205

		local optCorner = Instance.new("UICorner")
		optCorner.CornerRadius = UDim.new(0, 8)
		optCorner.Parent = optBtn

		local setCheck = nil
		if isMulti then
			setCheck = createCheckmark(optBtn, isSelected)
		end

		local iconX, textX, textW = getTargetOffsets(initialHasAny, hasItemIcon)

		local itemIconImg = nil
		if hasItemIcon then
			itemIconImg = Instance.new("ImageLabel")
			itemIconImg.Name = "ItemIcon"
			itemIconImg.Parent = optBtn
			itemIconImg.AnchorPoint = Vector2.new(0, 0.5)
			itemIconImg.Position = UDim2.new(0, iconX, 0.5, 0)
			itemIconImg.Size = UDim2.new(0, 14, 0, 14)
			itemIconImg.BackgroundTransparency = 1
			itemIconImg.Image = itemIcon
			itemIconImg.ImageColor3 = isSelected and THEME.TextPrimary or THEME.TextSecondary
			itemIconImg.ScaleType = Enum.ScaleType.Fit
			itemIconImg.ZIndex = 206
		end

		local optLabel = Instance.new("TextLabel")
		optLabel.Name = "OptText"
		optLabel.Parent = optBtn
		optLabel.BackgroundTransparency = 1
		optLabel.Size = UDim2.new(1, textW, 1, 0)
		optLabel.Position = UDim2.new(0, textX, 0, 0)
		optLabel.FontFace = FONT_MUSEO_500
		optLabel.Text = optText
		optLabel.TextColor3 = isSelected and THEME.TextPrimary or THEME.TextSecondary
		optLabel.TextSize = 13
		optLabel.TextXAlignment = Enum.TextXAlignment.Left
		optLabel.TextYAlignment = Enum.TextYAlignment.Center
		optLabel.ZIndex = 206

		table.insert(optionItems, {
			Button = optBtn,
			Label = optLabel,
			Icon = itemIconImg,
			HasIcon = hasItemIcon,
			SetCheck = setCheck,
			OptText = optText
		})

		optBtn.MouseEnter:Connect(function()
			createTween(optBtn, 0.16, { BackgroundTransparency = 0.30 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			createTween(optLabel, 0.16, { TextColor3 = THEME.TextPrimary }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			if itemIconImg then
				createTween(itemIconImg, 0.16, { ImageColor3 = THEME.TextPrimary }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			end
		end)

		optBtn.MouseLeave:Connect(function()
			createTween(optBtn, 0.16, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			local active = isMulti and (selectedSet[optText] == true) or (currentSingle == optText)
			createTween(optLabel, 0.16, { TextColor3 = active and THEME.TextPrimary or THEME.TextSecondary }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			if itemIconImg then
				createTween(itemIconImg, 0.16, { ImageColor3 = active and THEME.TextPrimary or THEME.TextSecondary }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			end
		end)

		optBtn.MouseButton1Click:Connect(function()
			if isMulti then
				if selectedSet[optText] then
					selectedSet[optText] = nil
					if setCheck then setCheck(false, true) end
					createTween(optLabel, 0.22, { TextColor3 = THEME.TextSecondary }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					if itemIconImg then
						createTween(itemIconImg, 0.22, { ImageColor3 = THEME.TextSecondary }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					end
				else
					selectedSet[optText] = true
					if setCheck then setCheck(true, true) end
					createTween(optLabel, 0.22, { TextColor3 = THEME.TextPrimary }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					if itemIconImg then
						createTween(itemIconImg, 0.22, { ImageColor3 = THEME.TextPrimary }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					end
				end
				updateColumnLayout(true)
				updateMultiSummary()
			else
				currentSingle = optText
				sourceLabel.Text = optText
				if onSelectionChanged then onSelectionChanged(optText) end
				closePopup()
			end
		end)
	end

	createTween(shadow, 0.24, { ImageTransparency = 0.20 }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	createTween(popupStroke, 0.24, { Transparency = THEME.CardStrokeTransparency }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	createTween(plateStroke, 0.24, { Transparency = THEME.CardStrokeTransparency }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	createTween(popup, 0.24, { GroupTransparency = 0 }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
	createTween(popupAnimScale, 0.24, { Scale = 1.0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

local activeHotkeyFlyout = nil
local activeHotkeyFlyoutEntry = nil
local activeHotkeyFlyoutScale = nil
local activeHotkeyFlyoutShadow = nil
local activeHotkeyFlyoutShadowScale = nil
local activeHotkeyFlyoutStroke = nil
local activeHotkeyFlyoutIpStroke = nil
local activeHotkeyFlyoutReposition = nil

local function closeActiveFlyoutMenu()
	isAnyHotkeyBindingActive = false
	activeHotkeyFlyoutReposition = nil
	local flyoutToClose = activeHotkeyFlyout
	local flyoutScaleToClose = activeHotkeyFlyoutScale
	local flyoutShadowToClose = activeHotkeyFlyoutShadow
	local flyoutShadowScaleToClose = activeHotkeyFlyoutShadowScale
	local flyoutStrokeToClose = activeHotkeyFlyoutStroke
	local flyoutIpStrokeToClose = activeHotkeyFlyoutIpStroke

	activeHotkeyFlyout = nil
	activeHotkeyFlyoutEntry = nil
	activeHotkeyFlyoutScale = nil
	activeHotkeyFlyoutShadow = nil
	activeHotkeyFlyoutShadowScale = nil
	activeHotkeyFlyoutStroke = nil
	activeHotkeyFlyoutIpStroke = nil

	if flyoutToClose then
		createTween(flyoutToClose, 0.18, { GroupTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		if flyoutStrokeToClose then
			createTween(flyoutStrokeToClose, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		end
		if flyoutIpStrokeToClose then
			createTween(flyoutIpStrokeToClose, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		end
	end
	if flyoutShadowToClose then
		createTween(flyoutShadowToClose, 0.18, { ImageTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	end

	task.delay(0.18, function()
		if flyoutShadowToClose then pcall(function() flyoutShadowToClose:Destroy() end) end
		if flyoutToClose then pcall(function() flyoutToClose:Destroy() end) end
	end)
end

local function closeActiveHotkeyMenus()
	closeActiveFlyoutMenu()

	local menuToClose = activeHotkeyContextMenu
	local cardToClose = activeHotkeyContextCard
	local shadowToClose = activeHotkeyContextShadow
	local cardStrokeToClose = activeHotkeyContextStroke
	local ipStrokeToClose = activeHotkeyContextIpStroke

	activeHotkeyContextMenu = nil
	activeHotkeyContextCard = nil
	activeHotkeyContextScale = nil
	activeHotkeyContextShadow = nil
	activeHotkeyContextShadowScale = nil
	activeHotkeyContextStroke = nil
	activeHotkeyContextIpStroke = nil

	if cardToClose then
		createTween(cardToClose, 0.18, { GroupTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		if cardStrokeToClose then
			createTween(cardStrokeToClose, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		end
		if ipStrokeToClose then
			createTween(ipStrokeToClose, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		end
	end
	if shadowToClose then
		createTween(shadowToClose, 0.18, { ImageTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	end

	task.delay(0.18, function()
		if shadowToClose then pcall(function() shadowToClose:Destroy() end) end
		if menuToClose then pcall(function() menuToClose:Destroy() end) end
	end)
end

local function openHotkeyFlyout(parentCard, hotkeyEntry, controlData, onFlyoutUpdate, onFlyoutDelete)
	if activeHotkeyFlyout and activeHotkeyFlyoutEntry == hotkeyEntry then
		closeActiveFlyoutMenu()
		return
	end

	closeActiveFlyoutMenu()
	activeHotkeyFlyoutEntry = hotkeyEntry

	local curScale = getGlobalScale()
	local FLYOUT_W = 196
	local FLYOUT_ITEM_H = 28
	local FLYOUT_INNER_H = (5 * FLYOUT_ITEM_H) + (2 * 7) + (6 * 2) + 6
	local FLYOUT_H = 8 + FLYOUT_INNER_H + 8

	local function getTargetPosition()
		local cScale = getGlobalScale()
		local curVp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
		local pPosX = parentCard.Position.X.Offset
		local pPosY = parentCard.Position.Y.Offset

		if pPosX == 0 and parentCard.Position.X.Scale == 0 then pPosX = parentCard.AbsolutePosition.X end
		if pPosY == 0 and parentCard.Position.Y.Scale == 0 then pPosY = parentCard.AbsolutePosition.Y end

		local pSizeX = parentCard.Size.X.Offset
		if pSizeX <= 0 then pSizeX = 164 end

		local numHotkeys = (controlData and controlData.Hotkeys and #controlData.Hotkeys) or 0
		local totalItems = numHotkeys + 2
		local innerListH = (totalItems * 28) + ((totalItems - 1) * 2) + 6 + 7
		local targetParentH = 8 + innerListH + 8

		local tX = pPosX + (pSizeX * cScale) - 4
		if tX + (FLYOUT_W * cScale) > curVp.X - 10 then
			tX = pPosX - (FLYOUT_W * cScale) + 4
		end
		if tX < 10 then tX = 10 end

		local targetCenterY = pPosY + ((targetParentH * cScale) / 2)
		local tY = targetCenterY - ((FLYOUT_H * cScale) / 2)

		if tY < 10 then
			tY = 10
		elseif tY + (FLYOUT_H * cScale) > curVp.Y - 10 then
			tY = curVp.Y - (FLYOUT_H * cScale) - 10
		end

		return tX, tY
	end

	local targetX, targetY = getTargetPosition()
	local backdropParent = parentCard.Parent

	local shadow = Instance.new("ImageLabel")
	shadow.Name = "FlyoutShadow"
	shadow.Parent = backdropParent
	shadow.AnchorPoint = Vector2.new(0, 0)
	shadow.Position = UDim2.new(0, targetX - 9, 0, targetY - 9)
	shadow.Size = UDim2.new(0, FLYOUT_W + 18, 0, FLYOUT_H + 18)
	shadow.BackgroundTransparency = 1
	shadow.Image = mainShadowAsset
	shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
	shadow.ImageTransparency = 1
	shadow.ScaleType = Enum.ScaleType.Slice
	shadow.SliceCenter = Rect.new(45, 45, 135, 135)
	shadow.SliceScale = 0.82
	shadow.ZIndex = 289

	local sScale = Instance.new("UIScale")
	sScale.Scale = curScale
	sScale.Parent = shadow

	local flyoutCard = Instance.new("CanvasGroup")
	flyoutCard.Name = "HotkeyFlyoutMenu"
	flyoutCard.Parent = backdropParent
	flyoutCard.Size = UDim2.new(0, FLYOUT_W, 0, FLYOUT_H)
	flyoutCard.Position = UDim2.new(0, targetX, 0, targetY)
	flyoutCard.BackgroundColor3 = THEME.ModalBg
	flyoutCard.BackgroundTransparency = 0
	flyoutCard.BorderSizePixel = 0
	flyoutCard.ZIndex = 290
	flyoutCard.GroupTransparency = 1
	flyoutCard.Active = true

	local fScale = Instance.new("UIScale")
	fScale.Scale = curScale
	fScale.Parent = flyoutCard

	local fCorner = Instance.new("UICorner")
	fCorner.CornerRadius = UDim.new(0, 16)
	fCorner.Parent = flyoutCard

	local fStroke = Instance.new("UIStroke")
	fStroke.Parent = flyoutCard
	fStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	fStroke.Color = THEME.CardStroke
	fStroke.Thickness = 1.0
	fStroke.Transparency = 1

	local innerPlate = Instance.new("Frame")
	innerPlate.Name = "InnerPlate"
	innerPlate.Parent = flyoutCard
	innerPlate.Position = UDim2.new(0, 8, 0, 8)
	innerPlate.Size = UDim2.new(1, -16, 1, -16)
	innerPlate.BackgroundColor3 = THEME.ModalPlateBg
	innerPlate.BackgroundTransparency = THEME.ModalPlateTransparency
	innerPlate.BorderSizePixel = 0
	innerPlate.ZIndex = 291

	local ipCorner = Instance.new("UICorner")
	ipCorner.CornerRadius = UDim.new(0, 12)
	ipCorner.Parent = innerPlate

	local ipStroke = Instance.new("UIStroke")
	ipStroke.Parent = innerPlate
	ipStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ipStroke.Color = THEME.CardStroke
	ipStroke.Thickness = 1.0
	ipStroke.Transparency = 1

	local ipPad = Instance.new("UIPadding")
	ipPad.Parent = innerPlate
	ipPad.PaddingTop = UDim.new(0, 3)
	ipPad.PaddingBottom = UDim.new(0, 3)
	ipPad.PaddingLeft = UDim.new(0, 3)
	ipPad.PaddingRight = UDim.new(0, 3)

	local ipList = Instance.new("UIListLayout")
	ipList.Parent = innerPlate
	ipList.SortOrder = Enum.SortOrder.LayoutOrder
	ipList.Padding = UDim.new(0, 2)

	local keyRow = Instance.new("TextButton")
	keyRow.Name = "KeyRow"
	keyRow.Parent = innerPlate
	keyRow.Size = UDim2.new(1, 0, 0, 28)
	keyRow.BackgroundColor3 = THEME.RowHover
	keyRow.BackgroundTransparency = 1
	keyRow.Text = ""
	keyRow.AutoButtonColor = false
	keyRow.LayoutOrder = 1
	keyRow.Active = true
	keyRow.ZIndex = 292

	local krCorner = Instance.new("UICorner")
	krCorner.CornerRadius = UDim.new(0, 8)
	krCorner.Parent = keyRow

	local keyIcon = Instance.new("ImageLabel")
	keyIcon.Name = "Icon"
	keyIcon.Parent = keyRow
	keyIcon.Size = UDim2.new(0, 14, 0, 14)
	keyIcon.Position = UDim2.new(0, 10, 0.5, -7)
	keyIcon.BackgroundTransparency = 1
	keyIcon.Image = hkIconUnbound
	keyIcon.ImageColor3 = Color3.fromRGB(200, 205, 220)
	keyIcon.ScaleType = Enum.ScaleType.Fit
	keyIcon.ZIndex = 293

	local keyLabel = Instance.new("TextLabel")
	keyLabel.Name = "Label"
	keyLabel.Parent = keyRow
	keyLabel.Size = UDim2.new(0, 60, 1, 0)
	keyLabel.Position = UDim2.new(0, 30, 0, 0)
	keyLabel.BackgroundTransparency = 1
	keyLabel.FontFace = FONT_MUSEO_600
	keyLabel.Text = "Key"
	keyLabel.TextColor3 = Color3.fromRGB(220, 225, 240)
	keyLabel.TextSize = 13
	keyLabel.TextXAlignment = Enum.TextXAlignment.Left
	keyLabel.ZIndex = 293

	local keyBadge = Instance.new("TextLabel")
	keyBadge.Name = "KeyBadge"
	keyBadge.Parent = keyRow
	keyBadge.AnchorPoint = Vector2.new(1, 0.5)
	keyBadge.Size = UDim2.new(0, 0, 0, 22)
	keyBadge.AutomaticSize = Enum.AutomaticSize.X
	keyBadge.Position = UDim2.new(1, -8, 0.5, 0)
	keyBadge.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	keyBadge.BorderSizePixel = 0
	keyBadge.FontFace = FONT_MUSEO_600
	keyBadge.Text = (hotkeyEntry.keyName and hotkeyEntry.keyName ~= "Unbound") and hotkeyEntry.keyName or "-"
	keyBadge.TextColor3 = Color3.fromRGB(230, 235, 245)
	keyBadge.TextSize = 12
	keyBadge.TextXAlignment = Enum.TextXAlignment.Center
	keyBadge.ZIndex = 293

	local kbCorner = Instance.new("UICorner")
	kbCorner.CornerRadius = UDim.new(0, 6)
	kbCorner.Parent = keyBadge

	local kbPad = Instance.new("UIPadding")
	kbPad.Parent = keyBadge
	kbPad.PaddingLeft = UDim.new(0, 6)
	kbPad.PaddingRight = UDim.new(0, 6)

	local isListening = false
	local listenConn = nil
	local listenStartTime = 0

	local function stopListening()
		isListening = false
		task.defer(function()
			isAnyHotkeyBindingActive = false
		end)
		if listenConn then
			pcall(function() listenConn:Disconnect() end)
			listenConn = nil
		end
		keyBadge.Text = (hotkeyEntry.keyName and hotkeyEntry.keyName ~= "Unbound") and hotkeyEntry.keyName or "-"
		createTween(keyBadge, 0.15, { TextColor3 = Color3.fromRGB(230, 235, 245) })
	end

	keyRow.MouseButton1Click:Connect(function()
		if isListening then
			stopListening()
			return
		end
		isListening = true
		isAnyHotkeyBindingActive = true
		listenStartTime = tick()
		keyBadge.Text = "..."
		createTween(keyBadge, 0.15, { TextColor3 = THEME.Accent })

		if listenConn then
			pcall(function() listenConn:Disconnect() end)
			listenConn = nil
		end

		listenConn = UserInputService.InputBegan:Connect(function(input)
			if not isListening then return end

			if input.UserInputType == Enum.UserInputType.Keyboard then
				local k = input.KeyCode
				if k == Enum.KeyCode.Backspace or k == Enum.KeyCode.Delete or k == Enum.KeyCode.Escape then
					hotkeyEntry.key = nil
					hotkeyEntry.keyName = "Unbound"
				elseif k ~= Enum.KeyCode.Unknown then
					hotkeyEntry.key = k
					hotkeyEntry.keyName = k.Name
				end
				stopListening()
				if onFlyoutUpdate then onFlyoutUpdate(hotkeyEntry) end
			elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
				if tick() - listenStartTime >= 0.12 then
					hotkeyEntry.key = Enum.UserInputType.MouseButton1
					hotkeyEntry.keyName = "M1"
					stopListening()
					if onFlyoutUpdate then onFlyoutUpdate(hotkeyEntry) end
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
				hotkeyEntry.key = Enum.UserInputType.MouseButton2
				hotkeyEntry.keyName = "M2"
				stopListening()
				if onFlyoutUpdate then onFlyoutUpdate(hotkeyEntry) end
			elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
				hotkeyEntry.key = Enum.UserInputType.MouseButton3
				hotkeyEntry.keyName = "M3"
				stopListening()
				if onFlyoutUpdate then onFlyoutUpdate(hotkeyEntry) end
			end
		end)
	end)

	keyRow.MouseEnter:Connect(function() createTween(keyRow, 0.18, { BackgroundTransparency = 0.30 }) end)
	keyRow.MouseLeave:Connect(function() createTween(keyRow, 0.18, { BackgroundTransparency = 1 }) end)

	local modeRow = Instance.new("TextButton")
	modeRow.Name = "ModeRow"
	modeRow.Parent = innerPlate
	modeRow.Size = UDim2.new(1, 0, 0, 28)
	modeRow.BackgroundColor3 = THEME.RowHover
	modeRow.BackgroundTransparency = 1
	modeRow.Text = ""
	modeRow.AutoButtonColor = false
	modeRow.LayoutOrder = 2
	modeRow.Active = true
	modeRow.ZIndex = 292

	local mrCorner = Instance.new("UICorner")
	mrCorner.CornerRadius = UDim.new(0, 8)
	mrCorner.Parent = modeRow

	local modeIcon = Instance.new("ImageLabel")
	modeIcon.Name = "Icon"
	modeIcon.Parent = modeRow
	modeIcon.Size = UDim2.new(0, 14, 0, 14)
	modeIcon.Position = UDim2.new(0, 10, 0.5, -7)
	modeIcon.BackgroundTransparency = 1
	modeIcon.Image = hkIconMode
	modeIcon.ImageColor3 = Color3.fromRGB(200, 205, 220)
	modeIcon.ScaleType = Enum.ScaleType.Fit
	modeIcon.ZIndex = 293

	local modeLabel = Instance.new("TextLabel")
	modeLabel.Name = "Label"
	modeLabel.Parent = modeRow
	modeLabel.Size = UDim2.new(0, 50, 1, 0)
	modeLabel.Position = UDim2.new(0, 30, 0, 0)
	modeLabel.BackgroundTransparency = 1
	modeLabel.FontFace = FONT_MUSEO_600
	modeLabel.Text = "Mode"
	modeLabel.TextColor3 = Color3.fromRGB(220, 225, 240)
	modeLabel.TextSize = 13
	modeLabel.TextXAlignment = Enum.TextXAlignment.Left
	modeLabel.ZIndex = 293

	local function calcModeBadgeWidth(modeStr)
		local textW = (modeStr == "Toggle") and 40 or 28
		pcall(function()
			textW = TextService:GetTextSize(modeStr, 13, Enum.Font.GothamBold, Vector2.new(1000, 22)).X
		end)
		return 5 + 16 + 5 + math.ceil(textW) + 6
	end

	local initialMode = hotkeyEntry.mode or "Toggle"
	local curModeColor = (initialMode == "Hold") and Color3.fromRGB(255, 175, 75) or THEME.Accent
	local initialModeWidth = calcModeBadgeWidth(initialMode)

	local modeBadge = Instance.new("Frame")
	modeBadge.Name = "ModeBadge"
	modeBadge.Parent = modeRow
	modeBadge.AnchorPoint = Vector2.new(1, 0.5)
	modeBadge.Size = UDim2.new(0, initialModeWidth, 0, 22)
	modeBadge.Position = UDim2.new(1, -8, 0.5, 0)
	modeBadge.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	modeBadge.BorderSizePixel = 0
	modeBadge.ClipsDescendants = true
	modeBadge.ZIndex = 293

	local mbCorner = Instance.new("UICorner")
	mbCorner.CornerRadius = UDim.new(0, 6)
	mbCorner.Parent = modeBadge

	local mbPad = Instance.new("UIPadding")
	mbPad.Parent = modeBadge
	mbPad.PaddingLeft = UDim.new(0, 5)
	mbPad.PaddingRight = UDim.new(0, 6)

	local mbList = Instance.new("UIListLayout")
	mbList.Parent = modeBadge
	mbList.FillDirection = Enum.FillDirection.Horizontal
	mbList.VerticalAlignment = Enum.VerticalAlignment.Center
	mbList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	mbList.SortOrder = Enum.SortOrder.LayoutOrder
	mbList.Padding = UDim.new(0, 5)

	local modeTogglePill = Instance.new("Frame")
	modeTogglePill.Name = "TogglePill"
	modeTogglePill.Parent = modeBadge
	modeTogglePill.Size = UDim2.new(0, 16, 0, 10)
	modeTogglePill.BackgroundColor3 = curModeColor
	modeTogglePill.BorderSizePixel = 0
	modeTogglePill.ClipsDescendants = false
	modeTogglePill.ZIndex = 294

	local mtpCorner = Instance.new("UICorner")
	mtpCorner.CornerRadius = UDim.new(0, 5)
	mtpCorner.Parent = modeTogglePill

	local mtpDot = Instance.new("Frame")
	mtpDot.Name = "Dot"
	mtpDot.Parent = modeTogglePill
	mtpDot.AnchorPoint = Vector2.new(0.5, 0.5)
	mtpDot.Position = (initialMode == "Hold") and UDim2.new(0, 5, 0.5, 0) or UDim2.new(1, -5, 0.5, 0)
	mtpDot.Size = UDim2.new(0, 4, 0, 4)
	mtpDot.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	mtpDot.BorderSizePixel = 0
	mtpDot.ZIndex = 295

	local mtdCorner = Instance.new("UICorner")
	mtdCorner.CornerRadius = UDim.new(0, 2)
	mtdCorner.Parent = mtpDot

	local modeBadgeText = Instance.new("TextLabel")
	modeBadgeText.Name = "Text"
	modeBadgeText.Parent = modeBadge
	modeBadgeText.Size = UDim2.new(0, 0, 1, 0)
	modeBadgeText.AutomaticSize = Enum.AutomaticSize.X
	modeBadgeText.BackgroundTransparency = 1
	modeBadgeText.FontFace = FONT_MUSEO_600
	modeBadgeText.Text = initialMode
	modeBadgeText.TextColor3 = curModeColor
	modeBadgeText.TextSize = 13
	modeBadgeText.ZIndex = 294

	modeRow.MouseButton1Click:Connect(function()
		hotkeyEntry.mode = (hotkeyEntry.mode == "Toggle") and "Hold" or "Toggle"
		local newMode = hotkeyEntry.mode
		local newModeColor = (newMode == "Hold") and Color3.fromRGB(255, 175, 75) or THEME.Accent
		local newTargetWidth = calcModeBadgeWidth(newMode)
		local newDotPos = (newMode == "Hold") and UDim2.new(0, 5, 0.5, 0) or UDim2.new(1, -5, 0.5, 0)

		createTween(modeBadge, 0.20, { Size = UDim2.new(0, newTargetWidth, 0, 22) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

		createTween(modeTogglePill, 0.20, { BackgroundColor3 = newModeColor }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		createTween(mtpDot, 0.20, { Position = newDotPos }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

		local fadeOut = createTween(modeBadgeText, 0.08, { TextTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		if fadeOut then
			fadeOut.Completed:Connect(function()
				modeBadgeText.Text = newMode
				modeBadgeText.TextColor3 = newModeColor
				createTween(modeBadgeText, 0.12, { TextTransparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			end)
		else
			modeBadgeText.Text = newMode
			modeBadgeText.TextColor3 = newModeColor
		end

		if onFlyoutUpdate then onFlyoutUpdate(hotkeyEntry) end
	end)

	modeRow.MouseEnter:Connect(function() createTween(modeRow, 0.18, { BackgroundTransparency = 0.30 }) end)
	modeRow.MouseLeave:Connect(function() createTween(modeRow, 0.18, { BackgroundTransparency = 1 }) end)

	flyoutCard.InputBegan:Connect(function() end)

	local function createMiniToggle(parent, initialState, onToggleChanged)
		local toggleBtn = Instance.new("TextButton")
		toggleBtn.Name = "MiniToggle"
		toggleBtn.Parent = parent
		toggleBtn.AnchorPoint = Vector2.new(1, 0.5)
		toggleBtn.Position = UDim2.new(1, -8, 0.5, 0)
		toggleBtn.Size = UDim2.new(0, 24, 0, 14)
		toggleBtn.BackgroundColor3 = initialState and THEME.ToggleActive or THEME.ToggleOff
		toggleBtn.BorderSizePixel = 0
		toggleBtn.Text = ""
		toggleBtn.AutoButtonColor = false
		toggleBtn.ZIndex = 293

		local tgCorner = Instance.new("UICorner")
		tgCorner.CornerRadius = UDim.new(1, 0)
		tgCorner.Parent = toggleBtn

		local knob = Instance.new("Frame")
		knob.Name = "Knob"
		knob.Parent = toggleBtn
		knob.AnchorPoint = Vector2.new(0, 0.5)
		knob.Size = UDim2.new(0, 10, 0, 10)
		knob.Position = initialState and UDim2.new(0, 12, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
		knob.BackgroundColor3 = initialState and THEME.KnobOn or THEME.KnobOff
		knob.BorderSizePixel = 0
		knob.ZIndex = 294

		local kCorner = Instance.new("UICorner")
		kCorner.CornerRadius = UDim.new(1, 0)
		kCorner.Parent = knob

		local curState = initialState

		local function updateVisual(anim)
			local targetPos = curState and UDim2.new(0, 12, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
			local targetBg = curState and THEME.ToggleActive or THEME.ToggleOff
			local targetKnob = curState and THEME.KnobOn or THEME.KnobOff
			if anim then
				createTween(knob, 0.20, { Position = targetPos, BackgroundColor3 = targetKnob }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				createTween(toggleBtn, 0.20, { BackgroundColor3 = targetBg }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			else
				knob.Position = targetPos
				knob.BackgroundColor3 = targetKnob
				toggleBtn.BackgroundColor3 = targetBg
			end
		end

		local function toggle()
			curState = not curState
			updateVisual(true)
			if onToggleChanged then
				onToggleChanged(curState)
			end
		end

		toggleBtn.MouseButton1Click:Connect(toggle)
		return {
			Frame = toggleBtn,
			Set = function(v, anim)
				curState = (v == true)
				updateVisual(anim == true)
			end,
			Get = function() return curState end,
			Toggle = toggle,
		}
	end

	local fDivHolder1 = Instance.new("Frame")
	fDivHolder1.Name = "FlyoutDivider1"
	fDivHolder1.Parent = innerPlate
	fDivHolder1.Size = UDim2.new(1, 0, 0, 7)
	fDivHolder1.BackgroundTransparency = 1
	fDivHolder1.LayoutOrder = 3
	fDivHolder1.ZIndex = 292

	local fDivLine1 = Instance.new("Frame")
	fDivLine1.Name = "Line"
	fDivLine1.Parent = fDivHolder1
	fDivLine1.AnchorPoint = Vector2.new(0.5, 0.5)
	fDivLine1.Position = UDim2.new(0.5, 0, 0.5, 0)
	fDivLine1.Size = UDim2.new(1, -20, 0, 1)
	fDivLine1.BackgroundColor3 = Color3.fromRGB(30, 34, 46)
	fDivLine1.BackgroundTransparency = 0.50
	fDivLine1.BorderSizePixel = 0
	fDivLine1.ZIndex = 292

	local valueRow = Instance.new("TextButton")
	valueRow.Name = "ValueRow"
	valueRow.Parent = innerPlate
	valueRow.Size = UDim2.new(1, 0, 0, 28)
	valueRow.BackgroundColor3 = THEME.RowHover
	valueRow.BackgroundTransparency = 1
	valueRow.Text = ""
	valueRow.AutoButtonColor = false
	valueRow.LayoutOrder = 4
	valueRow.Active = true
	valueRow.ZIndex = 292

	local vrCorner = Instance.new("UICorner")
	vrCorner.CornerRadius = UDim.new(0, 8)
	vrCorner.Parent = valueRow

	local valueIcon = Instance.new("ImageLabel")
	valueIcon.Name = "Icon"
	valueIcon.Parent = valueRow
	valueIcon.Size = UDim2.new(0, 14, 0, 14)
	valueIcon.Position = UDim2.new(0, 10, 0.5, -7)
	valueIcon.BackgroundTransparency = 1
	valueIcon.Image = hkIconValue
	valueIcon.ImageColor3 = Color3.fromRGB(200, 205, 220)
	valueIcon.ScaleType = Enum.ScaleType.Fit
	valueIcon.ZIndex = 293

	local valueLabel = Instance.new("TextLabel")
	valueLabel.Name = "Label"
	valueLabel.Parent = valueRow
	valueLabel.Size = UDim2.new(0, 60, 1, 0)
	valueLabel.Position = UDim2.new(0, 30, 0, 0)
	valueLabel.BackgroundTransparency = 1
	valueLabel.FontFace = FONT_MUSEO_600
	valueLabel.Text = "Value"
	valueLabel.TextColor3 = Color3.fromRGB(220, 225, 240)
	valueLabel.TextSize = 13
	valueLabel.TextXAlignment = Enum.TextXAlignment.Left
	valueLabel.ZIndex = 293

	local curVal = false
	if controlData.GetCurrentValue then
		local ok, v = pcall(controlData.GetCurrentValue)
		if ok then
			if typeof(v) == "boolean" then curVal = v
			elseif typeof(v) == "table" and v.Enabled ~= nil then curVal = (v.Enabled == true) end
		end
	end

	local valueToggle = createMiniToggle(valueRow, curVal, function(newV)
		if controlData.SetCurrentValue then
			pcall(function() controlData.SetCurrentValue(newV, true) end)
		elseif hotkeyEntry.toggleFn then
			pcall(hotkeyEntry.toggleFn)
		end
		syncControlHotkeyHUD(controlData)
		if onFlyoutUpdate then onFlyoutUpdate(hotkeyEntry) end
	end)

	valueRow.MouseButton1Click:Connect(function()
		valueToggle.Toggle()
	end)

	valueRow.MouseEnter:Connect(function() createTween(valueRow, 0.18, { BackgroundTransparency = 0.30 }) end)
	valueRow.MouseLeave:Connect(function() createTween(valueRow, 0.18, { BackgroundTransparency = 1 }) end)

	local visibleRow = Instance.new("TextButton")
	visibleRow.Name = "VisibleRow"
	visibleRow.Parent = innerPlate
	visibleRow.Size = UDim2.new(1, 0, 0, 28)
	visibleRow.BackgroundColor3 = THEME.RowHover
	visibleRow.BackgroundTransparency = 1
	visibleRow.Text = ""
	visibleRow.AutoButtonColor = false
	visibleRow.LayoutOrder = 5
	visibleRow.Active = true
	visibleRow.ZIndex = 292

	local visrCorner = Instance.new("UICorner")
	visrCorner.CornerRadius = UDim.new(0, 8)
	visrCorner.Parent = visibleRow

	local visibleIcon = Instance.new("ImageLabel")
	visibleIcon.Name = "Icon"
	visibleIcon.Parent = visibleRow
	visibleIcon.Size = UDim2.new(0, 14, 0, 14)
	visibleIcon.Position = UDim2.new(0, 10, 0.5, -7)
	visibleIcon.BackgroundTransparency = 1
	visibleIcon.Image = hkIconVisible
	visibleIcon.ImageColor3 = Color3.fromRGB(200, 205, 220)
	visibleIcon.ScaleType = Enum.ScaleType.Fit
	visibleIcon.ZIndex = 293

	local visibleLabel = Instance.new("TextLabel")
	visibleLabel.Name = "Label"
	visibleLabel.Parent = visibleRow
	visibleLabel.Size = UDim2.new(0, 60, 1, 0)
	visibleLabel.Position = UDim2.new(0, 30, 0, 0)
	visibleLabel.BackgroundTransparency = 1
	visibleLabel.FontFace = FONT_MUSEO_600
	visibleLabel.Text = "Visible"
	visibleLabel.TextColor3 = Color3.fromRGB(220, 225, 240)
	visibleLabel.TextSize = 13
	visibleLabel.TextXAlignment = Enum.TextXAlignment.Left
	visibleLabel.ZIndex = 293

	local curVis = (hotkeyEntry.visible ~= false)
	local visibleToggle = createMiniToggle(visibleRow, curVis, function(newV)
		hotkeyEntry.visible = newV
		syncControlHotkeyHUD(controlData)
		if onFlyoutUpdate then onFlyoutUpdate(hotkeyEntry) end
	end)

	visibleRow.MouseButton1Click:Connect(function()
		visibleToggle.Toggle()
	end)

	visibleRow.MouseEnter:Connect(function() createTween(visibleRow, 0.18, { BackgroundTransparency = 0.30 }) end)
	visibleRow.MouseLeave:Connect(function() createTween(visibleRow, 0.18, { BackgroundTransparency = 1 }) end)

	local fDivHolder2 = Instance.new("Frame")
	fDivHolder2.Name = "FlyoutDivider2"
	fDivHolder2.Parent = innerPlate
	fDivHolder2.Size = UDim2.new(1, 0, 0, 7)
	fDivHolder2.BackgroundTransparency = 1
	fDivHolder2.LayoutOrder = 6
	fDivHolder2.ZIndex = 292

	local fDivLine2 = Instance.new("Frame")
	fDivLine2.Name = "Line"
	fDivLine2.Parent = fDivHolder2
	fDivLine2.AnchorPoint = Vector2.new(0.5, 0.5)
	fDivLine2.Position = UDim2.new(0.5, 0, 0.5, 0)
	fDivLine2.Size = UDim2.new(1, -20, 0, 1)
	fDivLine2.BackgroundColor3 = Color3.fromRGB(30, 34, 46)
	fDivLine2.BackgroundTransparency = 0.50
	fDivLine2.BorderSizePixel = 0
	fDivLine2.ZIndex = 292

	local delRow = Instance.new("TextButton")
	delRow.Name = "DeleteRow"
	delRow.Parent = innerPlate
	delRow.Size = UDim2.new(1, 0, 0, 28)
	delRow.BackgroundColor3 = Color3.fromRGB(40, 20, 24)
	delRow.BackgroundTransparency = 1
	delRow.Text = ""
	delRow.AutoButtonColor = false
	delRow.LayoutOrder = 7
	delRow.Active = true
	delRow.ZIndex = 292

	local drCorner = Instance.new("UICorner")
	drCorner.CornerRadius = UDim.new(0, 8)
	drCorner.Parent = delRow

	local delIcon = Instance.new("ImageLabel")
	delIcon.Name = "Icon"
	delIcon.Parent = delRow
	delIcon.Size = UDim2.new(0, 14, 0, 14)
	delIcon.Position = UDim2.new(0, 10, 0.5, -7)
	delIcon.BackgroundTransparency = 1
	delIcon.Image = getCustomIcon("Delete")
	delIcon.ImageColor3 = Color3.fromRGB(255, 85, 85)
	delIcon.ScaleType = Enum.ScaleType.Fit
	delIcon.ZIndex = 293

	local delLabel = Instance.new("TextLabel")
	delLabel.Name = "Label"
	delLabel.Parent = delRow
	delLabel.Size = UDim2.new(1, -40, 1, 0)
	delLabel.Position = UDim2.new(0, 30, 0, 0)
	delLabel.BackgroundTransparency = 1
	delLabel.FontFace = FONT_MUSEO_600
	delLabel.Text = "Delete"
	delLabel.TextColor3 = Color3.fromRGB(255, 85, 85)
	delLabel.TextSize = 13
	delLabel.TextXAlignment = Enum.TextXAlignment.Left
	delLabel.ZIndex = 293

	delRow.MouseButton1Click:Connect(function()
		closeActiveFlyoutMenu()
		if onFlyoutDelete then onFlyoutDelete(hotkeyEntry) end
	end)

	delRow.MouseEnter:Connect(function() createTween(delRow, 0.18, { BackgroundTransparency = 0.30 }) end)
	delRow.MouseLeave:Connect(function() createTween(delRow, 0.18, { BackgroundTransparency = 1 }) end)

	createTween(shadow, 0.18, { ImageTransparency = 0.20 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	createTween(flyoutCard, 0.18, { GroupTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	createTween(fStroke, 0.18, { Transparency = THEME.CardStrokeTransparency }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	createTween(ipStroke, 0.18, { Transparency = THEME.CardStrokeTransparency }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

	local function repositionFlyout(animate)
		if not flyoutCard or not flyoutCard.Parent or not shadow or not shadow.Parent then return end
		local newX, newY = getTargetPosition()
		local cardTargetPos = UDim2.new(0, newX, 0, newY)
		local shadowTargetPos = UDim2.new(0, newX - 9, 0, newY - 9)
		if animate then
			createTween(flyoutCard, 0.24, { Position = cardTargetPos }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			createTween(shadow, 0.24, { Position = shadowTargetPos }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		else
			flyoutCard.Position = cardTargetPos
			shadow.Position = shadowTargetPos
		end
	end

	activeHotkeyFlyout = flyoutCard
	activeHotkeyFlyoutScale = fScale
	activeHotkeyFlyoutShadow = shadow
	activeHotkeyFlyoutShadowScale = sScale
	activeHotkeyFlyoutStroke = fStroke
	activeHotkeyFlyoutIpStroke = ipStroke
	activeHotkeyFlyoutReposition = repositionFlyout
end

openHotkeyContextMenu = function(sourceButton, controlData)
	closeActiveHotkeyMenus()

	local curScale = getGlobalScale()
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)

	local baseHotkeys = controlData.Hotkeys or {}
	controlData.Hotkeys = baseHotkeys

	local rootScreenGui = sourceButton:FindFirstAncestorOfClass("ScreenGui") or CoreGui

	local backdrop = Instance.new("TextButton")
	backdrop.Name = "HotkeyBackdrop"
	backdrop.Parent = rootScreenGui
	backdrop.BackgroundTransparency = 1
	backdrop.Size = UDim2.new(1, 0, 1, 0)
	backdrop.Position = UDim2.new(0, 0, 0, 0)
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Active = true
	backdrop.Modal = true
	backdrop.ZIndex = 280

	local mainAncestor = sourceButton:FindFirstAncestor("MainFrame") or sourceButton:FindFirstAncestor("FadeGroup") or sourceButton:FindFirstAncestorOfClass("CanvasGroup") or sourceButton:FindFirstAncestorOfClass("Frame")
	if mainAncestor then
		local ancConn = nil
		ancConn = mainAncestor:GetPropertyChangedSignal("Visible"):Connect(function()
			if not mainAncestor.Visible then
				closeActiveHotkeyMenus()
				if ancConn then ancConn:Disconnect() ancConn = nil end
			end
		end)
	end
	if rootScreenGui and rootScreenGui:IsA("ScreenGui") then
		local guiConn = nil
		guiConn = rootScreenGui:GetPropertyChangedSignal("Enabled"):Connect(function()
			if not rootScreenGui.Enabled then
				closeActiveHotkeyMenus()
				if guiConn then guiConn:Disconnect() guiConn = nil end
			end
		end)
	end

	local MENU_W = 164
	local ITEM_H = 28

	local shadow = Instance.new("ImageLabel")
	shadow.Name = "ContextMenuShadow"
	shadow.Parent = backdrop
	shadow.AnchorPoint = Vector2.new(0, 0)
	shadow.BackgroundTransparency = 1
	shadow.Image = mainShadowAsset
	shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
	shadow.ImageTransparency = 1
	shadow.ScaleType = Enum.ScaleType.Slice
	shadow.SliceCenter = Rect.new(45, 45, 135, 135)
	shadow.SliceScale = 0.82
	shadow.ZIndex = 284

	local sScale = Instance.new("UIScale")
	sScale.Scale = curScale
	sScale.Parent = shadow

	local contextCard = Instance.new("CanvasGroup")
	contextCard.Name = "HotkeyContextMenu"
	contextCard.Parent = backdrop
	contextCard.BackgroundColor3 = THEME.ModalBg
	contextCard.BackgroundTransparency = 0
	contextCard.BorderSizePixel = 0
	contextCard.ZIndex = 285
	contextCard.GroupTransparency = 1
	contextCard.Active = true

	local cScale = Instance.new("UIScale")
	cScale.Scale = curScale
	cScale.Parent = contextCard

	local cCorner = Instance.new("UICorner")
	cCorner.CornerRadius = UDim.new(0, 16)
	cCorner.Parent = contextCard

	local cStroke = Instance.new("UIStroke")
	cStroke.Parent = contextCard
	cStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	cStroke.Color = THEME.CardStroke
	cStroke.Thickness = 1.0
	cStroke.Transparency = 1

	local innerPlate = Instance.new("Frame")
	innerPlate.Name = "InnerPlate"
	innerPlate.Parent = contextCard
	innerPlate.Position = UDim2.new(0, 8, 0, 8)
	innerPlate.Size = UDim2.new(1, -16, 1, -16)
	innerPlate.BackgroundColor3 = THEME.ModalPlateBg
	innerPlate.BackgroundTransparency = THEME.ModalPlateTransparency
	innerPlate.BorderSizePixel = 0
	innerPlate.ClipsDescendants = true
	innerPlate.ZIndex = 286

	local ipCorner = Instance.new("UICorner")
	ipCorner.CornerRadius = UDim.new(0, 12)
	ipCorner.Parent = innerPlate

	local ipStroke = Instance.new("UIStroke")
	ipStroke.Parent = innerPlate
	ipStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ipStroke.Color = THEME.CardStroke
	ipStroke.Thickness = 1.0
	ipStroke.Transparency = 1

	local ipPad = Instance.new("UIPadding")
	ipPad.Parent = innerPlate
	ipPad.PaddingTop = UDim.new(0, 3)
	ipPad.PaddingBottom = UDim.new(0, 3)
	ipPad.PaddingLeft = UDim.new(0, 3)
	ipPad.PaddingRight = UDim.new(0, 3)

	local ipList = Instance.new("UIListLayout")
	ipList.Parent = innerPlate
	ipList.SortOrder = Enum.SortOrder.LayoutOrder
	ipList.Padding = UDim.new(0, 2)

	local isFirstLayout = true
	local initialTargetX = nil
	local initialTargetY = nil

	local function recalculateRootHeight(animate)
		local totalItems = #controlData.Hotkeys + 2
		local innerListH = (totalItems * ITEM_H) + ((totalItems - 1) * 2) + 6 + 7
		local totalH = 8 + innerListH + 8

		if initialTargetX == nil or initialTargetY == nil then
			local toggleObj = sourceButton:FindFirstChild("Toggle", true) or sourceButton:FindFirstChild("ControlsHolder") or sourceButton
			local tPos = toggleObj.AbsolutePosition
			local tSize = toggleObj.AbsoluteSize

			local targetX = tPos.X + tSize.X - 10
			if targetX + (MENU_W * curScale) > vp.X - 10 then
				targetX = tPos.X - (MENU_W * curScale) + 6
			end
			if targetX < 10 then targetX = 10 end

			local targetY = tPos.Y + tSize.Y - 2
			if targetY + (totalH * curScale) > vp.Y - 10 then
				targetY = tPos.Y - (totalH * curScale) - 2
			end
			if targetY < 10 then targetY = 10 end

			initialTargetX = targetX
			initialTargetY = targetY
		end

		local targetCardSize = UDim2.new(0, MENU_W, 0, totalH)
		local targetCardPos = UDim2.new(0, initialTargetX, 0, initialTargetY)
		local targetShadowSize = UDim2.new(0, MENU_W + 18, 0, totalH + 18)
		local targetShadowPos = UDim2.new(0, initialTargetX - 9, 0, initialTargetY - 9)

		if animate and not isFirstLayout then
			createTween(contextCard, 0.24, { Size = targetCardSize, Position = targetCardPos }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			createTween(shadow, 0.24, { Size = targetShadowSize, Position = targetShadowPos }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		else
			contextCard.Size = targetCardSize
			contextCard.Position = targetCardPos
			shadow.Size = targetShadowSize
			shadow.Position = targetShadowPos
		end

		if activeHotkeyFlyout and activeHotkeyFlyoutReposition then
			activeHotkeyFlyoutReposition(animate and not isFirstLayout)
		end
		isFirstLayout = false
	end

	local renderContextItems = nil

	local function onHotkeyUpdated(hk)
		hk.controlData = controlData
		local resolvedName = controlData.DisplayName or controlData.Name or "Toggle"
		if (tostring(resolvedName):lower() == "enabled" or tostring(resolvedName):lower() == "enable") and controlData.CardTitle and controlData.CardTitle ~= "" and controlData.CardTitle ~= "MODULE" then
			resolvedName = formatTitleCase(controlData.CardTitle)
		end
		hk.displayName = resolvedName
		hk.controlName = resolvedName
		if controlData.CacheKey then
			hk.toggleFn = createSubMenuToggleFn(controlData.CacheKey, controlData.Name or "Toggle")
			hk.setValFn = createSubMenuSetValFn(controlData.CacheKey, controlData.Name or "Toggle")
		else
			hk.toggleFn = function()
				if controlData.SetCurrentValue and controlData.GetCurrentValue then
					local cur = controlData.GetCurrentValue()
					controlData.SetCurrentValue(not cur, true)
				end
			end
			hk.setValFn = function(v)
				if controlData.SetCurrentValue then
					controlData.SetCurrentValue(v, true)
				end
			end
		end
		if hk.key or (hk.keyName and hk.keyName ~= "Unbound") then
			registerGlobalHotkey(hk)
		end
		syncControlHotkeyHUD(controlData)
		if controlData.RefreshBadges then
			pcall(controlData.RefreshBadges)
		end
		renderContextItems(false)
	end

	local function onHotkeyDeleted(hk)
		for i = #controlData.Hotkeys, 1, -1 do
			if controlData.Hotkeys[i] == hk or controlData.Hotkeys[i].id == hk.id then
				table.remove(controlData.Hotkeys, i)
			end
		end
		unregisterGlobalHotkey(hk)
		syncControlHotkeyHUD(controlData)
		if controlData.RefreshBadges then
			pcall(controlData.RefreshBadges)
		end
		renderContextItems(true)
	end

	renderContextItems = function(animateResize, newHkId)
		for _, child in ipairs(innerPlate:GetChildren()) do
			if child:IsA("TextButton") or (child:IsA("Frame") and child.Name == "ContextDivider") then
				child:Destroy()
			end
		end

		recalculateRootHeight(animateResize == true)

		for idx, hk in ipairs(controlData.Hotkeys) do
			local isNewItem = (newHkId ~= nil and hk.id == newHkId)
			local hkRow = Instance.new("TextButton")
			hkRow.Name = "HotkeyRow_" .. tostring(idx)
			hkRow.Parent = innerPlate
			hkRow.Size = isNewItem and UDim2.new(1, 0, 0, 0) or UDim2.new(1, 0, 0, ITEM_H)
			hkRow.ClipsDescendants = true
			hkRow.BackgroundColor3 = THEME.RowHover
			hkRow.BackgroundTransparency = 1
			hkRow.Text = ""
			hkRow.AutoButtonColor = false
			hkRow.LayoutOrder = idx
			hkRow.Active = true
			hkRow.ZIndex = 287

			local hkrCorner = Instance.new("UICorner")
			hkrCorner.CornerRadius = UDim.new(0, 8)
			hkrCorner.Parent = hkRow

			local hkIcon = Instance.new("ImageLabel")
			hkIcon.Name = "Icon"
			hkIcon.Parent = hkRow
			hkIcon.Size = UDim2.new(0, 14, 0, 14)
			hkIcon.Position = UDim2.new(0, 10, 0.5, -7)
			hkIcon.BackgroundTransparency = 1
			hkIcon.Image = hkIconUnbound
			hkIcon.ImageColor3 = Color3.fromRGB(200, 205, 220)
			hkIcon.ImageTransparency = isNewItem and 1 or 0
			hkIcon.ScaleType = Enum.ScaleType.Fit
			hkIcon.ZIndex = 288

			local hkLabel = Instance.new("TextLabel")
			hkLabel.Name = "Label"
			hkLabel.Parent = hkRow
			hkLabel.Size = UDim2.new(1, -52, 1, 0)
			hkLabel.Position = UDim2.new(0, 30, 0, 0)
			hkLabel.BackgroundTransparency = 1
			hkLabel.FontFace = FONT_MUSEO_600
			local displayText = "Unbound"
			if hk.keyName and hk.keyName ~= "Unbound" and hk.keyName ~= "" and hk.keyName ~= "-" then
				local modeStr = hk.mode or "Toggle"
				displayText = string.format('%s "%s"', modeStr, hk.keyName)
			end
			hkLabel.Text = displayText
			hkLabel.TextColor3 = Color3.fromRGB(220, 225, 240)
			hkLabel.TextTransparency = isNewItem and 1 or 0
			hkLabel.TextSize = 13
			hkLabel.TextXAlignment = Enum.TextXAlignment.Left
			hkLabel.ZIndex = 288

			local hkArrow = Instance.new("ImageLabel")
			hkArrow.Name = "Chevron"
			hkArrow.Parent = hkRow
			hkArrow.AnchorPoint = Vector2.new(1, 0.5)
			hkArrow.Position = UDim2.new(1, -10, 0.5, 0)
			hkArrow.Size = UDim2.new(0, 9, 0, 9)
			hkArrow.BackgroundTransparency = 1
			hkArrow.Image = "rbxassetid://" .. tostring(PROFILE_ARROW_IMAGE_ID)
			hkArrow.Rotation = 0
			hkArrow.ImageColor3 = Color3.fromRGB(140, 145, 160)
			hkArrow.ImageTransparency = isNewItem and 1 or 0
			hkArrow.ScaleType = Enum.ScaleType.Fit
			hkArrow.ZIndex = 288

			if isNewItem then
				createTween(hkRow, 0.24, { Size = UDim2.new(1, 0, 0, ITEM_H) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				createTween(hkIcon, 0.24, { ImageTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				createTween(hkLabel, 0.24, { TextTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				createTween(hkArrow, 0.24, { ImageTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			end

			hkRow.MouseButton1Click:Connect(function()
				openHotkeyFlyout(contextCard, hk, controlData, onHotkeyUpdated, onHotkeyDeleted)
			end)

			hkRow.MouseEnter:Connect(function()
				createTween(hkRow, 0.18, { BackgroundTransparency = 0.30 })
				createTween(hkArrow, 0.18, { ImageColor3 = Color3.fromRGB(220, 225, 240) })
			end)
			hkRow.MouseLeave:Connect(function()
				createTween(hkRow, 0.18, { BackgroundTransparency = 1 })
				createTween(hkArrow, 0.18, { ImageColor3 = Color3.fromRGB(140, 145, 160) })
			end)
		end

		local newHkRow = Instance.new("TextButton")
		newHkRow.Name = "NewHotkeyRow"
		newHkRow.Parent = innerPlate
		newHkRow.Size = UDim2.new(1, 0, 0, ITEM_H)
		newHkRow.BackgroundColor3 = THEME.RowHover
		newHkRow.BackgroundTransparency = 1
		newHkRow.Text = ""
		newHkRow.AutoButtonColor = false
		newHkRow.LayoutOrder = 100
		newHkRow.Active = true
		newHkRow.ZIndex = 287

		local nhCorner = Instance.new("UICorner")
		nhCorner.CornerRadius = UDim.new(0, 8)
		nhCorner.Parent = newHkRow

		local nhIcon = Instance.new("ImageLabel")
		nhIcon.Name = "Icon"
		nhIcon.Parent = newHkRow
		nhIcon.Size = UDim2.new(0, 14, 0, 14)
		nhIcon.Position = UDim2.new(0, 10, 0.5, -7)
		nhIcon.BackgroundTransparency = 1
		nhIcon.Image = hkIconCreate
		nhIcon.ImageColor3 = Color3.fromRGB(190, 195, 210)
		nhIcon.ScaleType = Enum.ScaleType.Fit
		nhIcon.ZIndex = 288

		local nhLabel = Instance.new("TextLabel")
		nhLabel.Name = "Label"
		nhLabel.Parent = newHkRow
		nhLabel.Size = UDim2.new(1, -40, 1, 0)
		nhLabel.Position = UDim2.new(0, 30, 0, 0)
		nhLabel.BackgroundTransparency = 1
		nhLabel.FontFace = FONT_MUSEO_600
		nhLabel.Text = "New Hotkey"
		nhLabel.TextColor3 = Color3.fromRGB(190, 195, 210)
		nhLabel.TextSize = 13
		nhLabel.TextXAlignment = Enum.TextXAlignment.Left
		nhLabel.ZIndex = 288

		newHkRow.MouseButton1Click:Connect(function()
			local resolvedName = controlData.DisplayName or controlData.Name or "Toggle"
			if (tostring(resolvedName):lower() == "enabled" or tostring(resolvedName):lower() == "enable") and controlData.CardTitle and controlData.CardTitle ~= "" and controlData.CardTitle ~= "MODULE" then
				resolvedName = formatTitleCase(controlData.CardTitle)
			end
			local newHk
			if controlData.CacheKey then
				newHk = {
					id = tick(),
					controlName = resolvedName,
					displayName = resolvedName,
					controlData = controlData,
					key = nil,
					keyName = "Unbound",
					mode = "Toggle",
					toggleFn = createSubMenuToggleFn(controlData.CacheKey, controlData.Name or "Toggle"),
					setValFn = createSubMenuSetValFn(controlData.CacheKey, controlData.Name or "Toggle"),
				}
			else
				newHk = {
					id = tick(),
					controlName = resolvedName,
					displayName = resolvedName,
					controlData = controlData,
					key = nil,
					keyName = "Unbound",
					mode = "Toggle",
					toggleFn = function()
						if controlData.SetCurrentValue and controlData.GetCurrentValue then
							local cur = controlData.GetCurrentValue()
							controlData.SetCurrentValue(not cur, true)
						end
					end,
					setValFn = function(v)
						if controlData.SetCurrentValue then
							controlData.SetCurrentValue(v, true)
						end
					end,
				}
			end
			table.insert(controlData.Hotkeys, newHk)
			registerGlobalHotkey(newHk)
			renderContextItems(true, newHk.id)
			openHotkeyFlyout(contextCard, newHk, controlData, onHotkeyUpdated, onHotkeyDeleted)
		end)

		newHkRow.MouseEnter:Connect(function() createTween(newHkRow, 0.18, { BackgroundTransparency = 0.30 }) end)
		newHkRow.MouseLeave:Connect(function() createTween(newHkRow, 0.18, { BackgroundTransparency = 1 }) end)

		local cDivHolder = Instance.new("Frame")
		cDivHolder.Name = "ContextDivider"
		cDivHolder.Parent = innerPlate
		cDivHolder.Size = UDim2.new(1, 0, 0, 7)
		cDivHolder.BackgroundTransparency = 1
		cDivHolder.LayoutOrder = 199
		cDivHolder.ZIndex = 287

		local cDivLine = Instance.new("Frame")
		cDivLine.Name = "Line"
		cDivLine.Parent = cDivHolder
		cDivLine.AnchorPoint = Vector2.new(0.5, 0.5)
		cDivLine.Position = UDim2.new(0.5, 0, 0.5, 0)
		cDivLine.Size = UDim2.new(1, -20, 0, 1)
		cDivLine.BackgroundColor3 = Color3.fromRGB(30, 34, 46)
		cDivLine.BackgroundTransparency = 0.50
		cDivLine.BorderSizePixel = 0
		cDivLine.ZIndex = 287

		local resetRow = Instance.new("TextButton")
		resetRow.Name = "ResetRow"
		resetRow.Parent = innerPlate
		resetRow.Size = UDim2.new(1, 0, 0, ITEM_H)
		resetRow.BackgroundColor3 = Color3.fromRGB(40, 20, 24)
		resetRow.BackgroundTransparency = 1
		resetRow.Text = ""
		resetRow.AutoButtonColor = false
		resetRow.LayoutOrder = 200
		resetRow.Active = true
		resetRow.ZIndex = 287

		local rrCorner = Instance.new("UICorner")
		rrCorner.CornerRadius = UDim.new(0, 8)
		rrCorner.Parent = resetRow

		local rrIcon = Instance.new("ImageLabel")
		rrIcon.Name = "Icon"
		rrIcon.Parent = resetRow
		rrIcon.Size = UDim2.new(0, 11, 0, 11)
		rrIcon.Position = UDim2.new(0, 11, 0.5, -5.5)
		rrIcon.BackgroundTransparency = 1
		rrIcon.Image = hkIconReset
		rrIcon.ImageColor3 = Color3.fromRGB(255, 95, 95)
		rrIcon.ScaleType = Enum.ScaleType.Fit
		rrIcon.ZIndex = 288

		local rrLabel = Instance.new("TextLabel")
		rrLabel.Name = "Label"
		rrLabel.Parent = resetRow
		rrLabel.Size = UDim2.new(1, -40, 1, 0)
		rrLabel.Position = UDim2.new(0, 30, 0, 0)
		rrLabel.BackgroundTransparency = 1
		rrLabel.FontFace = FONT_MUSEO_600
		rrLabel.Text = "Reset"
		rrLabel.TextColor3 = Color3.fromRGB(255, 95, 95)
		rrLabel.TextSize = 13
		rrLabel.TextXAlignment = Enum.TextXAlignment.Left
		rrLabel.ZIndex = 288

		resetRow.MouseButton1Click:Connect(function()
			if controlData.Hotkeys then
				for i = #controlData.Hotkeys, 1, -1 do
					local hk = controlData.Hotkeys[i]
					unregisterGlobalHotkey(hk)
					table.remove(controlData.Hotkeys, i)
				end
			end
			syncControlHotkeyHUD(controlData)
			if controlData.ResetHotkeys then
				pcall(controlData.ResetHotkeys)
			end
			if controlData.RefreshBadges then
				pcall(controlData.RefreshBadges)
			end
			closeActiveFlyoutMenu()
			renderContextItems(true)
		end)

		resetRow.MouseEnter:Connect(function() createTween(resetRow, 0.18, { BackgroundTransparency = 0.30 }) end)
		resetRow.MouseLeave:Connect(function() createTween(resetRow, 0.18, { BackgroundTransparency = 1 }) end)
	end

	backdrop.MouseButton1Click:Connect(closeActiveHotkeyMenus)
	backdrop.MouseButton2Click:Connect(closeActiveHotkeyMenus)
	backdrop.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton3 then
			closeActiveHotkeyMenus()
		end
	end)
	contextCard.InputBegan:Connect(function() end)

	renderContextItems(false)

	createTween(shadow, 0.18, { ImageTransparency = 0.20 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	createTween(contextCard, 0.18, { GroupTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	createTween(cStroke, 0.18, { Transparency = THEME.CardStrokeTransparency }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	createTween(ipStroke, 0.18, { Transparency = THEME.CardStrokeTransparency }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

	activeHotkeyContextMenu = backdrop
	activeHotkeyContextCard = contextCard
	activeHotkeyContextScale = cScale
	activeHotkeyContextShadow = shadow
	activeHotkeyContextShadowScale = sScale
	activeHotkeyContextStroke = cStroke
	activeHotkeyContextIpStroke = ipStroke
end

function Neverlose:CreateWindow(config)
	config = config or {}
	local windowTitle = config.Title or config.Name or "Project Monterey"
	local windowSubtitle = config.Subtitle or config.SubTitle or config.Game or config.Description or "Hello bro!"
	local toggleKey = config.ToggleKey or Enum.KeyCode.RightShift
	local initialAccent = config.Accent or Color3.fromRGB(192, 132, 252)
	local configFolder = config.ConfigFolder or "ProjectMonterey"

	local TitleLabel = nil
	local SubtitleLabel = nil
	local openPresetsModal = nil
	local setProfileDropdownState = nil
	local activeColorPickerDrag = nil

	ConfigManager.FolderRoot = configFolder
	ConfigManager.FolderPath = configFolder .. "/Configs"
	ensureConfigFolder()

	THEME.Accent = initialAccent
	refreshAccentTheme()

	local MAIN_WIDTH = 800
	local MAIN_HEIGHT = 620
	local RIGHT_PANEL_WIDTH = 620
	local SIDEBAR_WIDTH = MAIN_WIDTH - RIGHT_PANEL_WIDTH
	local TOP_DIVIDER_Y = 68
	local SECTIONS_Y = 78

	local GUI_NAME = "RobloxGui_" .. tostring(math.random(10000, 99999))
	local parentTarget = CoreGui
	pcall(function()
		if gethui then parentTarget = gethui()
		elseif syn and syn.protect_gui then parentTarget = CoreGui end
	end)

	pcall(function()
		if globalEnv.NeverloseWindowGui and globalEnv.NeverloseWindowGui.Parent then
			globalEnv.NeverloseWindowGui:Destroy()
		end
	end)
	globalEnv.NeverloseWindowGui = nil
	for _, guiContainer in ipairs({ parentTarget, CoreGui }) do
		for _, guiChild in ipairs(guiContainer:GetChildren()) do
			if guiChild:IsA("ScreenGui") and guiChild:FindFirstChild("NeverloseModalUnlocker") then
			pcall(function() guiChild:Destroy() end)
		end
	end
	end

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = GUI_NAME
	ScreenGui.ResetOnSpawn = false
	local ModalUnlocker = Instance.new("TextButton")
	ModalUnlocker.Name = "NeverloseModalUnlocker"
	ModalUnlocker.BackgroundTransparency = 1
	ModalUnlocker.Text = ""
	ModalUnlocker.Size = UDim2.new(0, 0, 0, 0)
	ModalUnlocker.Visible = true
	ModalUnlocker.Modal = true
	ModalUnlocker.Parent = ScreenGui

	globalEnv.NeverloseWindowGui = ScreenGui
	addCleanup(function()
		pcall(function() ScreenGui:Destroy() end)
	end)

	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.DisplayOrder = 2147483647
	pcall(function()
		if syn and syn.protect_gui then syn.protect_gui(ScreenGui) end
		ScreenGui.Parent = parentTarget
	end)
	if not ScreenGui.Parent then pcall(function() ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end) end

	local ok, cg = pcall(function() return Instance.new("CanvasGroup") end)
	local FadeGroup = (ok and cg) and cg or Instance.new("Frame")
	FadeGroup.Name = "FadeGroup"
	FadeGroup.AnchorPoint = Vector2.new(0.5, 0.5)
	FadeGroup.Position = UDim2.new(0.5, 0, 0.5, 0)
	FadeGroup.Size = UDim2.new(0, MAIN_WIDTH + 80, 0, MAIN_HEIGHT + 80)
	FadeGroup.BackgroundTransparency = 1
	if FadeGroup:IsA("CanvasGroup") then
		FadeGroup.GroupTransparency = 1
	end
	FadeGroup.Visible = false
	FadeGroup.Parent = ScreenGui

	local MainFrame = Instance.new("Frame")
	MainFrame.Name = "MainFrame"
	MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	MainFrame.Size = UDim2.new(0, MAIN_WIDTH, 0, MAIN_HEIGHT)
	MainFrame.BackgroundColor3 = THEME.MainBg
	MainFrame.BackgroundTransparency = THEME.MainTransparency
	MainFrame.BorderSizePixel = 0
	MainFrame.ClipsDescendants = false
	MainFrame.Parent = ScreenGui

	local MainShadow = Instance.new("ImageLabel")
	MainShadow.Name = "MainShadow"
	MainShadow.AnchorPoint = Vector2.new(0.5, 0.5)
	MainShadow.Position = UDim2.new(0.5, 0, 0.5, 0)
	MainShadow.Size = UDim2.new(1, 18, 1, 18)
	MainShadow.BackgroundTransparency = 1
	MainShadow.BorderSizePixel = 0
	MainShadow.Image = mainShadowAsset
	MainShadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
	MainShadow.ImageTransparency = 1
	MainShadow.Visible = false
	MainShadow.ScaleType = Enum.ScaleType.Slice
	MainShadow.SliceCenter = Rect.new(45, 45, 135, 135)
	MainShadow.SliceScale = 0.82
	MainShadow.ZIndex = 0
	MainShadow.Parent = MainFrame

	local isMobileDevice = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	local GLOBAL_DEFAULT_SCALE = isMobileDevice and "Auto" or "100%"

	local MainScale = Instance.new("UIScale")
	MainScale.Name = "MainScale"
	MainScale.Scale = (GLOBAL_DEFAULT_SCALE == "125%") and 1.25 or 1.0
	MainScale.Parent = MainFrame

	local menuScaleBase = MainScale.Scale
	local menuScaleAutoConn = nil

	local function computeAutoScale()
		local vpSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
		local scaleX = vpSize.X / (MAIN_WIDTH + 80)
		local scaleY = vpSize.Y / (MAIN_HEIGHT + 80)
		local s = math.min(scaleX, scaleY, 1.0)
		return math.floor(s * 100 + 0.5) / 100
	end

	local function applyMenuScale(optText)
		if menuScaleAutoConn then
			pcall(function() menuScaleAutoConn:Disconnect() end)
			menuScaleAutoConn = nil
		end

		local scaleMap = {
			["50%"] = 0.50,
			["100%"] = 1.0,
			["125%"] = 1.25,
			["150%"] = 1.50,
			["75%"] = 0.75,
		}

		if optText == "Auto" then
			menuScaleBase = computeAutoScale()
			createTween(MainScale, 0.25, { Scale = menuScaleBase }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			setGlobalScale(menuScaleBase)
			menuScaleAutoConn = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				menuScaleBase = computeAutoScale()
				if MainFrame.Visible then
					createTween(MainScale, 0.25, { Scale = menuScaleBase }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					setGlobalScale(menuScaleBase)
				end
			end)
			addCleanup(function()
				if menuScaleAutoConn then pcall(function() menuScaleAutoConn:Disconnect() end) end
			end)
		else
			local newScale = scaleMap[optText] or 1.0
			menuScaleBase = newScale
			createTween(MainScale, 0.25, { Scale = menuScaleBase }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			setGlobalScale(newScale)
		end
	end

	applyMenuScale(GLOBAL_DEFAULT_SCALE)

	local MainCorner = Instance.new("UICorner")
	MainCorner.CornerRadius = UDim.new(0, 16)
	MainCorner.Parent = MainFrame

	local MainStroke = Instance.new("UIStroke")
	MainStroke.Parent = MainFrame
	MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	MainStroke.Color = THEME.CardStroke
	MainStroke.Transparency = THEME.CardStrokeTransparency
	MainStroke.Thickness = 1

	local blurEffect = Blur.new(MainFrame, 0.35)
	blurEffect:tween(0, 0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

	local HeaderFrame = Instance.new("Frame")
	HeaderFrame.Name = "HeaderFrame"
	HeaderFrame.Size = UDim2.new(0, SIDEBAR_WIDTH - 24, 0, 40)
	HeaderFrame.Position = UDim2.new(0, 14, 0, 14)
	HeaderFrame.BackgroundTransparency = 1
	HeaderFrame.ZIndex = 4
	HeaderFrame.Parent = MainFrame

	do
		local ok, cg = pcall(function() return Instance.new("CanvasGroup") end)
		local LogoFrame = (ok and cg) or Instance.new("Frame")
		LogoFrame.Name = "LogoFrame"
		LogoFrame.Size = UDim2.new(0, 40, 0, 40)
		LogoFrame.AnchorPoint = Vector2.new(0, 0.5)
		LogoFrame.Position = UDim2.new(0, 0, 0.5, 0)
		LogoFrame.BackgroundColor3 = Color3.fromRGB(3, 13, 26)
		LogoFrame.BackgroundTransparency = 0
		LogoFrame.BorderSizePixel = 0
		LogoFrame.ClipsDescendants = true
		LogoFrame.ZIndex = 4
		LogoFrame.Parent = HeaderFrame

		local LogoFrameCorner = Instance.new("UICorner")
		LogoFrameCorner.CornerRadius = UDim.new(0, 8)
		LogoFrameCorner.Parent = LogoFrame

		local NLLogo = Instance.new("ImageLabel")
		NLLogo.Name = "NLLogo"
		NLLogo.Size = UDim2.new(0, 46, 0, 46)
		NLLogo.AnchorPoint = Vector2.new(0.5, 0.5)
		NLLogo.Position = UDim2.new(0.5, 0, 0.5, 0)
		NLLogo.BackgroundTransparency = 1
		NLLogo.Image = logoAsset
		NLLogo.ScaleType = Enum.ScaleType.Fit
		NLLogo.ZIndex = 4
		NLLogo.Parent = LogoFrame

		local TextHolder = Instance.new("Frame")
		TextHolder.Name = "TextHolder"
		TextHolder.Size = UDim2.new(1, -52, 0, 38)
		TextHolder.AnchorPoint = Vector2.new(0, 0.5)
		TextHolder.Position = UDim2.new(0, 50, 0.5, 0)
		TextHolder.BackgroundTransparency = 1
		TextHolder.ZIndex = 4
		TextHolder.Parent = HeaderFrame

		local textLayout = Instance.new("UIListLayout")
		textLayout.Parent = TextHolder
		textLayout.FillDirection = Enum.FillDirection.Vertical
		textLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		textLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		textLayout.SortOrder = Enum.SortOrder.LayoutOrder
		textLayout.Padding = UDim.new(0, 1)

		TitleLabel = Instance.new("TextLabel")
		TitleLabel.Name = "TitleLabel"
		TitleLabel.LayoutOrder = 1
		TitleLabel.Size = UDim2.new(1, 0, 0, 18)
		TitleLabel.BackgroundTransparency = 1
		TitleLabel.FontFace = FONT_MUSEO_700
		TitleLabel.Text = windowTitle
		TitleLabel.TextColor3 = THEME.TextPrimary
		TitleLabel.TextSize = 16
		TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
		TitleLabel.TextYAlignment = Enum.TextYAlignment.Center
		TitleLabel.ZIndex = 4
		TitleLabel.Parent = TextHolder

		SubtitleLabel = Instance.new("TextLabel")
		SubtitleLabel.Name = "SubtitleLabel"
		SubtitleLabel.LayoutOrder = 2
		SubtitleLabel.Size = UDim2.new(1, 0, 0, 15)
		SubtitleLabel.BackgroundTransparency = 1
		SubtitleLabel.FontFace = FONT_MUSEO_600
		SubtitleLabel.Text = windowSubtitle
		SubtitleLabel.TextColor3 = THEME.TextMuted
		SubtitleLabel.TextSize = 12.5
		SubtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
		SubtitleLabel.TextYAlignment = Enum.TextYAlignment.Center
		SubtitleLabel.ClipsDescendants = true
		SubtitleLabel.ZIndex = 4
		SubtitleLabel.Parent = TextHolder

		local function fitHeaderText(label, baseSize, weight)
			label.TextSize = baseSize
			label.TextTruncate = Enum.TextTruncate.AtEnd
			local bounds = TextService:GetTextSize(label.Text, baseSize, weight, Vector2.new(10000, baseSize + 6))
			local maxW = SIDEBAR_WIDTH - 80
			if bounds.X > maxW then
				label.TextSize = math.max(10, math.floor(baseSize * maxW / bounds.X))
			end
		end
		fitHeaderText(TitleLabel, 16, Enum.Font.GothamBold)
		fitHeaderText(SubtitleLabel, 12.5, Enum.Font.GothamMedium)
	end

	local TopLine = Instance.new("Frame")
	TopLine.Name = "TopLine"
	TopLine.Size = UDim2.new(0, SIDEBAR_WIDTH - 28, 0, 1)
	TopLine.Position = UDim2.new(0, 14, 0, TOP_DIVIDER_Y)
	TopLine.BackgroundColor3 = THEME.PanelDivider
	TopLine.BackgroundTransparency = 0
	TopLine.BorderSizePixel = 0
	TopLine.ZIndex = 4
	TopLine.Parent = MainFrame

	local Sidebar = Instance.new("ScrollingFrame")
	Sidebar.Name = "Sidebar"
	Sidebar.Size = UDim2.new(0, SIDEBAR_WIDTH - 28, 0, MAIN_HEIGHT - 140)
	Sidebar.Position = UDim2.new(0, 14, 0, SECTIONS_Y)
	Sidebar.BackgroundTransparency = 1
	Sidebar.BorderSizePixel = 0
	Sidebar.ScrollBarThickness = 2
	Sidebar.ScrollBarImageTransparency = 0.6
	Sidebar.ScrollBarImageColor3 = Color3.fromRGB(124, 90, 180)
	Sidebar.VerticalScrollBarInset = Enum.ScrollBarInset.None
	Sidebar.ScrollingEnabled = true
	Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
	Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Sidebar.ScrollingDirection = Enum.ScrollingDirection.Y
	Sidebar.ZIndex = 4
	Sidebar.Parent = MainFrame

	local SidebarList = Instance.new("UIListLayout")
	SidebarList.Parent = Sidebar
	SidebarList.FillDirection = Enum.FillDirection.Vertical
	SidebarList.SortOrder = Enum.SortOrder.LayoutOrder
	SidebarList.Padding = UDim.new(0, 3)

	local sidebarItemOrder = 0

	local RightFrame = Instance.new("Frame")
	RightFrame.Name = "RightPanel"
	RightFrame.Size = UDim2.new(0, RIGHT_PANEL_WIDTH, 1, 0)
	RightFrame.Position = UDim2.new(1, -RIGHT_PANEL_WIDTH, 0, 0)
	RightFrame.BackgroundColor3 = THEME.RightBg
	RightFrame.BackgroundTransparency = THEME.RightTransparency
	RightFrame.BorderSizePixel = 0
	RightFrame.ZIndex = 2
	RightFrame.Parent = MainFrame

	local RightCorner = Instance.new("UICorner")
	RightCorner.CornerRadius = UDim.new(0, 16)
	RightCorner.Parent = RightFrame

	local RightStroke = Instance.new("UIStroke")
	RightStroke.Parent = RightFrame
	RightStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	RightStroke.Color = THEME.CardStroke
	RightStroke.Transparency = THEME.CardStrokeTransparency
	RightStroke.Thickness = 1

	local RightTopLine = Instance.new("Frame")
	RightTopLine.Name = "RightTopLine"
	RightTopLine.Size = UDim2.new(1, -36, 0, 1)
	RightTopLine.Position = UDim2.new(0, 18, 0, TOP_DIVIDER_Y)
	RightTopLine.BackgroundColor3 = THEME.PanelDivider
	RightTopLine.BackgroundTransparency = 0
	RightTopLine.BorderSizePixel = 0
	RightTopLine.ZIndex = 4
	RightTopLine.Parent = RightFrame

	local RightTopLineCorner = Instance.new("UICorner")
	RightTopLineCorner.CornerRadius = UDim.new(0, 10)
	RightTopLineCorner.Parent = RightTopLine

	local registeredRows = {}
	local registeredCards = {}

	local function performSearch(query)
		query = query:lower():match("^%s*(.-)%s*$") or ""
		if query == "" then
			for _, rowData in ipairs(registeredRows) do
				rowData.Row.Visible = true
				if rowData.Label then
					rowData.Label.TextColor3 = THEME.TextPrimary
				end
			end
			for _, cardData in ipairs(registeredCards) do
				cardData.Frame.Visible = true
			end
			return
		end

		local cardHasVisibleRow = {}
		for _, rowData in ipairs(registeredRows) do
			local matches = rowData.Name:lower():find(query, 1, true) ~= nil
			rowData.Row.Visible = matches
			if matches then
				cardHasVisibleRow[rowData.Card] = true
				if rowData.Label then
					rowData.Label.TextColor3 = THEME.Accent
				end
			else
				if rowData.Label then
					rowData.Label.TextColor3 = THEME.TextPrimary
				end
			end
		end

		for _, cardData in ipairs(registeredCards) do
			local cardMatches = cardData.Name:lower():find(query, 1, true) ~= nil
			if cardMatches or cardHasVisibleRow[cardData.Frame] then
				cardData.Frame.Visible = true
				if cardMatches then
					for _, rowData in ipairs(registeredRows) do
						if rowData.Card == cardData.Frame then
							rowData.Row.Visible = true
						end
					end
				end
			else
				cardData.Frame.Visible = false
			end
		end
	end

	local RightTopControls
	do
		RightTopControls = Instance.new("Frame")
		RightTopControls.Name = "RightTopControls"
		RightTopControls.Parent = RightFrame
		RightTopControls.BackgroundTransparency = 1
		RightTopControls.Size = UDim2.new(1, -36, 0, 36)
		RightTopControls.Position = UDim2.new(0, 18, 0, 18)
		RightTopControls.ZIndex = 6

		local function createTopBarButton(parent, textValue, width, xOffset, options)
			local btn = Instance.new("TextButton")
			btn.Name = textValue .. "TopBtn"
			btn.Parent = parent
			btn.Size = UDim2.new(0, width, 0, 31)
			btn.Position = UDim2.new(0, xOffset, 0.5, -15)
			btn.BackgroundColor3 = THEME.TopBarBg
			btn.BackgroundTransparency = THEME.TopBarTransparency
			btn.BorderSizePixel = 0
			btn.AutoButtonColor = false
			btn.Text = ""
			btn.ZIndex = 6

			btn.MouseEnter:Connect(function()
				createTween(btn, 0.16, { BackgroundColor3 = THEME.RowHover })
			end)
			btn.MouseLeave:Connect(function()
				createTween(btn, 0.16, { BackgroundColor3 = THEME.TopBarBg })
			end)

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 7)
			corner.Parent = btn

			local stroke = Instance.new("UIStroke")
			stroke.Parent = btn
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Color = THEME.TopBarStroke
			stroke.Transparency = THEME.TopBarStrokeTransparency
			stroke.Thickness = 1

			local label = Instance.new("TextLabel")
			label.Name = "Text"
			label.Parent = btn
			label.BackgroundTransparency = 1
			label.Size = UDim2.new(1, -24, 1, 0)
			label.Position = UDim2.new(0, 11, 0, 0)
			label.FontFace = FONT_MUSEO_600
			label.Text = textValue
			label.TextColor3 = THEME.TextPrimary
			label.TextSize = 13
			label.TextXAlignment = Enum.TextXAlignment.Left
			label.TextYAlignment = Enum.TextYAlignment.Center
			label.ZIndex = 6

			local chevron = Instance.new("ImageLabel")
			chevron.Name = "Chevron"
			chevron.Parent = btn
			chevron.BackgroundTransparency = 1
			chevron.AnchorPoint = Vector2.new(1, 0.5)
			chevron.Size = UDim2.new(0, 16, 0, 16)
			chevron.Position = UDim2.new(1, -7, 0.5, 0)
			chevron.Image = "rbxassetid://" .. tostring(TOP_DROPDOWN_ARROW_IMAGE_ID)
			chevron.Rotation = 0
			chevron.ScaleType = Enum.ScaleType.Fit
			chevron.ImageColor3 = THEME.TextSecondary
			chevron.ZIndex = 6

			return btn
		end

		local PRESET_ICONS = {
			Cloud = { url = "", file = "nl_cloud.png", fallback = "rbxassetid://114238209622913" },
			Save = { url = "", file = "nl_save.png", fallback = "rbxassetid://126116963775616" },
			SaveAlt = { url = "", file = "nl_save_alt.png", fallback = "rbxassetid://138212042425501" },
			Delete = { url = "", file = "nl_delete.png", fallback = "rbxassetid://109843431391323" },
			Plus = { url = "", file = "nl_plus.png", fallback = "rbxassetid://78979572434545" },
			SortAsc = { url = "", file = "nl_sort_asc.png", fallback = "rbxassetid://113179976918783" },
			SortDesc = { url = "", file = "nl_sort_desc.png", fallback = "rbxassetid://113179976918783" },
			Debug = { url = "", file = "nl_debug.png", fallback = "rbxassetid://106783148545356" },
		}

		local cachedCustomIcons = {}
		local function getCustomIcon(iconKey)
			if not iconKey or iconKey == "" then return "" end
			local sKey = tostring(iconKey)
			if sKey:find("://") or sKey:find("asset") then
				return sKey
			end
			if cachedCustomIcons[sKey] then
				return cachedCustomIcons[sKey]
			end
			local info = PRESET_ICONS[sKey]
			if not info then
				if tonumber(sKey) then
					return "rbxassetid://" .. sKey
				end
				return sKey
			end

			local getAsset = getcustomasset or getsynasset or (syn and syn.get_custom_asset)
			if getAsset and writefile and readfile and isfile then
				local fileName = info.file
				pcall(function()
					if not isfile(fileName) and game and game.HttpGet then
						local res = game:HttpGet(info.url)
						if res and res ~= "" then
							writefile(fileName, res)
						end
					end
				end)
				if isfile(fileName) then
					local ok, asset = pcall(getAsset, fileName)
					if ok and asset and asset ~= "" then
						cachedCustomIcons[sKey] = asset
						return asset
					end
				end
			end
			cachedCustomIcons[sKey] = info.fallback or ""
			return cachedCustomIcons[sKey]
		end

		local PresetWidget = Instance.new("Frame")
		PresetWidget.Name = "PresetWidget"
		PresetWidget.Parent = RightTopControls
		PresetWidget.Size = UDim2.new(0, 118, 0, 31)
		PresetWidget.Position = UDim2.new(0, 0, 0.5, -15)
		PresetWidget.BackgroundColor3 = THEME.TopBarBg
		PresetWidget.BackgroundTransparency = THEME.TopBarTransparency
		PresetWidget.BorderSizePixel = 0
		PresetWidget.ClipsDescendants = true
		PresetWidget.ZIndex = 6

		local PresetCorner = Instance.new("UICorner")
		PresetCorner.CornerRadius = UDim.new(0, 7)
		PresetCorner.Parent = PresetWidget

		local PresetStroke = Instance.new("UIStroke")
		PresetStroke.Parent = PresetWidget
		PresetStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		PresetStroke.Color = THEME.TopBarStroke
		PresetStroke.Transparency = THEME.TopBarStrokeTransparency
		PresetStroke.Thickness = 1

		local SaveBtn = Instance.new("TextButton")
		SaveBtn.Name = "SaveBtn"
		SaveBtn.Parent = PresetWidget
		SaveBtn.Size = UDim2.new(0, 32, 1, 0)
		SaveBtn.Position = UDim2.new(0, 0, 0, 0)
		SaveBtn.BackgroundTransparency = 1
		SaveBtn.AutoButtonColor = false
		SaveBtn.Text = ""
		SaveBtn.ZIndex = 7

		local SaveIcon = Instance.new("ImageLabel")
		SaveIcon.Name = "SaveIcon"
		SaveIcon.Parent = SaveBtn
		SaveIcon.BackgroundTransparency = 1
		SaveIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		SaveIcon.Size = UDim2.new(0, 16, 0, 16)
		SaveIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
		SaveIcon.Image = getCustomIcon("SaveAlt")
		SaveIcon.ScaleType = Enum.ScaleType.Fit
		SaveIcon.ImageColor3 = THEME.TextPrimary
		SaveIcon.ZIndex = 8

		SaveBtn.MouseEnter:Connect(function()
			createTween(SaveIcon, 0.15, { ImageColor3 = THEME.Accent })
			if not presetMenuOpen then
				createTween(PresetWidget, 0.16, { BackgroundColor3 = THEME.RowHover })
			end
		end)
		SaveBtn.MouseLeave:Connect(function()
			createTween(SaveIcon, 0.15, { ImageColor3 = THEME.TextPrimary })
			if not presetMenuOpen then
				createTween(PresetWidget, 0.16, { BackgroundColor3 = THEME.TopBarBg })
			end
		end)

		local PresetDivider = Instance.new("Frame")
		PresetDivider.Name = "Divider"
		PresetDivider.Parent = PresetWidget
		PresetDivider.Size = UDim2.new(0, 1, 1, -8)
		PresetDivider.Position = UDim2.new(0, 32, 0.5, 0)
		PresetDivider.AnchorPoint = Vector2.new(0, 0.5)
		PresetDivider.BackgroundColor3 = THEME.Line
		PresetDivider.BackgroundTransparency = THEME.LineTransparency
		PresetDivider.BorderSizePixel = 0
		PresetDivider.ZIndex = 7

		local DropdownBtn = Instance.new("TextButton")
		DropdownBtn.Name = "DropdownBtn"
		DropdownBtn.Parent = PresetWidget
		DropdownBtn.Size = UDim2.new(0, 86, 1, 0)
		DropdownBtn.Position = UDim2.new(0, 32, 0, 0)
		DropdownBtn.BackgroundTransparency = 1
		DropdownBtn.AutoButtonColor = false
		DropdownBtn.Text = ""
		DropdownBtn.ZIndex = 7

		DropdownBtn.MouseEnter:Connect(function()
			if not presetMenuOpen then
				createTween(PresetWidget, 0.16, { BackgroundColor3 = THEME.RowHover })
			end
		end)
		DropdownBtn.MouseLeave:Connect(function()
			if not presetMenuOpen then
				createTween(PresetWidget, 0.16, { BackgroundColor3 = THEME.TopBarBg })
			end
		end)

		local PresetLabel = Instance.new("TextLabel")
		PresetLabel.Name = "PresetLabel"
		PresetLabel.Parent = DropdownBtn
		PresetLabel.BackgroundTransparency = 1
		PresetLabel.Size = UDim2.new(1, -28, 1, 0)
		PresetLabel.Position = UDim2.new(0, 10, 0, 0)
		PresetLabel.FontFace = FONT_MUSEO_600
		PresetLabel.Text = "Presets"
		PresetLabel.TextColor3 = THEME.TextPrimary
		PresetLabel.TextSize = 13
		PresetLabel.TextTruncate = Enum.TextTruncate.AtEnd
		PresetLabel.TextXAlignment = Enum.TextXAlignment.Left
		PresetLabel.TextYAlignment = Enum.TextYAlignment.Center
		PresetLabel.ClipsDescendants = true
		PresetLabel.ZIndex = 8

		local PresetArrow = Instance.new("ImageLabel")
		PresetArrow.Name = "Chevron"
		PresetArrow.Parent = DropdownBtn
		PresetArrow.BackgroundTransparency = 1
		PresetArrow.AnchorPoint = Vector2.new(1, 0.5)
		PresetArrow.Size = UDim2.new(0, 12, 0, 12)
		PresetArrow.Position = UDim2.new(1, -8, 0.5, 0)
		PresetArrow.Image = "rbxassetid://" .. tostring(TOP_DROPDOWN_ARROW_IMAGE_ID)
		PresetArrow.Rotation = 0
		PresetArrow.ScaleType = Enum.ScaleType.Fit
		PresetArrow.ImageColor3 = THEME.TextPrimary
		PresetArrow.ZIndex = 8

		local function updatePresetButtonSize(rawName)
			local name = (rawName and rawName ~= "") and rawName or "Presets"
			if #name > 28 then
				name = name:sub(1, 28)
			end
			PresetLabel.Text = name

			local textSizeObj = TextService:GetTextSize(name, 13, Enum.Font.GothamBold, Vector2.new(2000, 31))
			local textW = textSizeObj.X
			local dropdownW = math.max(88, math.floor(textW + 36))
			local totalWidgetW = 32 + dropdownW

			DropdownBtn.Size = UDim2.new(0, dropdownW, 1, 0)
			PresetWidget.Size = UDim2.new(0, totalWidgetW, 0, 31)
		end
		updatePresetButtonSize(ConfigManager.ActivePreset)

		local presetMenuOpen = false
		local setPresetDropdownState = nil
		local updatePresetThemeAccent = nil

		local function initPresetsModalGUI()
			local renderPresets = nil
			local previousCardIndices = {}

			local PRESET_POPUP_WIDTH = 295
			local PRESET_POPUP_HEIGHT = 220

			local CLOUD_ICON_ID = 114238209622913
			local CLOUD_DOWNLOAD_ICON_ID = 134814648082393
			local UPLOAD_SHARE_ICON_ID = 10734940376
			local TRASH_ICON_ID = 109843431391323
			local PLUS_ICON_ID = 10734944585
			local SORT_ICON_ID = 113179976918783
			local FLOPPY_ICON_ID = TOP_LEFT_MODE_IMAGE_ID
			local SEARCH_ICON_ID = TOP_SEARCH_IMAGE_ID

			local PresetDismissBackdrop = Instance.new("TextButton")
			PresetDismissBackdrop.Name = "PresetDismissBackdrop"
			PresetDismissBackdrop.Parent = MainFrame
			PresetDismissBackdrop.BackgroundTransparency = 1
			PresetDismissBackdrop.Size = UDim2.new(10, 0, 10, 0)
			PresetDismissBackdrop.Position = UDim2.new(-4.5, 0, -4.5, 0)
			PresetDismissBackdrop.Text = ""
			PresetDismissBackdrop.AutoButtonColor = false
			PresetDismissBackdrop.ZIndex = 220
			PresetDismissBackdrop.Visible = false

			local PresetsShadow = Instance.new("ImageLabel")
			PresetsShadow.Name = "PresetsShadow"
			PresetsShadow.Parent = MainFrame
			PresetsShadow.AnchorPoint = Vector2.new(0, 0)
			PresetsShadow.Size = UDim2.new(0, PRESET_POPUP_WIDTH + 18, 0, PRESET_POPUP_HEIGHT + 18)
			PresetsShadow.Position = UDim2.new(0, 0, 0, 0)
			PresetsShadow.BackgroundTransparency = 1
			PresetsShadow.Image = mainShadowAsset
			PresetsShadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
			PresetsShadow.ImageTransparency = 1
			PresetsShadow.ScaleType = Enum.ScaleType.Slice
			PresetsShadow.SliceCenter = Rect.new(45, 45, 135, 135)
			PresetsShadow.SliceScale = 0.82
			PresetsShadow.ZIndex = 224
			PresetsShadow.Visible = false

			local PresetsPopup = (function()
				local ok, cg = pcall(function() return Instance.new("CanvasGroup") end)
				if ok and cg then return cg end
				return Instance.new("Frame")
			end)()
			PresetsPopup.Name = "NeverlosePresetsPopup"
			PresetsPopup.Parent = MainFrame
			PresetsPopup.AnchorPoint = Vector2.new(0, 0)
			PresetsPopup.Size = UDim2.new(0, PRESET_POPUP_WIDTH, 0, PRESET_POPUP_HEIGHT)
			PresetsPopup.Position = UDim2.new(0, 0, 0, 0)
			PresetsPopup.BackgroundColor3 = THEME.PresetMenuBg
			PresetsPopup.BackgroundTransparency = 0
			if PresetsPopup:IsA("CanvasGroup") then
				PresetsPopup.GroupTransparency = 1
			end
			PresetsPopup.BorderSizePixel = 0
			PresetsPopup.ClipsDescendants = true
			PresetsPopup.ZIndex = 225
			PresetsPopup.Visible = false

			local PresetsPopupCorner = Instance.new("UICorner")
			PresetsPopupCorner.CornerRadius = UDim.new(0, 16)
			PresetsPopupCorner.Parent = PresetsPopup

			local PresetsPopupStroke = Instance.new("UIStroke")
			PresetsPopupStroke.Parent = PresetsPopup
			PresetsPopupStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			PresetsPopupStroke.Color = THEME.CardStroke
			PresetsPopupStroke.Transparency = 1
			PresetsPopupStroke.Thickness = 1.0

			local PresetsContent = Instance.new("Frame")
			PresetsContent.Name = "PresetsContent"
			PresetsContent.Parent = PresetsPopup
			PresetsContent.BackgroundTransparency = 1
			PresetsContent.Size = UDim2.new(1, 0, 1, 0)
			PresetsContent.ZIndex = 223

			local PresetsPadding = Instance.new("UIPadding")
			PresetsPadding.Parent = PresetsContent
			PresetsPadding.PaddingTop = UDim.new(0, 10)
			PresetsPadding.PaddingBottom = UDim.new(0, 10)
			PresetsPadding.PaddingLeft = UDim.new(0, 10)
			PresetsPadding.PaddingRight = UDim.new(0, 10)

			local PresetsHeaderFrame = Instance.new("Frame")
			PresetsHeaderFrame.Name = "PresetsHeaderFrame"
			PresetsHeaderFrame.Parent = PresetsContent
			PresetsHeaderFrame.BackgroundTransparency = 1
			PresetsHeaderFrame.Size = UDim2.new(1, 0, 0, 28)
			PresetsHeaderFrame.ZIndex = 224

			local PresetsBadge = Instance.new("Frame")
			PresetsBadge.Name = "PresetsBadge"
			PresetsBadge.Parent = PresetsHeaderFrame
			PresetsBadge.AnchorPoint = Vector2.new(0, 0.5)
			PresetsBadge.Size = UDim2.new(0, 88, 0, 28)
			PresetsBadge.Position = UDim2.new(0, 0, 0.5, 0)
			PresetsBadge.BackgroundColor3 = Color3.fromRGB(36, 40, 56)
			PresetsBadge.BorderSizePixel = 0
			PresetsBadge.ZIndex = 225

			local PresetsBadgeCorner = Instance.new("UICorner")
			PresetsBadgeCorner.CornerRadius = UDim.new(0, 7)
			PresetsBadgeCorner.Parent = PresetsBadge

			local BadgeCloudIcon = Instance.new("ImageLabel")
			BadgeCloudIcon.Name = "CloudIcon"
			BadgeCloudIcon.Parent = PresetsBadge
			BadgeCloudIcon.BackgroundTransparency = 1
			BadgeCloudIcon.AnchorPoint = Vector2.new(0, 0.5)
			BadgeCloudIcon.Size = UDim2.new(0, 16, 0, 16)
			BadgeCloudIcon.Position = UDim2.new(0, 8, 0.5, 0)
			BadgeCloudIcon.Image = getCustomIcon("Cloud")
			BadgeCloudIcon.ImageColor3 = THEME.Accent
			BadgeCloudIcon.ScaleType = Enum.ScaleType.Fit
			BadgeCloudIcon.ZIndex = 226
			local BadgeLabel = Instance.new("TextLabel")
			BadgeLabel.Name = "BadgeLabel"
			BadgeLabel.Parent = PresetsBadge
			BadgeLabel.BackgroundTransparency = 1
			BadgeLabel.Size = UDim2.new(1, -33, 1, 0)
			BadgeLabel.Position = UDim2.new(0, 29, 0, 0)
			BadgeLabel.FontFace = FONT_MUSEO_600
			BadgeLabel.Text = "Presets"
			BadgeLabel.TextColor3 = THEME.Accent
			BadgeLabel.TextSize = 13.5
			BadgeLabel.TextXAlignment = Enum.TextXAlignment.Left
			BadgeLabel.TextYAlignment = Enum.TextYAlignment.Center
			BadgeLabel.ZIndex = 226

			registerAccentRefresher(function()
				BadgeCloudIcon.ImageColor3 = THEME.Accent
				BadgeLabel.TextColor3 = THEME.Accent
			end)

			local ActionTooltip = Instance.new("Frame")
			ActionTooltip.Name = "ActionTooltip"
			ActionTooltip.Parent = MainFrame
			ActionTooltip.ZIndex = 500
			ActionTooltip.BackgroundColor3 = Color3.fromRGB(15, 17, 24)
			ActionTooltip.BackgroundTransparency = 1
			ActionTooltip.BorderSizePixel = 0
			ActionTooltip.AutomaticSize = Enum.AutomaticSize.X
			ActionTooltip.Size = UDim2.new(0, 0, 0, 27)
			ActionTooltip.Visible = false
			ActionTooltip.ClipsDescendants = false

			local ActionTooltipCorner = Instance.new("UICorner")
			ActionTooltipCorner.CornerRadius = UDim.new(0, 7)
			ActionTooltipCorner.Parent = ActionTooltip

			local ActionTooltipStroke = Instance.new("UIStroke")
			ActionTooltipStroke.Parent = ActionTooltip
			ActionTooltipStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			ActionTooltipStroke.Color = Color3.fromRGB(38, 42, 58)
			ActionTooltipStroke.Transparency = 1
			ActionTooltipStroke.Thickness = 1

			local ActionTooltipPadding = Instance.new("UIPadding")
			ActionTooltipPadding.Parent = ActionTooltip
			ActionTooltipPadding.PaddingLeft = UDim.new(0, 11)
			ActionTooltipPadding.PaddingRight = UDim.new(0, 11)

			local ActionTooltipText = Instance.new("TextLabel")
			ActionTooltipText.Name = "Text"
			ActionTooltipText.Parent = ActionTooltip
			ActionTooltipText.BackgroundTransparency = 1
			ActionTooltipText.Size = UDim2.new(0, 0, 1, 0)
			ActionTooltipText.AutomaticSize = Enum.AutomaticSize.X
			ActionTooltipText.FontFace = FONT_MUSEO_500
			ActionTooltipText.TextSize = 12
			ActionTooltipText.TextColor3 = Color3.fromRGB(240, 242, 250)
			ActionTooltipText.TextTransparency = 1
			ActionTooltipText.TextXAlignment = Enum.TextXAlignment.Center
			ActionTooltipText.TextYAlignment = Enum.TextYAlignment.Center
			ActionTooltipText.ZIndex = 501

			local activeTooltipBtn = nil
			local function showActionTooltip(btn, text)
				activeTooltipBtn = btn
				ActionTooltipText.Text = text
				local curScale = (MainScale and MainScale.Scale > 0) and MainScale.Scale or 1
				local framePos = MainFrame.AbsolutePosition
				local btnPos = btn.AbsolutePosition
				local btnSize = btn.AbsoluteSize

				local tx = ((btnPos.X - framePos.X) + btnSize.X + 8) / curScale
				local ty = ((btnPos.Y - framePos.Y) + (btnSize.Y / 2) - 14) / curScale
				ActionTooltip.Position = UDim2.new(0, tx, 0, ty)
				ActionTooltip.Visible = true

				createTween(ActionTooltip, 0.18, { BackgroundTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				createTween(ActionTooltipText, 0.18, { TextTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				createTween(ActionTooltipStroke, 0.18, { Transparency = 0.5 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			end

			local function hideActionTooltip(btn)
				if activeTooltipBtn == btn or btn == nil then
					activeTooltipBtn = nil
					createTween(ActionTooltip, 0.15, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					createTween(ActionTooltipText, 0.15, { TextTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					local tw = createTween(ActionTooltipStroke, 0.15, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					if tw then
						tw.Completed:Connect(function()
							if not activeTooltipBtn then
								ActionTooltip.Visible = false
							end
						end)
					else
						ActionTooltip.Visible = false
					end
				end
			end

			local HeaderActions = Instance.new("Frame")
			HeaderActions.Name = "HeaderActions"
			HeaderActions.Parent = PresetsHeaderFrame
			HeaderActions.AnchorPoint = Vector2.new(1, 0.5)
			HeaderActions.Position = UDim2.new(1, -4, 0.5, 0)
			HeaderActions.Size = UDim2.new(0, 86, 0, 26)
			HeaderActions.BackgroundTransparency = 1
			HeaderActions.ZIndex = 225

			local function createHeaderActionBtn(name, iconId, xOffset, tooltipText, onClick)
				local btn = Instance.new("TextButton")
				btn.Name = name
				btn.Parent = HeaderActions
				btn.AnchorPoint = Vector2.new(0, 0.5)
				btn.Position = UDim2.new(0, xOffset, 0.5, 0)
				btn.Size = UDim2.new(0, 26, 0, 26)
				btn.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
				btn.BackgroundTransparency = 1
				btn.BorderSizePixel = 0
				btn.AutoButtonColor = false
				btn.Text = ""
				btn.ZIndex = 226

				local btnCorner = Instance.new("UICorner")
				btnCorner.CornerRadius = UDim.new(0, 5)
				btnCorner.Parent = btn

				local icon = Instance.new("ImageLabel")
				icon.Name = "Icon"
				icon.Parent = btn
				icon.AnchorPoint = Vector2.new(0.5, 0.5)
				icon.Position = UDim2.new(0.5, 0, 0.5, 0)
				icon.Size = UDim2.new(0, 16, 0, 16)
				icon.BackgroundTransparency = 1
				icon.Image = getCustomIcon(iconId)
				icon.ImageColor3 = Color3.fromRGB(150, 158, 180)
				icon.ScaleType = Enum.ScaleType.Fit
				icon.ZIndex = 227

				btn.MouseEnter:Connect(function()
					createTween(btn, 0.12, { BackgroundTransparency = 0 })
					createTween(icon, 0.12, { ImageColor3 = THEME.TextPrimary })
					if tooltipText and tooltipText ~= "" then
						showActionTooltip(btn, tooltipText)
					end
				end)
				btn.MouseLeave:Connect(function()
					createTween(btn, 0.12, { BackgroundTransparency = 1 })
					createTween(icon, 0.12, { ImageColor3 = Color3.fromRGB(150, 158, 180) })
					hideActionTooltip(btn)
				end)

				btn.MouseButton1Click:Connect(function()
					if onClick then onClick() end
				end)

				return btn
			end

			local PromptModal = Instance.new("Frame")
			PromptModal.Name = "PromptModal"
			PromptModal.Parent = PresetsContent
			PromptModal.Size = UDim2.new(1, 20, 1, 20)
			PromptModal.Position = UDim2.new(0, -10, 0, -10)
			PromptModal.BackgroundColor3 = Color3.fromRGB(8, 9, 14)
			PromptModal.BackgroundTransparency = 0.15
			PromptModal.BorderSizePixel = 0
			PromptModal.ZIndex = 240
			PromptModal.Visible = false

			local PromptModalCorner = Instance.new("UICorner")
			PromptModalCorner.CornerRadius = UDim.new(0, 16)
			PromptModalCorner.Parent = PromptModal

			local PromptCard = Instance.new("Frame")
			PromptCard.Name = "PromptCard"
			PromptCard.Parent = PromptModal
			PromptCard.AnchorPoint = Vector2.new(0.5, 0.5)
			PromptCard.Position = UDim2.new(0.5, 0, 0.5, 0)
			PromptCard.Size = UDim2.new(0, 250, 0, 130)
			PromptCard.BackgroundColor3 = THEME.ModalBg
			PromptCard.BorderSizePixel = 0
			PromptCard.ZIndex = 241

			local PromptCardCorner = Instance.new("UICorner")
			PromptCardCorner.CornerRadius = UDim.new(0, 16)
			PromptCardCorner.Parent = PromptCard

			local PromptCardStroke = Instance.new("UIStroke")
			PromptCardStroke.Parent = PromptCard
			PromptCardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			PromptCardStroke.Color = THEME.CardStroke
			PromptCardStroke.Transparency = THEME.CardStrokeTransparency
			PromptCardStroke.Thickness = 1.2

			local PromptTitle = Instance.new("TextLabel")
			PromptTitle.Name = "PromptTitle"
			PromptTitle.Parent = PromptCard
			PromptTitle.BackgroundTransparency = 1
			PromptTitle.Size = UDim2.new(1, -20, 0, 20)
			PromptTitle.Position = UDim2.new(0, 10, 0, 10)
			PromptTitle.FontFace = FONT_MUSEO_700
			PromptTitle.Text = "New Preset"
			PromptTitle.TextColor3 = THEME.TextPrimary
			PromptTitle.TextSize = 13
			PromptTitle.TextXAlignment = Enum.TextXAlignment.Left
			PromptTitle.ZIndex = 242

			local PromptInputFrame = Instance.new("Frame")
			PromptInputFrame.Name = "PromptInputFrame"
			PromptInputFrame.Parent = PromptCard
			PromptInputFrame.Size = UDim2.new(1, -20, 0, 28)
			PromptInputFrame.Position = UDim2.new(0, 10, 0, 36)
			PromptInputFrame.BackgroundColor3 = Color3.fromRGB(12, 13, 20)
			PromptInputFrame.BorderSizePixel = 0
			PromptInputFrame.ZIndex = 242

			local PromptInputCorner = Instance.new("UICorner")
			PromptInputCorner.CornerRadius = UDim.new(0, 5)
			PromptInputCorner.Parent = PromptInputFrame

			local PromptInput = Instance.new("TextBox")
			PromptInput.Name = "PromptInput"
			PromptInput.Parent = PromptInputFrame
			PromptInput.BackgroundTransparency = 1
			PromptInput.Size = UDim2.new(1, -12, 1, 0)
			PromptInput.Position = UDim2.new(0, 6, 0, 0)
			PromptInput.FontFace = FONT_MUSEO_500
			PromptInput.Text = ""
			PromptInput.PlaceholderText = "Enter name..."
			PromptInput.TextColor3 = THEME.TextPrimary
			PromptInput.PlaceholderColor3 = THEME.TextMuted
			PromptInput.TextSize = 11.5
			PromptInput.ClearTextOnFocus = false
			PromptInput.TextXAlignment = Enum.TextXAlignment.Left
			PromptInput.ZIndex = 243

			local PromptConfirmBtn = Instance.new("TextButton")
			PromptConfirmBtn.Name = "ConfirmBtn"
			PromptConfirmBtn.Parent = PromptCard
			PromptConfirmBtn.Size = UDim2.new(0, 106, 0, 28)
			PromptConfirmBtn.Position = UDim2.new(0, 10, 1, -38)
			PromptConfirmBtn.BackgroundColor3 = Color3.fromRGB(56, 130, 255)
			PromptConfirmBtn.BorderSizePixel = 0
			PromptConfirmBtn.FontFace = FONT_MUSEO_700
			PromptConfirmBtn.Text = "Confirm"
			PromptConfirmBtn.TextColor3 = THEME.TextPrimary
			PromptConfirmBtn.TextSize = 12
			PromptConfirmBtn.AutoButtonColor = false
			PromptConfirmBtn.ZIndex = 242

			local PromptConfirmCorner = Instance.new("UICorner")
			PromptConfirmCorner.CornerRadius = UDim.new(0, 5)
			PromptConfirmCorner.Parent = PromptConfirmBtn

			local PromptCancelBtn = Instance.new("TextButton")
			PromptCancelBtn.Name = "CancelBtn"
			PromptCancelBtn.Parent = PromptCard
			PromptCancelBtn.Size = UDim2.new(0, 106, 0, 28)
			PromptCancelBtn.Position = UDim2.new(1, -116, 1, -38)
			PromptCancelBtn.BackgroundColor3 = Color3.fromRGB(26, 28, 40)
			PromptCancelBtn.BorderSizePixel = 0
			PromptCancelBtn.FontFace = FONT_MUSEO_600
			PromptCancelBtn.Text = "Cancel"
			PromptCancelBtn.TextColor3 = THEME.TextSecondary
			PromptCancelBtn.TextSize = 12
			PromptCancelBtn.AutoButtonColor = false
			PromptCancelBtn.ZIndex = 242

			local PromptCancelCorner = Instance.new("UICorner")
			PromptCancelCorner.CornerRadius = UDim.new(0, 5)
			PromptCancelCorner.Parent = PromptCancelBtn

			local currentPromptCallback = nil
			local function showPrompt(title, defaultText, placeholder, confirmText, callback)
				PromptTitle.Text = title
				PromptInput.Text = defaultText or ""
				PromptInput.PlaceholderText = placeholder or ""
				PromptConfirmBtn.Text = confirmText or "Confirm"
				currentPromptCallback = callback
				PromptModal.Visible = true
				PromptInput:CaptureFocus()
			end

			local function hidePrompt()
				PromptModal.Visible = false
				currentPromptCallback = nil
			end

			PromptConfirmBtn.MouseButton1Click:Connect(function()
				local val = PromptInput.Text:match("^%s*(.-)%s*$")
				if val and val ~= "" and currentPromptCallback then
					currentPromptCallback(val)
				end
				hidePrompt()
			end)

			PromptCancelBtn.MouseButton1Click:Connect(hidePrompt)

			local exportImportBtn = createHeaderActionBtn("ExportImportBtn", "SaveAlt", 0, "Automatic Save", function()
				local clip = ""
				pcall(function()
					if getclipboard then clip = getclipboard()
					elseif fromclipboard then clip = fromclipboard() end
				end)
				if clip and type(clip) == "string" and (clip:find('"') or clip:find('{')) then
					local name = ConfigManager.GetNextDefaultName()
					ConfigManager.ImportFromString(name, clip)
				elseif ConfigManager.ActivePreset ~= "" then
					ConfigManager.ExportToClipboard(ConfigManager.ActivePreset)
				else
					notifyUser("Presets", "Copy JSON to clipboard to import, or select a preset", 2)
				end
			end)

			local trashBtn = createHeaderActionBtn("TrashBtn", "Delete", 30, "Delete", function()
				if ConfigManager.ActivePreset ~= "" then
					ConfigManager.DeleteConfig(ConfigManager.ActivePreset)
				else
					notifyUser("Presets", "No active preset selected to delete", 2)
				end
			end)

			local addBtn = createHeaderActionBtn("AddBtn", "Plus", 60, "Create", function()
				local defName = ConfigManager.GetNextDefaultName()
				ConfigManager.CreateConfig(defName)
			end)

			local HeaderDivider = Instance.new("Frame")
			HeaderDivider.Name = "HeaderDivider"
			HeaderDivider.Parent = PresetsContent
			HeaderDivider.Position = UDim2.new(0, 0, 0, 35)
			HeaderDivider.Size = UDim2.new(1, 0, 0, 1)
			HeaderDivider.BackgroundColor3 = Color3.fromRGB(24, 28, 40)
			HeaderDivider.BackgroundTransparency = 0.55
			HeaderDivider.BorderSizePixel = 0
			HeaderDivider.ZIndex = 224

			local SearchSortHolder = Instance.new("Frame")
			SearchSortHolder.Name = "SearchSortHolder"
			SearchSortHolder.Parent = PresetsContent
			SearchSortHolder.BackgroundTransparency = 1
			SearchSortHolder.Size = UDim2.new(1, 0, 0, 28)
			SearchSortHolder.Position = UDim2.new(0, 0, 0, 44)
			SearchSortHolder.ZIndex = 224

			local SearchBox = Instance.new("Frame")
			SearchBox.Name = "SearchBox"
			SearchBox.Parent = SearchSortHolder
			SearchBox.Size = UDim2.new(1, -32, 1, 0)
			SearchBox.Position = UDim2.new(0, 0, 0, 0)
			SearchBox.BackgroundColor3 = THEME.PresetSearchBg
			SearchBox.BorderSizePixel = 0
			SearchBox.ZIndex = 225

			local SearchBoxCorner = Instance.new("UICorner")
			SearchBoxCorner.CornerRadius = UDim.new(0, 6)
			SearchBoxCorner.Parent = SearchBox

			local SearchBoxStroke = Instance.new("UIStroke")
			SearchBoxStroke.Parent = SearchBox
			SearchBoxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			SearchBoxStroke.Color = THEME.CardStroke
			SearchBoxStroke.Transparency = THEME.ValueStrokeTransparency
			SearchBoxStroke.Thickness = 1.0

			local SearchIcon = Instance.new("ImageLabel")
			SearchIcon.Name = "SearchIcon"
			SearchIcon.Parent = SearchBox
			SearchIcon.AnchorPoint = Vector2.new(0, 0.5)
			SearchIcon.Position = UDim2.new(0, 8, 0.5, 0)
			SearchIcon.Size = UDim2.new(0, 12, 0, 12)
			SearchIcon.BackgroundTransparency = 1
			SearchIcon.Image = "rbxassetid://" .. tostring(SEARCH_ICON_ID)
			SearchIcon.ImageColor3 = Color3.fromRGB(110, 118, 140)
			SearchIcon.ScaleType = Enum.ScaleType.Fit
			SearchIcon.ZIndex = 226

			local SearchPlaceholder = Instance.new("TextLabel")
			SearchPlaceholder.Name = "SearchPlaceholder"
			SearchPlaceholder.Parent = SearchBox
			SearchPlaceholder.BackgroundTransparency = 1
			SearchPlaceholder.Size = UDim2.new(1, -50, 1, 0)
			SearchPlaceholder.Position = UDim2.new(0, 25, 0, 0)
			SearchPlaceholder.FontFace = FONT_MUSEO_500
			SearchPlaceholder.Text = "Search"
			SearchPlaceholder.TextColor3 = Color3.fromRGB(90, 96, 118)
			SearchPlaceholder.TextSize = 11.5
			SearchPlaceholder.TextXAlignment = Enum.TextXAlignment.Left
			SearchPlaceholder.ZIndex = 226

			local SearchInput = Instance.new("TextBox")
			SearchInput.Name = "SearchInput"
			SearchInput.Parent = SearchBox
			SearchInput.BackgroundTransparency = 1
			SearchInput.Size = UDim2.new(1, -44, 1, 0)
			SearchInput.Position = UDim2.new(0, 25, 0, 0)
			SearchInput.FontFace = FONT_MUSEO_500
			SearchInput.Text = ""
			SearchInput.PlaceholderText = ""
			SearchInput.TextColor3 = THEME.TextPrimary
			SearchInput.TextSize = 11.5
			SearchInput.ClearTextOnFocus = false
			SearchInput.TextXAlignment = Enum.TextXAlignment.Left
			SearchInput.ZIndex = 226

			local ClearSearchBtn = Instance.new("ImageButton")
			ClearSearchBtn.Name = "ClearSearchBtn"
			ClearSearchBtn.Parent = SearchBox
			ClearSearchBtn.AnchorPoint = Vector2.new(1, 0.5)
			ClearSearchBtn.Position = UDim2.new(1, -6, 0.5, 0)
			ClearSearchBtn.Size = UDim2.new(0, 12, 0, 12)
			ClearSearchBtn.BackgroundTransparency = 1
			ClearSearchBtn.Image = getCustomIcon("Close")
			ClearSearchBtn.ImageColor3 = Color3.fromRGB(150, 158, 180)
			ClearSearchBtn.ImageTransparency = 1
			ClearSearchBtn.Visible = false
			ClearSearchBtn.ZIndex = 227

			SearchBox.MouseEnter:Connect(function()
				if not SearchInput:IsFocused() then
					createTween(SearchBox, 0.16, { BackgroundColor3 = Color3.fromRGB(26, 26, 36) })
					createTween(SearchBoxStroke, 0.16, { Transparency = 0.88, Color = THEME.CardStroke })
					createTween(SearchIcon, 0.16, { ImageColor3 = Color3.fromRGB(150, 158, 185) })
				end
			end)
			SearchBox.MouseLeave:Connect(function()
				if not SearchInput:IsFocused() then
					createTween(SearchBox, 0.16, { BackgroundColor3 = THEME.PresetSearchBg })
					createTween(SearchBoxStroke, 0.16, { Transparency = THEME.ValueStrokeTransparency, Color = THEME.CardStroke })
					createTween(SearchIcon, 0.16, { ImageColor3 = Color3.fromRGB(110, 118, 140) })
				end
			end)

			SearchInput.Focused:Connect(function()
				createTween(SearchBox, 0.20, { BackgroundColor3 = Color3.fromRGB(24, 24, 33) })
				createTween(SearchBoxStroke, 0.20, { Transparency = 0.05, Color = THEME.Accent, Thickness = 1.2 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				createTween(SearchIcon, 0.20, { ImageColor3 = THEME.Accent }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			end)
			SearchInput.FocusLost:Connect(function()
				createTween(SearchBox, 0.20, { BackgroundColor3 = THEME.PresetSearchBg })
				createTween(SearchBoxStroke, 0.20, { Transparency = THEME.ValueStrokeTransparency, Color = THEME.CardStroke, Thickness = 1.0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				createTween(SearchIcon, 0.20, { ImageColor3 = Color3.fromRGB(110, 118, 140) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			end)

			ClearSearchBtn.MouseEnter:Connect(function()
				createTween(ClearSearchBtn, 0.12, { ImageColor3 = THEME.TextPrimary, ImageTransparency = 0 })
			end)
			ClearSearchBtn.MouseLeave:Connect(function()
				createTween(ClearSearchBtn, 0.12, { ImageColor3 = Color3.fromRGB(150, 158, 180), ImageTransparency = 0.35 })
			end)
			ClearSearchBtn.MouseButton1Click:Connect(function()
				SearchInput.Text = ""
				SearchInput:CaptureFocus()
			end)

			local SortBtn = Instance.new("TextButton")
			SortBtn.Name = "SortBtn"
			SortBtn.Parent = SearchSortHolder
			SortBtn.AnchorPoint = Vector2.new(1, 0)
			SortBtn.Position = UDim2.new(1, 0, 0, 0)
			SortBtn.Size = UDim2.new(0, 26, 1, 0)
			SortBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
			SortBtn.BackgroundTransparency = 1
			SortBtn.BorderSizePixel = 0
			SortBtn.AutoButtonColor = false
			SortBtn.Text = ""
			SortBtn.ZIndex = 225

			local SortCorner = Instance.new("UICorner")
			SortCorner.CornerRadius = UDim.new(0, 5)
			SortCorner.Parent = SortBtn

			local SortIcon = Instance.new("ImageLabel")
			SortIcon.Name = "SortIcon"
			SortIcon.Parent = SortBtn
			SortIcon.AnchorPoint = Vector2.new(0.5, 0.5)
			SortIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
			SortIcon.Size = UDim2.new(0, 15, 0, 15)
			SortIcon.BackgroundTransparency = 1
			SortIcon.Image = getCustomIcon("SortAsc")
			SortIcon.ImageColor3 = Color3.fromRGB(150, 158, 180)
			SortIcon.ScaleType = Enum.ScaleType.Fit
			SortIcon.ZIndex = 226

			SortBtn.MouseEnter:Connect(function()
				createTween(SortBtn, 0.12, { BackgroundTransparency = 0 })
				createTween(SortIcon, 0.12, { ImageColor3 = THEME.TextPrimary })
				showActionTooltip(SortBtn, "Sort")
			end)
			SortBtn.MouseLeave:Connect(function()
				createTween(SortBtn, 0.12, { BackgroundTransparency = 1 })
				createTween(SortIcon, 0.12, { ImageColor3 = Color3.fromRGB(150, 158, 180) })
				hideActionTooltip(SortBtn)
			end)

			local sortMode = "asc"
			SortBtn.MouseButton1Click:Connect(function()
				if sortMode == "asc" then
					sortMode = "desc"
					SortIcon.Image = getCustomIcon("SortDesc")
					createTween(SortIcon, 0.22, { Rotation = 180 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				else
					sortMode = "asc"
					SortIcon.Image = getCustomIcon("SortAsc")
					createTween(SortIcon, 0.22, { Rotation = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				end
				if renderPresets then
					renderPresets(true)
				end
			end)

			local SearchDivider = Instance.new("Frame")
			SearchDivider.Name = "SearchDivider"
			SearchDivider.Parent = PresetsContent
			SearchDivider.Position = UDim2.new(0, 0, 0, 80)
			SearchDivider.Size = UDim2.new(1, 0, 0, 1)
			SearchDivider.BackgroundColor3 = Color3.fromRGB(24, 28, 40)
			SearchDivider.BackgroundTransparency = 0.55
			SearchDivider.BorderSizePixel = 0
			SearchDivider.ZIndex = 224

			local PresetsScroll = Instance.new("ScrollingFrame")
			PresetsScroll.Name = "PresetsScroll"
			PresetsScroll.Parent = PresetsContent
			PresetsScroll.BackgroundTransparency = 1
			PresetsScroll.BorderSizePixel = 0
			PresetsScroll.Position = UDim2.new(0, -4, 0, 88)
			PresetsScroll.Size = UDim2.new(1, 8, 1, -88)
			PresetsScroll.ScrollBarThickness = 0
			PresetsScroll.ScrollBarImageTransparency = 1
			PresetsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
			PresetsScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
			PresetsScroll.ScrollingDirection = Enum.ScrollingDirection.Y
			PresetsScroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
			PresetsScroll.ClipsDescendants = true
			PresetsScroll.ZIndex = 225

			local PresetsScrollPadding = Instance.new("UIPadding")
			PresetsScrollPadding.Parent = PresetsScroll
			PresetsScrollPadding.PaddingTop = UDim.new(0, 1)
			PresetsScrollPadding.PaddingBottom = UDim.new(0, 3)
			PresetsScrollPadding.PaddingLeft = UDim.new(0, 0)
			PresetsScrollPadding.PaddingRight = UDim.new(0, 0)

			local function updatePresetPosition()
				if not presetMenuOpen or not DropdownBtn or not DropdownBtn.Parent then return end
				local curScale = (MainScale and MainScale.Scale > 0) and MainScale.Scale or 1
				local framePos = MainFrame.AbsolutePosition
				local btnPos = DropdownBtn.AbsolutePosition
				local btnSize = DropdownBtn.AbsoluteSize

				local btnLocalCenterX = ((btnPos.X - framePos.X) + (btnSize.X / 2)) / curScale
				local btnLocalBottomY = ((btnPos.Y - framePos.Y) + btnSize.Y) / curScale

				local popupX = math.floor(btnLocalCenterX - (PRESET_POPUP_WIDTH / 2))
				local popupY = math.floor(btnLocalBottomY + 6)

				local newPopupPos = UDim2.new(0, popupX, 0, popupY)
				if PresetsPopup.Position ~= newPopupPos then
					PresetsPopup.Position = newPopupPos
					PresetsShadow.Position = UDim2.new(0, popupX - 9, 0, popupY - 9)
				end
			end

			renderPresets = function(animated)
				local list = ConfigManager.GetPresetsList()
				local query = SearchInput.Text:lower():match("^%s*(.-)%s*$") or ""

				local filtered = {}
				for _, p in ipairs(list) do
					if query == "" or p.Name:lower():find(query, 1, true) then
						table.insert(filtered, p)
					end
				end

				if sortMode == "asc" then
					table.sort(filtered, function(a, b) return a.Name:lower() < b.Name:lower() end)
				elseif sortMode == "desc" then
					table.sort(filtered, function(a, b) return a.Name:lower() > b.Name:lower() end)
				end

				local count = #filtered
				local targetPopupH
				local scrollHeight
				if count == 0 then
					scrollHeight = 0
					targetPopupH = 114
				else
					local visibleCount = math.clamp(count, 1, 3)
					local listH = (visibleCount * 34) + math.max(0, (visibleCount - 1) * 5)
					scrollHeight = listH + 6
					targetPopupH = 88 + scrollHeight + 14
				end

				local animDuration = 0.26
				createTween(PresetsScroll, animDuration, { Size = UDim2.new(1, 8, 0, scrollHeight) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				createTween(PresetsPopup, animDuration, { Size = UDim2.new(0, PRESET_POPUP_WIDTH, 0, targetPopupH) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				createTween(PresetsShadow, animDuration, { Size = UDim2.new(0, PRESET_POPUP_WIDTH + 18, 0, targetPopupH + 18) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

				local ITEM_STEP = 39
				local newCardIndices = {}

				local existingCards = {}
				for _, child in ipairs(PresetsScroll:GetChildren()) do
					if child:IsA("TextButton") and child.Name:find("PresetCard$") then
						local pName = child.Name:gsub("PresetCard$", "")
						existingCards[pName] = child
					end
				end

				for pName, card in pairs(existingCards) do
					local stillInList = false
					for _, p in ipairs(filtered) do
						if p.Name == pName then
							stillInList = true
							break
						end
					end
					if not stillInList then
						if animated then
							local nameLbl = card:FindFirstChild("PresetName")
							local cStroke = card:FindFirstChildOfClass("UIStroke")
							createTween(card, 0.14, { BackgroundTransparency = 1, Size = UDim2.new(1, -8, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							if nameLbl then createTween(nameLbl, 0.14, { TextTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) end
							if cStroke then createTween(cStroke, 0.14, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) end
							task.delay(0.16, function()
								if card and card.Parent then card:Destroy() end
							end)
						else
							card:Destroy()
						end
						existingCards[pName] = nil
						previousCardIndices[pName] = nil
					end
				end

				for idx, preset in ipairs(filtered) do
					newCardIndices[preset.Name] = idx
					local isActive = (preset.Name == ConfigManager.ActivePreset)
					local oldIdx = previousCardIndices[preset.Name]

					local card = existingCards[preset.Name]
					local isNewCard = false
					local nameLabel = nil
					local cardStroke = nil

					if not card then
						isNewCard = true
						card = Instance.new("TextButton")
						card.Name = preset.Name .. "PresetCard"
						card.Parent = PresetsScroll
						card.AnchorPoint = Vector2.new(0, 0)
						card.Size = UDim2.new(1, -8, 0, 34)
						card.BackgroundColor3 = THEME.PresetCardBg
						card.BorderSizePixel = 0
						card.AutoButtonColor = false
						card.Text = ""
						card.ZIndex = 226

						local cardCorner = Instance.new("UICorner")
						cardCorner.CornerRadius = UDim.new(0, 7)
						cardCorner.Parent = card

						cardStroke = Instance.new("UIStroke")
						cardStroke.Name = "CardStroke"
						cardStroke.Parent = card
						cardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						cardStroke.Color = isActive and THEME.Accent or Color3.fromRGB(32, 36, 50)
						cardStroke.Thickness = isActive and 1.3 or 1.0

						nameLabel = Instance.new("TextLabel")
						nameLabel.Name = "PresetName"
						nameLabel.Parent = card
						nameLabel.BackgroundTransparency = 1
						nameLabel.Size = UDim2.new(1, -38, 1, 0)
						nameLabel.Position = UDim2.new(0, 12, 0, 0)
						nameLabel.FontFace = FONT_MUSEO_600
						nameLabel.Text = preset.Name
						nameLabel.TextColor3 = Color3.fromRGB(240, 242, 250)
						nameLabel.TextSize = 13
						nameLabel.TextXAlignment = Enum.TextXAlignment.Left
						nameLabel.TextYAlignment = Enum.TextYAlignment.Center
						nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
						nameLabel.ZIndex = 227

						local rowActions = Instance.new("Frame")
						rowActions.Name = "RowActions"
						rowActions.Parent = card
						rowActions.AnchorPoint = Vector2.new(1, 0.5)
						rowActions.Position = UDim2.new(1, -8, 0.5, 0)
						rowActions.Size = UDim2.new(0, 22, 0, 22)
						rowActions.BackgroundTransparency = 1
						rowActions.ZIndex = 227

						local statusBtn = Instance.new("TextButton")
						statusBtn.Name = "StatusBtn"
						statusBtn.Parent = rowActions
						statusBtn.Size = UDim2.new(1, 0, 1, 0)
						statusBtn.Position = UDim2.new(0, 0, 0, 0)
						statusBtn.BackgroundTransparency = 1
						statusBtn.Text = ""
						statusBtn.AutoButtonColor = false
						statusBtn.ZIndex = 228

						local statusIcon = Instance.new("ImageLabel")
						statusIcon.Name = "StatusIcon"
						statusIcon.Parent = statusBtn
						statusIcon.AnchorPoint = Vector2.new(0.5, 0.5)
						statusIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
						statusIcon.Size = UDim2.new(0, 13, 0, 13)
						statusIcon.BackgroundTransparency = 1
						statusIcon.Image = isActive and getCustomIcon("Save") or getCustomIcon("Cloud")
						statusIcon.ImageColor3 = isActive and THEME.TextPrimary or THEME.TextMuted
						statusIcon.ScaleType = Enum.ScaleType.Fit
						statusIcon.ZIndex = 229

						statusBtn.MouseEnter:Connect(function()
							createTween(statusIcon, 0.12, { ImageColor3 = THEME.Accent })
						end)
						statusBtn.MouseLeave:Connect(function()
							createTween(statusIcon, 0.12, { ImageColor3 = isActive and THEME.TextPrimary or THEME.TextMuted })
						end)

						statusBtn.MouseButton1Click:Connect(function()
							if ConfigManager.ActivePreset == preset.Name then
								ConfigManager.SaveConfig(preset.Name)
							else
								ConfigManager.LoadConfig(preset.Name)
							end
							if renderPresets then
								renderPresets(false)
							end
						end)

						card.MouseEnter:Connect(function()
							createTween(card, 0.12, { BackgroundColor3 = THEME.PresetCardHover })
						end)
						card.MouseLeave:Connect(function()
							createTween(card, 0.12, { BackgroundColor3 = THEME.PresetCardBg })
						end)

						card.MouseButton1Click:Connect(function()
							ConfigManager.LoadConfig(preset.Name)
							if renderPresets then
								renderPresets(false)
							end
						end)
					else
						cardStroke = card:FindFirstChildOfClass("UIStroke")
						nameLabel = card:FindFirstChild("PresetName")
						if cardStroke then
							createTween(cardStroke, 0.14, {
								Color = isActive and THEME.Accent or Color3.fromRGB(32, 36, 50),
								Transparency = isActive and 0.15 or 0.45
							})
							cardStroke.Thickness = isActive and 1.3 or 1.0
						end
						local sBtn = card:FindFirstChild("StatusBtn", true)
						local sIcon = sBtn and sBtn:FindFirstChildOfClass("ImageLabel")
						if sIcon then
							sIcon.Image = isActive and getCustomIcon("Save") or getCustomIcon("Cloud")
							createTween(sIcon, 0.14, {
								ImageColor3 = isActive and THEME.TextPrimary or THEME.TextMuted
							})
						end
					end

					local targetY = (idx - 1) * ITEM_STEP + 1
					local targetPos = UDim2.new(0, 4, 0, targetY)

					if animated then
						if isNewCard then
							card.Position = UDim2.new(0, 4, 0, targetY + 6)
							card.BackgroundTransparency = 1
							if nameLabel then nameLabel.TextTransparency = 1 end
							if cardStroke then cardStroke.Transparency = 1 end
							createTween(card, 0.24, { Position = targetPos, BackgroundTransparency = 0.1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							if nameLabel then createTween(nameLabel, 0.24, { TextTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) end
							if cardStroke then createTween(cardStroke, 0.24, { Transparency = isActive and 0.15 or 0.45 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) end
						else

							createTween(card, 0.28, { Position = targetPos }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							local nameLbl = card:FindFirstChild("PresetName")
							local cStroke = card:FindFirstChildOfClass("UIStroke")

							createTween(card, 0.12, { BackgroundTransparency = 0.45 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							if nameLbl then createTween(nameLbl, 0.12, { TextTransparency = 0.40 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) end
							if cStroke then createTween(cStroke, 0.12, { Transparency = 0.75 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) end

							task.delay(0.11, function()
								if card and card.Parent then
									createTween(card, 0.17, { BackgroundTransparency = 0.1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
									if nameLbl then createTween(nameLbl, 0.17, { TextTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) end
									if cStroke then createTween(cStroke, 0.17, { Transparency = isActive and 0.15 or 0.45 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) end
								end
							end)
						end
					else
						card.Position = targetPos
						card.BackgroundTransparency = 0.1
						local nameLbl = card:FindFirstChild("PresetName")
						if nameLbl then nameLbl.TextTransparency = 0 end
						local cStroke = card:FindFirstChildOfClass("UIStroke")
						if cStroke then cStroke.Transparency = isActive and 0.15 or 0.45 end
					end
				end

				PresetsScroll.CanvasSize = UDim2.new(0, 0, 0, count * ITEM_STEP + 6)
				previousCardIndices = newCardIndices
			end

			SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
				local txt = SearchInput.Text
				if txt ~= "" then
					createTween(SearchPlaceholder, 0.16, { TextTransparency = 1, Position = UDim2.new(0, 30, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					ClearSearchBtn.Visible = true
					createTween(ClearSearchBtn, 0.16, { ImageTransparency = 0.35 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				else
					createTween(SearchPlaceholder, 0.16, { TextTransparency = 0, Position = UDim2.new(0, 25, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					createTween(ClearSearchBtn, 0.16, { ImageTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					task.delay(0.16, function()
						if SearchInput.Text == "" then ClearSearchBtn.Visible = false end
					end)
				end
				if renderPresets then renderPresets(true) end
			end)
			ConfigManager.OnPresetListUpdated = function()
				if renderPresets then renderPresets(true) end
			end
			ConfigManager.OnActivePresetChanged = function(newName)
				updatePresetButtonSize(newName)
				if renderPresets then renderPresets(false) end
			end

			updatePresetThemeAccent = function()
				BadgeCloudIcon.ImageColor3 = THEME.Accent
				BadgeLabel.TextColor3 = THEME.Accent
				if renderPresets then renderPresets(false) end
			end

			setPresetDropdownState = function(open)
				if open == presetMenuOpen then return end
				presetMenuOpen = open

				if open then
					if profileDropdownOpen and setProfileDropdownState then
						setProfileDropdownState(false)
					end
					if activeDropdown and pcall then
						pcall(function() activeDropdown:Destroy() end)
						activeDropdown = nil
					end

					updatePresetPosition()

					PresetDismissBackdrop.Visible = true
					PresetsShadow.Visible = true
					PresetsPopup.Visible = true

					renderPresets(true)

					createTween(PresetWidget, 0.22, { BackgroundColor3 = Color3.fromRGB(23, 25, 35) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					createTween(PresetStroke, 0.22, { Transparency = 0.82 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					createTween(PresetArrow, 0.22, { Rotation = 180, ImageColor3 = THEME.TextPrimary }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					createTween(PresetsShadow, 0.24, { ImageTransparency = 0.15 }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
					createTween(PresetsPopupStroke, 0.22, { Transparency = THEME.CardStrokeTransparency }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					if PresetsPopup:IsA("CanvasGroup") then
						PresetsPopup.GroupTransparency = 1
						createTween(PresetsPopup, 0.22, { GroupTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					end
				else
					hideActionTooltip()
					hidePrompt()
					PresetDismissBackdrop.Visible = false

					createTween(PresetWidget, 0.18, { BackgroundColor3 = THEME.TopBarBg }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					createTween(PresetStroke, 0.18, { Transparency = THEME.TopBarStrokeTransparency }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					createTween(PresetArrow, 0.18, { Rotation = 0, ImageColor3 = THEME.TextPrimary }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					createTween(PresetsShadow, 0.18, { ImageTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					createTween(PresetsPopupStroke, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					if PresetsPopup:IsA("CanvasGroup") then
						local tw = createTween(PresetsPopup, 0.18, { GroupTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						tw.Completed:Connect(function()
							if not presetMenuOpen then
								PresetsPopup.Visible = false
								PresetsShadow.Visible = false
							end
						end)
					else
						PresetsPopup.Visible = false
						PresetsShadow.Visible = false
					end
				end
			end

			local renderConn = RunService.RenderStepped:Connect(function()
				if presetMenuOpen then
					updatePresetPosition()
				end
			end)
			addCleanup(function()
				pcall(function() renderConn:Disconnect() end)
			end)

			PresetDismissBackdrop.MouseButton1Click:Connect(function()
				if PromptModal.Visible then
					hidePrompt()
					return
				end
				setPresetDropdownState(false)
			end)

			SaveBtn.MouseButton1Click:Connect(function()
				local targetName = ConfigManager.ActivePreset
				if targetName == "" then
					targetName = ConfigManager.GetNextDefaultName()
				end
				ConfigManager.SaveConfig(targetName)

				createTween(SaveIcon, 0.12, { ImageColor3 = Color3.fromRGB(56, 255, 130) })
				task.delay(0.25, function()
					createTween(SaveIcon, 0.15, { ImageColor3 = THEME.TextPrimary })
				end)
			end)

			DropdownBtn.MouseButton1Click:Connect(function()
				setPresetDropdownState(not presetMenuOpen)
			end)
		end
		initPresetsModalGUI()

	end

	local RightContent = Instance.new("Frame")
	RightContent.Name = "RightContent"
	RightContent.Parent = RightFrame
	RightContent.BackgroundTransparency = 1
	RightContent.Size = UDim2.new(1, -36, 1, -(TOP_DIVIDER_Y + 18))
	RightContent.Position = UDim2.new(0, 18, 0, TOP_DIVIDER_Y + 12)
	RightContent.ClipsDescendants = true
	RightContent.ZIndex = 5

	local PagesHolder = Instance.new("Frame")
	PagesHolder.Name = "PagesHolder"
	PagesHolder.Parent = RightContent
	PagesHolder.BackgroundTransparency = 1
	PagesHolder.Size = UDim2.new(1, 0, 1, 0)
	PagesHolder.ZIndex = 5

	local buttons = {}
	local settingsTabButton = nil
	local settingsWrapper = nil
	local orbEnabled = true
	local OrbButton = nil
	local pages = {}
	local previewRefreshCallbacks = {}
	local activePageName = nil
	local pageTransitionToken = 0

	local function applyButtonStyle(button, isActive, instant)
		button:SetAttribute("IsActive", isActive)
		local isHovered = button:GetAttribute("IsHovered") == true
		local isPressed = button:GetAttribute("IsPressed") == true
		local icon = button:FindFirstChild("Icon")
		local text = button:FindFirstChild("ButtonText")

		local bgTransparency = isActive and (isPressed and 0.85 or 0.90) or (isPressed and 0.88 or (isHovered and 0.94 or 1))
		local iconColor = isActive and THEME.Accent or (isHovered and THEME.TextPrimary or THEME.TextSecondary)
		local textColor = isActive and THEME.TextPrimary or (isHovered and THEME.TextPrimary or THEME.TextSecondary)

		if instant then
			button.BackgroundTransparency = bgTransparency
			button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			if icon then icon.ImageColor3 = iconColor end
			if text then text.TextColor3 = textColor end
		else
			createTween(button, 0.18, { BackgroundTransparency = bgTransparency, BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
			if icon then createTween(icon, 0.18, { ImageColor3 = iconColor }) end
			if text then createTween(text, 0.18, { TextColor3 = textColor }) end
		end
	end

	local function transitionToPage(pageName)
		if activePageName == pageName then return end
		local oldPageName = activePageName
		activePageName = pageName
		pageTransitionToken = pageTransitionToken + 1
		local currentToken = pageTransitionToken

		local currentPage = oldPageName and pages[oldPageName] or nil
		local nextPage = pages[pageName]
		if not nextPage then return end

		if not currentPage then
			nextPage.Visible = true
			nextPage.Position = UDim2.new(0, 0, 0, 0)
			if nextPage:IsA("CanvasGroup") then nextPage.GroupTransparency = 0 end
			return
		end

		if currentPage:IsA("CanvasGroup") then
			createTween(currentPage, 0.14, { GroupTransparency = 1, Position = UDim2.new(0, 0, 0, 12) }, Enum.EasingStyle.Cubic, Enum.EasingDirection.In)
		else
			createTween(currentPage, 0.14, { Position = UDim2.new(0, 0, 0, 12) }, Enum.EasingStyle.Cubic, Enum.EasingDirection.In)
		end

		task.delay(0.15, function()
			if pageTransitionToken ~= currentToken then return end

			currentPage.Visible = false
			currentPage.Position = UDim2.new(0, 0, 0, 0)
			if currentPage:IsA("CanvasGroup") then currentPage.GroupTransparency = 0 end

			nextPage.Position = UDim2.new(0, 0, 0, 12)
			if nextPage:IsA("CanvasGroup") then nextPage.GroupTransparency = 1 end
			nextPage.Visible = true

			if nextPage:IsA("CanvasGroup") then
				createTween(nextPage, 0.20, { GroupTransparency = 0, Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
			else
				createTween(nextPage, 0.20, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
			end

			task.delay(0.22, function()
				if pageTransitionToken ~= currentToken then return end

				for pName, pFrame in pairs(pages) do
					if pName ~= pageName then
						pFrame.Visible = false
						pFrame.Position = UDim2.new(0, 0, 0, 0)
						if pFrame:IsA("CanvasGroup") then pFrame.GroupTransparency = 0 end
					end
				end
				nextPage.Visible = true
				nextPage.Position = UDim2.new(0, 0, 0, 0)
				if nextPage:IsA("CanvasGroup") then nextPage.GroupTransparency = 0 end

				task.delay(0.04, function()
					for _, fn in ipairs(previewRefreshCallbacks) do pcall(fn) end
				end)
			end)
		end)
	end

	local function selectTab(button, pageName)
		if activeSubMenuCloseFn then
			pcall(activeSubMenuCloseFn)
		elseif activeSubMenuBackdrop then
			pcall(function() activeSubMenuBackdrop:Destroy() end)
			activeSubMenuBackdrop = nil
		end
		if activeDropdownCloseFn then
			pcall(activeDropdownCloseFn)
		elseif activeDropdownBackdrop then
			pcall(function() activeDropdownBackdrop:Destroy() end)
			activeDropdownBackdrop = nil
		end
		for _, btn in ipairs(buttons) do applyButtonStyle(btn, btn == button, false) end
		transitionToPage(pageName)
	end

	registerAccentRefresher(function()
		for _, btn in ipairs(buttons) do
			local isActive = btn:GetAttribute("IsActive") == true
			applyButtonStyle(btn, isActive, true)
		end
	end)

	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	local function updateDrag(input)
		local delta = input.Position - dragStart
		local newPos = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
		TweenService:Create(MainFrame, TweenInfo.new(0.08, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Position = newPos}):Play()
	end

	do

		local profileDropdownOpen = false
	local setProfileDropdownState = nil
	local colorPickerOpen = false
	local setColorPickerOpen = nil
	local scaleMenuOpen = false
	local setScaleMenuOpen = nil
	local selectScaleOption = nil
	local activeColorPickerDrag = nil

	local PROFILE_ARROW_IMAGE_ID = 99630341432099
	local PROFILE_DROPDOWN_WIDTH = 206
	local PROFILE_DROPDOWN_HEIGHT = 150
	local styleDropdownRow = nil
	local scaleDropdownRow = nil
	local scaleValLabel = nil

	local BottomLine = Instance.new("Frame")
	BottomLine.Name = "BottomLine"
	BottomLine.Size = UDim2.new(0, SIDEBAR_WIDTH - 28, 0, 1)
	BottomLine.Position = UDim2.new(0, 14, 1, -56)
	BottomLine.BackgroundColor3 = THEME.PanelDivider
	BottomLine.BackgroundTransparency = 0
	BottomLine.BorderSizePixel = 0
	BottomLine.ZIndex = 4
	BottomLine.Parent = MainFrame

	local BottomLineCorner = Instance.new("UICorner")
	BottomLineCorner.CornerRadius = UDim.new(0, 10)
	BottomLineCorner.Parent = BottomLine

	local ProfileFrame = Instance.new("Frame")
	ProfileFrame.Name = "ProfileFrame"
	ProfileFrame.Size = UDim2.new(0, SIDEBAR_WIDTH - 16, 0, 46)
	ProfileFrame.Position = UDim2.new(0, 8, 1, -51)
	ProfileFrame.BackgroundColor3 = THEME.ButtonBg
	ProfileFrame.BackgroundTransparency = 1
	ProfileFrame.BorderSizePixel = 0
	ProfileFrame.ZIndex = 5
	ProfileFrame.Parent = MainFrame

	local ProfileFrameCorner = Instance.new("UICorner")
	ProfileFrameCorner.CornerRadius = UDim.new(0, 8)
	ProfileFrameCorner.Parent = ProfileFrame

	local ProfileHitbox = Instance.new("TextButton")
	ProfileHitbox.Name = "ProfileHitbox"
	ProfileHitbox.Parent = ProfileFrame
	ProfileHitbox.Size = UDim2.new(1, 0, 1, 0)
	ProfileHitbox.BackgroundTransparency = 1
	ProfileHitbox.Text = ""
	ProfileHitbox.AutoButtonColor = false
	ProfileHitbox.ZIndex = 6

	local ProfileImageFrame = Instance.new("Frame")
	ProfileImageFrame.Name = "ProfileImageFrame"
	ProfileImageFrame.Parent = ProfileFrame
	ProfileImageFrame.Size = UDim2.new(0, 38, 0, 38)
	ProfileImageFrame.Position = UDim2.new(0, 4, 0.5, -19)
	ProfileImageFrame.BackgroundColor3 = THEME.PresetCardBg
	ProfileImageFrame.BorderSizePixel = 0
	ProfileImageFrame.ClipsDescendants = true
	ProfileImageFrame.ZIndex = 6

	local ProfileImageCorner = Instance.new("UICorner")
	ProfileImageCorner.CornerRadius = UDim.new(1, 0)
	ProfileImageCorner.Parent = ProfileImageFrame

	local ProfileImage = Instance.new("ImageLabel")
	ProfileImage.Name = "ProfileImage"
	ProfileImage.Parent = ProfileImageFrame
	ProfileImage.BackgroundTransparency = 1
	ProfileImage.Size = UDim2.new(1, 0, 1, 0)
	ProfileImage.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150"
	ProfileImage.ScaleType = Enum.ScaleType.Crop
	ProfileImage.ZIndex = 6

	local ProfileImageCorner2 = Instance.new("UICorner")
	ProfileImageCorner2.CornerRadius = UDim.new(1, 0)
	ProfileImageCorner2.Parent = ProfileImage

	task.spawn(function()
		pcall(function()
			local content, isReady = Players:GetUserThumbnailAsync(
				LocalPlayer.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size150x150
			)
			if isReady and content then
				ProfileImage.Image = content
			end
		end)
	end)

	local ProfileTextHolder = Instance.new("Frame")
	ProfileTextHolder.Name = "ProfileTextHolder"
	ProfileTextHolder.Parent = ProfileFrame
	ProfileTextHolder.BackgroundTransparency = 1
	ProfileTextHolder.Size = UDim2.new(1, -62, 0, 32)
	ProfileTextHolder.Position = UDim2.new(0, 48, 0.5, -16)
	ProfileTextHolder.ZIndex = 6

	local ProfileName = Instance.new("TextLabel")
	ProfileName.Name = "ProfileName"
	ProfileName.Parent = ProfileTextHolder
	ProfileName.BackgroundTransparency = 1
	ProfileName.Size = UDim2.new(1, 0, 0, 16)
	ProfileName.FontFace = FONT_MUSEO_700
	ProfileName.Text = LocalPlayer.DisplayName or LocalPlayer.Name or "User"
	ProfileName.TextColor3 = THEME.TextPrimary
	ProfileName.TextSize = 13
	ProfileName.TextXAlignment = Enum.TextXAlignment.Left
	ProfileName.TextYAlignment = Enum.TextYAlignment.Center
	ProfileName.ZIndex = 6

	local ProfileSub = Instance.new("TextLabel")
	ProfileSub.Name = "ProfileSub"
	ProfileSub.Parent = ProfileTextHolder
	ProfileSub.BackgroundTransparency = 1
	ProfileSub.Size = UDim2.new(1, 0, 0, 14)
	ProfileSub.Position = UDim2.new(0, 0, 0, 18)
	ProfileSub.FontFace = FONT_MUSEO_500
	ProfileSub.Text = "Lifetime"
	ProfileSub.TextColor3 = Color3.fromRGB(60, 64, 70)
	ProfileSub.TextSize = 11
	ProfileSub.TextXAlignment = Enum.TextXAlignment.Left
	ProfileSub.TextYAlignment = Enum.TextYAlignment.Center
	ProfileSub.ZIndex = 6

	local ProfileArrow = Instance.new("ImageLabel")
	ProfileArrow.Name = "ProfileArrow"
	ProfileArrow.Parent = ProfileFrame
	ProfileArrow.BackgroundTransparency = 1
	ProfileArrow.AnchorPoint = Vector2.new(1, 0.5)
	ProfileArrow.Size = UDim2.new(0, 10, 0, 10)
	ProfileArrow.Position = UDim2.new(1, -10, 0.5, 0)
	ProfileArrow.Image = "rbxassetid://" .. tostring(PROFILE_ARROW_IMAGE_ID)
	ProfileArrow.ScaleType = Enum.ScaleType.Fit
	ProfileArrow.ImageColor3 = THEME.TextSecondary
	ProfileArrow.ZIndex = 6

	ProfileHitbox.MouseEnter:Connect(function()
		local targetTrans = profileDropdownOpen and 0.79 or 0.86
		createTween(ProfileFrame, 0.15, { BackgroundTransparency = targetTrans, BackgroundColor3 = THEME.ButtonActive })
		ProfileArrow.ImageColor3 = THEME.TextPrimary
	end)

	ProfileHitbox.MouseLeave:Connect(function()
		local targetTrans = profileDropdownOpen and 0.79 or 1
		createTween(ProfileFrame, 0.15, { BackgroundTransparency = targetTrans, BackgroundColor3 = THEME.ButtonActive })
		ProfileArrow.ImageColor3 = profileDropdownOpen and THEME.TextPrimary or THEME.TextSecondary
	end)

	local ProfileDropdownShadow = Instance.new("ImageLabel")
	ProfileDropdownShadow.Name = "ProfileDropdownShadow"
	ProfileDropdownShadow.Parent = MainFrame
	ProfileDropdownShadow.AnchorPoint = Vector2.new(0, 0.5)
	ProfileDropdownShadow.Size = UDim2.new(0, PROFILE_DROPDOWN_WIDTH + 18, 0, PROFILE_DROPDOWN_HEIGHT + 18)
	ProfileDropdownShadow.Position = UDim2.new(0, 172 - 9, 1, -28)
	ProfileDropdownShadow.BackgroundTransparency = 1
	ProfileDropdownShadow.Image = mainShadowAsset
	ProfileDropdownShadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
	ProfileDropdownShadow.ImageTransparency = 1
	ProfileDropdownShadow.ScaleType = Enum.ScaleType.Slice
	ProfileDropdownShadow.SliceCenter = Rect.new(45, 45, 135, 135)
	ProfileDropdownShadow.SliceScale = 0.82
	ProfileDropdownShadow.ZIndex = 19
	ProfileDropdownShadow.Visible = false

	local ProfileDropdown = (function()
		local ok, cg = pcall(function() return Instance.new("CanvasGroup") end)
		if ok and cg then return cg end
		return Instance.new("Frame")
	end)()
	ProfileDropdown.Name = "ProfileDropdown"
	ProfileDropdown.Parent = MainFrame
	ProfileDropdown.AnchorPoint = Vector2.new(0, 0.5)
	ProfileDropdown.Size = UDim2.new(0, PROFILE_DROPDOWN_WIDTH, 0, PROFILE_DROPDOWN_HEIGHT)
	ProfileDropdown.Position = UDim2.new(0, 172, 1, -28)
	ProfileDropdown.BackgroundColor3 = THEME.ModalBg
	ProfileDropdown.BackgroundTransparency = 0
	if ProfileDropdown:IsA("CanvasGroup") then
		ProfileDropdown.GroupTransparency = 1
	end
	ProfileDropdown.BorderSizePixel = 0
	ProfileDropdown.Visible = false
	ProfileDropdown.ClipsDescendants = false
	ProfileDropdown.ZIndex = 20

	local ProfileDropdownCorner = Instance.new("UICorner")
	ProfileDropdownCorner.CornerRadius = UDim.new(0, 16)
	ProfileDropdownCorner.Parent = ProfileDropdown

	local ProfileDropdownStroke = Instance.new("UIStroke")
	ProfileDropdownStroke.Parent = ProfileDropdown
	ProfileDropdownStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ProfileDropdownStroke.Color = THEME.CardStroke
	ProfileDropdownStroke.Transparency = 1
	ProfileDropdownStroke.Thickness = 1.0

	local ProfileDropdownContent = Instance.new("Frame")
	ProfileDropdownContent.Name = "ProfileDropdownContent"
	ProfileDropdownContent.Parent = ProfileDropdown
	ProfileDropdownContent.BackgroundTransparency = 1
	ProfileDropdownContent.Size = UDim2.new(1, 0, 1, 0)
	ProfileDropdownContent.ZIndex = 21

	local ProfileDropdownPadding = Instance.new("UIPadding")
	ProfileDropdownPadding.Parent = ProfileDropdownContent
	ProfileDropdownPadding.PaddingTop = UDim.new(0, 12)
	ProfileDropdownPadding.PaddingBottom = UDim.new(0, 12)
	ProfileDropdownPadding.PaddingLeft = UDim.new(0, 10)
	ProfileDropdownPadding.PaddingRight = UDim.new(0, 10)

	local ProfileDropdownList = Instance.new("UIListLayout")
	ProfileDropdownList.Parent = ProfileDropdownContent
	ProfileDropdownList.FillDirection = Enum.FillDirection.Vertical
	ProfileDropdownList.SortOrder = Enum.SortOrder.LayoutOrder
	ProfileDropdownList.Padding = UDim.new(0, 6)

	local MenuHeader = Instance.new("Frame")
	MenuHeader.Name = "MenuHeader"
	MenuHeader.Parent = ProfileDropdownContent
	MenuHeader.Size = UDim2.new(1, 0, 0, 34)
	MenuHeader.BackgroundTransparency = 1
	MenuHeader.ZIndex = 21

	local MenuHeaderAvatarFrame = Instance.new("Frame")
	MenuHeaderAvatarFrame.Parent = MenuHeader
	MenuHeaderAvatarFrame.Size = UDim2.new(0, 40, 0, 40)
	MenuHeaderAvatarFrame.Position = UDim2.new(0, 0, 0.5, -20)
	MenuHeaderAvatarFrame.BackgroundColor3 = THEME.PresetCardBg
	MenuHeaderAvatarFrame.BorderSizePixel = 0
	MenuHeaderAvatarFrame.ClipsDescendants = true
	MenuHeaderAvatarFrame.ZIndex = 22

	local MenuHeaderAvatarCorner = Instance.new("UICorner")
	MenuHeaderAvatarCorner.CornerRadius = UDim.new(1, 0)
	MenuHeaderAvatarCorner.Parent = MenuHeaderAvatarFrame

	local MenuHeaderAvatar = Instance.new("ImageLabel")
	MenuHeaderAvatar.Parent = MenuHeaderAvatarFrame
	MenuHeaderAvatar.BackgroundTransparency = 1
	MenuHeaderAvatar.Size = UDim2.new(1, 0, 1, 0)
	MenuHeaderAvatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150"
	MenuHeaderAvatar.ScaleType = Enum.ScaleType.Crop
	MenuHeaderAvatar.ResampleMode = Enum.ResamplerMode.Default
	MenuHeaderAvatar.ZIndex = 22

	local MenuHeaderAvatarCorner2 = Instance.new("UICorner")
	MenuHeaderAvatarCorner2.CornerRadius = UDim.new(1, 0)
	MenuHeaderAvatarCorner2.Parent = MenuHeaderAvatar

	task.spawn(function()
		pcall(function()
			local content, isReady = Players:GetUserThumbnailAsync(
				LocalPlayer.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size150x150
			)
			if isReady and content then
				MenuHeaderAvatar.Image = content
			end
		end)
	end)

	local MenuHeaderName = Instance.new("TextLabel")
	MenuHeaderName.Parent = MenuHeader
	MenuHeaderName.BackgroundTransparency = 1
	MenuHeaderName.Size = UDim2.new(1, -50, 0, 18)
	MenuHeaderName.Position = UDim2.new(0, 48, 0, 0)
	MenuHeaderName.FontFace = FONT_MUSEO_700
	MenuHeaderName.Text = LocalPlayer.DisplayName or LocalPlayer.Name or "ISO"
	MenuHeaderName.TextColor3 = THEME.TextPrimary
	MenuHeaderName.TextSize = 14
	MenuHeaderName.TextXAlignment = Enum.TextXAlignment.Left
	MenuHeaderName.TextYAlignment = Enum.TextYAlignment.Center
	MenuHeaderName.ZIndex = 22

	local MenuHeaderAction = Instance.new("TextLabel")
	MenuHeaderAction.Parent = MenuHeader
	MenuHeaderAction.BackgroundTransparency = 1
	MenuHeaderAction.Size = UDim2.new(1, -50, 0, 14)
	MenuHeaderAction.Position = UDim2.new(0, 48, 0, 18)
	MenuHeaderAction.FontFace = FONT_MUSEO_600
	MenuHeaderAction.Text = "Renew"
	MenuHeaderAction.TextColor3 = THEME.Accent
	MenuHeaderAction.TextSize = 12
	MenuHeaderAction.TextXAlignment = Enum.TextXAlignment.Left
	MenuHeaderAction.TextYAlignment = Enum.TextYAlignment.Center
	MenuHeaderAction.ZIndex = 22

	registerAccentRefresher(function()
		MenuHeaderAction.TextColor3 = THEME.Accent
	end)

	local HeaderDivider = Instance.new("Frame")
	HeaderDivider.Parent = ProfileDropdownContent
	HeaderDivider.Size = UDim2.new(1, 0, 0, 1)
	HeaderDivider.BackgroundColor3 = THEME.Line
	HeaderDivider.BackgroundTransparency = THEME.LineTransparency
	HeaderDivider.BorderSizePixel = 0
	HeaderDivider.ZIndex = 21

	local function createProfileDropdownRow(parent, iconValue, titleText, valueText, rowType)
		local row = Instance.new("TextButton")
		row.Parent = parent
		row.Size = UDim2.new(1, 0, 0, 32)
		row.BackgroundColor3 = THEME.RowHover
		row.BackgroundTransparency = 1
		row.BorderSizePixel = 0
		row.AutoButtonColor = false
		row.Text = ""
		row.ZIndex = 22

		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 6)
		rowCorner.Parent = row

		row.MouseEnter:Connect(function()
			createTween(row, 0.14, { BackgroundTransparency = 0.20 })
		end)
		row.MouseLeave:Connect(function()
			createTween(row, 0.14, { BackgroundTransparency = 1 })
		end)

		local iconHolder = Instance.new("Frame")
		iconHolder.Parent = row
		iconHolder.Size = UDim2.new(0, 20, 0, 20)
		iconHolder.Position = UDim2.new(0, 6, 0.5, -10)
		iconHolder.BackgroundTransparency = 1
		iconHolder.ZIndex = 23

		if typeof(iconValue) == "number" then
			local icon = Instance.new("ImageLabel")
			icon.Parent = iconHolder
			icon.BackgroundTransparency = 1
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Position = UDim2.new(0.5, 0, 0.5, 0)
			icon.Size = UDim2.new(0, 14, 0, 14)
			icon.Image = "rbxassetid://" .. tostring(iconValue)
			icon.ImageColor3 = THEME.TextSecondary
			icon.ScaleType = Enum.ScaleType.Fit
			icon.ResampleMode = Enum.ResamplerMode.Default
			icon.ZIndex = 23
		end

		local title = Instance.new("TextLabel")
		title.Parent = row
		title.BackgroundTransparency = 1
		title.Position = UDim2.new(0, 32, 0, 0)
		title.FontFace = FONT_MUSEO_500
		title.Text = titleText
		title.TextColor3 = THEME.TextPrimary
		title.TextSize = 13.5
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.TextYAlignment = Enum.TextYAlignment.Center
		title.ZIndex = 23

		local val = nil

		if rowType == "style" then
			title.Size = UDim2.new(1, -80, 1, 0)

			local gear = Instance.new("ImageLabel")
			gear.Parent = row
			gear.BackgroundTransparency = 1
			gear.AnchorPoint = Vector2.new(1, 0.5)
			gear.Size = UDim2.new(0, 14, 0, 14)
			gear.Position = UDim2.new(1, -30, 0.5, 0)
			gear.Image = "rbxassetid://80758916183665"
			gear.ImageColor3 = THEME.TextSecondary
			gear.ScaleType = Enum.ScaleType.Fit
			gear.ZIndex = 23

			local swatch = Instance.new("Frame")
			swatch.Name = "Swatch"
			swatch.Parent = row
			swatch.AnchorPoint = Vector2.new(1, 0.5)
			swatch.Size = UDim2.new(0, 14, 0, 14)
			swatch.Position = UDim2.new(1, -8, 0.5, 0)
			swatch.BackgroundColor3 = THEME.Accent
			swatch.BorderSizePixel = 0
			swatch.ZIndex = 23

			local swatchCorner = Instance.new("UICorner")
			swatchCorner.CornerRadius = UDim.new(1, 0)
			swatchCorner.Parent = swatch

			registerAccentRefresher(function()
				swatch.BackgroundColor3 = THEME.Accent
			end)
		else
			title.Size = UDim2.new(1, -80, 1, 0)

			val = Instance.new("TextLabel")
			val.Parent = row
			val.BackgroundTransparency = 1
			val.AnchorPoint = Vector2.new(1, 0.5)
			val.Size = UDim2.new(0, 44, 1, 0)
			val.Position = UDim2.new(1, -20, 0.5, 0)
			val.FontFace = FONT_MUSEO_500
			val.Text = valueText or ""
			val.TextColor3 = THEME.TextSecondary
			val.TextSize = 13
			val.TextXAlignment = Enum.TextXAlignment.Right
			val.TextYAlignment = Enum.TextYAlignment.Center
			val.ZIndex = 23

			local arr = Instance.new("TextLabel")
			arr.Parent = row
			arr.BackgroundTransparency = 1
			arr.AnchorPoint = Vector2.new(1, 0.5)
			arr.Size = UDim2.new(0, 12, 0, 12)
			arr.Position = UDim2.new(1, -6, 0.5, 0)
			arr.FontFace = FONT_MUSEO_700
			arr.Text = "›"
			arr.TextColor3 = THEME.TextSecondary
			arr.TextSize = 14
			arr.TextXAlignment = Enum.TextXAlignment.Center
			arr.TextYAlignment = Enum.TextYAlignment.Center
			arr.ZIndex = 23
		end

		return row, val
	end

	scaleDropdownRow, scaleValLabel = createProfileDropdownRow(ProfileDropdownContent, 86646472572617, "Menu Scale", GLOBAL_DEFAULT_SCALE, "value")
	styleDropdownRow = createProfileDropdownRow(ProfileDropdownContent, 107385523842456, "Style", "", "style")

	local SCALE_MENU_W = 140
	local SCALE_OPTIONS = { "Auto", "50%", "75%", "100%", "125%", "150%" }
	local SCALE_ITEM_H = 28
	local SCALE_PAD = 8
	local SCALE_MENU_H = (SCALE_PAD * 2) + (#SCALE_OPTIONS * SCALE_ITEM_H) + ((#SCALE_OPTIONS - 1) * 2)

	local ScaleMenuShadow = Instance.new("ImageLabel")
	ScaleMenuShadow.Name = "ScaleMenuShadow"
	ScaleMenuShadow.Parent = MainFrame
	ScaleMenuShadow.AnchorPoint = Vector2.new(0, 0)
	ScaleMenuShadow.Size = UDim2.new(0, SCALE_MENU_W + 18, 0, SCALE_MENU_H + 18)
	ScaleMenuShadow.BackgroundTransparency = 1
	ScaleMenuShadow.Image = mainShadowAsset
	ScaleMenuShadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
	ScaleMenuShadow.ImageTransparency = 1
	ScaleMenuShadow.ScaleType = Enum.ScaleType.Slice
	ScaleMenuShadow.SliceCenter = Rect.new(45, 45, 135, 135)
	ScaleMenuShadow.SliceScale = 0.82
	ScaleMenuShadow.ZIndex = 29
	ScaleMenuShadow.Visible = false

	local ScaleMenu = (function()
		local ok, cg = pcall(function() return Instance.new("CanvasGroup") end)
		if ok and cg then return cg end
		return Instance.new("Frame")
	end)()
	ScaleMenu.Name = "ScaleMenu"
	ScaleMenu.Parent = MainFrame
	ScaleMenu.AnchorPoint = Vector2.new(0, 0)
	ScaleMenu.Size = UDim2.new(0, SCALE_MENU_W, 0, SCALE_MENU_H)
	ScaleMenu.BackgroundColor3 = THEME.ModalBg
	ScaleMenu.BackgroundTransparency = 0
	if ScaleMenu:IsA("CanvasGroup") then
		ScaleMenu.GroupTransparency = 1
	end
	ScaleMenu.BorderSizePixel = 0
	ScaleMenu.Visible = false
	ScaleMenu.ClipsDescendants = true
	ScaleMenu.ZIndex = 30

	local scaleCorner = Instance.new("UICorner")
	scaleCorner.CornerRadius = UDim.new(0, 16)
	scaleCorner.Parent = ScaleMenu

	local scaleStroke = Instance.new("UIStroke")
	scaleStroke.Parent = ScaleMenu
	scaleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	scaleStroke.Color = THEME.CardStroke
	scaleStroke.Transparency = 1
	scaleStroke.Thickness = 1.0

	local scaleContent = Instance.new("Frame")
	scaleContent.Name = "ScaleContent"
	scaleContent.Parent = ScaleMenu
	scaleContent.BackgroundTransparency = 1
	scaleContent.Size = UDim2.new(1, 0, 1, 0)
	scaleContent.ZIndex = 31

	local scalePad = Instance.new("UIPadding")
	scalePad.Parent = scaleContent
	scalePad.PaddingTop = UDim.new(0, SCALE_PAD)
	scalePad.PaddingBottom = UDim.new(0, SCALE_PAD)
	scalePad.PaddingLeft = UDim.new(0, 6)
	scalePad.PaddingRight = UDim.new(0, 6)

	local scaleList = Instance.new("UIListLayout")
	scaleList.Parent = scaleContent
	scaleList.FillDirection = Enum.FillDirection.Vertical
	scaleList.SortOrder = Enum.SortOrder.LayoutOrder
	scaleList.Padding = UDim.new(0, 2)

	local scaleOptionLabels = {}

	for i, optText in ipairs(SCALE_OPTIONS) do
		local optBtn = Instance.new("TextButton")
		optBtn.Name = "ScaleOpt_" .. optText
		optBtn.Parent = scaleContent
		optBtn.LayoutOrder = i
		optBtn.Size = UDim2.new(1, 0, 0, SCALE_ITEM_H)
		optBtn.BackgroundColor3 = THEME.RowHover
		optBtn.BackgroundTransparency = 1
		optBtn.BorderSizePixel = 0
		optBtn.Text = ""
		optBtn.AutoButtonColor = false
		optBtn.ZIndex = 32

		local optCorner = Instance.new("UICorner")
		optCorner.CornerRadius = UDim.new(0, 8)
		optCorner.Parent = optBtn

		local optLabel = Instance.new("TextLabel")
		optLabel.Name = "Label"
		optLabel.Parent = optBtn
		optLabel.BackgroundTransparency = 1
		optLabel.Size = UDim2.new(1, -16, 1, 0)
		optLabel.Position = UDim2.new(0, 8, 0, 0)
		optLabel.FontFace = FONT_MUSEO_500
		optLabel.Text = optText
		optLabel.TextColor3 = (optText == GLOBAL_DEFAULT_SCALE) and THEME.TextPrimary or THEME.TextSecondary
		optLabel.TextSize = 13
		optLabel.TextXAlignment = Enum.TextXAlignment.Left
		optLabel.TextYAlignment = Enum.TextYAlignment.Center
		optLabel.ZIndex = 33

		local checkLabel = Instance.new("TextLabel")
		checkLabel.Name = "Check"
		checkLabel.Parent = optBtn
		checkLabel.BackgroundTransparency = 1
		checkLabel.AnchorPoint = Vector2.new(1, 0.5)
		checkLabel.Size = UDim2.new(0, 14, 0, 14)
		checkLabel.Position = UDim2.new(1, -8, 0.5, 0)
		checkLabel.FontFace = FONT_MUSEO_700
		checkLabel.Text = "✓"
		checkLabel.TextColor3 = THEME.Accent
		checkLabel.TextSize = 13
		checkLabel.TextXAlignment = Enum.TextXAlignment.Center
		checkLabel.TextYAlignment = Enum.TextYAlignment.Center
		checkLabel.ZIndex = 33
		checkLabel.Visible = (optText == GLOBAL_DEFAULT_SCALE)

		registerAccentRefresher(function()
			checkLabel.TextColor3 = THEME.Accent
		end)

		scaleOptionLabels[optText] = { label = optLabel, check = checkLabel }

		optBtn.MouseEnter:Connect(function()
			createTween(optBtn, 0.12, { BackgroundTransparency = 0.30 })
			createTween(optLabel, 0.12, { TextColor3 = THEME.TextPrimary })
		end)
		optBtn.MouseLeave:Connect(function()
			createTween(optBtn, 0.12, { BackgroundTransparency = 1 })
			local isSel = (scaleValLabel and scaleValLabel.Text == optText)
			createTween(optLabel, 0.12, { TextColor3 = isSel and THEME.TextPrimary or THEME.TextSecondary })
		end)

		optBtn.MouseButton1Click:Connect(function()
			if selectScaleOption then selectScaleOption(optText) end
		end)
	end

	selectScaleOption = function(optText)
		for oText, refs in pairs(scaleOptionLabels) do
			local isSel = (oText == optText)
			refs.check.Visible = isSel
			refs.label.TextColor3 = isSel and THEME.TextPrimary or THEME.TextSecondary
		end
		if scaleValLabel then
			scaleValLabel.Text = optText
		end
		applyMenuScale(optText)
	end

	local function updateScaleMenuPosition()
		if not scaleDropdownRow then return end
		local curScale = (MainScale and MainScale.Scale > 0) and MainScale.Scale or 1
		local framePos = MainFrame.AbsolutePosition
		local rowPos = scaleDropdownRow.AbsolutePosition
		local rowSize = scaleDropdownRow.AbsoluteSize

		local posX = ((rowPos.X - framePos.X) + rowSize.X) / curScale + 6
		local posY = (rowPos.Y - framePos.Y) / curScale

		ScaleMenu.Position = UDim2.new(0, posX, 0, posY)
		ScaleMenuShadow.Position = UDim2.new(0, posX - 9, 0, posY - 9)
	end

	setScaleMenuOpen = function(isOpen)
		scaleMenuOpen = isOpen
		if isOpen then
			if activeColorPickerBackdrop then
				pcall(function() activeColorPickerBackdrop:Destroy() end)
				activeColorPickerBackdrop = nil
			end
			updateScaleMenuPosition()
			if ScaleMenu:IsA("CanvasGroup") then ScaleMenu.GroupTransparency = 1 end
			ScaleMenuShadow.ImageTransparency = 1
			scaleStroke.Transparency = 1
			ScaleMenu.Visible = true
			ScaleMenuShadow.Visible = true
			createTween(ScaleMenuShadow, 0.18, { ImageTransparency = 0.15 }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			createTween(scaleStroke, 0.18, { Transparency = THEME.CardStrokeTransparency }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			if ScaleMenu:IsA("CanvasGroup") then
				createTween(ScaleMenu, 0.18, { GroupTransparency = 0 }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			end
		else
			createTween(ScaleMenuShadow, 0.18, { ImageTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			createTween(scaleStroke, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			local anim = ScaleMenu:IsA("CanvasGroup") and createTween(ScaleMenu, 0.18, { GroupTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) or nil
			if anim then
				anim.Completed:Connect(function()
					if not scaleMenuOpen then
						ScaleMenu.Visible = false
						ScaleMenuShadow.Visible = false
					end
				end)
			else
				ScaleMenu.Visible = false
				ScaleMenuShadow.Visible = false
			end
		end
	end

	closeActiveScaleMenu = function()
		if scaleMenuOpen and setScaleMenuOpen then
			setScaleMenuOpen(false)
		end
	end

	scaleDropdownRow.MouseButton1Click:Connect(function()
		setScaleMenuOpen(not scaleMenuOpen)
	end)

	local ColorPickerShadow = Instance.new("ImageLabel")
	ColorPickerShadow.Name = "ColorPickerShadow"
	ColorPickerShadow.Parent = MainFrame
	ColorPickerShadow.AnchorPoint = Vector2.new(0, 0.5)
	ColorPickerShadow.Size = UDim2.new(0, 214 + 18, 0, 206 + 18)
	ColorPickerShadow.BackgroundTransparency = 1
	ColorPickerShadow.Image = mainShadowAsset
	ColorPickerShadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
	ColorPickerShadow.ImageTransparency = 1
	ColorPickerShadow.ScaleType = Enum.ScaleType.Slice
	ColorPickerShadow.SliceCenter = Rect.new(45, 45, 135, 135)
	ColorPickerShadow.SliceScale = 0.82
	ColorPickerShadow.ZIndex = 29
	ColorPickerShadow.Visible = false

	local ColorPicker = (function()
		local ok, cg = pcall(function() return Instance.new("CanvasGroup") end)
		if ok and cg then return cg end
		return Instance.new("Frame")
	end)()
	ColorPicker.Name = "ColorPicker"
	ColorPicker.Parent = MainFrame
	ColorPicker.AnchorPoint = Vector2.new(0, 0.5)
	ColorPicker.Size = UDim2.new(0, 214, 0, 206)
	ColorPicker.BackgroundColor3 = THEME.ModalBg
	ColorPicker.BackgroundTransparency = 0
	if ColorPicker:IsA("CanvasGroup") then
		ColorPicker.GroupTransparency = 1
	end
	ColorPicker.BorderSizePixel = 0
	ColorPicker.Visible = false
	ColorPicker.ClipsDescendants = false
	ColorPicker.ZIndex = 30

	local ColorPickerCorner = Instance.new("UICorner")
	ColorPickerCorner.CornerRadius = UDim.new(0, 16)
	ColorPickerCorner.Parent = ColorPicker

	local ColorPickerStroke = Instance.new("UIStroke")
	ColorPickerStroke.Parent = ColorPicker
	ColorPickerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	ColorPickerStroke.Color = THEME.CardStroke
	ColorPickerStroke.Transparency = 1
	ColorPickerStroke.Thickness = 1.0

	local ColorPickerContent = Instance.new("Frame")
	ColorPickerContent.Name = "ColorPickerContent"
	ColorPickerContent.Parent = ColorPicker
	ColorPickerContent.BackgroundTransparency = 1
	ColorPickerContent.Size = UDim2.new(1, 0, 1, 0)
	ColorPickerContent.ZIndex = 31

	local PickerPadding = Instance.new("UIPadding")
	PickerPadding.Parent = ColorPickerContent
	PickerPadding.PaddingTop = UDim.new(0, 10)
	PickerPadding.PaddingBottom = UDim.new(0, 10)
	PickerPadding.PaddingLeft = UDim.new(0, 10)
	PickerPadding.PaddingRight = UDim.new(0, 10)

	local svFrame = Instance.new("CanvasGroup")
	svFrame.Name = "SVFrame"
	svFrame.Parent = ColorPickerContent
	svFrame.Size = UDim2.new(1, 0, 0, 170)
	svFrame.BackgroundColor3 = THEME.Accent
	svFrame.BorderSizePixel = 0
	svFrame.ZIndex = 31

	local svCorner = Instance.new("UICorner")
	svCorner.CornerRadius = UDim.new(0, 8)
	svCorner.Parent = svFrame

	local whiteOverlay = Instance.new("Frame")
	whiteOverlay.Parent = svFrame
	whiteOverlay.Size = UDim2.new(1, 0, 1, 0)
	whiteOverlay.BackgroundColor3 = Color3.new(1, 1, 1)
	whiteOverlay.BorderSizePixel = 0
	whiteOverlay.ZIndex = 32

	local whiteGradient = Instance.new("UIGradient")
	whiteGradient.Parent = whiteOverlay
	whiteGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1))
	whiteGradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })

	local blackOverlay = Instance.new("Frame")
	blackOverlay.Parent = svFrame
	blackOverlay.Size = UDim2.new(1, 0, 1, 0)
	blackOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
	blackOverlay.BorderSizePixel = 0
	blackOverlay.ZIndex = 33

	local blackGradient = Instance.new("UIGradient")
	blackGradient.Parent = blackOverlay
	blackGradient.Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.new(0, 0, 0))
	blackGradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
	blackGradient.Rotation = 90

	local svCursor = Instance.new("Frame")
	svCursor.Parent = svFrame
	svCursor.AnchorPoint = Vector2.new(0.5, 0.5)
	svCursor.Size = UDim2.new(0, 12, 0, 12)
	svCursor.BackgroundColor3 = Color3.new(1, 1, 1)
	svCursor.BorderSizePixel = 0
	svCursor.ZIndex = 35

	local svCursorCorner = Instance.new("UICorner")
	svCursorCorner.CornerRadius = UDim.new(1, 0)
	svCursorCorner.Parent = svCursor

	local svCursorStroke = Instance.new("UIStroke")
	svCursorStroke.Parent = svCursor
	svCursorStroke.Color = Color3.fromRGB(34, 34, 34)
	svCursorStroke.Thickness = 1

	local svHitbox = Instance.new("TextButton")
	svHitbox.Parent = svFrame
	svHitbox.Size = UDim2.new(1, 0, 1, 0)
	svHitbox.BackgroundTransparency = 1
	svHitbox.Text = ""
	svHitbox.AutoButtonColor = false
	svHitbox.ZIndex = 36

	local hueBar = Instance.new("Frame")
	hueBar.Name = "HueBar"
	hueBar.Parent = ColorPickerContent
	hueBar.Size = UDim2.new(1, 0, 0, 8)
	hueBar.Position = UDim2.new(0, 0, 1, -8)
	hueBar.BackgroundColor3 = Color3.new(1, 1, 1)
	hueBar.BorderSizePixel = 0
	hueBar.ZIndex = 31

	local hueCorner = Instance.new("UICorner")
	hueCorner.CornerRadius = UDim.new(1, 0)
	hueCorner.Parent = hueBar

	local hueGradient = Instance.new("UIGradient")
	hueGradient.Parent = hueBar
	hueGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.16, Color3.fromRGB(255, 255, 0)),
		ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
		ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
		ColorSequenceKeypoint.new(0.66, Color3.fromRGB(0, 0, 255)),
		ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0))
	})

	local hueCursor = Instance.new("Frame")
	hueCursor.Parent = hueBar
	hueCursor.AnchorPoint = Vector2.new(0.5, 0.5)
	hueCursor.Size = UDim2.new(0, 8, 0, 16)
	hueCursor.Position = UDim2.new(0, 0, 0.5, 0)
	hueCursor.BackgroundColor3 = Color3.new(1, 1, 1)
	hueCursor.BorderSizePixel = 0
	hueCursor.ZIndex = 34

	local hueCursorCorner = Instance.new("UICorner")
	hueCursorCorner.CornerRadius = UDim.new(1, 0)
	hueCursorCorner.Parent = hueCursor

	local hueCursorStroke = Instance.new("UIStroke")
	hueCursorStroke.Parent = hueCursor
	hueCursorStroke.Color = Color3.fromRGB(34, 34, 34)
	hueCursorStroke.Thickness = 1

	local hueHitbox = Instance.new("TextButton")
	hueHitbox.Parent = hueBar
	hueHitbox.Size = UDim2.new(1, 0, 1, 0)
	hueHitbox.BackgroundTransparency = 1
	hueHitbox.Text = ""
	hueHitbox.AutoButtonColor = false
	hueHitbox.ZIndex = 35

	local pickerHue, pickerSat, pickerVal = THEME.Accent:ToHSV()

	local function updateColorPickerVisuals(applyTheme)
		local hueColor = Color3.fromHSV(pickerHue, 1, 1)
		local finalColor = Color3.fromHSV(pickerHue, pickerSat, pickerVal)

		svFrame.BackgroundColor3 = hueColor
		svCursor.Position = UDim2.new(pickerSat, 0, 1 - pickerVal, 0)
		hueCursor.Position = UDim2.new(math.clamp(pickerHue, 0, 1), 0, 0.5, 0)

		if applyTheme then
			THEME.Accent = finalColor
			refreshAccentTheme()
		end
	end

	registerAccentRefresher(function()
		pickerHue, pickerSat, pickerVal = THEME.Accent:ToHSV()
		updateColorPickerVisuals(false)
	end)

	local function setPickerSVFromMouse(x, y)
		local inset = GuiService:GetGuiInset()
		local mouseX = x - inset.X
		local mouseY = y - inset.Y

		local relX = math.clamp((mouseX - svFrame.AbsolutePosition.X) / svFrame.AbsoluteSize.X, 0, 1)
		local relY = math.clamp((mouseY - svFrame.AbsolutePosition.Y) / svFrame.AbsoluteSize.Y, 0, 1)

		pickerSat = relX
		pickerVal = 1 - relY
		updateColorPickerVisuals(true)
	end

	local function setPickerHueFromMouse(x)
		local inset = GuiService:GetGuiInset()
		local mouseX = x - inset.X
		local relX = math.clamp((mouseX - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
		pickerHue = relX
		updateColorPickerVisuals(true)
	end

	svHitbox.MouseButton1Down:Connect(function()
		activeColorPickerDrag = function(pos) setPickerSVFromMouse(pos.X, pos.Y) end
		local mousePos = UserInputService:GetMouseLocation()
		setPickerSVFromMouse(mousePos.X, mousePos.Y)
	end)

	hueHitbox.MouseButton1Down:Connect(function()
		activeColorPickerDrag = function(pos) setPickerHueFromMouse(pos.X) end
		local mousePos = UserInputService:GetMouseLocation()
		setPickerHueFromMouse(mousePos.X)
	end)

	updateColorPickerVisuals(false)

	local function updateColorPickerPosition()
		if not styleDropdownRow then return end
		local curScale = (MainScale and MainScale.Scale > 0) and MainScale.Scale or 1
		local framePos = MainFrame.AbsolutePosition
		local stylePos = styleDropdownRow.AbsolutePosition
		local styleSize = styleDropdownRow.AbsoluteSize

		local posX = ((stylePos.X - framePos.X) + styleSize.X) / curScale + 10
		local posY = (stylePos.Y - framePos.Y + math.floor(styleSize.Y / 2)) / curScale

		ColorPicker.Position = UDim2.new(0, posX, 0, posY)
		ColorPickerShadow.Position = UDim2.new(0, posX - 9, 0, posY)
	end

	setColorPickerOpen = function(isOpen)
		colorPickerOpen = isOpen
		if isOpen then
			pickerHue, pickerSat, pickerVal = THEME.Accent:ToHSV()
			updateColorPickerVisuals(false)
			if setScaleMenuOpen and scaleMenuOpen then setScaleMenuOpen(false) end
			updateColorPickerPosition()
			if ColorPicker:IsA("CanvasGroup") then ColorPicker.GroupTransparency = 1 end
			ColorPickerShadow.ImageTransparency = 1
			ColorPickerStroke.Transparency = 1
			ColorPicker.Visible = true
			ColorPickerShadow.Visible = true
			createTween(ColorPickerShadow, 0.24, { ImageTransparency = 0.15 }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			createTween(ColorPickerStroke, 0.24, { Transparency = THEME.CardStrokeTransparency }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			if ColorPicker:IsA("CanvasGroup") then
				createTween(ColorPicker, 0.24, { GroupTransparency = 0 }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			end
		else
			createTween(ColorPickerShadow, 0.18, { ImageTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			createTween(ColorPickerStroke, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			local anim = ColorPicker:IsA("CanvasGroup") and createTween(ColorPicker, 0.18, { GroupTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) or nil
			if anim then
				anim.Completed:Connect(function()
					if not colorPickerOpen then
						ColorPicker.Visible = false
						ColorPickerShadow.Visible = false
					end
				end)
			else
				ColorPicker.Visible = false
				ColorPickerShadow.Visible = false
			end
		end
	end

	setProfileDropdownState = function(isOpen)
		profileDropdownOpen = isOpen
		if isOpen then
			if ProfileDropdown:IsA("CanvasGroup") then ProfileDropdown.GroupTransparency = 1 end
			ProfileDropdownShadow.ImageTransparency = 1
			ProfileDropdownStroke.Transparency = 1
			ProfileDropdown.Visible = true
			ProfileDropdownShadow.Visible = true
			createTween(ProfileFrame, 0.18, { BackgroundTransparency = 0.79, BackgroundColor3 = THEME.ButtonActive }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			ProfileArrow.Rotation = 0
			ProfileArrow.ImageColor3 = THEME.TextPrimary
			createTween(ProfileDropdownShadow, 0.24, { ImageTransparency = 0.15 }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			createTween(ProfileDropdownStroke, 0.24, { Transparency = THEME.CardStrokeTransparency }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			if ProfileDropdown:IsA("CanvasGroup") then
				createTween(ProfileDropdown, 0.24, { GroupTransparency = 0 }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			end
		else
			setColorPickerOpen(false)
			if setScaleMenuOpen then setScaleMenuOpen(false) end
			createTween(ProfileFrame, 0.18, { BackgroundTransparency = 1, BackgroundColor3 = THEME.ButtonActive }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			ProfileArrow.Rotation = 0
			ProfileArrow.ImageColor3 = THEME.TextSecondary
			createTween(ProfileDropdownShadow, 0.18, { ImageTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			createTween(ProfileDropdownStroke, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			local anim = ProfileDropdown:IsA("CanvasGroup") and createTween(ProfileDropdown, 0.18, { GroupTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) or nil
			if anim then
				anim.Completed:Connect(function()
					if not profileDropdownOpen then
						ProfileDropdown.Visible = false
						ProfileDropdownShadow.Visible = false
					end
				end)
			else
				ProfileDropdown.Visible = false
				ProfileDropdownShadow.Visible = false
			end
		end
	end

	ProfileHitbox.MouseButton1Click:Connect(function()
		setProfileDropdownState(not profileDropdownOpen)
	end)

	styleDropdownRow.MouseButton1Click:Connect(function()
		openColorPicker(styleDropdownRow, THEME.Accent, function(newCol)
			THEME.Accent = newCol
			THEME.ToggleActive = newCol
			refreshAccentTheme()
		end)
	end)

	local colorPickerInputConn = UserInputService.InputChanged:Connect(function(input)
		if (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) and activeColorPickerDrag then
			local mousePos = UserInputService:GetMouseLocation()
			activeColorPickerDrag(mousePos)
		end
	end)
	local colorPickerEndConn = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			activeColorPickerDrag = nil
		end
	end)
		addCleanup(function()
			pcall(function() colorPickerInputConn:Disconnect() end)
			pcall(function() colorPickerEndConn:Disconnect() end)
		end)
	end

	local function attachDrag(guiObject)
		local c1 = guiObject.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = MainFrame.Position

				local cEnd
				cEnd = input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						if cEnd then cEnd:Disconnect() end
					end
				end)
			end
		end)

		local c2 = guiObject.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)

		addCleanup(function()
			pcall(function() c1:Disconnect() end)
			pcall(function() c2:Disconnect() end)
		end)
	end

	attachDrag(MainFrame)
	attachDrag(RightFrame)
	attachDrag(HeaderFrame)

	local dragConn = UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			updateDrag(input)
		end
	end)
	addCleanup(function()
		pcall(function() dragConn:Disconnect() end)
	end)

	local activeSliderSetter = nil
	local sliderInputEndedConn = UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			activeSliderSetter = nil
		end
	end)
	local sliderInputChangedConn = UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			if activeSliderSetter then
				local mousePos = UserInputService:GetMouseLocation()
				activeSliderSetter(mousePos.X)
			end
		end
	end)
	addCleanup(function()
		pcall(function() sliderInputEndedConn:Disconnect() end)
		pcall(function() sliderInputChangedConn:Disconnect() end)
	end)

	local isOpen = true
	globalEnv.NeverloseIsOpen = true
	local isAnimating = false
	local currentMainTween = nil

	local function dismissAllPopups()
		if closeActiveHotkeyMenus then
			pcall(closeActiveHotkeyMenus)
		end
		if closeActiveFlyoutMenu then
			pcall(closeActiveFlyoutMenu)
		end
		if activeColorPickerBackdrop then
			pcall(function() activeColorPickerBackdrop:Destroy() end)
			activeColorPickerBackdrop = nil
		end
		if activeDropdownCloseFn then
			pcall(activeDropdownCloseFn)
		elseif activeDropdownBackdrop then
			pcall(function() activeDropdownBackdrop:Destroy() end)
			activeDropdownBackdrop = nil
		end
		if activeSubMenuCloseFn then
			pcall(activeSubMenuCloseFn)
		elseif activeSubMenuBackdrop then
			pcall(function() activeSubMenuBackdrop:Destroy() end)
			activeSubMenuBackdrop = nil
		end
		if setProfileDropdownState then
			pcall(function() setProfileDropdownState(false) end)
		end
		if setColorPickerOpen then
			pcall(function() setColorPickerOpen(false) end)
		end
		if setScaleMenuOpen then
			pcall(function() setScaleMenuOpen(false) end)
		end
		if setPresetDropdownState and presetMenuOpen then
			pcall(function() setPresetDropdownState(false) end)
		else
			if PresetsPopup then PresetsPopup.Visible = false end
			if PresetsShadow then PresetsShadow.Visible = false end
		end
		if setProfileDropdownState then
			pcall(function() setProfileDropdownState(false) end)
		else
			if ProfileDropdown then ProfileDropdown.Visible = false end
			if ProfileDropdownShadow then ProfileDropdownShadow.Visible = false end
		end
		if setColorPickerOpen then
			pcall(function() setColorPickerOpen(false) end)
		else
			if ColorPicker then ColorPicker.Visible = false end
			if ColorPickerShadow then ColorPickerShadow.Visible = false end
		end
		if setScaleMenuOpen then
			pcall(function() setScaleMenuOpen(false) end)
		else
			if ScaleMenu then ScaleMenu.Visible = false end
			if ScaleMenuShadow then ScaleMenuShadow.Visible = false end
		end
		if PresetDismissBackdrop then
			PresetDismissBackdrop.Visible = false
		end
	end

	local function ToggleUI()
		if isAnimating then return end
		isOpen = not isOpen
		globalEnv.NeverloseIsOpen = isOpen
		if OrbButton and orbEnabled then
			OrbButton.Visible = (isOpen ~= true)
		end

		dismissAllPopups()

		if isOpen then
			if ModalUnlocker then ModalUnlocker.Modal = true end
			task.delay(0.04, function()
				for _, fn in ipairs(previewRefreshCallbacks) do pcall(fn) end
			end)
			MainFrame.Visible = true
			if blurEffect then
				blurEffect.visible = true
				blurEffect:tween(0, 0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			end
			if MainShadow then
				MainShadow.Visible = false
				MainShadow.ImageTransparency = 1
			end

			isAnimating = true
			if currentMainTween then currentMainTween:Cancel() end

			MainScale.Parent = FadeGroup
			FadeGroup.Position = MainFrame.Position
			MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
			MainFrame.Parent = FadeGroup
			FadeGroup.Visible = true

			if FadeGroup:IsA("CanvasGroup") then
				FadeGroup.GroupTransparency = 1
				currentMainTween = TweenService:Create(FadeGroup, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { GroupTransparency = 0 })
			else
				FadeGroup.BackgroundTransparency = 1
				currentMainTween = TweenService:Create(FadeGroup, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
			end

			currentMainTween:Play()
			currentMainTween.Completed:Connect(function()
				pcall(function()
					MainFrame.Position = FadeGroup.Position
					MainFrame.Parent = ScreenGui
					MainScale.Parent = MainFrame
				end)
				if MainShadow then
					MainShadow.Visible = false
					MainShadow.ImageTransparency = 1
				end
				FadeGroup.Visible = false
				isAnimating = false
			end)
		else
			if blurEffect then
				blurEffect:tween(1, 0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			end
			if MainShadow then
				MainShadow.Visible = false
				MainShadow.ImageTransparency = 1
			end

			isAnimating = true
			if currentMainTween then currentMainTween:Cancel() end

			MainScale.Parent = FadeGroup
			FadeGroup.Position = MainFrame.Position
			MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
			MainFrame.Parent = FadeGroup
			FadeGroup.Visible = true

			if FadeGroup:IsA("CanvasGroup") then
				FadeGroup.GroupTransparency = 0
				currentMainTween = TweenService:Create(FadeGroup, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.In), { GroupTransparency = 1 })
			else
				FadeGroup.BackgroundTransparency = 1
				currentMainTween = TweenService:Create(FadeGroup, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
			end

			currentMainTween:Play()
			currentMainTween.Completed:Connect(function()
				if not isOpen then
					if ModalUnlocker then ModalUnlocker.Modal = false end
					pcall(function()
						MainFrame.Position = FadeGroup.Position
						MainFrame.Parent = ScreenGui
						MainScale.Parent = MainFrame
					end)
					if MainShadow then
						MainShadow.Visible = false
						MainShadow.ImageTransparency = 1
					end
					MainFrame.Visible = false
					FadeGroup.Visible = false
					if blurEffect then blurEffect.visible = false end
				end
				isAnimating = false
			end)
		end
	end

	local function makeTrafficButton(color, xOffset)
		local btn = Instance.new("TextButton")
		btn.Name = "Traffic_" .. tostring(xOffset)
		btn.Parent = RightTopControls
		btn.Size = UDim2.new(0, 14, 0, 14)
		btn.Position = UDim2.new(1, xOffset, 0.5, -7)
		btn.BackgroundColor3 = color
		btn.BorderSizePixel = 0
		btn.AutoButtonColor = false
		btn.Text = ""
		btn.ZIndex = 7
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = btn
		local baseColor = color
		btn.MouseEnter:Connect(function()
			createTween(btn, 0.14, { BackgroundColor3 = baseColor:Lerp(Color3.fromRGB(255, 255, 255), 0.25) })
		end)
		btn.MouseLeave:Connect(function()
			createTween(btn, 0.14, { BackgroundColor3 = baseColor })
		end)
		return btn
	end

	local minimized = false

	local function setMinimized(state)
		minimized = state
		local show = not minimized
		for _, hideTarget in ipairs({ Sidebar, HeaderFrame, ProfileFrame, TopLine, BottomLine, PagesHolder }) do
			pcall(function()
				hideTarget.Visible = show
			end)
		end
		pcall(function()
			for _, ch in ipairs(PagesHolder:GetChildren()) do
				if ch:FindFirstChild("WrapperScale") then
					ch.Visible = show
				end
			end
		end)
		pcall(function()
			MainFrame.ClipsDescendants = minimized
		end)
		pcall(function()
			local target = minimized and UDim2.new(0, MAIN_WIDTH, 0, 68) or UDim2.new(0, MAIN_WIDTH, 0, MAIN_HEIGHT)
			createTween(MainFrame, 0.18, { Size = target })
		end)
	end

	local redBtn = makeTrafficButton(Color3.fromRGB(238, 92, 84), -70)
	local yellowBtn = makeTrafficButton(Color3.fromRGB(247, 188, 69), -48)
	local grayBtn = makeTrafficButton(Color3.fromRGB(120, 118, 126), -26)

	yellowBtn.MouseButton1Click:Connect(function()
		setMinimized(not minimized)
	end)

	redBtn.MouseButton1Click:Connect(function()
		pcall(function()
			ToggleUI()
		end)
	end)

	grayBtn.MouseButton1Click:Connect(function()
		pcall(function()
			if minimized then
				setMinimized(false)
			end
			if settingsTabButton then
				selectTab(settingsTabButton, "Settings")
			end
		end)
	end)

	local keyConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if input.KeyCode == toggleKey or input.KeyCode == Enum.KeyCode.RightShift then
			ToggleUI()
		end
	end)
	addCleanup(function()
		pcall(function() keyConn:Disconnect() end)
	end)

	local function getOrCreateHoverElements(row)
		local container = row:FindFirstChild("HoverContainer")
		local fill = container and container:FindFirstChild("HoverFill")
		if not container then
			container = Instance.new("Frame")
			container.Name = "HoverContainer"
			container.Size = UDim2.new(1, 0, 1, 0)
			container.Position = UDim2.new(0, 0, 0, 0)
			container.BackgroundTransparency = 1
			container.BorderSizePixel = 0
			container.Active = false
			container.ZIndex = 5
			container.Parent = row
		end
		if not fill then
			fill = Instance.new("Frame")
			fill.Name = "HoverFill"
			fill.BackgroundColor3 = THEME.RowHover
			fill.BackgroundTransparency = 1
			fill.BorderSizePixel = 0
			fill.Active = false
			fill.ZIndex = 5
			fill.Parent = container
		end
		return container, fill
	end

	local function applyRowCorner(row, cornerType)
		for _, ch in ipairs(row:GetChildren()) do
			if ch:IsA("UICorner") or ch.Name == "CornerMask" then
				pcall(function() ch:Destroy() end)
			end
		end

		local container, fill = getOrCreateHoverElements(row)
		for _, ch in ipairs(fill:GetChildren()) do
			if ch:IsA("UICorner") then
				pcall(function() ch:Destroy() end)
			end
		end

		local r = 16
		if cornerType == "all" then
			container.ClipsDescendants = false
			fill.Position = UDim2.new(0, 0, 0, 0)
			fill.Size = UDim2.new(1, 0, 1, 0)
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, r)
			c.Parent = fill
		elseif cornerType == "top" then
			container.ClipsDescendants = true
			fill.Position = UDim2.new(0, 0, 0, 0)
			fill.Size = UDim2.new(1, 0, 1, r)
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, r)
			c.Parent = fill
		elseif cornerType == "bottom" then
			container.ClipsDescendants = true
			fill.Position = UDim2.new(0, 0, 0, -r)
			fill.Size = UDim2.new(1, 0, 1, r)
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, r)
			c.Parent = fill
		else
			container.ClipsDescendants = false
			fill.Position = UDim2.new(0, 0, 0, 0)
			fill.Size = UDim2.new(1, 0, 1, 0)
		end
	end

	local function applyRowHoverAndCorners(row, cornerType)
		row.BackgroundTransparency = 1
		row.BorderSizePixel = 0

		local container, fill = getOrCreateHoverElements(row)
		if cornerType then
			applyRowCorner(row, cornerType)
		end

		local function onEnter()
			fill.BackgroundColor3 = THEME.RowHover
			createTween(fill, 0.18, { BackgroundTransparency = THEME.RowHoverTransparency }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		end
		local function onLeave()
			if row:GetAttribute("SubMenuOpen") == true then return end
			createTween(fill, 0.18, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		end

		row.MouseEnter:Connect(onEnter)
		row.MouseLeave:Connect(onLeave)
		return onEnter, onLeave
	end

	local WindowObj = {
		Gui = ScreenGui,
		MainFrame = MainFrame,
		SetTitle = function(self, newTitle)
			windowTitle = tostring(newTitle or "Project Monterey")
			TitleLabel.Text = windowTitle
		end,
		SetSubtitle = function(self, newSubtitle)
			windowSubtitle = tostring(newSubtitle or "")
			SubtitleLabel.Text = windowSubtitle
		end,
		Toggle = function(self)
			ToggleUI()
		end,
		IsOpen = function(self)
			return isOpen
		end,
		Hotkeys = function(self, options)
			return Neverlose:Hotkeys(options)
		end,
		Destroy = function(self)
			dismissAllPopups()
			pcall(function() ScreenGui:Destroy() end)
		end
	}

	function WindowObj:CreateCategory(title)
		local holder = Instance.new("Frame")
		holder.Name = title .. "Section"
		holder.Parent = Sidebar
		holder.LayoutOrder = 90000
		holder.Visible = false
		holder.Size = UDim2.new(1, 0, 0, 20)
		holder.BackgroundTransparency = 1
		holder.ZIndex = 4

		local label = Instance.new("TextLabel")
		label.Name = "SectionLabel"
		label.Parent = holder
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, -14, 1, 0)
		label.Position = UDim2.new(0, 14, 0, 0)
		label.FontFace = FONT_MUSEO_500
		label.Text = title
		label.TextColor3 = THEME.TextMuted
		label.TextSize = 11
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.ZIndex = 4

		local CategoryObj = {}
		local categoryPlaced = false

		function CategoryObj:CreateTab(tabConfig)
			local tabName = tabConfig.Name or "Tab"
			local iconAssetId = tabConfig.Icon or 134982204339545

			local isFirstTab = (#buttons == 0)

			if not categoryPlaced then
				categoryPlaced = true
				sidebarItemOrder = sidebarItemOrder + 1
				holder.LayoutOrder = sidebarItemOrder
				holder.Visible = true
			end

			sidebarItemOrder = sidebarItemOrder + 1
			local button = Instance.new("TextButton")
			button.Name = tabName .. "Button"
			button.Parent = Sidebar
			button.LayoutOrder = sidebarItemOrder
			button.Size = UDim2.new(1, 0, 0, 32)
			button.BackgroundTransparency = 1
			button.BackgroundColor3 = THEME.ButtonBg
			button.BorderSizePixel = 0
			button.AutoButtonColor = false
			button.Text = ""
			button.ZIndex = 4

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 7)
			corner.Parent = button

			local icon = Instance.new("ImageLabel")
			icon.Name = "Icon"
			icon.Parent = button
			icon.BackgroundTransparency = 1
			icon.Size = UDim2.new(0, 16, 0, 16)
			icon.Position = UDim2.new(0, 12, 0.5, -8)
			icon.Image = (typeof(iconAssetId) == "number" or not iconAssetId:find("rbxasset")) and ("rbxassetid://" .. tostring(iconAssetId)) or iconAssetId
			icon.ScaleType = Enum.ScaleType.Fit
			icon.ZIndex = 4
			icon.ImageColor3 = THEME.TextSecondary

			local text = Instance.new("TextLabel")
			text.Name = "ButtonText"
			text.Parent = button
			text.BackgroundTransparency = 1
			text.Size = UDim2.new(1, -47, 1, 0)
			text.Position = UDim2.new(0, 37, 0, 0)
			text.FontFace = FONT_MUSEO_600
			text.Text = tabName
			text.TextSize = 14
			text.TextColor3 = THEME.TextSecondary
			text.TextXAlignment = Enum.TextXAlignment.Left
			text.ZIndex = 4

			table.insert(buttons, button)
			applyButtonStyle(button, isFirstTab, true)

			if isFirstTab and settingsTabButton and settingsTabButton ~= button then
				applyButtonStyle(settingsTabButton, false, false)
				if settingsWrapper then
					settingsWrapper.Visible = false
					if settingsWrapper:IsA("CanvasGroup") then
						settingsWrapper.GroupTransparency = 1
					end
				end
			end

			button.MouseEnter:Connect(function()
				button:SetAttribute("IsHovered", true)
				applyButtonStyle(button, button:GetAttribute("IsActive") == true, false)
			end)
			button.MouseLeave:Connect(function()
				button:SetAttribute("IsHovered", false)
				applyButtonStyle(button, button:GetAttribute("IsActive") == true, false)
			end)
			button.MouseButton1Click:Connect(function()
				selectTab(button, tabName)
			end)

			local wrapper = (function()
				local ok, cg = pcall(function() return Instance.new("CanvasGroup") end)
				if ok and cg then return cg end
				return Instance.new("Frame")
			end)()
			wrapper.Name = tabName .. "Wrapper"
			wrapper.Parent = PagesHolder
			wrapper.BackgroundTransparency = 1
			wrapper.BorderSizePixel = 0
			wrapper.Size = UDim2.new(1, 0, 1, 0)
			wrapper.Visible = isFirstTab
			if wrapper:IsA("CanvasGroup") then
				wrapper.GroupTransparency = isFirstTab and 0 or 1
			end
			wrapper.ZIndex = 5

			local wrapperScale = Instance.new("UIScale")
			wrapperScale.Name = "WrapperScale"
			wrapperScale.Scale = 1.0
			wrapperScale.Parent = wrapper

			local pageScroll = Instance.new("ScrollingFrame")
			pageScroll.Name = tabName .. "Page"
			pageScroll.Parent = wrapper
			pageScroll.BackgroundTransparency = 1
			pageScroll.Size = UDim2.new(1, 0, 1, 0)
			pageScroll.BorderSizePixel = 0
			pageScroll.ScrollBarThickness = 2
			pageScroll.ScrollBarImageTransparency = 0.5
			pageScroll.ScrollBarImageColor3 = Color3.fromRGB(124, 90, 180)
			pageScroll.VerticalScrollBarInset = Enum.ScrollBarInset.None
			pageScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
			pageScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
			pageScroll.ScrollingDirection = Enum.ScrollingDirection.Y
			pageScroll.ZIndex = 5

			local pagePadding = Instance.new("UIPadding")
			pagePadding.Parent = pageScroll
			pagePadding.PaddingLeft = UDim.new(0, 4)
			pagePadding.PaddingTop = UDim.new(0, 4)
			pagePadding.PaddingRight = UDim.new(0, 4)
			pagePadding.PaddingBottom = UDim.new(0, 14)

			local leftCol = Instance.new("Frame")
			leftCol.Name = "LeftColumn"
			leftCol.Parent = pageScroll
			leftCol.BackgroundTransparency = 1
			leftCol.Position = UDim2.new(0, 0, 0, 0)
			leftCol.Size = UDim2.new(0, 282, 0, 0)
			leftCol.AutomaticSize = Enum.AutomaticSize.Y
			leftCol.ZIndex = 5

			local leftList = Instance.new("UIListLayout")
			leftList.Parent = leftCol
			leftList.SortOrder = Enum.SortOrder.LayoutOrder
			leftList.Padding = UDim.new(0, 16)

			local rightCol = Instance.new("Frame")
			rightCol.Name = "RightColumn"
			rightCol.Parent = pageScroll
			rightCol.BackgroundTransparency = 1
			rightCol.Position = UDim2.new(0, 294, 0, 0)
			rightCol.Size = UDim2.new(0, 282, 0, 0)
			rightCol.AutomaticSize = Enum.AutomaticSize.Y
			rightCol.ZIndex = 5

			local rightList = Instance.new("UIListLayout")
			rightList.Parent = rightCol
			rightList.SortOrder = Enum.SortOrder.LayoutOrder
			rightList.Padding = UDim.new(0, 16)

			pages[tabName] = wrapper
			if isFirstTab then activePageName = tabName end

			local TabObj = { Name = tabName, Wrapper = wrapper, PageScroll = pageScroll }
			local autoCards = {}

			local function getColumnTotalHeight(colFrame)
				local total = 0
				for _, ch in ipairs(colFrame:GetChildren()) do
					if ch:IsA("Frame") and ch.Name:find("Module$") then
						local cardFrame = ch:FindFirstChild("CardFrame")
						if cardFrame then
							local rowsCount = 0
							for _, r in ipairs(cardFrame:GetChildren()) do
								if r:IsA("TextButton") or r:IsA("Frame") then
									rowsCount = rowsCount + 1
								end
							end
							total = total + 24 + (rowsCount * 42) + 16
						else
							total = total + 60
						end
					end
				end
				return total
			end

			local allCards = {}

			local function rebalanceAllCards()
				if #allCards <= 1 then return end
				for _, entry in ipairs(allCards) do
					entry.Container.Parent = nil
				end
				for _, entry in ipairs(allCards) do
					local cfg = entry.Config or {}
					if cfg.ForceColumn == true then
						if cfg.Column == 2 or cfg.Column == "Right" or cfg.Column == "right" then
							entry.Container.Parent = rightCol
						else
							entry.Container.Parent = leftCol
						end
					else
						local leftH = getColumnTotalHeight(leftCol)
						local rightH = getColumnTotalHeight(rightCol)
						if leftH <= rightH then
							entry.Container.Parent = leftCol
						else
							entry.Container.Parent = rightCol
						end
					end
				end
			end

			function TabObj:CreateCard(cardConfig)
				cardConfig = cardConfig or {}
				local cardTitle = cardConfig.Title or "MODULE"
				local columnTarget = (getColumnTotalHeight(leftCol) <= getColumnTotalHeight(rightCol)) and leftCol or rightCol

				local container = Instance.new("Frame")
				container.Name = cardTitle .. "Module"
				container.Parent = columnTarget
				table.insert(allCards, { Container = container, Config = cardConfig })
				task.defer(rebalanceAllCards)
				container.Size = UDim2.new(1, 0, 0, 0)
				container.AutomaticSize = Enum.AutomaticSize.Y
				container.BackgroundTransparency = 1
				container.ZIndex = 5

				table.insert(registeredCards, { Name = cardTitle, Frame = container, TabName = tabName })

				local hasTitle = (cardConfig.NoTitle ~= true) and (cardConfig.Title ~= false) and (cardTitle ~= "")
				local title = Instance.new("TextLabel")
				title.Name = "SectionTitle"
				title.Parent = container
				title.BackgroundTransparency = 1
				title.Size = hasTitle and UDim2.new(1, -14, 0, 16) or UDim2.new(0, 0, 0, 0)
				title.Position = UDim2.new(0, 14, 0, 0)
				title.FontFace = FONT_MUSEO_500
				title.Text = cardTitle
				title.TextColor3 = THEME.TextMuted
				title.TextSize = 11
				title.TextXAlignment = Enum.TextXAlignment.Left
				title.ZIndex = 5
				title.Visible = hasTitle

				local isTransparent = (cardConfig.Transparent == true) or (cardConfig.NoBackground == true) or (cardTitle == "AVATAR PREVIEW")
				local card = Instance.new("Frame")
				card.Name = "CardFrame"
				card.Parent = container
				card.Size = UDim2.new(1, 0, 0, 0)
				card.AutomaticSize = Enum.AutomaticSize.Y
				card.Position = hasTitle and UDim2.new(0, 0, 0, 22) or UDim2.new(0, 0, 0, 0)
				card.BackgroundColor3 = THEME.CardBg
				card.BackgroundTransparency = isTransparent and 1 or THEME.CardTransparency
				card.BorderSizePixel = 0
				card.ZIndex = 5

				local corner = Instance.new("UICorner")
				corner.CornerRadius = UDim.new(0, cardConfig.CornerRadius or 16)
				corner.Parent = card

				local stroke = Instance.new("UIStroke")
				stroke.Parent = card
				stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				stroke.Color = THEME.CardStroke
				stroke.Transparency = isTransparent and 1 or THEME.CardStrokeTransparency
				stroke.Thickness = 1

				local list = Instance.new("UIListLayout")
				list.Parent = card
				list.SortOrder = Enum.SortOrder.LayoutOrder
				list.Padding = UDim.new(0, cardConfig.Padding or cardConfig.Spacing or (isTransparent and 8 or 0))

				local CardObj = { Frame = card, Title = cardTitle }
				local cardRows = {}
				local function refreshCardRowCorners()
					task.defer(rebalanceAllCards)
					if #cardRows == 1 then
						applyRowCorner(cardRows[1], "all")
					elseif #cardRows > 1 then
						for idx, r in ipairs(cardRows) do
							if idx == 1 then
								applyRowCorner(r, "top")
							elseif idx == #cardRows then
								applyRowCorner(r, "bottom")
							else
								applyRowCorner(r, "middle")
							end
						end
					end
				end

				function CardObj:AddToggle(opt)
					local textValue = opt.Name or "Toggle"
					local defaultState = opt.Default == true
					if opt.Default == nil and opt.Enabled ~= nil then
						defaultState = opt.Enabled == true
					end
					local hasDots = (opt.HasDots == true) or (opt.HasSubMenu == true) or (opt.SubMenu ~= nil) or (opt.Dots == true)
					local cornerType = opt.CornerType
					local callback = opt.Callback
					local state = defaultState

					local row = Instance.new("TextButton")
					row.Name = textValue .. "Row"
					row.Parent = card
					row.Size = UDim2.new(1, 0, 0, 41)
					row.Text = ""
					row.AutoButtonColor = false
					row.ZIndex = 6

					applyRowHoverAndCorners(row, cornerType)

					local rowHasIcon = opt.Icon ~= nil and opt.Icon ~= ""
					if rowHasIcon then
						local rowIcon = Instance.new("ImageLabel")
						rowIcon.Name = "RowIcon"
						rowIcon.Parent = row
						rowIcon.AnchorPoint = Vector2.new(0, 0.5)
						rowIcon.Position = UDim2.new(0, 14, 0.5, -0.5)
						rowIcon.Size = UDim2.new(0, 16, 0, 16)
						rowIcon.BackgroundTransparency = 1
						rowIcon.Image = formatAssetId(opt.Icon)
						rowIcon.ImageColor3 = state and THEME.TextPrimary or THEME.TextSecondary
						rowIcon.ScaleType = Enum.ScaleType.Fit
						rowIcon.ZIndex = 6
					end

					local label = Instance.new("TextLabel")
					label.Name = "RowLabel"
					label.Parent = row
					label.BackgroundTransparency = 1
					label.Size = UDim2.new(1, rowHasIcon and (hasDots and -104 or -80) or (hasDots and -82 or -58), 1, 0)
					label.Position = UDim2.new(0, rowHasIcon and 36 or 14, 0, 0)
					label.FontFace = FONT_MUSEO_500
					label.Text = textValue
					label.TextColor3 = state and THEME.TextPrimary or THEME.TextSecondary
					label.TextSize = 15.5
					label.TextXAlignment = Enum.TextXAlignment.Left
					label.ZIndex = 6

					table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = tabName })
					table.insert(cardRows, row)
					refreshCardRowCorners()
					task.defer(rebalanceAllCards)

					local controlsHolder = Instance.new("Frame")
					controlsHolder.Name = "ControlsHolder"
					controlsHolder.Parent = row
					controlsHolder.AnchorPoint = Vector2.new(1, 0.5)
					controlsHolder.BackgroundTransparency = 1
					controlsHolder.Size = UDim2.new(0, 0, 0, 18)
					controlsHolder.AutomaticSize = Enum.AutomaticSize.X
					controlsHolder.Position = UDim2.new(1, -14, 0.5, -0.5)
					controlsHolder.ZIndex = 6

					local chList = Instance.new("UIListLayout")
					chList.Parent = controlsHolder
					chList.FillDirection = Enum.FillDirection.Horizontal
					chList.HorizontalAlignment = Enum.HorizontalAlignment.Right
					chList.VerticalAlignment = Enum.VerticalAlignment.Center
					chList.SortOrder = Enum.SortOrder.LayoutOrder
					chList.Padding = UDim.new(0, 6)

					local hotkeyBadgeBtn = Instance.new("TextButton")
					hotkeyBadgeBtn.Name = "HotkeyBadge"
					hotkeyBadgeBtn.Parent = controlsHolder
					hotkeyBadgeBtn.LayoutOrder = 1
					hotkeyBadgeBtn.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
					hotkeyBadgeBtn.BackgroundTransparency = 0.20
					hotkeyBadgeBtn.BorderSizePixel = 0
					hotkeyBadgeBtn.Size = UDim2.new(0, 0, 0, 16)
					hotkeyBadgeBtn.AutomaticSize = Enum.AutomaticSize.X
					hotkeyBadgeBtn.FontFace = FONT_MUSEO_700
					hotkeyBadgeBtn.Text = ""
					hotkeyBadgeBtn.TextColor3 = Color3.fromRGB(200, 205, 220)
					hotkeyBadgeBtn.TextSize = 10.5
					hotkeyBadgeBtn.Visible = false
					hotkeyBadgeBtn.AutoButtonColor = false
					hotkeyBadgeBtn.ZIndex = 7

					local hkbCorner = Instance.new("UICorner")
					hkbCorner.CornerRadius = UDim.new(0, 4)
					hkbCorner.Parent = hotkeyBadgeBtn

					local hkbStroke = Instance.new("UIStroke")
					hkbStroke.Parent = hotkeyBadgeBtn
					hkbStroke.Color = Color3.fromRGB(30, 35, 48)
					hkbStroke.Thickness = 1.0

					local hkbPad = Instance.new("UIPadding")
					hkbPad.Parent = hotkeyBadgeBtn
					hkbPad.PaddingLeft = UDim.new(0, 5)
					hkbPad.PaddingRight = UDim.new(0, 5)

					local hotkeyItemsList = opt.Hotkeys or {}
					local function refreshHotkeyBadge()
						hotkeyBadgeBtn.Visible = false
					end
					refreshHotkeyBadge()

					local subItems = {}
					local dotsBtn = nil
					if hasDots then
						dotsBtn = Instance.new("TextButton")
						dotsBtn.Name = "DotsButton"
						dotsBtn.Parent = controlsHolder
						dotsBtn.LayoutOrder = 2
						dotsBtn.AnchorPoint = Vector2.new(0, 0.5)
						dotsBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
						dotsBtn.BackgroundTransparency = 1
						dotsBtn.Size = UDim2.new(0, 18, 0, 18)
						dotsBtn.FontFace = FONT_MUSEO_700
						dotsBtn.Text = "•••"
						dotsBtn.TextColor3 = THEME.TextSecondary
						dotsBtn.TextSize = 11.5
						dotsBtn.TextXAlignment = Enum.TextXAlignment.Center
						dotsBtn.TextYAlignment = Enum.TextYAlignment.Center
						dotsBtn.AutoButtonColor = false
						dotsBtn.ZIndex = 7

						local dotsCorner = Instance.new("UICorner")
						dotsCorner.CornerRadius = UDim.new(0, 4)
						dotsCorner.Parent = dotsBtn

						dotsBtn.MouseEnter:Connect(function() createTween(dotsBtn, 0.15, { TextColor3 = THEME.TextPrimary, BackgroundTransparency = 0 }) end)
						dotsBtn.MouseLeave:Connect(function()
							if dotsBtn:GetAttribute("SubMenuOpen") == true then return end
							createTween(dotsBtn, 0.15, { TextColor3 = THEME.TextSecondary, BackgroundTransparency = 1 })
						end)

						dotsBtn.MouseButton1Click:Connect(function()
							openSubMenuModal(dotsBtn, opt.SubTitle or textValue, function(sub)
								if typeof(opt.SubMenu) == "function" then
									opt.SubMenu(sub)
								else
									for _, item in ipairs(subItems) do
										if item.Type == "Toggle" then
											sub:AddToggle(item.Opt)
										elseif item.Type == "Slider" then
											sub:AddSlider(item.Opt)
										elseif item.Type == "Divider" then
											sub:AddDivider()
										end
									end
								end
							end)
						end)
					end

					local toggleBtn = Instance.new("TextButton")
					toggleBtn.Name = "Toggle"
					toggleBtn.Parent = controlsHolder
					toggleBtn.LayoutOrder = 4
					toggleBtn.AnchorPoint = Vector2.new(0, 0.5)
					toggleBtn.Size = UDim2.new(0, 30, 0, 18)
					toggleBtn.BackgroundColor3 = state and THEME.ToggleActive or THEME.ToggleOff
					toggleBtn.BorderSizePixel = 0
					toggleBtn.Text = ""
					toggleBtn.AutoButtonColor = false
					toggleBtn.ZIndex = 7

					local toggleCorner = Instance.new("UICorner")
					toggleCorner.CornerRadius = UDim.new(1, 0)
					toggleCorner.Parent = toggleBtn

					local knob = Instance.new("Frame")
					knob.Name = "Knob"
					knob.Parent = toggleBtn
					knob.AnchorPoint = Vector2.new(0.5, 0.5)
					knob.Size = UDim2.new(0, 14, 0, 14)
					knob.Position = state and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 9, 0.5, 0)
					knob.BackgroundColor3 = state and THEME.KnobOn or THEME.KnobOff
					knob.BorderSizePixel = 0
					knob.ZIndex = 8

					local knobCorner = Instance.new("UICorner")
					knobCorner.CornerRadius = UDim.new(1, 0)
					knobCorner.Parent = knob

					local function updateToggle(anim)
						local targetPos = state and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 9, 0.5, 0)
						local targetColor = state and THEME.ToggleActive or THEME.ToggleOff
						local targetKnobColor = state and THEME.KnobOn or THEME.KnobOff
						local targetTextColor = state and THEME.TextPrimary or THEME.TextSecondary

						if anim then
							createTween(toggleBtn, 0.20, { BackgroundColor3 = targetColor }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							createTween(knob, 0.20, { Position = targetPos, BackgroundColor3 = targetKnobColor }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							createTween(label, 0.20, { TextColor3 = targetTextColor }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						else
							toggleBtn.BackgroundColor3 = targetColor
							knob.Position = targetPos
							knob.BackgroundColor3 = targetKnobColor
							label.TextColor3 = targetTextColor
						end
					end

					registerAccentRefresher(function()
						if state then toggleBtn.BackgroundColor3 = THEME.ToggleActive end
					end)

					local function onToggleClick()
						state = not state
						updateToggle(true)
						if callback then callback(state) end
						syncControlHotkeyHUD(controlData)
					end

					local isEnableToggle = (tostring(textValue):lower() == "enabled" or tostring(textValue):lower() == "enable")
					local resolvedDisplayName = opt.DisplayName or ((isEnableToggle and cardTitle and cardTitle ~= "" and cardTitle ~= "MODULE") and formatTitleCase(cardTitle) or textValue)

					local controlData = {
						Name = textValue,
						DisplayName = resolvedDisplayName,
						CardTitle = cardTitle,
						Default = defaultState,
						GetCurrentValue = function() return state end,
						SetCurrentValue = function(val, fireCb)
							state = (val == true)
							updateToggle(true)
							if fireCb ~= false and callback then callback(state) end
							syncControlHotkeyHUD(controlData)
						end,
						Reset = function()
							state = defaultState
							updateToggle(true)
							if callback then callback(state) end
							syncControlHotkeyHUD(controlData)
						end,
						Hotkeys = hotkeyItemsList,
						RefreshBadges = refreshHotkeyBadge,
					}
					table.insert(registeredControlsForHUD, controlData)

					hotkeyBadgeBtn.MouseButton1Click:Connect(function()
						openHotkeyContextMenu(toggleBtn, controlData)
					end)

					toggleBtn.MouseButton1Click:Connect(onToggleClick)
					row.MouseButton1Click:Connect(onToggleClick)

					local function onMiddleClick(input)
						if input.UserInputType == Enum.UserInputType.MouseButton3 then
							if activeHotkeyContextMenu or activeColorPickerBackdrop or activeDropdownBackdrop or activeSubMenuBackdrop then return end
							openHotkeyContextMenu(toggleBtn or row, controlData)
						end
					end

					row.InputBegan:Connect(onMiddleClick)

					local controller = {
						Type = "Toggle",
						Name = textValue,
						Default = defaultState,
						Get = function() return state end,
						Set = function(val, fireCb)
							state = (val == true)
							updateToggle(true)
							if fireCb ~= false and callback then callback(state) end
							syncControlHotkeyHUD(controlData)
						end,
						GetHotkeys = function()
							local result = {}
							for _, hk in ipairs(hotkeyItemsList) do
								if hk.keyName and hk.keyName ~= "Unbound" and hk.keyName ~= "" then
									local keyStr = nil
									if hk.key then
										if typeof(hk.key) == "EnumItem" then
											keyStr = tostring(hk.key)
										end
									end
									table.insert(result, {
										keyName = hk.keyName,
										keyEnum = keyStr,
										mode = hk.mode or "Toggle",
										visible = (hk.visible ~= false),
										controlName = hk.controlName or textValue,
									})
								end
							end
							return result
						end,
						SetHotkeys = function(hkDataList)
							for i = #hotkeyItemsList, 1, -1 do
								unregisterGlobalHotkey(hotkeyItemsList[i])
								table.remove(hotkeyItemsList, i)
							end
							for _, hkData in ipairs(hkDataList) do
								local resolvedKey = resolveKeyEnum(hkData.keyEnum, hkData.keyName)
								local newHk = {
									id = tick(),
									controlName = hkData.controlName or textValue,
									displayName = textValue,
									controlData = controlData,
									key = resolvedKey,
									keyName = hkData.keyName or "Unbound",
									mode = hkData.mode or "Toggle",
									visible = (hkData.visible ~= false),
									toggleFn = function()
										if controlData.GetCurrentValue and controlData.SetCurrentValue then
											local cur = controlData.GetCurrentValue()
											controlData.SetCurrentValue(not cur, true)
										end
									end,
									setValFn = function(v)
										if controlData.SetCurrentValue then
											controlData.SetCurrentValue(v, true)
										end
									end,
								}
								table.insert(hotkeyItemsList, newHk)
								registerGlobalHotkey(newHk)
							end
							refreshHotkeyBadge()
							syncControlHotkeyHUD(controlData)
						end,
						AddToggle = function(self, tOpt)
							table.insert(subItems, { Type = "Toggle", Opt = tOpt })
							local subModalTitle = opt.SubTitle or textValue
							local subKey = tostring(subModalTitle) .. "::" .. tostring(tOpt.Name or "Toggle")
							subMenuControlRegistry[subKey] = tOpt
							if tOpt.Hotkeys and #tOpt.Hotkeys > 0 and subMenuStateCache[subKey .. "::__Hotkeys"] == nil then
								subMenuStateCache[subKey .. "::__Hotkeys"] = tOpt.Hotkeys
							end
							return self
						end,
						AddSlider = function(self, sOpt)
							table.insert(subItems, { Type = "Slider", Opt = sOpt })
							return self
						end,
						AddDropdown = function(self, dOpt)
							table.insert(subItems, { Type = "Dropdown", Opt = dOpt })
							return self
						end,
						AddColorPicker = function(self, cOpt)
							table.insert(subItems, { Type = "ColorPicker", Opt = cOpt })
							return self
						end,
						AddDivider = function(self)
							table.insert(subItems, { Type = "Divider" })
							return self
						end,
						CreateGroup = function(self)
							table.insert(subItems, { Type = "Divider" })
							return self
						end,
						Row = row
					}
					if opt.SubMenu and typeof(opt.SubMenu) == "function" then
						preloadSubMenu(opt.SubTitle or textValue, opt.SubMenu)
					end
					ConfigManager.Register(card, textValue, controller)
					return controller
				end

				function CardObj:AddSlider(opt)
					local textValue = opt.Name or "Slider"
					local minVal = opt.Min or 0
					local maxVal = opt.Max or 100
					local defaultValue = opt.Default or minVal
					local suffix = opt.Suffix or ""
					local hasDots = (opt.HasDots == true) or (opt.HasSubMenu == true) or (opt.SubMenu ~= nil) or (opt.Dots == true)
					local cornerType = opt.CornerType
					local callback = opt.Callback
					local value = defaultValue
					local alpha = (maxVal > minVal) and math.clamp((defaultValue - minVal) / (maxVal - minVal), 0, 1) or 0
					local subItems = {}

					local precision = getSliderPrecision(opt, minVal, maxVal, defaultValue)
					local step = opt.Step or (type(opt.Decimal) == "number" and opt.Decimal > 0 and (1 / (10 ^ opt.Decimal)) or nil)
					local function formatSliderVal(val, suf)
						return formatSliderDisplay(val, suf, precision)
					end

					local row = Instance.new("Frame")
					row.Name = textValue .. "Row"
					row.Parent = card
					row.Size = UDim2.new(1, 0, 0, 41)
					row.ZIndex = 6

					local onEnter, onLeave = applyRowHoverAndCorners(row, cornerType)

					local label = Instance.new("TextLabel")
					label.Name = "RowLabel"
					label.Parent = row
					label.BackgroundTransparency = 1
					label.Size = UDim2.new(1, hasDots and -145 or -125, 1, 0)
					label.Position = UDim2.new(0, 14, 0, 0)
					label.FontFace = FONT_MUSEO_500
					label.Text = textValue
					label.TextColor3 = THEME.TextPrimary
					label.TextSize = 15.0
					label.TextXAlignment = Enum.TextXAlignment.Left
					label.TextYAlignment = Enum.TextYAlignment.Center
					label.ClipsDescendants = true
					label.TextTruncate = Enum.TextTruncate.AtEnd
					label.ZIndex = 6

					table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = tabName })
					table.insert(cardRows, row)
					refreshCardRowCorners()
					task.defer(rebalanceAllCards)

					local sliderW = 66
					local barRightOffset = 52

					local dotsBtn = nil
					if hasDots then
						dotsBtn = Instance.new("TextButton")
						dotsBtn.Name = "DotsButton"
						dotsBtn.Parent = row
						dotsBtn.AnchorPoint = Vector2.new(1, 0.5)
						dotsBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
						dotsBtn.BackgroundTransparency = 1
						dotsBtn.Size = UDim2.new(0, 18, 0, 18)
						dotsBtn.Position = UDim2.new(1, -(barRightOffset + sliderW + 12), 0.5, -0.5)
						dotsBtn.FontFace = FONT_MUSEO_700
						dotsBtn.Text = "•••"
						dotsBtn.TextColor3 = THEME.TextSecondary
						dotsBtn.TextSize = 11.5
						dotsBtn.TextXAlignment = Enum.TextXAlignment.Center
						dotsBtn.TextYAlignment = Enum.TextYAlignment.Center
						dotsBtn.AutoButtonColor = false
						dotsBtn.ZIndex = 9

						local dotsCorner = Instance.new("UICorner")
						dotsCorner.CornerRadius = UDim.new(0, 4)
						dotsCorner.Parent = dotsBtn

						dotsBtn.MouseEnter:Connect(function() createTween(dotsBtn, 0.15, { TextColor3 = THEME.TextPrimary, BackgroundTransparency = 0 }) end)
						dotsBtn.MouseLeave:Connect(function()
							if dotsBtn:GetAttribute("SubMenuOpen") == true then return end
							createTween(dotsBtn, 0.15, { TextColor3 = THEME.TextSecondary, BackgroundTransparency = 1 })
						end)

						dotsBtn.MouseButton1Click:Connect(function()
							openSubMenuModal(dotsBtn, opt.SubTitle or textValue, function(sub)
								if typeof(opt.SubMenu) == "function" then
									opt.SubMenu(sub)
								else
									for _, item in ipairs(subItems) do
										if item.Type == "Toggle" then
											sub:AddToggle(item.Opt)
										elseif item.Type == "Slider" then
											sub:AddSlider(item.Opt)
										elseif item.Type == "Divider" then
											sub:AddDivider()
										end
									end
								end
							end)
						end)
					end

					local valueBox = Instance.new("Frame")
					valueBox.Name = "ValueBox"
					valueBox.Parent = row
					valueBox.AnchorPoint = Vector2.new(1, 0.5)
					valueBox.Size = UDim2.new(0, 46, 0, 24)
					valueBox.Position = UDim2.new(1, -12, 0.5, -0.5)
					valueBox.BackgroundColor3 = THEME.ValueBg
					valueBox.BackgroundTransparency = THEME.DropdownTransparency
					valueBox.BorderSizePixel = 0
					valueBox.ZIndex = 6

					local valueCorner = Instance.new("UICorner")
					valueCorner.CornerRadius = UDim.new(0, 6)
					valueCorner.Parent = valueBox

					local valueStroke = Instance.new("UIStroke")
					valueStroke.Parent = valueBox
					valueStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					valueStroke.Color = THEME.CardStroke
					valueStroke.Transparency = THEME.ValueStrokeTransparency
					valueStroke.Thickness = 1

					local valueLabel = Instance.new("TextLabel")
					valueLabel.Name = "ValueText"
					valueLabel.Parent = valueBox
					valueLabel.BackgroundTransparency = 1
					valueLabel.Size = UDim2.new(1, 0, 1, 0)
					valueLabel.FontFace = FONT_MUSEO_600
					valueLabel.Text = formatSliderVal(value, suffix)
					valueLabel.TextColor3 = THEME.TextPrimary
					valueLabel.TextSize = 12
					valueLabel.TextXAlignment = Enum.TextXAlignment.Center
					valueLabel.TextYAlignment = Enum.TextYAlignment.Center
					valueLabel.ZIndex = 7

					local currentBarOffset = 84

					local sliderBar = Instance.new("Frame")
					sliderBar.Name = "SliderBar"
					sliderBar.Parent = row
					sliderBar.AnchorPoint = Vector2.new(1, 0.5)
					sliderBar.Size = UDim2.new(0, sliderW, 0, 4)
					sliderBar.Position = UDim2.new(1, -currentBarOffset, 0.5, -0.5)
					sliderBar.BackgroundColor3 = THEME.SliderBg
					sliderBar.BorderSizePixel = 0
					sliderBar.ZIndex = 6

					local sliderBarCorner = Instance.new("UICorner")
					sliderBarCorner.CornerRadius = UDim.new(1, 0)
					sliderBarCorner.Parent = sliderBar

					local sliderFill = Instance.new("Frame")
					sliderFill.Name = "SliderFill"
					sliderFill.Parent = sliderBar
					sliderFill.Size = UDim2.new(alpha, 0, 1, 0)
					sliderFill.BackgroundColor3 = THEME.SliderFill
					sliderFill.BorderSizePixel = 0
					sliderFill.ZIndex = 7

					local sliderFillCorner = Instance.new("UICorner")
					sliderFillCorner.CornerRadius = UDim.new(1, 0)
					sliderFillCorner.Parent = sliderFill

					registerAccentRefresher(function()
						sliderFill.BackgroundColor3 = THEME.SliderFill
					end)

					local sliderKnob = Instance.new("Frame")
					sliderKnob.Name = "SliderKnob"
					sliderKnob.Parent = sliderBar
					sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
					sliderKnob.Size = UDim2.new(0, 10, 0, 10)
					sliderKnob.Position = UDim2.new(alpha, 0, 0.5, 0)
					sliderKnob.BackgroundColor3 = THEME.KnobOn
					sliderKnob.BorderSizePixel = 0
					sliderKnob.ZIndex = 8

					local sliderKnobCorner = Instance.new("UICorner")
					sliderKnobCorner.CornerRadius = UDim.new(1, 0)
					sliderKnobCorner.Parent = sliderKnob

					local sliderHitbox = Instance.new("TextButton")
					sliderHitbox.Name = "SliderHitbox"
					sliderHitbox.Parent = row
					sliderHitbox.AnchorPoint = Vector2.new(1, 0.5)
					sliderHitbox.Position = UDim2.new(1, -12, 0.5, 0)
					sliderHitbox.Size = UDim2.new(0, currentBarOffset + sliderW + 6, 1, 0)
					sliderHitbox.BackgroundTransparency = 1
					sliderHitbox.Text = ""
					sliderHitbox.AutoButtonColor = false
					sliderHitbox.ZIndex = 8

					if dotsBtn then
						dotsBtn.Position = UDim2.new(1, -(currentBarOffset + sliderW + 6), 0.5, 0)
					end
					label.Size = UDim2.new(1, -(currentBarOffset + sliderW + (hasDots and 26 or 10)), 1, 0)

					local function updateValueLayout()
						local textW = valueLabel.TextBounds.X
						if textW <= 0 then
							local txt = valueLabel.Text
							textW = #txt * 7
						end

						local boxW = math.clamp(textW + 12, 34, 64)

						if valueBox.Size.X.Offset ~= boxW then
							createTween(valueBox, 0.2, { Size = UDim2.new(0, boxW, 0, 24) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						end
					end

					valueLabel:GetPropertyChangedSignal("TextBounds"):Connect(updateValueLayout)
					task.defer(updateValueLayout)

					local function setSliderFromMouse(xPos, animate)
						local inset = GuiService:GetGuiInset()
						local guiX = xPos - inset.X
						local barX = sliderBar.AbsolutePosition.X
						local barW = sliderBar.AbsoluteSize.X
						if barW <= 0 then return end
						local newAlpha = math.clamp((guiX - barX) / barW, 0, 1)

						value = minVal + (maxVal - minVal) * newAlpha
						value = roundSliderValue(value, precision, step)
						valueLabel.Text = formatSliderVal(value, suffix)

						updateValueLayout()
						local targetFillSize = UDim2.new(newAlpha, 0, 1, 0)
						local targetKnobPos = UDim2.new(newAlpha, 0, 0.5, 0)
						if animate ~= false then
							createTween(sliderFill, 0.08, { Size = targetFillSize }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
							createTween(sliderKnob, 0.08, { Position = targetKnobPos }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
						else
							sliderFill.Size = targetFillSize
							sliderKnob.Position = targetKnobPos
						end
						if callback then
							callback(value)
						end
					end

					sliderHitbox.MouseButton1Down:Connect(function()
						activeSliderSetter = setSliderFromMouse
						local mousePos = UserInputService:GetMouseLocation()
						setSliderFromMouse(mousePos.X)
					end)

					local function onSliderEnter()
						if onEnter then onEnter() end
						createTween(valueLabel, 0.15, { TextColor3 = THEME.TextPrimary })
					end

					local function onSliderLeave()
						if onLeave then onLeave() end
						createTween(valueLabel, 0.15, { TextColor3 = THEME.TextSecondary })
					end

					sliderHitbox.MouseEnter:Connect(onSliderEnter)
					sliderHitbox.MouseLeave:Connect(onSliderLeave)

					local function setSliderVal(val, fireCallback)
						val = tonumber(val) or defaultValue
						value = math.clamp(val, minVal, maxVal)
						value = roundSliderValue(value, precision, step)
						local nAlpha = (maxVal > minVal) and math.clamp((value - minVal) / (maxVal - minVal), 0, 1) or 0
						valueLabel.Text = formatSliderVal(value, suffix)
						updateValueLayout()
						sliderFill.Size = UDim2.new(nAlpha, 0, 1, 0)
						sliderKnob.Position = UDim2.new(nAlpha, 0, 0.5, 0)
						if fireCallback ~= false and callback then
							callback(value)
						end
					end

					local controller = {
						Type = "Slider",
						Name = textValue,
						Default = defaultValue,
						Get = function() return value end,
						Set = setSliderVal,
						Row = row
					}
					if opt.SubMenu and typeof(opt.SubMenu) == "function" then
						preloadSubMenu(opt.SubTitle or textValue, opt.SubMenu)
					end
					ConfigManager.Register(card, textValue, controller)
					return controller
				end

				function CardObj:AddDropdown(opt)
					local textValue = opt.Name or "Dropdown"
					local options = opt.Options or opt.List or {"Option 1", "Option 2"}
					local isMulti = opt.Multi == true
					local defaultValue = opt.Default or (isMulti and {options[1]} or options[1])
					local cornerType = opt.CornerType
					local callback = opt.Callback

					local defaultDisplay = "None"
					if typeof(defaultValue) == "table" then
						defaultDisplay = #defaultValue == 0 and "None" or table.concat(defaultValue, ", ")
					elseif defaultValue and tostring(defaultValue) ~= "" then
						defaultDisplay = tostring(defaultValue)
					end

					local row = Instance.new("Frame")
					row.Name = textValue .. "Row"
					row.Parent = card
					row.Size = UDim2.new(1, 0, 0, 41)
					row.ZIndex = 6

					applyRowHoverAndCorners(row, cornerType)

					local rowHasIcon = opt.Icon ~= nil and opt.Icon ~= ""
					if rowHasIcon then
						local rowIcon = Instance.new("ImageLabel")
						rowIcon.Name = "RowIcon"
						rowIcon.Parent = row
						rowIcon.AnchorPoint = Vector2.new(0, 0.5)
						rowIcon.Position = UDim2.new(0, 14, 0.5, -0.5)
						rowIcon.Size = UDim2.new(0, 16, 0, 16)
						rowIcon.BackgroundTransparency = 1
						rowIcon.Image = formatAssetId(opt.Icon)
						rowIcon.ImageColor3 = THEME.TextPrimary
						rowIcon.ScaleType = Enum.ScaleType.Fit
						rowIcon.ZIndex = 6
				end

					local label = Instance.new("TextLabel")
					label.Name = "RowLabel"
					label.Parent = row
					label.BackgroundTransparency = 1
					label.Size = UDim2.new(1, rowHasIcon and -152 or -130, 1, 0)
					label.Position = UDim2.new(0, rowHasIcon and 36 or 14, 0, 0)
					label.FontFace = FONT_MUSEO_500
					label.Text = textValue
					label.TextColor3 = THEME.TextPrimary
					label.TextSize = 15.5
					label.TextXAlignment = Enum.TextXAlignment.Left
					label.ZIndex = 6

					table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = tabName })
					table.insert(cardRows, row)
					refreshCardRowCorners()
					task.defer(rebalanceAllCards)

					local dropBox = Instance.new("TextButton")
					dropBox.Name = "DropBox"
					dropBox.Parent = row
					dropBox.AnchorPoint = Vector2.new(1, 0.5)
					dropBox.Size = UDim2.new(0, 124, 0, 24)
					dropBox.Position = UDim2.new(1, -14, 0.5, -0.5)
					dropBox.BackgroundColor3 = THEME.DropdownBg
					dropBox.BackgroundTransparency = THEME.DropdownTransparency
					dropBox.BorderSizePixel = 0
					dropBox.Text = ""
					dropBox.AutoButtonColor = false
					dropBox.ZIndex = 6

					local dropCorner = Instance.new("UICorner")
					dropCorner.CornerRadius = UDim.new(0, 6)
					dropCorner.Parent = dropBox

					local dropStroke = Instance.new("UIStroke")
					dropStroke.Parent = dropBox
					dropStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					dropStroke.Color = THEME.CardStroke
					dropStroke.Transparency = THEME.ValueStrokeTransparency
					dropStroke.Thickness = 1

					local dropText = Instance.new("TextLabel")
					dropText.Name = "SelectedText"
					dropText.Parent = dropBox
					dropText.BackgroundTransparency = 1
					dropText.Size = UDim2.new(1, -22, 1, 0)
					dropText.Position = UDim2.new(0, 8, 0, 0)
					dropText.FontFace = FONT_MUSEO_500
					dropText.Text = defaultDisplay
					dropText.TextColor3 = THEME.TextPrimary
					dropText.TextSize = 13.5
					dropText.TextTruncate = Enum.TextTruncate.AtEnd
					dropText.TextXAlignment = Enum.TextXAlignment.Left
					dropText.ZIndex = 7

					local chevron = Instance.new("ImageLabel")
					chevron.Name = "Chevron"
					chevron.Parent = dropBox
					chevron.BackgroundTransparency = 1
					chevron.AnchorPoint = Vector2.new(1, 0.5)
					chevron.Size = UDim2.new(0, 15, 0, 15)
					chevron.Position = UDim2.new(1, -6, 0.5, 0)
					chevron.Image = "rbxassetid://" .. tostring(TOP_DROPDOWN_ARROW_IMAGE_ID)
					chevron.ScaleType = Enum.ScaleType.Fit
					chevron.ImageColor3 = THEME.TextSecondary
					chevron.ZIndex = 7

					dropBox.MouseButton1Click:Connect(function()
						openDropdown(dropBox, dropText, options, isMulti, callback, textValue, opt.Icons)
					end)

					if isMulti and typeof(defaultValue) == "table" then
						pcall(function()
							local enc = HttpService:JSONEncode(defaultValue)
							dropBox:SetAttribute("SelectedItems", enc)
							dropText:SetAttribute("SelectedItems", enc)
						end)
					end

					local controller = {
						Type = "Dropdown",
						Name = textValue,
						Default = isMulti and (typeof(defaultValue) == "table" and defaultValue or {defaultValue}) or defaultDisplay,
						Get = function()
							if isMulti then
								local attr = dropBox:GetAttribute("SelectedItems") or dropText:GetAttribute("SelectedItems")
								if attr and attr ~= "" then
									local ok, decoded = pcall(function() return HttpService:JSONDecode(attr) end)
									if ok and typeof(decoded) == "table" then
										return decoded
									end
								end
							end
							return dropText.Text
						end,
						Set = function(val, fireCb)
							if isMulti then
								local tblVal = {}
								if typeof(val) == "table" then
									for _, v in ipairs(val) do
										if v and tostring(v) ~= "" then table.insert(tblVal, tostring(v)) end
									end
								elseif val and tostring(val) ~= "" then
									table.insert(tblVal, tostring(val))
								end
								pcall(function()
									local enc = HttpService:JSONEncode(tblVal)
									dropBox:SetAttribute("SelectedItems", enc)
									dropText:SetAttribute("SelectedItems", enc)
								end)
								dropText.Text = #tblVal == 0 and "None" or table.concat(tblVal, ", ")
								if fireCb ~= false and callback then callback(tblVal) end
							else
								local strVal = tostring(val or "")
								pcall(function()
									local enc = HttpService:JSONEncode({ strVal })
									dropBox:SetAttribute("SelectedItems", enc)
									dropText:SetAttribute("SelectedItems", enc)
								end)
								dropText.Text = (strVal == "" or strVal == "nil") and "None" or strVal
								if fireCb ~= false and callback then callback(strVal) end
							end
						end,
						Refresh = function(self, newOptions)
							options = newOptions
						end,
						Row = row
					}
					if opt.SubMenu and typeof(opt.SubMenu) == "function" then
						preloadSubMenu(opt.SubTitle or textValue, opt.SubMenu)
					end
					ConfigManager.Register(card, textValue, controller)
					return controller
				end

				function CardObj:AddMultiDropdown(opt)
					opt = opt or {}
					opt.Multi = true
					return self:AddDropdown(opt)
				end

				function CardObj:AddColorToggle(opt)
					local textValue = opt.Name or "ColorToggle"
					local defaultState = opt.Default == true
					local currentColor = opt.DefaultColor or (typeof(opt.Default) == "Color3" and opt.Default or Color3.fromRGB(255, 255, 255))
					local hasDots = (opt.HasDots == true) or (opt.HasSubMenu == true) or (opt.SubMenu ~= nil) or (opt.Dots == true)
					local cornerType = opt.CornerType
					local callback = opt.Callback
					local state = defaultState
					local subItems = {}

					local row = Instance.new("TextButton")
					row.Name = textValue .. "Row"
					row.Parent = card
					row.Size = UDim2.new(1, 0, 0, 41)
					row.Text = ""
					row.AutoButtonColor = false
					row.ZIndex = 6

					applyRowHoverAndCorners(row, cornerType)

					local rowHasIcon = opt.Icon ~= nil and opt.Icon ~= ""
					if rowHasIcon then
						local rowIcon = Instance.new("ImageLabel")
						rowIcon.Name = "RowIcon"
						rowIcon.Parent = row
						rowIcon.AnchorPoint = Vector2.new(0, 0.5)
						rowIcon.Position = UDim2.new(0, 14, 0.5, -0.5)
						rowIcon.Size = UDim2.new(0, 16, 0, 16)
						rowIcon.BackgroundTransparency = 1
						rowIcon.Image = formatAssetId(opt.Icon)
						rowIcon.ImageColor3 = state and THEME.TextPrimary or THEME.TextSecondary
						rowIcon.ScaleType = Enum.ScaleType.Fit
						rowIcon.ZIndex = 6
					end

					local label = Instance.new("TextLabel")
					label.Name = "RowLabel"
					label.Parent = row
					label.BackgroundTransparency = 1
					label.Size = UDim2.new(1, rowHasIcon and (hasDots and -128 or -104) or (hasDots and -106 or -82), 1, 0)
					label.Position = UDim2.new(0, rowHasIcon and 36 or 14, 0, 0)
					label.FontFace = FONT_MUSEO_500
					label.Text = textValue
					label.TextColor3 = state and THEME.TextPrimary or THEME.TextSecondary
					label.TextSize = 15.5
					label.TextXAlignment = Enum.TextXAlignment.Left
					label.ZIndex = 6

					table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = tabName })
					table.insert(cardRows, row)
					refreshCardRowCorners()
					task.defer(rebalanceAllCards)

					local controlsHolder = Instance.new("Frame")
					controlsHolder.Name = "ControlsHolder"
					controlsHolder.Parent = row
					controlsHolder.AnchorPoint = Vector2.new(1, 0.5)
					controlsHolder.BackgroundTransparency = 1
					controlsHolder.Size = UDim2.new(0, 0, 0, 18)
					controlsHolder.AutomaticSize = Enum.AutomaticSize.X
					controlsHolder.Position = UDim2.new(1, -14, 0.5, -0.5)
					controlsHolder.ZIndex = 6

					local cchList = Instance.new("UIListLayout")
					cchList.Parent = controlsHolder
					cchList.FillDirection = Enum.FillDirection.Horizontal
					cchList.HorizontalAlignment = Enum.HorizontalAlignment.Right
					cchList.VerticalAlignment = Enum.VerticalAlignment.Center
					cchList.SortOrder = Enum.SortOrder.LayoutOrder
					cchList.Padding = UDim.new(0, 6)

					local colorHkBadge = Instance.new("TextButton")
					colorHkBadge.Name = "HotkeyBadge"
					colorHkBadge.Parent = controlsHolder
					colorHkBadge.LayoutOrder = 1
					colorHkBadge.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
					colorHkBadge.BackgroundTransparency = 0.20
					colorHkBadge.BorderSizePixel = 0
					colorHkBadge.Size = UDim2.new(0, 0, 0, 16)
					colorHkBadge.AutomaticSize = Enum.AutomaticSize.X
					colorHkBadge.FontFace = FONT_MUSEO_700
					colorHkBadge.Text = ""
					colorHkBadge.TextColor3 = Color3.fromRGB(200, 205, 220)
					colorHkBadge.TextSize = 10.5
					colorHkBadge.Visible = false
					colorHkBadge.AutoButtonColor = false
					colorHkBadge.ZIndex = 7

					local chkbCorner = Instance.new("UICorner")
					chkbCorner.CornerRadius = UDim.new(0, 4)
					chkbCorner.Parent = colorHkBadge

					local chkbStroke = Instance.new("UIStroke")
					chkbStroke.Parent = colorHkBadge
					chkbStroke.Color = Color3.fromRGB(30, 35, 48)
					chkbStroke.Thickness = 1.0

					local chkbPad = Instance.new("UIPadding")
					chkbPad.Parent = colorHkBadge
					chkbPad.PaddingLeft = UDim.new(0, 5)
					chkbPad.PaddingRight = UDim.new(0, 5)

					local colorHotkeysList = opt.Hotkeys or {}
					local function refreshColorHkBadge()
						colorHkBadge.Visible = false
					end
					refreshColorHkBadge()

					local dotsBtn = nil
					if hasDots then
						dotsBtn = Instance.new("TextButton")
						dotsBtn.Name = "DotsButton"
						dotsBtn.Parent = controlsHolder
						dotsBtn.LayoutOrder = 2
						dotsBtn.AnchorPoint = Vector2.new(0, 0.5)
						dotsBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
						dotsBtn.BackgroundTransparency = 1
						dotsBtn.Size = UDim2.new(0, 18, 0, 18)
						dotsBtn.FontFace = FONT_MUSEO_700
						dotsBtn.Text = "•••"
						dotsBtn.TextColor3 = THEME.TextSecondary
						dotsBtn.TextSize = 11.5
						dotsBtn.TextXAlignment = Enum.TextXAlignment.Center
						dotsBtn.TextYAlignment = Enum.TextYAlignment.Center
						dotsBtn.AutoButtonColor = false
						dotsBtn.ZIndex = 7

						local dotsCorner = Instance.new("UICorner")
						dotsCorner.CornerRadius = UDim.new(0, 4)
						dotsCorner.Parent = dotsBtn

						dotsBtn.MouseEnter:Connect(function() createTween(dotsBtn, 0.15, { TextColor3 = THEME.TextPrimary, BackgroundTransparency = 0 }) end)
						dotsBtn.MouseLeave:Connect(function()
							if dotsBtn:GetAttribute("SubMenuOpen") == true then return end
							createTween(dotsBtn, 0.15, { TextColor3 = THEME.TextSecondary, BackgroundTransparency = 1 })
						end)

						dotsBtn.MouseButton1Click:Connect(function()
							openSubMenuModal(dotsBtn, opt.SubTitle or textValue, function(sub)
								if typeof(opt.SubMenu) == "function" then
									opt.SubMenu(sub)
								else
									for _, item in ipairs(subItems) do
										if item.Type == "Toggle" then
											sub:AddToggle(item.Opt)
										elseif item.Type == "Slider" then
											sub:AddSlider(item.Opt)
										elseif item.Type == "Dropdown" then
											sub:AddDropdown(item.Opt)
										elseif item.Type == "Divider" then
											sub:AddDivider()
										end
									end
								end
							end)
						end)
					end

					local colorBox = Instance.new("TextButton")
					colorBox.Name = "ColorBox"
					colorBox.Parent = controlsHolder
					colorBox.LayoutOrder = 3
					colorBox.AnchorPoint = Vector2.new(0, 0.5)
					colorBox.Size = UDim2.new(0, 16, 0, 16)
					colorBox.BackgroundColor3 = currentColor
					colorBox.BorderSizePixel = 0
					colorBox.AutoButtonColor = false
					colorBox.Text = ""
					colorBox.ZIndex = 7

					local colorCorner = Instance.new("UICorner")
					colorCorner.CornerRadius = UDim.new(0, 4)
					colorCorner.Parent = colorBox

					local toggleBtn = Instance.new("TextButton")
					toggleBtn.Name = "Toggle"
					toggleBtn.Parent = controlsHolder
					toggleBtn.LayoutOrder = 4
					toggleBtn.AnchorPoint = Vector2.new(0, 0.5)
					toggleBtn.Size = UDim2.new(0, 30, 0, 18)
					toggleBtn.BackgroundColor3 = state and THEME.ToggleActive or THEME.ToggleOff
					toggleBtn.BorderSizePixel = 0
					toggleBtn.Text = ""
					toggleBtn.AutoButtonColor = false
					toggleBtn.ZIndex = 7

					local toggleCorner = Instance.new("UICorner")
					toggleCorner.CornerRadius = UDim.new(1, 0)
					toggleCorner.Parent = toggleBtn

					local knob = Instance.new("Frame")
					knob.Name = "Knob"
					knob.Parent = toggleBtn
					knob.AnchorPoint = Vector2.new(0.5, 0.5)
					knob.Size = UDim2.new(0, 14, 0, 14)
					knob.Position = state and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 9, 0.5, 0)
					knob.BackgroundColor3 = state and THEME.KnobOn or THEME.KnobOff
					knob.BorderSizePixel = 0
					knob.ZIndex = 8

					local knobCorner = Instance.new("UICorner")
					knobCorner.CornerRadius = UDim.new(1, 0)
					knobCorner.Parent = knob

					colorBox.MouseButton1Click:Connect(function()
						openColorPicker(colorBox, currentColor, function(newCol)
							currentColor = newCol
							colorBox.BackgroundColor3 = newCol
							if callback then callback(state, currentColor) end
						end)
					end)

					local function updateToggle(anim)
						local targetPos = state and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 9, 0.5, 0)
						local targetColor = state and THEME.ToggleActive or THEME.ToggleOff
						local targetKnobColor = state and THEME.KnobOn or THEME.KnobOff
						local targetTextColor = state and THEME.TextPrimary or THEME.TextSecondary

						if anim then
							createTween(toggleBtn, 0.15, { BackgroundColor3 = targetColor }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
							createTween(knob, 0.15, { Position = targetPos, BackgroundColor3 = targetKnobColor }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
							createTween(label, 0.15, { TextColor3 = targetTextColor }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
						else
							toggleBtn.BackgroundColor3 = targetColor
							knob.Position = targetPos
							knob.BackgroundColor3 = targetKnobColor
							label.TextColor3 = targetTextColor
						end
					end

					registerAccentRefresher(function()
						if state then toggleBtn.BackgroundColor3 = THEME.ToggleActive end
					end)

					local function onToggle()
						state = not state
						updateToggle(true)
						if callback then callback(state, currentColor) end
						syncControlHotkeyHUD(colorToggleControlData)
					end

					local isEnableToggle = (tostring(textValue):lower() == "enabled" or tostring(textValue):lower() == "enable")
					local resolvedDisplayName = opt.DisplayName or ((isEnableToggle and cardTitle and cardTitle ~= "" and cardTitle ~= "MODULE") and formatTitleCase(cardTitle) or textValue)

					local colorToggleControlData = {
						Name = textValue,
						DisplayName = resolvedDisplayName,
						CardTitle = cardTitle,
						Default = defaultState,
						GetCurrentValue = function() return state end,
						SetCurrentValue = function(val, fireCb)
							state = (val == true)
							updateToggle(true)
							if fireCb ~= false and callback then callback(state, currentColor) end
							syncControlHotkeyHUD(colorToggleControlData)
						end,
						Reset = function()
							state = defaultState
							updateToggle(true)
							if callback then callback(state, currentColor) end
							syncControlHotkeyHUD(colorToggleControlData)
						end,
						Hotkeys = colorHotkeysList,
						RefreshBadges = refreshColorHkBadge,
					}
					table.insert(registeredControlsForHUD, colorToggleControlData)

					colorHkBadge.MouseButton1Click:Connect(function()
						openHotkeyContextMenu(toggleBtn, colorToggleControlData)
					end)

					toggleBtn.MouseButton1Click:Connect(onToggle)
					row.MouseButton1Click:Connect(onToggle)

					local function onColorToggleMiddleClick(input)
						if input.UserInputType == Enum.UserInputType.MouseButton3 then
							if activeHotkeyContextMenu or activeColorPickerBackdrop or activeDropdownBackdrop or activeSubMenuBackdrop then return end
							openHotkeyContextMenu(toggleBtn or row, colorToggleControlData)
						end
					end

					row.InputBegan:Connect(onColorToggleMiddleClick)

					local controller = {
						Type = "ColorToggle",
						Name = textValue,
						Default = { Enabled = defaultState, Color = string.format("%d,%d,%d", math.floor(currentColor.R * 255), math.floor(currentColor.G * 255), math.floor(currentColor.B * 255)) },
						Get = function()
							return {
								Enabled = state,
								Color = string.format("%d,%d,%d", math.floor(currentColor.R * 255), math.floor(currentColor.G * 255), math.floor(currentColor.B * 255))
							}
						end,
						Set = function(val, fireCb)
							if typeof(val) == "table" then
								if val.Enabled ~= nil then state = (val.Enabled == true) end
								if typeof(val.Color) == "Color3" then
									currentColor = val.Color
									colorBox.BackgroundColor3 = currentColor
								elseif val.Color and typeof(val.Color) == "string" then
									local r, g, b = val.Color:match("(%d+)[,%s]+(%d+)[,%s]+(%d+)")
									if r and g and b then
										currentColor = Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
										colorBox.BackgroundColor3 = currentColor
									end
								end
							elseif typeof(val) == "boolean" then
								state = val
							elseif typeof(val) == "Color3" then
								currentColor = val
								colorBox.BackgroundColor3 = currentColor
							end
							updateToggle(true)
							if fireCb ~= false and callback then callback(state, currentColor) end
							syncControlHotkeyHUD(colorToggleControlData)
						end,
						GetHotkeys = function()
							local result = {}
							for _, hk in ipairs(colorHotkeysList) do
								if hk.keyName and hk.keyName ~= "Unbound" and hk.keyName ~= "" then
									local keyStr = nil
									if hk.key and typeof(hk.key) == "EnumItem" then
										keyStr = tostring(hk.key)
									end
									table.insert(result, {
										keyName = hk.keyName,
										keyEnum = keyStr,
										mode = hk.mode or "Toggle",
										visible = (hk.visible ~= false),
										controlName = hk.controlName or textValue,
									})
								end
							end
							return result
						end,
						SetHotkeys = function(hkDataList)
							for i = #colorHotkeysList, 1, -1 do
								unregisterGlobalHotkey(colorHotkeysList[i])
								table.remove(colorHotkeysList, i)
							end
							for _, hkData in ipairs(hkDataList) do
								local resolvedKey = resolveKeyEnum(hkData.keyEnum, hkData.keyName)
								local newHk = {
									id = tick(),
									controlName = hkData.controlName or textValue,
									displayName = textValue,
									controlData = colorToggleControlData,
									key = resolvedKey,
									keyName = hkData.keyName or "Unbound",
									mode = hkData.mode or "Toggle",
									visible = (hkData.visible ~= false),
									toggleFn = function()
										if colorToggleControlData.GetCurrentValue and colorToggleControlData.SetCurrentValue then
											local cur = colorToggleControlData.GetCurrentValue()
											colorToggleControlData.SetCurrentValue(not cur, true)
										end
									end,
									setValFn = function(v)
										if colorToggleControlData.SetCurrentValue then
											colorToggleControlData.SetCurrentValue(v, true)
										end
									end,
								}
								table.insert(colorHotkeysList, newHk)
								registerGlobalHotkey(newHk)
							end
							refreshColorHkBadge()
							syncControlHotkeyHUD(colorToggleControlData)
						end,
						AddToggle = function(self, tOpt) table.insert(subItems, { Type = "Toggle", Opt = tOpt }) return self end,
						AddSlider = function(self, sOpt) table.insert(subItems, { Type = "Slider", Opt = sOpt }) return self end,
						AddDropdown = function(self, dOpt) table.insert(subItems, { Type = "Dropdown", Opt = dOpt }) return self end,
						AddColorPicker = function(self, cOpt) table.insert(subItems, { Type = "ColorPicker", Opt = cOpt }) return self end,
						AddDivider = function(self) table.insert(subItems, { Type = "Divider" }) return self end,
						CreateGroup = function(self) table.insert(subItems, { Type = "Divider" }) return self end,
						AddGroup = function(self) table.insert(subItems, { Type = "Divider" }) return self end,
						Row = row
					}
					ConfigManager.Register(card, textValue, controller)
					return controller
				end

				function CardObj:AddMultiColorToggle(opt)
					local textValue = opt.Name or "MultiColorToggle"
					local defaultState = opt.Default == true
					local defaultColors = opt.DefaultColors or { Color3.fromRGB(80, 255, 115), Color3.fromRGB(240, 230, 45), Color3.fromRGB(255, 55, 55) }
					local cornerType = opt.CornerType
					local callback = opt.Callback
					local state = defaultState
					local currentColors = { unpack(defaultColors) }

					local row = Instance.new("TextButton")
					row.Name = textValue .. "Row"
					row.Parent = card
					row.Size = UDim2.new(1, 0, 0, 41)
					row.Text = ""
					row.AutoButtonColor = false
					row.ZIndex = 6

					applyRowHoverAndCorners(row, cornerType)

					local label = Instance.new("TextLabel")
					label.Name = "RowLabel"
					label.Parent = row
					label.BackgroundTransparency = 1
					label.Size = UDim2.new(1, -120, 1, 0)
					label.Position = UDim2.new(0, 14, 0, 0)
					label.FontFace = FONT_MUSEO_500
					label.Text = textValue
					label.TextColor3 = state and THEME.TextPrimary or THEME.TextSecondary
					label.TextSize = 15.5
					label.TextXAlignment = Enum.TextXAlignment.Left
					label.TextYAlignment = Enum.TextYAlignment.Center
					label.ZIndex = 6

					table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = tabName })
					table.insert(cardRows, row)
					refreshCardRowCorners()
					task.defer(rebalanceAllCards)

					local controlsHolder = Instance.new("Frame")
					controlsHolder.Name = "ControlsHolder"
					controlsHolder.Parent = row
					controlsHolder.AnchorPoint = Vector2.new(1, 0.5)
					controlsHolder.BackgroundTransparency = 1
					controlsHolder.Size = UDim2.new(0, 0, 0, 18)
					controlsHolder.AutomaticSize = Enum.AutomaticSize.X
					controlsHolder.Position = UDim2.new(1, -14, 0.5, -0.5)
					controlsHolder.ZIndex = 6

					local mcList = Instance.new("UIListLayout")
					mcList.Parent = controlsHolder
					mcList.FillDirection = Enum.FillDirection.Horizontal
					mcList.HorizontalAlignment = Enum.HorizontalAlignment.Right
					mcList.VerticalAlignment = Enum.VerticalAlignment.Center
					mcList.SortOrder = Enum.SortOrder.LayoutOrder
					mcList.Padding = UDim.new(0, 6)

					local colorBoxes = {}
					for i = 1, math.min(#currentColors, 3) do
						local colorBox = Instance.new("TextButton")
						colorBox.Name = "ColorBox" .. i
						colorBox.Parent = controlsHolder
						colorBox.LayoutOrder = i
						colorBox.AnchorPoint = Vector2.new(0, 0.5)
						colorBox.Size = UDim2.new(0, 16, 0, 16)
						colorBox.BackgroundColor3 = currentColors[i]
						colorBox.BorderSizePixel = 0
						colorBox.AutoButtonColor = false
						colorBox.Text = ""
						colorBox.ZIndex = 7

						local colorCorner = Instance.new("UICorner")
						colorCorner.CornerRadius = UDim.new(0, 4)
						colorCorner.Parent = colorBox

						colorBox.MouseButton1Click:Connect(function()
							openColorPicker(colorBox, currentColors[i], function(newCol)
								currentColors[i] = newCol
								colorBox.BackgroundColor3 = newCol
								if callback then callback(state, currentColors) end
							end)
						end)
						colorBoxes[i] = colorBox
					end

					local toggleBtn = Instance.new("TextButton")
					toggleBtn.Name = "Toggle"
					toggleBtn.Parent = controlsHolder
					toggleBtn.LayoutOrder = 10
					toggleBtn.AnchorPoint = Vector2.new(0, 0.5)
					toggleBtn.Size = UDim2.new(0, 30, 0, 18)
					toggleBtn.BackgroundColor3 = state and THEME.ToggleActive or THEME.ToggleOff
					toggleBtn.BorderSizePixel = 0
					toggleBtn.Text = ""
					toggleBtn.AutoButtonColor = false
					toggleBtn.ZIndex = 7

					local toggleCorner = Instance.new("UICorner")
					toggleCorner.CornerRadius = UDim.new(1, 0)
					toggleCorner.Parent = toggleBtn

					local knob = Instance.new("Frame")
					knob.Name = "Knob"
					knob.Parent = toggleBtn
					knob.AnchorPoint = Vector2.new(0.5, 0.5)
					knob.Size = UDim2.new(0, 14, 0, 14)
					knob.Position = state and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 9, 0.5, 0)
					knob.BackgroundColor3 = state and THEME.KnobOn or THEME.KnobOff
					knob.BorderSizePixel = 0
					knob.ZIndex = 8

					local knobCorner = Instance.new("UICorner")
					knobCorner.CornerRadius = UDim.new(1, 0)
					knobCorner.Parent = knob

					local function updateToggle(anim)
						local targetPos = state and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 9, 0.5, 0)
						local targetColor = state and THEME.ToggleActive or THEME.ToggleOff
						local targetKnobColor = state and THEME.KnobOn or THEME.KnobOff
						local targetTextColor = state and THEME.TextPrimary or THEME.TextSecondary

						if anim then
							createTween(toggleBtn, 0.15, { BackgroundColor3 = targetColor }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
							createTween(knob, 0.15, { Position = targetPos, BackgroundColor3 = targetKnobColor }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
							createTween(label, 0.15, { TextColor3 = targetTextColor }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
						else
							toggleBtn.BackgroundColor3 = targetColor
							knob.Position = targetPos
							knob.BackgroundColor3 = targetKnobColor
							label.TextColor3 = targetTextColor
						end
					end

					registerAccentRefresher(function()
						if state then toggleBtn.BackgroundColor3 = THEME.ToggleActive end
					end)

					local function onToggleClick()
						state = not state
						updateToggle(true)
						if callback then callback(state, currentColors) end
					end

					toggleBtn.MouseButton1Click:Connect(onToggleClick)
					row.MouseButton1Click:Connect(onToggleClick)

					local controller = {
						Type = "MultiColorToggle",
						Name = textValue,
						Default = { Enabled = defaultState, Colors = currentColors },
						Get = function()
							local colorsSerialized = {}
							for _, c in ipairs(currentColors) do
								table.insert(colorsSerialized, string.format("%d,%d,%d", math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255)))
							end
							return { Enabled = state, Colors = colorsSerialized }
						end,
						Set = function(val, fireCb)
							if typeof(val) == "table" then
								if val.Enabled ~= nil then state = (val.Enabled == true) end
								if val.Colors and typeof(val.Colors) == "table" then
									for i, col in ipairs(val.Colors) do
										if colorBoxes[i] then
											local parsedCol = nil
											if typeof(col) == "string" then
												local r, g, b = col:match("(%d+),(%d+),(%d+)")
												if r and g and b then parsedCol = Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b)) end
											elseif typeof(col) == "Color3" then
												parsedCol = col
											elseif typeof(col) == "table" and col.R and col.G and col.B then
												parsedCol = Color3.fromRGB(col.R, col.G, col.B)
											end
											if parsedCol then
												currentColors[i] = parsedCol
												colorBoxes[i].BackgroundColor3 = parsedCol
											end
										end
									end
								end
							end
							updateToggle(true)
							if fireCb ~= false and callback then callback(state, currentColors) end
						end,
						Row = row
					}
					if opt.SubMenu and typeof(opt.SubMenu) == "function" then
						preloadSubMenu(opt.SubTitle or textValue, opt.SubMenu)
					end
					ConfigManager.Register(card, textValue, controller)
					return controller
				end

				function CardObj:AddColorDropdown(opt)
					local textValue = opt.Name or "ColorDropdown"
					local options = opt.Options or opt.List or {"Option 1", "Option 2"}
					local defaultOption = opt.Default or options[1]
					local defaultColor = opt.DefaultColor or Color3.fromRGB(255, 255, 255)
					local cornerType = opt.CornerType
					local callback = opt.Callback
					local currentOption = defaultOption
					local currentColor = defaultColor

					local row = Instance.new("Frame")
					row.Name = textValue .. "Row"
					row.Parent = card
					row.Size = UDim2.new(1, 0, 0, 41)
					row.ZIndex = 6

					local onEnter, onLeave = applyRowHoverAndCorners(row, cornerType)

					local label = Instance.new("TextLabel")
					label.Name = "RowLabel"
					label.Parent = row
					label.BackgroundTransparency = 1
					label.Size = UDim2.new(1, -135, 1, 0)
					label.Position = UDim2.new(0, 14, 0, 0)
					label.FontFace = FONT_MUSEO_500
					label.Text = textValue
					label.TextColor3 = THEME.TextPrimary
					label.TextSize = 15.5
					label.TextXAlignment = Enum.TextXAlignment.Left
					label.TextYAlignment = Enum.TextYAlignment.Center
					label.ZIndex = 6

					table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = tabName })
					table.insert(cardRows, row)
					refreshCardRowCorners()
					task.defer(rebalanceAllCards)

					local colorBox = Instance.new("TextButton")
					colorBox.Name = "ColorBox"
					colorBox.Parent = row
					colorBox.AnchorPoint = Vector2.new(1, 0.5)
					colorBox.Size = UDim2.new(0, 16, 0, 16)
					colorBox.Position = UDim2.new(1, -99, 0.5, 0)
					colorBox.BackgroundColor3 = currentColor
					colorBox.BorderSizePixel = 0
					colorBox.AutoButtonColor = false
					colorBox.Text = ""
					colorBox.ZIndex = 7

					local colorCorner = Instance.new("UICorner")
					colorCorner.CornerRadius = UDim.new(0, 4)
					colorCorner.Parent = colorBox

					colorBox.MouseButton1Click:Connect(function()
						openColorPicker(colorBox, currentColor, function(newCol)
							currentColor = newCol
							colorBox.BackgroundColor3 = newCol
							if callback then callback(currentOption, currentColor) end
						end)
					end)

					local dropBox = Instance.new("TextButton")
					dropBox.Name = "DropBox"
					dropBox.Parent = row
					dropBox.AnchorPoint = Vector2.new(1, 0.5)
					dropBox.Size = UDim2.new(0, 76, 0, 24)
					dropBox.Position = UDim2.new(1, -14, 0.5, 0)
					dropBox.BackgroundColor3 = THEME.DropdownBg
					dropBox.BackgroundTransparency = THEME.DropdownTransparency
					dropBox.BorderSizePixel = 0
					dropBox.ClipsDescendants = true
					dropBox.Text = ""
					dropBox.AutoButtonColor = false
					dropBox.ZIndex = 6

					local dropCorner = Instance.new("UICorner")
					dropCorner.CornerRadius = UDim.new(0, 6)
					dropCorner.Parent = dropBox

					local dropStroke = Instance.new("UIStroke")
					dropStroke.Parent = dropBox
					dropStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					dropStroke.Color = THEME.CardStroke
					dropStroke.Transparency = THEME.ValueStrokeTransparency
					dropStroke.Thickness = 1

					local dropText = Instance.new("TextLabel")
					dropText.Name = "SelectedText"
					dropText.Parent = dropBox
					dropText.BackgroundTransparency = 1
					dropText.Size = UDim2.new(1, -18, 1, 0)
					dropText.Position = UDim2.new(0, 7, 0, 0)
					dropText.FontFace = FONT_MUSEO_500
					dropText.Text = currentOption
					dropText.TextColor3 = THEME.TextPrimary
					dropText.TextSize = 13
					dropText.TextTruncate = Enum.TextTruncate.AtEnd
					dropText.TextXAlignment = Enum.TextXAlignment.Left
					dropText.TextYAlignment = Enum.TextYAlignment.Center
					dropText.ZIndex = 7

					local chevron = Instance.new("ImageLabel")
					chevron.Name = "Chevron"
					chevron.Parent = dropBox
					chevron.BackgroundTransparency = 1
					chevron.AnchorPoint = Vector2.new(1, 0.5)
					chevron.Size = UDim2.new(0, 12, 0, 12)
					chevron.Position = UDim2.new(1, -4, 0.5, 0)
					chevron.Image = "rbxassetid://" .. tostring(TOP_DROPDOWN_ARROW_IMAGE_ID)
					chevron.ImageColor3 = THEME.TextMuted
					chevron.ZIndex = 7

					dropBox.MouseButton1Click:Connect(function()
						openDropdown(dropBox, dropText, options, false, function(selected)
							currentOption = selected
							dropText.Text = selected
							if callback then callback(currentOption, currentColor) end
						end, textValue)
					end)

					local controller = {
						Type = "ColorDropdown",
						Name = textValue,
						Default = { Option = defaultOption, Color = currentColor },
						Get = function()
							return {
								Option = currentOption,
								Color = string.format("%d,%d,%d", math.floor(currentColor.R * 255), math.floor(currentColor.G * 255), math.floor(currentColor.B * 255))
							}
						end,
						Set = function(val, fireCb)
							if typeof(val) == "table" then
								if val.Option then
									currentOption = val.Option
									dropText.Text = currentOption
								end
								if typeof(val.Color) == "string" then
									local r, g, b = val.Color:match("(%d+),(%d+),(%d+)")
									if r and g and b then
										currentColor = Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
										colorBox.BackgroundColor3 = currentColor
									end
								elseif typeof(val.Color) == "Color3" then
									currentColor = val.Color
									colorBox.BackgroundColor3 = currentColor
								elseif typeof(val.Color) == "table" and val.Color.R and val.Color.G and val.Color.B then
									currentColor = Color3.fromRGB(val.Color.R, val.Color.G, val.Color.B)
									colorBox.BackgroundColor3 = currentColor
								end
							end
							if fireCb ~= false and callback then callback(currentOption, currentColor) end
						end,
						Row = row
					}
					ConfigManager.Register(card, textValue, controller)
					return controller
				end

				function CardObj:AddColorPicker(opt)
					return self:AddColorToggle(opt)
				end

				function CardObj:AddKeybind(opt)
					local textValue = (typeof(opt) == "table" and opt.Name) or "Keybind"
					local defaultKey = (typeof(opt) == "table" and opt.Default) or Enum.KeyCode.Unknown
					local defaultMode = (typeof(opt) == "table" and opt.Mode) or "Toggle"
					local callback = typeof(opt) == "table" and opt.Callback
					local currentKey = defaultKey
					local currentMode = defaultMode
					local isKeyActive = false

					local controller = {
						Type = "Keybind",
						Name = textValue,
						Default = { Key = defaultKey, Mode = defaultMode },
						Get = function() return { Key = currentKey, Mode = currentMode } end,
						GetActive = function(self) return isKeyActive end,
						SetActive = function(self, state)
							isKeyActive = (state == true)
							if callback then callback(currentKey, currentMode, isKeyActive) end
						end,
						Set = function(val, fireCb)
							if typeof(val) == "table" then
								if val.Key then currentKey = val.Key end
								if val.Mode then currentMode = val.Mode end
							elseif typeof(val) == "EnumItem" then
								currentKey = val
							end
							if fireCb ~= false and callback then callback(currentKey, currentMode, isKeyActive) end
						end,
						SetValue = function(self, val, fireCb) self.Set(val, fireCb) end,
						Visible = function(self, v) end,
					}
					return controller
				end

				function CardObj:AddNavButton(opt)
					local textValue = opt.Name or "Option"
					local valueText = opt.Value or ""
					local cornerType = opt.CornerType
					local callback = opt.Callback

					local row = Instance.new("TextButton")
					row.Name = textValue .. "NavRow"
					row.Parent = card
					row.Size = UDim2.new(1, 0, 0, 41)
					row.BackgroundColor3 = THEME.ButtonBg
					row.BackgroundTransparency = 1
					row.BorderSizePixel = 0
					row.Text = ""
					row.AutoButtonColor = false
					row.ZIndex = 6

					local onEnter, onLeave = applyRowHoverAndCorners(row, cornerType)

					local label = Instance.new("TextLabel")
					label.Name = "RowLabel"
					label.Parent = row
					label.BackgroundTransparency = 1
					label.Size = UDim2.new(1, -70, 1, 0)
					label.Position = UDim2.new(0, 14, 0, 0)
					label.FontFace = FONT_MUSEO_500
					label.Text = textValue
					label.TextColor3 = THEME.TextSecondary
					label.TextSize = 15.0
					label.TextXAlignment = Enum.TextXAlignment.Left
					label.TextYAlignment = Enum.TextYAlignment.Center
					label.ZIndex = 6

					table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = tabName })
					table.insert(cardRows, row)
					refreshCardRowCorners()
					task.defer(rebalanceAllCards)

					local valLabel = nil
					if valueText and valueText ~= "" then
						valLabel = Instance.new("TextLabel")
						valLabel.Name = "ValueLabel"
						valLabel.Parent = row
						valLabel.BackgroundTransparency = 1
						valLabel.AnchorPoint = Vector2.new(1, 0.5)
						valLabel.Size = UDim2.new(0, 50, 1, 0)
						valLabel.Position = UDim2.new(1, -30, 0.5, -0.5)
						valLabel.FontFace = FONT_MUSEO_500
						valLabel.Text = valueText
						valLabel.TextColor3 = THEME.TextMuted
						valLabel.TextSize = 13
						valLabel.TextXAlignment = Enum.TextXAlignment.Right
						valLabel.TextYAlignment = Enum.TextYAlignment.Center
						valLabel.ZIndex = 6
					end

					local arrow = Instance.new("ImageLabel")
					arrow.Name = "Chevron"
					arrow.Parent = row
					arrow.BackgroundTransparency = 1
					arrow.AnchorPoint = Vector2.new(1, 0.5)
					arrow.Size = UDim2.new(0, 16, 0, 16)
					arrow.Position = UDim2.new(1, -14, 0.5, -0.5)
					arrow.Image = "rbxassetid://" .. tostring(TOP_DROPDOWN_ARROW_IMAGE_ID)
					arrow.Rotation = (opt.Direction == "down" and 0 or (opt.Direction == "up" and 180 or -90))
					arrow.ScaleType = Enum.ScaleType.Fit
					arrow.ImageColor3 = THEME.TextSecondary
					arrow.ZIndex = 6

					row.MouseEnter:Connect(function()
						createTween(label, 0.12, { TextColor3 = THEME.TextPrimary })
						createTween(arrow, 0.12, { ImageColor3 = THEME.TextPrimary })
						if valLabel then createTween(valLabel, 0.12, { TextColor3 = THEME.TextPrimary }) end
					end)
					row.MouseLeave:Connect(function()
						createTween(label, 0.12, { TextColor3 = THEME.TextSecondary })
						createTween(arrow, 0.12, { ImageColor3 = THEME.TextSecondary })
						if valLabel then createTween(valLabel, 0.12, { TextColor3 = THEME.TextMuted }) end
					end)

					row.MouseButton1Click:Connect(function()
						if callback then callback() end
					end)

					return {
						Row = row,
						Label = label,
						SetValue = function(self, newVal)
							if valLabel then valLabel.Text = tostring(newVal) end
						end
					}
				end

				function CardObj:AddSubMenu(opt)
					local textValue = opt.Name or "SubMenu"
					local modalTitle = opt.Title or textValue
					local cornerType = opt.CornerType
					local setupItems = {}
					local navRow = nil

					navRow = self:AddNavButton({
						Name = textValue,
						CornerType = cornerType,
						Callback = function()
							local targetRow = navRow and navRow.Row
							if targetRow then
								openSubMenuModal(targetRow, modalTitle, function(sub)
									for _, item in ipairs(setupItems) do
										if item.Type == "Toggle" then
											sub:AddToggle(item.Opt)
										elseif item.Type == "Slider" then
											sub:AddSlider(item.Opt)
										elseif item.Type == "Divider" then
											sub:AddDivider()
										end
									end
								end)
							end
						end
					})

					local subObj = {
						Row = navRow and navRow.Row,
						CreateGroup = function(self)
							table.insert(setupItems, { Type = "Divider" })
							return self
						end,
						AddGroup = function(self)
							table.insert(setupItems, { Type = "Divider" })
							return self
						end,
						AddToggle = function(self, tOpt)
							table.insert(setupItems, { Type = "Toggle", Opt = tOpt })
							if tOpt and tOpt.Name then
								local k = tostring(modalTitle) .. "::" .. tostring(tOpt.Name)
								if subMenuStateCache[k] == nil then
									subMenuStateCache[k] = (tOpt.Default == true)
								end
								subMenuControlRegistry[k] = tOpt
								if subMenuStateCache[k .. "::__Hotkeys"] == nil then
									subMenuStateCache[k .. "::__Hotkeys"] = tOpt.Hotkeys or {}
								end
							end
							return self
						end,
						AddSlider = function(self, sOpt)
							table.insert(setupItems, { Type = "Slider", Opt = sOpt })
							if sOpt and sOpt.Name then
								local k = tostring(modalTitle) .. "::" .. tostring(sOpt.Name)
								if subMenuStateCache[k] == nil then
									subMenuStateCache[k] = sOpt.Default or sOpt.Min or 0
								end
								subMenuControlRegistry[k] = sOpt
							end
							return self
						end,
						AddDivider = function(self)
							table.insert(setupItems, { Type = "Divider" })
							return self
						end
					}
					return subObj
				end

				function CardObj:AddPresetRow(opt)
					opt = opt or {}
					local textValue = opt.Name or "Preset"
					local isSelected = opt.Selected == true
					local onSelect = opt.OnSelect or opt.Callback
					local onAction = opt.OnAction
					local onDelete = opt.OnDelete
					local canDelete = (opt.CanDelete == true) or (opt.CanDelete ~= false and onDelete ~= nil)

					local row = Instance.new("Frame")
					row.Name = textValue .. "PresetRow"
					row.Parent = card
					row.Size = opt.Animated and UDim2.new(1, 0, 0, 0) or UDim2.new(1, 0, 0, 34)
					row.ClipsDescendants = true
					row.BackgroundColor3 = isSelected and Color3.fromRGB(24, 25, 34) or Color3.fromRGB(17, 18, 25)
					row.BackgroundTransparency = opt.Animated and 1 or (isSelected and 0.15 or 0.50)
					row.BorderSizePixel = 0
					row.ZIndex = 6

					local rCorner = Instance.new("UICorner")
					rCorner.CornerRadius = UDim.new(0, 8)
					rCorner.Parent = row

					local rStroke = Instance.new("UIStroke")
					rStroke.Parent = row
					rStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					rStroke.Color = isSelected and (THEME.Accent or Color3.fromRGB(75, 125, 254)) or (THEME.CardStroke or Color3.fromRGB(255, 255, 255))
					rStroke.Transparency = opt.Animated and 1 or (isSelected and 0 or (THEME.CardStrokeTransparency or 0.95))
					rStroke.Thickness = 1.0

					registerAccentRefresher(function(acc)
						if isSelected then
							rStroke.Color = acc or THEME.Accent or Color3.fromRGB(75, 125, 254)
						end
					end)

					local label = Instance.new("TextLabel")
					label.Name = "PresetLabel"
					label.Parent = row
					label.BackgroundTransparency = 1
					label.Position = UDim2.new(0, 14, 0, 0)
					label.Size = canDelete and UDim2.new(1, -72, 1, 0) or UDim2.new(1, -50, 1, 0)
					label.FontFace = FONT_MUSEO_600
					label.Text = textValue
					label.TextColor3 = isSelected and THEME.TextPrimary or THEME.TextSecondary
					label.TextTransparency = opt.Animated and 1 or 0
					label.TextSize = 13.5
					label.TextXAlignment = Enum.TextXAlignment.Left
					label.TextYAlignment = Enum.TextYAlignment.Center
					label.ZIndex = 7

					local selectBtn = Instance.new("TextButton")
					selectBtn.Name = "SelectClick"
					selectBtn.Parent = row
					selectBtn.BackgroundTransparency = 1
					selectBtn.Size = canDelete and UDim2.new(1, -60, 1, 0) or UDim2.new(1, -34, 1, 0)
					selectBtn.Position = UDim2.new(0, 0, 0, 0)
					selectBtn.Text = ""
					selectBtn.ZIndex = 8

					local actionContainer = Instance.new("Frame")
					actionContainer.Name = "ActionContainer"
					actionContainer.Parent = row
					actionContainer.BackgroundTransparency = 1
					actionContainer.AnchorPoint = Vector2.new(1, 0.5)
					actionContainer.Position = UDim2.new(1, -8, 0.5, 0)
					actionContainer.Size = canDelete and UDim2.new(0, 48, 0, 22) or UDim2.new(0, 22, 0, 22)
					actionContainer.ZIndex = 8

					local deleteBtn = nil
					local delIcon = nil
					if canDelete then
						deleteBtn = Instance.new("TextButton")
						deleteBtn.Name = "DeleteBtn"
						deleteBtn.Parent = actionContainer
						deleteBtn.AnchorPoint = Vector2.new(0, 0.5)
						deleteBtn.Position = UDim2.new(0, 0, 0.5, 0)
						deleteBtn.Size = UDim2.new(0, 22, 0, 22)
						deleteBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						deleteBtn.BackgroundTransparency = 1
						deleteBtn.AutoButtonColor = false
						deleteBtn.Text = ""
						deleteBtn.ZIndex = 9

						local delCorner = Instance.new("UICorner")
						delCorner.CornerRadius = UDim.new(0, 4)
						delCorner.Parent = deleteBtn

						delIcon = Instance.new("ImageLabel")
						delIcon.Name = "DeleteIcon"
						delIcon.Parent = deleteBtn
						delIcon.AnchorPoint = Vector2.new(0.5, 0.5)
						delIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
						delIcon.Size = UDim2.new(0, 14, 0, 14)
						delIcon.BackgroundTransparency = 1
						delIcon.Image = getCustomIcon("Delete")
						delIcon.ImageColor3 = Color3.fromRGB(150, 155, 175)
						delIcon.ImageTransparency = opt.Animated and 1 or 0
						delIcon.ScaleType = Enum.ScaleType.Fit
						delIcon.ZIndex = 10

						deleteBtn.MouseEnter:Connect(function()
							createTween(delIcon, 0.12, { ImageColor3 = Color3.fromRGB(255, 85, 85) })
							createTween(deleteBtn, 0.12, { BackgroundTransparency = 0.85, BackgroundColor3 = Color3.fromRGB(255, 85, 85) })
						end)
						deleteBtn.MouseLeave:Connect(function()
							createTween(delIcon, 0.12, { ImageColor3 = Color3.fromRGB(150, 155, 175) })
							createTween(deleteBtn, 0.12, { BackgroundTransparency = 1, BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
						end)
					end

					local dotsBtn = Instance.new("TextButton")
					dotsBtn.Name = "DotsBtn"
					dotsBtn.Parent = actionContainer
					dotsBtn.AnchorPoint = Vector2.new(1, 0.5)
					dotsBtn.Position = UDim2.new(1, 0, 0.5, 0)
					dotsBtn.Size = UDim2.new(0, 22, 0, 22)
					dotsBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					dotsBtn.BackgroundTransparency = 1
					dotsBtn.FontFace = FONT_MUSEO_600
					dotsBtn.Text = "•••"
					dotsBtn.TextColor3 = THEME.TextSecondary
					dotsBtn.TextTransparency = opt.Animated and 1 or 0
					dotsBtn.TextSize = 12
					dotsBtn.AutoButtonColor = false
					dotsBtn.ZIndex = 9

					local dotsCorner = Instance.new("UICorner")
					dotsCorner.CornerRadius = UDim.new(0, 4)
					dotsCorner.Parent = dotsBtn

					local function updateVisuals(anim)
						local targetBg = isSelected and Color3.fromRGB(24, 25, 34) or Color3.fromRGB(17, 18, 25)
						local targetBgTrans = isSelected and 0.15 or 0.50
						local targetStrokeCol = isSelected and THEME.Accent or THEME.CardStroke
						local targetStrokeTrans = isSelected and 0 or THEME.CardStrokeTransparency
						local targetTextCol = isSelected and THEME.TextPrimary or THEME.TextSecondary

						if anim then
							createTween(row, 0.18, { BackgroundColor3 = targetBg, BackgroundTransparency = targetBgTrans }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							createTween(rStroke, 0.18, { Color = targetStrokeCol, Transparency = targetStrokeTrans }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							createTween(label, 0.18, { TextColor3 = targetTextCol }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						else
							row.BackgroundColor3 = targetBg
							row.BackgroundTransparency = targetBgTrans
							rStroke.Color = targetStrokeCol
							rStroke.Transparency = targetStrokeTrans
							label.TextColor3 = targetTextCol
						end
					end

					row.MouseEnter:Connect(function()
						if not isSelected then
							createTween(row, 0.14, { BackgroundTransparency = 0.30, BackgroundColor3 = Color3.fromRGB(22, 23, 32) })
							createTween(label, 0.14, { TextColor3 = THEME.TextPrimary })
							createTween(rStroke, 0.14, { Transparency = 0.88, Color = THEME.CardStroke })
						end
					end)
					row.MouseLeave:Connect(function()
						if not isSelected then
							updateVisuals(true)
						end
					end)

					dotsBtn.MouseEnter:Connect(function()
						createTween(dotsBtn, 0.12, { TextColor3 = THEME.TextPrimary, BackgroundTransparency = 0.70 })
					end)
					dotsBtn.MouseLeave:Connect(function()
						createTween(dotsBtn, 0.12, { TextColor3 = THEME.TextSecondary, BackgroundTransparency = 1 })
					end)

					local controller = {}

					selectBtn.MouseButton1Click:Connect(function()
						if onSelect then onSelect(controller) end
					end)

					dotsBtn.MouseButton1Click:Connect(function()
						if onAction then
							onAction(controller, dotsBtn)
						elseif onSelect then
							onSelect(controller)
						end
					end)

					if deleteBtn then
						deleteBtn.MouseButton1Click:Connect(function()
							if onDelete then
								onDelete(controller, textValue)
							end
						end)
					end

					if opt.Animated then
						local targetBgTrans = isSelected and 0.15 or 0.50
						local targetStrokeTrans = isSelected and 0 or (THEME.CardStrokeTransparency or 0.95)
						createTween(row, 0.32, { Size = UDim2.new(1, 0, 0, 34) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						createTween(row, 0.24, { BackgroundTransparency = targetBgTrans }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						createTween(rStroke, 0.24, { Transparency = targetStrokeTrans }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						createTween(label, 0.24, { TextTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						createTween(dotsBtn, 0.24, { TextTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						if delIcon then
							createTween(delIcon, 0.24, { ImageTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						end
					end

					function controller:SetSelected(sel)
						isSelected = (sel == true)
						updateVisuals(true)
					end

					function controller:GetSelected()
						return isSelected
					end

					function controller:SetAction(newType, newText)
					end

					function controller:SetName(newName)
						textValue = newName
						label.Text = newName
					end

					function controller:GetName()
						return textValue
					end

					function controller:Remove(onDone)
						row.ClipsDescendants = true
						createTween(label, 0.14, { TextTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						createTween(rStroke, 0.14, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						createTween(dotsBtn, 0.14, { TextTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						if delIcon then
							createTween(delIcon, 0.14, { ImageTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						end
						createTween(row, 0.18, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						local tw = createTween(row, 0.28, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
						tw.Completed:Connect(function()
							row:Destroy()
							if onDone then onDone() end
						end)
					end

					controller.Row = row
					controller.Label = label
					controller.DotsBtn = dotsBtn
					controller.DeleteBtn = deleteBtn

					return controller
				end

				function CardObj:AddButton(opt)
					local textValue = opt.Name or "Button"
					local buttonText = opt.Text or "Execute"
					local cornerType = opt.CornerType
					local callback = opt.Callback

					local row = Instance.new("Frame")
					row.Name = textValue .. "Row"
					row.Parent = card
					row.Size = UDim2.new(1, 0, 0, 41)
					row.ZIndex = 6

					applyRowHoverAndCorners(row, cornerType)

					local label = Instance.new("TextLabel")
					label.Name = "RowLabel"
					label.Parent = row
					label.BackgroundTransparency = 1
					label.Size = UDim2.new(1, -125, 1, 0)
					label.Position = UDim2.new(0, 14, 0, 0)
					label.FontFace = FONT_MUSEO_500
					label.Text = textValue
					label.TextColor3 = THEME.TextPrimary
					label.TextSize = 15.5
					label.TextXAlignment = Enum.TextXAlignment.Left
					label.ZIndex = 6

					table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = tabName })
					table.insert(cardRows, row)
					refreshCardRowCorners()
					task.defer(rebalanceAllCards)

					local btn = Instance.new("TextButton")
					btn.Name = "ActionBtn"
					btn.Parent = row
					btn.AnchorPoint = Vector2.new(1, 0.5)
					btn.Size = UDim2.new(0, 105, 0, 24)
					btn.Position = UDim2.new(1, -14, 0.5, -0.5)
					btn.BackgroundColor3 = THEME.ValueBg
					btn.BackgroundTransparency = THEME.DropdownTransparency
					btn.BorderSizePixel = 0
					btn.FontFace = FONT_MUSEO_600
					btn.Text = buttonText
					btn.TextColor3 = THEME.TextPrimary
					btn.TextSize = 12.5
					btn.AutoButtonColor = false
					btn.ZIndex = 7

					local btnCorner = Instance.new("UICorner")
					btnCorner.CornerRadius = UDim.new(0, 6)
					btnCorner.Parent = btn

					local btnStroke = Instance.new("UIStroke")
					btnStroke.Parent = btn
					btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					btnStroke.Color = THEME.CardStroke
					btnStroke.Transparency = THEME.ValueStrokeTransparency
					btnStroke.Thickness = 1

					btn.MouseEnter:Connect(function()
						createTween(btn, 0.15, { BackgroundColor3 = THEME.RowHover, BackgroundTransparency = 0.2 })
					end)
					btn.MouseLeave:Connect(function()
						createTween(btn, 0.15, { BackgroundColor3 = THEME.ValueBg, BackgroundTransparency = THEME.DropdownTransparency })
					end)
					btn.MouseButton1Click:Connect(function()
						createTween(btn, 0.06, { Size = UDim2.new(0, 98, 0, 22) })
						task.delay(0.08, function() createTween(btn, 0.08, { Size = UDim2.new(0, 105, 0, 24) }) end)
						if callback then callback() end
					end)

					return { Row = row, Button = btn }
				end

				function CardObj:AddInput(opt)
					local textValue = opt.Name or "Input"
					local placeholder = opt.Placeholder or "Enter text..."
					local defaultValue = opt.Default or ""
					local cornerType = opt.CornerType
					local callback = opt.Callback

					local row = Instance.new("Frame")
					row.Name = textValue .. "Row"
					row.Parent = card
					row.Size = UDim2.new(1, 0, 0, 41)
					row.ZIndex = 6

					applyRowHoverAndCorners(row, cornerType)

					local label = Instance.new("TextLabel")
					label.Name = "RowLabel"
					label.Parent = row
					label.BackgroundTransparency = 1
					label.Size = UDim2.new(1, -145, 1, 0)
					label.Position = UDim2.new(0, 14, 0, 0)
					label.FontFace = FONT_MUSEO_500
					label.Text = textValue
					label.TextColor3 = THEME.TextPrimary
					label.TextSize = 15.5
					label.TextXAlignment = Enum.TextXAlignment.Left
					label.ZIndex = 6

					table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = tabName })
					table.insert(cardRows, row)
					refreshCardRowCorners()
					task.defer(rebalanceAllCards)

					local inputBox = Instance.new("Frame")
					inputBox.Name = "InputBox"
					inputBox.Parent = row
					inputBox.AnchorPoint = Vector2.new(1, 0.5)
					inputBox.Size = UDim2.new(0, 124, 0, 24)
					inputBox.Position = UDim2.new(1, -14, 0.5, -0.5)
					inputBox.BackgroundColor3 = THEME.DropdownBg
					inputBox.BackgroundTransparency = THEME.DropdownTransparency
					inputBox.BorderSizePixel = 0
					inputBox.ZIndex = 6

					local inputCorner = Instance.new("UICorner")
					inputCorner.CornerRadius = UDim.new(0, 6)
					inputCorner.Parent = inputBox

					local inputStroke = Instance.new("UIStroke")
					inputStroke.Parent = inputBox
					inputStroke.Color = THEME.CardStroke
					inputStroke.Transparency = THEME.ValueStrokeTransparency
					inputStroke.Thickness = 1

					local textBox = Instance.new("TextBox")
					textBox.Name = "TextBox"
					textBox.Parent = inputBox
					textBox.BackgroundTransparency = 1
					textBox.Size = UDim2.new(1, -12, 1, 0)
					textBox.Position = UDim2.new(0, 6, 0, 0)
					textBox.FontFace = FONT_MUSEO_500
					textBox.Text = defaultValue
					textBox.PlaceholderText = placeholder
					textBox.TextColor3 = THEME.TextPrimary
					textBox.PlaceholderColor3 = THEME.TextMuted
					textBox.TextSize = 12.5
					textBox.ClearTextOnFocus = false
					textBox.TextXAlignment = Enum.TextXAlignment.Left
					textBox.ZIndex = 7

					textBox.FocusLost:Connect(function()
						if callback then callback(textBox.Text) end
					end)

					local controller = {
						Type = "Input",
						Name = textValue,
						Default = defaultValue,
						Get = function() return textBox.Text end,
						Set = function(val, fireCb)
							textBox.Text = tostring(val or "")
							if fireCb ~= false and callback then callback(textBox.Text) end
						end,
						Row = row
					}
					ConfigManager.Register(card, textValue, controller)
					return controller
				end

				function CardObj:AddDivider()
					local holder = Instance.new("Frame")
					holder.Name = "DividerHolder"
					holder.Parent = card
					holder.BackgroundTransparency = 1
					holder.Size = UDim2.new(1, 0, 0, 1)
					holder.ZIndex = 5

					local line = Instance.new("Frame")
					line.Name = "Line"
					line.Parent = holder
					line.AnchorPoint = Vector2.new(0.5, 0.5)
					line.Position = UDim2.new(0.5, 0, 0.5, 0)
					line.Size = UDim2.new(1, -24, 0, 1)
					line.BackgroundColor3 = THEME.Line
					line.BackgroundTransparency = THEME.LineTransparency
					line.BorderSizePixel = 0
					line.ZIndex = 5
					return holder
				end

				function CardObj:AddPlayerPreview(opt)
					opt = opt or {}
					local previewContainer = Instance.new("Frame")
					previewContainer.Name = "PreviewContainer"
					previewContainer.Parent = card
					previewContainer.BackgroundTransparency = 1
					previewContainer.Size = UDim2.new(1, 0, 0, opt.Height or 400)
					previewContainer.ClipsDescendants = false
					previewContainer.ZIndex = 5
					card.ClipsDescendants = false

					local playerViewport = Instance.new("ViewportFrame")
					playerViewport.Name = "PlayerViewport"
					playerViewport.Parent = previewContainer
					playerViewport.BackgroundTransparency = 1
					playerViewport.Size = UDim2.new(1, 0, 1, 0)
					playerViewport.Position = UDim2.new(0, 0, 0, 0)
					playerViewport.AnchorPoint = Vector2.new(0, 0)
					playerViewport.ClipsDescendants = false
					playerViewport.LightColor = Color3.fromRGB(255, 255, 255)
					playerViewport.LightDirection = Vector3.new(0, 1, -1)
					playerViewport.Ambient = Color3.fromRGB(190, 190, 190)
					playerViewport.ZIndex = 6

					local playerCam = Instance.new("Camera")
					playerCam.FieldOfView = 36
					playerCam.Parent = playerViewport
					playerViewport.CurrentCamera = playerCam

					local playerWorldModel = Instance.new("WorldModel")
					playerWorldModel.Name = "WorldModel"
					playerWorldModel.Parent = playerViewport

					local currentYaw = 0
					local currentPitch = 0
					local camDist = opt.CamDistance or 18.5
					local isDraggingModel = false
					local isHoveringPreview = false
					local dragStartPos = Vector2.zero
					local dragStartYaw = 0
					local dragStartPitch = 0
					local lastDragTime = 0
					local activeIdleTrack = nil
					local customTargetSource = opt.Model or opt.Character or opt.Target

					local previewState = {
						Master = opt.Master ~= false,
						Box = opt.Box ~= false,
						BoxColor = opt.BoxColor or Color3.fromRGB(255, 255, 255),
						Health = opt.Health ~= false,
						HealthColors = opt.HealthColors or { Color3.fromRGB(80, 255, 115), Color3.fromRGB(240, 230, 45), Color3.fromRGB(255, 55, 55) },
						HealthPosition = opt.HealthPosition or "Left",
						Name = opt.Name ~= false,
						NameColor = opt.NameColor or Color3.fromRGB(255, 255, 255),
						NameText = opt.NameText or (game:GetService("Players").LocalPlayer and game:GetService("Players").LocalPlayer.DisplayName or "Neverlose"),
						NamePosition = opt.NamePosition or "Top",
						Chams = opt.Chams or "Solid",
						ChamsColor = opt.ChamsColor or Color3.fromRGB(255, 255, 255),
						Glow = opt.Glow or false,
						GlowColor = opt.GlowColor or Color3.fromRGB(200, 205, 215)
					}

					local espOverlay = Instance.new("Frame")
					espOverlay.Name = "EspOverlay"
					espOverlay.Parent = previewContainer
					espOverlay.BackgroundTransparency = 1
					espOverlay.Size = UDim2.new(1, 0, 1, 0)
					espOverlay.Position = UDim2.new(0, 0, 0, 0)
					espOverlay.ZIndex = 10

					local espBox = Instance.new("Frame")
					espBox.Name = "EspBox"
					espBox.Parent = espOverlay
					espBox.AnchorPoint = Vector2.new(0.5, 0.5)
					espBox.Position = UDim2.new(0.5, 0, 0.5, 20)
					espBox.Size = UDim2.new(0, 160, 0, 310)
					espBox.BackgroundTransparency = 1
					espBox.ZIndex = 11

					local espBoxStroke = Instance.new("UIStroke")
					espBoxStroke.Parent = espBox
					espBoxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					espBoxStroke.Color = previewState.BoxColor
					espBoxStroke.Thickness = 1

					local nameLabel = Instance.new("TextLabel")
					nameLabel.Name = "NameLabel"
					nameLabel.Parent = espOverlay
					nameLabel.BackgroundTransparency = 1
					nameLabel.AnchorPoint = Vector2.new(0.5, 1)
					nameLabel.Size = UDim2.new(0, 0, 0, 14)
					nameLabel.AutomaticSize = Enum.AutomaticSize.X
					nameLabel.Position = UDim2.new(0.5, 0, 0.5, -140)
					nameLabel.FontFace = FONT_MUSEO_600
					nameLabel.Text = previewState.NameText
					nameLabel.TextColor3 = previewState.NameColor
					nameLabel.TextSize = 11.5
					nameLabel.TextXAlignment = Enum.TextXAlignment.Center
					nameLabel.ZIndex = 12

					local hpBarContainer = Instance.new("Frame")
					hpBarContainer.Name = "HealthBarContainer"
					hpBarContainer.Parent = espOverlay
					hpBarContainer.AnchorPoint = Vector2.new(1, 0.5)
					hpBarContainer.Position = UDim2.new(0.5, -86, 0.5, 20)
					hpBarContainer.Size = UDim2.new(0, 3, 0, 310)
					hpBarContainer.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
					hpBarContainer.BorderSizePixel = 0
					hpBarContainer.ZIndex = 11

					local hpBarStroke = Instance.new("UIStroke")
					hpBarStroke.Parent = hpBarContainer
					hpBarStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					hpBarStroke.Color = Color3.fromRGB(0, 0, 0)
					hpBarStroke.Thickness = 1

					local hpFill = Instance.new("Frame")
					hpFill.Name = "HealthFill"
					hpFill.Parent = hpBarContainer
					hpFill.AnchorPoint = Vector2.new(0, 1)
					hpFill.Position = UDim2.new(0, 0, 1, 0)
					hpFill.Size = UDim2.new(1, 0, 0.65, 0)
					hpFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					hpFill.BorderSizePixel = 0
					hpFill.ZIndex = 12

					local hpGrad = Instance.new("UIGradient")
					hpGrad.Rotation = 90
					hpGrad.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0.0, previewState.HealthColors[1] or Color3.fromRGB(80, 255, 115)),
						ColorSequenceKeypoint.new(0.5, previewState.HealthColors[2] or Color3.fromRGB(240, 230, 45)),
						ColorSequenceKeypoint.new(1.0, previewState.HealthColors[3] or Color3.fromRGB(255, 55, 55))
					})
					hpGrad.Parent = hpFill

					local hpNum = Instance.new("TextLabel")
					hpNum.Name = "HealthNumberLabel"
					hpNum.Parent = espOverlay
					hpNum.BackgroundTransparency = 1
					hpNum.FontFace = FONT_MUSEO_700
					hpNum.Text = "65"
					hpNum.TextColor3 = previewState.HealthColors[2] or Color3.fromRGB(240, 230, 45)
					hpNum.TextSize = 9
					hpNum.TextXAlignment = Enum.TextXAlignment.Right
					hpNum.ZIndex = 12

					local function updateEspLayoutPositions()
						local boxW = opt.BoxWidth or 160
						local boxH = opt.BoxHeight or 310
						espBox.Size = UDim2.new(0, boxW, 0, boxH)
						local hw = boxW / 2
						local hh = boxH / 2
						local cy = 20

						if previewState.NamePosition == "Top" then
							nameLabel.AnchorPoint = Vector2.new(0.5, 1)
							nameLabel.Position = UDim2.new(0.5, 0, 0.5, cy - hh - 5)
						elseif previewState.NamePosition == "Bottom" then
							nameLabel.AnchorPoint = Vector2.new(0.5, 0)
							nameLabel.Position = UDim2.new(0.5, 0, 0.5, cy + hh + 5)
						elseif previewState.NamePosition == "Left" then
							nameLabel.AnchorPoint = Vector2.new(1, 0.5)
							nameLabel.Position = UDim2.new(0.5, -hw - 8, 0.5, cy)
						elseif previewState.NamePosition == "Right" then
							nameLabel.AnchorPoint = Vector2.new(0, 0.5)
							nameLabel.Position = UDim2.new(0.5, hw + 8, 0.5, cy)
						end

						if previewState.HealthPosition == "Left" then
							hpBarContainer.AnchorPoint = Vector2.new(1, 0.5)
							hpBarContainer.Position = UDim2.new(0.5, -hw - 6, 0.5, cy)
							hpBarContainer.Size = UDim2.new(0, 3, 0, boxH)
							hpNum.AnchorPoint = Vector2.new(1, 0.5)
							hpNum.Position = UDim2.new(0.5, -hw - 10, 0.5, cy - (boxH * 0.15))
							hpNum.TextXAlignment = Enum.TextXAlignment.Right
						else
							hpBarContainer.AnchorPoint = Vector2.new(0, 0.5)
							hpBarContainer.Position = UDim2.new(0.5, hw + 6, 0.5, cy)
							hpBarContainer.Size = UDim2.new(0, 3, 0, boxH)
							hpNum.AnchorPoint = Vector2.new(0, 0.5)
							hpNum.Position = UDim2.new(0.5, hw + 10, 0.5, cy - (boxH * 0.15))
							hpNum.TextXAlignment = Enum.TextXAlignment.Left
						end
					end

					local function updateCamOrbit()
						local targetPos = Vector3.new(0, 0.16, 0)
						local rotCFrame = CFrame.Angles(0, math.rad(currentYaw), 0) * CFrame.Angles(math.rad(currentPitch), 0, 0)
						local camOffset = rotCFrame:VectorToWorldSpace(Vector3.new(0, 0.35, camDist))
						playerCam.CFrame = CFrame.new(targetPos + camOffset, targetPos)
						updateEspLayoutPositions()
					end

					local dragHitbox = Instance.new("TextButton")
					dragHitbox.Name = "DragHitbox"
					dragHitbox.Parent = previewContainer
					dragHitbox.BackgroundTransparency = 1
					dragHitbox.Size = UDim2.new(1, 0, 1, 0)
					dragHitbox.Position = UDim2.new(0, 0, 0, 0)
					dragHitbox.Text = ""
					dragHitbox.AutoButtonColor = false
					dragHitbox.ZIndex = 7

					dragHitbox.MouseEnter:Connect(function() isHoveringPreview = true end)
					dragHitbox.MouseLeave:Connect(function() isHoveringPreview = false end)

					dragHitbox.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							isDraggingModel = true
							dragStartPos = Vector2.new(input.Position.X, input.Position.Y)
							dragStartYaw = currentYaw
							dragStartPitch = currentPitch
							lastDragTime = tick()
						end
					end)

					local inputEndedConn = UserInputService.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							if isDraggingModel then
								isDraggingModel = false
								lastDragTime = tick()
							end
						end
					end)

					local inputChangedConn = UserInputService.InputChanged:Connect(function(input)
						if opt.ZoomEnabled and input.UserInputType == Enum.UserInputType.MouseWheel and isHoveringPreview then
							camDist = math.clamp(camDist - (input.Position.Z * 0.8), 10.0, 35.0)
							updateCamOrbit()
						elseif isDraggingModel and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
							local deltaX = input.Position.X - dragStartPos.X
							local deltaY = input.Position.Y - dragStartPos.Y
							currentYaw = dragStartYaw - (deltaX * 0.75)
							currentPitch = math.clamp(dragStartPitch + (deltaY * 0.45), -30, 30)
							lastDragTime = tick()
							updateCamOrbit()
						end
					end)

					local renderConn = RunService.RenderStepped:Connect(function(dt)
						if not isDraggingModel and tick() - lastDragTime > 0.08 then
							if math.abs(currentYaw) > 0.05 or math.abs(currentPitch) > 0.05 then
								local lerpFactor = math.clamp(dt * 7.5, 0, 1)
								currentYaw = currentYaw + (0 - currentYaw) * lerpFactor
								currentPitch = currentPitch + (0 - currentPitch) * lerpFactor
								updateCamOrbit()
							elseif currentYaw ~= 0 or currentPitch ~= 0 then
								currentYaw = 0
								currentPitch = 0
								updateCamOrbit()
							end
						end
					end)

					local draggingEspUI = nil
					local dragIsHealth = false
					local espDragOffset = Vector2.zero

					local hpDragArea = Instance.new("TextButton")
					hpDragArea.Name = "HpDragArea"
					hpDragArea.Parent = hpBarContainer
					hpDragArea.BackgroundTransparency = 1
					hpDragArea.Size = UDim2.new(1, 20, 1, 0)
					hpDragArea.Position = UDim2.new(0.5, 0, 0.5, 0)
					hpDragArea.AnchorPoint = Vector2.new(0.5, 0.5)
					hpDragArea.Text = ""
					hpDragArea.ZIndex = 15

					hpDragArea.InputBegan:Connect(function(input)
						if not previewState.Master then return end
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							draggingEspUI = hpBarContainer
							dragIsHealth = true
							local centerAbsX = hpBarContainer.AbsolutePosition.X + (hpBarContainer.AbsoluteSize.X / 2)
							local centerAbsY = hpBarContainer.AbsolutePosition.Y + (hpBarContainer.AbsoluteSize.Y / 2)
							espDragOffset = Vector2.new(centerAbsX - input.Position.X, centerAbsY - input.Position.Y)
						end
					end)

					local nameDragArea = Instance.new("TextButton")
					nameDragArea.Name = "NameDragArea"
					nameDragArea.Parent = nameLabel
					nameDragArea.BackgroundTransparency = 1
					nameDragArea.Size = UDim2.new(1, 30, 1, 14)
					nameDragArea.Position = UDim2.new(0.5, 0, 0.5, 0)
					nameDragArea.AnchorPoint = Vector2.new(0.5, 0.5)
					nameDragArea.Text = ""
					nameDragArea.ZIndex = 15

					nameDragArea.InputBegan:Connect(function(input)
						if not previewState.Master then return end
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							draggingEspUI = nameLabel
							dragIsHealth = false
							local centerAbsX = nameLabel.AbsolutePosition.X + (nameLabel.AbsoluteSize.X / 2)
							local centerAbsY = nameLabel.AbsolutePosition.Y + (nameLabel.AbsoluteSize.Y / 2)
							espDragOffset = Vector2.new(centerAbsX - input.Position.X, centerAbsY - input.Position.Y)
						end
					end)

					local espDragChangeConn = UserInputService.InputChanged:Connect(function(input)
						if draggingEspUI and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
							local overlayPos = espOverlay.AbsolutePosition
							local mousePos = input.Position
							local localX = (mousePos.X + espDragOffset.X) - overlayPos.X
							local localY = (mousePos.Y + espDragOffset.Y) - overlayPos.Y
							draggingEspUI.AnchorPoint = Vector2.new(0.5, 0.5)
							draggingEspUI.Position = UDim2.new(0, localX, 0, localY)
							if dragIsHealth then hpNum.Visible = false end
						end
					end)

					local espDragEndConn = UserInputService.InputEnded:Connect(function(input)
						if draggingEspUI and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
							local overlayPos = espOverlay.AbsolutePosition
							local mousePos = input.Position
							local localX = (mousePos.X + espDragOffset.X) - overlayPos.X
							local localY = (mousePos.Y + espDragOffset.Y) - overlayPos.Y
							local cx = espOverlay.AbsoluteSize.X / 2
							local cy = espOverlay.AbsoluteSize.Y / 2
							local dx = localX - cx
							local dy = localY - cy
							if dragIsHealth then
								previewState.HealthPosition = (dx > 0) and "Right" or "Left"
							else
								if math.abs(dx) > math.abs(dy) then
									previewState.NamePosition = (dx > 0) and "Right" or "Left"
								else
									previewState.NamePosition = (dy > 0) and "Bottom" or "Top"
								end
							end
							draggingEspUI = nil
							updateEspLayoutPositions()
							hpNum.Visible = previewState.Master and previewState.Health
						end
					end)

					addCleanup(function()
						if inputEndedConn then inputEndedConn:Disconnect() end
						if inputChangedConn then inputChangedConn:Disconnect() end
						if renderConn then renderConn:Disconnect() end
						if espDragChangeConn then espDragChangeConn:Disconnect() end
						if espDragEndConn then espDragEndConn:Disconnect() end
						if activeIdleTrack then pcall(function() activeIdleTrack:Stop(0) activeIdleTrack:Destroy() end) activeIdleTrack = nil end
					end)

					local function applyPreviewChamsAndGlow()
						local clone = playerWorldModel:FindFirstChild("PreviewChar") or playerWorldModel:FindFirstChildWhichIsA("Model")
						if not clone then return end

						local hiddenFolder = playerWorldModel:FindFirstChild("PreviewHiddenObjects")
						if not hiddenFolder then
							hiddenFolder = Instance.new("Folder")
							hiddenFolder.Name = "PreviewHiddenObjects"
							hiddenFolder.Parent = playerWorldModel
						end

						local isSolid = previewState.Master and (previewState.Chams == "Solid")
						local isGlowChams = previewState.Master and (previewState.Chams == "Glow")
						local isChamActive = isSolid or isGlowChams

						for _, part in ipairs(clone:GetDescendants()) do
							if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
								if not part:GetAttribute("OrigColor") then
									part:SetAttribute("OrigColor", part.Color)
									part:SetAttribute("OrigMaterial", part.Material.Name)
									if part:IsA("MeshPart") then
										part:SetAttribute("OrigTex", part.TextureID)
									end
								end
								if isChamActive then
									part.Color = previewState.ChamsColor
									part.Material = isGlowChams and Enum.Material.ForceField or Enum.Material.SmoothPlastic
									if part:IsA("MeshPart") then part.TextureID = "" end
								else
									local origColor = part:GetAttribute("OrigColor")
									local origMat = part:GetAttribute("OrigMaterial")
									if origColor then part.Color = origColor end
									if origMat and Enum.Material[origMat] then part.Material = Enum.Material[origMat] end
									if part:IsA("MeshPart") then
										local origTex = part:GetAttribute("OrigTex")
										if origTex then part.TextureID = origTex end
									end
								end
							elseif part:IsA("SpecialMesh") then
								if not part:GetAttribute("OrigTex") then
									part:SetAttribute("OrigTex", part.TextureId)
								end
								if isChamActive then
									part.TextureId = ""
								else
									local origTex = part:GetAttribute("OrigTex")
									if origTex then part.TextureId = origTex end
								end
							elseif part:IsA("Decal") and part.Name ~= "face" then
								if not part:GetAttribute("OrigTex") then
									part:SetAttribute("OrigTex", part.Texture)
								end
								if isChamActive then
									part.Texture = ""
								else
									local origTex = part:GetAttribute("OrigTex")
									if origTex then part.Texture = origTex end
								end
							elseif part:IsA("SurfaceAppearance") then
								if not part:GetAttribute("OrigParentName") and part.Parent then
									part:SetAttribute("OrigParentName", part.Parent.Name)
								end
								if isChamActive then
									part.Parent = hiddenFolder
								end
							elseif part:IsA("Shirt") or part:IsA("Pants") or part:IsA("ShirtGraphic") or part:IsA("CharacterMesh") then
								if isChamActive then
									part.Parent = hiddenFolder
								end
							end
						end

						if not isChamActive then
							for _, item in ipairs(hiddenFolder:GetChildren()) do
								if item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") or item:IsA("CharacterMesh") then
									item.Parent = clone
								elseif item:IsA("SurfaceAppearance") then
									local targetName = item:GetAttribute("OrigParentName")
									local target = nil
									if targetName then
										for _, p in ipairs(clone:GetDescendants()) do
											if p:IsA("MeshPart") and p.Name == targetName then
												target = p
												break
											end
										end
									end
									if target then
										item.Parent = target
									else
										local firstMesh = clone:FindFirstChildWhichIsA("MeshPart", true)
										if firstMesh then item.Parent = firstMesh end
									end
								end
							end
						end

						local glowClone = playerWorldModel:FindFirstChild("GlowClone")
						if previewState.Master and previewState.Glow then
							if not glowClone then
								glowClone = clone:Clone()
								glowClone.Name = "GlowClone"
								local hf = glowClone:FindFirstChild("HiddenObjects")
								if hf then hf:Destroy() end
								for _, v in ipairs(glowClone:GetDescendants()) do
									if v:IsA("Decal") or v:IsA("Texture") or v:IsA("Shirt") or v:IsA("Pants") or v:IsA("ShirtGraphic") or v:IsA("CharacterMesh") then
										v:Destroy()
									elseif v:IsA("BasePart") then
										if v.Name ~= "HumanoidRootPart" then
											v.Size = v.Size + Vector3.new(0.08, 0.08, 0.08)
											v.Material = Enum.Material.ForceField
										else
											v.Transparency = 1
										end
										if v:IsA("MeshPart") then v.TextureID = "" end
									end
								end
								glowClone.Parent = playerWorldModel
							end
							for _, v in ipairs(glowClone:GetDescendants()) do
								if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then
									v.Color = previewState.GlowColor
									v.Material = Enum.Material.ForceField
								end
							end
						else
							if glowClone then glowClone:Destroy() end
						end
					end

					local function updateAllPreview()
						applyPreviewChamsAndGlow()
						espOverlay.Visible = previewState.Master
						espBox.Visible = previewState.Master and previewState.Box
						espBoxStroke.Color = previewState.BoxColor
						hpBarContainer.Visible = previewState.Master and previewState.Health
						hpNum.Visible = previewState.Master and previewState.Health
						nameLabel.Visible = previewState.Master and previewState.Name
						nameLabel.TextColor3 = previewState.NameColor
						nameLabel.Text = previewState.NameText
						hpGrad.Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0.0, previewState.HealthColors[1] or Color3.fromRGB(80, 255, 115)),
							ColorSequenceKeypoint.new(0.5, previewState.HealthColors[2] or Color3.fromRGB(240, 230, 45)),
							ColorSequenceKeypoint.new(1.0, previewState.HealthColors[3] or Color3.fromRGB(255, 55, 55))
						})
						updateEspLayoutPositions()
					end

					local function resolveTargetModel()
						if typeof(customTargetSource) == "Instance" then
							if customTargetSource:IsA("Player") then
								return customTargetSource.Character or customTargetSource.CharacterAdded:Wait()
							elseif customTargetSource:IsA("Model") then
								return customTargetSource
							end
						elseif typeof(customTargetSource) == "function" then
							local res = customTargetSource()
							if typeof(res) == "Instance" then
								if res:IsA("Player") then return res.Character or res.CharacterAdded:Wait() end
								if res:IsA("Model") then return res end
							end
						end
						local lp = game:GetService("Players").LocalPlayer
						return lp and (lp.Character or lp.CharacterAdded:Wait())
					end

					local function createFallbackDummy()
						local dummy = Instance.new("Model")
						dummy.Name = "PreviewChar"

						local function makePart(name, size, cf, color)
							local p = Instance.new("Part")
							p.Name = name
							p.Size = size
							p.CFrame = cf
							p.Color = color or Color3.fromRGB(235, 195, 165)
							p.Material = Enum.Material.SmoothPlastic
							p.Anchored = true
							p.CanCollide = false
							p.CastShadow = false
							p:SetAttribute("OrigColor", p.Color)
							p:SetAttribute("OrigMaterial", "SmoothPlastic")
							p.Parent = dummy
							return p
						end

						local defaultSkin = Color3.fromRGB(235, 195, 165)
						local shirtColor = Color3.fromRGB(45, 52, 68)
						local pantsColor = Color3.fromRGB(30, 35, 45)

						makePart("Head", Vector3.new(1.1, 1.1, 1.1), CFrame.new(0, 1.5, 0), defaultSkin)
						makePart("Torso", Vector3.new(2, 2, 1), CFrame.new(0, 0, 0), shirtColor)
						makePart("LeftArm", Vector3.new(1, 2, 1), CFrame.new(-1.5, 0, 0) * CFrame.Angles(0, 0, math.rad(10)), shirtColor)
						makePart("RightArm", Vector3.new(1, 2, 1), CFrame.new(1.5, 0, 0) * CFrame.Angles(0, 0, math.rad(-10)), shirtColor)
						makePart("LeftLeg", Vector3.new(1, 2, 1), CFrame.new(-0.5, -2, 0), pantsColor)
						makePart("RightLeg", Vector3.new(1, 2, 1), CFrame.new(0.5, -2, 0), pantsColor)

						dummy.Parent = playerWorldModel
					end

					local function updateLocalPlayerPreview()
						if activeIdleTrack then
							pcall(function() activeIdleTrack:Stop(0) activeIdleTrack:Destroy() end)
							activeIdleTrack = nil
						end
						playerWorldModel:ClearAllChildren()
						local char = resolveTargetModel()
						local rendered = false

						if char then
							char.Archivable = true
							for _, child in ipairs(char:GetDescendants()) do
								pcall(function() child.Archivable = true end)
							end
							local clone = char:Clone()
							char.Archivable = false

							if clone then
								local root = clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChild("Torso") or clone:FindFirstChild("UpperTorso")
								local cloneHum = clone:FindFirstChildOfClass("Humanoid")
								if root and cloneHum then
									clone.Name = "PreviewChar"
									clone.PrimaryPart = root
									cloneHum.BreakJointsOnDeath = false
									cloneHum.RequiresNeck = false
									cloneHum.PlatformStand = true
									cloneHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

									for _, obj in ipairs(clone:GetDescendants()) do
										if obj:IsA("Script") or obj:IsA("LocalScript") or obj:IsA("Sound") or obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("AudioPlayer") or obj:IsA("AudioEmitter") or obj:IsA("Wire") then
											obj:Destroy()
										elseif obj:IsA("BasePart") then
											obj.CanCollide = false
											obj.CastShadow = false
											obj:SetAttribute("OrigColor", obj.Color)
											obj:SetAttribute("OrigMaterial", obj.Material.Name)
											if obj == root or obj.Name == "HumanoidRootPart" then
												obj.Anchored = true
												obj.Transparency = 1
											else
												obj.Anchored = false
											end
										elseif obj:IsA("MeshPart") then
											obj:SetAttribute("OrigTex", obj.TextureID)
										elseif obj:IsA("SpecialMesh") then
											obj:SetAttribute("OrigTex", obj.TextureId)
										elseif obj:IsA("Decal") and obj.Name ~= "face" then
											obj:SetAttribute("OrigTex", obj.Texture)
										end
									end

									local function isWeaponAsset(srcInst, keyName)
										local text = ((keyName or "") .. " " .. (srcInst and srcInst.Name or "")):lower()
										local weaponKeywords = {
											"gun", "weapon", "rifle", "pistol", "m4", "ak47", "ak74", "akm", "hk416", "scar",
											"shotgun", "smg", "sniper", "mp5", "ump", "glock", "deagle", "p90", "item", "tool",
											"knife", "blade", "sword", "baton", "grenade", "rpg", "taser", "firearm", "armory",
											"remington", "spas", "magpul", "colt", "beretta", "sig", "aug", "famas", "g36",
											"m416", "primary", "secondary", "sidearm", "melee"
										}
										for _, kw in ipairs(weaponKeywords) do
											if text:find(kw) then return true end
										end
										if srcInst and (srcInst:IsA("Model") or srcInst:IsA("Folder") or srcInst:IsA("Accessory")) then
											for _, p in ipairs(srcInst:GetChildren()) do
												local pName = p.Name:lower()
												if pName:find("barrel") or pName:find("muzzle") or pName:find("magazine") or pName:find("trigger") or pName:find("receiver") or pName:find("handguard") or pName:find("stock") or pName:find("sight") or pName:find("scope") or pName:find("bullet") or pName:find("suppressor") or pName:find("silencer") then
													return true
												end
											end
										end
										return false
									end

									local morphsToClone = {}
									local seenMorphValues = {}

									for _, child in ipairs(char:GetChildren()) do
										if child:IsA("ObjectValue") and child.Value and (child.Value:IsA("Model") or child.Value:IsA("BasePart") or child.Value:IsA("Folder") or child.Value:IsA("Accessory")) then
											if not isWeaponAsset(child.Value, child.Name) and not seenMorphValues[child.Value] then
												seenMorphValues[child.Value] = true
												table.insert(morphsToClone, { Value = child.Value, Name = child.Name })
											end
										end
									end

									local morphAssetsFolder = workspace:FindFirstChild("MorphAssets")
									if morphAssetsFolder then
										for _, morphModel in ipairs(morphAssetsFolder:GetChildren()) do
											if not isWeaponAsset(morphModel, morphModel.Name) and not seenMorphValues[morphModel] then
												local charRef = morphModel:FindFirstChild("Character")
												local isPlayerMorph = false
												if charRef and charRef:IsA("ObjectValue") and charRef.Value == char then
													isPlayerMorph = true
												else
													for _, j in ipairs(morphModel:GetDescendants()) do
														if j:IsA("Weld") or j:IsA("Motor6D") or j:IsA("WeldConstraint") then
															if (j.Part0 and j.Part0:IsDescendantOf(char)) or (j.Part1 and j.Part1:IsDescendantOf(char)) then
																isPlayerMorph = true
																break
															end
														end
													end
												end
												if isPlayerMorph then
													seenMorphValues[morphModel] = true
													table.insert(morphsToClone, { Value = morphModel, Name = morphModel.Name })
												end
											end
										end
									end

									for _, item in ipairs(morphsToClone) do
										local srcModel = item.Value
										srcModel.Archivable = true
										for _, d in ipairs(srcModel:GetDescendants()) do pcall(function() d.Archivable = true end) end
										local armorClone = srcModel:Clone()
										if armorClone then
											armorClone.Name = item.Name .. "_Equipped"
											armorClone.Parent = clone

											local targetLimbName = nil
											local accWeld = nil
											for _, j in ipairs(srcModel:GetDescendants()) do
												if (j:IsA("Weld") or j:IsA("Motor6D") or j:IsA("WeldConstraint")) and j.Name == "AccessoryWeld" then
													accWeld = j
													if j.Part0 and j.Part0:IsDescendantOf(char) then
														targetLimbName = j.Part0.Name
														break
													elseif j.Part1 and j.Part1:IsDescendantOf(char) then
														targetLimbName = j.Part1.Name
														break
													end
												end
											end

											if not targetLimbName then
												for _, j in ipairs(srcModel:GetDescendants()) do
													if j:IsA("Weld") or j:IsA("Motor6D") or j:IsA("WeldConstraint") then
														if j.Part0 and j.Part0:IsDescendantOf(char) then
															targetLimbName = j.Part0.Name break
														elseif j.Part1 and j.Part1:IsDescendantOf(char) then
															targetLimbName = j.Part1.Name break
														end
													end
												end
											end

											if not targetLimbName then
												local valName = srcModel.Name:lower()
												local keyName = item.Name:lower()
												if keyName:find("helmet") or valName:find("head") or keyName:find("head") or valName:find("hair") or valName:find("mask") then
													targetLimbName = "Head"
												elseif keyName:find("lowertorso") or valName:find("lowertorso") or keyName:find("lower torso") or valName:find("belt") then
													targetLimbName = "LowerTorso"
												elseif keyName:find("left lower leg") or valName:find("left lower leg") then
													targetLimbName = "LeftLowerLeg"
												elseif keyName:find("right lower leg") or valName:find("right lower leg") then
													targetLimbName = "RightLowerLeg"
												elseif keyName:find("right upper leg") or valName:find("right upper leg") or valName:find("holster") then
													targetLimbName = "RightUpperLeg"
												elseif keyName:find("left upper leg") or valName:find("left upper leg") then
													targetLimbName = "LeftUpperLeg"
												elseif keyName:find("left lower arm") or valName:find("left lower arm") then
													targetLimbName = "LeftLowerArm"
												elseif keyName:find("right lower arm") or valName:find("right lower arm") then
													targetLimbName = "RightLowerArm"
												elseif keyName:find("left upper arm") or valName:find("left upper arm") or valName:find("armpad left") then
													targetLimbName = "LeftUpperArm"
												elseif keyName:find("right upper arm") or valName:find("right upper arm") or valName:find("armpad right") then
													targetLimbName = "RightUpperArm"
												else
													targetLimbName = "UpperTorso"
												end
											end

											local targetLimb = clone:FindFirstChild(targetLimbName) or clone:FindFirstChild("UpperTorso") or clone:FindFirstChild("Head")
											local origLimb = char:FindFirstChild(targetLimbName) or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Head")
											local armorHandle = armorClone:FindFirstChild("Handle") or armorClone:FindFirstChildWhichIsA("BasePart")
											local origArmorHandle = srcModel:FindFirstChild("Handle") or srcModel:FindFirstChildWhichIsA("BasePart")

											for _, p in ipairs(armorClone:GetDescendants()) do
												if p:IsA("Script") or p:IsA("LocalScript") or p:IsA("Sound") or p:IsA("ParticleEmitter") or p:IsA("AudioPlayer") or p:IsA("AudioEmitter") then
													p:Destroy()
												elseif p:IsA("BasePart") then
													p.CanCollide = false
													p.CastShadow = false
													p.Anchored = false
													p:SetAttribute("OrigColor", p.Color)
													p:SetAttribute("OrigMaterial", p.Material.Name)

													local origP = srcModel:FindFirstChild(p.Name, true)
													if origP and origP:IsA("BasePart") then
														local actTrans = origP:FindFirstChild("ActualTransparency")
														if actTrans and actTrans:IsA("NumberValue") then
															p.Transparency = actTrans.Value
														else
															p.Transparency = origP.Transparency
														end
													end
												elseif p:IsA("MeshPart") then
													p:SetAttribute("OrigTex", p.TextureID)
												elseif p:IsA("SpecialMesh") then
													p:SetAttribute("OrigTex", p.TextureId)
												elseif p:IsA("Decal") then
													p:SetAttribute("OrigTex", p.Texture)
												end
											end

											for _, j in ipairs(armorClone:GetDescendants()) do
												if j:IsA("WeldConstraint") then j:Destroy() end
											end

											if armorHandle and targetLimb and origLimb and origArmorHandle then
												local mainWeld = Instance.new("Weld")
												mainWeld.Name = "NL_ArmorMainWeld"
												mainWeld.Part0 = targetLimb
												mainWeld.Part1 = armorHandle
												if accWeld and accWeld:IsA("Weld") and accWeld.C0 then
													mainWeld.C0 = accWeld.C0
													mainWeld.C1 = accWeld.C1 or CFrame.new()
												else
													mainWeld.C0 = origLimb.CFrame:ToObjectSpace(origArmorHandle.CFrame)
													mainWeld.C1 = CFrame.new()
												end
												mainWeld.Parent = armorHandle
											end

											for _, p in ipairs(armorClone:GetDescendants()) do
												if p:IsA("BasePart") and p ~= armorHandle and armorHandle and origArmorHandle then
													local origP = srcModel:FindFirstChild(p.Name, true) or p
													if origP and origP:IsA("BasePart") then
														local relCF = origArmorHandle.CFrame:ToObjectSpace(origP.CFrame)
														local subWeld = Instance.new("Weld")
														subWeld.Name = "NL_ArmorSubWeld"
														subWeld.Part0 = armorHandle
														subWeld.Part1 = p
														subWeld.C0 = relCF
														subWeld.C1 = CFrame.new()
														subWeld.Parent = p
													end
												end
											end
										end
									end

									for _, child in ipairs(clone:GetChildren()) do
										if child:IsA("Tool") or child:IsA("HopperBin") or isWeaponAsset(child, child.Name) then
											child:Destroy()
										end
									end

									for _, desc in ipairs(clone:GetDescendants()) do
										if desc:IsA("Weld") or desc:IsA("WeldConstraint") or desc:IsA("Motor6D") then
											local dName = desc.Name:lower()
											if dName == "rightgrip" or dName == "leftgrip" or dName:find("grip") or dName:find("weapon") or dName:find("gun") then
												desc:Destroy()
											end
										end
									end

									local bodyRoot = clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChild("UpperTorso") or clone:FindFirstChild("Torso") or root
									if bodyRoot then

										local rootCF = bodyRoot.CFrame
										local curPivot = clone:GetPivot()
										local offsetFromPivot = curPivot:PointToObjectSpace(rootCF.Position)
										clone:PivotTo(CFrame.new(-offsetFromPivot.X, -offsetFromPivot.Y - 0.25, -offsetFromPivot.Z) * CFrame.Angles(0, math.rad(180), 0))

										local boundCF, boundSize = clone:GetBoundingBox()
										local bodyHeight = boundSize and boundSize.Y or 5.2
										baseCamDist = math.clamp(bodyHeight * 3.65, 18.0, 45.0)
										if not opt.CamDistance then
											camDist = baseCamDist
										end
									else
										clone:PivotTo(CFrame.new(0, -0.4, 0) * CFrame.Angles(0, math.rad(180), 0))
									end
									clone.Parent = playerWorldModel

									if cloneHum.RigType == Enum.HumanoidRigType.R15 then
										local r15JointDefs = {
											{ Name = "Root", Part0 = "HumanoidRootPart", Part1 = "LowerTorso", Attachment = "RootRigAttachment" },
											{ Name = "Waist", Part0 = "LowerTorso", Part1 = "UpperTorso", Attachment = "WaistRigAttachment" },
											{ Name = "Neck", Part0 = "UpperTorso", Part1 = "Head", Attachment = "NeckRigAttachment" },
											{ Name = "LeftShoulder", Part0 = "UpperTorso", Part1 = "LeftUpperArm", Attachment = "LeftShoulderRigAttachment" },
											{ Name = "RightShoulder", Part0 = "UpperTorso", Part1 = "RightUpperArm", Attachment = "RightShoulderRigAttachment" },
											{ Name = "LeftElbow", Part0 = "LeftUpperArm", Part1 = "LeftLowerArm", Attachment = "LeftElbowRigAttachment" },
											{ Name = "RightElbow", Part0 = "RightUpperArm", Part1 = "RightLowerArm", Attachment = "RightElbowRigAttachment" },
											{ Name = "LeftWrist", Part0 = "LeftLowerArm", Part1 = "LeftHand", Attachment = "LeftWristRigAttachment" },
											{ Name = "RightWrist", Part0 = "RightLowerArm", Part1 = "RightHand", Attachment = "RightWristRigAttachment" },
											{ Name = "LeftHip", Part0 = "LowerTorso", Part1 = "LeftUpperLeg", Attachment = "LeftHipRigAttachment" },
											{ Name = "RightHip", Part0 = "LowerTorso", Part1 = "RightUpperLeg", Attachment = "RightHipRigAttachment" },
											{ Name = "LeftKnee", Part0 = "LeftUpperLeg", Part1 = "LeftLowerLeg", Attachment = "LeftKneeRigAttachment" },
											{ Name = "RightKnee", Part0 = "RightUpperLeg", Part1 = "RightLowerLeg", Attachment = "RightKneeRigAttachment" },
											{ Name = "LeftAnkle", Part0 = "LeftLowerLeg", Part1 = "LeftFoot", Attachment = "LeftAnkleRigAttachment" },
											{ Name = "RightAnkle", Part0 = "RightLowerLeg", Part1 = "RightFoot", Attachment = "RightAnkleRigAttachment" },
										}

										for _, jDef in ipairs(r15JointDefs) do
											local p0 = clone:FindFirstChild(jDef.Part0)
											local p1 = clone:FindFirstChild(jDef.Part1)
											if p0 and p1 then
												local existingMotor = p1:FindFirstChild(jDef.Name)
												if not (existingMotor and existingMotor:IsA("Motor6D")) then
													local motor = Instance.new("Motor6D")
													motor.Name = jDef.Name
													motor.Part0 = p0
													motor.Part1 = p1
													local att0 = p0:FindFirstChild(jDef.Attachment)
													local att1 = p1:FindFirstChild(jDef.Attachment)
													if att0 and att1 then
														motor.C0 = att0.CFrame
														motor.C1 = att1.CFrame
													else
														motor.C0 = p0.CFrame:ToObjectSpace(p1.CFrame)
														motor.C1 = CFrame.new()
													end
													motor.Parent = p1
												end
											end
										end
									end

									local animator = cloneHum:FindFirstChildOfClass("Animator")
									if not animator then
										animator = Instance.new("Animator")
										animator.Parent = cloneHum
									end

									local idleId = ""
									local animateScript = char:FindFirstChild("Animate")
									if animateScript and animateScript:FindFirstChild("idle") then
										for _, child in ipairs(animateScript.idle:GetChildren()) do
											if child:IsA("Animation") and child.AnimationId ~= "" then
												idleId = child.AnimationId
												break
											elseif child:FindFirstChildWhichIsA("Animation") then
												local subAnim = child:FindFirstChildWhichIsA("Animation")
												if subAnim.AnimationId ~= "" then
													idleId = subAnim.AnimationId
													break
												end
											end
										end
									end

									if idleId == "" then
										local humAnimator = char:FindFirstChildOfClass("Humanoid") and char.Humanoid:FindFirstChildOfClass("Animator")
										if humAnimator then
											for _, trk in ipairs(humAnimator:GetPlayingAnimationTracks()) do
												if trk.Animation and trk.Animation.AnimationId ~= "" then
													local animName = (trk.Name or ""):lower()
													if animName:find("idle") then
														idleId = trk.Animation.AnimationId
														break
													end
												end
											end
										end
									end

									if idleId == "" then
										idleId = (cloneHum.RigType == Enum.HumanoidRigType.R15) and "http://www.roblox.com/asset/?id=507766388" or "http://www.roblox.com/asset/?id=180435571"
									end

									local anim = Instance.new("Animation")
									anim.AnimationId = idleId
									local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
									if ok and track then
										activeIdleTrack = track
										track.Priority = Enum.AnimationPriority.Action4
										track.Looped = true
										track:Play()
									end
									rendered = true
								end
							end
						end

						if not rendered then
							createFallbackDummy()
						end

						updateCamOrbit()
						updateAllPreview()
					end

					task.spawn(function() pcall(updateLocalPlayerPreview) end)

										local function onPreviewBecameVisible()
						task.delay(0.04, function()
							if previewContainer and previewContainer:IsDescendantOf(game) then
								pcall(updateLocalPlayerPreview)
							end
						end)
					end

					if tabScroll then
						tabScroll:GetPropertyChangedSignal("Visible"):Connect(function()
							if tabScroll.Visible then onPreviewBecameVisible() end
						end)
					end
					if cardFrame then
						cardFrame:GetPropertyChangedSignal("Visible"):Connect(function()
							if cardFrame.Visible then onPreviewBecameVisible() end
						end)
					end
					table.insert(previewRefreshCallbacks, function()
						if (not tabScroll or tabScroll.Visible) and (not cardFrame or cardFrame.Visible) then
							onPreviewBecameVisible()
						end
					end)

					local localPlayer = game:GetService("Players").LocalPlayer
					if localPlayer then
						local activeCharConns = {}
						local function hookCharEvents(char)
							for _, c in ipairs(activeCharConns) do pcall(function() c:Disconnect() end) end
							activeCharConns = {}
							if not char then return end
							table.insert(activeCharConns, char.ChildAdded:Connect(function(child)
								if child:IsA("Tool") or child:IsA("Accessory") or child:IsA("Model") or child:IsA("Folder") then
									task.defer(updateLocalPlayerPreview)
								end
							end))
							table.insert(activeCharConns, char.ChildRemoved:Connect(function(child)
								if child:IsA("Tool") or child:IsA("Accessory") or child:IsA("Model") or child:IsA("Folder") then
									task.defer(updateLocalPlayerPreview)
								end
							end))
						end
						hookCharEvents(localPlayer.Character)
						local charAddedConn = localPlayer.CharacterAdded:Connect(function(newChar)
							task.wait(0.5)
							hookCharEvents(newChar)
							pcall(updateLocalPlayerPreview)
						end)
						local appearConn = localPlayer.CharacterAppearanceLoaded:Connect(function()
							task.wait(0.3)
							pcall(updateLocalPlayerPreview)
						end)
						addCleanup(function()
							if charAddedConn then charAddedConn:Disconnect() end
							if appearConn then appearConn:Disconnect() end
							for _, c in ipairs(activeCharConns) do pcall(function() c:Disconnect() end) end
						end)
					end

					local controller = {
						Type = "PlayerPreview",
						Container = previewContainer,
						SetModel = function(self, modelOrPlayer)
							customTargetSource = modelOrPlayer
							updateLocalPlayerPreview()
							return self
						end,
						SetTarget = function(self, modelOrPlayer)
							return self:SetModel(modelOrPlayer)
						end,
						GetModel = function(self)
							return playerWorldModel:FindFirstChild("PreviewChar") or playerWorldModel:FindFirstChildWhichIsA("Model")
						end,
						SetMaster = function(self, val) previewState.Master = val updateAllPreview() return self end,
						SetBox = function(self, val, col) previewState.Box = val if col then previewState.BoxColor = col end updateAllPreview() return self end,
						SetHealth = function(self, val, cols, pos) previewState.Health = val if cols then previewState.HealthColors = cols end if pos then previewState.HealthPosition = pos end updateAllPreview() return self end,
						SetName = function(self, val, col, txt, pos) previewState.Name = val if col then previewState.NameColor = col end if txt then previewState.NameText = txt end if pos then previewState.NamePosition = pos end updateAllPreview() return self end,
						SetChams = function(self, mode, col) previewState.Chams = mode if col then previewState.ChamsColor = col end updateAllPreview() return self end,
						SetGlow = function(self, val, col) previewState.Glow = val if col then previewState.GlowColor = col end updateAllPreview() return self end,
						Update = function(self) updateAllPreview() return self end,
					}

					return controller
				end

				return CardObj
			end

			return TabObj
		end

		function CategoryObj:CreateSubMenu(menuConfig)
			local menuName = menuConfig.Name or "SubMenu"
			local menuIcon = menuConfig.Icon or 133265449040339
			local subTabConfigs = menuConfig.Tabs or menuConfig.SubTabs or {}

			local isOpen = false
			local subButtons = {}
			local subTabObjects = {}

			local group = Instance.new("Frame")
			group.Name = menuName .. "Group"
			group.Parent = Sidebar
			sidebarItemOrder = sidebarItemOrder + 1
			group.LayoutOrder = sidebarItemOrder
			group.Size = UDim2.new(1, 0, 0, 32)
			group.BackgroundTransparency = 1
			group.BorderSizePixel = 0
			group.ClipsDescendants = true
			group.ZIndex = 4

			local mainBtn = Instance.new("TextButton")
			mainBtn.Name = menuName .. "Button"
			mainBtn.Parent = group
			mainBtn.Size = UDim2.new(1, 0, 0, 32)
			mainBtn.BackgroundTransparency = 1
			mainBtn.BackgroundColor3 = THEME.ButtonBg
			mainBtn.BorderSizePixel = 0
			mainBtn.AutoButtonColor = false
			mainBtn.Text = ""
			mainBtn.ZIndex = 4

			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 7)
			corner.Parent = mainBtn

			local icon = Instance.new("ImageLabel")
			icon.Name = "Icon"
			icon.Parent = mainBtn
			icon.BackgroundTransparency = 1
			icon.Size = UDim2.new(0, 16, 0, 16)
			icon.Position = UDim2.new(0, 12, 0.5, -8)
			icon.Image = (typeof(menuIcon) == "number" or not menuIcon:find("rbxasset")) and ("rbxassetid://" .. tostring(menuIcon)) or menuIcon
			icon.ScaleType = Enum.ScaleType.Fit
			icon.ZIndex = 4
			icon.ImageColor3 = THEME.TextSecondary

			local text = Instance.new("TextLabel")
			text.Name = "ButtonText"
			text.Parent = mainBtn
			text.BackgroundTransparency = 1
			text.Size = UDim2.new(1, -47, 1, 0)
			text.Position = UDim2.new(0, 37, 0, 0)
			text.FontFace = FONT_MUSEO_600
			text.Text = menuName
			text.TextSize = 14
			text.TextColor3 = THEME.TextSecondary
			text.TextXAlignment = Enum.TextXAlignment.Left
			text.ZIndex = 4

			local submenu = Instance.new("Frame")
			submenu.Name = "Submenu"
			submenu.Parent = group
			submenu.Position = UDim2.new(0, 0, 0, 35)
			submenu.Size = UDim2.new(1, 0, 0, 0)
			submenu.BackgroundTransparency = 1
			submenu.ClipsDescendants = true
			submenu.ZIndex = 4

			local subPadding = Instance.new("UIPadding")
			subPadding.Parent = submenu
			subPadding.PaddingLeft = UDim.new(0, 18)
			subPadding.PaddingRight = UDim.new(0, 8)

			local subList = Instance.new("UIListLayout")
			subList.Parent = submenu
			subList.SortOrder = Enum.SortOrder.LayoutOrder
			subList.Padding = UDim.new(0, 3)

			local function setSubmenuState(open)
				isOpen = open
				local subH = isOpen and (#subTabConfigs * 35) or 0
				local totalH = 32 + (isOpen and 3 + subH or 0)
				createTween(submenu, 0.2, { Size = UDim2.new(1, 0, 0, subH) })
				createTween(group, 0.2, { Size = UDim2.new(1, 0, 0, totalH) })
			end

			mainBtn.MouseButton1Click:Connect(function()
				setSubmenuState(not isOpen)
				if isOpen and #subButtons > 0 then
					local first = subButtons[1]
					if first and first.Button and first.Name then
						selectTab(first.Button, first.Name)
					end
				end
			end)

			local SubMenuObj = { Name = menuName }

			for _, stCfg in ipairs(subTabConfigs) do
				local sName = (typeof(stCfg) == "table" and (stCfg.Name or "SubTab")) or tostring(stCfg)
				local sIcon = (typeof(stCfg) == "table" and (stCfg.Icon or 108722315163489)) or 108722315163489

				local subBtn = Instance.new("TextButton")
				subBtn.Name = sName .. "SubButton"
				subBtn.Parent = submenu
				subBtn.Size = UDim2.new(1, 0, 0, 32)
				subBtn.BackgroundTransparency = 1
				subBtn.BackgroundColor3 = THEME.ButtonBg
				subBtn.BorderSizePixel = 0
				subBtn.AutoButtonColor = false
				subBtn.Text = ""
				subBtn.ZIndex = 4

				table.insert(subButtons, { Button = subBtn, Name = sName })

				local sCorner = Instance.new("UICorner")
				sCorner.CornerRadius = UDim.new(0, 7)
				sCorner.Parent = subBtn

				local sIconImg = Instance.new("ImageLabel")
				sIconImg.Name = "Icon"
				sIconImg.Parent = subBtn
				sIconImg.BackgroundTransparency = 1
				sIconImg.Size = UDim2.new(0, 16, 0, 16)
				sIconImg.Position = UDim2.new(0, 12, 0.5, -8)
				sIconImg.Image = (typeof(sIcon) == "number" or not sIcon:find("rbxasset")) and ("rbxassetid://" .. tostring(sIcon)) or sIcon
				sIconImg.ScaleType = Enum.ScaleType.Fit
				sIconImg.ZIndex = 4
				sIconImg.ImageColor3 = THEME.TextSecondary

				local sText = Instance.new("TextLabel")
				sText.Name = "ButtonText"
				sText.Parent = subBtn
				sText.BackgroundTransparency = 1
				sText.Size = UDim2.new(1, -47, 1, 0)
				sText.Position = UDim2.new(0, 37, 0, 0)
				sText.FontFace = FONT_MUSEO_600
				sText.Text = sName
				sText.TextSize = 14
				sText.TextColor3 = THEME.TextSecondary
				sText.TextXAlignment = Enum.TextXAlignment.Left
				sText.ZIndex = 4

				table.insert(buttons, subBtn)

				subBtn.MouseEnter:Connect(function()
					subBtn:SetAttribute("IsHovered", true)
					applyButtonStyle(subBtn, subBtn:GetAttribute("IsActive") == true, false)
				end)
				subBtn.MouseLeave:Connect(function()
					subBtn:SetAttribute("IsHovered", false)
					applyButtonStyle(subBtn, subBtn:GetAttribute("IsActive") == true, false)
				end)
				subBtn.MouseButton1Click:Connect(function()
					selectTab(subBtn, sName)
				end)

				local wrapper = (function()
					local ok, cg = pcall(function() return Instance.new("CanvasGroup") end)
					if ok and cg then return cg end
					return Instance.new("Frame")
				end)()
				wrapper.Name = sName .. "Wrapper"
				wrapper.Parent = PagesHolder
				wrapper.BackgroundTransparency = 1
				wrapper.BorderSizePixel = 0
				wrapper.Size = UDim2.new(1, 0, 1, 0)
				wrapper.Visible = false
				if wrapper:IsA("CanvasGroup") then
					wrapper.GroupTransparency = 1
				end
				wrapper.ZIndex = 5

				local wrapperScale = Instance.new("UIScale")
				wrapperScale.Name = "WrapperScale"
				wrapperScale.Scale = 1.0
				wrapperScale.Parent = wrapper

				local pageScroll = Instance.new("ScrollingFrame")
				pageScroll.Name = sName .. "Page"
				pageScroll.Parent = wrapper
				pageScroll.BackgroundTransparency = 1
				pageScroll.Size = UDim2.new(1, 0, 1, 0)
				pageScroll.BorderSizePixel = 0
				pageScroll.ScrollBarThickness = 0
				pageScroll.ScrollBarImageTransparency = 1
				pageScroll.VerticalScrollBarInset = Enum.ScrollBarInset.None
				pageScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
				pageScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
				pageScroll.ScrollingDirection = Enum.ScrollingDirection.Y
				pageScroll.ZIndex = 5

				local pagePadding = Instance.new("UIPadding")
				pagePadding.Parent = pageScroll
				pagePadding.PaddingLeft = UDim.new(0, 4)
				pagePadding.PaddingTop = UDim.new(0, 4)
				pagePadding.PaddingRight = UDim.new(0, 4)
				pagePadding.PaddingBottom = UDim.new(0, 14)

				local leftCol = Instance.new("Frame")
				leftCol.Name = "LeftColumn"
				leftCol.Parent = pageScroll
				leftCol.BackgroundTransparency = 1
				leftCol.Position = UDim2.new(0, 0, 0, 0)
				leftCol.Size = UDim2.new(0, 282, 0, 0)
				leftCol.AutomaticSize = Enum.AutomaticSize.Y
				leftCol.ZIndex = 5

				local leftList = Instance.new("UIListLayout")
				leftList.Parent = leftCol
				leftList.SortOrder = Enum.SortOrder.LayoutOrder
				leftList.Padding = UDim.new(0, 16)

				local rightCol = Instance.new("Frame")
				rightCol.Name = "RightColumn"
				rightCol.Parent = pageScroll
				rightCol.BackgroundTransparency = 1
				rightCol.Position = UDim2.new(0, 294, 0, 0)
				rightCol.Size = UDim2.new(0, 282, 0, 0)
				rightCol.AutomaticSize = Enum.AutomaticSize.Y
				rightCol.ZIndex = 5

				local rightList = Instance.new("UIListLayout")
				rightList.Parent = rightCol
				rightList.SortOrder = Enum.SortOrder.LayoutOrder
				rightList.Padding = UDim.new(0, 16)

				pages[sName] = wrapper

				local SubTabObj = { Name = sName, Wrapper = wrapper, PageScroll = pageScroll }
				local autoCards = {}

				local function getColumnTotalHeight(colFrame)
					local total = 0
					for _, ch in ipairs(colFrame:GetChildren()) do
						if ch:IsA("Frame") and ch.Name:find("Module$") then
							local cardFrame = ch:FindFirstChild("CardFrame")
						if cardFrame then
							local rowsCount = 0
							for _, r in ipairs(cardFrame:GetChildren()) do
								if r:IsA("TextButton") or r:IsA("Frame") then
									rowsCount = rowsCount + 1
								end
							end
							total = total + 24 + (rowsCount * 42) + 16
						else
							total = total + 60
						end
					end
				end
				return total
			end

				local allCards = {}

				local function rebalanceAllCards()
					if #allCards <= 1 then return end
					for _, entry in ipairs(allCards) do
						entry.Container.Parent = nil
					end
					for _, entry in ipairs(allCards) do
						local cfg = entry.Config or {}
						if cfg.ForceColumn == true then
							if cfg.Column == 2 or cfg.Column == "Right" or cfg.Column == "right" then
								entry.Container.Parent = rightCol
							else
								entry.Container.Parent = leftCol
							end
						else
							local leftH = getColumnTotalHeight(leftCol)
							local rightH = getColumnTotalHeight(rightCol)
							if leftH <= rightH then
								entry.Container.Parent = leftCol
							else
								entry.Container.Parent = rightCol
							end
						end
					end
				end

				function SubTabObj:CreateCard(cardConfig)
					cardConfig = cardConfig or {}
					local cardTitle = cardConfig.Title or "MODULE"
					local columnTarget = (getColumnTotalHeight(leftCol) <= getColumnTotalHeight(rightCol)) and leftCol or rightCol

					local container = Instance.new("Frame")
					container.Name = cardTitle .. "Module"
					container.Parent = columnTarget
					table.insert(allCards, { Container = container, Config = cardConfig })
					task.defer(rebalanceAllCards)
					container.Size = UDim2.new(1, 0, 0, 0)
					container.AutomaticSize = Enum.AutomaticSize.Y
					container.BackgroundTransparency = 1
					container.ZIndex = 5

					table.insert(registeredCards, { Name = cardTitle, Frame = container, TabName = sName })

					local hasTitle = (cardConfig.NoTitle ~= true) and (cardConfig.Title ~= false) and (cardTitle ~= "")
					local title = Instance.new("TextLabel")
					title.Name = "SectionTitle"
					title.Parent = container
					title.BackgroundTransparency = 1
					title.Size = hasTitle and UDim2.new(1, -14, 0, 16) or UDim2.new(0, 0, 0, 0)
					title.Position = UDim2.new(0, 14, 0, 0)
					title.FontFace = FONT_MUSEO_500
					title.Text = cardTitle
					title.TextColor3 = THEME.TextMuted
					title.TextSize = 11
					title.TextXAlignment = Enum.TextXAlignment.Left
					title.ZIndex = 5
					title.Visible = hasTitle

					local isTransparent = (cardConfig.Transparent == true) or (cardConfig.NoBackground == true) or (cardTitle == "AVATAR PREVIEW")
					local card = Instance.new("Frame")
					card.Name = "CardFrame"
					card.Parent = container
					card.Size = UDim2.new(1, 0, 0, 0)
					card.AutomaticSize = Enum.AutomaticSize.Y
					card.Position = hasTitle and UDim2.new(0, 0, 0, 22) or UDim2.new(0, 0, 0, 0)
					card.BackgroundColor3 = THEME.CardBg
					card.BackgroundTransparency = isTransparent and 1 or THEME.CardTransparency
					card.BorderSizePixel = 0
					card.ZIndex = 5

					local corner = Instance.new("UICorner")
					corner.CornerRadius = UDim.new(0, cardConfig.CornerRadius or 16)
					corner.Parent = card

					local stroke = Instance.new("UIStroke")
					stroke.Parent = card
					stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					stroke.Color = THEME.CardStroke
					stroke.Transparency = isTransparent and 1 or THEME.CardStrokeTransparency
					stroke.Thickness = 1

					local list = Instance.new("UIListLayout")
					list.Parent = card
					list.SortOrder = Enum.SortOrder.LayoutOrder
					list.Padding = UDim.new(0, cardConfig.Padding or cardConfig.Spacing or (isTransparent and 8 or 0))

					local CardObj = { Frame = card, Title = cardTitle }
					local cardRows = {}
					local function refreshCardRowCorners()
					task.defer(rebalanceAllCards)
						if #cardRows == 1 then
							applyRowCorner(cardRows[1], "all")
						elseif #cardRows > 1 then
							for idx, r in ipairs(cardRows) do
								if idx == 1 then
									applyRowCorner(r, "top")
								elseif idx == #cardRows then
									applyRowCorner(r, "bottom")
								else
									applyRowCorner(r, "middle")
								end
							end
						end
					end

					CardObj.AddToggle = function(self, opt)
						local textValue = opt.Name or "Toggle"
						local defaultState = opt.Default == true
						local hasDots = opt.HasDots == true or opt.SubMenu ~= nil or opt.Dots == true
						local cornerType = opt.CornerType
						local callback = opt.Callback
						local state = defaultState

						local row = Instance.new("TextButton")
						row.Name = textValue .. "Row"
						row.Parent = card
						row.Size = UDim2.new(1, 0, 0, 41)
						row.Text = ""
						row.AutoButtonColor = false
						row.ZIndex = 6
						applyRowHoverAndCorners(row, cornerType)

						local label = Instance.new("TextLabel")
						label.Name = "RowLabel"
						label.Parent = row
						label.BackgroundTransparency = 1
						label.Size = UDim2.new(1, hasDots and -82 or -58, 1, 0)
						label.Position = UDim2.new(0, 14, 0, 0)
						label.FontFace = FONT_MUSEO_500
						label.Text = textValue
						label.TextColor3 = state and THEME.TextPrimary or THEME.TextSecondary
						label.TextSize = 15.5
						label.TextXAlignment = Enum.TextXAlignment.Left
						label.ZIndex = 6

						table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = sName })
						table.insert(cardRows, row)
						refreshCardRowCorners()
					task.defer(rebalanceAllCards)

						local controlsHolder = Instance.new("Frame")
						controlsHolder.Name = "ControlsHolder"
						controlsHolder.Parent = row
						controlsHolder.AnchorPoint = Vector2.new(1, 0.5)
						controlsHolder.BackgroundTransparency = 1
						controlsHolder.Size = UDim2.new(0, 0, 0, 18)
						controlsHolder.AutomaticSize = Enum.AutomaticSize.X
						controlsHolder.Position = UDim2.new(1, -14, 0.5, -0.5)
						controlsHolder.ZIndex = 6

						local chList = Instance.new("UIListLayout")
						chList.Parent = controlsHolder
						chList.FillDirection = Enum.FillDirection.Horizontal
						chList.HorizontalAlignment = Enum.HorizontalAlignment.Right
						chList.VerticalAlignment = Enum.VerticalAlignment.Center
						chList.SortOrder = Enum.SortOrder.LayoutOrder
						chList.Padding = UDim.new(0, 6)

						local subItems = {}
						local dotsBtn = nil
						if hasDots then
							dotsBtn = Instance.new("TextButton")
							dotsBtn.Name = "DotsButton"
							dotsBtn.Parent = controlsHolder
							dotsBtn.LayoutOrder = 2
							dotsBtn.AnchorPoint = Vector2.new(0, 0.5)
							dotsBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
							dotsBtn.BackgroundTransparency = 1
							dotsBtn.Size = UDim2.new(0, 18, 0, 18)
							dotsBtn.FontFace = FONT_MUSEO_700
							dotsBtn.Text = "•••"
							dotsBtn.TextColor3 = THEME.TextSecondary
							dotsBtn.TextSize = 11
							dotsBtn.TextXAlignment = Enum.TextXAlignment.Center
							dotsBtn.TextYAlignment = Enum.TextYAlignment.Center
							dotsBtn.AutoButtonColor = false
							dotsBtn.ZIndex = 7

							local dotsCorner = Instance.new("UICorner")
							dotsCorner.CornerRadius = UDim.new(0, 4)
							dotsCorner.Parent = dotsBtn

							dotsBtn.MouseEnter:Connect(function() createTween(dotsBtn, 0.15, { TextColor3 = THEME.TextPrimary, BackgroundTransparency = 0 }) end)
							dotsBtn.MouseLeave:Connect(function()
								if dotsBtn:GetAttribute("SubMenuOpen") == true then return end
								createTween(dotsBtn, 0.15, { TextColor3 = THEME.TextSecondary, BackgroundTransparency = 1 })
							end)

							dotsBtn.MouseButton1Click:Connect(function()
								openSubMenuModal(dotsBtn, opt.SubTitle or textValue, function(sub)
									if typeof(opt.SubMenu) == "function" then
										opt.SubMenu(sub)
									else
										for _, item in ipairs(subItems) do
											if item.Type == "Toggle" then
												sub:AddToggle(item.Opt)
											elseif item.Type == "Slider" then
												sub:AddSlider(item.Opt)
											elseif item.Type == "Divider" then
												sub:AddDivider()
											end
										end
									end
								end)
							end)
						end

						local toggleBtn = Instance.new("TextButton")
						toggleBtn.Name = "Toggle"
						toggleBtn.Parent = controlsHolder
						toggleBtn.LayoutOrder = 4
						toggleBtn.AnchorPoint = Vector2.new(0, 0.5)
						toggleBtn.Size = UDim2.new(0, 30, 0, 18)
						toggleBtn.BackgroundColor3 = state and THEME.ToggleActive or THEME.ToggleOff
						toggleBtn.BorderSizePixel = 0
						toggleBtn.Text = ""
						toggleBtn.AutoButtonColor = false
						toggleBtn.ZIndex = 7

						local toggleCorner = Instance.new("UICorner")
						toggleCorner.CornerRadius = UDim.new(1, 0)
						toggleCorner.Parent = toggleBtn

						local knob = Instance.new("Frame")
						knob.Name = "Knob"
						knob.Parent = toggleBtn
						knob.AnchorPoint = Vector2.new(0.5, 0.5)
						knob.Size = UDim2.new(0, 14, 0, 14)
						knob.Position = state and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 9, 0.5, 0)
						knob.BackgroundColor3 = state and THEME.KnobOn or THEME.KnobOff
						knob.BorderSizePixel = 0
						knob.ZIndex = 8

						local knobCorner = Instance.new("UICorner")
						knobCorner.CornerRadius = UDim.new(1, 0)
						knobCorner.Parent = knob

						local function updateToggle(anim)
							local targetPos = state and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 9, 0.5, 0)
							local targetColor = state and THEME.ToggleActive or THEME.ToggleOff
							local targetKnobColor = state and THEME.KnobOn or THEME.KnobOff
							local targetTextColor = state and THEME.TextPrimary or THEME.TextSecondary

							if anim then
								createTween(toggleBtn, 0.15, { BackgroundColor3 = targetColor })
								createTween(knob, 0.15, { Position = targetPos, BackgroundColor3 = targetKnobColor })
								createTween(label, 0.15, { TextColor3 = targetTextColor })
							else
								toggleBtn.BackgroundColor3 = targetColor
								knob.Position = targetPos
								knob.BackgroundColor3 = targetKnobColor
								label.TextColor3 = targetTextColor
							end
						end

						registerAccentRefresher(function()
							if state then toggleBtn.BackgroundColor3 = THEME.ToggleActive end
						end)

						local isEnableToggle = (tostring(textValue):lower() == "enabled" or tostring(textValue):lower() == "enable")
						local resolvedDisplayName = opt.DisplayName or ((isEnableToggle and cardTitle and cardTitle ~= "" and cardTitle ~= "MODULE") and formatTitleCase(cardTitle) or textValue)

						local controlData = {
							Name = textValue,
							DisplayName = resolvedDisplayName,
							CardTitle = cardTitle,
							Default = defaultState,
							GetCurrentValue = function() return state end,
							SetCurrentValue = function(val, fireCb)
								state = (val == true)
								updateToggle(true)
								if fireCb ~= false and callback then callback(state) end
								syncControlHotkeyHUD(controlData)
							end,
							Reset = function()
								state = defaultState
								updateToggle(true)
								if callback then callback(state) end
								syncControlHotkeyHUD(controlData)
							end,
							Hotkeys = {},
							RefreshBadges = function() end,
						}
						table.insert(registeredControlsForHUD, controlData)

						local function onToggle()
							state = not state
							updateToggle(true)
							if callback then callback(state) end
							syncControlHotkeyHUD(controlData)
						end

						toggleBtn.MouseButton1Click:Connect(onToggle)
						row.MouseButton1Click:Connect(onToggle)

						local controller = {
							Type = "Toggle",
							Name = textValue,
							Default = defaultState,
							Get = function() return state end,
							Set = function(val, fireCb)
								state = (val == true)
								updateToggle(true)
								if fireCb ~= false and callback then callback(state) end
								syncControlHotkeyHUD(controlData)
							end,
							AddToggle = function(self, tOpt)
								table.insert(subItems, { Type = "Toggle", Opt = tOpt })
								return self
							end,
							AddSlider = function(self, sOpt)
								table.insert(subItems, { Type = "Slider", Opt = sOpt })
								return self
							end,
							AddDivider = function(self)
								table.insert(subItems, { Type = "Divider" })
								return self
							end,
							CreateGroup = function(self)
								table.insert(subItems, { Type = "Divider" })
								return self
							end,
							AddGroup = function(self)
								table.insert(subItems, { Type = "Divider" })
								return self
							end,
							Row = row
						}
						if opt.SubMenu and typeof(opt.SubMenu) == "function" then
							preloadSubMenu(opt.SubTitle or textValue, opt.SubMenu)
						end
						ConfigManager.Register(card, textValue, controller)
						return controller
					end

					CardObj.AddSlider = function(self, opt)
						local textValue = opt.Name or "Slider"
						local minVal = opt.Min or 0
						local maxVal = opt.Max or 100
						local defaultValue = opt.Default or minVal
						local suffix = opt.Suffix or ""
						local hasDots = opt.HasDots == true
						local cornerType = opt.CornerType
						local callback = opt.Callback
						local value = defaultValue
						local alpha = (maxVal > minVal) and math.clamp((defaultValue - minVal) / (maxVal - minVal), 0, 1) or 0

						local function formatSliderVal(val, suf)
							suf = suf or ""
							if suf == "°" then
								return string.format("%.1f°", val)
							elseif suf == "s" then
								return string.format("%.2fs", val)
							elseif suf == "%" then
								return string.format("%d%%", math.floor(val + 0.5))
							elseif suf:find("studs/s") or suf == " studs/s" then
								return string.format("%dst/s", math.floor(val + 0.5))
							elseif suf:find("studs") or suf == " studs" then
								return string.format("%dst", math.floor(val + 0.5))
							else
								return tostring(math.floor(val + 0.5)) .. suf
							end
						end

						local row = Instance.new("Frame")
						row.Name = textValue .. "Row"
						row.Parent = card
						row.Size = UDim2.new(1, 0, 0, 41)
						row.ZIndex = 6

						local onEnter, onLeave = applyRowHoverAndCorners(row, cornerType)

						local label = Instance.new("TextLabel")
						label.Name = "RowLabel"
						label.Parent = row
						label.BackgroundTransparency = 1
						label.Size = UDim2.new(1, hasDots and -145 or -125, 1, 0)
						label.Position = UDim2.new(0, 14, 0, 0)
						label.FontFace = FONT_MUSEO_500
						label.Text = textValue
						label.TextColor3 = THEME.TextPrimary
						label.TextSize = 15.0
						label.TextXAlignment = Enum.TextXAlignment.Left
						label.TextYAlignment = Enum.TextYAlignment.Center
						label.ClipsDescendants = true
						label.TextTruncate = Enum.TextTruncate.AtEnd
						label.ZIndex = 6

						table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = sName })
						table.insert(cardRows, row)
						refreshCardRowCorners()
					task.defer(rebalanceAllCards)

						local sliderW = 66
						local barRightOffset = 52

						local dotsBtn = nil
						if hasDots then
							dotsBtn = Instance.new("TextButton")
							dotsBtn.Name = "DotsButton"
							dotsBtn.Parent = row
							dotsBtn.AnchorPoint = Vector2.new(1, 0.5)
							dotsBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
							dotsBtn.BackgroundTransparency = 1
							dotsBtn.Size = UDim2.new(0, 18, 0, 18)
							dotsBtn.Position = UDim2.new(1, -(barRightOffset + sliderW + 12), 0.5, -0.5)
							dotsBtn.FontFace = FONT_MUSEO_700
							dotsBtn.Text = "•••"
							dotsBtn.TextColor3 = THEME.TextSecondary
							dotsBtn.TextSize = 11
							dotsBtn.TextXAlignment = Enum.TextXAlignment.Center
							dotsBtn.TextYAlignment = Enum.TextYAlignment.Center
							dotsBtn.AutoButtonColor = false
							dotsBtn.ZIndex = 9

							local dotsCorner = Instance.new("UICorner")
							dotsCorner.CornerRadius = UDim.new(0, 4)
							dotsCorner.Parent = dotsBtn

							dotsBtn.MouseEnter:Connect(function() createTween(dotsBtn, 0.15, { TextColor3 = THEME.TextPrimary, BackgroundTransparency = 0 }) end)
							dotsBtn.MouseLeave:Connect(function()
								if dotsBtn:GetAttribute("SubMenuOpen") == true then return end
								createTween(dotsBtn, 0.15, { TextColor3 = THEME.TextSecondary, BackgroundTransparency = 1 })
							end)

							dotsBtn.MouseButton1Click:Connect(function()
								openSubMenuModal(dotsBtn, opt.SubTitle or textValue, function(sub)
									if typeof(opt.SubMenu) == "function" then
										opt.SubMenu(sub)
									else
										for _, item in ipairs(subItems) do
											if item.Type == "Toggle" then
												sub:AddToggle(item.Opt)
											elseif item.Type == "Slider" then
												sub:AddSlider(item.Opt)
											elseif item.Type == "Divider" then
												sub:AddDivider()
											end
										end
									end
								end)
							end)
						end

						local valueBox = Instance.new("Frame")
						valueBox.Name = "ValueBox"
						valueBox.Parent = row
						valueBox.AnchorPoint = Vector2.new(1, 0.5)
						valueBox.Size = UDim2.new(0, 46, 0, 24)
						valueBox.Position = UDim2.new(1, -12, 0.5, -0.5)
						valueBox.BackgroundColor3 = THEME.ValueBg
						valueBox.BackgroundTransparency = THEME.DropdownTransparency
						valueBox.BorderSizePixel = 0
						valueBox.ZIndex = 6

						local valueCorner = Instance.new("UICorner")
						valueCorner.CornerRadius = UDim.new(0, 6)
						valueCorner.Parent = valueBox

						local valueStroke = Instance.new("UIStroke")
						valueStroke.Parent = valueBox
						valueStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						valueStroke.Color = THEME.CardStroke
						valueStroke.Transparency = THEME.ValueStrokeTransparency
						valueStroke.Thickness = 1

						local valueLabel = Instance.new("TextLabel")
						valueLabel.Name = "ValueText"
						valueLabel.Parent = valueBox
						valueLabel.BackgroundTransparency = 1
						valueLabel.Size = UDim2.new(1, 0, 1, 0)
						valueLabel.FontFace = FONT_MUSEO_600
						valueLabel.Text = formatSliderVal(value, suffix)
						valueLabel.TextColor3 = THEME.TextPrimary
						valueLabel.TextSize = 12
						valueLabel.TextXAlignment = Enum.TextXAlignment.Center
						valueLabel.TextYAlignment = Enum.TextYAlignment.Center
						valueLabel.ZIndex = 7

						local currentBarOffset = 84

						local sliderBar = Instance.new("Frame")
						sliderBar.Name = "SliderBar"
						sliderBar.Parent = row
						sliderBar.AnchorPoint = Vector2.new(1, 0.5)
						sliderBar.Size = UDim2.new(0, sliderW, 0, 4)
						sliderBar.Position = UDim2.new(1, -currentBarOffset, 0.5, -0.5)
						sliderBar.BackgroundColor3 = THEME.SliderBg
						sliderBar.BorderSizePixel = 0
						sliderBar.ZIndex = 6

						local sliderBarCorner = Instance.new("UICorner")
						sliderBarCorner.CornerRadius = UDim.new(1, 0)
						sliderBarCorner.Parent = sliderBar

						local sliderFill = Instance.new("Frame")
						sliderFill.Name = "SliderFill"
						sliderFill.Parent = sliderBar
						sliderFill.Size = UDim2.new(alpha, 0, 1, 0)
						sliderFill.BackgroundColor3 = THEME.SliderFill
						sliderFill.BorderSizePixel = 0
						sliderFill.ZIndex = 7

						local sliderFillCorner = Instance.new("UICorner")
						sliderFillCorner.CornerRadius = UDim.new(1, 0)
						sliderFillCorner.Parent = sliderFill

						registerAccentRefresher(function()
							sliderFill.BackgroundColor3 = THEME.SliderFill
						end)

						local sliderKnob = Instance.new("Frame")
						sliderKnob.Name = "SliderKnob"
						sliderKnob.Parent = sliderBar
						sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
						sliderKnob.Size = UDim2.new(0, 10, 0, 10)
						sliderKnob.Position = UDim2.new(alpha, 0, 0.5, 0)
						sliderKnob.BackgroundColor3 = THEME.KnobOn
						sliderKnob.BorderSizePixel = 0
						sliderKnob.ZIndex = 8

						local sliderKnobCorner = Instance.new("UICorner")
						sliderKnobCorner.CornerRadius = UDim.new(1, 0)
						sliderKnobCorner.Parent = sliderKnob

						local sliderHitbox = Instance.new("TextButton")
						sliderHitbox.Name = "SliderHitbox"
						sliderHitbox.Parent = row
						sliderHitbox.AnchorPoint = Vector2.new(1, 0.5)
						sliderHitbox.Position = UDim2.new(1, -12, 0.5, 0)
						sliderHitbox.Size = UDim2.new(0, currentBarOffset + sliderW + 6, 1, 0)
						sliderHitbox.BackgroundTransparency = 1
						sliderHitbox.Text = ""
						sliderHitbox.AutoButtonColor = false
						sliderHitbox.ZIndex = 8

						if dotsBtn then
							dotsBtn.Position = UDim2.new(1, -(currentBarOffset + sliderW + 6), 0.5, 0)
						end
						label.Size = UDim2.new(1, -(currentBarOffset + sliderW + (hasDots and 26 or 10)), 1, 0)

						local function updateValueLayout()
							local textW = valueLabel.TextBounds.X
							if textW <= 0 then
								local txt = valueLabel.Text
								textW = #txt * 7
							end

							local boxW = math.clamp(textW + 12, 34, 64)

							if valueBox.Size.X.Offset ~= boxW then
								createTween(valueBox, 0.2, { Size = UDim2.new(0, boxW, 0, 24) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							end
						end

						valueLabel:GetPropertyChangedSignal("TextBounds"):Connect(updateValueLayout)
						task.defer(updateValueLayout)

						local function setSliderFromMouse(xPos)
							local inset = GuiService:GetGuiInset()
							local guiX = xPos - inset.X
							local barX = sliderBar.AbsolutePosition.X
							local barW = sliderBar.AbsoluteSize.X
							if barW <= 0 then return end
							local newAlpha = math.clamp((guiX - barX) / barW, 0, 1)

							value = minVal + (maxVal - minVal) * newAlpha
							if suffix == "°" then
								value = math.floor(value * 10 + 0.5) / 10
							elseif suffix == "s" then
								value = math.floor(value * 100 + 0.5) / 100
							else
								value = math.floor(value + 0.5)
							end
							valueLabel.Text = formatSliderVal(value, suffix)

							updateValueLayout()
							sliderFill.Size = UDim2.new(newAlpha, 0, 1, 0)
							sliderKnob.Position = UDim2.new(newAlpha, 0, 0.5, 0)
							if callback then
								callback(value)
							end
						end

						sliderHitbox.MouseButton1Down:Connect(function()
							activeSliderSetter = setSliderFromMouse
							local mousePos = UserInputService:GetMouseLocation()
							setSliderFromMouse(mousePos.X)
						end)

						local function onSliderEnter()
							if onEnter then onEnter() end
							createTween(valueLabel, 0.15, { TextColor3 = THEME.TextPrimary })
						end

						local function onSliderLeave()
							if onLeave then onLeave() end
							createTween(valueLabel, 0.15, { TextColor3 = THEME.TextSecondary })
						end

						sliderHitbox.MouseEnter:Connect(onSliderEnter)
						sliderHitbox.MouseLeave:Connect(onSliderLeave)

						local function setSliderVal(val, fireCallback)
							val = tonumber(val) or defaultValue
							value = math.clamp(val, minVal, maxVal)
							if suffix == "°" then
								value = math.floor(value * 10 + 0.5) / 10
							elseif suffix == "s" then
								value = math.floor(value * 100 + 0.5) / 100
							else
								value = math.floor(value + 0.5)
							end
							local nAlpha = (maxVal > minVal) and math.clamp((value - minVal) / (maxVal - minVal), 0, 1) or 0
							valueLabel.Text = formatSliderVal(value, suffix)
							updateValueLayout()
							sliderFill.Size = UDim2.new(nAlpha, 0, 1, 0)
							sliderKnob.Position = UDim2.new(nAlpha, 0, 0.5, 0)
							if fireCallback ~= false and callback then
								callback(value)
							end
						end

						local controller = {
							Type = "Slider",
							Name = textValue,
							Default = defaultValue,
							Get = function() return value end,
							Set = setSliderVal,
							Row = row
						}
						ConfigManager.Register(card, textValue, controller)
						return controller
					end

					CardObj.AddDropdown = function(self, opt)
						local textValue = opt.Name or "Dropdown"
						local options = opt.Options or opt.List or {"Option 1", "Option 2"}
						local isMulti = opt.Multi == true
						local defaultValue = opt.Default or (isMulti and {options[1]} or options[1])
						local cornerType = opt.CornerType
						local callback = opt.Callback

						local defaultDisplay = "None"
					if typeof(defaultValue) == "table" then
						defaultDisplay = #defaultValue == 0 and "None" or table.concat(defaultValue, ", ")
					elseif defaultValue and tostring(defaultValue) ~= "" then
						defaultDisplay = tostring(defaultValue)
					end

						local row = Instance.new("Frame")
						row.Name = textValue .. "Row"
						row.Parent = card
						row.Size = UDim2.new(1, 0, 0, 41)
						row.ZIndex = 6
						applyRowHoverAndCorners(row, cornerType)

						local label = Instance.new("TextLabel")
						label.Name = "RowLabel"
						label.Parent = row
						label.BackgroundTransparency = 1
						label.Size = UDim2.new(1, -130, 1, 0)
						label.Position = UDim2.new(0, 14, 0, 0)
						label.FontFace = FONT_MUSEO_500
						label.Text = textValue
						label.TextColor3 = THEME.TextPrimary
						label.TextSize = 15.5
						label.TextXAlignment = Enum.TextXAlignment.Left
						label.ZIndex = 6

						table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = sName })
						table.insert(cardRows, row)
						refreshCardRowCorners()
					task.defer(rebalanceAllCards)

						local dropBox = Instance.new("TextButton")
						dropBox.Name = "DropBox"
						dropBox.Parent = row
						dropBox.AnchorPoint = Vector2.new(1, 0.5)
						dropBox.Size = UDim2.new(0, 124, 0, 24)
						dropBox.Position = UDim2.new(1, -14, 0.5, -0.5)
						dropBox.BackgroundColor3 = THEME.DropdownBg
						dropBox.BackgroundTransparency = THEME.DropdownTransparency
						dropBox.BorderSizePixel = 0
						dropBox.Text = ""
						dropBox.AutoButtonColor = false
						dropBox.ZIndex = 6

						local dropCorner = Instance.new("UICorner")
						dropCorner.CornerRadius = UDim.new(0, 6)
						dropCorner.Parent = dropBox

						local dropStroke = Instance.new("UIStroke")
						dropStroke.Parent = dropBox
						dropStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						dropStroke.Color = THEME.CardStroke
						dropStroke.Transparency = THEME.ValueStrokeTransparency
						dropStroke.Thickness = 1

						local dropText = Instance.new("TextLabel")
						dropText.Name = "SelectedText"
						dropText.Parent = dropBox
						dropText.BackgroundTransparency = 1
						dropText.Size = UDim2.new(1, -22, 1, 0)
						dropText.Position = UDim2.new(0, 8, 0, 0)
						dropText.FontFace = FONT_MUSEO_500
						dropText.Text = defaultDisplay
						dropText.TextColor3 = THEME.TextPrimary
						dropText.TextSize = 13.5
						dropText.TextTruncate = Enum.TextTruncate.AtEnd
						dropText.TextXAlignment = Enum.TextXAlignment.Left
						dropText.ZIndex = 7

						local chevron = Instance.new("ImageLabel")
						chevron.Name = "Chevron"
						chevron.Parent = dropBox
						chevron.BackgroundTransparency = 1
						chevron.AnchorPoint = Vector2.new(1, 0.5)
						chevron.Size = UDim2.new(0, 15, 0, 15)
						chevron.Position = UDim2.new(1, -6, 0.5, 0)
						chevron.Image = "rbxassetid://" .. tostring(TOP_DROPDOWN_ARROW_IMAGE_ID)
						chevron.ScaleType = Enum.ScaleType.Fit
						chevron.ImageColor3 = THEME.TextSecondary
						chevron.ZIndex = 7

						dropBox.MouseButton1Click:Connect(function()
							openDropdown(dropBox, dropText, options, isMulti, callback, textValue)
						end)

						local controller = {
							Type = "Dropdown",
							Name = textValue,
							Default = defaultDisplay,
							Get = function() return dropText.Text end,
							Set = function(val, fireCb)
								if isMulti then
									local tblVal = {}
									if typeof(val) == "table" then
										for _, v in ipairs(val) do
											if v and tostring(v) ~= "" then table.insert(tblVal, tostring(v)) end
										end
									elseif val and tostring(val) ~= "" then
										table.insert(tblVal, tostring(val))
									end
									pcall(function()
										local enc = HttpService:JSONEncode(tblVal)
										dropBox:SetAttribute("SelectedItems", enc)
										dropText:SetAttribute("SelectedItems", enc)
									end)
									dropText.Text = #tblVal == 0 and "None" or table.concat(tblVal, ", ")
									if fireCb ~= false and callback then callback(tblVal) end
								else
									local strVal = tostring(val or "")
									pcall(function()
										local enc = HttpService:JSONEncode({ strVal })
										dropBox:SetAttribute("SelectedItems", enc)
										dropText:SetAttribute("SelectedItems", enc)
									end)
									dropText.Text = (strVal == "" or strVal == "nil") and "None" or strVal
									if fireCb ~= false and callback then callback(strVal) end
								end
							end,
							Refresh = function(self, newOptions) options = newOptions end,
							Row = row
						}
						ConfigManager.Register(card, textValue, controller)
						return controller
					end

					CardObj.AddMultiDropdown = function(self, opt)
						opt = opt or {}
						opt.Multi = true
						return self:AddDropdown(opt)
					end

					CardObj.AddColorToggle = function(self, opt)
						local textValue = opt.Name or "ColorToggle"
						local defaultState = opt.Default == true
						local currentColor = opt.DefaultColor or (typeof(opt.Default) == "Color3" and opt.Default or Color3.fromRGB(255, 255, 255))
						local hasDots = (opt.HasDots == true) or (opt.HasSubMenu == true) or (opt.SubMenu ~= nil) or (opt.Dots == true)
						local cornerType = opt.CornerType
						local callback = opt.Callback
						local state = defaultState

						local row = Instance.new("TextButton")
						row.Name = textValue .. "Row"
						row.Parent = card
						row.Size = UDim2.new(1, 0, 0, 41)
						row.Text = ""
						row.AutoButtonColor = false
						row.ZIndex = 6
						applyRowHoverAndCorners(row, cornerType)

						local label = Instance.new("TextLabel")
						label.Name = "RowLabel"
						label.Parent = row
						label.BackgroundTransparency = 1
						label.Size = UDim2.new(1, hasDots and -104 or -82, 1, 0)
						label.Position = UDim2.new(0, 14, 0, 0)
						label.FontFace = FONT_MUSEO_500
						label.Text = textValue
						label.TextColor3 = state and THEME.TextPrimary or THEME.TextSecondary
						label.TextSize = 15.5
						label.TextXAlignment = Enum.TextXAlignment.Left
						label.ZIndex = 6

						table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = sName })
						table.insert(cardRows, row)
						refreshCardRowCorners()
					task.defer(rebalanceAllCards)

						local controlsHolder = Instance.new("Frame")
						controlsHolder.Name = "ControlsHolder"
						controlsHolder.Parent = row
						controlsHolder.AnchorPoint = Vector2.new(1, 0.5)
						controlsHolder.BackgroundTransparency = 1
						controlsHolder.Size = UDim2.new(0, 0, 0, 18)
						controlsHolder.AutomaticSize = Enum.AutomaticSize.X
						controlsHolder.Position = UDim2.new(1, -14, 0.5, -0.5)
						controlsHolder.ZIndex = 6

						local cchList = Instance.new("UIListLayout")
						cchList.Parent = controlsHolder
						cchList.FillDirection = Enum.FillDirection.Horizontal
						cchList.HorizontalAlignment = Enum.HorizontalAlignment.Right
						cchList.VerticalAlignment = Enum.VerticalAlignment.Center
						cchList.SortOrder = Enum.SortOrder.LayoutOrder
						cchList.Padding = UDim.new(0, 6)

						local subItems = {}
						local dotsBtn = nil
						if hasDots then
							dotsBtn = Instance.new("TextButton")
							dotsBtn.Name = "DotsButton"
							dotsBtn.Parent = controlsHolder
							dotsBtn.LayoutOrder = 2
							dotsBtn.AnchorPoint = Vector2.new(0, 0.5)
							dotsBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
							dotsBtn.BackgroundTransparency = 1
							dotsBtn.Size = UDim2.new(0, 18, 0, 18)
							dotsBtn.FontFace = FONT_MUSEO_700
							dotsBtn.Text = "•••"
							dotsBtn.TextColor3 = THEME.TextSecondary
							dotsBtn.TextSize = 11
							dotsBtn.TextXAlignment = Enum.TextXAlignment.Center
							dotsBtn.TextYAlignment = Enum.TextYAlignment.Center
							dotsBtn.AutoButtonColor = false
							dotsBtn.ZIndex = 7

							local dotsCorner = Instance.new("UICorner")
							dotsCorner.CornerRadius = UDim.new(0, 4)
							dotsCorner.Parent = dotsBtn

							dotsBtn.MouseEnter:Connect(function() createTween(dotsBtn, 0.15, { TextColor3 = THEME.TextPrimary, BackgroundTransparency = 0 }) end)
							dotsBtn.MouseLeave:Connect(function()
								if dotsBtn:GetAttribute("SubMenuOpen") == true then return end
								createTween(dotsBtn, 0.15, { TextColor3 = THEME.TextSecondary, BackgroundTransparency = 1 })
							end)

							dotsBtn.MouseButton1Click:Connect(function()
								openSubMenuModal(dotsBtn, opt.SubTitle or textValue, function(sub)
									if typeof(opt.SubMenu) == "function" then
										opt.SubMenu(sub)
									else
										for _, item in ipairs(subItems) do
											if item.Type == "Toggle" then
												sub:AddToggle(item.Opt)
											elseif item.Type == "Slider" then
												sub:AddSlider(item.Opt)
											elseif item.Type == "Dropdown" then
												sub:AddDropdown(item.Opt)
											elseif item.Type == "Divider" then
												sub:AddDivider()
											end
										end
									end
								end)
							end)
						end

						local colorBox = Instance.new("TextButton")
						colorBox.Name = "ColorBox"
						colorBox.Parent = controlsHolder
						colorBox.LayoutOrder = 3
						colorBox.AnchorPoint = Vector2.new(0, 0.5)
						colorBox.Size = UDim2.new(0, 16, 0, 16)
						colorBox.BackgroundColor3 = currentColor
						colorBox.BorderSizePixel = 0
						colorBox.AutoButtonColor = false
						colorBox.Text = ""
						colorBox.ZIndex = 7

						local colorCorner = Instance.new("UICorner")
						colorCorner.CornerRadius = UDim.new(0, 4)
						colorCorner.Parent = colorBox

						local toggleBtn = Instance.new("TextButton")
						toggleBtn.Name = "Toggle"
						toggleBtn.Parent = controlsHolder
						toggleBtn.LayoutOrder = 4
						toggleBtn.AnchorPoint = Vector2.new(0, 0.5)
						toggleBtn.Size = UDim2.new(0, 30, 0, 18)
						toggleBtn.BackgroundColor3 = state and THEME.ToggleActive or THEME.ToggleOff
						toggleBtn.BorderSizePixel = 0
						toggleBtn.Text = ""
						toggleBtn.AutoButtonColor = false
						toggleBtn.ZIndex = 7

						local toggleCorner = Instance.new("UICorner")
						toggleCorner.CornerRadius = UDim.new(1, 0)
						toggleCorner.Parent = toggleBtn

						local knob = Instance.new("Frame")
						knob.Name = "Knob"
						knob.Parent = toggleBtn
						knob.AnchorPoint = Vector2.new(0.5, 0.5)
						knob.Size = UDim2.new(0, 14, 0, 14)
						knob.Position = state and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 9, 0.5, 0)
						knob.BackgroundColor3 = state and THEME.KnobOn or THEME.KnobOff
						knob.BorderSizePixel = 0
						knob.ZIndex = 8

						local knobCorner = Instance.new("UICorner")
						knobCorner.CornerRadius = UDim.new(1, 0)
						knobCorner.Parent = knob

						colorBox.MouseButton1Click:Connect(function()
							openColorPicker(colorBox, currentColor, function(newCol)
								currentColor = newCol
								colorBox.BackgroundColor3 = newCol
								if callback then callback(state, currentColor) end
							end)
						end)

						local function updateToggle(anim)
							local targetPos = state and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 9, 0.5, 0)
							local targetColor = state and THEME.ToggleActive or THEME.ToggleOff
							local targetKnobColor = state and THEME.KnobOn or THEME.KnobOff
							local targetTextColor = state and THEME.TextPrimary or THEME.TextSecondary

							if anim then
								createTween(toggleBtn, 0.15, { BackgroundColor3 = targetColor }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
								createTween(knob, 0.15, { Position = targetPos, BackgroundColor3 = targetKnobColor }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
								createTween(label, 0.15, { TextColor3 = targetTextColor }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
							else
								toggleBtn.BackgroundColor3 = targetColor
								knob.Position = targetPos
								knob.BackgroundColor3 = targetKnobColor
								label.TextColor3 = targetTextColor
							end
						end

						registerAccentRefresher(function()
							if state then toggleBtn.BackgroundColor3 = THEME.ToggleActive end
						end)

						local function onToggle()
							state = not state
							updateToggle(true)
							if callback then callback(state, currentColor) end
						end

						toggleBtn.MouseButton1Click:Connect(onToggle)
						row.MouseButton1Click:Connect(onToggle)

						local controller = {
							Type = "ColorToggle",
							Name = textValue,
							Default = { Enabled = defaultState, Color = string.format("%d,%d,%d", math.floor(currentColor.R * 255), math.floor(currentColor.G * 255), math.floor(currentColor.B * 255)) },
							Get = function()
								return {
									Enabled = state,
									Color = string.format("%d,%d,%d", math.floor(currentColor.R * 255), math.floor(currentColor.G * 255), math.floor(currentColor.B * 255))
								}
							end,
							Set = function(val, fireCb)
								if typeof(val) == "table" then
									if val.Enabled ~= nil then state = (val.Enabled == true) end
									if typeof(val.Color) == "Color3" then
										currentColor = val.Color
										colorBox.BackgroundColor3 = currentColor
									elseif val.Color and typeof(val.Color) == "string" then
										local r, g, b = val.Color:match("(%d+)[,%s]+(%d+)[,%s]+(%d+)")
										if r and g and b then
											currentColor = Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
											colorBox.BackgroundColor3 = currentColor
										end
									end
								elseif typeof(val) == "boolean" then
									state = val
								elseif typeof(val) == "Color3" then
									currentColor = val
									colorBox.BackgroundColor3 = currentColor
								end
								updateToggle(true)
								if fireCb ~= false and callback then callback(state, currentColor) end
							end,
							AddToggle = function(self, tOpt) table.insert(subItems, { Type = "Toggle", Opt = tOpt }) return self end,
							AddSlider = function(self, sOpt) table.insert(subItems, { Type = "Slider", Opt = sOpt }) return self end,
							AddDropdown = function(self, dOpt) table.insert(subItems, { Type = "Dropdown", Opt = dOpt }) return self end,
							AddColorPicker = function(self, cOpt) table.insert(subItems, { Type = "ColorPicker", Opt = cOpt }) return self end,
							AddDivider = function(self) table.insert(subItems, { Type = "Divider" }) return self end,
							CreateGroup = function(self) table.insert(subItems, { Type = "Divider" }) return self end,
							AddGroup = function(self) return self:CreateGroup() end,
							Row = row
						}
						ConfigManager.Register(card, textValue, controller)
						return controller
					end

					CardObj.AddMultiColorToggle = function(self, opt)
						local textValue = opt.Name or "MultiColorToggle"
						local defaultState = opt.Default == true
						local defaultColors = opt.DefaultColors or { Color3.fromRGB(80, 255, 115), Color3.fromRGB(240, 230, 45), Color3.fromRGB(255, 55, 55) }
						local cornerType = opt.CornerType
						local callback = opt.Callback
						local state = defaultState
						local currentColors = { unpack(defaultColors) }

						local row = Instance.new("TextButton")
						row.Name = textValue .. "Row"
						row.Parent = card
						row.Size = UDim2.new(1, 0, 0, 41)
						row.Text = ""
						row.AutoButtonColor = false
						row.ZIndex = 6

						applyRowHoverAndCorners(row, cornerType)

						local label = Instance.new("TextLabel")
						label.Name = "RowLabel"
						label.Parent = row
						label.BackgroundTransparency = 1
						label.Size = UDim2.new(1, -120, 1, 0)
						label.Position = UDim2.new(0, 14, 0, 0)
						label.FontFace = FONT_MUSEO_500
						label.Text = textValue
						label.TextColor3 = state and THEME.TextPrimary or THEME.TextSecondary
						label.TextSize = 15.5
						label.TextXAlignment = Enum.TextXAlignment.Left
						label.TextYAlignment = Enum.TextYAlignment.Center
						label.ZIndex = 6

						table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = sName })
						table.insert(cardRows, row)
						refreshCardRowCorners()
					task.defer(rebalanceAllCards)

						local controlsHolder = Instance.new("Frame")
						controlsHolder.Name = "ControlsHolder"
						controlsHolder.Parent = row
						controlsHolder.AnchorPoint = Vector2.new(1, 0.5)
						controlsHolder.BackgroundTransparency = 1
						controlsHolder.Size = UDim2.new(0, 0, 0, 18)
						controlsHolder.AutomaticSize = Enum.AutomaticSize.X
						controlsHolder.Position = UDim2.new(1, -14, 0.5, -0.5)
						controlsHolder.ZIndex = 6

						local mcList = Instance.new("UIListLayout")
						mcList.Parent = controlsHolder
						mcList.FillDirection = Enum.FillDirection.Horizontal
						mcList.HorizontalAlignment = Enum.HorizontalAlignment.Right
						mcList.VerticalAlignment = Enum.VerticalAlignment.Center
						mcList.SortOrder = Enum.SortOrder.LayoutOrder
						mcList.Padding = UDim.new(0, 6)

						local colorBoxes = {}
						for i = 1, math.min(#currentColors, 3) do
							local colorBox = Instance.new("TextButton")
							colorBox.Name = "ColorBox" .. i
							colorBox.Parent = controlsHolder
							colorBox.LayoutOrder = i
							colorBox.AnchorPoint = Vector2.new(0, 0.5)
							colorBox.Size = UDim2.new(0, 16, 0, 16)
							colorBox.BackgroundColor3 = currentColors[i]
							colorBox.BorderSizePixel = 0
							colorBox.AutoButtonColor = false
							colorBox.Text = ""
							colorBox.ZIndex = 7

							local colorCorner = Instance.new("UICorner")
							colorCorner.CornerRadius = UDim.new(0, 4)
							colorCorner.Parent = colorBox

							colorBox.MouseButton1Click:Connect(function()
								openColorPicker(colorBox, currentColors[i], function(newCol)
									currentColors[i] = newCol
									colorBox.BackgroundColor3 = newCol
									if callback then callback(state, currentColors) end
								end)
							end)
							colorBoxes[i] = colorBox
						end

						local toggleBtn = Instance.new("TextButton")
						toggleBtn.Name = "Toggle"
						toggleBtn.Parent = controlsHolder
						toggleBtn.LayoutOrder = 10
						toggleBtn.AnchorPoint = Vector2.new(0, 0.5)
						toggleBtn.Size = UDim2.new(0, 30, 0, 18)
						toggleBtn.BackgroundColor3 = state and THEME.ToggleActive or THEME.ToggleOff
						toggleBtn.BorderSizePixel = 0
						toggleBtn.Text = ""
						toggleBtn.AutoButtonColor = false
						toggleBtn.ZIndex = 7

						local toggleCorner = Instance.new("UICorner")
						toggleCorner.CornerRadius = UDim.new(1, 0)
						toggleCorner.Parent = toggleBtn

						local knob = Instance.new("Frame")
						knob.Name = "Knob"
						knob.Parent = toggleBtn
						knob.AnchorPoint = Vector2.new(0.5, 0.5)
						knob.Size = UDim2.new(0, 14, 0, 14)
						knob.Position = state and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 9, 0.5, 0)
						knob.BackgroundColor3 = state and THEME.KnobOn or THEME.KnobOff
						knob.BorderSizePixel = 0
						knob.ZIndex = 8

						local knobCorner = Instance.new("UICorner")
						knobCorner.CornerRadius = UDim.new(1, 0)
						knobCorner.Parent = knob

						local function updateToggle(anim)
							local targetPos = state and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 9, 0.5, 0)
							local targetColor = state and THEME.ToggleActive or THEME.ToggleOff
							local targetKnobColor = state and THEME.KnobOn or THEME.KnobOff
							local targetTextColor = state and THEME.TextPrimary or THEME.TextSecondary

							if anim then
								createTween(toggleBtn, 0.15, { BackgroundColor3 = targetColor }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
								createTween(knob, 0.15, { Position = targetPos, BackgroundColor3 = targetKnobColor }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
								createTween(label, 0.15, { TextColor3 = targetTextColor }, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
							else
								toggleBtn.BackgroundColor3 = targetColor
								knob.Position = targetPos
								knob.BackgroundColor3 = targetKnobColor
								label.TextColor3 = targetTextColor
							end
						end

						registerAccentRefresher(function()
							if state then toggleBtn.BackgroundColor3 = THEME.ToggleActive end
						end)

						local function onToggleClick()
							state = not state
							updateToggle(true)
							if callback then callback(state, currentColors) end
						end

						toggleBtn.MouseButton1Click:Connect(onToggleClick)
						row.MouseButton1Click:Connect(onToggleClick)

						local controller = {
							Type = "MultiColorToggle",
							Name = textValue,
							Default = { Enabled = defaultState, Colors = currentColors },
							Get = function()
								local colorsSerialized = {}
								for _, c in ipairs(currentColors) do
									table.insert(colorsSerialized, string.format("%d,%d,%d", math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255)))
								end
								return { Enabled = state, Colors = colorsSerialized }
							end,
							Set = function(val, fireCb)
								if typeof(val) == "table" then
									if val.Enabled ~= nil then state = (val.Enabled == true) end
									if val.Colors and typeof(val.Colors) == "table" then
										for i, col in ipairs(val.Colors) do
											if colorBoxes[i] then
												local parsedCol = nil
												if typeof(col) == "string" then
													local r, g, b = col:match("(%d+),(%d+),(%d+)")
													if r and g and b then parsedCol = Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b)) end
												elseif typeof(col) == "Color3" then
													parsedCol = col
												elseif typeof(col) == "table" and col.R and col.G and col.B then
													parsedCol = Color3.fromRGB(col.R, col.G, col.B)
												end
												if parsedCol then
													currentColors[i] = parsedCol
													colorBoxes[i].BackgroundColor3 = parsedCol
												end
											end
										end
									end
								end
								updateToggle(true)
								if fireCb ~= false and callback then callback(state, currentColors) end
							end,
							Row = row
						}
						ConfigManager.Register(card, textValue, controller)
						return controller
					end

					CardObj.AddColorDropdown = function(self, opt)
						local textValue = opt.Name or "ColorDropdown"
						local options = opt.Options or opt.List or {"Option 1", "Option 2"}
						local defaultOption = opt.Default or options[1]
						local defaultColor = opt.DefaultColor or Color3.fromRGB(255, 255, 255)
						local cornerType = opt.CornerType
						local callback = opt.Callback
						local currentOption = defaultOption
						local currentColor = defaultColor

						local row = Instance.new("Frame")
						row.Name = textValue .. "Row"
						row.Parent = card
						row.Size = UDim2.new(1, 0, 0, 41)
						row.ZIndex = 6

						local onEnter, onLeave = applyRowHoverAndCorners(row, cornerType)

						local label = Instance.new("TextLabel")
						label.Name = "RowLabel"
						label.Parent = row
						label.BackgroundTransparency = 1
						label.Size = UDim2.new(1, -135, 1, 0)
						label.Position = UDim2.new(0, 14, 0, 0)
						label.FontFace = FONT_MUSEO_500
						label.Text = textValue
						label.TextColor3 = THEME.TextPrimary
						label.TextSize = 15.5
						label.TextXAlignment = Enum.TextXAlignment.Left
						label.TextYAlignment = Enum.TextYAlignment.Center
						label.ZIndex = 6

						table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = sName })
						table.insert(cardRows, row)
						refreshCardRowCorners()
					task.defer(rebalanceAllCards)

						local colorBox = Instance.new("TextButton")
						colorBox.Name = "ColorBox"
						colorBox.Parent = row
						colorBox.AnchorPoint = Vector2.new(1, 0.5)
						colorBox.Size = UDim2.new(0, 16, 0, 16)
						colorBox.Position = UDim2.new(1, -99, 0.5, 0)
						colorBox.BackgroundColor3 = currentColor
						colorBox.BorderSizePixel = 0
						colorBox.AutoButtonColor = false
						colorBox.Text = ""
						colorBox.ZIndex = 7

						local colorCorner = Instance.new("UICorner")
						colorCorner.CornerRadius = UDim.new(0, 4)
						colorCorner.Parent = colorBox

						colorBox.MouseButton1Click:Connect(function()
							openColorPicker(colorBox, currentColor, function(newCol)
								currentColor = newCol
								colorBox.BackgroundColor3 = newCol
								if callback then callback(currentOption, currentColor) end
							end)
						end)

						local dropBox = Instance.new("TextButton")
						dropBox.Name = "DropBox"
						dropBox.Parent = row
						dropBox.AnchorPoint = Vector2.new(1, 0.5)
						dropBox.Size = UDim2.new(0, 76, 0, 24)
						dropBox.Position = UDim2.new(1, -14, 0.5, 0)
						dropBox.BackgroundColor3 = THEME.DropdownBg
						dropBox.BackgroundTransparency = THEME.DropdownTransparency
						dropBox.BorderSizePixel = 0
						dropBox.ClipsDescendants = true
						dropBox.Text = ""
						dropBox.AutoButtonColor = false
						dropBox.ZIndex = 6

						local dropCorner = Instance.new("UICorner")
						dropCorner.CornerRadius = UDim.new(0, 6)
						dropCorner.Parent = dropBox

						local dropStroke = Instance.new("UIStroke")
						dropStroke.Parent = dropBox
						dropStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						dropStroke.Color = THEME.CardStroke
						dropStroke.Transparency = THEME.ValueStrokeTransparency
						dropStroke.Thickness = 1

						local dropText = Instance.new("TextLabel")
						dropText.Name = "SelectedText"
						dropText.Parent = dropBox
						dropText.BackgroundTransparency = 1
						dropText.Size = UDim2.new(1, -18, 1, 0)
						dropText.Position = UDim2.new(0, 7, 0, 0)
						dropText.FontFace = FONT_MUSEO_500
						dropText.Text = currentOption
						dropText.TextColor3 = THEME.TextPrimary
						dropText.TextSize = 13
						dropText.TextTruncate = Enum.TextTruncate.AtEnd
						dropText.TextXAlignment = Enum.TextXAlignment.Left
						dropText.TextYAlignment = Enum.TextYAlignment.Center
						dropText.ZIndex = 7

						local chevron = Instance.new("ImageLabel")
						chevron.Name = "Chevron"
						chevron.Parent = dropBox
						chevron.BackgroundTransparency = 1
						chevron.AnchorPoint = Vector2.new(1, 0.5)
						chevron.Size = UDim2.new(0, 12, 0, 12)
						chevron.Position = UDim2.new(1, -4, 0.5, 0)
						chevron.Image = "rbxassetid://" .. tostring(TOP_DROPDOWN_ARROW_IMAGE_ID)
						chevron.ImageColor3 = THEME.TextMuted
						chevron.ZIndex = 7

						dropBox.MouseButton1Click:Connect(function()
							openDropdown(dropBox, dropText, options, false, function(selected)
								currentOption = selected
								dropText.Text = selected
								if callback then callback(currentOption, currentColor) end
							end, textValue)
						end)

						local controller = {
							Type = "ColorDropdown",
							Name = textValue,
							Default = { Option = defaultOption, Color = currentColor },
							Get = function()
								return {
									Option = currentOption,
									Color = string.format("%d,%d,%d", math.floor(currentColor.R * 255), math.floor(currentColor.G * 255), math.floor(currentColor.B * 255))
								}
							end,
							Set = function(val, fireCb)
								if typeof(val) == "table" then
									if val.Option then
										currentOption = val.Option
										dropText.Text = currentOption
									end
									if typeof(val.Color) == "string" then
										local r, g, b = val.Color:match("(%d+),(%d+),(%d+)")
										if r and g and b then
											currentColor = Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
											colorBox.BackgroundColor3 = currentColor
										end
									elseif typeof(val.Color) == "Color3" then
										currentColor = val.Color
										colorBox.BackgroundColor3 = currentColor
									elseif typeof(val.Color) == "table" and val.Color.R and val.Color.G and val.Color.B then
										currentColor = Color3.fromRGB(val.Color.R, val.Color.G, val.Color.B)
										colorBox.BackgroundColor3 = currentColor
									end
								end
								if fireCb ~= false and callback then callback(currentOption, currentColor) end
							end,
							Row = row
						}
						ConfigManager.Register(card, textValue, controller)
						return controller
					end

					CardObj.AddColorPicker = function(self, opt)
						return self:AddColorToggle(opt)
					end

					CardObj.AddKeybind = function(self, opt)
						local textValue = (typeof(opt) == "table" and opt.Name) or "Keybind"
						local defaultKey = (typeof(opt) == "table" and opt.Default) or Enum.KeyCode.Unknown
						local defaultMode = (typeof(opt) == "table" and opt.Mode) or "Toggle"
						local callback = typeof(opt) == "table" and opt.Callback
						local currentKey = defaultKey
						local currentMode = defaultMode
						local isKeyActive = false

						local controller = {
							Type = "Keybind",
							Name = textValue,
							Default = { Key = defaultKey, Mode = defaultMode },
							Get = function() return { Key = currentKey, Mode = currentMode } end,
							GetActive = function(self) return isKeyActive end,
							SetActive = function(self, state)
								isKeyActive = (state == true)
								if callback then callback(currentKey, currentMode, isKeyActive) end
							end,
							Set = function(val, fireCb)
								if typeof(val) == "table" then
									if val.Key then currentKey = val.Key end
									if val.Mode then currentMode = val.Mode end
								elseif typeof(val) == "EnumItem" then
									currentKey = val
								end
								if fireCb ~= false and callback then callback(currentKey, currentMode, isKeyActive) end
							end,
							SetValue = function(self, val, fireCb) self.Set(val, fireCb) end,
							Visible = function(self, v) end,
						}
						return controller
					end

					CardObj.AddNavButton = function(self, opt)
						local textValue = opt.Name or "Option"
						local valueText = opt.Value or ""
						local cornerType = opt.CornerType
						local callback = opt.Callback

						local row = Instance.new("TextButton")
						row.Name = textValue .. "NavRow"
						row.Parent = card
						row.Size = UDim2.new(1, 0, 0, 41)
						row.BackgroundColor3 = THEME.ButtonBg
						row.BackgroundTransparency = 1
						row.BorderSizePixel = 0
						row.Text = ""
						row.AutoButtonColor = false
						row.ZIndex = 6

						local onEnter, onLeave = applyRowHoverAndCorners(row, cornerType)

						local label = Instance.new("TextLabel")
						label.Name = "RowLabel"
						label.Parent = row
						label.BackgroundTransparency = 1
						label.Size = UDim2.new(1, -70, 1, 0)
						label.Position = UDim2.new(0, 14, 0, 0)
						label.FontFace = FONT_MUSEO_500
						label.Text = textValue
						label.TextColor3 = THEME.TextSecondary
						label.TextSize = 15.0
						label.TextXAlignment = Enum.TextXAlignment.Left
						label.TextYAlignment = Enum.TextYAlignment.Center
						label.ZIndex = 6

						table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = sName })
						table.insert(cardRows, row)
						refreshCardRowCorners()
					task.defer(rebalanceAllCards)

						local valLabel = nil
						if valueText and valueText ~= "" then
							valLabel = Instance.new("TextLabel")
							valLabel.Name = "ValueLabel"
							valLabel.Parent = row
							valLabel.BackgroundTransparency = 1
							valLabel.AnchorPoint = Vector2.new(1, 0.5)
							valLabel.Size = UDim2.new(0, 50, 1, 0)
							valLabel.Position = UDim2.new(1, -30, 0.5, -0.5)
							valLabel.FontFace = FONT_MUSEO_500
							valLabel.Text = valueText
							valLabel.TextColor3 = THEME.TextMuted
							valLabel.TextSize = 13
							valLabel.TextXAlignment = Enum.TextXAlignment.Right
							valLabel.TextYAlignment = Enum.TextYAlignment.Center
							valLabel.ZIndex = 6
						end

						local arrow = Instance.new("ImageLabel")
						arrow.Name = "Chevron"
						arrow.Parent = row
						arrow.BackgroundTransparency = 1
						arrow.AnchorPoint = Vector2.new(1, 0.5)
						arrow.Size = UDim2.new(0, 16, 0, 16)
						arrow.Position = UDim2.new(1, -14, 0.5, -0.5)
						arrow.Image = "rbxassetid://" .. tostring(TOP_DROPDOWN_ARROW_IMAGE_ID)
						arrow.Rotation = (opt.Direction == "down" and 0 or (opt.Direction == "up" and 180 or -90))
						arrow.ScaleType = Enum.ScaleType.Fit
						arrow.ImageColor3 = THEME.TextSecondary
						arrow.ZIndex = 6

						row.MouseEnter:Connect(function()
							createTween(label, 0.12, { TextColor3 = THEME.TextPrimary })
							createTween(arrow, 0.12, { ImageColor3 = THEME.TextPrimary })
							if valLabel then createTween(valLabel, 0.12, { TextColor3 = THEME.TextPrimary }) end
						end)
						row.MouseLeave:Connect(function()
							createTween(label, 0.12, { TextColor3 = THEME.TextSecondary })
							createTween(arrow, 0.12, { ImageColor3 = THEME.TextSecondary })
							if valLabel then createTween(valLabel, 0.12, { TextColor3 = THEME.TextMuted }) end
						end)

						row.MouseButton1Click:Connect(function()
							if callback then callback() end
						end)

						return {
							Row = row,
							Label = label,
							SetValue = function(self, newVal)
							if valLabel then valLabel.Text = tostring(newVal) end
							end
						}
					end

					CardObj.AddSubMenu = function(self, opt)
						local textValue = opt.Name or "SubMenu"
						local modalTitle = opt.Title or textValue
						local cornerType = opt.CornerType
						local setupItems = {}
						local navRow = nil

						navRow = self:AddNavButton({
							Name = textValue,
							CornerType = cornerType,
							Callback = function()
								local targetRow = navRow and navRow.Row
								if targetRow then
									openSubMenuModal(targetRow, modalTitle, function(sub)
										for _, item in ipairs(setupItems) do
											if item.Type == "Toggle" then
												sub:AddToggle(item.Opt)
											elseif item.Type == "Slider" then
												sub:AddSlider(item.Opt)
											elseif item.Type == "Divider" then
												sub:AddDivider()
											end
										end
									end)
								end
							end
						})

						local subObj = {
							Row = navRow and navRow.Row,
							AddToggle = function(self, tOpt)
								table.insert(setupItems, { Type = "Toggle", Opt = tOpt })
								return self
							end,
							AddSlider = function(self, sOpt)
								table.insert(setupItems, { Type = "Slider", Opt = sOpt })
								return self
							end,
							AddDropdown = function(self, dOpt)
								table.insert(setupItems, { Type = "Dropdown", Opt = dOpt })
								return self
							end,
							AddColorPicker = function(self, cOpt)
								table.insert(setupItems, { Type = "ColorPicker", Opt = cOpt })
								return self
							end,
							AddDivider = function(self)
								table.insert(setupItems, { Type = "Divider" })
								return self
							end
						}
						return subObj
					end

					function CardObj:AddPresetRow(opt)
						opt = opt or {}
						local textValue = opt.Name or "Preset"
						local isSelected = opt.Selected == true
						local onSelect = opt.OnSelect or opt.Callback
						local onAction = opt.OnAction
						local onDelete = opt.OnDelete
						local canDelete = (opt.CanDelete == true) or (opt.CanDelete ~= false and onDelete ~= nil)

						local row = Instance.new("Frame")
						row.Name = textValue .. "PresetRow"
						row.Parent = card
						row.Size = opt.Animated and UDim2.new(1, 0, 0, 0) or UDim2.new(1, 0, 0, 34)
						row.ClipsDescendants = true
						row.BackgroundColor3 = isSelected and Color3.fromRGB(24, 25, 34) or Color3.fromRGB(17, 18, 25)
						row.BackgroundTransparency = opt.Animated and 1 or (isSelected and 0.15 or 0.50)
						row.BorderSizePixel = 0
						row.ZIndex = 6

						local rCorner = Instance.new("UICorner")
						rCorner.CornerRadius = UDim.new(0, 8)
						rCorner.Parent = row

						local rStroke = Instance.new("UIStroke")
						rStroke.Parent = row
						rStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						rStroke.Color = isSelected and (THEME.Accent or Color3.fromRGB(75, 125, 254)) or (THEME.CardStroke or Color3.fromRGB(255, 255, 255))
						rStroke.Transparency = opt.Animated and 1 or (isSelected and 0 or (THEME.CardStrokeTransparency or 0.95))
						rStroke.Thickness = 1.0

						registerAccentRefresher(function(acc)
							if isSelected then
								rStroke.Color = acc or THEME.Accent or Color3.fromRGB(75, 125, 254)
							end
						end)

						local label = Instance.new("TextLabel")
						label.Name = "PresetLabel"
						label.Parent = row
						label.BackgroundTransparency = 1
						label.Position = UDim2.new(0, 14, 0, 0)
						label.Size = canDelete and UDim2.new(1, -72, 1, 0) or UDim2.new(1, -50, 1, 0)
						label.FontFace = FONT_MUSEO_600
						label.Text = textValue
						label.TextColor3 = isSelected and THEME.TextPrimary or THEME.TextSecondary
						label.TextTransparency = opt.Animated and 1 or 0
						label.TextSize = 13.5
						label.TextXAlignment = Enum.TextXAlignment.Left
						label.TextYAlignment = Enum.TextYAlignment.Center
						label.ZIndex = 7

						local selectBtn = Instance.new("TextButton")
						selectBtn.Name = "SelectClick"
						selectBtn.Parent = row
						selectBtn.BackgroundTransparency = 1
						selectBtn.Size = canDelete and UDim2.new(1, -60, 1, 0) or UDim2.new(1, -34, 1, 0)
						selectBtn.Position = UDim2.new(0, 0, 0, 0)
						selectBtn.Text = ""
						selectBtn.ZIndex = 8

						local actionContainer = Instance.new("Frame")
						actionContainer.Name = "ActionContainer"
						actionContainer.Parent = row
						actionContainer.BackgroundTransparency = 1
						actionContainer.AnchorPoint = Vector2.new(1, 0.5)
						actionContainer.Position = UDim2.new(1, -8, 0.5, 0)
						actionContainer.Size = canDelete and UDim2.new(0, 48, 0, 22) or UDim2.new(0, 22, 0, 22)
						actionContainer.ZIndex = 8

						local deleteBtn = nil
						local delIcon = nil
						if canDelete then
							deleteBtn = Instance.new("TextButton")
							deleteBtn.Name = "DeleteBtn"
							deleteBtn.Parent = actionContainer
							deleteBtn.AnchorPoint = Vector2.new(0, 0.5)
							deleteBtn.Position = UDim2.new(0, 0, 0.5, 0)
							deleteBtn.Size = UDim2.new(0, 22, 0, 22)
							deleteBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							deleteBtn.BackgroundTransparency = 1
							deleteBtn.AutoButtonColor = false
							deleteBtn.Text = ""
							deleteBtn.ZIndex = 9

							local delCorner = Instance.new("UICorner")
							delCorner.CornerRadius = UDim.new(0, 4)
							delCorner.Parent = deleteBtn

							delIcon = Instance.new("ImageLabel")
							delIcon.Name = "DeleteIcon"
							delIcon.Parent = deleteBtn
							delIcon.AnchorPoint = Vector2.new(0.5, 0.5)
							delIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
							delIcon.Size = UDim2.new(0, 14, 0, 14)
							delIcon.BackgroundTransparency = 1
							delIcon.Image = getCustomIcon("Delete")
							delIcon.ImageColor3 = Color3.fromRGB(150, 155, 175)
							delIcon.ImageTransparency = opt.Animated and 1 or 0
							delIcon.ScaleType = Enum.ScaleType.Fit
							delIcon.ZIndex = 10

							deleteBtn.MouseEnter:Connect(function()
								createTween(delIcon, 0.12, { ImageColor3 = Color3.fromRGB(255, 85, 85) })
								createTween(deleteBtn, 0.12, { BackgroundTransparency = 0.85, BackgroundColor3 = Color3.fromRGB(255, 85, 85) })
							end)
							deleteBtn.MouseLeave:Connect(function()
								createTween(delIcon, 0.12, { ImageColor3 = Color3.fromRGB(150, 155, 175) })
								createTween(deleteBtn, 0.12, { BackgroundTransparency = 1, BackgroundColor3 = Color3.fromRGB(255, 255, 255) })
							end)
						end

						local dotsBtn = Instance.new("TextButton")
						dotsBtn.Name = "DotsBtn"
						dotsBtn.Parent = actionContainer
						dotsBtn.AnchorPoint = Vector2.new(1, 0.5)
						dotsBtn.Position = UDim2.new(1, 0, 0.5, 0)
						dotsBtn.Size = UDim2.new(0, 22, 0, 22)
						dotsBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						dotsBtn.BackgroundTransparency = 1
						dotsBtn.FontFace = FONT_MUSEO_600
						dotsBtn.Text = "•••"
						dotsBtn.TextColor3 = THEME.TextSecondary
						dotsBtn.TextTransparency = opt.Animated and 1 or 0
						dotsBtn.TextSize = 12
						dotsBtn.AutoButtonColor = false
						dotsBtn.ZIndex = 9

						local dotsCorner = Instance.new("UICorner")
						dotsCorner.CornerRadius = UDim.new(0, 4)
						dotsCorner.Parent = dotsBtn

						local function updateVisuals(anim)
							local targetBg = isSelected and Color3.fromRGB(24, 25, 34) or Color3.fromRGB(17, 18, 25)
							local targetBgTrans = isSelected and 0.15 or 0.50
							local targetStrokeCol = isSelected and THEME.Accent or THEME.CardStroke
							local targetStrokeTrans = isSelected and 0 or THEME.CardStrokeTransparency
							local targetTextCol = isSelected and THEME.TextPrimary or THEME.TextSecondary

							if anim then
								createTween(row, 0.18, { BackgroundColor3 = targetBg, BackgroundTransparency = targetBgTrans }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
								createTween(rStroke, 0.18, { Color = targetStrokeCol, Transparency = targetStrokeTrans }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
								createTween(label, 0.18, { TextColor3 = targetTextCol }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							else
								row.BackgroundColor3 = targetBg
								row.BackgroundTransparency = targetBgTrans
								rStroke.Color = targetStrokeCol
								rStroke.Transparency = targetStrokeTrans
								label.TextColor3 = targetTextCol
							end
						end

						row.MouseEnter:Connect(function()
							if not isSelected then
								createTween(row, 0.14, { BackgroundTransparency = 0.30, BackgroundColor3 = Color3.fromRGB(22, 23, 32) })
								createTween(label, 0.14, { TextColor3 = THEME.TextPrimary })
								createTween(rStroke, 0.14, { Transparency = 0.88, Color = THEME.CardStroke })
							end
						end)
						row.MouseLeave:Connect(function()
							if not isSelected then
								updateVisuals(true)
							end
						end)

						dotsBtn.MouseEnter:Connect(function()
							createTween(dotsBtn, 0.12, { TextColor3 = THEME.TextPrimary, BackgroundTransparency = 0.70 })
						end)
						dotsBtn.MouseLeave:Connect(function()
							createTween(dotsBtn, 0.12, { TextColor3 = THEME.TextSecondary, BackgroundTransparency = 1 })
						end)

						local controller = {}

						selectBtn.MouseButton1Click:Connect(function()
							if onSelect then onSelect(controller) end
						end)

						dotsBtn.MouseButton1Click:Connect(function()
							if onAction then
								onAction(controller, dotsBtn)
							elseif onSelect then
								onSelect(controller)
							end
						end)

						if deleteBtn then
							deleteBtn.MouseButton1Click:Connect(function()
								if onDelete then
									onDelete(controller, textValue)
								end
							end)
						end

						if opt.Animated then
							local targetBgTrans = isSelected and 0.15 or 0.50
							local targetStrokeTrans = isSelected and 0 or (THEME.CardStrokeTransparency or 0.95)
							createTween(row, 0.32, { Size = UDim2.new(1, 0, 0, 34) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							createTween(row, 0.24, { BackgroundTransparency = targetBgTrans }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							createTween(rStroke, 0.24, { Transparency = targetStrokeTrans }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							createTween(label, 0.24, { TextTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							createTween(dotsBtn, 0.24, { TextTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							if delIcon then
								createTween(delIcon, 0.24, { ImageTransparency = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							end
						end

						function controller:SetSelected(sel)
							isSelected = (sel == true)
							updateVisuals(true)
						end

						function controller:GetSelected()
							return isSelected
						end

						function controller:SetAction(newType, newText)
						end

						function controller:SetName(newName)
							textValue = newName
							label.Text = newName
						end

						function controller:GetName()
							return textValue
						end

						function controller:Remove(onDone)
							row.ClipsDescendants = true
							createTween(label, 0.14, { TextTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							createTween(rStroke, 0.14, { Transparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							createTween(dotsBtn, 0.14, { TextTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							if delIcon then
								createTween(delIcon, 0.14, { ImageTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							end
							createTween(row, 0.18, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							local tw = createTween(row, 0.28, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
							tw.Completed:Connect(function()
								row:Destroy()
								if onDone then onDone() end
							end)
						end

						controller.Row = row
						controller.Label = label
						controller.DotsBtn = dotsBtn
						controller.DeleteBtn = deleteBtn

						return controller
					end

					CardObj.AddButton = function(self, opt)
						local textValue = opt.Name or "Button"
						local buttonText = opt.Text or "Execute"
						local cornerType = opt.CornerType
						local callback = opt.Callback

						local row = Instance.new("Frame")
						row.Name = textValue .. "Row"
						row.Parent = card
						row.Size = UDim2.new(1, 0, 0, 41)
						row.ZIndex = 6
						applyRowHoverAndCorners(row, cornerType)

						local label = Instance.new("TextLabel")
						label.Name = "RowLabel"
						label.Parent = row
						label.BackgroundTransparency = 1
						label.Size = UDim2.new(1, -125, 1, 0)
						label.Position = UDim2.new(0, 14, 0, 0)
						label.FontFace = FONT_MUSEO_500
						label.Text = textValue
						label.TextColor3 = THEME.TextPrimary
						label.TextSize = 15.5
						label.TextXAlignment = Enum.TextXAlignment.Left
						label.ZIndex = 6

						table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = sName })
						table.insert(cardRows, row)
						refreshCardRowCorners()
					task.defer(rebalanceAllCards)

						local btn = Instance.new("TextButton")
						btn.Name = "ActionBtn"
						btn.Parent = row
						btn.AnchorPoint = Vector2.new(1, 0.5)
						btn.Size = UDim2.new(0, 105, 0, 24)
						btn.Position = UDim2.new(1, -14, 0.5, -0.5)
						btn.BackgroundColor3 = THEME.ValueBg
						btn.BackgroundTransparency = THEME.DropdownTransparency
						btn.BorderSizePixel = 0
						btn.FontFace = FONT_MUSEO_600
						btn.Text = buttonText
						btn.TextColor3 = THEME.TextPrimary
						btn.TextSize = 12.5
						btn.AutoButtonColor = false
						btn.ZIndex = 7

						local btnCorner = Instance.new("UICorner")
						btnCorner.CornerRadius = UDim.new(0, 6)
						btnCorner.Parent = btn

						local btnStroke = Instance.new("UIStroke")
						btnStroke.Parent = btn
						btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						btnStroke.Color = THEME.CardStroke
						btnStroke.Transparency = THEME.ValueStrokeTransparency
						btnStroke.Thickness = 1

						btn.MouseButton1Click:Connect(function()
							createTween(btn, 0.06, { Size = UDim2.new(0, 98, 0, 22) })
							task.delay(0.08, function() createTween(btn, 0.08, { Size = UDim2.new(0, 105, 0, 24) }) end)
							if callback then callback() end
						end)
						return { Row = row, Button = btn }
					end

					CardObj.AddInput = function(self, opt)
						local textValue = opt.Name or "Input"
						local placeholder = opt.Placeholder or "Enter text..."
						local defaultValue = opt.Default or ""
						local cornerType = opt.CornerType
						local callback = opt.Callback

						local row = Instance.new("Frame")
						row.Name = textValue .. "Row"
						row.Parent = card
						row.Size = UDim2.new(1, 0, 0, 41)
						row.ZIndex = 6
						applyRowHoverAndCorners(row, cornerType)

						local label = Instance.new("TextLabel")
						label.Name = "RowLabel"
						label.Parent = row
						label.BackgroundTransparency = 1
						label.Size = UDim2.new(1, -145, 1, 0)
						label.Position = UDim2.new(0, 14, 0, 0)
						label.FontFace = FONT_MUSEO_500
						label.Text = textValue
						label.TextColor3 = THEME.TextPrimary
						label.TextSize = 15.5
						label.TextXAlignment = Enum.TextXAlignment.Left
						label.ZIndex = 6

						table.insert(registeredRows, { Name = textValue, Row = row, Label = label, Card = container, TabName = sName })
						table.insert(cardRows, row)
						refreshCardRowCorners()
					task.defer(rebalanceAllCards)

						local inputBox = Instance.new("Frame")
						inputBox.Name = "InputBox"
						inputBox.Parent = row
						inputBox.AnchorPoint = Vector2.new(1, 0.5)
						inputBox.Size = UDim2.new(0, 124, 0, 24)
						inputBox.Position = UDim2.new(1, -14, 0.5, -0.5)
						inputBox.BackgroundColor3 = THEME.DropdownBg
						inputBox.BackgroundTransparency = THEME.DropdownTransparency
						inputBox.BorderSizePixel = 0
						inputBox.ZIndex = 6

						local inputCorner = Instance.new("UICorner")
						inputCorner.CornerRadius = UDim.new(0, 6)
						inputCorner.Parent = inputBox

						local inputStroke = Instance.new("UIStroke")
						inputStroke.Parent = inputBox
						inputStroke.Color = THEME.CardStroke
						inputStroke.Transparency = THEME.ValueStrokeTransparency
						inputStroke.Thickness = 1

						local textBox = Instance.new("TextBox")
						textBox.Name = "TextBox"
						textBox.Parent = inputBox
						textBox.BackgroundTransparency = 1
						textBox.Size = UDim2.new(1, -12, 1, 0)
						textBox.Position = UDim2.new(0, 6, 0, 0)
						textBox.FontFace = FONT_MUSEO_500
						textBox.Text = defaultValue
						textBox.PlaceholderText = placeholder
						textBox.TextColor3 = THEME.TextPrimary
						textBox.PlaceholderColor3 = THEME.TextMuted
						textBox.TextSize = 12.5
						textBox.ClearTextOnFocus = false
						textBox.TextXAlignment = Enum.TextXAlignment.Left
						textBox.ZIndex = 7

						textBox.FocusLost:Connect(function()
							if callback then callback(textBox.Text) end
						end)

						local controller = {
							Type = "Input",
							Name = textValue,
							Default = defaultValue,
							Get = function() return textBox.Text end,
							Set = function(val, fireCb)
								textBox.Text = tostring(val or "")
								if fireCb ~= false and callback then callback(textBox.Text) end
							end,
							Row = row
						}
						ConfigManager.Register(card, textValue, controller)
						return controller
					end

					CardObj.AddDivider = function(self)
						local holder = Instance.new("Frame")
						holder.Name = "DividerHolder"
						holder.Parent = card
						holder.BackgroundTransparency = 1
						holder.Size = UDim2.new(1, 0, 0, 1)
						holder.ZIndex = 5

						local line = Instance.new("Frame")
						line.Name = "Line"
						line.Parent = holder
						line.AnchorPoint = Vector2.new(0.5, 0.5)
						line.Position = UDim2.new(0.5, 0, 0.5, 0)
						line.Size = UDim2.new(1, -24, 0, 1)
						line.BackgroundColor3 = THEME.Line
						line.BackgroundTransparency = THEME.LineTransparency
						line.BorderSizePixel = 0
						line.ZIndex = 5
						return holder
					end

					function CardObj:AddPlayerPreview(opt)
						opt = opt or {}
						local previewContainer = Instance.new("Frame")
						previewContainer.Name = "PreviewContainer"
						previewContainer.Parent = card
						previewContainer.BackgroundTransparency = 1
						previewContainer.Size = UDim2.new(1, 0, 0, opt.Height or 400)
						previewContainer.ClipsDescendants = false
						previewContainer.ZIndex = 5
						card.ClipsDescendants = false

						local playerViewport = Instance.new("ViewportFrame")
						playerViewport.Name = "PlayerViewport"
						playerViewport.Parent = previewContainer
						playerViewport.BackgroundTransparency = 1
						playerViewport.Size = UDim2.new(1, 0, 1, 0)
						playerViewport.Position = UDim2.new(0, 0, 0, 0)
						playerViewport.AnchorPoint = Vector2.new(0, 0)
						playerViewport.ClipsDescendants = false
						playerViewport.LightColor = Color3.fromRGB(255, 255, 255)
						playerViewport.LightDirection = Vector3.new(0, 1, -1)
						playerViewport.Ambient = Color3.fromRGB(190, 190, 190)
						playerViewport.ZIndex = 6

						local playerCam = Instance.new("Camera")
						playerCam.FieldOfView = 36
						playerCam.Parent = playerViewport
						playerViewport.CurrentCamera = playerCam

						local playerWorldModel = Instance.new("WorldModel")
						playerWorldModel.Name = "WorldModel"
						playerWorldModel.Parent = playerViewport

						local currentYaw = 0
						local currentPitch = 0
						local camDist = opt.CamDistance or 10.5
						local isDraggingModel = false
						local isHoveringPreview = false
						local dragStartPos = Vector2.zero
						local dragStartYaw = 0
						local dragStartPitch = 0
						local lastDragTime = 0
						local activeIdleTrack = nil
					local customTargetSource = opt.Model or opt.Character or opt.Target

						local previewState = {
							Master = opt.Master ~= false,
							Box = opt.Box ~= false,
							BoxColor = opt.BoxColor or Color3.fromRGB(255, 255, 255),
							Health = opt.Health ~= false,
							HealthColors = opt.HealthColors or { Color3.fromRGB(80, 255, 115), Color3.fromRGB(240, 230, 45), Color3.fromRGB(255, 55, 55) },
							HealthPosition = opt.HealthPosition or "Left",
							Name = opt.Name ~= false,
							NameColor = opt.NameColor or Color3.fromRGB(255, 255, 255),
							NameText = opt.NameText or (game:GetService("Players").LocalPlayer and game:GetService("Players").LocalPlayer.DisplayName or "Neverlose"),
							NamePosition = opt.NamePosition or "Top",
							Chams = opt.Chams or "Solid",
							ChamsColor = opt.ChamsColor or Color3.fromRGB(255, 255, 255),
							Glow = opt.Glow or false,
							GlowColor = opt.GlowColor or Color3.fromRGB(200, 205, 215)
						}

						local espOverlay = Instance.new("Frame")
						espOverlay.Name = "EspOverlay"
						espOverlay.Parent = previewContainer
						espOverlay.BackgroundTransparency = 1
						espOverlay.Size = UDim2.new(1, 0, 1, 0)
						espOverlay.Position = UDim2.new(0, 0, 0, 0)
						espOverlay.ZIndex = 10

						local espBox = Instance.new("Frame")
						espBox.Name = "EspBox"
						espBox.Parent = espOverlay
						espBox.AnchorPoint = Vector2.new(0.5, 0.5)
						espBox.Position = UDim2.new(0.5, 0, 0.5, 20)
						espBox.Size = UDim2.new(0, 160, 0, 310)
						espBox.BackgroundTransparency = 1
						espBox.ZIndex = 11

						local espBoxStroke = Instance.new("UIStroke")
						espBoxStroke.Parent = espBox
						espBoxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						espBoxStroke.Color = previewState.BoxColor
						espBoxStroke.Thickness = 1

						local nameLabel = Instance.new("TextLabel")
						nameLabel.Name = "NameLabel"
						nameLabel.Parent = espOverlay
						nameLabel.BackgroundTransparency = 1
						nameLabel.AnchorPoint = Vector2.new(0.5, 1)
						nameLabel.Size = UDim2.new(0, 0, 0, 14)
						nameLabel.AutomaticSize = Enum.AutomaticSize.X
						nameLabel.Position = UDim2.new(0.5, 0, 0.5, -140)
						nameLabel.FontFace = FONT_MUSEO_600
						nameLabel.Text = previewState.NameText
						nameLabel.TextColor3 = previewState.NameColor
						nameLabel.TextSize = 11.5
						nameLabel.TextXAlignment = Enum.TextXAlignment.Center
						nameLabel.ZIndex = 12

						local hpBarContainer = Instance.new("Frame")
						hpBarContainer.Name = "HealthBarContainer"
						hpBarContainer.Parent = espOverlay
						hpBarContainer.AnchorPoint = Vector2.new(1, 0.5)
						hpBarContainer.Position = UDim2.new(0.5, -86, 0.5, 20)
						hpBarContainer.Size = UDim2.new(0, 3, 0, 310)
						hpBarContainer.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
						hpBarContainer.BorderSizePixel = 0
						hpBarContainer.ZIndex = 11

						local hpBarStroke = Instance.new("UIStroke")
						hpBarStroke.Parent = hpBarContainer
						hpBarStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						hpBarStroke.Color = Color3.fromRGB(0, 0, 0)
						hpBarStroke.Thickness = 1

						local hpFill = Instance.new("Frame")
						hpFill.Name = "HealthFill"
						hpFill.Parent = hpBarContainer
						hpFill.AnchorPoint = Vector2.new(0, 1)
						hpFill.Position = UDim2.new(0, 0, 1, 0)
						hpFill.Size = UDim2.new(1, 0, 0.65, 0)
						hpFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						hpFill.BorderSizePixel = 0
						hpFill.ZIndex = 12

						local hpGrad = Instance.new("UIGradient")
						hpGrad.Rotation = 90
						hpGrad.Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0.0, previewState.HealthColors[1] or Color3.fromRGB(80, 255, 115)),
							ColorSequenceKeypoint.new(0.5, previewState.HealthColors[2] or Color3.fromRGB(240, 230, 45)),
							ColorSequenceKeypoint.new(1.0, previewState.HealthColors[3] or Color3.fromRGB(255, 55, 55))
						})
						hpGrad.Parent = hpFill

						local hpNum = Instance.new("TextLabel")
						hpNum.Name = "HealthNumberLabel"
						hpNum.Parent = espOverlay
						hpNum.BackgroundTransparency = 1
						hpNum.FontFace = FONT_MUSEO_700
						hpNum.Text = "65"
						hpNum.TextColor3 = previewState.HealthColors[2] or Color3.fromRGB(240, 230, 45)
						hpNum.TextSize = 9
						hpNum.TextXAlignment = Enum.TextXAlignment.Right
						hpNum.ZIndex = 12

						local function updateEspLayoutPositions()
							local boxW = opt.BoxWidth or 160
							local boxH = opt.BoxHeight or 310
							espBox.Size = UDim2.new(0, boxW, 0, boxH)
							local hw = boxW / 2
							local hh = boxH / 2
							local cy = 20

							if previewState.NamePosition == "Top" then
								nameLabel.AnchorPoint = Vector2.new(0.5, 1)
								nameLabel.Position = UDim2.new(0.5, 0, 0.5, cy - hh - 5)
							elseif previewState.NamePosition == "Bottom" then
								nameLabel.AnchorPoint = Vector2.new(0.5, 0)
								nameLabel.Position = UDim2.new(0.5, 0, 0.5, cy + hh + 5)
							elseif previewState.NamePosition == "Left" then
								nameLabel.AnchorPoint = Vector2.new(1, 0.5)
								nameLabel.Position = UDim2.new(0.5, -hw - 8, 0.5, cy)
							elseif previewState.NamePosition == "Right" then
								nameLabel.AnchorPoint = Vector2.new(0, 0.5)
								nameLabel.Position = UDim2.new(0.5, hw + 8, 0.5, cy)
							end

							if previewState.HealthPosition == "Left" then
								hpBarContainer.AnchorPoint = Vector2.new(1, 0.5)
								hpBarContainer.Position = UDim2.new(0.5, -hw - 6, 0.5, cy)
								hpBarContainer.Size = UDim2.new(0, 3, 0, boxH)
								hpNum.AnchorPoint = Vector2.new(1, 0.5)
								hpNum.Position = UDim2.new(0.5, -hw - 10, 0.5, cy - (boxH * 0.15))
								hpNum.TextXAlignment = Enum.TextXAlignment.Right
							else
								hpBarContainer.AnchorPoint = Vector2.new(0, 0.5)
								hpBarContainer.Position = UDim2.new(0.5, hw + 6, 0.5, cy)
								hpBarContainer.Size = UDim2.new(0, 3, 0, boxH)
								hpNum.AnchorPoint = Vector2.new(0, 0.5)
								hpNum.Position = UDim2.new(0.5, hw + 10, 0.5, cy - (boxH * 0.15))
								hpNum.TextXAlignment = Enum.TextXAlignment.Left
							end
						end

						local function updateCamOrbit()
							local targetPos = Vector3.new(0, 0.16, 0)
							local rotCFrame = CFrame.Angles(0, math.rad(currentYaw), 0) * CFrame.Angles(math.rad(currentPitch), 0, 0)
							local camOffset = rotCFrame:VectorToWorldSpace(Vector3.new(0, 0.35, camDist))
							playerCam.CFrame = CFrame.new(targetPos + camOffset, targetPos)
							updateEspLayoutPositions()
						end

						local dragHitbox = Instance.new("TextButton")
						dragHitbox.Name = "DragHitbox"
						dragHitbox.Parent = previewContainer
						dragHitbox.BackgroundTransparency = 1
						dragHitbox.Size = UDim2.new(1, 0, 1, 0)
						dragHitbox.Position = UDim2.new(0, 0, 0, 0)
						dragHitbox.Text = ""
						dragHitbox.AutoButtonColor = false
						dragHitbox.ZIndex = 7

						dragHitbox.MouseEnter:Connect(function() isHoveringPreview = true end)
						dragHitbox.MouseLeave:Connect(function() isHoveringPreview = false end)

						dragHitbox.InputBegan:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
								isDraggingModel = true
								dragStartPos = Vector2.new(input.Position.X, input.Position.Y)
								dragStartYaw = currentYaw
								dragStartPitch = currentPitch
								lastDragTime = tick()
							end
						end)

						local inputEndedConn = UserInputService.InputEnded:Connect(function(input)
							if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
								if isDraggingModel then
									isDraggingModel = false
									lastDragTime = tick()
								end
							end
						end)

						local inputChangedConn = UserInputService.InputChanged:Connect(function(input)
							if opt.ZoomEnabled and input.UserInputType == Enum.UserInputType.MouseWheel and isHoveringPreview then
								camDist = math.clamp(camDist - (input.Position.Z * 0.8), 4.5, 22.0)
								updateCamOrbit()
							elseif isDraggingModel and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
								local deltaX = input.Position.X - dragStartPos.X
								local deltaY = input.Position.Y - dragStartPos.Y
								currentYaw = dragStartYaw - (deltaX * 0.75)
								currentPitch = math.clamp(dragStartPitch + (deltaY * 0.45), -30, 30)
								lastDragTime = tick()
								updateCamOrbit()
							end
						end)

						local renderConn = RunService.RenderStepped:Connect(function(dt)
							if not isDraggingModel and tick() - lastDragTime > 0.08 then
								if math.abs(currentYaw) > 0.05 or math.abs(currentPitch) > 0.05 then
									local lerpFactor = math.clamp(dt * 7.5, 0, 1)
									currentYaw = currentYaw + (0 - currentYaw) * lerpFactor
									currentPitch = currentPitch + (0 - currentPitch) * lerpFactor
									updateCamOrbit()
								elseif currentYaw ~= 0 or currentPitch ~= 0 then
									currentYaw = 0
									currentPitch = 0
									updateCamOrbit()
								end
							end
						end)

						local draggingEspUI = nil
						local dragIsHealth = false
						local espDragOffset = Vector2.zero

						local hpDragArea = Instance.new("TextButton")
						hpDragArea.Name = "HpDragArea"
						hpDragArea.Parent = hpBarContainer
						hpDragArea.BackgroundTransparency = 1
						hpDragArea.Size = UDim2.new(1, 20, 1, 0)
						hpDragArea.Position = UDim2.new(0.5, 0, 0.5, 0)
						hpDragArea.AnchorPoint = Vector2.new(0.5, 0.5)
						hpDragArea.Text = ""
						hpDragArea.ZIndex = 15

						hpDragArea.InputBegan:Connect(function(input)
							if not previewState.Master then return end
							if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
								draggingEspUI = hpBarContainer
								dragIsHealth = true
								local centerAbsX = hpBarContainer.AbsolutePosition.X + (hpBarContainer.AbsoluteSize.X / 2)
								local centerAbsY = hpBarContainer.AbsolutePosition.Y + (hpBarContainer.AbsoluteSize.Y / 2)
								espDragOffset = Vector2.new(centerAbsX - input.Position.X, centerAbsY - input.Position.Y)
							end
						end)

						local nameDragArea = Instance.new("TextButton")
						nameDragArea.Name = "NameDragArea"
						nameDragArea.Parent = nameLabel
						nameDragArea.BackgroundTransparency = 1
						nameDragArea.Size = UDim2.new(1, 30, 1, 14)
						nameDragArea.Position = UDim2.new(0.5, 0, 0.5, 0)
						nameDragArea.AnchorPoint = Vector2.new(0.5, 0.5)
						nameDragArea.Text = ""
						nameDragArea.ZIndex = 15

						nameDragArea.InputBegan:Connect(function(input)
							if not previewState.Master then return end
							if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
								draggingEspUI = nameLabel
								dragIsHealth = false
								local centerAbsX = nameLabel.AbsolutePosition.X + (nameLabel.AbsoluteSize.X / 2)
								local centerAbsY = nameLabel.AbsolutePosition.Y + (nameLabel.AbsoluteSize.Y / 2)
								espDragOffset = Vector2.new(centerAbsX - input.Position.X, centerAbsY - input.Position.Y)
							end
						end)

						local espDragChangeConn = UserInputService.InputChanged:Connect(function(input)
							if draggingEspUI and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
								local overlayPos = espOverlay.AbsolutePosition
								local mousePos = input.Position
								local localX = (mousePos.X + espDragOffset.X) - overlayPos.X
								local localY = (mousePos.Y + espDragOffset.Y) - overlayPos.Y
								draggingEspUI.AnchorPoint = Vector2.new(0.5, 0.5)
								draggingEspUI.Position = UDim2.new(0, localX, 0, localY)
								if dragIsHealth then hpNum.Visible = false end
							end
						end)

						local espDragEndConn = UserInputService.InputEnded:Connect(function(input)
							if draggingEspUI and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
								local overlayPos = espOverlay.AbsolutePosition
								local mousePos = input.Position
								local localX = (mousePos.X + espDragOffset.X) - overlayPos.X
								local localY = (mousePos.Y + espDragOffset.Y) - overlayPos.Y
								local cx = espOverlay.AbsoluteSize.X / 2
								local cy = espOverlay.AbsoluteSize.Y / 2
								local dx = localX - cx
								local dy = localY - cy
								if dragIsHealth then
									previewState.HealthPosition = (dx > 0) and "Right" or "Left"
								else
									if math.abs(dx) > math.abs(dy) then
										previewState.NamePosition = (dx > 0) and "Right" or "Left"
									else
										previewState.NamePosition = (dy > 0) and "Bottom" or "Top"
									end
								end
								draggingEspUI = nil
								updateEspLayoutPositions()
								hpNum.Visible = previewState.Master and previewState.Health
							end
						end)

						addCleanup(function()
							if inputEndedConn then inputEndedConn:Disconnect() end
							if inputChangedConn then inputChangedConn:Disconnect() end
							if renderConn then renderConn:Disconnect() end
							if espDragChangeConn then espDragChangeConn:Disconnect() end
							if espDragEndConn then espDragEndConn:Disconnect() end
							if activeIdleTrack then pcall(function() activeIdleTrack:Stop(0) activeIdleTrack:Destroy() end) activeIdleTrack = nil end
						end)

						local function applyPreviewChamsAndGlow()
							local clone = playerWorldModel:FindFirstChild("PreviewChar") or playerWorldModel:FindFirstChildWhichIsA("Model")
							if not clone then return end

							local hiddenFolder = playerWorldModel:FindFirstChild("PreviewHiddenObjects")
							if not hiddenFolder then
								hiddenFolder = Instance.new("Folder")
								hiddenFolder.Name = "PreviewHiddenObjects"
								hiddenFolder.Parent = playerWorldModel
							end

							local isSolid = previewState.Master and (previewState.Chams == "Solid")
							local isGlowChams = previewState.Master and (previewState.Chams == "Glow")
							local isChamActive = isSolid or isGlowChams

							for _, part in ipairs(clone:GetDescendants()) do
								if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
									if not part:GetAttribute("OrigColor") then
										part:SetAttribute("OrigColor", part.Color)
										part:SetAttribute("OrigMaterial", part.Material.Name)
										if part:IsA("MeshPart") then
											part:SetAttribute("OrigTex", part.TextureID)
										end
									end
									if isChamActive then
										part.Color = previewState.ChamsColor
										part.Material = isGlowChams and Enum.Material.ForceField or Enum.Material.SmoothPlastic
										if part:IsA("MeshPart") then part.TextureID = "" end
									else
										local origColor = part:GetAttribute("OrigColor")
										local origMat = part:GetAttribute("OrigMaterial")
										if origColor then part.Color = origColor end
										if origMat and Enum.Material[origMat] then part.Material = Enum.Material[origMat] end
										if part:IsA("MeshPart") then
											local origTex = part:GetAttribute("OrigTex")
											if origTex then part.TextureID = origTex end
										end
									end
								elseif part:IsA("SpecialMesh") then
									if not part:GetAttribute("OrigTex") then
										part:SetAttribute("OrigTex", part.TextureId)
									end
									if isChamActive then
										part.TextureId = ""
									else
										local origTex = part:GetAttribute("OrigTex")
										if origTex then part.TextureId = origTex end
									end
								elseif part:IsA("Decal") and part.Name ~= "face" then
									if not part:GetAttribute("OrigTex") then
										part:SetAttribute("OrigTex", part.Texture)
									end
									if isChamActive then
										part.Texture = ""
									else
										local origTex = part:GetAttribute("OrigTex")
										if origTex then part.Texture = origTex end
									end
								elseif part:IsA("SurfaceAppearance") then
									if not part:GetAttribute("OrigParentName") and part.Parent then
										part:SetAttribute("OrigParentName", part.Parent.Name)
									end
									if isChamActive then
										part.Parent = hiddenFolder
									end
								elseif part:IsA("Shirt") or part:IsA("Pants") or part:IsA("ShirtGraphic") or part:IsA("CharacterMesh") then
									if isChamActive then
										part.Parent = hiddenFolder
									end
								end
							end

							if not isChamActive then
								for _, item in ipairs(hiddenFolder:GetChildren()) do
									if item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") or item:IsA("CharacterMesh") then
										item.Parent = clone
									elseif item:IsA("SurfaceAppearance") then
										local targetName = item:GetAttribute("OrigParentName")
										local target = nil
										if targetName then
											for _, p in ipairs(clone:GetDescendants()) do
												if p:IsA("MeshPart") and p.Name == targetName then
													target = p
													break
												end
											end
										end
										if target then
											item.Parent = target
										else
											local firstMesh = clone:FindFirstChildWhichIsA("MeshPart", true)
											if firstMesh then item.Parent = firstMesh end
										end
									end
								end
							end

							local glowClone = playerWorldModel:FindFirstChild("GlowClone")
							if previewState.Master and previewState.Glow then
								if not glowClone then
									glowClone = clone:Clone()
									glowClone.Name = "GlowClone"
									local hf = glowClone:FindFirstChild("HiddenObjects")
									if hf then hf:Destroy() end
									for _, v in ipairs(glowClone:GetDescendants()) do
										if v:IsA("Decal") or v:IsA("Texture") or v:IsA("Shirt") or v:IsA("Pants") or v:IsA("ShirtGraphic") or v:IsA("CharacterMesh") then
											v:Destroy()
										elseif v:IsA("BasePart") then
											if v.Name ~= "HumanoidRootPart" then
												v.Size = v.Size + Vector3.new(0.08, 0.08, 0.08)
												v.Material = Enum.Material.ForceField
											else
												v.Transparency = 1
											end
											if v:IsA("MeshPart") then v.TextureID = "" end
										end
									end
									glowClone.Parent = playerWorldModel
								end
								for _, v in ipairs(glowClone:GetDescendants()) do
									if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then
										v.Color = previewState.GlowColor
										v.Material = Enum.Material.ForceField
									end
								end
							else
								if glowClone then glowClone:Destroy() end
							end
						end

						local function updateAllPreview()
							applyPreviewChamsAndGlow()
							espOverlay.Visible = previewState.Master
							espBox.Visible = previewState.Master and previewState.Box
							espBoxStroke.Color = previewState.BoxColor
							hpBarContainer.Visible = previewState.Master and previewState.Health
							hpNum.Visible = previewState.Master and previewState.Health
							nameLabel.Visible = previewState.Master and previewState.Name
							nameLabel.TextColor3 = previewState.NameColor
							nameLabel.Text = previewState.NameText
							hpGrad.Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0.0, previewState.HealthColors[1] or Color3.fromRGB(80, 255, 115)),
								ColorSequenceKeypoint.new(0.5, previewState.HealthColors[2] or Color3.fromRGB(240, 230, 45)),
								ColorSequenceKeypoint.new(1.0, previewState.HealthColors[3] or Color3.fromRGB(255, 55, 55))
							})
							updateEspLayoutPositions()
						end

						local function resolveTargetModel()
						if typeof(customTargetSource) == "Instance" then
							if customTargetSource:IsA("Player") then
								return customTargetSource.Character or customTargetSource.CharacterAdded:Wait()
							elseif customTargetSource:IsA("Model") then
								return customTargetSource
							end
						elseif typeof(customTargetSource) == "function" then
							local res = customTargetSource()
							if typeof(res) == "Instance" then
								if res:IsA("Player") then return res.Character or res.CharacterAdded:Wait() end
								if res:IsA("Model") then return res end
							end
						end
						local lp = game:GetService("Players").LocalPlayer
						return lp and (lp.Character or lp.CharacterAdded:Wait())
					end

					local function createFallbackDummy()
							local dummy = Instance.new("Model")
							dummy.Name = "PreviewChar"

							local function makePart(name, size, cf, color)
								local p = Instance.new("Part")
								p.Name = name
								p.Size = size
								p.CFrame = cf
								p.Color = color or Color3.fromRGB(235, 195, 165)
								p.Material = Enum.Material.SmoothPlastic
								p.Anchored = true
								p.CanCollide = false
								p.CastShadow = false
								p:SetAttribute("OrigColor", p.Color)
								p:SetAttribute("OrigMaterial", "SmoothPlastic")
								p.Parent = dummy
								return p
							end

							local defaultSkin = Color3.fromRGB(235, 195, 165)
							local shirtColor = Color3.fromRGB(45, 52, 68)
							local pantsColor = Color3.fromRGB(30, 35, 45)

							makePart("Head", Vector3.new(1.1, 1.1, 1.1), CFrame.new(0, 1.5, 0), defaultSkin)
							makePart("Torso", Vector3.new(2, 2, 1), CFrame.new(0, 0, 0), shirtColor)
							makePart("LeftArm", Vector3.new(1, 2, 1), CFrame.new(-1.5, 0, 0) * CFrame.Angles(0, 0, math.rad(10)), shirtColor)
							makePart("RightArm", Vector3.new(1, 2, 1), CFrame.new(1.5, 0, 0) * CFrame.Angles(0, 0, math.rad(-10)), shirtColor)
							makePart("LeftLeg", Vector3.new(1, 2, 1), CFrame.new(-0.5, -2, 0), pantsColor)
							makePart("RightLeg", Vector3.new(1, 2, 1), CFrame.new(0.5, -2, 0), pantsColor)

							dummy.Parent = playerWorldModel
						end

						local function updateLocalPlayerPreview()
							if activeIdleTrack then
								pcall(function() activeIdleTrack:Stop(0) activeIdleTrack:Destroy() end)
								activeIdleTrack = nil
							end
							playerWorldModel:ClearAllChildren()
							local char = resolveTargetModel()
							local rendered = false

							if char then
								char.Archivable = true
								for _, child in ipairs(char:GetDescendants()) do
									pcall(function() child.Archivable = true end)
								end
								local clone = char:Clone()
								char.Archivable = false

								if clone then
									local root = clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChild("Torso") or clone:FindFirstChild("UpperTorso")
									local cloneHum = clone:FindFirstChildOfClass("Humanoid")
									if root and cloneHum then
										clone.Name = "PreviewChar"
										clone.PrimaryPart = root
										cloneHum.BreakJointsOnDeath = false
										cloneHum.RequiresNeck = false
										cloneHum.PlatformStand = true
										cloneHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

										for _, obj in ipairs(clone:GetDescendants()) do
											if obj:IsA("Script") or obj:IsA("LocalScript") or obj:IsA("Sound") or obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("AudioPlayer") or obj:IsA("AudioEmitter") or obj:IsA("Wire") then
												obj:Destroy()
											elseif obj:IsA("BasePart") then
												obj.CanCollide = false
												obj.CastShadow = false
												obj:SetAttribute("OrigColor", obj.Color)
												obj:SetAttribute("OrigMaterial", obj.Material.Name)
												if obj == root or obj.Name == "HumanoidRootPart" then
													obj.Anchored = true
													obj.Transparency = 1
												else
													obj.Anchored = false
												end
											elseif obj:IsA("MeshPart") then
												obj:SetAttribute("OrigTex", obj.TextureID)
											elseif obj:IsA("SpecialMesh") then
												obj:SetAttribute("OrigTex", obj.TextureId)
											elseif obj:IsA("Decal") and obj.Name ~= "face" then
												obj:SetAttribute("OrigTex", obj.Texture)
											end
										end

										for _, child in ipairs(char:GetChildren()) do
											if child:IsA("ObjectValue") and child.Value and (child.Value:IsA("Model") or child.Value:IsA("BasePart") or child.Value:IsA("Folder") or child.Value:IsA("Accessory")) then
												local srcModel = child.Value
												srcModel.Archivable = true
												for _, d in ipairs(srcModel:GetDescendants()) do pcall(function() d.Archivable = true end) end
												local armorClone = srcModel:Clone()
												if armorClone then
													armorClone.Name = child.Name .. "_Equipped"
													armorClone.Parent = clone

													local targetLimbName = nil
													for _, j in ipairs(srcModel:GetDescendants()) do
														if j:IsA("WeldConstraint") or j:IsA("Weld") or j:IsA("Motor6D") then
															if j.Part0 and j.Part0:IsDescendantOf(char) then
																targetLimbName = j.Part0.Name break
															elseif j.Part1 and j.Part1:IsDescendantOf(char) then
																targetLimbName = j.Part1.Name break
															end
														end
													end
													if not targetLimbName then
														local valName = child.Value.Name:lower()
														local keyName = child.Name:lower()
														if keyName:find("helmet") or valName:find("head") or keyName:find("head") then
															targetLimbName = "Head"
														elseif keyName:find("lowertorso") or valName:find("lowertorso") or keyName:find("lower torso") then
															targetLimbName = "LowerTorso"
														elseif keyName:find("torso") or valName:find("torso") then
															targetLimbName = "UpperTorso"
														elseif keyName:find("left lower leg") or valName:find("left lower leg") then
															targetLimbName = "LeftLowerLeg"
														elseif keyName:find("right lower leg") or valName:find("right lower leg") then
															targetLimbName = "RightLowerLeg"
														elseif keyName:find("right upper leg") or valName:find("right upper leg") then
															targetLimbName = "RightUpperLeg"
														else
															targetLimbName = "UpperTorso"
														end
													end

													local targetLimb = clone:FindFirstChild(targetLimbName) or clone:FindFirstChild("UpperTorso") or clone:FindFirstChild("Head")
													local origLimb = char:FindFirstChild(targetLimbName) or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Head")
													local armorHandle = armorClone:FindFirstChild("Handle") or armorClone:FindFirstChildWhichIsA("BasePart")
													local origArmorHandle = srcModel:FindFirstChild("Handle") or srcModel:FindFirstChildWhichIsA("BasePart")

													for _, p in ipairs(armorClone:GetDescendants()) do
														if p:IsA("Script") or p:IsA("LocalScript") or p:IsA("Sound") or p:IsA("ParticleEmitter") then
															p:Destroy()
														elseif p:IsA("BasePart") then
															p.CanCollide = false
															p.CastShadow = false
															p.Anchored = false
															p:SetAttribute("OrigColor", p.Color)
															p:SetAttribute("OrigMaterial", p.Material.Name)
														elseif p:IsA("MeshPart") then
															p:SetAttribute("OrigTex", p.TextureID)
														elseif p:IsA("SpecialMesh") then
															p:SetAttribute("OrigTex", p.TextureId)
														elseif p:IsA("Decal") then
															p:SetAttribute("OrigTex", p.Texture)
														end
													end

													for _, j in ipairs(armorClone:GetDescendants()) do
														if j:IsA("WeldConstraint") then j:Destroy() end
													end

													if armorHandle and targetLimb and origLimb and origArmorHandle then
														local relCF = origLimb.CFrame:ToObjectSpace(origArmorHandle.CFrame)
														local mainWeld = Instance.new("Weld")
														mainWeld.Name = "NL_ArmorMainWeld"
														mainWeld.Part0 = targetLimb
														mainWeld.Part1 = armorHandle
														mainWeld.C0 = relCF
														mainWeld.C1 = CFrame.new()
														mainWeld.Parent = armorHandle
													end

													for _, p in ipairs(armorClone:GetDescendants()) do
														if p:IsA("BasePart") and p ~= armorHandle and armorHandle and origArmorHandle then
															local origP = srcModel:FindFirstChild(p.Name, true) or p
															if origP and origP:IsA("BasePart") then
																local relCF = origArmorHandle.CFrame:ToObjectSpace(origP.CFrame)
																local subWeld = Instance.new("Weld")
																subWeld.Name = "NL_ArmorSubWeld"
																subWeld.Part0 = armorHandle
																subWeld.Part1 = p
																subWeld.C0 = relCF
																subWeld.C1 = CFrame.new()
																subWeld.Parent = p
															end
														end
													end
												end
											end
										end

										for _, tool in ipairs(clone:GetChildren()) do
											if tool:IsA("Tool") then
												local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
												local rightHand = clone:FindFirstChild("RightHand") or clone:FindFirstChild("Right Arm")
												local origHand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
												local origTool = char:FindFirstChild(tool.Name)
												local origHandle = origTool and (origTool:FindFirstChild("Handle") or origTool:FindFirstChildWhichIsA("BasePart"))
												local origGrip = (origHand and origHand:FindFirstChild("RightGrip")) or (char:FindFirstChild("Right Arm") and char["Right Arm"]:FindFirstChild("RightGrip"))

												for _, j in ipairs(tool:GetDescendants()) do
													if j:IsA("WeldConstraint") then j:Destroy() end
												end

												if handle and rightHand and origHand and origHandle then
													local toolGripWeld = rightHand:FindFirstChild("RightGrip") or Instance.new("Weld")
													toolGripWeld.Name = "RightGrip"
													toolGripWeld.Part0 = rightHand
													toolGripWeld.Part1 = handle
													if origGrip and origGrip:IsA("Weld") then
														toolGripWeld.C0 = origGrip.C0
														toolGripWeld.C1 = origGrip.C1
													else
														toolGripWeld.C0 = origHand.CFrame:ToObjectSpace(origHandle.CFrame)
														toolGripWeld.C1 = CFrame.new()
													end
													toolGripWeld.Parent = rightHand
												end

												for _, part in ipairs(tool:GetDescendants()) do
													if part:IsA("BasePart") and handle and part ~= handle and origHandle then
														local origPartInGame = origTool and origTool:FindFirstChild(part.Name, true)
														if origPartInGame and origPartInGame:IsA("BasePart") then
															local relCF = origHandle.CFrame:ToObjectSpace(origPartInGame.CFrame)
															local toolWeld = Instance.new("Weld")
															toolWeld.Name = "NL_ToolPartWeld"
															toolWeld.Part0 = handle
															toolWeld.Part1 = part
															toolWeld.C0 = relCF
															toolWeld.C1 = CFrame.new()
															toolWeld.Parent = part
														end
													end
												end
											end
										end

										local boundCF, boundSize = clone:GetBoundingBox()
									if boundSize then
										local maxDim = math.max(boundSize.Y, boundSize.X * 0.85, boundSize.Z * 0.85)
										baseCamDist = math.clamp(maxDim * 1.75, 4.2, 40.0)
										if camDist == 10.5 or not opt.CamDistance then
											camDist = baseCamDist
										end
										local curPivot = clone:GetPivot()
										local offsetFromPivot = curPivot:PointToObjectSpace(boundCF.Position)
										clone:PivotTo(CFrame.new(-offsetFromPivot.X, -offsetFromPivot.Y, -offsetFromPivot.Z) * CFrame.Angles(0, math.rad(180), 0))
									else
										clone:PivotTo(CFrame.new(0, -0.4, 0) * CFrame.Angles(0, math.rad(180), 0))
									end
										clone.Parent = playerWorldModel

										local animator = cloneHum:FindFirstChildOfClass("Animator")
										if not animator then
											animator = Instance.new("Animator")
											animator.Parent = cloneHum
										end

										local isHoldingTool = char:FindFirstChildWhichIsA("Tool") ~= nil
										local idleId = ""

										if isHoldingTool then
											local charAnimator = char:FindFirstChildOfClass("Humanoid") and char.Humanoid:FindFirstChildOfClass("Animator")
											if charAnimator then
												for _, trk in ipairs(charAnimator:GetPlayingAnimationTracks()) do
													if trk.Animation and trk.Animation.AnimationId ~= "" and trk.IsPlaying then
														local animName = (trk.Name or ""):lower()
														local isMovement = animName:find("run") or animName:find("walk") or animName:find("jump") or animName:find("fall") or animName:find("sprint") or animName:find("swim") or animName:find("climb")
														if not isMovement then
															idleId = trk.Animation.AnimationId
															break
														end
													end
												end
											end

											if idleId == "" then
												local tool = char:FindFirstChildWhichIsA("Tool")
												if tool then
													local toolAnim = tool:FindFirstChild("Idle") or tool:FindFirstChild("Hold") or tool:FindFirstChild("Equip") or tool:FindFirstChildWhichIsA("Animation")
													if toolAnim and toolAnim:IsA("Animation") and toolAnim.AnimationId ~= "" then
														idleId = toolAnim.AnimationId
													end
												end
											end
										end

										if idleId == "" then
											local animateScript = char:FindFirstChild("Animate")
											if animateScript and animateScript:FindFirstChild("idle") then
												for _, child in ipairs(animateScript.idle:GetChildren()) do
													if child:IsA("Animation") and child.AnimationId ~= "" then
														idleId = child.AnimationId
														break
													elseif child:FindFirstChildWhichIsA("Animation") then
														local subAnim = child:FindFirstChildWhichIsA("Animation")
														if subAnim.AnimationId ~= "" then
															idleId = subAnim.AnimationId
															break
														end
													end
												end
											end
										end

										if idleId == "" then
											idleId = (cloneHum.RigType == Enum.HumanoidRigType.R15) and "http://www.roblox.com/asset/?id=507766388" or "http://www.roblox.com/asset/?id=180435571"
										end

										local anim = Instance.new("Animation")
										anim.AnimationId = idleId
										local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
										if ok and track then
											activeIdleTrack = track
											track.Priority = Enum.AnimationPriority.Action4
											track.Looped = true
											track:Play()
										end

										rendered = true
									end
								end
							end

							if not rendered then
								createFallbackDummy()
							end

							updateCamOrbit()
							updateAllPreview()
						end

						task.spawn(function() pcall(updateLocalPlayerPreview) end)

												local function onPreviewBecameVisible()
							task.delay(0.04, function()
								if previewContainer and previewContainer:IsDescendantOf(game) then
									pcall(updateLocalPlayerPreview)
								end
							end)
						end

						if tabScroll then
							tabScroll:GetPropertyChangedSignal("Visible"):Connect(function()
								if tabScroll.Visible then onPreviewBecameVisible() end
							end)
						end
						if cardFrame then
							cardFrame:GetPropertyChangedSignal("Visible"):Connect(function()
								if cardFrame.Visible then onPreviewBecameVisible() end
							end)
						end
						table.insert(previewRefreshCallbacks, function()
							if (not tabScroll or tabScroll.Visible) and (not cardFrame or cardFrame.Visible) then
								onPreviewBecameVisible()
							end
						end)

						local localPlayer = game:GetService("Players").LocalPlayer
						if localPlayer then
							local charAddedConn = localPlayer.CharacterAdded:Connect(function()
								task.wait(0.5)
								pcall(updateLocalPlayerPreview)
							end)
							addCleanup(function() if charAddedConn then charAddedConn:Disconnect() end end)
						end

						local controller = {
							Type = "PlayerPreview",
							Container = previewContainer,
							SetModel = function(self, modelOrPlayer)
								customTargetSource = modelOrPlayer
								updateLocalPlayerPreview()
								return self
							end,
							SetTarget = function(self, modelOrPlayer)
								return self:SetModel(modelOrPlayer)
							end,
							GetModel = function(self)
								return playerWorldModel:FindFirstChild("PreviewChar") or playerWorldModel:FindFirstChildWhichIsA("Model")
							end,
							SetMaster = function(self, val) previewState.Master = val updateAllPreview() return self end,
							SetBox = function(self, val, col) previewState.Box = val if col then previewState.BoxColor = col end updateAllPreview() return self end,
							SetHealth = function(self, val, cols, pos) previewState.Health = val if cols then previewState.HealthColors = cols end if pos then previewState.HealthPosition = pos end updateAllPreview() return self end,
							SetName = function(self, val, col, txt, pos) previewState.Name = val if col then previewState.NameColor = col end if txt then previewState.NameText = txt end if pos then previewState.NamePosition = pos end updateAllPreview() return self end,
							SetChams = function(self, mode, col) previewState.Chams = mode if col then previewState.ChamsColor = col end updateAllPreview() return self end,
							SetGlow = function(self, val, col) previewState.Glow = val if col then previewState.GlowColor = col end updateAllPreview() return self end,
							Update = function(self) updateAllPreview() return self end,
						}

						return controller
					end

					return CardObj
				end

				subTabObjects[sName] = SubTabObj
			end

			function SubMenuObj:GetTab(tabName)
				return subTabObjects[tabName]
			end

			return SubMenuObj
		end

		return CategoryObj
	end

	table.insert(Neverlose.Windows, WindowObj)
	do
		local themeSnapshot = {}
		for themeKey, themeValue in pairs(THEME) do
			if typeof(themeValue) == "Color3" then
				themeSnapshot[themeKey] = themeValue
			end
		end

		local function remapThemeColor(oldColor, newColor)
			if oldColor == newColor then
				return
			end
			for _, descendant in ipairs(parentTarget:GetDescendants()) do
				if descendant:IsA("UIStroke") then
					if descendant.Color == oldColor then
						descendant.Color = newColor
					end
				elseif descendant:IsA("ImageLabel") then
					if descendant.ImageColor3 == oldColor then
						descendant.ImageColor3 = newColor
					end
					if descendant.BackgroundColor3 == oldColor then
						descendant.BackgroundColor3 = newColor
					end
				elseif descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
					if descendant.TextColor3 == oldColor then
						descendant.TextColor3 = newColor
					end
					if descendant.BackgroundColor3 == oldColor then
						descendant.BackgroundColor3 = newColor
					end
				elseif descendant:IsA("Frame") then
					if descendant.BackgroundColor3 == oldColor then
						descendant.BackgroundColor3 = newColor
					end
				end
			end
		end

		OrbButton = Instance.new("TextButton")
		OrbButton.Name = "MontereyOrb"
		OrbButton.Parent = ScreenGui
		OrbButton.AnchorPoint = Vector2.new(0.5, 0)
		OrbButton.Position = UDim2.new(0.5, 0, 0, 10)
		OrbButton.Size = UDim2.new(0, 44, 0, 44)
		OrbButton.BackgroundColor3 = THEME.ButtonActive
		OrbButton.BorderSizePixel = 0
		OrbButton.AutoButtonColor = false
		OrbButton.Text = ""
		OrbButton.Visible = false
		OrbButton.ZIndex = 40
		local orbCorner = Instance.new("UICorner")
		orbCorner.CornerRadius = UDim.new(1, 0)
		orbCorner.Parent = OrbButton
		local orbStroke = Instance.new("UIStroke")
		orbStroke.Color = THEME.Accent
		orbStroke.Transparency = 0.25
		orbStroke.Thickness = 1.5
		orbStroke.Parent = OrbButton
		local orbLogo = Instance.new("ImageLabel")
		orbLogo.Name = "Logo"
		orbLogo.Parent = OrbButton
		orbLogo.BackgroundTransparency = 1
		orbLogo.Size = UDim2.new(0, 22, 0, 22)
		orbLogo.Position = UDim2.new(0.5, -11, 0.5, -11)
		orbLogo.Image = logoAsset
		orbLogo.ScaleType = Enum.ScaleType.Fit
		orbLogo.ZIndex = 41
		registerAccentRefresher(function()
			orbStroke.Color = THEME.Accent
		end)

		local orbDragMoved = 0
		OrbButton.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			orbDragMoved = 0
			local orbStartPos = input.Position
			local orbBasePos = OrbButton.Position
			local orbMoveConn = UserInputService.InputChanged:Connect(function(chInput)
				if chInput.UserInputType ~= Enum.UserInputType.MouseMovement and chInput.UserInputType ~= Enum.UserInputType.Touch then
					return
				end
				local delta = chInput.Position - orbStartPos
				orbDragMoved = math.max(orbDragMoved, math.abs(delta.X) + math.abs(delta.Y))
				OrbButton.Position = UDim2.new(orbBasePos.X.Scale, orbBasePos.X.Offset + delta.X, orbBasePos.Y.Scale, orbBasePos.Y.Offset + delta.Y)
			end)
			local orbEndConn
			orbEndConn = UserInputService.InputEnded:Connect(function(endInput)
				if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
					orbMoveConn:Disconnect()
					orbEndConn:Disconnect()
				end
			end)
		end)
		OrbButton.MouseButton1Click:Connect(function()
			if orbDragMoved > 6 then
				orbDragMoved = 0
				return
			end
			pcall(function()
				ToggleUI()
			end)
		end)

		local systemCategory = WindowObj:CreateCategory("SYSTEM")
		local systemTab = systemCategory:CreateTab({ Name = "Settings", Icon = 80758916183665 })
		settingsTabButton = buttons[#buttons]
		settingsWrapper = PagesHolder:FindFirstChild("SettingsWrapper")
		local systemHolder = Sidebar:FindFirstChild("SYSTEMSection")
		if systemHolder then
			systemHolder.LayoutOrder = 9997
		end
		if settingsTabButton then
			settingsTabButton.LayoutOrder = 9998
		end

		local themeCard = systemTab:CreateCard({ Title = "Theme", Column = 1 })
		local function addThemePicker(pickerName, roleKey)
			themeCard:AddColorPicker({
				Name = pickerName,
				Default = true,
				DefaultColor = THEME[roleKey],
				Callback = function(pickerState, pickerColor)
					local newColor = typeof(pickerColor) == "Color3" and pickerColor or nil
					if not newColor then
						return
					end
					local oldColor = THEME[roleKey]
					THEME[roleKey] = newColor
					remapThemeColor(oldColor, newColor)
					if roleKey == "Accent" then
						THEME.ToggleActive = newColor
						THEME.SliderFill = newColor
						refreshAccentTheme()
					end
				end
			})
		end
		addThemePicker("Accent", "Accent")
		addThemePicker("Background", "MainBg")
		addThemePicker("Panels", "RightBg")
		addThemePicker("Cards", "CardBg")
		addThemePicker("Strokes", "CardStroke")
		addThemePicker("Text", "TextPrimary")

		local interfaceCard = systemTab:CreateCard({ Title = "Interface", Column = 2 })
		interfaceCard:AddToggle({
			Name = "Watermark",
			Default = true,
			Callback = function(state)
				pcall(function()
					if Neverlose.WatermarkInstance and Neverlose.WatermarkInstance.Gui then
						Neverlose.WatermarkInstance.Gui.Visible = (state == true)
					end
				end)
			end
		})
		interfaceCard:AddSlider({
			Name = "UI Scale",
			Min = 50,
			Max = 150,
			Step = 25,
			Default = 100,
			Suffix = "%",
			Callback = function(scaleValue)
				if selectScaleOption then
					selectScaleOption(math.floor(scaleValue) .. "%")
				end
			end
		})
		interfaceCard:AddToggle({
			Name = "Round Button",
			Default = true,
			Callback = function(state)
				orbEnabled = (state == true)
				if OrbButton then
					OrbButton.Visible = orbEnabled and (globalEnv.NeverloseIsOpen ~= true)
				end
			end
		})
		interfaceCard:AddButton({
			Name = "Watermark Position",
			Text = "Reset",
			Callback = function()
				pcall(function()
					if Neverlose.WatermarkInstance and Neverlose.WatermarkInstance.ResetPosition then
						Neverlose.WatermarkInstance:ResetPosition()
					end
				end)
			end
		})
		interfaceCard:AddButton({
			Name = "Reset Theme",
			Text = "Reset",
			Callback = function()
				for roleKey, defaultColor in pairs(themeSnapshot) do
					local currentColor = THEME[roleKey]
					if typeof(currentColor) == "Color3" and currentColor ~= defaultColor then
						THEME[roleKey] = defaultColor
						remapThemeColor(currentColor, defaultColor)
					end
				end
				refreshAccentTheme()
			end
		})
	end

	return WindowObj
end

function Neverlose:Destroy()
	if globalEnv.NeverloseCleanups then
		for _, fn in ipairs(globalEnv.NeverloseCleanups) do
			pcall(fn)
		end
		globalEnv.NeverloseCleanups = {}
	end
	for _, win in ipairs(self.Windows) do
		pcall(function() win:Destroy() end)
	end
	self.Windows = {}
end

return Neverlose
