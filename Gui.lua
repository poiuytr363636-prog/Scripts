local function get_service(name)
    local service = game:GetService(name)
    return cloneref and cloneref(service) or service
end

local tween_service = get_service("TweenService")
local run_service = get_service("RunService")
local user_input_service = get_service("UserInputService")
local http_service = get_service("HttpService")
local player_service = get_service("Players")
local statistics_service = get_service("Stats")
local marketplace_service = get_service("MarketplaceService")
local teleport_service = get_service("TeleportService")
local text_chat_service = get_service("TextChatService")

local local_player = player_service.LocalPlayer

while not local_player do
    player_service:GetPropertyChangedSignal("LocalPlayer"):Wait()
    local_player = player_service.LocalPlayer
end

type bind_t = {
    title: string,
    path: string,
    key: EnumItem?,
    mode: string,
    is_listed: boolean,
    is_managed: boolean,
    is_active: () -> boolean,
    activate: (boolean) -> (),
    changed: any,
}
type slot_t = {
    stack: any,
    frame: GuiObject,
    height: number,
    order: number,
    parent: any,
    is_visible: boolean,
    kind: string?,
    wants_line: boolean?,
    has_settings: boolean?,
    line: Frame?,
    position: number?,
    drawn_height: number?,
    motion: Tween?,
}
type drag_t = { input: InputObject, on_move: (Vector2) -> (), on_release: (() -> ())? }
type entry_t = {
    flag: string,
    legacy_flag: string,
    title: string?,
    owner: any,
    is_transient: boolean?,
    read: () -> any,
    write: (any) -> (),
}

local brand = { name = "Project Monterey", version = "v1.0.0", build = "2026-12-22" }

local window_defaults = {
    title = brand.name,
    version = brand.version,
    logo_text = "M",
    discord = "https://discord.gg/EjgsNR2jeb",
    theme = "Violet",
    transparency = 0.75,
    corner_radius = 20,
    ui_scale = 1,
    size = Vector2.new(780, 520),
    font = "rbxassetid://12187365364",
    toggle_key = Enum.KeyCode.RightShift,
    performance_mode = "auto",
    remember_profile = true,
    show_stats_in_header = true,
    show_watermark = true,
    show_watermark_name = true,
    show_keybinds = false,
    show_floating_button = true,
}

local display = {
    scale = 1,
    corner_radius = 12,
    is_reduced = false,
    is_scaling = false,
    is_touch = user_input_service.TouchEnabled and not user_input_service.KeyboardEnabled,
}

local environment = {
    request = request or http_request or (http and http.request) or (syn and syn.request),
    read_file = readfile,
    write_file = writefile,
    delete_file = delfile,
    list_files = listfiles,
    is_file = isfile,
    is_folder = isfolder,
    make_folder = makefolder,
    delete_folder = delfolder,
    custom_asset = getcustomasset or getsynasset,
    set_clipboard = setclipboard or toclipboard or set_clipboard,
    get_clipboard = getclipboard,
    hidden_interface = gethui,
    protect_interface = syn and syn.protect_gui,
    global_state = getgenv and getgenv() or shared,
    shared_states = { getgenv and getgenv() or shared, shared },
}

local function report(subject, message)
    warn(string.format("[%s] %s: %s", brand.name, subject, tostring(message)))
end

local function invoke(subject, callback, ...)
    if type(callback) ~= "function" then return end

    task.spawn(function(...)
        local is_successful, message = xpcall(callback, debug.traceback, ...)
        if not is_successful then report(subject, message) end
    end, ...)
end

local snake_case_names = {}

local function to_snake_case(name)
    if type(name) ~= "string" then return name end

    local known = snake_case_names[name]
    if known then return known end

    local separated = name:gsub("(%u+)(%u%l)", "%1_%2"):gsub("([%l%d])(%u)", "%1_%2")
    local converted = separated:lower()
    snake_case_names[name] = converted
    return converted
end

local function define_class(parent)
    local class = setmetatable({}, { __index = parent })
    class.__newindex = parent and parent.__newindex

    class.__index = function(object, key)
        local member = class[key]
        if member ~= nil then return member end

        local name = to_snake_case(key)
        if name == key then return nil end

        member = rawget(object, name)
        if member == nil then member = class[name] end
        if type(member) ~= "function" then return member end

        return function(first, ...)
            if first == object then return member(object, ...) end
            return member(object, first, ...)
        end
    end

    return class
end

local function with_legacy_names(record)
    return setmetatable(record, {
        __index = function(source, key)
            local name = to_snake_case(key)
            if name == key then return nil end
            return rawget(source, name)
        end,
    })
end

local option_synonyms = {
    title = { "title", "name" },
    default = { "default", "value", "enabled" },
    items = { "items", "options", "list", "values" },
    content = { "content", "text" },
    minimum = { "minimum", "min" },
    maximum = { "maximum", "max" },
    step = { "step", "increment" },
    decimals = { "decimals", "decimal" },
    is_multiple = { "multi_select", "multiple", "multi" },
    description = { "description", "short_description", "long_description" },
    divider = { "divider", "separator" },
    version = { "subtitle", "version" },
    logo_image = { "logo_image", "logo", "icon" },
    ui_scale = { "ui_scale", "scale" },
    accent = { "accent", "accent_color" },
    folder = { "folder", "custom_folder" },
}

local function find_present(source, names)
    for _, name in names do
        if source[name] ~= nil then return source[name] end
    end
    return nil
end

local function read_options(source)
    if type(source) ~= "table" then return { title = tostring(source or "") } end

    local options = {}
    for key, value in source do
        options[to_snake_case(key)] = value
    end
    for name, synonyms in option_synonyms do
        options[name] = find_present(options, synonyms)
    end

    if type(options.range) == "table" then
        options.minimum, options.maximum = options.range[1], options.range[2]
    end
    if options.suffix == true then options.suffix = "" end
    if options.long_description ~= options.description then
        options.tooltip = options.tooltip or options.long_description
    end
    options.is_modern = source.name ~= nil or source.callback ~= nil
    options.title = tostring(options.title or "")
    return options
end

local function pixels(horizontal, vertical)
    return UDim2.new(0, horizontal, 0, vertical)
end

local function to_plane(position)
    return Vector2.new(position.X, position.Y)
end

local function is_press(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function is_movement(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local function is_inside(instance, position)
    local corner = instance.AbsolutePosition
    local extent = instance.AbsoluteSize
    return position.X >= corner.X
        and position.Y >= corner.Y
        and position.X <= corner.X + extent.X
        and position.Y <= corner.Y + extent.Y
end

local function is_displayed(instance)
    local current = instance
    while current and current:IsA("GuiObject") do
        if not current.Visible then return false end
        current = current.Parent
    end
    return current ~= nil
end

local function is_typing()
    if user_input_service:GetFocusedTextBox() then return true end

    local chat_input = text_chat_service:FindFirstChildOfClass("ChatInputBarConfiguration")
    return chat_input ~= nil and chat_input.IsFocused
end

local cyrillic_cases = {
    lower = { { 1040, 1071, 32 }, { 1024, 1039, 80 } },
    upper = { { 1072, 1103, -32 }, { 1104, 1119, -80 } },
}

local function change_case(text, direction)
    local converted = string[direction](text)
    if not converted:find("[\208\209]") or not utf8.len(converted) then return converted end

    local characters = {}
    for _, code in utf8.codes(converted) do
        local shift = 0
        for _, range in cyrillic_cases[direction] do
            if code >= range[1] and code <= range[2] then shift = range[3] end
        end
        table.insert(characters, utf8.char(code + shift))
    end
    return table.concat(characters)
end

local function lowercase(text)
    return change_case(text, "lower")
end

local function uppercase(text)
    return change_case(text, "upper")
end

local function trim(text)
    return text:match("^%s*(.-)%s*$")
end

local function limit_text(text, limit)
    if not utf8.len(text) then return text:gsub("[\128-\255]", ""):sub(1, limit) end

    local characters = {}
    for _, code in utf8.codes(text) do
        if #characters == limit then break end
        table.insert(characters, utf8.char(code))
    end
    return table.concat(characters)
end

local function escape_rich_text(text)
    return (text:gsub("[&<>]", { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;" }))
end

local function format_number(number, decimals)
    local text = string.format("%." .. decimals .. "f", number)
    local sign, whole, rest = text:match("^(%-?)(%d+)(.*)$")
    if not whole then return text end

    local grouped = whole:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    return sign .. grouped .. rest
end

local function format_duration(seconds)
    local whole = math.max(math.floor(seconds), 0)
    if whole < 60 then return whole .. "s" end
    if whole < 3600 then return string.format("%dm %ds", whole // 60, whole % 60) end
    return string.format("%dh %dm", whole // 3600, whole // 60 % 60)
end

local key_labels = {
    RightShift = "RShift",
    LeftShift = "LShift",
    RightControl = "RCtrl",
    LeftControl = "LCtrl",
    RightAlt = "RAlt",
    LeftAlt = "LAlt",
    Backspace = "Bksp",
    Return = "Enter",
    CapsLock = "Caps",
    MouseButton1 = "LMB",
    MouseButton2 = "RMB",
    MouseButton3 = "MMB",
    PageUp = "PgUp",
    PageDown = "PgDn",
    Insert = "Ins",
    Delete = "Del",
    KeypadPeriod = "Num .",
    KeypadDivide = "Num /",
    KeypadMultiply = "Num *",
    KeypadMinus = "Num -",
    KeypadPlus = "Num +",
    KeypadEnter = "NumEnt",
}

for index, name in { "Zero", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine" } do
    key_labels[name] = tostring(index - 1)
    key_labels["Keypad" .. name] = "Num " .. index - 1
end

local function format_key(key)
    if not key then return "None" end
    return key_labels[key.Name] or key.Name
end

local function describe_key(key)
    return key and key.EnumType == Enum.KeyCode and key.Name or format_key(key)
end

local function find_key(source)
    if typeof(source) == "EnumItem" then return source end
    if type(source) ~= "string" then return nil end

    for _, enumeration in { Enum.KeyCode, Enum.UserInputType } do
        local is_known, key = pcall(function()
            return enumeration[source]
        end)
        if is_known and key then return key end
    end

    return nil
end

local function decode_json(text)
    if type(text) ~= "string" or text == "" then return nil end

    local is_valid, value = pcall(function()
        return http_service:JSONDecode(text)
    end)
    return is_valid and type(value) == "table" and value or nil
end

local function encode_json(value)
    local is_valid, text = pcall(function()
        return http_service:JSONEncode(value)
    end)
    return is_valid and text or nil
end

local function download(link, headers)
    if environment.request then
        local is_answered, response = pcall(environment.request, { Url = link, Method = "GET", Headers = headers })
        local status = is_answered and type(response) == "table" and response.StatusCode or 200
        local body = is_answered and type(response) == "table" and (response.Body or response.body)
        if type(body) == "string" and body ~= "" and status >= 200 and status < 300 then return body end
    end

    local is_answered, body = pcall(function()
        return game:HttpGet(link)
    end)
    return is_answered and type(body) == "string" and body ~= "" and body or nil
end

local function copy_text(text)
    if not environment.set_clipboard then return false end
    return (pcall(environment.set_clipboard, text))
end

local function paste_text()
    if not environment.get_clipboard then return "" end

    local is_read, text = pcall(environment.get_clipboard)
    return is_read and type(text) == "string" and text or ""
end

local function open_discord(invite)
    local code = invite:match("discord%.gg/([%w%-_]+)")
        or invite:match("discord%.com/invite/([%w%-_]+)")
        or invite:match("discordapp%.com/invite/([%w%-_]+)")
    if not code or not environment.request then return false end

    local message = encode_json({
        cmd = "INVITE_BROWSER",
        args = { code = code },
        nonce = http_service:GenerateGUID(false),
    })
    local headers = { ["Content-Type"] = "application/json", Origin = "https://discord.com" }
    local is_answered, response = pcall(environment.request, {
        Url = "http://127.0.0.1:6463/rpc?v=1",
        Method = "POST",
        Headers = headers,
        Body = message,
    })
    return is_answered and type(response) == "table" and response.StatusCode == 200
end

local base64_alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local function encode_base64(text)
    local encoded = text:gsub("..?.?", function(chunk)
        local first, second, third = chunk:byte(1, 3)
        local packed = first * 65536 + (second or 0) * 256 + (third or 0)
        local symbols = ""

        for index = 3, 0, -1 do
            local digit = bit32.extract(packed, index * 6, 6) + 1
            symbols ..= base64_alphabet:sub(digit, digit)
        end

        return symbols:sub(1, #chunk + 1) .. string.rep("=", 3 - #chunk)
    end)
    return encoded
end

local function decode_base64(text)
    local symbols = text:gsub("%s+", "")
    if symbols == "" or #symbols % 4 ~= 0 or symbols:find("[^%w+/=]") then return nil end

    local decoded = symbols:gsub("....", function(chunk)
        local packed, padding = 0, 0

        for index = 1, 4 do
            local digit = base64_alphabet:find(chunk:sub(index, index), 1, true)
            packed = packed * 64 + (digit or 1) - 1
            if not digit then
                padding += 1
            end
        end

        return string
            .char(bit32.extract(packed, 16, 8), bit32.extract(packed, 8, 8), bit32.extract(packed, 0, 8))
            :sub(1, 3 - padding)
    end)
    return decoded
end

local icon_identifiers = {
    activity = "94212016861936",
    anchor = "92181172123618",
    ["app-window"] = "93142176757189",
    archive = "122180020814574",
    ["arrow-down"] = "98764963621439",
    ["arrow-left"] = "102531941843733",
    ["arrow-right"] = "113692007244654",
    ["arrow-up"] = "89282378235317",
    ["arrow-up-right"] = "129280608535523",
    atom = "73167696981648",
    award = "132740088158419",
    axe = "132405197863294",
    backpack = "140420225386018",
    ["badge-check"] = "76078495178149",
    bell = "97392696311902",
    ["bell-off"] = "78560046118930",
    ["bell-ring"] = "94612128913941",
    bolt = "102881251417484",
    bomb = "139223800924636",
    ["book-open"] = "129845326810392",
    bot = "80451686744860",
    box = "101768155599700",
    brain = "92424107303177",
    brush = "127035535799640",
    bug = "83626408925438",
    building = "110616258983082",
    calendar = "114792700814035",
    ["calendar-clock"] = "119132152594595",
    camera = "79950339943067",
    car = "121065933462582",
    ["chart-line"] = "101833156055618",
    ["chart-no-axes-column"] = "94078751170351",
    check = "93898873302694",
    ["chevron-down"] = "134243273101015",
    ["chevron-left"] = "73780377692148",
    ["chevron-right"] = "92473583511724",
    ["chevron-up"] = "122444883127455",
    ["chevrons-up-down"] = "131833120209646",
    circle = "130359823580534",
    ["circle-alert"] = "83898160590116",
    ["circle-check"] = "85262178816537",
    ["circle-dot"] = "82947033619201",
    ["circle-power"] = "140676030155098",
    ["circle-stop"] = "87400503942659",
    ["circle-x"] = "76821953846248",
    clipboard = "89601995828423",
    ["clipboard-paste"] = "74382068849983",
    clock = "121808839832144",
    cloud = "121226497050352",
    code = "107380207681249",
    coins = "116510979641930",
    command = "93648221906330",
    compass = "115123411028382",
    copy = "78979572434545",
    ["copy-check"] = "91177247988892",
    ["corner-down-left"] = "90473561177832",
    cpu = "77549309870247",
    crosshair = "134242818164054",
    crown = "127843403295538",
    database = "126791525623846",
    ["door-open"] = "91306356501736",
    download = "134814648082393",
    droplet = "100597455015098",
    earth = "76231597751076",
    ellipsis = "140019550645825",
    eraser = "133957773112410",
    ["external-link"] = "129331830773832",
    eye = "100033680381365",
    ["eye-off"] = "135928786788378",
    ["fast-forward"] = "121615540167909",
    feather = "91872927606406",
    file = "74748492079329",
    ["file-plus"] = "78881710800060",
    ["file-text"] = "90496405707281",
    fingerprint = "112173305232811",
    fish = "124360663785796",
    flag = "78183383236196",
    flame = "98218034436456",
    ["flask-conical"] = "128406680901165",
    focus = "87493973153317",
    folder = "80846616596607",
    ["folder-open"] = "76018996254888",
    footprints = "139192589041315",
    gamepad = "121607283959010",
    ["gamepad-2"] = "92483947987410",
    gauge = "110273524101447",
    gem = "112904952151156",
    ghost = "113822048130017",
    gift = "109855212076373",
    globe = "114238209622913",
    ["grid-3x3"] = "70419024781206",
    hammer = "83545120140895",
    hand = "130703864968637",
    ["hard-drive"] = "88183305858463",
    hash = "82890331678520",
    headphones = "118833729589183",
    heart = "116559368303288",
    history = "123980022019922",
    house = "98755624629571",
    image = "112751259236831",
    import = "116545008906029",
    info = "124560466474914",
    key = "96510194465420",
    ["key-round"] = "83619031955390",
    keyboard = "121474456068237",
    laptop = "111387063244975",
    layers = "81973586053257",
    ["layout-dashboard"] = "139929981863901",
    ["layout-grid"] = "81344910161871",
    leaf = "119951075637174",
    lightbulb = "103871245626488",
    link = "131607023382430",
    list = "113179976918783",
    ["list-checks"] = "99809353635593",
    loader = "78408734580845",
    ["loader-circle"] = "116535712789945",
    lock = "134724289526879",
    ["lock-open"] = "93597915325122",
    ["log-in"] = "103768533135201",
    ["log-out"] = "84895399304975",
    magnet = "135162361226972",
    mail = "103945161245599",
    map = "95107167260947",
    ["map-pin"] = "84279202219901",
    ["move-diagonal-2"] = "117298577948096",
    maximize = "76045941763188",
    ["maximize-2"] = "73085922906397",
    medal = "79016002264450",
    ["memory-stick"] = "93212591343119",
    menu = "77021539815611",
    ["message-circle"] = "127255077587058",
    mic = "89640799126523",
    ["minimize-2"] = "116269596042539",
    minus = "118026365011536",
    monitor = "72664649203050",
    moon = "83380517901735",
    mountain = "73269957566415",
    mouse = "73096068864710",
    ["mouse-pointer"] = "72322454962935",
    ["mouse-pointer-click"] = "107150227368485",
    move = "116138709011735",
    music = "113343203848535",
    navigation = "79308213542922",
    package = "97261141732706",
    ["package-check"] = "102374216055130",
    paintbrush = "125572663700289",
    palette = "86350350950064",
    ["panel-left"] = "97419752870313",
    pause = "74873705394436",
    pencil = "137986121120732",
    pickaxe = "105888023317688",
    pin = "120978111007514",
    pipette = "133167932934404",
    plane = "126985561580989",
    play = "135609604299893",
    plug = "99782373064495",
    plus = "111774323017047",
    power = "96479131758775",
    puzzle = "136837798892463",
    radar = "138528222906635",
    radio = "85611589536956",
    ["redo-2"] = "70451039017914",
    ["refresh-cw"] = "138133190015277",
    ["repeat"] = "121886242955173",
    rocket = "87412317685854",
    ["rotate-ccw"] = "110116685948665",
    ["rotate-cw"] = "84183336178654",
    ruler = "81432445547423",
    save = "126116963775616",
    scan = "123104789658180",
    ["scan-eye"] = "99244790601968",
    scissors = "118665510911274",
    search = "121018724060431",
    send = "127751956873796",
    server = "92188766517878",
    settings = "80758916183665",
    ["settings-2"] = "135684703553372",
    shapes = "129989433311409",
    ["share-2"] = "71210767962065",
    shield = "110987169760162",
    ["shield-alert"] = "114995877719925",
    ["shield-check"] = "87354736164608",
    ["shield-off"] = "133426959132690",
    ["shopping-bag"] = "71885477293226",
    ["shopping-cart"] = "128420521375441",
    shuffle = "132382786975101",
    signal = "78424889355261",
    skull = "137726256442333",
    ["sliders-horizontal"] = "85538382643347",
    smartphone = "96623008834511",
    smile = "105880397565283",
    snowflake = "101235206534566",
    sparkles = "138635884129147",
    square = "86304921356806",
    ["square-check"] = "134682053539509",
    ["square-pen"] = "120239476110475",
    star = "136141469398409",
    store = "90338129673705",
    sun = "110150589884127",
    sword = "124448418211665",
    swords = "81872698913435",
    tag = "129104970103940",
    target = "87563802520297",
    terminal = "106783148545356",
    ["text-cursor-input"] = "107551944047171",
    ticket = "126527071492145",
    timer = "85473888890506",
    ["toggle-left"] = "85887872573050",
    ["toggle-right"] = "90411952142550",
    trash = "106723740584310",
    ["trash-2"] = "109843431391323",
    ["tree-pine"] = "124662547202594",
    ["trending-up"] = "81819858538839",
    ["triangle-alert"] = "125920361880643",
    trophy = "131545003268773",
    truck = "86662707764771",
    type = "133543553793564",
    ["undo-2"] = "113885292059932",
    upload = "138212042425501",
    user = "81589895647169",
    ["user-check"] = "81775205032725",
    ["user-plus"] = "118514469915884",
    ["user-round"] = "136485052187963",
    ["user-x"] = "139748155894754",
    users = "115398113982385",
    video = "107587444636945",
    ["volume-2"] = "89344380902620",
    ["volume-x"] = "139252359189540",
    wallet = "132331555762628",
    ["wand-sparkles"] = "82546429942392",
    warehouse = "78388887451080",
    waves = "96340135183647",
    webhook = "112812457747322",
    wifi = "104669375183960",
    ["wifi-off"] = "74113634330106",
    wind = "114551690399915",
    wrench = "112148279212860",
    x = "110786993356448",
    zap = "130551565616516",
    ["zap-off"] = "81385483183652",
}

local icon_aliases = {
    home = "house",
    aim = "crosshair",
    gameplay = "crosshair",
    combat = "swords",
    visuals = "eye",
    inventory = "package",
    player = "user",
    sliders = "sliders-horizontal",
    rejoin = "rotate-ccw",
    refresh = "refresh-cw",
    hwid = "fingerprint",
    dot = "circle-dot",
    edit = "pencil",
    unlock = "lock-open",
    ["help"] = "info",
    warning = "triangle-alert",
    success = "circle-check",
    error = "circle-x",
}

local theme_order = {
    "Violet",
    "Amethyst",
    "Orchid",
    "Indigo",
    "Sakura",
    "Crimson",
    "Ember",
    "Amber",
    "Emerald",
    "Ice",
    "Azure",
    "Steel",
    "Obsidian",
    "Mono",
}

local theme_presets = {
    Violet = {
        window = "0a080b",
        window_top = "1f182b",
        window_bottom = "060507",
        sidebar = "060508",
        card = "0f0d14",
        field = "1a1522",
        field_hover = "2b2537",
        border = "43355c",
        border_light = "8466ba",
        accent = "a878ff",
        accent_dim = "7254a8",
        accent_text = "130f1a",
    },
    Amethyst = {
        window = "0a090b",
        window_top = "231b2b",
        window_bottom = "060507",
        sidebar = "070608",
        card = "110e14",
        field = "1c1722",
        field_hover = "2f2737",
        border = "4b3b5c",
        border_light = "9673ba",
        accent = "c48cff",
        accent_dim = "8360a8",
        accent_text = "140f1a",
    },
    Orchid = {
        window = "0b090b",
        window_top = "291a2b",
        window_bottom = "070507",
        sidebar = "070608",
        card = "130d14",
        field = "211622",
        field_hover = "342637",
        border = "57385c",
        border_light = "af6eba",
        accent = "d878e8",
        accent_dim = "8f5399",
        accent_text = "180f1a",
    },
    Indigo = {
        window = "09080b",
        window_top = "1a182b",
        window_bottom = "050507",
        sidebar = "060508",
        card = "0d0d14",
        field = "161522",
        field_hover = "262537",
        border = "38355c",
        border_light = "6e66ba",
        accent = "8478ff",
        accent_dim = "5b54a8",
        accent_text = "100f1a",
    },
    Sakura = {
        window = "0b090a",
        window_top = "2b1a21",
        window_bottom = "070506",
        sidebar = "080607",
        card = "140d10",
        field = "22161b",
        field_hover = "37262e",
        border = "5c3848",
        border_light = "ba6e8f",
        accent = "ff84ba",
        accent_dim = "a85b7d",
        accent_text = "1a0f14",
    },
    Crimson = {
        window = "0b0808",
        window_top = "2b1316",
        window_bottom = "070505",
        sidebar = "080505",
        card = "140b0c",
        field = "221114",
        field_hover = "372023",
        border = "5c2b32",
        border_light = "ba5160",
        accent = "ff566e",
        accent_dim = "a83e4d",
        accent_text = "1a0f11",
    },
    Ember = {
        window = "0b0907",
        window_top = "2b1a11",
        window_bottom = "070504",
        sidebar = "080605",
        card = "140e0a",
        field = "221710",
        field_hover = "37271f",
        border = "5c3a28",
        border_light = "ba724a",
        accent = "ff8a4a",
        accent_dim = "a85f37",
        accent_text = "1a130f",
    },
    Amber = {
        window = "0b0a07",
        window_top = "2b2211",
        window_bottom = "070604",
        sidebar = "080705",
        card = "14100a",
        field = "221c10",
        field_hover = "372e1e",
        border = "5c4927",
        border_light = "ba9249",
        accent = "ffbe48",
        accent_dim = "a88036",
        accent_text = "1a160f",
    },
    Emerald = {
        window = "080b0a",
        window_top = "142b21",
        window_bottom = "050706",
        sidebar = "050806",
        card = "0b1410",
        field = "12221b",
        field_hover = "22372d",
        border = "2e5c47",
        border_light = "57ba8e",
        accent = "52dc9e",
        accent_dim = "3b916a",
        accent_text = "0f1a15",
    },
    Ice = {
        window = "080b0b",
        window_top = "18252b",
        window_bottom = "050707",
        sidebar = "050708",
        card = "0d1214",
        field = "151e22",
        field_hover = "253137",
        border = "35505c",
        border_light = "66a1ba",
        accent = "78d6ff",
        accent_dim = "548fa8",
        accent_text = "0f161a",
    },
    Azure = {
        window = "08090b",
        window_top = "141d2b",
        window_bottom = "050607",
        sidebar = "050608",
        card = "0b0f14",
        field = "121922",
        field_hover = "222a37",
        border = "2e405c",
        border_light = "577eba",
        accent = "609eff",
        accent_dim = "456ba8",
        accent_text = "0f131a",
    },
    Steel = {
        window = "0a0b0b",
        window_top = "23262b",
        window_bottom = "060707",
        sidebar = "070708",
        card = "111214",
        field = "1d1f22",
        field_hover = "2f3237",
        border = "4b515c",
        border_light = "97a4ba",
        accent = "98a8c4",
        accent_dim = "667081",
        accent_text = "0f131a",
    },
    Obsidian = {
        window = "0a090b",
        window_top = "201b2b",
        window_bottom = "060507",
        sidebar = "060608",
        card = "100e14",
        field = "1b1722",
        field_hover = "2d2837",
        border = "463c5c",
        border_light = "8b75ba",
        accent = "9678d6",
        accent_dim = "65528d",
        accent_text = "130f1a",
    },
    Mono = {
        window = "0b0b0b",
        window_top = "2a2a2b",
        window_bottom = "070707",
        sidebar = "070708",
        card = "131314",
        field = "212122",
        field_hover = "353537",
        border = "59595c",
        border_light = "b3b3ba",
        accent = "e2e2ec",
        accent_dim = "95959c",
        accent_text = "0f0f1a",
    },
}

for _, preset in theme_presets do
    for role, code in preset do
        preset[role] = Color3.fromHex(code)
    end
end

local fonts = {
    regular = Font.fromEnum(Enum.Font.Gotham),
    medium = Font.fromEnum(Enum.Font.GothamMedium),
    bold = Font.fromEnum(Enum.Font.GothamBold),
}

function fonts.find_family(source)
    local kind = typeof(source)
    if kind == "Font" then return source.Family end
    if kind == "EnumItem" then return Font.fromEnum(source).Family end
    if kind ~= "string" and kind ~= "number" then return nil end

    local family = tostring(source)
    return family:find("^%d+$") and "rbxassetid://" .. family or family ~= "" and family or nil
end

function fonts.choose(source)
    for name, weight in
        {
            regular = Enum.FontWeight.Regular,
            medium = Enum.FontWeight.Medium,
            bold = Enum.FontWeight.Bold,
        }
    do
        local is_known, font = pcall(function()
            return Font.new(fonts.find_family(source), weight)
        end)
        if is_known then fonts[name] = font end
    end
end

fonts.choose(window_defaults.font)

local shared_colors = {
    text = "f6f2ff",
    text_dim = "d6ccee",
    text_muted = "988cb4",
    text_shadow = "06050a",
    switch_off = "362c4e",
    switch_knob = "e6def8",
    badge = "46222e",
    success = "34d399",
    warning = "fbbf24",
    danger = "f87171",
}
for role, code in shared_colors do
    shared_colors[role] = Color3.fromHex(code)
end

local theme = { colors = {}, target = {}, bindings = {}, corners = {}, glints = {} }

function theme.create_sequence(stops)
    local keypoints = {}
    for index, stop in stops do
        keypoints[index] = ColorSequenceKeypoint.new(stop[1], stop[2])
    end
    return ColorSequence.new(keypoints)
end

function theme.create_fade(stops)
    local keypoints = {}
    for index, stop in stops do
        keypoints[index] = NumberSequenceKeypoint.new(stop[1], stop[2])
    end
    return NumberSequence.new(keypoints)
end

function theme.create_glint(edge, light)
    local middle, peak = edge:Lerp(light, 0.42), edge:Lerp(light, 0.94)
    return theme.create_sequence({
        { 0, edge },
        { 0.26, edge },
        { 0.41, middle },
        { 0.5, peak },
        { 0.59, middle },
        { 0.74, edge },
        { 1, edge },
    })
end

function theme.contrast(color)
    local luminance = color.R * 0.299 + color.G * 0.587 + color.B * 0.114
    return luminance > 0.58 and Color3.fromRGB(20, 20, 24) or Color3.new(1, 1, 1)
end

function theme.set_accent(colors, accent)
    colors.accent = accent
    colors.accent_dim = accent:Lerp(Color3.new(0, 0, 0), 0.44)
    colors.accent_text = theme.contrast(accent)
    colors.border_light = accent:Lerp(colors.window, 0.25)
end

function theme.compose(preset, accent)
    local colors = table.clone(shared_colors)
    for role, color in preset do
        colors[role] = color
    end
    if accent ~= preset.accent then theme.set_accent(colors, accent) end

    colors.text_soft = colors.text_muted:Lerp(colors.text_dim, 0.35)
    colors.accent_glint = theme.create_glint(colors.accent, colors.accent_dim)
    colors.warning_glint = theme.create_glint(colors.warning, colors.warning:Lerp(Color3.new(0, 0, 0), 0.44))
    colors.danger_glint = theme.create_glint(colors.danger, colors.danger:Lerp(Color3.new(0, 0, 0), 0.44))
    colors.border_glint = theme.create_glint(colors.border, colors.border_light)
    colors.window_glint = theme.create_glint(colors.window_top, colors.window_bottom)
    colors.logo_glint = theme.create_glint(colors.accent, Color3.fromRGB(255, 170, 182))
    colors.accent_gradient = ColorSequence.new(colors.accent, colors.accent_dim)
    colors.panel_gradient = ColorSequence.new(colors.window_top, colors.window_bottom)
    colors.beam_gradient = theme.create_sequence({ { 0, colors.window }, { 0.5, colors.accent }, { 1, colors.window } })
    colors.beam_gradient_dim =
        theme.create_sequence({ { 0, colors.window }, { 0.5, colors.accent_dim }, { 1, colors.window } })
    return colors
end

function theme.paint(colors)
    theme.colors = colors

    for instance, properties in theme.bindings do
        for property, role in properties do
            instance[property] = colors[role]
        end
    end
end

function theme.stop_transition()
    if not theme.transition then return end
    theme.transition:Disconnect()
    theme.transition = nil
end

function theme.blend(origin, target, progress)
    if typeof(target) == "Color3" then return origin:Lerp(target, progress) end

    local previous = origin.Keypoints
    local keypoints = {}
    for index, keypoint in target.Keypoints do
        keypoints[index] =
            ColorSequenceKeypoint.new(keypoint.Time, previous[index].Value:Lerp(keypoint.Value, progress))
    end
    return ColorSequence.new(keypoints)
end

function theme.settle(target)
    theme.stop_transition()
    theme.paint(target)
    theme.changed:fire(target)
end

function theme.transition_to(target)
    theme.stop_transition()
    theme.target = target
    if not next(theme.bindings) then return theme.settle(target) end

    local origin = theme.colors
    local progress = 0

    theme.transition = run_service.Heartbeat:Connect(function(elapsed)
        progress = math.min(progress + elapsed / 0.22, 1)
        if progress == 1 then return theme.settle(target) end

        local blended = {}
        for role, color in target do
            blended[role] = theme.blend(origin[role], color, progress)
        end
        theme.paint(blended)
    end)
end

function theme.clear()
    theme.stop_transition()
    for _, records in { theme.bindings, theme.corners, theme.glints } do
        table.clear(records)
    end
end

function theme.bind(instance, property, role)
    local properties = theme.bindings[instance]
    if not properties then
        properties = {}
        theme.bindings[instance] = properties
    end

    properties[property] = role
    instance[property] = theme.colors[role]
end

function theme.scaled_radius(radius)
    local ratio = display.corner_radius / 20
    if radius > 10 then return UDim.new(0, math.round(radius * ratio * 5 / 3)) end
    return UDim.new(0, math.round(math.min(radius * 1.27, 12) * ratio))
end

function theme.set_corner_radius(radius)
    display.corner_radius = radius
    for corner, base in theme.corners do
        corner.CornerRadius = theme.scaled_radius(base)
    end
end

function theme.release(instance)
    theme.bindings[instance] = nil
    theme.corners[instance] = nil
    theme.glints[instance] = nil
end

function theme.to_hex(role)
    return "#" .. theme.target[role]:ToHex()
end

function theme.shimmer(gradient, scope)
    local gradients = theme.glints[scope] or {}
    theme.glints[scope] = gradients
    table.insert(gradients, gradient)
end

function theme.slide_glints(ratio)
    local shift = Vector2.new(ratio, 0)

    for scope, gradients in theme.glints do
        if is_displayed(scope) then
            for index = #gradients, 1, -1 do
                if gradients[index].Parent then
                    gradients[index].Offset = shift
                else
                    table.remove(gradients, index)
                end
            end
        end
    end
end

theme.color_properties = {
    BackgroundColor3 = true,
    TextColor3 = true,
    ImageColor3 = true,
    PlaceholderColor3 = true,
    ScrollBarImageColor3 = true,
    Color = true,
}

theme.class_defaults = {
    Frame = { BorderSizePixel = 0 },
    CanvasGroup = { BorderSizePixel = 0 },
    ImageLabel = { BorderSizePixel = 0, BackgroundTransparency = 1 },
    ScrollingFrame = {
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = "border_light",
        CanvasSize = UDim2.new(),
        ScrollingDirection = Enum.ScrollingDirection.Y,
    },
    TextLabel = {
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        Text = "",
        FontFace = "regular",
        TextSize = 12,
        TextColor3 = "text",
        TextXAlignment = Enum.TextXAlignment.Left,
    },
    TextButton = {
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        FontFace = "medium",
        TextSize = 12,
        TextColor3 = "text",
    },
    TextBox = {
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        Text = "",
        FontFace = "regular",
        TextSize = 12,
        TextColor3 = "text",
        PlaceholderColor3 = "text_muted",
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ClipsDescendants = true,
    },
}

local function assign_property(instance, property, value)
    if type(value) == "string" and theme.color_properties[property] then
        return theme.bind(instance, property, value)
    end
    instance[property] = property == "FontFace" and fonts[value] or value
end

local function create(class_name, parent, properties)
    local instance = Instance.new(class_name)
    local values = properties or {}

    for property, value in theme.class_defaults[class_name] or {} do
        if values[property] == nil then assign_property(instance, property, value) end
    end

    for property, value in values do
        assign_property(instance, property, value)
    end
    if parent then instance.Parent = parent end
    return instance
end

local function discard(instance)
    for _, descendant in instance:GetDescendants() do
        theme.release(descendant)
    end
    theme.release(instance)
    instance:Destroy()
end

local function round(instance, radius)
    local corner = create("UICorner", instance, { CornerRadius = theme.scaled_radius(radius) })
    theme.corners[corner] = radius
    return corner
end

local function round_fully(instance)
    return create("UICorner", instance, { CornerRadius = UDim.new(1, 0) })
end

local function outline(instance, role, transparency)
    return create("UIStroke", instance, {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = role,
        Transparency = transparency,
        Thickness = 1,
    })
end

local function outline_with_glint(instance, role, transparency, scope)
    local border = outline(instance, Color3.new(1, 1, 1), transparency)
    local gradient = create("UIGradient", border, { Color = role, Rotation = 25 })
    if scope then theme.shimmer(gradient, scope) end
    return border, gradient
end

local function fill_with_glint(instance, role, rotation, scope)
    instance.BackgroundColor3 = Color3.new(1, 1, 1)
    local gradient = create("UIGradient", instance, { Color = role, Rotation = rotation })
    if scope then theme.shimmer(gradient, scope) end
    return gradient
end

local function outline_text(label, transparency)
    return create("UIStroke", label, { Color = "text_shadow", Transparency = transparency, Thickness = 1 })
end

local function ease(seconds, style, direction)
    return TweenInfo.new(seconds, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out)
end

local motions = {
    press = ease(0.09, Enum.EasingStyle.Quad),
    hover = ease(0.16, Enum.EasingStyle.Quad),
    leave = ease(0.16, Enum.EasingStyle.Quad),
    fast = ease(0.18, Enum.EasingStyle.Cubic),
    release = ease(0.22, Enum.EasingStyle.Cubic),
    smooth = ease(0.28),
    enter = ease(0.32),
    follow = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0.06),
    glide = ease(0.34),
    pop = ease(0.36),
    unfold = ease(0.54),
    exit = ease(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
    vanish = ease(0.18, Enum.EasingStyle.Quad),
    ripple = ease(0.45, Enum.EasingStyle.Quad),
    fade = ease(0.75, Enum.EasingStyle.Quad),
    drift = ease(0.42),
    dissolve = ease(0.4, Enum.EasingStyle.Quad),
    gleam = ease(0.78, Enum.EasingStyle.Quad),
}

local function animate(instance, motion, goals)
    local tween = tween_service:Create(instance, motions[motion] or motion, goals)
    tween:Play()
    return tween
end

local function present(instance, motion, goals, is_animated)
    if is_animated then return animate(instance, motion, goals) end
    for property, value in goals do
        instance[property] = value
    end
    return nil
end

local function after(motion, callback)
    return task.delay(motions[motion].Time, callback)
end

local function animate_color(instance, motion, property, role)
    local properties = theme.bindings[instance]
    if not properties then return theme.bind(instance, property, role) end

    if properties[property] == role then return end
    properties[property] = role
    animate(instance, motion, { [property] = theme.target[role] })
end

local function attach_hover(target, on_enter, on_leave)
    if display.is_touch then return end
    target.MouseEnter:Connect(on_enter)
    target.MouseLeave:Connect(on_leave)
end

local function attach_highlight(surface, transparency, hovered_transparency, on_change)
    local function show(is_hovered)
        animate_color(surface, "fast", "BackgroundColor3", is_hovered and "field_hover" or "field")
        animate(surface, "fast", {
            BackgroundTransparency = is_hovered and hovered_transparency or transparency,
        })
        if on_change then on_change(is_hovered) end
    end

    attach_hover(surface, function()
        show(true)
    end, function()
        show(false)
    end)
end

local function play_ripple(button, position)
    local center = (position - button.AbsolutePosition) / display.scale
    local extent = math.max(button.AbsoluteSize.X, button.AbsoluteSize.Y) * 2.2 / display.scale
    local ripple = create("Frame", button, {
        BackgroundColor3 = "accent",
        BackgroundTransparency = 0.78,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = pixels(center.X, center.Y),
        Size = pixels(0, 0),
        ZIndex = 6,
    })
    round_fully(ripple)
    animate(ripple, "ripple", { Size = pixels(extent, extent), BackgroundTransparency = 1 })
    after("ripple", function()
        discard(ripple)
    end)
end

local function attach_press(button, depth, accepts_press)
    local scale = depth < 1 and create("UIScale", button)

    button.InputBegan:Connect(function(input)
        if not accepts_press(button, input) then return end
        play_ripple(button, to_plane(input.Position))
        if not scale then return end

        animate(scale, "press", { Scale = depth })
        after("press", function()
            animate(scale, "release", { Scale = 1 })
        end)
    end)
end

local function attach_zoom(button, hovered, pressed)
    local scale = create("UIScale", button)
    attach_hover(button, function()
        animate(scale, "hover", { Scale = hovered })
    end, function()
        animate(scale, "fast", { Scale = 1 })
    end)
    button.Activated:Connect(function()
        scale.Scale = pressed
        animate(scale, "release", { Scale = 1 })
    end)
    return scale
end

local icon_library = { requests = nil, is_loaded = false }

function icon_library.find(name)
    if type(name) == "number" then return name > 0 and "rbxassetid://" .. name or nil end
    if type(name) ~= "string" or name == "" then return nil end
    if name:find("^rbx%a+://") then return name end
    if name:find("^%d+$") then return "rbxassetid://" .. name end

    if name:find("%.%a+$") then
        local is_loaded, asset = pcall(environment.custom_asset, name)
        return is_loaded and asset or nil
    end

    local key = name:lower():gsub("^lucide:", "")
    local identifier = icon_identifiers[icon_aliases[key] or key]
    return identifier and "rbxassetid://" .. identifier or nil
end

function icon_library.request(on_ready)
    if icon_library.is_loaded then return on_ready() end
    if icon_library.requests then return table.insert(icon_library.requests, on_ready) end

    icon_library.requests = { on_ready }
    task.spawn(function()
        local source = download(
            "https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/lucide/dist/Icons.lua"
        ) or ""
        for name, identifier in source:gmatch('%["([%w%-]+)"%] = "rbxassetid://(%d+)"') do
            icon_identifiers[name] = icon_identifiers[name] or identifier
        end

        icon_library.is_loaded = true
        for _, callback in icon_library.requests do
            callback()
        end
    end)
end

local function has_icon(name)
    return name ~= nil and name ~= "" and name ~= 0
end

local function set_icon(image, name)
    local asset = icon_library.find(name)
    if asset or not has_icon(name) then
        image.Image = asset or ""
        return
    end

    icon_library.request(function()
        image.Image = icon_library.find(name) or icon_library.find("circle-dot")
    end)
end

local function create_icon(parent, name, size, properties)
    properties.Size = pixels(size, size)
    properties.ScaleType = Enum.ScaleType.Fit
    properties.AnchorPoint = properties.AnchorPoint or Vector2.new(0.5, 0.5)
    properties.ImageColor3 = properties.ImageColor3 or "text_dim"

    local image = create("ImageLabel", parent, properties)
    set_icon(image, name)
    return image
end

local function create_chevron(parent, right_margin, role)
    return create_icon(parent, "chevron-right", 14, {
        Position = UDim2.new(1, -right_margin - 7, 0.5, 0),
        ImageColor3 = role,
    })
end

local c_connection = define_class()

function c_connection:disconnect()
    local connections = self.signal.connections
    local index = table.find(connections, self)
    if index then table.remove(connections, index) end
end

local c_signal = define_class()

function c_signal.new()
    return setmetatable({ connections = {} }, c_signal)
end

function c_signal:connect(listener)
    local connection = setmetatable({ signal = self, listener = listener }, c_connection)
    table.insert(self.connections, connection)
    return connection
end

function c_signal:fire(...)
    for _, connection in table.clone(self.connections) do
        connection.listener(...)
    end
end

display.settled = c_signal.new()
display.refreshed = c_signal.new()
theme.changed = c_signal.new()

local c_janitor = define_class()

function c_janitor.new()
    return setmetatable({ items = {} }, c_janitor)
end

function c_janitor.dispose(item)
    local kind = typeof(item)
    if kind == "RBXScriptConnection" then return item:Disconnect() end
    if kind == "Instance" then return discard(item) end
    if kind == "function" then return item() end
    if kind == "thread" then return task.cancel(item) end
    if kind == "table" then return item:disconnect() end
end

function c_janitor:add(item)
    if type(item) == "table" and getmetatable(item) ~= c_connection then
        for _, nested in item do
            self:add(nested)
        end
        return item
    end

    if item ~= nil then table.insert(self.items, item) end
    return item
end

function c_janitor:clean()
    local items = self.items
    self.items = {}

    for index = #items, 1, -1 do
        local is_disposed, message = pcall(c_janitor.dispose, items[index])
        if not is_disposed then report("Cleanup", message) end
    end
end

local c_storage = define_class()

function c_storage.new(root)
    local state = environment.global_state
    state.monterey_session_files = state.monterey_session_files or {}
    return setmetatable({ root = root, session_files = state.monterey_session_files }, c_storage)
end

function c_storage:path(name)
    return self.root .. "/" .. name
end

function c_storage:create_folders(path)
    if not environment.make_folder or not environment.is_folder then return end

    local folder = nil
    for segment in path:gmatch("([^/]+)/") do
        folder = folder and folder .. "/" .. segment or segment
        if not environment.is_folder(folder) then environment.make_folder(folder) end
    end
end

function c_storage:write(name, content)
    if type(content) ~= "string" then return false end

    local path = self:path(name)
    local is_written = environment.write_file ~= nil
        and pcall(function()
            self:create_folders(path)
            environment.write_file(path, content)
        end)

    self.session_files[path] = not is_written and content or nil
    return is_written
end

function c_storage:read(name)
    local path = self:path(name)
    local session_content = self.session_files[path]
    if session_content or not environment.read_file then return session_content end

    local is_read, content = pcall(function()
        if environment.is_file and not environment.is_file(path) then return nil end
        return environment.read_file(path)
    end)
    return is_read and type(content) == "string" and content or nil
end

function c_storage:remove(name)
    local path = self:path(name)
    self.session_files[path] = nil
    if environment.delete_file then pcall(environment.delete_file, path) end
end

function c_storage:discard_cache()
    pcall(function()
        local folder, file = self:path("Cache"), self:path("Cache/weao-status.json")
        if not environment.is_file(file) then return end
        environment.delete_file(file)
        if #environment.list_files(folder) == 0 then environment.delete_folder(folder) end
    end)
end

function c_storage:list(folder)
    local names = {}
    local paths = {}

    for path in self.session_files do
        if path:find(self:path(folder) .. "/", 1, true) == 1 then table.insert(paths, path) end
    end

    pcall(function()
        for _, path in environment.list_files(self:path(folder)) do
            table.insert(paths, path)
        end
    end)

    for _, path in paths do
        local name = path:match("([^/\\]+)%.json$")
        if name and not table.find(names, name) then table.insert(names, name) end
    end

    table.sort(names, function(left, right)
        return lowercase(left) < lowercase(right)
    end)
    return names
end

local function serialize(value)
    if typeof(value) == "Color3" then return { __type = "Color3", r = value.R, g = value.G, b = value.B } end
    if typeof(value) == "EnumItem" then
        return {
            __type = value.EnumType == Enum.KeyCode and "KeyCode" or "UserInputType",
            name = value.Name,
        }
    end
    return value
end

local function deserialize(value)
    if type(value) ~= "table" or not value.__type then return value end
    if value.__type == "Color3" then
        return Color3.new(tonumber(value.r) or 1, tonumber(value.g) or 1, tonumber(value.b) or 1)
    end
    return find_key(value.name)
end

local c_config_manager = define_class()

function c_config_manager.new(storage)
    return setmetatable({
        storage = storage,
        entries = {},
        pending = {},
        changed = c_signal.new(),
        profile_changed = c_signal.new(),
    }, c_config_manager)
end

function c_config_manager.clean_name(name)
    if type(name) ~= "string" then return "" end
    return trim(limit_text(trim((name:gsub('[/\\:%*%?"<>|%c]', ""))), 48))
end

function c_config_manager.file_name(name)
    return "Configs/" .. c_config_manager.clean_name(name) .. ".json"
end

function c_config_manager:register(entry)
    local flag = entry.flag
    local suffix = 2
    while self.entries[flag] do
        flag = entry.flag .. " #" .. suffix
        suffix += 1
    end

    entry.flag = flag
    entry.initial_state = c_config_manager.read_state(entry)
    self.entries[flag] = entry
    self:restore_entry(entry)
    return entry
end

function c_config_manager:restore_entry(entry)
    if entry.is_transient then return false end

    local key = self.pending[entry.flag] ~= nil and entry.flag or entry.legacy_flag
    local saved = self.pending[key]
    if saved == nil then return false end

    self.pending[key] = nil
    local is_written, message = pcall(entry.write, deserialize(saved))
    if not is_written then report(entry.flag, message) end
    return is_written
end

function c_config_manager:unregister(entry)
    if entry and self.entries[entry.flag] == entry then self.entries[entry.flag] = nil end
end

function c_config_manager:touch()
    self.profile_changed:fire()
end

function c_config_manager.read_state(entry)
    local is_read, value = pcall(entry.read)
    return if is_read then serialize(value) else nil
end

function c_config_manager.is_same(first, second)
    if type(first) ~= "table" or type(second) ~= "table" then return first == second end

    for key, value in first do
        if not c_config_manager.is_same(value, second[key]) then return false end
    end
    for key in second do
        if first[key] == nil then return false end
    end
    return true
end

function c_config_manager:capture()
    local values = {}
    for flag, entry in self.entries do
        if not entry.is_transient then values[flag] = c_config_manager.read_state(entry) end
    end
    return values
end

function c_config_manager:capture_changes()
    local values = table.clone(self.pending)
    for flag, value in self:capture() do
        if not c_config_manager.is_same(value, self.entries[flag].initial_state) then values[flag] = value end
    end
    return values
end

function c_config_manager:apply(values)
    local flags = {}
    for flag in values do
        table.insert(flags, flag)
    end
    table.sort(flags)

    local applied = 0
    for _, flag in flags do
        local entry = self.entries[flag] or self:find_legacy(flag)
        if entry and not entry.is_transient then
            local is_written, message = pcall(entry.write, deserialize(values[flag]))
            if is_written then
                applied += 1
            else
                report(flag, message)
            end
        end
    end

    self:touch()
    return applied
end

function c_config_manager:find_legacy(flag)
    for _, entry in self.entries do
        if entry.legacy_flag == flag then return entry end
    end
    return nil
end

function c_config_manager:find(flag)
    local known = self.entries[flag] or self:find_legacy(flag)
    if known then return known end

    for _, entry in self.entries do
        if entry.title == flag then return entry end
    end
    return nil
end

function c_config_manager.read_value(entry)
    if entry.owner then return entry.owner:get() end
    return entry.read()
end

function c_config_manager:values()
    local values = {}
    for flag, entry in self.entries do
        values[flag] = c_config_manager.read_value(entry)
    end
    return values
end

function c_config_manager:names()
    return self.storage:list("Configs")
end

function c_config_manager:save(name)
    local clean_name = self.clean_name(name)
    if clean_name == "" then clean_name = "default" end

    local is_written = self.storage:write(self.file_name(clean_name), encode_json(self:capture()))
    self.changed:fire()
    return clean_name, is_written
end

function c_config_manager:load(name)
    local values = decode_json(self.storage:read(self.file_name(name)))
    if not values then return false, 0 end
    return true, self:apply(values)
end

function c_config_manager:remove(name)
    self.storage:remove(self.file_name(name))
    self.changed:fire()
end

function c_config_manager:restore(values)
    if type(values) ~= "table" then return 0 end

    local restored = 0
    for flag, value in values do
        self.pending[flag] = value
    end
    for _, entry in self.entries do
        if self:restore_entry(entry) then
            restored += 1
        elseif not entry.is_transient then
            pcall(entry.write, deserialize(entry.initial_state))
        end
    end
    return restored
end

function c_config_manager:export(name)
    local clean_name = self.clean_name(name)
    local stored = clean_name ~= "" and decode_json(self.storage:read(self.file_name(clean_name)))
    local label = clean_name ~= "" and clean_name or "shared"

    local text = encode_json({ v = 1, n = label, d = stored or self:capture() })
    if not text then return nil, "Unable to encode the config" end
    return "PMCFG1:" .. encode_base64(text), label
end

function c_config_manager:free_name(name)
    local names = self:names()
    local candidate, suffix = name, 2
    while table.find(names, candidate) do
        candidate = name .. " " .. suffix
        suffix += 1
    end
    return candidate
end

function c_config_manager:import(code, name)
    local text = type(code) == "string" and trim(code) or ""
    if text == "" then return false, "The share code is empty" end
    if text:sub(1, 7) == "PMCFG1:" then text = decode_base64(text:sub(8)) end

    local payload = decode_json(text)
    if not payload then return false, "The share code is damaged" end

    local is_wrapped = payload.v == 1 and type(payload.d) == "table"
    local values = is_wrapped and payload.d or payload
    local clean_name = self.clean_name(name)
    if clean_name == "" then
        local source = self.clean_name(is_wrapped and payload.n)
        clean_name = self:free_name(source ~= "" and source or "imported")
    end

    local is_written = self.storage:write(self.file_name(clean_name), encode_json(values))
    self.changed:fire()
    return true, self:apply(values), clean_name, is_written
end

local function cast_shadow(parent, spread, transparency, softness)
    local size, slice = UDim2.new(1, spread * 2, 1, spread * 2), Rect.new(49, 49, 450, 450)
    return create("ImageLabel", parent, {
        Image = "rbxassetid://6014261993",
        ImageColor3 = Color3.new(0, 0, 0),
        ImageTransparency = transparency,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = slice,
        SliceScale = softness,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = size,
        ZIndex = 0,
    })
end

local function add_padding(parent, horizontal, vertical)
    local side, edge = UDim.new(0, horizontal), UDim.new(0, vertical)
    return create("UIPadding", parent, {
        PaddingLeft = side,
        PaddingRight = side,
        PaddingTop = edge,
        PaddingBottom = edge,
    })
end

local function add_list(parent, direction, spacing, alignment)
    return create("UIListLayout", parent, {
        FillDirection = direction,
        Padding = UDim.new(0, spacing),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        HorizontalAlignment = alignment or Enum.HorizontalAlignment.Left,
    })
end

local function is_steady(instance)
    if display.is_scaling then return false end
    return display.zoomed_frame == nil or not instance:IsDescendantOf(display.zoomed_frame)
end

local function watch_extent(instance, axis, on_change)
    local function update()
        if not is_steady(instance) then return end
        on_change(math.ceil(instance.AbsoluteSize[axis] / display.scale - 0.01))
    end

    local connection = display.settled:connect(update)
    instance.Destroying:Connect(function()
        connection:disconnect()
    end)
    instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
    update()
end

local function measure_text(label, axis)
    if label.Text == "" then return 0 end
    return math.ceil(label.TextBounds[axis] / display.scale - 0.01)
end

local function watch_text(label, axis, on_change)
    local measured = nil

    local function update()
        if not is_steady(label) then return end
        local extent = measure_text(label, axis)
        if extent == measured then return end
        measured = extent
        on_change(extent)
    end

    local connections = { display.settled:connect(update), display.refreshed:connect(update) }
    label.Destroying:Connect(function()
        for _, connection in connections do
            connection:disconnect()
        end
    end)

    for _, property in { "TextBounds", "Text", "AbsoluteSize" } do
        label:GetPropertyChangedSignal(property):Connect(update)
    end
    update()
end

local function fit_text(label, on_change)
    watch_text(label, "X", function(width)
        label.Size = UDim2.new(UDim.new(0, width), label.Size.Y)
        if on_change then on_change(width) end
    end)
end

local function watch_height(label, on_change)
    watch_text(label, "Y", on_change)
end

local function find_control(area, position)
    for _, child in area:GetChildren() do
        if child:IsA("GuiObject") and child.Visible then
            local is_hit = is_inside(child, position)
            if is_hit and (child:IsA("GuiButton") or child:IsA("TextBox")) then return child end

            local control = (is_hit or not child.ClipsDescendants) and find_control(child, position)
            if control then return control end
        end
    end

    return nil
end

local function flash(target)
    local box = create("Frame", target, {
        BackgroundColor3 = "accent",
        BackgroundTransparency = 0.8,
        Position = pixels(-2, -2),
        Size = UDim2.new(1, 4, 1, 4),
        ZIndex = 9,
    })
    round(box, 8)
    local border = outline(box, "accent", 0.08)
    border.Thickness = 1.6

    task.delay(0.35, function()
        animate(box, "fade", { BackgroundTransparency = 1 })
        animate(border, "fade", { Transparency = 1 })
        after("fade", function()
            discard(box)
        end)
    end)
end

local c_glow = define_class()

function c_glow.new(parent)
    local self = setmetatable({ rings = {} }, c_glow)
    for index, layer in { { 3, 0.87 }, { 6, 0.9 }, { 11, 0.92 }, { 16, 0.95 }, { 22, 0.972 } } do
        local frame = create("Frame", parent, {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 0,
        })
        round(frame, 12)
        local border, gradient = outline_with_glint(frame, "accent_glint", layer[2])
        border.Thickness = layer[1]
        gradient.Rotation = 35
        self.rings[index] = { frame = frame, border = border, transparency = layer[2] }
    end
    return self
end

function c_glow:simplify(is_reduced)
    for index, ring in self.rings do
        ring.frame.Visible = not is_reduced or index % 2 == 1
    end
end

function c_glow:brighten(is_bright)
    for _, ring in self.rings do
        animate(ring.border, "fast", {
            Transparency = is_bright and math.max(ring.transparency - 0.025, 0.84) or ring.transparency,
        })
    end
end

local c_backdrop = define_class()

function c_backdrop.new(parent)
    local self = setmetatable({ lights = {}, beams = {} }, c_backdrop)
    self.canvas = create("CanvasGroup", parent, {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 0,
    })
    round(self.canvas, 12)
    self.surface = create("Frame", self.canvas, {
        BackgroundColor3 = Color3.new(1, 1, 1),
        Size = UDim2.fromScale(1, 1),
    })
    create("UIGradient", self.surface, { Color = "window_glint", Rotation = 135 })

    self.border, self.border_gradient = outline_with_glint(parent, "accent_glint", 0.18)
    self.border.Thickness = 1.4
    self.border_gradient.Rotation = 35

    self:add_light(
        "accent",
        UDim2.fromScale(0.12, 0.08),
        pixels(520, 420),
        { transparency = 0.85, speed = 0.7, phase = 0 }
    )
    self:add_light(
        "accent_dim",
        UDim2.fromScale(0.88, 0.92),
        pixels(480, 380),
        { transparency = 0.87, speed = 0.55, phase = 2.1 }
    )
    self:add_beam("beam_gradient", 136, {
        position = 0.18,
        transparency = 0.82,
        speed = 0.42,
        reach = 0.13,
        phase = 0,
    })
    self:add_beam("beam_gradient_dim", 58, {
        position = 0.42,
        transparency = 0.78,
        speed = -0.52,
        reach = 0.16,
        phase = 1.4,
    })
    self:add_beam("beam_gradient", 24, {
        position = 0.58,
        transparency = 0.74,
        speed = 0.68,
        reach = 0.15,
        phase = 2.6,
    })
    self:add_beam("beam_gradient_dim", 96, {
        position = 0.74,
        transparency = 0.84,
        speed = -0.34,
        reach = 0.14,
        phase = 3.8,
    })
    self:add_beam("beam_gradient", 158, {
        position = 0.9,
        transparency = 0.87,
        speed = 0.28,
        reach = 0.11,
        phase = 5,
    })

    self.sidebar = create("Frame", self.canvas, { BackgroundColor3 = "sidebar", ZIndex = 2 })
    return self
end

function c_backdrop:add_light(role, position, size, light)
    light.image = create("ImageLabel", self.canvas, {
        Image = "rbxassetid://8992230677",
        ImageColor3 = role,
        ImageTransparency = light.transparency,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = position,
        Size = size,
    })
    table.insert(self.lights, light)
end

function c_backdrop:add_beam(role, width, beam)
    beam.frame = create("Frame", self.canvas, {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = beam.transparency,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(beam.position, 0.5),
        Size = UDim2.new(0, width, 2.4, 0),
        Rotation = -27,
    })
    create("UIGradient", beam.frame, {
        Color = role,
        Transparency = theme.create_fade({ { 0, 1 }, { 0.24, 0.78 }, { 0.5, 0.08 }, { 0.76, 0.78 }, { 1, 1 } }),
    })
    table.insert(self.beams, beam)
end

function c_backdrop:set_transparency(transparency)
    self.surface.BackgroundTransparency = transparency
    self.sidebar.BackgroundTransparency = math.clamp(transparency * 0.42 + 0.06, 0.08, 0.38)
end

function c_backdrop:sway(time)
    self.border_gradient.Offset = Vector2.new(math.sin(time * 1.15) * 0.72, 0)
    for _, light in self.lights do
        light.image.ImageTransparency = light.transparency + math.sin(time * light.speed + light.phase) * 0.05
    end

    for _, beam in self.beams do
        beam.frame.Position =
            UDim2.fromScale(beam.position + math.sin(time * beam.speed + beam.phase) * beam.reach, 0.5)
        beam.frame.BackgroundTransparency = beam.transparency + math.sin(time * beam.speed * 1.4 + beam.phase) * 0.06
    end
end

function c_backdrop:settle()
    self.border_gradient.Offset = Vector2.zero
    for _, light in self.lights do
        light.image.ImageTransparency = light.transparency
    end

    for _, beam in self.beams do
        beam.frame.Position = UDim2.fromScale(beam.position, 0.5)
        beam.frame.BackgroundTransparency = beam.transparency
    end
end

local c_frame_loop = define_class()

function c_frame_loop.new(janitor)
    local self = setmetatable({ steps = {} }, c_frame_loop)
    janitor:add(run_service.RenderStepped:Connect(function(elapsed)
        for _, step in self.steps do
            step(elapsed)
        end
    end))
    return self
end

function c_frame_loop:add(step)
    table.insert(self.steps, step)
end

local c_effect = define_class()

function c_effect.new(frame_loop, rate, is_running, play)
    local self = setmetatable({
        time = 0,
        elapsed = 0,
        interval = 1 / rate - 0.001,
        is_running = is_running,
        play = play,
    }, c_effect)
    frame_loop:add(function(elapsed)
        self:advance(elapsed)
    end)
    return self
end

function c_effect:advance(elapsed)
    if not self.is_running() then return end

    self.elapsed += elapsed
    if self.elapsed < (display.is_reduced and 0.06 or self.interval) then return end

    local step = self.elapsed
    self.time += step
    self.elapsed = 0
    self.play(self.time, step)
end

local c_follower = define_class()

function c_follower.new(apply, tolerance)
    return setmetatable({
        current = Vector2.zero,
        target = Vector2.zero,
        apply = apply,
        tolerance = tolerance or 0.5,
        speed = 26,
        is_moving = false,
    }, c_follower)
end

function c_follower:rest(value)
    self.current = value
    self.target = value
    self.is_moving = false
end

function c_follower:place(value)
    self:rest(value)
    self.apply(value)
end

function c_follower:move(value, is_animated, speed)
    if is_animated then
        self:steer(value, speed or 16)
    else
        self:place(value)
    end
end

function c_follower:steer(target, speed)
    self.target = target
    self.speed = speed or 26
    self.is_moving = true
end

function c_follower:advance(elapsed)
    local is_reached = (self.target - self.current).Magnitude < self.tolerance
    self.current = is_reached and self.target or self.current:Lerp(self.target, 1 - math.exp(-elapsed * self.speed))
    self.is_moving = not is_reached
end

local c_glider = define_class()

function c_glider.new(frame_loop)
    local self = setmetatable({ followers = {}, moved = {} }, c_glider)
    frame_loop:add(function(elapsed)
        self:advance(elapsed)
    end)
    return self
end

function c_glider:attach(apply, tolerance)
    local follower = c_follower.new(apply, tolerance)
    table.insert(self.followers, follower)
    return follower
end

function c_glider:advance(elapsed)
    local step = math.min(elapsed, 0.05)
    for _, follower in self.followers do
        if follower.is_moving then
            follower:advance(step)
            self.moved[follower.apply] = follower
        end
    end

    for apply, follower in self.moved do
        apply(follower.current)
    end
    table.clear(self.moved)
end

local c_scene = define_class()

c_scene.fading_properties = {
    Frame = { "BackgroundTransparency" },
    TextLabel = { "TextTransparency", "BackgroundTransparency" },
    TextButton = { "TextTransparency", "BackgroundTransparency" },
    TextBox = { "TextTransparency", "BackgroundTransparency" },
    ImageLabel = { "ImageTransparency", "BackgroundTransparency" },
    ScrollingFrame = { "ScrollBarImageTransparency" },
    CanvasGroup = { "GroupTransparency" },
    UIStroke = { "Transparency" },
}

function c_scene.new(surface, faded)
    local self = setmetatable({ surface = surface, faded = faded, parts = {}, members = {} }, c_scene)
    self:include(surface)
    return self
end

function c_scene:include(instance)
    if self.members[instance] then return end
    self.members[instance] = true

    for _, property in c_scene.fading_properties[instance.ClassName] or {} do
        local rest = instance[property]
        if rest < 1 then
            table.insert(self.parts, {
                instance = instance,
                property = property,
                rest = rest,
                shown = rest,
            })
        end
    end

    if instance:IsA("CanvasGroup") then return end
    for _, child in instance:GetChildren() do
        if not child:IsA("GuiObject") or child.Visible or child == self.surface then self:include(child) end
    end
end

function c_scene:turn(motion, is_shown)
    self.motion = motions[motion]
    self.origin = self.faded
    self.goal = is_shown and 0 or 1
    self.progress = -self.motion.DelayTime / self.motion.Time
    self:paint()
end

function c_scene:paint()
    for index = #self.parts, 1, -1 do
        local part = self.parts[index]
        local is_taken = math.abs(part.instance[part.property] - part.shown) > 0.0001
        if is_taken then
            table.remove(self.parts, index)
        else
            part.shown = part.rest + (1 - part.rest) * self.faded
            part.instance[part.property] = part.shown
        end
    end
end

function c_scene:advance(elapsed)
    local motion = self.motion
    self.progress = math.min(self.progress + elapsed / motion.Time, 1)
    self.faded = self.origin
        + (self.goal - self.origin)
            * tween_service:GetValue(math.max(self.progress, 0), motion.EasingStyle, motion.EasingDirection)
    self:paint()
end

function c_scene:finish()
    self.surface.Visible = self.goal == 0
    self.faded = 0
    self:paint()
end

local c_dissolver = define_class()

function c_dissolver.new(frame_loop)
    local self = setmetatable({ scenes = {} }, c_dissolver)
    frame_loop:add(function(elapsed)
        self:advance(elapsed)
    end)
    return self
end

function c_dissolver:find_enclosing(surface)
    for candidate, scene in self.scenes do
        if surface:IsDescendantOf(candidate) then return scene end
    end
    return nil
end

function c_dissolver:fade(surface, motion, is_shown)
    local scene = self.scenes[surface]
    if scene and scene.goal == (is_shown and 0 or 1) or not scene and surface.Visible == is_shown then return end

    local enclosing = self:find_enclosing(surface)
    if enclosing then
        surface.Visible = is_shown
        if is_shown then enclosing:include(surface) end
        return
    end

    if not scene then
        for candidate in self.scenes do
            if candidate:IsDescendantOf(surface) then self:finish(candidate) end
        end
        scene = c_scene.new(surface, is_shown and 1 or 0)
        self.scenes[surface] = scene
    end
    surface.Visible = true
    scene:turn(motion, is_shown)
end

function c_dissolver:advance(elapsed)
    local step = math.min(elapsed, 0.05)
    for surface, scene in self.scenes do
        scene:advance(step)
        if scene.progress == 1 then self:finish(surface) end
    end
end

function c_dissolver:finish(surface)
    local scene = self.scenes[surface]
    if not scene then return end
    self.scenes[surface] = nil
    scene:finish()
end

local c_pointer = define_class()

function c_pointer.new(janitor)
    local self = setmetatable({ drag = nil }, c_pointer)
    janitor:add(user_input_service.InputChanged:Connect(function(input)
        self:move(input)
    end))
    janitor:add(user_input_service.InputEnded:Connect(function(input)
        self:release(input)
    end))
    janitor:add(user_input_service.WindowFocusReleased:Connect(function()
        self:finish()
    end))
    return self
end

function c_pointer:follow(input, on_move, on_release)
    self:finish()
    local drag: drag_t = { input = input, on_move = on_move, on_release = on_release }
    self.drag = drag
end

function c_pointer:owns(input)
    local drag = self.drag
    if not drag then return false end
    if drag.input == input then return true end

    local touch = Enum.UserInputType.Touch
    return drag.input.UserInputType ~= touch and input.UserInputType ~= touch
end

function c_pointer:move(input)
    if is_movement(input) and self:owns(input) then self.drag.on_move(to_plane(input.Position)) end
end

function c_pointer:release(input)
    if is_press(input) and self:owns(input) then self:finish() end
end

function c_pointer:finish()
    local drag = self.drag
    self.drag = nil
    if drag and drag.on_release then drag.on_release() end
end

local c_stack = define_class()

function c_stack.new(host, spacing, on_resize)
    return setmetatable({
        host = host,
        spacing = spacing,
        on_resize = on_resize,
        slots = {},
        height = 0,
    }, c_stack)
end

function c_stack.place(slot, position, is_animated)
    if slot.position == position and slot.drawn_height == slot.height then return end

    local is_placed = slot.position ~= nil
    slot.position = position
    slot.drawn_height = slot.height
    if slot.motion then slot.motion:Cancel() end

    local goals = { Position = pixels(0, position), Size = UDim2.new(1, 0, 0, slot.height) }
    if is_animated and is_placed then
        slot.motion = animate(slot.frame, "smooth", goals)
        return
    end

    slot.motion = nil
    slot.frame.Position = goals.Position
    slot.frame.Size = goals.Size
end

function c_stack.find_gap(above, slot)
    local is_parted = slot.wants_line
    if is_parted == nil and above and not slot.parent and above.kind ~= "Divider" and slot.kind ~= "Divider" then
        is_parted = above.has_settings or slot.kind == "Toggle" and above.kind ~= "Label"
    end

    if not above or not is_parted then return nil end
    return not slot.parent and (above.has_settings or slot.has_settings) and 13 or 5
end

function c_stack:draw_line(slot, gap)
    if not slot.line then
        if not gap then return end
        slot.line = create("Frame", slot.frame, {
            BackgroundColor3 = "border_light",
            BackgroundTransparency = 0.5,
            Size = UDim2.new(1, -8, 0, 1),
        })
    end
    slot.line.Visible = gap ~= nil
    if gap then slot.line.Position = pixels(4, -(self.spacing + gap + 1) // 2) end
end

function c_stack:arrange(is_animated)
    local position = 0
    local above = nil

    for index, slot in self.slots do
        local is_shown = c_stack.is_shown(slot)
        local follower = self.slots[index + 1]
        slot.has_settings = follower ~= nil and follower.parent == slot
        slot.frame.Visible = is_shown

        if is_shown then
            local gap = c_stack.find_gap(above, slot)
            self:draw_line(slot, gap)
            position += gap or 0
            c_stack.place(slot, position, is_animated)
            position += slot.height + self.spacing
            if not slot.parent then above = slot end
        end
    end

    self.height = math.max(position - self.spacing, 0)
    self.on_resize(self.height, is_animated)
end

function c_stack.belongs(slot, ancestor)
    local parent = slot.parent
    while parent and parent ~= ancestor do
        parent = parent.parent
    end
    return parent ~= nil
end

function c_stack.is_shown(slot)
    local current = slot
    while current and current.is_visible do
        current = current.parent
    end
    return current == nil
end

function c_stack:insert(slot)
    local slots, parent = self.slots, slot.parent
    local index = #slots + 1

    if parent then
        index = table.find(slots, parent) + 1
        while slots[index] and c_stack.belongs(slots[index], parent) do
            index += 1
        end
    else
        while index > 1 and slots[index - 1].order > slot.order do
            index -= 1
        end
    end

    table.insert(slots, index, slot)
    self:arrange(false)
end

function c_stack:add(frame, height, order, parent, kind, wants_line)
    local slot: slot_t = {
        stack = self,
        frame = frame,
        height = height,
        order = parent and parent.order or order or 0,
        parent = parent,
        is_visible = true,
        kind = kind,
        wants_line = wants_line,
    }
    self:insert(slot)
    return slot
end

function c_stack:take(slot)
    local family = {}
    for index = #self.slots, 1, -1 do
        local candidate = self.slots[index]
        if candidate == slot or c_stack.belongs(candidate, slot) then
            table.insert(family, 1, table.remove(self.slots, index))
        end
    end
    return family
end

function c_stack:set_order(slot, order)
    for _, member in self:take(slot) do
        member.order = order
        self:insert(member)
    end
end

function c_stack:siblings(slot)
    local siblings = {}
    for _, candidate in self.slots do
        if candidate.parent == slot.parent then table.insert(siblings, candidate) end
    end
    return siblings
end

function c_stack:move_to(slot, index)
    local family = self:take(slot)
    local successor = self:siblings(slot)[math.max(index, 1)]
    if not successor then
        for _, member in family do
            self:insert(member)
        end
        return
    end

    local position = table.find(self.slots, successor)
    slot.order = successor.order
    for step, member in family do
        table.insert(self.slots, position + step - 1, member)
    end
    self:arrange(true)
end

function c_stack:set_height(slot, height, is_animated)
    if slot.height == height then return end
    slot.height = height
    self:arrange(is_animated)
end

function c_stack:set_visible(slot, is_visible)
    if slot.is_visible == is_visible then return end
    slot.is_visible = is_visible
    self:arrange(true)
end

function c_stack:add_text(properties)
    local host = create("Frame", self.host, { BackgroundTransparency = 1 })
    local slot = self:add(host, properties.TextSize + 2)
    properties.Size = UDim2.new(1, 0, 0, 0)
    properties.AutomaticSize = Enum.AutomaticSize.Y
    properties.TextWrapped = true

    local label = create("TextLabel", host, properties)
    watch_height(label, function(height)
        self:set_height(slot, height, false)
    end)
    return label, slot
end

function c_stack:add_stack(spacing)
    local host = create("Frame", self.host, { BackgroundTransparency = 1 })
    local slot = self:add(host, 0)
    return c_stack.new(host, spacing, function(height, is_animated)
        self:set_height(slot, height, is_animated)
    end)
end

function c_stack:remove(slot)
    local index = table.find(self.slots, slot)
    if not index then return end
    table.remove(self.slots, index)
    self:arrange(true)
end

local c_shelf = define_class(c_stack)

function c_shelf.new(host, spacing, on_resize)
    return setmetatable({
        host = host,
        spacing = spacing,
        on_resize = on_resize,
        slots = {},
        height = 0,
    }, c_shelf)
end

function c_shelf:arrange(is_animated)
    local shown = {}
    self.height = 0

    for _, slot in self.slots do
        local is_shown = c_stack.is_shown(slot)
        slot.frame.Visible = is_shown
        if is_shown then
            table.insert(shown, slot)
            self.height = math.max(self.height, slot.height)
        end
    end

    local share, gap = 1 / #shown, self.spacing / #shown
    for index, slot in shown do
        slot.frame.Position = UDim2.new(share * (index - 1), gap * (index - 1), 0, 0)
        slot.frame.Size = UDim2.new(share, gap - self.spacing, 0, slot.height)
    end
    self.on_resize(self.height, is_animated)
end

local c_bind_manager = define_class()

function c_bind_manager.new(janitor)
    local self = setmetatable({
        binds = {},
        capture = nil,
        finished_at = 0,
        changed = c_signal.new(),
        activity = c_signal.new(),
    }, c_bind_manager)
    janitor:add(user_input_service.InputBegan:Connect(function(input, is_processed)
        self:press(input, is_processed)
    end))
    janitor:add(user_input_service.InputEnded:Connect(function(input)
        local key = c_bind_manager.read_key(input)
        if key then self:release(key) end
    end))
    janitor:add(user_input_service.WindowFocusReleased:Connect(function()
        self:release_all()
    end))
    return self
end

function c_bind_manager.read_key(input)
    local kind = input.UserInputType
    if kind == Enum.UserInputType.MouseButton2 or kind == Enum.UserInputType.MouseButton3 then return kind end
    if kind ~= Enum.UserInputType.Keyboard and not kind.Name:find("^Gamepad") then return nil end
    return input.KeyCode.Value ~= 0 and input.KeyCode or nil
end

function c_bind_manager:add(bind: bind_t)
    bind.changed = c_signal.new()
    table.insert(self.binds, bind)
    self.changed:fire()
    return bind
end

function c_bind_manager:remove(bind)
    local index = table.find(self.binds, bind)
    if not index then return end
    table.remove(self.binds, index)
    self.changed:fire()
end

function c_bind_manager:update(bind, key, mode)
    if bind.key == key and bind.mode == mode then return end
    if bind.mode == "Hold" and bind.key and bind.is_active() then bind.activate(false) end

    bind.key = key
    bind.mode = mode
    bind.changed:fire()
    self.changed:fire()
end

function c_bind_manager:press(input, is_processed)
    if self.capture then return self:finish_capture(input) end

    local key = c_bind_manager.read_key(input)
    if not key or is_typing() then return end
    if is_processed and key.EnumType == Enum.UserInputType then return end

    for _, bind in table.clone(self.binds) do
        if bind.key == key then bind.activate(bind.mode == "Hold" or not bind.is_active()) end
    end
end

function c_bind_manager:release(key)
    for _, bind in table.clone(self.binds) do
        if bind.key == key and bind.mode == "Hold" and bind.is_active() then bind.activate(false) end
    end
end

function c_bind_manager:release_all()
    for _, bind in table.clone(self.binds) do
        if bind.key then self:release(bind.key) end
    end
end

function c_bind_manager:begin_capture(owner, on_captured)
    if self.refused_owner == owner and os.clock() - self.finished_at < 0.3 then return false end
    if self.capture then self.capture(false) end
    self.capture, self.capture_owner = on_captured, owner
    return true
end

function c_bind_manager:is_capturing()
    return self.capture ~= nil or os.clock() - self.finished_at < 0.1
end

function c_bind_manager:finish_capture(input)
    local key = c_bind_manager.read_key(input)
    local is_cancelled = is_press(input) or key == Enum.KeyCode.Escape
    if not key and not is_cancelled then return end

    local capture = self.capture
    self.capture = nil
    self.finished_at = os.clock()
    self.refused_owner = is_press(input) and self.capture_owner or nil

    local is_cleared = key == Enum.KeyCode.Backspace or key == Enum.KeyCode.Delete
    capture(not is_cancelled, not is_cleared and key or nil)
end

local c_telemetry = define_class()

function c_telemetry.new(frame_loop)
    local self = setmetatable({
        started_at = os.clock(),
        sampled = c_signal.new(),
        frames = 0,
        elapsed = 0,
        frame_rate = c_telemetry.create_series(60),
        latency = c_telemetry.create_series(0),
    }, c_telemetry)
    frame_loop:add(function(elapsed)
        self:count(elapsed)
    end)
    return self
end

function c_telemetry.create_series(value)
    return { current = value, lowest = math.huge, highest = 0, total = 0, count = 0, history = {} }
end

function c_telemetry.append(series, value)
    series.current = value
    series.lowest = math.min(series.lowest, value)
    series.highest = math.max(series.highest, value)
    series.total += value
    series.count += 1

    table.insert(series.history, value)
    if #series.history > 12 then table.remove(series.history, 1) end
end

function c_telemetry.average(series)
    return series.count > 0 and math.round(series.total / series.count) or 0
end

function c_telemetry.read_latency()
    local is_read, latency = pcall(function()
        return statistics_service.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if is_read and type(latency) == "number" then return latency end

    is_read, latency = pcall(function()
        return local_player:GetNetworkPing() * 1000
    end)
    return is_read and latency or 0
end

function c_telemetry:count(elapsed)
    self.frames += 1
    self.elapsed += elapsed
    if self.elapsed < 0.75 then return end

    c_telemetry.append(self.frame_rate, math.round(self.frames / self.elapsed))
    c_telemetry.append(self.latency, math.max(math.round(c_telemetry.read_latency()), 0))
    self.frames = 0
    self.elapsed = 0
    self.sampled:fire(self)
end

function c_telemetry:session()
    return format_duration(os.clock() - self.started_at)
end

function c_telemetry.rate_frames(value)
    return value < 25 and "danger" or value < 45 and "warning" or "success"
end

function c_telemetry.rate_latency(value)
    return value > 180 and "danger" or value > 95 and "warning" or "success"
end

local c_list_view = define_class()

function c_list_view.new(parent, properties, layout, create_row)
    local padding = layout.padding
    local self = setmetatable({
        pitch = layout.row_height + layout.spacing,
        spacing = layout.spacing,
        padding = padding,
        create_row = create_row,
        rows = {},
        records = {},
    }, c_list_view)
    self.scroller = create("ScrollingFrame", parent, properties)
    self.content = create("Frame", self.scroller, {
        BackgroundTransparency = 1,
        Position = pixels(padding, padding),
        Size = UDim2.new(1, -padding * 2, 1, 0),
    })
    self.content:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
        if self:find_first() ~= self.first then self:refresh() end
    end)
    watch_extent(self.scroller, "Y", function()
        self:refresh()
    end)
    return self
end

function c_list_view:measure(count)
    return count * self.pitch - self.spacing + self.padding * 2
end

function c_list_view:set_records(records)
    self.records = records
    self.scroller.CanvasPosition = Vector2.zero
    self.scroller.CanvasSize = pixels(0, self:measure(#records))
    self:refresh()
end

function c_list_view:find_first()
    local scrolled = (self.scroller.AbsolutePosition.Y - self.content.AbsolutePosition.Y) / display.scale
    return math.max(math.floor(scrolled / self.pitch + 0.01), 0)
end

function c_list_view:refresh()
    if display.zoomed_frame or display.is_scaling then return end

    local extent = self.scroller.AbsoluteSize.Y / display.scale
    local required = math.min(math.ceil(extent / self.pitch) + 1, #self.records)
    while #self.rows < required do
        table.insert(self.rows, self.create_row(self.content))
    end

    local first = self:find_first()
    self.first = first

    for index, row in self.rows do
        local position = first + index
        local record = self.records[position]
        row.frame.Visible = record ~= nil
        row.frame.Position = pixels(0, (position - 1) * self.pitch)
        if record ~= nil then row.show(record, position) end
    end
end

local c_popup_layer = define_class()

local c_popup = define_class()

function c_popup_layer.new(screen)
    local host = create("Frame", screen, {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 75,
    })
    return setmetatable({ host = host, popups = {}, dismissed_at = 0 }, c_popup_layer)
end

function c_popup_layer:open(anchor, viewport, size, on_close)
    local popup = c_popup.new(self, anchor, viewport, size, on_close)
    table.insert(self.popups, popup)
    popup:place()
    return popup
end

function c_popup_layer:close_all()
    for index = #self.popups, 1, -1 do
        self.popups[index]:close()
    end
end

function c_popup_layer:contains(position)
    for _, popup in self.popups do
        if is_inside(popup.panel, position) then return true end
    end
    return false
end

function c_popup_layer:covers(instance)
    if os.clock() - self.dismissed_at < 0.05 then return true end

    local top = self.popups[#self.popups]
    return top ~= nil and not instance:IsDescendantOf(top.panel)
end

function c_popup.new(layer, anchor, viewport, size, on_close)
    local self = setmetatable({
        layer = layer,
        anchor = anchor,
        viewport = viewport,
        size = size,
        on_close = on_close,
        janitor = c_janitor.new(),
        is_open = true,
    }, c_popup)
    local depth = #layer.popups * 2 + 1

    self.blocker = create("TextButton", layer.host, { Size = UDim2.fromScale(1, 1), ZIndex = depth })
    self.holder = create("Frame", layer.host, {
        BackgroundTransparency = 1,
        Size = pixels(size.X, size.Y),
        ZIndex = depth + 1,
    })
    self.scale = create("UIScale", self.holder, { Scale = display.scale })
    cast_shadow(self.holder, 18, 0.45, 0.7)

    self.panel = create("TextButton", self.holder, {
        BackgroundColor3 = "card",
        BackgroundTransparency = 0,
        Size = UDim2.fromScale(1, 1),
        ClipsDescendants = true,
    })
    round(self.panel, 9)
    outline(self.panel, "border", 0.25)

    self.janitor:add(self.blocker.InputBegan:Connect(function(input)
        if is_press(input) and not layer:contains(to_plane(input.Position)) then self:dismiss() end
    end))
    self.janitor:add(anchor:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
        self:follow_anchor()
    end))
    self:unroll()
    return self
end

function c_popup:unroll()
    self.panel.Size = UDim2.fromScale(1, 0.72)
    self.panel.Position = pixels(0, -6)
    animate(self.panel, "smooth", { Size = UDim2.fromScale(1, 1), Position = pixels(0, 0) })
end

function c_popup:is_anchor_visible()
    local viewport = self.viewport
    if not viewport then return true end

    local top = self.anchor.AbsolutePosition.Y
    local bottom = top + self.anchor.AbsoluteSize.Y
    return bottom > viewport.AbsolutePosition.Y + 4 and top < viewport.AbsolutePosition.Y + viewport.AbsoluteSize.Y - 4
end

function c_popup:follow_anchor()
    if not self.is_open then return end
    if self:is_anchor_visible() then
        self:place()
    else
        self:close()
    end
end

function c_popup:place()
    local host, anchor = self.layer.host, self.anchor
    local corner = anchor.AbsolutePosition - host.AbsolutePosition
    local extent, limits = anchor.AbsoluteSize, host.AbsoluteSize
    local size = self.size * display.scale

    local below = corner.Y + extent.Y + 6
    local above = corner.Y - size.Y - 6
    local is_flipped = below + size.Y > limits.Y - 8 and above >= 8
    local vertical = math.clamp(is_flipped and above or below, 8, math.max(limits.Y - size.Y - 8, 8))
    local horizontal = math.clamp(corner.X + extent.X - size.X, 8, math.max(limits.X - size.X - 8, 8))
    self.holder.Position = pixels(math.round(horizontal), math.round(vertical))
end

function c_popup:resize(height, is_animated)
    self.size = Vector2.new(self.size.X, height)
    self:place()

    local goals = { Size = pixels(self.size.X, height) }
    if is_animated then
        animate(self.holder, "smooth", goals)
    else
        self.holder.Size = goals.Size
    end
end

function c_popup:dismiss()
    self.layer.dismissed_at = os.clock()
    self:close()
end

function c_popup:close()
    if not self.is_open then return end
    self.is_open = false

    local popups = self.layer.popups
    local index = table.find(popups, self)
    while #popups > index do
        popups[#popups]:close()
    end
    table.remove(popups, index)

    self.janitor:clean()
    if self.on_close then self.on_close() end
    discard(self.blocker)
    discard(self.holder)
end

local c_tooltip = define_class()

function c_tooltip.new(screen, popups)
    local self = setmetatable({ popups = popups, target = nil }, c_tooltip)
    self.host = create("Frame", screen, {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 80,
    })
    self.panel = create("Frame", self.host, {
        BackgroundColor3 = "card",
        BackgroundTransparency = 0.04,
        Visible = false,
    })
    self.label = create("TextLabel", self.panel, {
        Position = pixels(9, 6),
        Size = pixels(250, 400),
        TextColor3 = "text_dim",
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
    })
    round(self.panel, 7)
    outline(self.panel, "border", 0.25)
    self.scale = create("UIScale", self.panel, { Scale = display.scale })
    self.label:GetPropertyChangedSignal("TextBounds"):Connect(function()
        if self.panel.Visible then self:place() end
    end)
    return self
end

function c_tooltip:attach(target, text)
    attach_hover(target, function()
        self:schedule(target, text)
    end, function()
        self:hide(target)
    end)
end

function c_tooltip:schedule(target, text)
    local current = self.target
    if current and current:IsDescendantOf(target) and is_displayed(current) then return end

    self.target = target
    task.delay(0.45, function()
        if self.target == target and is_displayed(target) and not self.popups:covers(target) then
            self:show(target, text)
        end
    end)
end

function c_tooltip:show(target, text)
    self.label.Text = text
    self.scale.Scale = display.scale
    self.shown_target = target
    self.panel.Visible = true
    self:place()
end

function c_tooltip:place()
    local target = self.shown_target
    local extent = Vector2.new(measure_text(self.label, "X") + 18, measure_text(self.label, "Y") + 12)
    self.panel.Size = pixels(extent.X, extent.Y)
    extent *= display.scale

    local origin, limits = self.host.AbsolutePosition, self.host.AbsoluteSize
    local corner = target.AbsolutePosition - origin
    local below = corner.Y + target.AbsoluteSize.Y + 4
    local vertical = below + extent.Y > limits.Y - 8 and corner.Y - extent.Y - 4 or below
    self.panel.Position =
        pixels(math.round(math.clamp(corner.X, 8, math.max(limits.X - extent.X - 8, 8))), math.round(vertical))
end

function c_tooltip:hide(target)
    if self.target == target then self:clear() end
end

function c_tooltip:clear()
    self.target = nil
    self.panel.Visible = false
end

local c_notification = define_class()

c_notification.glints = { warning = "warning_glint", error = "danger_glint", danger = "danger_glint" }

local c_notifier = define_class()

function c_notifier.new(screen, title)
    local self = setmetatable({ cards = {}, title = title, is_started = false }, c_notifier)
    self.host = create("Frame", screen, {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -16, 1, -16),
        Size = pixels(266, 0),
        ZIndex = 70,
    })
    self.scale = create("UIScale", self.host, { Scale = display.scale })
    return self
end

function c_notifier:start()
    self.is_started = true
    for _, card in self.cards do
        card:begin()
    end
    self:arrange()
end

function c_notifier:push(options)
    if #self.cards >= 6 then self.cards[1]:close() end

    local card = c_notification.new(self, read_options(options))
    table.insert(self.cards, card)
    if self.is_started then card:begin() end
    self:arrange()
    return card
end

function c_notifier:arrange()
    if not self.is_started then return end

    local position = 0
    for index = #self.cards, 1, -1 do
        local card = self.cards[index]
        card:move_to(-position)
        position += card.height + 12
    end
end

function c_notification.new(notifier, options)
    local glint = c_notification.glints[lowercase(tostring(options.type or options.kind))] or "accent_glint"
    local indent = has_icon(options.icon) and 36 or 12
    local self = setmetatable({
        notifier = notifier,
        height = 66,
        duration = tonumber(options.duration) or 3.5,
        callback = options.callback,
        is_open = true,
    }, c_notification)

    self.frame = create("TextButton", notifier.host, {
        BackgroundColor3 = "card",
        BackgroundTransparency = 0.12,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(1, 34, 1, 0),
        Size = UDim2.new(1, 0, 0, 66),
    })
    round(self.frame, 10)
    local border, gradient = outline_with_glint(self.frame, glint, 0.28)
    border.Thickness = 1.1
    gradient.Rotation = 20

    if indent > 12 then
        create_icon(self.frame, options.icon, 15, { Position = pixels(20, 17), ImageColor3 = "accent" })
    end
    self.title_label = create("TextLabel", self.frame, {
        Position = pixels(indent, 8),
        Size = UDim2.new(1, -indent - 12, 0, 18),
        Text = notifier.title,
        FontFace = fonts.bold,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    self.content_label = create("TextLabel", self.frame, {
        Position = pixels(indent, 26),
        Size = UDim2.new(1, -indent - 12, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        TextWrapped = true,
        TextSize = 11,
        TextColor3 = "text_dim",
    })

    local rail = create("Frame", self.frame, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.25,
        Position = UDim2.new(0, 12, 1, -8),
        Size = UDim2.new(1, -24, 0, 3),
    })
    round_fully(rail)
    self.progress = create("Frame", rail, { Size = UDim2.fromScale(1, 1) })
    round_fully(self.progress)
    fill_with_glint(self.progress, glint, 0)

    self:update(options)
    self.frame.Activated:Connect(function()
        self:activate()
    end)
    watch_height(self.content_label, function(height)
        self:fit(height)
    end)
    return self
end

function c_notification:update(options)
    local source = read_options(options)
    if source.title ~= "" then self.title_label.Text = source.title end
    if source.content then self.content_label.Text = tostring(source.content) end
end

function c_notification:activate()
    if self.callback then invoke("Notification", self.callback) end
    self:close()
end

function c_notification:fit(content_height)
    local height = math.max(content_height + 41, 66)
    if height == self.height or not self.is_open then return end
    self.height = height
    self.frame.Size = UDim2.new(1, 0, 0, height)
    self.notifier:arrange()
end

function c_notification:move_to(position)
    self.position = position
    animate(self.frame, "pop", { Position = UDim2.new(0, 0, 1, position) })
end

function c_notification:begin()
    local seconds = self.duration
    local is_timed = seconds > 0 and seconds < math.huge
    self.progress.Visible = is_timed
    if not is_timed then return end

    animate(self.progress, ease(seconds, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) })
    task.delay(seconds, function()
        self:close()
    end)
end

function c_notification:close()
    if not self.is_open then return end
    self.is_open = false

    local cards = self.notifier.cards
    table.remove(cards, table.find(cards, self))
    self.notifier:arrange()

    animate(self.frame, "exit", { Position = UDim2.new(1, 34, 1, self.position or 0) })
    after("exit", function()
        discard(self.frame)
    end)
end

local c_toaster = define_class()

function c_toaster.new(screen)
    local self = setmetatable({ frames = {} }, c_toaster)
    self.host = create("Frame", screen, {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.fromScale(0.5, 0),
        Size = pixels(320, 0),
        ZIndex = 72,
    })
    self.scale = create("UIScale", self.host, { Scale = display.scale })
    return self
end

function c_toaster:push(source, top)
    local options = read_options(source)
    local frame = create("Frame", self.host, {
        BackgroundColor3 = "card",
        BackgroundTransparency = 0.08,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, -50),
    })
    round_fully(frame)
    outline_with_glint(frame, "accent_glint", 0.28)
    add_padding(frame, 14, 0)
    add_list(frame, Enum.FillDirection.Horizontal, 8)

    local widths = { icon = has_icon(options.icon) and 22 or 0 }
    if has_icon(options.icon) then create_icon(frame, options.icon, 14, { ImageColor3 = "accent", LayoutOrder = 1 }) end
    c_toaster.add_text(frame, options.title, { FontFace = fonts.medium, LayoutOrder = 2 }, widths)
    c_toaster.add_text(frame, options.subtitle or options.content, { TextColor3 = "text_dim", LayoutOrder = 3 }, widths)

    self.top = top / display.scale
    table.insert(self.frames, 1, frame)
    self:arrange()
    task.delay(tonumber(options.duration) or 3, function()
        self:retire(frame)
    end)
end

function c_toaster.add_text(frame, text, properties, widths)
    if text == nil or text == "" then return end
    properties.Size = UDim2.fromScale(0, 1)
    properties.Text = tostring(text)

    fit_text(create("TextLabel", frame, properties), function(width)
        widths[properties.LayoutOrder] = width + 8
        local total = 20
        for _, extent in widths do
            total += extent
        end
        frame.Size = pixels(total, 34)
    end)
end

function c_toaster:arrange()
    for index, frame in self.frames do
        animate(frame, "enter", {
            Position = UDim2.new(0.5, 0, 0, self.top + (index - 1) * 42),
        })
    end
end

function c_toaster:retire(frame)
    table.remove(self.frames, table.find(self.frames, frame))
    self:arrange()
    animate(frame, "exit", { Position = UDim2.new(0.5, 0, 0, -50) })
    after("exit", function()
        discard(frame)
    end)
end

local button_styles = {
    neutral = {
        background = "field",
        hover = "field_hover",
        text = "text",
        border = "border",
        transparency = 0.35,
    },
    primary = {
        background = "accent",
        hover = "accent",
        text = "accent_text",
        border = "accent",
        transparency = 0.1,
    },
    danger = {
        background = "danger",
        hover = "danger",
        text = "danger",
        border = "danger",
        transparency = 0.86,
    },
}

local function create_push_button(parent, options)
    local style = button_styles[lowercase(tostring(options.style))] or button_styles.neutral
    local button = create("TextButton", parent, {
        BackgroundColor3 = style.background,
        BackgroundTransparency = style.transparency,
        Size = UDim2.fromScale(1, 1),
        Text = options.title,
        TextColor3 = style.text,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ClipsDescendants = true,
    })
    round(button, 7)
    local border = outline(button, style.border, 0.42)

    local function highlight(is_hovered)
        animate_color(button, "fast", "BackgroundColor3", is_hovered and style.hover or style.background)
        animate(button, "fast", {
            BackgroundTransparency = is_hovered and style.transparency * 0.6 or style.transparency,
        })
        animate(border, "fast", { Transparency = is_hovered and 0.18 or 0.42 })
    end

    attach_hover(button, function()
        highlight(true)
    end, function()
        highlight(false)
    end)
    button.Activated:Connect(function()
        options.on_activated()
    end)
    return button
end

local c_dialog = define_class()

function c_dialog.new(window, options)
    local self = setmetatable({
        window = window,
        is_dismissable = options.dismissable ~= false,
        is_open = true,
    }, c_dialog)
    self.overlay = window:open_overlay(function()
        if self.is_dismissable then self:close() end
    end)
    self.card = create("TextButton", self.overlay, {
        BackgroundColor3 = "card",
        BackgroundTransparency = 0.04,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 14),
        Size = UDim2.new(1, -48, 0, 130),
        Visible = false,
    })
    create("UISizeConstraint", self.card, { MaxSize = Vector2.new(330, 460) })
    round(self.card, 10)
    outline_with_glint(self.card, "accent_glint", 0.28)

    local indent = has_icon(options.icon) and 42 or 18
    if indent > 18 then
        create_icon(self.card, options.icon, 16, { Position = pixels(26, 25), ImageColor3 = "accent" })
    end
    create("TextLabel", self.card, {
        Position = pixels(indent, 16),
        Size = UDim2.new(1, -indent - 18, 0, 18),
        Text = options.title,
        FontFace = fonts.bold,
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    local body = create("Frame", self.card, {
        BackgroundTransparency = 1,
        Position = pixels(18, 40),
        Size = UDim2.new(1, -36, 1, -104),
    })
    self.stack = c_stack.new(body, 7, function(height)
        self.card.Size = UDim2.new(1, -48, 0, height + 104)
    end)
    if options.subtitle then
        self.stack:add_text({
            Text = tostring(options.subtitle),
            TextSize = 11,
            TextColor3 = "text_muted",
        })
    end
    if options.content then
        self.stack:add_text({
            Text = tostring(options.content),
            TextSize = 12,
            TextColor3 = "text_dim",
        })
    end
    for _, box in options.boxes or {} do
        self:add_box(read_options(box))
    end

    self:add_buttons(options.buttons or options.items or { { title = "OK", style = "primary" } })
    animate(self.card, "smooth", { Position = UDim2.fromScale(0.5, 0.5) })
    window.dissolver:fade(self.card, "fast", true)
    return self
end

function c_dialog:add_box(options)
    local indent = has_icon(options.icon) and 32 or 10
    local box = create("Frame", self.stack.host, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.45,
    })
    round(box, 7)
    if indent > 10 then create_icon(box, options.icon, 14, { Position = pixels(18, 17), ImageColor3 = "accent" }) end

    local slot = self.stack:add(box, 34)
    create("TextLabel", box, {
        Position = pixels(indent, 9),
        Size = UDim2.new(1, -indent - 10, 0, 16),
        Text = options.title,
        FontFace = fonts.bold,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    if not options.description then return end

    local label = create("TextLabel", box, {
        Position = pixels(indent, 26),
        Size = UDim2.new(1, -indent - 10, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = tostring(options.description),
        TextWrapped = true,
        TextSize = 11,
        TextColor3 = "text_dim",
    })
    watch_height(label, function(height)
        self.stack:set_height(slot, height + 35, false)
    end)
end

function c_dialog:add_buttons(buttons)
    local row = create("Frame", self.card, {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 18, 1, -16),
        Size = UDim2.new(1, -36, 0, 32),
    })
    local share, gap = 1 / #buttons, 8 / #buttons

    for index, source in buttons do
        local button = read_options(source)
        if button.title == "" then button.title = tostring(button.content or "OK") end
        button.on_activated = function()
            if not self.is_open then return end
            self:close()
            invoke(button.title, button.callback)
        end

        local cell = create("Frame", row, {
            BackgroundTransparency = 1,
            Position = UDim2.new(share * (index - 1), gap * (index - 1), 0, 0),
            Size = UDim2.new(share, gap - 8, 1, 0),
        })
        create_push_button(cell, button)
    end
end

function c_dialog:close()
    self.is_open = false
    if self.window.overlay == self.overlay then self.window:close_overlay() end
end

local c_element = define_class()

c_element.__newindex = function(object, key, value)
    rawset(object, to_snake_case(key), value)
end

function c_element:prepare(container, kind, options, face_height)
    self.container = container
    self.window = container.window
    self.kind = kind
    self.options = options
    self.title = options.title
    self.name = options.title
    self.callback = options.callback
    self.changed = c_signal.new()
    self.refreshed = c_signal.new()
    self.janitor = c_janitor.new()
    self.restrictions = {}
    self.is_enabled = true
    self.is_ready = false
    self.face_height = face_height
    self.caption_top = display.is_touch and 11 or 6
    self.drawer_height = 0
    self.description_height = 0
    self.nudge = 0
    self.row = create("Frame", container.stack.host, { BackgroundTransparency = 1 })
    self.slot = container:place(self.row, face_height, kind, options.divider)
    self.window.elements[self] = true
end

function c_element:add_face(class_name, properties)
    properties.Size = UDim2.new(1, 0, 0, self.face_height)
    self.face = create(class_name, self.row, properties)
end

function c_element:add_label(text_size, base_indent, margin, height)
    self.base_indent = base_indent
    self.margin = margin
    self.label_height = height
    self.title_label = create("TextLabel", self.face, {
        Text = self.title,
        TextSize = text_size,
        TextColor3 = "text_dim",
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    self:set_icon(self.options.icon)
end

function c_element:label_top()
    return self.is_captioned and self.description_height > 0 and self.caption_top or 0
end

function c_element:place_label()
    local top = self:label_top()
    local height = top > 0 and 16 or self.label_height
    if self.label_motion then self.label_motion:Cancel() end
    self.title_label.Position = pixels(self.indent + self.nudge, top)
    self.title_label.Size = UDim2.new(1, -self.indent - self.margin, height and 0 or 1, height or 0)
    if self.icon_image then
        self.icon_image.Position =
            UDim2.new(0, self.base_indent + 7, self.label_height and 0 or 0.5, self.label_height and 9 or 0)
    end
    if self.description_label and self.is_captioned then
        self.description_label.Position = pixels(self.indent, self.caption_top + 20)
        self.description_label.Size = UDim2.new(1, -self.indent - self.margin, 0, 0)
    end
end

function c_element:nudge_label(is_lit)
    self.nudge = is_lit and 2 or 0
    self.label_motion = animate(self.title_label, "fast", {
        Position = pixels(self.indent + self.nudge, self:label_top()),
    })
end

function c_element:set_margin(margin)
    self.margin = margin
    self:place_label()
end

function c_element:set_icon(icon)
    if not self.base_indent then return end

    local is_shown = has_icon(icon)
    if self.icon_image then
        set_icon(self.icon_image, icon)
    elseif is_shown then
        self.icon_image = create_icon(self.face, icon, 14, {})
    end

    self.indent = self.base_indent + (is_shown and 20 or 0)
    self:place_label()
end

function c_element:set_title(title)
    self.title = tostring(title)
    self.name = self.title
    if self.title_label then self.title_label.Text = self.title end
    if self.search_entry then self.window.search:rename(self.search_entry, self.title) end
end

function c_element:set_name(name)
    self:set_title(name)
end

function c_element:set_description(description)
    self.description = description and tostring(description) or ""
    self:show_description()
end

function c_element:show_description()
    local text = self.lock_reason or self.description or ""
    if text == "" and not self.description_label then return end
    if not self.description_label then self:add_description_label() end

    self.description_label.Text = text
    self.description_label.Visible = text ~= ""
    self:measure_description()
end

function c_element:add_description_label()
    local is_inside = self.is_captioned == true
    local indent = is_inside and self.indent or 4
    local margin = is_inside and self.margin or 4
    local position = pixels(indent, is_inside and self.caption_top + 20 or self.face_height + 4)
    self.description_label = create("TextLabel", is_inside and self.face or self.row, {
        Position = position,
        Size = UDim2.new(1, -indent - margin, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextSize = 12,
        LineHeight = 1.1,
        TextColor3 = "text_soft",
    })
    watch_height(self.description_label, function()
        self:measure_description()
    end)
end

function c_element:measure_description()
    local label = self.description_label
    if not label then return end

    self.description_height = label.Visible and math.max(measure_text(label, "Y"), 12) or 0
    if self.is_captioned then self:place_label() end
    self:update_height(false)
end

function c_element:set_face_height(height)
    self.face_height = height
    self:update_height(false)
end

function c_element:update_height(is_animated)
    local height = self.face_height
    if self.is_captioned and self.description_height > 0 then
        height = math.max(self.description_height + self.caption_top * 2 + 22, height + 14)
    end
    if self.face then self.face.Size = UDim2.new(1, 0, 0, height) end
    if not self.is_captioned and self.description_height > 0 then
        height += self.description_height + 7
    end

    if self.drawer then
        self.drawer.Position = pixels(0, height + 4)
        if self.is_open then
            height += self.drawer_height + 4
        end
    end
    self.container.stack:set_height(self.slot, height, is_animated)
end

function c_element:add_drawer(transparency)
    self.drawer = create("Frame", self.row, {
        BackgroundColor3 = "field",
        BackgroundTransparency = transparency,
        Size = UDim2.new(1, 0, 0, 0),
        ClipsDescendants = true,
        Visible = false,
    })
    round(self.drawer, 7)
    outline(self.drawer, "border", 0.42)
end

function c_element:slide_drawer(is_open, height)
    self.is_open = is_open
    self.drawer_height = height
    self.drawer.Visible = true
    animate(self.drawer, "smooth", { Size = UDim2.new(1, 0, 0, is_open and height or 0) })
    self:update_height(true)
    after("smooth", function()
        if not self.is_open and self.drawer.Parent then self.drawer.Visible = false end
    end)
end

function c_element:can_interact()
    return self.is_enabled and not self.window:is_covered(self.row)
end

function c_element:accepts_press(instance, input)
    return self.is_enabled and self.window:accepts_press(instance, input)
end

function c_element:publish(keywords)
    local options = self.options
    self:set_description(options.description)
    if options.tooltip then self.window.tooltip:attach(self.row, tostring(options.tooltip)) end
    if options.visible == false then self:set_visible(false) end
    if options.disabled then self:set_enabled(false) end
    if options.locked then self:lock(options.locked) end

    local aliases = type(options.aliases) == "table" and table.concat(options.aliases, " ") or ""
    if self.title ~= "" then
        self.search_entry = self.window.search:register(
            self,
            table.concat({ tostring(keywords or ""), aliases, tostring(options.tooltip or "") }, " ")
        )
    end

    if self.read then
        self.initial_value = self:read()
        self:save_as("", function()
            return self:read()
        end, function(value)
            self:set(value)
        end)
    end

    self:follow_rule(options.visible_when, "hidden_by_rule")
    self:follow_rule(options.enabled_when, "disabled_by_rule")
    self.is_ready = true
    return self
end

function c_element:save_as(suffix, read, write)
    local container, options = self.container, self.options
    if not container.is_saved or self.title == "" and not options.flag then return end

    local path = container.path .. "/" .. self.title .. suffix
    local flag = options.flag and tostring(options.flag) .. suffix or path
    local entry: entry_t = {
        flag = flag,
        legacy_flag = path,
        title = self.title .. suffix,
        owner = suffix == "" and self or nil,
        is_transient = options.save == false or options.forget_state == true,
        read = read,
        write = write,
    }
    self.entries = self.entries or {}
    table.insert(self.entries, self.window.config:register(entry))
end

function c_element:commit(value, is_silent, ...)
    self.value = value
    self:render()
    self.refreshed:fire()

    if not is_silent then
        if self.is_ready then
            self:notify_change(...)
        else
            task.defer(function()
                self:notify_change()
            end)
        end
    end
    if self.is_ready and self.entries then self.window.config:touch() end
end

function c_element:notify_change(...)
    local value = self:get()
    invoke(self.title, self.callback, value, ...)
    self.changed:fire(value, ...)
end

function c_element:render() end

function c_element:get()
    return self.value
end

function c_element:reset(is_silent)
    if self.read then self:set(self.initial_value, is_silent) end
end

function c_element:on_changed(listener)
    return self.changed:connect(function(...)
        invoke(self.title, listener, ...)
    end)
end

function c_element:follow_rule(rule, restriction)
    if type(rule) ~= "table" then return end

    local source = rule.source or rule
    local test = rule.test or function(value)
        return value == true
    end
    local function update()
        local is_tested, is_met = pcall(test, source:get())
        self:restrict(restriction, not is_tested or not is_met)
    end

    self.janitor:add(source.refreshed:connect(update))
    update()
end

function c_element:restrict(restriction, is_active)
    local restrictions = self.restrictions
    restrictions[restriction] = is_active or nil
    self.is_enabled = not (restrictions.disabled or restrictions.disabled_by_rule or restrictions.locked)
    self.container.stack:set_visible(self.slot, not (restrictions.hidden or restrictions.hidden_by_rule))
    if self.is_enabled and not self.shade then return end

    if not self.shade then
        self.shade = create("TextButton", self.row, {
            BackgroundColor3 = "card",
            BackgroundTransparency = 0.45,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 10,
        })
        round(self.shade, 7)
    end
    self.shade.Visible = not self.is_enabled
end

function c_element:set_visible(is_visible)
    self:restrict("hidden", is_visible == false)
end

function c_element:set_enabled(is_enabled)
    self:restrict("disabled", is_enabled == false)
end

function c_element:lock(reason)
    self.lock_reason = type(reason) == "string" and reason or nil
    self:restrict("locked", true)
    self:show_description()
end

function c_element:unlock()
    self.lock_reason = nil
    self:restrict("locked", false)
    self:show_description()
end

function c_element:is_locked()
    return self.restrictions.locked == true
end

function c_element:move_to(index)
    self.container.stack:move_to(self.slot, tonumber(index) or 1)
end

function c_element:move_by(step)
    local siblings = self.container.stack:siblings(self.slot)
    self:move_to(table.find(siblings, self.slot) + step)
end

function c_element:move_up()
    self:move_by(-1)
end
function c_element:move_down()
    self:move_by(1)
end
function c_element:move_to_top()
    self:move_to(1)
end
function c_element:move_to_bottom()
    self:move_to(math.huge)
end

function c_element:flash()
    flash(self.row)
end

function c_element:destroy()
    if self.nested then self.nested:clear() end

    local siblings = self.container.elements
    local index = table.find(siblings, self)
    if index then table.remove(siblings, index) end

    for _, entry in self.entries or {} do
        self.window.config:unregister(entry)
    end
    if self.search_entry then self.window.search:unregister(self.search_entry) end
    if self.bind then self.window.binds:remove(self.bind) end
    self.window.elements[self] = nil
    self.janitor:clean()
    self.container.stack:remove(self.slot)
    discard(self.row)
end

local function create_field(parent, radius, properties)
    properties.BackgroundColor3 = properties.BackgroundColor3 or "field"

    local field = create("TextButton", parent, properties)
    round(field, radius)
    return field, outline(field, "border", 0.45)
end

local c_key_chip = define_class()

c_key_chip.styles = {
    compact = {
        size = pixels(56, 20),
        radius = 5,
        surface = "field",
        transparency = 0.25,
        font = "medium",
        text_size = 11,
        text = "text",
        border = "border",
        border_transparency = 0.45,
        prompt = "...",
        icon = "keyboard",
    },
    wide = {
        size = pixels(94, 24),
        radius = 6,
        surface = "field",
        transparency = 0.22,
        font = "medium",
        text_size = 11,
        text = "text",
        border = "border",
        border_transparency = 1,
        prompt = "Press key...",
    },
    listed = {
        size = pixels(82, 24),
        radius = 6,
        surface = "card",
        transparency = 0.15,
        font = "bold",
        text_size = 11,
        text = "accent_dim",
        border = "accent",
        border_transparency = 0.25,
        prompt = "Press...",
    },
}

function c_key_chip.new(window, bind, parent, style_name, position)
    local style = c_key_chip.styles[style_name]
    local self = setmetatable({
        window = window,
        bind = bind,
        style = style,
        is_spelled_out = style_name == "wide",
        is_dense = false,
        is_listening = false,
        is_lit = false,
    }, c_key_chip)
    self.button, self.border = create_field(parent, style.radius, {
        BackgroundColor3 = style.surface,
        BackgroundTransparency = style.transparency,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = position,
        Size = style.size,
    })
    self.border.Transparency = style.border_transparency
    self.label = create("TextLabel", self.button, {
        FontFace = style.font,
        TextSize = style.text_size,
        TextColor3 = "text_muted",
        TextXAlignment = Enum.TextXAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    if style.icon then self.icon = create_icon(self.button, style.icon, 12, { ImageColor3 = "text_muted" }) end

    self.button.Activated:Connect(function()
        self:listen()
    end)
    self.connection = bind.changed:connect(function()
        self:render()
    end)
    if self.icon then
        attach_hover(self.button, function()
            self:hover(true)
        end, function()
            self:hover(false)
        end)
    end
    self:render()
    self.is_ready = true
    return self
end

function c_key_chip:hover(is_lit)
    self.is_lit = is_lit
    if not self.is_listening then self:render() end
end

function c_key_chip:get_width()
    if not self.is_dense then return self.style.size.X.Offset end
    return self.bind.key and 44 or 26
end

function c_key_chip:set_dense(is_dense)
    if self.is_dense == is_dense then return end
    self.is_dense = is_dense
    if not self.is_listening then self:render() end
end

function c_key_chip:show_text(text, has_icon)
    local is_bare = has_icon and self.is_dense
    self.label.Text = is_bare and "" or text
    self.label.Position = pixels(has_icon and 18 or 0, 0)
    self.label.Size = UDim2.new(1, has_icon and -22 or 0, 1, 0)
    self.button.Size = UDim2.new(UDim.new(0, self:get_width()), self.style.size.Y)
    if not self.icon then return end

    self.icon.Visible = has_icon
    self.icon.Position = is_bare and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 13, 0.5, 0)
end

function c_key_chip:render()
    local key, style, is_lit = self.bind.key, self.style, self.is_lit
    self:show_text(self.is_spelled_out and describe_key(key) or format_key(key), key == nil and self.icon ~= nil)
    local label_role = key and style.text or "text_muted"
    local border_role = is_lit and "border_light" or key and style.border or "border"
    local border_transparency = is_lit and 0.2 or style.border_transparency
    if self.is_ready then
        animate_color(self.label, "fast", "TextColor3", label_role)
        animate_color(self.border, "fast", "Color", border_role)
        animate(self.border, "fast", { Transparency = border_transparency })
    else
        theme.bind(self.label, "TextColor3", label_role)
        theme.bind(self.border, "Color", border_role)
        self.border.Transparency = border_transparency
    end
end

function c_key_chip:listen()
    local is_started = self.window.binds:begin_capture(self, function(is_confirmed, key)
        self.is_listening = false
        if is_confirmed then self.window.binds:update(self.bind, key, self.bind.mode) end
        if self.button.Parent then self:render() end
    end)
    if not is_started then return end

    self.is_listening = true
    self:show_text(self.style.prompt, false)
    animate_color(self.border, "fast", "Color", "accent")
    animate(self.border, "fast", { Transparency = 0.05 })
end

local c_toggle = define_class(c_element)

c_toggle.__newindex = function(object, key, value)
    if key == "Enabled" then
        object:set(value)
    else
        rawset(object, to_snake_case(key), value)
    end
end

function c_toggle.new(container, options)
    local self = setmetatable({}, c_toggle)
    self:prepare(container, "Toggle", options, display.is_touch and 42 or 32)
    self.is_captioned = true
    self.value = options.default == true

    self:add_face(display.is_touch and "TextButton" or "Frame", {
        BackgroundColor3 = "field_hover",
        BackgroundTransparency = 1,
    })
    round(self.face, 6)
    self:add_label(13, 4, 46)
    self:add_switch()
    self:render()
    self:add_bind()
    attach_hover(self.face, function()
        self:hover(true)
    end, function()
        self:hover(false)
    end)
    return self:publish("switch checkbox")
end

function c_toggle:add_switch()
    self.track = create("Frame", self.face, {
        BackgroundColor3 = "switch_off",
        BackgroundTransparency = 0.2,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -2, 0.5, 0),
        Size = pixels(38, 20),
    })
    round(self.track, 10)
    self.knob = create("Frame", self.track, {
        BackgroundColor3 = "switch_knob",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 10, 0.5, 0),
        Size = pixels(14, 14),
    })
    round(self.knob, 7)

    self.switch = display.is_touch and self.face
        or create("TextButton", self.face, {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.fromScale(1, 0.5),
            Size = pixels(44, 28),
        })
    self.switch.Activated:Connect(function()
        if self:can_interact() then self:set(not self.value) end
    end)
end

function c_toggle:hover(is_hovered)
    local is_lit = is_hovered and self:can_interact()
    self.is_lit = is_lit
    animate(self.face, "fast", { BackgroundTransparency = is_lit and 0.65 or 1 })
    self:nudge_label(is_lit)
    animate_color(self.title_label, "fast", "TextColor3", (is_lit or self.value) and "text" or "text_dim")
end

function c_toggle:render()
    local is_active = self.value
    self.enabled = is_active
    local track_role = is_active and "accent" or "switch_off"
    local knob_role = is_active and "accent_text" or "switch_knob"
    local title_role = (is_active or self.is_lit) and "text" or "text_dim"
    local knob_pos = UDim2.new(is_active and 1 or 0, is_active and -10 or 10, 0.5, 0)

    if self.is_ready then
        animate_color(self.track, "fast", "BackgroundColor3", track_role)
        animate(self.track, "fast", { BackgroundTransparency = is_active and 0.05 or 0.2 })
        animate_color(self.knob, "hover", "BackgroundColor3", knob_role)
        animate_color(self.title_label, "fast", "TextColor3", title_role)
        animate(self.knob, "hover", { Position = knob_pos })
        animate(self.knob, "hover", { Size = pixels(16, 13) })
        task.delay(0.12, animate, self.knob, "release", { Size = pixels(14, 14) })
    else
        theme.bind(self.track, "BackgroundColor3", track_role)
        self.track.BackgroundTransparency = is_active and 0.05 or 0.2
        theme.bind(self.knob, "BackgroundColor3", knob_role)
        theme.bind(self.title_label, "TextColor3", title_role)
        self.knob.Position = knob_pos
    end
    if self.bind then self.window.binds.activity:fire() end
end

function c_toggle:read()
    return self.value
end

function c_toggle:set(value, is_silent)
    local is_active = value == true
    if is_active ~= self.value then self:commit(is_active, is_silent) end
end

function c_toggle:switch_off()
    if not self.value or self.is_setting then return end
    self.value = false
    self.enabled = false
    self:notify_change()
end

function c_toggle:toggle(value)
    if value == nil then value = not self.value end
    self:set(value)
end

function c_toggle:select(value)
    self:toggle(value)
end

function c_toggle:add_bind()
    local options = self.options
    if options.no_bind_manager or options.keybind == false or self.title == "" then return end

    self.bind = self.window.binds:add({
        title = self.title,
        path = self.container.path,
        key = find_key(options.keybind),
        mode = options.key_mode == "Hold" and "Hold" or "Toggle",
        is_listed = true,
        is_managed = true,
        is_active = function()
            return self.value
        end,
        activate = function(is_active)
            if self.is_enabled then self:set(is_active) end
        end,
    })

    self.bind.changed:connect(function()
        self:show_bind()
    end)
    self:show_bind()
    watch_extent(self.face, "X", function(width)
        self.face_width = width
        self:show_bind()
    end)
    self:save_as("/Key", function()
        return self.bind.key or "__NONE__"
    end, function(key)
        self:set_key(key)
    end)
    self:save_as("/Mode", function()
        return self.bind.mode
    end, function(mode)
        self:set_key_mode(mode)
    end)
    self.face.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton2 and not self.window.binds:is_capturing() then
            self:open_bind_menu()
        end
    end)
    self.face.TouchLongPress:Connect(function(_, state)
        if state == Enum.UserInputState.Begin then self:open_bind_menu() end
    end)
end

function c_toggle:show_bind()
    local options, bind = self.options, self.bind
    local width = self.face_width or 300
    local is_offered = options.allow_keybind == nil and not display.is_touch and width >= 180
    local is_shown = bind.key ~= nil or options.keybind ~= nil or options.allow_keybind == true or is_offered
    if not self.chip and not is_shown then return end
    if not self.chip then self:add_chip() end

    self.chip:set_dense(width < 300)
    self.chip.button.Visible = is_shown
    self:set_margin(is_shown and self.chip:get_width() + 52 or 46)
end

function c_toggle:add_chip()
    self.chip = c_key_chip.new(self.window, self.bind, self.face, "compact", UDim2.new(1, -46, 0.5, 0))
    self.window.tooltip:attach(
        self.chip.button,
        "Click and press a key, Backspace removes it.\nRight click: Toggle or Hold."
    )
end

function c_toggle:set_key(key)
    if self.bind then self.window.binds:update(self.bind, find_key(key), self.bind.mode) end
end

function c_toggle:get_key()
    return self.bind and self.bind.key
end

function c_toggle:set_key_mode(mode)
    if self.bind then self.window.binds:update(self.bind, self.bind.key, mode == "Hold" and "Hold" or "Toggle") end
end

function c_toggle:open_bind_menu()
    if not self:can_interact() then return end

    local popup = self.window.popups:open(self.track, self.container:viewport(), Vector2.new(190, 84))
    local key_row = create("Frame", popup.panel, {
        BackgroundTransparency = 1,
        Position = pixels(12, 10),
        Size = UDim2.new(1, -24, 0, 26),
    })
    create("TextLabel", key_row, { Size = UDim2.new(1, -90, 1, 0), Text = "Keybind" })
    popup.janitor:add(c_key_chip.new(self.window, self.bind, key_row, "listed", UDim2.fromScale(1, 0.5)).connection)
    self:add_mode_switch(popup.panel)
end

function c_toggle:add_mode_switch(panel)
    local bind = self.bind
    local rail = create("Frame", panel, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.1,
        Position = pixels(12, 46),
        Size = UDim2.new(1, -24, 0, 26),
    })
    round(rail, 7)

    local marker = create("Frame", rail, {
        BackgroundColor3 = "accent",
        BackgroundTransparency = 0.72,
        Size = UDim2.new(0.5, -4, 1, -4),
    })
    round(marker, 6)

    local function show_mode()
        animate(marker, "fast", { Position = UDim2.new(bind.mode == "Hold" and 0.5 or 0, 2, 0, 2) })
    end

    for index, mode in { "Toggle", "Hold" } do
        local button = create("TextButton", rail, {
            Position = UDim2.fromScale((index - 1) * 0.5, 0),
            Size = UDim2.fromScale(0.5, 1),
            Text = mode,
            TextSize = 11,
        })
        button.Activated:Connect(function()
            self:set_key_mode(mode)
            show_mode()
        end)
    end

    show_mode()
end

local c_button = define_class(c_element)

c_button.text_roles = { primary = "accent", danger = "danger" }

function c_button.new(container, options)
    local self = setmetatable({}, c_button)
    if options.title == "" then options.title = "Button" end
    self:prepare(container, "Button", options, display.is_touch and 38 or 34)
    self.role = c_button.text_roles[lowercase(tostring(options.style))] or "text_dim"

    self:add_face("TextButton", {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.35,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.fromScale(0.5, 0),
        ClipsDescendants = true,
    })
    round(self.face, 7)
    self:add_label(12, 10, 28)
    self.chevron = create_chevron(self.face, 10, "text_dim")
    self:highlight(false)

    attach_highlight(self.face, 0.35, 0.18, function(is_hovered)
        self:highlight(is_hovered)
    end)
    attach_press(self.face, 0.985, function(button, input)
        return self:accepts_press(button, input)
    end)
    self.face.Activated:Connect(function()
        self:press()
    end)
    return self:publish("action")
end

function c_button:highlight(is_hovered)
    animate_color(self.title_label, "fast", "TextColor3", is_hovered and "text" or self.role)
    animate_color(self.chevron, "fast", "ImageColor3", is_hovered and "accent" or "text_dim")
    if self.icon_image then
        animate_color(self.icon_image, "fast", "ImageColor3", is_hovered and "accent" or self.role)
    end

    self:nudge_label(is_hovered)
    animate(self.chevron, "hover", { Position = UDim2.new(1, is_hovered and -14 or -17, 0.5, 0) })
end

function c_button:press()
    if not self:can_interact() then return end
    local question = self.options.confirm
    if not question then return self:fire() end

    self.window:dialog({
        title = self.title,
        content = question == true and "Are you sure?" or tostring(question),
        buttons = {
            { title = "Cancel" },
            {
                title = "Confirm",
                style = self.options.style or "primary",
                callback = function()
                    self:fire()
                end,
            },
        },
    })
end

function c_button:fire()
    invoke(self.title, self.callback)
    self.changed:fire()
end

local c_slider = define_class(c_element)

function c_slider.new(container, options)
    local self = setmetatable({}, c_slider)
    self:prepare(container, "Slider", options, 48)
    self.minimum = tonumber(options.minimum) or 0
    self.maximum = tonumber(options.maximum) or 100
    if self.maximum <= self.minimum then self.maximum = self.minimum + 1 end

    self.suffix = tostring(options.suffix or "")
    self:choose_step()
    self.value = self:normalize(options.default or self.minimum)

    self:add_face("Frame", { BackgroundTransparency = 1 })
    self:add_label(12, 2, 78, 18)
    self.box = create("TextBox", self.face, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = pixels(76, 18),
        FontFace = fonts.medium,
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    self.box.Focused:Connect(function()
        self.box.Text = self:format(self.value)
    end)
    self.box.FocusLost:Connect(function()
        self:submit_text()
    end)
    self:add_bar()
    self:render()
    return self:publish(self.suffix)
end

function c_slider:choose_step()
    local options = self.options
    local decimals = tonumber(options.decimals)
    local step = tonumber(options.step)

    if not step and decimals then step = 10 ^ -decimals end
    if not step then
        local is_whole = self.minimum % 1 == 0 and self.maximum % 1 == 0 and (tonumber(options.default) or 0) % 1 == 0
        step = is_whole and 1 or 0.01
    end

    self.step = math.max(step, 0.0001)
    self.decimals = decimals or #string.format("%.4f", self.step):match("%.(%d-)0*$")
end

function c_slider:format(value)
    local text = string.format("%." .. self.decimals .. "f", value)
    return text:find(".", 1, true) and text:gsub("%.?0+$", "") or text
end

function c_slider:normalize(value)
    local number = tonumber(value)
    if not number or number ~= number then number = self.value or self.minimum end

    local snapped = self.minimum
        + math.round((math.clamp(number, self.minimum, self.maximum) - self.minimum) / self.step) * self.step
    return tonumber(self:format(math.min(snapped, self.maximum))) + 0
end

function c_slider:add_bar()
    local area = create("TextButton", self.face, { Position = pixels(1, 20), Size = UDim2.new(1, -2, 0, 24) })
    self.rail = create("Frame", area, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.2,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 9, 0.5, 0),
        Size = UDim2.new(1, -18, 0, 6),
    })
    round_fully(self.rail)

    self.fill = create("Frame", self.rail, { Size = UDim2.fromScale(0, 1) })
    round_fully(self.fill)
    fill_with_glint(self.fill, "accent_glint", 0, self.container:viewport())
    self.knob = create("Frame", self.rail, {
        BackgroundColor3 = "accent_dim",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = pixels(12, 12),
        ZIndex = 2,
    })
    round_fully(self.knob)
    outline(self.knob, "accent", 0).Thickness = 2
    area.InputBegan:Connect(function(input)
        if self:accepts_press(area, input) then self:begin_drag(input) end
    end)
end

function c_slider:begin_drag(input)
    local start = to_plane(input.Position)
    local is_engaged = input.UserInputType ~= Enum.UserInputType.Touch

    local function update(position)
        if not is_engaged and math.abs(position.X - start.X) < 7 then return end
        is_engaged = true
        self.container:set_scrolling(false)
        self:drag_to(position)
    end

    local corner, extent = self.rail.AbsolutePosition, self.rail.AbsoluteSize
    self.track = { start = corner.X, extent = math.max(extent.X, 1), height = corner.Y + extent.Y / 2 }
    self:grip(true)
    update(start)
    self.window.pointer:follow(input, update, function()
        self:grip(false)
        self.track = nil
        if is_engaged then self:finish_drag() end
    end)
end

function c_slider:grip(is_held)
    animate(self.knob, "hover", { Size = is_held and pixels(16, 16) or pixels(12, 12) })
    animate_color(self.box, "fast", "TextColor3", is_held and "accent" or "text")
end

function c_slider:drag_to(position)
    local ratio = math.clamp((position.X - self.track.start) / self.track.extent, 0, 1)
    local value = self:normalize(self.minimum + (self.maximum - self.minimum) * ratio)
    if value ~= self.value then self:commit(value, self.options.deferred == true, true) end
end

function c_slider:finish_drag()
    self.container:set_scrolling(true)
    if self.options.deferred then self:notify_change(false) end
end

function c_slider:submit_text()
    local number = self.box.Text:gsub(",", "."):match("%-?%d*%.?%d+")
    self:set(number)
    self:render()
end

function c_slider:render()
    local ratio = (self.value - self.minimum) / (self.maximum - self.minimum)
    animate(self.fill, "fast", { Size = UDim2.fromScale(ratio, 1) })
    animate(self.knob, "fast", { Position = UDim2.fromScale(ratio, 0.5) })
    if not self.box:IsFocused() then self.box.Text = self:format(self.value) .. self.suffix end
end

function c_slider:read()
    return self.value
end

function c_slider:set(value, is_silent)
    local normalized = self:normalize(value)
    if normalized ~= self.value then self:commit(normalized, is_silent) end
end

local c_input = define_class(c_element)

function c_input.new(container, options)
    local self = setmetatable({}, c_input)
    self:prepare(container, "Input", options, display.is_touch and 38 or 34)
    self.is_numeric = options.numeric == true
        or options.numbers_only == true
        or options.minimum ~= nil
        or options.maximum ~= nil
    self.value = self:normalize(options.default) or ""

    self:add_face("Frame", { BackgroundColor3 = "field", BackgroundTransparency = 0.3 })
    round(self.face, 7)
    self.border = outline(self.face, "border", 0.42)
    self.box = create("TextBox", self.face, {
        Position = pixels(10, 0),
        Size = UDim2.new(1, -20, 1, 0),
        Text = self.value,
        PlaceholderText = tostring(options.placeholder or self.title),
        ClearTextOnFocus = options.clear_on_focus == true,
    })
    if options.caption ~= false and self.title ~= "" then self:add_caption() end

    attach_hover(self.face, function()
        self:highlight(0.22, "border", 0.28)
    end, function()
        self:highlight(0.3, "border", 0.42)
    end)
    self.box.Focused:Connect(function()
        self:highlight(0.16, "accent", 0.12)
    end)
    self.box.FocusLost:Connect(function(is_confirmed)
        self:submit(is_confirmed)
    end)
    self.box:GetPropertyChangedSignal("Text"):Connect(function()
        self:follow_typing()
    end)
    return self:publish(options.placeholder)
end

function c_input:add_caption()
    self.title_label = create("TextLabel", self.face, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -10, 0, 0),
        Size = UDim2.fromScale(0, 1),
        Text = self.title,
        TextSize = 10,
        TextColor3 = "text_muted",
    })
    fit_text(self.title_label, function()
        self:show_caption()
    end)
end

function c_input:show_caption()
    local label = self.title_label
    if not label then return end

    local is_shown = self.box.Text ~= "" or self.options.placeholder ~= nil
    label.Visible = is_shown
    self.box.Size = UDim2.new(1, is_shown and -measure_text(label, "X") - 28 or -20, 1, 0)
end

function c_input:follow_typing()
    self:show_caption()
    if self.options.live and self.box:IsFocused() then self:set(self.box.Text) end
end

function c_input:highlight(transparency, role, border_transparency)
    if role == "border" and self.box:IsFocused() then return end
    animate(self.face, "fast", { BackgroundTransparency = transparency })
    animate(self.border, "fast", { Transparency = border_transparency })
    animate_color(self.border, "fast", "Color", role)
end

function c_input:normalize(value)
    local options = self.options
    local text = tostring(value == nil and "" or value)
    if options.max_length then text = limit_text(text, options.max_length) end
    if not self.is_numeric or text == "" then return text end

    local number = tonumber((text:gsub(",", "."):match("%-?%d*%.?%d*")))
    if not number then return nil, "A number is expected" end
    number = math.clamp(number, tonumber(options.minimum) or -math.huge, tonumber(options.maximum) or math.huge)
    return number % 1 == 0 and string.format("%.0f", number) or tostring(number)
end

function c_input:accept(value)
    local options = self.options
    local text, message = self:normalize(value)
    if not text then return nil, message end
    if options.pattern and not text:find(options.pattern) then return nil, "The text does not match the pattern" end
    if not options.validate then return text end

    local is_checked, is_valid, reason = pcall(options.validate, text)
    if is_checked and is_valid then return text end
    return nil, tostring(is_checked and reason or is_valid)
end

function c_input:submit(is_confirmed)
    self:highlight(0.3, "border", 0.42)
    local text = self:accept(self.box.Text)
    if text == self.value and is_confirmed then
        self:notify_change()
    else
        self:set(text or self.value)
    end
    self:render()
end

function c_input:render()
    if not self.box:IsFocused() then self.box.Text = self.value end
end

function c_input:read()
    return self.value
end

function c_input:set(value, is_silent)
    local text, message = self:accept(value)
    if not text then return false, message end
    if text ~= self.value then self:commit(text, is_silent) end
    return true
end

local c_dropdown = define_class(c_element)

function c_dropdown.new(container, options)
    local self = setmetatable({}, c_dropdown)
    self:prepare(container, "Dropdown", options, display.is_touch and 38 or 34)
    self.is_multiple = options.is_multiple == true
    self.items = type(options.items) == "table" and options.items or {}
    self.row_height = display.is_touch and 34 or 26
    self.value = self:resolve(options.default)
    if self.value == nil then self.value = self:fallback() end

    self:add_face("TextButton", {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.3,
        ClipsDescendants = true,
    })
    round(self.face, 7)
    self:add_label(12, 10, 30)
    self.badge = create("Frame", self.face, {
        BackgroundColor3 = "badge",
        BackgroundTransparency = 0.35,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(1, -17, 0.5, 0),
        Size = pixels(20, 20),
    })
    round(self.badge, 5)
    create_icon(self.badge, "chevron-right", 13, { Position = UDim2.fromScale(0.5, 0.5) })
    self:render()

    attach_highlight(self.face, 0.3, 0.2)
    attach_press(self.face, 1, function(button, input)
        return self:accepts_press(button, input)
    end)
    self.face.Activated:Connect(function()
        if self:can_interact() then self:show_list(not self.is_open) end
    end)

    local keywords = {}
    for index = 1, math.min(#self.items, 60) do
        keywords[index] = tostring(self.items[index])
    end
    return self:publish(table.concat(keywords, " "))
end

function c_dropdown:set_title(title)
    c_element.set_title(self, title)
    self:render()
end

function c_dropdown:find_item(source)
    if source == nil then return nil end

    local wanted = tostring(source)
    for _, item in self.items do
        if item == source or tostring(item) == wanted then return item end
    end
    return nil
end

function c_dropdown:resolve(source)
    if not self.is_multiple then return self:find_item(type(source) == "table" and source[1] or source) end

    local chosen = {}
    for key, value in type(source) == "table" and source or { source } do
        local item = self:find_item(type(key) == "number" and value or value and key or nil)
        if item ~= nil and not table.find(chosen, item) then table.insert(chosen, item) end
    end
    return chosen
end

function c_dropdown:fallback()
    if self.is_multiple or self.options.allow_none or self.options.placeholder then return nil end
    return self.items[1]
end

function c_dropdown:is_same(value)
    if not self.is_multiple then return value == self.value end
    if #value ~= #self.value then return false end

    for _, item in value do
        if not table.find(self.value, item) then return false end
    end
    return true
end

function c_dropdown:is_selected(item)
    if self.is_multiple then return table.find(self.value, item) ~= nil end
    return self.value == item
end

function c_dropdown:describe()
    local placeholder = tostring(self.options.placeholder or "Select")
    if not self.is_multiple then return self.value ~= nil and tostring(self.value) or placeholder end

    local names = {}
    for index, item in self.value do
        names[index] = tostring(item)
    end
    return #names > 0 and table.concat(names, ", ") or placeholder
end

function c_dropdown:render()
    self.title_label.Text = self.title ~= "" and self.title .. " • " .. self:describe() or self:describe()
    if self.is_open then self.list:refresh() end
end

function c_dropdown:get()
    return self.is_multiple and table.clone(self.value) or self.value
end

function c_dropdown.to_plain(item)
    local kind = type(item)
    return (kind == "string" or kind == "number" or kind == "boolean") and item or tostring(item)
end

function c_dropdown:read()
    if self.wanted ~= nil then return self.wanted end
    if not self.is_multiple then return self.value ~= nil and c_dropdown.to_plain(self.value) or nil end

    local plain = {}
    for index, item in self.value do
        plain[index] = c_dropdown.to_plain(item)
    end
    return plain
end

function c_dropdown:set(source, is_silent)
    local value = self:resolve(source)
    local is_unknown = source ~= nil
        and (value == nil or self.is_multiple and #value == 0 and type(source) == "table" and next(source) ~= nil)
    self.wanted = is_unknown and source or nil
    if not is_unknown and not self:is_same(value) then self:commit(value, is_silent) end
end

function c_dropdown:refresh(items, default)
    if type(items) == "table" then self.items = items end

    local source = default
    if source == nil then source = self.wanted end
    if source == nil then source = self.value end

    local value = self:resolve(source)
    local is_found = value ~= nil and (not self.is_multiple or #value > 0)
    if is_found or default ~= nil then self.wanted = nil end
    if value == nil then value = self:resolve(self.value) end
    if value == nil then value = self:fallback() end
    if not self:is_same(value) then
        self:commit(value, default ~= nil)
    else
        self:render()
    end
    if self.is_open then self:show_list(true) end
end

function c_dropdown:add(item)
    local items = table.clone(self.items)
    table.insert(items, item)
    self:refresh(items)
end

function c_dropdown:remove(item)
    local items = table.clone(self.items)
    local index = table.find(items, item)
    if index then table.remove(items, index) end
    self:refresh(items)
end

function c_dropdown:show_list(is_open)
    if not self.list then self:build_list() end

    local top = self.filter_field and 30 or 0
    local content_height = self.list:measure(math.max(#self.items, 1))
    local height = math.min(content_height + top, 268)
    animate(self.badge, "smooth", { Rotation = is_open and 90 or 0 })

    if is_open then
        self.list.scroller.Size = UDim2.new(1, 0, 0, height - top)
        self.list.scroller.ScrollingEnabled = content_height > height - top
        self:filter(self.filter_box and self.filter_box.Text or "")
        if not self.is_open then self:unroll_rows() end
    end
    self:slide_drawer(is_open, height)
end

function c_dropdown:build_list()
    local has_filter = #self.items > 8 and self.options.search ~= false
    self:add_drawer(0.22)
    self.list = c_list_view.new(self.drawer, {
        Position = pixels(0, has_filter and 30 or 0),
        ScrollBarThickness = 2,
    }, { row_height = self.row_height, spacing = 2, padding = 4 }, function(parent)
        return self:create_row(parent)
    end)
    self.empty_label = create("TextLabel", self.drawer, {
        Position = pixels(12, has_filter and 34 or 4),
        Size = UDim2.new(1, -24, 0, self.row_height),
        TextColor3 = "text_muted",
        Visible = false,
    })
    if has_filter then self:add_filter() end
end

function c_dropdown:add_filter()
    self.filter_field = create("Frame", self.drawer, {
        BackgroundColor3 = "card",
        BackgroundTransparency = 0.3,
        Position = pixels(4, 4),
        Size = UDim2.new(1, -8, 0, 26),
    })
    round(self.filter_field, 5)
    create_icon(self.filter_field, "search", 12, {
        Position = UDim2.new(0, 14, 0.5, 0),
        ImageColor3 = "text_muted",
    })
    self.filter_box = create("TextBox", self.filter_field, {
        Position = pixels(26, 0),
        Size = UDim2.new(1, -34, 1, 0),
        PlaceholderText = "Search...",
    })
    self.filter_box:GetPropertyChangedSignal("Text"):Connect(function()
        self:filter(self.filter_box.Text)
    end)
end

function c_dropdown:filter(text)
    local query = lowercase(trim(text))
    local matches = {}
    for _, item in self.items do
        if query == "" or lowercase(tostring(item)):find(query, 1, true) then table.insert(matches, item) end
    end

    self.empty_label.Visible = #matches == 0
    self.empty_label.Text = #self.items == 0 and "The list is empty" or "Nothing found"
    self.list:set_records(matches)
end

function c_dropdown:unroll_rows()
    for index, row in self.list.rows do
        row.label.Position = pixels(0, 0)
        task.delay((index - 1) * 0.018, animate, row.label, "fast", { Position = pixels(row.indent, 0) })
    end
end

function c_dropdown:create_row(parent)
    local frame = create("TextButton", parent, {
        BackgroundColor3 = "field_hover",
        Size = UDim2.new(1, 0, 0, self.row_height),
        ClipsDescendants = true,
    })
    round(frame, 5)
    local dot = create("Frame", frame, {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 10, 0.5, 0),
        Size = pixels(8, 8),
        Visible = false,
    })
    round_fully(dot)
    local label = create("TextLabel", frame, { TextTruncate = Enum.TextTruncate.AtEnd })
    local mark = create_icon(frame, "check", 12, {
        Position = UDim2.new(1, -14, 0.5, 0),
        ImageColor3 = "accent",
        Visible = false,
    })
    local row = { frame = frame, label = label, indent = 8 }

    local function highlight(is_hovered)
        local is_lit = is_hovered or self:is_selected(row.item)
        animate(frame, "fast", { BackgroundTransparency = is_hovered and 0.25 or 1 })
        animate(label, "hover", { Position = pixels(row.indent + (is_hovered and 4 or 0), 0) })
        animate_color(label, "fast", "TextColor3", is_lit and "text" or "text_dim")
    end

    row.show = function(item)
        local is_selected = self:is_selected(item)
        local color = type(self.options.accent) == "function" and self.options.accent(item) or nil
        row.item = item
        row.indent = color and 24 or 8
        dot.Visible = color ~= nil
        if color then dot.BackgroundColor3 = color end

        label.Text = tostring(item)
        label.Position = pixels(row.indent, 0)
        label.Size = UDim2.new(1, -row.indent - (self.is_multiple and 26 or 8), 1, 0)
        mark.Visible = self.is_multiple and is_selected
        theme.bind(label, "TextColor3", is_selected and "text" or "text_dim")
    end

    attach_hover(frame, function()
        highlight(true)
    end, function()
        highlight(false)
    end)
    attach_press(frame, 1, function(button, input)
        return self:accepts_press(button, input)
    end)
    frame.Activated:Connect(function()
        if self:can_interact() then self:pick(row.item) end
    end)
    return row
end

function c_dropdown:pick(item)
    if not self.is_multiple then
        self:show_list(false)
        return self:set(item)
    end

    local chosen = table.clone(self.value)
    local index = table.find(chosen, item)
    if index then
        table.remove(chosen, index)
    else
        table.insert(chosen, item)
    end
    self:set(chosen)
end

local c_keybind = define_class(c_element)

function c_keybind.new(container, options)
    local self = setmetatable({}, c_keybind)
    self:prepare(container, "Keybind", options, display.is_touch and 40 or 32)
    self.is_captioned = true
    self.is_active = options.default_active == true
    self.value = find_key(options.default or options.key)
    if options.is_modern then self.callback = options.on_changed end

    self:add_face("Frame", { BackgroundTransparency = 1 })
    self:add_label(12, 4, 102)
    self.bind = self.window.binds:add({
        title = self.title,
        path = container.path,
        key = self.value,
        mode = (options.mode == "Hold" or options.hold == true) and "Hold" or "Toggle",
        is_listed = options.show_in_list == true,
        is_managed = not options.no_bind_manager,
        is_active = function()
            return self.is_active
        end,
        activate = function(is_active)
            self:trigger(is_active)
        end,
    })
    self.chip = c_key_chip.new(self.window, self.bind, self.face, "wide", UDim2.new(1, -2, 0.5, 0))
    self.bind.changed:connect(function()
        self:key_changed()
    end)
    return self:publish("bind hotkey shortcut")
end

function c_keybind:trigger(is_active)
    if not self.is_enabled then return end

    local options, key, is_hold = self.options, self.bind.key, self.bind.mode == "Hold"
    self.is_active = is_active
    invoke(self.title, options.on_trigger, is_active)
    if options.is_modern then
        invoke(self.title, options.callback, if is_hold then is_active else key)
    elseif not options.on_trigger and (is_active or not is_hold) then
        invoke(self.title, options.callback, key)
    end
    self.window.binds.activity:fire()
end

function c_keybind:key_changed()
    if self.bind.key ~= self.value then self:commit(self.bind.key, self.is_quiet) end
end

function c_keybind:read()
    return self.value or "__NONE__"
end

function c_keybind:set(key, is_silent)
    self.is_quiet = is_silent
    self.window.binds:update(self.bind, find_key(key), self.bind.mode)
    self.is_quiet = nil
end

local c_color_picker = define_class(c_element)

function c_color_picker.new(container, options)
    local self = setmetatable({}, c_color_picker)
    self:prepare(container, "Color", options, display.is_touch and 40 or 32)
    self.is_captioned = true
    self.has_alpha = options.alpha ~= nil
    self.alpha = math.clamp(tonumber(options.alpha) or 1, 0, 1)
    self.value = c_color_picker.parse(options.color or options.default) or theme.target.accent
    self.channels = {}

    self:add_face("TextButton", {})
    self:add_label(12, 4, 42)
    self.swatch = create("Frame", self.face, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -2, 0.5, 0),
        Size = pixels(34, 18),
    })
    round(self.swatch, 5)
    outline(self.swatch, "border_light", 0.3)
    self.face.Activated:Connect(function()
        if self:can_interact() then self:show_panel(not self.is_open) end
    end)
    self:render()

    if self.has_alpha then
        self:save_as("/Alpha", function()
            return self.alpha
        end, function(alpha)
            self:set_alpha(alpha)
        end)
    end
    return self:publish("colour color picker rgb hex")
end

function c_color_picker.parse(source)
    if type(source) ~= "string" then return typeof(source) == "Color3" and source or nil end
    local is_valid, color = pcall(Color3.fromHex, source)
    return is_valid and color or nil
end

function c_color_picker:render()
    local color = self.value
    self.swatch.BackgroundColor3 = color
    self.swatch.BackgroundTransparency = 1 - self.alpha
    if not self.drawer then return end

    local shares = { color.R, color.G, color.B, self.alpha }
    for index, fill in self.channels do
        animate(fill, "fast", {
            Size = UDim2.fromScale(math.clamp(shares[index], 0, 1), 1),
        })
    end
    if not self.code_box:IsFocused() then self.code_box.Text = "#" .. color:ToHex():upper() end
end

function c_color_picker:notify_change()
    c_element.notify_change(self, self.alpha)
end

function c_color_picker:read()
    return self.value
end

function c_color_picker:set(source, is_silent)
    local color = c_color_picker.parse(source)
    if color and color ~= self.value then self:commit(color, is_silent) end
end

function c_color_picker:set_alpha(alpha, is_silent)
    local clamped = math.clamp(tonumber(alpha) or 1, 0, 1)
    if clamped == self.alpha then return end
    self.alpha = clamped
    self:commit(self.value, is_silent)
end

function c_color_picker:show_panel(is_open)
    if not self.drawer then self:build_panel() end
    self:slide_drawer(is_open, self.has_alpha and 132 or 108)
end

function c_color_picker:build_panel()
    self:add_drawer(0.25)
    for index, code in { "FF3B52", "FFFFFF", "FF94C2", "B694FF", "6EB6FF", "56E8A8", "FBBF24" } do
        local button = create("TextButton", self.drawer, {
            BackgroundColor3 = Color3.fromHex(code),
            BackgroundTransparency = 0,
            Position = pixels(index * 24 - 16, 9),
            Size = pixels(18, 18),
        })
        round_fully(button)
        button.Activated:Connect(function()
            if self:can_interact() then self:set(code) end
        end)
    end

    self:add_code_box()
    self:add_channel("R", Color3.fromRGB(255, 92, 92))
    self:add_channel("G", Color3.fromRGB(86, 224, 138))
    self:add_channel("B", Color3.fromRGB(96, 165, 250))
    if self.has_alpha then self:add_channel("A", "text_dim") end
    self:render()
end

function c_color_picker:add_code_box()
    self.code_box = create("TextBox", self.drawer, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -8, 0, 9),
        Size = pixels(56, 18),
        FontFace = fonts.medium,
        TextSize = 11,
        TextColor3 = "text_dim",
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    watch_extent(self.drawer, "X", function(width)
        self.code_box.Visible = width >= 236
    end)
    self.code_box.FocusLost:Connect(function()
        self:set((self.code_box.Text:gsub("[^%x]", "")))
        self:render()
    end)
end

function c_color_picker:add_channel(name, color)
    local index = #self.channels + 1
    local vertical = 10 + index * 24
    create("TextLabel", self.drawer, {
        Position = pixels(8, vertical),
        Size = pixels(14, 18),
        Text = name,
        FontFace = fonts.bold,
        TextSize = 10,
        TextColor3 = "text_dim",
        TextXAlignment = Enum.TextXAlignment.Center,
    })

    local area = create("TextButton", self.drawer, {
        Position = pixels(26, vertical),
        Size = UDim2.new(1, -36, 0, 18),
    })
    local rail = create("Frame", area, {
        BackgroundColor3 = Color3.fromRGB(20, 14, 18),
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.new(1, 0, 0, 6),
    })
    round_fully(rail)
    local fill = create("Frame", rail, { BackgroundColor3 = color, Size = UDim2.fromScale(0, 1) })
    round_fully(fill)
    self.channels[index] = fill
    area.InputBegan:Connect(function(input)
        if self:accepts_press(area, input) then self:drag_channel(index, rail, input) end
    end)
end

function c_color_picker:drag_channel(index, rail, input)
    local function update(position)
        local ratio = math.clamp((position.X - rail.AbsolutePosition.X) / math.max(rail.AbsoluteSize.X, 1), 0, 1)
        if index == 4 then return self:set_alpha(ratio) end

        local shares = { self.value.R, self.value.G, self.value.B }
        shares[index] = math.round(ratio * 255) / 255
        self:set(Color3.new(shares[1], shares[2], shares[3]))
    end

    self.container:set_scrolling(false)
    update(to_plane(input.Position))
    self.window.pointer:follow(input, update, function()
        self.container:set_scrolling(true)
    end)
end

local c_paragraph = define_class(c_element)

function c_paragraph.new(container, options)
    local self = setmetatable({}, c_paragraph)
    self:prepare(container, "Paragraph", options, 36)
    self:add_face("Frame", { BackgroundColor3 = "field", BackgroundTransparency = 0.45 })
    round(self.face, 7)

    if has_icon(options.icon) then
        self.icon_image =
            create_icon(self.face, options.icon, 14, { Position = pixels(17, 18), ImageColor3 = "accent" })
    end
    local indent = self.icon_image and 30 or 10
    self.title_label = create("TextLabel", self.face, {
        Position = pixels(indent, 8),
        Size = UDim2.new(1, -indent - 10, 0, 20),
        Text = self.title,
        FontFace = fonts.bold,
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    self.content_label = create("TextLabel", self.face, {
        Size = UDim2.new(1, -20, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = tostring(options.content or ""),
        RichText = options.rich_text == true,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextSize = 13,
        LineHeight = 1.15,
        TextColor3 = "text_dim",
    })
    watch_height(self.content_label, function()
        self:arrange()
    end)

    options.description = nil
    return self:publish(options.content)
end

function c_paragraph:arrange()
    local has_title, has_content = self.title ~= "", self.content_label.Text ~= ""
    local top = has_title and 31 or 8
    self.title_label.Visible = has_title
    self.content_label.Visible = has_content
    self.content_label.Position = pixels(10, top)
    if self.icon_image then self.icon_image.Visible = has_title end

    local content_height = has_content and measure_text(self.content_label, "Y") or -3
    self:set_face_height(top + content_height + 8)
end

function c_paragraph:set_title(title)
    c_element.set_title(self, title)
    self:arrange()
end

function c_paragraph:set_icon(icon)
    if self.icon_image then set_icon(self.icon_image, icon) end
end

function c_paragraph:set_content(content)
    self.content_label.Text = tostring(content or "")
    self:arrange()
end

function c_paragraph:set(content)
    self:set_content(content)
end

function c_paragraph:get()
    return self.content_label.Text
end

local c_label = define_class(c_element)

function c_label.new(container, options)
    local self = setmetatable({}, c_label)
    if options.title == "" then options.title = tostring(options.content or "") end
    self:prepare(container, "Label", options, 18)
    self:add_face("Frame", { BackgroundTransparency = 1 })
    self.title_label = create("TextLabel", self.face, {
        Position = pixels(4, 1),
        Size = UDim2.new(1, -8, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = self.title,
        RichText = options.rich_text == true,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextColor3 = options.color or "text_dim",
    })
    watch_height(self.title_label, function(height)
        self:set_face_height(math.max(height, 14) + 2)
    end)
    return self:publish()
end

function c_label:set(text)
    self:set_title(text)
end

function c_label:get()
    return self.title
end

local c_divider = define_class(c_element)

function c_divider.new(container, options)
    local self = setmetatable({}, c_divider)
    local caption = options.title ~= "" and options.title or tostring(options.content or "")
    options.title = ""
    self.spacing = tonumber(options.spacing) or 4
    self:prepare(container, "Divider", options, self.spacing * 2 + 1)
    self:add_face("Frame", { BackgroundTransparency = 1 })

    self.lines = { self:add_line(0), self:add_line(1) }
    self.caption_label = create("TextLabel", self.face, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = pixels(0, 12),
        FontFace = fonts.medium,
        TextSize = 10,
        TextColor3 = "text_muted",
    })
    fit_text(self.caption_label, function()
        self:part_lines()
    end)
    self:set(caption)
    return self:publish()
end

function c_divider:add_line(side)
    return create("Frame", self.face, {
        BackgroundColor3 = "border_light",
        BackgroundTransparency = 0.5,
        AnchorPoint = Vector2.new(side, 0.5),
        Position = UDim2.new(side, 4 - side * 8, 0.5, 0),
        Size = UDim2.new(0.5, -4, 0, 1),
        Visible = self.options.line ~= false,
    })
end

function c_divider:part_lines()
    local gap = self.text ~= "" and measure_text(self.caption_label, "X") / 2 + 8 or 0
    for _, line in self.lines do
        line.Size = UDim2.new(0.5, -gap - 4, 0, 1)
    end
end

function c_divider:set(text)
    self.text = tostring(text or "")
    self.caption_label.Text = self.text
    self:set_face_height(math.max(self.spacing * 2 + 1, self.text ~= "" and 14 or 1))
    self:part_lines()
end

function c_divider:get()
    return self.text
end

local c_stat = define_class(c_element)

function c_stat.new(container, options)
    local self = setmetatable({}, c_stat)
    self:prepare(container, "Stat", options, 48)
    self.value = tonumber(options.default) or 0
    self.baseline = self.value

    self:add_face("Frame", { BackgroundColor3 = "field", BackgroundTransparency = 0.45 })
    round(self.face, 7)
    self:add_label(11, 10, 10, 26)
    self.value_label = create("TextLabel", self.face, {
        Position = pixels(10, 22),
        Size = UDim2.new(1, -20, 0, 20),
        FontFace = fonts.bold,
        TextSize = 17,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    self.change_label = create("TextLabel", self.face, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -10, 0, 0),
        Size = pixels(0, 26),
        FontFace = fonts.medium,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    fit_text(self.change_label, function(width)
        self:set_margin(width > 0 and width + 16 or 10)
    end)
    self.janitor:add(function()
        self:stop_rolling()
    end)
    self:show_value(self.value)
    return self:publish()
end

function c_stat:show_value(value)
    local prefix, suffix = self.options.prefix or "", self.options.suffix or ""
    self.shown_value = value
    self.value_label.Text = prefix .. format_number(value, self.value % 1 == 0 and 0 or 2) .. suffix
end

function c_stat:show_change()
    local difference = self.value - self.baseline
    local is_absolute = self.options.change_mode == "absolute" or self.baseline == 0
    local amount = is_absolute and format_number(math.abs(difference), difference % 1 == 0 and 0 or 2)
        or string.format("%.1f%%", math.abs(difference / self.baseline) * 100)
    self.change_label.Text = difference == 0 and "" or (difference > 0 and "+" or "-") .. amount
    theme.bind(self.change_label, "TextColor3", difference < 0 and "danger" or "success")
end

function c_stat:stop_rolling()
    if self.rolling then self.rolling:Disconnect() end
    self.rolling = nil
end

function c_stat:set(value)
    local number = tonumber(value)
    if not number or number == self.value then return end
    if self.options.change_baseline ~= "initial" then self.baseline = self.value end

    self.value = number
    self:show_change()
    self.refreshed:fire()
    self:stop_rolling()
    if self.options.number_easing == false then return self:show_value(number) end
    self:roll_to(number)
end

function c_stat:roll_to(number)
    local origin, started_at = self.shown_value, os.clock()
    self.rolling = run_service.Heartbeat:Connect(function()
        local progress = math.min((os.clock() - started_at) / 0.45, 1)
        self:show_value(progress == 1 and number or origin + (number - origin) * (1 - (1 - progress) ^ 3))
        if progress == 1 then self:stop_rolling() end
    end)
end

function c_stat:reset_baseline(value)
    self.baseline = tonumber(value) or self.value
    self:show_change()
end

local c_progress = define_class(c_element)

function c_progress.new(container, options)
    local self = setmetatable({}, c_progress)
    local steps = math.floor(tonumber(options.steps) or 0)
    self:prepare(container, "Progress", options, 34)
    self.steps = steps > 1 and steps or nil
    self.minimum = tonumber(options.minimum) or 0
    self.maximum = tonumber(options.maximum) or self.steps or 1
    self.value = math.clamp(tonumber(options.default) or self.minimum, self.minimum, self.maximum)
    self.text = options.content

    self:add_face("Frame", { BackgroundTransparency = 1 })
    self:add_label(12, 2, 98, 18)
    self.value_label = create("TextLabel", self.face, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = pixels(96, 18),
        FontFace = fonts.medium,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Visible = options.show_value ~= false,
    })
    self.janitor:add(function()
        self:stop_sweep()
    end)
    self:add_segments(self.steps or 1)
    self:set_indeterminate(options.indeterminate)
    return self:publish()
end

function c_progress:add_segments(count)
    local share, gap = 1 / count, 4 / count
    self.fills = {}

    for index = 1, count do
        local rail = create("Frame", self.face, {
            BackgroundColor3 = "field",
            BackgroundTransparency = 0.2,
            Position = UDim2.new(share * (index - 1), gap * (index - 1), 0, 24),
            Size = UDim2.new(share, gap - 4, 0, 6),
            ClipsDescendants = true,
        })
        round_fully(rail)
        self.fills[index] = create("Frame", rail, { Size = UDim2.fromScale(0, 1) })
        round_fully(self.fills[index])
        fill_with_glint(self.fills[index], "accent_glint", 0, self.container:viewport())
    end
end

function c_progress:describe()
    if self.text then return tostring(self.text) end
    if self.is_waiting then return "" end

    local format = self.options.format
    if type(format) == "function" then
        local is_formatted, text = pcall(format, self.value, self.minimum, self.maximum)
        return is_formatted and tostring(text) or ""
    end

    if self.steps then return string.format("%d/%d", self.value, self.maximum) end
    return math.round(self:get_percentage() * 100) .. "%"
end

function c_progress:render()
    self.value_label.Text = self:describe()
    if self.is_waiting then return end

    local filled = self:get_percentage() * #self.fills
    for index, fill in self.fills do
        animate(fill, "smooth", {
            Size = UDim2.fromScale(math.clamp(filled - index + 1, 0, 1), 1),
        })
    end
end

function c_progress:get_percentage()
    return (self.value - self.minimum) / math.max(self.maximum - self.minimum, 0.0001)
end

function c_progress:set(value)
    local number = tonumber(value)
    if not number then return end
    self.value = math.clamp(number, self.minimum, self.maximum)
    self:set_indeterminate(false)
    self.refreshed:fire()
end

function c_progress:set_range(minimum, maximum)
    self.minimum = tonumber(minimum) or self.minimum
    self.maximum = math.max(tonumber(maximum) or self.maximum, self.minimum)
    self:set(self.value)
end

function c_progress:set_text(text)
    self.text = text
    self:render()
end

function c_progress:stop_sweep()
    if self.sweep then self.sweep:Cancel() end
    self.sweep = nil
end

function c_progress:set_indeterminate(is_waiting)
    local fill = self.fills[1]
    self.is_waiting = is_waiting == true
    self:stop_sweep()
    fill.Position = UDim2.fromScale(0, 0)

    if self.is_waiting then
        fill.Size = UDim2.fromScale(0.3, 1)
        self.sweep = tween_service:Create(
            fill,
            TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
            { Position = UDim2.fromScale(0.7, 0) }
        )
        self.sweep:Play()
    end
    self:render()
end

local c_console = define_class(c_element)

function c_console.new(container, options)
    local self = setmetatable({}, c_console)
    local top = options.title ~= "" and 26 or 8
    self:prepare(container, "Console", options, math.max(tonumber(options.height) or 120, 48))
    self.lines = {}
    self.max_lines = tonumber(options.max_lines) or 200
    self.follows = options.follow == true

    self:add_face("Frame", { BackgroundColor3 = "field", BackgroundTransparency = 0.22 })
    round(self.face, 7)
    outline(self.face, "border", 0.42)
    self:add_label(11, 10, 10, 26)
    self.scroller = create("ScrollingFrame", self.face, {
        Position = pixels(10, top),
        Size = UDim2.new(1, -14, 1, -top - 8),
        ScrollBarThickness = 2,
    })
    self.text_label = create("TextLabel", self.scroller, {
        Size = UDim2.new(1, -8, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        TextWrapped = true,
        TextColor3 = "text_dim",
        TextYAlignment = Enum.TextYAlignment.Top,
    })
    watch_height(self.text_label, function(height)
        self:scroll(height)
    end)
    self:set(options.code or options.content or "")
    return self:publish("log output")
end

function c_console:scroll(height)
    self.scroller.CanvasSize = pixels(0, height)
    if self.follows then self.scroller.CanvasPosition = Vector2.new(0, height * display.scale) end
end

function c_console:append(text)
    for _, line in tostring(text):split("\n") do
        table.insert(self.lines, line)
    end
    while #self.lines > self.max_lines do
        table.remove(self.lines, 1)
    end
    self.text_label.Text = self:get()
end

function c_console:set(text)
    table.clear(self.lines)
    self.text_label.Text = ""
    if tostring(text) ~= "" then self:append(text) end
end

function c_console:clear()
    self:set("")
end

function c_console:get()
    return table.concat(self.lines, "\n")
end

function c_console:copy()
    return copy_text(self:get())
end

function c_console:set_height(height)
    self:set_face_height(math.max(tonumber(height) or 120, 48))
end

local c_custom = define_class(c_element)

function c_custom.new(container, options)
    local self = setmetatable({}, c_custom)
    self:prepare(container, "Custom", options, tonumber(options.height) or 40)
    self.value = options.default
    self:add_face("Frame", { BackgroundTransparency = 1 })

    local is_rendered, result = xpcall(options.render, debug.traceback, self.face, self, c_custom.palette())
    if not is_rendered then report(self.title, result) end
    if is_rendered and type(result) == "function" then self.janitor:add(result) end

    self.janitor:add(theme.changed:connect(function()
        self:render()
    end))
    self:render()
    return self:publish()
end

function c_custom.palette()
    local colors = theme.target
    local palette = table.clone(colors)
    palette.font, palette.font_medium, palette.font_bold, palette.title_font =
        fonts.regular, fonts.medium, fonts.bold, fonts.bold
    palette.content_color, palette.titling_color, palette.placeholder_color =
        colors.text_dim, colors.text, colors.text_muted
    palette.accent_color, palette.field_background, palette.stat_background, palette.element_stroke =
        colors.accent, colors.field, colors.field, colors.border
    return with_legacy_names(palette)
end

function c_custom:connect(signal, callback)
    local connection = signal:Connect(function(...)
        if self:can_interact() then invoke(self.title, callback, ...) end
    end)
    self.janitor:add(connection)
    return connection
end

function c_custom:render()
    invoke(self.title, self.options.update, self.face, self.value, c_custom.palette())
end

function c_custom:read()
    return self.value
end

function c_custom:set(value, is_silent)
    if type(value) == type(self.value) and value ~= self.value then self:commit(value, is_silent) end
end

local element_classes = {
    toggle = c_toggle,
    switch = c_toggle,
    slider = c_slider,
    dropdown = c_dropdown,
    color_picker = c_color_picker,
    button = c_button,
    input = c_input,
    keybind = c_keybind,
    paragraph = c_paragraph,
    text = c_paragraph,
    label = c_label,
    divider = c_divider,
    stat = c_stat,
    progress = c_progress,
    console = c_console,
    custom = c_custom,
}

local c_container = define_class()

for name, class in element_classes do
    local function create_element(self, options, callback)
        local container, normalized = self:target(), read_options(options)
        normalized.callback = normalized.callback or callback

        local element = class.new(container, normalized)
        table.insert(container.elements, element)
        return element
    end

    c_container["create_" .. name] = create_element
    c_container["add_" .. name] = create_element
end

function c_container:target()
    return self
end

function c_container:place(frame, height, ...)
    return self.stack:add(frame, height, nil, nil, ...)
end

function c_container:viewport()
    return self.tab.page
end

function c_container:set_scrolling(is_enabled)
    self.tab.page.ScrollingEnabled = is_enabled
end

function c_container:get_elements()
    return self.elements
end

function c_container:clear()
    for index = #self.elements, 1, -1 do
        self.elements[index]:destroy()
    end
end

local c_nested = define_class(c_container)

function c_nested.new(toggle)
    local parent = toggle.container
    return setmetatable({
        tab = parent.tab,
        window = parent.window,
        path = parent.path,
        section_title = parent.section_title,
        is_saved = parent.is_saved,
        stack = parent.stack,
        slot = toggle.slot,
        parent = parent,
        elements = {},
    }, c_nested)
end

function c_nested:place(frame, height, ...)
    return self.stack:add(frame, height, nil, self.slot, ...)
end

function c_nested:expand()
    if self.parent.expand then self.parent:expand() end
end

for name in element_classes do
    c_toggle["create_" .. name] = function(self, ...)
        self.nested = self.nested or c_nested.new(self)
        return self.nested["create_" .. name](self.nested, ...)
    end
end

c_toggle.create_option_toggle = c_toggle.create_toggle

local c_bundle = define_class(c_nested)

function c_bundle.new(parent, options)
    local direction = lowercase(tostring(options.direction or "row"))
    local arrangement = (direction == "column" or direction == "vertical") and c_stack or c_shelf
    local self = setmetatable({
        tab = parent.tab,
        window = parent.window,
        path = parent.path,
        section_title = parent.section_title,
        is_saved = parent.is_saved,
        parent = parent,
        elements = {},
    }, c_bundle)
    self.host = create("Frame", parent.stack.host, { BackgroundTransparency = 1 })
    self.slot = parent:place(self.host, 0)
    self.stack = arrangement.new(self.host, 8, function(height, is_animated)
        parent.stack:set_height(self.slot, height, is_animated)
    end)
    return self
end

function c_bundle:place(frame, height, kind, ...)
    self.slot.kind = self.slot.kind or kind
    return self.stack:add(frame, height, nil, nil, kind, ...)
end

function c_bundle:destroy()
    self:clear()
    self.parent.stack:remove(self.slot)
    table.remove(self.parent.elements, table.find(self.parent.elements, self))
    discard(self.host)
end

function c_container:create_group(options)
    local container = self:target()
    local bundle = c_bundle.new(container, read_options(options))
    table.insert(container.elements, bundle)
    return bundle
end

local function create_card(parent, transparency, radius, scope)
    local card = create("Frame", parent, {
        BackgroundColor3 = "card",
        BackgroundTransparency = transparency,
        ClipsDescendants = true,
    })
    round(card, radius)
    local border = outline_with_glint(card, "border_glint", 0.52, scope)

    local function show(is_hovered)
        animate(card, "fast", { BackgroundTransparency = is_hovered and transparency - 0.08 or transparency })
        animate(border, "fast", { Transparency = is_hovered and 0.22 or 0.52 })
    end

    attach_hover(card, function()
        show(true)
    end, function()
        show(false)
    end)
    return card
end

local c_section = define_class(c_container)

function c_section.new(tab, options, side)
    local title = options.title ~= "" and options.title or "Section"
    local is_expanded = options.expanded ~= false and options.collapsed ~= true
    local self = setmetatable({
        tab = tab,
        window = tab.window,
        title = title,
        name = title,
        section_title = title,
        path = tab.path .. "/" .. title,
        is_saved = tab.is_saved and options.save ~= false,
        is_expanded = is_expanded,
        elements = {},
    }, c_section)
    self.column = tab:choose_column(side)
    self.card = create_card(self.column.frame, 0.3, 9, tab.page)
    self.slot = self.column.stack:add(self.card, 44, options.layout_order)
    self:add_header(options.icon)
    self.curtain = create("Frame", self.card, {
        BackgroundTransparency = 1,
        Position = pixels(4, 36),
        Size = UDim2.new(1, -8, 1, -44),
        ClipsDescendants = true,
        Visible = is_expanded,
    })
    self.host = create("Frame", self.curtain, {
        BackgroundTransparency = 1,
        Position = pixels(10, 6),
        Size = UDim2.new(1, -20, 0, 0),
    })
    self.stack = c_stack.new(self.host, 8, function(_, is_animated)
        self:resize(is_animated)
    end)

    self.search_entry = self.window.search:insert({
        title = title,
        kind = "Section",
        tab = tab,
        section_title = title,
        container = self,
        target = self.card,
    })

    local is_remembered = options.flag ~= nil or options.collapsible == true
    if is_remembered and options.forget_state ~= true then self:remember_state(tostring(options.flag or self.path)) end
    return self
end

function c_section:add_header(icon)
    local header = create("TextButton", self.card, {
        Position = pixels(12, 10),
        Size = UDim2.new(1, -24, 0, 22),
    })
    local indent = has_icon(icon) and 22 or 0
    if indent > 0 then
        create_icon(header, icon, 14, {
            Position = UDim2.new(0, 7, 0.5, 0),
            ImageColor3 = "accent",
        })
    end

    self.title_label = create("TextLabel", header, {
        Position = pixels(indent, 0),
        Size = UDim2.new(1, -indent - 28, 1, 0),
        Text = self.title,
        FontFace = fonts.bold,
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    self.chevron = create_chevron(header, 10, "text_muted")
    self.chevron.Rotation = self.is_expanded and 90 or 0
    header.Activated:Connect(function()
        if not self.window:is_covered(header) then self:toggle() end
    end)
end

function c_section:remember_state(flag)
    self.entry = self.window.config:register({
        flag = flag,
        legacy_flag = flag,
        read = function()
            return self.is_expanded
        end,
        write = function(is_expanded)
            self:set_expanded(is_expanded == true)
        end,
    })
end

function c_section:resize(is_animated)
    local height = self.stack.height
    self.host.Size = UDim2.new(1, -20, 0, height)
    self.column.stack:set_height(self.slot, self.is_expanded and height > 0 and height + 56 or 44, is_animated)
end

function c_section:set_expanded(is_expanded)
    if self.is_expanded == is_expanded then return end
    self.is_expanded = is_expanded
    self.curtain.Visible = true
    animate(self.chevron, "smooth", { Rotation = is_expanded and 90 or 0 })
    self:resize(true)
    after("smooth", function()
        self.curtain.Visible = self.is_expanded
    end)
    if self.entry then self.window.config:touch() end
end

function c_section:expand()
    self:set_expanded(true)
end

function c_section:collapse()
    self:set_expanded(false)
end

function c_section:toggle()
    self:set_expanded(not self.is_expanded)
end

function c_section:set_collapsed(is_collapsed)
    self:set_expanded(is_collapsed ~= true)
end

function c_section:is_collapsed()
    return not self.is_expanded
end

function c_section:set_title(title)
    self.title_label.Text = tostring(title)
    self.window.search:rename(self.search_entry, tostring(title))
end

function c_section:set_name(name)
    self:set_title(name)
end

function c_section:set_visible(is_visible)
    self.column.stack:set_visible(self.slot, is_visible ~= false)
end

function c_section:move_to(index)
    self.column.stack:move_to(self.slot, tonumber(index) or 1)
end

function c_section:get_host()
    return self.host
end

function c_section:destroy()
    self:clear()
    self.window.search:unregister(self.search_entry)
    self.window.config:unregister(self.entry)
    self.column.stack:remove(self.slot)
    discard(self.card)

    local tab = self.tab
    table.remove(tab.sections, table.find(tab.sections, self))
    if tab.default_section == self then tab.default_section = nil end
    if tab.latest_section == self then tab.latest_section = tab.sections[#tab.sections] end
end

local c_tab = define_class(c_container)

function c_tab.new(window, group, options)
    local title = options.title ~= "" and options.title or "Tab"
    local self = setmetatable({
        window = window,
        group = group,
        title = title,
        name = title,
        path = options.path or title,
        is_saved = options.save ~= false,
        is_single_column = options.single_column == true or options.scrollable == true,
        is_active = false,
        restrictions = {},
        sections = {},
    }, c_tab)
    self.tab = self
    self.page = create("ScrollingFrame", window.pages, { Size = UDim2.fromScale(1, 1), Visible = false })
    self.left = self:add_column()
    self.right = self:add_column()
    self:build_button(options)
    self.slot = group.stack:add(self.button, 36, options.layout_order or #window.tabs + 1)
    self.search_entry = window.search:insert({
        title = title,
        kind = "Tab",
        tab = self,
        section_title = group.title,
        target = self.button,
    })
    self:arrange()
    if options.locked then self:lock(options.locked) end
    return self
end

function c_tab:add_column()
    local frame = create("Frame", self.page, { BackgroundTransparency = 1 })
    local column = { frame = frame }
    column.stack = c_stack.new(frame, 12, function()
        self:arrange()
    end)
    return column
end

function c_tab:choose_column(side)
    local name = lowercase(tostring(side))
    if self.is_single_column or name == "left" then return self.left end
    if name == "right" then return self.right end
    return self.right.stack.height < self.left.stack.height and self.right or self.left
end

function c_tab:arrange()
    if not self.right then return end

    local left, right = self.left.stack.height, self.right.stack.height
    local is_split = right > 0 and not self.is_single_column and not self.window.is_compact
    local width, margin = is_split and 0.5 or 1, is_split and -18 or -24
    local below = left > 0 and left + 24 or 12

    self.left.frame.Position = pixels(12, 12)
    self.left.frame.Size = UDim2.new(width, margin, 0, left)
    self.right.frame.Position = is_split and UDim2.new(0.5, 6, 0, 12) or pixels(12, below)
    self.right.frame.Size = UDim2.new(width, margin, 0, right)
    self.page.CanvasSize =
        pixels(0, is_split and math.max(left, right) + 26 or right > 0 and below + right + 14 or left + 26)
end

function c_tab:build_button(options)
    self.button = create("TextButton", self.group.host, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.62,
        ClipsDescendants = true,
    })
    round(self.button, 8)
    self.marker = create("Frame", self.button, {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 4, 0.5, 0),
        Size = pixels(3, 0),
    })
    round_fully(self.marker)
    fill_with_glint(self.marker, "accent_gradient", 90)

    self.content = create("Frame", self.button, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
    self.icon = create_icon(self.content, options.icon or "circle", 16, { Position = UDim2.new(0, 20, 0.5, 0) })
    self.icon_scale = create("UIScale", self.icon)
    if typeof(options.icon_size) == "UDim2" then self.icon.Size = options.icon_size end
    self.label = create("TextLabel", self.content, {
        Position = pixels(38, 0),
        Size = UDim2.new(1, -44, 1, 0),
        Text = self.title,
        FontFace = fonts.bold,
        TextSize = 13,
        TextColor3 = "text_dim",
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    outline_text(self.label, 0.62)

    attach_hover(self.button, function()
        self:hover(true)
    end, function()
        self:hover(false)
    end)
    attach_press(self.button, 1, function(button, input)
        return self.window:accepts_press(button, input)
    end)
    self.button.Activated:Connect(function()
        if not self.window:is_covered(self.button) then self:select() end
    end)
end

function c_tab:set_title(title)
    self.title = tostring(title)
    self.name = self.title
    self.label.Text = self.title
    self.search_entry.title = self.title
    self.window.search:refresh(self)
    if self.is_active then self.window.tab_label.Text = self.title end
end

function c_tab:set_name(name)
    self:set_title(name)
end

function c_tab:set_icon(icon)
    set_icon(self.icon, icon)
end

function c_tab:hover(is_hovered)
    if self.is_active then return end
    animate(self.button, "fast", { BackgroundTransparency = is_hovered and 0.42 or 0.62 })
    animate(self.content, "fast", { Position = pixels(is_hovered and 3 or 0, 0) })
    animate(self.icon_scale, "fast", { Scale = is_hovered and 1.05 or 1 })
end

function c_tab:set_active(is_active)
    self.is_active = is_active
    animate(self.button, "fast", { BackgroundTransparency = is_active and 0.18 or 0.62 })
    animate(self.marker, is_active and "glide" or "fast", {
        Size = pixels(3, is_active and 18 or 0),
        BackgroundTransparency = is_active and 0 or 1,
    })
    animate(self.content, "smooth", { Position = pixels(is_active and 6 or 0, 0) })
    animate_color(self.icon, "fast", "ImageColor3", is_active and "accent" or "text_dim")
    animate_color(self.label, "fast", "TextColor3", is_active and "text" or "text_dim")

    if is_active then self.icon_scale.Scale = 0.86 end
    animate(self.icon_scale, is_active and "hover" or "fast", { Scale = is_active and 1.06 or 1 })
    self:show_page(is_active)
end

function c_tab:show_page(is_active)
    local page = self.page
    page.ZIndex = is_active and 2 or 1
    if not self.window.is_ready then
        page.Visible = is_active
        return
    end

    if is_active and not page.Visible then
        page.Position = pixels(0, 12)
        animate(page, "follow", { Position = pixels(0, 0) })
    end
    self.window.dissolver:fade(page, is_active and "follow" or "press", is_active)
end

function c_tab:is_shown()
    return self.is_active and self.window.is_open and not self.window.is_minimized
end

function c_tab:select()
    self.window:select_tab(self)
end

function c_tab:deselect()
    if self.is_active then self.window:leave_tab(self) end
end

function c_tab:restrict(restriction, is_active)
    self.restrictions[restriction] = is_active or nil
    local is_blocked = self:is_locked()
    if is_blocked and not self.lock_icon then
        self.lock_icon = create_icon(self.button, "lock", 12, {
            Position = UDim2.new(1, -16, 0.5, 0),
            ImageColor3 = "text_muted",
        })
    end
    if self.lock_icon then self.lock_icon.Visible = is_blocked end
    if is_blocked and self.is_active then self.window:leave_tab(self) end
end

function c_tab:lock(reason)
    self.lock_reason = type(reason) == "string" and reason or nil
    self:restrict("locked", true)
end

function c_tab:unlock()
    self:restrict("locked", false)
end

function c_tab:set_enabled(is_enabled)
    self:restrict("disabled", is_enabled == false)
end

function c_tab:is_locked()
    return next(self.restrictions) ~= nil
end

function c_tab:create_section(options, side)
    local normalized = read_options(options)
    local section = c_section.new(self, normalized, normalized.side or side or not normalized.is_modern and "Left")
    table.insert(self.sections, section)
    self.latest_section = section
    return section
end

function c_tab:add_section(options, side)
    return self:create_section(options, side)
end

function c_tab:get_default_section()
    if not self.default_section then self.default_section = self:create_section("Options", "Left") end
    return self.default_section
end

function c_tab:target()
    return self.latest_section or self:get_default_section()
end

function c_tab:clear()
    for index = #self.sections, 1, -1 do
        self.sections[index]:destroy()
    end
end

function c_tab:destroy()
    self:clear()
    self.group.stack:remove(self.slot)
    self.window:forget_tab(self)
    discard(self.button)
    discard(self.page)
end

function c_tab:remove()
    self:destroy()
end

function c_tab:add_card(height)
    local card = create_card(self.left.frame, 0.28, 10, self.page)
    return card, self.left.stack:add(card, height), self.left.stack
end

function c_tab:scroll_to(target)
    local page = self.page
    local started_at = os.clock()
    if self.glide then self.glide:Disconnect() end

    self.glide = run_service.Heartbeat:Connect(function(elapsed)
        local distance = target.AbsolutePosition.Y - page.AbsolutePosition.Y - page.AbsoluteSize.Y * 0.3
        page.CanvasPosition += Vector2.new(0, distance * math.min(elapsed * 14, 1))
        if math.abs(distance) < 1 or os.clock() - started_at > 0.7 or not self.is_active then
            self.glide:Disconnect()
        end
    end)
end

local c_group = define_class()

function c_group.new(window, options)
    local self = setmetatable({
        window = window,
        title = options.title,
        name = options.title,
        path = options.title,
        is_expanded = options.expanded ~= false,
    }, c_group)
    local has_caption = self.title ~= "" or has_icon(options.icon)
    self.caption_height = has_caption and 24 or 0
    self.frame = create("Frame", window.sidebar_scroller, { BackgroundTransparency = 1, ClipsDescendants = true })
    self.host = create("Frame", self.frame, {
        BackgroundTransparency = 1,
        Position = pixels(0, self.caption_height),
        Size = UDim2.new(1, 0, 0, 0),
    })
    if has_caption then self:add_caption(options.icon) end

    self.slot = window.sidebar_stack:add(self.frame, 0, options.layout_order)
    self.stack = c_stack.new(self.host, 4, function(_, is_animated)
        self:resize(is_animated)
    end)
    window.sidebar_stack:set_visible(self.slot, false)
    return self
end

function c_group:add_caption(icon)
    local indent = has_icon(icon) and 26 or 8
    self.caption = create("TextButton", self.frame, { Size = UDim2.new(1, 0, 0, 20) })
    if indent > 8 then create_icon(self.caption, icon, 12, { Position = UDim2.new(0, 14, 0.5, 0) }) end

    self.caption_label = create("TextLabel", self.caption, {
        Position = pixels(indent, 0),
        Size = UDim2.new(1, -indent - 28, 1, 0),
        Text = uppercase(self.title),
        FontFace = fonts.bold,
        TextSize = 10,
        TextColor3 = "text_dim",
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    outline_text(self.caption_label, 0.65)
    self.chevron = create_chevron(self.caption, 14, "text_dim")
    self.chevron.Rotation = self.is_expanded and 90 or 0
    self.caption.Activated:Connect(function()
        if not self.window:is_covered(self.caption) then self:set_expanded(not self.is_expanded) end
    end)
end

function c_group:set_title(title)
    if not self.caption then return end
    self.title = tostring(title)
    self.name = self.title
    self.caption_label.Text = uppercase(self.title)
    for _, tab in self.window.tabs do
        if tab.group == self then
            tab.search_entry.section_title = self.title
            self.window.search:refresh(tab)
        end
    end
end

function c_group:set_name(name)
    self:set_title(name)
end

function c_group:resize(is_animated)
    local stack, height = self.window.sidebar_stack, self.stack.height
    self.host.Size = UDim2.new(1, 0, 0, height)
    stack:set_visible(self.slot, height > 0)
    stack:set_height(self.slot, self.is_expanded and self.caption_height + height or 20, is_animated)
end

function c_group:set_expanded(is_expanded)
    if not self.caption or self.is_expanded == is_expanded then return end
    self.is_expanded = is_expanded
    animate(self.chevron, "smooth", { Rotation = is_expanded and 90 or 0 })
    self:resize(true)
end

function c_group:remove()
    if not self.caption then return end
    discard(self.caption)
    self.caption = nil
    self.caption_height = 0
    self.title, self.name = "", ""
    self.is_expanded = true
    self.host.Position = pixels(0, 0)
    self:resize(false)
end

function c_group:set_layout_order(order)
    if type(order) == "number" then self.window.sidebar_stack:set_order(self.slot, order) end
end

local c_search = define_class()

function c_search.new(window)
    return setmetatable({
        window = window,
        entries = {},
        matches = {},
        selected = 1,
        inserted = 0,
        is_open = false,
        is_closing = false,
    }, c_search)
end

function c_search:insert(entry)
    self.inserted += 1
    entry.order = self.inserted
    entry.details = trim(tostring(entry.details or ""))
    entry.keywords = tostring(entry.keywords or "")
    self:rename(entry, entry.title)
    table.insert(self.entries, entry)
    return entry
end

function c_search:register(element, keywords)
    local container = element.container
    return self:insert({
        title = element.title,
        kind = element.kind,
        tab = container.tab,
        section_title = container.section_title,
        container = container,
        target = element.row,
        details = element.options.description,
        keywords = keywords,
    })
end

function c_search:rename(entry, title)
    entry.title = title
    entry.key = nil
    entry.tab_key = nil
    entry.section_key = nil
    entry.haystack = nil
end

function c_search:refresh(tab)
    for _, entry in self.entries do
        if entry.tab == tab then self:rename(entry, entry.title) end
    end
end

function c_search:unregister(entry)
    local index = table.find(self.entries, entry)
    if index then table.remove(self.entries, index) end
end

function c_search.score(entry, query, terms)
    if not entry.haystack then
        entry.key = lowercase(entry.title)
        entry.tab_key = lowercase(entry.tab.title)
        entry.section_key = lowercase(entry.section_title)
        entry.haystack = lowercase(
            table.concat(
                { entry.title, entry.tab.title, entry.section_title, entry.kind, entry.details, entry.keywords },
                " "
            )
        )
    end
    local key, total = entry.key, entry.kind == "Tab" and 40 or 0

    for _, term in terms do
        if not entry.haystack:find(term, 1, true) then return nil end
        local position = key:find(term, 1, true)
        if position then
            total += (position == 1 or key:sub(position - 1, position - 1) == " ") and 115 or 80
        end
    end

    local position = key:find(query, 1, true)
    if key == query then
        total += 1000
    elseif position == 1 then
        total += 600
    elseif position then
        total += 400
    end
    if entry.section_key:find(query, 1, true) then
        total += 120
    end
    if entry.tab_key:find(query, 1, true) then
        total += 90
    end
    return total - math.min(#key, 60) * 0.5
end

function c_search:find(text)
    local query = lowercase(trim(text:gsub("%s+", " ")))
    local matches = {}
    if query == "" then return matches end

    local terms = query:split(" ")
    for _, entry in self.entries do
        local score = c_search.score(entry, query, terms)
        if score then table.insert(matches, { entry = entry, score = score }) end
    end

    table.sort(matches, function(left, right)
        if left.score ~= right.score then return left.score > right.score end
        return left.entry.order < right.entry.order
    end)
    return matches
end

function c_search.describe(entry)
    local is_nested = entry.kind ~= "Tab" and entry.kind ~= "Section"
    local place = is_nested and entry.tab.title .. " › " .. entry.section_title or entry.tab.title
    if entry.details == "" or utf8.len(place) and utf8.len(place) >= 34 then return place end
    return place .. "  ·  " .. entry.details
end

function c_search:build(top_bar, content)
    self.button = create("TextButton", top_bar, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.35,
        AnchorPoint = Vector2.new(1, 0.5),
        Size = pixels(26, 26),
    })
    round(self.button, 7)
    outline(self.button, "border", 0.4)
    create_icon(self.button, "search", 13, { Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = "accent" })
    attach_highlight(self.button, 0.35, 0.15)
    self.button.Activated:Connect(function()
        if not self.window.was_dragged then self:open() end
    end)

    self.field = create("Frame", top_bar, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.2,
        AnchorPoint = Vector2.new(1, 0.5),
        Visible = false,
    })
    round(self.field, 8)
    self.border = outline(self.field, "accent", 0.28)
    self.border.Thickness = 1.2
    self.lens = create(
        "UIScale",
        create_icon(self.field, "search", 13, {
            Position = UDim2.new(0, 13, 0.5, 0),
            ImageColor3 = "accent",
        })
    )
    self.box = create("TextBox", self.field, {
        Position = pixels(27, 0),
        Size = UDim2.new(1, -52, 1, 0),
        PlaceholderText = "Search...",
    })
    self.clear_button = create("TextButton", self.field, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -4, 0.5, 0),
        Size = pixels(18, 18),
    })
    create_icon(self.clear_button, "x", 11, {
        Position = UDim2.fromScale(0.5, 0.5),
        ImageColor3 = "text_muted",
    })
    self.clear_button.Activated:Connect(function()
        self:clear()
    end)

    self.box:GetPropertyChangedSignal("Text"):Connect(function()
        self:update()
    end)
    self.box.Focused:Connect(function()
        self:emphasize(true)
    end)
    self.box.FocusLost:Connect(function(is_submitted)
        self:emphasize(false)
        if is_submitted then self:jump(self.matches[self.selected]) end
    end)
    self:build_panel(content)
    self.window.janitor:add(user_input_service.InputBegan:Connect(function(input)
        self:receive(input)
    end))
end

function c_search:build_panel(content)
    self.panel = create("TextButton", content, {
        BackgroundColor3 = "card",
        BackgroundTransparency = 0.06,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -12, 0, 48),
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 45,
    })
    round(self.panel, 10)
    outline(self.panel, "border_light", 0.3)
    self.count_label = create("TextLabel", self.panel, {
        Position = pixels(11, 0),
        Size = UDim2.new(1, -108, 0, 26),
        FontFace = fonts.medium,
        TextSize = 10,
        TextColor3 = "text_dim",
    })
    self.hint_label = create("TextLabel", self.panel, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -11, 0, 0),
        Size = pixels(90, 26),
        Text = "Enter · Esc",
        TextSize = 9,
        TextColor3 = "text_muted",
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    create("Frame", self.panel, {
        BackgroundColor3 = "border",
        BackgroundTransparency = 0.45,
        Position = pixels(0, 26),
        Size = UDim2.new(1, 0, 0, 1),
    })

    self.empty_view = create("Frame", self.panel, {
        BackgroundTransparency = 1,
        Position = pixels(0, 27),
        Size = UDim2.new(1, 0, 0, 73),
    })
    create("TextLabel", self.empty_view, {
        Position = pixels(0, 18),
        Size = UDim2.new(1, 0, 0, 18),
        Text = "Nothing found",
        FontFace = fonts.medium,
        TextColor3 = "text_dim",
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    create("TextLabel", self.empty_view, {
        Position = pixels(0, 37),
        Size = UDim2.new(1, 0, 0, 15),
        Text = "Try another keyword or tab name",
        TextSize = 10,
        TextColor3 = "text_muted",
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    self.list = c_list_view.new(
        self.panel,
        { Position = pixels(0, 27), Size = UDim2.new(1, 0, 1, -27) },
        { row_height = 40, spacing = 4, padding = 6 },
        function(parent)
            return self:create_row(parent)
        end
    )
end

function c_search:place(right_margin, width, is_animated)
    local position = UDim2.new(1, -right_margin, 0.5, 0)
    present(self.button, "smooth", { Position = position }, is_animated)
    present(self.field, "smooth", {
        Position = position,
        Size = pixels(self.is_open and width or 26, 26),
    }, is_animated)
    self:show_field()
end

function c_search:show_field()
    local is_available = not self.window.is_minimized
    local is_idle = not self.is_open and not self.is_closing
    self.button.Visible = is_available and is_idle
    self.field.Visible = is_available and not is_idle
    self.box.Visible = self.is_open
    self.clear_button.Visible = self.is_open
end

function c_search:open()
    if self.is_open or not self.window.is_open or self.window.is_minimized or self.window.overlay then return end

    self.is_open = true
    self.window:arrange_top_bar()
    task.defer(function()
        if self.is_open then self.box:CaptureFocus() end
    end)
end

function c_search:close()
    if not self.is_open then return end
    self.is_open = false
    self.is_closing = true
    self.box.Text = ""
    self.box:ReleaseFocus()
    self.window:arrange_top_bar()

    after("smooth", function()
        self.is_closing = false
        self:show_field()
    end)
end

function c_search:clear()
    if self.box.Text == "" then return self:close() end
    self.box.Text = ""
    self.box:CaptureFocus()
end

function c_search:emphasize(is_focused)
    animate(self.border, "fast", { Transparency = is_focused and 0.08 or 0.28 })
    animate(self.lens, "hover", { Scale = is_focused and 1.08 or 1 })
end

function c_search:beat()
    self.lens.Scale = 1.2
    animate(self.lens, "hover", { Scale = 1.08 })
end

function c_search:covers(position)
    return self.panel.Visible and is_inside(self.panel, position)
end

function c_search:receive(input)
    if is_press(input) then
        local position = to_plane(input.Position)
        if self.is_open and not self:covers(position) and not is_inside(self.field, position) then self:close() end
        return
    end

    local key = input.KeyCode
    if key == Enum.KeyCode.F and not is_typing() then
        if
            user_input_service:IsKeyDown(Enum.KeyCode.LeftControl)
            or user_input_service:IsKeyDown(Enum.KeyCode.RightControl)
        then
            self:open()
        end
    elseif self.is_open and key == Enum.KeyCode.Escape then
        self:close()
    elseif self.is_open and (key == Enum.KeyCode.Down or key == Enum.KeyCode.Up) then
        self:step(key == Enum.KeyCode.Down and 1 or -1)
    end
end

function c_search:step(direction)
    self.selected = math.clamp(self.selected + direction, 1, math.max(#self.matches, 1))
    self.list.scroller.CanvasPosition = Vector2.new(0, math.max(self.selected - 5, 0) * self.list.pitch * display.scale)
    self.list:refresh()
end

function c_search:update()
    local text = self.box.Text
    self.matches = self:find(text)
    self.selected = 1

    local count = #self.matches
    local content_width = self.window.size.X - self.window.side_width
    local width, height =
        math.clamp(content_width - 24, 220, 320), count > 0 and math.min(self.list:measure(count) + 27, 276) or 100
    local was_visible, is_visible = self.panel.Visible, trim(text) ~= ""
    self.panel.Visible = is_visible
    if is_visible and not was_visible then self.panel.Size = pixels(width, 27) end
    if is_visible then animate(self.panel, "fast", { Size = pixels(width, height) }) end
    if text ~= "" then self:beat() end
    self.count_label.Text = count == 0 and "No results" or count == 1 and "1 result" or count .. " results"
    self.hint_label.Visible = count > 0
    self.empty_view.Visible = count == 0
    self.list:set_records(self.matches)
end

function c_search:create_row(parent)
    local frame = create("TextButton", parent, { BackgroundColor3 = "field", Size = UDim2.new(1, 0, 0, 40) })
    round(frame, 7)
    local border = outline(frame, "border", 0.72)
    local title = create("TextLabel", frame, {
        Position = pixels(10, 5),
        Size = UDim2.new(1, -76, 0, 16),
        FontFace = fonts.medium,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local place = create("TextLabel", frame, {
        Position = pixels(10, 21),
        Size = UDim2.new(1, -76, 0, 14),
        TextSize = 10,
        TextColor3 = "text_muted",
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local badge = create("Frame", frame, {
        BackgroundColor3 = "card",
        BackgroundTransparency = 0.15,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -8, 0.5, 0),
        Size = pixels(56, 18),
    })
    round(badge, 5)
    local kind = create("TextLabel", badge, {
        Size = UDim2.fromScale(1, 1),
        FontFace = fonts.medium,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    local row = { frame = frame }

    row.show = function(match, position)
        local is_selected = position == self.selected
        row.match = match
        row.position = position
        title.Text = match.entry.title
        place.Text = c_search.describe(match.entry)
        kind.Text = match.entry.kind

        frame.BackgroundTransparency = is_selected and 0.32 or 0.62
        border.Transparency = is_selected and 0.45 or 0.72
        theme.bind(frame, "BackgroundColor3", is_selected and "field_hover" or "field")
        theme.bind(border, "Color", is_selected and "accent" or "border")
        theme.bind(kind, "TextColor3", is_selected and "accent" or "text_dim")
    end

    attach_hover(frame, function()
        self.selected = row.position
        self.list:refresh()
    end, function() end)
    frame.Activated:Connect(function()
        self:jump(row.match)
    end)
    return row
end

function c_search:jump(match)
    if not match then return end

    local entry = match.entry
    self:close()
    entry.tab.group:set_expanded(true)
    entry.tab:select()
    if entry.container and entry.container.expand then entry.container:expand() end
    if entry.kind ~= "Tab" then entry.tab:scroll_to(entry.target) end
    flash(entry.target)
end

local c_settings = define_class()

function c_settings.new(on_change)
    return setmetatable({ records = {}, names = {}, on_change = on_change }, c_settings)
end

function c_settings:define(name, profile_key, given, standard, normalize, apply)
    local value = normalize(given)
    if value == nil then value = normalize(standard) end

    local record = {
        profile_key = profile_key,
        default = value,
        source = tostring(value),
        standard = tostring(normalize(standard)),
        value = value,
        normalize = normalize,
        apply = apply,
        changed = c_signal.new(),
    }
    self.records[name] = record
    table.insert(self.names, name)
    return record
end

function c_settings:get(name)
    return self.records[name].value
end

function c_settings:set(name, value)
    local record = self.records[name]
    local normalized = record.normalize(value)
    if normalized == nil or normalized == record.value then return end

    record.value = normalized
    record.apply(normalized)
    record.changed:fire(normalized)
    self.on_change()
end

function c_settings:link(name, element)
    element.is_setting = true
    if element.entries then
        self:set(name, element:get())
    else
        element:set(self:get(name), true)
    end
    self.records[name].changed:connect(function(value)
        element:set(value, true)
    end)
    element.changed:connect(function(value)
        self:set(name, value)
    end)
    return element
end

function c_settings:capture()
    local data = { Defaults = {} }
    for _, record in self.records do
        if record.profile_key then
            data[record.profile_key] = serialize(record.value)
            data.Defaults[record.profile_key] = record.source
        end
    end
    return data
end

function c_settings:restore(data)
    local former = type(data.Defaults) == "table" and data.Defaults or {}
    local restored = 0
    for _, name in self.names do
        local record = self.records[name]
        local key = record.profile_key
        if key and data[key] ~= nil then
            local is_unchanged = record.source == (former[key] or record.standard)
            self:set(name, if is_unchanged then deserialize(data[key]) else record.default)
            restored += 1
        end
    end
    return restored
end

function c_settings:reset()
    for _, name in self.names do
        self:set(name, self.records[name].default)
    end
end

function c_settings.as_boolean(value)
    return value == true
end

function c_settings.as_number(minimum, maximum, decimals)
    local factor = 10 ^ (decimals or 0)
    return function(value)
        local number = tonumber(value)
        if not number or number ~= number then return nil end
        return math.round(math.clamp(number, minimum, maximum) * factor) / factor
    end
end

function c_settings.as_key(value)
    return find_key(value) or "__NONE__"
end

local function is_weak_device()
    if display.is_touch then return true end

    local is_read, level = pcall(function()
        return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value
    end)
    return is_read and level > 0 and level <= 4
end

local function is_performance_needed(mode)
    if type(mode) == "boolean" then return mode end
    return is_weak_device()
end

local function to_percent(ratio)
    local number = tonumber(ratio)
    return number and (number > 1 and number or number * 100)
end

local function read_size(source)
    local standard = window_defaults.size
    if typeof(source) == "Vector2" then return source.X, source.Y end
    if type(source) ~= "table" then return standard.X, standard.Y end
    return tonumber(source[1] or source.X or source.Width) or standard.X,
        tonumber(source[2] or source.Y or source.Height) or standard.Y
end

theme.aliases = { default = "Violet", cobalt = "Azure", frost = "Ice", rose = "Sakura" }

function theme.find(name)
    local wanted = lowercase(tostring(name))
    for _, title in theme_order do
        if lowercase(title) == wanted then return title end
    end
    return theme.aliases[wanted]
end

function theme.adopt(source)
    if type(source) ~= "table" then return theme.find(source) end

    local options = read_options(source)
    local name = options.title ~= "" and options.title or "Custom"
    local colors = table.clone(theme_presets[theme.find(options.base) or "Violet"])
    if typeof(options.accent) == "Color3" then theme.set_accent(colors, options.accent) end
    for role, color in options do
        if typeof(color) == "Color3" then colors[role] = color end
    end

    if not theme_presets[name] then table.insert(theme_order, name) end
    theme_presets[name] = with_legacy_names(colors)
    return name
end

local function find_logo(options)
    if options.logo_image then return icon_library.find(options.logo_image) or "" end
    if options.logo_text ~= window_defaults.logo_text then return "" end

    for _, name in { "Monterey/logo.png", "Monterey/logo.jpg", "Monterey/logo.jpeg" } do
        local is_found, asset = pcall(function()
            return environment.is_file(name) and environment.custom_asset(name)
        end)
        if is_found and asset then return asset end
    end
    return "rbxassetid://134913889668944"
end

local c_logo = define_class()

function c_logo.new(window, badge, inset, text_size, radius)
    local self = setmetatable({}, c_logo)
    self.monogram = create("TextLabel", badge, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, -6, 1, -6),
        FontFace = fonts.bold,
        TextSize = text_size,
        TextScaled = true,
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    create("UITextSizeConstraint", self.monogram, { MaxTextSize = text_size, MinTextSize = 6 })
    self.image = create("ImageLabel", badge, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, -inset, 1, -inset),
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 2,
    })
    if radius then
        create("UICorner", self.image, { CornerRadius = UDim.new(0, radius) })
    else
        round_fully(self.image)
    end

    self.image:GetPropertyChangedSignal("IsLoaded"):Connect(function()
        self:choose()
    end)
    self:update(window.options)
    return self
end

function c_logo:update(options)
    self.monogram.Text = tostring(options.logo_text)
    self.image.Image = find_logo(options)
    self:choose()
end

function c_logo:choose()
    self.monogram.Visible = self.image.Image == "" or not self.image.IsLoaded
end

local function load_portrait(image, kind)
    image.Image = string.format("rbxthumb://type=%s&id=%d&w=150&h=150", kind, local_player.UserId)
end

local window_glyphs = {
    close = { { size = pixels(11, 2), rotation = 45 }, { size = pixels(11, 2), rotation = -45 } },
    minimize = { { size = pixels(9, 2), rotation = 0 } },
    maximize = { { size = pixels(9, 9), rotation = 0, is_hollow = true } },
}

local function draw_glyph(parent, glyph)
    local frame = create("Frame", parent, {
        BackgroundColor3 = "text_dim",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = glyph.size,
        Rotation = glyph.rotation,
    })
    if not glyph.is_hollow then
        round_fully(frame)
        return frame, "BackgroundColor3"
    end

    frame.BackgroundTransparency = 1
    create("UICorner", frame, { CornerRadius = UDim.new(0, 2) })
    local border = outline(frame, "text_dim", 0)
    border.Thickness = 1.4
    return border, "Color"
end

local function create_window_button(parent, kind, position, on_activated)
    local button = create("TextButton", parent, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.28,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = pixels(position + 12, 23),
        Size = pixels(24, 22),
    })
    round(button, 6)
    attach_zoom(button, 1.03, 0.94)

    local parts = {}
    for index, glyph in window_glyphs[kind] do
        local instance, property = draw_glyph(button, glyph)
        parts[index] = { instance = instance, property = property }
    end

    local hover_role, hover_transparency =
        kind == "close" and "danger" or "field_hover", kind == "close" and 0.22 or 0.08
    local function highlight(is_hovered)
        animate_color(button, "fast", "BackgroundColor3", is_hovered and hover_role or "field")
        animate(button, "fast", { BackgroundTransparency = is_hovered and hover_transparency or 0.28 })
        for _, part in parts do
            animate_color(part.instance, "fast", part.property, is_hovered and "text" or "text_dim")
        end
    end

    attach_hover(button, function()
        highlight(true)
    end, function()
        highlight(false)
    end)
    button.Activated:Connect(on_activated)
    return button
end

local c_floating = define_class()

function c_floating.new(window, layer, profile_key, size, find_home, gradient_rotation)
    local self = setmetatable({
        window = window,
        profile_key = profile_key,
        size = size,
        find_home = find_home,
        ratio = nil,
        is_topmost = false,
        is_wanted = false,
        was_dragged = false,
    }, c_floating)
    self.frame = create("TextButton", window.layers[layer], {
        Size = pixels(size.X, size.Y),
        Visible = false,
        ZIndex = 5,
    })
    if gradient_rotation then c_floating.paint(self.frame, gradient_rotation) end

    window:add_scale(self.frame)
    self.follower = window.glider:attach(function(position)
        self.frame.Position = pixels(math.round(position.X), math.round(position.Y))
    end)
    self.frame.InputBegan:Connect(function(input)
        if is_press(input) and not self:is_covered(to_plane(input.Position)) then self:grab(input) end
    end)
    table.insert(window.floatings, self)
    return self
end

function c_floating.paint(surface, rotation)
    surface.BackgroundColor3 = Color3.new(1, 1, 1)
    surface.BackgroundTransparency = 0.14
    create("UIGradient", surface, { Color = "panel_gradient", Rotation = rotation })
end

function c_floating:is_covered(position)
    local window = self.window
    if window.popups:covers(self.frame) then return true end
    return not self.is_topmost and window.holder.Visible and is_inside(window.shell, position)
end

function c_floating:free_space()
    local space = self.window.screen.AbsoluteSize - self.size * display.scale
    return Vector2.new(math.max(space.X, 1), math.max(space.Y, 1))
end

function c_floating:wanted_position()
    if self.ratio then return self.ratio * self:free_space() end
    return self.find_home(self.window.screen.AbsoluteSize, self.size * display.scale)
end

function c_floating:place()
    self.follower:move(self:wanted_position(), self.follower.is_moving)
end

function c_floating:hold(_is_held) end

function c_floating:grab(input)
    local start = to_plane(input.Position)
    local origin = self.follower.current
    self.was_dragged = false
    self:hold(true)

    self.window.pointer:follow(input, function(position)
        local path = position - start
        if path.Magnitude > 4 then self.was_dragged = true end
        if not self.was_dragged then return end

        local space = self:free_space()
        local ratio = (origin + path) / space
        self.ratio = Vector2.new(math.clamp(ratio.X, 0, 1), math.clamp(ratio.Y, 0, 1))
        self.follower:steer(self.ratio * space)
    end, function()
        self:hold(false)
        self.window:touch()
    end)
end

function c_floating:resize(width, height, motion)
    self.size = Vector2.new(width, height)
    present(self.frame, motion, { Size = pixels(width, height) }, motion ~= nil and self.window.is_ready)
    self:place()
end

function c_floating:show(is_wanted)
    self.is_wanted = is_wanted
    self:present(is_wanted and self.window.is_ready)
    self:place()
end

function c_floating:present(is_shown)
    self.window.dissolver:fade(self.frame, is_shown and "enter" or "leave", is_shown)
end

local c_watermark = define_class(c_floating)

function c_watermark.new(window)
    local self = setmetatable(
        c_floating.new(window, "back", "WatermarkPosition", Vector2.new(220, 30), function(screen, extent)
            return Vector2.new(screen.X - extent.X - 14, 10)
        end, 25),
        c_watermark
    )
    round(self.frame, 8)
    self.label = create("TextLabel", self.frame, {
        Position = pixels(12, 0),
        Size = UDim2.fromScale(0, 1),
        RichText = true,
        FontFace = fonts.medium,
        TextSize = 11,
    })
    fit_text(self.label, function(width)
        self:resize(width + 24, 30)
    end)
    return self
end

function c_watermark:update()
    local window = self.window
    local parts = { window:rich_title() }
    if window.settings:get("watermark_name") then table.insert(parts, escape_rich_text(window:player_name())) end

    table.insert(parts, window.telemetry.frame_rate.current .. " FPS")
    table.insert(parts, window.telemetry.latency.current .. " ms")
    self.label.Text = table.concat(parts, "  |  ")
end

local c_keybind_list = define_class(c_floating)

function c_keybind_list.new(window)
    local self = setmetatable(
        c_floating.new(window, "back", "KeybindListPosition", Vector2.new(228, 68), function(screen)
            return Vector2.new(14, screen.Y / 2 - 90)
        end, 28),
        c_keybind_list
    )
    local frame = self.frame
    round(frame, 10)
    cast_shadow(frame, 14, 0.48, 1)
    create_icon(frame, "keyboard", 14, { Position = pixels(18, 16), ImageColor3 = "accent" })
    create("TextLabel", frame, {
        Position = pixels(32, 0),
        Size = UDim2.new(1, -102, 0, 32),
        Text = "Keybinds",
        FontFace = fonts.bold,
    })

    local badge = create("Frame", frame, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.2,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -10, 0, 7),
        Size = pixels(58, 18),
    })
    round_fully(badge)
    outline(badge, "accent", 0.45)
    self.count_label = create("TextLabel", badge, {
        Size = UDim2.fromScale(1, 1),
        FontFace = fonts.medium,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    fill_with_glint(
        create("Frame", frame, {
            BackgroundTransparency = 0.35,
            Position = pixels(10, 32),
            Size = UDim2.new(1, -20, 0, 1),
        }),
        "accent_glint",
        0
    )

    self.empty_label = create("TextLabel", frame, {
        Position = pixels(8, 39),
        Size = UDim2.new(1, -16, 0, 22),
        Text = "No active keybinds",
        TextSize = 11,
        TextColor3 = "text_muted",
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    self.rows = {}
    self.is_dirty = true
    window.binds.changed:connect(function()
        self:update()
    end)
    window.binds.activity:connect(function()
        self:update()
    end)
    return self
end

function c_keybind_list:show(is_shown)
    c_floating.show(self, is_shown)
    if is_shown and self.is_dirty then self:update() end
end

function c_keybind_list:create_row(index)
    local frame = create("Frame", self.frame, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.78,
        Position = pixels(8, 10 + index * 28),
        Size = UDim2.new(1, -16, 0, 24),
    })
    round(frame, 6)
    local dot = create("Frame", frame, {
        BackgroundColor3 = "text_muted",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 11, 0.5, 0),
        Size = pixels(6, 6),
    })
    round_fully(dot)
    local title = create("TextLabel", frame, {
        Position = pixels(20, 0),
        Size = UDim2.new(1, -96, 1, 0),
        FontFace = fonts.medium,
        TextSize = 11,
        TextColor3 = "text_dim",
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local badge = create("Frame", frame, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.25,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -5, 0.5, 0),
        Size = pixels(62, 18),
    })
    round(badge, 5)
    local key = create("TextLabel", badge, {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.fromScale(0.5, 0),
        Size = UDim2.fromScale(0, 1),
        FontFace = fonts.bold,
        TextSize = 10,
        TextColor3 = "text_dim",
    })
    fit_text(key, function(width)
        badge.Size = pixels(math.clamp(width + 12, 36, 76), 18)
    end)
    return {
        frame = frame,
        border = outline(frame, "border", 0.85),
        dot = dot,
        title = title,
        badge = badge,
        badge_border = outline(badge, "border", 0.55),
        key = key,
    }
end

function c_keybind_list.show_bind(row, bind, is_active)
    row.frame.Visible = true
    if row.title_text ~= bind.title then
        row.title_text = bind.title
        row.title.Text = bind.title
    end
    local key_text = string.format(bind.mode == "Hold" and "[%s H]" or "[%s]", format_key(bind.key))
    if row.key_text ~= key_text then
        row.key_text = key_text
        row.key.Text = key_text
    end
    if row.is_active == is_active then return end
    row.is_active = is_active

    animate(row.frame, "fast", { BackgroundTransparency = is_active and 0.42 or 0.78 })
    animate(row.border, "fast", { Transparency = is_active and 0.45 or 0.85 })
    animate(row.badge, "fast", { BackgroundTransparency = is_active and 0.18 or 0.25 })
    animate(row.badge_border, "fast", { Transparency = is_active and 0.22 or 0.55 })
    for _, border in { row.border, row.badge_border } do
        animate_color(border, "fast", "Color", is_active and "accent" or "border")
    end
    animate_color(row.dot, "hover", "BackgroundColor3", is_active and "accent" or "text_muted")
    animate_color(row.badge, "fast", "BackgroundColor3", is_active and "accent" or "field")
    animate_color(row.title, "fast", "TextColor3", is_active and "text" or "text_dim")
    animate_color(row.key, "fast", "TextColor3", is_active and "accent_text" or "text_dim")
end

function c_keybind_list:update()
    if not self.frame.Visible then
        self.is_dirty = true
        return
    end
    self.is_dirty = false
    local active, waiting = {}, {}
    for _, bind in self.window.binds.binds do
        if bind.is_listed and bind.key then table.insert(bind.is_active() and active or waiting, bind) end
    end

    local count = #active + #waiting
    for index = 1, count do
        self.rows[index] = self.rows[index] or self:create_row(index)
        c_keybind_list.show_bind(self.rows[index], active[index] or waiting[index - #active], index <= #active)
    end
    for index = count + 1, #self.rows do
        self.rows[index].frame.Visible = false
    end

    self.count_label.Text = #active .. " active"
    self.empty_label.Visible = count == 0
    self:resize(228, math.max(count, 1) * 28 + 42, "smooth")
end

local c_launcher = define_class(c_floating)

function c_launcher.new(window)
    local self = setmetatable(
        c_floating.new(window, "front", "FloatingButtonPosition", Vector2.new(44, 44), function(screen, extent)
            return Vector2.new((screen.X - extent.X) / 2, 10)
        end),
        c_launcher
    )
    self.is_topmost = true
    self.frame.ZIndex = 50
    self.body = create("Frame", self.frame, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
    })
    self.depth = create("UIScale", self.body)
    c_floating.paint(self.body, 45)
    round_fully(self.body)

    self.light = create("ImageLabel", self.body, {
        Image = "rbxassetid://8992230677",
        ImageColor3 = "accent",
        ImageTransparency = 0.54,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1.62, 1.62),
        ZIndex = 0,
    })
    self.rings = {}
    for index, phase in { 0, 0.5 } do
        local ring = create("Frame", self.body, {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(1, 1),
            ZIndex = 0,
        })
        round_fully(ring)
        local border = outline(ring, "accent", 0.35)
        border.Thickness = 1.6
        self.rings[index] = { frame = ring, border = border, phase = phase }
    end

    self.logo = c_logo.new(window, self.body, 3, 19)
    attach_hover(self.frame, function()
        self:resize_body("hover", 1.04)
    end, function()
        self:resize_body("fast", 1)
    end)
    self.frame.Activated:Connect(function()
        if not self.was_dragged then window:toggle() end
    end)
    return self
end

function c_launcher:resize_body(motion, scale)
    animate(self.depth, motion, { Scale = scale })
end

function c_launcher:hold(is_held)
    self:resize_body(is_held and "fast" or "release", is_held and 0.93 or 1)
end

function c_launcher:present(is_shown)
    if is_shown == self.frame.Visible then return end
    self.frame.Visible = is_shown
    self.depth.Scale = 0.82
    self:resize_body("pop", 1)
end

function c_launcher:pulse(time)
    if not self.frame.Visible then return end
    local breath = math.sin(time * 2.2)
    self.light.ImageTransparency = 0.54 + breath * 0.1
    self.light.Size = UDim2.fromScale(1.58 + breath * 0.06, 1.58 + breath * 0.06)

    for _, ring in self.rings do
        local progress = (time * 0.55 + ring.phase) % 1
        local extent = 1 + (1 - (1 - progress) ^ 2) * 0.62
        ring.frame.Size = UDim2.fromScale(extent, extent)
        ring.border.Transparency = 1 - math.sin(progress * math.pi) * 0.78
    end
end

function c_launcher:update()
    local window = self.window
    local is_needed = display.is_touch or find_key(window.settings:get("toggle_key")) == nil
    self:show(is_needed or not window.is_open and window.options.show_floating_button)
end

local c_readout = define_class()

function c_readout.new(parent, unit, rate, on_resize)
    local self = setmetatable({ unit = unit, rate = rate, width = 0 }, c_readout)
    self.frame = create("Frame", parent, { BackgroundTransparency = 1 })
    self.dot = create("Frame", self.frame, {
        BackgroundColor3 = "success",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = pixels(6, 6),
    })
    round_fully(self.dot)

    self.label = create("TextLabel", self.frame, {
        Position = pixels(11, 0),
        Size = UDim2.new(1, -11, 1, 0),
        RichText = true,
        FontFace = fonts.medium,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Center,
    })
    self.widest_label = create("TextLabel", self.frame, {
        Size = UDim2.fromScale(0, 1),
        RichText = true,
        Text = self:format("000"),
        FontFace = fonts.medium,
        TextSize = 11,
        TextTransparency = 1,
    })
    fit_text(self.widest_label, function(width)
        self.width = width + 11
        self.frame.Size = UDim2.new(0, self.width, 1, 0)
        on_resize()
    end)
    self:show(0)
    return self
end

function c_readout:format(value)
    return string.format('<b>%s</b> <font color="%s">%s</font>', value, theme.to_hex("text_muted"), self.unit)
end

function c_readout:show(value)
    self.label.Text = self:format(tostring(value))
    animate_color(self.dot, "fast", "BackgroundColor3", self.rate(value))
end

local c_tag = define_class()

function c_tag.new(window, options)
    local self = setmetatable({ width = 0 }, c_tag)
    self.frame = create("Frame", window.badges, {
        BackgroundColor3 = "accent",
        BackgroundTransparency = 0.12,
        LayoutOrder = 10 + (tonumber(options.order) or 0),
    })
    round_fully(self.frame)
    self.icon_image = create_icon(self.frame, nil, 11, {
        ImageColor3 = "accent_text",
        Position = UDim2.new(0, 14, 0.5, 0),
        Visible = false,
    })
    self.label = create("TextLabel", self.frame, {
        Size = UDim2.fromScale(0, 1),
        FontFace = fonts.bold,
        TextSize = 10,
        TextColor3 = "accent_text",
    })
    fit_text(self.label, function(width)
        self.width = width
        self:arrange()
    end)
    self:set(options)
    return self
end

function c_tag:arrange()
    local indent = self.icon_image.Visible and 23 or 8
    self.label.Position = pixels(indent, 0)
    self.frame.Size = pixels(self.width > 0 and indent + self.width + 8 or indent - 1, 20)
end

function c_tag:set(source)
    local options = read_options(source)
    local text = options.content or options.title ~= "" and options.title or nil
    if text then self:set_text(text) end
    if options.icon then self:set_icon(options.icon) end
    if options.color then self:set_color(options.color) end
end

function c_tag:set_text(text)
    self.label.Text = tostring(text)
end

function c_tag:set_icon(icon)
    self.icon_image.Visible = has_icon(icon)
    set_icon(self.icon_image, icon)
    self:arrange()
end

function c_tag:set_color(color)
    local contrast = theme.contrast(color)
    for _, instance in { self.frame, self.label, self.icon_image } do
        theme.release(instance)
    end
    self.frame.BackgroundColor3 = color
    self.label.TextColor3 = contrast
    self.icon_image.ImageColor3 = contrast
end

function c_tag:remove()
    discard(self.frame)
end

local c_intro = define_class()

function c_intro.new(window)
    local extent = window.size * display.scale
    local width, height = math.clamp(extent.X, 340, 880), math.clamp(extent.Y, 250, 600)
    local ink = Color3.fromRGB(6, 5, 8)
    local self = setmetatable({
        window = window,
        ratio = math.clamp(math.min(width, height) / 520, 0.72, 1.15),
    }, c_intro)

    self.canvas = create("CanvasGroup", window.screen, {
        BackgroundTransparency = 1,
        GroupTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 90,
    })
    self.backdrop = create("Frame", self.canvas, {
        BackgroundColor3 = ink,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
    })
    self.vignette = create("Frame", self.canvas, {
        BackgroundColor3 = ink,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
    })
    create("UIGradient", self.vignette, {
        Transparency = theme.create_fade({ { 0, 0.35 }, { 0.45, 1 }, { 1, 0.5 } }),
        Rotation = 90,
    })

    self.glass = create("CanvasGroup", self.canvas, {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 16),
        Size = pixels(width + 26, height + 26),
    })
    self.scale = create("UIScale", self.glass, { Scale = 1.02 })
    self.plate = create("Frame", self.glass, {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.9,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = pixels(width, height),
        ClipsDescendants = true,
    })
    round(self.plate, 12)
    create("UIGradient", self.plate, {
        Color = ColorSequence.new(Color3.new(1, 1, 1), theme.target.accent),
        Transparency = theme.create_fade({ { 0, 0.8 }, { 0.55, 0.88 }, { 1, 0.96 } }),
        Rotation = 112,
    })
    outline(self.plate, "accent_dim", 0.68).Thickness = 1.4

    self:add_sheet(ink, 0.88, { { 0, 1 }, { 0.6, 1 }, { 1, 0.35 } }, 90)
    self:add_sheet(Color3.new(1, 1, 1), 0.94, {
        { 0, 1 },
        { 0.18, 1 },
        { 0.24, 0.86 },
        { 0.3, 1 },
        { 0.44, 1 },
        { 0.5, 0.86 },
        { 0.56, 1 },
        { 0.7, 1 },
        { 0.76, 0.86 },
        { 0.82, 1 },
        { 1, 1 },
    }, 17)
    self:add_sheet(Color3.new(1, 1, 1), 0.9, { { 0, 1 }, { 0.66, 1 }, { 1, 0.72 } }, 90)
    self:add_edges()
    self:add_title()
    self.gleam =
        self:add_sheet(Color3.new(1, 1, 1), 0.72, { { 0, 1 }, { 0.34, 1 }, { 0.5, 0.08 }, { 0.66, 1 }, { 1, 1 } }, 17)
    self.gleam.Color = ColorSequence.new(Color3.new(1, 1, 1), theme.target.accent)
    self.gleam.Offset = Vector2.new(-0.95, 0)
    return self
end

function c_intro:add_sheet(color, transparency, stops, rotation)
    local sheet = create("Frame", self.plate, {
        BackgroundColor3 = color,
        BackgroundTransparency = transparency,
        Size = UDim2.fromScale(1, 1),
    })
    round(sheet, 12)
    return create("UIGradient", sheet, { Transparency = theme.create_fade(stops), Rotation = rotation })
end

function c_intro:add_edges()
    local radius = display.corner_radius
    create("Frame", self.plate, {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.42,
        Position = pixels(radius, 0),
        Size = UDim2.new(1, -radius * 2, 0, 1),
    })
    create("Frame", self.plate, {
        BackgroundColor3 = "accent",
        BackgroundTransparency = 0.5,
        Position = pixels(0, radius),
        Size = UDim2.new(0, 2, 1, -radius * 2),
    })
    create("Frame", self.plate, {
        BackgroundColor3 = "accent_dim",
        BackgroundTransparency = 0.62,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, radius),
        Size = UDim2.new(0, 2, 1, -radius * 2),
    })

    local bevel = create("Frame", self.plate, {
        BackgroundTransparency = 1,
        Position = pixels(1, 1),
        Size = UDim2.new(1, -2, 1, -2),
    })
    round(bevel, 12)
    outline(bevel, Color3.new(1, 1, 1), 0.52)
end

function c_intro:add_title()
    local colors, ratio = theme.target, self.ratio
    local extent = math.clamp(math.floor(84 * ratio), 52, 108)
    local radius = math.max(math.floor(extent * 0.26), 10)
    local row = create("Frame", self.plate, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
    add_list(row, Enum.FillDirection.Horizontal, math.floor(22 * ratio), Enum.HorizontalAlignment.Center)

    local badge = create("Frame", row, {
        BackgroundColor3 = "field",
        Size = pixels(extent, extent),
        LayoutOrder = 1,
    })
    create("UICorner", badge, { CornerRadius = UDim.new(0, radius) })
    create("UIGradient", badge, {
        Color = colors.accent_gradient,
        Transparency = NumberSequence.new(0.55, 0.9),
        Rotation = 135,
    })
    local border = outline(badge, Color3.new(1, 1, 1), 0.35)
    border.Thickness = 1.2
    create("UIGradient", border, {
        Color = theme.create_sequence({ { 0, colors.accent }, { 0.5, Color3.new(1, 1, 1) }, { 1, colors.accent_dim } }),
    })
    c_logo.new(self.window, badge, 4, math.floor(extent * 0.44), radius)

    local space = self.plate.Size.X.Offset - extent - math.floor(22 * ratio) - 40
    local longest = math.floor(space / (0.6 * math.max(utf8.len(self.window.title) or #self.window.title, 1)))
    local text_size = math.max(math.min(math.clamp(math.floor(34 * ratio), 20, 42), longest), 12)
    local title = create("TextLabel", row, {
        Size = UDim2.fromScale(0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        RichText = true,
        Text = self.window:rich_title(),
        FontFace = fonts.bold,
        TextSize = text_size,
        LayoutOrder = 2,
    })
    outline_text(title, 0.72)
end

function c_intro:play()
    animate(self.canvas, "smooth", { GroupTransparency = 0 })
    animate(self.backdrop, "smooth", { BackgroundTransparency = 0.58 })
    animate(self.vignette, "smooth", { BackgroundTransparency = 0.72 })
    animate(self.glass, "pop", { Position = UDim2.fromScale(0.5, 0.5) })
    animate(self.scale, "drift", { Scale = 1 })
    animate(self.gleam, "gleam", { Offset = Vector2.new(0.95, 0) })

    task.wait(0.92)
    animate(self.glass, "drift", { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, -12) })
    animate(self.scale, "drift", { Scale = 1.035 })
    for _, layer in { self.backdrop, self.vignette } do
        animate(layer, "dissolve", { BackgroundTransparency = 1 })
    end

    task.wait(0.14)
    self.window:reveal(0.58, "unfold", "pop")
    task.wait(0.42)
    if self.canvas.Parent then discard(self.canvas) end
end

local c_window = define_class()

function c_window.new(library, options)
    local self = setmetatable({
        library = library,
        options = c_window.complete(options),
        janitor = c_janitor.new(),
        visibility = 0,
        statistics_width = 142,
    }, c_window)
    for _, list in { "tabs", "groups", "elements", "floatings", "scales", "planes" } do
        self[list] = {}
    end
    for _, state in
        {
            "is_open",
            "is_ready",
            "is_minimized",
            "is_maximized",
            "is_rolling",
            "is_stretching",
            "is_held",
            "is_hovered",
            "was_dragged",
            "unloaded",
        }
    do
        self[state] = false
    end
    self.is_centered = true
    self.is_alive = true

    self.title = self.options.title
    brand.name = self.title
    fonts.choose(self.options.font)
    self:choose_files()
    self.config = c_config_manager.new(self.storage)
    self.config.profile_changed:connect(function()
        self:touch()
    end)
    self.flags = self:create_flags()
    self.binds = c_bind_manager.new(self.janitor)
    self.pointer = c_pointer.new(self.janitor)

    self.frame_loop = c_frame_loop.new(self.janitor)
    self.glider = c_glider.new(self.frame_loop)
    self.dissolver = c_dissolver.new(self.frame_loop)
    self.telemetry = c_telemetry.new(self.frame_loop)
    self.search = c_search.new(self)
    self.keybind_listeners = c_signal.new()
    self.privacy_changed = c_signal.new()
    self.density_changed = c_signal.new()

    self:define_settings()
    self:mount()
    self.popups = c_popup_layer.new(self.screen)
    self.tooltip = c_tooltip.new(self.screen, self.popups)
    self.notifier = c_notifier.new(self.layers.front, self.title)
    self.toaster = c_toaster.new(self.layers.front)
    for _, layer in { self.tooltip, self.notifier, self.toaster } do
        table.insert(self.scales, layer.scale)
    end

    self:build_scenery()
    self:build_shell()
    self:build_sidebar()
    self:build_top_bar()
    self.watermark = c_watermark.new(self)
    self.keybind_list = c_keybind_list.new(self)
    self.launcher = c_launcher.new(self)
    self:start_effects()
    self:apply_all()
    return self
end

function c_window.complete(options)
    local completed = table.clone(options)
    if completed.title == "" then completed.title = nil end
    for name, value in window_defaults do
        if completed[name] == nil then completed[name] = value end
    end
    return completed
end

function c_window:choose_files()
    local options = self.options
    local configuration = type(options.configuration) == "table" and read_options(options.configuration) or {}
    local folder = c_config_manager.clean_name(configuration.folder or options.folder)
    local file = c_config_manager.clean_name(configuration.file_name)
    self.storage = c_storage.new(folder ~= "" and "Monterey/" .. folder or "Monterey")
    self.profile_file = "Profile/" .. (file ~= "" and file or "ui-profile") .. ".json"
    self.auto_save = options.remember_profile and configuration.auto_save ~= false
    self.auto_load = options.remember_profile and configuration.auto_load ~= false
end

function c_window:create_flags()
    return setmetatable({}, {
        __index = function(_, flag)
            return self:get(flag)
        end,
        __newindex = function(_, flag, value)
            self:set(flag, value)
        end,
        __iter = function()
            return next, self.config:values()
        end,
    })
end

function c_window:define_settings()
    local options, standards = self.options, window_defaults
    local width, height = read_size(options.size)
    local as_boolean, as_number = c_settings.as_boolean, c_settings.as_number
    local settings = c_settings.new(function()
        self:touch()
    end)
    self.settings = settings

    local function repaint()
        self:repaint()
    end
    local function relayout()
        self:layout(self.is_ready and self.is_open)
    end
    local function as_color(color)
        return typeof(color) == "Color3" and color or nil
    end
    local function choose_theme(name)
        settings:set("accent", theme_presets[name].accent)
        repaint()
    end

    local preset = theme_presets[settings:define(
        "theme",
        "Theme",
        options.theme,
        standards.theme,
        theme.adopt,
        choose_theme
    ).value]
    settings:define(
        "accent",
        "Accent",
        options.accent or preset.accent,
        theme_presets[standards.theme].accent,
        as_color,
        repaint
    )
    settings:define(
        "transparency",
        "Transparency",
        to_percent(options.transparency),
        to_percent(standards.transparency),
        as_number(5, 78),
        function()
            self:apply_transparency()
        end
    )
    settings:define(
        "corner_radius",
        "CornerRadius",
        options.corner_radius,
        standards.corner_radius,
        as_number(4, 22),
        theme.set_corner_radius
    )
    settings:define("scale", "UIScale", options.ui_scale, standards.ui_scale, as_number(0.7, 1.35, 2), function()
        self:apply_scale()
    end)
    local width_side = settings:define("width", "Width", width, standards.size.X, as_number(320, 4096), relayout)
    local height_side = settings:define("height", "Height", height, standards.size.Y, as_number(240, 4096), relayout)
    settings:define(
        "statistics",
        "HeaderStats",
        options.show_stats_in_header,
        standards.show_stats_in_header,
        as_boolean,
        function()
            self:arrange_top_bar()
        end
    )
    settings:define(
        "watermark",
        "Watermark",
        options.show_watermark,
        standards.show_watermark,
        as_boolean,
        function(is_shown)
            self.watermark:show(is_shown)
        end
    )
    settings:define(
        "watermark_name",
        "WatermarkName",
        options.show_watermark_name,
        standards.show_watermark_name,
        as_boolean,
        function()
            self.watermark:update()
        end
    )
    settings:define("keybind_list", nil, options.show_keybinds, standards.show_keybinds, as_boolean, function(is_shown)
        self.keybind_list:show(is_shown)
        self.keybind_listeners:fire(is_shown)
    end)
    settings:define(
        "toggle_key",
        "ToggleKey",
        options.toggle_key,
        standards.toggle_key,
        c_settings.as_key,
        function(key)
            self:apply_toggle_key(key)
        end
    )
    settings:define("hide_name", "HideName", false, false, as_boolean, function()
        self:apply_privacy()
    end)
    settings:define("hide_avatar", "HideAvatar", false, false, as_boolean, function()
        self:apply_privacy()
    end)

    local performance = settings:define(
        "is_reduced",
        "PerformanceMode",
        is_performance_needed(options.performance_mode),
        false,
        as_boolean,
        function()
            self:apply_effects()
        end
    )
    performance.source, performance.standard = tostring(options.performance_mode), standards.performance_mode

    local size, standard_size = width .. "x" .. height, standards.size.X .. "x" .. standards.size.Y
    for _, side in { width_side, height_side } do
        side.source, side.standard = size, standard_size
    end

    display.scale = settings:get("scale")
    display.corner_radius = settings:get("corner_radius")
    display.is_reduced = settings:get("is_reduced")
    theme.target = theme.compose(theme_presets[settings:get("theme")], settings:get("accent"))
    theme.paint(theme.target)

    self.toggle_bind = self.binds:add({
        title = "Menu",
        path = "Interface",
        key = find_key(settings:get("toggle_key")),
        mode = "Toggle",
        is_listed = false,
        is_managed = false,
        is_active = function()
            return self.is_open
        end,
        activate = function()
            self:toggle()
        end,
    })
end

function c_window:mount()
    local hosts = {
        function()
            return environment.hidden_interface()
        end,
        function()
            return game:GetService("CoreGui")
        end,
        function()
            return local_player:WaitForChild("PlayerGui")
        end,
    }
    self.layers = {}
    for index, name in { "back", "scenery", "main", "front" } do
        self.layers[name] = c_window.create_layer(hosts, 97 + index)
    end

    self.screen = self.layers.main
    self.screen.Destroying:Connect(function()
        self:destroy()
    end)
    self.janitor:add(self.screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        self:layout(false)
    end))
end

function c_window.create_layer(hosts, order)
    local layer = create("ScreenGui", nil, {
        Name = http_service:GenerateGUID(false),
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = order,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    if environment.protect_interface then pcall(environment.protect_interface, layer) end

    for _, find_host in hosts do
        if pcall(function()
            layer.Parent = find_host()
        end) and layer.Parent then break end
    end
    return layer
end

function c_window:add_scale(parent)
    local scale = create("UIScale", parent, { Scale = display.scale })
    table.insert(self.scales, scale)
    return scale
end

function c_window:add_plane(layer, depth)
    local frame = create("Frame", self.layers[layer], {
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = depth,
    })
    table.insert(self.planes, { frame = frame, scale = self:add_scale(frame) })
    return frame
end

function c_window:build_scenery()
    self.glow = c_glow.new(self:add_plane("back", 1))
    local scenery = self:add_plane("scenery", 1)
    round(scenery, 12)
    self.backdrop = c_backdrop.new(scenery)
end

function c_window:build_shell()
    local function draw()
        self:draw()
    end
    self.holder = self:add_plane("main", 10)
    self.corner = self.glider:attach(draw)
    self.extent = self.glider:attach(draw)
    self.magnifier = self.glider:attach(function(value)
        self:magnify(value.X)
    end, 0.0005)
    self.magnifier:rest(Vector2.new(display.scale, 0))

    self.shell = create("TextButton", self.holder, { Size = UDim2.fromScale(1, 1), Modal = true, ZIndex = 2 })
    attach_hover(self.shell, function()
        self.is_hovered = true
    end, function()
        self.is_hovered = false
    end)
    self.janitor:add(user_input_service.InputBegan:Connect(function(input)
        self:receive_press(input)
    end))

    self.sidebar = create("Frame", self.shell, {
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 2,
    })
    self.divider = create("Frame", self.shell, {
        BackgroundTransparency = 0.42,
        Size = UDim2.new(0, 1, 1, 0),
        ZIndex = 2,
    })
    fill_with_glint(self.divider, "accent_glint", 90)
    self.content = create("Frame", self.shell, { BackgroundTransparency = 1, ZIndex = 2 })
    self.header_line = create("Frame", self.content, {
        BackgroundTransparency = 0.42,
        Position = pixels(1, 46),
        Size = UDim2.new(1, -1, 0, 1),
    })
    fill_with_glint(self.header_line, "accent_glint", 0)
    self.pages = create("Frame", self.content, {
        BackgroundTransparency = 1,
        Position = pixels(0, 47),
        Size = UDim2.new(1, 0, 1, -47),
        ClipsDescendants = true,
    })
    self:build_resize_grip()
end

function c_window:build_resize_grip()
    local extent = display.is_touch and 30 or 22
    self.grip = create("TextButton", self.shell, {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -3, 1, -3),
        Size = pixels(extent, extent),
        ZIndex = 20,
    })
    local lines = {}
    for index, line in { { 12, -10, -8 }, { 7, -8, -6 } } do
        lines[index] = create("Frame", self.grip, {
            BackgroundColor3 = "text_muted",
            BackgroundTransparency = 0.35,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(1, line[2], 1, line[3]),
            Size = pixels(line[1], 2),
            Rotation = -45,
        })
        round_fully(lines[index])
    end

    local function highlight(is_hovered)
        for _, line in lines do
            animate_color(line, "fast", "BackgroundColor3", is_hovered and "accent" or "text_muted")
            animate(line, "fast", { BackgroundTransparency = is_hovered and 0.1 or 0.35 })
        end
    end

    attach_hover(self.grip, function()
        highlight(true)
    end, function()
        highlight(false)
    end)
    self.grip.InputBegan:Connect(function(input)
        if not self.is_maximized and self:accepts_press(self.grip, input) then self:stretch(input) end
    end)
end

function c_window:stretch(input)
    local start = to_plane(input.Position)
    local origin = self.size
    self.is_centered = false
    self.is_stretching = true
    self:emphasize(true)
    self.pointer:follow(input, function(position)
        local wanted = origin + (position - start) / display.scale
        local limits = (self.screen.AbsoluteSize - self.position) / display.scale
        self.settings:set("width", math.min(wanted.X, limits.X))
        self.settings:set("height", math.min(wanted.Y, limits.Y))
    end, function()
        self.is_stretching = false
        self:emphasize(false)
    end)
end

function c_window:emphasize(is_held)
    self.is_held = is_held
    animate(self.backdrop.border, "fast", { Transparency = is_held and 0.1 or 0.18 })
    self.glow:brighten(is_held)
end

function c_window:build_sidebar()
    self.close_button = create_window_button(self.sidebar, "close", 12, function()
        self:hide()
    end)
    self.minimize_button = create_window_button(self.sidebar, "minimize", 40, function()
        self:set_minimized(not self.is_minimized)
    end)
    self.maximize_button = create_window_button(self.sidebar, "maximize", 68, function()
        self:set_maximized(not self.is_maximized)
    end)

    self.sidebar_body = create("Frame", self.sidebar, {
        BackgroundTransparency = 1,
        Position = pixels(0, 46),
        Size = UDim2.new(1, 0, 1, -46),
    })
    self:build_brand()
    self.sidebar_scroller =
        create("ScrollingFrame", self.sidebar_body, { Position = pixels(7, 52), ScrollBarThickness = 0 })
    self.sidebar_stack = c_stack.new(self.sidebar_scroller, 4, function(height)
        self.sidebar_scroller.CanvasSize = pixels(0, height)
    end)
    self:build_footer()
end

function c_window:build_brand()
    local badge = create("Frame", self.sidebar_body, {
        BackgroundTransparency = 0.35,
        Position = pixels(12, 8),
        Size = pixels(30, 30),
    })
    round(badge, 8)
    fill_with_glint(badge, "logo_glint", 45, self.shell)
    outline(badge, "accent_dim", 0.4)
    self.logo = c_logo.new(self, badge, 2, 16, 8)

    self.brand_label = create("TextLabel", self.sidebar_body, {
        Position = pixels(50, 7),
        Size = UDim2.new(1, -54, 0, 17),
        RichText = true,
        FontFace = fonts.bold,
        TextSize = 14,
        TextScaled = true,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    create("UITextSizeConstraint", self.brand_label, { MaxTextSize = 14, MinTextSize = 8 })
    self.version_label = create("TextLabel", self.sidebar_body, {
        Position = pixels(50, 25),
        Size = UDim2.new(1, -54, 0, 14),
        Text = tostring(self.options.version),
        TextSize = 10,
        TextColor3 = "text_dim",
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
end

function c_window:build_footer()
    local footer = create("Frame", self.sidebar_body, {
        BackgroundColor3 = "card",
        BackgroundTransparency = 0.35,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 8, 1, -8),
        Size = UDim2.new(1, -16, 0, 44),
    })
    round(footer, 8)
    outline(footer, "border", 0.4)
    self.footer = footer
    self.portrait = create("ImageLabel", footer, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.3,
        Position = pixels(8, 8),
        Size = pixels(28, 28),
    })
    round_fully(self.portrait)
    outline(self.portrait, "border_light", 0.4)
    load_portrait(self.portrait, "AvatarHeadShot")

    local presence = create("Frame", footer, {
        BackgroundColor3 = "success",
        Position = pixels(29, 29),
        Size = pixels(8, 8),
        ZIndex = 2,
    })
    round_fully(presence)
    outline(presence, "card", 0).Thickness = 2
    self.name_label = create("TextLabel", footer, {
        Position = pixels(42, 8),
        Size = UDim2.new(1, -48, 0, 15),
        FontFace = fonts.medium,
        TextSize = 11,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    self.place_label = create("TextLabel", footer, {
        Position = pixels(42, 24),
        Size = UDim2.new(1, -48, 0, 12),
        Text = "Roblox",
        TextSize = 10,
        TextColor3 = "text_dim",
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
end

function c_window:build_top_bar()
    self.top_bar = create("Frame", self.content, {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 46),
    })
    self.headline = create("Frame", self.top_bar, {
        BackgroundTransparency = 1,
        Position = pixels(10, 0),
        ClipsDescendants = true,
    })
    self.tab_label = create("TextLabel", self.headline, {
        Position = pixels(6, 0),
        Size = UDim2.new(1, -6, 1, 0),
        FontFace = fonts.medium,
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    self.badges = create("Frame", self.headline, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
    add_list(self.badges, Enum.FillDirection.Horizontal, 10)
    watch_text(self.tab_label, "X", function(width)
        present(self.badges, "smooth", { Position = pixels(width + 16, 0) }, self.is_ready)
    end)
    self:build_discord_button()
    self.search:build(self.top_bar, self.content)
    self:build_statistics()
end

function c_window:build_statistics()
    self.statistics = create("Frame", self.top_bar, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.35,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
    })
    round(self.statistics, 7)
    outline(self.statistics, "border", 0.4)
    self.statistics_line = create("Frame", self.statistics, {
        BackgroundColor3 = "border_light",
        BackgroundTransparency = 0.45,
        AnchorPoint = Vector2.new(0, 0.5),
        Size = pixels(1, 12),
    })

    local function arrange()
        self:arrange_statistics()
    end
    self.frame_readout = c_readout.new(self.statistics, "FPS", c_telemetry.rate_frames, arrange)
    self.latency_readout = c_readout.new(self.statistics, "ms", c_telemetry.rate_latency, arrange)
    self:arrange_statistics()

    self.telemetry.sampled:connect(function(telemetry)
        self:show_statistics(telemetry)
        if os.clock() - telemetry.started_at < 60 then display.refreshed:fire() end
    end)
end

function c_window:arrange_statistics()
    local frames, latency = self.frame_readout, self.latency_readout
    if not frames or not latency then return end

    frames.frame.Position = pixels(9, 0)
    self.statistics_line.Position = UDim2.new(0, frames.width + 17, 0.5, 0)
    latency.frame.Position = pixels(frames.width + 26, 0)

    self.statistics_width = frames.width + latency.width + 35
    self.statistics.Size = pixels(self.statistics_width, 26)
    if self.size then self:arrange_top_bar() end
end

function c_window:build_discord_button()
    local button = create("TextButton", self.badges, {
        BackgroundColor3 = Color3.fromRGB(88, 101, 242),
        BackgroundTransparency = 0.72,
        LayoutOrder = 2,
    })
    round(button, 7)
    attach_zoom(button, 1.02, 0.93)
    self.discord_button = button
    self.discord_border = outline(button, Color3.fromRGB(132, 144, 255), 0.42)
    create("ImageLabel", button, {
        Image = "rbxassetid://86699749765447",
        ImageRectOffset = Vector2.new(256, 0),
        ImageRectSize = Vector2.new(128, 128),
        ImageColor3 = Color3.fromRGB(224, 230, 255),
        ScaleType = Enum.ScaleType.Fit,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 10, 0.5, 0),
        Size = pixels(16, 16),
    })
    self.discord_label = create("TextLabel", button, {
        Position = pixels(32, 0),
        Size = UDim2.fromScale(0, 1),
        Text = "Discord",
        FontFace = fonts.bold,
        TextColor3 = Color3.fromRGB(238, 241, 255),
    })
    fit_text(self.discord_label, function(width)
        present(button, "fast", { Size = pixels(width + 42, 27) }, self.is_ready)
    end)

    local function highlight(is_hovered)
        animate(button, "fast", { BackgroundTransparency = is_hovered and 0.56 or 0.72 })
        animate(self.discord_border, "fast", { Transparency = is_hovered and 0.15 or 0.42 })
    end

    attach_hover(button, function()
        highlight(true)
    end, function()
        highlight(false)
    end)
    button.Activated:Connect(function()
        if not self.was_dragged then self:share_discord() end
    end)
end

function c_window:share_discord()
    local link = self.options.discord
    local is_copied = copy_text(link)
    task.spawn(open_discord, link)

    self.discord_label.Text = is_copied and "Copied!" or "Opening..."
    self.discord_border.Color = is_copied and theme.target.success or theme.target.warning
    self:notify({ title = is_copied and "Discord Copied" or "Discord", content = link, duration = 3 })
    task.delay(1.5, function()
        self.discord_label.Text = "Discord"
        self.discord_border.Color = Color3.fromRGB(132, 144, 255)
    end)
end

function c_window:show_statistics(telemetry)
    if self.is_open and self.statistics.Visible then
        self.frame_readout:show(telemetry.frame_rate.current)
        self.latency_readout:show(telemetry.latency.current)
    end

    if self.watermark.frame.Visible then self.watermark:update() end
end

function c_window:arrange_top_bar()
    local width = self.size.X - self.side_width
    local has_statistics = self.settings:get("statistics") and width >= 340
    local reserved = has_statistics and self.statistics_width + 20 or 12
    local search_width = math.clamp(width - reserved - 100, 96, 176)
    local used =
        math.min(self.is_minimized and 0 or self.search.is_open and search_width + 8 or 34, width - reserved - 10)

    self.statistics.Visible = has_statistics
    self.discord_button.Visible = not self.is_compact
        and type(self.options.discord) == "string"
        and self.options.discord ~= ""

    local arrangement = string.format(
        "%d %d %d %s %s",
        reserved,
        search_width,
        used,
        tostring(self.search.is_open),
        tostring(self.is_minimized)
    )
    if arrangement == self.arrangement then return end
    self.arrangement = arrangement

    local is_animated = self.is_ready and self.is_open
    self.search:place(reserved, search_width, is_animated)
    present(self.headline, "smooth", { Size = UDim2.new(1, -reserved - used - 10, 1, 0) }, is_animated)
end

function c_window:start_effects()
    local frame_loop = self.frame_loop
    local function is_lively()
        return self.is_open and not self.is_minimized and not self.is_held and not display.is_reduced
    end
    c_effect.new(frame_loop, 60, function()
        return self.launcher.frame.Visible
    end, function(time)
        self.launcher:pulse(time)
    end)
    c_effect.new(frame_loop, 12, is_lively, function(time)
        self.backdrop:sway(time)
    end)
    c_effect.new(frame_loop, 12, function()
        return self.is_hovered and is_lively()
    end, function(time)
        theme.slide_glints(math.sin(time * 1.15) * 0.72)
    end)
end

function c_window:rich_title()
    local first, rest = self.title:match("^(%S+)%s+(.+)$")
    if not first then return escape_rich_text(self.title) end
    return string.format(
        '<font color="%s">%s</font> %s',
        theme.to_hex("accent"),
        escape_rich_text(first),
        escape_rich_text(rest)
    )
end

function c_window:apply_all()
    self:apply_transparency()
    self:layout(false)
    self:apply_effects()
    self:apply_privacy()
    self:show_title()
    self.keybind_list:update()
    self.watermark:show(self.settings:get("watermark"))
    self.keybind_list:show(self.settings:get("keybind_list"))
    self.launcher:update()
end

function c_window:show_title()
    self.brand_label.Text = self:rich_title()
    self.watermark:update()
end

function c_window:repaint()
    theme.transition_to(theme.compose(theme_presets[self.settings:get("theme")], self.settings:get("accent")))
    self:show_title()
    self:show_statistics(self.telemetry)
end

function c_window:apply_transparency()
    self.backdrop:set_transparency(self.settings:get("transparency") / 100)
end

function c_window:held_track()
    local track = self.scale_slider and self.scale_slider.track
    if track and not track.corner then
        track.corner, track.scale = self.position, display.scale
    end
    return track
end

function c_window:apply_scale()
    self:held_track()
    self.popups:close_all()
    self.magnifier:move(Vector2.new(self.settings:get("scale"), 0), self.is_ready, 26)
end

function c_window:zoomed_position(scale)
    local track, slider = self:held_track(), self.scale_slider
    if not track then return self.position + self:drawn_size() * (display.scale - scale) / 2 end

    self.is_centered = false
    local ratio = (scale - slider.minimum) / (slider.maximum - slider.minimum)
    local knob = Vector2.new(track.start + track.extent * ratio, track.height) - self.screen.AbsolutePosition
    return knob - (knob - track.corner) * scale / track.scale
end

function c_window:magnify(scale)
    local page, growth = self.active_tab and self.active_tab.page, scale / display.scale
    self.position = self:zoomed_position(scale)
    display.is_scaling = self.magnifier.is_moving
    display.scale = scale
    for _, instance in self.scales do
        instance.Scale = scale
    end

    if page then
        page.CanvasPosition *= growth
    end
    self:layout(false)
    if not display.is_scaling then display.settled:fire() end
end

function c_window:apply_effects()
    display.is_reduced = self.settings:get("is_reduced")
    self.glow:simplify(display.is_reduced)
    if not display.is_reduced then return end
    theme.slide_glints(0)
    self.backdrop:settle()
end

function c_window:apply_toggle_key(key)
    self.binds:update(self.toggle_bind, find_key(key), "Toggle")
    self.launcher:update()
end

function c_window:player_name()
    return self.settings:get("hide_name") and "Hidden User" or local_player.DisplayName
end

function c_window:apply_privacy()
    self.name_label.Text = self:player_name()
    self.portrait.ImageTransparency = self.settings:get("hide_avatar") and 1 or 0
    self.watermark:update()
    self.privacy_changed:fire(self.settings:get("hide_name"), self.settings:get("hide_avatar"))
end

function c_window:top_margin()
    return math.max(-self.screen.AbsolutePosition.Y, 0) + 8
end

function c_window.to_even(width, height)
    return Vector2.new(math.floor(width / 2) * 2, math.floor(height / 2) * 2)
end

function c_window:largest_size()
    local available = self.screen.AbsoluteSize - Vector2.new(24, self:top_margin() + 12)
    return c_window.to_even(math.max(available.X / display.scale, 300), math.max(available.Y / display.scale, 200))
end

function c_window:regular_size()
    local limits = self:largest_size()
    return c_window.to_even(
        math.min(self.settings:get("width"), limits.X),
        math.min(self.settings:get("height"), limits.Y)
    )
end

function c_window:drawn_size()
    return self.is_minimized and Vector2.new(self.size.X, 46) or self.size
end

function c_window:wanted_position()
    if self.is_maximized then return Vector2.new(12, self:top_margin()) end
    if not self.is_centered then return self.position end

    local position = (self.screen.AbsoluteSize - self.size * display.scale) / 2
    return Vector2.new(position.X, math.max(position.Y, self:top_margin()))
end

function c_window:clamp_position(position)
    local limits = self.screen.AbsoluteSize - self:drawn_size() * display.scale
    return Vector2.new(
        math.clamp(position.X, 0, math.max(limits.X, 0)),
        math.clamp(position.Y, 0, math.max(limits.Y, 0))
    )
end

function c_window:layout(is_animated)
    self.size = self.is_maximized and self:largest_size() or self:regular_size()
    self.position = self:clamp_position(self:wanted_position())
    self:move_planes(is_animated)
    self:arrange_shell()
    self:arrange_top_bar()
    for _, floating in self.floatings do
        floating:place()
    end
end

function c_window:move_planes(is_animated)
    local size, speed = self:drawn_size(), self.is_stretching and 26 or 16
    if is_animated then
        self.extent:steer(size, speed)
        self.corner:steer(self.position, speed)
        return
    end

    self.extent:rest(size)
    self.corner:place(self.position)
end

function c_window:draw()
    local size, corner = self.extent.current, self.corner.current
    local width, height = math.round(size.X / 2) * 2, math.round(size.Y / 2) * 2
    local share = self.holder.AnchorPoint * display.scale
    local drawn_size = pixels(width, height)
    local position = pixels(math.round(corner.X) + width * share.X, math.round(corner.Y) + height * share.Y)
    local size_changed = drawn_size ~= self.last_drawn_size
    local pos_changed = position ~= self.last_drawn_position

    if size_changed or pos_changed then
        self.last_drawn_size = drawn_size
        self.last_drawn_position = position
        for _, plane in self.planes do
            if size_changed then plane.frame.Size = drawn_size end
            if pos_changed then plane.frame.Position = position end
        end
    end

    if size_changed then
        self.is_rolling = self.is_rolling and (self.is_minimized or height < self.size.Y)
        self.sidebar_body.Size = UDim2.new(1, 0, 0, (self.is_rolling and self.size.Y or height) - 46)
        self.pages.Size = UDim2.new(1, 0, 0, math.max(height - 47, 0))
        self:adapt(width < 580)
    end
end

function c_window:adapt(is_compact)
    if self.is_compact == is_compact then return end
    self.is_compact = is_compact
    self:place_sidebar(is_compact and 136 or 200, self.is_ready and self.is_open)
    self:arrange_top_bar()
    for _, tab in self.tabs do
        tab:arrange()
    end
    self.density_changed:fire()
end

function c_window:arrange_shell()
    local is_full = not self.is_minimized
    local is_animated = self.is_ready and self.is_open
    for _, part in { self.sidebar_body, self.header_line, self.pages } do
        if is_animated then
            self.dissolver:fade(part, is_full and "enter" or "leave", is_full)
        else
            part.Visible = is_full
        end
    end

    self.footer.Visible = self.size.Y >= 300
    self.sidebar_scroller.Size = UDim2.new(1, -14, 1, self.footer.Visible and -112 or -60)
    self.grip.Visible = is_full and not self.is_maximized
end

function c_window:place_sidebar(width, is_animated)
    if width == self.side_width then return end
    self.side_width = width

    local column = { Size = UDim2.new(0, width, 1, 0) }
    present(self.sidebar, "smooth", column, is_animated)
    present(self.backdrop.sidebar, "smooth", column, is_animated)
    present(self.divider, "smooth", { Position = pixels(width, 0) }, is_animated)
    present(self.content, "smooth", {
        Position = pixels(width, 0),
        Size = UDim2.new(1, -width, 1, 0),
    }, is_animated)
end

function c_window:move_to(position)
    self.position = self:clamp_position(position)
    self.corner:place(self.position)
end

function c_window:receive_press(input)
    if not is_press(input) then return end
    self.was_dragged = false
    if not self.is_open or self.is_maximized or not self:accepts_press(self.shell, input) then return end

    local position = to_plane(input.Position)
    if not is_inside(self.shell, position) then return end

    local control = find_control(self.shell, position)
    if not control or control == self.search.button or control == self.discord_button then
        self:grab(input, position)
    end
end

function c_window:grab(input, start)
    local is_scrollable = input.UserInputType == Enum.UserInputType.Touch
        and (is_inside(self.pages, start) or is_inside(self.sidebar_scroller, start))
    local origin = nil

    self.pointer:follow(input, function(position)
        local path = position - start
        if not origin then
            if path.Magnitude < 4 then return end
            if is_scrollable and math.abs(path.Y) > math.abs(path.X) then return self.pointer:finish() end

            origin = self.corner.current
            self.was_dragged = true
            self.is_centered = false
            self:emphasize(true)
        end

        self.position = self:clamp_position(origin + path)
        self.corner:steer(self.position)
    end, function()
        if not origin then return end
        self:emphasize(false)
        self:touch()
    end)
end

function c_window:set_minimized(is_minimized)
    if self.is_minimized == is_minimized then return end
    self:close_overlays()
    self.is_rolling = true
    self.is_minimized = is_minimized
    self:layout(true)
end

function c_window:set_maximized(is_maximized)
    if self.is_maximized == is_maximized then return end
    self:close_overlays()
    if is_maximized then
        self.restored_position = self.position
    else
        self.position = self.restored_position
    end

    self.is_maximized = is_maximized
    self.is_minimized = false
    self.is_rolling = false
    self:layout(true)
end

function c_window:is_covered(instance)
    if self.popups:covers(instance) then return true end
    return self.overlay ~= nil and not instance:IsDescendantOf(self.overlay)
end

function c_window:accepts_press(instance, input)
    if not is_press(input) or self:is_covered(instance) then return false end

    local position = to_plane(input.Position)
    if self.search:covers(position) then return false end
    for _, floating in self.floatings do
        if floating.is_topmost and floating.frame.Visible and is_inside(floating.frame, position) then return false end
    end
    return true
end

function c_window:open_overlay(on_dismiss)
    self:close_overlay()
    self.overlay = create("TextButton", self.shell, {
        BackgroundColor3 = Color3.new(0, 0, 0),
        Size = UDim2.fromScale(1, 1),
        ZIndex = 40,
    })
    round(self.overlay, 12)
    self.overlay.Activated:Connect(on_dismiss)
    animate(self.overlay, "fast", { BackgroundTransparency = 0.45 })
    return self.overlay
end

function c_window:close_overlay()
    local overlay = self.overlay
    if not overlay then return end

    self.overlay = nil
    overlay.Active = false
    self.dissolver:fade(overlay, "leave", false)
    after("leave", function()
        discard(overlay)
    end)
end

function c_window:close_overlays()
    self.pointer:finish()
    self.tooltip:clear()
    self.popups:close_all()
    self.search:close()
    self:close_overlay()
end

function c_window:dialog(options)
    self:set_open(true)
    self:set_minimized(false)
    self:close_overlays()
    return c_dialog.new(self, read_options(options))
end

function c_window:popup(options)
    return self:dialog(options)
end

function c_window:notify(options)
    return self.notifier:push(options)
end

function c_window:toast(options)
    self.toaster:push(options, self:top_margin())
end

function c_window:create_tag(options)
    return c_tag.new(self, read_options(options))
end

function c_window:set_open(is_open)
    if self.is_open == is_open or not self.is_ready or not self.is_alive then return end
    self:close_overlays()
    self.is_open = is_open
    self.launcher:update()
    self:zoom(is_open, 0.94, is_open and "glide" or "vanish")
end

function c_window:hide()
    self:set_open(false)
    if self.is_hint_shown or self.launcher.frame.Visible then return end

    self.is_hint_shown = true
    self:notify({
        title = "The menu is hidden",
        content = "Press " .. describe_key(self.toggle_bind.key) .. " to open it again.",
        icon = "keyboard",
    })
end

function c_window:show()
    self:set_open(true)
end

function c_window:toggle()
    self:set_open(not self.is_open)
end

function c_window:toggle_hide()
    if self.is_open then
        self:hide()
    else
        self:show()
    end
end

function c_window:toggle_minimise()
    self:set_minimized(not self.is_minimized)
end

function c_window:zoom(is_open, ratio, motion, fade_motion)
    local is_continued = display.zoomed_frame ~= nil
    self.visibility += 1
    self.shell.Modal = is_open
    if is_open and not is_continued then
        self.holder.Visible = true
        display.settled:fire()
        self.holder.Visible = false
    end
    display.zoomed_frame = self.holder

    for _, plane in self.planes do
        plane.frame.AnchorPoint = Vector2.new(0.5, 0.5)
        if is_open and not is_continued then plane.scale.Scale = display.scale * ratio end
        plane.zooming = animate(plane.scale, motion, { Scale = display.scale * (is_open and 1 or ratio) })
        self.dissolver:fade(plane.frame, fade_motion or motion, is_open)
    end
    self:draw()

    local visibility = self.visibility
    after(motion, function()
        if self.visibility == visibility and self.is_alive then self:end_zoom() end
    end)
end

function c_window:end_zoom()
    for _, plane in self.planes do
        plane.zooming:Cancel()
        plane.scale.Scale = display.scale
        plane.frame.AnchorPoint = Vector2.zero
        self.dissolver:finish(plane.frame)
    end

    display.zoomed_frame = nil
    self:draw()
    display.settled:fire()
end

function c_window:default_group()
    self.loose_group = self.loose_group or self:create_section({ title = "", layout_order = 5000 })
    return self.loose_group
end

function c_window.unlocked_title(title, reserved)
    local is_reserved = table.find(reserved, lowercase(trim(title))) ~= nil
    return is_reserved and title .. " (Custom)" or title
end

function c_window:create_section(options)
    local normalized = read_options(options)
    local order = tonumber(normalized.layout_order) or 10 + #self.groups * 10
    normalized.layout_order = self.is_locked and math.clamp(order, 20, 8900) or order
    if self.is_locked then normalized.title = c_window.unlocked_title(normalized.title, { "main", "interface" }) end

    local group = c_group.new(self, normalized)
    table.insert(self.groups, group)
    if normalized.is_modern then self.current_group = group end
    return group
end

function c_window:create_tab(options, icon, is_single_column)
    local normalized = read_options(options)
    normalized.icon = normalized.icon or icon
    if is_single_column then normalized.single_column = true end
    if self.is_locked then normalized.path = c_window.unlocked_title(normalized.title, { "home", "settings" }) end

    local tab = c_tab.new(self, self:find_group(normalized.section), normalized)
    table.insert(self.tabs, tab)

    local is_default = normalized.default == true and not self.has_restored_tab
    if not self.active_tab or is_default or self.wanted_tab == tab.path then self:select_tab(tab) end
    return tab
end

function c_window:find_group(source)
    if getmetatable(source) == c_group then return source end
    if type(source) ~= "string" then return self.current_group or self:default_group() end
    return self:get_section(source) or self:create_section(source)
end

function c_window:forget_tab(tab)
    table.remove(self.tabs, table.find(self.tabs, tab))
    self.search:unregister(tab.search_entry)
    self.dissolver:finish(tab.page)
    if self.active_tab == tab then self:leave_tab(tab) end
end

function c_window:leave_tab(tab)
    for _, candidate in self.tabs do
        if candidate ~= tab and not candidate:is_locked() then return self:select_tab(candidate) end
    end
end

function c_window:select_tab(target)
    local tab = type(target) == "string" and self:get_tab(target) or target
    if type(tab) ~= "table" or tab == self.active_tab then return end
    if tab:is_locked() then
        return self:notify({
            title = tab.title,
            content = tab.lock_reason or "This tab is locked.",
            icon = "lock",
            type = "warning",
            duration = 2.5,
        })
    end

    self.popups:close_all()
    self.tooltip:clear()
    if self.active_tab then self.active_tab:set_active(false) end
    if self.is_ready then self.wanted_tab = nil end

    self.active_tab = tab
    self:show_tab_title(tab.title)
    tab:set_active(true)
    self:touch()
end

function c_window:show_tab_title(title)
    self.tab_label.Text = title
    if not self.is_ready then return end

    self.tab_label.TextTransparency = 1
    self.tab_label.Position = pixels(0, 0)
    animate(self.tab_label, "glide", { TextTransparency = 0, Position = pixels(6, 0) })
end

function c_window:navigate(target)
    self:select_tab(target)
end

function c_window:get_tab(name)
    local wanted = lowercase(tostring(name))
    for _, key in { "path", "title" } do
        for _, tab in self.tabs do
            if lowercase(tab[key]) == wanted then return tab end
        end
    end
    return nil
end

function c_window:get_tabs()
    return self.tabs
end

function c_window:get_section(name)
    local wanted = lowercase(tostring(name))
    for _, key in { "title", "path" } do
        for index = #self.groups, 1, -1 do
            if lowercase(self.groups[index][key]) == wanted then return self.groups[index] end
        end
    end
    return nil
end

function c_window:get_sections()
    local sections = {}
    for _, group in self.groups do
        sections[group.title] = group
    end
    return sections
end

function c_window:get(flag)
    local entry = self.config:find(flag)
    if entry then return c_config_manager.read_value(entry) end
    return nil
end

function c_window:set(flag, value)
    local entry = self.config:find(flag)
    if not entry then return false end
    entry.write(value)
    return true
end

function c_window:set_theme(source)
    local name = theme.adopt(source)
    if not name then return false end

    self.settings:set("theme", name)
    self.settings:set("accent", theme_presets[name].accent)
    self:repaint()
    return true
end

function c_window:change_theme(source)
    return self:set_theme(source)
end

function c_window:set_title(title)
    self.title = title ~= "" and tostring(title) or window_defaults.title
    self.notifier.title = self.title
    brand.name = self.title
    self:show_title()
end

function c_window:set_version(version)
    self.version_label.Text = tostring(version)
end

function c_window:set_logo_text(text)
    self:change_logo(text ~= "" and tostring(text) or window_defaults.logo_text, nil)
end

function c_window:set_logo_image(image)
    self:change_logo(self.options.logo_text, image)
end

function c_window:change_logo(text, image)
    local options = self.options
    options.logo_text, options.logo_image = text, image
    for _, logo in { self.logo, self.launcher.logo } do
        logo:update(options)
    end
end

function c_window:set_font(source)
    local previous = fonts.regular.Family
    fonts.choose(source)
    for _, layer in self.layers do
        for _, node in layer:GetDescendants() do
            local is_text = node:IsA("TextLabel") or node:IsA("TextButton") or node:IsA("TextBox")
            if is_text and node.FontFace.Family == previous then
                node.FontFace = Font.new(fonts.regular.Family, node.FontFace.Weight)
            end
        end
    end
end

function c_window:set_discord(link)
    self.options.discord = link
    self:arrange_top_bar()
end

c_window.option_setters = {
    { "title", "set_title" },
    { "version", "set_version" },
    { "logo_text", "set_logo_text" },
    { "logo_image", "set_logo_image" },
    { "discord", "set_discord" },
    { "font", "set_font" },
    { "theme", "set_theme" },
    { "accent", "set_accent_color" },
    { "transparency", "set_glass_transparency" },
    { "corner_radius", "set_corner_radius" },
    { "ui_scale", "set_ui_scale" },
    { "size", "set_size" },
    { "toggle_key", "set_toggle_key" },
    { "performance_mode", "set_performance_mode" },
    { "show_stats_in_header", "set_stats_visible" },
    { "show_watermark", "set_watermark_visible" },
    { "show_watermark_name", "set_watermark_name_visible" },
    { "show_keybinds", "set_keybind_list_visible" },
    { "remember_profile", "set_profile_auto_save" },
}

function c_window:configure(changes)
    local options = read_options(changes)
    if options.title == "" then options.title = nil end
    for _, link in c_window.option_setters do
        local value = options[link[1]]
        if value ~= nil then self[link[2]](self, value) end
    end
end

function c_window:set_accent_color(color)
    self.settings:set("accent", color)
end
function c_window:set_glass_transparency(ratio)
    self.settings:set("transparency", to_percent(ratio))
end
function c_window:set_corner_radius(radius)
    self.settings:set("corner_radius", radius)
end
function c_window:set_performance_mode(mode)
    self.settings:set("is_reduced", is_performance_needed(mode))
end
function c_window:set_ui_scale(scale)
    self.settings:set("scale", scale)
end
function c_window:set_toggle_key(key)
    self.settings:set("toggle_key", key)
end
function c_window:set_stats_visible(is_visible)
    self.settings:set("statistics", is_visible)
end
function c_window:set_watermark_visible(is_visible)
    self.settings:set("watermark", is_visible)
end
function c_window:set_watermark_name_visible(is_visible)
    self.settings:set("watermark_name", is_visible)
end
function c_window:set_keybind_list_visible(is_visible)
    self.settings:set("keybind_list", is_visible)
end
function c_window:on_keybind_overlay_changed(listener)
    return self.keybind_listeners:connect(listener)
end

function c_window:set_size(width, height)
    if type(width) ~= "number" then
        width, height = read_size(width)
    end
    self:set_maximized(false)
    self:set_minimized(false)
    self.settings:set("width", width)
    self.settings:set("height", height)
end

function c_window:set_privacy(is_name_hidden, is_avatar_hidden)
    self.settings:set("hide_name", is_name_hidden)
    self.settings:set("hide_avatar", is_avatar_hidden)
end

function c_window:save_config(name)
    return self.config:save(name)
end
function c_window:load_config(name)
    return self.config:load(name)
end
function c_window:delete_config(name)
    return self.config:remove(name)
end
function c_window:export_config(name)
    return self.config:export(name)
end
function c_window:import_config(code, name)
    return self.config:import(code, name)
end
function c_window:list_configs()
    return self.config:names()
end
function c_window:get_profile_path()
    return self.storage:path(self.profile_file)
end
function c_window:get_path()
    return self.storage:path("Profile"), self:get_profile_path()
end

function c_window:get_config_names()
    local names = self.config:names()
    return #names > 0 and names or { "default" }
end

function c_window:save(name)
    if name == nil then return self:save_profile(true) end
    local _, is_written = self.config:save(name)
    return is_written
end

function c_window:load(name)
    if name ~= nil then return (self.config:load(name)) end
    return self:load_profile() > 0
end

function c_window:reset_defaults()
    if not self.is_ready or not self.is_alive then return false, "busy" end

    for _, entry in self.config.entries do
        if entry.owner then entry.owner:reset() end
    end
    return true
end

function c_window:touch()
    if not self.auto_save or not self.is_ready or self.save_task then return end
    self.save_task = task.delay(1.5, function()
        self.save_task = nil
        self:save_profile()
    end)
end

function c_window:capture_position()
    if self.is_centered then return { 0.5, 0, 0.5, 0 } end

    local position = self.is_maximized and self.restored_position or self.position
    local center = position + self:regular_size() * display.scale / 2 - self.screen.AbsoluteSize / 2
    return { 0.5, math.round(center.X), 0.5, math.round(center.Y) }
end

function c_window:capture_profile()
    local profile = self.settings:capture()
    profile.Version = 4
    profile.AutoSave = self.auto_save
    profile.ActiveTab = self.wanted_tab or self.active_tab and self.active_tab.path
    profile.Position = self:capture_position()
    profile.Values = self.config:capture_changes()
    for _, floating in self.floatings do
        profile[floating.profile_key] = floating.ratio and { floating.ratio.X, floating.ratio.Y }
    end
    return profile
end

function c_window:save_profile(is_forced)
    if not self.auto_save and not is_forced then return false end
    return self.storage:write(self.profile_file, encode_json(self:capture_profile()))
end

function c_window.forget_replaced_defaults(profile)
    local version = tonumber(profile.Version) or 0
    if version < 4 and profile.ActiveTab == "Executors" then profile.ActiveTab = nil end
    if version ~= 2 then return end

    local position = profile.WatermarkPosition
    if profile.Transparency == 8 then profile.Transparency = nil end
    if profile.CornerRadius == 12 then profile.CornerRadius = nil end
    if type(position) == "table" and position[1] == 0.012 then profile.WatermarkPosition = nil end
    profile.PerformanceMode = nil
end

function c_window:load_profile()
    local profile = decode_json(self.storage:read(self.profile_file))
    if not profile then return 0 end

    c_window.forget_replaced_defaults(profile)
    self.auto_save = self.auto_save and profile.AutoSave ~= false
    local restored = self.settings:restore(profile)
    self:restore_positions(profile)
    self.wanted_tab = profile.ActiveTab
    self.has_restored_tab = self.wanted_tab ~= nil
    if self.has_restored_tab then self:select_tab(self.wanted_tab) end
    return restored + self.config:restore(profile.Values)
end

function c_window:restore_positions(profile)
    local saved = profile.Position
    if type(saved) == "table" and tonumber(saved[2]) and tonumber(saved[4]) and (saved[2] ~= 0 or saved[4] ~= 0) then
        self.is_centered = false
        local center = self.screen.AbsoluteSize * Vector2.new(tonumber(saved[1]) or 0.5, tonumber(saved[3]) or 0.5)
            + Vector2.new(saved[2], saved[4])
        self:move_to(center - self.size * display.scale / 2)
    end

    for _, floating in self.floatings do
        local ratio = profile[floating.profile_key]
        if type(ratio) == "table" and tonumber(ratio[1]) and tonumber(ratio[2]) then
            floating.ratio = Vector2.new(math.clamp(ratio[1], 0, 1), math.clamp(ratio[2], 0, 1))
        end
        floating:place()
    end
end

function c_window:reset_profile()
    self.storage:remove(self.profile_file)
    self.settings:reset()
    self:set_maximized(false)
    self.is_centered = true
    self:layout(false)
    for _, floating in self.floatings do
        floating.ratio = nil
        floating:place()
    end
    return true
end

function c_window:set_profile_auto_save(is_enabled)
    self.auto_save = is_enabled == true
    self:save_profile(true)
end

function c_window:present()
    if self.options.skip_intro then return self:reveal(0.9, "glide", "smooth") end
    c_intro.new(self):play()
end

function c_window:reveal(ratio, motion, fade_motion)
    if not self.is_alive then return end
    self.is_ready = true
    self.is_open = true
    for _, floating in self.floatings do
        floating:show(floating.is_wanted)
    end
    self.launcher:update()
    self:zoom(true, ratio, motion, fade_motion)
    self.notifier:start()
end

function c_window:unload()
    self:destroy()
end

function c_window:destroy()
    if not self.is_alive then return end
    self.is_alive = false
    self.unloaded = true
    self:close_overlays()
    if self.save_task then
        task.cancel(self.save_task)
        self:save_profile()
    end

    for element in table.clone(self.elements) do
        if element.switch_off then element:switch_off() end
    end
    if self.on_destroyed then self.on_destroyed() end
    for element in self.elements do
        element.janitor:clean()
    end
    display.zoomed_frame = nil
    display.is_scaling = false
    self.janitor:clean()
    self.is_open = false
    theme.clear()
    for _, layer in self.layers do
        layer:Destroy()
    end
end

local game_record = { name = "Roblox", creator = "Unknown", icon = "", changed = c_signal.new() }

function game_record.load()
    game_record.icon = string.format("rbxthumb://type=GameIcon&id=%d&w=150&h=150", game.GameId)
    if game_record.is_loaded then return end

    task.spawn(function()
        local is_loaded, record = pcall(function()
            return marketplace_service:GetProductInfo(game.PlaceId)
        end)
        if not is_loaded or type(record) ~= "table" then return end

        game_record.is_loaded = true
        game_record.name = record.Name or game_record.name
        game_record.creator = record.Creator and record.Creator.Name or game_record.creator
        game_record.changed:fire()
    end)
end

local function find_hardware_identifier()
    local is_read, identifier = pcall(function()
        return game:GetService("RbxAnalyticsService"):GetClientId()
    end)
    return is_read and type(identifier) == "string" and identifier ~= "" and identifier or nil
end

local function create_pill(parent, on_activated)
    local pill = create("TextButton", parent, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.12,
        TextSize = 11,
        TextColor3 = "text_dim",
    })
    round(pill, 7)
    watch_text(pill, "X", function(width)
        pill.Size = pixels(width + 22, 26)
    end)
    attach_highlight(pill, 0.12, 0.05, function(is_hovered)
        animate_color(pill, "fast", "TextColor3", is_hovered and "text" or "text_dim")
    end)
    pill.Activated:Connect(on_activated)
    return pill
end

local function create_tile(window, parent, title, icon, on_activated)
    local tile = create("TextButton", parent, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0.26,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        ClipsDescendants = true,
    })
    round(tile, 8)

    local image = create_icon(tile, icon, 16, { Position = UDim2.new(0.5, 0, 0, 18) })
    local label = create("TextLabel", tile, {
        Position = pixels(4, 32),
        Size = UDim2.new(1, -8, 0, 16),
        Text = title,
        FontFace = fonts.medium,
        TextSize = 11,
        TextColor3 = "text_dim",
        TextXAlignment = Enum.TextXAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    attach_highlight(tile, 0.26, 0.14, function(is_hovered)
        animate_color(label, "fast", "TextColor3", is_hovered and "text" or "text_dim")
        animate_color(image, "fast", "ImageColor3", is_hovered and "accent" or "text_dim")
        animate(image, "fast", { Size = is_hovered and pixels(17, 17) or pixels(16, 16) })
    end)
    attach_press(tile, 0.97, function(button, input)
        return window:accepts_press(button, input)
    end)
    tile.Activated:Connect(on_activated)
end

local c_graph = define_class()

function c_graph.new(window, card, title, unit, rate, position)
    local self = setmetatable({
        unit = unit,
        rate = rate,
        figures = {},
        slices = {},
        heights = table.create(32, 3),
        origins = {},
        goals = {},
        progress = 1,
    }, c_graph)
    local frame = create("Frame", card, {
        BackgroundTransparency = 1,
        Position = position,
        Size = UDim2.new(0.5, -8, 0, 74),
    })
    self.dot = create("Frame", frame, {
        BackgroundColor3 = "success",
        Position = pixels(0, 4),
        Size = pixels(6, 6),
    })
    round_fully(self.dot)

    create("TextLabel", frame, {
        Position = pixels(11, 0),
        Size = pixels(64, 14),
        Text = title,
        FontFace = fonts.medium,
        TextSize = 11,
        TextColor3 = "text_dim",
    })
    self.value_label = create("TextLabel", frame, {
        Position = pixels(0, 18),
        Size = UDim2.new(1, -56, 0, 26),
        Text = "0 " .. unit,
        FontFace = fonts.bold,
        TextSize = 19,
    })
    for index, name in { "min", "avg", "max" } do
        self.figures[name] = create("TextLabel", frame, {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, index * 10 - 10),
            Size = pixels(52, 10),
            Text = name .. " 0",
            TextSize = 10,
            TextColor3 = "text_muted",
            TextXAlignment = Enum.TextXAlignment.Right,
        })
    end

    watch_extent(frame, "X", function(width)
        for _, label in self.figures do
            label.Visible = width >= 124
        end
    end)

    self:add_plot(frame)
    c_effect.new(window.frame_loop, 30, function()
        return self.progress < 1
    end, function(_, elapsed)
        self:glide(elapsed)
    end)
    return self
end

function c_graph:add_plot(frame)
    local plot = create("Frame", frame, {
        BackgroundTransparency = 1,
        Position = pixels(0, 44),
        Size = UDim2.new(1, 0, 0, 28),
        ClipsDescendants = true,
    })
    for line = 1, 3 do
        create("Frame", plot, {
            BackgroundColor3 = "text_muted",
            BackgroundTransparency = 0.88,
            Position = UDim2.fromScale(0, line * 0.25),
            Size = UDim2.new(1, 0, 0, 1),
        })
    end

    local fade = theme.create_fade({ { 0, 0 }, { 0.45, 0.26 }, { 1, 0.74 } })
    for index = 1, 32 do
        local slice = create("Frame", plot, {
            BackgroundColor3 = "success",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale((index - 1) / 31, 1),
            Size = UDim2.new(0.036, 0, 0, 3),
            ZIndex = 2,
        })
        create("UICorner", slice, { CornerRadius = UDim.new(0, 1) })
        create("UIGradient", slice, { Transparency = fade, Rotation = 90 })
        self.slices[index] = slice
    end
end

function c_graph:show(series, smallest_span)
    local history = series.history
    local count = #history
    if count == 0 then return end

    local figures = { min = series.lowest, avg = c_telemetry.average(series), max = series.highest }
    for name, label in self.figures do
        label.Text = name .. " " .. figures[name]
    end
    self.value_label.Text = series.current .. " " .. self.unit

    animate_color(self.dot, "fast", "BackgroundColor3", self.rate(series.current))

    local lowest, highest = math.min(table.unpack(history)), math.max(table.unpack(history))
    local base = lowest - math.max(highest - lowest, smallest_span, highest * 0.08) * 0.55
    for index, slice in self.slices do
        local position = (index - 1) / 31 * (count - 1) + 1
        local previous = math.floor(position)
        local value = history[previous]
            + (history[math.min(previous + 1, count)] - history[previous]) * (position - previous)
        self.origins[index] = self.heights[index]
        self.goals[index] = math.clamp(math.round((value - base) / (highest - base) * 26), 3, 26)
        animate_color(slice, "fast", "BackgroundColor3", self.rate(value))
    end
    self.progress = 0
end

function c_graph:glide(elapsed)
    self.progress = math.min(self.progress + elapsed / 0.2, 1)
    local share = 1 - (1 - self.progress) ^ 3
    self.dot.BackgroundTransparency = (1 - share) * 0.55

    for index, slice in self.slices do
        local height = math.round(self.origins[index] + (self.goals[index] - self.origins[index]) * share)
        if height ~= self.heights[index] then
            self.heights[index] = height
            slice.Size = UDim2.new(0.036, 0, 0, height)
        end
    end
end

function c_tab:build_home_dashboard()
    local window = self.window
    if self.is_dashboard then return self end
    self.is_dashboard = true
    game_record.load()

    self:build_welcome_card()
    self:build_performance_card()
    self:build_server_card()

    local function show_game()
        window.place_label.Text = game_record.name
        self:update_dashboard()
    end

    window.telemetry.sampled:connect(function()
        if self:is_shown() then self:update_dashboard() end
    end)
    window.janitor:add(game_record.changed:connect(show_game))
    show_game()
    return self
end

function c_tab:build_welcome_card()
    local window = self.window
    local settings = window.settings
    local card = self:add_card(134)
    local bust = create("ImageLabel", card, {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -14, 1, 0),
        Size = pixels(118, 126),
        ScaleType = Enum.ScaleType.Fit,
    })
    load_portrait(bust, "AvatarBust")

    local details = create("Frame", card, {
        BackgroundTransparency = 1,
        Position = pixels(18, 16),
        Size = UDim2.new(1, -150, 1, -16),
    })
    create("TextLabel", details, {
        Size = UDim2.new(1, 0, 0, 14),
        Text = "WELCOME BACK,",
        FontFace = fonts.bold,
        TextSize = 10,
        TextColor3 = "text_muted",
    })
    local name = create("TextLabel", details, {
        Position = pixels(0, 16),
        Size = UDim2.new(1, 0, 0, 26),
        FontFace = fonts.bold,
        TextSize = 20,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local account = create("TextLabel", details, {
        Position = pixels(0, 42),
        Size = UDim2.new(1, 0, 0, 16),
        TextSize = 11,
        TextColor3 = "text_dim",
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    local pills = create("Frame", details, {
        BackgroundTransparency = 1,
        Position = pixels(0, 70),
        Size = UDim2.new(1, 0, 0, 28),
    })
    add_list(pills, Enum.FillDirection.Horizontal, 6)
    local name_pill = create_pill(pills, function()
        window:set_privacy(not settings:get("hide_name"), settings:get("hide_avatar"))
    end)
    local avatar_pill = create_pill(pills, function()
        window:set_privacy(settings:get("hide_name"), not settings:get("hide_avatar"))
    end)

    local function show_privacy(is_name_hidden, is_avatar_hidden)
        name.Text = window:player_name()
        account.Text = is_name_hidden and "@hidden  •  ID: Hidden"
            or string.format("@%s  •  ID: %d", local_player.Name, local_player.UserId)
        bust.ImageTransparency = is_avatar_hidden and 1 or 0
        name_pill.Text = is_name_hidden and "Show Name" or "Hide Name"
        avatar_pill.Text = is_avatar_hidden and "Show Avatar" or "Hide Avatar"
    end

    local function show_density()
        bust.Visible = not window.is_compact
        details.Size = UDim2.new(1, window.is_compact and -28 or -150, 1, -16)
    end

    window.privacy_changed:connect(show_privacy)
    window.density_changed:connect(show_density)
    show_privacy(settings:get("hide_name"), settings:get("hide_avatar"))
    show_density()
end

function c_tab:build_performance_card()
    local card = self:add_card(174)
    add_padding(card, 14, 12)
    self.frame_graph = c_graph.new(self.window, card, "FPS", "fps", c_telemetry.rate_frames, pixels(0, 0))
    self.latency_graph =
        c_graph.new(self.window, card, "Ping", "ms", c_telemetry.rate_latency, UDim2.fromScale(0.51, 0))

    self.facts = {}
    self:add_fact(card, "Players", UDim2.new(0, 0, 0, 82), 0.28, 14)
    self:add_fact(card, "Session", UDim2.new(0.28, 2, 0, 82), 0.24, 14)
    self:add_fact(card, "Platform", UDim2.new(0.52, 4, 0, 82), 0.46, 14)
    self:add_fact(card, "Game", UDim2.new(0, 0, 0, 120), 1, 10)
    self.facts.Platform.Text = display.is_touch and "Mobile" or "Desktop"
end

function c_tab:add_fact(card, title, position, width, caption_height)
    self.facts[title] = create("TextLabel", card, {
        Position = position,
        Size = UDim2.new(width, -6, 0, 18),
        Text = "...",
        FontFace = fonts.bold,
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    create("TextLabel", card, {
        Position = position + pixels(0, 18),
        Size = UDim2.new(width, -6, 0, caption_height),
        Text = title,
        TextSize = 10,
        TextColor3 = "text_muted",
    })
end

function c_tab:build_server_card()
    local card = self:add_card(134)
    add_padding(card, 14, 12)
    local icon = create("ImageLabel", card, {
        BackgroundColor3 = "field",
        BackgroundTransparency = 0,
        Image = game_record.icon,
        ScaleType = Enum.ScaleType.Crop,
        Size = pixels(42, 42),
    })
    round(icon, 8)
    outline(icon, "border_light", 0.45)
    self.game_label = create("TextLabel", card, {
        Position = pixels(52, 3),
        Size = UDim2.new(1, -56, 0, 18),
        FontFace = fonts.bold,
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    self.creator_label = create("TextLabel", card, {
        Position = pixels(52, 22),
        Size = UDim2.new(1, -56, 0, 16),
        TextSize = 11,
        TextColor3 = "text_dim",
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    local actions = {
        {
            "Rejoin",
            "rotate-ccw",
            function()
                self:rejoin()
            end,
        },
        {
            "Copy ID",
            "copy",
            function()
                self:share("User ID Copied", "Your User ID", tostring(local_player.UserId))
            end,
        },
        {
            "Copy HWID",
            "fingerprint",
            function()
                self:share("Client HWID Copied", "Client HWID", find_hardware_identifier())
            end,
        },
        {
            "Job ID",
            "server",
            function()
                self:share("Job ID Copied", "Server Job ID", game.JobId ~= "" and game.JobId or "Studio-Session")
            end,
        },
    }
    for index, action in actions do
        local cell = create("Frame", card, {
            BackgroundTransparency = 1,
            Position = UDim2.new((index - 1) * 0.25, (index - 1) * 2, 0, 54),
            Size = UDim2.new(0.25, -6, 0, 56),
        })
        create_tile(self.window, cell, action[1], action[2], action[3])
    end
end

function c_tab:share(copied_title, title, text)
    if not text then
        return self.window:notify({
            title = title,
            content = "Unavailable",
            type = "warning",
            duration = 3.5,
        })
    end
    local is_copied = copy_text(text)
    self.window:notify({
        title = is_copied and copied_title or title,
        content = text,
        type = is_copied and "success" or "info",
        icon = "copy",
        duration = 3.5,
    })
end

function c_tab:rejoin()
    local window = self.window
    window:notify({
        title = "Rejoin Server",
        content = "Attempting to rejoin current server...",
        icon = "rotate-ccw",
        duration = 3,
    })
    local is_started, message = pcall(function()
        if game.JobId ~= "" then
            teleport_service:TeleportToPlaceInstance(game.PlaceId, game.JobId, local_player)
        else
            teleport_service:Teleport(game.PlaceId, local_player)
        end
    end)
    if not is_started then
        window:notify({
            title = "Rejoin Notice",
            content = message,
            type = "error",
            duration = 3.5,
        })
    end
end

function c_tab:update_dashboard()
    local telemetry = self.window.telemetry
    local players = string.format("%d/%d", #player_service:GetPlayers(), player_service.MaxPlayers)
    self.frame_graph:show(telemetry.frame_rate, 10)
    self.latency_graph:show(telemetry.latency, 6)
    self.facts.Players.Text = players
    self.facts.Session.Text = telemetry:session()
    self.facts.Game.Text = game_record.name
    self.game_label.Text = game_record.name
    self.creator_label.Text = string.format("by %s  •  %s players", game_record.creator, players)
end

function c_tab:create_config_manager(options)
    local normalized = read_options(options)
    local window = self.window
    local config = window.config
    local section = self:create_section({
        title = normalized.title ~= "" and normalized.title or "Configs",
        save = false,
    }, normalized.side or "Left")
    local name_input = section:create_input({
        title = "Config Name",
        placeholder = "Enter config name...",
        default = "default",
        caption = false,
        max_length = 48,
    })
    local list = section:create_dropdown({ title = "Saved Config", items = window:get_config_names() })
    list:on_changed(function(name)
        name_input:set(name, true)
    end)
    config.changed:connect(function()
        list:refresh(window:get_config_names())
    end)

    local function show_result(is_successful, title, content)
        window:notify({
            title = title,
            content = content,
            type = is_successful and "success" or "error",
            duration = 3,
        })
    end

    local function show_stored(name, is_written, title, content)
        name_input:set(name, true)
        list:refresh(window:get_config_names(), name)
        if is_written then return show_result(true, title, content) end
        show_result(
            false,
            "Kept for this session only",
            "The file could not be written, the change is lost after the game is closed."
        )
    end

    section:create_button({
        title = "Save Config",
        icon = "save",
        callback = function()
            local typed_name = name_input:get()
            local name, is_written = config:save(typed_name ~= "" and typed_name or list:get())
            show_stored(name, is_written, "Config Saved", "Saved profile: " .. name)
        end,
    })
    section:create_button({
        title = "Load Config",
        icon = "download",
        callback = function()
            local name = list:get()
            local is_loaded = config:load(name)
            show_result(
                is_loaded,
                is_loaded and "Config Loaded" or "Config Missing",
                (is_loaded and "Applied profile: " or "No saved data for: ") .. name
            )
        end,
    })
    section:create_button({
        title = "Delete Config",
        icon = "trash-2",
        callback = function()
            local name = list:get()
            if not table.find(config:names(), name) then
                return show_result(false, "Config Missing", "No saved data for: " .. name)
            end

            window:dialog({
                title = "Delete Config",
                content = "The profile " .. name .. " will be removed permanently.",
                buttons = {
                    { title = "Cancel" },
                    {
                        title = "Delete",
                        style = "danger",
                        callback = function()
                            config:remove(name)
                            show_result(true, "Config Deleted", "Removed profile: " .. name)
                        end,
                    },
                },
            })
        end,
    })

    self:add_share_controls(section, list, name_input, show_result, show_stored)
    return section
end

function c_tab:add_share_controls(section, list, name_input, show_result, show_stored)
    local config = self.window.config
    local code_input = section:create_input({
        title = "Share Code",
        placeholder = "Paste PMCFG1:... or JSON...",
        caption = false,
    })

    local function share(name, texts)
        local code, message = config:export(name)
        if not code then return show_result(false, texts.failed, message) end

        code_input:set(code, true)
        local is_copied = copy_text(code)
        show_result(
            true,
            is_copied and texts.copied or texts.exported,
            is_copied and texts.hint or "Clipboard unavailable, copy the code from the Share Code field."
        )
    end

    section:create_button({
        title = "Share Selected Config",
        icon = "copy",
        callback = function()
            local name = list:get()
            share(name, {
                copied = "Config Shared & Copied",
                exported = "Config Exported",
                failed = "Share Failed",
                hint = string.format("Copied code for '%s'. Send it to a friend!", name),
            })
        end,
    })
    section:create_button({
        title = "Export Current State",
        icon = "copy",
        callback = function()
            share(nil, {
                copied = "State Exported & Copied",
                exported = "State Exported",
                failed = "Export Failed",
                hint = "Live settings copied! Anyone can import this code.",
            })
        end,
    })
    section:create_button({
        title = "Import Code",
        icon = "download",
        callback = function()
            local typed_code, typed_name = code_input:get(), name_input:get()
            local is_named = typed_name ~= list:get() and typed_name ~= "default"
            local is_imported, result, name, is_written =
                config:import(typed_code ~= "" and typed_code or paste_text(), is_named and typed_name or nil)
            if not is_imported then return show_result(false, "Import Failed", result) end
            show_stored(
                name,
                is_written,
                "Config Imported",
                string.format("Applied %d setting(s) as '%s'.", result, name)
            )
        end,
    })
end

function c_tab:create_keybind_manager(options)
    local normalized = read_options(options)
    local window = self.window
    local settings, binds = window.settings, window.binds
    local side = normalized.side or "Left"
    local controls = self:create_section({
        title = tostring(normalized.controls_name or "Keybind Overlay"),
    }, side)
    settings:link(
        "keybind_list",
        controls:create_toggle({
            title = "Show Keybinds Overlay",
            default = settings:get("keybind_list"),
            no_bind_manager = true,
        })
    )
    controls:create_button({
        title = "Clear All Keybinds",
        icon = "trash-2",
        confirm = "Every function keybind will be removed.",
        callback = function()
            for _, bind in binds.binds do
                if bind.is_managed then binds:update(bind, nil, bind.mode) end
            end
            window:notify({
                title = "Keybinds Cleared",
                content = "All function keybinds were reset to None.",
                type = "success",
                duration = 2.5,
            })
        end,
    })

    local section = self:create_section({
        title = normalized.title ~= "" and normalized.title or "Function Keybinds",
        save = false,
    }, side)
    section.set_overlay_toggle = function(_, is_shown)
        settings:set("keybind_list", is_shown == true)
    end
    self:list_binds(section)
    return section
end

function c_tab:list_binds(section)
    local binds = self.window.binds
    local stack, rows = section.stack:add_stack(6), {}

    local function show_binds()
        for bind, row in rows do
            if not table.find(binds.binds, bind) then
                self.window.search:unregister(row.search_entry)
                row.connections:clean()
                stack:remove(row.slot)
                discard(row.frame)
                rows[bind] = nil
            end
        end

        for _, bind in binds.binds do
            if bind.is_managed and not rows[bind] then rows[bind] = self:create_bind_row(section, stack, bind) end
        end
    end

    binds.changed:connect(show_binds)
    show_binds()
end

function c_tab:create_bind_row(section, stack, bind)
    local window, connections = self.window, c_janitor.new()
    local frame = create("Frame", stack.host, { BackgroundColor3 = "field", BackgroundTransparency = 0.42 })
    round(frame, 7)
    outline(frame, "border", 0.5)
    create("TextLabel", frame, {
        Position = pixels(10, 3),
        Size = UDim2.new(1, -162, 0, 16),
        Text = bind.title,
        FontFace = fonts.medium,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    create("TextLabel", frame, {
        Position = pixels(10, 19),
        Size = UDim2.new(1, -162, 0, 12),
        Text = bind.path,
        TextSize = 10,
        TextColor3 = "text_muted",
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    local mode_button = create_field(frame, 6, {
        BackgroundColor3 = "card",
        BackgroundTransparency = 0.2,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -94, 0.5, 0),
        Size = pixels(52, 24),
        TextSize = 10,
    })
    mode_button.Activated:Connect(function()
        window.binds:update(bind, bind.key, bind.mode == "Hold" and "Toggle" or "Hold")
    end)
    connections:add(c_key_chip.new(window, bind, frame, "listed", UDim2.new(1, -6, 0.5, 0)).connection)

    local function show_mode()
        mode_button.Text = bind.mode
        theme.bind(mode_button, "TextColor3", bind.mode == "Hold" and "accent" or "text_dim")
    end

    connections:add(bind.changed:connect(show_mode))
    show_mode()
    local search_entry = window.search:insert({
        title = bind.title,
        kind = "Bind",
        tab = self,
        section_title = section.title,
        container = section,
        target = frame,
        details = bind.path,
        keywords = "keybind bind",
    })
    return {
        frame = frame,
        slot = stack:add(frame, 36),
        connections = connections,
        search_entry = search_entry,
    }
end

function c_window:build_settings_panel(section)
    if self.settings_tab then return self.settings_tab end

    local tab = self:create_tab({
        title = "Settings",
        icon = "settings",
        section = section,
        layout_order = 9000,
        save = false,
    })
    self.settings_tab = tab
    tab:create_config_manager({ title = "Configs", side = "Left" })
    self:add_style_controls(tab:create_section({ title = "Theme & Style" }, "Right"))
    self:add_layout_controls(tab:create_section({ title = "Layout & Controls" }, "Right"))
    return tab
end

function c_window:add_style_controls(section)
    local settings = self.settings
    local colorway = section:create_dropdown({
        title = "Colorway",
        items = theme_order,
        accent = function(name)
            return theme_presets[name].accent
        end,
    })
    settings:link("theme", colorway)
    colorway:on_changed(function(name)
        self:notify({
            title = "Theme Applied",
            content = "Active theme: " .. name,
            type = "success",
            duration = 2,
        })
    end)

    settings:link("accent", section:create_color_picker({ title = "Accent Color" }))
    settings:link(
        "transparency",
        section:create_slider({
            title = "Window Transparency",
            min = 5,
            max = 75,
            suffix = "%",
        })
    )
    settings:link(
        "corner_radius",
        section:create_slider({
            title = "Corner Radius",
            min = 4,
            max = 20,
            suffix = " px",
        })
    )
end

function c_window:add_layout_controls(section)
    local settings = self.settings
    self.scale_slider = settings:link(
        "scale",
        section:create_slider({
            title = "UI Scale",
            min = 0.75,
            max = 1.25,
            decimals = 2,
            suffix = "x",
        })
    )
    self:add_size_presets(section)
    settings:link(
        "is_reduced",
        section:create_toggle({
            title = "Performance Mode",
            description = "Lower effects for weak PCs and mobile",
            no_bind_manager = true,
        })
    )
    settings:link("statistics", section:create_toggle({ title = "FPS & Ping in Header", no_bind_manager = true }))
    settings:link("watermark", section:create_toggle({ title = "Floating Watermark", no_bind_manager = true }))
    settings:link("watermark_name", section:create_toggle({ title = "Nickname in Watermark", no_bind_manager = true }))

    local toggle_key = section:create_keybind({
        title = "Menu Toggle Key",
        divider = true,
        no_bind_manager = true,
    })
    settings:link("toggle_key", toggle_key)
    toggle_key:on_changed(function(key)
        self:notify({
            title = "Keybind Updated",
            content = "Menu key set to " .. describe_key(key),
            type = "success",
            duration = 2.5,
        })
    end)
    section:create_button({
        title = "Unload / Destroy GUI",
        icon = "power",
        confirm = "The menu will be closed and removed from the game.",
        callback = function()
            self:destroy()
        end,
    })
end

function c_window:add_size_presets(section)
    local settings = self.settings
    local sizes = {
        ["Compact (560x400)"] = Vector2.new(560, 400),
        ["Default (780x520)"] = Vector2.new(780, 520),
        ["Large (920x600)"] = Vector2.new(920, 600),
    }
    local presets = section:create_dropdown({
        title = "Size Preset",
        items = { "Compact (560x400)", "Default (780x520)", "Large (920x600)" },
        placeholder = "Custom",
    })

    local function show_preset()
        local current = Vector2.new(settings:get("width"), settings:get("height"))
        local matching = nil
        for name, size in sizes do
            if size == current then matching = name end
        end
        presets:set(matching, true)
    end

    for _, name in { "width", "height" } do
        settings.records[name].changed:connect(show_preset)
    end
    presets:on_changed(function(name)
        if name then self:set_size(sizes[name].X, sizes[name].Y) end
    end)
    show_preset()
end

local library = with_legacy_names({
    theme_presets = theme_presets,
    elements = { uiGradients = {} },
    cleanup_janitor = c_janitor.new(),
    is_touch_device = display.is_touch,
    has_profile_api = true,
    function_checks = {},
    build = brand.build,
    version = brand.version,
})

local active_window = nil
local active_application = nil

function library.clean(first, second)
    local target = first == library and second or first
    if target ~= library then library.cleanup_janitor:add(target) end
    return target
end

function library.cleanup()
    library.cleanup_janitor:clean()
end

local function find_shared_record(name)
    for index = #environment.shared_states, 1, -1 do
        local record = environment.shared_states[index][name]
        if type(record) == "table" then return record end
    end
    return {}
end

local function create_lookup(known, find)
    local lookup = type(known) == "table" and getmetatable(known) == nil and known or {}
    return setmetatable(lookup, {
        __index = function(_, key)
            return find(key)
        end,
    })
end

local function share_window(window, options)
    local name = type(options.share_name) == "string" and options.share_name ~= "" and options.share_name
        or "projectMonterey"
    local record = find_shared_record(name)
    local fields = {
        library = library,
        window = window,
        config = options,
        Clean = library.clean,
        Cleanup = library.cleanup,
    }
    fields.tabs = create_lookup(record.tabs, function(key)
        return window:get_tab(key)
    end)
    fields.sections = create_lookup(record.sections, function(key)
        return window:get_section(key)
    end)
    for field, value in fields do
        record[field] = value
    end
    window.shared = fields

    local state = environment.global_state
    for _, scope in environment.shared_states do
        scope[name] = record
    end
    state.__MONTEREY_ACTIVE_GUI = window.screen
    window.on_destroyed = function()
        library.cleanup()
        for field, value in fields do
            if record[field] == value then record[field] = nil end
        end
        for _, scope in environment.shared_states do
            if scope[name] == record and next(record) == nil then scope[name] = nil end
        end
        if state.__MONTEREY_ACTIVE_GUI == window.screen then state.__MONTEREY_ACTIVE_GUI = nil end
        if active_window == window then active_window = nil end
        if not active_application or active_application.window ~= window then return end

        if state.Monterey == active_application then state.Monterey = nil end
        active_application = nil
    end
end

local function close_previous_window()
    if active_window then active_window:destroy() end

    local previous = environment.global_state.__MONTEREY_ACTIVE_GUI
    if typeof(previous) == "Instance" then pcall(function()
        previous:Destroy()
    end) end
end

function library.create_window(first, second)
    local options = read_options(first == library and (second or {}) or first or {})
    close_previous_window()
    c_storage.new("Monterey"):discard_cache()

    local window = c_window.new(library, options)
    active_window = window
    share_window(window, options)

    local main = window:create_section({ title = "Main", layout_order = 1 })
    local interface = window:create_section({ title = "Interface", layout_order = 9000 })
    window
        :create_tab({
            title = "Home",
            icon = "house",
            section = main,
            layout_order = 1,
            single_column = true,
            save = false,
        })
        :build_home_dashboard()
    window:build_settings_panel(interface)
    window.is_locked = true

    if window.auto_load then window:load_profile() end
    task.spawn(function()
        window:present()
    end)
    return window
end

local function fetch_remote_options(link)
    return type(link) == "string" and link ~= "" and decode_json(download(link)) or {}
end

local function merge_options(base, changes)
    local merged = table.clone(base)
    for key, value in changes do
        merged[key] = type(value) == "table" and type(merged[key]) == "table" and merge_options(merged[key], value)
            or value
    end
    return merged
end

local function keep_former_names(record)
    for _, name in { "tab", "section" } do
        record["add_" .. name] = record["create_" .. name]
    end
end

local function retire_function_checks(owner)
    for _, name in { "create_function_check", "create_function_checks", "add_function_check", "add_function_checks" } do
        owner[name] = function() end
    end
end

function library.build_default_app(first, second)
    local config = first == library and second or first
    if type(config) ~= "table" or config == library then config = {} end

    local options = read_options(config)
    local window = library.create_window(options)
    local application = with_legacy_names({
        window = window,
        ui_library = library,
        config = config,
        theme_presets = theme_presets,
    })
    for _, name in { "create_tab", "create_section", "notify" } do
        application[name] = function(first_argument, ...)
            if first_argument == application then return window[name](window, ...) end
            return window[name](window, first_argument, ...)
        end
    end

    keep_former_names(application)
    retire_function_checks(application)
    active_application = application
    environment.global_state.Monterey = application

    local key = find_key(window.settings:get("toggle_key"))
    local hint = key and not display.is_touch and "Press " .. describe_key(key) .. " to toggle the menu."
        or "Tap the circular button to toggle the menu."
    window:notify({ title = window.title .. " Ready", content = hint, type = "success" })
    return application
end

function library.start(first, second)
    if active_application then return active_application end

    local config = first == library and second or first
    if type(config) ~= "table" or config == library then config = {} end

    local remote = fetch_remote_options(config.ConfigUrl or config.config_url)
    active_application = library.build_default_app(merge_options(remote, config))
    return active_application
end

keep_former_names(c_window)
retire_function_checks(library)
retire_function_checks(c_window)
for _, preset in theme_presets do
    with_legacy_names(preset)
end

return library
