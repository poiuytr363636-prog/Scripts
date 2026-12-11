local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")

local Library = {}

local SCALE           = 1.0
local TITLE           = "NERESTPC FREE"
local TOGGLE_KEY      = Enum.KeyCode.RightShift
local CUSTOM_FONT_ID  = ""
local START_POSITION  = UDim2.fromOffset(80, 80)

local view = { uiOpen = false }
local is_native_ui_open = function()
    return false
end
local register_rt_cleanup = function() end

local cachedGuiInset = GuiService:GetGuiInset()
local function getPointerPos(input)
    if input and input.UserInputType == Enum.UserInputType.Touch then
        return Vector2.new(input.Position.X + cachedGuiInset.X, input.Position.Y + cachedGuiInset.Y)
    end
    return UserInputService:GetMouseLocation()
end

local ACCENT_PRESETS = {
    Midnight = {
        bg          = Color3.fromRGB(15, 16, 18),
        popupBg     = Color3.fromRGB(22, 30, 44),
        stroke      = Color3.fromRGB(52, 56, 66),
        titleBar    = Color3.fromRGB(41, 74, 122),
        tabActive   = Color3.fromRGB(51, 105, 173),
        tabInactive = Color3.fromRGB(32, 54, 86),
        tabHover    = Color3.fromRGB(44, 78, 124),
        underline   = Color3.fromRGB(51, 105, 173),
        header      = Color3.fromRGB(38, 66, 106),
        headerHover = Color3.fromRGB(48, 84, 134),
        widget      = Color3.fromRGB(31, 49, 75),
        widgetHover = Color3.fromRGB(42, 66, 100),
        checkbox    = Color3.fromRGB(31, 49, 75),
        checkboxHov = Color3.fromRGB(42, 66, 100),
        check       = Color3.fromRGB(66, 150, 250),
        knob        = Color3.fromRGB(62, 138, 234),
        ddButton    = Color3.fromRGB(45, 86, 142),
    },
    Ocean = {
        bg          = Color3.fromRGB(13, 18, 22),
        popupBg     = Color3.fromRGB(18, 34, 42),
        stroke      = Color3.fromRGB(42, 68, 80),
        titleBar    = Color3.fromRGB(26, 92, 112),
        tabActive   = Color3.fromRGB(34, 132, 158),
        tabInactive = Color3.fromRGB(24, 68, 84),
        tabHover    = Color3.fromRGB(32, 102, 124),
        underline   = Color3.fromRGB(34, 132, 158),
        header      = Color3.fromRGB(28, 84, 102),
        headerHover = Color3.fromRGB(36, 108, 130),
        widget      = Color3.fromRGB(26, 58, 70),
        widgetHover = Color3.fromRGB(36, 78, 92),
        checkbox    = Color3.fromRGB(26, 58, 70),
        checkboxHov = Color3.fromRGB(36, 78, 92),
        check       = Color3.fromRGB(56, 198, 224),
        knob        = Color3.fromRGB(52, 180, 206),
        ddButton    = Color3.fromRGB(32, 102, 124),
    },
    Crimson = {
        bg          = Color3.fromRGB(18, 14, 16),
        popupBg     = Color3.fromRGB(34, 20, 24),
        stroke      = Color3.fromRGB(76, 48, 54),
        titleBar    = Color3.fromRGB(122, 34, 46),
        tabActive   = Color3.fromRGB(166, 46, 62),
        tabInactive = Color3.fromRGB(76, 26, 34),
        tabHover    = Color3.fromRGB(110, 36, 46),
        underline   = Color3.fromRGB(166, 46, 62),
        header      = Color3.fromRGB(98, 30, 40),
        headerHover = Color3.fromRGB(128, 40, 52),
        widget      = Color3.fromRGB(68, 26, 34),
        widgetHover = Color3.fromRGB(92, 36, 46),
        checkbox    = Color3.fromRGB(68, 26, 34),
        checkboxHov = Color3.fromRGB(92, 36, 46),
        check       = Color3.fromRGB(235, 74, 94),
        knob        = Color3.fromRGB(216, 68, 88),
        ddButton    = Color3.fromRGB(132, 40, 54),
    },
    Emerald = {
        bg          = Color3.fromRGB(14, 18, 16),
        popupBg     = Color3.fromRGB(18, 34, 26),
        stroke      = Color3.fromRGB(44, 72, 58),
        titleBar    = Color3.fromRGB(26, 98, 62),
        tabActive   = Color3.fromRGB(36, 138, 86),
        tabInactive = Color3.fromRGB(22, 66, 44),
        tabHover    = Color3.fromRGB(32, 94, 62),
        underline   = Color3.fromRGB(36, 138, 86),
        header      = Color3.fromRGB(26, 84, 54),
        headerHover = Color3.fromRGB(36, 112, 72),
        widget      = Color3.fromRGB(24, 58, 42),
        widgetHover = Color3.fromRGB(34, 80, 58),
        checkbox    = Color3.fromRGB(24, 58, 42),
        checkboxHov = Color3.fromRGB(34, 80, 58),
        check       = Color3.fromRGB(62, 214, 134),
        knob        = Color3.fromRGB(54, 192, 120),
        ddButton    = Color3.fromRGB(32, 108, 70),
    },
    Amethyst = {
        bg          = Color3.fromRGB(16, 14, 20),
        popupBg     = Color3.fromRGB(28, 22, 42),
        stroke      = Color3.fromRGB(64, 52, 84),
        titleBar    = Color3.fromRGB(86, 46, 136),
        tabActive   = Color3.fromRGB(118, 64, 182),
        tabInactive = Color3.fromRGB(56, 32, 88),
        tabHover    = Color3.fromRGB(80, 44, 124),
        underline   = Color3.fromRGB(118, 64, 182),
        header      = Color3.fromRGB(72, 40, 114),
        headerHover = Color3.fromRGB(96, 54, 148),
        widget      = Color3.fromRGB(50, 32, 78),
        widgetHover = Color3.fromRGB(70, 44, 106),
        checkbox    = Color3.fromRGB(50, 32, 78),
        checkboxHov = Color3.fromRGB(70, 44, 106),
        check       = Color3.fromRGB(168, 110, 250),
        knob        = Color3.fromRGB(152, 96, 232),
        ddButton    = Color3.fromRGB(96, 54, 148),
    },
    Sunset = {
        bg          = Color3.fromRGB(19, 16, 14),
        popupBg     = Color3.fromRGB(36, 26, 18),
        stroke      = Color3.fromRGB(78, 60, 44),
        titleBar    = Color3.fromRGB(138, 72, 24),
        tabActive   = Color3.fromRGB(184, 96, 32),
        tabInactive = Color3.fromRGB(84, 46, 20),
        tabHover    = Color3.fromRGB(120, 64, 26),
        underline   = Color3.fromRGB(184, 96, 32),
        header      = Color3.fromRGB(110, 58, 22),
        headerHover = Color3.fromRGB(142, 76, 30),
        widget      = Color3.fromRGB(74, 44, 22),
        widgetHover = Color3.fromRGB(100, 58, 28),
        checkbox    = Color3.fromRGB(74, 44, 22),
        checkboxHov = Color3.fromRGB(100, 58, 28),
        check       = Color3.fromRGB(246, 146, 56),
        knob        = Color3.fromRGB(228, 130, 48),
        ddButton    = Color3.fromRGB(146, 78, 28),
    },
    Mono = {
        bg          = Color3.fromRGB(16, 16, 18),
        popupBg     = Color3.fromRGB(28, 28, 32),
        stroke      = Color3.fromRGB(64, 64, 72),
        titleBar    = Color3.fromRGB(46, 46, 52),
        tabActive   = Color3.fromRGB(82, 82, 92),
        tabInactive = Color3.fromRGB(42, 42, 48),
        tabHover    = Color3.fromRGB(62, 62, 70),
        underline   = Color3.fromRGB(82, 82, 92),
        header      = Color3.fromRGB(54, 54, 62),
        headerHover = Color3.fromRGB(68, 68, 78),
        widget      = Color3.fromRGB(40, 40, 46),
        widgetHover = Color3.fromRGB(54, 54, 62),
        checkbox    = Color3.fromRGB(40, 40, 46),
        checkboxHov = Color3.fromRGB(54, 54, 62),
        check       = Color3.fromRGB(215, 218, 226),
        knob        = Color3.fromRGB(185, 190, 200),
        ddButton    = Color3.fromRGB(64, 64, 74),
    },
}

local COL = {
    bg          = ACCENT_PRESETS.Midnight.bg,
    titleBar    = ACCENT_PRESETS.Midnight.titleBar,
    tabActive   = ACCENT_PRESETS.Midnight.tabActive,
    tabInactive = ACCENT_PRESETS.Midnight.tabInactive,
    tabHover    = ACCENT_PRESETS.Midnight.tabHover,
    underline   = ACCENT_PRESETS.Midnight.underline,
    header      = ACCENT_PRESETS.Midnight.header,
    headerHover = ACCENT_PRESETS.Midnight.headerHover,
    widget      = ACCENT_PRESETS.Midnight.widget,
    widgetHover = ACCENT_PRESETS.Midnight.widgetHover,
    checkbox    = ACCENT_PRESETS.Midnight.checkbox,
    checkboxHov = ACCENT_PRESETS.Midnight.checkboxHov,
    check       = ACCENT_PRESETS.Midnight.check,
    knob        = ACCENT_PRESETS.Midnight.knob,
    ddButton    = ACCENT_PRESETS.Midnight.ddButton,
    popupBg     = ACCENT_PRESETS.Midnight.popupBg,
    text        = Color3.fromRGB(238, 240, 244),
    textDim     = Color3.fromRGB(178, 184, 196),
    white       = Color3.fromRGB(255, 255, 255),
    stroke      = ACCENT_PRESETS.Midnight.stroke,
    closeHover  = Color3.fromRGB(176, 62, 76),
}

local WIN_W, WIN_H   = 396, 448
local MIN_W, MIN_H   = 312, 230
local MAX_W, MAX_H   = 720, 760
local TITLE_H        = 24
local TAB_H          = 20
local TAB_GAP        = 3
local PAGE_BOT_PAD   = 12
local PAD            = 10
local SPLIT_X        = 0.58
local CB             = 17
local LABEL_PAD      = 7
local ROW_H          = 19
local SLIDER_H       = 18
local KNOB_W, KNOB_H = 7, 14
local DD_H           = 18
local DD_BTN_W       = 18
local BTN_H          = 20
local FONT_SIZE      = 12

local R_WIN          = 2
local R_TAB          = 3
local R_FRAME        = 3
local R_KNOB         = 2

local function tween(obj, duration, props, style, dir)
    local info = TweenInfo.new(duration or 0.12, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out)
    local tw = TweenService:Create(obj, info, props)
    tw:Play()
    return tw
end

local function applyFontObject(obj, size)
    if CUSTOM_FONT_ID ~= "" then
        obj.FontFace = Font.new(CUSTOM_FONT_ID, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
    else
        obj.Font = Enum.Font.GothamMedium
    end
    obj.TextSize = size or FONT_SIZE
end

local function measureTextWidth(text, size)
    local s = size or FONT_SIZE
    if CUSTOM_FONT_ID ~= "" then
        local ok, bounds = pcall(function()
            local params = Instance.new("GetTextBoundsParams")
            params.Text = text
            params.Font = Font.new(CUSTOM_FONT_ID, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
            params.Size = s
            params.Width = 1000
            return TextService:GetTextBoundsAsync(params)
        end)
        if ok and bounds then
            return math.ceil(bounds.X)
        end
    end
    return math.ceil(TextService:GetTextSize(text, s, Enum.Font.GothamMedium, Vector2.new(1000, 50)).X)
end

local function resolveGuiParent()
    if type(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and typeof(res) == "Instance" then
            return res
        end
    end
    local okCore = pcall(function()
        return CoreGui.Name
    end)
    if okCore then
        return CoreGui
    end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    if parent then
        obj.Parent = parent
    end
    return obj
end

local function corner(parent, radius)
    return make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function makeText(props, parent, text, size, color)
    local lbl = make("TextLabel", props, parent)
    lbl.BackgroundTransparency = 1
    if text ~= nil then
        lbl.Text = text
    end
    lbl.TextColor3 = color or COL.text
    if props.TextXAlignment == nil then
        lbl.TextXAlignment = Enum.TextXAlignment.Left
    end
    if props.TextYAlignment == nil then
        lbl.TextYAlignment = Enum.TextYAlignment.Center
    end
    applyFontObject(lbl, size or props.TextSize or FONT_SIZE)
    return lbl
end

local atan2 = math.atan2 or function(y, x)
    return math.atan(y, x)
end

local function makeBar(parent, ax, ay, bx, by, thickness, color, z, rounded)
    local dx, dy = bx - ax, by - ay
    local len = math.sqrt(dx * dx + dy * dy)
    local bar = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset((ax + bx) / 2, (ay + by) / 2),
        Size = UDim2.fromOffset(len, thickness),
        Rotation = math.deg(atan2(dy, dx)),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        ZIndex = z or 2,
    }, parent)
    if rounded then
        make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, bar)
    end
    return bar
end

local function makeTriangleIcon(parent, color, z, rotation)
    local holder = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(8, 8),
        BackgroundTransparency = 1,
        Rotation = rotation or 0,
        ZIndex = z or 5,
    }, parent)
    local slices = 5
    for i = 0, slices - 1 do
        local t = i / (slices - 1)
        local w = 0.88 - 0.72 * t
        local y = 0.24 + 0.44 * t
        make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.fromScale(0.5, y),
            Size = UDim2.fromScale(w, 0.16),
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            ZIndex = z or 5,
        }, holder)
    end
    return holder
end

local themeBindings = {}
local cornerBindings = {}
local dropdownRegistry = {}
local dropdownBlocker = nil
local activeDropdown = nil
local currentDrag = nil

local function registerTheme(obj, prop, key)
    table.insert(themeBindings, { obj = obj, prop = prop, key = key })
end

local function registerCorner(uiCorner, baseRadius)
    table.insert(cornerBindings, { corner = uiCorner, base = baseRadius })
end

local function syncDropdownBlocker()
    if dropdownBlocker then
        dropdownBlocker.Visible = (activeDropdown ~= nil)
    end
end

local function closeAllDropdowns(except)
    if activeDropdown and activeDropdown ~= except then
        activeDropdown.close()
    end
    syncDropdownBlocker()
end

local function makeRow(parent, order, h)
    return make("Frame", {
        Size = UDim2.new(1, 0, 0, h or ROW_H),
        BackgroundTransparency = 1,
        LayoutOrder = order or 1,
        ZIndex = 2,
    }, parent)
end

local function buildSection(parent, order, title, defaultOpen)
    local isOpen = (defaultOpen ~= false)
    local wrap = make("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = order,
        ZIndex = 2,
    }, parent)

    make("UIListLayout", {
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, wrap)

    local hdr = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundColor3 = COL.header,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = 1,
        ZIndex = 3,
    }, wrap)
    local hc = corner(hdr, 2)
    registerCorner(hc, 2)
    registerTheme(hdr, "BackgroundColor3", "header")

    local arrowBox = make("Frame", {
        Position = UDim2.fromOffset(4, 0),
        Size = UDim2.fromOffset(14, 20),
        BackgroundTransparency = 1,
        ZIndex = 4,
    }, hdr)
    local tri = makeTriangleIcon(arrowBox, COL.white, 4, isOpen and 0 or -90)

    makeText({
        Position = UDim2.fromOffset(22, 0),
        Size = UDim2.new(1, -26, 1, 0),
        Text = title,
        TextColor3 = COL.white,
        ZIndex = 4,
    }, hdr, title, FONT_SIZE)

    local body = make("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Visible = isOpen,
        LayoutOrder = 2,
        ZIndex = 2,
    }, wrap)

    make("UIListLayout", {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, body)

    make("UIPadding", {
        PaddingTop = UDim.new(0, 3),
        PaddingBottom = UDim.new(0, 4),
    }, body)

    hdr.MouseEnter:Connect(function()
        hdr.BackgroundColor3 = COL.headerHover
    end)
    hdr.MouseLeave:Connect(function()
        hdr.BackgroundColor3 = COL.header
    end)
    hdr.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        body.Visible = isOpen
        tween(tri, 0.12, { Rotation = isOpen and 0 or -90 })
        closeAllDropdowns()
    end)

    return body
end

local function buildCheckbox(parent, pos, size, checked, labelText, onChanged)
    local cell = make("Frame", {
        Position = pos or UDim2.fromOffset(0, 0),
        Size = size or UDim2.new(1, 0, 0, ROW_H),
        BackgroundTransparency = 1,
        ZIndex = 2,
    }, parent)

    local holder = make("Frame", {
        Position = UDim2.fromOffset(0, math.floor((ROW_H - CB) / 2)),
        Size = UDim2.fromOffset(CB, CB),
        BackgroundColor3 = COL.checkbox,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, cell)
    local hc = corner(holder, R_FRAME)
    registerCorner(hc, R_FRAME)
    registerTheme(holder, "BackgroundColor3", "checkbox")

    local tick = make("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = checked,
        ZIndex = 3,
    }, holder)

    local b1 = makeBar(tick, 4.2, 8.8, 7.2, 11.8, 2.2, COL.check, 3, true)
    local b2 = makeBar(tick, 7.2, 11.8, 12.8, 4.8, 2.2, COL.check, 3, true)
    registerTheme(b1, "BackgroundColor3", "check")
    registerTheme(b2, "BackgroundColor3", "check")

    local state = { checked = checked }
    function state.setChecked(on, silent)
        state.checked = on
        tick.Visible = on
        if not silent then
            if onChanged then
                onChanged(on)
            end
            if state._onConfigChange then
                state._onConfigChange()
            end
        end
    end

    if labelText then
        makeText({
            Position = UDim2.fromOffset(CB + LABEL_PAD, 0),
            Size = UDim2.new(1, -(CB + LABEL_PAD), 1, 0),
            Text = labelText,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 2,
        }, cell)
    end

    local hit = make("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 6,
    }, cell)
    hit.MouseEnter:Connect(function()
        holder.BackgroundColor3 = COL.checkboxHov
    end)
    hit.MouseLeave:Connect(function()
        holder.BackgroundColor3 = COL.checkbox
    end)
    hit.MouseButton1Click:Connect(function()
        state.setChecked(not state.checked)
    end)

    return state, cell
end

local function buildSlider(parent, order, vmin, vmax, value, labelText, fmt, onChanged)
    local row = makeRow(parent, order, ROW_H)

    local holder = make("Frame", {
        Position = UDim2.fromOffset(0, math.floor((ROW_H - SLIDER_H) / 2)),
        Size = UDim2.new(SPLIT_X, 0, 0, SLIDER_H),
        BackgroundColor3 = COL.widget,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2,
    }, row)
    local hc = corner(holder, R_FRAME)
    registerCorner(hc, R_FRAME)
    registerTheme(holder, "BackgroundColor3", "widget")

    local knob = make("Frame", {
        Position = UDim2.fromOffset(2, math.floor((SLIDER_H - KNOB_H) / 2)),
        Size = UDim2.fromOffset(KNOB_W, KNOB_H),
        BackgroundColor3 = COL.knob,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, holder)
    local kc = corner(knob, R_KNOB)
    registerCorner(kc, R_KNOB)
    registerTheme(knob, "BackgroundColor3", "knob")

    local valueLbl = makeText({
        Size = UDim2.fromScale(1, 1),
        Text = "",
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 4,
    }, holder)

    local state = { value = value }

    local function formatValue(v)
        if fmt == "percent" then
            return string.format("%d%%", math.floor(v + 0.5))
        elseif fmt == "px" then
            return string.format("%.1f", v)
        elseif fmt == "deg" then
            return string.format("%.1f", v)
        elseif fmt == "x" then
            return string.format("%.2fx", v)
        elseif fmt == "m1" then
            return string.format("%.1f m", v)
        else
            return string.format("%d m", math.floor(v + 0.5))
        end
    end

    local function applyVisual(fraction)
        fraction = math.clamp(fraction, 0, 1)
        local offsetX = math.floor(2 - fraction * (KNOB_W + 4) + 0.5)
        knob.Position = UDim2.new(fraction, offsetX, 0, math.floor((SLIDER_H - KNOB_H) / 2))
    end

    local function setValue(v, silent)
        local clamped = math.clamp(v, vmin, vmax)
        local fraction = (clamped - vmin) / (vmax - vmin)
        state.value = clamped
        valueLbl.Text = formatValue(clamped)
        applyVisual(fraction)
        if not silent then
            if onChanged then
                onChanged(clamped)
            end
            if state._onConfigChange then
                state._onConfigChange()
            end
        end
    end

    local function setFromFraction(fraction, silent)
        fraction = math.clamp(fraction, 0, 1)
        local v = vmin + (vmax - vmin) * fraction
        state.value = v
        valueLbl.Text = formatValue(v)
        applyVisual(fraction)
        if not silent then
            if onChanged then
                onChanged(v)
            end
            if state._onConfigChange then
                state._onConfigChange()
            end
        end
    end

    setValue(value, true)
    state.setValue = setValue

    holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        applyVisual((state.value - vmin) / (vmax - vmin))
    end)

    local dragging = false
    local dragAbsX = 0
    local dragAbsW = 0
    local hit = make("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 6,
    }, holder)

    hit.MouseEnter:Connect(function()
        holder.BackgroundColor3 = COL.widgetHover
    end)
    hit.MouseLeave:Connect(function()
        if not dragging then
            holder.BackgroundColor3 = COL.widget
        end
    end)

    local function updateFromInput(input)
        local absW = dragAbsW > 0 and dragAbsW or holder.AbsoluteSize.X
        local absX = dragAbsW > 0 and dragAbsX or holder.AbsolutePosition.X
        if absW <= 0 then
            return
        end
        local px = getPointerPos(input).X
        local rel = (px - absX) / absW
        setFromFraction(rel)
    end

    local function stopSliderDrag()
        dragging = false
        dragAbsW = 0
        holder.BackgroundColor3 = COL.widget
    end

    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            if currentDrag and currentDrag.stop then
                currentDrag.stop()
            end
            dragging = true
            dragAbsX = holder.AbsolutePosition.X
            dragAbsW = holder.AbsoluteSize.X
            holder.BackgroundColor3 = COL.widgetHover
            updateFromInput(input)
            currentDrag = {
                isTouch = (input.UserInputType == Enum.UserInputType.Touch),
                update = updateFromInput,
                stop = stopSliderDrag,
            }
        end
    end)

    if labelText then
        makeText({
            Position = UDim2.new(SPLIT_X, 8, 0, 0),
            Size = UDim2.new(1 - SPLIT_X, -8, 1, 0),
            Text = labelText,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 2,
        }, row)
    end

    return state
end

local function buildTextbox(parent, order, value, placeholder, labelText)
    local row = makeRow(parent, order, ROW_H)
    local holder = make("Frame", {
        Position = UDim2.fromOffset(0, 1),
        Size = UDim2.new(SPLIT_X, -2, 0, DD_H),
        BackgroundColor3 = COL.widget,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, row)
    local boxCorner = corner(holder, R_FRAME)
    registerCorner(boxCorner, R_FRAME)
    registerTheme(holder, "BackgroundColor3", "widget")
    local boxStroke = make("UIStroke", {
        Color = COL.underline,
        Thickness = 1,
        Transparency = 0.75,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        LineJoinMode = Enum.LineJoinMode.Round,
    }, holder)
    registerTheme(boxStroke, "Color", "underline")
    local box = make("TextBox", {
        Position = UDim2.fromOffset(7, 0),
        Size = UDim2.new(1, -14, 1, 0),
        BackgroundTransparency = 1,
        Text = value or "",
        PlaceholderText = placeholder or "",
        PlaceholderColor3 = COL.textDim,
        TextColor3 = COL.text,
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
    }, holder)
    applyFontObject(box, FONT_SIZE)
    local state = { value = value or "" }

    function state.setValue(text, silent)
        state.value = tostring(text or "")
        if box.Text ~= state.value then
            box.Text = state.value
        end
        if not silent and state._onConfigChange then
            state._onConfigChange()
        end
    end

    box.Focused:Connect(function()
        tween(boxStroke, 0.12, { Transparency = 0.1 })
    end)
    box.FocusLost:Connect(function()
        tween(boxStroke, 0.12, { Transparency = 0.75 })
        state.setValue(box.Text, false)
    end)

    if labelText then
        makeText({
            Position = UDim2.new(SPLIT_X, 8, 0, 0),
            Size = UDim2.new(1 - SPLIT_X, -8, 1, 0),
            Text = labelText,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 2,
        }, row)
    end

    return state
end

local function buildDropdown(parent, winFrame, uiScale, pos, size, value, options, labelText, onChanged)
    local holder = make("Frame", {
        Position = pos,
        Size = size,
        BackgroundColor3 = COL.widget,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, parent)
    local hc = corner(holder, R_FRAME)
    registerCorner(hc, R_FRAME)
    registerTheme(holder, "BackgroundColor3", "widget")

    local valueLbl = makeText({
        Position = UDim2.fromOffset(7, 0),
        Size = UDim2.new(1, -(DD_BTN_W + 9), 1, 0),
        Text = value,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
    }, holder)

    local arrow = make("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.fromOffset(DD_BTN_W, DD_H),
        BackgroundColor3 = COL.ddButton,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, holder)
    local ac = corner(arrow, R_FRAME)
    registerCorner(ac, R_FRAME)
    registerTheme(arrow, "BackgroundColor3", "ddButton")

    local arrowLeftCover = make("Frame", {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(R_FRAME, DD_H),
        BackgroundColor3 = COL.ddButton,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, arrow)
    registerTheme(arrowLeftCover, "BackgroundColor3", "ddButton")
    ac:GetPropertyChangedSignal("CornerRadius"):Connect(function()
        local r = ac.CornerRadius.Offset
        arrowLeftCover.Visible = r > 0
        arrowLeftCover.Size = UDim2.fromOffset(math.max(r, 1), DD_H)
    end)

    local tri = makeTriangleIcon(arrow, COL.white, 5, 0)

    local MAX_DD_VISIBLE = 9
    local function computeListH(optList)
        local cnt = math.min(#optList, MAX_DD_VISIBLE)
        return cnt * DD_H + math.max(cnt - 1, 0) * 2 + 4
    end
    local listH = computeListH(options)
    local list = make("Frame", {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(100, listH),
        BackgroundColor3 = COL.popupBg,
        BorderSizePixel = 0,
        Visible = false,
        Active = true,
        ClipsDescendants = true,
        ZIndex = 30,
    }, winFrame)
    registerTheme(list, "BackgroundColor3", "popupBg")
    local lc = corner(list, R_FRAME)
    registerCorner(lc, R_FRAME)

    local listStroke = make("UIStroke", {
        Color = COL.underline,
        Thickness = 1,
        Transparency = 0.25,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        LineJoinMode = Enum.LineJoinMode.Round,
    }, list)
    registerTheme(listStroke, "Color", "underline")

    local listScroll = make("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = COL.underline,
        ScrollBarImageTransparency = 0.25,
        ScrollingEnabled = (#options > MAX_DD_VISIBLE),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        ZIndex = 30,
    }, list)
    registerTheme(listScroll, "ScrollBarImageColor3", "underline")

    make("UIPadding", {
        PaddingTop = UDim.new(0, 2),
        PaddingBottom = UDim.new(0, 2),
        PaddingLeft = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 2),
    }, listScroll)

    make("UIListLayout", {
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, listScroll)

    local state = { value = value, options = options, holder = holder, list = list }
    local optRows = {}

    local function refreshOptionColors()
        for _, item in ipairs(optRows) do
            local active = (item.opt == state.value)
            item.btn.BackgroundColor3 = active and COL.tabActive or COL.popupBg
            item.lbl.TextColor3 = active and COL.white or COL.text
        end
    end

    local function closeList()
        if not list.Visible then
            return
        end
        list.Visible = false
        if activeDropdown == state then
            activeDropdown = nil
        end
        tween(tri, 0.12, { Rotation = 0 })
        syncDropdownBlocker()
    end
    state.close = closeList
    state.refreshTheme = refreshOptionColors

    local function rebuildOptionRows()
        for _, item in ipairs(optRows) do
            item.btn:Destroy()
        end
        table.clear(optRows)
        listH = computeListH(state.options)
        listScroll.ScrollingEnabled = (#state.options > MAX_DD_VISIBLE)
        for i, opt in ipairs(state.options) do
            local row = make("TextButton", {
                Size = UDim2.new(1, 0, 0, DD_H),
                BackgroundColor3 = (opt == state.value) and COL.tabActive or COL.popupBg,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = i,
                ZIndex = 31,
            }, listScroll)
            local rc = corner(row, 2)
            registerCorner(rc, 2)
            local rowLbl = makeText({
                Position = UDim2.fromOffset(6, 0),
                Size = UDim2.new(1, -12, 1, 0),
                Text = opt,
                TextColor3 = (opt == state.value) and COL.white or COL.text,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 32,
            }, row)
            table.insert(optRows, { opt = opt, btn = row, lbl = rowLbl })

            row.MouseEnter:Connect(function()
                row.BackgroundColor3 = COL.widgetHover
            end)
            row.MouseLeave:Connect(function()
                row.BackgroundColor3 = (opt == state.value) and COL.tabActive or COL.popupBg
            end)
            row.MouseButton1Click:Connect(function()
                state.value = opt
                valueLbl.Text = opt
                refreshOptionColors()
                closeList()
                if onChanged then
                    onChanged(opt)
                end
                if state._onConfigChange then
                    state._onConfigChange()
                end
            end)
        end
    end

    function state.setValue(opt, silent)
        for _, candidate in ipairs(state.options) do
            if candidate == opt then
                state.value = opt
                valueLbl.Text = opt
                refreshOptionColors()
                if not silent then
                    if onChanged then
                        onChanged(opt)
                    end
                    if state._onConfigChange then
                        state._onConfigChange()
                    end
                end
                return true
            end
        end
        return false
    end

    function state.setOptions(newOptions, selectedOpt, silent)
        if type(newOptions) ~= "table" or #newOptions == 0 then
            return
        end
        state.options = newOptions
        local pick = nil
        if selectedOpt then
            for _, c in ipairs(newOptions) do
                if c == selectedOpt then
                    pick = c
                    break
                end
            end
        end
        if not pick then
            for _, c in ipairs(newOptions) do
                if c == state.value then
                    pick = c
                    break
                end
            end
        end
        state.value = pick or newOptions[1]
        valueLbl.Text = state.value
        rebuildOptionRows()
        if list.Visible then
            local s = math.max(uiScale.Scale, 0.1)
            local w = math.max(math.floor(holder.AbsoluteSize.X / s + 0.5), 60)
            list.Size = UDim2.fromOffset(w, listH)
        end
        if not silent then
            if onChanged then
                onChanged(state.value)
            end
            if state._onConfigChange then
                state._onConfigChange()
            end
        end
    end

    local function openList()
        if activeDropdown and activeDropdown ~= state then
            activeDropdown.close()
        end
        activeDropdown = state
        refreshOptionColors()
        local s = math.max(uiScale.Scale, 0.1)
        local rel = (holder.AbsolutePosition - winFrame.AbsolutePosition) / s
        local w = math.max(math.floor(holder.AbsoluteSize.X / s + 0.5), 60)
        list.Position = UDim2.fromOffset(math.floor(rel.X + 0.5), math.floor(rel.Y + DD_H + 2 + 0.5))
        list.Size = UDim2.fromOffset(w, listH)
        list.Visible = true
        syncDropdownBlocker()
        tween(tri, 0.12, { Rotation = 180 })
    end

    rebuildOptionRows()

    local function toggleList()
        if list.Visible then
            closeList()
        else
            openList()
        end
    end

    local hit = make("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 6,
    }, holder)
    hit.MouseEnter:Connect(function()
        holder.BackgroundColor3 = COL.widgetHover
    end)
    hit.MouseLeave:Connect(function()
        holder.BackgroundColor3 = COL.widget
    end)
    hit.MouseButton1Click:Connect(toggleList)

    table.insert(dropdownRegistry, state)

    if labelText then
        makeText({
            Position = UDim2.new(SPLIT_X, 8, 0, 0),
            Size = UDim2.new(1 - SPLIT_X, -8, 1, 0),
            Text = labelText,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 2,
        }, parent)
    end

    return state
end

local function buildButton(parent, order, text, onClick)
    local btn = make("TextButton", {
        Size = UDim2.new(1, 0, 0, BTN_H),
        BackgroundColor3 = COL.widget,
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = COL.text,
        AutoButtonColor = false,
        LayoutOrder = order,
        ZIndex = 2,
    }, parent)
    local bc = corner(btn, R_FRAME)
    registerCorner(bc, R_FRAME)
    registerTheme(btn, "BackgroundColor3", "widget")
    applyFontObject(btn, FONT_SIZE)

    btn.MouseEnter:Connect(function()
        btn.BackgroundColor3 = COL.widgetHover
    end)
    btn.MouseLeave:Connect(function()
        btn.BackgroundColor3 = COL.widget
    end)
    btn.MouseButton1Click:Connect(function()
        if onClick then
            onClick()
        end
    end)
    return btn
end

local KEY_ALIASES = {
    RightShift = "RShift",
    LeftShift = "LShift",
    RightControl = "RCtrl",
    LeftControl = "LCtrl",
    RightAlt = "RAlt",
    LeftAlt = "LAlt",
    MouseButton2 = "RMB",
    MouseButton3 = "MMB",
    Insert = "Ins",
    Delete = "Del",
    BackSpace = "Back",
    CapsLock = "Caps",
}

local function formatKeyLabel(keyName)
    if not keyName or keyName == "" or keyName == "None" then
        return "None"
    end
    return KEY_ALIASES[keyName] or keyName
end

local function inputToBindName(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode == Enum.KeyCode.Unknown then
            return nil
        end
        return input.KeyCode.Name
    elseif input.UserInputType == Enum.UserInputType.MouseButton2
        or input.UserInputType == Enum.UserInputType.MouseButton3 then
        return input.UserInputType.Name
    end
    return nil
end

local activeKeybindListener = nil

local function buildKeybind(parent, order, defaultKey, defaultMode, labelText, showMode, onChanged)
    local row = makeRow(parent, order, ROW_H)
    local state = {
        key = defaultKey or "None",
        mode = defaultMode or "Toggle",
        listening = false,
    }

    local keyWidthScale = showMode and 0.56 or 1
    local keyWidthOff = showMode and -2 or 0
    local keyBtn = make("TextButton", {
        Position = UDim2.fromOffset(0, 1),
        Size = UDim2.new(SPLIT_X * keyWidthScale, keyWidthOff, 0, DD_H),
        BackgroundColor3 = COL.widget,
        BorderSizePixel = 0,
        Text = formatKeyLabel(state.key),
        TextColor3 = (state.key == "None") and COL.textDim or COL.text,
        TextTruncate = Enum.TextTruncate.AtEnd,
        AutoButtonColor = false,
        ZIndex = 3,
    }, row)
    local kc = corner(keyBtn, R_FRAME)
    registerCorner(kc, R_FRAME)
    registerTheme(keyBtn, "BackgroundColor3", "widget")
    applyFontObject(keyBtn, FONT_SIZE)

    local keyStroke = make("UIStroke", {
        Color = COL.underline,
        Thickness = 1,
        Transparency = 0.75,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        LineJoinMode = Enum.LineJoinMode.Round,
    }, keyBtn)
    registerTheme(keyStroke, "Color", "underline")

    local modeBtn
    if showMode then
        modeBtn = make("TextButton", {
            Position = UDim2.new(SPLIT_X * 0.56, 2, 0, 1),
            Size = UDim2.new(SPLIT_X * 0.44, -2, 0, DD_H),
            BackgroundColor3 = COL.ddButton,
            BorderSizePixel = 0,
            Text = state.mode,
            TextColor3 = COL.white,
            TextTruncate = Enum.TextTruncate.AtEnd,
            AutoButtonColor = false,
            ZIndex = 3,
        }, row)
        local mc = corner(modeBtn, R_FRAME)
        registerCorner(mc, R_FRAME)
        registerTheme(modeBtn, "BackgroundColor3", "ddButton")
        applyFontObject(modeBtn, FONT_SIZE)

        modeBtn.MouseEnter:Connect(function()
            modeBtn.BackgroundColor3 = COL.tabActive
        end)
        modeBtn.MouseLeave:Connect(function()
            modeBtn.BackgroundColor3 = COL.ddButton
        end)
    end

    local function refreshVisual()
        if state.listening then
            keyBtn.Text = "..."
            keyBtn.TextColor3 = COL.white
            tween(keyStroke, 0.1, { Transparency = 0.05 })
        else
            keyBtn.Text = formatKeyLabel(state.key)
            keyBtn.TextColor3 = (state.key == "None") and COL.textDim or COL.text
            tween(keyStroke, 0.1, { Transparency = 0.75 })
        end
        if modeBtn then
            modeBtn.Text = state.mode
        end
    end

    function state.stopListening()
        if not state.listening then
            return
        end
        state.listening = false
        if activeKeybindListener == state then
            activeKeybindListener = nil
        end
        refreshVisual()
    end

    function state.setBind(newKey, newMode, silent)
        state.key = (type(newKey) == "string" and newKey ~= "") and newKey or "None"
        if showMode and (newMode == "Toggle" or newMode == "Hold") then
            state.mode = newMode
        end
        state.listening = false
        if activeKeybindListener == state then
            activeKeybindListener = nil
        end
        refreshVisual()
        if not silent then
            if onChanged then
                onChanged(state.key, state.mode)
            end
            if state._onConfigChange then
                state._onConfigChange()
            end
        end
    end

    keyBtn.MouseEnter:Connect(function()
        keyBtn.BackgroundColor3 = COL.widgetHover
    end)
    keyBtn.MouseLeave:Connect(function()
        keyBtn.BackgroundColor3 = COL.widget
    end)
    keyBtn.MouseButton1Click:Connect(function()
        if activeKeybindListener and activeKeybindListener ~= state then
            activeKeybindListener.stopListening()
        end
        if state.listening then
            state.stopListening()
        else
            state.listening = true
            activeKeybindListener = state
            refreshVisual()
        end
    end)

    if modeBtn then
        modeBtn.MouseButton1Click:Connect(function()
            local nextMode = (state.mode == "Toggle") and "Hold" or "Toggle"
            state.setBind(state.key, nextMode, false)
        end)
    end

    if labelText then
        makeText({
            Position = UDim2.new(SPLIT_X, 8, 0, 0),
            Size = UDim2.new(1 - SPLIT_X, -8, 1, 0),
            Text = labelText,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 2,
        }, row)
    end

    return state
end

local function buildKeybindsHud(screenGui, startPos)
    local hud = make("Frame", {
        Name = "KeybindsHUD",
        Position = startPos,
        Size = UDim2.fromOffset(210, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        Active = true,
        ZIndex = 18,
    }, screenGui)
    local hudScale = make("UIScale", { Scale = SCALE }, hud)
    local hudCorner = corner(hud, R_WIN)
    registerCorner(hudCorner, R_WIN)

    local hudStroke = make("UIStroke", {
        Color = COL.stroke,
        Thickness = 1,
        Transparency = 0.15,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        LineJoinMode = Enum.LineJoinMode.Round,
    }, hud)
    registerTheme(hudStroke, "Color", "stroke")

    local hdr = make("Frame", {
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundColor3 = COL.titleBar,
        BorderSizePixel = 0,
        ZIndex = 19,
    }, hud)
    local hdrCorner = corner(hdr, R_WIN)
    registerCorner(hdrCorner, R_WIN)
    registerTheme(hdr, "BackgroundColor3", "titleBar")

    local hdrCover = make("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, R_WIN),
        BackgroundColor3 = COL.titleBar,
        BorderSizePixel = 0,
        ZIndex = 19,
    }, hdr)
    registerTheme(hdrCover, "BackgroundColor3", "titleBar")

    makeText({
        Position = UDim2.fromOffset(8, 0),
        Size = UDim2.new(1, -16, 1, 0),
        Text = "KEYBINDS",
        TextColor3 = COL.white,
        ZIndex = 20,
    }, hdr, "KEYBINDS", 11)

    local listWrap = make("Frame", {
        Position = UDim2.fromOffset(0, 16),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = COL.bg,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 18,
    }, hud)
    registerTheme(listWrap, "BackgroundColor3", "bg")
    local lwCorner = corner(listWrap, R_WIN)
    registerCorner(lwCorner, R_WIN)

    make("UIPadding", {
        PaddingTop = UDim.new(0, 9),
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
    }, listWrap)

    make("UIListLayout", {
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, listWrap)

    local dragging = false
    local dragIsTouch = false
    local dragStart, startPosHud

    local function stopHudDrag()
        dragging = false
    end

    local function updateHudDrag(moveInput)
        if not dragging then
            return
        end
        local ptr = getPointerPos(moveInput)
        local delta = ptr - dragStart
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
        local s = math.max(hudScale.Scale, 0.1)
        local nx = math.clamp(math.floor(startPosHud.X.Offset + delta.X + 0.5), 0, math.floor(vp.X - 60))
        local ny = math.clamp(math.floor(startPosHud.Y.Offset + delta.Y + 0.5), 0, math.floor(vp.Y - 20 * s))
        hud.Position = UDim2.fromOffset(nx, ny)
    end

    hdr.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            if currentDrag and currentDrag.stop then
                currentDrag.stop()
            end
            dragging = true
            dragIsTouch = (input.UserInputType == Enum.UserInputType.Touch)
            dragStart = getPointerPos(input)
            startPosHud = hud.Position
            currentDrag = {
                isTouch = dragIsTouch,
                update = updateHudDrag,
                stop = stopHudDrag,
            }
        end
    end)

    local rowPool = {}
    local emptyLbl = makeText({
        Size = UDim2.new(1, 0, 0, 15),
        Text = "No active keybinds",
        TextColor3 = COL.textDim,
        LayoutOrder = 1,
        Visible = false,
        ZIndex = 20,
    }, listWrap, "No active keybinds", 11)

    local function refresh(items, showInactive)
        local used = {}
        local order = 0
        for _, item in ipairs(items) do
            if showInactive or item.active then
                order = order + 1
                local entry = rowPool[item.label]
                if not entry then
                    local row = make("Frame", {
                        Size = UDim2.new(1, 0, 0, 15),
                        BackgroundTransparency = 1,
                        LayoutOrder = order,
                        ZIndex = 19,
                    }, listWrap)
                    local nameLbl = makeText({
                        Size = UDim2.new(0.55, 0, 1, 0),
                        Text = item.label,
                        TextColor3 = item.active and COL.white or COL.textDim,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        ZIndex = 20,
                    }, row, item.label, 11)
                    local tag = string.format("[%s] %s", item.keyText, item.stateText)
                    local tagLbl = makeText({
                        AnchorPoint = Vector2.new(1, 0),
                        Position = UDim2.fromScale(1, 0),
                        Size = UDim2.new(0.45, 0, 1, 0),
                        Text = tag,
                        TextColor3 = item.active and COL.check or COL.textDim,
                        TextXAlignment = Enum.TextXAlignment.Right,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        ZIndex = 20,
                    }, row, tag, 11)
                    entry = {
                        row = row,
                        nameLbl = nameLbl,
                        tagLbl = tagLbl,
                        lastTag = tag,
                        lastActive = item.active,
                        lastOrder = order,
                        visible = true,
                    }
                    rowPool[item.label] = entry
                else
                    if not entry.visible then
                        entry.row.Visible = true
                        entry.visible = true
                    end
                    if entry.lastOrder ~= order then
                        entry.row.LayoutOrder = order
                        entry.lastOrder = order
                    end
                    if entry.lastActive ~= item.active then
                        entry.nameLbl.TextColor3 = item.active and COL.white or COL.textDim
                        entry.tagLbl.TextColor3 = item.active and COL.check or COL.textDim
                        entry.lastActive = item.active
                    end
                    local tag = string.format("[%s] %s", item.keyText, item.stateText)
                    if entry.lastTag ~= tag then
                        entry.tagLbl.Text = tag
                        entry.lastTag = tag
                    end
                end
                used[item.label] = true
            end
        end
        for key, entry in pairs(rowPool) do
            if not used[key] and entry.visible then
                entry.row.Visible = false
                entry.visible = false
            end
        end
        emptyLbl.Visible = (order == 0)
        if order == 0 then
            emptyLbl.TextColor3 = COL.textDim
        end
    end

    return {
        frame = hud,
        scale = hudScale,
        stroke = hudStroke,
        bg = listWrap,
        hdrCover = hdrCover,
        hdrCorner = hdrCorner,
        refresh = refresh,
    }
end

local function buildSpectatorsHud(screenGui, startPos)
    local hud = make("Frame", {
        Name = "SpectatorsHUD",
        Position = startPos,
        Size = UDim2.fromOffset(204, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        Active = true,
        ZIndex = 18,
    }, screenGui)
    local hudScale = make("UIScale", { Scale = SCALE }, hud)
    local hudCorner = corner(hud, R_WIN)
    registerCorner(hudCorner, R_WIN)

    local hudStroke = make("UIStroke", {
        Color = COL.stroke,
        Thickness = 1,
        Transparency = 0.15,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        LineJoinMode = Enum.LineJoinMode.Round,
    }, hud)
    registerTheme(hudStroke, "Color", "stroke")

    local hdr = make("Frame", {
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundColor3 = COL.titleBar,
        BorderSizePixel = 0,
        ZIndex = 19,
    }, hud)
    local hdrCorner = corner(hdr, R_WIN)
    registerCorner(hdrCorner, R_WIN)
    registerTheme(hdr, "BackgroundColor3", "titleBar")

    local hdrCover = make("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, R_WIN),
        BackgroundColor3 = COL.titleBar,
        BorderSizePixel = 0,
        ZIndex = 19,
    }, hdr)
    registerTheme(hdrCover, "BackgroundColor3", "titleBar")

    local titleLbl = makeText({
        Position = UDim2.fromOffset(8, 0),
        Size = UDim2.new(1, -64, 1, 0),
        Text = "SPECTATORS",
        TextColor3 = COL.white,
        ZIndex = 20,
    }, hdr, "SPECTATORS", 11)

    local countLbl = makeText({
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -8, 0, 0),
        Size = UDim2.fromOffset(52, 20),
        Text = "0",
        TextColor3 = COL.textDim,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 20,
    }, hdr, "0", 11)

    local listWrap = make("Frame", {
        Position = UDim2.fromOffset(0, 16),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = COL.bg,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 18,
    }, hud)
    registerTheme(listWrap, "BackgroundColor3", "bg")
    local lwCorner = corner(listWrap, R_WIN)
    registerCorner(lwCorner, R_WIN)

    make("UIPadding", {
        PaddingTop = UDim.new(0, 9),
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
    }, listWrap)

    make("UIListLayout", {
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, listWrap)

    local dragging = false
    local dragIsTouch = false
    local dragStart, startPosHud

    local function stopHudDrag()
        dragging = false
    end

    local function updateHudDrag(moveInput)
        if not dragging then
            return
        end
        local ptr = getPointerPos(moveInput)
        local delta = ptr - dragStart
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
        local s = math.max(hudScale.Scale, 0.1)
        local nx = math.clamp(math.floor(startPosHud.X.Offset + delta.X + 0.5), 0, math.floor(vp.X - 60))
        local ny = math.clamp(math.floor(startPosHud.Y.Offset + delta.Y + 0.5), 0, math.floor(vp.Y - 20 * s))
        hud.Position = UDim2.fromOffset(nx, ny)
    end

    hdr.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            if currentDrag and currentDrag.stop then
                currentDrag.stop()
            end
            dragging = true
            dragIsTouch = (input.UserInputType == Enum.UserInputType.Touch)
            dragStart = getPointerPos(input)
            startPosHud = hud.Position
            currentDrag = {
                isTouch = dragIsTouch,
                update = updateHudDrag,
                stop = stopHudDrag,
            }
        end
    end)

    local rowPool = {}
    local emptyLbl = makeText({
        Size = UDim2.new(1, 0, 0, 15),
        Text = "No spectators",
        TextColor3 = COL.textDim,
        LayoutOrder = 1,
        Visible = false,
        ZIndex = 20,
    }, listWrap, "No spectators", 11)

    local lastItems = {}
    local lastLive = false

    local function refresh(items, isLive)
        lastItems = items or lastItems
        if isLive ~= nil then
            lastLive = isLive
        end
        local used = {}
        local order = 0
        for _, item in ipairs(lastItems) do
            order = order + 1
            local key = item.key or item.name
            local entry = rowPool[key]
            if not entry then
                local row = make("Frame", {
                    Size = UDim2.new(1, 0, 0, 15),
                    BackgroundTransparency = 1,
                    LayoutOrder = order,
                    ZIndex = 19,
                }, listWrap)
                local nameLbl = makeText({
                    Size = UDim2.new(0.62, 0, 1, 0),
                    Text = item.name,
                    TextColor3 = item.active and COL.white or COL.textDim,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 20,
                }, row, item.name, 11)
                local tagLbl = makeText({
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.fromScale(1, 0),
                    Size = UDim2.new(0.38, 0, 1, 0),
                    Text = item.tag,
                    TextColor3 = item.active and COL.check or COL.textDim,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 20,
                }, row, item.tag, 11)
                entry = {
                    row = row,
                    nameLbl = nameLbl,
                    tagLbl = tagLbl,
                    lastName = item.name,
                    lastTag = item.tag,
                    lastActive = item.active,
                    lastOrder = order,
                    visible = true,
                }
                rowPool[key] = entry
            else
                if not entry.visible then
                    entry.row.Visible = true
                    entry.visible = true
                end
                if entry.lastOrder ~= order then
                    entry.row.LayoutOrder = order
                    entry.lastOrder = order
                end
                if entry.lastName ~= item.name then
                    entry.nameLbl.Text = item.name
                    entry.lastName = item.name
                end
                if entry.lastActive ~= item.active then
                    entry.nameLbl.TextColor3 = item.active and COL.white or COL.textDim
                    entry.tagLbl.TextColor3 = item.active and COL.check or COL.textDim
                    entry.lastActive = item.active
                end
                if entry.lastTag ~= item.tag then
                    entry.tagLbl.Text = item.tag
                    entry.lastTag = item.tag
                end
            end
            used[key] = true
        end
        for key, entry in pairs(rowPool) do
            if not used[key] and entry.visible then
                entry.row.Visible = false
                entry.visible = false
            end
        end
        emptyLbl.Visible = (order == 0)
        if order == 0 then
            emptyLbl.TextColor3 = COL.textDim
        end
        titleLbl.Text = lastLive and "SPECTATORS · LIVE" or "SPECTATORS"
        countLbl.Text = tostring(order)
        countLbl.TextColor3 = (lastLive or order > 0) and COL.check or COL.textDim
    end

    return {
        frame = hud,
        scale = hudScale,
        stroke = hudStroke,
        bg = listWrap,
        hdrCover = hdrCover,
        hdrCorner = hdrCorner,
        refresh = refresh,
    }
end

function Library:Window(opts)
    opts = type(opts) == "table" and opts or {}
    if type(opts.Scale) == "number" then SCALE = opts.Scale end
    if type(opts.Name) == "string" then TITLE = opts.Name end
    if opts.ToggleKey ~= nil then TOGGLE_KEY = opts.ToggleKey end
    if type(opts.CustomFontId) == "string" then CUSTOM_FONT_ID = opts.CustomFontId end
    if opts.Position ~= nil then START_POSITION = opts.Position end
    if type(opts.View) == "table" then view = opts.View end
    if type(opts.IsNativeUiOpen) == "function" then is_native_ui_open = opts.IsNativeUiOpen end
    if type(opts.RegisterCleanup) == "function" then register_rt_cleanup = opts.RegisterCleanup end

    local VERSION_STR = type(opts.Version) == "string" and opts.Version or "0.01"
    local DISCORD_URL = type(opts.DiscordUrl) == "string" and opts.DiscordUrl or "https://discord.gg/fcuaQF6qV3"

    themeBindings = {}
    cornerBindings = {}
    dropdownRegistry = {}
    activeDropdown = nil
    currentDrag = nil

    local guiParent = resolveGuiParent()
    local existing = guiParent:FindFirstChild("PixelMenuUI")
    if existing then
        existing:Destroy()
    end

    local screenGui = make("ScreenGui", {
        Name = "PixelMenuUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
    }, guiParent)

    dropdownBlocker = make("TextButton", {
        Name = "DropdownBlocker",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 28,
    }, screenGui)
    dropdownBlocker.MouseButton1Down:Connect(function()
        closeAllDropdowns()
    end)

    local curWinW, curWinH = WIN_W, WIN_H
    local collapsed = false
    local targetWinSize = UDim2.fromOffset(WIN_W, WIN_H)
    local targetWinPos = START_POSITION

    local styleState = {
        rounded = true,
        radius = 2,
        transparent = true,
        opacity = 94,
    }

    local win = make("Frame", {
        Name = "Window",
        Position = START_POSITION,
        Size = targetWinSize,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        Active = true,
    }, screenGui)
    local uiScale = make("UIScale", { Scale = SCALE }, win)
    local winCorner = corner(win, R_WIN)
    registerCorner(winCorner, R_WIN)

    local winStroke = make("UIStroke", {
        Color = COL.stroke,
        Thickness = 1,
        Transparency = 0.15,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        LineJoinMode = Enum.LineJoinMode.Round,
    }, win)
    registerTheme(winStroke, "Color", "stroke")

    local titleBar = make("Frame", {
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, TITLE_H),
        BackgroundColor3 = COL.titleBar,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, win)
    local titleCorner = corner(titleBar, R_WIN)
    registerCorner(titleCorner, R_WIN)
    registerTheme(titleBar, "BackgroundColor3", "titleBar")

    local titleSquare = make("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, R_WIN),
        BackgroundColor3 = COL.titleBar,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, titleBar)
    registerTheme(titleSquare, "BackgroundColor3", "titleBar")

    local collapseBtn = make("TextButton", {
        Position = UDim2.fromOffset(5, math.floor((TITLE_H - 16) / 2)),
        Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = COL.check,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 4,
    }, titleBar)
    corner(collapseBtn, 8)
    registerTheme(collapseBtn, "BackgroundColor3", "check")
    local collapseTri = makeTriangleIcon(collapseBtn, COL.white, 5, 0)

    collapseBtn.MouseEnter:Connect(function()
        collapseBtn.BackgroundTransparency = 0
    end)
    collapseBtn.MouseLeave:Connect(function()
        collapseBtn.BackgroundTransparency = 0.1
    end)

    makeText({
        Position = UDim2.fromOffset(26, 0),
        Size = UDim2.new(1, -54, 1, 0),
        Text = TITLE,
        TextColor3 = COL.white,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
    }, titleBar, TITLE, FONT_SIZE)

    local closeBtn = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -4, 0.5, 0),
        Size = UDim2.fromOffset(18, 18),
        BackgroundColor3 = COL.closeHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 4,
    }, titleBar)
    corner(closeBtn, 3)

    closeBtn.MouseEnter:Connect(function()
        closeBtn.BackgroundTransparency = 0.15
    end)
    closeBtn.MouseLeave:Connect(function()
        closeBtn.BackgroundTransparency = 1
    end)

    local crossColor = Color3.fromRGB(235, 240, 246)
    makeBar(closeBtn, 5, 5, 13, 13, 1.4, crossColor, 5, true)
    makeBar(closeBtn, 13, 5, 5, 13, 1.4, crossColor, 5, true)

    local bodyWrap = make("Frame", {
        Position = UDim2.fromOffset(0, TITLE_H),
        Size = UDim2.new(1, 0, 1, -TITLE_H),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 1,
    }, win)

    local bodyBg = make("Frame", {
        Position = UDim2.fromOffset(0, -12),
        Size = UDim2.new(1, 0, 1, 12),
        BackgroundColor3 = COL.bg,
        BackgroundTransparency = 0.06,
        BorderSizePixel = 0,
        ZIndex = 0,
    }, bodyWrap)
    registerTheme(bodyBg, "BackgroundColor3", "bg")
    local bodyCorner = corner(bodyBg, R_WIN)
    registerCorner(bodyCorner, R_WIN)

    local tabRow = make("Frame", {
        Position = UDim2.fromOffset(PAD, 5),
        Size = UDim2.new(1, -PAD * 2, 0, TAB_H),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 2,
    }, bodyWrap)

    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, TAB_GAP),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, tabRow)

    local tabUnderline = make("Frame", {
        Position = UDim2.fromOffset(PAD, 5 + TAB_H),
        Size = UDim2.new(1, -PAD * 2, 0, 1),
        BackgroundColor3 = COL.underline,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, bodyWrap)
    registerTheme(tabUnderline, "BackgroundColor3", "underline")

    local skinShared = _G.__nerest_skin_shared
    if type(skinShared) ~= "table" then
        skinShared = { savedWeapons = {}, dirty = false, resetAll = false }
        _G.__nerest_skin_shared = skinShared
    end

    local tabBtns = {}
    local pages = {}
    local builtTabs = {}
    local tabBuilders = {}
    local preloadOrder = {}
    local skinsTabIdx = nil
    local activeTabIdx = 1
    local refreshSkinBrowserTheme
    local refreshSkinBrowserState
    local syncLazyTabStyle

    local configEntries = {}
    local pendingConfigValues = {}
    local cfgVal = {}
    if type(opts.Defaults) == "table" then
        for k, v in pairs(opts.Defaults) do
            cfgVal[k] = v
        end
    end
    local cfgGen = { n = 0 }
    local scheduleAutoSave
    local refreshKeybindsHud

    local function syncCfgEntry(key, kind, ctrl)
        if kind == "checkbox" then
            cfgVal[key] = ctrl.checked == true
        elseif kind == "slider" or kind == "dropdown" or kind == "textbox" then
            cfgVal[key] = ctrl.value
        end
    end

    local function registerConfig(key, kind, ctrl)
        if type(key) ~= "string" or key == "" then
            return ctrl
        end
        configEntries[key] = { kind = kind, ctrl = ctrl }
        local pending = pendingConfigValues[key]
        if pending ~= nil then
            pendingConfigValues[key] = nil
            if kind == "checkbox" and type(pending) == "boolean" then
                ctrl.setChecked(pending, true)
            elseif kind == "slider" and type(pending) == "number" then
                ctrl.setValue(pending, true)
            elseif kind == "dropdown" and type(pending) == "string" then
                ctrl.setValue(pending, true)
            elseif kind == "keybind" and type(pending) == "table" then
                ctrl.setBind(pending.key, pending.mode, true)
            elseif kind == "textbox" and type(pending) == "string" then
                ctrl.setValue(pending, true)
            end
        end
        syncCfgEntry(key, kind, ctrl)
        ctrl._onConfigChange = function()
            syncCfgEntry(key, kind, ctrl)
            cfgGen.n += 1
            if kind == "checkbox" and refreshKeybindsHud then
                refreshKeybindsHud()
            end
            if scheduleAutoSave then
                scheduleAutoSave()
            end
        end
        return ctrl
    end

    local function ensureTabBuilt(index)
        if not builtTabs[index] then
            builtTabs[index] = true
            local builder = tabBuilders[index]
            if builder then
                builder()
                if syncLazyTabStyle then
                    syncLazyTabStyle()
                end
            end
        end
    end

    local function selectTab(index)
        ensureTabBuilt(index)
        activeTabIdx = index
        for i, item in ipairs(tabBtns) do
            local active = (i == index)
            local col = active and COL.tabActive or COL.tabInactive
            tween(item.btn, 0.12, { BackgroundColor3 = col })
            tween(item.cover, 0.12, { BackgroundColor3 = col })
            item.lbl.TextColor3 = active and COL.white or COL.textDim
            pages[i].Visible = active
        end
        closeAllDropdowns()
        if skinsTabIdx and index ~= skinsTabIdx and skinShared and skinShared.releaseVps then
            skinShared.releaseVps()
        end
        if skinsTabIdx and index == skinsTabIdx and refreshSkinBrowserState then
            task.defer(function()
                if skinShared and skinShared.syncToHeld then
                    skinShared.syncToHeld(false)
                end
                refreshSkinBrowserState(true)
            end)
        end
    end

    local Window = {
        _screenGui = screenGui,
        _win = win,
        _uiScale = uiScale,
        _cfgVal = cfgVal,
        _cfgGen = cfgGen,
        _configEntries = configEntries,
    }

    local function makeSectionObj(pageFrame, order, name, defaultOpen)
        local body = buildSection(pageFrame, order, name, defaultOpen)
        local Section = { _body = body, _nextOrder = 0 }

        local function nextOrd(explicit)
            if explicit ~= nil then
                return explicit
            end
            Section._nextOrder += 1
            return Section._nextOrder
        end

        function Section:Toggle(o)
            o = o or {}
            local row = makeRow(body, nextOrd(o.Order))
            local ctrl = buildCheckbox(row, UDim2.fromScale(0, 0), UDim2.new(1, 0, 1, 0), o.Default == true, o.Name, o.Callback)
            if o.Flag then
                registerConfig(o.Flag, "checkbox", ctrl)
            end
            return ctrl
        end

        function Section:TogglePair(leftOpts, rightOpts)
            leftOpts = leftOpts or {}
            rightOpts = rightOpts or {}
            local row = makeRow(body, nextOrd(leftOpts.Order or rightOpts.Order))
            local c1 = buildCheckbox(row, UDim2.fromScale(0, 0), UDim2.new(SPLIT_X, 0, 1, 0), leftOpts.Default == true, leftOpts.Name, leftOpts.Callback)
            if leftOpts.Flag then
                registerConfig(leftOpts.Flag, "checkbox", c1)
            end
            local c2 = buildCheckbox(row, UDim2.new(SPLIT_X, 8, 0, 0), UDim2.new(1 - SPLIT_X, -8, 1, 0), rightOpts.Default == true, rightOpts.Name, rightOpts.Callback)
            if rightOpts.Flag then
                registerConfig(rightOpts.Flag, "checkbox", c2)
            end
            return c1, c2
        end

        function Section:Slider(o)
            o = o or {}
            local ctrl = buildSlider(body, nextOrd(o.Order), o.Min or 0, o.Max or 100, o.Default or o.Min or 0, o.Name, o.Format, o.Callback)
            if o.Flag then
                registerConfig(o.Flag, "slider", ctrl)
            end
            return ctrl
        end

        function Section:Dropdown(o)
            o = o or {}
            local row = makeRow(body, nextOrd(o.Order))
            local width = (o.Label and not o.Full) and UDim2.new(SPLIT_X, 0, 0, DD_H) or UDim2.new(1, 0, 0, DD_H)
            local ctrl = buildDropdown(row, win, uiScale, UDim2.fromOffset(0, 1), width, o.Default or (o.Items and o.Items[1]) or "", o.Items or {}, o.Label, o.Callback)
            if o.Flag then
                registerConfig(o.Flag, "dropdown", ctrl)
            end
            return ctrl
        end

        function Section:DropdownPair(leftOpts, rightOpts)
            leftOpts = leftOpts or {}
            rightOpts = rightOpts or {}
            local row = makeRow(body, nextOrd(leftOpts.Order or rightOpts.Order))
            local d1 = buildDropdown(row, win, uiScale, UDim2.fromOffset(0, 1), UDim2.new(SPLIT_X, -4, 0, DD_H), leftOpts.Default or (leftOpts.Items and leftOpts.Items[1]) or "", leftOpts.Items or {}, leftOpts.Label, leftOpts.Callback)
            if leftOpts.Flag then
                registerConfig(leftOpts.Flag, "dropdown", d1)
            end
            local d2 = buildDropdown(row, win, uiScale, UDim2.new(SPLIT_X, 4, 0, 1), UDim2.new(1 - SPLIT_X, -4, 0, DD_H), rightOpts.Default or (rightOpts.Items and rightOpts.Items[1]) or "", rightOpts.Items or {}, rightOpts.Label, rightOpts.Callback)
            if rightOpts.Flag then
                registerConfig(rightOpts.Flag, "dropdown", d2)
            end
            return d1, d2
        end

        function Section:ToggleDropdown(toggleOpts, ddOpts)
            toggleOpts = toggleOpts or {}
            ddOpts = ddOpts or {}
            local row = makeRow(body, nextOrd(toggleOpts.Order or ddOpts.Order))
            local c = buildCheckbox(row, UDim2.fromScale(0, 0), UDim2.new(SPLIT_X, 0, 1, 0), toggleOpts.Default == true, toggleOpts.Name, toggleOpts.Callback)
            if toggleOpts.Flag then
                registerConfig(toggleOpts.Flag, "checkbox", c)
            end
            local d = buildDropdown(row, win, uiScale, UDim2.new(SPLIT_X, 8, 0, 1), UDim2.new(1 - SPLIT_X, -8, 0, DD_H), ddOpts.Default or (ddOpts.Items and ddOpts.Items[1]) or "", ddOpts.Items or {}, ddOpts.Label, ddOpts.Callback)
            if ddOpts.Flag then
                registerConfig(ddOpts.Flag, "dropdown", d)
            end
            return c, d
        end

        function Section:DropdownToggle(ddOpts, toggleOpts)
            ddOpts = ddOpts or {}
            toggleOpts = toggleOpts or {}
            local row = makeRow(body, nextOrd(ddOpts.Order or toggleOpts.Order))
            local d = buildDropdown(row, win, uiScale, UDim2.fromOffset(0, 1), UDim2.new(SPLIT_X, -4, 0, DD_H), ddOpts.Default or (ddOpts.Items and ddOpts.Items[1]) or "", ddOpts.Items or {}, ddOpts.Label, ddOpts.Callback)
            if ddOpts.Flag then
                registerConfig(ddOpts.Flag, "dropdown", d)
            end
            local c = buildCheckbox(row, UDim2.new(SPLIT_X, 8, 0, 0), UDim2.new(1 - SPLIT_X, -8, 1, 0), toggleOpts.Default == true, toggleOpts.Name, toggleOpts.Callback)
            if toggleOpts.Flag then
                registerConfig(toggleOpts.Flag, "checkbox", c)
            end
            return d, c
        end

        function Section:Textbox(o)
            o = o or {}
            local ctrl = buildTextbox(body, nextOrd(o.Order), o.Default or "", o.Placeholder or "", o.Label or o.Name)
            if o.Flag then
                registerConfig(o.Flag, "textbox", ctrl)
            end
            return ctrl
        end

        function Section:Keybind(o)
            o = o or {}
            local ctrl = buildKeybind(body, nextOrd(o.Order), o.DefaultKey or "None", o.DefaultMode or "Toggle", o.Name, o.ShowMode == true, o.Callback)
            if o.Flag then
                registerConfig(o.Flag, "keybind", ctrl)
            end
            return ctrl
        end

        function Section:Button(o)
            o = o or {}
            return buildButton(body, nextOrd(o.Order), o.Name or "Button", o.Callback)
        end

        function Section:Label(text, props)
            props = props or {}
            return makeText({
                Size = props.Size or UDim2.new(1, 0, 0, props.Height or 16),
                Text = text or "",
                TextColor3 = props.Color or COL.textDim,
                TextWrapped = props.Wrapped == true,
                TextTruncate = props.Truncate or Enum.TextTruncate.None,
                LayoutOrder = nextOrd(props.Order),
            }, body)
        end

        return Section
    end

    function Window:Tab(tabOpts)
        tabOpts = tabOpts or {}
        local idx = #tabBtns + 1
        local tabName = tabOpts.Name or ("Tab " .. tostring(idx))
        local isFirst = (idx == 1)
        local tw = measureTextWidth(tabName, FONT_SIZE) + 14

        local btn = make("TextButton", {
            Size = UDim2.fromOffset(tw, TAB_H),
            BackgroundColor3 = isFirst and COL.tabActive or COL.tabInactive,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = idx,
            ZIndex = 2,
        }, tabRow)
        corner(btn, R_TAB)

        local bottomCover = make("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, R_TAB),
            BackgroundColor3 = isFirst and COL.tabActive or COL.tabInactive,
            BorderSizePixel = 0,
            ZIndex = 2,
        }, btn)

        local lbl = makeText({
            Size = UDim2.fromScale(1, 1),
            Text = tabName,
            TextColor3 = isFirst and COL.white or COL.textDim,
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 3,
        }, btn, tabName, FONT_SIZE)

        if tabOpts.Visible == false then
            btn.Visible = false
            bottomCover.Visible = false
            lbl.Visible = false
        end

        tabBtns[idx] = { btn = btn, cover = bottomCover, lbl = lbl }

        btn.MouseEnter:Connect(function()
            if activeTabIdx ~= idx then
                btn.BackgroundColor3 = COL.tabHover
                bottomCover.BackgroundColor3 = COL.tabHover
            end
        end)
        btn.MouseLeave:Connect(function()
            if activeTabIdx ~= idx then
                btn.BackgroundColor3 = COL.tabInactive
                bottomCover.BackgroundColor3 = COL.tabInactive
            end
        end)
        btn.MouseButton1Click:Connect(function()
            selectTab(idx)
        end)

        local sf = make("ScrollingFrame", {
            Position = UDim2.fromOffset(0, 5 + TAB_H + 4),
            Size = UDim2.new(1, 0, 1, -(5 + TAB_H + 4 + PAGE_BOT_PAD)),
            CanvasSize = UDim2.fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = COL.underline,
            ScrollBarImageTransparency = 0.25,
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Visible = isFirst,
            ZIndex = 1,
        }, bodyWrap)
        registerTheme(sf, "ScrollBarImageColor3", "underline")

        make("UIPadding", {
            PaddingTop = UDim.new(0, 4),
            PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, PAD),
            PaddingRight = UDim.new(0, PAD),
        }, sf)

        make("UIListLayout", {
            Padding = UDim.new(0, 5),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, sf)

        sf:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            if activeDropdown then
                activeDropdown.close()
            end
        end)
        pages[idx] = sf

        if tabOpts.IsSkins then
            skinsTabIdx = idx
        end

        local Page = {
            _index = idx,
            _frame = sf,
            _nextOrder = 0,
        }

        function Page:Section(secOpts)
            secOpts = secOpts or {}
            local ord = secOpts.Order
            if ord == nil then
                Page._nextOrder += 1
                ord = Page._nextOrder
            end
            return makeSectionObj(sf, ord, secOpts.Name or "Section", secOpts.Open)
        end

        function Page:Select()
            selectTab(idx)
        end

        if tabOpts.Lazy then
            builtTabs[idx] = false
            if type(tabOpts.Build) == "function" then
                tabBuilders[idx] = function()
                    tabOpts.Build(Page)
                end
            end
            if tabOpts.Preload then
                table.insert(preloadOrder, idx)
            end
        else
            builtTabs[idx] = true
            if type(tabOpts.Build) == "function" then
                tabOpts.Build(Page)
            end
        end

        function Page:OnBuild(fn)
            if tabOpts.Lazy then
                tabBuilders[idx] = function()
                    fn(Page)
                end
            else
                fn(Page)
            end
        end

        return Page
    end

    local keybindsHud = buildKeybindsHud(screenGui, UDim2.fromOffset(START_POSITION.X.Offset + WIN_W + 14, START_POSITION.Y.Offset))
    keybindsHud.frame.Visible = false
    local initVp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local spectatorsHud = buildSpectatorsHud(screenGui, UDim2.fromOffset(math.max(12, math.floor(initVp.X - 218)), 14))
    spectatorsHud.frame.Visible = true
    spectatorsHud.refresh({}, false)
    local hudShowInactive = true
    local featureBindList = {}
    local menuBind = nil
    local infoPageFrame = nil
    local perfLbl = nil
    local infoKeyLbl = nil
    local currentModeName = "Place " .. tostring(game.PlaceId)

    refreshKeybindsHud = function()
        if not keybindsHud then
            return
        end
        local items = {}
        if menuBind then
            table.insert(items, {
                label = "Menu",
                keyText = formatKeyLabel(menuBind.key),
                stateText = win.Visible and "OPEN" or "HIDE",
                active = win.Visible,
            })
        end
        for _, item in ipairs(featureBindList) do
            local entry = configEntries[item.targetKey]
            local isOn = entry and entry.ctrl and entry.ctrl.checked or (cfgVal[item.targetKey] == true)
            local kText = formatKeyLabel(item.bind.key)
            if kText ~= "None" or isOn then
                table.insert(items, {
                    label = item.label,
                    keyText = (kText ~= "None") and (kText .. " · " .. item.bind.mode) or "Unbound",
                    stateText = isOn and "ON" or "OFF",
                    active = isOn,
                })
            end
        end
        keybindsHud.refresh(items, hudShowInactive)
    end

    function Window:BuildInfoTab(pageObj)
        local pageInfo = pageObj._frame
        infoPageFrame = pageInfo
        local secInfo = buildSection(pageInfo, 1, "Info", true)
        makeText({
            Size = UDim2.new(1, 0, 0, 16),
            Text = "Version: " .. VERSION_STR,
            TextColor3 = COL.textDim,
            LayoutOrder = 1,
        }, secInfo)
        local gameNameLbl = makeText({
            Size = UDim2.new(1, 0, 0, 16),
            Text = "Mode: Place " .. tostring(game.PlaceId),
            TextColor3 = COL.textDim,
            TextTruncate = Enum.TextTruncate.AtEnd,
            LayoutOrder = 2,
        }, secInfo)
        task.spawn(function()
            local ok, info = pcall(MarketplaceService.GetProductInfo, MarketplaceService, game.PlaceId)
            if ok and type(info) == "table" and info.Name and info.Name ~= "" then
                currentModeName = info.Name
                gameNameLbl.Text = "Mode: " .. info.Name
            end
        end)

        perfLbl = makeText({
            Size = UDim2.new(1, 0, 0, 16),
            Text = "Script CPU: 0.00 ms  |  FPS: --",
            TextColor3 = COL.textDim,
            LayoutOrder = 3,
        }, secInfo)

        local boostActive = false
        local boostBtn
        local function setCfgToggle(key, val)
            local entry = configEntries[key]
            if entry and entry.ctrl and entry.ctrl.setChecked then
                entry.ctrl.setChecked(val, false)
            else
                cfgVal[key] = val
                pendingConfigValues[key] = val
                cfgGen.n += 1
            end
        end
        boostBtn = buildButton(secInfo, 4, "Boost FPS (Quality 1 + No Shadows)", function()
            boostActive = not boostActive
            setCfgToggle("render_fps_boost", boostActive)
            setCfgToggle("gameperf_shadows", boostActive)
            setCfgToggle("gameperf_castshadow", boostActive)
            setCfgToggle("gameperf_settings", boostActive)
            setCfgToggle("gameperf_effects", boostActive)
            setCfgToggle("gameperf_postfx", boostActive)
            if boostBtn and boostBtn.Parent then
                boostBtn.Text = boostActive and "FPS Boost: ON (click to restore)" or "Boost FPS (Quality 1 + No Shadows)"
            end
            if scheduleAutoSave then scheduleAutoSave() end
        end)

        local discordBtnText = "Copy Discord (" .. DISCORD_URL:gsub("^https?://", "") .. ")"
        local discordBtn
        local discordResetToken = 0
        discordBtn = buildButton(secInfo, 5, discordBtnText, function()
            local copied = false
            if type(setclipboard) == "function" then
                copied = pcall(setclipboard, DISCORD_URL)
            elseif type(toclipboard) == "function" then
                copied = pcall(toclipboard, DISCORD_URL)
            elseif type(Clipboard) == "table" and type(Clipboard.set) == "function" then
                copied = pcall(Clipboard.set, DISCORD_URL)
            end
            discordResetToken = discordResetToken + 1
            local tok = discordResetToken
            discordBtn.Text = copied and ("Copied: " .. DISCORD_URL) or DISCORD_URL
            task.delay(1.5, function()
                if tok == discordResetToken and discordBtn and discordBtn.Parent then
                    discordBtn.Text = discordBtnText
                end
            end)
        end)

        local secKeys = buildSection(pageInfo, 2, "Keybinds", true)
        infoKeyLbl = makeText({
            Size = UDim2.new(1, 0, 0, 16),
            Text = "Toggle Menu — " .. formatKeyLabel(TOGGLE_KEY.Name),
            TextColor3 = COL.textDim,
            LayoutOrder = 1,
        }, secKeys)
    end

    function Window:BuildKeybindsTab(pageObj, featureDefs)
        local pageBinds = pageObj._frame
        local secBindMenu = buildSection(pageBinds, 1, "Menu", true)
        menuBind = registerConfig("bind_menu_toggle", "keybind", buildKeybind(secBindMenu, 1, TOGGLE_KEY.Name, "Toggle", "Menu toggle", false, function(keyName)
            if infoKeyLbl then
                infoKeyLbl.Text = "Toggle Menu — " .. formatKeyLabel(keyName)
            end
            refreshKeybindsHud()
        end))

        local secBindHud = buildSection(pageBinds, 2, "Keybinds HUD", true)
        local rHud1 = makeRow(secBindHud, 1)
        registerConfig("hud_enabled", "checkbox", buildCheckbox(rHud1, UDim2.fromScale(0, 0), UDim2.new(SPLIT_X, 0, 1, 0), false, "Show keybinds HUD", function(on)
            keybindsHud.frame.Visible = on
        end))
        registerConfig("hud_show_inactive", "checkbox", buildCheckbox(rHud1, UDim2.new(SPLIT_X, 8, 0, 0), UDim2.new(1 - SPLIT_X, -8, 1, 0), true, "Show all", function(on)
            hudShowInactive = on
            refreshKeybindsHud()
        end))

        local secBindFeat = buildSection(pageBinds, 3, "Feature Binds", true)
        for i, def in ipairs(featureDefs or {}) do
            local kb = registerConfig(def.cfg, "keybind", buildKeybind(secBindFeat, i, def.defaultKey or "None", def.defaultMode or "Toggle", def.label, true, function()
                refreshKeybindsHud()
            end))
            table.insert(featureBindList, { bind = kb, targetKey = def.target, label = def.label })
        end
        refreshKeybindsHud()
    end

    function Window:BuildSkinsTab(pageObj)
        local pageSkins = pageObj._frame
        skinsTabIdx = pageObj._index
                local ReplicatedStorage = game:GetService("ReplicatedStorage")
        local lp = Players.LocalPlayer
        local clientLib = lp and lp:FindFirstChild("PlayerScripts") and lp.PlayerScripts:FindFirstChild("Client") and lp.PlayerScripts.Client:FindFirstChild("Lib")

        -- Run game module functions in an isolated task.spawn thread + restore thread identity so our UI thread never loses Plugin/Executor capability
        local function runIsolated(fn, ...)
            if type(fn) ~= "function" then
                return false
            end
            local savedId = (type(getthreadidentity) == "function") and getthreadidentity() or nil
            local args = table.pack(...)
            local ok, r1, r2, r3
            local done = false
            task.spawn(function()
                ok, r1, r2, r3 = pcall(fn, table.unpack(args, 1, args.n))
                done = true
            end)
            if savedId and type(setthreadidentity) == "function" then
                pcall(setthreadidentity, savedId)
            end
            if not done then
                return false
            end
            return ok, r1, r2, r3
        end

        local function safeReq(inst)
            if not inst then return nil end
            local ok, mod = runIsolated(require, inst)
            return ok and mod or nil
        end

        local modCatalog = safeReq(ReplicatedStorage:FindFirstChild("Shared") and ReplicatedStorage.Shared:FindFirstChild("Config") and ReplicatedStorage.Shared.Config:FindFirstChild("Catalog"))
        local modFinishCfg = safeReq(ReplicatedStorage:FindFirstChild("Shared") and ReplicatedStorage.Shared:FindFirstChild("Config") and ReplicatedStorage.Shared.Config:FindFirstChild("FinishConfig"))
        local modWeapons = safeReq(ReplicatedStorage:FindFirstChild("Shared") and ReplicatedStorage.Shared:FindFirstChild("Weapons"))
        local modGunFinish = safeReq(ReplicatedStorage:FindFirstChild("Shared") and ReplicatedStorage.Shared:FindFirstChild("GunFinish"))
        local modPreviewCfg = safeReq(ReplicatedStorage:FindFirstChild("Shared") and ReplicatedStorage.Shared:FindFirstChild("Config") and ReplicatedStorage.Shared.Config:FindFirstChild("PreviewConfig"))
        local modGunModels = clientLib and safeReq(clientLib:FindFirstChild("GunModels")) or nil
        local modGunFinishModels = clientLib and safeReq(clientLib:FindFirstChild("GunFinishModels")) or nil

        if type(modFinishCfg) == "table" and type(modFinishCfg.EnabledKinds) == "table" then
            modFinishCfg.EnabledKinds.Pattern = true
        end

        local tfPatterns = ReplicatedStorage:FindFirstChild("TF_FinishPatterns")
        local finishList = {}
        local finishById = {}
        local finishDropdownOpts = {}
        local function addFinish(id, name, swatch, tier)
            if finishById[id] then return end
            local c = swatch and Color3.fromRGB(swatch[1] or 180, swatch[2] or 180, swatch[3] or 180) or Color3.fromRGB(160, 165, 175)
            local item = { id = id, name = name or id, color = c, tier = tier or "" }
            table.insert(finishList, item)
            finishById[id] = item
            table.insert(finishDropdownOpts, id)
        end

        addFinish("Factory", "Default", { 95, 100, 110 }, "Default")
        if modFinishCfg and type(modFinishCfg.PatternList) == "table" then
            local sortedP = table.clone(modFinishCfg.PatternList)
            table.sort(sortedP, function(a, b) return (a.sort or 99) < (b.sort or 99) end)
            for _, f in ipairs(sortedP) do
                local isLive = (f.live == true)
                local hasAsset = (not tfPatterns) or (tfPatterns:FindFirstChild(f.id) ~= nil)
                if isLive and hasAsset then
                    addFinish(f.id, f.name or f.id, f.swatch, f.tier or "Pattern")
                end
            end
        end
        if #finishList <= 1 then
            local fallbackFinishes = {
                { "Blade", "BLADE", { 150, 20, 30 }, "Special" },
                { "Gold", "GOLD", { 255, 226, 156 }, "Flex" },
                { "Spectrum", "SPECTRUM", { 200, 90, 40 }, "Flex" },
                { "KawaiiOps", "KAWAII OPS", { 200, 120, 150 }, "Premium" },
                { "Filigree", "FILIGREE", { 190, 190, 190 }, "Premium" },
                { "Gilded", "GILDED", { 210, 170, 70 }, "Premium" },
                { "RoyalBlue", "ROYAL BLUE", { 40, 100, 90 }, "Premium" },
                { "CherryCarbon", "CHERRY CARBON", { 240, 30, 130 }, "Premium" },
                { "NeonPurple", "NEON PURPLE", { 110, 40, 150 }, "Premium" },
                { "Nebula", "NEBULA", { 70, 30, 100 }, "Premium" },
                { "Damascus", "DAMASCUS", { 110, 112, 116 }, "High" },
                { "Timascus", "TIMASCUS", { 190, 90, 190 }, "High" },
                { "Anodized", "ANODIZED", { 143, 114, 169 }, "High" },
                { "Chrome", "CHROME", { 217, 220, 224 }, "High" },
                { "RoseChrome", "ROSE CHROME", { 217, 162, 155 }, "High" },
                { "Cobalt", "COBALT", { 112, 110, 241 }, "High" },
                { "UrbanDigital", "URBAN DIGITAL", { 120, 120, 124 }, "Standard" },
                { "NavyCamo", "NAVY CAMO", { 60, 90, 130 }, "Standard" },
                { "MilitaryGrey", "MILITARY GREY", { 138, 136, 127 }, "Standard" },
                { "PixelCamo", "PIXEL CAMO", { 150, 140, 120 }, "Standard" },
                { "RedUrban", "RED URBAN", { 170, 30, 30 }, "Standard" },
                { "DustyPink", "DUSTY PINK", { 221, 164, 168 }, "Standard" },
            }
            for _, fb in ipairs(fallbackFinishes) do
                if (not tfPatterns) or (tfPatterns:FindFirstChild(fb[1]) ~= nil) then
                    addFinish(fb[1], fb[2], fb[3], fb[4])
                end
            end
        end

        local weaponEntries = {}
        local weaponById = {}
        local fallbackWeapons = {
            { "Rifle", "AK-47", "Rifle" }, { "AK74", "AK-74", "Rifle" }, { "AKS74U", "AKS-74U", "Rifle" },
            { "M4", "M4", "Rifle" }, { "AR15", "AR-15", "Rifle" }, { "SCAR", "SCAR-H", "Rifle" },
            { "FAL", "FN FAL", "Rifle" }, { "Honey", "Honey Badger", "Rifle" }, { "M14", "M14", "Rifle" },
            { "MP9", "B&T MP9", "SMG" }, { "SG5K", "MP5", "SMG" }, { "Vector", "KRISS Vector", "SMG" },
            { "MP7", "MP7", "SMG" }, { "Uzi", "Uzi", "SMG" }, { "MAC10", "MAC-10", "SMG" },
            { "Thompson", "Thompson", "SMG" }, { "TMP", "TMP", "SMG" },
            { "SPAS12", "SPAS-12", "Shotgun" }, { "Saiga12", "Saiga-12", "Shotgun" },
            { "Mossberg590", "Mossberg 590", "Shotgun" }, { "Benelli", "Benelli M2", "Shotgun" },
            { "SVD", "SVD Dragunov", "Sniper" }, { "R700", "Remington 700", "Sniper" },
            { "M24", "M24", "Sniper" }, { "Barrett", "Barrett .50", "Sniper" },
            { "Deagle", "Desert Eagle", "Pistol" }, { "Pistol", "Blick 17", "Pistol" },
            { "C9", "Hi-Point C9", "Pistol" }, { "M1911", "Colt M1911", "Pistol" },
            { "CZ", "CZ P-09", "Pistol" }, { "Kobra", "FNX-45", "Pistol" },
            { "M9", "Beretta M9", "Pistol" }, { "USP45", "USP .45", "Pistol" },
            { "USPS", "USP-S", "Pistol" }, { "P226", "P226", "Pistol" },
            { "Five", "Five-seveN", "Pistol" }, { "Makarov", "Makarov", "Pistol" },
            { "SnubRevolver", "R8 Revolver", "Pistol" }, { "HiPower", "Hi-Power", "Pistol" },
            { "CombatMaster", "Combat Master", "Pistol" }, { "P320", "P320", "Pistol" },
            { "Glock26", "Blick 26", "Pistol" }, { "MP20", "M&P 2.0", "Pistol" },
            { "P345", "Ruger P345", "Pistol" }, { "MkIII", "Ruger Mk III", "Pistol" },
            { "P64", "P-64", "Pistol" }, { "Tec9", "TEC-9", "Pistol" }, { "PB", "PB", "Pistol" },
            { "Draco", "Micro Draco", "Street" }, { "Glock18", "Blick 18", "Street" },
        }
        if modCatalog and type(modCatalog.Weapons) == "table" then
            for id, info in pairs(modCatalog.Weapons) do
                local cls = tostring(info.PassClass or "Other")
                local dname = tostring(info.name or id)
                local entry = { id = id, name = dname, category = cls }
                table.insert(weaponEntries, entry)
                weaponById[id] = entry
            end
        end
        if #weaponEntries == 0 then
            for _, fw in ipairs(fallbackWeapons) do
                local entry = { id = fw[1], name = fw[2], category = fw[3] }
                table.insert(weaponEntries, entry)
                weaponById[fw[1]] = entry
            end
        end
        if type(modFinishCfg) == "table" and type(modFinishCfg.PatternGuns) == "table" then
            for _, w in ipairs(weaponEntries) do
                modFinishCfg.PatternGuns[w.id] = true
            end
        end
        table.sort(weaponEntries, function(a, b) return a.name:lower() < b.name:lower() end)

        local subBar = make("Frame", {
            Size = UDim2.new(1, 0, 0, 22),
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            ZIndex = 2,
        }, pageSkins)
        make("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, subBar)

        local subTabMode = "Browser"
        local browserBtn = make("TextButton", {
            Size = UDim2.fromOffset(72, 22),
            BackgroundColor3 = COL.tabActive,
            BorderSizePixel = 0,
            Text = "Browser",
            TextColor3 = COL.white,
            AutoButtonColor = false,
            LayoutOrder = 1,
            ZIndex = 3,
        }, subBar)
        applyFontObject(browserBtn, FONT_SIZE)
        registerCorner(corner(browserBtn, R_TAB), R_TAB)
        local browserBtnStroke = make("UIStroke", {
            Color = COL.stroke,
            Thickness = 1,
            Transparency = 0.35,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            LineJoinMode = Enum.LineJoinMode.Round,
        }, browserBtn)
        registerTheme(browserBtnStroke, "Color", "stroke")

        local generalBtn = make("TextButton", {
            Size = UDim2.fromOffset(72, 22),
            BackgroundColor3 = COL.tabInactive,
            BorderSizePixel = 0,
            Text = "General",
            TextColor3 = COL.textDim,
            AutoButtonColor = false,
            LayoutOrder = 2,
            ZIndex = 3,
        }, subBar)
        applyFontObject(generalBtn, FONT_SIZE)
        registerCorner(corner(generalBtn, R_TAB), R_TAB)
        local generalBtnStroke = make("UIStroke", {
            Color = COL.stroke,
            Thickness = 1,
            Transparency = 0.75,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            LineJoinMode = Enum.LineJoinMode.Round,
        }, generalBtn)
        registerTheme(generalBtnStroke, "Color", "stroke")

        local browserPanel = make("Frame", {
            Size = UDim2.new(1, 0, 0, 344),
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            ZIndex = 2,
        }, pageSkins)

        local generalPanel = make("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Visible = false,
            LayoutOrder = 3,
            ZIndex = 2,
        }, pageSkins)
        make("UIListLayout", {
            Padding = UDim.new(0, 5),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, generalPanel)

        local PREVIEW_H = 128
        local previewBox = make("Frame", {
            Size = UDim2.new(1, 0, 0, PREVIEW_H),
            BackgroundColor3 = COL.popupBg,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Active = true,
            ZIndex = 2,
        }, browserPanel)
        registerTheme(previewBox, "BackgroundColor3", "popupBg")
        registerCorner(corner(previewBox, R_FRAME), R_FRAME)
        local previewStroke = make("UIStroke", {
            Color = COL.stroke,
            Thickness = 1,
            Transparency = 0.45,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            LineJoinMode = Enum.LineJoinMode.Round,
        }, previewBox)
        registerTheme(previewStroke, "Color", "stroke")

        local detailMount = make("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ZIndex = 3,
        }, previewBox)

        local previewTitleLbl = makeText({
            Position = UDim2.new(0, 8, 1, -20),
            Size = UDim2.new(1, -110, 0, 16),
            Text = "AK-47  ·  Chrome",
            TextColor3 = COL.white,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 5,
        }, previewBox, "AK-47  ·  Chrome", 11)

        local previewStatusLbl = makeText({
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -8, 1, -4),
            Size = UDim2.fromOffset(104, 16),
            Text = "Drag to rotate",
            TextColor3 = COL.textDim,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 5,
        }, previewBox, "Drag to rotate", 10)

        local applyAllBtn = make("TextButton", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -82, 0, 6),
            Size = UDim2.fromOffset(62, 18),
            BackgroundColor3 = COL.widget,
            BorderSizePixel = 0,
            Text = "Apply All",
            TextColor3 = COL.text,
            AutoButtonColor = false,
            ZIndex = 6,
        }, previewBox)
        applyFontObject(applyAllBtn, 10)
        registerTheme(applyAllBtn, "BackgroundColor3", "widget")
        registerCorner(corner(applyAllBtn, R_FRAME), R_FRAME)
        applyAllBtn.MouseEnter:Connect(function() applyAllBtn.BackgroundColor3 = COL.widgetHover end)
        applyAllBtn.MouseLeave:Connect(function() applyAllBtn.BackgroundColor3 = COL.widget end)

        local syncBtn = make("TextButton", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -6, 0, 6),
            Size = UDim2.fromOffset(72, 18),
            BackgroundColor3 = COL.widget,
            BorderSizePixel = 0,
            Text = "Current Gun",
            TextColor3 = COL.text,
            AutoButtonColor = false,
            ZIndex = 6,
        }, previewBox)
        applyFontObject(syncBtn, 10)
        registerTheme(syncBtn, "BackgroundColor3", "widget")
        registerCorner(corner(syncBtn, R_FRAME), R_FRAME)
        syncBtn.MouseEnter:Connect(function() syncBtn.BackgroundColor3 = COL.widgetHover end)
        syncBtn.MouseLeave:Connect(function() syncBtn.BackgroundColor3 = COL.widget end)

        local filterY = PREVIEW_H + 6
        local filterRow = make("Frame", {
            Position = UDim2.fromOffset(0, filterY),
            Size = UDim2.new(1, 0, 0, DD_H + 2),
            BackgroundTransparency = 1,
            ZIndex = 4,
        }, browserPanel)

        local rigToWeaponId = {}
        if modWeapons and type(modWeapons.get) == "function" then
            for _, w in ipairs(weaponEntries) do
                local okW, wData = runIsolated(modWeapons.get, w.id)
                if okW and type(wData) == "table" then
                    if type(wData.SkinnedRig) == "string" and not rigToWeaponId[wData.SkinnedRig] then
                        rigToWeaponId[wData.SkinnedRig] = w.id
                    end
                    if type(wData.Rig) == "string" and not rigToWeaponId[wData.Rig] then
                        rigToWeaponId[wData.Rig] = w.id
                    end
                end
            end
        end

        local function detectHeldWeaponId()
            local ch = lp and lp.Character
            local wn = ch and ch:GetAttribute("TF_WeaponName")
            if type(wn) == "string" and weaponById[wn] then
                return wn
            end
            local tg = lp and lp:GetAttribute("TF_GunTestGun")
            if type(tg) == "string" and weaponById[tg] then
                return tg
            end
            local cam = workspace.CurrentCamera
            if cam then
                local vm = cam:FindFirstChild("TF_Viewmodel")
                if vm then
                    local tpl = vm:GetAttribute("Template")
                    if type(tpl) == "string" and weaponById[tpl] then
                        return tpl
                    end
                    local rig = vm:GetAttribute("Rig")
                    if type(rig) == "string" and rigToWeaponId[rig] then
                        return rigToWeaponId[rig]
                    end
                end
            end
            return nil
        end

        local catOptions = { "All", "Rifle", "SMG", "Shotgun", "Pistol", "Sniper", "Street" }
        local selectedCategory = "All"
        local curHeld = detectHeldWeaponId()
        local selectedWeaponId = curHeld or weaponEntries[1].id
        local searchText = ""

        local displayToWeaponId = {}
        local function getWeaponOptionsForCategory(cat)
            table.clear(displayToWeaponId)
            local opts = {}
            for _, w in ipairs(weaponEntries) do
                if cat == "All" or w.category == cat then
                    local label = w.name
                    if displayToWeaponId[label] then
                        label = w.name .. " (" .. w.id .. ")"
                    end
                    displayToWeaponId[label] = w.id
                    table.insert(opts, label)
                end
            end
            return opts
        end

        local function getDisplayForWeaponId(wid)
            for label, id in pairs(displayToWeaponId) do
                if id == wid then
                    return label
                end
            end
            return weaponById[wid] and weaponById[wid].name or wid
        end

        local ddWeapon
        local ddCat = buildDropdown(filterRow, win, uiScale, UDim2.fromOffset(0, 1), UDim2.new(0.28, -4, 0, DD_H), selectedCategory, catOptions, nil, function(cat)
            selectedCategory = cat
            local wOpts = getWeaponOptionsForCategory(cat)
            if #wOpts > 0 then
                local keepLabel = nil
                for label, id in pairs(displayToWeaponId) do
                    if id == selectedWeaponId then
                        keepLabel = label
                        break
                    end
                end
                if not keepLabel then
                    selectedWeaponId = displayToWeaponId[wOpts[1]] or selectedWeaponId
                    keepLabel = wOpts[1]
                end
                if ddWeapon and ddWeapon.setOptions then
                    ddWeapon.setOptions(wOpts, keepLabel, true)
                end
                if refreshSkinBrowserState then
                    refreshSkinBrowserState(true)
                end
            end
        end)

        local initWeaponOpts = getWeaponOptionsForCategory(selectedCategory)
        ddWeapon = buildDropdown(filterRow, win, uiScale, UDim2.new(0.28, 2, 0, 1), UDim2.new(0.36, -4, 0, DD_H), getDisplayForWeaponId(selectedWeaponId), initWeaponOpts, nil, function(label)
            local wid = displayToWeaponId[label]
            if wid and wid ~= selectedWeaponId then
                selectedWeaponId = wid
                if refreshSkinBrowserState then
                    refreshSkinBrowserState(true)
                end
            end
        end)

        local searchHolder = make("Frame", {
            Position = UDim2.new(0.64, 2, 0, 1),
            Size = UDim2.new(0.36, -2, 0, DD_H),
            BackgroundColor3 = COL.widget,
            BorderSizePixel = 0,
            ZIndex = 2,
        }, filterRow)
        registerTheme(searchHolder, "BackgroundColor3", "widget")
        registerCorner(corner(searchHolder, R_FRAME), R_FRAME)
        local searchStroke = make("UIStroke", {
            Color = COL.underline,
            Thickness = 1,
            Transparency = 0.72,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            LineJoinMode = Enum.LineJoinMode.Round,
        }, searchHolder)
        registerTheme(searchStroke, "Color", "underline")

        local searchBox = make("TextBox", {
            Position = UDim2.fromOffset(6, 0),
            Size = UDim2.new(1, -12, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            PlaceholderText = "Search skins",
            PlaceholderColor3 = COL.textDim,
            TextColor3 = COL.text,
            ClearTextOnFocus = false,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 3,
        }, searchHolder)
        applyFontObject(searchBox, 11)
        searchBox.Focused:Connect(function() tween(searchStroke, 0.12, { Transparency = 0.15 }) end)
        searchBox.FocusLost:Connect(function() tween(searchStroke, 0.12, { Transparency = 0.72 }) end)

        local gridTopY = filterY + DD_H + 8
        local skinGridScroll = make("ScrollingFrame", {
            Position = UDim2.fromOffset(0, gridTopY),
            Size = UDim2.new(1, 0, 1, -gridTopY),
            CanvasSize = UDim2.fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = COL.underline,
            ScrollBarImageTransparency = 0.25,
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            ZIndex = 2,
        }, browserPanel)
        registerTheme(skinGridScroll, "ScrollBarImageColor3", "underline")
        make("UIPadding", {
            PaddingTop = UDim.new(0, 2),
            PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 1),
            PaddingRight = UDim.new(0, 4),
        }, skinGridScroll)

        make("UIGridLayout", {
            CellPadding = UDim2.fromOffset(6, 6),
            CellSize = UDim2.new(0.3333, -4, 0, 86),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, skinGridScroll)

        local function layoutBrowserPanel()
            local availH = pageSkins.AbsoluteWindowSize.Y - 36
            if availH >= 220 then
                browserPanel.Size = UDim2.new(1, 0, 0, availH)
            end
        end
        pageSkins:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(layoutBrowserPanel)
        task.defer(layoutBrowserPanel)

        local function createViewportObj(parentFrame, zIdx)
            local vp = Instance.new("ViewportFrame")
            vp.BackgroundTransparency = 1
            vp.BorderSizePixel = 0
            vp.Size = UDim2.fromScale(1, 1)
            vp.ZIndex = zIdx or 5
            local lightCfg = modPreviewCfg and modPreviewCfg.Light
            if lightCfg then
                local a = lightCfg.Ambient or { 195, 197, 202 }
                local c = lightCfg.Color or { 150, 152, 158 }
                local d = lightCfg.Direction or { -0.5, -1, -0.8 }
                vp.Ambient = Color3.fromRGB(a[1] or 195, a[2] or 197, a[3] or 202)
                vp.LightColor = Color3.fromRGB(c[1] or 150, c[2] or 152, c[3] or 158)
                vp.LightDirection = Vector3.new(d[1] or -0.5, d[2] or -1, d[3] or -0.8)
            else
                vp.Ambient = Color3.fromRGB(195, 197, 202)
                vp.LightColor = Color3.fromRGB(150, 152, 158)
                vp.LightDirection = Vector3.new(-0.5, -1, -0.8)
            end
            local cam = Instance.new("Camera")
            cam.FieldOfView = (modPreviewCfg and modPreviewCfg.CellFov) or 22
            cam.Parent = vp
            vp.CurrentCamera = cam
            vp.Parent = parentFrame
            return vp, cam
        end

        local function pfMatMul(a, b)
            return {
                a[1]*b[1] + a[2]*b[4] + a[3]*b[7],
                a[1]*b[2] + a[2]*b[5] + a[3]*b[8],
                a[1]*b[3] + a[2]*b[6] + a[3]*b[9],
                a[4]*b[1] + a[5]*b[4] + a[6]*b[7],
                a[4]*b[2] + a[5]*b[5] + a[6]*b[8],
                a[4]*b[3] + a[5]*b[6] + a[6]*b[9],
                a[7]*b[1] + a[8]*b[4] + a[9]*b[7],
                a[7]*b[2] + a[8]*b[5] + a[9]*b[8],
                a[7]*b[3] + a[8]*b[6] + a[9]*b[9],
            }
        end
        local function pfApply(m, v)
            return {
                m[1]*v[1] + m[2]*v[2] + m[3]*v[3],
                m[4]*v[1] + m[5]*v[2] + m[6]*v[3],
                m[7]*v[1] + m[8]*v[2] + m[9]*v[3],
            }
        end
        local function pfNorm(v)
            local len = math.sqrt(v[1]*v[1] + v[2]*v[2] + v[3]*v[3])
            if len < 1e-6 then return { 1, 0, 0 } end
            return { v[1]/len, v[2]/len, v[3]/len }
        end
        local function pfCross(a, b)
            return { a[2]*b[3] - a[3]*b[2], a[3]*b[1] - a[1]*b[3], a[1]*b[2] - a[2]*b[1] }
        end
        local function pfRows(forward, up, turnDeg, pitchDeg, tiltDeg)
            local fx = pfNorm(forward)
            local dot = fx[1]*up[1] + fx[2]*up[2] + fx[3]*up[3]
            local uRaw = { up[1] - dot*fx[1], up[2] - dot*fx[2], up[3] - dot*fx[3] }
            local uy = pfNorm(uRaw)
            if (uRaw[1]*uRaw[1] + uRaw[2]*uRaw[2] + uRaw[3]*uRaw[3]) < 1e-6 then
                uy = { 0, 1, 0 }
            end
            local cz = pfCross(fx, uy)
            local basis = { fx[1], fx[2], fx[3], uy[1], uy[2], uy[3], cz[1], cz[2], cz[3] }
            local rt = math.rad(tiltDeg or 0)
            local ct, st = math.cos(rt), math.sin(rt)
            local mTilt = { ct, -st, 0, st, ct, 0, 0, 0, 1 }
            local rp = math.rad(pitchDeg or 0)
            local cp, sp = math.cos(rp), math.sin(rp)
            local mPitch = { 1, 0, 0, 0, cp, -sp, 0, sp, cp }
            local ry = math.rad(turnDeg or 0)
            local cy, sy = math.cos(ry), math.sin(ry)
            local mTurn = { cy, 0, sy, 0, 1, 0, -sy, 0, cy }
            return pfMatMul(pfMatMul(mTilt, pfMatMul(mPitch, mTurn)), basis)
        end
        local function pfExtents(center, half, rows)
            local hi = { -math.huge, -math.huge, -math.huge }
            local lo = { math.huge, math.huge, math.huge }
            for sx = -1, 1, 2 do
                for sy = -1, 1, 2 do
                    for sz = -1, 1, 2 do
                        local pt = pfApply(rows, { center[1] + sx*half[1], center[2] + sy*half[2], center[3] + sz*half[3] })
                        for k = 1, 3 do
                            if pt[k] < lo[k] then lo[k] = pt[k] end
                            if pt[k] > hi[k] then hi[k] = pt[k] end
                        end
                    end
                end
            end
            return { (lo[1]+hi[1])*0.5, (lo[2]+hi[2])*0.5, (lo[3]+hi[3])*0.5 }, { (hi[1]-lo[1])*0.5, (hi[2]-lo[2])*0.5, (hi[3]-lo[3])*0.5 }
        end
        local function pfDistance(half, fov, aspect, fit, isDetail, zoom)
            local hx, hy, hz = half[1], half[2], half[3]
            if isDetail then
                hx = math.sqrt(hx*hx + hz*hz)
                hz = hx
            end
            local tanHalf = math.tan(math.rad(math.clamp(fov, 1, 120)) * 0.5)
            local asp = math.max(aspect, 0.05)
            local fw = math.clamp((fit and fit.fillW) or 0.8, 0.05, 1)
            local fh = math.clamp((fit and fit.fillH) or 0.78, 0.05, 1)
            local d = math.max(hx / (fw * tanHalf * asp), hy / (fh * tanHalf), 0.001)
            local z = zoom or 1
            if z > 0 and z ~= 1 then
                return hz + d / z
            end
            return hz + d
        end

        local function getWeaponFinishPrepared(weaponId, finishId)
            local finArg = (finishId == nil or finishId == "" or finishId == "Factory") and nil or finishId
            local prep = nil
            if finArg and modGunFinishModels and type(modGunFinishModels.get) == "function" then
                local okG, resG = runIsolated(modGunFinishModels.get, weaponId, finArg)
                if okG and resG then prep = resG end
            end
            if not prep and modGunModels and type(modGunModels.get) == "function" then
                local okB, resB = runIsolated(modGunModels.get, weaponId)
                if okB and resB and resB.model then
                    if finArg and modGunFinish and type(modGunFinish.apply) == "function" then
                        local cloned = resB.model:Clone()
                        runIsolated(modGunFinish.apply, cloned, finArg, weaponId)
                        local t = table.clone(resB)
                        t.model = cloned
                        return t, true
                    end
                    return resB, false
                end
            end
            return prep, false
        end

        local function mountPreparedIntoViewport(vp, cam, weaponId, prep, ownsModel, aspectRatio, yawRad, isDetail)
            for _, ch in ipairs(vp:GetChildren()) do
                if not ch:IsA("Camera") then
                    ch:Destroy()
                end
            end
            if not (prep and prep.model) then
                return false
            end
            local model = ownsModel and prep.model or prep.model:Clone()

            if prep.center and prep.half and prep.forward and prep.up then
                local gunCfg = modPreviewCfg and modPreviewCfg.Gun
                local ov = gunCfg and gunCfg.Overrides and gunCfg.Overrides[weaponId]
                local turn = (ov and ov.Turn) or (gunCfg and gunCfg.Turn) or 0
                local tilt = (ov and ov.Tilt) or (gunCfg and gunCfg.Tilt) or 0
                local pitch = (ov and ov.Pitch) or (gunCfg and gunCfg.Pitch) or 0
                local zoom = (ov and ov.Zoom) or 1
                local offX = (ov and ov.Offset and ov.Offset[1]) or 0
                local offY = (ov and ov.Offset and ov.Offset[2]) or 0
                local rows = pfRows(prep.forward, prep.up, turn, pitch, tilt)
                local ctr, half = pfExtents(prep.center, prep.half, rows)
                local fov = isDetail and ((modPreviewCfg and modPreviewCfg.DetailFov) or 20) or ((modPreviewCfg and modPreviewCfg.CellFov) or 22)
                local fitTbl = modPreviewCfg and modPreviewCfg.Fit
                local fit = (fitTbl and (fitTbl[prep.class or "Default"] or fitTbl.Default)) or { fillW = 0.8, fillH = 0.78 }
                local dist = pfDistance(half, fov, aspectRatio, fit, isDetail == true, zoom)
                local camShift = Vector3.new(offX * half[1], offY * half[2], 0)
                cam.FieldOfView = fov
                model:PivotTo(CFrame.new(-ctr[1], -ctr[2], -ctr[3]) * CFrame.new(0, 0, 0, rows[1], rows[2], rows[3], rows[4], rows[5], rows[6], rows[7], rows[8], rows[9]))
                model.Parent = vp
                cam.CFrame = CFrame.Angles(0, yawRad or 0, 0) * CFrame.new(camShift.X, camShift.Y, dist)
                return true, dist, camShift
            end

            model.Parent = vp
            cam.CFrame = CFrame.Angles(0, yawRad or 0.25, 0) * CFrame.new(0, 0, 2.5)
            return true, 2.5, Vector3.zero
        end

        local detailVp, detailCam = createViewportObj(detailMount, 4)
        detailCam.FieldOfView = (modPreviewCfg and modPreviewCfg.DetailFov) or 20
        local detailYaw = 0.28
        local detailDist = 2.6
        local detailCamShift = Vector3.zero
        local detailHasModel = false
        local detailDragging = false
        local detailDragTouch = false
        local detailLastX = 0
        local detailResumeAt = 0

        local function stopDetailDrag()
            detailDragging = false
        end
        local function updateDetailDrag(moveInput)
            if not detailDragging then return end
            local px = getPointerPos(moveInput).X
            detailYaw = detailYaw - (px - detailLastX) * 0.012
            detailLastX = px
            detailResumeAt = os.clock() + 2.5
            if detailHasModel then
                detailCam.CFrame = CFrame.Angles(0, detailYaw, 0) * CFrame.new(detailCamShift.X, detailCamShift.Y, detailDist)
            end
        end
        previewBox.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                if currentDrag and currentDrag.stop then
                    currentDrag.stop()
                end
                detailDragging = true
                detailDragTouch = (input.UserInputType == Enum.UserInputType.Touch)
                detailLastX = getPointerPos(input).X
                detailResumeAt = os.clock() + 2.5
                currentDrag = {
                    isTouch = detailDragTouch,
                    update = updateDetailDrag,
                    stop = stopDetailDrag,
                }
            end
        end)

        local cardList = {}
        local vpPool = {}
        local cardSlots = {}
        local MAX_CARD_VPS = 15

        local function takeCardVp(holder)
            local pooled = table.remove(vpPool)
            if pooled then
                pooled.vp.ZIndex = 5
                pooled.vp.Parent = holder
                pooled.vp.Visible = true
                return pooled.vp, pooled.cam
            end
            return createViewportObj(holder, 5)
        end

        local function releaseCardVp(slot)
            if not slot then return end
            for _, ch in ipairs(slot.vp:GetChildren()) do
                if not ch:IsA("Camera") then
                    ch:Destroy()
                end
            end
            slot.vp.Parent = nil
            slot.vp.Visible = false
            if #vpPool < MAX_CARD_VPS + 3 then
                table.insert(vpPool, { vp = slot.vp, cam = slot.cam })
            else
                slot.vp:Destroy()
            end
        end

        local function releaseAllCardVps()
            for card, slot in pairs(cardSlots) do
                releaseCardVp(slot)
                cardSlots[card] = nil
                card.fallbackSwatch.Visible = true
            end
        end

        local function getActiveFinishForWeapon(wid)
            local useSaved = cfgVal.skin_changer_use_saved ~= false
            if useSaved and type(skinShared.savedWeapons[wid]) == "string" then
                return skinShared.savedWeapons[wid]
            end
            return cfgVal.skin_changer_finish or "Chrome"
        end

        local retryScheduled = false
        local vpRefreshQueued = false
        local refreshVisibleCardViewports
        local function scheduleCardVpRefresh()
            if vpRefreshQueued then return end
            vpRefreshQueued = true
            task.defer(function()
                vpRefreshQueued = false
                if refreshVisibleCardViewports then
                    refreshVisibleCardViewports()
                end
            end)
        end

        refreshVisibleCardViewports = function()
            if not win.Visible or collapsed or not pageSkins.Visible or subTabMode ~= "Browser" then
                return
            end
            local winTop = skinGridScroll.AbsolutePosition.Y
            local winBot = winTop + skinGridScroll.AbsoluteWindowSize.Y
            local hasBounds = (winBot - winTop) > 4
            local margin = 55
            local visibleCards = {}
            local centerY = (winTop + winBot) * 0.5

            for idx, card in ipairs(cardList) do
                if card.frame.Visible then
                    local cy = card.frame.AbsolutePosition.Y
                    local ch = card.frame.AbsoluteSize.Y
                    local inView = (not hasBounds) or (ch <= 2) or ((cy + ch >= winTop - margin) and (cy <= winBot + margin))
                    if inView then
                        local d = (hasBounds and ch > 2) and math.abs((cy + ch * 0.5) - centerY) or (10000 + idx)
                        table.insert(visibleCards, { card = card, dist = d })
                    elseif cardSlots[card] then
                        releaseCardVp(cardSlots[card])
                        cardSlots[card] = nil
                    end
                elseif cardSlots[card] then
                    releaseCardVp(cardSlots[card])
                    cardSlots[card] = nil
                end
            end

            table.sort(visibleCards, function(a, b) return a.dist < b.dist end)
            local wantSet = {}
            for i = 1, math.min(#visibleCards, MAX_CARD_VPS) do
                wantSet[visibleCards[i].card] = true
            end
            for card, slot in pairs(cardSlots) do
                if not wantSet[card] then
                    releaseCardVp(slot)
                    cardSlots[card] = nil
                end
            end

            local anyMissing = false
            local mountedThisFrame = 0
            local needMoreFrames = false
            for i = 1, math.min(#visibleCards, MAX_CARD_VPS) do
                local card = visibleCards[i].card
                local specKey = selectedWeaponId .. "|" .. card.finish.id
                local slot = cardSlots[card]
                if not slot or slot.specKey ~= specKey then
                    if mountedThisFrame >= 3 then
                        needMoreFrames = true
                        break
                    end
                    if not slot then
                        local vp, cam = takeCardVp(card.thumbHolder)
                        slot = { vp = vp, cam = cam, specKey = "" }
                        cardSlots[card] = slot
                    end
                    local sz = card.thumbHolder.AbsoluteSize
                    local aspect = (sz.Y > 2 and sz.X > 2) and (sz.X / sz.Y) or 1.45
                    local prep, owns = getWeaponFinishPrepared(selectedWeaponId, card.finish.id)
                    local okMount = mountPreparedIntoViewport(slot.vp, slot.cam, selectedWeaponId, prep, owns, aspect, 0.08, false)
                    card.fallbackSwatch.Visible = not okMount
                    mountedThisFrame = mountedThisFrame + 1
                    if okMount then
                        slot.specKey = specKey
                    else
                        slot.specKey = ""
                        anyMissing = true
                    end
                end
            end

            if needMoreFrames then
                scheduleCardVpRefresh()
            end

            if anyMissing and not retryScheduled then
                retryScheduled = true
                task.delay(0.6, function()
                    retryScheduled = false
                    if win.Visible and not collapsed and pageSkins.Visible and subTabMode == "Browser" then
                        updateDetailPreview()
                        refreshVisibleCardViewports()
                    end
                end)
            end
        end

        skinGridScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(scheduleCardVpRefresh)
        skinGridScroll:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(scheduleCardVpRefresh)

        local function updateDetailPreview()
            local activeFin = getActiveFinishForWeapon(selectedWeaponId)
            local wInfo = weaponById[selectedWeaponId]
            local fInfo = finishById[activeFin]
            local wTitle = wInfo and wInfo.name or selectedWeaponId
            local fTitle = fInfo and fInfo.name or activeFin
            previewTitleLbl.Text = wTitle .. "  ·  " .. fTitle
            local isSaved = type(skinShared.savedWeapons[selectedWeaponId]) == "string"
            if cfgVal.skin_changer_enable then
                previewStatusLbl.Text = isSaved and "EQUIPPED · SAVED" or "EQUIPPED"
                previewStatusLbl.TextColor3 = COL.check
            else
                previewStatusLbl.Text = "PREVIEW (OFF)"
                previewStatusLbl.TextColor3 = COL.textDim
            end

            local sz = detailMount.AbsoluteSize
            local aspect = (sz.Y > 1) and (sz.X / sz.Y) or 2.7
            local prep, owns = getWeaponFinishPrepared(selectedWeaponId, activeFin)
            local okMount, d, shift = mountPreparedIntoViewport(detailVp, detailCam, selectedWeaponId, prep, owns, aspect, detailYaw, true)
            detailHasModel = okMount == true
            if d then detailDist = d end
            if shift then detailCamShift = shift end
        end

        refreshSkinBrowserState = function(recheck3D)
            local activeFin = getActiveFinishForWeapon(selectedWeaponId)
            local q = string.lower(searchText or "")
            local order = 0
            for _, card in ipairs(cardList) do
                local matches = (q == "")
                    or string.find(string.lower(card.finish.name), q, 1, true) ~= nil
                    or string.find(string.lower(card.finish.id), q, 1, true) ~= nil
                    or string.find(string.lower(card.finish.tier), q, 1, true) ~= nil
                card.frame.Visible = matches
                if matches then
                    order = order + 1
                    card.frame.LayoutOrder = order
                end
                local isSel = (card.finish.id == activeFin)
                card.selected = isSel
                card.stroke.Color = isSel and COL.check or COL.stroke
                card.stroke.Thickness = isSel and 1.5 or 1
                card.stroke.Transparency = isSel and 0 or 0.62
                card.checkBadge.Visible = isSel
                card.checkBadge.BackgroundColor3 = COL.check
                card.titleLbl.TextColor3 = isSel and COL.white or COL.text
            end
            updateDetailPreview()
            if recheck3D then
                scheduleCardVpRefresh()
            end
        end

        refreshSkinBrowserTheme = function()
            browserBtn.BackgroundColor3 = (subTabMode == "Browser") and COL.tabActive or COL.tabInactive
            browserBtn.TextColor3 = (subTabMode == "Browser") and COL.white or COL.textDim
            browserBtnStroke.Transparency = (subTabMode == "Browser") and 0.35 or 0.75
            generalBtn.BackgroundColor3 = (subTabMode == "General") and COL.tabActive or COL.tabInactive
            generalBtn.TextColor3 = (subTabMode == "General") and COL.white or COL.textDim
            generalBtnStroke.Transparency = (subTabMode == "General") and 0.35 or 0.75
            if refreshSkinBrowserState then
                refreshSkinBrowserState(false)
            end
        end

        for i, fin in ipairs(finishList) do
            local cardBtn = make("TextButton", {
                BackgroundColor3 = COL.widget,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = i,
                ClipsDescendants = true,
                ZIndex = 3,
            }, skinGridScroll)
            registerTheme(cardBtn, "BackgroundColor3", "widget")
            registerCorner(corner(cardBtn, R_FRAME), R_FRAME)

            local cardStroke = make("UIStroke", {
                Color = COL.stroke,
                Thickness = 1,
                Transparency = 0.62,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                LineJoinMode = Enum.LineJoinMode.Round,
            }, cardBtn)

            local thumbHolder = make("Frame", {
                Position = UDim2.fromOffset(4, 4),
                Size = UDim2.new(1, -8, 1, -24),
                BackgroundTransparency = 1,
                ZIndex = 4,
            }, cardBtn)

            local fallbackSwatch = make("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(32, 32),
                BackgroundColor3 = fin.color,
                BorderSizePixel = 0,
                ZIndex = 4,
            }, thumbHolder)
            registerCorner(corner(fallbackSwatch, 6), 6)

            local swatchDot = make("Frame", {
                Position = UDim2.fromOffset(5, 5),
                Size = UDim2.fromOffset(8, 8),
                BackgroundColor3 = fin.color,
                BorderSizePixel = 0,
                ZIndex = 6,
            }, cardBtn)
            corner(swatchDot, 4)

            local checkBadge = make("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -5, 0, 5),
                Size = UDim2.fromOffset(16, 16),
                BackgroundColor3 = COL.check,
                BorderSizePixel = 0,
                Visible = false,
                ZIndex = 7,
            }, cardBtn)
            corner(checkBadge, 8)
            makeText({
                Size = UDim2.fromScale(1, 1),
                Text = "✓",
                TextColor3 = COL.white,
                TextXAlignment = Enum.TextXAlignment.Center,
                ZIndex = 8,
            }, checkBadge, "✓", 11)

            local titleLbl = makeText({
                Position = UDim2.new(0, 4, 1, -18),
                Size = UDim2.new(1, -8, 0, 15),
                Text = fin.name,
                TextColor3 = COL.text,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 6,
            }, cardBtn, fin.name, 10)

            local cardEntry = {
                finish = fin,
                frame = cardBtn,
                stroke = cardStroke,
                thumbHolder = thumbHolder,
                fallbackSwatch = fallbackSwatch,
                checkBadge = checkBadge,
                titleLbl = titleLbl,
                selected = false,
            }
            table.insert(cardList, cardEntry)

            cardBtn.MouseEnter:Connect(function()
                cardBtn.BackgroundColor3 = COL.widgetHover
            end)
            cardBtn.MouseLeave:Connect(function()
                cardBtn.BackgroundColor3 = COL.widget
            end)
            cardBtn.MouseButton1Click:Connect(function()
                skinShared.savedWeapons[selectedWeaponId] = fin.id
                skinShared.dirty = true
                local enableEntry = configEntries["skin_changer_enable"]
                if enableEntry and not enableEntry.ctrl.checked then
                    enableEntry.ctrl.setChecked(true, false)
                elseif not enableEntry and not cfgVal.skin_changer_enable then
                    cfgVal.skin_changer_enable = true
                    pendingConfigValues["skin_changer_enable"] = true
                    cfgGen.n += 1
                end
                if not cfgVal.skin_changer_use_saved then
                    local finEntry = configEntries["skin_changer_finish"]
                    if finEntry then
                        finEntry.ctrl.setValue(fin.id, false)
                    else
                        cfgVal.skin_changer_finish = fin.id
                        pendingConfigValues["skin_changer_finish"] = fin.id
                        cfgGen.n += 1
                    end
                end
                if scheduleAutoSave then
                    scheduleAutoSave()
                end
                refreshSkinBrowserState(false)
            end)
        end

        searchBox:GetPropertyChangedSignal("Text"):Connect(function()
            searchText = searchBox.Text
            refreshSkinBrowserState(true)
        end)

        local lastAutoSyncedHeld = curHeld
        local function syncToHeldWeapon(force)
            local held = detectHeldWeaponId()
            if type(held) == "string" and weaponById[held] then
                if force or (held ~= lastAutoSyncedHeld) or (force == nil and selectedWeaponId ~= held) then
                    lastAutoSyncedHeld = held
                    selectedWeaponId = held
                    if selectedCategory ~= "All" and weaponById[held].category ~= selectedCategory then
                        selectedCategory = "All"
                        ddCat.setValue("All", true)
                        ddWeapon.setOptions(getWeaponOptionsForCategory("All"), getDisplayForWeaponId(held), true)
                    else
                        ddWeapon.setValue(getDisplayForWeaponId(held), true)
                    end
                    return true
                end
            end
            return false
        end

        applyAllBtn.MouseButton1Click:Connect(function()
            local activeFin = getActiveFinishForWeapon(selectedWeaponId)
            for _, w in ipairs(weaponEntries) do
                skinShared.savedWeapons[w.id] = activeFin
            end
            skinShared.dirty = true
            local enableEntry = configEntries["skin_changer_enable"]
            if enableEntry and not enableEntry.ctrl.checked then
                enableEntry.ctrl.setChecked(true, false)
            elseif not enableEntry and not cfgVal.skin_changer_enable then
                cfgVal.skin_changer_enable = true
                pendingConfigValues["skin_changer_enable"] = true
                cfgGen.n += 1
            end
            local finEntry = configEntries["skin_changer_finish"]
            if finEntry then
                finEntry.ctrl.setValue(activeFin, false)
            else
                cfgVal.skin_changer_finish = activeFin
                pendingConfigValues["skin_changer_finish"] = activeFin
                cfgGen.n += 1
            end
            if scheduleAutoSave then scheduleAutoSave() end
            refreshSkinBrowserState(false)
        end)

        syncBtn.MouseButton1Click:Connect(function()
            if syncToHeldWeapon(true) then
                refreshSkinBrowserState(true)
            end
        end)

        skinShared.syncToHeld = syncToHeldWeapon

        local function releaseAllSkinViewports()
            releaseAllCardVps()
            if detailHasModel then
                detailHasModel = false
                for _, ch in ipairs(detailVp:GetChildren()) do
                    if not ch:IsA("Camera") then
                        ch:Destroy()
                    end
                end
            end
        end
        skinShared.releaseVps = releaseAllSkinViewports

        local function setSubTab(mode)
            subTabMode = mode
            local isBrowser = (mode == "Browser")
            browserPanel.Visible = isBrowser
            generalPanel.Visible = not isBrowser
            pageSkins.ScrollingEnabled = not isBrowser
            if isBrowser then
                pageSkins.CanvasPosition = Vector2.zero
                if refreshSkinBrowserState then
                    refreshSkinBrowserState(true)
                else
                    scheduleCardVpRefresh()
                end
            else
                releaseAllSkinViewports()
            end
            refreshSkinBrowserTheme()
        end
        browserBtn.MouseButton1Click:Connect(function() setSubTab("Browser") end)
        generalBtn.MouseButton1Click:Connect(function() setSubTab("General") end)

        local secSkin = buildSection(generalPanel, 1, "Skin Changer", true)
        local rSkinTop = makeRow(secSkin, 1)
        registerConfig("skin_changer_enable", "checkbox", buildCheckbox(rSkinTop, UDim2.fromScale(0, 0), UDim2.new(SPLIT_X, 0, 1, 0), false, "Enable skin changer", function()
            if refreshSkinBrowserState then refreshSkinBrowserState(false) end
        end))
        registerConfig("skin_changer_world", "checkbox", buildCheckbox(rSkinTop, UDim2.new(SPLIT_X, 8, 0, 0), UDim2.new(1 - SPLIT_X, -8, 1, 0), true, "Apply to world gun"))
        registerConfig("skin_changer_finish", "dropdown", buildDropdown(makeRow(secSkin, 2), win, uiScale, UDim2.fromOffset(0, 1), UDim2.new(1, 0, 0, DD_H), "Chrome", finishDropdownOpts, "Default finish", function()
            if refreshSkinBrowserState then refreshSkinBrowserState(false) end
        end))
        local rSkinMode = makeRow(secSkin, 3)
        registerConfig("skin_changer_per_weapon", "checkbox", buildCheckbox(rSkinMode, UDim2.fromScale(0, 0), UDim2.new(SPLIT_X, 0, 1, 0), true, "Per-weapon viewmodels"))
        registerConfig("skin_changer_use_saved", "checkbox", buildCheckbox(rSkinMode, UDim2.new(SPLIT_X, 8, 0, 0), UDim2.new(1 - SPLIT_X, -8, 1, 0), true, "Use saved gun skins", function()
            if refreshSkinBrowserState then refreshSkinBrowserState(false) end
        end))
        buildButton(secSkin, 4, "Clear finish for selected gun", function()
            skinShared.savedWeapons[selectedWeaponId] = nil
            skinShared.dirty = true
            if scheduleAutoSave then scheduleAutoSave() end
            refreshSkinBrowserState(false)
        end)
        buildButton(secSkin, 5, "Reapply skins now", function()
            skinShared.dirty = true
            refreshSkinBrowserState(false)
        end)
        buildButton(secSkin, 6, "Reset all skins", function()
            table.clear(skinShared.savedWeapons)
            for _, k in ipairs({ "skin_changer_enable", "skin_custom_enable", "skin_arms_enable", "skin_char_enable" }) do
                local e = configEntries[k]
                if e and e.ctrl.checked then
                    e.ctrl.setChecked(false, false)
                elseif cfgVal[k] then
                    cfgVal[k] = false
                    pendingConfigValues[k] = false
                    cfgGen.n += 1
                end
            end
            skinShared.resetAll = true
            skinShared.dirty = true
            if scheduleAutoSave then scheduleAutoSave() end
            refreshSkinBrowserState(false)
        end)

        local secPaint = buildSection(generalPanel, 2, "Custom Paint & Colors", false)
        local paintColors = { "Cyan", "Crimson", "Gold", "Neon Purple", "Emerald", "Ice White", "Obsidian", "Rose", "Orange", "Rainbow" }
        local paintMats = { "Keep", "SmoothPlastic", "Neon", "ForceField", "Metal", "Foil", "Glass" }
        registerConfig("skin_custom_enable", "checkbox", buildCheckbox(makeRow(secPaint, 1), UDim2.fromScale(0, 0), UDim2.new(1, 0, 1, 0), false, "Custom gun paint"))
        registerConfig("skin_custom_color", "dropdown", buildDropdown(makeRow(secPaint, 2), win, uiScale, UDim2.fromOffset(0, 1), UDim2.new(1, 0, 0, DD_H), "Cyan", paintColors, "Paint color"))
        registerConfig("skin_custom_material", "dropdown", buildDropdown(makeRow(secPaint, 3), win, uiScale, UDim2.fromOffset(0, 1), UDim2.new(1, 0, 0, DD_H), "Keep", paintMats, "Paint material"))
        registerConfig("skin_custom_reflectance", "slider", buildSlider(secPaint, 4, 0, 100, 15, "Paint reflectance", "percent"))
        registerConfig("skin_arms_enable", "checkbox", buildCheckbox(makeRow(secPaint, 5), UDim2.fromScale(0, 0), UDim2.new(1, 0, 1, 0), false, "Custom arms / gloves"))
        registerConfig("skin_arms_color", "dropdown", buildDropdown(makeRow(secPaint, 6), win, uiScale, UDim2.fromOffset(0, 1), UDim2.new(1, 0, 0, DD_H), "Obsidian", paintColors, "Arms color"))
        registerConfig("skin_arms_material", "dropdown", buildDropdown(makeRow(secPaint, 7), win, uiScale, UDim2.fromOffset(0, 1), UDim2.new(1, 0, 0, DD_H), "Keep", paintMats, "Arms material"))
        registerConfig("skin_char_enable", "checkbox", buildCheckbox(makeRow(secPaint, 8), UDim2.fromScale(0, 0), UDim2.new(1, 0, 1, 0), false, "Custom character (3rd person)"))
        registerConfig("skin_char_color", "dropdown", buildDropdown(makeRow(secPaint, 9), win, uiScale, UDim2.fromOffset(0, 1), UDim2.new(1, 0, 0, DD_H), "Cyan", paintColors, "Character color"))
        registerConfig("skin_char_material", "dropdown", buildDropdown(makeRow(secPaint, 10), win, uiScale, UDim2.fromOffset(0, 1), UDim2.new(1, 0, 0, DD_H), "Keep", paintMats, "Character material"))

        setSubTab("Browser")
        task.defer(function()
            if refreshSkinBrowserState then
                refreshSkinBrowserState(true)
            end
        end)

        local nextHeldPoll = 0
        local rotConn
        rotConn = RunService.RenderStepped:Connect(function(dt)
            if not screenGui.Parent then
                rotConn:Disconnect()
                return
            end
            if not (win.Visible and not collapsed and pageSkins.Visible) then
                return
            end
            local now = os.clock()
            if now >= nextHeldPoll then
                nextHeldPoll = now + 0.35
                if syncToHeldWeapon(false) and refreshSkinBrowserState then
                    refreshSkinBrowserState(true)
                end
            end
            if subTabMode == "Browser" and detailHasModel and not detailDragging and now >= detailResumeAt then
                detailYaw = detailYaw + dt * 0.4
                detailCam.CFrame = CFrame.Angles(0, detailYaw, 0) * CFrame.new(detailCamShift.X, detailCamShift.Y, detailDist)
            end
        end)
    end

    function Window:RefreshSkins()
        if skinShared and skinShared.syncToHeld then
            skinShared.syncToHeld(false)
        end
        if refreshSkinBrowserState then
            refreshSkinBrowserState(true)
        end
    end

    local function applyCornerMultiplier()
        local ratio = styleState.rounded and (styleState.radius / 2) or 0
        for _, item in ipairs(cornerBindings) do
            if item.corner and item.corner.Parent then
                local target = math.clamp(math.floor(item.base * ratio + 0.5), 0, 5)
                item.corner.CornerRadius = UDim.new(0, target)
            end
        end
        local tr = titleCorner.CornerRadius.Offset
        titleSquare.Size = UDim2.new(1, 0, 0, math.max(tr, 1))
        titleSquare.Visible = (not collapsed) and tr > 0
        keybindsHud.hdrCover.Size = UDim2.new(1, 0, 0, math.max(tr, 1))
        keybindsHud.hdrCover.Visible = tr > 0
        spectatorsHud.hdrCover.Size = UDim2.new(1, 0, 0, math.max(tr, 1))
        spectatorsHud.hdrCover.Visible = tr > 0
    end
    syncLazyTabStyle = applyCornerMultiplier

    local function applyOpacity()
        if styleState.transparent then
            local tr = math.clamp(1 - (styleState.opacity / 100), 0.04, 0.85)
            bodyBg.BackgroundTransparency = tr
            keybindsHud.bg.BackgroundTransparency = tr
            spectatorsHud.bg.BackgroundTransparency = tr
        else
            bodyBg.BackgroundTransparency = 0
            keybindsHud.bg.BackgroundTransparency = 0
            spectatorsHud.bg.BackgroundTransparency = 0
        end
    end

    local refreshConfigRows
    local function applyAccentPreset(presetName)
        local preset = ACCENT_PRESETS[presetName]
        if not preset then
            return
        end
        for k, v in pairs(preset) do
            COL[k] = v
        end
        for _, binding in ipairs(themeBindings) do
            if binding.obj and binding.obj.Parent and COL[binding.key] then
                binding.obj[binding.prop] = COL[binding.key]
            end
        end
        for i, item in ipairs(tabBtns) do
            local col = (i == activeTabIdx) and COL.tabActive or COL.tabInactive
            item.btn.BackgroundColor3 = col
            item.cover.BackgroundColor3 = col
        end
        for _, dd in ipairs(dropdownRegistry) do
            if dd.refreshTheme then
                dd.refreshTheme()
            end
        end
        if refreshConfigRows then
            refreshConfigRows()
        end
        refreshKeybindsHud()
        spectatorsHud.refresh()
        if refreshSkinBrowserTheme then
            refreshSkinBrowserTheme()
        end
    end

    local initConfigsPending = nil

    function Window:BuildStyleAndConfigSections(pageObj, styleOrder, cfgOrder)
        local pageSettings = pageObj._frame

        local secStyle = buildSection(pageSettings, styleOrder or 4, "GUI Settings", true)
        local rSt1 = makeRow(secStyle, 1)
        registerConfig("ui_rounded", "checkbox", buildCheckbox(rSt1, UDim2.fromScale(0, 0), UDim2.new(SPLIT_X, 0, 1, 0), true, "Rounded corners", function(on)
            styleState.rounded = on
            applyCornerMultiplier()
        end))
        registerConfig("ui_outline", "checkbox", buildCheckbox(rSt1, UDim2.new(SPLIT_X, 8, 0, 0), UDim2.new(1 - SPLIT_X, -8, 1, 0), true, "Outline", function(on)
            winStroke.Enabled = on
            keybindsHud.stroke.Enabled = on
            spectatorsHud.stroke.Enabled = on
        end))
        registerConfig("ui_corner_radius", "slider", buildSlider(secStyle, 2, 0, 5, 2, "Corner radius", "px", function(v)
            styleState.radius = v
            applyCornerMultiplier()
        end))
        local rAcc = makeRow(secStyle, 3)
        registerConfig("ui_accent_color", "dropdown", buildDropdown(rAcc, win, uiScale, UDim2.fromOffset(0, 1), UDim2.new(SPLIT_X, 0, 0, DD_H), "Midnight", { "Midnight", "Ocean", "Crimson", "Emerald", "Amethyst", "Sunset", "Mono" }, "Theme", function(opt)
            applyAccentPreset(opt)
        end))
        registerConfig("ui_scale", "slider", buildSlider(secStyle, 4, 0.75, 1.75, SCALE, "UI Scale", "x", function(v)
            SCALE = v
            uiScale.Scale = v
            keybindsHud.scale.Scale = v
            spectatorsHud.scale.Scale = v
            local minStroke = (v < 1) and (1 / math.max(v, 0.5)) or 1
            winStroke.Thickness = minStroke
            keybindsHud.stroke.Thickness = minStroke
            spectatorsHud.stroke.Thickness = minStroke
            tabUnderline.Size = UDim2.new(1, -PAD * 2, 0, (v < 1) and math.ceil(1 / math.max(v, 0.5)) or 1)
        end))
        local rWinT = makeRow(secStyle, 5)
        registerConfig("ui_transparent", "checkbox", buildCheckbox(rWinT, UDim2.fromScale(0, 0), UDim2.new(1, 0, 1, 0), true, "Transparent", function(on)
            styleState.transparent = on
            applyOpacity()
        end))
        registerConfig("ui_opacity", "slider", buildSlider(secStyle, 6, 20, 100, 94, "Opacity", "percent", function(v)
            styleState.opacity = v
            applyOpacity()
        end))

        local secCfg = buildSection(pageSettings, cfgOrder or 5, "Configs", true)
        local CONFIG_ROOT = "NerestPC_" .. tostring(game.PlaceId)
        local CONFIG_DIR = CONFIG_ROOT .. "/Configs"
        local META_FILE = CONFIG_ROOT .. "/autoload.json"
        local DEFAULT_CONFIG_NAME = "mode_" .. tostring(game.PlaceId)
        local hasFS = (type(isfolder) == "function"
            and type(makefolder) == "function"
            and type(writefile) == "function"
            and type(readfile) == "function"
            and type(isfile) == "function"
            and type(listfiles) == "function")
        local memoryConfigs = {}
        local memoryMetaJson = nil
        local configRows = {}
        local selectedCfgName = nil
        local suppressAutoSave = false
        local autoSaveToken = 0
        local autoMeta = {
            autoSave = true,
            autoLoad = true,
            lastConfig = nil,
            byPlace = {},
        }

        local function ensureConfigDir()
            if not hasFS then return false end
            pcall(function()
                if not isfolder(CONFIG_ROOT) then makefolder(CONFIG_ROOT) end
                if not isfolder(CONFIG_DIR) then makefolder(CONFIG_DIR) end
            end)
            return true
        end

        local function saveAutoMeta()
            local okEnc, encoded = pcall(HttpService.JSONEncode, HttpService, autoMeta)
            if not okEnc then return end
            if hasFS then
                ensureConfigDir()
                pcall(writefile, META_FILE, encoded)
            else
                memoryMetaJson = encoded
            end
        end

        local function loadAutoMeta()
            local raw
            if hasFS then
                ensureConfigDir()
                if isfile(META_FILE) then
                    local okR, content = pcall(readfile, META_FILE)
                    if okR then raw = content end
                end
            else
                raw = memoryMetaJson
            end
            if type(raw) == "string" and raw ~= "" then
                local okDec, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
                if okDec and type(decoded) == "table" then
                    if type(decoded.autoSave) == "boolean" then autoMeta.autoSave = decoded.autoSave end
                    if type(decoded.autoLoad) == "boolean" then autoMeta.autoLoad = decoded.autoLoad end
                    if type(decoded.lastConfig) == "string" and decoded.lastConfig ~= "" then autoMeta.lastConfig = decoded.lastConfig end
                    if type(decoded.byPlace) == "table" then autoMeta.byPlace = decoded.byPlace end
                end
            end
        end
        loadAutoMeta()

        local function sanitizeConfigName(raw)
            if type(raw) ~= "string" then return nil end
            local s = raw:match("^%s*(.-)%s*$")
            s = s:gsub("%.json$", ""):gsub("%.cfg$", "")
            s = s:gsub("[^%w%._%- ]", "_")
            s = s:match("^%s*(.-)%s*$")
            if s == "" then return nil end
            return s
        end

        local function serializeConfig()
            local values = {}
            for key, val in pairs(cfgVal) do values[key] = val end
            for key, val in pairs(pendingConfigValues) do values[key] = val end
            for key, entry in pairs(configEntries) do
                if entry.kind == "checkbox" then
                    values[key] = entry.ctrl.checked
                elseif entry.kind == "slider" or entry.kind == "dropdown" or entry.kind == "textbox" then
                    values[key] = entry.ctrl.value
                elseif entry.kind == "keybind" then
                    values[key] = { key = entry.ctrl.key, mode = entry.ctrl.mode }
                end
            end
            local savedSkins = {}
            if skinShared and type(skinShared.savedWeapons) == "table" then
                for w, f in pairs(skinShared.savedWeapons) do
                    if type(w) == "string" and type(f) == "string" then savedSkins[w] = f end
                end
            end
            return {
                version = 1,
                placeId = game.PlaceId,
                mode = currentModeName,
                window = { width = curWinW, height = curWinH },
                values = values,
                savedSkins = savedSkins,
            }
        end

        local function applyConfigData(data)
            if type(data) ~= "table" or type(data.values) ~= "table" then return false end
            suppressAutoSave = true
            local okApply = pcall(function()
                for key, val in pairs(data.values) do
                    local entry = configEntries[key]
                    if entry then
                        if entry.kind == "checkbox" and type(val) == "boolean" then
                            entry.ctrl.setChecked(val, false)
                        elseif entry.kind == "slider" and type(val) == "number" then
                            entry.ctrl.setValue(val, false)
                        elseif entry.kind == "dropdown" and type(val) == "string" then
                            entry.ctrl.setValue(val, false)
                        elseif entry.kind == "keybind" and type(val) == "table" then
                            entry.ctrl.setBind(val.key, val.mode, false)
                        elseif entry.kind == "textbox" and type(val) == "string" then
                            entry.ctrl.setValue(val, false)
                        end
                    else
                        pendingConfigValues[key] = val
                        if type(val) == "boolean" or type(val) == "number" or type(val) == "string" then
                            cfgVal[key] = val
                        end
                    end
                end
                if type(data.savedSkins) == "table" and skinShared then
                    table.clear(skinShared.savedWeapons)
                    for w, f in pairs(data.savedSkins) do
                        if type(w) == "string" and type(f) == "string" then skinShared.savedWeapons[w] = f end
                    end
                    skinShared.dirty = true
                end
                if type(data.window) == "table" then
                    local nw = tonumber(data.window.width)
                    local nh = tonumber(data.window.height)
                    if nw and nh then
                        curWinW = math.clamp(math.floor(nw + 0.5), MIN_W, MAX_W)
                        curWinH = math.clamp(math.floor(nh + 0.5), MIN_H, MAX_H)
                        if not collapsed then targetWinSize = UDim2.fromOffset(curWinW, curWinH) end
                    end
                end
            end)
            for key, entry in pairs(configEntries) do syncCfgEntry(key, entry.kind, entry.ctrl) end
            cfgGen.n += 1
            suppressAutoSave = false
            refreshKeybindsHud()
            if refreshSkinBrowserState then refreshSkinBrowserState(false) end
            return okApply
        end

        local function listSavedConfigs()
            local found = {}
            if hasFS then
                ensureConfigDir()
                local ok, files = pcall(listfiles, CONFIG_DIR)
                if ok and type(files) == "table" then
                    for _, path in ipairs(files) do
                        local fname = tostring(path):match("([^/\\]+)$")
                        if fname then
                            local stem = fname:match("^(.+)%.json$") or fname:match("^(.+)%.cfg$")
                            if stem and stem ~= "" then table.insert(found, stem) end
                        end
                    end
                end
            else
                for k in pairs(memoryConfigs) do table.insert(found, k) end
            end
            table.sort(found, function(a, b) return a:lower() < b:lower() end)
            return found
        end

        local nameBoxHolder = make("Frame", {
            Size = UDim2.new(1, 0, 0, 22),
            BackgroundColor3 = COL.widget,
            BorderSizePixel = 0,
            LayoutOrder = 1,
            ZIndex = 2,
        }, secCfg)
        local nbCorner = corner(nameBoxHolder, R_FRAME)
        registerCorner(nbCorner, R_FRAME)
        registerTheme(nameBoxHolder, "BackgroundColor3", "widget")

        local nameStroke = make("UIStroke", {
            Color = COL.underline,
            Thickness = 1,
            Transparency = 0.6,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            LineJoinMode = Enum.LineJoinMode.Round,
        }, nameBoxHolder)
        registerTheme(nameStroke, "Color", "underline")

        local nameBox = make("TextBox", {
            Position = UDim2.fromOffset(7, 0),
            Size = UDim2.new(1, -14, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            PlaceholderText = "Config name (e.g. survive_zombie)",
            PlaceholderColor3 = COL.textDim,
            TextColor3 = COL.text,
            ClearTextOnFocus = false,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 3,
        }, nameBoxHolder)
        applyFontObject(nameBox, FONT_SIZE)
        nameBox.Focused:Connect(function() tween(nameStroke, 0.12, { Transparency = 0.1 }) end)
        nameBox.FocusLost:Connect(function() tween(nameStroke, 0.12, { Transparency = 0.6 }) end)

        local autoRow = makeRow(secCfg, 2)
        buildCheckbox(autoRow, UDim2.fromScale(0, 0), UDim2.new(SPLIT_X, 0, 1, 0), autoMeta.autoSave, "Auto-save", function(on)
            autoMeta.autoSave = on
            saveAutoMeta()
            if on then
                if scheduleAutoSave then scheduleAutoSave() end
            else
                autoSaveToken = autoSaveToken + 1
            end
        end)
        buildCheckbox(autoRow, UDim2.new(SPLIT_X, 8, 0, 0), UDim2.new(1 - SPLIT_X, -8, 1, 0), autoMeta.autoLoad, "Auto-load", function(on)
            autoMeta.autoLoad = on
            saveAutoMeta()
        end)

        local actRow1 = makeRow(secCfg, 3, BTN_H)
        local actRow2 = makeRow(secCfg, 4, BTN_H)
        local cfgListWrap = make("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 5,
            ZIndex = 2,
        }, secCfg)
        make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, cfgListWrap)

        local statusLbl = makeText({
            Size = UDim2.new(1, 0, 0, 16),
            Text = "",
            TextColor3 = COL.textDim,
            LayoutOrder = 6,
            ZIndex = 2,
        }, secCfg)

        refreshConfigRows = function()
            for _, item in ipairs(configRows) do
                local active = (item.name == selectedCfgName)
                item.lbl.TextColor3 = active and COL.white or COL.text
                tween(item.btn, 0.1, { BackgroundColor3 = active and COL.tabActive or COL.widget })
            end
        end

        local function rebuildConfigList()
            for _, child in ipairs(cfgListWrap:GetChildren()) do
                if not child:IsA("UIListLayout") then child:Destroy() end
            end
            configRows = {}
            local names = listSavedConfigs()
            if #names == 0 then
                selectedCfgName = nil
                makeText({
                    Size = UDim2.new(1, 0, 0, 18),
                    Text = "No saved configs yet",
                    TextColor3 = COL.textDim,
                    LayoutOrder = 1,
                    ZIndex = 2,
                }, cfgListWrap)
                return names
            end
            local stillExists = false
            for _, n in ipairs(names) do
                if n == selectedCfgName then stillExists = true break end
            end
            if not stillExists then selectedCfgName = names[1] end
            for i, cfgName in ipairs(names) do
                local active = (cfgName == selectedCfgName)
                local row = make("TextButton", {
                    Size = UDim2.new(1, 0, 0, BTN_H),
                    BackgroundColor3 = active and COL.tabActive or COL.widget,
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = false,
                    LayoutOrder = i,
                    ZIndex = 2,
                }, cfgListWrap)
                local rc = corner(row, R_FRAME)
                registerCorner(rc, R_FRAME)
                local lbl = makeText({
                    Position = UDim2.fromOffset(8, 0),
                    Size = UDim2.new(1, -16, 1, 0),
                    Text = cfgName,
                    TextColor3 = active and COL.white or COL.text,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 3,
                }, row)
                configRows[i] = { btn = row, lbl = lbl, name = cfgName }
                row.MouseEnter:Connect(function() if selectedCfgName ~= cfgName then row.BackgroundColor3 = COL.widgetHover end end)
                row.MouseLeave:Connect(function() if selectedCfgName ~= cfgName then row.BackgroundColor3 = COL.widget end end)
                row.MouseButton1Click:Connect(function()
                    selectedCfgName = cfgName
                    nameBox.Text = cfgName
                    refreshConfigRows()
                    statusLbl.Text = "Selected: " .. cfgName
                end)
            end
            return names
        end

        local function resolveTargetName()
            return sanitizeConfigName(nameBox.Text) or sanitizeConfigName(selectedCfgName)
        end

        local function saveConfigByName(target, isAuto)
            local okEnc, jsonStr = pcall(HttpService.JSONEncode, HttpService, serializeConfig())
            if not okEnc then statusLbl.Text = "Failed to encode config" return false end
            if hasFS then
                ensureConfigDir()
                local okW = pcall(writefile, CONFIG_DIR .. "/" .. target .. ".json", jsonStr)
                if not okW then statusLbl.Text = "Write failed: " .. target return false end
            else
                memoryConfigs[target] = jsonStr
            end
            selectedCfgName = target
            if not isAuto or nameBox.Text == "" then nameBox.Text = target end
            autoMeta.lastConfig = target
            autoMeta.byPlace[tostring(game.PlaceId)] = target
            saveAutoMeta()
            local hasRow = false
            for _, item in ipairs(configRows) do
                if item.name == target then hasRow = true break end
            end
            if hasRow then refreshConfigRows() else rebuildConfigList() end
            statusLbl.Text = (isAuto and "Auto-saved: " or "Saved: ") .. target
            return true
        end

        local function loadConfigByName(target, isAuto)
            local raw
            if hasFS then
                ensureConfigDir()
                local pJson = CONFIG_DIR .. "/" .. target .. ".json"
                local pCfg = CONFIG_DIR .. "/" .. target .. ".cfg"
                local path = isfile(pJson) and pJson or (isfile(pCfg) and pCfg or nil)
                if not path then statusLbl.Text = "Not found: " .. target return false end
                local okR, content = pcall(readfile, path)
                if not okR then statusLbl.Text = "Read failed: " .. target return false end
                raw = content
            else
                raw = memoryConfigs[target]
                if not raw then statusLbl.Text = "Not found: " .. target return false end
            end
            local okDec, data = pcall(HttpService.JSONDecode, HttpService, raw)
            if not okDec or not applyConfigData(data) then statusLbl.Text = "Invalid config: " .. target return false end
            selectedCfgName = target
            nameBox.Text = target
            autoMeta.lastConfig = target
            autoMeta.byPlace[tostring(game.PlaceId)] = target
            saveAutoMeta()
            refreshConfigRows()
            statusLbl.Text = (isAuto and "Auto-loaded: " or "Loaded: ") .. target
            return true
        end

        scheduleAutoSave = function()
            if suppressAutoSave or not autoMeta.autoSave then return end
            autoSaveToken = autoSaveToken + 1
            local token = autoSaveToken
            task.delay(0.35, function()
                if token ~= autoSaveToken or not screenGui.Parent then return end
                if suppressAutoSave or not autoMeta.autoSave then return end
                saveConfigByName(resolveTargetName() or DEFAULT_CONFIG_NAME, true)
            end)
        end

        local saveBtn = buildButton(actRow1, 1, "Save config", function()
            local target = resolveTargetName()
            if not target then statusLbl.Text = "Enter a config name first"; tween(nameStroke, 0.12, { Transparency = 0 }); return end
            saveConfigByName(target, false)
        end)
        saveBtn.Size = UDim2.new(0.5, -3, 0, BTN_H)

        local loadBtn = buildButton(actRow1, 2, "Load config", function()
            local target = resolveTargetName()
            if not target then statusLbl.Text = "Select or enter a config"; return end
            loadConfigByName(target, false)
        end)
        loadBtn.Position = UDim2.new(0.5, 3, 0, 0)
        loadBtn.Size = UDim2.new(0.5, -3, 0, BTN_H)

        local delBtn = buildButton(actRow2, 1, "Delete config", function()
            local target = resolveTargetName()
            if not target then statusLbl.Text = "Select a config to delete"; return end
            if hasFS then
                ensureConfigDir()
                local pJson = CONFIG_DIR .. "/" .. target .. ".json"
                local pCfg = CONFIG_DIR .. "/" .. target .. ".cfg"
                if type(delfile) == "function" then
                    if isfile(pJson) then pcall(delfile, pJson)
                    elseif isfile(pCfg) then pcall(delfile, pCfg)
                    else statusLbl.Text = "Not found: " .. target; return end
                else
                    statusLbl.Text = "delfile unsupported"; return
                end
            else
                if not memoryConfigs[target] then statusLbl.Text = "Not found: " .. target; return end
                memoryConfigs[target] = nil
            end
            if selectedCfgName == target then selectedCfgName = nil end
            if sanitizeConfigName(nameBox.Text) == target then nameBox.Text = "" end
            if autoMeta.lastConfig == target then autoMeta.lastConfig = nil end
            if autoMeta.byPlace[tostring(game.PlaceId)] == target then autoMeta.byPlace[tostring(game.PlaceId)] = nil end
            saveAutoMeta()
            rebuildConfigList()
            statusLbl.Text = "Deleted: " .. target
        end)
        delBtn.Size = UDim2.new(0.5, -3, 0, BTN_H)

        local refreshBtn = buildButton(actRow2, 2, "Refresh list", function()
            local names = rebuildConfigList()
            statusLbl.Text = string.format("Found %d config(s)", #names)
        end)
        refreshBtn.Position = UDim2.new(0.5, 3, 0, 0)
        refreshBtn.Size = UDim2.new(0.5, -3, 0, BTN_H)

        initConfigsPending = function()
            local initNames = rebuildConfigList()
            local autoLoaded = false
            if autoMeta.autoLoad and #initNames > 0 then
                local preferred = autoMeta.byPlace[tostring(game.PlaceId)] or autoMeta.lastConfig
                if preferred then
                    for _, n in ipairs(initNames) do
                        if n == preferred then
                            autoLoaded = loadConfigByName(preferred, true)
                            break
                        end
                    end
                end
            end
            if not autoLoaded and #initNames == 0 then
                saveConfigByName(DEFAULT_CONFIG_NAME, true)
            elseif not autoLoaded then
                statusLbl.Text = hasFS
                    and string.format("Folder: %s (%d)", CONFIG_DIR, #initNames)
                    or string.format("Memory mode (%d)", #initNames)
            end
        end
    end

    -- Resize / Drag / Mouse / Keybind runtime

    local gripSlices = {
        makeBar(gripHolder, 1.5, 9.0, 9.0, 1.5, 1.5, COL.underline, 12, true),
        makeBar(gripHolder, 5.2, 9.0, 9.0, 5.2, 1.5, COL.underline, 12, true),
    }
    for _, slice in ipairs(gripSlices) do
        slice.BackgroundTransparency = 0.2
        registerTheme(slice, "BackgroundColor3", "underline")
    end

    local sizeBadge = makeText({
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -18, 1, -3),
        Size = UDim2.fromOffset(72, 14),
        Text = "",
        TextColor3 = COL.textDim,
        TextSize = 10,
        TextTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 12,
    }, bodyWrap)

    local function setGripActive(active)
        local col = active and COL.check or COL.underline
        local tr = active and 0 or 0.2
        for _, slice in ipairs(gripSlices) do
            slice.BackgroundColor3 = col
            slice.BackgroundTransparency = tr
        end
    end

    local cornerHit = make("TextButton", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 4, 1, 4),
        Size = UDim2.fromOffset(18, 18),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 22,
    }, win)

    local rightHit = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 4, 0, TITLE_H),
        Size = UDim2.new(0, 8, 1, -(TITLE_H + 14)),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 21,
    }, win)

    local bottomHit = make("TextButton", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 4),
        Size = UDim2.new(1, -14, 0, 8),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 21,
    }, win)

    local dragging = false
    local dragIsTouch = false
    local dragButton = nil
    local dragStart, startPos
    local resizingMode = nil
    local resizeIsTouch = false
    local resizeStart, resizeStartW, resizeStartH

    local function finishResize()
        if not resizingMode then
            return
        end
        resizingMode = nil
        setGripActive(false)
        tween(sizeBadge, 0.2, { TextTransparency = 1 })
        if scheduleAutoSave then
            scheduleAutoSave()
        end
    end

    local freeGuiMouse

    local function forceGameMouse()
        UserInputService.ModalEnabled = false
        view.uiOpen = is_native_ui_open()
        if GuiService.MenuIsOpen then
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
            UserInputService.MouseIconEnabled = true
        else
            UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
            UserInputService.MouseIconEnabled = false
        end
    end

    local function resetInputCapture()
        if activeKeybindListener then
            activeKeybindListener.stopListening()
        end
        closeAllDropdowns()
        local focusedTextBox = UserInputService:GetFocusedTextBox()
        if focusedTextBox and focusedTextBox:IsDescendantOf(win) then
            focusedTextBox:ReleaseFocus()
        end
        if resizingMode then
            finishResize()
        end
        dragging = false
        forceGameMouse()
    end

    local function setCollapsed(value)
        collapsed = value
        if collapsed then
            resetInputCapture()
        else
            closeAllDropdowns()
            freeGuiMouse()
        end
        tween(collapseTri, 0.14, { Rotation = collapsed and -90 or 0 })
        cornerHit.Visible = not collapsed
        rightHit.Visible = not collapsed
        bottomHit.Visible = not collapsed
        local tr = titleCorner.CornerRadius.Offset
        if collapsed then
            titleSquare.Visible = false
            targetWinSize = UDim2.fromOffset(curWinW, TITLE_H)
            if skinShared and skinShared.releaseVps then
                skinShared.releaseVps()
            end
        else
            bodyWrap.Visible = true
            titleSquare.Size = UDim2.new(1, 0, 0, math.max(tr, 1))
            titleSquare.Visible = tr > 0
            applyOpacity()
            targetWinSize = UDim2.fromOffset(curWinW, curWinH)
            if skinsTabIdx and activeTabIdx == skinsTabIdx and refreshSkinBrowserState then
                task.defer(function()
                    refreshSkinBrowserState(true)
                end)
            end
        end
    end

    collapseBtn.MouseButton1Click:Connect(function()
        setCollapsed(not collapsed)
    end)

    local function beginResize(mode, input)
        if collapsed then
            return
        end
        closeAllDropdowns()
        dragging = false
        resizingMode = mode
        resizeIsTouch = (input.UserInputType == Enum.UserInputType.Touch)
        resizeStart = getPointerPos(input)
        resizeStartW = curWinW
        resizeStartH = curWinH
        setGripActive(true)
        sizeBadge.Text = string.format("%d x %d", math.floor(curWinW + 0.5), math.floor(curWinH + 0.5))
        tween(sizeBadge, 0.1, { TextTransparency = 0 })
    end

    for _, pair in ipairs({
        { btn = cornerHit, mode = "xy" },
        { btn = rightHit, mode = "x" },
        { btn = bottomHit, mode = "y" },
    }) do
        pair.btn.MouseEnter:Connect(function()
            if not collapsed then
                setGripActive(true)
            end
        end)
        pair.btn.MouseLeave:Connect(function()
            if not resizingMode then
                setGripActive(false)
            end
        end)
        pair.btn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                beginResize(pair.mode, input)
            end
        end)
    end

    local function is_interactive_at(position)
        local success, objects = pcall(function()
            return guiParent:GetGuiObjectsAtPosition(position)
        end)

        if not success or not objects then
            return false
        end

        for _, object in ipairs(objects) do
            if object:IsDescendantOf(win) and object ~= win then
                if object:IsA("GuiButton") or object:IsA("TextBox") then
                    return true
                end

                if object.Active and not object:IsA("ScrollingFrame") then
                    return true
                end
            end
        end

        return false
    end

    win.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.MouseButton2
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        if resizingMode then
            return
        end

        local ptr = getPointerPos(input)

        if input.UserInputType ~= Enum.UserInputType.MouseButton2 and is_interactive_at(ptr) then
            return
        end

        local mx, my = ptr.X, ptr.Y

        for _, button in ipairs({ closeBtn, collapseBtn }) do
            local button_position, button_size = button.AbsolutePosition, button.AbsoluteSize

            if mx >= button_position.X and mx <= button_position.X + button_size.X
                and my >= button_position.Y and my <= button_position.Y + button_size.Y then
                return
            end
        end

        dragging = true
        dragIsTouch = input.UserInputType == Enum.UserInputType.Touch
        dragButton = input.UserInputType
        dragStart = ptr
        startPos = targetWinPos
    end)

    local globalInputChangedConn = UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        if currentDrag then
            local matchesDevice = (currentDrag.isTouch and input.UserInputType == Enum.UserInputType.Touch)
                or ((not currentDrag.isTouch) and input.UserInputType == Enum.UserInputType.MouseMovement)
            if matchesDevice then
                if (not currentDrag.isTouch) and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                    local stop = currentDrag.stop
                    currentDrag = nil
                    if stop then stop() end
                else
                    currentDrag.update(input)
                end
            end
        end
        if not resizingMode and not dragging then
            return
        end
        local s = math.max(uiScale.Scale, 0.1)
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
        local ptr = getPointerPos(input)

        if resizingMode then
            local delta = (ptr - resizeStart) / s
            local nw = resizeStartW
            local nh = resizeStartH
            if resizingMode == "x" or resizingMode == "xy" then
                local maxW = math.min(MAX_W, math.max(resizeStartW, math.floor((vp.X - targetWinPos.X.Offset - 6) / s)))
                nw = math.clamp(math.floor(resizeStartW + delta.X + 0.5), MIN_W, math.max(MIN_W, maxW))
            end
            if resizingMode == "y" or resizingMode == "xy" then
                local maxH = math.min(MAX_H, math.max(resizeStartH, math.floor((vp.Y - targetWinPos.Y.Offset - 6) / s)))
                nh = math.clamp(math.floor(resizeStartH + delta.Y + 0.5), MIN_H, math.max(MIN_H, maxH))
            end
            curWinW, curWinH = nw, nh
            targetWinSize = UDim2.fromOffset(nw, nh)
            win.Size = targetWinSize
            sizeBadge.Text = string.format("%d x %d", nw, nh)
        elseif dragging then
            local delta = ptr - dragStart
            local nx = math.floor(startPos.X.Offset + delta.X + 0.5)
            local ny = math.floor(startPos.Y.Offset + delta.Y + 0.5)
            nx = math.clamp(nx, -(math.floor(curWinW * s) - 60), math.floor(vp.X - 60))
            ny = math.clamp(ny, 0, math.floor(vp.Y - TITLE_H * s))
            targetWinPos = UDim2.fromOffset(nx, ny)
            win.Position = targetWinPos
        end
    end)

    local globalInputEndedConn = UserInputService.InputEnded:Connect(function(input)
        if currentDrag and (input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch) then
            local stop = currentDrag.stop
            currentDrag = nil
            if stop then stop() end
        end
        if input.UserInputType == dragButton then
            dragging = false
            dragButton = nil
        end

        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            finishResize()
        end
    end)

    local renderConn
    renderConn = RunService.RenderStepped:Connect(function(dt)
        if not screenGui.Parent then
            renderConn:Disconnect()
            return
        end
        if win.Visible and not collapsed and not view.uiOpen then
            view.uiOpen = true
        end
        if dragging and not dragIsTouch and not UserInputService:IsMouseButtonPressed(dragButton) then
            dragging = false
            dragButton = nil
        end
        if resizingMode and not resizeIsTouch and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            finishResize()
        end

        local curPos = win.Position
        local curSz = win.Size
        local needPos = (not dragging) and (curPos ~= targetWinPos)
        local needSz = (not resizingMode) and (curSz ~= targetWinSize)
        if needPos or needSz then
            local alpha = math.clamp(1 - math.exp(-dt * 28), 0.18, 1)
            if needPos then
                if math.abs(curPos.X.Offset - targetWinPos.X.Offset) > 0.5
                    or math.abs(curPos.Y.Offset - targetWinPos.Y.Offset) > 0.5 then
                    win.Position = curPos:Lerp(targetWinPos, alpha)
                else
                    win.Position = targetWinPos
                end
            end
            if needSz then
                if math.abs(curSz.X.Offset - targetWinSize.X.Offset) > 0.5
                    or math.abs(curSz.Y.Offset - targetWinSize.Y.Offset) > 0.5 then
                    win.Size = curSz:Lerp(targetWinSize, alpha)
                else
                    win.Size = targetWinSize
                    if collapsed then
                        bodyWrap.Visible = false
                    end
                end
            end
        end
    end)

    local function releaseFocusedTextBox()
        local focusedTextBox = UserInputService:GetFocusedTextBox()
        if focusedTextBox and focusedTextBox:IsDescendantOf(win) then
            focusedTextBox:ReleaseFocus()
        end
    end

    freeGuiMouse = function()
        UserInputService.ModalEnabled = false
        view.uiOpen = true
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled = true
    end

    local function restoreMouseLock()
        releaseFocusedTextBox()
        forceGameMouse()
        for _, delay in { 0, 0.05, 0.15, 0.35 } do
            task.delay(delay, function()
                if not win.Visible then
                    releaseFocusedTextBox()
                    forceGameMouse()
                end
            end)
        end
    end

    local function setMenuVisible(visible)
        win.Visible = visible
        if visible then
            if collapsed then
                forceGameMouse()
            else
                freeGuiMouse()
                if skinsTabIdx and activeTabIdx == skinsTabIdx and refreshSkinBrowserState then
                    task.defer(function()
                        refreshSkinBrowserState(true)
                    end)
                end
            end
        else
            if activeKeybindListener then
                activeKeybindListener.stopListening()
            end
            if skinShared and skinShared.releaseVps then
                skinShared.releaseVps()
            end
            restoreMouseLock()
        end
        refreshKeybindsHud()
    end

    local globalInputBeganConn, globalBindEndedConn

    screenGui.Destroying:Connect(function()
        win.Visible = false
        if currentDrag and currentDrag.stop then
            currentDrag.stop()
        end
        currentDrag = nil
        activeDropdown = nil
        if globalInputChangedConn then globalInputChangedConn:Disconnect() end
        if globalInputEndedConn then globalInputEndedConn:Disconnect() end
        if globalInputBeganConn then globalInputBeganConn:Disconnect() end
        if globalBindEndedConn then globalBindEndedConn:Disconnect() end
        if renderConn then renderConn:Disconnect() end
        releaseFocusedTextBox()
        forceGameMouse()
    end)

    closeBtn.MouseButton1Click:Connect(function()
        resetInputCapture()
        setMenuVisible(false)
    end)

    globalInputBeganConn = UserInputService.InputBegan:Connect(function(input)
        if activeKeybindListener then
            if input.UserInputType == Enum.UserInputType.Keyboard then
                if input.KeyCode == Enum.KeyCode.Escape then
                    activeKeybindListener.stopListening()
                    return
                elseif input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
                    activeKeybindListener.setBind("None", nil, false)
                    return
                end
            end
            local captured = inputToBindName(input)
            if captured then
                activeKeybindListener.setBind(captured, nil, false)
            end
            return
        end

        local focusedTextBox = UserInputService:GetFocusedTextBox()
        if focusedTextBox then
            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.Escape then
                focusedTextBox:ReleaseFocus()
            end
            return
        end
        local pressed = inputToBindName(input)
        if not pressed then
            return
        end
        if menuBind and menuBind.key ~= "None" and pressed == menuBind.key then
            if win.Visible and collapsed then
                setCollapsed(false)
            elseif win.Visible then
                resetInputCapture()
                setMenuVisible(false)
            else
                if collapsed then
                    setCollapsed(false)
                end
                closeAllDropdowns()
                setMenuVisible(true)
            end
            return
        end
        for _, item in ipairs(featureBindList) do
            if item.bind.key ~= "None" and item.bind.key == pressed then
                local entry = configEntries[item.targetKey]
                if entry and entry.ctrl then
                    if item.bind.mode == "Toggle" then
                        entry.ctrl.setChecked(not entry.ctrl.checked, false)
                    elseif item.bind.mode == "Hold" then
                        entry.ctrl.setChecked(true, false)
                    end
                else
                    local cur = cfgVal[item.targetKey] == true
                    local nxt = (item.bind.mode == "Toggle") and (not cur) or true
                    if cur ~= nxt then
                        cfgVal[item.targetKey] = nxt
                        pendingConfigValues[item.targetKey] = nxt
                        cfgGen.n += 1
                        refreshKeybindsHud()
                        if scheduleAutoSave then
                            scheduleAutoSave()
                        end
                    end
                end
            end
        end
    end)

    globalBindEndedConn = UserInputService.InputEnded:Connect(function(input)
        if UserInputService:GetFocusedTextBox() then
            return
        end
        local released = inputToBindName(input)
        if not released then
            return
        end
        for _, item in ipairs(featureBindList) do
            if item.bind.key ~= "None" and item.bind.key == released and item.bind.mode == "Hold" then
                local entry = configEntries[item.targetKey]
                if entry and entry.ctrl and entry.ctrl.checked then
                    entry.ctrl.setChecked(false, false)
                elseif not entry and cfgVal[item.targetKey] == true then
                    cfgVal[item.targetKey] = false
                    pendingConfigValues[item.targetKey] = false
                    cfgGen.n += 1
                    refreshKeybindsHud()
                    if scheduleAutoSave then
                        scheduleAutoSave()
                    end
                end
            end
        end
    end)

    function Window:Init()
        if initConfigsPending then
            initConfigsPending()
            initConfigsPending = nil
        end
        refreshKeybindsHud()
        if #preloadOrder > 0 then
            task.spawn(function()
                for _, tabIdx in ipairs(preloadOrder) do
                    task.wait(0.25)
                    if not screenGui.Parent then
                        return
                    end
                    if not builtTabs[tabIdx] then
                        ensureTabBuilt(tabIdx)
                    end
                end
            end)
        end
        register_rt_cleanup(function()
            if renderConn then pcall(function() renderConn:Disconnect() end) end
            if screenGui and screenGui.Parent then pcall(function() screenGui:Destroy() end) end
        end)
        freeGuiMouse()
        return {
            screen_gui = screenGui,
            config_entries = configEntries,
            cfg_val = cfgVal,
            cfg_gen = cfgGen,
            window = win,
            spectators_hud = spectatorsHud,
            perf_label = perfLbl,
            info_page = infoPageFrame,
            COL = COL,
        }
    end

    return Window
end

Library.COL = COL
return Library
