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

type bind_t = { title: string, path: string, key: EnumItem?, mode: string, is_listed: boolean, is_managed: boolean, is_active: () -> boolean, activate: (boolean) -> (), changed: any }
type slot_t = { frame: GuiObject, height: number, order: number, inset: number, parent: any, is_visible: boolean, position: number?, drawn_height: number?, motion: Tween? }
type drag_t = { input: InputObject, on_move: (Vector2) -> (), on_release: (() -> ())? }
type entry_t = { flag: string, legacy_flag: string, read: () -> any, write: (any) -> () }

local brand = { name = "Project Monterey", monogram = "M", version = "v1.0.0", build = "2026-12-22", discord = "https://discord.gg/fcuaQF6qV3" }

local display = { scale = 1, corner_radius = 12, is_reduced = false, is_touch = user_input_service.TouchEnabled and not user_input_service.KeyboardEnabled }

local environment = {
    request = request or http_request or (http and http.request) or (syn and syn.request),
    read_file = readfile,
    write_file = writefile,
    delete_file = delfile,
    list_files = listfiles,
    is_file = isfile,
    is_folder = isfolder,
    make_folder = makefolder,
    custom_asset = getcustomasset or getsynasset,
    set_clipboard = setclipboard or toclipboard or set_clipboard,
    get_clipboard = getclipboard,
    identify_executor = identifyexecutor or getexecutorname,
    hidden_interface = gethui,
    protect_interface = syn and syn.protect_gui,
    global_state = getgenv and getgenv() or shared,
}

local executor_functions = {
    writefile = writefile, readfile = readfile, isfile = isfile, delfile = delfile, makefolder = makefolder, listfiles = listfiles, setclipboard = setclipboard,
    getgenv = getgenv, gethui = gethui, getcustomasset = getcustomasset, loadstring = loadstring, identifyexecutor = identifyexecutor,
}

local function find_global(name)
    for _, scope in { executor_functions, environment.global_state, _G, shared } do
        local is_readable, value = pcall(function() return scope[name] end)
        if is_readable and value ~= nil then return value end
    end

    return nil
end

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

local function read_options(source)
    if type(source) ~= "table" then return { title = tostring(source or "") } end

    local options = {}
    for key, value in source do options[to_snake_case(key)] = value end

    if options.default == nil then options.default = options.enabled end
    if options.suffix == true then options.suffix = "" end

    options.title = tostring(options.title or options.name or "")
    options.items = options.items or options.list or options.values or options.options
    options.decimals = options.decimals or options.decimal
    options.description = options.description or options.short_description or options.long_description
    options.content = options.content or options.text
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
    return position.X >= corner.X and position.Y >= corner.Y and position.X <= corner.X + extent.X and position.Y <= corner.Y + extent.Y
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

local cyrillic_cases = { lower = { { 1040, 1071, 32 }, { 1024, 1039, 80 } }, upper = { { 1072, 1103, -32 }, { 1104, 1119, -80 } } }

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

local function format_duration(seconds)
    local whole = math.max(math.floor(seconds), 0)
    if whole < 60 then return whole .. "s" end
    if whole < 3600 then return string.format("%dm %ds", whole // 60, whole % 60) end
    return string.format("%dh %dm", whole // 3600, whole // 60 % 60)
end

local key_labels = {
    RightShift = "RShift", LeftShift = "LShift", RightControl = "RCtrl", LeftControl = "LCtrl", RightAlt = "RAlt", LeftAlt = "LAlt", Backspace = "Bksp", Return = "Enter", CapsLock = "Caps",
    MouseButton1 = "LMB", MouseButton2 = "RMB", MouseButton3 = "MMB", PageUp = "PgUp", PageDown = "PgDn", Insert = "Ins", Delete = "Del",
    Zero = "0", One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9",
}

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
        local is_known, key = pcall(function() return enumeration[source] end)
        if is_known and key then return key end
    end

    return nil
end

local function decode_json(text)
    if type(text) ~= "string" or text == "" then return nil end

    local is_valid, value = pcall(function() return http_service:JSONDecode(text) end)
    return is_valid and type(value) == "table" and value or nil
end

local function encode_json(value)
    local is_valid, text = pcall(function() return http_service:JSONEncode(value) end)
    return is_valid and text or nil
end

local function download(link, headers)
    if environment.request then
        local is_answered, response = pcall(environment.request, { Url = link, Method = "GET", Headers = headers })
        local status = is_answered and type(response) == "table" and response.StatusCode or 200
        local body = is_answered and type(response) == "table" and (response.Body or response.body)
        if type(body) == "string" and body ~= "" and status >= 200 and status < 300 then return body end
    end

    local is_answered, body = pcall(function() return game:HttpGet(link) end)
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
    local code = invite:match("discord%.gg/([%w%-_]+)") or invite:match("discord%.com/invite/([%w%-_]+)") or invite:match("discordapp%.com/invite/([%w%-_]+)")
    if not code or not environment.request then return false end

    local message = encode_json({ cmd = "INVITE_BROWSER", args = { code = code }, nonce = http_service:GenerateGUID(false) })
    local headers = { ["Content-Type"] = "application/json", Origin = "https://discord.com" }
    local is_answered, response = pcall(environment.request, { Url = "http://127.0.0.1:6463/rpc?v=1", Method = "POST", Headers = headers, Body = message })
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
            if not digit then padding += 1 end
        end

        return string.char(bit32.extract(packed, 16, 8), bit32.extract(packed, 8, 8), bit32.extract(packed, 0, 8)):sub(1, 3 - padding)
    end)
    return decoded
end

local icon_identifiers = {
    activity = "94212016861936", anchor = "92181172123618", ["app-window"] = "93142176757189", archive = "122180020814574", ["arrow-down"] = "98764963621439",
    ["arrow-left"] = "102531941843733", ["arrow-right"] = "113692007244654", ["arrow-up"] = "89282378235317", ["arrow-up-right"] = "129280608535523", atom = "73167696981648",
    award = "132740088158419", axe = "132405197863294", backpack = "140420225386018", ["badge-check"] = "76078495178149", bell = "97392696311902", ["bell-off"] = "78560046118930",
    ["bell-ring"] = "94612128913941", bolt = "102881251417484", bomb = "139223800924636", ["book-open"] = "129845326810392", bot = "80451686744860", box = "101768155599700",
    brain = "92424107303177", brush = "127035535799640", bug = "83626408925438", building = "110616258983082", calendar = "114792700814035", ["calendar-clock"] = "119132152594595",
    camera = "79950339943067", car = "121065933462582", ["chart-line"] = "101833156055618", ["chart-no-axes-column"] = "94078751170351", check = "93898873302694",
    ["chevron-down"] = "134243273101015", ["chevron-left"] = "73780377692148", ["chevron-right"] = "92473583511724", ["chevron-up"] = "122444883127455",
    ["chevrons-up-down"] = "131833120209646", circle = "130359823580534", ["circle-alert"] = "83898160590116", ["circle-check"] = "85262178816537", ["circle-dot"] = "82947033619201",
    ["circle-power"] = "140676030155098", ["circle-stop"] = "87400503942659", ["circle-x"] = "76821953846248", clipboard = "89601995828423", ["clipboard-paste"] = "74382068849983",
    clock = "121808839832144", cloud = "121226497050352", code = "107380207681249", coins = "116510979641930", command = "93648221906330", compass = "115123411028382",
    copy = "78979572434545", ["copy-check"] = "91177247988892", ["corner-down-left"] = "90473561177832", cpu = "77549309870247", crosshair = "134242818164054", crown = "127843403295538",
    database = "126791525623846", ["door-open"] = "91306356501736", download = "134814648082393", droplet = "100597455015098", earth = "76231597751076", ellipsis = "140019550645825",
    eraser = "133957773112410", ["external-link"] = "129331830773832", eye = "100033680381365", ["eye-off"] = "135928786788378", ["fast-forward"] = "121615540167909",
    feather = "91872927606406", file = "74748492079329", ["file-plus"] = "78881710800060", ["file-text"] = "90496405707281", fingerprint = "112173305232811", fish = "124360663785796",
    flag = "78183383236196", flame = "98218034436456", ["flask-conical"] = "128406680901165", focus = "87493973153317", folder = "80846616596607", ["folder-open"] = "76018996254888",
    footprints = "139192589041315", gamepad = "121607283959010", ["gamepad-2"] = "92483947987410", gauge = "110273524101447", gem = "112904952151156", ghost = "113822048130017",
    gift = "109855212076373", globe = "114238209622913", ["grid-3x3"] = "70419024781206", hammer = "83545120140895", hand = "130703864968637", ["hard-drive"] = "88183305858463",
    hash = "82890331678520", headphones = "118833729589183", heart = "116559368303288", history = "123980022019922", house = "98755624629571", image = "112751259236831",
    import = "116545008906029", info = "124560466474914", key = "96510194465420", ["key-round"] = "83619031955390", keyboard = "121474456068237", laptop = "111387063244975",
    layers = "81973586053257", ["layout-dashboard"] = "139929981863901", ["layout-grid"] = "81344910161871", leaf = "119951075637174", lightbulb = "103871245626488",
    link = "131607023382430", list = "113179976918783", ["list-checks"] = "99809353635593", loader = "78408734580845", ["loader-circle"] = "116535712789945", lock = "134724289526879",
    ["lock-open"] = "93597915325122", ["log-in"] = "103768533135201", ["log-out"] = "84895399304975", magnet = "135162361226972", mail = "103945161245599", map = "95107167260947",
    ["map-pin"] = "84279202219901", ["move-diagonal-2"] = "117298577948096", maximize = "76045941763188", ["maximize-2"] = "73085922906397", medal = "79016002264450", ["memory-stick"] = "93212591343119", menu = "77021539815611",
    ["message-circle"] = "127255077587058", mic = "89640799126523", ["minimize-2"] = "116269596042539", minus = "118026365011536", monitor = "72664649203050", moon = "83380517901735",
    mountain = "73269957566415", mouse = "73096068864710", ["mouse-pointer"] = "72322454962935", ["mouse-pointer-click"] = "107150227368485", move = "116138709011735",
    music = "113343203848535", navigation = "79308213542922", package = "97261141732706", ["package-check"] = "102374216055130", paintbrush = "125572663700289", palette = "86350350950064",
    ["panel-left"] = "97419752870313", pause = "74873705394436", pencil = "137986121120732", pickaxe = "105888023317688", pin = "120978111007514", pipette = "133167932934404",
    plane = "126985561580989", play = "135609604299893", plug = "99782373064495", plus = "111774323017047", power = "96479131758775", puzzle = "136837798892463", radar = "138528222906635",
    radio = "85611589536956", ["redo-2"] = "70451039017914", ["refresh-cw"] = "138133190015277", ["repeat"] = "121886242955173", rocket = "87412317685854", ["rotate-ccw"] = "110116685948665",
    ["rotate-cw"] = "84183336178654", ruler = "81432445547423", save = "126116963775616", scan = "123104789658180", ["scan-eye"] = "99244790601968", scissors = "118665510911274",
    search = "121018724060431", send = "127751956873796", server = "92188766517878", settings = "80758916183665", ["settings-2"] = "135684703553372", shapes = "129989433311409",
    ["share-2"] = "71210767962065", shield = "110987169760162", ["shield-alert"] = "114995877719925", ["shield-check"] = "87354736164608", ["shield-off"] = "133426959132690",
    ["shopping-bag"] = "71885477293226", ["shopping-cart"] = "128420521375441", shuffle = "132382786975101", signal = "78424889355261", skull = "137726256442333",
    ["sliders-horizontal"] = "85538382643347", smartphone = "96623008834511", smile = "105880397565283", snowflake = "101235206534566", sparkles = "138635884129147",
    square = "86304921356806", ["square-check"] = "134682053539509", ["square-pen"] = "120239476110475", star = "136141469398409", store = "90338129673705", sun = "110150589884127",
    sword = "124448418211665", swords = "81872698913435", tag = "129104970103940", target = "87563802520297", terminal = "106783148545356", ["text-cursor-input"] = "107551944047171",
    ticket = "126527071492145", timer = "85473888890506", ["toggle-left"] = "85887872573050", ["toggle-right"] = "90411952142550", trash = "106723740584310", ["trash-2"] = "109843431391323",
    ["tree-pine"] = "124662547202594", ["trending-up"] = "81819858538839", ["triangle-alert"] = "125920361880643", trophy = "131545003268773", truck = "86662707764771",
    type = "133543553793564", ["undo-2"] = "113885292059932", upload = "138212042425501", user = "81589895647169", ["user-check"] = "81775205032725", ["user-plus"] = "118514469915884",
    ["user-round"] = "136485052187963", ["user-x"] = "139748155894754", users = "115398113982385", video = "107587444636945", ["volume-2"] = "89344380902620",
    ["volume-x"] = "139252359189540", wallet = "132331555762628", ["wand-sparkles"] = "82546429942392", warehouse = "78388887451080", waves = "96340135183647", webhook = "112812457747322",
    wifi = "104669375183960", ["wifi-off"] = "74113634330106", wind = "114551690399915", wrench = "112148279212860", x = "110786993356448", zap = "130551565616516",
    ["zap-off"] = "81385483183652",
}

local icon_aliases = {
    home = "house", aim = "crosshair", gameplay = "crosshair", combat = "swords", visuals = "eye", inventory = "package", player = "user", sliders = "sliders-horizontal", rejoin = "rotate-ccw", refresh = "refresh-cw", hwid = "fingerprint",
    dot = "circle-dot", edit = "pencil", unlock = "lock-open", ["help"] = "info", warning = "triangle-alert", success = "circle-check", error = "circle-x",
}

local theme_order = { "Violet", "Amethyst", "Orchid", "Indigo", "Sakura", "Crimson", "Ember", "Amber", "Emerald", "Ice", "Azure", "Steel", "Obsidian", "Mono" }

local theme_presets = {
    Violet = { window = "0a080b", window_top = "1f182b", window_bottom = "060507", sidebar = "060508", card = "0f0d14", field = "1a1522", field_hover = "2b2537", border = "43355c", border_light = "8466ba", accent = "a878ff" },
    Amethyst = { window = "0a090b", window_top = "231b2b", window_bottom = "060507", sidebar = "070608", card = "110e14", field = "1c1722", field_hover = "2f2737", border = "4b3b5c", border_light = "9673ba", accent = "c48cff" },
    Orchid = { window = "0b090b", window_top = "291a2b", window_bottom = "070507", sidebar = "070608", card = "130d14", field = "211622", field_hover = "342637", border = "57385c", border_light = "af6eba", accent = "d878e8" },
    Indigo = { window = "09080b", window_top = "1a182b", window_bottom = "050507", sidebar = "060508", card = "0d0d14", field = "161522", field_hover = "262537", border = "38355c", border_light = "6e66ba", accent = "8478ff" },
    Sakura = { window = "0b090a", window_top = "2b1a21", window_bottom = "070506", sidebar = "080607", card = "140d10", field = "22161b", field_hover = "37262e", border = "5c3848", border_light = "ba6e8f", accent = "ff84ba" },
    Crimson = { window = "0b0808", window_top = "2b1316", window_bottom = "070505", sidebar = "080505", card = "140b0c", field = "221114", field_hover = "372023", border = "5c2b32", border_light = "ba5160", accent = "ff566e" },
    Ember = { window = "0b0907", window_top = "2b1a11", window_bottom = "070504", sidebar = "080605", card = "140e0a", field = "221710", field_hover = "37271f", border = "5c3a28", border_light = "ba724a", accent = "ff8a4a" },
    Amber = { window = "0b0a07", window_top = "2b2211", window_bottom = "070604", sidebar = "080705", card = "14100a", field = "221c10", field_hover = "372e1e", border = "5c4927", border_light = "ba9249", accent = "ffbe48" },
    Emerald = { window = "080b0a", window_top = "142b21", window_bottom = "050706", sidebar = "050806", card = "0b1410", field = "12221b", field_hover = "22372d", border = "2e5c47", border_light = "57ba8e", accent = "52dc9e" },
    Ice = { window = "080b0b", window_top = "18252b", window_bottom = "050707", sidebar = "050708", card = "0d1214", field = "151e22", field_hover = "253137", border = "35505c", border_light = "66a1ba", accent = "78d6ff" },
    Azure = { window = "08090b", window_top = "141d2b", window_bottom = "050607", sidebar = "050608", card = "0b0f14", field = "121922", field_hover = "222a37", border = "2e405c", border_light = "577eba", accent = "609eff" },
    Steel = { window = "0a0b0b", window_top = "23262b", window_bottom = "060707", sidebar = "070708", card = "111214", field = "1d1f22", field_hover = "2f3237", border = "4b515c", border_light = "97a4ba", accent = "98a8c4" },
    Obsidian = { window = "0a090b", window_top = "201b2b", window_bottom = "060507", sidebar = "060608", card = "100e14", field = "1b1722", field_hover = "2d2837", border = "463c5c", border_light = "8b75ba", accent = "9678d6" },
    Mono = { window = "0b0b0b", window_top = "2a2a2b", window_bottom = "070707", sidebar = "070708", card = "131314", field = "212122", field_hover = "353537", border = "59595c", border_light = "b3b3ba", accent = "e2e2ec" },
}

for _, preset in theme_presets do
    for role, code in preset do preset[role] = Color3.fromHex(code) end
end

local function load_font(weight, fallback)
    local is_loaded, font = pcall(Font.new, "rbxassetid://12187365364", weight)
    return is_loaded and font or Font.fromEnum(fallback)
end

local fonts = {
    regular = load_font(Enum.FontWeight.Regular, Enum.Font.Gotham),
    medium = load_font(Enum.FontWeight.Medium, Enum.Font.GothamMedium),
    bold = load_font(Enum.FontWeight.Bold, Enum.Font.GothamBold),
}

local theme = { name = "Violet", colors = {}, target = {}, bindings = {}, corners = {} }

function theme.create_glint(edge, light)
    local middle, peak = edge:Lerp(light, 0.42), edge:Lerp(light, 0.94)
    local keypoints = {}
    for index, stop in { { 0, edge }, { 0.26, edge }, { 0.41, middle }, { 0.5, peak }, { 0.59, middle }, { 0.74, edge }, { 1, edge } } do
        keypoints[index] = ColorSequenceKeypoint.new(stop[1], stop[2])
    end
    return ColorSequence.new(keypoints)
end

function theme.compose(preset, accent)
    local white = Color3.new(1, 1, 1)
    local black = Color3.new(0, 0, 0)
    local luminance = accent.R * 0.299 + accent.G * 0.587 + accent.B * 0.114

    local colors = table.clone(preset)
    colors.accent = accent
    colors.accent_dim = accent:Lerp(black, 0.32)
    colors.accent_soft = accent:Lerp(preset.card, 0.78)
    colors.accent_text = luminance > 0.5 and accent:Lerp(black, 0.88) or white
    colors.accent_knob = luminance > 0.72 and accent:Lerp(black, 0.88) or white
    colors.text = white:Lerp(accent, 0.05)
    colors.text_dim = white:Lerp(accent, 0.2):Lerp(black, 0.1)
    colors.text_muted = white:Lerp(accent, 0.35):Lerp(black, 0.32)
    colors.switch_off = preset.field_hover:Lerp(preset.border, 0.45)
    colors.success = Color3.fromRGB(74, 222, 158)
    colors.warning = Color3.fromRGB(251, 191, 72)
    colors.danger = Color3.fromRGB(248, 104, 114)
    colors.info = accent
    colors.accent_gradient = ColorSequence.new(accent, colors.accent_dim)
    colors.outline_gradient = ColorSequence.new(accent, preset.border)
    colors.card_gradient = theme.create_glint(preset.border, preset.border_light)
    colors.window_gradient = ColorSequence.new(preset.window_top:Lerp(preset.window, 0.35), preset.window)
    colors.sidebar_gradient = ColorSequence.new(preset.window_top:Lerp(preset.sidebar, 0.62), preset.sidebar)
    return colors
end

function theme.paint(colors)
    theme.colors = colors

    for instance, properties in theme.bindings do
        for property, role in properties do instance[property] = colors[role] end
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
        keypoints[index] = ColorSequenceKeypoint.new(keypoint.Time, previous[index].Value:Lerp(keypoint.Value, progress))
    end
    return ColorSequence.new(keypoints)
end

function theme.transition_to(target)
    theme.stop_transition()
    theme.target = target
    if display.is_reduced or not next(theme.bindings) then return theme.paint(target) end

    local origin = theme.colors
    local progress = 0

    theme.transition = run_service.Heartbeat:Connect(function(elapsed)
        progress = math.min(progress + elapsed / 0.22, 1)
        if progress == 1 then
            theme.stop_transition()
            return theme.paint(target)
        end

        local blended = {}
        for role, color in target do blended[role] = theme.blend(origin[role], color, progress) end
        theme.paint(blended)
    end)
end

function theme.clear()
    theme.stop_transition()
    table.clear(theme.bindings)
    table.clear(theme.corners)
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
    local ratio = display.corner_radius / 12
    if radius > 10 then return UDim.new(0, math.round(radius * ratio)) end
    return UDim.new(0, math.clamp(math.round(radius * (0.6 + 0.4 * ratio)), 3, 12))
end

function theme.set_corner_radius(radius)
    display.corner_radius = radius
    for corner, base in theme.corners do corner.CornerRadius = theme.scaled_radius(base) end
end

function theme.release(instance)
    theme.bindings[instance] = nil
    theme.corners[instance] = nil
end

function theme.to_hex(role)
    return "#" .. theme.target[role]:ToHex()
end

local themed_properties = { BackgroundColor3 = true, TextColor3 = true, ImageColor3 = true, PlaceholderColor3 = true, ScrollBarImageColor3 = true, Color = true }

local class_defaults = {
    Frame = { BorderSizePixel = 0 },
    CanvasGroup = { BorderSizePixel = 0 },
    ImageLabel = { BorderSizePixel = 0, BackgroundTransparency = 1 },
    ScrollingFrame = { BorderSizePixel = 0, BackgroundTransparency = 1, ScrollBarThickness = 2, ScrollBarImageColor3 = "border_light", ScrollBarImageTransparency = 0.35, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y },
    TextLabel = { BorderSizePixel = 0, BackgroundTransparency = 1, Text = "", FontFace = fonts.regular, TextSize = 13, TextColor3 = "text", TextXAlignment = Enum.TextXAlignment.Left },
    TextButton = { BorderSizePixel = 0, BackgroundTransparency = 1, AutoButtonColor = false, Text = "", FontFace = fonts.medium, TextSize = 12, TextColor3 = "text" },
    TextBox = { BorderSizePixel = 0, BackgroundTransparency = 1, Text = "", FontFace = fonts.regular, TextSize = 13, TextColor3 = "text", PlaceholderColor3 = "text_muted", TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true },
}

local function assign_property(instance, property, value)
    if type(value) == "string" and themed_properties[property] then return theme.bind(instance, property, value) end
    instance[property] = value
end

local function create(class_name, properties)
    local instance = Instance.new(class_name)

    for property, value in class_defaults[class_name] or {} do
        if properties[property] == nil then assign_property(instance, property, value) end
    end

    for property, value in properties do
        if property ~= "Parent" then assign_property(instance, property, value) end
    end

    instance.Parent = properties.Parent
    return instance
end

local function discard(instance)
    for _, descendant in instance:GetDescendants() do theme.release(descendant) end
    theme.release(instance)
    instance:Destroy()
end

local function round(instance, radius)
    local corner = create("UICorner", { CornerRadius = theme.scaled_radius(radius), Parent = instance })
    theme.corners[corner] = radius
    return corner
end

local function round_fully(instance)
    return create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = instance })
end

local function outline(instance, role, transparency)
    return create("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = role, Transparency = transparency, Thickness = 1, Parent = instance })
end

local function outline_with_glint(instance, transparency)
    local border = outline(instance, Color3.new(1, 1, 1), transparency)
    create("UIGradient", { Color = "card_gradient", Rotation = 25, Parent = border })
    return border
end

local function animate(instance, seconds, goals, style)
    local motion = tween_service:Create(instance, TweenInfo.new(seconds, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), goals)
    motion:Play()
    return motion
end

local function animate_color(instance, seconds, property, role)
    local properties = theme.bindings[instance]
    if not properties then return theme.bind(instance, property, role) end

    if properties[property] == role then return end
    properties[property] = role
    animate(instance, seconds, { [property] = theme.target[role] })
end

local function attach_hover(target, on_enter, on_leave)
    if display.is_touch then return end
    target.MouseEnter:Connect(on_enter)
    target.MouseLeave:Connect(on_leave)
end

local function attach_highlight(surface, transparency, hovered_transparency, on_change)
    local function show(is_hovered)
        animate_color(surface, 0.18, "BackgroundColor3", is_hovered and "field_hover" or "field")
        animate(surface, 0.18, { BackgroundTransparency = is_hovered and hovered_transparency or transparency })
        on_change(is_hovered)
    end

    attach_hover(surface, function() show(true) end, function() show(false) end)
end

local icon_library = { requests = nil, is_loaded = false }

function icon_library.find(name)
    if type(name) == "number" then return "rbxassetid://" .. name end
    if type(name) ~= "string" or name == "" then return nil end
    if name:find("^rbx%a+://") then return name end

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
        local source = download("https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/lucide/dist/Icons.lua") or ""
        for name, identifier in source:gmatch('%["([%w%-]+)"%] = "rbxassetid://(%d+)"') do icon_identifiers[name] = icon_identifiers[name] or identifier end

        icon_library.is_loaded = true
        for _, callback in icon_library.requests do callback() end
    end)
end

local function set_icon(image, name)
    local asset = icon_library.find(name)
    if asset or not name or name == "" then
        image.Image = asset or ""
        return
    end

    icon_library.request(function() image.Image = icon_library.find(name) or icon_library.find("circle-dot") end)
end

local function create_icon(parent, name, size, properties)
    properties.Size = pixels(size, size)
    properties.ScaleType = Enum.ScaleType.Fit
    properties.ImageColor3 = properties.ImageColor3 or "text_dim"
    properties.Parent = parent

    local image = create("ImageLabel", properties)
    set_icon(image, name)
    return image
end

local c_signal = define_class()

function c_signal.new()
    return setmetatable({ listeners = {} }, c_signal)
end

function c_signal:connect(listener)
    table.insert(self.listeners, listener)
    return function()
        local index = table.find(self.listeners, listener)
        if index then table.remove(self.listeners, index) end
    end
end

function c_signal:fire(...)
    for _, listener in table.clone(self.listeners) do listener(...) end
end

function c_signal:clear()
    table.clear(self.listeners)
end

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
end

function c_janitor:add(item)
    if type(item) == "table" then
        for _, nested in item do self:add(nested) end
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
    local is_written = environment.write_file ~= nil and pcall(function()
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

function c_storage:list(folder)
    local names = {}
    local paths = {}

    for path in self.session_files do
        if path:find(self:path(folder) .. "/", 1, true) == 1 then table.insert(paths, path) end
    end

    pcall(function()
        for _, path in environment.list_files(self:path(folder)) do table.insert(paths, path) end
    end)

    for _, path in paths do
        local name = path:match("([^/\\]+)%.json$")
        if name and not table.find(names, name) then table.insert(names, name) end
    end

    table.sort(names, function(left, right) return lowercase(left) < lowercase(right) end)
    return names
end

local function serialize(value)
    if typeof(value) == "Color3" then return { __type = "Color3", r = value.R, g = value.G, b = value.B } end
    if typeof(value) == "EnumItem" then return { __type = value.EnumType == Enum.KeyCode and "KeyCode" or "UserInputType", name = value.Name } end
    return value
end

local function deserialize(value)
    if type(value) ~= "table" or not value.__type then return value end
    if value.__type == "Color3" then return Color3.new(tonumber(value.r) or 1, tonumber(value.g) or 1, tonumber(value.b) or 1) end
    return find_key(value.name)
end

local c_config_manager = define_class()

function c_config_manager.new(storage)
    return setmetatable({ storage = storage, entries = {}, pending = {}, changed = c_signal.new(), profile_changed = c_signal.new() }, c_config_manager)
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
    self.entries[flag] = entry
    self:restore_entry(entry)
    return entry
end

function c_config_manager:restore_entry(entry)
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

function c_config_manager:capture()
    local values = {}
    for flag, entry in self.entries do
        local is_read, value = pcall(entry.read)
        if is_read and value ~= nil then values[flag] = serialize(value) end
    end
    return values
end

function c_config_manager:capture_with_pending()
    local values = table.clone(self.pending)
    for flag, value in self:capture() do values[flag] = value end
    return values
end

function c_config_manager:apply(values)
    local flags = {}
    for flag in values do table.insert(flags, flag) end
    table.sort(flags)

    local applied = 0
    for _, flag in flags do
        local entry = self.entries[flag] or self:find_legacy(flag)
        if entry then
            local is_written, message = pcall(entry.write, deserialize(values[flag]))
            if is_written then applied += 1 else report(flag, message) end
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
    for flag, value in values do self.pending[flag] = value end
    for _, entry in self.entries do
        if self:restore_entry(entry) then restored += 1 end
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

local function cast_shadow(parent, spread, transparency)
    return create("ImageLabel", {
        Image = "rbxassetid://6014261993", ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = transparency, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(49, 49, 450, 450), SliceScale = spread / 26,
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, spread * 2, 1, spread * 2), ZIndex = 0, Parent = parent,
    })
end

local c_glow = define_class()

function c_glow.new(parent)
    local self = setmetatable({ rings = {} }, c_glow)
    for index, layer in { { 3, 0.87 }, { 6, 0.9 }, { 11, 0.92 }, { 16, 0.95 }, { 22, 0.972 } } do
        local frame = create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 0, Parent = parent })
        round(frame, 12)
        local border = outline(frame, "accent", 1)
        border.Thickness = layer[1]
        self.rings[index] = { frame = frame, border = border, transparency = layer[2] }
    end
    return self
end

function c_glow:simplify(is_reduced)
    for index, ring in self.rings do ring.frame.Visible = not is_reduced or index % 2 == 1 end
end

function c_glow:fade(is_shown)
    for _, ring in self.rings do animate(ring.border, 0.2, { Transparency = is_shown and ring.transparency or 1 }, Enum.EasingStyle.Quad) end
end

local function add_padding(parent, horizontal, vertical)
    local side, edge = UDim.new(0, horizontal), UDim.new(0, vertical)
    return create("UIPadding", { PaddingLeft = side, PaddingRight = side, PaddingTop = edge, PaddingBottom = edge, Parent = parent })
end

local function add_list(parent, direction, spacing, alignment)
    return create("UIListLayout", { FillDirection = direction, Padding = UDim.new(0, spacing), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = alignment or Enum.HorizontalAlignment.Left, Parent = parent })
end

local function watch_height(label, on_change)
    local function update() on_change(math.ceil(label.AbsoluteSize.Y / display.scale - 0.01)) end
    label:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
    update()
end

local function watch_width(label, on_change)
    local function update() on_change(math.ceil(label.AbsoluteSize.X / display.scale - 0.01)) end
    label:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
    update()
end

local function is_control(instance)
    if instance:IsA("GuiButton") or instance:IsA("TextBox") then return instance.Visible end
    return display.is_touch and instance:IsA("ScrollingFrame") and instance.Visible
end

local function find_control(area, position)
    for _, descendant in area:GetDescendants() do
        if is_control(descendant) and is_inside(descendant, position) then return descendant end
    end

    return nil
end

local c_pointer = define_class()

function c_pointer.new(janitor)
    local self = setmetatable({ drag = nil }, c_pointer)
    janitor:add(user_input_service.InputChanged:Connect(function(input) self:move(input) end))
    janitor:add(user_input_service.InputEnded:Connect(function(input) self:release(input) end))
    janitor:add(user_input_service.WindowFocusReleased:Connect(function() self:finish() end))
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
    return setmetatable({ host = host, spacing = spacing, on_resize = on_resize, slots = {}, height = 0 }, c_stack)
end

function c_stack.place(slot, position, is_animated)
    if slot.position == position and slot.drawn_height == slot.height then return end

    local is_placed = slot.position ~= nil
    slot.position = position
    slot.drawn_height = slot.height
    if slot.motion then slot.motion:Cancel() end

    local goals = { Position = pixels(slot.inset, position), Size = UDim2.new(1, -slot.inset, 0, slot.height) }
    if is_animated and is_placed then
        slot.motion = animate(slot.frame, 0.24, goals)
        return
    end

    slot.motion = nil
    slot.frame.Position = goals.Position
    slot.frame.Size = goals.Size
end

function c_stack:arrange(is_animated)
    local position = 0

    for _, slot in self.slots do
        local is_shown = c_stack.is_shown(slot)
        slot.frame.Visible = is_shown
        if is_shown then
            c_stack.place(slot, position, is_animated)
            position += slot.height + self.spacing
        end
    end

    self.height = math.max(position - self.spacing, 0)
    self.on_resize(self.height, is_animated)
end

function c_stack.belongs(slot, ancestor)
    local parent = slot.parent
    while parent and parent ~= ancestor do parent = parent.parent end
    return parent ~= nil
end

function c_stack.is_shown(slot)
    local current = slot
    while current and current.is_visible do current = current.parent end
    return current == nil
end

function c_stack:insert(slot)
    local slots, parent = self.slots, slot.parent
    local index = #slots + 1

    if parent then
        index = table.find(slots, parent) + 1
        while slots[index] and c_stack.belongs(slots[index], parent) do index += 1 end
    else
        while index > 1 and slots[index - 1].order > slot.order do index -= 1 end
    end

    table.insert(slots, index, slot)
    self:arrange(false)
end

function c_stack:add(frame, height, order, parent)
    local slot: slot_t = { frame = frame, height = height, order = parent and parent.order or order or 0, inset = parent and parent.inset + 14 or 0, parent = parent, is_visible = true }
    frame.Parent = self.host
    self:insert(slot)
    return slot
end

function c_stack:move(slot, order)
    local family = {}
    for index = #self.slots, 1, -1 do
        local candidate = self.slots[index]
        if candidate == slot or c_stack.belongs(candidate, slot) then table.insert(family, 1, table.remove(self.slots, index)) end
    end

    for _, member in family do
        member.order = order
        self:insert(member)
    end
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

function c_stack:remove(slot)
    local index = table.find(self.slots, slot)
    if not index then return end
    table.remove(self.slots, index)
    self:arrange(true)
end

local c_bind_manager = define_class()

function c_bind_manager.new(janitor)
    local self = setmetatable({ binds = {}, capture = nil, cancelled_at = 0, changed = c_signal.new(), activity = c_signal.new() }, c_bind_manager)
    janitor:add(user_input_service.InputBegan:Connect(function(input, is_processed) self:press(input, is_processed) end))
    janitor:add(user_input_service.InputEnded:Connect(function(input)
        local key = c_bind_manager.read_key(input)
        if key then self:release(key) end
    end))
    janitor:add(user_input_service.WindowFocusReleased:Connect(function() self:release_all() end))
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

function c_bind_manager:begin_capture(on_captured)
    if os.clock() - self.cancelled_at < 0.3 then return false end
    if self.capture then self.capture(false) end
    self.capture = on_captured
    return true
end

function c_bind_manager:finish_capture(input)
    local key = c_bind_manager.read_key(input)
    local is_cancelled = is_press(input) or key == Enum.KeyCode.Escape
    if not key and not is_cancelled then return end

    local capture = self.capture
    self.capture = nil
    if is_press(input) then self.cancelled_at = os.clock() end

    local is_cleared = key == Enum.KeyCode.Backspace or key == Enum.KeyCode.Delete
    capture(not is_cancelled, not is_cleared and key or nil)
end

local c_telemetry = define_class()

function c_telemetry.new(janitor)
    local self = setmetatable({ started_at = os.clock(), sampled = c_signal.new(), frames = 0, elapsed = 0, frame_rate = c_telemetry.create_series(60), latency = c_telemetry.create_series(0) }, c_telemetry)
    janitor:add(run_service.RenderStepped:Connect(function(elapsed) self:count(elapsed) end))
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
    local is_read, latency = pcall(function() return statistics_service.Network.ServerStatsItem["Data Ping"]:GetValue() end)
    if is_read and type(latency) == "number" then return latency end

    is_read, latency = pcall(function() return local_player:GetNetworkPing() * 1000 end)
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

function c_telemetry:health()
    local ratings = { c_telemetry.rate_frames(self.frame_rate.current), c_telemetry.rate_latency(self.latency.current) }
    if table.find(ratings, "danger") then return "danger" end
    return table.find(ratings, "warning") and "warning" or "success"
end

local c_list_view = define_class()

function c_list_view.new(parent, properties, row_height, create_row)
    local self = setmetatable({ row_height = row_height, create_row = create_row, rows = {}, records = {} }, c_list_view)
    properties.Parent = parent
    self.scroller = create("ScrollingFrame", properties)
    self.content = create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = self.scroller })
    self.content:GetPropertyChangedSignal("AbsolutePosition"):Connect(function() self:refresh() end)
    self.scroller:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:refresh() end)
    return self
end

function c_list_view:set_records(records)
    self.records = records
    self.scroller.CanvasPosition = Vector2.zero
    self.scroller.CanvasSize = pixels(0, #records * self.row_height)
    self:refresh()
end

function c_list_view:refresh()
    local extent = self.scroller.AbsoluteSize.Y / display.scale
    local required = math.min(math.ceil(extent / self.row_height) + 1, #self.records)
    while #self.rows < required do table.insert(self.rows, self.create_row(self.content)) end

    local scrolled = (self.scroller.AbsolutePosition.Y - self.content.AbsolutePosition.Y) / display.scale
    local first = math.max(math.floor(scrolled / self.row_height + 0.01), 0)

    for index, row in self.rows do
        local position = first + index
        local record = self.records[position]
        row.frame.Visible = record ~= nil
        row.frame.Position = pixels(0, (position - 1) * self.row_height)
        if record ~= nil then row.show(record, position) end
    end
end

local c_popup_layer = define_class()

local c_popup = define_class()

function c_popup_layer.new(screen)
    local host = create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 75, Parent = screen })
    return setmetatable({ host = host, popups = {}, dismissed_at = 0 }, c_popup_layer)
end

function c_popup_layer:open(anchor, viewport, size, on_close)
    local popup = c_popup.new(self, anchor, viewport, size, on_close)
    table.insert(self.popups, popup)
    popup:place()
    return popup
end

function c_popup_layer:close_all()
    for index = #self.popups, 1, -1 do self.popups[index]:close() end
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
    local self = setmetatable({ layer = layer, anchor = anchor, viewport = viewport, size = size, on_close = on_close, janitor = c_janitor.new(), is_open = true }, c_popup)
    local depth = #layer.popups * 2 + 1

    self.blocker = create("TextButton", { Size = UDim2.fromScale(1, 1), ZIndex = depth, Parent = layer.host })
    self.holder = create("Frame", { BackgroundTransparency = 1, Size = pixels(size.X, size.Y), ZIndex = depth + 1, Parent = layer.host })
    self.scale = create("UIScale", { Scale = display.scale, Parent = self.holder })
    if not display.is_reduced then cast_shadow(self.holder, 18, 0.45) end

    self.panel = create("TextButton", { BackgroundColor3 = "card", BackgroundTransparency = 0, Size = UDim2.fromScale(1, 1), ClipsDescendants = true, Parent = self.holder })
    round(self.panel, 9)
    outline(self.panel, "border", 0.25)

    self.janitor:add(self.blocker.InputBegan:Connect(function(input) if is_press(input) and not layer:contains(to_plane(input.Position)) then self:dismiss() end end))
    self.janitor:add(anchor:GetPropertyChangedSignal("AbsolutePosition"):Connect(function() self:follow_anchor() end))
    self:unroll()
    return self
end

function c_popup:unroll()
    if display.is_reduced then return end
    self.panel.Size = UDim2.fromScale(1, 0.72)
    self.panel.Position = pixels(0, -6)
    animate(self.panel, 0.2, { Size = UDim2.fromScale(1, 1), Position = pixels(0, 0) })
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
    if self:is_anchor_visible() then self:place() else self:close() end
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
    if is_animated then animate(self.holder, 0.2, goals) else self.holder.Size = goals.Size end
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
    while #popups > index do popups[#popups]:close() end
    table.remove(popups, index)

    self.janitor:clean()
    if self.on_close then self.on_close() end
    discard(self.blocker)
    discard(self.holder)
end

local c_tooltip = define_class()

function c_tooltip.new(screen, popups)
    local self = setmetatable({ popups = popups, target = nil }, c_tooltip)
    self.host = create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 80, Parent = screen })
    self.panel = create("Frame", { BackgroundColor3 = "card", AutomaticSize = Enum.AutomaticSize.XY, Visible = false, Parent = self.host })
    self.label = create("TextLabel", { AutomaticSize = Enum.AutomaticSize.XY, TextSize = 11, TextColor3 = "text_dim", TextWrapped = true, Parent = self.panel })
    create("UISizeConstraint", { MaxSize = Vector2.new(230, 400), Parent = self.label })
    add_padding(self.panel, 9, 6)
    round(self.panel, 7)
    outline(self.panel, "border", 0.25)
    self.scale = create("UIScale", { Scale = display.scale, Parent = self.panel })
    return self
end

function c_tooltip:attach(target, text)
    attach_hover(target, function() self:schedule(target, text) end, function() self:hide(target) end)
end

function c_tooltip:schedule(target, text)
    self.target = target
    task.delay(0.45, function()
        if self.target == target and is_displayed(target) and not self.popups:covers(target) then self:show(target, text) end
    end)
end

function c_tooltip:show(target, text)
    self.label.Text = text
    self.scale.Scale = display.scale
    self.panel.Visible = true

    local origin, limits = self.host.AbsolutePosition, self.host.AbsoluteSize
    local corner = target.AbsolutePosition - origin
    local extent = self.panel.AbsoluteSize
    local below = corner.Y + target.AbsoluteSize.Y + 4
    local vertical = below + extent.Y > limits.Y - 8 and corner.Y - extent.Y - 4 or below
    self.panel.Position = pixels(math.clamp(corner.X, 8, math.max(limits.X - extent.X - 8, 8)), vertical)
end

function c_tooltip:hide(target)
    if self.target == target then self:clear() end
end

function c_tooltip:clear()
    self.target = nil
    self.panel.Visible = false
end

local notification_kinds = {
    info = { role = "info", icon = "info" },
    success = { role = "success", icon = "circle-check" },
    warning = { role = "warning", icon = "triangle-alert" },
    error = { role = "danger", icon = "circle-x" },
}

local c_notification = define_class()

local c_notifier = define_class()

function c_notifier.new(screen)
    local self = setmetatable({ cards = {} }, c_notifier)
    self.host = create("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), Size = pixels(296, 0), ZIndex = 70, Parent = screen })
    self.scale = create("UIScale", { Scale = display.scale, Parent = self.host })
    return self
end

function c_notifier:push(options)
    if #self.cards >= 5 then self.cards[1]:close() end

    local card = c_notification.new(self, read_options(options))
    table.insert(self.cards, card)
    self:arrange()
    return card
end

function c_notifier:arrange()
    local position = 0

    for index = #self.cards, 1, -1 do
        local card = self.cards[index]
        card:move_to(-position)
        position += card.height + 10
    end
end

function c_notification.new(notifier, options)
    local kind = notification_kinds[lowercase(tostring(options.type or options.kind or "info"))] or notification_kinds.info
    local role = kind.role
    local self = setmetatable({ notifier = notifier, height = 44, is_open = true }, c_notification)

    self.frame = create("TextButton", { BackgroundColor3 = "card", BackgroundTransparency = 0.03, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(1, 40, 1, 0), Size = UDim2.new(1, 0, 0, 44), Parent = notifier.host })
    round(self.frame, 10)
    outline(self.frame, "border", 0.3)

    local badge = create("Frame", { BackgroundColor3 = role, BackgroundTransparency = 0.84, Position = pixels(12, 12), Size = pixels(28, 28), Parent = self.frame })
    round(badge, 8)
    create_icon(badge, options.icon or kind.icon, 15, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = role })

    self.title_label = create("TextLabel", { Position = pixels(52, 10), Size = UDim2.new(1, -84, 0, 16), FontFace = fonts.bold, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Parent = self.frame })
    self.content_label = create("TextLabel", { Position = pixels(52, 27), Size = UDim2.new(1, -66, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextSize = 12, TextColor3 = "text_dim", TextYAlignment = Enum.TextYAlignment.Top, Parent = self.frame })
    create_icon(self.frame, "x", 12, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), ImageColor3 = "text_muted" })

    local rail = create("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, 0), Size = UDim2.new(1, -24, 0, 2), Parent = self.frame })
    self.progress = create("Frame", { BackgroundColor3 = role, Size = UDim2.fromScale(1, 1), Parent = rail })
    round_fully(self.progress)

    self.callback = options.callback
    self.title_label.Text = brand.name
    self:update(options)
    self.frame.Activated:Connect(function() self:activate() end)
    watch_height(self.content_label, function(height) self:fit(height) end)
    self:expire_after(tonumber(options.duration) or 4)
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
    local height = math.max(content_height + 39, 52)
    if height == self.height or not self.is_open then return end
    self.height = height
    self.frame.Size = UDim2.new(1, 0, 0, height)
    self.notifier:arrange()
end

function c_notification:move_to(position)
    self.position = position
    animate(self.frame, 0.32, { Position = UDim2.new(0, 0, 1, position) })
end

function c_notification:expire_after(seconds)
    local is_timed = seconds > 0 and seconds < math.huge
    self.progress.Visible = is_timed
    if not is_timed then return end

    animate(self.progress, seconds, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
    task.delay(seconds, function() self:close() end)
end

function c_notification:close()
    if not self.is_open then return end
    self.is_open = false

    local cards = self.notifier.cards
    table.remove(cards, table.find(cards, self))
    self.notifier:arrange()

    animate(self.frame, 0.26, { Position = UDim2.new(1, 40, 1, self.position) })
    task.delay(0.26, discard, self.frame)
end

local button_styles = {
    default = { background = "field", hover = "field_hover", text = "text", icon = "text_dim", border = "border", transparency = 0.15 },
    primary = { background = "accent", hover = "accent", text = "accent_text", icon = "accent_text", border = "accent", transparency = 0.06 },
    danger = { background = "danger", hover = "danger", text = "danger", icon = "danger", border = "danger", transparency = 0.86 },
}

local function create_push_button(parent, options)
    local style = button_styles[lowercase(tostring(options.style or "default"))] or button_styles.default
    local hover_transparency = style.transparency * 0.7

    local button = create("TextButton", { BackgroundColor3 = style.background, BackgroundTransparency = style.transparency, Size = UDim2.new(1, 0, 0, 30), ClipsDescendants = true, Parent = parent })
    round(button, 7)
    local border = outline(button, style.border, 0.5)
    add_list(button, Enum.FillDirection.Horizontal, 7, Enum.HorizontalAlignment.Center)

    if options.icon then create_icon(button, options.icon, 14, { ImageColor3 = style.icon, LayoutOrder = 1 }) end
    local label = create("TextLabel", { Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = options.title, FontFace = fonts.medium, TextSize = 12, TextColor3 = style.text, LayoutOrder = 2, Parent = button })

    local function highlight(is_hovered)
        animate_color(button, 0.14, "BackgroundColor3", is_hovered and style.hover or style.background)
        animate(button, 0.14, { BackgroundTransparency = is_hovered and hover_transparency or style.transparency })
        animate(border, 0.14, { Transparency = is_hovered and 0.2 or 0.5 })
    end

    attach_hover(button, function() highlight(true) end, function() highlight(false) end)
    button.Activated:Connect(function() if options.is_enabled ~= false then options.on_activated() end end)
    return button, label
end

local function create_row_button(parent, options)
    local button = create("TextButton", { BackgroundColor3 = "field", BackgroundTransparency = 0.35, Parent = parent })
    round(button, 7)
    outline(button, "border", 0.42)

    local indent = options.icon and 32 or 10
    local icon = options.icon and create_icon(button, options.icon, 14, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0) })
    local label = create("TextLabel", { Position = pixels(indent, 0), Size = UDim2.new(1, -indent - 30, 1, 0), Text = options.title, TextSize = 12, TextColor3 = "text_dim", TextTruncate = Enum.TextTruncate.AtEnd, Parent = button })
    local chevron = create_icon(button, "chevron-right", 13, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0) })

    attach_highlight(button, 0.35, 0.18, function(is_hovered)
        local role = is_hovered and "accent" or "text_dim"
        animate_color(label, 0.18, "TextColor3", is_hovered and "text" or "text_dim")
        animate_color(chevron, 0.18, "ImageColor3", role)
        if icon then animate_color(icon, 0.18, "ImageColor3", role) end

        animate(label, 0.18, { Position = pixels(is_hovered and indent + 2 or indent, 0) })
        animate(chevron, 0.18, { Position = UDim2.new(1, is_hovered and -7 or -10, 0.5, 0) })
    end)
    button.Activated:Connect(function() options.on_activated() end)
    return button, label
end

local c_dialog = define_class()

function c_dialog.new(window, options)
    local self = setmetatable({ window = window }, c_dialog)
    self.overlay = window:open_overlay(function() self:close() end)
    self.card = create("TextButton", { BackgroundColor3 = "card", BackgroundTransparency = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 14), Size = UDim2.new(1, -48, 0, 130), Parent = self.overlay })
    create("UISizeConstraint", { MaxSize = Vector2.new(330, 400), Parent = self.card })
    round(self.card, 12)
    outline(self.card, "border", 0.2)

    create("TextLabel", { Position = pixels(18, 16), Size = UDim2.new(1, -36, 0, 18), Text = options.title, FontFace = fonts.bold, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd, Parent = self.card })
    local content = create("TextLabel", { Position = pixels(18, 40), Size = UDim2.new(1, -36, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = tostring(options.content or ""), TextWrapped = true, TextSize = 12, TextColor3 = "text_dim", TextYAlignment = Enum.TextYAlignment.Top, Parent = self.card })
    watch_height(content, function(height) self.card.Size = UDim2.new(1, -48, 0, height + 104) end)

    self:add_buttons(options.buttons or { { title = "OK", style = "primary" } })
    animate(self.card, 0.24, { Position = UDim2.fromScale(0.5, 0.5) })
    return self
end

function c_dialog:add_buttons(buttons)
    local row = create("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 18, 1, -16), Size = UDim2.new(1, -36, 0, 32), Parent = self.card })
    local share = 1 / #buttons

    for index, source in buttons do
        local button = read_options(source)
        button.on_activated = function()
            self:close()
            invoke(button.title, button.callback)
        end

        local cell = create("Frame", { BackgroundTransparency = 1, Position = UDim2.new(share * (index - 1), index == 1 and 0 or 4, 0, 0), Size = UDim2.new(share, #buttons == 1 and 0 or -4, 1, 0), Parent = row })
        create_push_button(cell, button).Size = UDim2.fromScale(1, 1)
    end
end

function c_dialog:close()
    if self.window.overlay == self.overlay then self.window:close_overlay() end
end

local c_element = define_class()

c_element.__newindex = function(object, key, value) rawset(object, to_snake_case(key), value) end

function c_element:prepare(container, kind, options)
    self.container = container
    self.window = container.window
    self.kind = kind
    self.options = options
    self.title = options.title
    self.name = options.title
    self.callback = options.callback
    self.changed = c_signal.new()
    self.is_enabled = true
    self.is_ready = false
    self.heading_height = display.is_touch and 40 or 34
    self.body_height = 0
    self.control_width = 0
    self.row = create("TextButton", {})
    self.slot = container:place(self.row, self.heading_height)
end

function c_element:add_heading(control_width)
    local is_quiet = self.container.uses_rows and self.kind ~= "Toggle"
    self.title_label = create("TextLabel", { Position = pixels(8, 0), Text = self.title, TextSize = is_quiet and 12 or 13, TextColor3 = is_quiet and "text_dim" or "text", TextTruncate = Enum.TextTruncate.AtEnd, Parent = self.row })
    self.control = create("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 0), Parent = self.row })
    self:set_control_width(control_width)
    self:set_description(self.options.description)
end

function c_element:set_control_width(width)
    self.control_width = width
    self.control.Size = pixels(width, self.heading_height)
    self.title_label.Size = UDim2.new(1, -width - (width > 0 and 26 or 16), 0, self.heading_height)
end

function c_element:add_body(height)
    self.body_height = height
    self.body = create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -16, 0, height), Parent = self.row })
    self:update_height(false)
    return self.body
end

function c_element:set_title(title)
    self.title = tostring(title)
    if self.title_label then self.title_label.Text = self.title elseif self.fills_row then self:render() end
    if self.search_entry then self.window.search:rename(self.search_entry, self.title) end
end

function c_element:set_description(description)
    local text = tostring(description or "")
    if not self.description_label then
        if text == "" then return end
        self:add_description_label()
    end

    self.description_label.Text = text
    self.description_label.Visible = text ~= ""
    self:update_height(false)
end

function c_element:description_top()
    return self.fills_row and self.heading_height or self.heading_height // 2 + 9
end

function c_element:add_description_label()
    local label = create("TextLabel", { Position = pixels(8, self:description_top()), Size = UDim2.new(1, -self.control_width - 26, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextSize = self.container.uses_rows and 10 or 11, TextColor3 = "text_muted", TextYAlignment = Enum.TextYAlignment.Top, Parent = self.row })
    self.description_label = label
    self.description_height = 14

    watch_height(label, function(height)
        self.description_height = math.max(height, 14)
        self:update_height(false)
    end)
end

function c_element:update_height(is_animated)
    local label = self.description_label
    local position = label and label.Visible and self:description_top() + 7 + self.description_height or self.heading_height
    if self.body then self.body.Position = pixels(8, position) end
    self.container.stack:set_height(self.slot, position + self.body_height, is_animated)
end

function c_element:add_highlight()
    self.highlight = create("Frame", { BackgroundColor3 = "field", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 0, Parent = self.row })
    round(self.highlight, 7)
    attach_hover(self.row, function() self:hover(true) end, function() self:hover(false) end)
end

function c_element:hover(is_hovered)
    local is_shown = is_hovered and self:can_interact()
    animate(self.highlight, 0.14, { BackgroundTransparency = is_shown and 0.4 or 1 })
end

function c_element:can_interact()
    return self.is_enabled and not self.window:is_covered(self.row)
end

function c_element:publish(keywords)
    local options = self.options
    if options.tooltip then self.window.tooltip:attach(self.row, tostring(options.tooltip)) end
    if options.visible == false then self:set_visible(false) end
    if options.disabled or options.locked then self:set_enabled(false) end
    if self.title ~= "" then self.search_entry = self.window.search:register(self, keywords) end

    if self.read then self:save_as("", function() return self:read() end, function(value) self:set(value) end) end
    self.is_ready = true
    return self
end

function c_element:save_as(suffix, read, write)
    local container, flag = self.container, self.options.flag
    if not container.is_saved or self.options.save == false then return end
    if self.title == "" and not flag then return end

    local path = container.path .. "/" .. self.title .. suffix
    local entry: entry_t = { flag = flag and tostring(flag) .. suffix or path, legacy_flag = path, read = read, write = write }
    self.entries = self.entries or {}
    table.insert(self.entries, self.window.config:register(entry))
end

function c_element:commit(value, is_silent)
    self.value = value
    self:render()
    if not is_silent then
        if self.is_ready then self:notify_change() else task.defer(function() self:notify_change() end) end
    end

    if self.is_ready and self.entries then self.window.config:touch() end
end

function c_element:notify_change()
    local value = self:get()
    invoke(self.title, self.callback, value)
    self.changed:fire(value)
end

function c_element:render()
end

function c_element:get()
    return self.value
end

function c_element:on_changed(listener)
    return self.changed:connect(function(...) invoke(self.title, listener, ...) end)
end

function c_element:set_visible(is_visible)
    self.container.stack:set_visible(self.slot, is_visible ~= false)
end

function c_element:set_enabled(is_enabled)
    self.is_enabled = is_enabled ~= false
    if not self.shade then
        self.shade = create("TextButton", { BackgroundColor3 = "card", BackgroundTransparency = 0.45, Size = UDim2.fromScale(1, 1), ZIndex = 10, Parent = self.row })
        round(self.shade, 7)
    end

    self.shade.Visible = not self.is_enabled
end

function c_element:flash()
    local flash = create("Frame", { BackgroundColor3 = "accent", BackgroundTransparency = 0.72, Size = UDim2.fromScale(1, 1), ZIndex = 9, Parent = self.row })
    round(flash, 7)
    animate(flash, 1.2, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
    task.delay(1.2, function() discard(flash) end)
end

function c_element:destroy()
    if self.nested then self.nested:clear() end

    local siblings = self.container.elements
    local index = table.find(siblings, self)
    if index then table.remove(siblings, index) end

    for _, entry in self.entries or {} do self.window.config:unregister(entry) end
    if self.search_entry then self.window.search:unregister(self.search_entry) end
    if self.bind then self.window.binds:remove(self.bind) end
    self.container.stack:remove(self.slot)
    discard(self.row)
end

local function create_field(parent, properties)
    properties.BackgroundColor3 = "field"
    properties.BackgroundTransparency = 0.1
    properties.Parent = parent

    local field = create("TextButton", properties)
    round(field, 6)
    local border = outline(field, "border", 0.45)
    attach_hover(field, function() animate(border, 0.14, { Transparency = 0.05 }) end, function() animate(border, 0.14, { Transparency = 0.45 }) end)
    return field, border
end

function c_element:fill_row(surface)
    local margin = self.container.uses_rows and 0 or 2
    self.fills_row = true
    surface.Position = pixels(8, margin)
    surface.Size = UDim2.new(1, -16, 0, self.heading_height - margin * 2)
    self:set_description(self.options.description)
    self:update_height(false)
end

function c_element:add_field()
    if self.container.uses_rows then
        self.field, self.field_border = create_field(self.row, {})
        return self:fill_row(self.field)
    end

    local is_untitled = self.title == ""
    local is_stacked = is_untitled or self.options.wide == true or utf8.len(self.title) > 15
    if is_untitled then self.heading_height = 4 end

    self:add_heading(is_stacked and 0 or 128)
    local parent = is_stacked and self:add_body(30) or self.control
    self.field, self.field_border = create_field(parent, { AnchorPoint = Vector2.new(0, is_stacked and 0 or 0.5), Position = UDim2.fromScale(0, is_stacked and 0 or 0.5), Size = UDim2.new(1, 0, 0, 26) })
end

local c_key_chip = define_class()

function c_key_chip.new(window, bind, parent, properties, is_wide)
    local self = setmetatable({ window = window, bind = bind, is_wide = is_wide == true }, c_key_chip)
    properties.Size = properties.Size or pixels(52, 22)
    self.button, self.border = create_field(parent, properties)
    self.button.TextSize = 11
    self.button.TextTruncate = Enum.TextTruncate.AtEnd

    self.button.Activated:Connect(function() self:listen() end)
    self.disconnect = bind.changed:connect(function() self:render() end)
    self:render()
    return self
end

function c_key_chip:render()
    local has_key = self.bind.key ~= nil
    self.button.Text = self.is_wide and describe_key(self.bind.key) or format_key(self.bind.key)
    animate_color(self.button, 0.14, "TextColor3", has_key and "text" or "text_muted")
    animate_color(self.border, 0.14, "Color", has_key and "accent_dim" or "border")
end

function c_key_chip:listen()
    local is_started = self.window.binds:begin_capture(function(is_confirmed, key)
        if is_confirmed then self.window.binds:update(self.bind, key, self.bind.mode) end
        if self.button.Parent then self:render() end
    end)
    if not is_started then return end

    self.button.Text = self.is_wide and "Press key..." or "..."
    animate_color(self.button, 0.14, "TextColor3", "accent")
    animate_color(self.border, 0.14, "Color", "accent")
end

local c_toggle = define_class(c_element)

c_toggle.__newindex = function(object, key, value)
    if key == "Enabled" then object:set(value) else rawset(object, to_snake_case(key), value) end
end

function c_toggle.new(container, options)
    local self = setmetatable({}, c_toggle)
    self:prepare(container, "Toggle", options)
    self.value = options.default == true

    self:add_highlight()
    self:add_heading(32)
    self.track = create("Frame", { BackgroundColor3 = "switch_off", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = pixels(32, 18), Parent = self.control })
    round_fully(self.track)
    self.knob = create("Frame", { BackgroundColor3 = "text_dim", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = pixels(12, 12), Parent = self.track })
    round_fully(self.knob)

    self:render()
    self:add_bind()
    self.row.Activated:Connect(function() if self:can_interact() then self:set(not self.value) end end)
    return self:publish("switch checkbox")
end

function c_toggle:render()
    local is_active = self.value
    self.enabled = is_active
    animate_color(self.track, 0.16, "BackgroundColor3", is_active and "accent" or "switch_off")
    animate_color(self.knob, 0.16, "BackgroundColor3", is_active and "accent_knob" or "text_dim")
    animate_color(self.title_label, 0.16, "TextColor3", is_active and "text" or "text_dim")
    animate(self.knob, 0.2, { Position = UDim2.new(0, is_active and 17 or 3, 0.5, 0) })
    if self.bind then self.window.binds.activity:fire() end
end

function c_toggle:read()
    return self.value
end

function c_toggle:set(value, is_silent)
    local is_active = value == true
    if is_active ~= self.value then self:commit(is_active, is_silent) end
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
    if options.no_bind_manager or self.title == "" then return end

    self.bind = self.window.binds:add({
        title = self.title, path = self.container.path, key = find_key(options.keybind), mode = options.key_mode == "Hold" and "Hold" or "Toggle", is_listed = true, is_managed = true,
        is_active = function() return self.value end,
        activate = function(is_active) if self.is_enabled then self:set(is_active) end end,
    })

    self.bind.changed:connect(function() self:show_bind() end)
    self:show_bind()
    self:save_as("/Key", function() return self.bind.key or "__NONE__" end, function(key) self:set_key(key) end)
    self:save_as("/Mode", function() return self.bind.mode end, function(mode) self:set_key_mode(mode) end)
    self.row.MouseButton2Click:Connect(function() self:open_bind_menu() end)
    self.row.TouchLongPress:Connect(function(_, state) if state == Enum.UserInputState.Begin then self:open_bind_menu() end end)
end

function c_toggle:show_bind()
    local options, bind = self.options, self.bind
    local is_shown = bind.key ~= nil or options.keybind ~= nil or options.allow_keybind == true
    if not self.chip and not is_shown then return end
    if not self.chip then self.chip = c_key_chip.new(self.window, bind, self.control, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -40, 0.5, 0) }) end

    self.chip.button.Visible = is_shown
    self:set_control_width(is_shown and 92 or 32)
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

    local popup = self.window.popups:open(self.control, self.container:viewport(), Vector2.new(190, 84))
    local key_row = create("Frame", { BackgroundTransparency = 1, Position = pixels(12, 10), Size = UDim2.new(1, -24, 0, 26), Parent = popup.panel })
    create("TextLabel", { Size = UDim2.new(1, -76, 1, 0), Text = "Keybind", TextSize = 12, Parent = key_row })
    local chip = c_key_chip.new(self.window, self.bind, key_row, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = pixels(70, 24) })
    popup.janitor:add(chip.disconnect)
    self:add_mode_switch(popup.panel)
end

function c_toggle:add_mode_switch(panel)
    local bind = self.bind
    local rail = create("Frame", { BackgroundColor3 = "field", BackgroundTransparency = 0.1, Position = pixels(12, 46), Size = UDim2.new(1, -24, 0, 26), Parent = panel })
    round(rail, 7)

    local marker = create("Frame", { BackgroundColor3 = "accent", BackgroundTransparency = 0.72, Size = UDim2.new(0.5, -4, 1, -4), Parent = rail })
    round(marker, 6)

    local function show_mode()
        animate(marker, 0.18, { Position = UDim2.new(bind.mode == "Hold" and 0.5 or 0, 2, 0, 2) })
    end

    for index, mode in { "Toggle", "Hold" } do
        local button = create("TextButton", { Position = UDim2.fromScale((index - 1) * 0.5, 0), Size = UDim2.fromScale(0.5, 1), Text = mode, TextSize = 11, Parent = rail })
        button.Activated:Connect(function()
            self:set_key_mode(mode)
            show_mode()
        end)
    end

    show_mode()
end

local c_button = define_class(c_element)

function c_button.new(container, options)
    local self = setmetatable({}, c_button)
    self:prepare(container, "Button", options)
    if self.title == "" then self.title = "Button" end

    local create_surface = container.uses_rows and create_row_button or create_push_button
    self.button, self.title_label = create_surface(self.row, { title = self.title, icon = options.icon, style = options.style, on_activated = function() self:press() end })
    self:fill_row(self.button)
    return self:publish("action")
end

function c_button:press()
    if not self:can_interact() then return end
    local question = self.options.confirm
    if not question then return self:fire() end

    self.window:dialog({ title = self.title, content = question == true and "Are you sure?" or tostring(question), buttons = { { title = "Cancel" }, { title = "Confirm", style = self.options.style or "primary", callback = function() self:fire() end } } })
end

function c_button:fire()
    invoke(self.title, self.callback)
    self.changed:fire()
end

local c_slider = define_class(c_element)

function c_slider.new(container, options)
    local self = setmetatable({}, c_slider)
    self:prepare(container, "Slider", options)
    self.heading_height = display.is_touch and 34 or 30
    self.minimum = tonumber(options.min or options.minimum) or 0
    self.maximum = tonumber(options.max or options.maximum) or 100
    if self.maximum <= self.minimum then self.maximum = self.minimum + 1 end

    self.suffix = tostring(options.suffix or "")
    self:choose_step()
    self.value = self:normalize(options.default or self.minimum)

    self:add_heading(74)
    self:add_bar()
    self.box = create("TextBox", { Size = UDim2.fromScale(1, 1), FontFace = fonts.medium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, Parent = self.control })
    self.box.Focused:Connect(function() self.box.Text = self:format(self.value) end)
    self.box.FocusLost:Connect(function() self:submit_text() end)
    self:render()
    return self:publish(self.suffix)
end

function c_slider:choose_step()
    local options = self.options
    local decimals = tonumber(options.decimals)
    local step = tonumber(options.step or options.increment)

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

    local snapped = self.minimum + math.round((math.clamp(number, self.minimum, self.maximum) - self.minimum) / self.step) * self.step
    return tonumber(self:format(math.min(snapped, self.maximum))) + 0
end

function c_slider:add_bar()
    local height = display.is_touch and 24 or 16
    local area = create("TextButton", { Size = UDim2.fromScale(1, 1), Parent = self:add_body(height) })
    self.rail = create("Frame", { BackgroundColor3 = "switch_off", Position = pixels(0, 4), Size = UDim2.new(1, 0, 0, 5), Parent = area })
    round_fully(self.rail)

    self.fill = create("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(0, 1), Parent = self.rail })
    round_fully(self.fill)
    create("UIGradient", { Color = "accent_gradient", Rotation = 180, Parent = self.fill })
    self.knob = create("Frame", { BackgroundColor3 = "text", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = pixels(11, 11), Parent = self.rail })
    round_fully(self.knob)
    outline(self.knob, "accent", 0).Thickness = 2

    attach_hover(area, function() animate(self.knob, 0.14, { Size = pixels(13, 13) }) end, function() animate(self.knob, 0.14, { Size = pixels(11, 11) }) end)
    area.InputBegan:Connect(function(input) if self.is_enabled and self.window:accepts_press(area, input) then self:begin_drag(input) end end)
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

    update(start)
    self.window.pointer:follow(input, update, function() if is_engaged then self:finish_drag() end end)
end

function c_slider:drag_to(position)
    local ratio = math.clamp((position.X - self.rail.AbsolutePosition.X) / math.max(self.rail.AbsoluteSize.X, 1), 0, 1)
    local value = self:normalize(self.minimum + (self.maximum - self.minimum) * ratio)
    if value ~= self.value then self:commit(value, self.options.deferred == true) end
end

function c_slider:finish_drag()
    self.container:set_scrolling(true)
    if self.options.deferred then self:notify_change() end
end

function c_slider:submit_text()
    local number = self.box.Text:gsub(",", "."):match("%-?%d*%.?%d+")
    self:set(number)
    self:render()
end

function c_slider:render()
    local ratio = (self.value - self.minimum) / (self.maximum - self.minimum)
    animate(self.fill, 0.08, { Size = UDim2.fromScale(ratio, 1) }, Enum.EasingStyle.Quad)
    animate(self.knob, 0.08, { Position = UDim2.fromScale(ratio, 0.5) }, Enum.EasingStyle.Quad)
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
    self:prepare(container, "Input", options)
    self.value = self:normalize(options.default)

    self:add_field()
    self.box = create("TextBox", { Position = pixels(9, 0), Size = UDim2.new(1, -18, 1, 0), Text = self.value, PlaceholderText = tostring(options.placeholder or self.fills_row and self.title or "Type here..."), TextSize = 12, ClearTextOnFocus = options.clear_on_focus == true, Parent = self.field })
    self.box.Focused:Connect(function() animate_color(self.field_border, 0.14, "Color", "accent") end)
    self.box.FocusLost:Connect(function(is_confirmed) self:submit(is_confirmed) end)
    self.box:GetPropertyChangedSignal("Text"):Connect(function() if options.live and self.box:IsFocused() then self:set(self.box.Text) end end)
    self.field.Activated:Connect(function() if self:can_interact() then self.box:CaptureFocus() end end)
    return self:publish(options.placeholder)
end

function c_input:normalize(value)
    local options = self.options
    local text = tostring(value == nil and "" or value)
    if options.numeric or options.numbers_only then text = text:gsub(",", "."):match("%-?%d*%.?%d*") or "" end
    if options.max_length then text = limit_text(text, options.max_length) end
    return text
end

function c_input:submit(is_confirmed)
    animate_color(self.field_border, 0.14, "Color", "border")
    local is_repeated = self:normalize(self.box.Text) == self.value
    if is_repeated and is_confirmed then self:notify_change() else self:set(self.box.Text) end
    self:render()
end

function c_input:render()
    if not self.box:IsFocused() then self.box.Text = self.value end
end

function c_input:read()
    return self.value
end

function c_input:set(value, is_silent)
    local text = self:normalize(value)
    if text ~= self.value then self:commit(text, is_silent) end
end

local c_dropdown = define_class(c_element)

function c_dropdown.new(container, options)
    local self = setmetatable({}, c_dropdown)
    self:prepare(container, "Dropdown", options)
    self.is_multiple = options.multi == true or options.multiple == true or options.multi_select == true
    self.items = type(options.items) == "table" and options.items or {}
    self.value = self:resolve(options.default)
    if self.value == nil then self.value = self:fallback() end

    self:add_field()
    self.value_label = create("TextLabel", { Position = pixels(9, 0), Size = UDim2.new(1, self.fills_row and -42 or -32, 1, 0), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = self.field })
    self:add_chevron()
    self:render()
    self.field.Activated:Connect(function() self:open() end)

    local keywords = {}
    for index = 1, math.min(#self.items, 60) do keywords[index] = tostring(self.items[index]) end
    return self:publish(table.concat(keywords, " "))
end

function c_dropdown:add_chevron()
    if not self.fills_row then
        self.chevron = create_icon(self.field, "chevron-down", 13, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -14, 0.5, 0), ImageColor3 = "text_muted" })
        return
    end

    local badge = create("Frame", { BackgroundColor3 = "accent", BackgroundTransparency = 0.82, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -7, 0.5, 0), Size = pixels(20, 20), Parent = self.field })
    round(badge, 5)
    self.chevron = create_icon(badge, "chevron-right", 13, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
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
    if not self.is_multiple then return self:find_item(source) end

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
    local placeholder = tostring(self.options.placeholder or "Select...")
    if not self.is_multiple then return self.value ~= nil and tostring(self.value) or placeholder end

    local names = {}
    for index, item in self.value do names[index] = tostring(item) end
    return #names > 0 and table.concat(names, ", ") or placeholder
end

function c_dropdown:render()
    local is_empty = self.value == nil or self.is_multiple and #self.value == 0
    local has_title = self.fills_row and self.title ~= ""
    self.value_label.Text = has_title and self.title .. " • " .. self:describe() or self:describe()
    animate_color(self.value_label, 0.14, "TextColor3", self.fills_row and "text_dim" or is_empty and "text_muted" or "text")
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
    for index, item in self.value do plain[index] = c_dropdown.to_plain(item) end
    return plain
end

function c_dropdown:set(source, is_silent)
    local value = self:resolve(source)
    local is_unknown = source ~= nil and (value == nil or self.is_multiple and #value == 0 and type(source) == "table" and next(source) ~= nil)
    self.wanted = is_unknown and source or nil
    if not is_unknown and not self:is_same(value) then self:commit(value, is_silent) end
end

function c_dropdown:refresh(items, default)
    if type(items) == "table" then self.items = items end
    if self.popup then self.popup:close() end

    local source = default
    if source == nil then source = self.wanted end
    if source == nil then source = self.value end

    local value = self:resolve(source)
    local is_found = value ~= nil and (not self.is_multiple or #value > 0)
    if is_found or default ~= nil then self.wanted = nil end
    if value == nil then value = self:resolve(self.value) end
    if value == nil then value = self:fallback() end
    if not self:is_same(value) then self:commit(value, default ~= nil) else self:render() end
end

function c_dropdown:open()
    if not self:can_interact() then return end

    local row_height = display.is_touch and 36 or 28
    local has_filter = #self.items > 8
    local top = has_filter and 38 or 5
    local width = math.max(self.field.AbsoluteSize.X / display.scale, 172)
    local size = Vector2.new(width, math.clamp(#self.items, 1, 8) * row_height + top + 5)

    self.popup = self.window.popups:open(self.field, self.container:viewport(), size, function()
        self.popup = nil
        animate(self.chevron, 0.2, { Rotation = 0 })
    end)
    animate(self.chevron, 0.2, { Rotation = self.fills_row and 90 or 180 })

    self.list = c_list_view.new(self.popup.panel, { Position = pixels(5, top), Size = UDim2.new(1, -10, 1, -top - 5) }, row_height, function(parent) return self:create_row(parent, row_height) end)
    self.empty_label = create("TextLabel", { Position = pixels(14, top), Size = UDim2.new(1, -28, 0, row_height), Text = #self.items == 0 and "The list is empty" or "Nothing found", TextSize = 12, TextColor3 = "text_muted", TextTruncate = Enum.TextTruncate.AtEnd, Parent = self.popup.panel })
    if has_filter then self:add_filter(self.popup.panel) end
    self:filter("")
end

function c_dropdown:add_filter(panel)
    local field = create("Frame", { BackgroundColor3 = "field", BackgroundTransparency = 0.1, Position = pixels(6, 6), Size = UDim2.new(1, -12, 0, 27), Parent = panel })
    round(field, 6)
    create_icon(field, "search", 12, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0), ImageColor3 = "text_muted" })

    local box = create("TextBox", { Position = pixels(27, 0), Size = UDim2.new(1, -34, 1, 0), PlaceholderText = "Search...", TextSize = 12, Parent = field })
    box:GetPropertyChangedSignal("Text"):Connect(function() self:filter(box.Text) end)
    if not display.is_touch then task.defer(function() if box.Parent then box:CaptureFocus() end end) end
end

function c_dropdown:filter(text)
    local query = lowercase(trim(text))
    local matches = {}
    for _, item in self.items do
        if query == "" or lowercase(tostring(item)):find(query, 1, true) then table.insert(matches, item) end
    end

    self.empty_label.Visible = #matches == 0
    self.list:set_records(matches)
end

function c_dropdown:create_row(parent, height)
    local frame = create("TextButton", { BackgroundColor3 = "field_hover", Size = UDim2.new(1, 0, 0, height - 2), Parent = parent })
    round(frame, 6)
    local dot = create("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0), Size = pixels(8, 8), Visible = false, Parent = frame })
    round_fully(dot)
    local label = create("TextLabel", { Size = UDim2.new(1, -36, 1, 0), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = frame })
    local mark = create_icon(frame, "check", 13, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), ImageColor3 = "accent" })
    local row = { frame = frame }

    row.show = function(item)
        local is_selected = self:is_selected(item)
        local color = type(self.options.accent) == "function" and self.options.accent(item) or nil
        row.item = item
        label.Text = tostring(item)
        label.Position = pixels(color and 24 or 9, 0)
        dot.Visible = color ~= nil
        if color then dot.BackgroundColor3 = color end
        mark.Visible = is_selected
        animate_color(label, 0, "TextColor3", is_selected and "text" or "text_dim")
    end

    attach_hover(frame, function() animate(frame, 0.12, { BackgroundTransparency = 0.45 }) end, function() animate(frame, 0.12, { BackgroundTransparency = 1 }) end)
    frame.Activated:Connect(function() self:pick(row.item) end)
    return row
end

function c_dropdown:pick(item)
    if not self.is_multiple then
        if self.popup then self.popup:close() end
        return self:set(item)
    end

    local chosen = table.clone(self.value)
    local index = table.find(chosen, item)
    if index then table.remove(chosen, index) else table.insert(chosen, item) end
    self:set(chosen)
    self.list:refresh()
end

local c_keybind = define_class(c_element)

function c_keybind.new(container, options)
    local self = setmetatable({}, c_keybind)
    self:prepare(container, "Keybind", options)
    self.is_active = options.default_active == true
    self.value = find_key(options.default or options.key)

    self:add_heading(94)
    self.bind = self.window.binds:add({
        title = self.title, path = container.path, key = self.value, mode = options.mode == "Hold" and "Hold" or "Toggle", is_listed = options.show_in_list == true, is_managed = not options.no_bind_manager,
        is_active = function() return self.is_active end,
        activate = function(is_active) self:trigger(is_active) end,
    })
    self.chip = c_key_chip.new(self.window, self.bind, self.control, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = pixels(94, 24) }, true)
    self.bind.changed:connect(function() self:key_changed() end)
    return self:publish("bind hotkey shortcut")
end

function c_keybind:trigger(is_active)
    if not self.is_enabled then return end
    self.is_active = is_active
    invoke(self.title, self.options.on_trigger, is_active)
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
    self:prepare(container, "Color", options)
    self.value = typeof(options.default) == "Color3" and options.default or theme.target.accent
    self.hue, self.saturation, self.brightness = self.value:ToHSV()

    self:add_highlight()
    self:add_heading(36)
    self.swatch = create("Frame", { BackgroundColor3 = self.value, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = pixels(34, 18), Parent = self.control })
    round(self.swatch, 6)
    outline(self.swatch, "border_light", 0.5)
    self.row.Activated:Connect(function() self:open() end)
    return self:publish("colour color picker rgb hex")
end

function c_color_picker:render()
    self.swatch.BackgroundColor3 = self.value
    if self.popup then self:render_popup() end
end

function c_color_picker:read()
    return self.value
end

function c_color_picker:set(color, is_silent)
    if type(color) == "string" then
        local is_valid, parsed = pcall(Color3.fromHex, color)
        color = is_valid and parsed or nil
    end
    if typeof(color) ~= "Color3" or color == self.value then return end

    local hue, saturation, brightness = color:ToHSV()
    if saturation > 0 and brightness > 0 then self.hue = hue end
    if brightness > 0 then self.saturation = saturation end
    self.brightness = brightness
    self:commit(color, is_silent)
end

function c_color_picker:apply_components()
    local color = Color3.fromHSV(self.hue, self.saturation, self.brightness)
    if color == self.value then return self:render() end
    self:commit(color)
end

function c_color_picker:open()
    if not self:can_interact() then return end

    self.popup = self.window.popups:open(self.swatch, self.container:viewport(), Vector2.new(216, 236), function() self.popup = nil end)
    self:add_shade_area(self.popup.panel)
    self:add_hue_rail(self.popup.panel)
    self:add_code_row(self.popup.panel)
    self:add_palette(self.popup.panel)
    self:render_popup()
end

function c_color_picker:follow(area, on_move)
    area.InputBegan:Connect(function(input)
        if not is_press(input) then return end

        local function update(position)
            local relative = (position - area.AbsolutePosition) / area.AbsoluteSize
            on_move(math.clamp(relative.X, 0, 1), math.clamp(relative.Y, 0, 1))
        end

        self.container:set_scrolling(false)
        update(to_plane(input.Position))
        self.window.pointer:follow(input, update, function() self.container:set_scrolling(true) end)
    end)
end

function c_color_picker:add_shade_area(panel)
    local area = create("TextButton", { BackgroundTransparency = 0, Position = pixels(10, 10), Size = pixels(196, 118), Parent = panel })
    round(area, 6)

    local white = create("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), Parent = area })
    round(white, 6)
    create("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = white })

    local black = create("Frame", { BackgroundColor3 = Color3.new(0, 0, 0), Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = area })
    round(black, 6)
    create("UIGradient", { Transparency = NumberSequence.new(1, 0), Rotation = 90, Parent = black })

    self.shade_area = area
    self.shade_cursor = create("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = pixels(12, 12), ZIndex = 3, Parent = area })
    round_fully(self.shade_cursor)
    outline(self.shade_cursor, Color3.new(1, 1, 1), 0).Thickness = 2

    self:follow(area, function(horizontal, vertical)
        self.saturation = horizontal
        self.brightness = 1 - vertical
        self:apply_components()
    end)
end

function c_color_picker:add_hue_rail(panel)
    local keypoints = {}
    for index = 0, 6 do keypoints[index + 1] = ColorSequenceKeypoint.new(index / 6, Color3.fromHSV(index / 6 % 1, 1, 1)) end

    local rail = create("TextButton", { BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0, Position = pixels(10, 138), Size = pixels(196, 12), Parent = panel })
    round_fully(rail)
    create("UIGradient", { Color = ColorSequence.new(keypoints), Parent = rail })

    self.hue_cursor = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = pixels(12, 12), ZIndex = 2, Parent = rail })
    round_fully(self.hue_cursor)
    outline(self.hue_cursor, Color3.new(1, 1, 1), 0).Thickness = 2

    self:follow(rail, function(horizontal)
        self.hue = math.min(horizontal, 0.999)
        self:apply_components()
    end)
end

function c_color_picker:add_code_row(panel)
    local field = create_field(panel, { Position = pixels(10, 162), Size = pixels(84, 26) })
    self.code_box = create("TextBox", { Position = pixels(9, 0), Size = UDim2.new(1, -18, 1, 0), FontFace = fonts.medium, TextSize = 12, Parent = field })
    self.code_box.FocusLost:Connect(function()
        self:set((self.code_box.Text:gsub("[^%x]", "")))
        self:render()
    end)
    self.component_label = create("TextLabel", { Position = pixels(104, 162), Size = pixels(102, 26), TextSize = 11, TextColor3 = "text_muted", TextXAlignment = Enum.TextXAlignment.Right, Parent = panel })
end

function c_color_picker:add_palette(panel)
    for index, code in { "FF3B52", "FF9F43", "FBBF24", "56E8A8", "38BDF8", "6E8BFF", "B694FF", "FFFFFF" } do
        local button = create("TextButton", { BackgroundColor3 = Color3.fromHex(code), BackgroundTransparency = 0, Position = pixels(10 + (index - 1) * 25, 202), Size = pixels(20, 20), Parent = panel })
        round_fully(button)
        button.Activated:Connect(function() self:set(code) end)
    end
end

function c_color_picker:render_popup()
    local color = self.value
    self.shade_area.BackgroundColor3 = Color3.fromHSV(self.hue, 1, 1)
    self.shade_cursor.Position = UDim2.fromScale(self.saturation, 1 - self.brightness)
    self.hue_cursor.Position = UDim2.fromScale(self.hue, 0.5)
    self.hue_cursor.BackgroundColor3 = Color3.fromHSV(self.hue, 1, 1)
    self.component_label.Text = string.format("%d, %d, %d", math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255))
    if not self.code_box:IsFocused() then self.code_box.Text = "#" .. color:ToHex():upper() end
end

local c_paragraph = define_class(c_element)

function c_paragraph.new(container, options)
    local self = setmetatable({}, c_paragraph)
    self:prepare(container, "Paragraph", options)

    local panel = create("Frame", { BackgroundColor3 = "field", BackgroundTransparency = 0.55, Position = pixels(8, 2), Size = UDim2.new(1, -16, 1, -4), Parent = self.row })
    round(panel, 7)
    self.title_label = create("TextLabel", { Position = pixels(10, 8), Size = UDim2.new(1, -20, 0, 16), Text = self.title, FontFace = fonts.bold, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = panel })
    self.content_label = create("TextLabel", { Position = pixels(10, self.title == "" and 8 or 27), Size = UDim2.new(1, -20, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextSize = 12, TextColor3 = "text_dim", TextYAlignment = Enum.TextYAlignment.Top, RichText = options.rich_text == true, Text = tostring(options.content or ""), Parent = panel })
    watch_height(self.content_label, function(height) container.stack:set_height(self.slot, height + (self.title == "" and 20 or 39), false) end)
    return self:publish(options.content)
end

function c_paragraph:set_content(content)
    self.content_label.Text = tostring(content or "")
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
    self:prepare(container, "Label", options)
    self.title_label = create("TextLabel", { Position = pixels(8, 5), Size = UDim2.new(1, -16, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextSize = 12, TextColor3 = options.color or "text_dim", Text = self.title, RichText = options.rich_text == true, Parent = self.row })
    watch_height(self.title_label, function(height) container.stack:set_height(self.slot, math.max(height, 14) + 10, false) end)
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
    local caption = options.title
    options.title = ""
    self:prepare(container, "Divider", options)

    local has_caption = caption ~= ""
    container.stack:set_height(self.slot, has_caption and 24 or 11, false)

    local line = create("Frame", { BackgroundColor3 = "border", BackgroundTransparency = 0.4, Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.new(1, -16, 0, 1), Parent = self.row })
    if has_caption then self:add_caption(caption, line) end
    return self:publish()
end

function c_divider:add_caption(caption, line)
    local label = create("TextLabel", { Position = pixels(8, 0), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = uppercase(caption), FontFace = fonts.bold, TextSize = 10, TextColor3 = "text_muted", Parent = self.row })
    watch_width(label, function(width)
        line.Position = UDim2.new(0, width + 18, 0.5, 0)
        line.Size = UDim2.new(1, -width - 26, 0, 1)
    end)
end

local element_classes = { toggle = c_toggle, slider = c_slider, dropdown = c_dropdown, color_picker = c_color_picker, button = c_button, input = c_input, keybind = c_keybind, paragraph = c_paragraph, label = c_label, divider = c_divider }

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

function c_container:place(frame, height)
    return self.stack:add(frame, height)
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
    for index = #self.elements, 1, -1 do self.elements[index]:destroy() end
end

local c_nested = define_class(c_container)

function c_nested.new(toggle)
    local parent = toggle.container
    return setmetatable({ tab = parent.tab, window = parent.window, path = parent.path, is_saved = parent.is_saved, uses_rows = parent.uses_rows, stack = parent.stack, slot = toggle.slot, parent = parent, elements = {} }, c_nested)
end

function c_nested:place(frame, height)
    return self.stack:add(frame, height, nil, self.slot)
end

function c_nested:expand(is_expanded)
    if self.parent.expand then self.parent:expand(is_expanded) end
end

for name in element_classes do
    c_toggle["create_" .. name] = function(self, ...)
        self.nested = self.nested or c_nested.new(self)
        return self.nested["create_" .. name](self.nested, ...)
    end
end

c_toggle.create_option_toggle = c_toggle.create_toggle

local function create_card(parent)
    local card = create("Frame", { BackgroundColor3 = "card", BackgroundTransparency = 0.28, ClipsDescendants = true, Parent = parent })
    round(card, 10)
    outline_with_glint(card, 0.52)
    return card
end

local c_section = define_class(c_container)

function c_section.new(tab, options, side)
    local title = options.title ~= "" and options.title or "Section"
    local self = setmetatable({ tab = tab, window = tab.window, title = title, name = title, path = tab.title .. "/" .. title, is_saved = tab.is_saved and options.save ~= false, is_expanded = options.expanded ~= false, uses_rows = lowercase(tostring(options.element_style)) == "row", elements = {} }, c_section)
    self.column = lowercase(tostring(side)) == "right" and not tab.is_single_column and tab.right or tab.left

    self.card = create_card()
    self.slot = self.column.stack:add(self.card, 44, options.layout_order)
    self:add_header(options.icon)
    self.margin = self.uses_rows and 6 or 0
    self.host = create("Frame", { BackgroundTransparency = 1, Position = pixels(4, 36 + self.margin), Size = UDim2.new(1, -8, 1, -36 - self.margin), Parent = self.card })
    self.stack = c_stack.new(self.host, self.uses_rows and 8 or 2, function(_, is_animated) self:resize(is_animated) end)
    self:resize(false)
    return self
end

function c_section:add_header(icon)
    local header = create("TextButton", { Size = UDim2.new(1, 0, 0, 36), Parent = self.card })
    if icon then create_icon(header, icon, 14, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), ImageColor3 = "accent" }) end

    self.title_label = create("TextLabel", { Position = pixels(icon and 34 or 12, 0), Size = UDim2.new(1, -60, 1, 0), Text = self.title, FontFace = fonts.bold, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Parent = header })
    self.chevron = create_icon(header, "chevron-down", 13, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -18, 0.5, 0), ImageColor3 = "text_muted", Rotation = self.is_expanded and 0 or -90 })
    header.Activated:Connect(function() if not self.window:is_covered(header) then self:expand() end end)
end

function c_section:resize(is_animated)
    local is_empty = not self.stack or self.stack.height == 0
    local height = self.is_expanded and not is_empty and self.stack.height + self.margin * 2 + 42 or 36
    self.column.stack:set_height(self.slot, height, is_animated)
end

function c_section:expand(is_expanded)
    if is_expanded == nil then is_expanded = not self.is_expanded end
    self.is_expanded = is_expanded
    animate(self.chevron, 0.24, { Rotation = is_expanded and 0 or -90 })
    self:resize(true)
end

function c_section:set_title(title)
    self.title_label.Text = tostring(title)
end

function c_section:set_visible(is_visible)
    self.column.stack:set_visible(self.slot, is_visible ~= false)
end

function c_section:get_host()
    return self.host
end

function c_section:destroy()
    self:clear()
    self.column.stack:remove(self.slot)
    discard(self.card)

    local tab = self.tab
    table.remove(tab.sections, table.find(tab.sections, self))
    if tab.default_section == self then tab.default_section = nil end
end

local c_tab = define_class(c_container)

function c_tab.new(window, group, options)
    local title = options.title ~= "" and options.title or "Tab"
    local self = setmetatable({ window = window, group = group, title = title, name = title, path = title, is_saved = options.save ~= false, is_single_column = options.single_column == true or options.scrollable == true, is_active = false, sections = {} }, c_tab)
    self.tab = self
    self.page = create("ScrollingFrame", { Size = UDim2.fromScale(1, 1), Visible = false, Parent = window.pages })
    self.left = self:add_column()
    self.right = self:add_column()
    self:add_button(options.icon or "circle-dot")
    self.slot = group.stack:add(self.button, display.is_touch and 38 or 34, options.layout_order or #window.tabs + 1)
    self.search_entry = window.search:register_tab(self)
    self:arrange()
    return self
end

function c_tab:add_column()
    local frame = create("Frame", { BackgroundTransparency = 1, Parent = self.page })
    local column = { frame = frame }
    column.stack = c_stack.new(frame, 12, function() self:arrange() end)
    return column
end

function c_tab:arrange()
    if not self.right then return end

    local left, right = self.left.stack.height, self.right.stack.height
    local is_split = right > 0 and not self.is_single_column and not self.window.is_compact
    local width, margin = is_split and 0.5 or 1, is_split and -20 or -28
    local below = left > 0 and left + 26 or 14

    self.left.frame.Position = pixels(14, 14)
    self.left.frame.Size = UDim2.new(width, margin, 0, left)
    self.right.frame.Position = is_split and UDim2.new(0.5, 6, 0, 14) or pixels(14, below)
    self.right.frame.Size = UDim2.new(width, margin, 0, right)
    self.page.CanvasSize = pixels(0, is_split and math.max(left, right) + 28 or below + right + 14)
end

function c_tab:add_button(icon)
    self.button = create("TextButton", { BackgroundColor3 = "accent" })
    round(self.button, 8)
    self.marker = create("Frame", { BackgroundColor3 = "accent", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = pixels(3, 0), Parent = self.button })
    round_fully(self.marker)
    self.icon = create_icon(self.button, icon, 16, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 20, 0.5, 0), ImageColor3 = "text_muted" })
    self.label = create("TextLabel", { Position = pixels(38, 0), Size = UDim2.new(1, -44, 1, 0), Text = self.title, FontFace = fonts.medium, TextColor3 = "text_dim", TextTruncate = Enum.TextTruncate.AtEnd, Parent = self.button })

    attach_hover(self.button, function() self:hover(true) end, function() self:hover(false) end)
    self.button.Activated:Connect(function() self.window:select_tab(self) end)
end

function c_tab:hover(is_hovered)
    if self.is_active then return end
    animate(self.button, 0.14, { BackgroundTransparency = is_hovered and 0.93 or 1 })
    animate_color(self.label, 0.14, "TextColor3", is_hovered and "text" or "text_dim")
end

function c_tab:set_active(is_active)
    self.is_active = is_active
    self.page.Visible = is_active
    animate(self.button, 0.2, { BackgroundTransparency = is_active and 0.86 or 1 })
    animate(self.marker, 0.24, { Size = pixels(3, is_active and 16 or 0) })
    animate_color(self.icon, 0.2, "ImageColor3", is_active and "accent" or "text_muted")
    animate_color(self.label, 0.2, "TextColor3", is_active and "text" or "text_dim")
    if not is_active then return end

    self.page.Position = pixels(0, 10)
    animate(self.page, 0.28, { Position = pixels(0, 0) })
end

function c_tab:is_shown()
    return self.is_active and self.window.is_open and not self.window.is_minimized
end

function c_tab:select()
    self.window:select_tab(self)
end

function c_tab:create_section(options, side)
    local normalized = read_options(options)
    local section = c_section.new(self, normalized, normalized.side or side)
    table.insert(self.sections, section)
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
    return self:get_default_section()
end

function c_tab:clear()
    for index = #self.sections, 1, -1 do self.sections[index]:destroy() end
end

function c_tab:destroy()
    self:clear()
    self.group.stack:remove(self.slot)
    self.window:forget_tab(self)
    discard(self.button)
    discard(self.page)
end

function c_tab:add_card(height, side)
    local card = create_card()
    local column = side == "Right" and self.right or self.left
    return card, column.stack:add(card, height), column.stack
end

function c_tab:scroll_to(target)
    local page = self.page
    local started_at = os.clock()
    if self.glide then self.glide:Disconnect() end

    self.glide = run_service.Heartbeat:Connect(function(elapsed)
        local distance = target.AbsolutePosition.Y - page.AbsolutePosition.Y - page.AbsoluteSize.Y * 0.3
        page.CanvasPosition += Vector2.new(0, distance * math.min(elapsed * 14, 1))
        if math.abs(distance) < 1 or os.clock() - started_at > 0.7 or not self.is_active then self.glide:Disconnect() end
    end)
end

local c_group = define_class()

function c_group.new(window, options)
    local self = setmetatable({ window = window, title = options.title, name = options.title, is_expanded = options.expanded ~= false }, c_group)
    self.frame = create("Frame", { BackgroundTransparency = 1, ClipsDescendants = true })
    self.host = create("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = self.frame })
    self.line = create("Frame", { BackgroundColor3 = "border", BackgroundTransparency = 0.3, Position = pixels(10, 5), Size = UDim2.new(1, -20, 0, 1), Parent = self.frame })
    if self.title ~= "" then self:add_caption() end

    self.slot = window.sidebar_stack:add(self.frame, 0, options.layout_order)
    self.stack = c_stack.new(self.host, 3, function(_, is_animated) self:resize(is_animated) end)
    self:resize(false)
    return self
end

function c_group:add_caption()
    self.caption = create("TextButton", { Size = UDim2.new(1, 0, 0, 24), Parent = self.frame })
    self.caption_label = create("TextLabel", { Position = pixels(8, 0), Size = UDim2.new(1, -30, 1, 0), Text = uppercase(self.title), FontFace = fonts.bold, TextSize = 10, TextColor3 = "text_muted", TextTruncate = Enum.TextTruncate.AtEnd, Parent = self.caption })
    self.chevron = create_icon(self.caption, "chevron-down", 11, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -13, 0.5, 0), ImageColor3 = "text_muted", Rotation = self.is_expanded and 0 or -90 })
    self.caption.Activated:Connect(function() self:expand() end)
end

function c_group:resize(is_animated)
    if not self.stack then return end

    local has_caption = self.caption ~= nil and not self.window.is_compact
    local caption_height = has_caption and 26 or 12
    self.line.Visible = not has_caption
    if self.caption then self.caption.Visible = has_caption end

    self.host.Position = pixels(0, caption_height)
    self.window.sidebar_stack:set_visible(self.slot, self.stack.height > 0)
    self.window.sidebar_stack:set_height(self.slot, caption_height + (self.is_expanded and self.stack.height or 0), is_animated)
end

function c_group:expand(is_expanded)
    if is_expanded == nil then is_expanded = not self.is_expanded end
    self.is_expanded = is_expanded
    if self.chevron then animate(self.chevron, 0.24, { Rotation = is_expanded and 0 or -90 }) end
    self:resize(true)
end

function c_group:set_layout_order(order)
    if type(order) == "number" then self.window.sidebar_stack:move(self.slot, order) end
end

local c_search = define_class()

function c_search.new(window)
    return setmetatable({ window = window, entries = {}, matches = {}, selected = 1 }, c_search)
end

function c_search:insert(entry)
    entry.order = #self.entries + 1
    self:rename(entry, entry.title)
    table.insert(self.entries, entry)
    return entry
end

function c_search:register(element, keywords)
    local container = element.container
    return self:insert({ title = element.title, path = container.path:gsub("/", "  ›  "), kind = element.kind, tab = container.tab, container = container, target = element.row, element = element, details = tostring(element.options.description or "") .. " " .. tostring(keywords or "") })
end

function c_search:register_tab(tab)
    return self:insert({ title = tab.title, path = tab.group.title ~= "" and tab.group.title or "Tab", kind = "Tab", tab = tab, target = tab.button, details = "tab page" })
end

function c_search:rename(entry, title)
    entry.title = title
    entry.key = lowercase(title)
    entry.haystack = lowercase(table.concat({ title, entry.path, entry.kind, entry.details }, " "))
end

function c_search:unregister(entry)
    local index = table.find(self.entries, entry)
    if index then table.remove(self.entries, index) end
end

function c_search.score(entry, query, terms)
    local total = entry.kind == "Tab" and 5 or 0
    for _, term in terms do
        if not entry.haystack:find(term, 1, true) then return nil end
        if entry.key:find(term, 1, true) then total += 10 end
    end

    local position = entry.key:find(query, 1, true)
    if position then total += position == 1 and 60 or 30 end
    return total
end

function c_search:find(text)
    local query = lowercase(trim(text))
    local terms = query:split(" ")
    local matches = {}

    for _, entry in self.entries do
        local score = c_search.score(entry, query, terms)
        if score and (query ~= "" or entry.kind == "Tab") then table.insert(matches, { entry = entry, score = score }) end
    end

    table.sort(matches, function(left, right)
        if left.score ~= right.score then return left.score > right.score end
        return left.entry.order < right.entry.order
    end)
    return matches
end

function c_search:open()
    if self.overlay or not self.window.is_open or self.window.is_minimized then return end

    self.overlay = self.window:open_overlay(function() self:close() end)
    self.card = create("TextButton", { BackgroundColor3 = "card", BackgroundTransparency = 0, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 58), Size = UDim2.new(1, -40, 0, 46), ClipsDescendants = true, Parent = self.overlay })
    create("UISizeConstraint", { MaxSize = Vector2.new(440, 400), Parent = self.card })
    round(self.card, 12)
    outline(self.card, "border_light", 0.35)
    create_icon(self.card, "search", 16, { AnchorPoint = Vector2.new(0.5, 0.5), Position = pixels(23, 23), ImageColor3 = "accent" })

    self.box = create("TextBox", { Position = pixels(42, 0), Size = UDim2.new(1, -54, 0, 46), PlaceholderText = "Search functions and tabs...", TextSize = 14, Parent = self.card })
    create("Frame", { BackgroundColor3 = "border", BackgroundTransparency = 0.4, Position = pixels(0, 46), Size = UDim2.new(1, 0, 0, 1), Parent = self.card })
    self.empty_label = create("TextLabel", { Position = pixels(0, 47), Size = UDim2.new(1, 0, 0, 52), Text = "Nothing found", TextSize = 12, TextColor3 = "text_muted", TextXAlignment = Enum.TextXAlignment.Center, Visible = false, Parent = self.card })
    self.list = c_list_view.new(self.card, { Position = pixels(6, 52), Size = UDim2.new(1, -12, 1, -58) }, 44, function(parent) return self:create_row(parent) end)

    self.box:GetPropertyChangedSignal("Text"):Connect(function() self:update() end)
    self.box.FocusLost:Connect(function(is_submitted) if is_submitted then self:jump(self.matches[self.selected]) end end)
    self.navigation = user_input_service.InputBegan:Connect(function(input) self:navigate(input.KeyCode) end)
    self:update()
    task.defer(function() if self.overlay then self.box:CaptureFocus() end end)
end

function c_search:update()
    self.selected = 1
    self.matches = self:find(self.box.Text)

    local shown = math.min(#self.matches, 6)
    self.empty_label.Visible = shown == 0
    self.card.Size = UDim2.new(1, -40, 0, shown > 0 and shown * 44 + 58 or 99)
    self.list:set_records(self.matches)
end

function c_search:navigate(key)
    if key == Enum.KeyCode.Escape then return self:close() end
    if key ~= Enum.KeyCode.Down and key ~= Enum.KeyCode.Up then return end

    self.selected = math.clamp(self.selected + (key == Enum.KeyCode.Down and 1 or -1), 1, math.max(#self.matches, 1))
    self.list.scroller.CanvasPosition = Vector2.new(0, math.max(self.selected - 6, 0) * 44 * display.scale)
    self.list:refresh()
end

function c_search:create_row(parent)
    local frame = create("TextButton", { BackgroundColor3 = "field_hover", Size = UDim2.new(1, 0, 0, 42), Parent = parent })
    round(frame, 8)
    local title = create("TextLabel", { Position = pixels(12, 5), Size = UDim2.new(1, -90, 0, 17), FontFace = fonts.medium, TextTruncate = Enum.TextTruncate.AtEnd, Parent = frame })
    local path = create("TextLabel", { Position = pixels(12, 21), Size = UDim2.new(1, -90, 0, 15), TextSize = 11, TextColor3 = "text_muted", TextTruncate = Enum.TextTruncate.AtEnd, Parent = frame })
    local kind = create("TextLabel", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = pixels(66, 18), TextSize = 11, TextColor3 = "accent", TextXAlignment = Enum.TextXAlignment.Right, Parent = frame })
    local row = { frame = frame }

    row.show = function(match, position)
        row.match = match
        row.position = position
        title.Text = match.entry.title
        path.Text = match.entry.path
        kind.Text = match.entry.kind
        frame.BackgroundTransparency = position == self.selected and 0.4 or 1
    end

    attach_hover(frame, function()
        self.selected = row.position
        self.list:refresh()
    end, function() end)
    frame.Activated:Connect(function() self:jump(row.match) end)
    return row
end

function c_search:close()
    if not self.overlay then return end
    self.navigation:Disconnect()
    self.overlay = nil
    self.window:close_overlay()
end

function c_search:jump(match)
    if not match then return end

    self:close()
    local entry = match.entry
    entry.tab.group:expand(true)
    entry.tab:select()
    if not entry.element then return end

    if entry.container.expand then entry.container:expand(true) end
    entry.tab:scroll_to(entry.target)
    entry.element:flash()
end

local c_settings = define_class()

function c_settings.new(on_change)
    return setmetatable({ records = {}, names = {}, on_change = on_change }, c_settings)
end

function c_settings:define(name, profile_key, default, normalize, apply)
    local value = normalize(default)
    self.records[name] = { profile_key = profile_key, default = value, value = value, normalize = normalize, apply = apply, changed = c_signal.new() }
    table.insert(self.names, name)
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
    if element.entries then self:set(name, element:get()) else element:set(self:get(name), true) end
    self.records[name].changed:connect(function(value) element:set(value, true) end)
    element.changed:connect(function(value) self:set(name, value) end)
    return element
end

function c_settings:capture()
    local data = {}
    for _, record in self.records do
        if record.profile_key then data[record.profile_key] = serialize(record.value) end
    end
    return data
end

function c_settings:restore(data)
    for _, name in self.names do
        local profile_key = self.records[name].profile_key
        local saved = profile_key and data[profile_key]
        if saved ~= nil then self:set(name, deserialize(saved)) end
    end
end

function c_settings:reset()
    for _, name in self.names do self:set(name, self.records[name].default) end
end

local function as_boolean(value)
    return value == true
end

local function as_number(minimum, maximum, decimals)
    local factor = 10 ^ (decimals or 0)
    return function(value)
        local number = tonumber(value)
        if not number or number ~= number then return nil end
        return math.round(math.clamp(number, minimum, maximum) * factor) / factor
    end
end

local function as_key(value)
    return find_key(value) or "__NONE__"
end

local function is_weak_device()
    if display.is_touch then return true end

    local is_read, level = pcall(function() return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value end)
    return is_read and level > 0 and level <= 4
end

local function read_size(source)
    if typeof(source) == "Vector2" then return source.X, source.Y end
    if type(source) ~= "table" then return 780, 520 end
    return tonumber(source[1] or source.X or source.Width) or 780, tonumber(source[2] or source.Y or source.Height) or 520
end

local function create_icon_button(parent, icon, size, on_activated, role)
    local button = create("TextButton", { BackgroundColor3 = role or "field_hover", Size = pixels(size, size), Parent = parent })
    round(button, 7)
    local image = create_icon(button, icon, 15, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })

    attach_hover(button, function()
        animate(button, 0.14, { BackgroundTransparency = role and 0.25 or 0.35 })
        animate_color(image, 0.14, "ImageColor3", "text")
    end, function()
        animate(button, 0.14, { BackgroundTransparency = 1 })
        animate_color(image, 0.14, "ImageColor3", "text_dim")
    end)
    button.Activated:Connect(on_activated)
    return button, image
end

local function find_logo(source)
    if source then return icon_library.find(source) or "" end

    for _, name in { "Monterey/logo.png", "Monterey/logo.jpg", "Monterey/logo.jpeg" } do
        local is_found, asset = pcall(function() return environment.is_file(name) and environment.custom_asset(name) end)
        if is_found and asset then return asset end
    end
    return "rbxassetid://134913889668944"
end

local function create_logo(parent, options, size, radius)
    local badge = create("Frame", { BackgroundColor3 = "accent", BackgroundTransparency = 0.72, Size = pixels(size, size), Parent = parent })
    create("TextLabel", { Size = UDim2.fromScale(1, 1), Text = tostring(options.logo_text or brand.monogram), FontFace = fonts.bold, TextSize = size * 0.5, TextXAlignment = Enum.TextXAlignment.Center, Parent = badge })

    local image = create("ImageLabel", { Image = find_logo(options.logo_image), Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, ZIndex = 2, Parent = badge })
    for _, surface in { badge, image } do
        if radius then round(surface, radius) else round_fully(surface) end
    end
    return badge
end

local function load_portrait(image, kind)
    image.Image = string.format("rbxthumb://type=%s&id=%d&w=150&h=150", kind, local_player.UserId)
end

local c_floating = define_class()

function c_floating.new(window, profile_key, size, ratio, is_topmost)
    local self = setmetatable({ window = window, profile_key = profile_key, ratio = ratio, default_ratio = ratio, is_topmost = is_topmost == true, is_wanted = false, was_dragged = false }, c_floating)
    self.frame = create("TextButton", { BackgroundColor3 = "card", BackgroundTransparency = 0.06, Size = pixels(size.X, size.Y), Visible = false, ZIndex = is_topmost and 50 or 5, Parent = window.screen })
    window:add_scale(self.frame)
    self.frame.InputBegan:Connect(function(input) if is_press(input) and not self:is_covered(to_plane(input.Position)) then self:grab(input) end end)
    table.insert(window.floatings, self)
    return self
end

function c_floating:is_covered(position)
    local window = self.window
    if window.popups:covers(self.frame) then return true end
    return not self.is_topmost and window.holder.Visible and is_inside(window.shell, position)
end

function c_floating:free_space()
    local space = self.window.screen.AbsoluteSize - self.frame.AbsoluteSize
    return Vector2.new(math.max(space.X, 1), math.max(space.Y, 1))
end

function c_floating:place()
    local space = self:free_space()
    self.frame.Position = pixels(math.round(self.ratio.X * space.X), math.round(self.ratio.Y * space.Y))
end

function c_floating:grab(input)
    local start = to_plane(input.Position)
    local origin = self.ratio * self:free_space()
    self.was_dragged = false

    self.window.pointer:follow(input, function(position)
        if (position - start).Magnitude > 5 then self.was_dragged = true end
        if not self.was_dragged then return end

        local ratio = (origin + position - start) / self:free_space()
        self.ratio = Vector2.new(math.clamp(ratio.X, 0, 1), math.clamp(ratio.Y, 0, 1))
        self:place()
    end, function() self.window:touch() end)
end

function c_floating:resize(width, height)
    self.frame.Size = pixels(width, height)
    self:place()
end

function c_floating:show(is_wanted)
    self.is_wanted = is_wanted
    self.frame.Visible = is_wanted and self.window.is_ready
    self:place()
end

local c_window = define_class()

function c_window.new(library, options)
    local self = setmetatable({ library = library, options = options, janitor = c_janitor.new(), tabs = {}, groups = {}, floatings = {}, scales = {}, is_open = false, is_ready = false, is_minimized = false, is_maximized = false, is_centered = true, is_compact = false, is_alive = true, visibility = 0 }, c_window)
    self.title = options.title ~= "" and options.title or brand.name
    self.auto_save = options.remember_profile ~= false
    self.storage = c_storage.new("Monterey")
    self.config = c_config_manager.new(self.storage)
    self.config.profile_changed:connect(function() self:touch() end)
    self.binds = c_bind_manager.new(self.janitor)
    self.pointer = c_pointer.new(self.janitor)
    self.telemetry = c_telemetry.new(self.janitor)
    self.search = c_search.new(self)
    self.keybind_listeners = c_signal.new()
    self.privacy_changed = c_signal.new()

    self:define_settings()
    self:mount()
    self.popups = c_popup_layer.new(self.screen)
    self.tooltip = c_tooltip.new(self.screen, self.popups)
    self.notifier = c_notifier.new(self.screen)
    table.insert(self.scales, self.tooltip.scale)
    table.insert(self.scales, self.notifier.scale)

    self:build_shell()
    self:build_sidebar()
    self:build_top_bar()
    self:build_watermark()
    self:build_keybind_list()
    self:build_launcher()
    self:apply_all()
    return self
end

function c_window:define_settings()
    local options = self.options
    local width, height = read_size(options.size)
    local settings = c_settings.new(function() self:touch() end)
    self.settings = settings

    local is_automatic = options.performance_mode == nil or options.performance_mode == "auto"
    local is_reduced = options.performance_mode == true or is_automatic and is_weak_device()
    local function repaint() self:repaint() end
    local function relayout() self:layout(false) end

    settings:define("theme", "Theme", theme_presets[options.theme] and options.theme or "Violet", function(name) return theme_presets[name] and name or nil end, function(name)
        settings:set("accent", theme_presets[name].accent)
        repaint()
    end)
    settings:define("accent", "Accent", theme_presets[settings:get("theme")].accent, function(color) return typeof(color) == "Color3" and color or nil end, repaint)
    settings:define("transparency", "Transparency", (tonumber(options.transparency) or 0.12) * 100, as_number(5, 78), function() self:apply_transparency() end)
    settings:define("corner_radius", "CornerRadius", options.corner_radius or 12, as_number(4, 22), theme.set_corner_radius)
    settings:define("scale", "UIScale", options.ui_scale or options.scale or 1, as_number(0.7, 1.35, 2), function() self:apply_scale() end)
    settings:define("width", "Width", width, as_number(320, 4096), relayout)
    settings:define("height", "Height", height, as_number(240, 4096), relayout)
    settings:define("is_reduced", "PerformanceMode", is_reduced, as_boolean, function() self:apply_effects() end)
    settings:define("statistics", "HeaderStats", options.show_stats_in_header ~= false, as_boolean, function() self:arrange_top_bar() end)
    settings:define("watermark", "Watermark", options.show_watermark ~= false, as_boolean, function(is_shown) self.watermark:show(is_shown) end)
    settings:define("watermark_name", "WatermarkName", options.show_watermark_name ~= false, as_boolean, function() self:update_watermark() end)
    settings:define("keybind_list", nil, options.show_keybinds == true, as_boolean, function(is_shown)
        self:update_keybind_list()
        self.keybind_listeners:fire(is_shown)
    end)
    settings:define("toggle_key", "ToggleKey", options.toggle_key or "RightShift", as_key, function(key) self:apply_toggle_key(key) end)
    settings:define("hide_name", "HideName", false, as_boolean, function() self:apply_privacy() end)
    settings:define("hide_avatar", "HideAvatar", false, as_boolean, function() self:apply_privacy() end)

    display.scale = settings:get("scale")
    display.corner_radius = settings:get("corner_radius")
    display.is_reduced = settings:get("is_reduced")
    theme.target = theme.compose(theme_presets[settings:get("theme")], settings:get("accent"))
    theme.paint(theme.target)

    self.toggle_bind = self.binds:add({ title = "Menu", path = "Interface", key = find_key(settings:get("toggle_key")), mode = "Toggle", is_listed = false, is_managed = false, is_active = function() return self.is_open end, activate = function() self:toggle() end })
end

function c_window:mount()
    self.screen = create("ScreenGui", { Name = http_service:GenerateGUID(false), ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 100, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
    if environment.protect_interface then pcall(environment.protect_interface, self.screen) end

    local hosts = { function() return environment.hidden_interface() end, function() return game:GetService("CoreGui") end, function() return local_player:WaitForChild("PlayerGui") end }
    for _, find_host in hosts do
        if pcall(function() self.screen.Parent = find_host() end) and self.screen.Parent then break end
    end

    self.screen.Destroying:Connect(function() self:destroy() end)
    self.janitor:add(self.screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:layout(false) end))
end

function c_window:add_scale(parent)
    local scale = create("UIScale", { Scale = display.scale, Parent = parent })
    table.insert(self.scales, scale)
    return scale
end

function c_window:build_shell()
    self.holder = create("Frame", { BackgroundTransparency = 1, Visible = false, ZIndex = 10, Parent = self.screen })
    self:add_scale(self.holder)
    self.glow = c_glow.new(self.holder)
    self.veil = create("CanvasGroup", { BackgroundTransparency = 1, Position = pixels(-2, -2), Size = UDim2.new(1, 4, 1, 4), ZIndex = 2, Parent = self.holder })
    add_padding(self.veil, 2, 2)

    self.shell = create("TextButton", { BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), Modal = true, ZIndex = 2, Parent = self.holder })
    round(self.shell, 12)
    create("UIGradient", { Color = "window_gradient", Rotation = 90, Parent = self.shell })
    self.border = outline(self.shell, Color3.new(1, 1, 1), 0.35)
    self.border_gradient = create("UIGradient", { Color = "outline_gradient", Rotation = 35, Parent = self.border })
    self.shell.InputBegan:Connect(function(input) if self:accepts_press(self.shell, input) then self:grab(input) end end)

    self.sidebar = create("Frame", { BackgroundTransparency = 1, ClipsDescendants = true, Parent = self.shell })
    self.content = create("Frame", { BackgroundTransparency = 1, ClipsDescendants = true, Parent = self.shell })
    self.pages = create("Frame", { BackgroundTransparency = 1, Position = pixels(0, 48), Size = UDim2.new(1, 0, 1, -48), ClipsDescendants = true, Parent = self.content })
    self:build_resize_grip()
end

function c_window:build_resize_grip()
    local extent = display.is_touch and 28 or 20
    self.grip = create("TextButton", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -2, 1, -2), Size = pixels(extent, extent), ZIndex = 20, Parent = self.shell })
    local image = create_icon(self.grip, "move-diagonal-2", 12, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -4), ImageColor3 = "text_muted", ImageTransparency = 0.35 })
    attach_hover(self.grip, function() animate_color(image, 0.14, "ImageColor3", "accent") end, function() animate_color(image, 0.14, "ImageColor3", "text_muted") end)

    self.grip.InputBegan:Connect(function(input)
        if self.is_maximized or not self:accepts_press(self.grip, input) then return end

        local start = to_plane(input.Position)
        local origin = self.size
        self.is_centered = false
        self.pointer:follow(input, function(position)
            local wanted = origin + (position - start) / display.scale
            local limits = (self.screen.AbsoluteSize - self.position) / display.scale
            self.settings:set("width", math.min(wanted.X, limits.X))
            self.settings:set("height", math.min(wanted.Y, limits.Y))
        end)
    end)
end

function c_window:build_sidebar()
    local surface = create("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.new(1, 30, 1, 0), Parent = self.sidebar })
    round(surface, 12)
    create("UIGradient", { Color = "sidebar_gradient", Rotation = 90, Parent = surface })
    self.sidebar_surface = surface
    create("Frame", { BackgroundColor3 = "border", BackgroundTransparency = 0.5, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 1, 1, 0), ZIndex = 3, Parent = self.sidebar })

    self.logo = create_logo(self.sidebar, self.options, 28, 8)
    self.logo.Position = pixels(14, 10)
    self.logo.ZIndex = 2
    self.brand_label = create("TextLabel", { Position = pixels(52, 9), Size = UDim2.new(1, -60, 0, 16), Text = self.title, FontFace = fonts.bold, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 2, Parent = self.sidebar })
    self.version_label = create("TextLabel", { Position = pixels(52, 25), Size = UDim2.new(1, -60, 0, 13), Text = tostring(self.options.subtitle or self.options.version or brand.version), TextSize = 10, TextColor3 = "text_muted", TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 2, Parent = self.sidebar })

    self.sidebar_body = create("Frame", { BackgroundTransparency = 1, Position = pixels(0, 48), Size = UDim2.new(1, 0, 1, -48), ClipsDescendants = true, ZIndex = 2, Parent = self.sidebar })
    self.sidebar_scroller = create("ScrollingFrame", { Position = pixels(8, 8), ScrollBarThickness = 0, Parent = self.sidebar_body })
    self.sidebar_stack = c_stack.new(self.sidebar_scroller, 8, function(height) self.sidebar_scroller.CanvasSize = pixels(0, height) end)
    self:build_footer()
end

function c_window:build_footer()
    local footer = create("Frame", { BackgroundColor3 = "card", BackgroundTransparency = 0.35, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -8), Size = UDim2.new(1, -16, 0, 44), ClipsDescendants = true, Parent = self.sidebar_body })
    round(footer, 9)
    outline(footer, "border", 0.55)
    self.footer = footer
    self.portrait = create("ImageLabel", { BackgroundColor3 = "field", BackgroundTransparency = 0.2, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0), Size = pixels(28, 28), Parent = footer })
    round_fully(self.portrait)
    load_portrait(self.portrait, "AvatarHeadShot")

    self.name_label = create("TextLabel", { Position = pixels(43, 7), Size = UDim2.new(1, -50, 0, 15), FontFace = fonts.medium, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = footer })
    self.place_label = create("TextLabel", { Position = pixels(43, 22), Size = UDim2.new(1, -50, 0, 13), Text = "Roblox", TextSize = 10, TextColor3 = "text_muted", TextTruncate = Enum.TextTruncate.AtEnd, Parent = footer })
end

function c_window:build_top_bar()
    self.top_bar = create("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 48), Parent = self.content })
    self.tab_label = create("TextLabel", { Position = pixels(18, 0), Size = UDim2.new(1, -330, 1, 0), FontFace = fonts.bold, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd, Parent = self.top_bar })
    create("Frame", { BackgroundColor3 = "border", BackgroundTransparency = 0.5, Position = pixels(0, 48), Size = UDim2.new(1, 0, 0, 1), ZIndex = 2, Parent = self.content })

    local cluster = create("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.new(1, -20, 1, 0), Parent = self.top_bar })
    add_list(cluster, Enum.FillDirection.Horizontal, 4, Enum.HorizontalAlignment.Right)

    self.statistics = create("Frame", { BackgroundColor3 = "field", BackgroundTransparency = 0.35, Size = pixels(116, 26), LayoutOrder = 1, Parent = cluster })
    round(self.statistics, 7)
    self.health_dot = create("Frame", { BackgroundColor3 = "success", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = pixels(6, 6), Parent = self.statistics })
    round_fully(self.health_dot)
    self.statistics_label = create("TextLabel", { Position = pixels(22, 0), Size = UDim2.new(1, -26, 1, 0), Text = "60 FPS  |  0 ms", FontFace = fonts.medium, TextSize = 11, TextColor3 = "text_dim", Parent = self.statistics })

    self.search_button = create_icon_button(cluster, "search", 28, function() self.search:open() end)
    self.search_button.LayoutOrder = 2
    self.discord_button = create_icon_button(cluster, "message-circle", 28, function() self:share_discord() end)
    self.discord_button.LayoutOrder = 3
    self.tooltip:attach(self.search_button, "Search  (Ctrl + F)")
    self.tooltip:attach(self.discord_button, "Copy the Discord invite")

    self.separator = create("Frame", { BackgroundColor3 = "border", BackgroundTransparency = 0.3, Size = pixels(1, 18), LayoutOrder = 4, Parent = cluster })
    self.minimize_button, self.minimize_icon = create_icon_button(cluster, "minus", 28, function() self:set_minimized(not self.is_minimized) end)
    self.minimize_button.LayoutOrder = 5
    self.maximize_button, self.maximize_icon = create_icon_button(cluster, "maximize-2", 28, function() self:set_maximized(not self.is_maximized) end)
    self.maximize_button.LayoutOrder = 6
    create_icon_button(cluster, "x", 28, function() self:hide() end, "danger").LayoutOrder = 7

    self.telemetry.sampled:connect(function(telemetry) self:show_statistics(telemetry) end)
    self.janitor:add(user_input_service.InputBegan:Connect(function(input) self:press_shortcut(input) end))
end

function c_window:press_shortcut(input)
    if input.KeyCode ~= Enum.KeyCode.F or is_typing() then return end
    if user_input_service:IsKeyDown(Enum.KeyCode.LeftControl) or user_input_service:IsKeyDown(Enum.KeyCode.RightControl) then self.search:open() end
end

function c_window:show_statistics(telemetry)
    if self.is_open and self.statistics.Visible then
        self.statistics_label.Text = string.format("%d FPS  |  %d ms", telemetry.frame_rate.current, telemetry.latency.current)
        animate_color(self.health_dot, 0.2, "BackgroundColor3", telemetry:health())
    end

    if self.watermark.frame.Visible then self:update_watermark() end
end

function c_window:arrange_top_bar()
    local width = self.size.X - self.side_width
    local is_roomy = width >= 460 and not self.is_minimized
    self.statistics.Visible = self.settings:get("statistics") and width >= 460
    self.search_button.Visible = not self.is_minimized
    self.discord_button.Visible = is_roomy
    self.separator.Visible = is_roomy
    self.tab_label.Size = UDim2.new(1, self.statistics.Visible and -330 or -190, 1, 0)
end

function c_window:share_discord()
    local link = tostring(self.options.discord or brand.discord)
    local is_copied = copy_text(link)
    self:notify({ title = "Discord", content = is_copied and "The invite link is copied: " .. link or link, type = is_copied and "success" or "info", icon = "message-circle" })
    task.spawn(open_discord, link)
end

function c_window:build_watermark()
    local watermark = c_floating.new(self, "WatermarkPosition", Vector2.new(220, 30), Vector2.new(0.988, 0.0145))
    self.watermark = watermark
    round(watermark.frame, 9)
    outline(watermark.frame, "border", 0.3)
    create("Frame", { BackgroundColor3 = "accent", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0), Size = pixels(3, 14), Parent = watermark.frame })

    self.watermark_label = create("TextLabel", { Position = pixels(20, 0), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, RichText = true, FontFace = fonts.medium, TextSize = 12, TextColor3 = "text_dim", Parent = watermark.frame })
    watch_width(self.watermark_label, function(width) watermark:resize(width + 32, 30) end)
end

function c_window:update_watermark()
    local parts = { string.format('<font color="%s"><b>%s</b></font>', theme.to_hex("text"), escape_rich_text(self.title)) }
    if self.settings:get("watermark_name") then table.insert(parts, escape_rich_text(self:player_name())) end

    table.insert(parts, self.telemetry.frame_rate.current .. " FPS")
    table.insert(parts, self.telemetry.latency.current .. " ms")
    self.watermark_label.Text = table.concat(parts, string.format('  <font color="%s">|</font>  ', theme.to_hex("accent")))
end

function c_window:build_keybind_list()
    local list = c_floating.new(self, "KeybindListPosition", Vector2.new(196, 36), Vector2.new(0.012, 0.4))
    self.keybind_list = list
    round(list.frame, 10)
    outline(list.frame, "border", 0.3)
    create_icon(list.frame, "keyboard", 14, { Position = pixels(12, 10), ImageColor3 = "accent" })
    create("TextLabel", { Position = pixels(34, 0), Size = UDim2.new(1, -44, 0, 34), Text = "Keybinds", FontFace = fonts.bold, TextSize = 12, Parent = list.frame })

    self.keybind_rows = {}
    self.binds.changed:connect(function() self:update_keybind_list() end)
    self.binds.activity:connect(function() self:update_keybind_list() end)
end

function c_window:create_keybind_row(index)
    local frame = create("Frame", { BackgroundTransparency = 1, Position = pixels(12, 12 + index * 22), Size = UDim2.new(1, -24, 0, 22), Parent = self.keybind_list.frame })
    local title = create("TextLabel", { Size = UDim2.new(1, -74, 1, 0), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = frame })
    local key = create("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 72, 1, 0), TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, Parent = frame })
    return { frame = frame, title = title, key = key }
end

function c_window:update_keybind_list()
    if not self.keybind_list then return end

    local count = 0
    for _, bind in self.binds.binds do
        if bind.is_listed and bind.key then
            count += 1
            local row = self.keybind_rows[count] or self:create_keybind_row(count)
            local is_active = bind.is_active()
            self.keybind_rows[count] = row
            row.frame.Visible = true
            row.title.Text = bind.title
            row.key.Text = bind.mode == "Hold" and format_key(bind.key) .. " · hold" or format_key(bind.key)
            animate_color(row.title, 0.14, "TextColor3", is_active and "text" or "text_muted")
            animate_color(row.key, 0.14, "TextColor3", is_active and "accent" or "text_muted")
        end
    end

    for index = count + 1, #self.keybind_rows do self.keybind_rows[index].frame.Visible = false end
    self.keybind_list:resize(196, count > 0 and count * 22 + 42 or 34)
    self.keybind_list:show(self.settings:get("keybind_list") and count > 0)
end

function c_window:build_launcher()
    local launcher = c_floating.new(self, "FloatingButtonPosition", Vector2.new(46, 46), Vector2.new(0.5, 0.04), true)
    self.launcher = launcher
    round_fully(launcher.frame)
    outline(launcher.frame, "accent", 0.25).Thickness = 1.5
    local logo = create_logo(launcher.frame, self.options, 38)
    logo.AnchorPoint = Vector2.new(0.5, 0.5)
    logo.Position = UDim2.fromScale(0.5, 0.5)
    launcher.frame.Activated:Connect(function() if not launcher.was_dragged then self:toggle() end end)
end

function c_window:update_launcher()
    local has_key = find_key(self.settings:get("toggle_key")) ~= nil
    local is_requested = self.options.show_floating_button == true and not self.is_open
    self.launcher:show(display.is_touch or not has_key or is_requested)
end

function c_window:apply_all()
    self:apply_transparency()
    self:layout(false)
    self:apply_effects()
    self:apply_privacy()
    self.watermark:show(self.settings:get("watermark"))
    self:update_keybind_list()
    self:update_launcher()
end

function c_window:repaint()
    theme.transition_to(theme.compose(theme_presets[self.settings:get("theme")], self.settings:get("accent")))
    self:update_watermark()
end

function c_window:apply_transparency()
    local transparency = self.settings:get("transparency") / 100
    self.shell.BackgroundTransparency = transparency
    self.sidebar_surface.BackgroundTransparency = math.clamp(transparency * 0.42 + 0.06, 0.08, 0.38)
end

function c_window:apply_scale()
    self.popups:close_all()
    display.scale = self.settings:get("scale")
    for _, scale in self.scales do scale.Scale = display.scale end
    self:layout(false)
end

function c_window:apply_effects()
    display.is_reduced = self.settings:get("is_reduced")
    self.glow:simplify(display.is_reduced)
    if self.rotation then self.rotation:Cancel() end

    self.border_gradient.Rotation = 35
    if display.is_reduced then return end
    self.rotation = tween_service:Create(self.border_gradient, TweenInfo.new(14, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 395 })
    self.rotation:Play()
end

function c_window:apply_toggle_key(key)
    self.binds:update(self.toggle_bind, find_key(key), "Toggle")
    self:update_launcher()
end

function c_window:player_name()
    return self.settings:get("hide_name") and "Hidden User" or local_player.DisplayName
end

function c_window:apply_privacy()
    self.name_label.Text = self:player_name()
    self.portrait.ImageTransparency = self.settings:get("hide_avatar") and 1 or 0
    self:update_watermark()
    self.privacy_changed:fire(self.settings:get("hide_name"), self.settings:get("hide_avatar"))
end

function c_window:top_margin()
    return math.max(-self.screen.AbsolutePosition.Y, 0) + 8
end

function c_window:largest_size()
    local available = self.screen.AbsoluteSize - Vector2.new(24, self:top_margin() + 12)
    return Vector2.new(math.max(available.X / display.scale, 300), math.max(available.Y / display.scale, 200))
end

function c_window:regular_size()
    local limits = self:largest_size()
    return Vector2.new(math.min(self.settings:get("width"), limits.X), math.min(self.settings:get("height"), limits.Y))
end

function c_window:wanted_position()
    if self.is_maximized then return Vector2.new(12, self:top_margin()) end
    if not self.is_centered then return self.position end

    local position = (self.screen.AbsoluteSize - self.size * display.scale) / 2
    return Vector2.new(position.X, math.max(position.Y, self:top_margin()))
end

function c_window:layout(is_animated)
    self.size = self.is_maximized and self:largest_size() or self:regular_size()

    local is_compact = self.size.X < 600
    local goals = { Size = pixels(self.size.X, self.is_minimized and 48 or self.size.Y) }
    if self.resizing then self.resizing:Cancel() end
    self.resizing = is_animated and animate(self.holder, 0.26, goals) or nil
    if not is_animated then self.holder.Size = goals.Size end

    self.side_width = is_compact and 56 or 188
    self.sidebar.Size = UDim2.new(0, self.side_width, 1, 0)
    self.content.Position = pixels(self.side_width, 0)
    self.content.Size = UDim2.new(1, -self.side_width, 1, 0)
    self.footer.Visible = self.size.Y >= 350
    self.sidebar_scroller.Size = UDim2.new(1, -16, 1, self.footer.Visible and -70 or -16)
    self.grip.Visible = not self.is_maximized and not self.is_minimized
    self:set_compact(is_compact)
    self:arrange_top_bar()
    self:move_to(self:wanted_position())
    for _, floating in self.floatings do floating:place() end
end

function c_window:set_compact(is_compact)
    if self.is_compact == is_compact then return end

    self.is_compact = is_compact
    for _, label in { self.brand_label, self.version_label, self.name_label, self.place_label } do label.Visible = not is_compact end
    for _, group in self.groups do group:resize(false) end
    for _, tab in self.tabs do
        tab.label.Visible = not is_compact
        tab:arrange()
    end
end

function c_window:move_to(position)
    local extent = Vector2.new(self.size.X, self.is_minimized and 48 or self.size.Y) * display.scale
    local limits = self.screen.AbsoluteSize - extent
    self.position = Vector2.new(math.clamp(position.X, 0, math.max(limits.X, 0)), math.clamp(position.Y, 0, math.max(limits.Y, 0)))
    if self.gliding then self.gliding:Cancel() end
    self.gliding = nil
    self.holder.Position = pixels(math.round(self.position.X), math.round(self.position.Y))
end

function c_window:grab(input)
    local start = to_plane(input.Position)
    if self.is_maximized then return end
    if start.Y > self.shell.AbsolutePosition.Y + 48 * display.scale or find_control(self.top_bar, start) then return end

    local origin = self.position
    self.pointer:follow(input, function(position)
        self.is_centered = false
        self:move_to(origin + position - start)
    end, function() self:touch() end)
end

function c_window:set_minimized(is_minimized)
    if self.is_minimized == is_minimized then return end
    self:close_overlays()
    self.is_minimized = is_minimized
    set_icon(self.minimize_icon, is_minimized and "chevron-down" or "minus")
    self:layout(true)
end

function c_window:set_maximized(is_maximized)
    if self.is_maximized == is_maximized then return end
    self:close_overlays()
    if is_maximized then self.restored_position = self.position else self.position = self.restored_position end

    self.is_maximized = is_maximized
    self.is_minimized = false
    set_icon(self.minimize_icon, "minus")
    set_icon(self.maximize_icon, is_maximized and "minimize-2" or "maximize-2")
    self:layout(false)
end

function c_window:is_covered(instance)
    if self.popups:covers(instance) then return true end
    return self.overlay ~= nil and not instance:IsDescendantOf(self.overlay)
end

function c_window:accepts_press(instance, input)
    if not is_press(input) or self:is_covered(instance) then return false end

    local position = to_plane(input.Position)
    for _, floating in self.floatings do
        if floating.is_topmost and floating.frame.Visible and is_inside(floating.frame, position) then return false end
    end
    return true
end

function c_window:open_overlay(on_dismiss)
    self:close_overlay()
    self.overlay = create("TextButton", { BackgroundColor3 = Color3.new(0, 0, 0), Size = UDim2.fromScale(1, 1), ZIndex = 40, Parent = self.shell })
    round(self.overlay, 12)
    self.overlay.Activated:Connect(on_dismiss)
    animate(self.overlay, 0.18, { BackgroundTransparency = 0.45 })
    return self.overlay
end

function c_window:close_overlay()
    local overlay = self.overlay
    if not overlay then return end

    self.overlay = nil
    for _, child in overlay:GetChildren() do
        if child:IsA("GuiObject") then child.Visible = false end
    end
    overlay.Active = false
    animate(overlay, 0.14, { BackgroundTransparency = 1 })
    task.delay(0.14, discard, overlay)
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

function c_window:notify(options)
    return self.notifier:push(options)
end

function c_window:set_open(is_open)
    if self.is_open == is_open or not self.is_alive then return end
    self:close_overlays()
    self.is_open = is_open
    self.visibility += 1
    self:update_launcher()
    self:fade(is_open, self.visibility)
end

function c_window:hide()
    self:set_open(false)
    if self.is_hint_shown or self.launcher.frame.Visible then return end

    self.is_hint_shown = true
    self:notify({ title = "The menu is hidden", content = "Press " .. describe_key(self.toggle_bind.key) .. " to open it again.", icon = "keyboard" })
end

function c_window:fade(is_open, visibility)
    self.holder.Visible = true
    self.shell.Modal = is_open
    self.shell.Parent = self.veil
    if is_open then self.veil.GroupTransparency = 1 end

    local position = pixels(math.round(self.position.X), math.round(self.position.Y))
    local lowered = position + pixels(0, 14)
    if is_open then self.holder.Position = lowered end

    animate(self.veil, 0.2, { GroupTransparency = is_open and 0 or 1 }, Enum.EasingStyle.Quad)
    self.glow:fade(is_open)
    self.gliding = animate(self.holder, 0.24, { Position = is_open and position or lowered })

    task.delay(0.24, function()
        if self.visibility ~= visibility or not self.is_alive then return end
        self.shell.Parent = self.holder
        self.holder.Visible = is_open
    end)
end

function c_window:toggle()
    if self.is_ready then self:set_open(not self.is_open) end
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
    return group
end

function c_window:create_tab(options, icon, is_single_column)
    local normalized = read_options(options)
    normalized.icon = normalized.icon or icon
    if is_single_column then normalized.single_column = true end
    if self.is_locked then normalized.title = c_window.unlocked_title(normalized.title, { "home", "executors", "settings" }) end

    local tab = c_tab.new(self, self:find_group(normalized.section), normalized)
    tab.label.Visible = not self.is_compact
    table.insert(self.tabs, tab)

    local is_default = normalized.default == true and not self.has_restored_tab
    if not self.active_tab or is_default or self.wanted_tab == tab.title then self:select_tab(tab) end
    return tab
end

function c_window:find_group(source)
    if getmetatable(source) == c_group then return source end
    if type(source) ~= "string" then return self:default_group() end
    return self:get_section(source) or self:create_section(source)
end

function c_window:forget_tab(tab)
    table.remove(self.tabs, table.find(self.tabs, tab))
    self.search:unregister(tab.search_entry)
    if self.active_tab ~= tab then return end

    self.active_tab = nil
    if self.tabs[1] then self:select_tab(self.tabs[1]) end
end

function c_window:select_tab(target)
    local tab = type(target) == "string" and self:get_tab(target) or target
    if type(tab) ~= "table" or tab == self.active_tab then return end

    self.popups:close_all()
    self.tooltip:clear()
    if self.active_tab then self.active_tab:set_active(false) end
    if self.is_ready then self.wanted_tab = nil end

    self.active_tab = tab
    self.tab_label.Text = tab.title
    tab:set_active(true)
    self:touch()
end

function c_window:get_tab(name)
    local wanted = lowercase(tostring(name))
    for _, tab in self.tabs do
        if lowercase(tab.title) == wanted then return tab end
    end
    return nil
end

function c_window:get_tabs()
    return self.tabs
end

function c_window:get_section(name)
    for index = #self.groups, 1, -1 do
        if self.groups[index].title == name then return self.groups[index] end
    end
    return nil
end

function c_window:get_sections()
    local sections = {}
    for _, group in self.groups do sections[group.title] = group end
    return sections
end

function c_window:set_theme(name) self.settings:set("theme", name) end
function c_window:set_accent_color(color) self.settings:set("accent", color) end
function c_window:set_glass_transparency(ratio) self.settings:set("transparency", (tonumber(ratio) or 0) * 100) end
function c_window:set_corner_radius(radius) self.settings:set("corner_radius", radius) end
function c_window:set_performance_mode(is_enabled) self.settings:set("is_reduced", is_enabled) end
function c_window:set_ui_scale(scale) self.settings:set("scale", scale) end
function c_window:set_toggle_key(key) self.settings:set("toggle_key", key) end
function c_window:set_stats_visible(is_visible) self.settings:set("statistics", is_visible) end
function c_window:set_watermark_visible(is_visible) self.settings:set("watermark", is_visible) end
function c_window:set_watermark_name_visible(is_visible) self.settings:set("watermark_name", is_visible) end
function c_window:set_keybind_list_visible(is_visible) self.settings:set("keybind_list", is_visible) end
function c_window:on_keybind_overlay_changed(listener) self.keybind_listeners:connect(listener) end

function c_window:set_size(width, height)
    self:set_maximized(false)
    self:set_minimized(false)
    self.settings:set("width", width)
    self.settings:set("height", height)
end

function c_window:set_privacy(is_name_hidden, is_avatar_hidden)
    self.settings:set("hide_name", is_name_hidden)
    self.settings:set("hide_avatar", is_avatar_hidden)
end

function c_window:save_config(name) return self.config:save(name) end
function c_window:load_config(name) return self.config:load(name) end
function c_window:delete_config(name) return self.config:remove(name) end
function c_window:export_config(name) return self.config:export(name) end
function c_window:import_config(code, name) return self.config:import(code, name) end
function c_window:get_profile_path() return self.storage:path("Profile/ui-profile.json") end

function c_window:get_config_names()
    local names = self.config:names()
    return #names > 0 and names or { "default" }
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
    profile.Version = 3
    profile.AutoSave = self.auto_save
    profile.ActiveTab = self.wanted_tab or self.active_tab and self.active_tab.title
    profile.Position = self:capture_position()
    profile.Values = self.config:capture_with_pending()
    for _, floating in self.floatings do profile[floating.profile_key] = { floating.ratio.X, floating.ratio.Y } end
    return profile
end

function c_window:save_profile(is_forced)
    if not self.auto_save and not is_forced then return false end
    return self.storage:write("Profile/ui-profile.json", encode_json(self:capture_profile()))
end

function c_window.forget_replaced_defaults(profile)
    if profile.Version ~= 2 then return end

    local position = profile.WatermarkPosition
    if profile.Transparency == 8 then profile.Transparency = nil end
    if profile.CornerRadius == 12 then profile.CornerRadius = nil end
    if type(position) == "table" and position[1] == 0.012 then profile.WatermarkPosition = nil end
    profile.PerformanceMode = nil
end

function c_window:load_profile()
    local profile = decode_json(self.storage:read("Profile/ui-profile.json"))
    if not profile then return 0 end

    c_window.forget_replaced_defaults(profile)
    self.auto_save = profile.AutoSave ~= false
    self.settings:restore(profile)
    self:restore_positions(profile)
    self.wanted_tab = profile.ActiveTab
    self.has_restored_tab = self.wanted_tab ~= nil
    if self.has_restored_tab then self:select_tab(self.wanted_tab) end
    return self.config:restore(profile.Values)
end

function c_window:restore_positions(profile)
    local saved = profile.Position
    if type(saved) == "table" and tonumber(saved[2]) and tonumber(saved[4]) and (saved[2] ~= 0 or saved[4] ~= 0) then
        self.is_centered = false
        local center = self.screen.AbsoluteSize * Vector2.new(tonumber(saved[1]) or 0.5, tonumber(saved[3]) or 0.5) + Vector2.new(saved[2], saved[4])
        self:move_to(center - self.size * display.scale / 2)
    end

    for _, floating in self.floatings do
        local ratio = profile[floating.profile_key]
        if type(ratio) == "table" and tonumber(ratio[1]) and tonumber(ratio[2]) then floating.ratio = Vector2.new(math.clamp(ratio[1], 0, 1), math.clamp(ratio[2], 0, 1)) end
        floating:place()
    end
end

function c_window:reset_profile()
    self.storage:remove("Profile/ui-profile.json")
    self.settings:reset()
    self:set_maximized(false)
    self.is_centered = true
    self:layout(false)
    for _, floating in self.floatings do
        floating.ratio = floating.default_ratio
        floating:place()
    end
    return true
end

function c_window:set_profile_auto_save(is_enabled)
    self.auto_save = is_enabled == true
    self:save_profile(true)
end

function c_window:present()
    self:play_intro()
    if not self.is_alive then return end

    self.is_ready = true
    for _, floating in self.floatings do floating:show(floating.is_wanted) end
    self:set_open(true)
end

function c_window:play_intro()
    if self.options.skip_intro then return end

    local group = create("CanvasGroup", { BackgroundTransparency = 1, GroupTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 12), Size = pixels(320, 170), ZIndex = 90, Parent = self.screen })
    local logo = create_logo(group, self.options, 64, 16)
    logo.AnchorPoint = Vector2.new(0.5, 0)
    logo.Position = UDim2.new(0.5, 0, 0, 14)
    create("TextLabel", { Position = pixels(0, 92), Size = UDim2.new(1, 0, 0, 24), Text = self.title, FontFace = fonts.bold, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Center, Parent = group })

    local rail = create("Frame", { BackgroundColor3 = "field", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 134), Size = pixels(150, 3), Parent = group })
    round_fully(rail)
    local progress = create("Frame", { BackgroundColor3 = "accent", Size = UDim2.fromScale(0, 1), Parent = rail })
    round_fully(progress)

    animate(group, 0.4, { GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) })
    animate(progress, 1, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Quad)
    task.wait(1.05)
    animate(group, 0.25, { GroupTransparency = 1 })
    task.wait(0.25)
    if group.Parent then discard(group) end
end

function c_window:destroy()
    if not self.is_alive then return end
    self.is_alive = false
    self:close_overlays()
    if self.save_task then
        task.cancel(self.save_task)
        self:save_profile()
    end

    if self.on_destroyed then self.on_destroyed() end
    if self.rotation then self.rotation:Cancel() end
    self.janitor:clean()
    self.is_open = false
    theme.clear()
    self.screen:Destroy()
end

local game_record = { name = "Roblox", creator = "Unknown", icon = "", changed = c_signal.new() }

function game_record.load()
    game_record.icon = string.format("rbxthumb://type=GameIcon&id=%d&w=150&h=150", game.GameId)
    if game_record.is_loaded then return end

    task.spawn(function()
        local is_loaded, record = pcall(function() return marketplace_service:GetProductInfo(game.PlaceId) end)
        if not is_loaded or type(record) ~= "table" then return end

        game_record.is_loaded = true
        game_record.name = record.Name or game_record.name
        game_record.creator = record.Creator and record.Creator.Name or game_record.creator
        game_record.changed:fire()
    end)
end

local function find_hardware_identifier()
    local is_read, identifier = pcall(function() return game:GetService("RbxAnalyticsService"):GetClientId() end)
    return is_read and type(identifier) == "string" and identifier ~= "" and identifier or nil
end

local function create_pill(parent, on_activated)
    local pill = create("TextButton", { BackgroundColor3 = "field", BackgroundTransparency = 0.12, Size = pixels(0, 26), AutomaticSize = Enum.AutomaticSize.X, TextSize = 11, TextColor3 = "text_dim", Parent = parent })
    add_padding(pill, 11, 0)
    round(pill, 7)

    local border = outline_with_glint(pill, 0.48)
    attach_highlight(pill, 0.12, 0.05, function(is_hovered)
        animate_color(pill, 0.18, "TextColor3", is_hovered and "text" or "text_dim")
        animate(border, 0.18, { Transparency = is_hovered and 0.2 or 0.48 })
    end)
    pill.Activated:Connect(on_activated)
    return pill
end

local function create_tile(parent, title, icon, on_activated)
    local tile = create("TextButton", { BackgroundColor3 = "field", BackgroundTransparency = 0.26, Parent = parent })
    round(tile, 8)
    outline(tile, "border", 0.45)

    local image = create_icon(tile, icon, 16, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 18) })
    local label = create("TextLabel", { Position = pixels(4, 32), Size = UDim2.new(1, -8, 0, 16), Text = title, FontFace = fonts.medium, TextSize = 11, TextColor3 = "text_dim", TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, Parent = tile })
    attach_highlight(tile, 0.26, 0.14, function(is_hovered)
        animate_color(label, 0.18, "TextColor3", is_hovered and "text" or "text_dim")
        animate_color(image, 0.18, "ImageColor3", is_hovered and "accent" or "text_dim")
    end)
    tile.Activated:Connect(on_activated)
    return tile
end

local c_graph = define_class()

function c_graph.new(card, title, unit, rate, position)
    local self = setmetatable({ unit = unit, rate = rate, figures = {}, slices = {}, heights = {} }, c_graph)
    local frame = create("Frame", { BackgroundTransparency = 1, Position = position, Size = UDim2.new(0.5, -8, 0, 74), Parent = card })
    self.dot = create("Frame", { BackgroundColor3 = "success", Position = pixels(0, 4), Size = pixels(6, 6), Parent = frame })
    round_fully(self.dot)

    create("TextLabel", { Position = pixels(11, 0), Size = pixels(64, 14), Text = title, FontFace = fonts.medium, TextSize = 11, TextColor3 = "text_dim", Parent = frame })
    self.value_label = create("TextLabel", { Position = pixels(0, 18), Size = UDim2.new(1, -56, 0, 26), Text = "0 " .. unit, FontFace = fonts.bold, TextSize = 19, Parent = frame })
    for index, name in { "min", "avg", "max" } do
        self.figures[name] = create("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, index * 10 - 10), Size = pixels(52, 10), Text = name .. " 0", TextSize = 10, TextColor3 = "text_muted", TextXAlignment = Enum.TextXAlignment.Right, Parent = frame })
    end

    self:add_plot(frame)
    return self
end

function c_graph:add_plot(frame)
    local plot = create("Frame", { BackgroundTransparency = 1, Position = pixels(0, 44), Size = UDim2.new(1, 0, 0, 28), ClipsDescendants = true, Parent = frame })
    for line = 1, 3 do create("Frame", { BackgroundColor3 = "text_muted", BackgroundTransparency = 0.88, Position = UDim2.fromScale(0, line * 0.25), Size = UDim2.new(1, 0, 0, 1), Parent = plot }) end

    local fade = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.45, 0.26), NumberSequenceKeypoint.new(1, 0.74) })
    for index = 1, 32 do
        local slice = create("Frame", { BackgroundColor3 = "success", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale((index - 1) / 31, 1), Size = UDim2.new(0.036, 0, 0, 3), ZIndex = 2, Parent = plot })
        create("UICorner", { CornerRadius = UDim.new(0, 1), Parent = slice })
        create("UIGradient", { Transparency = fade, Rotation = 90, Parent = slice })
        self.slices[index] = slice
    end
end

function c_graph:show(series, smallest_span)
    local history = series.history
    local count = #history
    if count == 0 then return end

    local figures = { min = series.lowest, avg = c_telemetry.average(series), max = series.highest }
    for name, label in self.figures do label.Text = name .. " " .. figures[name] end
    self.value_label.Text = series.current .. " " .. self.unit

    animate_color(self.dot, 0.18, "BackgroundColor3", self.rate(series.current))
    self.dot.BackgroundTransparency = 0.55
    animate(self.dot, 0.18, { BackgroundTransparency = 0 })

    local lowest, highest = math.min(table.unpack(history)), math.max(table.unpack(history))
    local base = lowest - math.max(highest - lowest, smallest_span, highest * 0.08) * 0.55
    for index, slice in self.slices do
        local position = (index - 1) / 31 * (count - 1) + 1
        local previous = math.floor(position)
        local value = history[previous] + (history[math.min(previous + 1, count)] - history[previous]) * (position - previous)
        self:draw_slice(slice, index, value, (value - base) / (highest - base))
    end
end

function c_graph:draw_slice(slice, index, value, ratio)
    animate_color(slice, 0.18, "BackgroundColor3", self.rate(value))

    local height = math.clamp(math.round(ratio * 26), 3, 26)
    if self.heights[index] == height then return end
    self.heights[index] = height

    local size = UDim2.new(0.036, 0, 0, height)
    if display.is_reduced then slice.Size = size else animate(slice, 0.18, { Size = size }) end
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

    window.telemetry.sampled:connect(function() if self:is_shown() then self:update_dashboard() end end)
    window.janitor:add(game_record.changed:connect(show_game))
    show_game()
    return self
end

function c_tab:build_welcome_card()
    local window = self.window
    local settings = window.settings
    local card = self:add_card(134)
    local bust = create("ImageLabel", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, 0), Size = pixels(118, 126), ScaleType = Enum.ScaleType.Fit, Parent = card })
    load_portrait(bust, "AvatarBust")

    local details = create("Frame", { BackgroundTransparency = 1, Position = pixels(18, 16), Size = UDim2.new(1, -150, 1, -16), Parent = card })
    create("TextLabel", { Size = UDim2.new(1, 0, 0, 14), Text = "WELCOME BACK,", FontFace = fonts.bold, TextSize = 10, TextColor3 = "text_muted", Parent = details })
    local name = create("TextLabel", { Position = pixels(0, 16), Size = UDim2.new(1, 0, 0, 26), FontFace = fonts.bold, TextSize = 20, TextTruncate = Enum.TextTruncate.AtEnd, Parent = details })
    local account = create("TextLabel", { Position = pixels(0, 42), Size = UDim2.new(1, 0, 0, 16), TextSize = 11, TextColor3 = "text_dim", TextTruncate = Enum.TextTruncate.AtEnd, Parent = details })

    local pills = create("Frame", { BackgroundTransparency = 1, Position = pixels(0, 70), Size = UDim2.new(1, 0, 0, 28), Parent = details })
    add_list(pills, Enum.FillDirection.Horizontal, 6)
    local name_pill = create_pill(pills, function() window:set_privacy(not settings:get("hide_name"), settings:get("hide_avatar")) end)
    local avatar_pill = create_pill(pills, function() window:set_privacy(settings:get("hide_name"), not settings:get("hide_avatar")) end)

    local function show_privacy(is_name_hidden, is_avatar_hidden)
        name.Text = window:player_name()
        account.Text = is_name_hidden and "@hidden  •  ID: Hidden" or string.format("@%s  •  ID: %d", local_player.Name, local_player.UserId)
        bust.ImageTransparency = is_avatar_hidden and 1 or 0
        name_pill.Text = is_name_hidden and "Show Name" or "Hide Name"
        avatar_pill.Text = is_avatar_hidden and "Show Avatar" or "Hide Avatar"
    end

    window.privacy_changed:connect(show_privacy)
    show_privacy(settings:get("hide_name"), settings:get("hide_avatar"))
    watch_width(card, function(width)
        local is_roomy = width >= 356
        bust.Visible = is_roomy
        details.Size = UDim2.new(1, is_roomy and -150 or -36, 1, -16)
    end)
end

function c_tab:build_performance_card()
    local card = self:add_card(174)
    add_padding(card, 14, 12)
    self.frame_graph = c_graph.new(card, "FPS", "fps", c_telemetry.rate_frames, pixels(0, 0))
    self.latency_graph = c_graph.new(card, "Ping", "ms", c_telemetry.rate_latency, UDim2.fromScale(0.51, 0))

    self.facts = {}
    self:add_fact(card, "Players", UDim2.new(0, 0, 0, 82), 0.28)
    self:add_fact(card, "Session", UDim2.new(0.28, 2, 0, 82), 0.24)
    self:add_fact(card, "Platform", UDim2.new(0.52, 4, 0, 82), 0.46)
    self:add_fact(card, "Game", UDim2.new(0, 0, 0, 118), 1)
    self.facts.Platform.Text = display.is_touch and "Mobile" or "Desktop"
end

function c_tab:add_fact(card, title, position, width)
    self.facts[title] = create("TextLabel", { Position = position, Size = UDim2.new(width, -6, 0, 18), Text = "...", FontFace = fonts.bold, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card })
    create("TextLabel", { Position = position + pixels(0, 18), Size = UDim2.new(width, -6, 0, 14), Text = title, TextSize = 10, TextColor3 = "text_muted", Parent = card })
end

function c_tab:build_server_card()
    local card = self:add_card(134)
    add_padding(card, 14, 12)
    local icon = create("ImageLabel", { BackgroundColor3 = "field", BackgroundTransparency = 0, Image = game_record.icon, ScaleType = Enum.ScaleType.Crop, Size = pixels(42, 42), Parent = card })
    round(icon, 8)
    outline(icon, "border_light", 0.45)
    self.game_label = create("TextLabel", { Position = pixels(52, 3), Size = UDim2.new(1, -56, 0, 18), FontFace = fonts.bold, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card })
    self.creator_label = create("TextLabel", { Position = pixels(52, 22), Size = UDim2.new(1, -56, 0, 16), TextSize = 11, TextColor3 = "text_dim", TextTruncate = Enum.TextTruncate.AtEnd, Parent = card })

    local actions = {
        { "Rejoin", "rotate-ccw", function() self:rejoin() end },
        { "Copy ID", "copy", function() self:share("User ID Copied", "Your User ID", tostring(local_player.UserId)) end },
        { "Copy HWID", "fingerprint", function() self:share("Client HWID Copied", "Client HWID", find_hardware_identifier()) end },
        { "Job ID", "server", function() self:share("Job ID Copied", "Server Job ID", game.JobId ~= "" and game.JobId or "Studio-Session") end },
    }
    for index, action in actions do
        local tile = create_tile(card, action[1], action[2], action[3])
        tile.Position = UDim2.new((index - 1) * 0.25, (index - 1) * 2, 0, 54)
        tile.Size = UDim2.new(0.25, -6, 0, 56)
    end
end

function c_tab:share(copied_title, title, text)
    if not text then return self.window:notify({ title = title, content = "Unavailable", type = "warning", duration = 3.5 }) end
    local is_copied = copy_text(text)
    self.window:notify({ title = is_copied and copied_title or title, content = text, type = is_copied and "success" or "info", icon = "copy", duration = 3.5 })
end

function c_tab:rejoin()
    local window = self.window
    window:notify({ title = "Rejoin Server", content = "Attempting to rejoin current server...", icon = "rotate-ccw", duration = 3 })
    local is_started, message = pcall(function()
        if game.JobId ~= "" then teleport_service:TeleportToPlaceInstance(game.PlaceId, game.JobId, local_player) else teleport_service:Teleport(game.PlaceId, local_player) end
    end)
    if not is_started then window:notify({ title = "Rejoin Notice", content = message, type = "error", duration = 3.5 }) end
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

local weao = { endpoint = "https://weao.xyz/api/status/exploits", cache_age = 600, entries = nil, fetched_at = 0, is_fetching = false, changed = c_signal.new() }

function weao.use(entries)
    if type(entries) ~= "table" or entries.error or #entries == 0 then return false end
    weao.entries = entries
    return true
end

function weao.fetch(is_forced)
    local is_fresh = weao.entries ~= nil and os.clock() - weao.fetched_at < weao.cache_age
    if weao.is_fetching or is_fresh and not is_forced then return end
    weao.is_fetching = true

    task.spawn(function()
        local storage = c_storage.new("Monterey")
        local body = download(weao.endpoint, { ["User-Agent"] = "WEAO-3PService", Accept = "application/json" })
        weao.error_text = nil

        if weao.use(decode_json(body)) then
            weao.fetched_at = os.clock()
            storage:write("Cache/weao-status.json", body)
        else
            weao.error_text = "WEAO is unreachable"
            if not weao.entries then weao.use(decode_json(storage:read("Cache/weao-status.json"))) end
        end

        weao.is_fetching = false
        weao.changed:fire()
    end)
end

function weao.find_entry(name)
    if type(name) ~= "string" or name == "" then return nil end

    local wanted = lowercase(name)
    local closest, distance = nil, math.huge
    for _, entry in weao.entries or {} do
        local title = lowercase(tostring(entry.title or ""))
        local is_related = title ~= "" and (title:find(wanted, 1, true) or wanted:find(title, 1, true))
        if is_related and math.abs(#title - #wanted) < distance then closest, distance = entry, math.abs(#title - #wanted) end
    end
    return closest
end

function weao.describe(entry)
    if entry.updateStatus == false then return "Outdated", "warning" end
    if entry.detected == true then return "Detected", "danger" end
    return "Undetected", "success"
end

function weao.summarize(name)
    if not name then return "Executor not detected  ·  run this script inside an executor", "text_muted" end

    local entry = weao.find_entry(name)
    if not entry then
        if not weao.entries then return weao.error_text or "Waiting for WEAO data...", weao.error_text and "warning" or "text_muted" end
        return "Not tracked by WEAO  ·  local function check below still applies", "text_muted"
    end

    local status, role = weao.describe(entry)
    local version = tostring(entry.version or "?"):gsub("^[vV]", "")
    local coverage, strict_coverage = tostring(entry.uncPercentage or "?"), tostring(entry.suncPercentage or "?")
    return string.format("%s  ·  v%s  ·  UNC %s%%  ·  sUNC %s%%  ·  %s", status, version, coverage, strict_coverage, entry.free == true and "Free" or "Paid"), role
end

local function identify_executor()
    if not environment.identify_executor then return nil end
    local is_read, name = pcall(environment.identify_executor)
    return is_read and type(name) == "string" and name ~= "" and name or nil
end

local function add_text(stack, properties)
    local host = create("Frame", { BackgroundTransparency = 1 })
    local slot = stack:add(host, properties.TextSize + 2)
    properties.Size = UDim2.new(1, 0, 0, 0)
    properties.AutomaticSize = Enum.AutomaticSize.Y
    properties.TextWrapped = true
    properties.Parent = host

    local label = create("TextLabel", properties)
    watch_height(label, function(height) stack:set_height(slot, height, false) end)
    return label
end

local function add_nested_stack(stack, spacing)
    local host = create("Frame", { BackgroundTransparency = 1 })
    local slot = stack:add(host, 0)
    return c_stack.new(host, spacing, function(height, is_animated) stack:set_height(slot, height, is_animated) end)
end

local function add_check_row(stack, check)
    local is_called, is_working, label = pcall(check.detector)
    local is_supported = is_called and is_working == true
    local row = create("Frame", { BackgroundTransparency = 1 })
    create("TextLabel", { Size = UDim2.new(1, -142, 1, 0), Text = check.title, TextSize = 11, TextColor3 = "text_dim", TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
    create("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -70, 0, 0), Size = UDim2.new(0, 64, 1, 0), Text = check.usage, TextSize = 9, TextColor3 = "text_muted", TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
    create("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 62, 1, 0), Text = tostring(label or is_supported and "Working" or "Missing"), FontFace = fonts.medium, TextSize = 10, TextColor3 = is_supported and "success" or "danger", TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
    stack:add(row, 15)
    return is_supported
end

function c_tab:add_text_card(title)
    local card, slot, column = self:add_card(40)
    local host = create("Frame", { BackgroundTransparency = 1, Position = pixels(14, 12), Size = UDim2.new(1, -28, 1, -24), Parent = card })
    local stack = c_stack.new(host, 7, function(height) column:set_height(slot, height + 24, false) end)
    stack:add(create("TextLabel", { Text = title, FontFace = fonts.bold, TextSize = 13 }), 16)
    return stack
end

function c_tab:build_executor_panel()
    if self.is_executor_panel then return self end
    self.is_executor_panel = true

    local library, janitor = self.window.library, self.window.janitor
    local name = identify_executor()
    local runner = self:add_text_card("Your Executor")
    add_text(runner, { Text = name or "Unknown executor", FontFace = fonts.bold, TextSize = 15 })
    local status_label = add_text(runner, { TextSize = 10 })

    local checks = self:add_text_card("Function Check")
    self.check_summary = add_text(checks, { TextSize = 10 })
    self.check_rows = add_nested_stack(checks, 4)
    self:show_function_checks()
    janitor:add(library.checks_changed:connect(function() self:show_function_checks() end))

    local function show_status()
        local summary, role = weao.summarize(name)
        status_label.Text = summary
        theme.bind(status_label, "TextColor3", role)
    end

    show_status()
    janitor:add(weao.changed:connect(show_status))
    janitor:add(task.spawn(function()
        while true do
            weao.fetch(false)
            task.wait(60)
        end
    end))
    return self
end

function c_tab:show_function_checks()
    local rows, checks = self.check_rows, self.window.library.function_checks
    for _, slot in rows.slots do discard(slot.frame) end
    table.clear(rows.slots)

    local supported = 0
    for _, check in checks do
        if add_check_row(rows, check) then supported += 1 end
    end

    self.check_summary.Text = string.format('%d of %d supported  ·  push checks via window:AddFunctionCheck({ Name = "fn", Usage = "feature" })', supported, #checks)
    theme.bind(self.check_summary, "TextColor3", supported == #checks and "success" or "warning")
end

function c_tab:create_config_manager(options)
    local normalized = read_options(options)
    local window = self.window
    local config = window.config
    local section = self:create_section({ title = normalized.title ~= "" and normalized.title or "Configs", element_style = "row", save = false }, normalized.side or "Left")
    local name_input = section:create_input({ title = "Config Name", placeholder = "Enter config name...", default = "default", max_length = 48 })
    local list = section:create_dropdown({ title = "Saved Config", items = window:get_config_names() })
    list:on_changed(function(name) name_input:set(name, true) end)
    config.changed:connect(function() list:refresh(window:get_config_names()) end)

    local function show_result(is_successful, title, content)
        window:notify({ title = title, content = content, type = is_successful and "success" or "error", duration = 3 })
    end

    local function show_stored(name, is_written, title, content)
        name_input:set(name, true)
        list:refresh(window:get_config_names(), name)
        if is_written then return show_result(true, title, content) end
        show_result(false, "Kept for this session only", "The file could not be written, the change is lost after the game is closed.")
    end

    section:create_button({ title = "Save Config", icon = "save", callback = function()
        local typed_name = name_input:get()
        local name, is_written = config:save(typed_name ~= "" and typed_name or list:get())
        show_stored(name, is_written, "Config Saved", "Saved profile: " .. name)
    end })
    section:create_button({ title = "Load Config", icon = "download", callback = function()
        local name = list:get()
        local is_loaded = config:load(name)
        show_result(is_loaded, is_loaded and "Config Loaded" or "Config Missing", (is_loaded and "Applied profile: " or "No saved data for: ") .. name)
    end })
    section:create_button({ title = "Delete Config", icon = "trash-2", callback = function()
        local name = list:get()
        if not table.find(config:names(), name) then return show_result(false, "Config Missing", "No saved data for: " .. name) end

        window:dialog({ title = "Delete Config", content = "The profile " .. name .. " will be removed permanently.", buttons = { { title = "Cancel" }, { title = "Delete", style = "danger", callback = function()
            config:remove(name)
            show_result(true, "Config Deleted", "Removed profile: " .. name)
        end } } })
    end })

    self:add_share_controls(section, list, name_input, show_result, show_stored)
    return section
end

function c_tab:add_share_controls(section, list, name_input, show_result, show_stored)
    local config = self.window.config
    local code_input = section:create_input({ title = "Share Code", placeholder = "Paste PMCFG1:... or JSON..." })

    local function share(name, texts)
        local code, message = config:export(name)
        if not code then return show_result(false, texts.failed, message) end

        code_input:set(code, true)
        local is_copied = copy_text(code)
        show_result(true, is_copied and texts.copied or texts.exported, is_copied and texts.hint or "Clipboard unavailable, copy the code from the Share Code field.")
    end

    section:create_button({ title = "Share Selected Config", icon = "copy", callback = function()
        local name = list:get()
        share(name, { copied = "Config Shared & Copied", exported = "Config Exported", failed = "Share Failed", hint = string.format("Copied code for '%s'. Send it to a friend!", name) })
    end })
    section:create_button({ title = "Export Current State", icon = "copy", callback = function()
        share(nil, { copied = "State Exported & Copied", exported = "State Exported", failed = "Export Failed", hint = "Live settings copied! Anyone can import this code." })
    end })
    section:create_button({ title = "Import Code", icon = "download", callback = function()
        local typed_code, typed_name = code_input:get(), name_input:get()
        local is_named = typed_name ~= list:get() and typed_name ~= "default"
        local is_imported, result, name, is_written = config:import(typed_code ~= "" and typed_code or paste_text(), is_named and typed_name or nil)
        if not is_imported then return show_result(false, "Import Failed", result) end
        show_stored(name, is_written, "Config Imported", string.format("Applied %d setting(s) as '%s'.", result, name))
    end })
end

function c_tab:create_keybind_manager(options)
    local normalized = read_options(options)
    local window = self.window
    local settings, binds = window.settings, window.binds
    local side = normalized.side or "Left"
    local controls = self:create_section({ title = tostring(normalized.controls_name or "Keybind Overlay"), element_style = "row" }, side)
    settings:link("keybind_list", controls:create_toggle({ title = "Show Keybinds Overlay", default = settings:get("keybind_list"), no_bind_manager = true }))
    controls:create_button({ title = "Clear All Keybinds", icon = "trash-2", confirm = "Every function keybind will be removed.", callback = function()
        for _, bind in binds.binds do
            if bind.is_managed then binds:update(bind, nil, bind.mode) end
        end
        window:notify({ title = "Keybinds Cleared", content = "All function keybinds were reset to None.", type = "success", duration = 2.5 })
    end })

    local section = self:create_section({ title = normalized.title ~= "" and normalized.title or "Function Keybinds", element_style = "row", save = false }, side)
    section.set_overlay_toggle = function(_, is_shown) settings:set("keybind_list", is_shown == true) end
    self:list_binds(add_nested_stack(section.stack, 6))
    return section
end

function c_tab:list_binds(stack)
    local binds = self.window.binds
    local rows = {}

    local function show_binds()
        for bind, row in rows do
            if not table.find(binds.binds, bind) then
                stack:remove(row.slot)
                row.chip.disconnect()
                discard(row.frame)
                rows[bind] = nil
            end
        end

        for _, bind in binds.binds do
            if bind.is_managed and not rows[bind] then rows[bind] = self:create_bind_row(stack, bind) end
        end
    end

    binds.changed:connect(show_binds)
    show_binds()
end

function c_tab:create_bind_row(stack, bind)
    local binds = self.window.binds
    local frame = create("Frame", { BackgroundTransparency = 1 })
    local surface = create("Frame", { BackgroundColor3 = "field", BackgroundTransparency = 0.42, Position = pixels(8, 0), Size = UDim2.new(1, -16, 1, 0), Parent = frame })
    round(surface, 7)
    outline(surface, "border", 0.5)
    create("TextLabel", { Position = pixels(10, 3), Size = UDim2.new(1, -162, 0, 16), Text = bind.title, FontFace = fonts.medium, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = surface })
    create("TextLabel", { Position = pixels(10, 19), Size = UDim2.new(1, -162, 0, 12), Text = bind.path, TextSize = 10, TextColor3 = "text_muted", TextTruncate = Enum.TextTruncate.AtEnd, Parent = surface })

    local mode_button = create_field(surface, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -94, 0.5, 0), Size = pixels(52, 24), TextSize = 10, TextColor3 = "text_dim" })
    mode_button.Activated:Connect(function() binds:update(bind, bind.key, bind.mode == "Hold" and "Toggle" or "Hold") end)
    local chip = c_key_chip.new(self.window, bind, surface, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = pixels(82, 24) })

    local function show_mode() mode_button.Text = bind.mode end
    bind.changed:connect(show_mode)
    show_mode()
    return { frame = frame, slot = stack:add(frame, 36), chip = chip }
end

function c_window:build_settings_panel(section)
    if self.settings_tab then return self.settings_tab end

    local tab = self:create_tab({ title = "Settings", icon = "settings", section = section, layout_order = 9000, save = false })
    self.settings_tab = tab
    tab:create_config_manager({ title = "Configs", side = "Left" })
    self:add_style_controls(tab:create_section({ title = "Theme & Style", element_style = "row" }, "Right"))
    self:add_layout_controls(tab:create_section({ title = "Layout & Controls", element_style = "row" }, "Right"))
    return tab
end

function c_window:add_style_controls(section)
    local settings = self.settings
    local colorway = section:create_dropdown({ title = "Colorway", items = theme_order, accent = function(name) return theme_presets[name].accent end })
    settings:link("theme", colorway)
    colorway:on_changed(function(name) self:notify({ title = "Theme Applied", content = "Active theme: " .. name, type = "success", duration = 2 }) end)

    settings:link("accent", section:create_color_picker({ title = "Accent Color" }))
    settings:link("transparency", section:create_slider({ title = "Window Transparency", min = 5, max = 75, suffix = "%" }))
    settings:link("corner_radius", section:create_slider({ title = "Corner Radius", min = 4, max = 20, suffix = " px" }))
end

function c_window:add_layout_controls(section)
    local settings = self.settings
    settings:link("scale", section:create_slider({ title = "UI Scale", min = 0.75, max = 1.25, decimals = 2, suffix = "x", deferred = true }))
    self:add_size_presets(section)
    settings:link("is_reduced", section:create_toggle({ title = "Performance Mode", description = "Lower effects for weak PCs and mobile", no_bind_manager = true }))
    settings:link("statistics", section:create_toggle({ title = "FPS & Ping in Header", no_bind_manager = true }))
    settings:link("watermark", section:create_toggle({ title = "Floating Watermark", no_bind_manager = true }))
    settings:link("watermark_name", section:create_toggle({ title = "Nickname in Watermark", no_bind_manager = true }))

    local toggle_key = section:create_keybind({ title = "Menu Toggle Key", no_bind_manager = true })
    settings:link("toggle_key", toggle_key)
    toggle_key:on_changed(function(key) self:notify({ title = "Keybind Updated", content = "Menu key set to " .. describe_key(key), type = "success", duration = 2.5 }) end)
    section:create_button({ title = "Unload / Destroy GUI", icon = "power", confirm = "The menu will be closed and removed from the game.", callback = function() self:destroy() end })
end

function c_window:add_size_presets(section)
    local settings = self.settings
    local sizes = { ["Compact (560x400)"] = Vector2.new(560, 400), ["Default (780x520)"] = Vector2.new(780, 520), ["Large (920x600)"] = Vector2.new(920, 600) }
    local presets = section:create_dropdown({ title = "Size Preset", items = { "Compact (560x400)", "Default (780x520)", "Large (920x600)" }, placeholder = "Custom" })

    local function show_preset()
        local current = Vector2.new(settings:get("width"), settings:get("height"))
        local matching = nil
        for name, size in sizes do
            if size == current then matching = name end
        end
        presets:set(matching, true)
    end

    for _, name in { "width", "height" } do settings.records[name].changed:connect(show_preset) end
    presets:on_changed(function(name) if name then self:set_size(sizes[name].X, sizes[name].Y) end end)
    show_preset()
end

local library = with_legacy_names({ theme_presets = theme_presets, elements = { uiGradients = {} }, function_checks = {}, checks_changed = c_signal.new(), weao_status = with_legacy_names(weao), is_touch_device = display.is_touch, build = brand.build, version = brand.version, has_profile_api = true, cleanup_janitor = c_janitor.new() })

local active_window = nil
local active_application = nil

local function create_detector(name)
    local tokens = {}
    for token in name:gmatch("[^/%s,]+") do
        if token ~= "and" then table.insert(tokens, token) end
    end

    return function()
        for _, token in tokens do
            local owner, member = token:match("^([^:]+):(.+)$")
            local source = owner == "game" and game or owner and find_global(owner)
            local is_read, value = pcall(function() return owner and source[member] or find_global(token) end)
            if not is_read or type(value) ~= "function" then return false end
        end
        return #tokens > 0
    end
end

local function store_function_check(definition)
    local options = read_options(definition)
    if options.title == "" then options.title = "Check" end

    local detector = options.detector or options.check or create_detector(options.title)
    local check = with_legacy_names({ name = options.title, title = options.title, usage = tostring(options.usage or options.usage_text or "custom"), detector = detector })
    local checks = library.function_checks
    local position = #checks + 1
    for index, known in checks do
        if known.title == check.title then position = index end
    end

    checks[position] = check
    return check
end

function library.add_function_check(first, second)
    local definition = first == library and second or first
    if definition == nil or definition == library then return nil end

    local check = store_function_check(definition)
    library.checks_changed:fire()
    return check
end

function library.add_function_checks(first, second)
    local definitions = first == library and second or first
    if type(definitions) ~= "table" or definitions == library then return library.function_checks end

    for _, definition in definitions do store_function_check(definition) end
    library.checks_changed:fire()
    return library.function_checks
end

function library.clean(first, second)
    local target = first == library and second or first
    if target ~= library then library.cleanup_janitor:add(target) end
    return target
end

function library.cleanup()
    library.cleanup_janitor:clean()
end

local function share_window(window, options)
    local name = type(options.share_name) == "string" and options.share_name ~= "" and options.share_name or "projectMonterey"
    local record = { library = library, window = window, config = options, Clean = library.clean, Cleanup = library.cleanup }
    record.tabs = setmetatable({}, { __index = function(_, key) return window:get_tab(key) end })
    record.sections = setmetatable({}, { __index = function(_, key) return window:get_section(key) end })
    window.shared = record

    local state = environment.global_state
    state[name] = record
    state.__MONTEREY_ACTIVE_GUI = window.screen
    window.on_destroyed = function()
        library.cleanup()
        if state[name] == record then state[name] = nil end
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
    if typeof(previous) == "Instance" then pcall(function() previous:Destroy() end) end
end

function library.create_window(first, second)
    local options = read_options(first == library and (second or {}) or first or {})
    close_previous_window()

    local window = c_window.new(library, options)
    active_window = window
    share_window(window, options)
    library.add_function_checks(options.function_checks)

    local main = window:create_section({ title = "Main", layout_order = 1 })
    local interface = window:create_section({ title = "Interface", layout_order = 9000 })
    window:create_tab({ title = "Home", icon = "house", section = main, layout_order = 1, single_column = true, save = false }):build_home_dashboard()
    window:create_tab({ title = "Executors", icon = "terminal", section = interface, layout_order = 8999, single_column = true, save = false }):build_executor_panel()
    window:build_settings_panel(interface)
    window.is_locked = true

    if window.auto_save then window:load_profile() end
    task.spawn(function() window:present() end)
    return window
end

local function fetch_remote_options(link)
    return type(link) == "string" and link ~= "" and decode_json(download(link)) or {}
end

local function merge_options(base, changes)
    local merged = table.clone(base)
    for key, value in changes do
        merged[key] = type(value) == "table" and type(merged[key]) == "table" and merge_options(merged[key], value) or value
    end
    return merged
end

function library.build_default_app(first, second)
    local config = first == library and second or first
    if type(config) ~= "table" or config == library then config = {} end

    local options = read_options(config)
    local cache_minutes = type(options.weao) == "table" and tonumber(read_options(options.weao).cache_minutes)
    if cache_minutes then weao.cache_age = math.max(cache_minutes, 1) * 60 end

    options.transparency = options.transparency or 0.75
    options.corner_radius = options.corner_radius or 20

    local window = library.create_window(options)
    local application = with_legacy_names({ window = window, ui_library = library, config = config, theme_presets = theme_presets })
    for _, name in { "create_tab", "create_section", "notify" } do
        application[name] = function(first_argument, ...)
            if first_argument == application then return window[name](window, ...) end
            return window[name](window, first_argument, ...)
        end
    end

    application.add_tab = application.create_tab
    application.add_section = application.create_section
    application.add_function_check = function(source, definition) return library.add_function_check(source == application and definition or source) end
    application.add_function_checks = function(source, definitions) return library.add_function_checks(source == application and definitions or source) end
    active_application = application
    environment.global_state.Monterey = application

    local key = find_key(window.settings:get("toggle_key"))
    local hint = key and not display.is_touch and "Press " .. describe_key(key) .. " to toggle the menu." or "Tap the circular button to toggle the menu."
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

function c_window:add_function_check(definition) return library.add_function_check(definition) end
function c_window:add_function_checks(definitions) return library.add_function_checks(definitions) end
c_window.add_tab = c_window.create_tab
c_window.add_section = c_window.create_section

for _, preset in theme_presets do with_legacy_names(preset) end

library.add_function_checks({
    { title = "writefile / readfile", usage = "configs" },
    { title = "isfile / delfile", usage = "config list" },
    { title = "makefolder / listfiles", usage = "folders" },
    { title = "setclipboard", usage = "copy keys" },
    { title = "getgenv", usage = "state store" },
    { title = "gethui", usage = "gui mount" },
    { title = "getcustomasset", usage = "icons" },
    { title = "loadstring", usage = "icons" },
    { title = "identifyexecutor", usage = "weao" },
    { title = "request / http_request", usage = "weao", detector = function() return environment.request ~= nil end },
    { title = "game:HttpGet", usage = "fallback" },
})

return library
