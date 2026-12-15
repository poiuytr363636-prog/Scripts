local GUI_URL          = "https://raw.githubusercontent.com/poiuytr363636-prog/Scripts/refs/heads/main/gui.lua"
local GUI_FALLBACK_URL = "https://cdn.jsdelivr.net/gh/poiuytr363636-prog/Scripts@main/gui.lua"

local SCALE           = 1.0
local TITLE           = "Project Monterey"
local TOGGLE_KEY      = Enum.KeyCode.RightShift
local CUSTOM_FONT_ID  = ""
local START_POSITION  = UDim2.fromOffset(80, 80)

local _nerest_env = (type(getgenv) == "function" and getgenv()) or _G
local _nerest_rt = _nerest_env.__nerest_rt
if type(_nerest_rt) == "table" and type(_nerest_rt.cleanup) == "function" then
    pcall(_nerest_rt.cleanup)
end
if type(_nerest_rt) ~= "table" then
    _nerest_rt = {}
    _nerest_env.__nerest_rt = _nerest_rt
end
_nerest_rt.cleanups = {}
local function register_rt_cleanup(fn)
    if type(fn) == "function" then
        table.insert(_nerest_rt.cleanups, fn)
    end
end
_nerest_rt.cleanup = function()
    local list = _nerest_rt.cleanups
    _nerest_rt.cleanups = {}
    for i = #list, 1, -1 do
        pcall(list[i])
    end
end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")

local atan2 = math.atan2 or function(y, x)
    return math.atan(y, x)
end

local local_player = Players.LocalPlayer
local client = local_player:WaitForChild("PlayerScripts"):WaitForChild("Client")
local client_lib = client:WaitForChild("Lib")
local view = require(client_lib:WaitForChild("View"))

local modal_input = nil
local modal_module = client_lib:FindFirstChild("ModalInput")
if modal_module then
    pcall(function()
        modal_input = require(modal_module)
    end)
end

local tablet_controller = nil
local controllers = client:FindFirstChild("Controllers")
local tablet_module = controllers and controllers:FindFirstChild("TabletController")
if tablet_module then
    pcall(function()
        tablet_controller = require(tablet_module)
    end)
end

local function is_native_ui_open()
    if view.devUi == true or view.spectating == true then
        return true
    end
    if not modal_input then
        local module = client_lib:FindFirstChild("ModalInput")
        if module then
            pcall(function()
                modal_input = require(module)
            end)
        end
    end
    if not tablet_controller then
        local folder = client:FindFirstChild("Controllers")
        local module = folder and folder:FindFirstChild("TabletController")
        if module then
            pcall(function()
                tablet_controller = require(module)
            end)
        end
    end
    if modal_input and type(modal_input.isOpen) == "function" then
        local ok, open = pcall(modal_input.isOpen)
        if ok and open == true then
            return true
        end
    end
    if tablet_controller and type(tablet_controller.isOpen) == "function" then
        local ok, open = pcall(tablet_controller.isOpen)
        if ok and open == true then
            return true
        end
    end
    return false
end

local function load_ui_library(url, fallback)
    local function try_fetch(u)
        if type(u) ~= "string" or u == "" then
            return nil, "empty url"
        end
        for attempt = 1, 2 do
            local ok, body = pcall(function()
                return game:HttpGet(u)
            end)
            if ok and type(body) == "string" and #body > 0 then
                return body, nil
            end
            if attempt == 1 then
                task.wait(0.25)
            else
                return nil, tostring(body)
            end
        end
    end
    local src, err = try_fetch(url)
    if not src and type(fallback) == "string" and fallback ~= "" then
        src, err = try_fetch(fallback)
    end
    if not src then
        return nil, "fetch failed: " .. tostring(err)
    end
    local chunk, cerr = loadstring(src)
    if type(chunk) ~= "function" then
        return nil, "compile failed: " .. tostring(cerr)
    end
    local ok, lib = pcall(chunk)
    if not ok or type(lib) ~= "table" or type(lib.Window) ~= "function" then
        return nil, "invalid library: " .. tostring(lib)
    end
    return lib, nil
end

local Library, lib_err = load_ui_library(GUI_URL, GUI_FALLBACK_URL)
if not Library then
    warn("[nerest] UI Library error: " .. tostring(lib_err))
    return
end

local Window = Library:Window({
    Name = TITLE,
    ToggleKey = TOGGLE_KEY,
    Scale = SCALE,
    CustomFontId = CUSTOM_FONT_ID,
    Position = START_POSITION,
    Version = "0.01",
    DiscordUrl = "https://discord.gg/EjgsNR2jeb",
    View = view,
    IsNativeUiOpen = is_native_ui_open,
    RegisterCleanup = register_rt_cleanup,
    Defaults = {
        silent_aim_enable = true,
        silent_aim_target_zombies = true,
        silent_aim_team_check = true,
        silent_aim_visible = true,
        silent_aim_auto_wall = false,
        silent_aim_bone = "Head",
        silent_aim_priority = "FOV",
        silent_aim_hit_chance = 100,
        silent_aim_fov = 180,
        silent_aim_fov_circle = false,
        silent_aim_whitelist = false,
        silent_aim_whitelist_list = "",
        shotgun_nearest_priority = true,
        spawn_guard_enable = true,
        spawn_guard_warmup = true,
        spawn_guard_zone = true,
        spawn_guard_grace = 2,
        spawn_guard_radius = 25,
        target_ignore_shield = true,
        esp_enable = true,
        esp_team_check = true,
        esp_zombies = true,
        esp_include_zombies = true,
        esp_chams = true,
        esp_visible_check = false,
        esp_box = true,
        esp_box_style = "Corner",
        esp_health_bar = true,
        esp_name = true,
        esp_distance = true,
        esp_weapon = true,
        esp_snaplines = false,
        esp_snapline_origin = "Bottom",
        esp_chams_fill = 68,
        esp_chams_outline = 8,
        esp_max_distance = 0,
        esp_visible_color = "Purple",
        esp_hidden_color = "Red",
        fov_circle_color = "Purple",
        fov_circle_filled = false,
        fov_circle_thickness = 1.5,
        tracers_enable = false,
        tracers_color = "Purple",
        tracers_thickness = 2,
        gun_chams_enable = false,
        gun_chams_style = "Glow",
        gun_chams_color = "Cyan",
        gun_chams_color2 = "Purple",
        gun_chams_fill = 55,
        gun_chams_speed = 6,
        gun_chams_outline = true,
        gun_chams_others = true,
        hit_sound_enable = false,
        hit_chams_enable = false,
        hit_screen_enable = false,
        hurt_effect_enable = false,
        hit_notify_enable = false,
        hit_visual_enable = false,
        hit_text_enable = false,
        shoot_sound_enable = false,
        shoot_sound_type = "Ping",
        movement_speed_hack = false,
        movement_speed = 48,
        movement_noclip = false,
        movement_phone_fly = false,
        movement_fly_speed = 80,
        movement_jump_power = false,
        movement_jump_power_value = 75,
        movement_high_jump = false,
        movement_no_jump_cooldown = false,
        movement_no_fall_damage = false,
        movement_anti_ragdoll = false,
        movement_anti_stun = false,
        movement_long_jump = false,
        movement_spider = false,
        misc_stealth = true,
        camera_fov_enable = false,
        camera_fov_value = 110,
        camera_no_ads_zoom = false,
        camera_no_bodycam = false,
        camera_third_person = false,
        camera_tp_ads_fp = true,
        camera_tp_distance = 9,
        camera_tp_offset_x = 1.5,
        camera_tp_offset_y = 1.2,
        camera_aspect_enable = false,
        camera_aspect_value = 80,
        viewmodel_offset_enable = false,
        viewmodel_offset_x = 0,
        viewmodel_offset_y = 0,
        viewmodel_offset_z = 0,
        world_fps_display = false,
        world_fps_boost = false,
        world_no_shadows = false,
        world_no_fog = false,
        world_lighting = false,
        world_time = 12,
        world_brightness = 3,
        world_atmosphere = false,
        world_density = 18,
        world_fog_end = 1200,
        world_skybox = false,
        world_sky_style = "Day",
        world_weather = "None",
        world_color_grade = false,
        world_tint_color = "Neutral",
        world_saturation = 25,
        world_contrast = 15,
        skin_changer_enable = false,
        skin_changer_finish = "Chrome",
        skin_changer_use_saved = true,
        skin_changer_per_weapon = true,
        skin_changer_world = true,
        skin_custom_enable = false,
        skin_custom_color = "Cyan",
        skin_custom_material = "Keep",
        skin_custom_reflectance = 15,
        skin_arms_enable = false,
        skin_arms_color = "Obsidian",
        skin_arms_material = "Keep",
        skin_char_enable = false,
        skin_char_color = "Cyan",
        skin_char_material = "Keep",
        spectator_list_enable = true,
        spectator_list_auto_hide = false,
        anti_afk_enable = false,
    },
})

local InfoPage     = Window:Tab({ Name = "Info" })
local RagePage     = Window:Tab({ Name = "Rage", Lazy = true, Preload = true })
local EspPage      = Window:Tab({ Name = "ESP", Lazy = true, Preload = true })
local KeybindsPage = Window:Tab({ Name = "Keybinds" })
local PlayerPage   = Window:Tab({ Name = "Player", Lazy = true, Preload = true })
local SkinsPage    = Window:Tab({ Name = "Skins", Lazy = true, IsSkins = true })
local SettingsPage = Window:Tab({ Name = "Settings" })

Window:BuildInfoTab(InfoPage)
Window:BuildKeybindsTab(KeybindsPage, {
    -- Combat
    { cfg = "bind_silent_aim", target = "silent_aim_enable", label = "Silent aim" },
    { cfg = "bind_aimbot", target = "aimbot_enable", label = "Aimbot" },
    { cfg = "bind_triggerbot", target = "triggerbot_enable", label = "Triggerbot" },
    { cfg = "bind_auto_shoot", target = "auto_shoot_enable", label = "Auto shoot" },
    { cfg = "bind_auto_farm", target = "auto_farm_enable", label = "Auto farm" },
    { cfg = "bind_rcs", target = "rage_rcs_enable", label = "Recoil control" },
    { cfg = "bind_spawn_guard", target = "spawn_guard_enable", label = "Spawn guard" },
    { cfg = "bind_target_hud", target = "target_hud_enable", label = "Target HUD" },

    -- Movement
    { cfg = "bind_fly", target = "movement_phone_fly", label = "Fly" },
    { cfg = "bind_speed_hack", target = "movement_speed_hack", label = "Speed hack" },
    { cfg = "bind_noclip", target = "movement_noclip", label = "Noclip" },
    { cfg = "bind_jump_power", target = "movement_jump_power", label = "Jump power" },
    { cfg = "bind_high_jump", target = "movement_high_jump", label = "High jump" },
    { cfg = "bind_long_jump", target = "movement_long_jump", label = "Long jump" },
    { cfg = "bind_spider", target = "movement_spider", label = "Spider" },
    { cfg = "bind_no_fall", target = "movement_no_fall_damage", label = "No fall damage" },
    { cfg = "bind_no_jump_cd", target = "movement_no_jump_cooldown", label = "No jump cooldown" },
    { cfg = "bind_anti_ragdoll", target = "movement_anti_ragdoll", label = "Anti ragdoll" },
    { cfg = "bind_anti_stun", target = "movement_anti_stun", label = "Anti stun" },

    -- Camera
    { cfg = "bind_third_person", target = "camera_third_person", label = "Third person" },
    { cfg = "bind_custom_fov", target = "camera_fov_enable", label = "Custom FOV" },
    { cfg = "bind_no_ads_zoom", target = "camera_no_ads_zoom", label = "No ADS zoom" },
    { cfg = "bind_clean_lens", target = "camera_no_bodycam", label = "Clean lens" },
})

RagePage:OnBuild(function(page)
    local secSilent = page:Section({ Name = "Silent Aim", Order = 1, Open = true })
    secSilent:Toggle({ Name = "Enable silent aim", Flag = "silent_aim_enable", Default = true })
    secSilent:TogglePair(
        { Name = "Target zombies", Flag = "silent_aim_target_zombies", Default = true },
        { Name = "Team check", Flag = "silent_aim_team_check", Default = true }
    )
    secSilent:TogglePair(
        { Name = "Wall check", Flag = "silent_aim_visible", Default = true },
        { Name = "Auto wall", Flag = "silent_aim_auto_wall", Default = false }
    )
    secSilent:Dropdown({ Label = "Aim part", Flag = "silent_aim_bone", Items = { "Head", "Neck", "Chest", "Closest" }, Default = "Head" })
    secSilent:Dropdown({ Label = "Priority", Flag = "silent_aim_priority", Items = { "FOV", "Distance", "Health" }, Default = "FOV" })
    secSilent:Slider({ Name = "Hit chance", Flag = "silent_aim_hit_chance", Min = 0, Max = 100, Default = 100, Format = "percent" })
    secSilent:Slider({ Name = "Silent aim FOV", Flag = "silent_aim_fov", Min = 0, Max = 360, Default = 180, Format = "deg" })
    secSilent:TogglePair(
        { Name = "FOV circle", Flag = "silent_aim_fov_circle", Default = false },
        { Name = "Whitelist only", Flag = "silent_aim_whitelist", Default = false }
    )
    secSilent:Textbox({ Label = "Whitelist", Flag = "silent_aim_whitelist_list", Default = "", Placeholder = "Player names, comma-separated" })
    secSilent:Toggle({ Name = "Shotgun nearest target", Flag = "shotgun_nearest_priority", Default = true })

    local secGun = page:Section({ Name = "Gun Exploits", Order = 10, Open = true })
    secGun:TogglePair(
        { Name = "No recoil", Flag = "gun_no_recoil", Default = false },
        { Name = "No spread", Flag = "gun_no_spread", Default = false }
    )
    secGun:TogglePair(
        { Name = "No sway", Flag = "gun_no_sway", Default = false },
        { Name = "No camera shake", Flag = "gun_no_camera_shake", Default = false }
    )
    secGun:Toggle({ Name = "Fast equip", Flag = "gun_fast_equip", Default = false })
    secGun:Toggle({ Name = "Full auto", Flag = "gun_full_auto", Default = false })
    secGun:Toggle({ Name = "No fire rate", Flag = "gun_no_fire_rate", Default = false })
    secGun:Toggle({ Name = "No reload", Flag = "gun_no_reload", Default = false })
    secGun:Toggle({ Name = "Debug log", Flag = "gun_weapon_debug", Default = false })

    local secAimbot = page:Section({ Name = "Aimbot", Order = 11, Open = true })
    secAimbot:Toggle({ Name = "Enable aimbot", Flag = "aimbot_enable", Default = false })
    secAimbot:Keybind({ Name = "Aim key", Flag = "aimbot_key", DefaultKey = "LeftAlt", DefaultMode = "Hold", ShowMode = false })
    secAimbot:Dropdown({ Label = "Aim part", Flag = "aimbot_bone", Items = { "Head", "Neck", "Chest", "Closest" }, Default = "Head" })
    secAimbot:Dropdown({ Label = "Priority", Flag = "aimbot_priority", Items = { "FOV", "Distance", "Health" }, Default = "FOV" })
    secAimbot:Toggle({ Name = "FOV circle", Flag = "aimbot_fov_circle", Default = false })
    secAimbot:Slider({ Name = "Smoothness", Flag = "aimbot_smoothness", Min = 1, Max = 50, Default = 18, Format = "x" })
    secAimbot:TogglePair(
        { Name = "Team check", Flag = "aimbot_team_check", Default = true },
        { Name = "Wall check", Flag = "aimbot_wall_check", Default = true }
    )
    secAimbot:Toggle({ Name = "Target zombies", Flag = "aimbot_target_zombies", Default = true })
    secAimbot:Slider({ Name = "Aimbot FOV", Flag = "aimbot_fov", Min = 0, Max = 360, Default = 90, Format = "deg" })
    secAimbot:Toggle({ Name = "Adaptive smoothing", Flag = "aimbot_adaptive", Default = false })

    local secTrigger = page:Section({ Name = "Triggerbot", Order = 12, Open = true })
    secTrigger:Toggle({ Name = "Enable triggerbot", Flag = "triggerbot_enable", Default = false })
    secTrigger:TogglePair(
        { Name = "Hold key", Flag = "triggerbot_hold_key", Default = true },
        { Name = "FOV circle", Flag = "triggerbot_fov_circle", Default = false }
    )
    secTrigger:Keybind({ Name = "Trigger key", Flag = "triggerbot_key", DefaultKey = "LeftControl", DefaultMode = "Hold", ShowMode = false })
    secTrigger:Slider({ Name = "Delay", Flag = "triggerbot_delay", Min = 0, Max = 500, Default = 40, Format = "ms" })
    secTrigger:TogglePair(
        { Name = "Wall check", Flag = "triggerbot_wall_check", Default = true },
        { Name = "Team check", Flag = "triggerbot_team_check", Default = true }
    )
    secTrigger:Toggle({ Name = "Target zombies", Flag = "triggerbot_target_zombies", Default = true })
    secTrigger:Slider({ Name = "Trigger FOV", Flag = "triggerbot_fov", Min = 0, Max = 30, Default = 4, Format = "deg" })

    local secTargetHud = page:Section({ Name = "Target HUD", Order = 14, Open = false })
    secTargetHud:Toggle({ Name = "Show target HUD", Flag = "target_hud_enable", Default = false })

    local secRcs = page:Section({ Name = "RCS settings", Order = 15, Open = false })
    secRcs:Toggle({ Name = "Enable recoil control", Flag = "rage_rcs_enable", Default = false })
    secRcs:Slider({ Name = "RCS Pitch", Flag = "rage_rcs_pitch", Min = 0, Max = 100, Default = 80, Format = "percent" })
    secRcs:Slider({ Name = "RCS Yaw", Flag = "rage_rcs_yaw", Min = 0, Max = 100, Default = 75, Format = "percent" })

    local secAuto = page:Section({ Name = "Auto shoot", Order = 16, Open = true })
    secAuto:Toggle({ Name = "Auto shoot", Flag = "auto_shoot_enable", Default = false })
    secAuto:TogglePair(
        { Name = "Silent (no camera)", Flag = "auto_shoot_silent", Default = true },
        { Name = "Hold key", Flag = "auto_shoot_hold_key", Default = false }
    )
    secAuto:Keybind({ Name = "Auto shoot key", Flag = "auto_shoot_key", DefaultKey = "X", DefaultMode = "Hold", ShowMode = false })
    secAuto:Dropdown({ Label = "Hit part", Flag = "auto_shoot_bone", Items = { "Head", "Neck", "Chest", "Closest" }, Default = "Head" })
    secAuto:Dropdown({ Label = "Priority", Flag = "auto_shoot_priority", Items = { "FOV", "Distance", "Health" }, Default = "FOV" })
    secAuto:Slider({ Name = "Auto FOV", Flag = "auto_shoot_fov", Min = 1, Max = 360, Default = 45, Format = "deg" })
    secAuto:Slider({ Name = "Delay", Flag = "auto_shoot_delay", Min = 0, Max = 500, Default = 30, Format = "ms" })
    secAuto:TogglePair(
        { Name = "Wall check", Flag = "auto_shoot_wall_check", Default = true },
        { Name = "Team check", Flag = "auto_shoot_team_check", Default = true }
    )
    secAuto:Toggle({ Name = "Target zombies", Flag = "auto_shoot_target_zombies", Default = true })
    secAuto:TogglePair(
        { Name = "Auto-ADS sniper", Flag = "sniper_auto_ads", Default = true },
        { Name = "Wait sniper ADS", Flag = "sniper_wait_aim_gate", Default = true }
    )

    local secFarm = page:Section({ Name = "Auto farm", Order = 17, Open = true })
    secFarm:Toggle({ Name = "Auto farm (kills)", Flag = "auto_farm_enable", Default = false })
    secFarm:TogglePair(
        { Name = "Silent hit", Flag = "auto_farm_silent", Default = true },
        { Name = "Roam to target", Flag = "auto_farm_roam", Default = false }
    )
    secFarm:Dropdown({ Label = "Hit part", Flag = "auto_farm_bone", Items = { "Head", "Neck", "Chest", "Closest" }, Default = "Head" })
    secFarm:Dropdown({ Label = "Priority", Flag = "auto_farm_priority", Items = { "FOV", "Distance", "Health" }, Default = "FOV" })
    secFarm:Slider({ Name = "Farm FOV", Flag = "auto_farm_fov", Min = 10, Max = 360, Default = 120, Format = "deg" })
    secFarm:Slider({ Name = "Delay", Flag = "auto_farm_delay", Min = 0, Max = 500, Default = 25, Format = "ms" })
    secFarm:TogglePair(
        { Name = "Wall check", Flag = "auto_farm_wall_check", Default = true },
        { Name = "Team check", Flag = "auto_farm_team_check", Default = true }
    )
    secFarm:Toggle({ Name = "Target zombies", Flag = "auto_farm_target_zombies", Default = true })

    local secGuard = page:Section({ Name = "Spawn guard", Order = 18, Open = true })
    secGuard:Toggle({ Name = "Block on spawn", Flag = "spawn_guard_enable", Default = true })
    secGuard:TogglePair(
        { Name = "Match warmup", Flag = "spawn_guard_warmup", Default = true },
        { Name = "Spawn zone", Flag = "spawn_guard_zone", Default = true }
    )
    secGuard:Slider({ Name = "Grace after spawn", Flag = "spawn_guard_grace", Min = 0, Max = 10, Default = 2, Format = "s" })
    secGuard:Slider({ Name = "Spawn radius", Flag = "spawn_guard_radius", Min = 5, Max = 120, Default = 25, Format = "studs" })

    local secFilter = page:Section({ Name = "Target filter", Order = 20, Open = true })
    secFilter:TogglePair(
        { Name = "Skip shielded", Flag = "target_ignore_shield", Default = true },
        { Name = "ESP [shield]", Flag = "esp_shield_marker", Default = false }
    )
end)

EspPage:OnBuild(function(page)
    local secGen = page:Section({ Name = "General", Order = 1, Open = true })
    secGen:TogglePair(
        { Name = "Enable ESP", Flag = "esp_enable", Default = true },
        { Name = "Team check", Flag = "esp_team_check", Default = true }
    )
    secGen:TogglePair(
        { Name = "Zombies", Flag = "esp_zombies", Default = true },
        { Name = "Include zombies", Flag = "esp_include_zombies", Default = true }
    )
    secGen:TogglePair(
        { Name = "Chams", Flag = "esp_chams", Default = true },
        { Name = "Visible check", Flag = "esp_visible_check", Default = false }
    )
    secGen:ToggleDropdown(
        { Name = "2D Box", Flag = "esp_box", Default = true },
        { Flag = "esp_box_style", Items = { "Corner", "Full" }, Default = "Corner" }
    )
    secGen:TogglePair(
        { Name = "Health bar", Flag = "esp_health_bar", Default = true },
        { Name = "Names", Flag = "esp_name", Default = true }
    )
    secGen:TogglePair(
        { Name = "Distance", Flag = "esp_distance", Default = true },
        { Name = "Weapon", Flag = "esp_weapon", Default = true }
    )
    secGen:ToggleDropdown(
        { Name = "Snaplines", Flag = "esp_snaplines", Default = false },
        { Flag = "esp_snapline_origin", Items = { "Bottom", "Center", "Top" }, Default = "Bottom" }
    )
    secGen:Slider({ Name = "Chams fill transparency", Flag = "esp_chams_fill", Min = 0, Max = 100, Default = 68, Format = "percent" })
    secGen:Slider({ Name = "Chams outline transparency", Flag = "esp_chams_outline", Min = 0, Max = 100, Default = 8, Format = "percent" })
    secGen:Slider({ Name = "Max distance", Flag = "esp_max_distance", Min = 0, Max = 1000, Default = 0, Format = "m" })

    local secColors = page:Section({ Name = "Colors", Order = 5, Open = true })
    secColors:DropdownPair(
        { Flag = "esp_visible_color", Items = { "Purple", "Cyan", "Green", "Blue", "Yellow", "Red", "White" }, Default = "Purple" },
        { Flag = "esp_hidden_color", Items = { "Purple", "Cyan", "Green", "Blue", "Yellow", "Red", "White" }, Default = "Red" }
    )

    local secFovVis = page:Section({ Name = "FOV Circle", Order = 5.5, Open = false })
    secFovVis:DropdownToggle(
        { Flag = "fov_circle_color", Items = { "Purple", "Cyan", "Green", "Blue", "Yellow", "Red", "White" }, Default = "Purple" },
        { Name = "Filled", Flag = "fov_circle_filled", Default = false }
    )
    secFovVis:Slider({ Name = "Thickness", Flag = "fov_circle_thickness", Min = 1, Max = 4, Default = 1.5, Format = "px" })

    local secTracers = page:Section({ Name = "Bullet Tracers", Order = 6, Open = false })
    secTracers:Toggle({ Name = "Enable bullet tracers", Flag = "tracers_enable", Default = false })
    secTracers:Dropdown({ Label = "Color", Flag = "tracers_color", Items = { "Purple", "Green", "Blue", "Yellow", "Red", "White" }, Default = "Purple" })
    secTracers:Slider({ Name = "Thickness", Flag = "tracers_thickness", Min = 1, Max = 8, Default = 2, Format = "px" })

    local secGunChams = page:Section({ Name = "Weapon Visuals", Order = 7, Open = true })
    secGunChams:Toggle({ Name = "Enable weapon chams", Flag = "gun_chams_enable", Default = false })
    secGunChams:Dropdown({ Label = "Style", Flag = "gun_chams_style", Items = { "Glow", "Outline", "Pulse", "Rainbow", "Gradient", "Neon" }, Default = "Glow" })
    secGunChams:Dropdown({ Label = "Color", Flag = "gun_chams_color", Items = { "Cyan", "Purple", "Green", "Blue", "Yellow", "Red", "White", "Pink", "Orange", "Ice", "Lime", "Gold" }, Default = "Cyan" })
    secGunChams:Dropdown({ Label = "Second color", Flag = "gun_chams_color2", Items = { "Cyan", "Purple", "Green", "Blue", "Yellow", "Red", "White", "Pink", "Orange", "Ice", "Lime", "Gold" }, Default = "Purple" })
    secGunChams:Slider({ Name = "Fill", Flag = "gun_chams_fill", Min = 0, Max = 100, Default = 55, Format = "percent" })
    secGunChams:Slider({ Name = "Animation speed", Flag = "gun_chams_speed", Min = 1, Max = 20, Default = 6, Format = "x" })
    secGunChams:TogglePair(
        { Name = "Outline", Flag = "gun_chams_outline", Default = true },
        { Name = "Others guns", Flag = "gun_chams_others", Default = true }
    )

    local secHitFx = page:Section({ Name = "Hit Effects", Order = 8, Open = false })
    secHitFx:TogglePair(
        { Name = "Hit sound", Flag = "hit_sound_enable", Default = false },
        { Name = "Hit chams", Flag = "hit_chams_enable", Default = false }
    )
    secHitFx:TogglePair(
        { Name = "Hit screen", Flag = "hit_screen_enable", Default = false },
        { Name = "Hurt effect", Flag = "hurt_effect_enable", Default = false }
    )
    secHitFx:TogglePair(
        { Name = "Hit notify", Flag = "hit_notify_enable", Default = false },
        { Name = "Hit visual", Flag = "hit_visual_enable", Default = false }
    )
    secHitFx:Toggle({ Name = "Hit text", Flag = "hit_text_enable", Default = false })

    local secShootSound = page:Section({ Name = "Shoot Sound", Order = 9, Open = false })
    secShootSound:Toggle({ Name = "Enable shoot sound", Flag = "shoot_sound_enable", Default = false })
    secShootSound:Dropdown({ Label = "Sound", Flag = "shoot_sound_type", Items = { "Ping", "Click", "Swoosh", "Thud" }, Default = "Ping" })

    local secSpecHud = page:Section({ Name = "Spectator List", Order = 10, Open = true })
    secSpecHud:TogglePair(
        { Name = "Show spectator list", Flag = "spectator_list_enable", Default = true },
        { Name = "Hide when empty", Flag = "spectator_list_auto_hide", Default = false }
    )
end)

PlayerPage:OnBuild(function(page)
    local secMove = page:Section({ Name = "Movement", Order = 1, Open = true })
    secMove:TogglePair(
        { Name = "Speed hack", Flag = "movement_speed_hack", Default = false },
        { Name = "Noclip", Flag = "movement_noclip", Default = false }
    )
    secMove:Slider({ Name = "Walk speed", Flag = "movement_speed", Min = 16, Max = 48, Default = 48, Format = "m" })
    secMove:Toggle({ Name = "Fly", Flag = "movement_phone_fly", Default = false })
    secMove:Slider({ Name = "Fly speed", Flag = "movement_fly_speed", Min = 20, Max = 200, Default = 80, Format = "m" })
    secMove:TogglePair(
        { Name = "Jump power", Flag = "movement_jump_power", Default = false },
        { Name = "High jump", Flag = "movement_high_jump", Default = false }
    )
    secMove:Slider({ Name = "Jump power", Flag = "movement_jump_power_value", Min = 25, Max = 150, Default = 75, Format = "m" })
    secMove:TogglePair(
        { Name = "Long jump", Flag = "movement_long_jump", Default = false },
        { Name = "No fall damage", Flag = "movement_no_fall_damage", Default = false }
    )
    secMove:TogglePair(
        { Name = "No jump cooldown", Flag = "movement_no_jump_cooldown", Default = false },
        { Name = "Spider", Flag = "movement_spider", Default = false }
    )
    secMove:TogglePair(
        { Name = "Anti ragdoll", Flag = "movement_anti_ragdoll", Default = false },
        { Name = "Anti stun", Flag = "movement_anti_stun", Default = false }
    )
    secMove:Toggle({ Name = "Stealth (anti-kick)", Flag = "misc_stealth", Default = true })

    local secCam = page:Section({ Name = "Camera & FOV", Order = 11, Open = true })
    secCam:TogglePair(
        { Name = "Custom FOV", Flag = "camera_fov_enable", Default = false },
        { Name = "No ADS zoom", Flag = "camera_no_ads_zoom", Default = false }
    )
    secCam:Slider({ Name = "Field of view", Flag = "camera_fov_value", Min = 60, Max = 140, Default = 110, Format = "deg" })
    secCam:TogglePair(
        { Name = "Aspect ratio", Flag = "camera_aspect_enable", Default = false },
        { Name = "Clean lens", Flag = "camera_no_bodycam", Default = false }
    )
    secCam:Slider({ Name = "Stretch scale", Flag = "camera_aspect_value", Min = 50, Max = 150, Default = 80, Format = "percent" })
    secCam:Toggle({ Name = "Viewmodel offset", Flag = "viewmodel_offset_enable", Default = false })
    secCam:Slider({ Name = "Viewmodel X", Flag = "viewmodel_offset_x", Min = -2, Max = 2, Default = 0, Format = "m" })
    secCam:Slider({ Name = "Viewmodel Y", Flag = "viewmodel_offset_y", Min = -2, Max = 2, Default = 0, Format = "m" })
    secCam:Slider({ Name = "Viewmodel Z", Flag = "viewmodel_offset_z", Min = -3, Max = 2, Default = 0, Format = "m" })
    secCam:TogglePair(
        { Name = "Third person", Flag = "camera_third_person", Default = false },
        { Name = "1st-person on ADS", Flag = "camera_tp_ads_fp", Default = true }
    )
    secCam:Slider({ Name = "TP distance", Flag = "camera_tp_distance", Min = 3, Max = 22, Default = 9, Format = "m1" })
    secCam:Slider({ Name = "TP side offset", Flag = "camera_tp_offset_x", Min = -4, Max = 4, Default = 1.5, Format = "m1" })
    secCam:Slider({ Name = "TP height", Flag = "camera_tp_offset_y", Min = -2, Max = 5, Default = 1.2, Format = "m1" })

    local secWorld = page:Section({ Name = "World Visuals", Order = 12, Open = false })
    secWorld:Toggle({ Name = "Lighting", Flag = "world_lighting", Default = false })
    secWorld:Slider({ Name = "Time of day", Flag = "world_time", Min = 0, Max = 24, Default = 12, Format = "h" })
    secWorld:Slider({ Name = "Brightness", Flag = "world_brightness", Min = 0, Max = 20, Default = 3, Format = "x" })
    secWorld:Toggle({ Name = "Atmosphere", Flag = "world_atmosphere", Default = false })
    secWorld:Slider({ Name = "Fog density", Flag = "world_density", Min = 0, Max = 40, Default = 18, Format = "percent" })
    secWorld:Slider({ Name = "Fog distance", Flag = "world_fog_end", Min = 100, Max = 5000, Default = 1200, Format = "m" })
    secWorld:Dropdown({ Label = "Weather", Flag = "world_weather", Items = { "None", "Rain", "Snow" }, Default = "None" })
    secWorld:Toggle({ Name = "Skybox", Flag = "world_skybox", Default = false })
    secWorld:Dropdown({ Label = "Sky style", Flag = "world_sky_style", Items = { "Day", "Night", "Sunset" }, Default = "Day" })
    secWorld:TogglePair(
        { Name = "No fog", Flag = "world_no_fog", Default = false },
        { Name = "No shadows", Flag = "world_no_shadows", Default = false }
    )
    secWorld:TogglePair(
        { Name = "FPS boost", Flag = "world_fps_boost", Default = false },
        { Name = "FPS display", Flag = "world_fps_display", Default = false }
    )
    secWorld:ToggleDropdown(
        { Name = "Color correction", Flag = "world_color_grade", Default = false },
        { Flag = "world_tint_color", Items = { "Neutral", "Lavender", "Cold", "Warm", "Emerald", "Crimson" }, Default = "Neutral" }
    )
    secWorld:Slider({ Name = "Saturation", Flag = "world_saturation", Min = -100, Max = 100, Default = 25, Format = "percent" })
    secWorld:Slider({ Name = "Contrast", Flag = "world_contrast", Min = -50, Max = 100, Default = 15, Format = "percent" })

    local secUtil = page:Section({ Name = "Utility", Order = 13, Open = false })
    secUtil:Toggle({ Name = "Anti AFK", Flag = "anti_afk_enable", Default = false })
    secUtil:Label(string.format("Place: %d  |  Players: %d/%d\nJob: %s", game.PlaceId, #Players:GetPlayers(), Players.MaxPlayers, tostring(game.JobId)), { Height = 34, Wrapped = true })
    secUtil:Button({ Name = "Copy Job ID", Callback = function()
        local text = tostring(game.JobId)
        if type(setclipboard) == "function" then
            pcall(setclipboard, text)
        elseif type(toclipboard) == "function" then
            pcall(toclipboard, text)
        end
    end })
    secUtil:Button({ Name = "Rejoin", Callback = function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Players.LocalPlayer)
    end })
    secUtil:Button({ Name = "New server", Callback = function()
        TeleportService:Teleport(game.PlaceId, Players.LocalPlayer)
    end })
    secUtil:Button({ Name = "Open Skin Browser", Callback = function()
        SkinsPage:Select()
    end })
end)

SkinsPage:OnBuild(function(page)
    Window:BuildSkinsTab(page)
end)

do
    local secCrosshair = SettingsPage:Section({ Name = "Crosshair", Order = 1, Open = true })
    secCrosshair:TogglePair(
        { Name = "Enable crosshair", Flag = "crosshair_enabled", Default = true },
        { Name = "Center dot", Flag = "crosshair_dot", Default = true }
    )
    secCrosshair:Slider({ Name = "Crosshair size", Flag = "crosshair_size", Min = 1, Max = 30, Default = 8, Format = "px" })
    secCrosshair:Slider({ Name = "Thickness", Flag = "crosshair_thickness", Min = 0.5, Max = 5, Default = 1, Format = "px" })
    secCrosshair:Slider({ Name = "Gap", Flag = "crosshair_gap", Min = 0, Max = 20, Default = 3, Format = "px" })
    secCrosshair:Dropdown({ Label = "Color", Flag = "crosshair_color", Items = { "White", "Black", "Red", "Green", "Blue", "Purple", "Yellow" }, Default = "White" })

    local secPerf = SettingsPage:Section({ Name = "Game perf", Order = 2, Open = true })
    secPerf:Toggle({ Name = "Super FPS boost", Flag = "gameperf_boost", Default = false })
    secPerf:TogglePair(
        { Name = "No effects", Flag = "gameperf_effects", Default = false },
        { Name = "No lights", Flag = "gameperf_lights", Default = false }
    )
    secPerf:TogglePair(
        { Name = "No post fx", Flag = "gameperf_postfx", Default = false },
        { Name = "No water", Flag = "gameperf_water", Default = false }
    )
    secPerf:TogglePair(
        { Name = "No shadows", Flag = "gameperf_shadows", Default = false },
        { Name = "Flat materials", Flag = "gameperf_lowmat", Default = false }
    )
    secPerf:TogglePair(
        { Name = "Low graphics level", Flag = "gameperf_settings", Default = false },
        { Name = "No textures", Flag = "gameperf_textures", Default = false }
    )
    secPerf:TogglePair(
        { Name = "No cast shadows", Flag = "gameperf_castshadow", Default = false },
        { Name = "No decorations", Flag = "gameperf_decorations", Default = false }
    )
    secPerf:Toggle({ Name = "Potato mode (max FPS)", Flag = "gameperf_super", Default = false })

    local secRender = SettingsPage:Section({ Name = "Rendering", Order = 3, Open = true })
    secRender:TogglePair(
        { Name = "FPS boost", Flag = "render_fps_boost", Default = false },
        { Name = "Fullbright", Flag = "render_fullbright", Default = false }
    )

    Window:BuildStyleAndConfigSections(SettingsPage, 4, 5)
end

local Gui = Window:Init()
local COL = Gui.COL

local menuToggleEntry = Gui.config_entries and Gui.config_entries["bind_menu_toggle"]
if menuToggleEntry and menuToggleEntry.ctrl then
    local oldKey = menuToggleEntry.ctrl.key
    if oldKey == "MouseButton2" or oldKey == "Delete" or oldKey == "Insert" or oldKey == "None" then
        menuToggleEntry.ctrl.setBind("RightShift", "Toggle", false)
    end
end

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local config_entries = Gui.config_entries
local cfg_val = Gui.cfg_val
local cfg_gen = Gui.cfg_gen
local shared = ReplicatedStorage:WaitForChild("Shared")
local aim_ray = require(client_lib:WaitForChild("AimRay"))
local weapons = require(shared:WaitForChild("Weapons"))
local shared_core = shared:WaitForChild("Core")
local tuning = require(shared:WaitForChild("Tuning"))
local fire_mode = require(shared_core:WaitForChild("FireMode"))
local weapon_state = require(shared_core:WaitForChild("WeaponState"))
local aim_gate = require(shared_core:WaitForChild("AimGate"))
local pellets = require(shared_core:WaitForChild("Pellets"))
local jump_core = require(shared_core:WaitForChild("Jump"))
local camera_shake = require(shared_core:WaitForChild("CameraShake"))
local scope_sway = require(shared_core:WaitForChild("ScopeSway"))
local tune_live = require(client_lib:WaitForChild("TuneLive"))
local weapon_fx = require(client_lib:WaitForChild("WeaponFx"))
local gun_finish = require(shared:WaitForChild("GunFinish"))
local finish_config = nil
pcall(function() finish_config = require(shared:WaitForChild("Config"):WaitForChild("FinishConfig")) end)

local function get_checkbox(key)
    return cfg_val[key] == true
end

local function get_slider(key, default)
    local v = cfg_val[key]
    if v ~= nil then
        return v
    end
    local entry = config_entries[key]
    return entry and entry.ctrl.value or default
end

local function get_dropdown(key, default)
    local v = cfg_val[key]
    if v ~= nil then
        return v
    end
    local entry = config_entries[key]
    return entry and entry.ctrl.value or default
end

local function get_textbox(key, default)
    local v = cfg_val[key]
    if v ~= nil then
        return v
    end
    local entry = config_entries[key]
    return entry and entry.ctrl.value or default
end

local function get_keybind(key)
    local entry = config_entries[key]
    return entry and entry.ctrl or nil
end

local function is_key_down(name)
    if not name or name == "" or name == "None" then
        return false
    end
    if name == "MouseButton2" then
        return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    end
    if name == "MouseButton3" then
        return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton3)
    end
    local ok, key_code = pcall(function()
        return Enum.KeyCode[name]
    end)
    return ok and key_code ~= Enum.KeyCode.Unknown and UserInputService:IsKeyDown(key_code)
end

local ignore_cache = {
    character = nil,
    base = nil,
    next_refresh = 0,
    version = 0,
    applied_version = -1,
    applied_excluded = nil
}

local function get_ignore_base()
    local now = os.clock()
    local character = local_player.Character

    if ignore_cache.base and ignore_cache.character == character and now < ignore_cache.next_refresh then
        return ignore_cache.base, ignore_cache.version
    end

    local base = ignore_cache.base or {}
    table.clear(base)
    local effects = workspace:FindFirstChild("Effects")

    if effects then
        table.insert(base, effects)
    end
    local zombie_rigs = workspace:FindFirstChild("TF_ZombieRigs")
    if zombie_rigs then
        table.insert(base, zombie_rigs)
    end
    local zombie_corpses = workspace:FindFirstChild("TF_ZombieCorpses")
    if zombie_corpses then
        table.insert(base, zombie_corpses)
    end
    if character then
        table.insert(base, character)
    end

    local camera = workspace.CurrentCamera

    if camera then
        table.insert(base, camera)
    end

    ignore_cache.base = base
    ignore_cache.character = character
    ignore_cache.next_refresh = now + 0.5
    ignore_cache.version += 1

    return base, ignore_cache.version
end

local visibility_ray = RaycastParams.new()
visibility_ray.FilterType = Enum.RaycastFilterType.Exclude
visibility_ray.IgnoreWater = true

local char_info_cache = setmetatable({}, { __mode = "k" })
local frame_vis_cache = {}
local esp_vis_cache = setmetatable({}, { __mode = "k" })

local function get_char_info(character)
    local now = os.clock()
    local info = char_info_cache[character]
    if info and (now - info.at <= 1.5) and character.Parent ~= nil and (not info.humanoid or info.humanoid.Parent == character) then
        return info
    end

    local player = Players:GetPlayerFromCharacter(character)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local head = character:FindFirstChild("Head")
    local root = character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart or head
    local upper_torso = character:FindFirstChild("UpperTorso")
    local torso = character:FindFirstChild("Torso")
    local neck = character:FindFirstChild("Neck")
    if neck and not neck:IsA("BasePart") then
        neck = nil
    end

    local zombie_folder = workspace:FindFirstChild("TF_ZombieRigs")
    local zombie_corpses = workspace:FindFirstChild("TF_ZombieCorpses")
    local is_zombie = (zombie_folder ~= nil and character:IsDescendantOf(zombie_folder))
        or (ReplicatedStorage:GetAttribute("TF_MatchMode") == "Zombies" and CollectionService:HasTag(character, "TF_BotRig"))
    local is_corpse = CollectionService:HasTag(character, "TF_Corpse")
        or character:GetAttribute("TF_ZombieRagdoll") ~= nil
        or (zombie_corpses ~= nil and character:IsDescendantOf(zombie_corpses))

    info = {
        at = now,
        player = player,
        humanoid = humanoid,
        head = head,
        root = root,
        upper_torso = upper_torso,
        torso = torso,
        neck = neck,
        name = player and player.DisplayName or character.Name,
        account_name = player and string.lower(player.Name) or "",
        team = player and player:GetAttribute("TF_Team") or character:GetAttribute("TF_Team"),
        is_zombie = is_zombie,
        is_corpse = is_corpse
    }
    char_info_cache[character] = info
    return info
end

local function get_character_team(character)
    local info = char_info_cache[character]
    if info then
        return info.team
    end
    local player = Players:GetPlayerFromCharacter(character)
    return player and player:GetAttribute("TF_Team") or character:GetAttribute("TF_Team")
end

local function get_character_name(character)
    local info = char_info_cache[character]
    if info then
        return info.name
    end
    local player = Players:GetPlayerFromCharacter(character)
    return player and player.DisplayName or character.Name
end

local function is_zombie_character(character)
    local info = char_info_cache[character]
    if info then
        return info.is_zombie
    end
    local zombie_folder = workspace:FindFirstChild("TF_ZombieRigs")
    if zombie_folder and character:IsDescendantOf(zombie_folder) then
        return true
    end
    return ReplicatedStorage:GetAttribute("TF_MatchMode") == "Zombies" and CollectionService:HasTag(character, "TF_BotRig")
end

local function get_current_weapon()
    local character = local_player.Character
    local weapon_name = character and character:GetAttribute("TF_WeaponName")
    if type(weapon_name) ~= "string" or weapon_name == "" then
        return nil
    end
    return weapons.get(weapon_name)
end

local function is_shotgun_weapon(weapon)
    weapon = weapon or get_current_weapon()
    return type(weapon) == "table" and type(weapon.Pellets) == "table"
end

local target_scan_cache = {}
local target_scan_at = {}
local last_fallback_scan = 0
local fallback_characters_cache = {}

local function get_target_characters(include_teammates, include_zombies, fresh)
    local cache_key = (include_teammates and "t" or "n") .. (include_zombies and "z" or "n")
    local now_scan = os.clock()
    local cached = not fresh and target_scan_cache[cache_key] or nil
    if cached and (now_scan - (target_scan_at[cache_key] or 0) <= 0.12) then
        return cached
    end

    local characters = {}
    local seen = {}
    local local_team = local_player:GetAttribute("TF_Team")
    local free_for_all = ReplicatedStorage:GetAttribute("TF_MatchFfa") == true
    local zombie_mode = ReplicatedStorage:GetAttribute("TF_MatchMode") == "Zombies"
    local in_match = local_player:GetAttribute("TF_InMatch") == true

    if not free_for_all and not zombie_mode and type(local_team) ~= "string" and not in_match then
        -- outside of a match attributes are missing: still allow a relaxed scan below
        free_for_all = true
    end

    local function consider(character, team)
        if seen[character] or character == local_player.Character or not character:IsA("Model") then
            return
        end
        if not include_teammates and not free_for_all and type(local_team) == "string" and team == local_team then
            return
        end
        seen[character] = true
        table.insert(characters, character)
    end

    for _, player in Players:GetPlayers() do
        local character = player.Character

        if player ~= local_player and character then
            -- relaxed: some lobbies never set TF_InMatch on other players
            consider(character, player:GetAttribute("TF_Team") or character:GetAttribute("TF_Team"))
        end
    end

    for _, character in CollectionService:GetTagged("TF_BotRig") do
        if character:IsA("Model") then
            consider(character, character:GetAttribute("TF_Team"))
        end
    end

    if include_zombies then
        local zombie_folder = workspace:FindFirstChild("TF_ZombieRigs")
        if zombie_folder then
            for _, character in zombie_folder:GetChildren() do
                if character:IsA("Model")
                    and character:GetAttribute("TF_ZombieRagdoll") == nil
                    and (character:FindFirstChildOfClass("Humanoid")
                        or character:FindFirstChildOfClass("AnimationController")
                        or character.PrimaryPart ~= nil
                        or character:FindFirstChild("Head") ~= nil) then
                    consider(character, character:GetAttribute("TF_Team"))
                end
            end
        end
    end

    if #characters == 0 and in_match then
        local now = os.clock()
        if now - last_fallback_scan >= 10.0 then
            last_fallback_scan = now
            table.clear(fallback_characters_cache)
            for _, child in workspace:GetChildren() do
                if child:IsA("Model") and child:FindFirstChildOfClass("Humanoid") then
                    table.insert(fallback_characters_cache, child)
                end
            end
        end
        for _, descendant in fallback_characters_cache do
            if descendant.Parent then
                local player = Players:GetPlayerFromCharacter(descendant)
                local team = player and player:GetAttribute("TF_Team") or descendant:GetAttribute("TF_Team")
                consider(descendant, team)
            end
        end
    end

    target_scan_cache[cache_key] = characters
    target_scan_at[cache_key] = now_scan

    return characters
end

local function is_teammate(character)
    local local_team = local_player:GetAttribute("TF_Team")
    if ReplicatedStorage:GetAttribute("TF_MatchFfa") == true or type(local_team) ~= "string" then
        return false
    end
    return get_character_team(character) == local_team
end

local function is_position_visible(position, character, cache_key)
    if character and cache_key then
        local cached = frame_vis_cache[character]
        if cached and cached.key == cache_key then
            return cached.visible
        end
    end

    local camera = workspace.CurrentCamera

    if not camera then
        return false
    end

    local origin = view.camCF.Position

    if origin.Magnitude < 0.01 then
        origin = camera.CFrame.Position
    end

    local direction = position - origin

    if direction.Magnitude <= 0.05 then
        if character and cache_key then
            frame_vis_cache[character] = { key = cache_key, visible = true }
        end
        return true
    end

    local base, ver = get_ignore_base()
    if ignore_cache.applied_version ~= ver or ignore_cache.applied_excluded ~= character then
        local count = #base
        if character then
            base[count + 1] = character
        end
        visibility_ray.FilterDescendantsInstances = base
        base[count + 1] = nil
        ignore_cache.applied_version = ver
        ignore_cache.applied_excluded = character
    end

    local hit = workspace:Raycast(origin, direction, visibility_ray)
    local visible = hit == nil
    if character and cache_key then
        frame_vis_cache[character] = { key = cache_key, visible = visible }
    end

    return visible
end

local function get_aim_part(character, camera, bone)
    local info = get_char_info(character)
    if bone == "Chest" then
        return info.upper_torso or info.torso or info.root
    end

    if bone == "Neck" then
        return info.neck or info.head
    end

    if bone == "Closest" then
        local cam_pos = camera.CFrame.Position
        local best_part = nil
        local best_distance = math.huge
        local p1, p2, p3, p4 = info.head, info.upper_torso, info.torso, info.root
        if p1 and p1:IsA("BasePart") then
            local d = (p1.Position - cam_pos).Magnitude
            if d < best_distance then best_part = p1; best_distance = d end
        end
        if p2 and p2:IsA("BasePart") then
            local d = (p2.Position - cam_pos).Magnitude
            if d < best_distance then best_part = p2; best_distance = d end
        end
        if p3 and p3:IsA("BasePart") then
            local d = (p3.Position - cam_pos).Magnitude
            if d < best_distance then best_part = p3; best_distance = d end
        end
        if p4 and p4:IsA("BasePart") then
            local d = (p4.Position - cam_pos).Magnitude
            if d < best_distance then best_part = p4; best_distance = d end
        end
        return best_part
    end

    return info.head or info.root
end

local function get_weapon_range()
    local character = local_player.Character
    local weapon_name = character and character:GetAttribute("TF_WeaponName")
    local weapon = weapon_name and weapons.get(weapon_name)

    return weapon and weapon.Range or 1000
end

local function is_whitelisted(character)
    if not get_checkbox("silent_aim_whitelist") then
        return true
    end
    local raw = string.lower(get_textbox("silent_aim_whitelist_list", ""))
    local target_name = string.lower(get_character_name(character))
    local player = Players:GetPlayerFromCharacter(character)
    local account_name = player and string.lower(player.Name) or ""
    for entry in raw:gmatch("[^,]+") do
        local name = entry:match("^%s*(.-)%s*$")
        if name ~= "" and (name == target_name or name == account_name) then
            return true
        end
    end
    return false
end

local shield_cache = setmetatable({}, { __mode = "k" })
local aim_part_cache = setmetatable({}, { __mode = "k" })

-- spawn protection: TF_SpawnProt holds the server timestamp the shield ends at
local function frame_server_now()
    local now = shield_cache.__now

    if now == nil then
        now = workspace:GetServerTimeNow()
        shield_cache.__now = now
    end

    return now
end

local function is_character_shielded(character)
    local cached = shield_cache[character]

    if cached ~= nil then
        return cached
    end

    local shielded = character:FindFirstChild("ForceField") ~= nil

    if not shielded then
        local until_at = character:GetAttribute("TF_SpawnProt")

        if type(until_at) == "number" then
            -- sane window: a spawn shield lasts seconds, a stamp days away must not
            -- silently disable every shot
            local left = until_at - frame_server_now()
            shielded = left > 0 and left <= 60
        end
    end

    shield_cache[character] = shielded

    return shielded
end

local function find_target(options)
    local camera = workspace.CurrentCamera
    if not camera then
        return nil
    end
    local origin = view.camCF.Position
    if origin.Magnitude < 0.01 then
        origin = camera.CFrame.Position
    end
    local fov = options.fov or 180
    local fov_origin = options.fov_origin or camera.CFrame.Position
    local bone = options.bone or "Head"
    local max_distance = options.max_distance or get_weapon_range()
    local priority = options.priority or "FOV"
    local ignore_shield = get_checkbox("target_ignore_shield")
    local best_target = nil
    local best_score = math.huge

    local frame = os.clock()
    local part_cache = aim_part_cache

    for _, character in get_target_characters(not options.team_check, options.target_zombies) do
        local info = get_char_info(character)
        local humanoid = info.humanoid
        local alive = if humanoid then humanoid.Health > 0 else (info.is_zombie and character.Parent ~= nil and character:GetAttribute("TF_ZombieRagdoll") == nil)
        if not alive or info.is_corpse or character:FindFirstChild("ForceField") then
            continue
        end
        if ignore_shield and is_character_shielded(character) then
            -- spawn protection: the server rejects these hits (ClaimShield), do not waste shots
            continue
        end
        if options.whitelist and not is_whitelisted(character) then
            continue
        end
        local cached_part = part_cache[character]

        if cached_part and (frame - cached_part.at > 0.02 or not cached_part.part or not cached_part.part.Parent) then
            cached_part = nil
        end

        local part

        if cached_part and cached_part.bone == bone then
            part = cached_part.part
        else
            part = get_aim_part(character, camera, bone)
            part_cache[character] = { at = frame, bone = bone, part = part }
        end

        if not part then
            continue
        end
        local position = part.Position
        local delta = position - origin
        local distance = delta.Magnitude
        if distance > max_distance then
            continue
        end

        local angle = 0
        if fov < 180 or priority == "FOV" or options.need_angle then
            local aim_delta = position - fov_origin
            if aim_delta.Magnitude > 0.001 then
                angle = math.deg(math.acos(math.clamp(aim_delta.Unit:Dot(camera.CFrame.LookVector), -1, 1)))
            end
            if fov < 180 and angle > fov then
                continue
            end
        end

        local score = angle
        if priority == "Distance" then
            score = distance
        elseif priority == "Health" then
            score = humanoid and (humanoid.Health / math.max(humanoid.MaxHealth, 1)) or 1
        end
        if score >= best_score then
            continue
        end

        local visible = true
        if options.wall_check or options.auto_wall then
            visible = is_position_visible(position, character, bone)
            if options.wall_check and not visible and not options.auto_wall then
                continue
            end
        end

        best_score = score
        best_target = {
            character = character,
            part = part,
            position = position,
            distance = distance,
            angle = angle,
            humanoid = humanoid,
            visible = visible
        }
    end

    if best_target and options.hit_chance and options.hit_chance < 100 and math.random(1, 100) > options.hit_chance then
        return nil
    end
    return best_target
end

local spawn_guard = {
    blocked = false,
    spawn_position = nil,
    live_at = 0,
    last_life = nil
}

local function spawn_guard_active()
    return get_checkbox("spawn_guard_enable") and spawn_guard.blocked == true
end

function update_spawn_guard(now)
    local character = local_player.Character
    local life = local_player:GetAttribute("TF_Life")
    local phase = local_player:GetAttribute("TF_MatchPhase")

    if life ~= spawn_guard.last_life then
        spawn_guard.last_life = life

        if life == "Live" then
            spawn_guard.live_at = now
        end
        if life == "Live" or life == "Spawning" then
            local root = character and character:FindFirstChild("HumanoidRootPart")
            spawn_guard.spawn_position = root and root.Position or nil
        end
    end

    if not get_checkbox("spawn_guard_enable") then
        spawn_guard.blocked = false
        return
    end

    if get_checkbox("spawn_guard_warmup") and type(phase) == "string" and phase ~= "Live" then
        spawn_guard.blocked = true
        return
    end

    if type(life) == "string" and life ~= "Live" and life ~= "NoViewmodel" then
        spawn_guard.blocked = true
        return
    end

    if now - spawn_guard.live_at < get_slider("spawn_guard_grace", 2) then
        spawn_guard.blocked = true
        return
    end

    if get_checkbox("spawn_guard_zone") and spawn_guard.spawn_position then
        local root = character and character:FindFirstChild("HumanoidRootPart")

        if not root then
            spawn_guard.blocked = true
            return
        end
        if (root.Position - spawn_guard.spawn_position).Magnitude <= get_slider("spawn_guard_radius", 25) then
            spawn_guard.blocked = true
            return
        end
    end

    spawn_guard.blocked = false
end

local function get_effective_priority(base_priority)
    if get_checkbox("shotgun_nearest_priority") and is_shotgun_weapon() then
        return "Distance"
    end
    return base_priority
end

local function get_silent_aim_target()
    if not get_checkbox("silent_aim_enable") or spawn_guard_active() then
        return nil
    end
    return find_target({
        fov = get_slider("silent_aim_fov", 180),
        bone = get_dropdown("silent_aim_bone", "Head"),
        priority = get_effective_priority(get_dropdown("silent_aim_priority", "FOV")),
        team_check = get_checkbox("silent_aim_team_check"),
        wall_check = get_checkbox("silent_aim_visible"),
        auto_wall = get_checkbox("silent_aim_auto_wall"),
        target_zombies = get_checkbox("silent_aim_target_zombies"),
        whitelist = true,
        hit_chance = get_slider("silent_aim_hit_chance", 100)
    })
end

local function get_character_from_part(part)
    if not part or not part:IsA("BasePart") then
        return nil
    end
    local model = part:FindFirstAncestorOfClass("Model")
    while model and not model:FindFirstChildOfClass("Humanoid") do
        model = model:FindFirstAncestorOfClass("Model")
    end
    return model
end

local net_folder = ReplicatedStorage:WaitForChild("TacticalFpNet", 10)
local auto_shoot_target = nil
local auto_shoot_target_until = 0

local function auto_shoot_wants_silent()
    return (get_checkbox("auto_shoot_enable") and get_checkbox("auto_shoot_silent"))
        or (get_checkbox("auto_farm_enable") and get_checkbox("auto_farm_silent"))
end

local function auto_shoot_wall_check()
    if get_checkbox("auto_farm_enable") then
        return get_checkbox("auto_farm_wall_check")
    end

    return get_checkbox("auto_shoot_wall_check")
end

local function get_shot_target()
    if spawn_guard_active() then
        return nil
    end

    if auto_shoot_wants_silent()
        and auto_shoot_target
        and os.clock() <= auto_shoot_target_until then
        -- re-read the part position: the snapshot is up to a few frames old on moving targets
        local part = auto_shoot_target.part
        local humanoid = auto_shoot_target.humanoid
        local alive = if humanoid then humanoid.Health > 0 else (is_zombie_character(auto_shoot_target.character) and auto_shoot_target.character:GetAttribute("TF_ZombieRagdoll") == nil)

        if auto_shoot_target.character.Parent and part and part.Parent
            and alive
            and not (get_checkbox("target_ignore_shield") and is_character_shielded(auto_shoot_target.character))
            and (not auto_shoot_wall_check()
                or is_position_visible(part.Position, auto_shoot_target.character)) then
            return {
                character = auto_shoot_target.character,
                humanoid = humanoid,
                part = part,
                position = part.Position,
                distance = auto_shoot_target.distance
            }
        end

        return nil
    end

    if get_checkbox("silent_aim_enable") then
        return get_silent_aim_target()
    end

    return nil
end

local last_shot_target = nil

local weapon_features = (function()
local silent_shot_active = false

local live_weapon_state = nil
local live_weapon_config = nil

local server_gate_shot = false
local bypass_move_spread = false
local silent_fire_correction = nil
local silent_target_eye_dir = nil
local last_shot_eye_dir = nil

local function spread_disabled()
    return get_checkbox("gun_no_spread") or silent_shot_active
end

_nerest_rt.originals = _nerest_rt.originals or {}
local function rt_save_orig(tbl, key, tag)
    if _nerest_rt.originals[tag] == nil then
        _nerest_rt.originals[tag] = tbl[key]
    end
    return _nerest_rt.originals[tag]
end
local function rt_hook(tbl, key, tag, wrapper)
    local orig = rt_save_orig(tbl, key, tag)
    tbl[key] = wrapper
    register_rt_cleanup(function()
        if tbl[key] == wrapper then
            tbl[key] = orig
        end
    end)
    return orig
end
local function rt_lazy_hook(tbl, key, tag, wrapper)
    local orig = rt_save_orig(tbl, key, tag)
    if type(tbl) ~= "table" or type(orig) ~= "function" then
        return function() end
    end
    local active = false
    register_rt_cleanup(function()
        if active and tbl[key] == wrapper then
            tbl[key] = orig
        end
        active = false
    end)
    return function(want)
        want = want == true
        if want == active then
            return
        end
        active = want
        tbl[key] = want and wrapper or orig
    end
end

local original_aim_gate_cone = rt_save_orig(aim_gate, "cone", "aim_gate.cone")
local original_aim_gate_spread = rt_save_orig(aim_gate, "spreadDeg", "aim_gate.spreadDeg")
local original_move_spread = rt_save_orig(aim_gate, "moveSpread", "aim_gate.moveSpread")
local original_air_spread = rt_save_orig(jump_core, "airSpread", "jump_core.airSpread")

local function precompensate_cone(x, y, z, deg, seed)
    if type(deg) ~= "number" or deg ~= deg or deg <= 0 or deg == math.huge then
        return x, y, z
    end

    local bx, by, bz = x, y, z
    local best_bx, best_by, best_bz = x, y, z
    local best_dot = -2

    for _ = 1, 14 do
        local cx, cy, cz = original_aim_gate_cone(bx, by, bz, deg, seed)
        local dot = cx * x + cy * y + cz * z

        if dot > best_dot then
            best_dot = dot
            best_bx, best_by, best_bz = bx, by, bz
        end
        if dot >= 0.9999999999 then
            break
        end

        bx = bx + (x - cx)
        by = by + (y - cy)
        bz = bz + (z - cz)
        local len = math.sqrt(bx * bx + by * by + bz * bz)

        if len < 0.000001 then
            break
        end

        bx, by, bz = bx / len, by / len, bz / len
    end

    return best_bx, best_by, best_bz
end

local set_aim_gate_cone = rt_lazy_hook(aim_gate, "cone", "aim_gate.cone", function(x, y, z, deg, seed)
    if (silent_shot_active or get_checkbox("gun_no_spread")) and type(x) == "number" and type(y) == "number" and type(z) == "number" then
        local base_x, base_y, base_z = precompensate_cone(x, y, z, deg, seed)
        local eye_dir = nil

        -- eye_dir (Fire arg 8) is NEVER passed through AimGate.cone on the server:
        -- bending it by hipfire spread (8..13 deg) caused the server eye-ray check to reject sniper hits.
        if silent_shot_active and typeof(silent_target_eye_dir) == "Vector3" and silent_target_eye_dir.Magnitude > 0.001 then
            eye_dir = silent_target_eye_dir
        end

        silent_fire_correction = {
            dir = Vector3.new(base_x, base_y, base_z),
            eye_dir = eye_dir
        }
        _nerest_rt.fire_pending = silent_fire_correction
        return x, y, z
    end
    return original_aim_gate_cone(x, y, z, deg, seed)
end)

local set_aim_gate_spread = rt_lazy_hook(aim_gate, "spreadDeg", "aim_gate.spreadDeg", function(hip, ads, gate, move, aim_secs, speed, sprinting)
    if gate ~= nil then
        server_gate_shot = true
    end
    if (gate ~= nil or server_gate_shot) and (silent_shot_active or cfg_val.gun_no_spread == true) then
        bypass_move_spread = true
        local ok, result = pcall(original_aim_gate_spread, hip, ads, gate, move, aim_secs, speed, sprinting)
        bypass_move_spread = false
        if ok then
            return result
        end
    end
    if cfg_val.gun_no_spread == true or silent_shot_active then
        return 0
    end
    return original_aim_gate_spread(hip, ads, gate, move, aim_secs, speed, sprinting)
end)

local set_move_spread = rt_lazy_hook(aim_gate, "moveSpread", "aim_gate.moveSpread", function(...)
    if bypass_move_spread or server_gate_shot then
        return original_move_spread(...)
    end
    if cfg_val.gun_no_spread == true or silent_shot_active then
        return 0
    end
    return original_move_spread(...)
end)

local set_air_spread = rt_lazy_hook(jump_core, "airSpread", "jump_core.airSpread", function(...)
    if server_gate_shot then
        return original_air_spread(...)
    end
    if cfg_val.gun_no_spread == true or silent_shot_active or cfg_val.movement_phone_fly == true then
        return 0
    end
    return original_air_spread(...)
end)

local silent_spread_backups = {}
local silent_spread_fields = { "HipSpread", "AdsSpread", "Bloom", "BloomAds", "MoveSpread" }

local function suppress_silent_spread(weapon)
    if type(weapon) ~= "table" or weapon.ServerAimGate then
        return
    end
    local backup = silent_spread_backups[weapon]
    if not backup then
        backup = { values = {}, refs = 0 }
        for _, field in silent_spread_fields do
            backup.values[field] = weapon[field]
        end
        silent_spread_backups[weapon] = backup
    end
    backup.refs += 1
    for _, field in silent_spread_fields do
        weapon[field] = 0
    end
    task.defer(function()
        backup.refs -= 1
        if backup.refs <= 0 then
            for field, value in backup.values do
                weapon[field] = value
            end
            silent_spread_backups[weapon] = nil
        end
    end)
end

local fire_remote = net_folder and net_folder:FindFirstChild("Fire")
_nerest_rt.fire_remote = fire_remote
_nerest_rt.fire_pending = nil
register_rt_cleanup(function()
    _nerest_rt.fire_pending = nil
end)

local function ensure_fire_namecall_hook()
    if fire_remote then
        _nerest_rt.fire_remote = fire_remote
    end
    if _nerest_rt.fire_hook_installed or _nerest_rt.fire_hook_installing then
        return
    end
    _nerest_rt.fire_hook_installing = true
    task.spawn(function()
        if not fire_remote and net_folder then
            fire_remote = net_folder:WaitForChild("Fire", 10)
            _nerest_rt.fire_remote = fire_remote
        end
        if not fire_remote then
            _nerest_rt.fire_hook_installing = false
            return
        end

        local _rawequal = rawequal
        local _getnamecallmethod = getnamecallmethod

        if type(hookmetamethod) == "function" and type(_getnamecallmethod) == "function" then
            local original_namecall
            local ok = pcall(function()
                original_namecall = hookmetamethod(game, "__namecall", function(self, ...)
                    local correction = _nerest_rt.fire_pending
                    if not correction then
                        return original_namecall(self, ...)
                    end
                    if _rawequal(self, _nerest_rt.fire_remote) and _getnamecallmethod() == "FireServer" then
                        _nerest_rt.fire_pending = nil
                        local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10 = ...
                        return original_namecall(self, a1, correction.dir, a3, a4, a5, a6, a7, correction.eye_dir or a8, a9, a10)
                    end
                    return original_namecall(self, ...)
                end)
            end)
            if ok and type(original_namecall) == "function" then
                _nerest_rt.fire_hook_installed = true
                _nerest_rt.fire_hook_installing = false
                return
            end
        end

        if type(getrawmetatable) == "function" and type(setreadonly) == "function" and type(_getnamecallmethod) == "function" then
            local ok, mt = pcall(getrawmetatable, game)
            if ok and type(mt) == "table" then
                local original_namecall = mt.__namecall
                if type(original_namecall) == "function" then
                    pcall(setreadonly, mt, false)
                    mt.__namecall = function(self, ...)
                        local correction = _nerest_rt.fire_pending
                        if not correction then
                            return original_namecall(self, ...)
                        end
                        if _rawequal(self, _nerest_rt.fire_remote) and _getnamecallmethod() == "FireServer" then
                            _nerest_rt.fire_pending = nil
                            local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10 = ...
                            return original_namecall(self, a1, correction.dir, a3, a4, a5, a6, a7, correction.eye_dir or a8, a9, a10)
                        end
                        return original_namecall(self, ...)
                    end
                    pcall(setreadonly, mt, true)
                    _nerest_rt.fire_hook_installed = true
                end
            end
        end
        _nerest_rt.fire_hook_installing = false
    end)
end
local tracer_colors = {
    Purple = Color3.fromRGB(175, 80, 255),
    Cyan = Color3.fromRGB(60, 225, 255),
    Green = Color3.fromRGB(60, 255, 90),
    Blue = Color3.fromRGB(60, 140, 255),
    Yellow = Color3.fromRGB(255, 230, 70),
    Red = Color3.fromRGB(255, 60, 60),
    White = Color3.fromRGB(255, 255, 255)
}
local tracer_objects = {}

local function spawn_tracer(origin, direction, range, raycast_params)
    if direction.Magnitude < 0.001 then
        return
    end
    local start_pos = view.muzzlePos or origin
    local endpoint = origin + direction * range
    local result = workspace:Raycast(origin, direction * range, raycast_params)
    if result then
        endpoint = result.Position
    end
    if (endpoint - start_pos).Magnitude < 0.1 then
        return
    end
    local color = tracer_colors[get_dropdown("tracers_color", "Purple")] or tracer_colors.Purple
    local width = get_slider("tracers_thickness", 2) * 0.065
    local holder = Instance.new("Part")
    holder.Name = "nerest_bullet_tracer"
    holder.Anchored = true
    holder.CanCollide = false
    holder.CanQuery = false
    holder.CanTouch = false
    holder.Transparency = 1
    holder.Size = Vector3.new(0.05, 0.05, 0.05)
    holder.CFrame = CFrame.identity
    holder.Parent = workspace
    local att0 = Instance.new("Attachment")
    att0.WorldPosition = start_pos
    att0.Parent = holder
    local att1 = Instance.new("Attachment")
    att1.WorldPosition = endpoint
    att1.Parent = holder
    local beam = Instance.new("Beam")
    beam.Attachment0 = att0
    beam.Attachment1 = att1
    beam.FaceCamera = true
    beam.LightEmission = 1
    beam.LightInfluence = 0
    beam.Brightness = 3.2
    beam.Width0 = width * 0.45
    beam.Width1 = width
    beam.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
        ColorSequenceKeypoint.new(0.25, color),
        ColorSequenceKeypoint.new(1, color)
    })
    beam.Transparency = NumberSequence.new(0.08)
    beam.Parent = holder
    local impact = nil
    if result then
        impact = Instance.new("Part")
        impact.Name = "nerest_impact"
        impact.Shape = Enum.PartType.Ball
        impact.Anchored = true
        impact.CanCollide = false
        impact.CanQuery = false
        impact.CanTouch = false
        impact.Material = Enum.Material.Neon
        impact.Color = color
        impact.Size = Vector3.new(width * 2.6, width * 2.6, width * 2.6)
        impact.Position = endpoint
        impact.Transparency = 0.1
        impact.Parent = holder
    end
    table.insert(tracer_objects, { holder = holder, beam = beam, impact = impact, duration = 0.38, expires = os.clock() + 0.38 })
end

local function update_tracers()
    if #tracer_objects == 0 then
        return
    end
    local now = os.clock()
    for index = #tracer_objects, 1, -1 do
        local tracer = tracer_objects[index]
        local remaining = tracer.expires - now
        if remaining <= 0 or not tracer.holder.Parent then
            tracer.holder:Destroy()
            table.remove(tracer_objects, index)
        else
            local alpha = 1 - (remaining / tracer.duration)
            tracer.beam.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, math.clamp(0.35 + alpha * 0.65, 0, 1)),
                NumberSequenceKeypoint.new(1, math.clamp(alpha, 0, 1))
            })
            if tracer.impact then
                tracer.impact.Transparency = math.clamp(alpha, 0, 1)
            end
        end
    end
end

local apply_shot_weapon_overrides
local original_aim_shot = rt_save_orig(aim_ray, "shot", "aim_ray.shot")
local aim_hook_active = false

-- Silent aim without touching remotes: WeaponController calls AimRay.shot() for every
-- shot and uses its result as (origin, direction, eyeOrigin, eyeDirection). Spread is
-- zeroed while our direction is used, so nothing re-bends the vector.
-- The hook is only attached while silent aim / silent hit is enabled, otherwise the
-- game owns AimRay.shot and aiming behaves stock.
local function silent_shot_hook(weapon, range, raycast_params, head)
    local ok, origin, direction, eye_origin, eye_direction = pcall(function()
        if apply_shot_weapon_overrides then
            pcall(apply_shot_weapon_overrides, weapon)
        end

        local base_origin, base_direction, base_eye_origin, base_eye_direction = original_aim_shot(weapon, range, raycast_params, head)
        local target = get_shot_target()

        if not target then
            last_shot_target = nil
            last_shot_eye_dir = base_eye_direction
            return base_origin, base_direction, base_eye_origin, base_eye_direction
        end

        if typeof(base_origin) ~= "Vector3" then
            base_origin = view.camCF.Position
            if base_origin.Magnitude < 0.01 and workspace.CurrentCamera then
                base_origin = workspace.CurrentCamera.CFrame.Position
            end
        end
        if typeof(base_eye_origin) ~= "Vector3" then
            base_eye_origin = base_origin
        end

        local target_position = target.position
        local delta = target_position - base_origin

        if delta.Magnitude < 0.1 then
            last_shot_target = nil
            last_shot_eye_dir = base_eye_direction
            return base_origin, base_direction, base_eye_origin, base_eye_direction
        end

        local shot_direction = delta.Unit
        local eye_delta = target_position - base_eye_origin
        local eye_direction = eye_delta.Magnitude > 0.1 and eye_delta.Unit or shot_direction

        last_shot_target = target.character
        silent_shot_active = true
        silent_fire_correction = nil
        _nerest_rt.fire_pending = nil
        silent_target_eye_dir = eye_direction
        last_shot_eye_dir = eye_direction
        pcall(suppress_silent_spread, weapon)

        task.defer(function()
            silent_shot_active = false
            silent_fire_correction = nil
            _nerest_rt.fire_pending = nil
            silent_target_eye_dir = nil
        end)

        if get_checkbox("tracers_enable") then
            pcall(spawn_tracer, base_origin, shot_direction, range, raycast_params)
        end

        return base_origin, shot_direction, base_eye_origin, eye_direction
    end)

    if not ok then
        return original_aim_shot(weapon, range, raycast_params, head)
    end

    return origin, direction, eye_origin, eye_direction
end

-- one permanent wrapper: dispatches to the silent path only while silent aim / silent hit / farm actually want it
local function aim_shot_counted(weapon, range, raycast_params, head)
    server_gate_shot = type(weapon) == "table" and weapon.ServerAimGate ~= nil
    silent_fire_correction = nil
    _nerest_rt.fire_pending = nil
    last_shot_eye_dir = nil

    task.defer(function()
        server_gate_shot = false
        silent_fire_correction = nil
        _nerest_rt.fire_pending = nil
        last_shot_eye_dir = nil
    end)

    if aim_hook_active then
        return silent_shot_hook(weapon, range, raycast_params, head)
    end

    local base_origin, base_direction, base_eye_origin, base_eye_direction = original_aim_shot(weapon, range, raycast_params, head)
    last_shot_eye_dir = base_eye_direction
    return base_origin, base_direction, base_eye_origin, base_eye_direction
end

local set_aim_shot = rt_lazy_hook(aim_ray, "shot", "aim_ray.shot", aim_shot_counted)

local sync_dynamic_hooks
local function update_aim_hook()
    aim_hook_active = cfg_val.silent_aim_enable == true
        or (cfg_val.auto_shoot_enable == true and cfg_val.auto_shoot_silent == true)
        or (cfg_val.auto_farm_enable == true and cfg_val.auto_farm_silent == true)
    if aim_hook_active or cfg_val.gun_no_spread then
        ensure_fire_namecall_hook()
    end
    if sync_dynamic_hooks then
        sync_dynamic_hooks()
    end
end

local TUNING_NONE = {}
local ZERO_MOVE_SPREAD = { FreeSpeed = 0, PerStud = 0, Max = 0 }
local tuning_memo = {}
local tuning_memo_gen = -1
local tuning_any_active = false

local function refresh_tuning_cache()
    tuning_memo_gen = cfg_gen.n
    table.clear(tuning_memo)
    tuning_any_active = cfg_val.gun_no_recoil == true
        or cfg_val.gun_no_spread == true
        or cfg_val.gun_no_camera_shake == true
        or cfg_val.movement_no_jump_cooldown == true
        or cfg_val.movement_no_fall_damage == true
        or cfg_val.camera_fov_enable == true
        or cfg_val.camera_no_ads_zoom == true
        or cfg_val.camera_no_bodycam == true
end

local function compute_tuning_override(key)
    if cfg_val.gun_no_recoil then
        if key == "Weapon.AimWanderDeg" or key:match("%.DriftRightDeg$") then
            return 0
        end
        if key:find("Recoil", 1, true) and not (key:find("Sound", 1, true) or key:find("Volume", 1, true) or key:match("Pitch$")) then
            return 0
        end
    end
    if cfg_val.gun_no_spread then
        if key == "Jump.AirSpreadDeg" or key == "Pellets.SpreadDeg"
            or key:match("%.HipSpread$")
            or key:match("%.AdsSpread$")
            or key:match("%.Bloom$")
            or key:match("%.BloomAds$") then
            return 0
        end
    end
    if cfg_val.gun_no_camera_shake then
        if key == "Weapon.CamShakeScale" or key == "ComfortCfg.ShotShakeScale" or key == "ComfortCfg.FirePunchScale" or key == "ComfortCfg.HitShakeScale" then
            return 0
        end
        if key == "CameraShake.Enabled" then
            return false
        end
    end
    if cfg_val.movement_no_jump_cooldown then
        if key == "Jump.CooldownMin" or key == "Jump.CooldownMax" then
            return 0
        end
    end
    if cfg_val.movement_no_fall_damage and key == "Jump.FallKill.Enabled" then
        return false
    end
    if cfg_val.camera_fov_enable then
        if key == "Camera.LensMode" then
            return "Vertical"
        end
        if key == "Camera.FieldOfView" or key == "Camera.HorizontalFov" then
            return cfg_val.camera_fov_value or 110
        end
        if key == "Camera.MaxVerticalFov" then
            return 150
        end
    end
    if cfg_val.camera_no_ads_zoom and key == "Camera.AdsZoomScale" then
        return 0
    end
    if cfg_val.camera_no_bodycam then
        if key == "Bodycam.Enabled" or key == "Bodycam.LensMaskEnabled" or key == "Bodycam.DirtEnabled" or key == "Bodycam.MagDofEnabled" or key == "Bodycam.LowHealthEnabled" then
            return false
        end
        if key == "Bodycam.VignetteIntensity" or key == "Bodycam.VignetteStrength" or key == "Bodycam.FringeAlpha" or key == "Bodycam.LensMaskStrength" or key == "Bodycam.DirtMaxAlpha" then
            return 0
        end
    end
    return TUNING_NONE
end

local original_tuning_get = rt_save_orig(tuning, "get", "tuning.get")
local set_tuning_get = rt_lazy_hook(tuning, "get", "tuning.get", function(key, default)
    if cfg_gen.n ~= tuning_memo_gen then
        refresh_tuning_cache()
    end

    if silent_shot_active and key == "ShotSpread.Enabled" then
        return true
    end

    if not tuning_any_active then
        return original_tuning_get(key, default)
    end

    if cfg_val.gun_no_spread then
        if key == "ShotSpread.Enabled" then
            return server_gate_shot and true or false
        end
        if server_gate_shot and key == "Jump.AirSpreadDeg" then
            return original_tuning_get(key, default)
        end
        if type(key) == "string" and key:sub(-11) == ".MoveSpread" then
            if type(default) == "table" then
                return ZERO_MOVE_SPREAD
            end
            return 0
        end
    end

    local cached = tuning_memo[key]
    if cached == nil then
        cached = compute_tuning_override(key)
        tuning_memo[key] = cached
    end
    if cached ~= TUNING_NONE then
        return cached
    end
    return original_tuning_get(key, default)
end)

local original_ready_after_landing = rt_save_orig(jump_core, "readyAfterLanding", "jump_core.readyAfterLanding")
local set_jump_ready = rt_lazy_hook(jump_core, "readyAfterLanding", "jump_core.readyAfterLanding", function(landed_at, ...)
    if cfg_val.movement_no_jump_cooldown then
        return landed_at
    end
    return original_ready_after_landing(landed_at, ...)
end)

local original_jump_decide = rt_save_orig(jump_core, "decide", "jump_core.decide")
local set_jump_decide = rt_lazy_hook(jump_core, "decide", "jump_core.decide", function(state, crouch_stands_up)
    if cfg_val.movement_no_jump_cooldown and type(state) == "table" then
        local copy = table.clone(state)
        copy.readyAt = copy.now
        return original_jump_decide(copy, crouch_stands_up)
    end
    return original_jump_decide(state, crouch_stands_up)
end)

local live_fire_mode_auto = nil
local live_fire_mode_weapon = nil

local original_fire_mode_is_auto = rt_save_orig(fire_mode, "isAuto", "fire_mode.isAuto")
local set_fire_mode_auto = rt_lazy_hook(fire_mode, "isAuto", "fire_mode.isAuto", function(weapon, ...)
    local result
    if cfg_val.gun_full_auto then
        result = true
    else
        result = original_fire_mode_is_auto(weapon, ...)
    end
    if type(weapon) == "table" then
        live_fire_mode_weapon = weapon.Name
        live_fire_mode_auto = result == true
    end
    return result
end)

local original_weapon_interval = rt_save_orig(weapon_state, "interval", "weapon_state.interval")
local set_weapon_interval = rt_lazy_hook(weapon_state, "interval", "weapon_state.interval", function(config)
    if cfg_val.gun_no_fire_rate then
        local base = original_weapon_interval(config)
        if cfg_val.misc_stealth and type(base) == "number" and base > 0 then
            return base * 0.8
        end
        return 0.02
    end
    return original_weapon_interval(config)
end)

local original_pellet_build = rt_save_orig(pellets, "build", "pellets.build")
local set_pellets_build = rt_lazy_hook(pellets, "build", "pellets.build", function(...)
    local result = original_pellet_build(...)
    if cfg_val.gun_no_spread and type(result) == "table" then
        result.SpreadDeg = 0
        result.Jitter = 0
    end
    return result
end)

local original_pellet_directions = rt_save_orig(pellets, "directions", "pellets.directions")
local set_pellets_dir = rt_lazy_hook(pellets, "directions", "pellets.directions", function(config, seed, x, y, z)
    if silent_shot_active or cfg_val.gun_no_spread then
        local directions = { { x, y, z } }
        for index = 2, config.Count or 1 do
            directions[index] = directions[1]
        end
        return directions
    end
    return original_pellet_directions(config, seed, x, y, z)
end)

local original_weapon_update = rt_save_orig(weapon_state, "update", "weapon_state.update")
local set_weapon_update = rt_lazy_hook(weapon_state, "update", "weapon_state.update", function(state, config, now, ...)
    if type(state) == "table" and type(config) == "table" then
        live_weapon_state = state
        live_weapon_config = config
    end
    return original_weapon_update(state, config, now, ...)
end)

local original_can_fire = rt_save_orig(weapon_state, "canFire", "weapon_state.canFire")
local set_can_fire = rt_lazy_hook(weapon_state, "canFire", "weapon_state.canFire", function(state, config, now, rate_scale, latency_scale, ...)
    if type(state) == "table" and type(config) == "table" then
        live_weapon_state = state
        live_weapon_config = config
    end
    if cfg_val.gun_no_reload then
        view.reloadKind = nil
        view.reloadT = 0
        view.magState = "in"
        if type(state) == "table" and state.reloadKind then
            state.reloadKind = nil
            state.reloadClip = nil
            state.reloadEnd = 0
            state.rackEnd = 0
            state.reloadVariant = nil
        end
    end
    if cfg_val.gun_no_fire_rate and not cfg_val.misc_stealth and type(state) == "table" then
        state.nextShot = 0
    end
    return original_can_fire(state, config, now, rate_scale, latency_scale, ...)
end)

local original_camera_shake_sample = rt_save_orig(camera_shake, "sample", "camera_shake.sample")
local set_camera_shake = rt_lazy_hook(camera_shake, "sample", "camera_shake.sample", function(state, ...)
    if cfg_val.gun_no_camera_shake then
        if type(state) == "table" and type(state.active) == "table" then
            table.clear(state.active)
        end
        return 0, 0, 0
    end
    return original_camera_shake_sample(state, ...)
end)

local original_scope_sway_amount = rt_save_orig(scope_sway, "amount", "scope_sway.amount")
local set_scope_sway_amt = rt_lazy_hook(scope_sway, "amount", "scope_sway.amount", function(...)
    if cfg_val.gun_no_sway then
        return 0
    end
    return original_scope_sway_amount(...)
end)

local original_scope_sway_offset = rt_save_orig(scope_sway, "offset", "scope_sway.offset")
local set_scope_sway_off = rt_lazy_hook(scope_sway, "offset", "scope_sway.offset", function(...)
    if cfg_val.gun_no_sway then
        return 0, 0
    end
    return original_scope_sway_offset(...)
end)

local original_tune_live_gun = rt_save_orig(tune_live, "gun", "tune_live.gun")
local set_tune_gun = rt_lazy_hook(tune_live, "gun", "tune_live.gun", function(prefix, gun, suffix, default)
    if not cfg_val.rage_rcs_enable and not cfg_val.gun_no_recoil then
        return original_tune_live_gun(prefix, gun, suffix, default)
    end
    local value = original_tune_live_gun(prefix, gun, suffix, default)
    if cfg_val.gun_no_recoil and suffix:find("Recoil", 1, true)
        and not (suffix:find("Recover", 1, true) or suffix:find("Sound", 1, true) or suffix:find("Volume", 1, true)) then
        return 0
    end
    if cfg_val.rage_rcs_enable then
        local pitch_rcs = (cfg_val.rage_rcs_pitch or 80) / 100
        local yaw_rcs = (cfg_val.rage_rcs_yaw or 75) / 100
        local scale
        if suffix == ".Recoil.Gain" then
            scale = 1 - math.max(pitch_rcs, yaw_rcs)
        elseif suffix == ".Recoil.Climb" then
            scale = 1 - pitch_rcs
        elseif suffix == ".Recoil.Drift" then
            scale = 1 - yaw_rcs
        end
        if scale ~= nil and scale ~= 1 and type(value) == "number" then
            return value * scale
        end
    end
    return value
end)

local sway_zero_row = {}
local sway_zero_fields = {
    "MaxDeg", "Inertia", "BreathDeg", "BobX", "BobY", "BobRoll", "WalkScale", "CantDeg"
}

local original_tune_live_sway = rt_save_orig(tune_live, "sway", "tune_live.sway")
local set_tune_sway = rt_lazy_hook(tune_live, "sway", "tune_live.sway", function(weapon)
    local row = original_tune_live_sway(weapon)
    if cfg_val.gun_no_sway ~= true or type(row) ~= "table" then
        return row
    end
    -- reuse one table instead of cloning a row on every call
    local copy = sway_zero_row

    table.clear(copy)
    for key, value in pairs(row) do
        copy[key] = value
    end
    for _, field in ipairs(sway_zero_fields) do
        copy[field] = 0
    end

    return copy
end)

local shoot_sound_ids = {
    Ping = "rbxasset://sounds/impact_water.mp3",
    Click = "rbxasset://sounds/action_footsteps_plastic.mp3",
    Swoosh = "rbxasset://sounds/action_falling.ogg",
    Thud = "rbxasset://sounds/action_jump_land.mp3"
}
local original_play_local_sound = rt_save_orig(weapon_fx, "playLocalSound", "weapon_fx.playLocalSound")
local set_play_local_sound = rt_lazy_hook(weapon_fx, "playLocalSound", "weapon_fx.playLocalSound", function(sound_id, volume, pitch)
    if get_checkbox("shoot_sound_enable") then
        local character = local_player.Character
        local weapon_name = character and character:GetAttribute("TF_WeaponName")
        local weapon = weapon_name and weapons.get(weapon_name)
        local sounds = weapon and weapon.Sounds
        local fire_sounds = type(sounds) == "table" and type(sounds.Fire) == "table" and sounds.Fire or {}
        local replacement = shoot_sound_ids[get_dropdown("shoot_sound_type", "Ping")]
        if replacement and (table.find(fire_sounds, sound_id) or type(sounds) == "table" and sound_id == sounds.Tail) then
            sound_id = replacement
        end
    end
    return original_play_local_sound(sound_id, volume, pitch)
end)

sync_dynamic_hooks = function()
    local no_spread = cfg_val.gun_no_spread == true
    local need_silent_spread = aim_hook_active or no_spread
    local need_hit_fx = cfg_val.tracers_enable == true
        or cfg_val.hit_sound_enable == true
        or cfg_val.hit_chams_enable == true
        or cfg_val.hit_screen_enable == true
        or cfg_val.hit_notify_enable == true
        or cfg_val.hit_visual_enable == true
        or cfg_val.hit_text_enable == true
    local need_auto_fire = cfg_val.auto_shoot_enable == true
        or cfg_val.auto_farm_enable == true
        or cfg_val.triggerbot_enable == true

    set_aim_gate_cone(need_silent_spread)
    set_aim_gate_spread(need_silent_spread)
    set_move_spread(need_silent_spread)
    set_air_spread(need_silent_spread or cfg_val.movement_phone_fly == true)
    set_pellets_build(no_spread)
    set_pellets_dir(need_silent_spread)
    set_aim_shot(aim_hook_active or need_hit_fx)

    set_tuning_get(
        aim_hook_active
        or cfg_val.gun_no_recoil == true
        or no_spread
        or cfg_val.gun_no_camera_shake == true
        or cfg_val.movement_no_jump_cooldown == true
        or cfg_val.movement_no_fall_damage == true
        or cfg_val.camera_fov_enable == true
        or cfg_val.camera_no_ads_zoom == true
        or cfg_val.camera_no_bodycam == true
    )

    set_jump_ready(cfg_val.movement_no_jump_cooldown == true)
    set_jump_decide(cfg_val.movement_no_jump_cooldown == true)
    set_fire_mode_auto(cfg_val.gun_full_auto == true or need_auto_fire)
    set_weapon_interval(cfg_val.gun_no_fire_rate == true)

    local need_wep_state = cfg_val.gun_no_reload == true or cfg_val.gun_no_fire_rate == true or need_auto_fire
    set_weapon_update(need_wep_state)
    set_can_fire(need_wep_state)

    set_camera_shake(cfg_val.gun_no_camera_shake == true)
    set_scope_sway_amt(cfg_val.gun_no_sway == true)
    set_scope_sway_off(cfg_val.gun_no_sway == true)
    set_tune_sway(cfg_val.gun_no_sway == true)
    set_tune_gun(cfg_val.gun_no_recoil == true or cfg_val.rage_rcs_enable == true)
    set_play_local_sound(cfg_val.shoot_sound_enable == true)
end
sync_dynamic_hooks()

local weapon_overrides = {}
local function apply_weapon_override(feature, weapon, field, value)
    if type(weapon) ~= "table" then
        return
    end
    weapon_overrides[feature] = weapon_overrides[feature] or {}
    local fields = weapon_overrides[feature]
    fields[weapon] = fields[weapon] or {}
    if fields[weapon][field] == nil then
        fields[weapon][field] = weapon[field]
    end
    weapon[field] = value
end

local function restore_weapon_override(feature)
    local fields = weapon_overrides[feature]
    if not fields then
        return
    end
    for weapon, values in fields do
        for field, value in values do
            weapon[field] = value
        end
    end
    weapon_overrides[feature] = nil
end

local recoil_overrides = {}
local recoil_zero_fields = {
    "Gain", "Climb", "Drift", "Pitch", "Back", "Yaw", "Roll",
    "CamPitch", "CamYaw", "CamRoll", "ShakeAdd", "ShakeMax", "DriftRightDeg",
    "Recover", "Punch", "PunchScale", "ShakePitchDeg", "ShakeYawDeg", "ShakeRollDeg"
}

local function apply_recoil_override(weapon)
    local recoil = weapon.Recoil
    if type(recoil) ~= "table" then
        return
    end
    local backup = recoil_overrides[recoil]
    if not backup then
        backup = {}
        recoil_overrides[recoil] = backup
    end
    for _, field in ipairs(recoil_zero_fields) do
        if backup[field] == nil then
            backup[field] = recoil[field]
        end
        if type(recoil[field]) == "number" then
            recoil[field] = 0
        end
    end
end

local function restore_recoil_overrides()
    for recoil, backup in pairs(recoil_overrides) do
        for field, value in pairs(backup) do
            recoil[field] = value
        end
    end
    table.clear(recoil_overrides)
end

local pellet_overrides = {}
local function apply_pellet_override(weapon)
    local pellet = weapon.Pellets
    if type(pellet) ~= "table" then
        return
    end
    local backup = pellet_overrides[pellet]
    if not backup then
        backup = {}
        pellet_overrides[pellet] = backup
    end
    for _, field in ipairs({ "SpreadDeg", "Jitter" }) do
        if backup[field] == nil then
            backup[field] = pellet[field]
        end
        if type(pellet[field]) == "number" then
            pellet[field] = 0
        end
    end
end

local function restore_pellet_overrides()
    for pellet, backup in pairs(pellet_overrides) do
        for field, value in pairs(backup) do
            pellet[field] = value
        end
    end
    table.clear(pellet_overrides)
end

local weapon_debug_next = 0

local function update_weapon_debug(now)
    if not get_checkbox("gun_weapon_debug") or now < weapon_debug_next then
        return
    end
    weapon_debug_next = now + 1

    local character = local_player.Character
    local weapon_name = character and character:GetAttribute("TF_WeaponName")
    local weapon = weapon_name and weapons.get(weapon_name)
    local recoil = weapon and weapon.Recoil

    print(string.format(
        "[weapon] %s hip=%.2f ads=%.2f gain=%s reload=%.2f/%.2f reloadT=%.2f kind=%s recoilPitch=%.3f noSpread=%s noRecoil=%s",
        tostring(weapon_name),
        tonumber(weapon and weapon.HipSpread) or -1,
        tonumber(weapon and weapon.AdsSpread) or -1,
        tostring(recoil and recoil.Gain),
        tonumber(weapon and weapon.ReloadTime) or -1,
        tonumber(weapon and weapon.ReloadEmptyTime) or -1,
        tonumber(view.reloadT) or -1,
        tostring(view.reloadKind),
        tonumber(view.recoilPitch) or 0,
        tostring(get_checkbox("gun_no_spread")),
        tostring(get_checkbox("gun_no_recoil"))
    ))
end

apply_shot_weapon_overrides = function(weapon)
    if type(weapon) ~= "table" then
        return
    end
    if get_checkbox("gun_no_spread") and not weapon.ServerAimGate then
        apply_weapon_override("no_spread", weapon, "HipSpread", 0)
        apply_weapon_override("no_spread", weapon, "AdsSpread", 0)
        apply_weapon_override("no_spread", weapon, "Bloom", 0)
        apply_weapon_override("no_spread", weapon, "BloomAds", 0)
        apply_weapon_override("no_spread", weapon, "MoveSpread", 0)
        apply_pellet_override(weapon)
    end
    if get_checkbox("gun_no_recoil") then
        apply_recoil_override(weapon)
    end
end

local next_exploit_refresh = 0

local exploit_state = {
    no_spread = nil,
    fast_equip = nil,
    full_auto = nil,
    no_recoil = nil
}

local function exploit_changed(name, value)
    if exploit_state[name] == value then
        return false
    end

    exploit_state[name] = value

    return true
end

local function update_weapon_exploits(delta_time)
    local now = os.clock()

    if get_checkbox("gun_no_reload") then
        view.reloadKind = nil
        view.reloadT = 0
        view.magState = "in"
    end
    -- safety net: if the game ever rebuilds a weapon table, re-apply periodically
    if now >= next_exploit_refresh then
        next_exploit_refresh = now + 10
        exploit_state.no_spread = nil
        exploit_state.no_recoil = nil
        exploit_state.fast_equip = nil
        exploit_state.full_auto = nil
    end

    local want_spread = get_checkbox("gun_no_spread")

    if exploit_changed("no_spread", want_spread) then
        if want_spread then
            for _, weapon in weapons.list do
                if not weapon.ServerAimGate then
                    apply_weapon_override("no_spread", weapon, "HipSpread", 0)
                    apply_weapon_override("no_spread", weapon, "AdsSpread", 0)
                    apply_weapon_override("no_spread", weapon, "Bloom", 0)
                    apply_weapon_override("no_spread", weapon, "BloomAds", 0)
                    apply_weapon_override("no_spread", weapon, "MoveSpread", 0)
                    apply_pellet_override(weapon)
                end
            end
        else
            restore_weapon_override("no_spread")
            restore_pellet_overrides()
        end
    end

    local want_equip = get_checkbox("gun_fast_equip")

    if exploit_changed("fast_equip", want_equip) then
        if want_equip then
            for _, weapon in weapons.list do
                apply_weapon_override("fast_equip", weapon, "EquipTime", 0.01)
            end
        else
            restore_weapon_override("fast_equip")
        end
    end

    local want_auto = get_checkbox("gun_full_auto")

    if exploit_changed("full_auto", want_auto) then
        if want_auto then
            for _, weapon in weapons.list do
                apply_weapon_override("full_auto", weapon, "Auto", true)
            end
        else
            restore_weapon_override("full_auto")
        end
    end

    local want_recoil = get_checkbox("gun_no_recoil")

    if exploit_changed("no_recoil", want_recoil) then
        if want_recoil then
            for _, weapon in weapons.list do
                apply_recoil_override(weapon)
            end
        else
            restore_recoil_overrides()
        end
    end

    if want_recoil then
        view.recoilViewPitch = 0
        view.recoilViewYaw = 0
        view.recoilBack = 0
        view.recoilUp = 0
        view.recoilPitch = 0
        view.recoilYaw = 0
        view.recoilRoll = 0
        view.camKickPitch = 0
        view.camKickYaw = 0
        view.camKickRoll = 0
        view.shakePitch = 0
        view.shakeYaw = 0
        view.shakeRoll = 0
    end
    update_weapon_debug(now)

    if get_checkbox("gun_no_camera_shake") then
        view.camKickPitch = 0
        view.camKickYaw = 0
        view.camKickRoll = 0
        view.shakePitch = 0
        view.shakeYaw = 0
        view.shakeRoll = 0
    end
end

return {
    update_tracers = update_tracers,
    update_exploits = update_weapon_exploits,
    update_aim_hook = update_aim_hook
}
end)()

local movement_features = (function()
local original_walk_speed = nil
local speed_hack_character = nil
local collision_states = {}
local noclip_active = false
local noclip_parts = {}
local noclip_next_scan = 0
local noclip_character = nil
local spider_ray_params = RaycastParams.new()
spider_ray_params.FilterType = Enum.RaycastFilterType.Exclude
spider_ray_params.IgnoreWater = true
local spider_ray_character = nil
local free_flight_active = false
local free_flight_character = nil
local free_flight_humanoid = nil
local free_flight_auto_rotate = nil
local free_flight_attachment = nil
local free_flight_velocity = nil

local function fly_drop_constraint()
    if free_flight_velocity then
        pcall(function()
            free_flight_velocity:Destroy()
        end)
        free_flight_velocity = nil
    end

    if free_flight_attachment then
        pcall(function()
            free_flight_attachment:Destroy()
        end)
        free_flight_attachment = nil
    end
end

local function fly_make_constraint(root)
    fly_drop_constraint()

    local attachment = Instance.new("Attachment")
    attachment.Name = "NerestFlyAttach"
    attachment.Parent = root
    free_flight_attachment = attachment

    local ok, constraint = pcall(function()
        local velocity = Instance.new("LinearVelocity")
        velocity.Name = "NerestFlyVelocity"
        velocity.Attachment0 = attachment
        velocity.RelativeTo = Enum.ActuatorRelativeTo.World
        velocity.MaxForce = math.huge
        velocity.VectorVelocity = Vector3.zero
        velocity.Parent = root
        return velocity
    end)

    if ok and constraint then
        free_flight_velocity = constraint
        return
    end

    local ok_body, body = pcall(function()
        local velocity = Instance.new("BodyVelocity")
        velocity.Name = "NerestFlyVelocity"
        velocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        velocity.Velocity = Vector3.zero
        velocity.Parent = root
        return velocity
    end)

    if ok_body then
        free_flight_velocity = body
    end
end

local function fly_apply(velocity)
    if not free_flight_velocity then
        return false
    end

    pcall(function()
        if free_flight_velocity:IsA("LinearVelocity") then
            free_flight_velocity.VectorVelocity = velocity
            free_flight_velocity.Enabled = true
        else
            free_flight_velocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            free_flight_velocity.Velocity = velocity
        end
    end)

    return true
end

local function fly_release()
    if not free_flight_velocity then
        return
    end

    pcall(function()
        if free_flight_velocity:IsA("LinearVelocity") then
            free_flight_velocity.Enabled = false
        else
            free_flight_velocity.MaxForce = Vector3.zero
        end
    end)
end

local function update_speed_hack()
    local character = local_player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if get_checkbox("movement_speed_hack") then
        if not humanoid or humanoid.Health <= 0 then
            return
        end

        if speed_hack_character ~= character then
            if speed_hack_character then
                local previous_humanoid = speed_hack_character:FindFirstChildOfClass("Humanoid")

                if previous_humanoid and original_walk_speed then
                    previous_humanoid.WalkSpeed = original_walk_speed
                end
            end

            speed_hack_character = character
            original_walk_speed = humanoid.WalkSpeed
        end

        local walk = math.clamp(get_slider("movement_speed", 48), 16, 48)

        if get_checkbox("misc_stealth") then
            -- MoveCheck tolerance = 1.5, slack 4
            local base = original_walk_speed or humanoid.WalkSpeed
            walk = math.min(walk, math.max(base * 1.4, 16))
        end

        humanoid.WalkSpeed = walk
        return
    end

    if speed_hack_character then
        local previous_humanoid = speed_hack_character:FindFirstChildOfClass("Humanoid")

        if previous_humanoid and original_walk_speed then
            previous_humanoid.WalkSpeed = original_walk_speed
        end

        speed_hack_character = nil
        original_walk_speed = nil
    end
end

local function update_noclip()
    local character = local_player.Character

    if not get_checkbox("movement_noclip") then
        if not noclip_active then
            return
        end

        for part, can_collide in collision_states do
            if part.Parent then
                part.CanCollide = can_collide
            end
        end

        table.clear(collision_states)
        noclip_active = false
        return
    end

    if not character then
        return
    end

    noclip_active = true
    local now = os.clock()
    if noclip_character ~= character or now >= noclip_next_scan then
        noclip_character = character
        noclip_next_scan = now + 0.35
        table.clear(noclip_parts)
        for _, descendant in character:GetDescendants() do
            if descendant:IsA("BasePart") then
                if collision_states[descendant] == nil then
                    collision_states[descendant] = descendant.CanCollide
                end
                table.insert(noclip_parts, descendant)
            end
        end
    end
    for i = 1, #noclip_parts do
        local part = noclip_parts[i]
        if part.Parent and part.CanCollide then
            part.CanCollide = false
        end
    end
end

local destroy_fly_pad

local function stop_free_flight()
    if destroy_fly_pad then
        destroy_fly_pad()
    end

    if not free_flight_active then
        return
    end

    fly_drop_constraint()

    local root = free_flight_character and free_flight_character:FindFirstChild("HumanoidRootPart")

    if root then
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end

    if free_flight_humanoid and free_flight_humanoid.Parent then
        free_flight_humanoid.AutoRotate = free_flight_auto_rotate
        free_flight_humanoid:ChangeState(Enum.HumanoidStateType.Running)
    end

    free_flight_active = false
    free_flight_character = nil
    free_flight_humanoid = nil
    free_flight_auto_rotate = nil
end

-- FlyCheck: hoverSeconds 2, minDrop 6, kickHovers 3 -> climb in short bursts, then real fall
local fly_pad = nil
local fly_mobile_up = false
local fly_mobile_down = false

local function make_fly_button(parent, text, position, on_down, on_up)
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(58, 58)
    button.Position = position
    button.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
    button.BackgroundTransparency = 0.25
    button.TextColor3 = Color3.fromRGB(240, 240, 245)
    button.TextSize = 26
    button.Font = Enum.Font.GothamBold
    button.Text = text
    button.AutoButtonColor = true
    button.BorderSizePixel = 0
    button.ZIndex = 5
    button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = button

    button.MouseButton1Down:Connect(on_down)
    button.MouseButton1Up:Connect(on_up)
    button.MouseLeave:Connect(on_up)

    return button
end

local function build_fly_pad()
    if fly_pad then
        return
    end

    if not UserInputService.TouchEnabled then
        return
    end

    local player_gui = local_player:FindFirstChildOfClass("PlayerGui")

    if not player_gui then
        return
    end

    local screen = Instance.new("ScreenGui")
    screen.Name = "NerestFlyPad"
    screen.ResetOnSpawn = false
    screen.IgnoreGuiInset = true
    screen.DisplayOrder = 120
    screen.Parent = player_gui

    make_fly_button(screen, "▲", UDim2.new(1, -150, 0.5, 30), function()
        fly_mobile_up = true
    end, function()
        fly_mobile_up = false
    end)

    make_fly_button(screen, "▼", UDim2.new(1, -150, 0.5, 100), function()
        fly_mobile_down = true
    end, function()
        fly_mobile_down = false
    end)

    fly_pad = screen
end

function destroy_fly_pad()
    fly_mobile_up = false
    fly_mobile_down = false

    if fly_pad then
        fly_pad:Destroy()
        fly_pad = nil
    end
end

local fly_air_time = 0
local fly_phase = "up"
local fly_last_time = 0
local fly_base_speed = 24

local function fly_ground_distance(character, root)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { character }
    params.IgnoreWater = true

    local result = workspace:Raycast(root.Position, Vector3.new(0, -6, 0), params)

    if result then
        return root.Position.Y - result.Position.Y
    end

    return math.huge
end

local function update_free_flight()
    if not get_checkbox("movement_phone_fly") then
        stop_free_flight()
        return
    end

    local character = local_player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")

    if not humanoid or humanoid.Health <= 0 or not root then
        stop_free_flight()
        return
    end

    if not free_flight_active or free_flight_character ~= character then
        stop_free_flight()
        free_flight_active = true
        free_flight_character = character
        free_flight_humanoid = humanoid
        free_flight_auto_rotate = humanoid.AutoRotate
        humanoid.AutoRotate = false
        fly_make_constraint(root)
        fly_air_time = 0
        fly_phase = "up"
        fly_last_time = os.clock()
        fly_base_speed = humanoid.WalkSpeed > 0 and humanoid.WalkSpeed or 24
    end

    local camera = workspace.CurrentCamera

    if not camera then
        return
    end

    build_fly_pad()

    local now = os.clock()
    local dt = math.clamp(now - fly_last_time, 0, 0.25)
    fly_last_time = now

    local stealth = get_checkbox("misc_stealth")
    local on_ground = fly_ground_distance(character, root) <= 3.5

    if on_ground then
        fly_air_time = 0
        fly_phase = "up"
    else
        fly_air_time = fly_air_time + dt
    end

    local camera_cframe = camera.CFrame
    local forward = Vector3.new(camera_cframe.LookVector.X, 0, camera_cframe.LookVector.Z)
    local right = Vector3.new(camera_cframe.RightVector.X, 0, camera_cframe.RightVector.Z)

    if forward.Magnitude > 0 then
        forward = forward.Unit
    end

    if right.Magnitude > 0 then
        right = right.Unit
    end

    local direction = Vector3.zero

    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
        direction = direction + forward
    end

    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
        direction = direction - forward
    end

    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
        direction = direction + right
    end

    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
        direction = direction - right
    end

    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
        direction = direction + Vector3.yAxis
    end

    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
        direction = direction - Vector3.yAxis
    end

    if fly_mobile_up then
        direction = direction + Vector3.yAxis
    end

    if fly_mobile_down then
        direction = direction - Vector3.yAxis
    end

    if direction.Magnitude < 0.01 then
        local move = humanoid.MoveDirection

        if move.Magnitude > 0.05 then
            direction = Vector3.new(move.X, 0, move.Z)
        end
    end

    local speed = get_slider("movement_fly_speed", 80)

    if stealth then
        speed = math.min(speed, math.max(fly_base_speed * 1.35, 18))
    end

    local falling = false

    if stealth then
        -- stealth fly: 1s powered climb, then a real gravity fall.
        -- FlyCheck only fires after 2s airborne, and a free fall always satisfies it
        if fly_phase == "up" and fly_air_time >= 1.0 then
            fly_phase = "fall"
        end

        falling = fly_phase == "fall"
    end

    -- keep the body upright and facing the camera: otherwise the character tumbles
    -- in the air and the first person camera (and the crosshair) spins with it
    if forward.Magnitude > 0.01 then
        root.CFrame = CFrame.lookAt(root.Position, root.Position + forward)
    end

    -- the game disables aiming while airborne; while flying we want a stable crosshair
    if view then
        view.jumpAimBlock = false
    end

    if falling then
        local horizontal = Vector3.new(direction.X, 0, direction.Z)

        if horizontal.Magnitude > 0 then
            horizontal = horizontal.Unit
        end

        fly_release()

        local current = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = horizontal * (speed * 0.7) + Vector3.new(0, math.min(current.Y, 0), 0)
    else
        local velocity = direction.Magnitude > 0 and direction.Unit * speed or Vector3.zero

        if not fly_apply(velocity) then
            root.AssemblyLinearVelocity = velocity
        end
    end

    root.AssemblyAngularVelocity = Vector3.zero
end

local jump_power_character = nil
local jump_power_humanoid = nil
local original_jump_power = nil
local original_jump_base = nil
local long_jump_was_down = false
local anti_stun_character = nil
local anti_stun_speed = nil
local fall_damage_character = nil
local fall_damage_health = nil
local fall_damage_velocity = 0

local function update_jump_power()
    local character = local_player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local enabled = get_checkbox("movement_jump_power") or get_checkbox("movement_high_jump")
    if not enabled then
        if jump_power_humanoid and jump_power_humanoid.Parent and original_jump_power then
            jump_power_humanoid.JumpPower = original_jump_power
        end
        if jump_power_character and jump_power_character.Parent and original_jump_base ~= nil then
            jump_power_character:SetAttribute("TF_JumpBase", original_jump_base)
        end
        jump_power_character = nil
        jump_power_humanoid = nil
        original_jump_power = nil
        original_jump_base = nil
        return
    end
    if not humanoid or humanoid.Health <= 0 then
        return
    end
    if jump_power_character ~= character then
        jump_power_character = character
        jump_power_humanoid = humanoid
        original_jump_power = humanoid.JumpPower
        original_jump_base = character:GetAttribute("TF_JumpBase")
    end
    local value = get_checkbox("movement_high_jump") and 110 or get_slider("movement_jump_power_value", 75)
    humanoid.UseJumpPower = true
    humanoid.JumpPower = value
    character:SetAttribute("TF_JumpBase", value)
end

local function update_extra_movement(delta_time)
    if not (cfg_val.movement_long_jump or cfg_val.movement_spider or cfg_val.movement_anti_ragdoll or cfg_val.movement_anti_stun or cfg_val.movement_no_fall_damage) then
        long_jump_was_down = false
        anti_stun_character = nil
        fall_damage_character = nil
        return
    end
    local character = local_player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or humanoid.Health <= 0 or not root then
        long_jump_was_down = false
        return
    end
    if cfg_val.movement_long_jump then
        local jump_down = humanoid.Jump
        if jump_down and not long_jump_was_down and humanoid.FloorMaterial ~= Enum.Material.Air then
            local velocity = root.AssemblyLinearVelocity
            local forward = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
            if forward.Magnitude > 0 then
                root.AssemblyLinearVelocity = forward.Unit * 58 + Vector3.new(velocity.X * 0.25, math.max(velocity.Y, 45), velocity.Z * 0.25)
            end
        end
        long_jump_was_down = jump_down
    else
        long_jump_was_down = false
    end
    if cfg_val.movement_spider and UserInputService:IsKeyDown(Enum.KeyCode.W) then
        if spider_ray_character ~= character then
            spider_ray_params.FilterDescendantsInstances = { character }
            spider_ray_character = character
        end
        local forward = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
        if forward.Magnitude > 0 then
            local hit = workspace:Raycast(root.Position + Vector3.new(0, 1, 0), forward.Unit * 3.5, spider_ray_params)
            if hit then
                local velocity = root.AssemblyLinearVelocity
                root.AssemblyLinearVelocity = Vector3.new(velocity.X * 0.2, 48, velocity.Z * 0.2)
                humanoid:ChangeState(Enum.HumanoidStateType.Climbing)
            end
        end
    end
    if get_checkbox("movement_anti_ragdoll") or get_checkbox("movement_anti_stun") then
        local state = humanoid:GetState()
        if humanoid.PlatformStand or state == Enum.HumanoidStateType.Ragdoll or state == Enum.HumanoidStateType.FallingDown then
            humanoid.PlatformStand = false
            humanoid:ChangeState(Enum.HumanoidStateType.Running)
        end
    end
    if get_checkbox("movement_anti_stun") then
        if anti_stun_character ~= character then
            anti_stun_character = character
            anti_stun_speed = humanoid.WalkSpeed
        end
        if humanoid.WalkSpeed < 8 and anti_stun_speed then
            humanoid.WalkSpeed = anti_stun_speed
        end
    elseif anti_stun_character then
        anti_stun_character = nil
        anti_stun_speed = nil
    end
    if get_checkbox("movement_no_fall_damage") then
        local velocity = root.AssemblyLinearVelocity.Y
        if fall_damage_character ~= character then
            fall_damage_character = character
            fall_damage_health = humanoid.Health
            fall_damage_velocity = velocity
        elseif fall_damage_health and humanoid.Health < fall_damage_health and fall_damage_velocity < -25 then
            humanoid.Health = fall_damage_health
        end
        fall_damage_health = humanoid.Health
        fall_damage_velocity = velocity
    else
        fall_damage_character = nil
        fall_damage_health = nil
    end
end

return {
    update_speed = update_speed_hack,
    update_noclip = update_noclip,
    update_flight = update_free_flight,
    update_jump = update_jump_power,
    update_extra = update_extra_movement
}
end)()

local crosshair_features = (function()
local crosshair_colors = {
    White = Color3.fromRGB(255, 255, 255),
    Black = Color3.fromRGB(0, 0, 0),
    Red = Color3.fromRGB(255, 60, 60),
    Green = Color3.fromRGB(60, 255, 90),
    Blue = Color3.fromRGB(60, 140, 255),
    Purple = Color3.fromRGB(175, 80, 255),
    Yellow = Color3.fromRGB(255, 230, 70)
}

local crosshair_frame = Instance.new("Frame")
crosshair_frame.Name = "nerest_crosshair"
crosshair_frame.AnchorPoint = Vector2.new(0.5, 0.5)
crosshair_frame.Position = UDim2.fromScale(0.5, 0.5)
crosshair_frame.Size = UDim2.fromOffset(80, 80)
crosshair_frame.BackgroundTransparency = 1
crosshair_frame.BorderSizePixel = 0
crosshair_frame.Active = false
crosshair_frame.Parent = Gui.screen_gui

local crosshair_lines = {}

for index = 1, 4 do
    local line = Instance.new("Frame")
    line.Name = "line_" .. index
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.BackgroundColor3 = crosshair_colors.White
    line.BorderSizePixel = 0
    line.Parent = crosshair_frame
    crosshair_lines[index] = line
end

local crosshair_dot = Instance.new("Frame")
crosshair_dot.Name = "dot"
crosshair_dot.AnchorPoint = Vector2.new(0.5, 0.5)
crosshair_dot.BackgroundColor3 = crosshair_colors.White
crosshair_dot.BorderSizePixel = 0
crosshair_dot.Parent = crosshair_frame

local ch_last_en, ch_last_sz, ch_last_th, ch_last_gap, ch_last_col, ch_last_dot = nil, nil, nil, nil, nil, nil
local function update_crosshair()
    local enabled = cfg_val.crosshair_enabled == true
    if not enabled then
        if ch_last_en ~= false then
            crosshair_frame.Visible = false
            ch_last_en = false
        end
        return
    end
    local size = cfg_val.crosshair_size or 8
    local thickness = cfg_val.crosshair_thickness or 1
    local gap = cfg_val.crosshair_gap or 3
    local col_name = cfg_val.crosshair_color or "White"
    local dot = cfg_val.crosshair_dot == true
    if ch_last_en == true and ch_last_sz == size and ch_last_th == thickness and ch_last_gap == gap and ch_last_col == col_name and ch_last_dot == dot then
        return
    end
    ch_last_en, ch_last_sz, ch_last_th, ch_last_gap, ch_last_col, ch_last_dot = true, size, thickness, gap, col_name, dot

    local color = crosshair_colors[col_name] or crosshair_colors.White
    local half_thickness = thickness / 2

    crosshair_frame.Visible = true
    crosshair_lines[1].Size = UDim2.fromOffset(thickness, size)
    crosshair_lines[1].Position = UDim2.new(0.5, -half_thickness, 0.5, -gap - size)
    crosshair_lines[2].Size = UDim2.fromOffset(thickness, size)
    crosshair_lines[2].Position = UDim2.new(0.5, -half_thickness, 0.5, gap + size)
    crosshair_lines[3].Size = UDim2.fromOffset(size, thickness)
    crosshair_lines[3].Position = UDim2.new(0.5, -gap - size, 0.5, -half_thickness)
    crosshair_lines[4].Size = UDim2.fromOffset(size, thickness)
    crosshair_lines[4].Position = UDim2.new(0.5, gap + size, 0.5, -half_thickness)

    for _, line in crosshair_lines do
        line.BackgroundColor3 = color
    end

    crosshair_dot.Visible = dot
    crosshair_dot.Size = UDim2.fromOffset(thickness, thickness)
    crosshair_dot.Position = UDim2.new(0.5, -half_thickness, 0.5, -half_thickness)
    crosshair_dot.BackgroundColor3 = color
end

return { update = update_crosshair }
end)()

local aim_features = (function()
local fov_palette = {
    Purple = Color3.fromRGB(175, 80, 255),
    Cyan = Color3.fromRGB(60, 225, 255),
    Green = Color3.fromRGB(60, 255, 90),
    Blue = Color3.fromRGB(60, 140, 255),
    Yellow = Color3.fromRGB(255, 230, 70),
    Red = Color3.fromRGB(255, 60, 60),
    White = Color3.fromRGB(255, 255, 255)
}

local fov_circle = Instance.new("Frame")
fov_circle.Name = "nerest_fov_circle"
fov_circle.AnchorPoint = Vector2.new(0.5, 0.5)
fov_circle.Position = UDim2.fromScale(0.5, 0.5)
fov_circle.Size = UDim2.fromOffset(100, 100)
fov_circle.BackgroundColor3 = Color3.fromRGB(175, 80, 255)
fov_circle.BackgroundTransparency = 1
fov_circle.BorderSizePixel = 0
fov_circle.Visible = false
fov_circle.Active = false
fov_circle.Parent = Gui.screen_gui
local fov_corner = Instance.new("UICorner")
fov_corner.CornerRadius = UDim.new(1, 0)
fov_corner.Parent = fov_circle
local fov_outline_shadow = Instance.new("Frame")
fov_outline_shadow.AnchorPoint = Vector2.new(0.5, 0.5)
fov_outline_shadow.Position = UDim2.fromScale(0.5, 0.5)
fov_outline_shadow.Size = UDim2.new(1, 2, 1, 2)
fov_outline_shadow.BackgroundTransparency = 1
fov_outline_shadow.BorderSizePixel = 0
fov_outline_shadow.Parent = fov_circle
local fov_shadow_corner = Instance.new("UICorner")
fov_shadow_corner.CornerRadius = UDim.new(1, 0)
fov_shadow_corner.Parent = fov_outline_shadow
local fov_shadow_stroke = Instance.new("UIStroke")
fov_shadow_stroke.Color = Color3.fromRGB(0, 0, 0)
fov_shadow_stroke.Thickness = 2.5
fov_shadow_stroke.Transparency = 0.45
fov_shadow_stroke.Parent = fov_outline_shadow
local fov_stroke = Instance.new("UIStroke")
fov_stroke.Color = Color3.fromRGB(175, 80, 255)
fov_stroke.Thickness = 1.5
fov_stroke.Transparency = 0.1
fov_stroke.Parent = fov_circle
local fov_gradient = Instance.new("UIGradient")
fov_gradient.Parent = fov_stroke

local target_hud = Instance.new("Frame")
target_hud.Name = "nerest_target_hud"
target_hud.AnchorPoint = Vector2.new(0.5, 0)
target_hud.Position = UDim2.new(0.5, 0, 0, 14)
target_hud.Size = UDim2.fromOffset(264, 62)
target_hud.BackgroundColor3 = Color3.fromRGB(14, 16, 20)
target_hud.BackgroundTransparency = 0.12
target_hud.BorderSizePixel = 0
target_hud.Visible = false
target_hud.Parent = Gui.screen_gui
local target_hud_corner = Instance.new("UICorner")
target_hud_corner.CornerRadius = UDim.new(0, 6)
target_hud_corner.Parent = target_hud
local target_hud_stroke = Instance.new("UIStroke")
target_hud_stroke.Color = Color3.fromRGB(51, 105, 173)
target_hud_stroke.Thickness = 1
target_hud_stroke.Transparency = 0.15
target_hud_stroke.Parent = target_hud
local target_hud_accent = Instance.new("Frame")
target_hud_accent.Size = UDim2.new(1, 0, 0, 2)
target_hud_accent.BackgroundColor3 = Color3.fromRGB(66, 150, 250)
target_hud_accent.BorderSizePixel = 0
target_hud_accent.Parent = target_hud
local target_hud_name = Instance.new("TextLabel")
target_hud_name.BackgroundTransparency = 1
target_hud_name.Position = UDim2.fromOffset(10, 6)
target_hud_name.Size = UDim2.new(1, -70, 0, 18)
target_hud_name.Font = Enum.Font.GothamBold
target_hud_name.TextSize = 13
target_hud_name.TextColor3 = Color3.fromRGB(242, 245, 250)
target_hud_name.TextXAlignment = Enum.TextXAlignment.Left
target_hud_name.TextTruncate = Enum.TextTruncate.AtEnd
target_hud_name.Text = "No target"
target_hud_name.Parent = target_hud
local target_hud_hp_text = Instance.new("TextLabel")
target_hud_hp_text.BackgroundTransparency = 1
target_hud_hp_text.Position = UDim2.new(1, -60, 0, 6)
target_hud_hp_text.Size = UDim2.fromOffset(50, 18)
target_hud_hp_text.Font = Enum.Font.GothamBold
target_hud_hp_text.TextSize = 12
target_hud_hp_text.TextColor3 = Color3.fromRGB(90, 245, 130)
target_hud_hp_text.TextXAlignment = Enum.TextXAlignment.Right
target_hud_hp_text.Text = "100 HP"
target_hud_hp_text.Parent = target_hud
local target_hud_info = Instance.new("TextLabel")
target_hud_info.BackgroundTransparency = 1
target_hud_info.Position = UDim2.fromOffset(10, 25)
target_hud_info.Size = UDim2.new(1, -20, 0, 16)
target_hud_info.Font = Enum.Font.Gotham
target_hud_info.TextSize = 11
target_hud_info.TextColor3 = Color3.fromRGB(168, 178, 194)
target_hud_info.TextXAlignment = Enum.TextXAlignment.Left
target_hud_info.Text = ""
target_hud_info.Parent = target_hud
local target_hud_bar_bg = Instance.new("Frame")
target_hud_bar_bg.Position = UDim2.fromOffset(10, 46)
target_hud_bar_bg.Size = UDim2.new(1, -20, 0, 6)
target_hud_bar_bg.BackgroundColor3 = Color3.fromRGB(28, 34, 44)
target_hud_bar_bg.BorderSizePixel = 0
target_hud_bar_bg.Parent = target_hud
local target_hud_bar_corner = Instance.new("UICorner")
target_hud_bar_corner.CornerRadius = UDim.new(1, 0)
target_hud_bar_corner.Parent = target_hud_bar_bg
local target_hud_bar_fill = Instance.new("Frame")
target_hud_bar_fill.Size = UDim2.fromScale(1, 1)
target_hud_bar_fill.BackgroundColor3 = Color3.fromRGB(80, 240, 120)
target_hud_bar_fill.BorderSizePixel = 0
target_hud_bar_fill.Parent = target_hud_bar_bg
local target_hud_fill_corner = Instance.new("UICorner")
target_hud_fill_corner.CornerRadius = UDim.new(1, 0)
target_hud_fill_corner.Parent = target_hud_bar_fill

local hit_screen = Instance.new("Frame")
hit_screen.Name = "nerest_hit_screen"
hit_screen.Size = UDim2.fromScale(1, 1)
hit_screen.BackgroundColor3 = Color3.fromRGB(80, 255, 120)
hit_screen.BackgroundTransparency = 1
hit_screen.BorderSizePixel = 0
hit_screen.Active = false
hit_screen.Parent = Gui.screen_gui

local hurt_screen = Instance.new("Frame")
hurt_screen.Name = "nerest_hurt_screen"
hurt_screen.Size = UDim2.fromScale(1, 1)
hurt_screen.BackgroundColor3 = Color3.fromRGB(255, 45, 45)
hurt_screen.BackgroundTransparency = 1
hurt_screen.BorderSizePixel = 0
hurt_screen.Active = false
hurt_screen.Parent = Gui.screen_gui

local hit_marker = Instance.new("Frame")
hit_marker.Name = "nerest_hit_marker"
hit_marker.AnchorPoint = Vector2.new(0.5, 0.5)
hit_marker.Position = UDim2.fromScale(0.5, 0.5)
hit_marker.Size = UDim2.fromOffset(36, 36)
hit_marker.BackgroundTransparency = 1
hit_marker.BorderSizePixel = 0
hit_marker.Visible = false
hit_marker.Active = false
hit_marker.Parent = Gui.screen_gui
for index = 1, 2 do
    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.Position = UDim2.fromScale(0.5, 0.5)
    line.Size = UDim2.fromOffset(2, 14)
    line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    line.BorderSizePixel = 0
    line.Rotation = index == 1 and 45 or -45
    line.Parent = hit_marker
end

local hit_notify = Instance.new("TextLabel")
hit_notify.Name = "nerest_hit_notify"
hit_notify.AnchorPoint = Vector2.new(0.5, 0)
hit_notify.Position = UDim2.new(0.5, 0, 0.62, 0)
hit_notify.Size = UDim2.fromOffset(220, 24)
hit_notify.BackgroundTransparency = 1
hit_notify.Font = Enum.Font.GothamBold
hit_notify.TextSize = 15
hit_notify.TextColor3 = Color3.fromRGB(120, 255, 160)
hit_notify.TextStrokeTransparency = 0.4
hit_notify.Text = "HIT CONFIRMED"
hit_notify.Visible = false
hit_notify.Parent = Gui.screen_gui

local fps_label = Instance.new("TextLabel")
fps_label.Name = "nerest_fps_label"
fps_label.Position = UDim2.fromOffset(12, 12)
fps_label.Size = UDim2.fromOffset(100, 22)
fps_label.BackgroundTransparency = 1
fps_label.Font = Enum.Font.GothamBold
fps_label.TextSize = 14
fps_label.TextColor3 = Color3.fromRGB(255, 255, 255)
fps_label.TextStrokeTransparency = 0.5
fps_label.TextXAlignment = Enum.TextXAlignment.Left
fps_label.Text = "0 FPS"
fps_label.Visible = false
fps_label.Parent = Gui.screen_gui

local overlay_state = {
    current_target = nil,
    hit_until = 0,
    hurt_until = 0,
    marker_until = 0,
    notify_until = 0,
    fps_elapsed = 0,
    fps_frames = 0,
    last_health = nil,
    last_character = nil
}

local function show_hit_text(character)
    if not character or not character.Parent then
        return
    end
    local part = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
    if not part then
        return
    end
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "nerest_hit_text"
    billboard.Adornee = part
    billboard.Size = UDim2.fromOffset(90, 28)
    billboard.StudsOffsetWorldSpace = Vector3.new(0, 2.2, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = part
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextSize = 18
    label.TextColor3 = Color3.fromRGB(120, 255, 160)
    label.TextStrokeTransparency = 0.3
    label.Text = "HIT"
    label.Parent = billboard
    task.delay(0.45, function()
        billboard:Destroy()
    end)
end

local function show_hit_effects(character)
    local now = os.clock()
    if get_checkbox("hit_sound_enable") then
        weapon_fx.playLocalSound("rbxasset://sounds/impact_water.mp3", 0.65, 1.15)
    end
    if get_checkbox("hit_chams_enable") and character and character.Parent then
        local highlight = Instance.new("Highlight")
        highlight.Name = "nerest_hit_chams"
        highlight.Adornee = character
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.FillColor = Color3.fromRGB(80, 255, 120)
        highlight.OutlineColor = Color3.fromRGB(80, 255, 120)
        highlight.FillTransparency = 0.25
        highlight.OutlineTransparency = 0
        highlight.Parent = character
        task.delay(0.28, function()
            highlight:Destroy()
        end)
    end
    if get_checkbox("hit_screen_enable") then
        overlay_state.hit_until = now + 0.16
    end
    if get_checkbox("hit_notify_enable") then
        overlay_state.notify_until = now + 0.65
    end
    if get_checkbox("hit_visual_enable") then
        overlay_state.marker_until = now + 0.2
    end
    if get_checkbox("hit_text_enable") then
        show_hit_text(character)
    end
end

local function update_hurt_monitor()
    local character = local_player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        overlay_state.last_health = nil
        overlay_state.last_character = nil
        return
    end
    if overlay_state.last_character ~= character then
        overlay_state.last_character = character
        overlay_state.last_health = humanoid.Health
        return
    end
    if overlay_state.last_health and humanoid.Health < overlay_state.last_health and get_checkbox("hurt_effect_enable") then
        overlay_state.hurt_until = os.clock() + 0.22
    end
    overlay_state.last_health = humanoid.Health
end

local function get_fov_radius(fov)
    local camera = workspace.CurrentCamera
    if not camera or fov <= 0 then
        return 0
    end
    local viewport = camera.ViewportSize
    local radius = math.tan(math.rad(fov / 2)) / math.tan(math.rad(camera.FieldOfView / 2)) * viewport.Y / 2
    return math.clamp(radius, 8, math.max(viewport.X, viewport.Y))
end

local function update_overlays(delta_time)
    local now = os.clock()
    local fov = nil
    if get_checkbox("silent_aim_enable") and get_checkbox("silent_aim_fov_circle") then
        fov = get_slider("silent_aim_fov", 180)
    elseif get_checkbox("aimbot_enable") and get_checkbox("aimbot_fov_circle") then
        fov = get_slider("aimbot_fov", 90)
    elseif get_checkbox("triggerbot_enable") and get_checkbox("triggerbot_fov_circle") then
        fov = get_slider("triggerbot_fov", 4)
    end
    if fov and fov >= 180 then
        -- a 180+ cone covers the whole screen: a circle would be meaningless
        fov = nil
    end

    local radius = fov and get_fov_radius(fov) or 0
    local show_fov = radius > 0
    if overlay_state._fov_vis ~= show_fov then
        fov_circle.Visible = show_fov
        overlay_state._fov_vis = show_fov
    end
    if show_fov then
        local col_name = cfg_val.fov_circle_color or "Purple"
        local circle_col = fov_palette[col_name] or fov_palette.Purple
        local thickness = cfg_val.fov_circle_thickness or 1.5
        local filled = cfg_val.fov_circle_filled == true
        if overlay_state._fov_r ~= radius then
            fov_circle.Size = UDim2.fromOffset(radius * 2, radius * 2)
            overlay_state._fov_r = radius
        end
        if overlay_state._fov_col ~= col_name then
            fov_circle.BackgroundColor3 = circle_col
            fov_stroke.Color = Color3.new(1, 1, 1)
            fov_gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, circle_col),
                ColorSequenceKeypoint.new(0.5, circle_col:Lerp(Color3.new(1, 1, 1), 0.38)),
                ColorSequenceKeypoint.new(1, circle_col)
            })
            overlay_state._fov_col = col_name
        end
        if overlay_state._fov_fill ~= filled then
            fov_circle.BackgroundTransparency = filled and 0.91 or 1
            overlay_state._fov_fill = filled
        end
        if overlay_state._fov_th ~= thickness then
            fov_stroke.Thickness = thickness
            fov_shadow_stroke.Thickness = thickness + 1.2
            overlay_state._fov_th = thickness
        end
        fov_gradient.Rotation = (now * 75) % 360
    end
    local target = overlay_state.current_target
    local target_alive = false
    if target and target.character and target.character.Parent then
        if target.humanoid then
            target_alive = target.humanoid.Parent ~= nil and target.humanoid.Health > 0
        elseif is_zombie_character(target.character) then
            target_alive = target.character:GetAttribute("TF_ZombieRagdoll") == nil
        end
    end
    local target_valid = cfg_val.target_hud_enable == true and target_alive
    local show_thud = target_valid == true
    if overlay_state._thud_vis ~= show_thud then
        target_hud.Visible = show_thud
        overlay_state._thud_vis = show_thud
    end
    if show_thud then
        local hp_val = target.humanoid and target.humanoid.Health or 100
        local max_hp = target.humanoid and math.max(target.humanoid.MaxHealth, 1) or 100
        local hp_ratio = math.clamp(hp_val / max_hp, 0, 1)
        local hp_color = Color3.fromHSV(hp_ratio * 0.33, 0.82, 0.96)
        local weapon_attr = target.character:GetAttribute("TF_WeaponName")
        local weapon_label = type(weapon_attr) == "string" and weapon_attr ~= "" and weapon_attr or "Unarmed"
        target_hud_stroke.Color = COL.underline
        target_hud_accent.BackgroundColor3 = COL.check
        target_hud_name.Text = get_character_name(target.character)
        target_hud_hp_text.Text = target.humanoid and string.format("%d HP", math.floor(hp_val + 0.5)) or "Zombie"
        target_hud_hp_text.TextColor3 = hp_color
        target_hud_info.Text = string.format("%s  •  %d m  •  %.1f°", weapon_label, math.floor(target.distance), target.angle)
        target_hud_bar_fill.Size = UDim2.new(hp_ratio, 0, 1, 0)
        target_hud_bar_fill.BackgroundColor3 = hp_color
    end
    local hit_tr = now < overlay_state.hit_until and 0.76 or 1
    if overlay_state._hit_tr ~= hit_tr then
        hit_screen.BackgroundTransparency = hit_tr
        overlay_state._hit_tr = hit_tr
    end
    local hurt_tr = now < overlay_state.hurt_until and 0.8 or 1
    if overlay_state._hurt_tr ~= hurt_tr then
        hurt_screen.BackgroundTransparency = hurt_tr
        overlay_state._hurt_tr = hurt_tr
    end
    local marker_vis = now < overlay_state.marker_until
    if overlay_state._marker_vis ~= marker_vis then
        hit_marker.Visible = marker_vis
        overlay_state._marker_vis = marker_vis
    end
    local notify_vis = now < overlay_state.notify_until
    if overlay_state._notify_vis ~= notify_vis then
        hit_notify.Visible = notify_vis
        overlay_state._notify_vis = notify_vis
    end
    local fps_vis = cfg_val.world_fps_display == true
    if overlay_state._fps_vis ~= fps_vis then
        fps_label.Visible = fps_vis
        overlay_state._fps_vis = fps_vis
    end
    if fps_vis then
        overlay_state.fps_elapsed += delta_time
        overlay_state.fps_frames += 1
        if overlay_state.fps_elapsed >= 0.25 then
            fps_label.Text = string.format("%d FPS", math.floor(overlay_state.fps_frames / overlay_state.fps_elapsed))
            overlay_state.fps_elapsed = 0
            overlay_state.fps_frames = 0
        end
    end
end

local farm_state = {
    next_move = 0,
    next_stuck = 0,
    last_position = Vector3.zero
}
local last_silent_name = nil
local last_silent_print_at = 0
local trigger_state = {
    character = nil,
    acquired_at = 0
}
local auto_shoot_state = {
    character = nil,
    acquired_at = 0,
    lost_at = 0
}
local trigger_fire_state = {
    active = false,
    previous_held = false,
    next_press = 0,
    last_reload_downs = 0,
    last_reload_presses = 0
}

local ammo_lock_since = 0

local sniper_ads_state = {
    active = false,
    previous_aiming = false,
    started_at = 0,
    weapon_name = nil
}

local function release_ammo_lock(now)
    if not view.ammoCheckLocked then
        ammo_lock_since = 0
        return
    end

    if ammo_lock_since == 0 then
        ammo_lock_since = now
        return
    end

    -- AmmoCheck can wedge the gun: the client never fires again and ammo looks empty
    if now - ammo_lock_since > 1.5 then
        view.ammoCheckLocked = false
        view.ammoCheck = nil
        ammo_lock_since = 0
    end
end

local function get_weapon_interval()
    local weapon = get_current_weapon()
    local rpm = weapon and weapon.Rpm or 600
    local stock = math.max(60 / math.max(rpm, 1), 0.04)

    if get_checkbox("gun_no_fire_rate") then
        if get_checkbox("misc_stealth") then
            -- Shots.RateTolerance = 1.3
            return stock * 0.8
        end

        return 0.02
    end

    return stock
end

local function is_current_weapon_auto(weapon)
    if get_checkbox("gun_full_auto") then
        return true
    end
    if weapon and live_fire_mode_weapon == weapon.Name and live_fire_mode_auto ~= nil then
        return live_fire_mode_auto
    end
    if not weapon and live_fire_mode_auto ~= nil then
        return live_fire_mode_auto
    end
    return weapon ~= nil and weapon.Auto == true
end

local function has_chambered_ammo(weapon)
    if get_checkbox("gun_no_reload") then
        return true
    end
    local state = live_weapon_state
    local config = live_weapon_config
    if type(state) ~= "table" or type(config) ~= "table" then
        return true
    end
    local mag = weapon and tonumber(weapon.MagSize)
    if mag and tonumber(config.MagSize) ~= mag then
        return true
    end
    if state.reloadKind ~= nil or (tonumber(state.rackEnd) or 0) > 0 or state.jammed ~= nil then
        return false
    end
    local rounds = (tonumber(state.mag) or 0) + (tonumber(state.chamber) or 0)
    if rounds <= 0 then
        return false
    end
    return true
end

local function update_triggerbot(target, now, is_auto_shot)
    local reload_input_changed = view.reloadDowns ~= trigger_fire_state.last_reload_downs
        or view.reloadPresses ~= trigger_fire_state.last_reload_presses
    trigger_fire_state.last_reload_downs = view.reloadDowns
    trigger_fire_state.last_reload_presses = view.reloadPresses

    local weapon = get_current_weapon()
    local weapon_ready = view.life == "Live"
        and view.reloadKind == nil
        and view.weaponPhase ~= "Reloading"
        and view.weaponPhase ~= "Switching"
        and not view.ammoCheckLocked
        and not view.uiOpen
        and not Gui.window.Visible
        and has_chambered_ammo(weapon)

    local sniper_gate_ready = true
    if is_auto_shot and type(weapon) == "table" and weapon.ServerAimGate and get_checkbox("sniper_wait_aim_gate") then
        local min_aim = tonumber(weapon.ServerAimGate.MinAimSeconds) or 0.83
        local ads_elapsed = sniper_ads_state.active and (now - sniper_ads_state.started_at) or 0
        if (view.adsAlpha or 0) < 0.94 or ads_elapsed < (min_aim + 0.04) then
            sniper_gate_ready = false
        end
    end

    local wants_fire = target ~= nil and weapon_ready and sniper_gate_ready and not reload_input_changed
    if wants_fire then
        local first_activation = not trigger_fire_state.active
        if first_activation then
            trigger_fire_state.active = true
            trigger_fire_state.previous_held = view.triggerHeld
            trigger_fire_state.next_press = now
        end

        local automatic = is_current_weapon_auto(weapon)

        if not automatic then
            local state = live_weapon_state
            local next_shot = (not get_checkbox("gun_no_fire_rate") and type(state) == "table" and tonumber(state.nextShot)) or 0
            if now >= trigger_fire_state.next_press and now >= next_shot then
                if not view.ammoCheckLocked and type(view.triggerPresses) == "number" then
                    view.triggerPresses += 1
                end
                trigger_fire_state.next_press = now + get_weapon_interval()
            end
        elseif first_activation and view.stance == "Sprint" then
            if not view.ammoCheckLocked and type(view.triggerPresses) == "number" then
                view.triggerPresses += 1
            end
        end

        view.triggerHeld = true
        return
    end
    if trigger_fire_state.active then
        view.triggerHeld = trigger_fire_state.previous_held
        trigger_fire_state.active = false
    end
end

local function update_aim_features(delta_time)
    local now = os.clock()
    if not (cfg_val.aimbot_enable or cfg_val.auto_shoot_enable or cfg_val.auto_farm_enable or cfg_val.triggerbot_enable
        or cfg_val.silent_aim_enable or cfg_val.fov_circle_enable or cfg_val.target_hud_enable
        or cfg_val.hurt_effect_enable or cfg_val.world_fps_display
        or sniper_ads_state.active or trigger_fire_state.active or view.ammoCheckLocked
        or now < overlay_state.hit_until or now < overlay_state.hurt_until
        or now < overlay_state.marker_until or now < overlay_state.notify_until
        or overlay_state._fov_vis or overlay_state._thud_vis or overlay_state._fps_vis
        or overlay_state._marker_vis or overlay_state._notify_vis
        or (overlay_state._hit_tr and overlay_state._hit_tr < 1)
        or (overlay_state._hurt_tr and overlay_state._hurt_tr < 1)) then
        return
    end
    local aim_target = nil
    local aim_bind = get_keybind("aimbot_key")
    if get_checkbox("aimbot_enable") and aim_bind and is_key_down(aim_bind.key) and not Gui.window.Visible
        and not spawn_guard_active() then
        aim_target = find_target({
            fov = get_slider("aimbot_fov", 90),
            bone = get_dropdown("aimbot_bone", "Head"),
            priority = get_effective_priority(get_dropdown("aimbot_priority", "FOV")),
            team_check = get_checkbox("aimbot_team_check"),
            wall_check = get_checkbox("aimbot_wall_check"),
            target_zombies = get_checkbox("aimbot_target_zombies"),
            need_angle = get_checkbox("aimbot_adaptive")
        })
        if aim_target then
            local origin = view.camCF.Position
            if origin.Magnitude < 0.01 then
                origin = workspace.CurrentCamera.CFrame.Position
            end
            local direction = (aim_target.position - origin).Unit
            local target_yaw = math.atan2(-direction.X, -direction.Z)
            local target_pitch = math.asin(math.clamp(direction.Y, -1, 1))
            local yaw_delta = (target_yaw - view.yaw + math.pi) % (math.pi * 2) - math.pi
            local smoothing = get_slider("aimbot_smoothness", 18)
            if get_checkbox("aimbot_adaptive") and aim_target.angle > get_slider("aimbot_fov", 90) * 0.75 then
                smoothing *= 0.6
            end
            local alpha = 1 - math.exp(-delta_time * smoothing)
            view.yaw += yaw_delta * alpha
            view.pitch += (target_pitch - view.pitch) * alpha
            view.recoilViewPitch = 0
            view.recoilViewYaw = 0
        end
    end
    local farm = get_checkbox("auto_farm_enable")
    local auto_target = nil
    local auto_allowed = (get_checkbox("auto_shoot_enable") or farm) and not Gui.window.Visible
        and not spawn_guard_active()

    if auto_allowed and not farm and get_checkbox("auto_shoot_hold_key") then
        local auto_bind = get_keybind("auto_shoot_key")

        if not is_key_down(auto_bind and auto_bind.key) then
            auto_allowed = false
        end
    end

    if auto_allowed then
        local shot_fov = get_slider("auto_shoot_fov", 45)
        local shot_bone = get_dropdown("auto_shoot_bone", "Head")
        local shot_priority = get_dropdown("auto_shoot_priority", "FOV")
        local shot_team = get_checkbox("auto_shoot_team_check")
        local shot_wall = get_checkbox("auto_shoot_wall_check")
        local shot_zombies = get_checkbox("auto_shoot_target_zombies")

        if farm then
            shot_fov = get_slider("auto_farm_fov", 120)
            shot_bone = get_dropdown("auto_farm_bone", "Head")
            shot_priority = get_dropdown("auto_farm_priority", "FOV")
            shot_team = get_checkbox("auto_farm_team_check")
            shot_wall = get_checkbox("auto_farm_wall_check")
            shot_zombies = get_checkbox("auto_farm_target_zombies")
        end

        auto_target = find_target({
            fov = shot_fov,
            bone = shot_bone,
            priority = get_effective_priority(shot_priority),
            team_check = shot_team,
            wall_check = shot_wall,
            target_zombies = shot_zombies
        })

        if auto_target then
            if auto_shoot_state.character == nil and now - auto_shoot_state.lost_at > 0.12 then
                auto_shoot_state.acquired_at = now
            end
            auto_shoot_state.character = auto_target.character
        else
            if auto_shoot_state.character ~= nil then
                auto_shoot_state.lost_at = now
                auto_shoot_state.character = nil
            end
        end
    else
        auto_shoot_state.character = nil
        auto_shoot_state.lost_at = now
    end

    local auto_aim_ready = false

    if auto_target then
        if not auto_shoot_wants_silent() then
            -- real aim: turn the view onto the target so the game itself fires a true shot
            local origin = view.camCF.Position

            if origin.Magnitude < 0.01 then
                origin = workspace.CurrentCamera.CFrame.Position
            end

            local delta = auto_target.position - origin

            if delta.Magnitude > 0.1 then
                local direction = delta.Unit
                local target_yaw = math.atan2(-direction.X, -direction.Z)
                local target_pitch = math.asin(math.clamp(direction.Y, -1, 1))
                local yaw_delta = (target_yaw - view.yaw + math.pi) % (math.pi * 2) - math.pi
                local pitch_delta = target_pitch - view.pitch
                local max_step = (get_checkbox("misc_stealth") and 8 or 24) * delta_time

                view.yaw = view.yaw + math.clamp(yaw_delta, -max_step, max_step)
                view.pitch = view.pitch + math.clamp(pitch_delta, -max_step, max_step)
                view.recoilViewPitch = 0
                view.recoilViewYaw = 0

                local tol = math.max(math.rad(3), math.atan2(1.8, math.max(delta.Magnitude, 1)))
                auto_aim_ready = math.abs(yaw_delta) <= tol and math.abs(pitch_delta) <= tol
            end
        end

        auto_shoot_target = auto_target
        auto_shoot_target_until = now + 0.1
    else
        auto_shoot_target = nil
    end

    local trigger_target = nil
    local trigger_bind = get_keybind("triggerbot_key")
    local trigger_allowed = get_checkbox("triggerbot_enable") and not Gui.window.Visible
    if trigger_allowed and get_checkbox("triggerbot_hold_key") and not is_key_down(trigger_bind and trigger_bind.key) then
        trigger_allowed = false
    end
    if trigger_allowed then
        trigger_target = find_target({
            fov = get_slider("triggerbot_fov", 4),
            bone = "Head",
            priority = "FOV",
            team_check = get_checkbox("triggerbot_team_check"),
            wall_check = get_checkbox("triggerbot_wall_check"),
            target_zombies = get_checkbox("triggerbot_target_zombies")
        })
        if trigger_target then
            if trigger_state.character ~= trigger_target.character then
                trigger_state.character = trigger_target.character
                trigger_state.acquired_at = now
            end
        else
            trigger_state.character = nil
            trigger_state.acquired_at = now
        end
    else
        trigger_state.character = nil
        trigger_state.acquired_at = now
    end
    release_ammo_lock(now)
    local silent_target = nil
    if cfg_val.silent_aim_enable and cfg_val.target_hud_enable and not aim_target and not trigger_target then
        silent_target = get_silent_aim_target()
    end
    overlay_state.silent = cfg_val.silent_aim_enable == true
    local trigger_ready = trigger_target and now - trigger_state.acquired_at >= get_slider("triggerbot_delay", 40) / 1000
    local fire_target = trigger_ready and trigger_target or nil

    local auto_delay = (farm and get_slider("auto_farm_delay", 25) or get_slider("auto_shoot_delay", 30)) / 1000

    if not fire_target and auto_target and now - auto_shoot_state.acquired_at >= auto_delay then
        -- without silent hit only fire when the crosshair is actually on the target
        if auto_shoot_wants_silent() or auto_aim_ready then
            fire_target = auto_target
        end
    end

    -- auto farm: walk to the target so kills keep coming
    if farm and auto_target and get_checkbox("auto_farm_roam") then
        local character = local_player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")

        if humanoid and root and humanoid.Health > 0 then
            if now >= farm_state.next_move then
                farm_state.next_move = now + 0.4
                humanoid:MoveTo(auto_target.position)
            end

            if now >= farm_state.next_stuck then
                farm_state.next_stuck = now + 1.5

                if (root.Position - farm_state.last_position).Magnitude < 3 then
                    humanoid.Jump = true
                end

                farm_state.last_position = root.Position
            end
        end
    end

    do
        local weapon = get_current_weapon()
        local is_sniper = type(weapon) == "table" and weapon.ServerAimGate ~= nil
        local want_sniper_ads = is_sniper and auto_target ~= nil and get_checkbox("sniper_auto_ads")
            and view.life == "Live" and view.reloadKind == nil and view.weaponPhase ~= "Switching" and not view.ammoCheckLocked
        if want_sniper_ads then
            if not sniper_ads_state.active or sniper_ads_state.weapon_name ~= weapon.Name then
                if not sniper_ads_state.active then
                    sniper_ads_state.previous_aiming = view.aiming
                end
                sniper_ads_state.active = true
                sniper_ads_state.started_at = now
                sniper_ads_state.weapon_name = weapon.Name
            end
            view.aiming = true
        elseif sniper_ads_state.active then
            view.aiming = sniper_ads_state.previous_aiming
            sniper_ads_state.active = false
            sniper_ads_state.weapon_name = nil
        end
    end

    update_triggerbot(fire_target, now, fire_target ~= nil and not trigger_ready)
    overlay_state.current_target = aim_target or trigger_target or silent_target
    update_hurt_monitor()
    update_overlays(delta_time)
end

local shot_fx_remote = net_folder and net_folder:FindFirstChild("ShotFx")
if shot_fx_remote then
    local shot_fx_conn
    shot_fx_conn = shot_fx_remote.OnClientEvent:Connect(function(shooter, origin, hit_position, end_position, kind, weapon_name, extra)
        if not Gui.screen_gui.Parent then
            shot_fx_conn:Disconnect()
            return
        end
        if shooter == local_player and kind == "own" then
            local target = last_shot_target
            if not target and type(extra) == "table" then
                target = get_character_from_part(extra[1])
            end
            show_hit_effects(target or (overlay_state.current_target and overlay_state.current_target.character))
        end
    end)
    register_rt_cleanup(function()
        if shot_fx_conn then shot_fx_conn:Disconnect() end
    end)
end

return { update = update_aim_features }
end)()

local rendering_features = (function()
local rendering_state = {
    fps_boost = false,
    fullbright = false,
    quality_level = nil,
    global_shadows = nil,
    brightness = nil,
    clock_time = nil,
    fog_end = nil,
    ambient = nil,
    outdoor_ambient = nil
}

local function update_rendering()
    local fps_boost = get_checkbox("render_fps_boost") or get_checkbox("world_fps_boost")
    local fullbright = get_checkbox("render_fullbright")

    if fps_boost ~= rendering_state.fps_boost then
        if fps_boost then
            rendering_state.quality_level = settings().Rendering.QualityLevel
            rendering_state.global_shadows = Lighting.GlobalShadows
            pcall(function()
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            end)
            Lighting.GlobalShadows = false
        else
            if rendering_state.quality_level then
                pcall(function()
                    settings().Rendering.QualityLevel = rendering_state.quality_level
                end)
            end

            if rendering_state.global_shadows ~= nil then
                Lighting.GlobalShadows = rendering_state.global_shadows
            end
        end

        rendering_state.fps_boost = fps_boost
    end

    if fullbright ~= rendering_state.fullbright then
        if fullbright then
            rendering_state.brightness = Lighting.Brightness
            rendering_state.clock_time = Lighting.ClockTime
            rendering_state.fog_end = Lighting.FogEnd
            rendering_state.ambient = Lighting.Ambient
            rendering_state.outdoor_ambient = Lighting.OutdoorAmbient
            Lighting.Brightness = 2
            Lighting.ClockTime = 12
            Lighting.FogEnd = 100000
            Lighting.Ambient = Color3.new(1, 1, 1)
            Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        else
            if rendering_state.brightness ~= nil then
                Lighting.Brightness = rendering_state.brightness
            end

            if rendering_state.clock_time ~= nil then
                Lighting.ClockTime = rendering_state.clock_time
            end

            if rendering_state.fog_end ~= nil then
                Lighting.FogEnd = rendering_state.fog_end
            end

            if rendering_state.ambient ~= nil then
                Lighting.Ambient = rendering_state.ambient
            end

            if rendering_state.outdoor_ambient ~= nil then
                Lighting.OutdoorAmbient = rendering_state.outdoor_ambient
            end
        end

        rendering_state.fullbright = fullbright
    end
end

return { update = update_rendering }
end)()

local visual_features = (function()
local gun_chams_colors = {
    Cyan = Color3.fromRGB(60, 220, 255),
    Purple = Color3.fromRGB(175, 80, 255),
    Green = Color3.fromRGB(60, 255, 90),
    Blue = Color3.fromRGB(60, 140, 255),
    Yellow = Color3.fromRGB(255, 230, 70),
    Red = Color3.fromRGB(255, 60, 60),
    White = Color3.fromRGB(255, 255, 255),
    Pink = Color3.fromRGB(255, 105, 200),
    Orange = Color3.fromRGB(255, 150, 40),
    Ice = Color3.fromRGB(170, 240, 255),
    Lime = Color3.fromRGB(180, 255, 70),
    Gold = Color3.fromRGB(255, 205, 70)
}

local gun_chams_objects = {}
local gun_chams_originals = {}
local gun_chams_neon_state = {}
local gun_chams_hl_state = {}
local gun_chams_next_scan = 0
local gun_chams_clock = 0

local function is_gun_model(model)
    if not model:IsA("Model") then
        return false
    end
    if type(model:GetAttribute("Weapon")) == "string" or CollectionService:HasTag(model, "TF_DroppedGun") then
        return true
    end
    return model:GetAttribute("Rig") ~= nil
end

local function gun_chams_selected(name, fallback)
    return gun_chams_colors[name] or gun_chams_colors[fallback]
end

-- one highlight per gun model, colours animated every frame (no rescans)
local function gun_chams_apply(highlight, style, time, speed, opacity, base, second)
    local color = base
    local fill = 1 - opacity * 0.5
    local outline = 0.05

    if style == "Outline" then
        fill = 1
        outline = 0
    elseif style == "Pulse" then
        local wave = 0.5 + 0.5 * math.sin(time * speed)
        fill = 1 - opacity * (0.2 + 0.6 * wave)
        outline = 0.1 * wave
    elseif style == "Rainbow" then
        color = Color3.fromHSV((time * speed * 0.12) % 1, 0.85, 1)
        fill = 1 - opacity * 0.45
        outline = 0.05 + 0.1 * math.abs(math.sin(time * speed * 0.5))
    elseif style == "Gradient" then
        local wave = 0.5 + 0.5 * math.sin(time * speed * 0.6)
        color = base:Lerp(second, wave)
        fill = 1 - opacity * 0.45
    elseif style == "Neon" then
        fill = 1 - opacity * 0.15
        outline = 0.35
    end

    highlight.FillColor = color
    highlight.FillTransparency = math.clamp(fill, 0, 1)
    highlight.OutlineColor = color:Lerp(Color3.new(1, 1, 1), 0.4)
    highlight.OutlineTransparency = math.clamp(outline, 0, 1)

    return color
end

local function gun_chams_set_neon(model, color)
    local state = gun_chams_originals[model]

    if not state then
        state = {}
        gun_chams_originals[model] = state
    end

    for _, descendant in model:GetDescendants() do
        if descendant:IsA("BasePart") then
            if not state[descendant] then
                state[descendant] = { Material = descendant.Material, Color = descendant.Color }
            end

            descendant.Material = Enum.Material.Neon
            descendant.Color = color
        end
    end
end

local function gun_chams_restore_neon(model)
    local state = gun_chams_originals[model]

    if not state then
        return
    end

    for part, original in state do
        if part.Parent then
            part.Material = original.Material
            part.Color = original.Color
        end
    end

    gun_chams_originals[model] = nil
end

local function update_gun_chams()
    local enabled = get_checkbox("gun_chams_enable")

    if not enabled then
        for model, highlight in gun_chams_objects do
            highlight:Destroy()
            gun_chams_restore_neon(model)
        end

        table.clear(gun_chams_objects)
        table.clear(gun_chams_originals)
        table.clear(gun_chams_neon_state)
        table.clear(gun_chams_hl_state)
        return
    end

    local now = os.clock()
    gun_chams_clock = now

    local style = get_dropdown("gun_chams_style", "Glow")
    local speed = get_slider("gun_chams_speed", 6) * 0.8
    local opacity = math.clamp(get_slider("gun_chams_fill", 55) / 100, 0, 1)
    local base = gun_chams_selected(get_dropdown("gun_chams_color", "Cyan"), "Cyan")
    local second = gun_chams_selected(get_dropdown("gun_chams_color2", "Purple"), "Purple")
    local want_outline = get_checkbox("gun_chams_outline")
    local others = get_checkbox("gun_chams_others")

    if now >= gun_chams_next_scan then
        gun_chams_next_scan = now + 0.25

        local active_models = {}
        local camera = workspace.CurrentCamera
        local my_character = local_player.Character

        local function consider(model)
            if active_models[model] or not model.Parent or not is_gun_model(model) then
                return
            end

            if not others and my_character and not model:IsDescendantOf(my_character) then
                return
            end

            active_models[model] = true

            local highlight = gun_chams_objects[model]

            if not highlight then
                highlight = Instance.new("Highlight")
                highlight.Name = "nerest_weapon_chams"
                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                highlight.Adornee = model
                highlight.Parent = model
                gun_chams_objects[model] = highlight
            end
        end

        if others then
            for _, player in Players:GetPlayers() do
                local ch = player.Character
                if ch then
                    for _, descendant in ch:GetChildren() do
                        if descendant:IsA("Model") then
                            consider(descendant)
                        end
                    end
                end
            end
            for _, dropped in CollectionService:GetTagged("TF_DroppedGun") do
                if dropped:IsA("Model") then
                    consider(dropped)
                end
            end
        elseif my_character then
            for _, descendant in my_character:GetChildren() do
                if descendant:IsA("Model") then
                    consider(descendant)
                end
            end
        end

        if camera then
            for _, child in camera:GetChildren() do
                if child:IsA("Model") then
                    consider(child)
                end
            end
        end

        for model, highlight in gun_chams_objects do
            if not active_models[model] or not model.Parent then
                highlight:Destroy()
                gun_chams_restore_neon(model)
                gun_chams_objects[model] = nil
            end
        end
    end

    local is_animated = (style == "Pulse" or style == "Rainbow" or style == "Chromatic" or style == "Wave" or style == "Strobe")
    for model, highlight in gun_chams_objects do
        if model.Parent then
            local st = gun_chams_hl_state[model]
            if is_animated or not st or st.style ~= style or st.opacity ~= opacity or st.base ~= base or st.second ~= second or st.outline ~= want_outline then
                local color = gun_chams_apply(highlight, style, gun_chams_clock, speed, opacity, base, second)
                if not want_outline then
                    highlight.OutlineTransparency = 1
                end
                if style == "Neon" then
                    if gun_chams_neon_state[model] ~= color then
                        gun_chams_set_neon(model, color)
                        gun_chams_neon_state[model] = color
                    end
                elseif gun_chams_neon_state[model] ~= nil then
                    gun_chams_restore_neon(model)
                    gun_chams_neon_state[model] = nil
                end
                if not st then
                    gun_chams_hl_state[model] = { style = style, opacity = opacity, base = base, second = second, outline = want_outline }
                else
                    st.style, st.opacity, st.base, st.second, st.outline = style, opacity, base, second, want_outline
                end
            end
        end
    end
end

local lighting_state = { active = false }
local atmosphere_state = { active = false }
local sky_state = { active = false }
local shadow_state = { active = false }
local fog_state = { active = false }

local function update_world_lighting()
    if get_checkbox("render_fullbright") then
        return
    end
    local enabled = get_checkbox("world_lighting")
    if enabled and not lighting_state.active then
        lighting_state.active = true
        lighting_state.clock_time = Lighting.ClockTime
        lighting_state.brightness = Lighting.Brightness
        lighting_state.ambient = Lighting.Ambient
        lighting_state.outdoor_ambient = Lighting.OutdoorAmbient
    end
    if not enabled then
        if lighting_state.active then
            Lighting.ClockTime = lighting_state.clock_time
            Lighting.Brightness = lighting_state.brightness
            Lighting.Ambient = lighting_state.ambient
            Lighting.OutdoorAmbient = lighting_state.outdoor_ambient
            lighting_state.active = false
        end
        return
    end
    Lighting.ClockTime = get_slider("world_time", 12)
    Lighting.Brightness = get_slider("world_brightness", 3)
    Lighting.Ambient = Color3.fromRGB(105, 105, 105)
    Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 140)
end

local function update_world_atmosphere()
    local enabled = get_checkbox("world_atmosphere")
    if enabled and not atmosphere_state.active then
        local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
        atmosphere_state.created = atmosphere == nil
        if not atmosphere then
            atmosphere = Instance.new("Atmosphere")
            atmosphere.Name = "nerest_atmosphere"
            atmosphere.Parent = Lighting
        end
        atmosphere_state.instance = atmosphere
        atmosphere_state.density = atmosphere.Density
        atmosphere_state.offset = atmosphere.Offset
        atmosphere_state.color = atmosphere.Color
        atmosphere_state.decay = atmosphere.Decay
        atmosphere_state.glare = atmosphere.Glare
        atmosphere_state.haze = atmosphere.Haze
        atmosphere_state.fog_end = Lighting.FogEnd
        atmosphere_state.active = true
    end
    if not enabled then
        if atmosphere_state.active and atmosphere_state.instance then
            local atmosphere = atmosphere_state.instance
            if atmosphere_state.created then
                atmosphere:Destroy()
            else
                atmosphere.Density = atmosphere_state.density
                atmosphere.Offset = atmosphere_state.offset
                atmosphere.Color = atmosphere_state.color
                atmosphere.Decay = atmosphere_state.decay
                atmosphere.Glare = atmosphere_state.glare
                atmosphere.Haze = atmosphere_state.haze
                Lighting.FogEnd = atmosphere_state.fog_end
            end
        end
        atmosphere_state.active = false
        atmosphere_state.instance = nil
        return
    end
    local atmosphere = atmosphere_state.instance
    if not atmosphere then
        return
    end
    local density = get_slider("world_density", 18) / 100
    atmosphere.Density = density * 0.4
    atmosphere.Offset = 0.15
    atmosphere.Color = Color3.fromRGB(170, 190, 210)
    atmosphere.Decay = Color3.fromRGB(90, 110, 135)
    atmosphere.Glare = 0.2
    atmosphere.Haze = 1.4 + density * 4
    if not get_checkbox("render_fullbright") then
        Lighting.FogEnd = get_slider("world_fog_end", 1200)
    end
end

local function update_world_sky()
    local enabled = get_checkbox("world_skybox")
    if enabled and not sky_state.active then
        local sky = Lighting:FindFirstChildOfClass("Sky")
        sky_state.created = sky == nil
        if not sky then
            sky = Instance.new("Sky")
            sky.Name = "nerest_sky"
            sky.SkyboxBk = "rbxasset://textures/sky/sky512_bk.tex"
            sky.SkyboxDn = "rbxasset://textures/sky/sky512_dn.tex"
            sky.SkyboxFt = "rbxasset://textures/sky/sky512_ft.tex"
            sky.SkyboxLf = "rbxasset://textures/sky/sky512_lf.tex"
            sky.SkyboxRt = "rbxasset://textures/sky/sky512_rt.tex"
            sky.SkyboxUp = "rbxasset://textures/sky/sky512_up.tex"
            sky.Parent = Lighting
        end
        sky_state.instance = sky
        sky_state.star_count = sky.StarCount
        sky_state.celestial_bodies = sky.CelestialBodiesShown
        sky_state.sun_angular_size = sky.SunAngularSize
        sky_state.moon_angular_size = sky.MoonAngularSize
        sky_state.active = true
    end
    if not enabled then
        if sky_state.active and sky_state.instance then
            local sky = sky_state.instance
            if sky_state.created then
                sky:Destroy()
            else
                sky.StarCount = sky_state.star_count
                sky.CelestialBodiesShown = sky_state.celestial_bodies
                sky.SunAngularSize = sky_state.sun_angular_size
                sky.MoonAngularSize = sky_state.moon_angular_size
            end
        end
        sky_state.active = false
        sky_state.instance = nil
        return
    end
    local sky = sky_state.instance
    if not sky then
        return
    end
    local style = get_dropdown("world_sky_style", "Day")
    sky.CelestialBodiesShown = true
    if style == "Night" then
        sky.StarCount = 3000
        sky.SunAngularSize = 4
        sky.MoonAngularSize = 16
        if not get_checkbox("world_lighting") and not get_checkbox("render_fullbright") then
            Lighting.ClockTime = 0
        end
    elseif style == "Sunset" then
        sky.StarCount = 350
        sky.SunAngularSize = 26
        sky.MoonAngularSize = 12
        if not get_checkbox("world_lighting") and not get_checkbox("render_fullbright") then
            Lighting.ClockTime = 17.5
        end
    else
        sky.StarCount = 0
        sky.SunAngularSize = 21
        sky.MoonAngularSize = 10
        if not get_checkbox("world_lighting") and not get_checkbox("render_fullbright") then
            Lighting.ClockTime = 12
        end
    end
end

local function update_world_misc()
    local rendering_override = get_checkbox("render_fullbright") or get_checkbox("render_fps_boost") or get_checkbox("world_fps_boost")
    local no_shadows = get_checkbox("world_no_shadows")
    if rendering_override then
        if no_shadows and not shadow_state.active then
            shadow_state.deferred = true
        end
    else
        if shadow_state.deferred then
            shadow_state.deferred = false
            shadow_state.active = false
            shadow_state.value = nil
        end
        if no_shadows and not shadow_state.active then
            shadow_state.active = true
            shadow_state.value = Lighting.GlobalShadows
        end
        if no_shadows then
            Lighting.GlobalShadows = false
        elseif shadow_state.active then
            Lighting.GlobalShadows = shadow_state.value
            shadow_state.active = false
        end
    end
    local no_fog = get_checkbox("world_no_fog")
    if get_checkbox("render_fullbright") then
        if no_fog and not fog_state.active then
            fog_state.deferred = true
        end
        Lighting.FogEnd = 100000
    else
        if fog_state.deferred then
            fog_state.deferred = false
            fog_state.active = false
            fog_state.value = nil
        end
        if no_fog and not fog_state.active then
            fog_state.active = true
            fog_state.value = Lighting.FogEnd
        end
        if no_fog then
            Lighting.FogEnd = 100000
        elseif fog_state.active then
            Lighting.FogEnd = fog_state.value
            fog_state.active = false
        end
    end
end

local weather_part = nil
local weather_emitter = nil
local function update_weather()
    local weather = get_dropdown("world_weather", "None")
    if weather == "None" then
        if weather_emitter and weather_emitter.Enabled then
            weather_emitter.Enabled = false
        end
        return
    end
    if not weather_part then
        weather_part = Instance.new("Part")
        weather_part.Name = "nerest_weather"
        weather_part.Anchored = true
        weather_part.CanCollide = false
        weather_part.CanQuery = false
        weather_part.CanTouch = false
        weather_part.Transparency = 1
        weather_part.Size = Vector3.new(1, 1, 1)
        weather_part.Parent = workspace
        weather_emitter = Instance.new("ParticleEmitter")
        weather_emitter.Name = "nerest_weather_emitter"
        weather_emitter.Parent = weather_part
    end
    local camera = workspace.CurrentCamera
    if camera then
        weather_part.CFrame = CFrame.new(camera.CFrame.Position + Vector3.new(0, 28, 0))
    end
    weather_emitter.Enabled = weather ~= "None"
    if weather == "None" then
        return
    end
    if weather == "Rain" then
        weather_emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
        weather_emitter.Color = ColorSequence.new(Color3.fromRGB(170, 205, 255))
        weather_emitter.Size = NumberSequence.new(0.09, 0.04)
        weather_emitter.Rate = 420
        weather_emitter.Lifetime = NumberRange.new(1.1, 1.5)
        weather_emitter.Speed = NumberRange.new(34, 42)
        weather_emitter.SpreadAngle = Vector2.new(12, 12)
        weather_emitter.EmissionDirection = Enum.NormalId.Bottom
        weather_emitter.Acceleration = Vector3.new(0, -55, 0)
        weather_emitter.Drag = 0.5
        weather_emitter.LightEmission = 0.15
    else
        weather_emitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
        weather_emitter.Color = ColorSequence.new(Color3.fromRGB(240, 245, 255))
        weather_emitter.Size = NumberSequence.new(0.22, 0.1)
        weather_emitter.Rate = 140
        weather_emitter.Lifetime = NumberRange.new(5, 7)
        weather_emitter.Speed = NumberRange.new(6, 10)
        weather_emitter.SpreadAngle = Vector2.new(35, 35)
        weather_emitter.EmissionDirection = Enum.NormalId.Bottom
        weather_emitter.Acceleration = Vector3.new(0, -2, 0)
        weather_emitter.Drag = 0.8
        weather_emitter.LightEmission = 0.35
    end
end

local skin_paint_colors = {
    Cyan = Color3.fromRGB(60, 220, 255),
    Crimson = Color3.fromRGB(235, 55, 75),
    Gold = Color3.fromRGB(255, 205, 70),
    ["Neon Purple"] = Color3.fromRGB(185, 80, 255),
    Emerald = Color3.fromRGB(65, 235, 130),
    ["Ice White"] = Color3.fromRGB(238, 246, 255),
    Obsidian = Color3.fromRGB(28, 30, 36),
    Rose = Color3.fromRGB(255, 125, 195),
    Orange = Color3.fromRGB(255, 145, 45)
}

local skin_paint_materials = {
    SmoothPlastic = Enum.Material.SmoothPlastic,
    Neon = Enum.Material.Neon,
    ForceField = Enum.Material.ForceField,
    Metal = Enum.Material.Metal,
    Foil = Enum.Material.Foil,
    Glass = Enum.Material.Glass
}

local skin_applied = {}
local custom_part_backups = setmetatable({}, { __mode = "k" })
local arms_part_backups = setmetatable({}, { __mode = "k" })
local char_part_backups = setmetatable({}, { __mode = "k" })
local skin_next_update = 0
local real_finishes_worn = local_player:GetAttribute("TF_FinishesWorn")
local last_spoofed_worn = nil
local finish_cfg_unlocked = false
local cached_real_str = "__unset__"
local cached_real_map = {}
local last_spoof_sig = nil
local last_spoof_val = nil

local finishes_conn = local_player:GetAttributeChangedSignal("TF_FinishesWorn"):Connect(function()
    local cur = local_player:GetAttribute("TF_FinishesWorn")
    if cur ~= last_spoofed_worn then
        real_finishes_worn = cur
        cached_real_str = "__unset__"
        last_spoof_sig = nil
    end
end)
register_rt_cleanup(function()
    if finishes_conn then finishes_conn:Disconnect() end
end)

local function run_isolated_game(fn, ...)
    if type(fn) ~= "function" then
        return false
    end
    local saved_id = (type(getthreadidentity) == "function") and getthreadidentity() or nil
    local args = table.pack(...)
    local ok, r1
    local done = false
    task.spawn(function()
        ok, r1 = pcall(fn, table.unpack(args, 1, args.n))
        done = true
    end)
    if saved_id and type(setthreadidentity) == "function" then
        pcall(setthreadidentity, saved_id)
    end
    if not done then
        return false
    end
    return ok, r1
end

local function decode_finishes_str(str)
    local out = {}
    if type(str) ~= "string" or str == "" then
        return out
    end
    local count = 0
    for k, v in string.gmatch(str, "(%w+)=(%w+)") do
        if count >= 64 then break end
        if #k >= 1 and #k <= 32 and #v >= 1 and #v <= 32 and out[k] == nil then
            out[k] = v
            count += 1
        end
    end
    return out
end

local function encode_finishes_tbl(tbl)
    local keys = {}
    for k, v in pairs(tbl) do
        if type(k) == "string" and #k >= 1 and #k <= 32 and string.match(k, "^%w+$")
            and type(v) == "string" and #v >= 1 and #v <= 32 and string.match(v, "^%w+$") then
            table.insert(keys, k)
        end
    end
    table.sort(keys)
    local parts = {}
    for _, k in ipairs(keys) do
        table.insert(parts, k .. "=" .. tbl[k])
    end
    return table.concat(parts, ";")
end

local function detect_held_weapon_name(character, camera)
    local wn = character and character:GetAttribute("TF_WeaponName")
    if type(wn) == "string" and wn ~= "" then
        return wn
    end
    local tg = local_player:GetAttribute("TF_GunTestGun")
    if type(tg) == "string" and tg ~= "" then
        return tg
    end
    local vm = camera and camera:FindFirstChild("TF_Viewmodel")
    if vm then
        local tpl = vm:GetAttribute("Template")
        if type(tpl) == "string" and tpl ~= "" then
            return tpl
        end
        local rig = vm:GetAttribute("Rig")
        if type(rig) == "string" and type(weapons) == "table" and type(weapons.list) == "function" then
            for _, w in weapons.list() do
                local wd = weapons.get(w.id)
                if wd and (wd.SkinnedRig == rig or wd.Rig == rig) then
                    return w.id
                end
            end
        end
    end
    return nil
end

local function unlock_finish_config()
    if finish_cfg_unlocked then
        return
    end
    finish_cfg_unlocked = true
    if type(finish_config) == "table" then
        if type(finish_config.EnabledKinds) == "table" then
            finish_config.EnabledKinds.Pattern = true
        end
        if type(finish_config.PatternGuns) == "table" and type(weapons) == "table" and type(weapons.list) == "function" then
            for _, w in weapons.list() do
                if type(w.id) == "string" then
                    finish_config.PatternGuns[w.id] = true
                end
            end
        end
    end
end

local function restore_worn_attribute()
    if last_spoofed_worn ~= nil then
        last_spoofed_worn = nil
        if local_player:GetAttribute("TF_FinishesWorn") ~= real_finishes_worn then
            local_player:SetAttribute("TF_FinishesWorn", real_finishes_worn)
        end
    end
end

local function skin_resolve_color(name)
    if name == "Rainbow" then
        return Color3.fromHSV((os.clock() * 0.25) % 1, 0.85, 1)
    end
    return skin_paint_colors[name] or skin_paint_colors.Cyan
end

local function restore_part_map(backup_map)
    for inst, orig in backup_map do
        if inst and inst.Parent then
            if orig.is_sa then
                pcall(function()
                    inst.Color = orig.color
                end)
            else
                pcall(function()
                    inst.Color = orig.color
                    inst.Material = orig.material
                    inst.Reflectance = orig.reflectance
                end)
            end
        end
        backup_map[inst] = nil
    end
end

local function style_part(part, backup_map, color, mat_name, refl)
    if part:IsA("BasePart") then
        if not backup_map[part] then
            backup_map[part] = {
                color = part.Color,
                material = part.Material,
                reflectance = part.Reflectance
            }
        end
        part.Color = color
        local mat = skin_paint_materials[mat_name]
        if mat then
            part.Material = mat
        end
        if type(refl) == "number" then
            part.Reflectance = refl
        end
        local sa = part:FindFirstChildOfClass("SurfaceAppearance")
        if sa and sa.Name ~= "TF_FinPattern" then
            if not backup_map[sa] then
                backup_map[sa] = { is_sa = true, color = sa.Color }
            end
            sa.Color = color
        end
    end
end

local function is_arm_or_glove_part(part)
    local lower = string.lower(part.Name)
    if string.find(lower, "arm", 1, true)
        or string.find(lower, "hand", 1, true)
        or string.find(lower, "sleeve", 1, true)
        or string.find(lower, "glove", 1, true)
        or string.find(lower, "wrist", 1, true)
        or string.find(lower, "finger", 1, true) then
        return true
    end
    return false
end

local function update_skin_changer()
    local now = os.clock()
    local skin_shared = _G.__nerest_skin_shared
    local want_skin = get_checkbox("skin_changer_enable")
    local want_custom = get_checkbox("skin_custom_enable")
    local want_arms = get_checkbox("skin_arms_enable")
    local want_char = get_checkbox("skin_char_enable")
    local custom_rainbow = (want_custom and get_dropdown("skin_custom_color", "Cyan") == "Rainbow")
        or (want_arms and get_dropdown("skin_arms_color", "Obsidian") == "Rainbow")
        or (want_char and get_dropdown("skin_char_color", "Cyan") == "Rainbow")

    local force_dirty = skin_shared and skin_shared.dirty
    if force_dirty then
        skin_shared.dirty = false
        if skin_shared.resetAll then
            skin_shared.resetAll = false
            restore_part_map(custom_part_backups)
            restore_part_map(arms_part_backups)
            restore_part_map(char_part_backups)
            restore_worn_attribute()
            local real_map = decode_finishes_str(real_finishes_worn)
            for model, data in skin_applied do
                if model.Parent then
                    local prev = (data.weapon and real_map[data.weapon]) or data.finish
                    run_isolated_game(gun_finish.apply, model, (prev == nil or prev == "") and nil or prev, data.weapon)
                    model:SetAttribute("TF_FinishApplied", prev or "")
                end
            end
            table.clear(skin_applied)
            return
        end
    elseif not custom_rainbow and now < skin_next_update then
        return
    end
    skin_next_update = now + (custom_rainbow and 0.05 or 0.18)

    local camera = workspace.CurrentCamera
    local character = local_player.Character
    local weapon_name = detect_held_weapon_name(character, camera)
    local weapon = type(weapon_name) == "string" and weapon_name ~= "" and weapons.get(weapon_name) or nil
    local rig_name = weapon and (weapon.Viewmodel == "Skinned" and weapon.SkinnedRig or weapon.Rig) or nil

    local function get_real_finishes_map()
        local key = real_finishes_worn or ""
        if cached_real_str ~= key then
            cached_real_str = key
            cached_real_map = decode_finishes_str(real_finishes_worn)
        end
        return cached_real_map
    end

    -- 1. Gun finishes (spoof TF_FinishesWorn so FinishController preserves our skins + instant apply)
    if not want_skin then
        restore_worn_attribute()
        if next(skin_applied) ~= nil then
            local real_map = get_real_finishes_map()
            for model, data in skin_applied do
                if model.Parent then
                    local previous_finish = (data.weapon and real_map[data.weapon]) or data.finish
                    run_isolated_game(gun_finish.apply, model, (previous_finish == nil or previous_finish == "") and nil or previous_finish, data.weapon)
                    model:SetAttribute("TF_FinishApplied", previous_finish or "")
                end
            end
            table.clear(skin_applied)
        end
    else
        unlock_finish_config()
        local default_finish = get_dropdown("skin_changer_finish", "Chrome")
        local use_saved = get_checkbox("skin_changer_use_saved")

        local spoof_sig = tostring(real_finishes_worn or "") .. "|" .. tostring(weapon_name or "") .. "|" .. tostring(default_finish) .. "|" .. (use_saved and "1" or "0") .. "|" .. tostring(cfg_gen.n)
        local spoofed = last_spoof_val
        if force_dirty or last_spoof_sig ~= spoof_sig or spoofed == nil then
            local desired_map = decode_finishes_str(real_finishes_worn)
            if use_saved and skin_shared and type(skin_shared.savedWeapons) == "table" then
                for w, f in pairs(skin_shared.savedWeapons) do
                    if type(w) == "string" and type(f) == "string" then
                        if f == "Factory" or f == "" then
                            desired_map[w] = nil
                        else
                            desired_map[w] = f
                        end
                    end
                end
            end
            if type(weapon_name) == "string" and weapon_name ~= "" then
                local has_saved = use_saved and skin_shared and type(skin_shared.savedWeapons[weapon_name]) == "string"
                if not has_saved then
                    if default_finish == "Factory" or default_finish == "" then
                        desired_map[weapon_name] = nil
                    else
                        desired_map[weapon_name] = default_finish
                    end
                end
            end
            spoofed = encode_finishes_tbl(desired_map)
            last_spoof_sig = spoof_sig
            last_spoof_val = spoofed
        end
        if local_player:GetAttribute("TF_FinishesWorn") ~= spoofed then
            last_spoofed_worn = spoofed
            local_player:SetAttribute("TF_FinishesWorn", spoofed)
        end
        if character and character:GetAttribute("TF_FinishFactory") == true then
            character:SetAttribute("TF_FinishFactory", nil)
        end

        local saved_finish = (use_saved and skin_shared and type(weapon_name) == "string") and skin_shared.savedWeapons[weapon_name] or nil
        local finish = saved_finish or default_finish
        local target_attr = (finish == "Factory" or finish == "") and "" or finish
        local active_models = {}

        local function apply_model_finish(model)
            active_models[model] = true
            if skin_applied[model] == nil then
                skin_applied[model] = { finish = model:GetAttribute("TF_FinishApplied") }
            end
            local data = skin_applied[model]
            local cur_attr = model:GetAttribute("TF_FinishApplied")
            if force_dirty or data.applied_finish ~= finish or data.weapon ~= weapon_name or cur_attr ~= target_attr then
                run_isolated_game(gun_finish.apply, model, target_attr == "" and nil or target_attr, weapon_name)
                model:SetAttribute("TF_FinishApplied", target_attr)
                data.applied_finish = finish
                data.weapon = weapon_name
            end
        end

        if camera then
            for _, child in camera:GetChildren() do
                if child:IsA("Model") and child:GetAttribute("Rig") ~= nil then
                    local child_rig = child:GetAttribute("Rig")
                    if not get_checkbox("skin_changer_per_weapon") or not rig_name or child_rig == rig_name then
                        apply_model_finish(child)
                    end
                end
            end
        end

        if character and get_checkbox("skin_changer_world") then
            for _, child in character:GetChildren() do
                if child:IsA("Model") and is_gun_model(child) then
                    apply_model_finish(child)
                end
            end
        end

        local real_map = get_real_finishes_map()
        for model, data in skin_applied do
            if not active_models[model] then
                if model.Parent then
                    local previous_finish = (data.weapon and real_map[data.weapon]) or data.finish
                    run_isolated_game(gun_finish.apply, model, (previous_finish == nil or previous_finish == "") and nil or previous_finish, data.weapon)
                    model:SetAttribute("TF_FinishApplied", previous_finish or "")
                end
                skin_applied[model] = nil
            end
        end
    end

    -- 2. Custom gun paint (color / material / reflectance)
    if not want_custom then
        if next(custom_part_backups) ~= nil then
            restore_part_map(custom_part_backups)
        end
    else
        local paint_col = skin_resolve_color(get_dropdown("skin_custom_color", "Cyan"))
        local paint_mat = get_dropdown("skin_custom_material", "Keep")
        local paint_refl = math.clamp(get_slider("skin_custom_reflectance", 15) / 100, 0, 1)

        local function paint_gun_model(model)
            for _, desc in model:GetDescendants() do
                if desc:IsA("BasePart") and desc.Transparency < 0.99 and not is_arm_or_glove_part(desc) then
                    local lower = string.lower(desc.Name)
                    if not string.find(lower, "root", 1, true)
                        and not string.find(lower, "aimpoint", 1, true)
                        and not string.find(lower, "muzzle", 1, true)
                        and not string.find(lower, "eject", 1, true)
                        and not string.find(lower, "sight", 1, true)
                        and not string.find(lower, "optic", 1, true)
                        and not string.find(lower, "lens", 1, true)
                        and not string.find(lower, "glass", 1, true)
                        and not string.find(lower, "reticle", 1, true)
                        and not string.find(lower, "laser", 1, true)
                        and not string.find(lower, "glow", 1, true) then
                        style_part(desc, custom_part_backups, paint_col, paint_mat, paint_refl)
                    end
                end
            end
        end

        if camera then
            for _, child in camera:GetChildren() do
                if child:IsA("Model") and child:GetAttribute("Rig") ~= nil then
                    paint_gun_model(child)
                end
            end
        end
        if character and get_checkbox("skin_changer_world") then
            for _, child in character:GetChildren() do
                if child:IsA("Model") and is_gun_model(child) then
                    paint_gun_model(child)
                end
            end
        end
    end

    -- 3. Custom first-person arms / gloves
    if not want_arms then
        if next(arms_part_backups) ~= nil then
            restore_part_map(arms_part_backups)
        end
    elseif camera then
        local arms_col = skin_resolve_color(get_dropdown("skin_arms_color", "Obsidian"))
        local arms_mat = get_dropdown("skin_arms_material", "Keep")
        for _, child in camera:GetChildren() do
            if child:IsA("Model") and child:GetAttribute("Rig") ~= nil then
                for _, desc in child:GetDescendants() do
                    if desc:IsA("BasePart") and desc.Transparency < 0.99 and is_arm_or_glove_part(desc) then
                        style_part(desc, arms_part_backups, arms_col, arms_mat, nil)
                    end
                end
            end
        end
    end

    -- 4. Custom character skin (visible in 3rd person)
    if not want_char then
        if next(char_part_backups) ~= nil then
            restore_part_map(char_part_backups)
        end
    elseif character then
        local char_col = skin_resolve_color(get_dropdown("skin_char_color", "Cyan"))
        local char_mat = get_dropdown("skin_char_material", "Keep")
        for _, child in character:GetChildren() do
            if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" and child.Transparency < 0.99 then
                style_part(child, char_part_backups, char_col, char_mat, nil)
            elseif child:IsA("Accessory") then
                for _, desc in child:GetDescendants() do
                    if desc:IsA("BasePart") and desc.Transparency < 0.99 then
                        style_part(desc, char_part_backups, char_col, char_mat, nil)
                    end
                end
            end
        end
    end
end

local color_grade_tints = {
    Neutral = Color3.fromRGB(255, 255, 255),
    Lavender = Color3.fromRGB(232, 218, 255),
    Cold = Color3.fromRGB(208, 232, 255),
    Warm = Color3.fromRGB(255, 228, 204),
    Emerald = Color3.fromRGB(210, 255, 228),
    Crimson = Color3.fromRGB(255, 210, 218)
}
local color_grade_effect = nil

local function update_color_grade()
    if not get_checkbox("world_color_grade") then
        if color_grade_effect then
            color_grade_effect:Destroy()
            color_grade_effect = nil
        end
        return
    end
    if not color_grade_effect or not color_grade_effect.Parent then
        color_grade_effect = Instance.new("ColorCorrectionEffect")
        color_grade_effect.Name = "nerest_color_grade"
        color_grade_effect.Parent = Lighting
    end
    color_grade_effect.Enabled = true
    color_grade_effect.Saturation = get_slider("world_saturation", 25) / 100
    color_grade_effect.Contrast = get_slider("world_contrast", 15) / 100
    color_grade_effect.TintColor = color_grade_tints[get_dropdown("world_tint_color", "Neutral")] or color_grade_tints.Neutral
end

local function update_clean_lens()
    if not get_checkbox("camera_no_bodycam") then
        return
    end
    local player_gui = local_player:FindFirstChildOfClass("PlayerGui")
    if player_gui then
        local bodycam_gui = player_gui:FindFirstChild("TF_Bodycam")
        if bodycam_gui and bodycam_gui:IsA("ScreenGui") then
            bodycam_gui.Enabled = false
        end
    end
    local bodycam_grade = Lighting:FindFirstChild("TF_BodycamGrade")
    if bodycam_grade and bodycam_grade:IsA("PostEffect") then
        bodycam_grade.Enabled = false
    end
end

local tp_hidden_vm = setmetatable({}, { __mode = "k" })
local tp_was_active = false
local tp_char_ref = nil
local tp_char_parts = {}
local tp_char_next_scan = 0
local tp_vm_parts = {}
local tp_vm_next_scan = 0
local tp_ray_params = RaycastParams.new()
tp_ray_params.FilterType = Enum.RaycastFilterType.Exclude
tp_ray_params.IgnoreWater = true
local tp_ray_ver = -1

local function restore_tp_viewmodel()
    for inst, prev in tp_hidden_vm do
        if inst and inst.Parent then
            pcall(function()
                inst.LocalTransparencyModifier = prev
            end)
        end
        tp_hidden_vm[inst] = nil
    end
end

local function update_camera_post()
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end
    if cfg_val.camera_fov_enable then
        local target_fov = cfg_val.camera_fov_value or 110
        if not cfg_val.camera_no_ads_zoom and view.adsZoom and view.adsZoom > 1.001 then
            local zoom_tan = math.tan(math.rad(target_fov / 2)) / view.adsZoom
            target_fov = math.deg(math.atan(zoom_tan) * 2)
        end
        view.baseFov = target_fov
        camera.FieldOfView = math.clamp(target_fov, 10, 140)
    end

    local character = local_player.Character
    local tp_enabled = cfg_val.camera_third_person == true
        and view.life == "Live"
        and character ~= nil
        and not (cfg_val.camera_tp_ads_fp and (view.scoped or (view.adsAlpha or 0) > 0.75))

    if tp_enabled then
        local head = character:FindFirstChild("Head")
        local root = character:FindFirstChild("HumanoidRootPart")
        local pivot = head and head.Position or (root and (root.Position + Vector3.new(0, 1.5, 0)))
        if pivot then
            local cam_rot = camera.CFrame.Rotation
            local dist = cfg_val.camera_tp_distance or 9
            local off_x = cfg_val.camera_tp_offset_x or 1.5
            local off_y = cfg_val.camera_tp_offset_y or 1.2
            local offset_world = cam_rot:VectorToWorldSpace(Vector3.new(off_x, off_y, dist))

            local base, ver = get_ignore_base()
            if tp_ray_ver ~= ver then
                tp_ray_params.FilterDescendantsInstances = base
                tp_ray_ver = ver
            end
            local hit = workspace:Raycast(pivot, offset_world, tp_ray_params)
            local final_pos
            if hit and offset_world.Magnitude > 0.01 then
                local safe_dist = math.max(0.5, (hit.Position - pivot).Magnitude - 0.45)
                final_pos = pivot + offset_world.Unit * safe_dist
            else
                final_pos = pivot + offset_world
            end
            camera.CFrame = CFrame.new(final_pos) * cam_rot

            local now_tp = os.clock()
            if tp_char_ref ~= character or now_tp >= tp_char_next_scan then
                tp_char_ref = character
                tp_char_next_scan = now_tp + 0.5
                table.clear(tp_char_parts)
                for _, desc in character:GetDescendants() do
                    if desc:IsA("BasePart") or desc:IsA("Decal") then
                        table.insert(tp_char_parts, desc)
                    end
                end
            end
            for i = 1, #tp_char_parts do
                local desc = tp_char_parts[i]
                if desc.Parent and desc.LocalTransparencyModifier ~= 0 then
                    desc.LocalTransparencyModifier = 0
                end
            end

            if now_tp >= tp_vm_next_scan then
                tp_vm_next_scan = now_tp + 0.25
                table.clear(tp_vm_parts)
                for _, child in camera:GetChildren() do
                    if child:IsA("Model") and child:GetAttribute("Rig") ~= nil then
                        for _, desc in child:GetDescendants() do
                            if desc:IsA("BasePart") or desc:IsA("Decal") then
                                if tp_hidden_vm[desc] == nil then
                                    tp_hidden_vm[desc] = desc.LocalTransparencyModifier
                                end
                                table.insert(tp_vm_parts, desc)
                            end
                        end
                    end
                end
            end
            for i = 1, #tp_vm_parts do
                local desc = tp_vm_parts[i]
                if desc.Parent and desc.LocalTransparencyModifier ~= 1 then
                    desc.LocalTransparencyModifier = 1
                end
            end
            tp_was_active = true
        end
    elseif tp_was_active then
        restore_tp_viewmodel()
        tp_was_active = false
    end

    if not tp_enabled and cfg_val.viewmodel_offset_enable then
        local ox = cfg_val.viewmodel_offset_x or 0
        local oy = cfg_val.viewmodel_offset_y or 0
        local oz = cfg_val.viewmodel_offset_z or 0
        local ads_scale = 1 - math.clamp(view.adsAlpha or 0, 0, 1) * 0.85
        if math.abs(ox) > 0.001 or math.abs(oy) > 0.001 or math.abs(oz) > 0.001 then
            local delta_world = camera.CFrame:VectorToWorldSpace(Vector3.new(ox, oy, -oz) * ads_scale)
            for _, child in camera:GetChildren() do
                if child:IsA("Model") and child:GetAttribute("Rig") ~= nil then
                    local root_part = child.PrimaryPart or child:FindFirstChild("HumanoidRootPart") or child:FindFirstChildWhichIsA("BasePart")
                    if root_part then
                        root_part.CFrame = root_part.CFrame + delta_world
                    end
                end
            end
        end
    end
    if cfg_val.camera_aspect_enable then
        local stretch = (cfg_val.camera_aspect_value or 80) / 100
        local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = camera.CFrame:GetComponents()
        camera.CFrame = CFrame.new(x, y, z, r00 * stretch, r01, r02, r10 * stretch, r11, r12, r20 * stretch, r21, r22)
    end
end

local function update_world_visuals()
    update_world_lighting()
    update_world_atmosphere()
    update_world_sky()
    update_world_misc()
    update_weather()
    update_color_grade()
    update_clean_lens()
end

return {
    update_gun_chams = update_gun_chams,
    update_world = update_world_visuals,
    update_skin = update_skin_changer,
    update_camera_post = update_camera_post
}
end)()

local anti_afk_connection
anti_afk_connection = local_player.Idled:Connect(function()
    if not Gui.screen_gui.Parent then
        anti_afk_connection:Disconnect()
        return
    end
    if not get_checkbox("anti_afk_enable") then
        return
    end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0), workspace.CurrentCamera and workspace.CurrentCamera.CFrame or CFrame.identity)
    end)
end)
register_rt_cleanup(function()
    if anti_afk_connection then anti_afk_connection:Disconnect() end
end)

local esp_features = (function()
local esp_colors = {
    Purple = Color3.fromRGB(175, 80, 255),
    Cyan = Color3.fromRGB(60, 225, 255),
    Green = Color3.fromRGB(60, 255, 90),
    Blue = Color3.fromRGB(60, 140, 255),
    Yellow = Color3.fromRGB(255, 230, 70),
    Red = Color3.fromRGB(255, 60, 60),
    White = Color3.fromRGB(255, 255, 255)
}

local esp_canvas = Instance.new("Folder")
esp_canvas.Name = "nerest_esp_canvas"
esp_canvas.Parent = Gui.screen_gui

local esp_objects = {}

local function make_line(parent, z_index, color)
    local frame = Instance.new("Frame")
    frame.BorderSizePixel = 0
    frame.BackgroundColor3 = color
    frame.ZIndex = z_index
    frame.Visible = false
    frame.Parent = parent
    return frame
end

local function create_esp(character)
    local highlight = Instance.new("Highlight")
    highlight.Name = "nerest_highlight"
    highlight.Adornee = character
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillTransparency = 0.68
    highlight.OutlineTransparency = 0.08
    highlight.Enabled = false
    highlight.Parent = character

    local container = Instance.new("Frame")
    container.Name = "nerest_esp_entry"
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0
    container.Visible = false
    container.Parent = esp_canvas

    local full_outline = Instance.new("Frame")
    full_outline.Size = UDim2.new(1, 2, 1, 2)
    full_outline.Position = UDim2.fromOffset(-1, -1)
    full_outline.BackgroundTransparency = 1
    full_outline.Visible = false
    full_outline.Parent = container
    local full_outline_stroke = Instance.new("UIStroke")
    full_outline_stroke.Color = Color3.new(0, 0, 0)
    full_outline_stroke.Thickness = 2.4
    full_outline_stroke.Transparency = 0.3
    full_outline_stroke.Parent = full_outline

    local full_box = Instance.new("Frame")
    full_box.Size = UDim2.fromScale(1, 1)
    full_box.BackgroundTransparency = 1
    full_box.Visible = false
    full_box.Parent = container
    local full_box_stroke = Instance.new("UIStroke")
    full_box_stroke.Color = Color3.new(1, 1, 1)
    full_box_stroke.Thickness = 1
    full_box_stroke.Parent = full_box

    local corners = {}
    local corner_shadows = {}
    for index = 1, 8 do
        corner_shadows[index] = make_line(container, 2, Color3.new(0, 0, 0))
        corners[index] = make_line(container, 3, Color3.new(1, 1, 1))
    end

    local hp_bg = Instance.new("Frame")
    hp_bg.Position = UDim2.fromOffset(-6, -1)
    hp_bg.Size = UDim2.new(0, 4, 1, 2)
    hp_bg.BackgroundColor3 = Color3.fromRGB(10, 12, 16)
    hp_bg.BackgroundTransparency = 0.2
    hp_bg.BorderSizePixel = 0
    hp_bg.ZIndex = 2
    hp_bg.Visible = false
    hp_bg.Parent = container

    local hp_fill = Instance.new("Frame")
    hp_fill.AnchorPoint = Vector2.new(0, 1)
    hp_fill.Position = UDim2.new(0, 1, 1, -1)
    hp_fill.Size = UDim2.new(0, 2, 1, -2)
    hp_fill.BackgroundColor3 = Color3.fromRGB(80, 245, 120)
    hp_fill.BorderSizePixel = 0
    hp_fill.ZIndex = 3
    hp_fill.Parent = hp_bg

    local name_label = Instance.new("TextLabel")
    name_label.AnchorPoint = Vector2.new(0.5, 1)
    name_label.Position = UDim2.new(0.5, 0, 0, -3)
    name_label.Size = UDim2.fromOffset(180, 14)
    name_label.BackgroundTransparency = 1
    name_label.Font = Enum.Font.GothamBold
    name_label.TextSize = 11
    name_label.TextColor3 = Color3.fromRGB(245, 247, 252)
    name_label.TextStrokeColor3 = Color3.new(0, 0, 0)
    name_label.TextStrokeTransparency = 0.2
    name_label.ZIndex = 4
    name_label.Visible = false
    name_label.Parent = container

    local bottom_label = Instance.new("TextLabel")
    bottom_label.AnchorPoint = Vector2.new(0.5, 0)
    bottom_label.Position = UDim2.new(0.5, 0, 1, 2)
    bottom_label.Size = UDim2.fromOffset(180, 14)
    bottom_label.BackgroundTransparency = 1
    bottom_label.Font = Enum.Font.GothamMedium
    bottom_label.TextSize = 10
    bottom_label.TextColor3 = Color3.fromRGB(205, 214, 228)
    bottom_label.TextStrokeColor3 = Color3.new(0, 0, 0)
    bottom_label.TextStrokeTransparency = 0.25
    bottom_label.ZIndex = 4
    bottom_label.Visible = false
    bottom_label.Parent = container

    local snapline = Instance.new("Frame")
    snapline.AnchorPoint = Vector2.new(0.5, 0.5)
    snapline.BorderSizePixel = 0
    snapline.ZIndex = 1
    snapline.Visible = false
    snapline.Parent = esp_canvas

    return {
        highlight = highlight,
        container = container,
        full_outline = full_outline,
        full_box = full_box,
        full_box_stroke = full_box_stroke,
        corners = corners,
        corner_shadows = corner_shadows,
        hp_bg = hp_bg,
        hp_fill = hp_fill,
        name_label = name_label,
        bottom_label = bottom_label,
        snapline = snapline
    }
end

local function destroy_esp(object)
    object.highlight:Destroy()
    object.container:Destroy()
    object.snapline:Destroy()
end

local esp_teammate_color = Color3.fromRGB(60, 140, 255)
local esp_active_characters = {}

local function set_corner_rect(line, shadow, x, y, w, h, color, geom_dirty, col_dirty, vis_dirty)
    if geom_dirty then
        line.Position = UDim2.fromOffset(x, y)
        line.Size = UDim2.fromOffset(w, h)
        shadow.Position = UDim2.fromOffset(x - 1, y - 1)
        shadow.Size = UDim2.fromOffset(w + 2, h + 2)
    end
    if col_dirty then
        line.BackgroundColor3 = color
    end
    if vis_dirty then
        line.Visible = true
        shadow.Visible = true
    end
end

local function clear_esp_objects()
    if next(esp_objects) ~= nil then
        for _, object in esp_objects do
            destroy_esp(object)
        end
        table.clear(esp_objects)
    end
end
register_rt_cleanup(clear_esp_objects)

local ESP_TOP_FALLBACK = Vector3.new(0, 1.6, 0)
local ESP_TOP_PAD = Vector3.new(0, 0.65, 0)
local ESP_BOT_PAD = Vector3.new(0, 3.0, 0)

local function update_esp()
    if not cfg_val.esp_enable then
        clear_esp_objects()
        return
    end
    local use_chams = cfg_val.esp_chams == true
    local use_box = cfg_val.esp_box == true
    local use_hp = cfg_val.esp_health_bar == true
    local use_name = cfg_val.esp_name == true
    local use_dist = cfg_val.esp_distance == true
    local use_weapon = cfg_val.esp_weapon == true
    local use_snap = cfg_val.esp_snaplines == true
    local need_2d = use_box or use_hp or use_name or use_dist or use_weapon or use_snap
    if not use_chams and not need_2d then
        clear_esp_objects()
        return
    end
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end
    local viewport = camera.ViewportSize
    local max_distance = get_slider("esp_max_distance", 0)
    if max_distance <= 0 then
        max_distance = 10000
    end
    local box_style = cfg_val.esp_box_style or "Corner"
    local use_shield = cfg_val.esp_shield_marker == true
    local snap_origin_mode = cfg_val.esp_snapline_origin or "Bottom"
    local chams_fill = (cfg_val.esp_chams_fill or 68) / 100
    local chams_outline = (cfg_val.esp_chams_outline or 8) / 100
    local include_zombies = cfg_val.esp_zombies == true
    local only_zombies = include_zombies and not cfg_val.esp_include_zombies
    local esp_team_check = cfg_val.esp_team_check == true
    local esp_visible_check = cfg_val.esp_visible_check == true
    local visible_color_name = cfg_val.esp_visible_color or "Purple"
    local hidden_color_name = cfg_val.esp_hidden_color or "Red"
    local visible_color = esp_colors[visible_color_name] or esp_colors.Purple
    local hidden_color = esp_colors[hidden_color_name] or esp_colors.Red
    local need_vis_ray = esp_visible_check or (visible_color_name ~= hidden_color_name)
    local cam_pos = camera.CFrame.Position
    local my_char = local_player.Character
    local local_team = local_player:GetAttribute("TF_Team")
    local is_ffa = ReplicatedStorage:GetAttribute("TF_MatchFfa") == true or type(local_team) ~= "string"

    local snap_origin_x = viewport.X * 0.5
    local snap_origin_y = viewport.Y
    if snap_origin_mode == "Center" then
        snap_origin_y = viewport.Y * 0.5
    elseif snap_origin_mode == "Top" then
        snap_origin_y = 0
    end

    local now_vis = os.clock()
    local vis_ray_used = 0
    local created_this_frame = 0
    local active_characters = esp_active_characters
    table.clear(active_characters)
    for _, character in get_target_characters(not esp_team_check, include_zombies, false) do
        if character == my_char then
            continue
        end
        local info = get_char_info(character)
        if only_zombies and not info.is_zombie then
            continue
        end
        local humanoid = info.humanoid
        local root = info.root
        local alive = if humanoid then humanoid.Health > 0 else (info.is_zombie and character.Parent ~= nil and character:GetAttribute("TF_ZombieRagdoll") == nil)
        if not alive or not root or info.is_corpse then
            continue
        end
        local distance = (root.Position - cam_pos).Magnitude
        if distance > max_distance then
            continue
        end
        local root_screen, root_on
        if need_2d or need_vis_ray then
            root_screen, root_on = camera:WorldToViewportPoint(root.Position)
        end
        local head = info.head
        local teammate = (not is_ffa) and (info.team == local_team)
        local visible = true
        if need_vis_ray and (esp_visible_check or not teammate) and (use_chams or root_screen.Z > 0.1) then
            local ev = esp_vis_cache[character]
            if ev and now_vis - ev.at <= 0.25 then
                visible = ev.visible
            elseif vis_ray_used < 3 then
                vis_ray_used += 1
                local check_pos = head and head.Position or root.Position
                visible = is_position_visible(check_pos, character, "esp")
                esp_vis_cache[character] = { at = now_vis, visible = visible }
            elseif ev then
                visible = ev.visible
            end
            if esp_visible_check and not visible then
                continue
            end
        end
        active_characters[character] = true
        local object = esp_objects[character]
        if not object then
            if created_this_frame >= 2 then
                continue
            end
            created_this_frame += 1
            object = create_esp(character)
            esp_objects[character] = object
        end

        local color = teammate and esp_teammate_color or (visible and visible_color or hidden_color)

        if object._hl_en ~= use_chams then
            object.highlight.Enabled = use_chams
            object._hl_en = use_chams
        end
        if use_chams then
            if object._hl_col ~= color then
                object.highlight.FillColor = color
                object.highlight.OutlineColor = color
                object._hl_col = color
            end
            if object._hl_fill ~= chams_fill then
                object.highlight.FillTransparency = chams_fill
                object._hl_fill = chams_fill
            end
            if object._hl_out ~= chams_outline then
                object.highlight.OutlineTransparency = chams_outline
                object._hl_out = chams_outline
            end
        end

        if not need_2d or root_screen.Z <= 0.1 or root_screen.X < -240 or root_screen.X > viewport.X + 240 then
            if object._cont_vis ~= false then
                object.container.Visible = false
                object._cont_vis = false
            end
            if object._snap_vis ~= false then
                object.snapline.Visible = false
                object._snap_vis = false
            end
            continue
        end

        local top_world = (head and head.Position or (root.Position + ESP_TOP_FALLBACK)) + ESP_TOP_PAD
        local bottom_world = root.Position - ESP_BOT_PAD
        local top_screen, top_on = camera:WorldToViewportPoint(top_world)
        local bot_screen, bot_on = camera:WorldToViewportPoint(bottom_world)

        if not top_on and not bot_on and not root_on then
            if object._cont_vis ~= false then
                object.container.Visible = false
                object._cont_vis = false
            end
            if object._snap_vis ~= false then
                object.snapline.Visible = false
                object._snap_vis = false
            end
            continue
        end

        local box_h = math.clamp(math.abs(bot_screen.Y - top_screen.Y), 14, viewport.Y * 0.9)
        local box_w = math.clamp(box_h * 0.58, 10, viewport.X * 0.7)
        local box_x = math.floor(root_screen.X - box_w * 0.5 + 0.5)
        local box_y = math.floor(top_screen.Y + 0.5)
        box_w = math.floor(box_w + 0.5)
        box_h = math.floor(box_h + 0.5)

        if object._bx ~= box_x or object._by ~= box_y then
            object.container.Position = UDim2.fromOffset(box_x, box_y)
            object._bx = box_x
            object._by = box_y
        end
        local size_dirty = object._bw ~= box_w or object._bh ~= box_h
        if size_dirty then
            object.container.Size = UDim2.fromOffset(box_w, box_h)
            object._bw = box_w
            object._bh = box_h
        end
        if object._cont_vis ~= true then
            object.container.Visible = true
            object._cont_vis = true
        end

        local want_mode = not use_box and 0 or (box_style == "Full" and 1 or 2)
        local mode_dirty = object._box_mode ~= want_mode
        local col_dirty = object._box_col ~= color
        if want_mode == 1 then
            if mode_dirty then
                object.full_outline.Visible = true
                object.full_box.Visible = true
                for idx = 1, 8 do
                    object.corners[idx].Visible = false
                    object.corner_shadows[idx].Visible = false
                end
                object._box_mode = 1
            end
            if col_dirty then
                object.full_box_stroke.Color = color
                object._box_col = color
            end
        elseif want_mode == 2 then
            if mode_dirty then
                object.full_outline.Visible = false
                object.full_box.Visible = false
                object._box_mode = 2
            end
            if size_dirty or col_dirty or mode_dirty then
                local cw = math.max(3, math.floor(box_w * 0.26))
                local ch = math.max(3, math.floor(box_h * 0.22))
                set_corner_rect(object.corners[1], object.corner_shadows[1], 0, 0, cw, 1, color, size_dirty or mode_dirty, col_dirty, mode_dirty)
                set_corner_rect(object.corners[2], object.corner_shadows[2], 0, 0, 1, ch, color, size_dirty or mode_dirty, col_dirty, mode_dirty)
                set_corner_rect(object.corners[3], object.corner_shadows[3], box_w - cw, 0, cw, 1, color, size_dirty or mode_dirty, col_dirty, mode_dirty)
                set_corner_rect(object.corners[4], object.corner_shadows[4], box_w - 1, 0, 1, ch, color, size_dirty or mode_dirty, col_dirty, mode_dirty)
                set_corner_rect(object.corners[5], object.corner_shadows[5], 0, box_h - 1, cw, 1, color, size_dirty or mode_dirty, col_dirty, mode_dirty)
                set_corner_rect(object.corners[6], object.corner_shadows[6], 0, box_h - ch, 1, ch, color, size_dirty or mode_dirty, col_dirty, mode_dirty)
                set_corner_rect(object.corners[7], object.corner_shadows[7], box_w - cw, box_h - 1, cw, 1, color, size_dirty or mode_dirty, col_dirty, mode_dirty)
                set_corner_rect(object.corners[8], object.corner_shadows[8], box_w - 1, box_h - ch, 1, ch, color, size_dirty or mode_dirty, col_dirty, mode_dirty)
                object._box_col = color
            end
        elseif mode_dirty then
            object.full_outline.Visible = false
            object.full_box.Visible = false
            for idx = 1, 8 do
                object.corners[idx].Visible = false
                object.corner_shadows[idx].Visible = false
            end
            object._box_mode = 0
        end

        local show_hp = use_hp and humanoid ~= nil
        if object._hp_vis ~= show_hp then
            object.hp_bg.Visible = show_hp
            object._hp_vis = show_hp
        end
        if show_hp then
            local hp_ratio = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
            local fill_px = math.max(1, math.floor((box_h - 2) * hp_ratio + 0.5))
            local hp_bucket = math.floor(hp_ratio * 20 + 0.5)
            if object._hp_px ~= fill_px then
                object.hp_fill.Size = UDim2.fromOffset(2, fill_px)
                object._hp_px = fill_px
            end
            if object._hp_bucket ~= hp_bucket then
                object.hp_fill.BackgroundColor3 = Color3.fromHSV(hp_ratio * 0.33, 0.85, 0.96)
                object._hp_bucket = hp_bucket
            end
        end

        if object._name_vis ~= use_name then
            object.name_label.Visible = use_name
            object._name_vis = use_name
        end
        if use_name then
            local name_text = info.name
            if use_shield and is_character_shielded(character) then
                name_text = name_text .. "  [shield]"
            end
            if object._name_txt ~= name_text then
                object.name_label.Text = name_text
                object._name_txt = name_text
            end
        end

        if use_dist or use_weapon then
            local w_name = use_weapon and character:GetAttribute("TF_WeaponName") or nil
            local has_w = type(w_name) == "string" and w_name ~= ""
            local dist_m = use_dist and math.floor(distance + 0.5) or -1
            if object._bot_w ~= (has_w and w_name or "") or object._bot_d ~= dist_m then
                object._bot_w = has_w and w_name or ""
                object._bot_d = dist_m
                local bottom_text
                if has_w and use_dist then
                    bottom_text = w_name .. " • " .. tostring(dist_m) .. "m"
                elseif has_w then
                    bottom_text = w_name
                elseif use_dist then
                    bottom_text = tostring(dist_m) .. "m"
                else
                    bottom_text = ""
                end
                if object._bot_txt ~= bottom_text then
                    object.bottom_label.Text = bottom_text
                    object._bot_txt = bottom_text
                end
                local bot_vis = bottom_text ~= ""
                if object._bot_vis ~= bot_vis then
                    object.bottom_label.Visible = bot_vis
                    object._bot_vis = bot_vis
                end
            end
        elseif object._bot_vis ~= false then
            object.bottom_label.Visible = false
            object._bot_vis = false
        end

        if use_snap then
            local tx = box_x + box_w * 0.5
            local ty = box_y + box_h
            local dx = tx - snap_origin_x
            local dy = ty - snap_origin_y
            local length = math.sqrt(dx * dx + dy * dy)
            if length > 2 then
                local mx = math.floor((snap_origin_x + tx) * 0.5 + 0.5)
                local my = math.floor((snap_origin_y + ty) * 0.5 + 0.5)
                local len_i = math.floor(length + 0.5)
                local rot = math.floor(math.deg(math.atan2(dy, dx)) * 4 + 0.5) * 0.25
                if object._snap_mx ~= mx or object._snap_my ~= my then
                    object.snapline.Position = UDim2.fromOffset(mx, my)
                    object._snap_mx = mx
                    object._snap_my = my
                end
                if object._snap_len ~= len_i then
                    object.snapline.Size = UDim2.fromOffset(len_i, 1)
                    object._snap_len = len_i
                end
                if object._snap_rot ~= rot then
                    object.snapline.Rotation = rot
                    object._snap_rot = rot
                end
                if object._snap_col ~= color then
                    object.snapline.BackgroundColor3 = color
                    object._snap_col = color
                end
                if not object._snap_tr then
                    object.snapline.BackgroundTransparency = 0.25
                    object._snap_tr = true
                end
                if object._snap_vis ~= true then
                    object.snapline.Visible = true
                    object._snap_vis = true
                end
            elseif object._snap_vis ~= false then
                object.snapline.Visible = false
                object._snap_vis = false
            end
        elseif object._snap_vis ~= false then
            object.snapline.Visible = false
            object._snap_vis = false
        end
    end

    for character, object in esp_objects do
        if not active_characters[character] then
            destroy_esp(object)
            esp_objects[character] = nil
        end
    end
end

return { update = update_esp }
end)()

pcall(function()
    RunService:UnbindFromRenderStep("NerestCameraPost")
end)

local cam_post_was_tp = false
local cam_post_start_at = os.clock() + 0.15
RunService:BindToRenderStep("NerestCameraPost", Enum.RenderPriority.Camera.Value + 5, function()
    if not Gui.screen_gui.Parent then
        pcall(function()
            RunService:UnbindFromRenderStep("NerestCameraPost")
        end)
        return
    end
    if os.clock() < cam_post_start_at then
        return
    end
    if not (cfg_val.camera_fov_enable or cfg_val.camera_third_person or cfg_val.viewmodel_offset_enable or cfg_val.camera_aspect_enable or cam_post_was_tp) then
        return
    end
    cam_post_was_tp = cfg_val.camera_third_person == true
    pcall(visual_features.update_camera_post)
end)
register_rt_cleanup(function()
    pcall(function()
        RunService:UnbindFromRenderStep("NerestCameraPost")
    end)
end)

local game_perf = (function()
    local state = {
        effects = false,
        lights = false,
        postfx = false,
        water = false,
        shadows = false,
        lowmat = false,
        settings = false,
        textures = false,
        castshadow = false,
        decorations = false,
        super = false
    }
    local backups = {}
    local watcher = nil
    local lighting_watcher = nil
    local signature = nil
    local scan_generation = 0

    local effect_classes = {
        ParticleEmitter = true,
        Trail = true,
        Beam = true,
        Smoke = true,
        Fire = true,
        Sparkles = true,
        Explosion = true
    }
    local postfx_classes = {
        BloomEffect = true,
        BlurEffect = true,
        DepthOfFieldEffect = true,
        SunRaysEffect = true,
        ColorCorrectionEffect = true
    }
    local heavy_materials = {
        [Enum.Material.Neon] = true,
        [Enum.Material.Glass] = true,
        [Enum.Material.ForceField] = true
    }

    local function remember(instance, property, value)
        local row = backups[instance]

        if not row then
            row = {}
            backups[instance] = row
        end
        if row[property] == nil then
            row[property] = value
        end
    end

    local function is_script_owned(instance)
        local name = instance.Name
        if string.sub(name, 1, 7) == "nerest_" then
            return true
        end
        local parent = instance.Parent
        if parent and string.sub(parent.Name, 1, 7) == "nerest_" then
            return true
        end
        return false
    end

    local function is_character_descendant(instance)
        local model = instance:FindFirstAncestorOfClass("Model")
        if not model then
            return false
        end
        if Players:GetPlayerFromCharacter(model) or model:FindFirstChildOfClass("Humanoid") then
            return true
        end
        return false
    end

    local function disable(instance)
        if not instance.Enabled then
            return
        end

        remember(instance, "Enabled", instance.Enabled)
        instance.Enabled = false
    end

    local function handle(instance)
        if is_script_owned(instance) then
            return
        end

        local class = instance.ClassName

        if state.effects and effect_classes[class] then
            if class == "Explosion" then
                remember(instance, "Visible", instance.Visible)
                instance.Visible = false
            else
                disable(instance)
            end
            return
        end
        if state.lights and instance:IsA("Light") then
            disable(instance)
            return
        end
        if state.postfx and postfx_classes[class] then
            disable(instance)
            return
        end
        if state.decorations then
            if class == "Clouds" then
                pcall(disable, instance)
                return
            end
            if class == "Atmosphere" then
                if instance.Density ~= 0 then
                    remember(instance, "Density", instance.Density)
                    instance.Density = 0
                end
                if instance.Haze ~= 0 then
                    remember(instance, "Haze", instance.Haze)
                    instance.Haze = 0
                end
                if instance.Glare ~= 0 then
                    remember(instance, "Glare", instance.Glare)
                    instance.Glare = 0
                end
                return
            end
        end
        if state.textures then
            if class == "Decal" or class == "Texture" then
                if instance.Transparency ~= 1 and not is_character_descendant(instance) then
                    remember(instance, "Transparency", instance.Transparency)
                    instance.Transparency = 1
                end
                return
            end
            if class == "MeshPart" and instance.TextureID ~= "" and not is_character_descendant(instance) then
                local current_tex = instance.TextureID
                pcall(function()
                    instance.TextureID = ""
                    remember(instance, "TextureID", current_tex)
                end)
            end
        end
        if instance:IsA("BasePart") then
            if state.castshadow and instance.CastShadow then
                remember(instance, "CastShadow", instance.CastShadow)
                instance.CastShadow = false
            end
            if state.super then
                if not is_character_descendant(instance) then
                    if instance.Material ~= Enum.Material.SmoothPlastic then
                        remember(instance, "Material", instance.Material)
                        instance.Material = Enum.Material.SmoothPlastic
                    end
                    if instance.Reflectance ~= 0 then
                        remember(instance, "Reflectance", instance.Reflectance)
                        instance.Reflectance = 0
                    end
                end
            elseif state.lowmat and heavy_materials[instance.Material] then
                remember(instance, "Material", instance.Material)
                instance.Material = Enum.Material.SmoothPlastic
            end
        end
    end

    local function apply_terrain()
        local terrain = workspace:FindFirstChildOfClass("Terrain")

        if not terrain then
            return
        end

        if state.water then
            remember(terrain, "WaterWaveSize", terrain.WaterWaveSize)
            remember(terrain, "WaterWaveSpeed", terrain.WaterWaveSpeed)
            remember(terrain, "WaterReflectance", terrain.WaterReflectance)
            remember(terrain, "WaterTransparency", terrain.WaterTransparency)
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 1
        end
        if state.decorations then
            pcall(function()
                remember(terrain, "Decoration", terrain.Decoration)
                terrain.Decoration = false
            end)
        end
    end

    local function apply_lighting()
        if state.shadows then
            remember(Lighting, "GlobalShadows", Lighting.GlobalShadows)
            Lighting.GlobalShadows = false
        end
        if state.super or state.lights then
            pcall(function()
                remember(Lighting, "EnvironmentDiffuseScale", Lighting.EnvironmentDiffuseScale)
                remember(Lighting, "EnvironmentSpecularScale", Lighting.EnvironmentSpecularScale)
                Lighting.EnvironmentDiffuseScale = 0
                Lighting.EnvironmentSpecularScale = 0
            end)
        end
        if state.postfx or state.decorations then
            local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")

            if atmosphere then
                remember(atmosphere, "Density", atmosphere.Density)
                atmosphere.Density = 0
                if state.decorations then
                    remember(atmosphere, "Haze", atmosphere.Haze)
                    remember(atmosphere, "Glare", atmosphere.Glare)
                    atmosphere.Haze = 0
                    atmosphere.Glare = 0
                end
            end
        end
        if state.decorations then
            local clouds = Lighting:FindFirstChildOfClass("Clouds")

            if clouds then
                pcall(disable, clouds)
            end
        end
        if state.postfx or state.decorations or state.lights then
            for _, child in Lighting:GetChildren() do
                handle(child)
            end
        end
    end

    local function apply_settings()
        pcall(function()
            local rendering = settings().Rendering

            if rendering.QualityLevel ~= Enum.QualityLevel.Level01 then
                rendering.QualityLevel = Enum.QualityLevel.Level01
            end
            if rendering.MeshPartDetailLevel ~= Enum.MeshPartDetailLevel.Level01 then
                rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
            end
            rendering.EagerBulkExecution = true
        end)
        pcall(function()
            local user_settings = UserSettings():GetService("UserGameSettings")
            user_settings.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
        end)
        if state.super then
            pcall(function()
                remember(SoundService, "AmbientReverb", SoundService.AmbientReverb)
                SoundService.AmbientReverb = Enum.ReverbType.NoReverb
            end)
            pcall(function()
                remember(Lighting, "Technology", Lighting.Technology)
                Lighting.Technology = Enum.Technology.Compatibility
            end)
        end
    end

    local function restore_all()
        for instance, row in pairs(backups) do
            if instance and instance.Parent then
                for property, value in pairs(row) do
                    pcall(function()
                        instance[property] = value
                    end)
                end
            end
        end

        table.clear(backups)
    end

    local function on_descendant(instance)
        if state.effects or state.lights or state.postfx or state.lowmat
            or state.textures or state.castshadow or state.decorations or state.super then
            handle(instance)
        end
    end

    local function update()
        local boost = get_checkbox("gameperf_boost")
        local super = boost or get_checkbox("gameperf_super")
        local want = {
            effects = boost or super or get_checkbox("gameperf_effects"),
            lights = boost or super or get_checkbox("gameperf_lights"),
            postfx = boost or super or get_checkbox("gameperf_postfx"),
            water = boost or super or get_checkbox("gameperf_water"),
            shadows = boost or super or get_checkbox("gameperf_shadows"),
            lowmat = boost or super or get_checkbox("gameperf_lowmat"),
            settings = boost or super or get_checkbox("gameperf_settings"),
            textures = boost or super or get_checkbox("gameperf_textures"),
            castshadow = boost or super or get_checkbox("gameperf_castshadow"),
            decorations = boost or super or get_checkbox("gameperf_decorations"),
            super = super
        }
        local sig = ""

        for _, key in ipairs({ "effects", "lights", "postfx", "water", "shadows", "lowmat", "settings", "textures", "castshadow", "decorations", "super" }) do
            sig = sig .. (want[key] and "1" or "0")
        end
        if sig == signature then
            return
        end
        signature = sig
        scan_generation += 1
        local current_generation = scan_generation

        restore_all()

        state.effects = want.effects
        state.lights = want.lights
        state.postfx = want.postfx
        state.water = want.water
        state.shadows = want.shadows
        state.lowmat = want.lowmat
        state.settings = want.settings
        state.textures = want.textures
        state.castshadow = want.castshadow
        state.decorations = want.decorations
        state.super = want.super

        if not (state.effects or state.lights or state.postfx or state.water
                or state.shadows or state.lowmat or state.settings
                or state.textures or state.castshadow or state.decorations or state.super) then
            if watcher then
                watcher:Disconnect()
                watcher = nil
            end
            if lighting_watcher then
                lighting_watcher:Disconnect()
                lighting_watcher = nil
            end
            return
        end

        if not watcher then
            watcher = workspace.DescendantAdded:Connect(on_descendant)
        end
        if not lighting_watcher then
            lighting_watcher = Lighting.DescendantAdded:Connect(on_descendant)
        end

        apply_lighting()
        if state.water or state.decorations then
            apply_terrain()
        end
        if state.settings or state.super then
            apply_settings()
        end

        if state.effects or state.lights or state.postfx or state.lowmat
            or state.textures or state.castshadow or state.decorations or state.super then
            task.spawn(function()
                local descendants = workspace:GetDescendants()
                for index = 1, #descendants do
                    if scan_generation ~= current_generation then
                        return
                    end
                    handle(descendants[index])
                    if index % 500 == 0 then
                        task.wait()
                    end
                end
            end)
        end
    end

    register_rt_cleanup(function()
        scan_generation += 1
        if watcher then watcher:Disconnect(); watcher = nil end
        if lighting_watcher then lighting_watcher:Disconnect(); lighting_watcher = nil end
        restore_all()
    end)

    return { update = update }
end)()

local step_error_last = {}
local function safe_step(name, fn, a)
    local ok, err = pcall(fn, a)
    if not ok then
        local now = os.clock()
        if now - (step_error_last[name] or 0) >= 5 then
            step_error_last[name] = now
            warn("[nerest] " .. name .. ": " .. tostring(err))
        end
    end
end

local last_spec_sig = nil
local function update_spectators_hud()
    local hud = Gui and Gui.spectators_hud
    if not hud then
        return
    end
    local enabled = cfg_val.spectator_list_enable == true
    if not enabled then
        if hud.frame.Visible then
            hud.frame.Visible = false
        end
        return
    end

    local auto_hide = cfg_val.spectator_list_auto_hide == true
    local spec_upload = (local_player:GetAttribute("TF_SpecUpload") == true)
    local local_state = local_player:GetAttribute("TF_State")
    local in_match = (local_player:GetAttribute("TF_InMatch") == true)
    local local_team = local_player:GetAttribute("TF_Team")
    local is_ffa = (ReplicatedStorage:GetAttribute("TF_MatchFfa") == true)
    local has_team = in_match and not is_ffa and type(local_team) == "string" and local_team ~= ""

    local other_alive_same = 0
    local candidates = {}

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= local_player then
            local p_state = plr:GetAttribute("TF_State")
            local p_team = plr:GetAttribute("TF_Team")
            local p_in_match = (plr:GetAttribute("TF_InMatch") == true)

            if p_state == "Alive" then
                if not has_team or p_team == local_team then
                    other_alive_same += 1
                end
            end

            local p_target = plr:GetAttribute("TF_SpectateTarget") or plr:GetAttribute("SpectateTarget") or plr:GetAttribute("TF_WatchTarget")
            local direct = (p_target == local_player.UserId or p_target == local_player.Name)
            local is_spec = (p_state == "Spectating") or (plr:GetAttribute("TF_Spectating") == true) or direct
            if is_spec then
                local allowed = true
                if not direct and has_team and p_in_match and type(p_team) == "string" and p_team ~= "" and p_team ~= local_team then
                    allowed = false
                end
                if allowed then
                    table.insert(candidates, {
                        plr = plr,
                        direct = direct,
                        in_match = p_in_match,
                    })
                end
            end
        end
    end

    local solo_alive = (local_state == "Alive") and (other_alive_same == 0)
    local items = {}
    local sig_parts = { spec_upload and "L" or "N", auto_hide and "H" or "S", solo_alive and "1" or "0" }
    local cand_count = #candidates

    for _, c in ipairs(candidates) do
        local plr = c.plr
        local confirmed = c.direct or (spec_upload and cand_count == 1) or (solo_alive and (not c.in_match or has_team or is_ffa))
        local active = confirmed or spec_upload
        local tag = confirmed and "WATCHING" or (spec_upload and "MAYBE" or (c.in_match and "SPEC" or "LOBBY"))
        local dname = plr.DisplayName
        if type(dname) ~= "string" or dname == "" then
            dname = plr.Name
        end
        local key = tostring(plr.UserId)
        table.insert(items, {
            key = key,
            name = dname,
            tag = tag,
            active = active,
        })
        table.insert(sig_parts, key .. ":" .. dname .. ":" .. tag)
    end

    if spec_upload and #items == 0 then
        table.insert(items, {
            key = "__live_unknown",
            name = "Someone watching",
            tag = "LIVE",
            active = true,
        })
        table.insert(sig_parts, "__live_unknown")
    end

    local want_vis = (not auto_hide) or (#items > 0)
    if hud.frame.Visible ~= want_vis then
        hud.frame.Visible = want_vis
    end

    local sig = table.concat(sig_parts, "|")
    if sig ~= last_spec_sig then
        last_spec_sig = sig
        hud.refresh(items, spec_upload or (solo_alive and #items > 0))
    end
end

do
local slow_tick_next = 0
local slow_cfg_gen = -1
local fast_cfg_gen = -1
local mod_active = {
    speed = false,
    noclip = false,
    flight = false,
    jump = false,
    extra = false,
    spawn_guard = false,
    exploits = false,
    esp = false,
    gun_chams = false,
    crosshair = false,
    skin = false
}

local safe_until = 0
local step_fail_warn_at = 0

local function call_step(use_safe, name, fn, a)
    if use_safe then
        safe_step(name, fn, a)
    else
        fn(a)
    end
end

local function run_active_steps(delta_time, now, cfg_changed, use_safe)
    if cfg_val.movement_speed_hack or mod_active.speed then
        mod_active.speed = cfg_val.movement_speed_hack == true
        call_step(use_safe, "speed", movement_features.update_speed)
    end
    if cfg_val.movement_noclip or mod_active.noclip then
        mod_active.noclip = cfg_val.movement_noclip == true
        call_step(use_safe, "noclip", movement_features.update_noclip)
    end
    if cfg_val.movement_phone_fly or mod_active.flight then
        mod_active.flight = cfg_val.movement_phone_fly == true
        call_step(use_safe, "flight", movement_features.update_flight)
    end
    local want_jump = cfg_val.movement_jump_power == true or cfg_val.movement_high_jump == true
    if want_jump or mod_active.jump then
        mod_active.jump = want_jump
        call_step(use_safe, "jump", movement_features.update_jump)
    end
    local want_extra = cfg_val.movement_long_jump == true
        or cfg_val.movement_spider == true
        or cfg_val.movement_anti_ragdoll == true
        or cfg_val.movement_anti_stun == true
        or cfg_val.movement_no_fall_damage == true
    if want_extra or mod_active.extra then
        mod_active.extra = want_extra
        call_step(use_safe, "extra_move", movement_features.update_extra, delta_time)
    end
    if cfg_val.spawn_guard_enable or mod_active.spawn_guard then
        mod_active.spawn_guard = cfg_val.spawn_guard_enable == true
        call_step(use_safe, "spawn_guard", update_spawn_guard, now)
    end

    local want_exploits = cfg_val.gun_no_reload == true
        or cfg_val.gun_no_spread == true
        or cfg_val.gun_fast_equip == true
        or cfg_val.gun_full_auto == true
        or cfg_val.gun_no_recoil == true
        or cfg_val.gun_no_camera_shake == true
        or cfg_val.gun_weapon_debug == true
    if cfg_changed or want_exploits or mod_active.exploits then
        mod_active.exploits = want_exploits
        call_step(use_safe, "exploits", weapon_features.update_exploits, delta_time)
    end

    call_step(use_safe, "aim", aim_features.update, delta_time)
    call_step(use_safe, "tracers", weapon_features.update_tracers)

    if cfg_val.esp_enable or mod_active.esp then
        mod_active.esp = cfg_val.esp_enable == true
        call_step(use_safe, "esp", esp_features.update)
    end
    if cfg_val.gun_chams_enable or mod_active.gun_chams then
        mod_active.gun_chams = cfg_val.gun_chams_enable == true
        call_step(use_safe, "gun_chams", visual_features.update_gun_chams)
    end
    if cfg_val.crosshair_enabled or mod_active.crosshair then
        mod_active.crosshair = cfg_val.crosshair_enabled == true
        call_step(use_safe, "crosshair", crosshair_features.update)
    end

    local skin_shared_ref = _G.__nerest_skin_shared
    local want_skin = cfg_val.skin_changer_enable == true
        or cfg_val.skin_custom_enable == true
        or cfg_val.skin_arms_enable == true
        or cfg_val.skin_char_enable == true
    if want_skin or mod_active.skin or (skin_shared_ref and skin_shared_ref.dirty) then
        mod_active.skin = want_skin
        call_step(use_safe, "skin", visual_features.update_skin)
    end

    if cfg_gen.n ~= slow_cfg_gen then
        slow_cfg_gen = cfg_gen.n
        slow_tick_next = now + 0.15
        call_step(use_safe, "rendering", rendering_features.update)
        call_step(use_safe, "world", visual_features.update_world)
        call_step(use_safe, "game_perf", game_perf.update)
        call_step(use_safe, "spectators", update_spectators_hud)
    elseif now >= slow_tick_next then
        slow_tick_next = now + 0.15
        local rr = ((mod_active._slow_rr or 0) % 4) + 1
        mod_active._slow_rr = rr
        if rr == 1 then
            call_step(use_safe, "rendering", rendering_features.update)
        elseif rr == 2 then
            call_step(use_safe, "world", visual_features.update_world)
        elseif rr == 3 then
            call_step(use_safe, "game_perf", game_perf.update)
        else
            call_step(use_safe, "spectators", update_spectators_hud)
        end
    elseif cfg_val.world_weather and cfg_val.world_weather ~= "None" then
        call_step(use_safe, "world", visual_features.update_world)
    end
end

local render_connection
local render_start_at = os.clock() + 0.15
local perf_next_at = 0
local perf_frames = 0
local perf_dt_sum = 0
local perf_cpu_sum = 0
render_connection = RunService.RenderStepped:Connect(function(delta_time)
    if not Gui.screen_gui.Parent then
        render_connection:Disconnect()
        return
    end

    local now = os.clock()
    if now < render_start_at then
        return
    end
    table.clear(shield_cache)
    table.clear(frame_vis_cache)

    local cfg_changed = cfg_gen.n ~= fast_cfg_gen
    if cfg_changed then
        fast_cfg_gen = cfg_gen.n
        weapon_features.update_aim_hook()
    end

    if now < safe_until then
        run_active_steps(delta_time, now, cfg_changed, true)
    else
        local ok, err = pcall(run_active_steps, delta_time, now, cfg_changed, false)
        if not ok then
            safe_until = now + 2.0
            if now - step_fail_warn_at >= 5 then
                step_fail_warn_at = now
                warn("[nerest] " .. tostring(err))
            end
        end
    end

    local cpu_dt = os.clock() - now
    perf_frames += 1
    perf_dt_sum += delta_time
    perf_cpu_sum += cpu_dt
    if now >= perf_next_at then
        perf_next_at = now + 0.5
        if Gui.perf_label and Gui.window and Gui.window.Visible and Gui.info_page and Gui.info_page.Visible then
            local fps_val = (perf_dt_sum > 0) and math.floor(perf_frames / perf_dt_sum + 0.5) or 0
            local avg_ms = (perf_frames > 0) and (perf_cpu_sum / perf_frames * 1000) or 0
            Gui.perf_label.Text = string.format("Script CPU: %.2f ms  |  FPS: %d", avg_ms, fps_val)
        end
        perf_frames = 0
        perf_dt_sum = 0
        perf_cpu_sum = 0
    end
end)
register_rt_cleanup(function()
    if render_connection then render_connection:Disconnect() end
end)
end
