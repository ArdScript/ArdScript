--[[
    KatalogCore.lua  -  LIBRARY Katalog (diunggah ke GitHub).
    Mengembalikan tabel INORHub dengan Start() dan Stop().
    Pengaturan bisa ditimpa lewat getgenv().INORHUB_CONFIG (lihat Katalog.lua).
    Set getgenv().INORHUB_NO_AUTOSTART = true agar tidak langsung jalan.
]]
do
    pcall(function()
        if not (makefolder and writefile and readfile and isfile) then return end
        if isfolder and not isfolder("INORHub") then makefolder("INORHub") end
        for _, nm in ipairs({ "JumpButton", "TitleConfig", "Avatars", "clothes_state", "favorites",
            "clothes_presets", "settings", "Emote", "EmoteList", "AnimList", "AnimMap" }) do
            local oldF, newF = "INORHub_" .. nm .. ".json", "INORHub/INORHub_" .. nm .. ".json"
            if isfile(oldF) and not isfile(newF) then
                local okC = pcall(function() writefile(newF, readfile(oldF)) end)
                if okC and isfile(newF) and delfile then pcall(delfile, oldF) end
            end
        end
    end)
end

--  KONFIGURASI SPLASH (animasi loading saat pertama dijalankan)
--  Ubah nilai di bawah ini sesuka hati.
local SPLASH_CONFIG = {
    Enabled        = true, -- false = tanpa splash

    -- teks
    Title          = "KATALOG V5.0",
    Subtitle       = "By ArdLua",

    -- font (nama Enum.Font): Michroma, LuckiestGuy, FredokaOne, Bangers, Arcade, SciFi,
    --   Oswald, PermanentMarker, Fondamento, Jura, Sarpanch, GothamBlack, GothamBold, dll
    TitleFont      = "Michroma",
    SubtitleFont   = "GothamBold",

    -- ukuran
    TitleSize      = 30,                         -- besar tulisan judul
    SubtitleSize   = 14,                         -- besar tulisan By INOREXe
    LetterSpacing  = 3,                          -- jarak antar huruf judul (piksel)
    BarWidth       = 180,                        -- lebar bar loading
    BarHeight      = 4,                          -- tinggi bar loading
    ShowBar        = true,                       -- tampilkan bar loading

    -- warna (judul berupa gradasi dari Color1 ke Color2 per huruf)
    TitleColor1    = Color3.fromRGB(255, 226, 120),   -- emas terang
    TitleColor2    = Color3.fromRGB(255, 140, 40),    -- oranye emas
    SubtitleColor  = Color3.fromRGB(235, 235, 245),
    GlowTransparency = 0.55,                     -- 0 = glow tebal, 1 = tanpa glow
    ShimmerColor   = Color3.fromRGB(255, 255, 255),   -- warna kilau yang menyapu huruf
    BarColor1      = Color3.fromRGB(255, 200, 70),
    BarColor2      = Color3.fromRGB(255, 120, 40),

    -- durasi (detik)
    FadeIn         = 0.6,                        -- lama muncul
    Duration       = 1,                        -- lama loading (bar penuh)
    FadeOut        = 0.6,                        -- lama menghilang
    LetterDelay    = 0.05,                       -- jeda muncul antar huruf
}

-- TAB: urutan & nama tab. Kunci tab atas jangan diganti: AVATAR, CLOTHES, EMOTE, MISC
local TAB_CONFIG = {
    -- Tab atas

    -- Urutan tab (yang tidak ditulis = disembunyikan)
    Order = { "CLOTHES", "EMOTE", "AVATAR", "MISC" },

    -- Ganti nama tab: ubah teks di sebelah kanan tanda "=" (kunci di kiri jangan diganti), contoh: AVATAR = "AVA"
    Names = {
        AVATAR  = "AVATAR",
        CLOTHES = "CLOTHES",
        EMOTE   = "EMOTE",
        MISC    = "MISC",
    },

    -- Tab awal (kunci asli)
    Default = "CLOTHES",

    -- Sub-tab per tab atas

    -- Urutan sub-tab (yang tidak ditulis ditaruh di belakang)
    SubTabs = {
        AVATAR = { "AVATAR", "PLAYER", "JUMP", "TITLE" },        -- bawah tab atas AVATAR
        EMOTE  = { "EMOTE", "ANIMASI", "KONTROL", "CUSTOM" },    -- bawah tab atas EMOTE
        MISC   = { "KAMERA", "SERVER", "TAMPILAN", "TOMBOL" },  -- bawah tab atas MISC
    },

    -- Ganti nama sub-tab: ubah teks di sebelah kanan tanda "=" (kunci di sebelah kiri jangan diganti)
    -- contoh: SERVER = "HOP" -> sub-tab SERVER tampil sebagai HOP
    SubNames = {
        AVATAR = { AVATAR = "COPY", PLAYER = "SPECTATE", JUMP = "JUMP", TITLE = "TITLE" },
        EMOTE  = { EMOTE = "EMOTE", KONTROL = "KONTROL", ANIMASI = "ANIMASI", CUSTOM = "CUSTOM" },
        MISC   = { KAMERA = "KAMERA", SERVER = "SERVER", TAMPILAN = "TAMPILAN", TOMBOL = "TOMBOL" },
    },
}

-- KONFIGURASI PERFORMA (kalau masih terasa lag, turunkan angkanya)
local PERF_CONFIG = {
    CardChunk      = 2,
    HideInterval   = 1.5,
    GuardInterval  = 2.5,
    OnChangedDebounce = 0.08,
    PreviewDelay   = 0.12, -- jeda sebelum preview dibangun ulang (kecil = lebih real-time)
    PreviewHz      = 20,   -- seberapa sering pose preview disalin dari karaktermu (per detik)
    LiveWatch      = 0.25, -- jeda deteksi perubahan baju / aksesori sebelum preview diperbarui
    TitleHz        = 4,
    LayeredHz      = 1,
}

-- KONFIGURASI POSISI TOMBOL TOPBAR (kalau masih kurang pas, geser di sini)
local TOPBAR_CONFIG = {
    YOffset = 0, -- + = turun, - = naik (piksel)
    XOffset = 0, -- + = geser kanan, - = geser kiri (piksel)

    ButtonTransparency = 0.05,   -- transparansi tombol: 0 = solid, 0.5 = setengah, 1 = tembus pandang
    ButtonColor = Color3.fromRGB(18, 21, 30), -- warna latar tombol
    IconId = "6031265976",   -- ID gambar ikon (angka saja, atau "rbxassetid://..." juga boleh)
    IconSize = 0.4,           -- ukuran ikon (0.2 kecil ... 0.8 besar)
    IconColor = Color3.new(1, 1, 1), -- warna ikon (putih = warna asli gambar)
    IconTransparency = 0,     -- transparansi ikon: 0 = solid

    IgnoreGameUI = false,     -- true = semua UI game (PlayerGui) diabaikan (tidak disarankan: ikon tas/gear milik game jadi tertimpa)
    ScanInterval = 0.7,       -- detik antar pemindaian (kecil = respon pindah lebih cepat, tapi lebih berat; isi 0.5 - 1.5)
    StableScans = 2,          -- penghalang harus terlihat berapa kali pemindaian berturut-turut sebelum tombol pindah (kecil = lebih cepat)
    FreezeOnPopup = true,     -- true = saat ada jendela besar game terbuka (Rebirth, Shop, dll) posisi tombol DITAHAN, tidak bergeser
    PopupMinW = 0.25,         -- jendela dianggap besar kalau lebarnya >= segini dari lebar layar
    PopupMinH = 0.40,         -- ...dan tingginya >= segini dari tinggi layar
    LockPosition = false,     -- true = kunci posisi setelah SettleTime detik (tidak disarankan: tombol yang muncul telat jadi tertimpa)
    SettleTime = 2,           -- detik mencari tempat pas sebelum posisi dikunci (lebih kecil = lebih cepat terkunci)
    AutoAvoid = true,         -- true = tombol otomatis geser kalau menimpa tombol lain (script lain / map / Roblox)
    Debug = false,            -- true = tampilkan kotak diagnosa kecil di layar (nama tombol yang dianggap penghalang) + cetak ke console
}

function TOPBAR_CONFIG.toAssetUrl(id)
    id = tostring(id or "")
    if id:find("rbxassetid://", 1, true) or id:find("http", 1, true) then return id end
    return "rbxassetid://" .. (id:match("%d+") or "")
end

-- KONFIGURASI BAGIKAN KATALOG (tidak ada tombol di UI; atur di sini)
local SHARE_CONFIG = {
    Share = true, -- true = kirim outfit ke pengguna script lain di server
    View  = true, -- true = lihat outfit pengguna script lain
}

-- KONFIGURASI TUTORIAL (muncul otomatis HANYA saat pertama kali memakai script)
local TUTORIAL_CONFIG = {
    Enabled = true,  -- false = tutorial dimatikan
    Force   = false, -- true = tampilkan setiap kali script dijalankan (untuk mengetes)
}

-- KONFIGURASI DARI FILE PEMUAT (loader) -------------------------------------------------
-- File yang dibagikan (Katalog.lua) mengisi getgenv().INORHUB_CONFIG = { Splash = {...}, Tab = {...}, Perf = {...},
-- Topbar = {...}, Share = {...}, Tutorial = {...} }. Hanya kunci yang ditulis yang menimpa nilai bawaan di atas;
-- tabel bersarang digabung, daftar (mis. Order / SubTabs) diganti seluruhnya.
do
    local function merge(dst, src)
        for k, v in pairs(src) do
            if type(v) == "table" and getmetatable(v) == nil and #v == 0 and type(dst[k]) == "table" then
                merge(dst[k], v)
            else
                dst[k] = v
            end
        end
    end
    local okC, cfg = pcall(function() return getgenv and getgenv().INORHUB_CONFIG end)
    if okC and type(cfg) == "table" then
        for name, target in pairs({ Splash = SPLASH_CONFIG, Tab = TAB_CONFIG, Perf = PERF_CONFIG,
            Topbar = TOPBAR_CONFIG, Share = SHARE_CONFIG, Tutorial = TUTORIAL_CONFIG }) do
            if type(cfg[name]) == "table" then merge(target, cfg[name]) end
        end
    end
end

local INORHub = { Version = "2.1-lite" }

function INORHub.Start()
local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace    = game:GetService("Workspace")
local CoreGui      = game:GetService("CoreGui")
local HttpService  = game:GetService("HttpService")

local Player = Players.LocalPlayer
if getgenv then getgenv().__INORHUB_RUNNING = true end -- tandai sedini mungkin (cegah dobel eksekusi saat loading)

-- PENGATURAN AWAL
local CAM = { dist = 75, mode = "Zoom" } -- mode: "Zoom" atau "Invisicam"
function CAM.apply()
    pcall(function()
        Player.CameraMaxZoomDistance = CAM.dist
        Player.DevCameraOcclusionMode = (CAM.mode == "Invisicam")
            and Enum.DevCameraOcclusionMode.Invisicam
            or Enum.DevCameraOcclusionMode.Zoom
    end)
end
task.spawn(function()
    CAM.apply()
    Player.CharacterAdded:Connect(function()
        task.wait(1)
        CAM.apply()
    end)
end)

-- HELPER UI
local function getGuiParent()
    local ok, ui = pcall(function() return gethui and gethui() end)
    if ok and ui then return ui end
    local ok2 = pcall(function() return CoreGui.Name end)
    if ok2 then return CoreGui end
    return Player:WaitForChild("PlayerGui")
end

local GuiParent = getGuiParent()
for _, name in ipairs({ "DeltaTP_MinimalistUI", "INORHub_UI", "INORHub_Topbar" }) do
    local old = GuiParent:FindFirstChild(name)
    if old then old:Destroy() end
end
-- bersihkan sisa tombol topbar dari eksekusi sebelumnya (supaya tidak ada tombol ganda yang saling menumpuk)
pcall(function()
    for _, root in ipairs({ CoreGui, Player:FindFirstChild("PlayerGui") }) do
        if root then
            local oldTop = (root ~= GuiParent) and root:FindFirstChild("INORHub_Topbar")
            if oldTop then oldTop:Destroy() end
            local ts = root:FindFirstChild("TopbarStandard")
            local hold = ts and ts:FindFirstChild("Holders")
            local lf = hold and hold:FindFirstChild("Left")
            local ow = lf and lf:FindFirstChild("INORHubWidget")
            if ow then ow:Destroy() end
        end
    end
end)

-- TEMA v4.2: slate gelap kebiruan + aksen indigo -> violet (hijau mint = aktif, amber = peringatan)
local C = {
    bg     = Color3.fromRGB(23, 19, 43),
    panel  = Color3.fromRGB(42, 36, 72),
    panel2 = Color3.fromRGB(58, 50, 98),
    accent = Color3.fromRGB(167, 139, 250),
    accent2= Color3.fromRGB(244, 114, 182),
    accent3= Color3.fromRGB(214, 204, 255),
    on     = Color3.fromRGB(52, 211, 153),
    off    = Color3.fromRGB(82, 74, 124),
    blue   = Color3.fromRGB(56, 189, 248),
    orange = Color3.fromRGB(250, 204, 21),
    text   = Color3.fromRGB(245, 243, 255),
    sub    = Color3.fromRGB(178, 170, 214),
}

-- helper kontras: teks selalu terbaca di atas warna apa pun (tema terang -> teks gelap)
local UTIL = { hooks = {} }
-- ===== TARGET KARAKTER KHUSUS MAP 9872472334 =====
-- Di map ini badan avatar yang diubah ada di workspace.PlayerCache.INOREXe:
--   LocalPlayer.RigType = R15 -> .Player   |   R6 -> .R6
-- Hasil (bundle, aksesoris, dll) otomatis ditiru ke workspace.Rigs.INOREXe (lihat bagian RIG TIRUAN di bawah).
-- Di map lain tetap Player.Character seperti biasa.
UTIL.SPECIAL_PLACE = 9872472334
UTIL.SPECIAL_NAME = "INOREXe"

-- cari objek anak bernama INOREXe (prioritas), lalu username / display name pemain
function UTIL.specialChild(parent)
    if not parent then return nil end
    return parent:FindFirstChild(UTIL.SPECIAL_NAME) or parent:FindFirstChild(Player.Name) or parent:FindFirstChild(Player.DisplayName)
end

-- rig dari bentuk model: ada Torso (Part) tanpa UpperTorso = R6
function UTIL.rigOfModel(m)
    if not m then return nil end
    if m:FindFirstChild("UpperTorso") then return "R15" end
    if m:FindFirstChild("Torso") then return "R6" end
    return nil
end

-- baca RigType LocalPlayer (properti / atribut / value anak) -> "R6" | "R15" | nil.  Sumber dicatat di UTIL._rigSrc
function UTIL.rigOfPlayer()
    local function norm(v)
        local tv = typeof(v)
        if tv == "EnumItem" then
            if v.Name:find("R15") then return "R15" end
            if v.Name:find("R6") then return "R6" end
        elseif tv == "number" then
            return v == 0 and "R6" or "R15"
        elseif tv == "string" then
            local u = v:upper()
            if u:find("R15") or u == "1" then return "R15" end
            if u:find("R6") or u == "0" then return "R6" end
        end
        return nil
    end
    local r
    pcall(function() r = norm(Player.RigType) end)
    if r then UTIL._rigSrc = "Player.RigType" return r end
    pcall(function() r = norm(Player:GetAttribute("RigType")) end)
    if r then UTIL._rigSrc = "atribut RigType" return r end
    pcall(function()
        local c = Player:FindFirstChild("RigType")
        if c and c:IsA("ValueBase") then r = norm(c.Value) end
    end)
    if r then UTIL._rigSrc = "value RigType" return r end
    pcall(function() r = UTIL.rigOfModel(UTIL.specialChild(game:GetService("Workspace"):FindFirstChild("Rigs"))) end)
    if r then UTIL._rigSrc = "bentuk Rigs." .. UTIL.SPECIAL_NAME return r end
    pcall(function()
        local h = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
        if h then r = norm(h.RigType) end
    end)
    if r then UTIL._rigSrc = "Humanoid karakter" return r end
    UTIL._rigSrc = "tidak terbaca"
    return nil
end

function UTIL.char()
    if game.PlaceId == UTIL.SPECIAL_PLACE then
        -- target UTAMA = workspace.Rigs.INOREXe (yang terlihat di layar): semua perubahan dikerjakan LANGSUNG di sini.
        -- Perubahan yang sama lalu disalin ke PlayerCache.INOREXe.Player dan .R6 (bagian RIG TIRUAN di bawah).
        local rsModel = UTIL.specialChild(game:GetService("Workspace"):FindFirstChild("Rigs"))
        if rsModel and rsModel:IsA("Model") then
            if UTIL._ccLog ~= rsModel then
                UTIL._ccLog = rsModel
                warn("[INORHub] target langsung -> " .. rsModel:GetFullName() .. " (" .. tostring(UTIL.rigOfModel(rsModel)) .. ")")
            end
            return rsModel
        end
        local rig = UTIL.rigOfPlayer()
        local rigKey = rig or "?"
        local now = os.clock()
        if UTIL._cc and UTIL._cc.Parent and UTIL._ccRig == rigKey and UTIL._cct and now - UTIL._cct < 0.25 then
            return UTIL._cc
        end
        local holder = UTIL.specialChild(game:GetService("Workspace"):FindFirstChild("PlayerCache"))
        if holder then
            local m
            if rig == "R6" then
                m = holder:FindFirstChild("R6")
            elseif rig == "R15" then
                m = holder:FindFirstChild("Player")
            else -- RigType tidak terbaca: pakai model yang ada
                m = holder:FindFirstChild("Player") or holder:FindFirstChild("R6")
            end
            if m and m:IsA("Model") then
                if UTIL._ccLog ~= m then -- catat di console tiap model badan berganti (untuk cek R6 / R15)
                    UTIL._ccLog = m
                    warn("[INORHub] RigType=" .. rigKey .. " (" .. tostring(UTIL._rigSrc) .. ") -> memakai " .. m:GetFullName())
                end
                UTIL._cc, UTIL._cct, UTIL._ccRig = m, now, rigKey
                return m
            end
        end
        if not UTIL._warnedCache then
            UTIL._warnedCache = true
            warn("[INORHub] workspace.PlayerCache." .. UTIL.SPECIAL_NAME .. "." .. (rig == "R6" and "R6" or "Player")
                .. " belum ditemukan (RigType=" .. rigKey .. ") - sementara pakai Player.Character")
        end
    end
    return Player.Character
end
-- ===== LIBRARY LOADER =====
-- Fitur berat dipisah jadi library (lib/*.lua) dan dimuat MALAS: baru dibaca saat fitur pertama kali dipakai.
--   Http          : jaringan (cache + retry)           CatalogAPI : pencarian & detail katalog
--   Rig           : bantu R6 / R15                     Preview    : model 3D real-time (AUTO / R6 / R15)
--   BundleKit     : isi bundle + penyesuaian rig       InspectSync: sinkron item & model ke menu Roblox
-- Urutan pencarian lib:  tertanam di file ini  ->  INORHub/lib/<nama>.lua  ->  unduh dari LIB.cfg.Base
do
    local LIB = { defs = {}, cache = {}, busy = {}, cfg = { Folder = "INORHub/lib", Base = "https://raw.githubusercontent.com/ArdScript/ArdScript/refs/heads/main", Version = "4.0" } }
    function LIB.define(name, fn) LIB.defs[name] = fn end
    function LIB.require(name)
        local c = LIB.cache[name]
        if c ~= nil then return c end
        if LIB.busy[name] then error("lib saling memanggil: " .. name, 0) end
        local fn = LIB.defs[name]
        if not fn then
            local src
            local path = LIB.cfg.Folder .. "/" .. name .. ".lua"
            if readfile and isfile then
                local okF, has = pcall(isfile, path)
                if okF and has then
                    local okR, s = pcall(readfile, path)
                    if okR and type(s) == "string" and #s > 0 then src = s end
                end
            end
            if not src and LIB.cfg.Base then
                local okH, s = pcall(function() return game:HttpGet(LIB.cfg.Base .. "/" .. name .. ".lua") end)
                if okH and type(s) == "string" and #s > 0 then
                    src = s
                    pcall(function()
                        if writefile and makefolder then
                            if isfolder and not isfolder("INORHub") then makefolder("INORHub") end
                            if isfolder and not isfolder(LIB.cfg.Folder) then makefolder(LIB.cfg.Folder) end
                            writefile(path, s)
                        end
                    end)
                end
            end
            if not src then error("lib tidak ditemukan: " .. name, 0) end
            local f, err = loadstring(src, "=" .. name)
            if not f then error("lib error (" .. name .. "): " .. tostring(err), 0) end
            fn = f
        end
        LIB.busy[name] = true
        local ok, mod = pcall(fn, LIB)
        LIB.busy[name] = nil
        if not ok then error(tostring(mod), 0) end
        LIB.cache[name] = mod
        return mod
    end
    function LIB.try(name) -- versi aman: nil kalau gagal
        local ok, m = pcall(LIB.require, name)
        if ok then return m end
        warn("[KATALOG] lib gagal dimuat: " .. name .. " -> " .. tostring(m))
    end
    LIB.UTIL = UTIL -- supaya ArdLuaLib.lua bisa memanggil UTIL.char() lewat Lib.UTIL.char()
    -- ArdLuaLib.lua mengisi LIB.defs (Http, CatalogAPI, Rig, Preview, BundleKit, InspectSync) lewat LIB.define
    local okLib, errLib = pcall(function()
        local f = loadstring(game:HttpGet(LIB.cfg.Base .. "/ArdLuaLib.lua"), "=ArdLuaLib")
        if not f then error("ArdLuaLib tidak termuat", 0) end
        f()(LIB)
    end)
    if not okLib then warn("[KATALOG] ArdLuaLib gagal dimuat: " .. tostring(errLib)) end
    UTIL.Lib = LIB
end

UTIL.origT = setmetatable({}, { __mode = "k" })
-- Bagi kerja berat saat loading awal jadi potongan kecil per frame (anti-lag). Setelah UI siap: tidak melakukan apa-apa.
UTIL.ready, UTIL.sliceT = false, os.clock()
function UTIL.slice()
    if UTIL.ready then return end
    if os.clock() - UTIL.sliceT > 0.008 then
        task.wait()
        UTIL.sliceT = os.clock()
    end
end

function UTIL.recOrig(d)
    local t = d.Transparency
    if t < 1 then
        UTIL.origT[d] = t -- terlihat sekarang = keadaan asli terbaru
    elseif UTIL.origT[d] == nil then
        UTIL.origT[d] = t
    end
    return UTIL.origT[d]
end
function UTIL.lum(c) return 0.299 * c.R + 0.587 * c.G + 0.114 * c.B end
function UTIL.onColor(col)
    if UTIL.lum(col) > 0.56 then return C.bg end -- latar terang -> teks gelap (warna latar tema)
    return C.text
end
function UTIL.onAccent() -- rata-rata 2 warna aksen
    local a, b = C.accent, C.accent2
    return UTIL.onColor(Color3.new((a.R + b.R) / 2, (a.G + b.G) / 2, (a.B + b.B) / 2))
end

local function accentSeq()
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.accent),
        ColorSequenceKeypoint.new(1, C.accent2),
    })
end

-- SUARA KLIK
local SoundService = game:GetService("SoundService")
do
    local oldSound = SoundService:FindFirstChild("INORHub_Click")
    if oldSound then oldSound:Destroy() end
end
local clickSound = Instance.new("Sound")
clickSound.Name = "INORHub_Click"
clickSound.SoundId = "rbxassetid://122835655736085"
clickSound.Volume = 0.05
clickSound.Parent = SoundService
task.spawn(function()
    pcall(function() game:GetService("ContentProvider"):PreloadAsync({ clickSound }) end)
end)

local function playClickSound()
    pcall(function()
        clickSound.TimePosition = 0
        clickSound:Play()
    end)
end

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local function round(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function outline(o, color, tr)
    return new("UIStroke", {
        Color = color or C.accent, Thickness = 1, Transparency = tr or 0.6,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, o)
end
local function label(parent, text, size, color, align)
    return new("TextLabel", {
        BackgroundTransparency = 1, Text = text, TextSize = size or 12,
        TextColor3 = color or C.text, Font = Enum.Font.GothamBold,
        TextXAlignment = align or Enum.TextXAlignment.Left,
    }, parent)
end
-- GAYA ROBLOX (TOMBOL SOLID)
UTIL.RBX_CORNER = 8 -- radius sudut standar Roblox-like

function UTIL.glass(o, opt)
    opt = opt or {}
    o.BackgroundTransparency = 0 -- selalu solid
    local cr = o:FindFirstChildOfClass("UICorner") or new("UICorner", {}, o)
    cr.CornerRadius = opt.radius or UDim.new(0, UTIL.RBX_CORNER)
    local st = o:FindFirstChild("GlassRim")
    if opt.rim == false then
        if st then st:Destroy() end
    else
        if not st then
            st = new("UIStroke", {
                Name = "GlassRim", Color = Color3.fromRGB(0, 0, 0), Thickness = 1,
                Transparency = 0.7, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            }, o)
        else
            st.Color = Color3.fromRGB(0, 0, 0)
            st.Thickness = 1
            st.Transparency = 0.7
            local g = st:FindFirstChildOfClass("UIGradient")
            if g then g:Destroy() end
        end
    end
    return o
end

local function button(parent, text, color, pos, size)
    local b = new("TextButton", {
        Text = text, BackgroundColor3 = color, TextColor3 = UTIL.onColor(color),
        Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = true,
        Position = pos, Size = size, BorderSizePixel = 0,
    }, parent)
    -- sudut 8px + tepi tipis, badan solid
    new("UICorner", { CornerRadius = UDim.new(0, UTIL.RBX_CORNER) }, b)
    new("UIStroke", {
        Color = Color3.fromRGB(0, 0, 0), Thickness = 1, Transparency = 0.65,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, b)

    -- animasi tekan ringan (sedikit mengecil)
    local sc = new("UIScale", { Scale = 1 }, b)
    b.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch
            or i.UserInputType == Enum.UserInputType.MouseButton1 then
            TweenService:Create(sc, TweenInfo.new(0.06), { Scale = 0.97 }):Play()
        end
    end)
    b.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch
            or i.UserInputType == Enum.UserInputType.MouseButton1 then
            TweenService:Create(sc, TweenInfo.new(0.12), { Scale = 1 }):Play()
        end
    end)

    b.MouseButton1Click:Connect(playClickSound)
    return b
end

-- ===== IKON VEKTOR (v4.2) =====
-- Semua ikon digambar dari Frame (garis berujung bulat) di grid 24x24: seragam, tajam di ukuran apa pun,
-- tidak bergantung font / emoji / asset. Pakai: UTIL.icon(parent, "gear", 20, warna, tebalGaris) -> Frame "Icon"
UTIL.ICONS = {
    music = {{"l",9,18,9,5},{"l",9,5,20,3},{"l",20,3,20,16},{"d",6.5,18,6},{"d",17.5,16,6}},
    gear = {{"r",12,12,6},{"l",20.2,12,22.6,12},{"l",17.8,17.8,19.5,19.5},{"l",12,20.2,12,22.6},{"l",6.2,17.8,4.5,19.5},{"l",3.8,12,1.4,12},{"l",6.2,6.2,4.5,4.5},{"l",12,3.8,12,1.4},{"l",17.8,6.2,19.5,4.5},{"r",12,12,16}},
    refresh = {{"l",17.75,7.18,19.24,10.06},{"l",19.24,10.06,19.39,13.3},{"l",19.39,13.3,18.14,16.3},{"l",18.14,16.3,15.75,18.5},{"l",15.75,18.5,12.65,19.47},{"l",12.65,19.47,9.43,19.05},{"l",9.43,19.05,6.7,17.3},{"l",6.7,17.3,4.95,14.57},{"l",4.95,14.57,4.53,11.35},{"l",4.53,11.35,5.5,8.25},{"l",5.5,8.25,7.7,5.86},{"l",4.42,4.7,9.01,4.94},{"l",9.01,4.94,7.66,9.34}},
    shirt = {{"l",8.5,4,3.5,7.5},{"l",3.5,7.5,6,11},{"l",6,11,8.5,9.5},{"l",8.5,9.5,8.5,20},{"l",8.5,20,15.5,20},{"l",15.5,20,15.5,9.5},{"l",15.5,9.5,18,11},{"l",18,11,20.5,7.5},{"l",20.5,7.5,15.5,4},{"l",8.5,4,9.38,4.88},{"l",9.38,4.88,10.25,5.5},{"l",10.25,5.5,11.12,5.88},{"l",11.12,5.88,12,6},{"l",12,6,12.88,5.88},{"l",12.88,5.88,13.75,5.5},{"l",13.75,5.5,14.62,4.88},{"l",14.62,4.88,15.5,4}},
    trash = {{"l",4.5,7,19.5,7},{"l",9.5,7,9.5,4.5},{"l",9.5,4.5,14.5,4.5},{"l",14.5,4.5,14.5,7},{"l",6.5,7,7.5,19.5},{"l",7.5,19.5,16.5,19.5},{"l",16.5,19.5,17.5,7},{"l",10.5,11,10.5,16},{"l",13.5,11,13.5,16}},
    star = {{"l",12,2.8,14.59,9.24},{"l",14.59,9.24,21.51,9.71},{"l",21.51,9.71,16.18,14.16},{"l",16.18,14.16,17.88,20.89},{"l",17.88,20.89,12,17.2},{"l",12,17.2,6.12,20.89},{"l",6.12,20.89,7.82,14.16},{"l",7.82,14.16,2.49,9.71},{"l",2.49,9.71,9.41,9.24},{"l",9.41,9.24,12,2.8}},
    search = {{"r",10.5,10.5,12},{"l",15.4,15.4,20.5,20.5}},
    face = {{"r",12,12,19},{"d",8.6,9.8,2.4},{"d",15.4,9.8,2.4},{"l",17.08,14.37,16.06,15.86},{"l",16.06,15.86,14.62,16.95},{"l",14.62,16.95,12.9,17.53},{"l",12.9,17.53,11.1,17.53},{"l",11.1,17.53,9.38,16.95},{"l",9.38,16.95,7.94,15.86},{"l",7.94,15.86,6.92,14.37}},
    undo = {{"l",9,14,4,9},{"l",4,9,9,4},{"l",4,9,14.5,9},{"l",14.5,9,16.38,9.33},{"l",16.38,9.33,18.04,10.29},{"l",18.04,10.29,19.26,11.75},{"l",19.26,11.75,19.92,13.54},{"l",19.92,13.54,19.92,15.46},{"l",19.92,15.46,19.26,17.25},{"l",19.26,17.25,18.04,18.71},{"l",18.04,18.71,16.38,19.67},{"l",16.38,19.67,14.5,20},{"l",14.5,20,11,20}},
    back = {{"l",20,12,5,12},{"l",11,6,5,12},{"l",5,12,11,18}},
    chevron = {{"l",6,9,12,15},{"l",12,15,18,9}},
    plus = {{"l",5,12,19,12},{"l",12,5,12,19}},
    minus = {{"l",5,12,19,12}},
    user = {{"r",12,8,7.6},{"l",3.4,22,3.92,19.06},{"l",3.92,19.06,5.41,16.47},{"l",5.41,16.47,7.7,14.55},{"l",7.7,14.55,10.51,13.53},{"l",10.51,13.53,13.49,13.53},{"l",13.49,13.53,16.3,14.55},{"l",16.3,14.55,18.59,16.47},{"l",18.59,16.47,20.08,19.06},{"l",20.08,19.06,20.6,22}},
    ghost = {{"l",5,21,5,11},{"l",5,11,5.42,8.61},{"l",5.42,8.61,6.64,6.5},{"l",6.64,6.5,8.5,4.94},{"l",8.5,4.94,10.78,4.11},{"l",10.78,4.11,13.22,4.11},{"l",13.22,4.11,15.5,4.94},{"l",15.5,4.94,17.36,6.5},{"l",17.36,6.5,18.58,8.61},{"l",18.58,8.61,19,11},{"l",19,11,19,21},{"l",5,21,8.3,18},{"l",8.3,18,12,21},{"l",12,21,15.7,18},{"l",15.7,18,19,21},{"d",9.3,11,2.2},{"d",14.7,11,2.2}},
    glasses = {{"r",6.5,14,8.5},{"r",17.5,14,8.5},{"l",10.6,13,11.3,12.4},{"l",11.3,12.4,12,12.2},{"l",12,12.2,12.7,12.4},{"l",12.7,12.4,13.4,13},{"l",2.3,13,3,9},{"l",21.7,13,21,9}},
    close = {{"l",6,6,18,18},{"l",18,6,6,18}},
}
function UTIL.icon(parent, name, size, color, thick)
    local spec = UTIL.ICONS[name]
    if not (spec and parent) then return nil end
    size = size or 20
    thick = thick or ((size < 18) and 2.6 or 2.1) -- tebal garis dalam satuan grid 24
    color = color or C.text
    local z = (parent.ZIndex or 1) + 1
    local box = new("Frame", {
        Name = "Icon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, BorderSizePixel = 0,
        Active = false, ZIndex = z,
    }, parent)
    local px = size / 24
    for _, p in ipairs(spec) do
        local kind = p[1]
        if kind == "l" then
            local dx, dy = p[4] - p[2], p[5] - p[3]
            local f = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale((p[2] + p[4]) / 48, (p[3] + p[5]) / 48),
                Size = UDim2.fromScale((math.sqrt(dx * dx + dy * dy) + thick) / 24, thick / 24),
                Rotation = math.deg(math.atan2(dy, dx)), BackgroundColor3 = color, BorderSizePixel = 0,
                Active = false, ZIndex = z,
            }, box)
            new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, f)
        elseif kind == "r" then -- cincin
            local d = p[4] - thick
            local f = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(p[2] / 24, p[3] / 24),
                Size = UDim2.fromScale(d / 24, d / 24), BackgroundTransparency = 1, BorderSizePixel = 0,
                Active = false, ZIndex = z,
            }, box)
            new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, f)
            new("UIStroke", {
                Color = color, Thickness = thick * px, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            }, f)
        else -- titik penuh
            local f = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(p[2] / 24, p[3] / 24),
                Size = UDim2.fromScale(p[4] / 24, p[4] / 24), BackgroundColor3 = color, BorderSizePixel = 0,
                Active = false, ZIndex = z,
            }, box)
            new("UICorner", { CornerRadius = UDim.new(0.5, 0) }, f)
        end
    end
    return box
end
function UTIL.iconColor(box, color) -- ganti warna ikon yang sudah dibuat
    if not box then return end
    for _, f in ipairs(box:GetChildren()) do
        local st = f:FindFirstChildOfClass("UIStroke")
        if st then
            st.Color = color
        elseif f:IsA("GuiObject") and f.BackgroundTransparency < 1 then
            f.BackgroundColor3 = color
        end
    end
end

local connections = {}
local function track(conn) table.insert(connections, conn); return conn end

local function makeDraggable(handle, target)
    local dragging, startPos, startFramePos
    track(handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startPos = input.Position
            startFramePos = target.Position
            local c; c = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    c:Disconnect()
                end
            end)
        end
    end))
    track(UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - startPos
            target.Position = UDim2.new(
                startFramePos.X.Scale, startFramePos.X.Offset + d.X,
                startFramePos.Y.Scale, startFramePos.Y.Offset + d.Y)
        end
    end))
end

-- WINDOW
local W, H = 300, 424

local ScreenGui = new("ScreenGui", {
    Name = "INORHub_UI", ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true,
}, GuiParent)

local Main = new("Frame", {
    Name = "Main", Size = UDim2.new(0, W, 0, H),
    Position = UDim2.new(0.68, -W / 2, 0.3, 0), -- tengah agak ke kanan
    BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true,
}, ScreenGui)
round(Main, 24)
Main.Visible = false

-- latar dengan gradasi halus
new("UIGradient", {
    Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(214, 220, 242)),
    Rotation = 90,
}, Main)

local MainStroke = outline(Main, Color3.new(1, 1, 1), 0.45)
MainStroke.Thickness = 1.25
new("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.accent),
        ColorSequenceKeypoint.new(0.5, C.accent2),
        ColorSequenceKeypoint.new(1, C.accent),
    }),
}, MainStroke)

-- animasi muncul
local MainScale = new("UIScale", { Scale = 0.88 }, Main)
TweenService:Create(MainScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Scale = MainScale:GetAttribute("Target") or 1,
}):Play()

-- Header
local Header = new("Frame", {
    Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = C.panel, BorderSizePixel = 0,
}, Main)
round(Header, 18)
new("Frame", { -- ratakan sudut bawah header
    Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 1, -18),
    BackgroundColor3 = C.panel, BorderSizePixel = 0,
}, Header)
UTIL.slice()
local HeaderLine = new("Frame", {
    Size = UDim2.new(1, -28, 0, 2), Position = UDim2.new(0, 14, 1, -1),
    BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
}, Header)
task.wait()
round(HeaderLine, 1)
new("UIGradient", { Color = accentSeq() }, HeaderLine)

-- logo titik gradien
local Logo = new("Frame", {
    Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(0, 14, 0, 9),
    BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 3,
}, Header)
round(Logo, 9)
new("UIGradient", { Color = accentSeq(), Rotation = 45 }, Logo)
UTIL.icon(Logo, "shirt", 17, Color3.new(1, 1, 1))

local Title = label(Header, "KATALOG", 17, Color3.new(1, 1, 1))
Title.Size = UDim2.new(0, 84, 0, 22)
Title.Position = UDim2.new(0, 50, 0, 5)
Title.ZIndex = 3
Title.Font = Enum.Font.GothamBlack
new("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), C.accent3) }, Title)

-- lencana versi di samping judul
do
    local tw = 84
    pcall(function()
        tw = math.ceil(game:GetService("TextService"):GetTextSize("KATALOG", 17, Enum.Font.GothamBlack, Vector2.new(400, 30)).X) + 2
    end)
    Title.Size = UDim2.new(0, tw, 0, 22)
    local chip = new("Frame", {
        Position = UDim2.new(0, 50 + tw + 6, 0, 9), Size = UDim2.new(0, 32, 0, 15),
        BackgroundColor3 = C.accent, BackgroundTransparency = 0.72, BorderSizePixel = 0, ZIndex = 3,
    }, Header)
    round(chip, 8)
    local cl = label(chip, "v5.0", 9, C.accent3, Enum.TextXAlignment.Center)
    cl.Size = UDim2.new(1, 0, 1, 0)
    cl.ZIndex = 4
end

local SubTitle = label(Header, "ArdLua  |  Katalog Visual", 9, C.sub)
SubTitle.Font = Enum.Font.GothamMedium
SubTitle.Size = UDim2.new(0, 170, 0, 12)
SubTitle.Position = UDim2.new(0, 50, 0, 27)
SubTitle.ZIndex = 3

local MinBtn = button(Header, "", C.panel2, UDim2.new(1, -42, 0.5, -14), UDim2.new(0, 28, 0, 28))
MinBtn.TextSize = 16
MinBtn.ZIndex = 4
UTIL.icon(MinBtn, "minus", 14, C.text, 2.8)
UTIL.slice()
do
    local cr = MinBtn:FindFirstChildOfClass("UICorner")
    if cr then cr.CornerRadius = UDim.new(0, 14) end
end

makeDraggable(Header, Main)

-- Tombol buka (saat diminimalkan)
local ShowBtn = Instance.new("TextButton")
ShowBtn.Name = "ShowBtn"
ShowBtn.Size = UDim2.new(0, 54, 0, 54)
ShowBtn.Position = UDim2.new(0, 14, 0, 70)
ShowBtn.Text = ""
ShowBtn.AutoButtonColor = false
ShowBtn.BorderSizePixel = 0
ShowBtn.BackgroundColor3 = Color3.fromRGB(18, 22, 38)
ShowBtn.BackgroundTransparency = 0.38
ShowBtn.Visible = false
ShowBtn:SetAttribute("NoAlpha", true) -- tombol buka tidak ikut slider TRANSPARAN
do
    local AT_LAYERS = {
        { "Ring1", 0.84, Color3.fromRGB(70, 88, 190), 0.30, 0.55 },
        { "Ring2", 0.66, Color3.fromRGB(120, 140, 240), 0.12, 0.40 },
        { "Core",  0.50, Color3.fromRGB(255, 255, 255), 0.04, 0.22 },
    }
    local fades = { { ShowBtn, 0.30, 0.52 } } -- { objek, transparansi aktif, transparansi idle }
    local cr = Instance.new("UICorner")
    cr.CornerRadius = UDim.new(0.27, 0)
    cr.Parent = ShowBtn
    for _, L in ipairs(AT_LAYERS) do
        local f = Instance.new("Frame")
        f.Name = L[1]
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = UDim2.new(0.5, 0, 0.5, 0)
        f.Size = UDim2.new(L[2], 0, L[2], 0)
        f.BackgroundColor3 = L[3]
        f.BackgroundTransparency = L[4]
        f.BorderSizePixel = 0
        f.Active = false
        f:SetAttribute("NoAlpha", true)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0.5, 0)
        c.Parent = f
        f.Parent = ShowBtn
        fades[#fades + 1] = { f, L[4], L[5] }
    end
    local coreStroke = Instance.new("UIStroke")
    coreStroke.Color = Color3.fromRGB(70, 90, 190)
    coreStroke.Thickness = 1
    coreStroke.Transparency = 0.6
    coreStroke.Parent = ShowBtn:FindFirstChild("Core")
    do -- ikon katalog di tengah tombol
        local core = ShowBtn:FindFirstChild("Core")
        if core then UTIL.icon(core, "shirt", 16, Color3.fromRGB(40, 52, 120), 2.2) end
    end
    ShowBtn.Parent = ScreenGui

    local atScale = Instance.new("UIScale")
    atScale.Scale = 1
    atScale.Parent = ShowBtn

    local idleTok = 0
    local function setActive(on)
        for _, e in ipairs(fades) do
            TweenService:Create(e[1], TweenInfo.new(0.25), { BackgroundTransparency = on and e[2] or e[3] }):Play()
        end
    end
    local function wake()
        idleTok += 1
        local my = idleTok
        setActive(true)
        task.delay(2.8, function()
            if my == idleTok and ShowBtn.Parent then setActive(false) end
        end)
    end
    ShowBtn:GetPropertyChangedSignal("Visible"):Connect(function()
        if ShowBtn.Visible then wake() end
    end)
    ShowBtn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            wake()
            TweenService:Create(atScale, TweenInfo.new(0.08), { Scale = 0.92 }):Play()
        end
    end)
    ShowBtn.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            wake()
            TweenService:Create(atScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Scale = 1,
            }):Play()
        end
    end)
end
UTIL.slice()
makeDraggable(ShowBtn, ShowBtn)

MinBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
    ShowBtn.Visible = true
end)
local showDownPos
ShowBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        showDownPos = ShowBtn.Position
    end
end)
ShowBtn.MouseButton1Click:Connect(function()
    if showDownPos then
        local dx = math.abs(ShowBtn.Position.X.Offset - showDownPos.X.Offset)
        local dy = math.abs(ShowBtn.Position.Y.Offset - showDownPos.Y.Offset)
        if dx > 6 or dy > 6 then return end
    end
    playClickSound()
    Main.Visible = true
    local tgt = MainScale:GetAttribute("Target") or 1
    MainScale.Scale = tgt * 0.9
    TweenService:Create(MainScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Scale = tgt,
    }):Play()
    ShowBtn.Visible = false
end)

-- WIDGET TOPBAR: tombol buka dipasang sebagai "Widget" di TopbarStandard > Holders > Left (TopbarPlus).
-- Disusun otomatis oleh UIListLayout milik topbar: kalau map punya widget lain, tombol kita ikut bergeser di sampingnya.
-- Kalau map tidak punya TopbarStandard, script membuat topbar sendiri tepat di samping topbar bawaan Roblox.
UTIL.slice()
do
    local TopW = { mode = false }
    UTIL.topbar = TopW
    -- MODE POSISI TOMBOL: otomatis (geser sendiri menghindari tombol lain) atau manual (posisi tetap, persen layar)
    -- size = diameter bulatan (px), icon = besar ikon (0.2 - 0.8 dari bulatan); saved = nilai yang sudah di-SAVE
    TopW.manual = { on = false, x = 12, y = 6, size = 44, icon = TOPBAR_CONFIG.IconSize or 0.4, seeded = false }
    TopW.saved = nil
    TopW.POS_FILE = "INORHub/INORHub_TopbarPos.json"
    pcall(function()
        if isfile and readfile and isfile(TopW.POS_FILE) then
            local d = HttpService:JSONDecode(readfile(TopW.POS_FILE))
            if type(d) == "table" then
                local m = TopW.manual
                m.on = (d.mode == "manual")
                m.x = math.clamp(tonumber(d.x) or m.x, 0, 100)
                m.y = math.clamp(tonumber(d.y) or m.y, 0, 100)
                m.size = math.clamp(math.floor((tonumber(d.size) or m.size) + 0.5), 24, 90)
                m.icon = math.clamp(tonumber(d.icon) or m.icon, 0.2, 0.8)
                m.seeded = (tonumber(d.x) ~= nil and tonumber(d.y) ~= nil)
                if m.seeded then TopW.saved = { x = m.x, y = m.y, size = m.size, icon = m.icon } end
            end
        end
    end)
    -- save(true) = SAVE manual (kunci nilai sekarang); save() = hanya simpan pilihan mode, nilai manual tetap yang terakhir di-SAVE
    function TopW.save(commit)
        local m = TopW.manual
        if (commit or not TopW.saved) and m.seeded then
            TopW.saved = { x = m.x, y = m.y, size = m.size, icon = m.icon }
        end
        local s = TopW.saved or {}
        pcall(function()
            if writefile then
                writefile(TopW.POS_FILE, HttpService:JSONEncode({
                    mode = m.on and "manual" or "auto", x = s.x, y = s.y, size = s.size, icon = s.icon,
                }))
            end
        end)
    end
    function TopW.dirty() -- nilai manual sekarang beda dengan yang tersimpan?
        local m, s = TopW.manual, TopW.saved
        if not s then return true end
        return m.x ~= s.x or m.y ~= s.y or m.size ~= s.size or m.icon ~= s.icon
    end
    function TopW.btnSize() return TopW.manual.on and TopW.manual.size or nil end
    function TopW.iconRatio() return TopW.manual.on and TopW.manual.icon or TOPBAR_CONFIG.IconSize end
    local widget, icon, glyph, iconScale
    function TopW.paint() -- ikon: besar mengikuti mode (manual = pilihan sendiri)
        if glyph and glyph.Parent then
            local r = TopW.iconRatio()
            glyph.Size = UDim2.fromScale(r, r)
            glyph.ImageTransparency = TOPBAR_CONFIG.IconTransparency
            glyph.ImageColor3 = TOPBAR_CONFIG.IconColor
        end
    end
    local function build() -- dibuat ulang otomatis kalau topbar map dibangun ulang
    widget = Instance.new("Frame")
    widget.Name = "INORHubWidget"
    widget.BackgroundTransparency = 1
    widget.Size = UDim2.fromOffset(44, 44)
    widget.LayoutOrder = 9999

    icon = Instance.new("TextButton")
    icon.Name = "IconButton"
    icon.AnchorPoint = Vector2.new(0.5, 0.5)
    icon.Position = UDim2.fromScale(0.5, 0.5)
    icon.Size = UDim2.fromScale(1, 1)
    icon.Text = ""
    icon.AutoButtonColor = false
    icon.BorderSizePixel = 0
    icon.BackgroundColor3 = TOPBAR_CONFIG.ButtonColor
    icon.BackgroundTransparency = TOPBAR_CONFIG.ButtonTransparency
    icon.Parent = widget
    UTIL.tutIcon = icon -- dipakai tutorial untuk menunjuk tombol
    local iconCorner = Instance.new("UICorner")
    iconCorner.CornerRadius = UDim.new(1, 0)
    iconCorner.Parent = icon
    iconScale = Instance.new("UIScale")
    iconScale.Parent = icon

    -- ikon widget (gambar Roblox)
    glyph = Instance.new("ImageLabel")
    glyph.Name = "Glyph"
    glyph.AnchorPoint = Vector2.new(0.5, 0.5)
    glyph.Position = UDim2.fromScale(0.5, 0.5)
    glyph.Size = UDim2.fromScale(TOPBAR_CONFIG.IconSize, TOPBAR_CONFIG.IconSize)
    glyph.BackgroundTransparency = 1
    glyph.BorderSizePixel = 0
    glyph.Active = false
    glyph.ScaleType = Enum.ScaleType.Fit
    glyph.Image = TOPBAR_CONFIG.toAssetUrl(TOPBAR_CONFIG.IconId)
    glyph.ImageColor3 = TOPBAR_CONFIG.IconColor
    glyph.Parent = icon

    local function paintState() -- ikut pengaturan TOPBAR_CONFIG / mode manual (tidak berubah saat jendela dibuka/tutup)
        TopW.paint()
    end
    paintState()
    Main:GetPropertyChangedSignal("Visible"):Connect(paintState)

    icon.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            TweenService:Create(iconScale, TweenInfo.new(0.08), { Scale = 0.9 }):Play()
        end
    end)
    icon.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            TweenService:Create(iconScale, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
        end
    end)
    icon.MouseButton1Click:Connect(function()
        playClickSound()
        if Main.Visible then
            Main.Visible = false
        else
            Main.Visible = true
            local tgt = MainScale:GetAttribute("Target") or 1
            MainScale.Scale = tgt * 0.9
            TweenService:Create(MainScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Scale = tgt,
            }):Play()
        end
    end)

    end
    build()
    function TopW.getWidget() return widget end

    local function findHolder()
        local roots = { Player:FindFirstChild("PlayerGui") }
        pcall(function() roots[#roots + 1] = game:GetService("CoreGui") end)
        for _, root in ipairs(roots) do
            local ok, h = pcall(function()
                local ts = root:FindFirstChild("TopbarStandard")
                local hold = ts and ts:FindFirstChild("Holders")
                return hold and hold:FindFirstChild("Left")
            end)
            if ok and h then return h end
        end
        -- cadangan: cari "Holders" milik gui bernama *Topbar* di mana pun di PlayerGui
        local pg = roots[1]
        local nowF = os.clock()
        local fb = TopW.fbHolder
        if fb and fb.Parent then return fb end -- pakai hasil scan sebelumnya selama masih ada
        if pg and nowF - (TopW.lastScan or 0) >= (TopW.scanGap or 6) then -- scan berat: awalnya tiap 6 detik
            TopW.lastScan = nowF
            TopW.scanGap = math.min((TopW.scanGap or 6) * 1.6, 60) -- OPTIMASI: kalau tidak ketemu, jeda antar scan makin lama (maks 60 detik)
            local nScan = 0
            for _, d in ipairs(pg:GetDescendants()) do
                nScan += 1
                if nScan % 800 == 0 then task.wait() end -- OPTIMASI: bagi beban supaya tidak patah-patah
                if d.Name == "Holders" and d.Parent and tostring(d.Parent.Name):lower():find("topbar") then
                    local l = d:FindFirstChild("Left")
                    if l then TopW.fbHolder = l; TopW.scanGap = 6; return l end
                end
            end
        end
    end
    -- samakan ukuran & posisi vertikal dengan widget tetangga (diukur langsung, jadi tidak miring di map/layar mana pun)
    local function restyle(h)
        local maxOrder, sib = 0, nil
        for _, c in ipairs(h:GetChildren()) do
            if c ~= widget and c:IsA("GuiObject") and c.LayoutOrder < 9000 then
                if c.LayoutOrder > maxOrder then maxOrder = c.LayoutOrder end
                if c.Visible and c.AbsoluteSize.Y >= 20 and (not sib or c.LayoutOrder >= sib.LayoutOrder) then sib = c end
            end
        end
        widget.LayoutOrder = maxOrder + 1
        local sc = 1 -- skala efektif (UIScale milik map / ukuran layar)
        if widget.Size.Y.Offset > 0 and widget.AbsoluteSize.Y > 0 then
            sc = widget.AbsoluteSize.Y / widget.Size.Y.Offset
        end
        if sc <= 0.05 then sc = 1 end
        if not sib then return end
        local sy = math.floor(sib.AbsoluteSize.Y / sc + 0.5)
        if sy >= 24 and sy <= 90 and math.abs(sy - widget.Size.Y.Offset) >= 1 then
            widget.Size = UDim2.fromOffset(sy, sy)
        end
        if icon then
            local dy = (sib.AbsolutePosition.Y + sib.AbsoluteSize.Y / 2) - (widget.AbsolutePosition.Y + widget.AbsoluteSize.Y / 2)
            if math.abs(dy) < 80 then
                icon.Position = UDim2.new(0.5, 0, 0.5, math.floor(dy / sc + 0.5))
            end
        end
    end

    -- TOPBAR BUATAN SENDIRI: untuk map yang tidak punya TopbarStandard.
    -- Dipasang tepat di sebelah kanan topbar bawaan Roblox (logo, menu, chat, mic), disusun otomatis seperti TopbarPlus.
    local GuiService = game:GetService("GuiService")
    local own = {}
    -- ukur topbar bawaan Roblox (logo, menu, chat, mic, dst) lalu cari ujung kanan kelompok kiri
    local coreCache = { t = 0, vp = nil, r = nil }
    local function measureCore()
        local camC = Workspace.CurrentCamera
        local vpC = camC and camC.ViewportSize
        local now = os.clock()
        -- hemat performa: hasil ukur dipakai ulang 4 detik, kecuali ukuran layar berubah
        if coreCache.r and vpC and coreCache.vp == vpC and now - coreCache.t < 4 then
            return table.unpack(coreCache.r)
        end
        local a, b, c = (function()
        local okc, core = pcall(function() return game:GetService("CoreGui") end)
        if not okc or not core then return end
        local app = core:FindFirstChild("TopBarApp")
        if not app then return end
        local cam = Workspace.CurrentCamera
        local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
        local items = {}
        for _, d in ipairs(app:GetDescendants()) do
            if d:IsA("GuiObject") and d.Visible then
                local p, sz = d.AbsolutePosition, d.AbsoluteSize
                local solid = d.BackgroundTransparency < 0.99 or d:IsA("ImageLabel") or d:IsA("ImageButton")
                if solid and sz.Y >= 28 and sz.Y <= 72 and sz.X >= 28 and sz.X <= vp.X * 0.4
                    and p.Y < 90 and p.Y + sz.Y > 0 and p.X < vp.X * 0.6 then
                    items[#items + 1] = { l = p.X, r = p.X + sz.X, cy = p.Y + sz.Y / 2, h = sz.Y }
                end
            end
        end
        if #items == 0 then return end
        table.sort(items, function(a, b) return a.l < b.l end)
        local right, cy, hh = items[1].r, items[1].cy, items[1].h
        for i = 2, #items do
            local it = items[i]
            if it.l - right <= 24 then
                if it.r > right then right = it.r end
            else
                break
            end
        end
        return right, cy, hh
        end)()
        coreCache.t, coreCache.vp = now, vpC
        coreCache.r = a and { a, b, c } or nil
        return a, b, c
    end

    -- AUTO-GESER: tombol kita tidak boleh menimpa tombol/widget lain (script lain, map, atau tombol bawaan Roblox) di baris topbar.
    -- Semua ScreenGui dipindai berkala (termasuk GUI inti Roblox dan GUI yang ditaruh di dalam RobloxGui/folder), ditambah
    -- uji sentuh di area tombol kita. Kalau ada tombol lain di posisi kita, tombol kita geser ke kanan sampai kosong,
    -- dan kembali ke samping topbar Roblox kalau tombol lain itu sudah hilang.
    own.foreign = {}
    -- KUNCI POSISI: 6 detik pertama (atau setelah layar berubah) tombol mencari tempat pas. Sesudah itu hanya penghalang
    -- yang SUDAH ADA saat itu yang dihitung; jendela/HUD game yang muncul belakangan (Rebirth, Shop, dll) tidak menggeser tombol.
    own.known = setmetatable({}, { __mode = "k" })
    own.settleEnd = os.clock() + (TOPBAR_CONFIG.SettleTime or 2)
    own.skip = {} -- isi nama ScreenGui yang ingin diabaikan, contoh: own.skip["NamaGui"] = true
    function own.roots()
        local roots, seen = {}, {}
        local function add(r) if r and not seen[r] then seen[r] = true; roots[#roots + 1] = r end end
        add(GuiParent)
        pcall(function()
            local pg = Player:FindFirstChild("PlayerGui")
            if TOPBAR_CONFIG.IgnoreGameUI ~= false and pg and GuiParent ~= pg then return end -- UI game dilewati
            add(pg)
        end)
        pcall(function() add(CoreGui) end)
        pcall(function() if gethui then add(gethui()) end end)
        return roots
    end
    function own.guis() -- semua ScreenGui (juga yang ada di dalam Folder)
        local list = {}
        local function collect(root, depth)
            local ok, kids = pcall(function() return root:GetChildren() end)
            if not ok then return end
            for _, k in ipairs(kids) do
                if k:IsA("ScreenGui") then
                    list[#list + 1] = k
                elseif depth < 2 and k:IsA("Folder") then
                    collect(k, depth + 1)
                end
            end
        end
        for _, root in ipairs(own.roots()) do collect(root, 0) end
        return list
    end
    function own.shown(d, gui) -- tampil sungguhan = dirinya dan semua induknya (sampai ScreenGui) Visible & tidak transparan total
        local o = d
        while o and o ~= gui do
            if o:IsA("GuiObject") then
                if not o.Visible then return false end
                if o:IsA("CanvasGroup") and o.GroupTransparency >= 0.9 then return false end
            end
            o = o.Parent
        end
        return true
    end
    function own.isOurs(d)
        if d:IsDescendantOf(ScreenGui) then return true end
        return own.gui ~= nil and d:IsDescendantOf(own.gui)
    end
    function own.fit(x0, w, list) -- geser ke kanan sampai tidak menimpa widget lain (jarak aman 6 px)
        list = list or own.foreign or {}
        table.sort(list, function(a, b) return a.l < b.l end)
        local x = x0
        for _, it in ipairs(list) do
            if it.r > x - 5 and it.l < x + w + 5 then
                x = it.r + 6
            end
        end
        return x
    end
    -- hanya benda yang BENAR-BENAR terlihat yang dianggap penghalang (lapisan transparan / gambar kosong / efek diabaikan)
    function own.solid(d)
        if d.BackgroundTransparency < 0.9 then return true end
        if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.Image ~= "" and d.ImageTransparency < 0.9 then
            return true
        end
        return false
    end
    -- FIX: isi jendela game (Rebirth, Shop, dll = panel besar & solid) BUKAN tombol topbar -> diabaikan
    function own.inWindow(d, gui, h)
        local o = d.Parent
        while o and o ~= gui do
            if o:IsA("GuiObject") then
                local s = o.AbsoluteSize
                if s.X > h * 3 and s.Y > h * 3 and own.solid(o) then return true end
            end
            o = o.Parent
        end
        return false
    end
    -- hanya benda berbentuk tombol topbar (ukuran mirip tombol kita) yang dianggap penghalang
    function own.btnLike(sz, h)
        return sz.Y >= h * 0.6 and sz.Y <= h * 1.5 and sz.X >= h * 0.6 and sz.X <= h * 4
    end
    function own.scan(row, baseX, vpX, insetY) -- pemindaian benda berbentuk tombol yang segaris dengan tombol kita
        local out, n = {}, 0
        local tol = row.h * 0.3 -- titik tengah harus hampir sama dengan tombol topbar lain
        for _, gui in ipairs(own.guis()) do
            if gui ~= ScreenGui and gui ~= own.gui and not own.skip[gui.Name] and gui.Enabled then
                local offs
                if gui.IgnoreGuiInset then offs = { 0 }
                elseif insetY > 0 then offs = { insetY, 0 }
                else offs = { 0, 36, 58 } end -- inset tidak diketahui: coba beberapa kemungkinan
                local okd, desc = pcall(function() return gui:GetDescendants() end)
                if okd then
                    for _, d in ipairs(desc) do
                        n += 1
                        if n % 400 == 0 then task.wait() end -- bagi beban supaya tidak patah-patah di HP
                        if d.Parent and d:IsA("GuiObject") and d.Visible then
                            local sz = d.AbsoluteSize
                            if own.btnLike(sz, row.h) then
                                local p = d.AbsolutePosition
                                local l, r = p.X, p.X + sz.X
                                if r > baseX - 4 and l < vpX * 0.6 then
                                    local inRow = false
                                    for _, off in ipairs(offs) do
                                        if math.abs(p.Y + sz.Y / 2 + off - row.cy) <= tol then inRow = true; break end
                                    end
                                    if inRow and own.solid(d) and own.shown(d, gui) and not own.inWindow(d, gui, row.h) then
                                        out[#out + 1] = {
                                            l = l, r = r, inst = d,
                                            who = gui.Name .. "/" .. d.Name .. " " .. d.ClassName .. " " .. math.floor(sz.X) .. "x" .. math.floor(sz.Y),
                                        }
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        return out
    end
    function own.probe(x, row, w, insetY) -- uji sentuh: tombol apa pun yang ada tepat di area tombol kita pada posisi x
        local found = {}
        local pts = { { 0.5, 0.5 }, { 0.15, 0.5 }, { 0.85, 0.5 } }
        local roots = {}
        pcall(function()
            local pg = Player:FindFirstChild("PlayerGui")
            if TOPBAR_CONFIG.IgnoreGameUI ~= false and pg and GuiParent ~= pg then return end -- UI game dilewati
            roots[#roots + 1] = pg
        end)
        pcall(function() roots[#roots + 1] = CoreGui end)
        for _, root in ipairs(roots) do
            for _, pt in ipairs(pts) do
                local sx = x + w * pt[1]
                local sy = row.cy - row.h / 2 + row.h * pt[2]
                for _, yy in ipairs({ sy, sy - insetY }) do
                    local ok, list = pcall(function() return root:GetGuiObjectsAtPosition(sx, yy) end)
                    if ok and type(list) == "table" then
                        for _, d in ipairs(list) do
                            if d:IsA("GuiObject") and not own.isOurs(d) then
                                local sz = d.AbsoluteSize
                                local g = d:FindFirstAncestorWhichIsA("ScreenGui")
                                if own.btnLike(sz, row.h) and own.solid(d) and g
                                    and own.shown(d, g) and not own.inWindow(d, g, row.h) then
                                    local p = d.AbsolutePosition
                                    found[#found + 1] = {
                                        l = p.X, r = p.X + sz.X, inst = d,
                                        who = "hit/" .. d.Name .. " " .. d.ClassName .. " " .. math.floor(sz.X) .. "x" .. math.floor(sz.Y),
                                    }
                                end
                            end
                        end
                    end
                end
            end
        end
        return found
    end
    function own.debugText(txt) -- tampilan diagnosa di layar (hanya kalau TOPBAR_CONFIG.Debug = true)
        if not (own.gui and own.gui.Parent) then return end
        if not (own.dbg and own.dbg.Parent) then
            own.dbg = new("TextLabel", {
                Name = "Dbg", Position = UDim2.new(0, 10, 0, 150), Size = UDim2.fromOffset(460, 110),
                BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, TextColor3 = Color3.new(1, 1, 1),
                TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = true, Font = Enum.Font.Code, Text = "", Active = false,
            }, own.gui)
        end
        own.dbg.Text = txt
    end
    -- ada jendela besar & solid milik game yang sedang terbuka? (Rebirth, Shop, Index, dll)
    function own.popupOpen()
        local pg = Player:FindFirstChild("PlayerGui")
        if not pg then return false end
        local cam = Workspace.CurrentCamera
        local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
        local minW, minH = vp.X * (TOPBAR_CONFIG.PopupMinW or 0.25), vp.Y * (TOPBAR_CONFIG.PopupMinH or 0.4)
        local n = 0
        for _, gui in ipairs(pg:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.Enabled and gui ~= ScreenGui and gui ~= own.gui then
                local okd, desc = pcall(function() return gui:GetDescendants() end)
                if okd then
                    for _, d in ipairs(desc) do
                        n += 1
                        if n % 600 == 0 then task.wait() end
                        if d.Parent and d:IsA("GuiObject") and d.Visible then
                            local sz = d.AbsoluteSize
                            if sz.X >= minW and sz.Y >= minH and sz.X < vp.X * 0.9 and own.solid(d) and own.shown(d, gui) then
                                return true
                            end
                        end
                    end
                end
            end
        end
        return false
    end
    function own.refresh()
        if TOPBAR_CONFIG.AutoAvoid == false then own.foreign = {}; return end
        local row = own.row
        if not row then return end
        -- TAHAN POSISI saat jendela besar game terbuka: pakai daftar penghalang sebelum jendela dibuka
        if TOPBAR_CONFIG.FreezeOnPopup ~= false then
            local open = false
            pcall(function() open = own.popupOpen() end)
            if open then
                if own.wasOpen == false then own.hold = own.foreign; own.prevSet = {} end
                own.wasOpen = true
                if own.hold then own.foreign = own.hold; return end
            else
                if own.wasOpen then own.prevSet = {} end
                own.wasOpen = false; own.hold = nil
            end
        end
        local cam = Workspace.CurrentCamera
        local vpX = (cam and cam.ViewportSize.X) or 1280
        local baseX = own.baseX or 0
        local insetY = 0
        pcall(function() insetY = GuiService:GetGuiInset().Y end)
        local out = own.scan(row, baseX, vpX, insetY)
        -- uji sentuh di posisi akhir: kalau masih ada tombol lain di situ, tambahkan sebagai penghalang lalu hitung ulang
        local x = own.fit(baseX, row.h, out)
        for _ = 1, 4 do
            local extra = own.probe(x, row, row.h, insetY)
            if #extra == 0 then break end
            for _, e in ipairs(extra) do out[#out + 1] = e end
            x = own.fit(baseX, row.h, out)
        end
        -- penghalang harus terlihat di 2 pemindaian berturut-turut (animasi/efek sesaat tidak membuat tombol bergerak)
        local prev, nowSet, stable = own.prevSet or {}, {}, {}
        for _, o in ipairs(out) do
            local c = (type(prev[o.inst]) == "number" and prev[o.inst] or 0) + 1
            nowSet[o.inst] = c
            if c >= (TOPBAR_CONFIG.StableScans or 2) then stable[#stable + 1] = o end
        end
        own.prevSet = nowSet
        if not TOPBAR_CONFIG.LockPosition then
            -- tidak dikunci
        elseif os.clock() < own.settleEnd then
            for _, o in ipairs(stable) do own.known[o.inst] = true end
        else
            local keep = {}
            for _, o in ipairs(stable) do
                if own.known[o.inst] then keep[#keep + 1] = o end
            end
            stable = keep
        end
        if TOPBAR_CONFIG.Debug then
            local lines = { string.format("baseX=%d  x akhir=%d  row.cy=%d h=%d  | terlihat=%d  dipakai=%d",
                math.floor(baseX), math.floor(own.fit(baseX, row.h, stable)), math.floor(row.cy), math.floor(row.h), #out, #stable) }
            for i, o in ipairs(stable) do
                if i > 6 then break end
                lines[#lines + 1] = string.format("%s  [%d..%d]", string.sub(o.who, 1, 52), math.floor(o.l), math.floor(o.r))
            end
            own.debugText(table.concat(lines, "\n"))
        elseif own.dbg then
            pcall(function() own.dbg:Destroy() end); own.dbg = nil
        end
        own.foreign = stable
    end

    local function placeOwn()
        local left = own.left
        if not (left and left.Parent) then return end
        local x, h, cy = 250, 44, nil
        local cr, ccy, chh = measureCore()
        if cr then
            x, h, cy = cr - 10, chh, ccy -- (+10 jarak di bawah)
            own.itemH = math.floor(chh + 0.5)
        else
            own.itemH = nil
            -- topbar Roblox: tombol 44px dengan jarak atas 12px -> titik tengah di y = 34 (bukan di tengah tinggi inset)
            local topH = 58
            local ok, r = pcall(function() return GuiService.TopbarInset end)
            if ok and typeof(r) == "Rect" and r.Height > 0 then
                x, topH = r.Min.X, r.Height
            else
                local okI, inset = pcall(function() return GuiService:GetGuiInset() end)
                if okI and inset and inset.Y > 0 then topH = inset.Y end
            end
            cy = (topH >= 56) and 34 or (topH / 2)
        end
        own.row = { cy = cy, h = h }
        own.baseX = x + 10
        if TopW.manual.on then -- MODE MANUAL: posisi tetap sesuai pilihan (persen layar), tidak menghindari tombol lain
            left.AnchorPoint = Vector2.new(0.5, 0.5)
            left.Position = UDim2.fromScale(TopW.manual.x / 100, TopW.manual.y / 100)
            left.Size = UDim2.fromOffset(0, TopW.btnSize() or h)
            own.placed = true
            return
        end
        left.AnchorPoint = Vector2.new(0, 0)
        local px = own.fit(own.baseX, h, own.foreign) -- posisi X akhir setelah menghindari widget lain
        local target = UDim2.fromOffset(px + TOPBAR_CONFIG.XOffset, (cy - h / 2) + TOPBAR_CONFIG.YOffset)
        local cur = left.Position
        if own.placed and (math.abs(cur.X.Offset - target.X.Offset) > 2 or math.abs(cur.Y.Offset - target.Y.Offset) > 2) then
            if own.tw then pcall(function() own.tw:Cancel() end) end
            own.tw = TweenService:Create(left, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = target })
            own.tw:Play()
        elseif not own.placed then
            left.Position = target
            own.placed = true
        end
        left.Size = UDim2.fromOffset(0, h)
    end

    local function ownHolder()
        if own.gui and own.gui.Parent and own.left and own.left.Parent then return own.left end
        pcall(function() if own.gui then own.gui:Destroy() end end)
        local gui = new("ScreenGui", {
            Name = "INORHub_Topbar", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 50,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        }, GuiParent)
        local left = new("Frame", {
            Name = "Left", BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 58),
        }, gui)
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center,
        }, left)
        own.gui, own.left = gui, left
        own.placed = false -- widget baru: langsung taruh di posisi akhir tanpa animasi geser
        placeOwn()
        return left
    end
    -- ambil posisi tombol sekarang (persen layar) sebagai titik awal mode manual
    function TopW.seed()
        pcall(function()
            if not (widget and widget.Parent) then return end
            local ref = own.gui
            local rp, rs
            if ref and ref.Parent and ref.AbsoluteSize.X > 0 then
                rp, rs = ref.AbsolutePosition, ref.AbsoluteSize
            else
                local cam = Workspace.CurrentCamera
                rp, rs = Vector2.zero, (cam and cam.ViewportSize) or Vector2.new(1280, 720)
            end
            local c = widget.AbsolutePosition + widget.AbsoluteSize / 2
            TopW.manual.x = math.clamp(math.floor((c.X - rp.X) / rs.X * 1000 + 0.5) / 10, 0, 100)
            TopW.manual.y = math.clamp(math.floor((c.Y - rp.Y) / rs.Y * 1000 + 0.5) / 10, 0, 100)
            local so = widget.Size.Y.Offset
            if so >= 24 then TopW.manual.size = math.clamp(math.floor(so + 0.5), 24, 90) end
            TopW.manual.icon = math.clamp(TOPBAR_CONFIG.IconSize or 0.4, 0.2, 0.8)
            TopW.manual.seeded = true
        end)
    end
    -- terapkan mode sekarang juga (dipanggil dari tab MISC)
    function TopW.apply()
        pcall(function()
            TopW.paint()
            local want
            if TopW.manual.on then
                want = ownHolder()
            else
                want = findHolder() or ownHolder()
            end
            if want and widget.Parent ~= want then widget.Parent = want end
            if want == own.left then
                own.placed = false
                placeOwn()
                local bs = TopW.btnSize() or own.itemH -- manual: ukuran pilihan sendiri
                if bs then widget.Size = UDim2.fromOffset(bs, bs) end
            elseif want then
                restyle(want)
            end
        end)
    end
    pcall(function()
        GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(placeOwn)
    end)
    pcall(function() -- layar diputar / ukuran berubah: langsung susun ulang
        local function hook()
            local cam = Workspace.CurrentCamera
            if cam then cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
                coreCache.r = nil
                own.known = setmetatable({}, { __mode = "k" }); own.settleEnd = os.clock() + (TOPBAR_CONFIG.SettleTime or 2)
                task.defer(placeOwn)
            end) end
        end
        hook()
        Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hook)
    end)

    ScreenGui.Destroying:Connect(function()
        widget:Destroy()
        if own.gui then pcall(function() own.gui:Destroy() end) end
    end)
    ShowBtn:GetPropertyChangedSignal("Visible"):Connect(function()
        if TopW.mode and ShowBtn.Visible then ShowBtn.Visible = false end
    end)
    task.spawn(function() -- pemindai berkala: cari tombol lain yang menumpuk di posisi kita lalu geser otomatis
        local rounds = 0
        while ScreenGui.Parent do
            task.wait((rounds < 8 and 0.15 or (rounds < 40 and (TOPBAR_CONFIG.ScanInterval or 0.7) or (TOPBAR_CONFIG.ScanInterval or 0.7) * 2.5)) + math.random() * 0.1) -- sedikit acak supaya tidak "kejar-kejaran" dengan script lain -- OPTIMASI: setelah ~25 detik pemindaian diperlambat 2.5x (GetDescendants seluruh GUI game itu berat)
            rounds += 1
            if own.left and own.left.Parent and widget and widget.Parent == own.left and not own.scanning
                and not TopW.manual.on then
                own.scanning = true
                pcall(own.refresh)
                own.scanning = false
                pcall(placeOwn)
            end
        end
    end)
    task.spawn(function()
        while ScreenGui.Parent do
            -- mode manual selalu memakai topbar buatan sendiri; mode otomatis: TopbarStandard milik map, kalau tidak ada topbar buatan sendiri
            local h = (TopW.manual.on and ownHolder()) or findHolder() or ownHolder()
            if h == own.left then placeOwn() end
            if h then
                local okp = pcall(function() if widget.Parent ~= h then widget.Parent = h end end)
                if not okp then -- widget ikut hancur saat topbar dibangun ulang: buat lagi
                    pcall(function() widget:Destroy() end)
                    build()
                    pcall(function() widget.Parent = h end)
                end
                restyle(h)
                if h == own.left then
                    local bs = TopW.btnSize() or own.itemH
                    if bs and widget.Size.Y.Offset ~= bs then
                        widget.Size = UDim2.fromOffset(bs, bs)
                    end
                    if icon then icon.Position = UDim2.fromScale(0.5, 0.5) end
                end
                if not TopW.mode then
                    TopW.mode = true
                    ShowBtn.Visible = false
                end
            elseif TopW.mode then -- topbar hilang: kembali ke tombol melayang
                TopW.mode = false
                widget.Parent = nil
                if not Main.Visible then ShowBtn.Visible = true end
            end
            TopW.tick = (TopW.tick or 0) + 1
            local base = h and (h == own.left and 1 or 0.3) or 1
            task.wait(TopW.tick > 12 and base * 2.5 or base) -- 12 putaran pertama cepat, sesudahnya santai
        end
        widget:Destroy()
    end)
end

-- TOMBOL DI DALAM MENU ROBLOX: baris "Katalog" ditambahkan ke daftar menu bawaan Roblox (ikon hamburger).
-- Tombol luar (topbar / melayang) baru disembunyikan SETELAH baris menu itu berhasil terpasang, jadi kalau Roblox
-- mengubah menunya, tombol luar muncul lagi sendiri. Cadangan: ketik /katalog di chat untuk buka / tutup jendela.
UTIL.slice()
do
    local TopW = UTIL.topbar
    local MB = { enabled = true, verified = 0, seen = false }
    UTIL.menuBtn = MB
    MB.FILE = "INORHub/INORHub_MenuBtn.json"
    pcall(function()
        if isfile and readfile and isfile(MB.FILE) then
            local d = HttpService:JSONDecode(readfile(MB.FILE))
            if type(d) == "table" then
                if type(d.enabled) == "boolean" then MB.enabled = d.enabled end
                MB.verified = tonumber(d.verified) or 0
            end
        end
    end)
    function MB.save()
        pcall(function()
            if writefile then
                writefile(MB.FILE, HttpService:JSONEncode({ enabled = MB.enabled, verified = MB.verified }))
            end
        end)
    end
    -- tombol luar disembunyikan hanya kalau baris menu sudah pernah terpasang (sesi ini / dalam 14 hari terakhir)
    function MB.active()
        if not MB.enabled then return false end
        if MB.seen then return true end
        return MB.verified > 0 and (os.time() - MB.verified) < 14 * 86400
    end

    local function toggleMain()
        playClickSound()
        if Main.Visible then
            Main.Visible = false
        else
            Main.Visible = true
            local tgt = MainScale:GetAttribute("Target") or 1
            MainScale.Scale = tgt * 0.9
            TweenService:Create(MainScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Scale = tgt,
            }):Play()
        end
    end
    MB.toggle = toggleMain

    -- cadangan: ketik /katalog di chat
    pcall(function()
        track(Player.Chatted:Connect(function(msg)
            local m = (tostring(msg or ""):lower():gsub("%s+", ""))
            if m == "/katalog" or m == "!katalog" then toggleMain() end
        end))
    end)

    -- sembunyikan / tampilkan tombol luar
    local hid = false
    function MB.enforce()
        if MB.active() then
            hid = true
            local w = TopW and TopW.getWidget and TopW.getWidget()
            if w and w.Visible then w.Visible = false end
            if ShowBtn.Visible then ShowBtn.Visible = false end
        elseif hid then
            hid = false
            local w = TopW and TopW.getWidget and TopW.getWidget()
            if w then w.Visible = true end
            if not Main.Visible and not (TopW and TopW.mode) then ShowBtn.Visible = true end
        end
    end
    ShowBtn:GetPropertyChangedSignal("Visible"):Connect(function()
        if MB.active() and ShowBtn.Visible then ShowBtn.Visible = false end
    end)
    task.spawn(function()
        while ScreenGui.Parent do
            pcall(MB.enforce)
            task.wait(0.5)
        end
    end)

    -- ===== cari daftar menu bawaan Roblox & pasang baris =====
    local ENTRY_NAME = "INORHub_MenuEntry"
    local ENTRY_TEXT = "KatalogV5.0"
    local NATIVE = {}
    for _, s in ipairs({ "chat teman", "toko", "tampilan diri", "beralih avatar", "musik", "media", "laporkan",
        "chat with friends", "shop", "self view", "switch avatar", "music", "report" }) do
        NATIVE[s] = true
    end
    local function norm(s)
        return (tostring(s or ""):lower():gsub("^%s+", ""):gsub("%s+$", ""))
    end
    local function isTxt(d) return d:IsA("TextLabel") or d:IsA("TextButton") end
    local function hasNative(inst)
        if isTxt(inst) and NATIVE[norm(inst.Text)] then return true end
        for _, d in ipairs(inst:GetDescendants()) do
            if isTxt(d) and NATIVE[norm(d.Text)] then return true end
        end
        return false
    end
    local function coreApp()
        local ok, app = pcall(function() return game:GetService("CoreGui"):FindFirstChild("TopBarApp") end)
        return ok and app or nil
    end

    -- dari satu label menu bawaan -> (daftar menu, baris tempat label itu berada)
    local function menuFromLabel(d)
        local a = d
        for _ = 1, 8 do
            local par = a.Parent
            if not par then return end
            local lay = par:FindFirstChildOfClass("UIListLayout")
            if a:IsA("GuiObject") and lay and lay.FillDirection == Enum.FillDirection.Vertical then
                local n = 0
                for _, sib in ipairs(par:GetChildren()) do
                    if sib:IsA("GuiObject") and sib.Name ~= ENTRY_NAME and hasNative(sib) then n += 1 end
                end
                if n >= 2 then return par, a end
            end
            a = par
        end
    end

    -- ikon menu Roblox = huruf-simbol (font ikon): disembunyikan, diganti gambar logo tombol sebelumnya
    local function putIcon(host)
        pcall(function() host.TextTransparency = 1 end)
        local img = Instance.new("ImageLabel")
        img.Name = "INORHub_Icon"
        img.BackgroundTransparency = 1
        img.AnchorPoint = Vector2.new(0.5, 0.5)
        img.Position = UDim2.fromScale(0.5, 0.5)
        img.Size = UDim2.fromScale(0.9, 0.9)
        img.ScaleType = Enum.ScaleType.Fit
        img.Image = TOPBAR_CONFIG.toAssetUrl(TOPBAR_CONFIG.IconId)
        img.ImageColor3 = TOPBAR_CONFIG.IconColor
        img.ImageTransparency = TOPBAR_CONFIG.IconTransparency or 0
        img.ZIndex = host.ZIndex + 1
        img.Parent = host
        return img
    end

    local function inject(par, row)
        if par:FindFirstChild(ENTRY_NAME) then return true end
        local okC, c = pcall(function() return row:Clone() end)
        if not (okC and c) then return false end
        c.Name = ENTRY_NAME
        local oList, cList = row:GetDescendants(), c:GetDescendants()
        for _, d in ipairs(cList) do
            if d:IsA("LuaSourceContainer") then pcall(function() d:Destroy() end) end
        end
        -- teks: HANYA label judul yang diganti; huruf-simbol pendek di kolom ikon = ikon menu
        local titleSet, glyphIdx = false, nil
        for i, od in ipairs(oList) do
            if isTxt(od) and cList[i] then
                if NATIVE[norm(od.Text)] then
                    cList[i].Text = ENTRY_TEXT
                    titleSet = true
                elseif not glyphIdx and od.Text ~= "" and (utf8.len(od.Text) or 99) <= 2 then
                    glyphIdx = i
                end
            end
        end
        if not titleSet then return false end
        local glyphImg
        if glyphIdx then
            glyphImg = putIcon(cList[glyphIdx])
        else -- ikon berupa gambar
            for i, od in ipairs(oList) do
                if (od:IsA("ImageLabel") or od:IsA("ImageButton")) and od.Image ~= "" and cList[i] then
                    local s = od.AbsoluteSize
                    if (s.X == 0 and s.Y == 0) or (s.X <= 72 and s.Y <= 72) then
                        pcall(function()
                            cList[i].Image = TOPBAR_CONFIG.toAssetUrl(TOPBAR_CONFIG.IconId)
                            cList[i].ImageRectOffset = Vector2.new(0, 0)
                            cList[i].ImageRectSize = Vector2.new(0, 0)
                            cList[i].ImageColor3 = TOPBAR_CONFIG.IconColor
                            cList[i].ImageTransparency = 0
                        end)
                        break
                    end
                end
            end
        end
        -- menu Roblox muncul dengan animasi fade-in: salinan harus MENGIKUTI transparansi baris aslinya,
        -- kalau tidak, salinan yang dibuat saat masih transparan akan tetap kosong
        local applies = {}
        local function bind(od, dst, prop, dstProp)
            local function apply() pcall(function() dst[dstProp or prop] = od[prop] end) end
            apply()
            applies[#applies + 1] = apply
            pcall(function() od:GetPropertyChangedSignal(prop):Connect(apply) end)
        end
        pcall(function()
            bind(row, c, "BackgroundTransparency")
            for i, od in ipairs(oList) do
                local cd = cList[i]
                if cd and od:IsA("GuiObject") and i ~= glyphIdx then
                    bind(od, cd, "BackgroundTransparency")
                    if isTxt(od) then bind(od, cd, "TextTransparency") end
                    if od:IsA("ImageLabel") or od:IsA("ImageButton") then bind(od, cd, "ImageTransparency") end
                end
            end
            if glyphIdx and glyphImg then
                bind(oList[glyphIdx], glyphImg, "TextTransparency", "ImageTransparency")
                bind(oList[glyphIdx], cList[glyphIdx], "BackgroundTransparency")
            end
        end)
        for _, delay in ipairs({ 0.3, 0.8, 1.6 }) do -- jaga-jaga kalau ada perubahan yang terlewat
            task.delay(delay, function()
                if c.Parent then
                    for _, f in ipairs(applies) do f() end
                end
            end)
        end
        -- tempat: paling atas di daftar
        local minOrder = 0
        for _, sib in ipairs(par:GetChildren()) do
            if sib:IsA("GuiObject") and sib.LayoutOrder < minOrder then minOrder = sib.LayoutOrder end
        end
        c.LayoutOrder = minOrder - 1
        -- penangkap sentuhan (isi salinan tidak punya event bawaan)
        local hit = Instance.new("TextButton")
        hit.Name = "Hit"
        hit.BackgroundTransparency = 1
        hit.Text = ""
        hit.AutoButtonColor = false
        hit.Size = UDim2.fromScale(1, 1)
        hit.ZIndex = 999
        hit.Parent = c
        hit.Activated:Connect(toggleMain)
        c.Parent = par
        -- dianggap berhasil kalau baris benar-benar tampil (dicek tiap 0.15 detik, maks ~1.8 detik)
        task.spawn(function()
            for _ = 1, 12 do
                task.wait(0.15)
                if not c.Parent then return end
                if c.AbsoluteSize.X > 10 and c.AbsoluteSize.Y > 10 then
                    if not MB.seen then
                        MB.seen = true
                        MB.verified = os.time()
                        MB.save()
                        pcall(MB.enforce)
                    end
                    return
                end
            end
        end)
        return true
    end

    -- jalur cepat: dipanggil langsung saat sebuah label menu bawaan muncul (tanpa memindai seluruh GUI)
    local function tryLabel(d)
        if not MB.enabled or not isTxt(d) then return end
        if not NATIVE[norm(d.Text)] then return end
        if d:FindFirstAncestor(ENTRY_NAME) then return end
        local par, row = menuFromLabel(d)
        if par and not par:FindFirstChild(ENTRY_NAME) then pcall(inject, par, row) end
    end

    -- jalur cadangan (jarang): pindai semua label
    function MB.scan()
        local app = coreApp()
        if not app then return end
        for _, d in ipairs(app:GetDescendants()) do
            if isTxt(d) and NATIVE[norm(d.Text)] then
                tryLabel(d)
                break
            end
        end
    end

    function MB.removeEntries()
        local app = coreApp()
        if not app then return end
        for _, d in ipairs(app:GetDescendants()) do
            if d.Name == ENTRY_NAME then pcall(function() d:Destroy() end) end
        end
    end

    function MB.setEnabled(on)
        MB.enabled = on and true or false
        MB.save()
        if MB.enabled then
            task.spawn(MB.scan)
        else
            MB.removeEntries()
        end
        pcall(MB.enforce)
    end

    local hooked
    task.spawn(function()
        while ScreenGui.Parent do
            local app = coreApp()
            if app and app ~= hooked then
                hooked = app
                pcall(function()
                    track(app.DescendantAdded:Connect(function(d)
                        if not (MB.enabled and isTxt(d)) then return end
                        if NATIVE[norm(d.Text)] then
                            tryLabel(d)
                        else -- teks bisa diisi sesudah label dibuat
                            local c
                            c = d:GetPropertyChangedSignal("Text"):Connect(function()
                                if c then c:Disconnect() end
                                tryLabel(d)
                            end)
                        end
                    end))
                end)
            end
            if MB.enabled then pcall(MB.scan) end
            task.wait(5)
        end
    end)
end

-- SPLASH LOADING (transparan)
UTIL.slice()
task.spawn(function()
    local cfg = SPLASH_CONFIG
    if not cfg.Enabled then
        if not Main.Visible then ShowBtn.Visible = true end
        return
    end

    local function pickFont(name, fallback)
        local ok, f = pcall(function() return Enum.Font[name] end)
        if ok and f then return f end
        return fallback
    end
    local function alive() return ScreenGui.Parent ~= nil end

    local Splash = Instance.new("Frame")
    Splash.Name = "Splash"
    Splash.BackgroundTransparency = 1
    Splash.BorderSizePixel = 0
    Splash.Size = UDim2.new(1, 0, 1, 0)
    Splash.ZIndex = 100
    Splash.Active = false
    Splash.Parent = ScreenGui

    local ts, ss = cfg.TitleSize, cfg.SubtitleSize
    local titleY = -ss / 2 - 6
    local subY = titleY + ts / 2 + ss / 2 + 8
    local barY = subY + ss / 2 + 20

    local function buildLine(text, font, size, y, c1, c2, spacing)
        local row = Instance.new("Frame")
        row.AnchorPoint = Vector2.new(0.5, 0.5)
        row.Position = UDim2.new(0.5, 0, 0.5, y)
        row.Size = UDim2.new(0, 0, 0, size + 10)
        row.AutomaticSize = Enum.AutomaticSize.X
        row.BackgroundTransparency = 1
        row.ZIndex = 101
        row.Parent = Splash
        local ll = Instance.new("UIListLayout")
        ll.FillDirection = Enum.FillDirection.Horizontal
        ll.HorizontalAlignment = Enum.HorizontalAlignment.Center
        ll.VerticalAlignment = Enum.VerticalAlignment.Center
        ll.SortOrder = Enum.SortOrder.LayoutOrder
        ll.Padding = UDim.new(0, spacing)
        ll.Parent = row

        local letters = {}
        local n = utf8.len(text) or #text
        local i = 0
        for _, cp in utf8.codes(text) do
            i += 1
            local ch = utf8.char(cp)
            local col = c1:Lerp(c2, n > 1 and (i - 1) / (n - 1) or 0)
            local l = Instance.new("TextLabel")
            l.LayoutOrder = i
            l.BackgroundTransparency = 1
            l.Font = font
            l.Text = ch
            l.TextSize = size
            l.TextColor3 = col
            l.TextTransparency = 1
            l.ZIndex = 102
            if ch == " " then
                l.Size = UDim2.new(0, math.floor(size * 0.45), 1, 0)
            else
                l.AutomaticSize = Enum.AutomaticSize.X
                l.Size = UDim2.new(0, 0, 1, 0)
            end
            l.Parent = row
            local st = Instance.new("UIStroke")
            st.Color = col
            st.Thickness = 1.4
            st.Transparency = 1
            st.Parent = l
            local sc = Instance.new("UIScale")
            sc.Scale = 0.3
            sc.Parent = l
            letters[i] = { l = l, st = st, sc = sc, base = col }
        end
        return letters
    end

    local titleLetters = buildLine(cfg.Title, pickFont(cfg.TitleFont, Enum.Font.GothamBlack),
        ts, titleY, cfg.TitleColor1, cfg.TitleColor2, cfg.LetterSpacing)
    local subLetters = buildLine(cfg.Subtitle, pickFont(cfg.SubtitleFont, Enum.Font.GothamBold),
        ss, subY, cfg.SubtitleColor, cfg.SubtitleColor, 1)

    -- bar loading
    local barTrack, barFill
    if cfg.ShowBar then
        barTrack = Instance.new("Frame")
        barTrack.AnchorPoint = Vector2.new(0.5, 0.5)
        barTrack.Position = UDim2.new(0.5, 0, 0.5, barY)
        barTrack.Size = UDim2.new(0, cfg.BarWidth, 0, cfg.BarHeight)
        barTrack.BackgroundColor3 = Color3.new(1, 1, 1)
        barTrack.BackgroundTransparency = 1
        barTrack.BorderSizePixel = 0
        barTrack.ZIndex = 101
        barTrack.Parent = Splash
        local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1, 0); tc.Parent = barTrack
        barFill = Instance.new("Frame")
        barFill.Size = UDim2.new(0, 0, 1, 0)
        barFill.BackgroundColor3 = Color3.new(1, 1, 1)
        barFill.BackgroundTransparency = 1
        barFill.BorderSizePixel = 0
        barFill.ZIndex = 102
        barFill.Parent = barTrack
        local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = barFill
        local fg = Instance.new("UIGradient")
        fg.Color = ColorSequence.new(cfg.BarColor1, cfg.BarColor2)
        fg.Parent = barFill
    end

    local fadeIn = math.max(cfg.FadeIn, 0.05)
    local function revealLetters(letters, delay0, glowTr)
        for i, L in ipairs(letters) do
            task.delay(delay0 + (i - 1) * cfg.LetterDelay, function()
                if not alive() then return end
                TweenService:Create(L.l, TweenInfo.new(fadeIn * 0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    TextTransparency = 0,
                }):Play()
                TweenService:Create(L.st, TweenInfo.new(fadeIn, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Transparency = glowTr,
                }):Play()
                TweenService:Create(L.sc, TweenInfo.new(fadeIn, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Scale = 1,
                }):Play()
            end)
        end
    end
    revealLetters(titleLetters, 0, cfg.GlowTransparency)
    local titleDone = (#titleLetters - 1) * cfg.LetterDelay + fadeIn
    revealLetters(subLetters, titleDone * 0.6, math.min(cfg.GlowTransparency + 0.25, 1))
    if barTrack then
        TweenService:Create(barTrack, TweenInfo.new(fadeIn), { BackgroundTransparency = 0.8 }):Play()
        TweenService:Create(barFill, TweenInfo.new(fadeIn), { BackgroundTransparency = 0 }):Play()
    end

    -- bar mengisi + kilau menyapu huruf judul
    local finished = false
    task.wait(0.3)
    if not alive() then return end
    if barFill then
        TweenService:Create(barFill, TweenInfo.new(cfg.Duration, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut), {
            Size = UDim2.new(1, 0, 1, 0),
        }):Play()
    end
    task.spawn(function()
        task.wait(titleDone * 0.8)
        while alive() and not finished do
            for _, L in ipairs(titleLetters) do
                if finished or not alive() then break end
                TweenService:Create(L.l, TweenInfo.new(0.16), { TextColor3 = cfg.ShimmerColor }):Play()
                TweenService:Create(L.sc, TweenInfo.new(0.16), { Scale = 1.12 }):Play()
                task.delay(0.16, function()
                    TweenService:Create(L.l, TweenInfo.new(0.3), { TextColor3 = L.base }):Play()
                    TweenService:Create(L.sc, TweenInfo.new(0.3), { Scale = 1 }):Play()
                end)
                task.wait(0.045)
            end
            task.wait(0.35)
        end
    end)
    task.wait(cfg.Duration)
    finished = true
    if not alive() then return end

    -- menghilang
    local to = TweenInfo.new(math.max(cfg.FadeOut, 0.05), Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    for _, set in ipairs({ titleLetters, subLetters }) do
        for _, L in ipairs(set) do
            TweenService:Create(L.l, to, { TextTransparency = 1 }):Play()
            TweenService:Create(L.st, to, { Transparency = 1 }):Play()
            TweenService:Create(L.sc, to, { Scale = 0.85 }):Play()
        end
    end
    if barTrack then
        TweenService:Create(barTrack, to, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(barFill, to, { BackgroundTransparency = 1 }):Play()
    end
    task.wait(cfg.FadeOut + 0.05)
    if not alive() then return end
    Splash:Destroy()

    if not Main.Visible then ShowBtn.Visible = true end
end)

-- Footer
UTIL.slice()
local Foot = label(Main, "tt : indr.ra_", 10, C.sub, Enum.TextXAlignment.Center)
Foot.Font = Enum.Font.GothamMedium
Foot.Size = UDim2.new(1, 0, 0, 18)
Foot.Position = UDim2.new(0, 0, 1, -22)

-- Tab bar: 4 tab dalam 1 baris. Nomor tab = nomor halaman asli (4 AVATAR, 5 CLOTHES, 6 EMOTE, 7 MISC)
local TAB_ORDER, TAB_NAMES, TAB_SLOT = {}, {}, {}
do
    local TAB_KEYS = { AVATAR = 4, CLOTHES = 5, EMOTE = 6, MISC = 7 }
    UTIL.tabKeyOf = { [4] = "AVATAR", [5] = "CLOTHES", [6] = "EMOTE", [7] = "MISC" }
    local seen = {}
    for _, key in ipairs(TAB_CONFIG.Order or {}) do
        local n = TAB_KEYS[string.upper(tostring(key))]
        if n and not seen[n] then
            seen[n] = true
            TAB_ORDER[#TAB_ORDER + 1] = n
        end
    end
    if #TAB_ORDER == 0 then TAB_ORDER = { 5, 6, 4, 7 } end -- konfigurasi kosong / salah -> urutan bawaan
    for key, n in pairs(TAB_KEYS) do
        local nm = TAB_CONFIG.Names and TAB_CONFIG.Names[key]
        TAB_NAMES[n] = (type(nm) == "string" and nm ~= "") and nm or key
    end
    for slot, n in ipairs(TAB_ORDER) do TAB_SLOT[n] = slot end
    local d = TAB_KEYS[string.upper(tostring(TAB_CONFIG.Default or "CLOTHES"))]
    if not (d and TAB_SLOT[d]) then d = TAB_ORDER[1] end
    UTIL.defaultTab = d -- tab yang terbuka pertama kali
end
local tabButtons, pages = {}, {}

UTIL.slice()
local function tabRect(n) -- posisi & ukuran tab nomor n di dalam dock
    local slot, cnt = TAB_SLOT[n] or 1, #TAB_ORDER
    return UDim2.new((slot - 1) / cnt, 3, 0, 4), UDim2.new(1 / cnt, -6, 1, -8)
end

local TabBar = new("Frame", {
    Size = UDim2.new(1, -20, 0, 48), Position = UDim2.new(0, 10, 1, -72),
    BackgroundColor3 = C.panel, BorderSizePixel = 0,
}, Main)
round(TabBar, 18)

local TabIndicator = new("Frame", {
    BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
}, TabBar)
TabIndicator.Position, TabIndicator.Size = tabRect(UTIL.defaultTab)
round(TabIndicator, 14)

local function selectTab(n)
    UTIL.currentTab = n
    for i, b in pairs(tabButtons) do
        local active = (i == n)
        local col = active and C.bg or C.text
        UTIL.iconColor(b:FindFirstChild("Icon"), col)
        local cap = b:FindFirstChild("Cap")
        if cap then cap.TextColor3 = col end
        if pages[i] then pages[i].Visible = active end
    end
    local pos, size = tabRect(n)
    TweenService:Create(TabIndicator, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = pos, Size = size,
    }):Play()
    if UTIL.onTab then pcall(UTIL.onTab, n) end -- tab CLOTHES membuka jendela katalog
end

UTIL.slice()
UTIL.hooks.tab = function() selectTab(UTIL.currentTab or UTIL.defaultTab) end

for _, n in ipairs(TAB_ORDER) do
    local b = new("TextButton", {
        Text = "", BackgroundTransparency = 1, AutoButtonColor = false, ZIndex = 2, BorderSizePixel = 0,
    }, TabBar)
    b.Position, b.Size = tabRect(n)
    tabButtons[n] = b
    local ic = UTIL.icon(b, ({ [4] = "user", [5] = "shirt", [6] = "face", [7] = "gear" })[n], 17, C.text)
    if ic then ic.Position = UDim2.new(0.5, 0, 0, 14) end
    local cap = label(b, TAB_NAMES[n], 8, C.text, Enum.TextXAlignment.Center)
    cap.Name = "Cap"
    cap.Size = UDim2.new(1, 0, 0, 11)
    cap.Position = UDim2.new(0, 0, 1, -13)
    cap.ZIndex = 3
    b.MouseButton1Click:Connect(function()
        playClickSound()
        selectTab(n)
    end)
end

local PAGE_Y, PAGE_H = 56, H - 56 - 78

-- STATE

local function isAlive(h)
    return h.Health > 0 or h:GetState() ~= Enum.HumanoidStateType.Dead
end

local function getChar()
    local c = UTIL.char()
    if not c then return end
    local h = c:FindFirstChildOfClass("Humanoid")
    local r = c:FindFirstChild("HumanoidRootPart")
    if h and r and isAlive(h) then return c, h, r end
end

UTIL.slice()
local function numberBox(parent, pos, size, initial, onChange, getCurrent)
    local box = new("TextBox", {
        Position = pos, Size = size, Text = tostring(initial), PlaceholderText = "10",
        BackgroundColor3 = C.panel2, TextColor3 = C.text, Font = Enum.Font.GothamBold,
        TextSize = 13, ClearTextOnFocus = false, BorderSizePixel = 0,
    }, parent)
    round(box, 8)
    outline(box, C.accent, 0.6)
    box.FocusLost:Connect(function()
        local n = tonumber(box.Text)
        if n and n > 0 then onChange(n) end
        if not (n and n > 0) then
            box.Text = tostring(getCurrent and getCurrent() or initial)
        end
    end)
    return box
end

-- VARIABEL LINTAS-BAGIAN
local flash, createToggle, PagePlayer
local fcOn, stopFreecam

local UIK = { groups = setmetatable({}, { __mode = "k" }), moved = setmetatable({}, { __mode = "k" }) }

function UIK.group(page, title, order, open, sub)
    open = open and true or false
    local list = UIK.groups[page]
    if not list then
        list = {}
        UIK.groups[page] = list
        UIK.moved[page] = 0
        page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            UIK.moved[page] = os.clock()
        end)
    end

    local box = new("Frame", {
        Name = "Grp_" .. title, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = order,
    }, page)
    box:SetAttribute("UIKGroup", true)
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, box)

    local H = sub and 46 or 38
    local head = new("TextButton", {
        Name = "Head", Size = UDim2.new(1, 0, 0, H), LayoutOrder = 0, Text = "",
        BackgroundColor3 = C.panel, BorderSizePixel = 0, AutoButtonColor = false,
    }, box)
    round(head, 13)
    UTIL.glass(head, { alpha = 0.16, radius = UDim.new(0, 13), rim = false })
    local hs = outline(head, Color3.new(1, 1, 1), 0.92)
    local hsg = new("UIGradient", { Color = accentSeq(), Enabled = false }, hs)

    -- batang warna di kiri
    local bar = new("Frame", {
        Size = UDim2.new(0, 4, 0, H - 22), Position = UDim2.new(0, 10, 0.5, -(H - 22) / 2),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    }, head)
    round(bar, 2)
    new("UIGradient", { Color = accentSeq(), Rotation = 90 }, bar)

    local t = label(head, title, 12, C.text)
    t.Name = "Title"
    t.Size = UDim2.new(1, -118, 0, sub and 18 or H)
    t.Position = UDim2.new(0, 24, 0, sub and 7 or 0)
    t.TextTruncate = Enum.TextTruncate.AtEnd

    if sub then
        local st = label(head, sub, 9, C.sub)
        st.Font = Enum.Font.GothamMedium
        st.Size = UDim2.new(1, -118, 0, 14)
        st.Position = UDim2.new(0, 24, 0, 25)
        st.TextTruncate = Enum.TextTruncate.AtEnd
    end

    -- lencana jumlah fitur yang sedang menyala
    local pill = new("Frame", {
        Size = UDim2.new(0, 42, 0, 16), Position = UDim2.new(1, -88, 0.5, -8),
        BackgroundColor3 = C.on, BorderSizePixel = 0, Visible = false,
    }, head)
    round(pill, 8)
    local pillLbl = label(pill, "1 ON", 9, UTIL.onColor(C.on), Enum.TextXAlignment.Center)
    pillLbl.Size = UDim2.new(1, 0, 1, 0)

    local badge = new("Frame", {
        Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(1, -38, 0.5, -13),
        BackgroundColor3 = C.panel2, BorderSizePixel = 0,
    }, head)
    round(badge, 13)
    local sym = UTIL.icon(badge, "chevron", 14, C.sub, 2.7)

    local body = new("Frame", {
        Name = "Body", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = 1, Visible = open,
    }, box)
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, body)

    local grp = { box = box, body = body, head = head, title = t, open = open, pill = pill, pillLbl = pillLbl }
    function grp.set(v)
        if grp.flat then return end -- grup yang jadi sub-tab selalu terbuka
        grp.open = v
        body.Visible = v
        TweenService:Create(sym, TweenInfo.new(0.15), { Rotation = v and 180 or 0 }):Play()
        UTIL.iconColor(sym, v and UTIL.onColor(C.accent) or C.sub)
        TweenService:Create(head, TweenInfo.new(0.15), { BackgroundColor3 = v and C.panel2 or C.panel }):Play()
        TweenService:Create(badge, TweenInfo.new(0.15), { BackgroundColor3 = v and C.accent or C.panel2 }):Play()
        hsg.Enabled = v
        hs.Transparency = v and 0 or 0.92
        hs.Thickness = v and 1.6 or 1
    end
    grp.set(open)
    list[#list + 1] = grp

    head.MouseButton1Click:Connect(function()
        if os.clock() - (UIK.moved[page] or 0) < 0.12 then return end
        playClickSound()
        local v = not grp.open
        if v then
            for _, g in ipairs(list) do
                if g ~= grp and g.open then g.set(false) end
            end
        end
        grp.set(v)
        if v then
            task.defer(function()
                RunService.Heartbeat:Wait()
                pcall(function()
                    if not (page.Parent and head.Parent) then return end
                    local sc = MainScale.Scale
                    if sc <= 0 then sc = 1 end
                    local y = (head.AbsolutePosition.Y - page.AbsolutePosition.Y) / sc + page.CanvasPosition.Y
                    page.CanvasPosition = Vector2.new(0, math.max(0, y - 2))
                end)
            end)
        end
    end)

    if not UIK.loop then
        UIK.loop = true
        task.spawn(function()
            while ScreenGui.Parent do
                task.wait(1.2)
                for pg, lst in pairs(UIK.groups) do
                    if pg.Visible then
                        for _, g in ipairs(lst) do
                            local n = 0
                            for _, c in ipairs(g.body:GetChildren()) do
                                if c:GetAttribute("On") then
                                    n += 1
                                elseif c.Name == "Pair" then
                                    for _, cc in ipairs(c:GetChildren()) do
                                        if cc:GetAttribute("On") then n += 1 end
                                    end
                                end
                            end
                            g.pill.Visible = n > 0
                            if n > 0 then g.pillLbl.Text = n .. " ON" end
                        end
                    end
                end
            end
        end)
    end
    return grp
end

UTIL.slice()
task.wait()
function UIK.adopt(page, body, lo, hi)
    local items = {}
    for idx, ch in ipairs(page:GetChildren()) do
        if ch:IsA("GuiObject") and not ch:GetAttribute("UIKGroup")
            and ch.LayoutOrder >= lo and ch.LayoutOrder <= hi then
            items[#items + 1] = { ch = ch, idx = idx }
        end
    end
    table.sort(items, function(a, b)
        if a.ch.LayoutOrder ~= b.ch.LayoutOrder then return a.ch.LayoutOrder < b.ch.LayoutOrder end
        return a.idx < b.idx
    end)
    local n = body:GetAttribute("n") or 0
    for _, it in ipairs(items) do
        n += 1
        it.ch.LayoutOrder = n * 10
        it.ch.Parent = body
    end
    body:SetAttribute("n", n)
end

function UIK.hide(page, order)
    for _, ch in ipairs(page:GetChildren()) do
        if ch:IsA("TextLabel") and ch.LayoutOrder == order then ch:Destroy() end
    end
end

-- SUB-TAB: hanya isi sub-tab terpilih yang tampil. defs = { { name, group | orders = {lo, hi}, dropLabel } }
local SUB_H, SUB_GAP = 28, 6
UTIL.slice()
UIK.bars, UIK.subSel = {}, {}

function UIK.subtabs(page, defs)
    local tabKey
    for num, pg in pairs(pages) do
        if pg == page then tabKey = UTIL.tabKeyOf[num] end
    end
    local wantOrder = tabKey and TAB_CONFIG.SubTabs and TAB_CONFIG.SubTabs[tabKey]
    if type(wantOrder) == "table" and #wantOrder > 0 then
        local byName, ordered = {}, {}
        for _, d in ipairs(defs) do byName[string.upper(d.name)] = d end
        for _, nm in ipairs(wantOrder) do
            local key = string.upper(tostring(nm))
            if byName[key] then
                ordered[#ordered + 1] = byName[key]
                byName[key] = nil
            end
        end
        for _, d in ipairs(defs) do -- yang tidak disebut ditaruh di belakang
            if byName[string.upper(d.name)] then ordered[#ordered + 1] = d end
        end
        defs = ordered
    end
    local renames = tabKey and TAB_CONFIG.SubNames and TAB_CONFIG.SubNames[tabKey]
    for _, d in ipairs(defs) do
        local nn = type(renames) == "table" and renames[d.name]
        d.label = (type(nn) == "string" and nn ~= "") and nn or d.name
    end
    local n = #defs
    local panels, assigned = {}, {}
    for _, d in ipairs(defs) do
        if d.group then assigned[d.group.box] = true end
    end
    for i, d in ipairs(defs) do
        local panel
        if d.group then
            local g = d.group
            g.flat = true
            g.head.Visible = false
            g.body.Visible = true
            panel = g.box
        else
            panel = new("Frame", {
                Name = "Sub_" .. d.name, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = i, Visible = false,
            }, page)
            new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, panel)
            assigned[panel] = true
            local lo, hi = d.orders[1], d.orders[2]
            local take, first = {}, nil
            for _, ch in ipairs(page:GetChildren()) do
                if ch:IsA("GuiObject") and not assigned[ch] and ch.LayoutOrder >= lo and ch.LayoutOrder <= hi then
                    take[#take + 1] = ch
                end
            end
            for _, ch in ipairs(take) do
                assigned[ch] = true
                ch.Parent = panel
                if d.dropLabel and ch:IsA("TextLabel") and (not first or ch.LayoutOrder < first.LayoutOrder) then
                    first = ch
                end
            end
            if first then first.Visible = false end
        end
        panels[i] = panel
    end

    local bar = new("Frame", {
        Name = "SubBar", Size = UDim2.new(1, -20, 0, SUB_H), Position = UDim2.new(0, 10, 0, PAGE_Y),
        BackgroundTransparency = 1, BorderSizePixel = 0, Visible = page.Visible,
    }, Main)
    -- warna kartu: { latar, garis, ikon }
    local tones = {
        { Color3.fromRGB(58, 47, 107), Color3.fromRGB(167, 139, 250), Color3.fromRGB(196, 181, 253) },
        { Color3.fromRGB(29, 74, 92), Color3.fromRGB(56, 189, 248), Color3.fromRGB(125, 211, 252) },
        { Color3.fromRGB(90, 41, 72), Color3.fromRGB(244, 114, 182), Color3.fromRGB(249, 168, 212) },
        { Color3.fromRGB(77, 64, 32), Color3.fromRGB(250, 204, 21), Color3.fromRGB(253, 224, 71) },
    }
    local icons = {
        AVATAR = "user", PLAYER = "search", JUMP = "chevron", TITLE = "star",
        EMOTE = "face", ANIMASI = "refresh", KONTROL = "gear", CUSTOM = "plus",
        KAMERA = "search", SERVER = "refresh", TAMPILAN = "glasses", TOMBOL = "plus",
    }

    local sel = math.clamp(UIK.subSel[page] or 1, 1, n)
    local btns = {}
    local function paint()
        for j, b in ipairs(btns) do
            local t = tones[(j - 1) % #tones + 1]
            local on = (j == sel)
            b.BackgroundColor3 = on and t[2] or t[1]
            local col = on and C.bg or t[3]
            UTIL.iconColor(b:FindFirstChild("Icon"), col)
            local cap = b:FindFirstChild("Cap")
            if cap then cap.TextColor3 = on and C.bg or C.text end
        end
    end
    local function pick(i)
        sel = i
        UIK.subSel[page] = i
        for j, p in ipairs(panels) do p.Visible = (j == i) end
        paint()
        page.CanvasPosition = Vector2.new(0, 0)
    end
    for i, d in ipairs(defs) do
        local b = new("TextButton", {
            Text = "", AutoButtonColor = false, BorderSizePixel = 0,
            Position = UDim2.new((i - 1) / n, 3, 0, 0), Size = UDim2.new(1 / n, -6, 1, 0),
        }, bar)
        round(b, 10)
        outline(b, tones[(i - 1) % #tones + 1][2], 0.45)
        -- teks lalu ikon kecil, sejajar di tengah
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 3),
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
        }, b)
        local cap = label(b, d.label or d.name, 9, C.text, Enum.TextXAlignment.Center)
        cap.Name = "Cap"
        cap.Size = UDim2.new(0, 0, 1, 0)
        cap.AutomaticSize = Enum.AutomaticSize.X
        cap.LayoutOrder = 1
        local ic = UTIL.icon(b, icons[string.upper(d.name)] or "star", 11, C.text)
        if ic then ic.LayoutOrder = 2 end
        b.MouseButton1Click:Connect(function()
            if sel == i then return end
            playClickSound()
            pick(i)
        end)
        btns[i] = b
    end

    local off = SUB_H + SUB_GAP
    page:SetAttribute("SubOff", off)
    page.Position = UDim2.new(page.Position.X.Scale, page.Position.X.Offset, 0, PAGE_Y + off)
    page.Size = UDim2.new(page.Size.X.Scale, page.Size.X.Offset, 0, PAGE_H - off)
    page:GetPropertyChangedSignal("Visible"):Connect(function() bar.Visible = page.Visible end)

    UIK.bars[#UIK.bars + 1] = paint
    if not UIK.barHook then
        UIK.barHook = true
        local prev = UTIL.hooks.tab
        UTIL.hooks.tab = function()
            if prev then prev() end
            for _, f in ipairs(UIK.bars) do pcall(f) end
        end
    end

    pick(sel)
    return bar
end

UTIL.slice()
local function restoreControls(hard)
    if fcOn then return false end
    pcall(function()
        local ps = Player:FindFirstChild("PlayerScripts")
        local pm = ps and ps:FindFirstChild("PlayerModule")
        if pm then
            local ctrl = require(pm):GetControls()
            if hard then ctrl:Disable() task.wait(0.1) end
            if not fcOn then ctrl:Enable() end
        end
    end)
    pcall(function()
        local pg = Player:FindFirstChild("PlayerGui")
        local tg = pg and pg:FindFirstChild("TouchGui")
        if tg then
            tg.Enabled = true
            local f = tg:FindFirstChild("TouchControlFrame")
            if f then f.Visible = true end
        end
    end)
    return true
end

task.wait()
-- HELPER BERSAMA (toggle, flash)

function flash(btn, text, color, secs, restoreText, restoreColor)
    btn.Text = text
    btn.BackgroundColor3 = color
    pcall(function() btn.TextColor3 = UTIL.onColor(color) end)
    task.delay(secs, function()
        if btn.Parent then
            btn.Text = restoreText
            btn.BackgroundColor3 = restoreColor
            pcall(function() btn.TextColor3 = UTIL.onColor(restoreColor) end)
        end
    end)
end

UTIL.slice()
local scrollMovedAt = setmetatable({}, { __mode = "k" })
local function watchScroll(sf)
    if sf and scrollMovedAt[sf] == nil then
        scrollMovedAt[sf] = 0
        sf:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            scrollMovedAt[sf] = os.clock()
        end)
    end
end

function createToggle(text, order, onChange, parent, opt)
    local bw = opt and opt.box and (opt.boxWidth or 54) or nil
    local row = new("Frame", {
        Name = "Tgl_" .. text, Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.panel,
        BorderSizePixel = 0, LayoutOrder = order,
    }, parent)
    round(row, 12)
    outline(row, Color3.new(1, 1, 1), 0.92)
    local l = label(row, text, 12, C.text)
    l.Name = "Lbl"
    l.Size = UDim2.new(1, -66, 1, 0)
    l.Position = UDim2.new(0, 14, 0, 0)
    l.TextTruncate = Enum.TextTruncate.AtEnd

    local sw = new("Frame", {
        Name = "Sw", Size = UDim2.new(0, 40, 0, 22), Position = UDim2.new(1, -54, 0.5, -11),
        BackgroundColor3 = C.off, BorderSizePixel = 0,
    }, row)
    round(sw, 11)
    UTIL.glass(sw, { alpha = 0.14 })
    local knob = new("Frame", {
        Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(0, 2, 0.5, -9),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    }, sw)
    round(knob, 9)
    outline(knob, Color3.fromRGB(150, 165, 225), 0.45)
    local hit = new("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "",
    }, row)

    if bw then
        l.Size = UDim2.new(1, -(14 + 62 + bw + 6 + 64 + 6), 1, 0)
        local cap = label(row, opt.caption or "", 9, C.sub, Enum.TextXAlignment.Right)
        cap.Size = UDim2.new(0, 64, 1, 0)
        cap.Position = UDim2.new(1, -(62 + bw + 6 + 64), 0, 0)
        cap.ZIndex = 3
        local box = numberBox(row, UDim2.new(1, -(62 + bw), 0.5, -12), UDim2.new(0, bw, 0, 24),
            opt.box.value, opt.box.onChange, opt.box.get)
        box.TextSize = 12
        box.ZIndex = 3
    end

    local state = false
    local function set(v)
        state = v
        row:SetAttribute("On", v)
        TweenService:Create(sw, TweenInfo.new(0.2), { BackgroundColor3 = v and C.accent or C.off }):Play()
        TweenService:Create(knob, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = v and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9),
        }):Play()
    end
    local pressInput, pressPos, pressCanvas, pressScroller, pressPhantom
    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            pressInput, pressPos = input, input.Position
            pressScroller = row:FindFirstAncestorOfClass("ScrollingFrame")
            watchScroll(pressScroller)
            pressCanvas = pressScroller and pressScroller.CanvasPosition or Vector2.zero
            pressPhantom = pressScroller ~= nil and (os.clock() - (scrollMovedAt[pressScroller] or 0)) < 0.15
        end
    end)
    hit.MouseButton1Click:Connect(function()
        if pressInput then
            local drift = (pressInput.Position - pressPos).Magnitude
            local scrolled = pressScroller and (pressScroller.CanvasPosition - pressCanvas).Magnitude or 0
            local phantom = pressPhantom
            pressInput, pressPhantom = nil, false
            if phantom or drift > 12 or scrolled > 3 then return end
        end
        playClickSound()
        local nv = not state
        set(nv)
        onChange(nv)
    end)
    return set
end

UTIL.slice()
task.wait()
-- PAGE 3: PLAYER
do
PagePlayer = new("ScrollingFrame", { -- tidak jadi tab sendiri: isinya digabung ke tab AVATAR
    Size = UDim2.new(1, -16, 0, PAGE_H), Position = UDim2.new(0, 8, 0, PAGE_Y),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.accent, CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
}, Main)
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, PagePlayer)
new("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, PagePlayer)

-- FREE CAM (kontrol layar sentuh)
local freecamSpeed = 50
fcOn = false
local fcGui, fcPos, fcYaw, fcPitch, fcControls, fcWasAnchored
local fcControlsGroup, fcExitBtn, fcHideBtn
local fcJoy, fcVertical = Vector2.zero, 0
local fcConns = {}
local setFreecamToggle

local StarterGui = game:GetService("StarterGui")
local uiHidden = false
local prevMainVisible, prevShowVisible = true, false
local coreStates = {}

local function setCoreHidden(hide)
    if hide then
        table.clear(coreStates)
        for _, t in ipairs(Enum.CoreGuiType:GetEnumItems()) do
            if t ~= Enum.CoreGuiType.All then
                local ok, v = pcall(function() return StarterGui:GetCoreGuiEnabled(t) end)
                if ok then coreStates[t] = v end
            end
        end
        pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
    else
        for t, v in pairs(coreStates) do
            pcall(function() StarterGui:SetCoreGuiEnabled(t, v) end)
        end
        table.clear(coreStates)
    end
end

UTIL.slice()
local function setUiHidden(hide)
    if hide == uiHidden then return end
    uiHidden = hide
    if UTIL.topbar and UTIL.topbar.widget then UTIL.topbar.widget.Visible = not hide end
    if hide then
        prevMainVisible, prevShowVisible = Main.Visible, ShowBtn.Visible
        Main.Visible = false
        ShowBtn.Visible = false
        if fcControlsGroup then
            TweenService:Create(fcControlsGroup, TweenInfo.new(0.2), { GroupTransparency = 1 }):Play()
        end
        if fcExitBtn then fcExitBtn.Visible = false end
        if fcHideBtn then
            fcHideBtn.BackgroundTransparency = 0.8
            fcHideBtn.TextTransparency = 0.6
        end
        setCoreHidden(true)
    else
        Main.Visible = prevMainVisible
        ShowBtn.Visible = prevShowVisible
        if fcControlsGroup then
            TweenService:Create(fcControlsGroup, TweenInfo.new(0.2), { GroupTransparency = 0 }):Play()
        end
        if fcExitBtn then fcExitBtn.Visible = true end
        if fcHideBtn then
            fcHideBtn.BackgroundTransparency = 0.15
            fcHideBtn.TextTransparency = 0
        end
        setCoreHidden(false)
    end
end

UTIL.slice()
task.wait()
function stopFreecam()
    if not fcOn then return end
    fcOn = false
    setUiHidden(false) -- pastikan UI utama kembali muncul
    pcall(function() RunService:UnbindFromRenderStep("InorFreecam") end)
    for _, c in ipairs(fcConns) do c:Disconnect() end
    table.clear(fcConns)
    if fcGui then fcGui:Destroy() fcGui = nil end
    fcControlsGroup, fcExitBtn, fcHideBtn = nil, nil, nil
    fcJoy, fcVertical = Vector2.zero, 0

    local cam = Workspace.CurrentCamera
    cam.CameraType = Enum.CameraType.Custom
    local char = UTIL.char()
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hum then cam.CameraSubject = hum end
        if hrp then hrp.Anchored = fcWasAnchored or false end
    end
    if fcControls then pcall(function() fcControls:Enable() end) end
    if setFreecamToggle then setFreecamToggle(false) end
    task.delay(0.3, restoreControls)
    task.delay(1.2, restoreControls)
end

local function startFreecam()
    if fcOn then return end
    local cam = Workspace.CurrentCamera
    local char = UTIL.char()
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    fcOn = true

    local rx, ry = cam.CFrame:ToOrientation()
    fcPitch, fcYaw, fcPos = rx, ry, cam.CFrame.Position

    local okC, controls = pcall(function()
        return require(Player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 3)):GetControls()
    end)
    fcControls = okC and controls or nil
    if fcControls then pcall(function() fcControls:Disable() end) end

    -- karakter diam di tempat selama free cam
    if hrp then
        fcWasAnchored = hrp.Anchored
        hrp.Anchored = true
    end
    cam.CameraType = Enum.CameraType.Scriptable

    -- UI free cam
    fcGui = new("ScreenGui", {
        Name = "INORHub_FreeCam", ResetOnSpawn = false, DisplayOrder = -1,
        IgnoreGuiInset = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, GuiParent)

    local look = new("Frame", {
        Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.new(0.4, 0, 0, 0),
        BackgroundTransparency = 1, Active = true,
    }, fcGui)

    fcControlsGroup = new("CanvasGroup", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        GroupTransparency = 0, Active = false,
    }, fcGui)

    -- joystick kiri
    local base = new("Frame", {
        Size = UDim2.new(0, 130, 0, 130), Position = UDim2.new(0, 30, 1, -170),
        BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.85, Active = true,
    }, fcControlsGroup)
    round(base, 65)
    outline(base, C.accent, 0.3)
    local knob = new("Frame", {
        Size = UDim2.new(0, 52, 0, 52), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = C.accent,
        BackgroundTransparency = 0.2,
    }, base)
    round(knob, 26)

    local joyTouch, lookTouch, lookLast

    local function isPress(i)
        return i.UserInputType == Enum.UserInputType.Touch
            or i.UserInputType == Enum.UserInputType.MouseButton1
    end

    local function updateJoy(input)
        local center = base.AbsolutePosition + base.AbsoluteSize / 2
        local radius = base.AbsoluteSize.X / 2
        local d = (Vector2.new(input.Position.X, input.Position.Y) - center) / radius
        if d.Magnitude > 1 then d = d.Unit end
        fcJoy = Vector2.new(d.X, -d.Y)
        knob.Position = UDim2.new(0.5, d.X * radius * 0.7, 0.5, d.Y * radius * 0.7)
    end

    table.insert(fcConns, base.InputBegan:Connect(function(input)
        if isPress(input) then
            joyTouch = input
            updateJoy(input)
        end
    end))
    table.insert(fcConns, look.InputBegan:Connect(function(input)
        if isPress(input) then
            lookTouch = input
            lookLast = Vector2.new(input.Position.X, input.Position.Y)
        end
    end))
    table.insert(fcConns, UIS.InputChanged:Connect(function(input)
        if input == joyTouch then
            updateJoy(input)
        elseif input == lookTouch and input.UserInputType == Enum.UserInputType.Touch then
            local p = Vector2.new(input.Position.X, input.Position.Y)
            local d = p - lookLast
            lookLast = p
            fcYaw -= d.X * 0.006
            fcPitch = math.clamp(fcPitch - d.Y * 0.006, -1.5, 1.5)
        elseif input.UserInputType == Enum.UserInputType.MouseMovement
            and lookTouch and lookTouch.UserInputType == Enum.UserInputType.MouseButton1 then
            fcYaw -= input.Delta.X * 0.006
            fcPitch = math.clamp(fcPitch - input.Delta.Y * 0.006, -1.5, 1.5)
        end
    end))
    table.insert(fcConns, UIS.InputEnded:Connect(function(input)
        if input == joyTouch then
            joyTouch = nil
            fcJoy = Vector2.zero
            knob.Position = UDim2.fromScale(0.5, 0.5)
        elseif input == lookTouch then
            lookTouch = nil
        end
    end))

    -- tombol naik / turun (tahan)
    local function holdButton(text, pos, dir)
        local b = new("TextButton", {
            Text = text, Size = UDim2.new(0, 60, 0, 60), Position = pos,
            BackgroundColor3 = C.panel, BackgroundTransparency = 0.2,
            TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 22,
            AutoButtonColor = true, BorderSizePixel = 0,
        }, fcControlsGroup)
        round(b, 30)
        outline(b, C.accent, 0.3)
        table.insert(fcConns, b.InputBegan:Connect(function(i)
            if isPress(i) then
                fcVertical = dir
                playClickSound()
            end
        end))
        table.insert(fcConns, b.InputEnded:Connect(function(i)
            if isPress(i) and fcVertical == dir then fcVertical = 0 end
        end))
    end
    holdButton("▲", UDim2.new(1, -90, 1, -240), 1)
    holdButton("▼", UDim2.new(1, -90, 1, -165), -1)

    -- tombol keluar
    local exitBtn = button(fcGui, "KELUAR FREE CAM", C.accent2, UDim2.new(0.5, -75, 0, 8), UDim2.new(0, 150, 0, 30))
    exitBtn.TextSize = 11
    fcExitBtn = exitBtn
    table.insert(fcConns, exitBtn.MouseButton1Click:Connect(stopFreecam))

    -- tombol hide / unhide UI utama
    local hideUiBtn = button(fcGui, "HIDE UI", C.panel, UDim2.new(0.5, 83, 0, 8), UDim2.new(0, 90, 0, 30))
    hideUiBtn.TextSize = 11
    hideUiBtn.BackgroundTransparency = 0.15
    fcHideBtn = hideUiBtn
    outline(hideUiBtn, C.accent, 0.4)
    table.insert(fcConns, hideUiBtn.MouseButton1Click:Connect(function()
        setUiHidden(not uiHidden)
        hideUiBtn.Text = uiHidden and "SHOW UI" or "HIDE UI"
    end))

    -- loop kamera
    RunService:BindToRenderStep("InorFreecam", Enum.RenderPriority.Camera.Value + 1, function(dt)
        local c = Workspace.CurrentCamera
        c.CameraType = Enum.CameraType.Scriptable
        local rot = CFrame.fromOrientation(fcPitch, fcYaw, 0)

        local kx, kz, ky = 0, 0, 0
        if UIS:IsKeyDown(Enum.KeyCode.W) then kz += 1 end
        if UIS:IsKeyDown(Enum.KeyCode.S) then kz -= 1 end
        if UIS:IsKeyDown(Enum.KeyCode.D) then kx += 1 end
        if UIS:IsKeyDown(Enum.KeyCode.A) then kx -= 1 end
        if UIS:IsKeyDown(Enum.KeyCode.E) then ky += 1 end
        if UIS:IsKeyDown(Enum.KeyCode.Q) then ky -= 1 end

        local mv = rot.RightVector * (fcJoy.X + kx)
            + rot.LookVector * (fcJoy.Y + kz)
            + Vector3.new(0, fcVertical + ky, 0)
        if mv.Magnitude > 1 then mv = mv.Unit end
        fcPos += mv * freecamSpeed * dt
        c.CFrame = CFrame.new(fcPos) * rot
    end)
end

UTIL.slice()
setFreecamToggle = createToggle("FREE CAM", 2, function(on)
    if on then startFreecam() else stopFreecam() end
end, PagePlayer, {
    caption = "KECEPATAN",
    box = { value = freecamSpeed, onChange = function(n) freecamSpeed = n end, get = function() return freecamSpeed end },
})

-- TP PLAYER (dropdown)
local function sectionLabel(text, order)
    local l = label(PagePlayer, text, 11, C.sub)
    l.Size = UDim2.new(1, 0, 0, 18)
    l.Position = UDim2.new(0, 4, 0, 0)
    l.LayoutOrder = order
    return l
end

sectionLabel("TP PLAYER", 5)

local selectedPlayer
local ddOpen = false
local ddCount = 0
local thumbCache = {} -- [UserId] = url foto avatar

UTIL.dd = { filter = "", items = {} }
UTIL.dd.box = new("TextBox", {
    Name = "Search", LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 32), Text = "",
    PlaceholderText = "Cari username / nickname...", PlaceholderColor3 = C.sub,
    BackgroundColor3 = C.panel2, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, BorderSizePixel = 0,
}, PagePlayer)
UTIL.slice()
round(UTIL.dd.box, 8)
outline(UTIL.dd.box, C.accent, 0.7)
new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, UTIL.dd.box)

local ddHeader = button(PagePlayer, "PILIH PLAYER", C.panel2, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 36))
ddHeader.LayoutOrder = 6
ddHeader.TextTruncate = Enum.TextTruncate.AtEnd
outline(ddHeader, C.accent, 0.6)

local ddList = new("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = C.panel, BorderSizePixel = 0,
    ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    Visible = false, LayoutOrder = 7,
}, PagePlayer)
round(ddList, 8)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, ddList)
new("UIPadding", {
    PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
    PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 6),
}, ddList)

local function refreshHeader()
    local name = (selectedPlayer and selectedPlayer.Parent) and selectedPlayer.DisplayName or "PILIH PLAYER"
    ddHeader.Text = name .. "  (" .. ddCount .. ")  " .. (ddOpen and "–" or "+")
end

function UTIL.dd.make(p)
    local item = button(ddList, "", C.panel2, UDim2.new(), UDim2.new(1, 0, 0, 34))
    local avatar = new("ImageLabel", {
        Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(0, 6, 0.5, -13),
        BackgroundColor3 = C.bg, BorderSizePixel = 0, Image = thumbCache[p.UserId] or "",
    }, item)
    round(avatar, 13)
    local nameLbl = label(item, p.DisplayName .. " | " .. p.Name, 11, C.text)
    nameLbl.Size = UDim2.new(1, -44, 1, 0)
    nameLbl.Position = UDim2.new(0, 38, 0, 0)
    nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    if not thumbCache[p.UserId] then
        task.spawn(function()
            local ok, url = pcall(function()
                return Players:GetUserThumbnailAsync(p.UserId,
                    Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
            end)
            if ok and url then
                thumbCache[p.UserId] = url
                if avatar.Parent then avatar.Image = url end
            end
        end)
    end
    item.MouseButton1Click:Connect(function()
        selectedPlayer = p
        ddOpen = false
        ddList.Visible = false
        UTIL.dd.filter = ""
        UTIL.dd.box.Text = ""
        UTIL.dd.rebuild()
    end)
    return item
end

UTIL.slice()
local function rebuildList(exclude)
    local dd = UTIL.dd
    if selectedPlayer and (not selectedPlayer.Parent or selectedPlayer == exclude) then
        selectedPlayer = nil
    end
    for p, item in pairs(dd.items) do
        if not p.Parent or p == exclude then
            item:Destroy()
            dd.items[p] = nil
        end
    end

    local flt, matches, total = dd.filter, {}, 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player and p ~= exclude then
            total += 1
            local rank
            if flt == "" then
                rank = 3
            else
                local un, dn = p.Name:lower(), p.DisplayName:lower()
                if un == flt or dn == flt then
                    rank = 0
                elseif un:sub(1, #flt) == flt or dn:sub(1, #flt) == flt then
                    rank = 1
                elseif un:find(flt, 1, true) or dn:find(flt, 1, true) then
                    rank = 2
                end
            end
            if rank then matches[#matches + 1] = { p = p, rank = rank } end
        end
    end
    if flt ~= "" then
        table.sort(matches, function(a, b)
            if a.rank ~= b.rank then return a.rank < b.rank end
            return a.p.DisplayName:lower() < b.p.DisplayName:lower()
        end)
        local first, second = matches[1], matches[2]
        if first and (not second or first.rank < second.rank) then
            selectedPlayer = first.p -- cocok paling jelas -> langsung terpilih
        else
            local still = false
            for _, m in ipairs(matches) do
                if m.p == selectedPlayer then still = true break end
            end
            if not still then selectedPlayer = nil end -- masih ambigu: pilih manual dari daftar
        end
    end

    local count, shown = 0, {}
    for _, m in ipairs(matches) do
        local p = m.p
        count += 1
        local item = dd.items[p]
        if not item then
            item = dd.make(p)
            dd.items[p] = item
        end
        item.LayoutOrder = count + 1
        item.Visible = true
        item.BackgroundColor3 = (p == selectedPlayer) and C.accent or C.panel2
        shown[p] = true
    end
    for p, item in pairs(dd.items) do
        if not shown[p] then item.Visible = false end
    end

    if not dd.empty then
        dd.empty = label(ddList, "", 11, C.sub, Enum.TextXAlignment.Center)
        dd.empty.Size = UDim2.new(1, 0, 0, 28)
        dd.empty.LayoutOrder = 1
    end
    dd.empty.Visible = (count == 0)
    dd.empty.Text = total == 0 and "Tidak ada player lain di map" or "Tidak ada player yang cocok"

    ddCount = total
    ddList.Size = UDim2.new(1, 0, 0, math.clamp(math.max(count, 1) * 38 + 8, 40, 170))
    refreshHeader()
end
UTIL.slice()
UTIL.dd.rebuild = rebuildList

UTIL.dd.box:GetPropertyChangedSignal("Text"):Connect(function()
    local f = UTIL.dd.box.Text:lower()
    f = f:gsub("^[@%s]+", "")
    f = f:gsub("%s+$", "")
    if f == UTIL.dd.filter then return end
    UTIL.dd.filter = f
    ddOpen = f ~= "" -- mengetik otomatis membuka daftar hasil
    ddList.Visible = ddOpen
    rebuildList()
end)

task.wait()
ddHeader.MouseButton1Click:Connect(function()
    ddOpen = not ddOpen
    if ddOpen and UTIL.dd.filter ~= "" then
        UTIL.dd.filter = ""
        UTIL.dd.box.Text = ""
    end
    rebuildList()
    ddList.Visible = ddOpen
    refreshHeader()
end)

track(Players.PlayerAdded:Connect(function() rebuildList() end))
track(Players.PlayerRemoving:Connect(function(p) rebuildList(p) end))
rebuildList()

local tpPlayerBtn = button(PagePlayer, "TP PLAYER", C.blue, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 38))
UTIL.slice()
tpPlayerBtn.LayoutOrder = 8
tpPlayerBtn.MouseButton1Click:Connect(function()
    local target = selectedPlayer
    if not target or not target.Parent then
        flash(tpPlayerBtn, "PILIH PLAYER DULU", C.off, 0.8, "TP PLAYER", C.blue)
        return
    end
    local tChar = target.Character
    local tHrp = tChar and tChar:FindFirstChild("HumanoidRootPart")
    local _, _, hrp = getChar()
    if not tHrp or not hrp then
        flash(tpPlayerBtn, "KARAKTER TIDAK ADA", C.off, 0.8, "TP PLAYER", C.blue)
        return
    end
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    hrp.CFrame = tHrp.CFrame * CFrame.new(0, 0, 3)
    flash(tpPlayerBtn, "BERHASIL ✓", C.on, 0.8, "TP PLAYER", C.blue)
end)

-- SPECTATE PLAYER (memakai pilihan di dropdown TP PLAYER)
do
local specOn, specTarget = false, nil
local specConns = {}
local specBtn

local function ownHumanoid()
    local c = UTIL.char()
    return c and c:FindFirstChildOfClass("Humanoid")
end

UTIL.slice()
local function targetHumanoid()
    local c = specTarget and specTarget.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function refreshSpecBtn()
    if specOn and specTarget then
        specBtn.Text = "STOP SPECTATE · " .. specTarget.DisplayName
        specBtn.BackgroundColor3 = C.accent2
    else
        specBtn.Text = "SPECTATE"
        specBtn.BackgroundColor3 = C.accent
    end
end

local function stopSpec()
    if not specOn then return end
    specOn = false
    for _, c in ipairs(specConns) do c:Disconnect() end
    table.clear(specConns)
    specTarget = nil

    local cam = Workspace.CurrentCamera
    local hum = ownHumanoid()
    if cam then
        if hum then cam.CameraSubject = hum end
        if cam.CameraType ~= Enum.CameraType.Scriptable then
            cam.CameraType = Enum.CameraType.Custom
        end
    end
    refreshSpecBtn()
end

UTIL.slice()
local function startSpec(target)
    if specOn then
        for _, c in ipairs(specConns) do c:Disconnect() end
        table.clear(specConns)
    end
    if fcOn then stopFreecam() end -- free cam memakai kamera Scriptable, matikan dulu

    specOn, specTarget = true, target
    local cam = Workspace.CurrentCamera
    if cam then
        cam.CameraType = Enum.CameraType.Custom
        local h = targetHumanoid()
        if h then cam.CameraSubject = h end
    end

    local specAcc = 0
    table.insert(specConns, RunService.Heartbeat:Connect(function(dt)
        specAcc += dt
        if specAcc < 0.25 then return end
        specAcc = 0
        local c = Workspace.CurrentCamera
        local h = targetHumanoid()
        if c and h and c.CameraSubject ~= h then c.CameraSubject = h end
    end))
    table.insert(specConns, Players.PlayerRemoving:Connect(function(p)
        if p == specTarget then stopSpec() end
    end))
    refreshSpecBtn()
end

-- baris tombol: [◀] [SPECTATE] [▶]
UTIL.slice()
local row = new("Frame", {
    Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, LayoutOrder = 9,
}, PagePlayer)
local prevBtn = button(row, "◀", C.panel2, UDim2.new(0, 0, 0, 0), UDim2.new(0, 40, 1, 0))
specBtn = button(row, "SPECTATE", C.accent, UDim2.new(0, 46, 0, 0), UDim2.new(1, -92, 1, 0))
local nextBtn = button(row, "▶", C.panel2, UDim2.new(1, -40, 0, 0), UDim2.new(0, 40, 1, 0))
specBtn.TextTruncate = Enum.TextTruncate.AtEnd

specBtn.MouseButton1Click:Connect(function()
    local target = selectedPlayer
    if specOn and (not target or target == specTarget) then
        stopSpec()
        return
    end
    if not target or not target.Parent then
        flash(specBtn, "PILIH PLAYER DULU", C.off, 0.8, "SPECTATE", C.accent)
        return
    end
    startSpec(target)
end)

local function cycle(dir)
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player then table.insert(list, p) end
    end
    if #list == 0 then return end
    local base = specTarget or selectedPlayer
    local idx = 0
    for i, p in ipairs(list) do
        if p == base then idx = i break end
    end
    idx = ((idx - 1 + dir) % #list) + 1
    selectedPlayer = list[idx]
    UTIL.dd.filter = ""
    UTIL.dd.box.Text = ""
    rebuildList()
    startSpec(selectedPlayer)
end
UTIL.slice()
prevBtn.MouseButton1Click:Connect(function() cycle(-1) end)
nextBtn.MouseButton1Click:Connect(function() cycle(1) end)

ScreenGui.Destroying:Connect(stopSpec)
end

-- SET POSISI JUMP (tombol lompat layar sentuh)
local JUMP_FILE = "INORHub/INORHub_JumpButton.json"
local jump = { x = 50, y = 50, size = 60, custom = false } -- x,y = persen layar, size = piksel
local jumpOrig, jumpHooked
local jumpGuard = false
local jumpHookConns = {}

local function r1(v) return math.floor(v * 10 + 0.5) / 10 end

local function getJumpButton()
    local pg = Player:FindFirstChild("PlayerGui")
    local tg = pg and pg:FindFirstChild("TouchGui")
    local frame = tg and tg:FindFirstChild("TouchControlFrame")
    local jb = frame and frame:FindFirstChild("JumpButton")
    return jb, frame
end

local applyJump
local function hookJump(jb)
    if jumpHooked == jb then return end
    for _, c in ipairs(jumpHookConns) do c:Disconnect() end
    table.clear(jumpHookConns)
    jumpHooked = jb
    for _, prop in ipairs({ "Position", "Size", "AnchorPoint" }) do
        table.insert(jumpHookConns, jb:GetPropertyChangedSignal(prop):Connect(function()
            if not jumpGuard and jump.custom then applyJump() end
        end))
    end
end

UTIL.slice()
applyJump = function()
    local jb = getJumpButton()
    if not jb or not jump.custom then return end
    hookJump(jb)
    jumpGuard = true
    jb.AnchorPoint = Vector2.new(0.5, 0.5)
    jb.Position = UDim2.fromScale(jump.x / 100, jump.y / 100)
    jb.Size = UDim2.fromOffset(jump.size, jump.size)
    jumpGuard = false
end

local function seedJump()
    local jb, frame = getJumpButton()
    if not jb then return false end
    if not jumpOrig then
        jumpOrig = { pos = jb.Position, size = jb.Size, anchor = jb.AnchorPoint }
        local fs = frame.AbsoluteSize
        if fs.X > 0 and fs.Y > 0 then
            local center = jb.AbsolutePosition + jb.AbsoluteSize / 2 - frame.AbsolutePosition
            jump.x = math.clamp(r1(center.X / fs.X * 100), 0, 100)
            jump.y = math.clamp(r1(center.Y / fs.Y * 100), 0, 100)
        end
        if jb.AbsoluteSize.X > 0 then
            jump.size = math.clamp(math.floor(jb.AbsoluteSize.X + 0.5), 30, 200)
        end
    end
    return true
end

local function saveJump()
    local data = HttpService:JSONEncode({ x = jump.x, y = jump.y, size = jump.size })
    return (pcall(function() writefile(JUMP_FILE, data) end))
end

-- UI
UTIL.slice()
sectionLabel("SET POSISI JUMP", 11)
local jumpCard = new("Frame", {
    Size = UDim2.new(1, 0, 0, 186), BackgroundColor3 = C.panel,
    BorderSizePixel = 0, LayoutOrder = 12,
}, PagePlayer)
round(jumpCard, 10)

local function smallLabel(text, x, y, w)
    local l = label(jumpCard, text, 11, C.sub)
    l.Size = UDim2.new(0, w, 0, 32)
    l.Position = UDim2.new(0, x, 0, y)
    return l
end

local jumpStatus = label(jumpCard, "", 11, C.sub)
jumpStatus.Size = UDim2.new(1, -16, 0, 18)
jumpStatus.Position = UDim2.new(0, 8, 0, 132)

local function setJumpStatus(text, color)
    jumpStatus.Text = text
    jumpStatus.TextColor3 = color or C.sub
end

local boxX, boxY, boxS
local function refreshJumpBoxes()
    if boxX then boxX.Text = tostring(r1(jump.x)) end
    if boxY then boxY.Text = tostring(r1(jump.y)) end
    if boxS then boxS.Text = tostring(math.floor(jump.size)) end
end

UTIL.slice()
local function setJumpValue(key, n)
    if not seedJump() then
        setJumpStatus("JumpButton tidak ditemukan (hanya ada di layar sentuh)", C.orange)
        refreshJumpBoxes()
        return
    end
    jump.custom = true
    if key == "size" then
        jump.size = math.clamp(math.floor(n), 30, 200)
    else
        jump[key] = math.clamp(r1(n), 0, 100)
    end
    applyJump()
    refreshJumpBoxes()
    setJumpStatus("Belum disimpan ●", C.orange)
end

local function nudge(dx, dy, ds)
    if not seedJump() then
        setJumpStatus("JumpButton tidak ditemukan (hanya ada di layar sentuh)", C.orange)
        return
    end
    jump.custom = true
    jump.x = math.clamp(r1(jump.x + dx), 0, 100)
    jump.y = math.clamp(r1(jump.y + dy), 0, 100)
    jump.size = math.clamp(jump.size + ds, 30, 200)
    applyJump()
    refreshJumpBoxes()
    setJumpStatus("Belum disimpan ●", C.orange)
end

UTIL.slice()
smallLabel("X", 8, 8, 14)
boxX = numberBox(jumpCard, UDim2.new(0, 24, 0, 8), UDim2.new(0, 56, 0, 32), jump.x,
    function(n) setJumpValue("x", n) end, function() return r1(jump.x) end)
smallLabel("Y", 92, 8, 14)
boxY = numberBox(jumpCard, UDim2.new(0, 108, 0, 8), UDim2.new(0, 56, 0, 32), jump.y,
    function(n) setJumpValue("y", n) end, function() return r1(jump.y) end)
smallLabel("SIZE", 172, 8, 32)
boxS = numberBox(jumpCard, UDim2.new(0, 206, 0, 8), UDim2.new(0, 60, 0, 32), jump.size,
    function(n) setJumpValue("size", n) end, function() return math.floor(jump.size) end)

local function repeatButton(btn, fn)
    local token = 0
    btn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch
            or i.UserInputType == Enum.UserInputType.MouseButton1 then
            token += 1
            local id = token
            fn()
            task.spawn(function()
                task.wait(0.4)
                while token == id and btn.Parent do
                    fn()
                    task.wait(0.05)
                end
            end)
        end
    end)
    btn.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch
            or i.UserInputType == Enum.UserInputType.MouseButton1 then
            token += 1
        end
    end)
end

UTIL.slice()
task.wait()
local nudges = {
    { "◀", function() nudge(-0.5, 0, 0) end, C.panel2 },
    { "▶", function() nudge(0.5, 0, 0) end, C.panel2 },
    { "▲", function() nudge(0, -0.5, 0) end, C.panel2 },
    { "▼", function() nudge(0, 0.5, 0) end, C.panel2 },
    { "−", function() nudge(0, 0, -2) end, C.orange },
    { "+", function() nudge(0, 0, 2) end, C.orange },
}
for idx, n in ipairs(nudges) do
    local b = button(jumpCard, n[1], n[3], UDim2.new(0, 8 + (idx - 1) * 43, 0, 48), UDim2.new(0, 38, 0, 34))
    b.TextSize = 16
    repeatButton(b, n[2])
end

local saveBtn = button(jumpCard, "SAVE", Color3.fromRGB(25, 120, 70), UDim2.new(0, 8, 0, 90), UDim2.new(0, 125, 0, 36))
local resetJumpBtn = button(jumpCard, "RESET", Color3.fromRGB(95, 30, 40), UDim2.new(0, 141, 0, 90), UDim2.new(0, 125, 0, 36))

saveBtn.MouseButton1Click:Connect(function()
    if not jump.custom then
        setJumpStatus("Belum ada perubahan untuk disimpan", C.sub)
        return
    end
    if saveJump() then
        setJumpStatus("Tersimpan ✓ (dimuat otomatis saat script jalan)", C.on)
    else
        setJumpStatus("Tersimpan untuk sesi ini (executor tanpa dukungan file)", C.orange)
    end
end)

UTIL.slice()
resetJumpBtn.MouseButton1Click:Connect(function()
    jump.custom = false
    local jb = getJumpButton()
    if jb and jumpOrig then
        jumpGuard = true
        jb.AnchorPoint = jumpOrig.anchor
        jb.Position = jumpOrig.pos
        jb.Size = jumpOrig.size
        jumpGuard = false
    end
    pcall(function() delfile(JUMP_FILE) end)
    jumpOrig = nil
    setJumpStatus("Dikembalikan ke bawaan game", C.sub)
    task.delay(0.2, function()
        if seedJump() then refreshJumpBoxes() end
    end)
end)

-- muat simpanan sebelumnya (kalau ada)
task.spawn(function()
    local ok, content = pcall(function()
        return isfile(JUMP_FILE) and readfile(JUMP_FILE) or nil
    end)
    if not (ok and content) then return end
    local ok2, data = pcall(function() return HttpService:JSONDecode(content) end)
    if not (ok2 and type(data) == "table") then return end

    local waited = 0
    while not getJumpButton() and waited < 15 and ScreenGui.Parent do
        task.wait(0.5)
        waited += 0.5
    end
    if not seedJump() then return end

    jump.x = math.clamp(tonumber(data.x) or jump.x, 0, 100)
    jump.y = math.clamp(tonumber(data.y) or jump.y, 0, 100)
    jump.size = math.clamp(tonumber(data.size) or jump.size, 30, 200)
    jump.custom = true
    applyJump()
    refreshJumpBoxes()
    setJumpStatus("Dimuat dari simpanan ✓", C.on)
end)

UTIL.slice()
task.spawn(function()
    while ScreenGui.Parent do
        task.wait(1)
        if jump.custom then applyJump() end
    end
end)

-- TITLE DI ATAS KEPALA (input + APPLY / RESET + WARNA 1 + WARNA 2 gradasi)
do
local TITLE_FILE = "INORHub/INORHub_TitleConfig.json"
local BADGE      = utf8.char(0xE000)
local MAX_CHARS  = 30

local titleText = nil -- title aktif (nil = tidak ada)
local titleC1   = "biru" -- warna 1 (atau "rainbow")
local titleC2   = "sian" -- warna 2 untuk gradasi ("none" = warna polos)
local titleConn = nil
local TITLE_Y_DEFAULT = 2.5
local titleY = TITLE_Y_DEFAULT -- tinggi title di atas kepala (stud)

-- palet warna
local PALETTE = {
    { "merah",     {255, 59, 48}   }, { "koral",    {255, 107, 107} },
    { "oranye",    {255, 149, 0}   }, { "persik",   {255, 176, 136} },
    { "emas",      {255, 204, 0}   }, { "kuning",   {255, 240, 90}  },
    { "lime",      {163, 230, 53}  }, { "neon",     {57, 255, 20}   },
    { "hijau",     {34, 197, 94}   }, { "mint",     {167, 243, 208} },
    { "teal",      {20, 184, 166}  }, { "sian",     {34, 211, 238}  },
    { "langit",    {56, 189, 248}  }, { "biru",     {59, 130, 246}  },
    { "navy",      {30, 64, 175}   }, { "indigo",   {99, 102, 241}  },
    { "ungu",      {168, 85, 247}  }, { "ungu tua", {126, 34, 206}  },
    { "magenta",   {217, 70, 239}  }, { "pink",     {236, 72, 153}  },
    { "pink muda", {251, 182, 206} }, { "marun",    {153, 27, 27}   },
    { "cokelat",   {146, 90, 50}   }, { "putih",    {255, 255, 255} },
    { "abu",       {156, 163, 175} }, { "hitam",    {30, 30, 30}    },
}
UTIL.slice()
local PCOL = {}
for _, e in ipairs(PALETTE) do PCOL[e[1]] = Color3.fromRGB(e[2][1], e[2][2], e[2][3]) end

local LEGACY = {
    blue = "biru", red = "merah", green = "hijau", purple = "ungu", gold = "emas",
    orange = "oranye", grey = "abu", gray = "abu", white = "putih", brown = "cokelat",
    pink = "pink", cyan = "sian", magenta = "magenta", dark = "hitam", rainbow = "rainbow",
}

local function validC1(c) return c == "rainbow" or PCOL[c] ~= nil end
local function validC2(c) return c == "none" or PCOL[c] ~= nil end

local function cleanText(s)
    s = s:gsub("%c", "")
    s = s:match("^%s*(.-)%s*$")
    local len = utf8.len(s)
    if not len then return "" end
    if len > MAX_CHARS then s = s:sub(1, utf8.offset(s, MAX_CHARS + 1) - 1) end
    return s
end

-- simpan / muat (otomatis, kalau executor mendukung)
local function saveTitle()
    if not writefile then return end
    pcall(function()
        writefile(TITLE_FILE, HttpService:JSONEncode({
            Title = titleText, Color1 = titleC1, Color2 = titleC2, Height = titleY,
        }))
    end)
end

UTIL.slice()
local function loadTitle()
    if not (readfile and isfile) then return end
    pcall(function()
        if not isfile(TITLE_FILE) then return end
        local data = HttpService:JSONDecode(readfile(TITLE_FILE))
        if type(data) ~= "table" then return end
        if type(data.Title) == "string" and data.Title ~= "" then titleText = cleanText(data.Title) end
        local c1 = data.Color1 or LEGACY[data.Color]
        if validC1(c1) then titleC1 = c1 end
        if validC2(data.Color2) then titleC2 = data.Color2 end
        if type(data.Height) == "number" then titleY = math.clamp(data.Height, 0, 15) end
    end)
end
loadTitle()

-- membuat / menghapus title
local function removeTitle(char)
    if titleConn then titleConn:Disconnect() titleConn = nil end
    local head = char and char:FindFirstChild("Head")
    local old = head and head:FindFirstChild("INORHub_TitleGui")
    if old then old:Destroy() end
end

local STEPS = 8 -- jumlah segmen gradasi (9 titik warna)

local function createTitle(char, text)
    local head = char and char:WaitForChild("Head", 5)
    if not head then return end
    removeTitle(char)

    local billboard = new("BillboardGui", {
        Name = "INORHub_TitleGui", Size = UDim2.new(0, 160, 0, 40),
        StudsOffset = Vector3.new(0, titleY, 0), AlwaysOnTop = false,
        MaxDistance = 75, Adornee = head,
    })
    local container = new("Frame", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
    }, billboard)
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, -2),
    }, container)

    local textLabel = new("TextLabel", {
        Name = "TitleText", Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1,
        FontFace = Font.new("rbxassetid://12187365977", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
        TextSize = 18, TextColor3 = Color3.new(1, 1, 1),
        Text = (text:lower() == "developer") and "Develo\226\128\139per" or text,
        LayoutOrder = 1,
    }, container)
    new("UIStroke", { Thickness = 2.8, Color = Color3.new(0, 0, 0) }, textLabel)
    local grad = new("UIGradient", { Rotation = 0 }, textLabel)

    local badge = new("TextLabel", {
        Name = "VerifiedBadge", Size = UDim2.new(0, 20, 1, 0),
        BackgroundTransparency = 1,
        FontFace = Font.new("rbxassetid://12187365977", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
        TextSize = 18, TextColor3 = Color3.fromRGB(0, 162, 255),
        Text = BADGE, LayoutOrder = 2,
    }, container)
    new("UIStroke", { Thickness = 2.5, Color = Color3.new(0, 0, 0) }, badge)

    local titleLastT, titleLastScale = 0, -1
    local titleHz = tonumber(PERF_CONFIG.TitleHz) or 8
    local titleInterval = titleHz > 0 and (1 / titleHz) or 999
    titleConn = RunService.Heartbeat:Connect(function()
        if not billboard.Parent or not head.Parent then
            if titleConn then titleConn:Disconnect() titleConn = nil end
            return
        end
        local t = os.clock()
        if t - titleLastT >= titleInterval then
            titleLastT = t
            local kps = {}
            if titleC1 == "rainbow" then
                for i = 0, STEPS do
                    local u = i / STEPS
                    kps[#kps + 1] = ColorSequenceKeypoint.new(u, Color3.fromHSV((u - t * 0.2) % 1, 0.85, 1))
                end
            else
                local c1 = PCOL[titleC1] or PCOL["biru"]
                local c2 = PCOL[titleC2]
                if not c2 then
                    kps[1] = ColorSequenceKeypoint.new(0, c1)
                    kps[2] = ColorSequenceKeypoint.new(1, c1)
                else
                    for i = 0, STEPS do
                        local u = i / STEPS
                        local w = 0.5 + 0.5 * math.sin((u - t * 0.35) * math.pi * 2)
                        kps[#kps + 1] = ColorSequenceKeypoint.new(u, c1:Lerp(c2, w))
                    end
                end
            end
            grad.Color = ColorSequence.new(kps)
            billboard.StudsOffset = Vector3.new(0, titleY, 0)
            local cam = Workspace.CurrentCamera
            if cam then
                local scale = math.clamp((cam.CFrame.Position - head.Position).Magnitude / 10, 0.4, 10)
                if math.abs(scale - titleLastScale) > 0.05 then
                    titleLastScale = scale
                    billboard.Size = UDim2.new(0, 160 * scale, 0, 40 * scale)
                end
            end
        end
    end)

    billboard.Parent = head
end

UTIL.slice()
local heightCard = new("Frame", {
    Size = UDim2.new(1, 0, 0, 92), BackgroundColor3 = C.panel,
    BorderSizePixel = 0, LayoutOrder = 19,
}, PagePlayer)
round(heightCard, 12)
outline(heightCard, Color3.new(1, 1, 1), 0.92)

local hHead = label(heightCard, "TINGGI TITLE", 11, C.sub)
hHead.Size = UDim2.new(1, -16, 0, 16)
hHead.Position = UDim2.new(0, 10, 0, 8)

local hMinus = button(heightCard, "−", C.orange, UDim2.new(0, 8, 0, 28), UDim2.new(0, 44, 0, 34))
hMinus.TextSize = 18
local hValue = new("TextLabel", {
    Position = UDim2.new(0, 58, 0, 28), Size = UDim2.new(0, 92, 0, 34),
    BackgroundColor3 = C.panel2, TextColor3 = C.text, Font = Enum.Font.GothamBold,
    TextSize = 13, Text = "", BorderSizePixel = 0,
}, heightCard)
round(hValue, 8)
outline(hValue, C.accent, 0.6)
local hPlus = button(heightCard, "+", C.orange, UDim2.new(0, 156, 0, 28), UDim2.new(0, 44, 0, 34))
hPlus.TextSize = 18
local hReset = button(heightCard, "RESET", C.off, UDim2.new(0, 206, 0, 28), UDim2.new(0, 58, 0, 34))
hReset.TextSize = 11

local function refreshHeight()
    hValue.Text = string.format("%.1f stud", titleY)
end
local function setTitleHeight(v)
    titleY = math.clamp(math.floor(v * 10 + 0.5) / 10, 0, 15)
    refreshHeight()
end

UTIL.slice()
local function holdRepeat(btn, fn)
    local token = 0
    btn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch
            or i.UserInputType == Enum.UserInputType.MouseButton1 then
            token += 1
            local id = token
            fn(1)
            task.spawn(function()
                task.wait(0.4)
                local n = 0
                while token == id and btn.Parent do
                    n += 1
                    fn(n > 12 and 3 or 1)
                    task.wait(0.05)
                end
            end)
        end
    end)
    btn.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch
            or i.UserInputType == Enum.UserInputType.MouseButton1 then
            token += 1
            saveTitle()
        end
    end)
end
task.wait()
holdRepeat(hMinus, function(m) setTitleHeight(titleY - 0.1 * m) end)
holdRepeat(hPlus, function(m) setTitleHeight(titleY + 0.1 * m) end)
UTIL.slice()
hReset.MouseButton1Click:Connect(function()
    setTitleHeight(TITLE_Y_DEFAULT)
    saveTitle()
end)
refreshHeight()

-- KARTU UI
local card = new("Frame", {
    Size = UDim2.new(1, 0, 0, 480), BackgroundColor3 = C.panel,
    BorderSizePixel = 0, LayoutOrder = 20,
}, PagePlayer)
round(card, 12)
outline(card, Color3.new(1, 1, 1), 0.92)

local function smallHead(text, y)
    local l = label(card, text, 11, C.sub)
    l.Size = UDim2.new(1, -16, 0, 16)
    l.Position = UDim2.new(0, 10, 0, y)
    return l
end

smallHead("TITLE", 8)

local titleBox = new("TextBox", {
    Position = UDim2.new(0, 8, 0, 28), Size = UDim2.new(1, -16, 0, 34),
    Text = titleText or "", PlaceholderText = "Tulis title kamu...",
    PlaceholderColor3 = C.sub, BackgroundColor3 = C.panel2, TextColor3 = C.text,
    Font = Enum.Font.GothamBold, TextSize = 13, ClearTextOnFocus = false,
    BorderSizePixel = 0,
}, card)
UTIL.slice()
round(titleBox, 8)
outline(titleBox, C.accent, 0.6)
titleBox:GetPropertyChangedSignal("Text"):Connect(function()
    local s = titleBox.Text
    local len = utf8.len(s)
    if len and len > MAX_CHARS then
        titleBox.Text = s:sub(1, utf8.offset(s, MAX_CHARS + 1) - 1)
    end
end)

local applyBtn = button(card, "APPLY", C.accent, UDim2.new(0, 8, 0, 70), UDim2.new(0.5, -12, 0, 34))
local resetBtn = button(card, "RESET", C.off, UDim2.new(0.5, 4, 0, 70), UDim2.new(0.5, -12, 0, 34))

local status = label(card, "", 11, C.sub)
status.Size = UDim2.new(1, -16, 0, 30)
status.Position = UDim2.new(0, 10, 0, 442)
status.TextWrapped = true
status.TextYAlignment = Enum.TextYAlignment.Top

local function setStatus(text, color)
    status.Text = text
    status.TextColor3 = color or C.sub
end

local function makeGrid(y, withNone, withRainbow, getSel, onPick)
    local grid = new("Frame", {
        Position = UDim2.new(0, 8, 0, y), Size = UDim2.new(1, -16, 0, 138),
        BackgroundTransparency = 1,
    }, card)
    new("UIGridLayout", {
        CellSize = UDim2.new(0, 30, 0, 30), CellPadding = UDim2.new(0, 6, 0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, grid)

    local items, order = {}, 0
    local function refresh()
        local sel = getSel()
        for id, it in pairs(items) do
            it.stroke.Transparency = (id == sel) and 0 or 1
        end
    end
    local function add(id, color, text, gradient)
        order += 1
        local sw = new("TextButton", {
            Text = text or "", TextSize = 14, Font = Enum.Font.GothamBold,
            TextColor3 = C.sub, AutoButtonColor = false, BorderSizePixel = 0,
            BackgroundColor3 = color, LayoutOrder = order,
        }, grid)
        round(sw, 15)
        if gradient then new("UIGradient", { Color = gradient, Rotation = 45 }, sw) end
        local st = new("UIStroke", {
            Color = Color3.new(1, 1, 1), Thickness = 2.5, Transparency = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, sw)
        items[id] = { stroke = st }
        sw.MouseButton1Click:Connect(function()
            playClickSound()
            onPick(id)
            refresh()
        end)
    end

    if withNone then add("none", C.panel2, "✕") end
    if withRainbow then
        add("rainbow", Color3.new(1, 1, 1), "", ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromHSV(0.00, 1, 1)),
            ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 1, 1)),
            ColorSequenceKeypoint.new(0.66, Color3.fromHSV(0.66, 1, 1)),
            ColorSequenceKeypoint.new(1.00, Color3.fromHSV(0.99, 1, 1)),
        }))
    end
    for _, e in ipairs(PALETTE) do add(e[1], PCOL[e[1]]) end
    refresh()
    return refresh
end

UTIL.slice()
smallHead("WARNA 1", 112)
makeGrid(130, false, true, function() return titleC1 end, function(id)
    titleC1 = id
    saveTitle()
    setStatus("Warna 1: " .. id, C.on)
end)

smallHead("WARNA 2 · GRADASI  (✕ = tanpa gradasi)", 276)
makeGrid(294, true, false, function() return titleC2 end, function(id)
    titleC2 = id
    saveTitle()
    setStatus(id == "none" and "Gradasi dimatikan." or ("Warna 2: " .. id), C.on)
end)

-- APPLY / RESET
applyBtn.MouseButton1Click:Connect(function()
    local text = cleanText(titleBox.Text)
    if text == "" then
        flash(applyBtn, "ISI TITLE DULU", C.orange, 0.8, "APPLY", C.accent)
        setStatus("Kolom title masih kosong.", C.orange)
        return
    end
    local c = UTIL.char()
    if not c then
        flash(applyBtn, "KARAKTER TIDAK ADA", C.off, 0.8, "APPLY", C.accent)
        return
    end
    titleText = text
    titleBox.Text = text
    saveTitle()
    createTitle(c, text)
    flash(applyBtn, "BERHASIL ✓", C.on, 0.8, "APPLY", C.accent)
    setStatus("Title diterapkan: " .. text, C.on)
end)

UTIL.slice()
resetBtn.MouseButton1Click:Connect(function()
    titleText = nil
    titleBox.Text = ""
    saveTitle()
    removeTitle(UTIL.char())
    flash(resetBtn, "DIRESET ✓", C.on, 0.8, "RESET", C.off)
    setStatus("Title dihapus.", C.sub)
end)

if titleText and UTIL.char() then
    task.spawn(function()
        task.wait(1)
        if titleText and UTIL.char() then createTitle(UTIL.char(), titleText) end
    end)
end

track(Player.CharacterAdded:Connect(function(newChar)
    task.wait(1)
    if titleText and UTIL.char() == newChar then
        createTitle(newChar, titleText)
    end
end))

ScreenGui.Destroying:Connect(function()
    if titleConn then titleConn:Disconnect() titleConn = nil end
    removeTitle(UTIL.char())
end)

if titleText then setStatus("Title tersimpan dimuat ✓", C.on) end
end

end

UTIL.slice()
task.wait()
-- PAGE 4: AVATAR
do
local PageAvatar = new("ScrollingFrame", {
    Size = UDim2.new(1, -16, 0, PAGE_H), Position = UDim2.new(0, 8, 0, PAGE_Y),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.accent, CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
}, Main)
pages[4] = PageAvatar
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, PageAvatar)
new("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, PageAvatar)

local AV_FILE = "INORHub/INORHub_Avatars.json"
local avatars = {} -- daftar avatar tersimpan (terbaru di atas)
local currentEntry = nil -- avatar yang sedang dipakai
local tryToken = 0
local tryConns = {}
local hidden = {} -- [instance] = Transparency asli karakter
local tryModel = nil
UTIL.gameItems = UTIL.gameItems or { on = false } -- true = aksesoris / efek buatan game tetap tampil di atas model katalog (bisa menyebabkan item ganda)
local thumbCache = {}
local cardWear = {} -- [entry] = tombol WEAR
local pickedPlayer, ddOpen, ddCount = nil, false, 0
local rebuildCards -- diisi di bawah

-- grup tabrakan: model avatar tidak boleh bertabrakan dengan apa pun
local PhysicsService = game:GetService("PhysicsService")
local AV_GROUP = "INORHub_AvatarClone"

local function setupCollisionGroup()
    pcall(function() PhysicsService:RegisterCollisionGroup(AV_GROUP) end)
    pcall(function()
        for _, g in ipairs(PhysicsService:GetRegisteredCollisionGroups()) do
            if g.name ~= AV_GROUP then
                PhysicsService:CollisionGroupSetCollidable(AV_GROUP, g.name, false)
            end
        end
        PhysicsService:CollisionGroupSetCollidable(AV_GROUP, AV_GROUP, false)
    end)
end

-- UI
UTIL.slice()
local function sec(text, order)
    local l = label(PageAvatar, text, 11, C.sub)
    l.Size = UDim2.new(1, 0, 0, 18)
    l.Position = UDim2.new(0, 4, 0, 0)
    l.LayoutOrder = order
    return l
end

local wearBtn = button(PageAvatar, "TIDAK ADA AVATAR AKTIF", C.off, UDim2.new(), UDim2.new(1, 0, 0, 38))
wearBtn.LayoutOrder = 1
wearBtn.TextTruncate = Enum.TextTruncate.AtEnd

sec("SIMPAN AVATAR", 2)

sec("DARI PLAYER", 4)
local ddHeader = button(PageAvatar, "PILIH PLAYER  +", C.panel2, UDim2.new(), UDim2.new(1, 0, 0, 36))
ddHeader.LayoutOrder = 5
ddHeader.TextTruncate = Enum.TextTruncate.AtEnd
outline(ddHeader, C.accent, 0.6)

local ddList = new("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = C.panel, BorderSizePixel = 0,
    ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    Visible = false, LayoutOrder = 6,
}, PageAvatar)
round(ddList, 8)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, ddList)
new("UIPadding", {
    PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
    PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 6),
}, ddList)

UTIL.slice()
local playerRow = new("Frame", {
    Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, LayoutOrder = 7,
}, PageAvatar)
local wearPlayerBtn = button(playerRow, "WEAR", C.accent, UDim2.new(0, 0, 0, 0), UDim2.new(0.5, -4, 1, 0))
local savePlayerBtn = button(playerRow, "SAVE", C.blue, UDim2.new(0.5, 4, 0, 0), UDim2.new(0.5, -4, 1, 0))

sec("DARI USERNAME", 8)
local userRow = new("Frame", {
    Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, LayoutOrder = 9,
}, PageAvatar)
local userBox = new("TextBox", {
    Size = UDim2.new(1, -136, 1, 0), Text = "", PlaceholderText = "Username Roblox...",
    PlaceholderColor3 = C.sub, BackgroundColor3 = C.panel2, TextColor3 = C.text,
    Font = Enum.Font.GothamBold, TextSize = 12, ClearTextOnFocus = false, BorderSizePixel = 0,
}, userRow)
round(userBox, 8)
outline(userBox, C.accent, 0.6)
local wearUserBtn = button(userRow, "WEAR", C.accent, UDim2.new(1, -128, 0, 0), UDim2.new(0, 60, 1, 0))
local saveUserBtn = button(userRow, "SAVE", C.blue, UDim2.new(1, -62, 0, 0), UDim2.new(0, 62, 1, 0))

local status = label(PageAvatar, "", 11, C.sub)
status.Size = UDim2.new(1, 0, 0, 30)
status.LayoutOrder = 10
status.TextWrapped = true
status.TextYAlignment = Enum.TextYAlignment.Top

local listHead = sec("AVATAR TERSIMPAN (0)", 11)
local searchBox = new("TextBox", {
    Size = UDim2.new(1, 0, 0, 34), Text = "", PlaceholderText = "Cari avatar...",
    PlaceholderColor3 = C.sub, BackgroundColor3 = C.panel2, TextColor3 = C.text,
    Font = Enum.Font.GothamBold, TextSize = 12, ClearTextOnFocus = false,
    BorderSizePixel = 0, LayoutOrder = 12,
}, PageAvatar)
UTIL.slice()
round(searchBox, 8)
outline(searchBox, C.accent, 0.6)

local listFrame = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1, LayoutOrder = 13,
}, PageAvatar)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, listFrame)

local function isCatalogEntry(e)
    return e ~= nil and tostring(e.id):sub(1, 8) == "catalog_"
end

local function setStatus(text, color)
    if isCatalogEntry(currentEntry) then text = "" end -- status katalog tidak ditampilkan di tab AVATAR
    status.Text = text
    status.TextColor3 = color or C.sub
end

local function refreshWearUI()
    if currentEntry and not isCatalogEntry(currentEntry) then
        wearBtn.Text = "LEPAS AVATAR · " .. currentEntry.name
        wearBtn.BackgroundColor3 = C.accent2
    else
        wearBtn.Text = "TIDAK ADA AVATAR AKTIF"
        wearBtn.BackgroundColor3 = C.off
    end
    for entry, b in pairs(cardWear) do
        if b.Parent then
            local active = (entry == currentEntry)
            b.Text = active and "DIPAKAI ✓" or "WEAR"
            b.BackgroundColor3 = active and C.on or C.accent
            b.TextColor3 = UTIL.onColor(b.BackgroundColor3)
        end
    end
end

-- simpan / muat file
UTIL.slice()
local function saveAll()
    if not writefile then return end
    pcall(function()
        writefile(AV_FILE, HttpService:JSONEncode({ version = 1, list = avatars }))
    end)
end

local function loadAll()
    if not (readfile and isfile) then return end
    pcall(function()
        if not isfile(AV_FILE) then return end
        local data = HttpService:JSONDecode(readfile(AV_FILE))
        if type(data) == "table" and type(data.list) == "table" then
            for _, e in ipairs(data.list) do
                if type(e) == "table" and type(e.data) == "table" and type(e.name) == "string" then
                    table.insert(avatars, e)
                end
            end
        end
    end)
end

local ID_PROPS = { "Face", "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg",
    "Shirt", "Pants", "GraphicTShirt" }
local COLOR_PROPS = { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor",
    "LeftLegColor", "RightLegColor" }
local ANIM_KEYS = { "IdleAnimation", "WalkAnimation", "RunAnimation", "JumpAnimation",
    "FallAnimation", "ClimbAnimation", "SwimAnimation" }
local SCALE_PROPS = { "BodyTypeScale", "DepthScale", "HeadScale", "HeightScale",
    "ProportionScale", "WidthScale" }

UTIL.slice()
local function serializeDescription(desc)
    local t = { ids = {}, colors = {}, scales = {}, acc = {}, anims = {} }
    for _, k in ipairs(ANIM_KEYS) do
        local okA, v = pcall(function() return desc[k] end)
        if okA and type(v) == "number" and v ~= 0 then t.anims[k] = v end
    end
    for _, k in ipairs(ID_PROPS) do
        local ok, v = pcall(function() return desc[k] end)
        if ok and type(v) == "number" then t.ids[k] = v end
    end
    for _, k in ipairs(COLOR_PROPS) do
        local ok, v = pcall(function() return desc[k] end)
        if ok and typeof(v) == "Color3" then t.colors[k] = { v.R, v.G, v.B } end
    end
    for _, k in ipairs(SCALE_PROPS) do
        local ok, v = pcall(function() return desc[k] end)
        if ok and type(v) == "number" then t.scales[k] = v end
    end
    local ok, list = pcall(function() return desc:GetAccessories(true) end)
    if ok and type(list) == "table" then
        for _, a in ipairs(list) do
            local at = a.AccessoryType
            table.insert(t.acc, {
                AssetId = a.AssetId,
                AccessoryType = (typeof(at) == "EnumItem") and at.Name or tostring(at),
                Order = a.Order, Puffiness = a.Puffiness, IsLayered = a.IsLayered,
            })
        end
    end
    return t
end

UTIL.slice()
local function buildDescription(t)
    local desc = Instance.new("HumanoidDescription")
    for k, v in pairs(t.ids or {}) do pcall(function() desc[k] = v end) end
    for k, c in pairs(t.colors or {}) do
        pcall(function() desc[k] = Color3.new(c[1], c[2], c[3]) end)
    end
    for k, v in pairs(t.scales or {}) do pcall(function() desc[k] = v end) end
    for k, v in pairs(t.anims or {}) do pcall(function() desc[k] = v end) end

    local list = {}
    for _, a in ipairs(t.acc or {}) do
        local okE, at = pcall(function() return Enum.AccessoryType[a.AccessoryType] end)
        if okE and at and a.AssetId then
            local layered = (a.IsLayered == true)
            local entry = { AssetId = a.AssetId, AccessoryType = at, IsLayered = layered }
            if layered then
                entry.Order = a.Order or 1
                entry.Puffiness = a.Puffiness or 1
            end
            table.insert(list, entry)
        end
    end
    pcall(function() desc:SetAccessories(list, true) end)
    return desc
end

local function buildJointPairs(char, model)
    local realByName = {}
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("Motor6D") and not d:FindFirstAncestorOfClass("Accessory") and not d:FindFirstAncestorOfClass("Tool") then
            realByName[d.Name] = d
        end
    end
    local list = {}
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("Motor6D") and not d:FindFirstAncestorOfClass("Accessory") then
            local rm = realByName[d.Name]
            -- [1] sendi asli, [2] sendi model katalog, [3][4] C0/C1 asli awal, [5][6] C0/C1 model awal
            if rm then table.insert(list, { rm, d, rm.C0, rm.C1, d.C0, d.C1 }) end
        end
    end
    return list
end

UTIL.slice()
local AK = {} -- kumpulan fungsi animasi
UTIL.AK = AK -- dipakai tab CLOTHES

function AK.copyAnimProps(fromDesc, toDesc)
    if not (fromDesc and toDesc) then return end
    for _, k in ipairs(ANIM_KEYS) do
        pcall(function() toDesc[k] = fromDesc[k] end)
    end
end

function AK.countTracks(hum)
    local an = hum:FindFirstChildOfClass("Animator")
    if not an then return 0 end
    local ok, tr = pcall(function() return an:GetPlayingAnimationTracks() end)
    return ok and #tr or 0
end

-- CADANGAN: pemutar animasi standar Roblox
AK.DEFAULT_ANIMS = {
    R6 = { Idle = "rbxassetid://180435571", Walk = "rbxassetid://180426354",
        Run = "rbxassetid://180426354", Jump = "rbxassetid://125750702",
        Fall = "rbxassetid://180436148", Climb = "rbxassetid://180436334",
        Swim = "rbxassetid://180426354", SwimIdle = "rbxassetid://180435571",
        Sit = "rbxassetid://178130996" },
    R15 = { Idle = "rbxassetid://507766388", Walk = "rbxassetid://913403211",
        Run = "rbxassetid://913384386", Jump = "rbxassetid://507765000",
        Fall = "rbxassetid://507767968", Climb = "rbxassetid://507765644",
        Swim = "rbxassetid://913389285", SwimIdle = "rbxassetid://507785072",
        Sit = "rbxassetid://507768133" },
}
UTIL.slice()
AK.token = 0

function AK.idFromFolder(container, name)
    if not container then return nil end
    local target = container:FindFirstChild(name) or container:FindFirstChild(string.lower(name))
    if not target then return nil end
    if target:IsA("Animation") and target.AnimationId ~= "" then return target.AnimationId end
    if target:IsA("StringValue") and target.Value ~= "" then return target.Value end
    for _, ch in ipairs(target:GetChildren()) do
        if ch:IsA("Animation") and ch.AnimationId ~= "" then return ch.AnimationId end
        if ch:IsA("StringValue") and ch.Value ~= "" then return ch.Value end
    end
    return nil
end

task.wait()
function AK.resolveIds(model, styleIds, isR6)
    local defs = AK.DEFAULT_ANIMS[isR6 and "R6" or "R15"]
    local animate = model and model:FindFirstChild("Animate")
    local ids = {}
    for key, def in pairs(defs) do
        if key == "Sit" then
            ids[key] = AK.idFromFolder(animate, "Sit") or def
        elseif isR6 then
            ids[key] = def
        else
            local id = AK.idFromFolder(animate, key)
            local n = styleIds and styleIds[key .. "Animation"]
            if not id and type(n) == "number" and n ~= 0 then id = "rbxassetid://" .. n end
            ids[key] = id or def
        end
    end
    return ids
end

UTIL.slice()
function AK.newDriver(animator, ids, isR6, char, hum)
    local defs = AK.DEFAULT_ANIMS[isR6 and "R6" or "R15"]
    local tracks = {}
    local function load(id)
        local a = Instance.new("Animation")
        a.AnimationId = id
        local okL, tr = pcall(function() return animator:LoadAnimation(a) end)
        return (okL and tr) or nil
    end
    for key, id in pairs(ids) do
        local tr = load(id)
        if not tr and defs[key] and defs[key] ~= id then tr = load(defs[key]) end
        if tr then
            if key == "Idle" then tr.Priority = Enum.AnimationPriority.Idle
            elseif key == "Walk" or key == "Run" or key == "Climb" or key == "Swim" or key == "SwimIdle" then
                tr.Priority = Enum.AnimationPriority.Movement
            elseif key == "Sit" then tr.Priority = Enum.AnimationPriority.Action4
            else tr.Priority = Enum.AnimationPriority.Action end
            tr.Looped = (key ~= "Jump")
            tracks[key] = tr
        end
    end

    local drv = { tracks = tracks }
    local activeKey = nil
    local activeEmote = nil -- { real = track karakter asli, clone = track model }

    function drv.stopEmote()
        local e = activeEmote
        activeEmote = nil
        if e and e.clone then pcall(function() e.clone:Stop(0.1) end) end
    end

    function drv.count()
        local n = 0
        for _ in pairs(tracks) do n += 1 end
        return n
    end

    function drv.stop()
        for _, t in pairs(tracks) do pcall(function() t:Stop(0.1) end) end
    end

    function drv.update()
        local root = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
        local moveSpeed, vy, total = 0, 0, 0
        if root then
            local v = root.AssemblyLinearVelocity
            moveSpeed = Vector3.new(v.X, 0, v.Z).Magnitude
            vy = v.Y
            total = v.Magnitude
        end
        local state = hum:GetState()
        local seated = hum.Sit or hum.SeatPart ~= nil or state == Enum.HumanoidStateType.Seated

        if activeEmote then
            local intentional = hum.MoveDirection.Magnitude > 0.05 and moveSpeed > 1.2
            if seated or intentional
                or state == Enum.HumanoidStateType.Jumping
                or state == Enum.HumanoidStateType.Freefall
                or state == Enum.HumanoidStateType.Climbing
                or state == Enum.HumanoidStateType.Swimming then
                drv.stopEmote()
            end
        end

        local desired, climbSpeed = "Idle", 0
        if seated then
            desired = "Sit"
        elseif state == Enum.HumanoidStateType.Climbing then
            desired = "Climb"
            if vy > 0.1 then climbSpeed = math.clamp(vy / 8, 0.4, 2)
            elseif vy < -0.1 then climbSpeed = -math.clamp(math.abs(vy) / 8, 0.4, 2) end
        elseif state == Enum.HumanoidStateType.Swimming then
            desired = (total > 0.75) and "Swim" or "SwimIdle"
        elseif state == Enum.HumanoidStateType.Jumping then
            desired = "Jump"
        elseif state == Enum.HumanoidStateType.Freefall then
            local jt = tracks.Jump
            desired = (activeKey == "Jump" and jt and jt.IsPlaying and vy > 0.1) and "Jump" or "Fall"
        elseif moveSpeed > 1.2 then
            desired = (moveSpeed > 12 and tracks.Run) and "Run" or "Walk"
        end

        if not tracks[desired] then
            if desired == "SwimIdle" then desired = tracks.Swim and "Swim" or (tracks.Idle and "Idle" or "Walk")
            elseif desired == "Swim" then desired = tracks.SwimIdle and "SwimIdle" or (tracks.Walk and "Walk" or "Idle")
            elseif desired == "Run" then desired = "Walk" end
            if not tracks[desired] then desired = "Idle" end
        end

        local active = activeKey and tracks[activeKey]
        local want = tracks[desired]
        local sameAsset = active and want and active.Animation and want.Animation
            and active.Animation.AnimationId == want.Animation.AnimationId

        local function playWant()
            if desired == "Climb" then
                pcall(function() want:Play(0.15, 1, 0) end)
                if want.Length > 0 then
                    pcall(function() want.TimePosition = (climbSpeed < 0) and math.max(want.Length - 0.001, 0) or 0 end)
                end
                pcall(function() want:AdjustSpeed(climbSpeed) end)
            else
                pcall(function() want:Play(0.15) end)
            end
        end

        if activeKey ~= desired and not sameAsset then
            if active then pcall(function() active:Stop(0.15) end) end
            activeKey = desired
            if want then playWant() end
        elseif want and not want.IsPlaying then
            activeKey = desired
            playWant()
        end

        local cur = activeKey and tracks[activeKey]
        if cur and cur.IsPlaying then
            if activeKey == "Walk" or activeKey == "Run" then
                pcall(function() cur:AdjustSpeed(math.clamp(moveSpeed / 14, 0.6, 2)) end)
            elseif activeKey == "Climb" then
                pcall(function() cur:AdjustSpeed(climbSpeed) end)
            elseif activeKey == "Swim" or activeKey == "SwimIdle" then
                local sp = isR6 and math.clamp(total / 12, 0.5, 1.8) or math.clamp(total / 10, 0.6, 2)
                if activeKey == "SwimIdle" and total < 0.5 then sp = 1 end
                pcall(function() cur:AdjustSpeed(sp) end)
            end
        end
    end

    -- tiru emote dari karakter asli
    local LOCO = { idle = true, walk = true, run = true, jump = true, fall = true, climb = true,
        swim = true, swimidle = true, sit = true, seated = true, tool = true, toolnone = true,
        toolnoneanim = true, toolslash = true, toollunge = true, slash = true, lunge = true }
    local function norm(n) return (string.lower(tostring(n or "")):gsub("[%s_%-]", "")) end
    local function parseId(v)
        local d = tostring(v or ""):match("%d+")
        return d and tonumber(d) or nil
    end
    local known = {}
    for _, id in pairs(ids) do
        local n = parseId(id)
        if n then known[n] = true end
    end
    for _, id in pairs(defs) do
        local n = parseId(id)
        if n then known[n] = true end
    end

    local function isLocomotion(anim)
        local n = parseId(anim.AnimationId)
        if n and known[n] then return true end
        if LOCO[norm(anim.Name)] then return true end
        local parent = anim.Parent
        while parent and parent ~= char do
            if parent:IsA("Tool") or LOCO[norm(parent.Name)] then return true end
            parent = parent.Parent
        end
        return false
    end

    local function okPriority(pr)
        return pr == Enum.AnimationPriority.Core or pr == Enum.AnimationPriority.Action
            or pr == Enum.AnimationPriority.Action2 or pr == Enum.AnimationPriority.Action3
            or pr == Enum.AnimationPriority.Action4
    end

    local function catch(realTrack)
        if not (animator and animator.Parent) then return end
        if not (realTrack and realTrack.IsPlaying) then return end
        local anim = realTrack.Animation
        if not anim or isLocomotion(anim) or not okPriority(realTrack.Priority) then return end
        if activeEmote and activeEmote.real == realTrack then return end
        local n = parseId(anim.AnimationId)
        if not n then return end

        drv.stopEmote()
        local a = Instance.new("Animation")
        a.AnimationId = "rbxassetid://" .. n
        local okL, tr = pcall(function() return animator:LoadAnimation(a) end)
        if not okL or not tr then return end
        tr.Priority = Enum.AnimationPriority.Action
        tr.Looped = realTrack.Looped
        pcall(function() tr:Play(0.1, 1, 1) end)
        activeEmote = { real = realTrack, clone = tr }

        task.spawn(function()
            for _ = 1, 6 do
                if not (realTrack.IsPlaying and tr.IsPlaying) then return end
                if realTrack.Length > 0 and tr.Length > 0 then
                    local phase = math.clamp(realTrack.TimePosition / realTrack.Length, 0, 0.999)
                    pcall(function() tr.TimePosition = phase * tr.Length end)
                    return
                end
                RunService.Heartbeat:Wait()
            end
        end)

        realTrack.Stopped:Connect(function()
            task.delay(0.12, function()
                if activeEmote and activeEmote.real == realTrack then drv.stopEmote() end
            end)
        end)
    end

    -- pasang pendengar pada Animator karakter asli; kembalikan daftar koneksi untuk dibersihkan
    function drv.bindEmotes(realAnimator)
        local conns = {}
        if not realAnimator then return conns end
        local okP, playing = pcall(function() return realAnimator:GetPlayingAnimationTracks() end)
        if okP then
            for _, t in ipairs(playing) do task.defer(catch, t) end
        end
        table.insert(conns, realAnimator.AnimationPlayed:Connect(function(t)
            task.defer(catch, t)
        end))
        return conns
    end

    return drv
end

UTIL.slice()
function AK.stopFallbackAnim()
    AK.token += 1
end

function AK.startFallbackAnim(char, hum, customIds)
    AK.token += 1
    local my = AK.token
    task.spawn(function()
        local an = hum:FindFirstChildOfClass("Animator")
        if not an then
            an = Instance.new("Animator")
            an.Parent = hum
        end
        local isR6 = hum.RigType == Enum.HumanoidRigType.R6
        local drv = AK.newDriver(an, customIds or AK.resolveIds(nil, nil, isR6), isR6, char, hum)
        local mine = {}
        for _, t in pairs(drv.tracks) do mine[t] = true end
        while AK.token == my and char.Parent and hum.Parent and isAlive(hum) do
            local okT, playing = pcall(function() return an:GetPlayingAnimationTracks() end)
            if okT then
                for _, t in ipairs(playing) do
                    if not mine[t] then drv.stop() return end
                end
            end
            drv.update()
            task.wait(0.05)
        end
        drv.stop()
    end)
end

UTIL.slice()
function AK.toggleAnimate(char)
    local animate = char:FindFirstChild("Animate")
    if animate and (animate:IsA("LocalScript") or animate:IsA("Script")) then
        pcall(function() animate.Disabled = true end)
        task.wait(0.1)
        pcall(function() animate.Disabled = false end)
        return true
    end
    return false
end

function AK.refreshAnimations(char, hum)
    if not (char and char.Parent and hum and hum.Parent) then return end
    AK.stopFallbackAnim()
    local an = hum:FindFirstChildOfClass("Animator")
    if an then
        local ok, tracks = pcall(function() return an:GetPlayingAnimationTracks() end)
        if ok then
            for _, t in ipairs(tracks) do pcall(function() t:Stop(0) end) end
        end
    end
    AK.toggleAnimate(char)
    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Landed) end)

    task.delay(1.2, function()
        if not (char.Parent and hum.Parent and isAlive(hum)) then return end
        if AK.countTracks(hum) > 0 then return end
        AK.toggleAnimate(char)
        task.wait(1)
        if char.Parent and hum.Parent and isAlive(hum) and AK.countTracks(hum) == 0 then
            AK.startFallbackAnim(char, hum,
                (UTIL.packMaps and AK.packIds) and AK.packIds(UTIL.packMaps, hum.RigType == Enum.HumanoidRigType.R6) or nil)
        end
    end)
    -- pasang ulang paket animasi dari tab EMOTE (ApplyDescription / bundle me-reset folder Animate)
    if UTIL.reapplyEmoteAnim then pcall(UTIL.reapplyEmoteAnim) end
end

UTIL.slice()
function AK.isStiff(joints)
    local n, nl, movedAny, movedLimb = 0, 0, false, false
    for i = 1, #joints do
        local j = joints[i][1]
        if j.Parent and j.Name ~= "Root" and j.Name ~= "RootJoint" then
            local ln = string.lower(j.Name)
            local isLimb = ln:find("shoulder") or ln:find("elbow") or ln:find("wrist")
                or ln:find("hip") or ln:find("knee") or ln:find("ankle")
            local t = j.Transform
            local rx, ry, rz = t:ToEulerAnglesXYZ()
            local moved = t.Position.Magnitude > 0.002 or math.abs(rx) + math.abs(ry) + math.abs(rz) > 0.004
            -- gerakan buatan script game (angkat barbel dll) sering lewat C0 / C1, bukan Transform
            local c0i, c1i = joints[i][3], joints[i][4]
            if not moved and ((c0i and j.C0 ~= c0i) or (c1i and j.C1 ~= c1i)) then moved = true end
            n += 1
            if moved then movedAny = true end
            if isLimb then
                nl += 1
                if moved then movedLimb = true end
            end
        end
    end
    if nl > 0 then return not movedLimb end
    return n > 0 and not movedAny
end

function AK.watchPose(char, hum, joints, alive)
    local bad, tries, disabledAnimate = 0, 0, false
    task.wait(2.5) -- beri waktu animasi mulai dulu
    while alive() and char.Parent and hum.Parent and isAlive(hum) do
        if char:FindFirstChildOfClass("Tool") then bad = 0
        elseif AK.isStiff(joints) then bad += 1 else bad = 0 end
        if bad >= 3 and tries < 3 then
            bad = 0
            tries += 1
            local an = hum:FindFirstChildOfClass("Animator")
            if an then
                local okT, tracks = pcall(function() return an:GetPlayingAnimationTracks() end)
                if okT then for _, t in ipairs(tracks) do pcall(function() t:Stop(0) end) end end
            end
            if tries == 1 then
                AK.toggleAnimate(char)
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.Landed) end)
            else
                local animate = char:FindFirstChild("Animate")
                if animate then
                    pcall(function() animate.Disabled = true end)
                    disabledAnimate = true
                end
                AK.startFallbackAnim(char, hum,
                    UTIL.packMaps and AK.packIds(UTIL.packMaps, hum.RigType == Enum.HumanoidRigType.R6) or nil)
            end
        end
        task.wait(0.5)
    end
    if disabledAnimate then
        AK.stopFallbackAnim()
        local animate = char.Parent and char:FindFirstChild("Animate")
        if animate then pcall(function() animate.Disabled = false end) end
    end
end

-- pakai avatar secara lokal
UTIL.slice()
task.wait()
local origDesc, origChar = nil, nil
local lastStartAt = 0
local busy = false

local function restoreOriginal()
    local oc, od = origChar, origDesc
    origChar, origDesc = nil, nil
    if oc and od and oc.Parent and UTIL.char() == oc then
        local h = oc:FindFirstChildOfClass("Humanoid")
        if h then
            task.spawn(function()
                pcall(function() h:ApplyDescription(od) end)
                pcall(function() oc:SetAttribute("INORHub_Avatar", nil) end)
                task.wait(0.15)
                AK.refreshAnimations(oc, h)
            end)
        end
    end
end

local function stopTryOn(keepEntry)
    tryToken += 1
    AK.stopFallbackAnim()
    busy = false
    for _, c in ipairs(tryConns) do c:Disconnect() end
    table.clear(tryConns)
    if tryModel then tryModel:Destroy() tryModel = nil end
    for inst, tr in pairs(hidden) do
        if inst.Parent then pcall(function() inst.Transparency = tr end) end
    end
    table.clear(hidden)
    if not keepEntry then
        restoreOriginal()
        currentEntry = nil
    end
    refreshWearUI()
end

UTIL.slice()
local function tryNative(entry, char, rHum, token)
    if origChar ~= char then
        local okD, d = pcall(function() return rHum:GetAppliedDescription() end)
        origDesc = okD and d or nil
        origChar = char
    end
    local desc = buildDescription(entry.data)
    AK.copyAnimProps(origDesc, desc)
    local okA = pcall(function() rHum:ApplyDescription(desc) end)
    if not okA then
        origChar, origDesc = nil, nil
        return false
    end
    task.wait(0.15)
    AK.refreshAnimations(char, rHum)
    if token ~= tryToken or UTIL.char() ~= char then
        if not currentEntry then restoreOriginal() end -- dilepas selagi memuat
        return true
    end
    pcall(function() char:SetAttribute("INORHub_Avatar", entry.id) end)
    setStatus("Memakai: " .. entry.name, C.on)
    return true
end

local function runClone(entry, char, rHum, rHrp, token)
    local desc = buildDescription(entry.data)
    local rigType = rHum.RigType
    local ok, model = pcall(function()
        local okA, m = pcall(function()
            return Players:CreateHumanoidModelFromDescriptionAsync(desc, rigType)
        end)
        if okA and m then return m end
        return Players:CreateHumanoidModelFromDescription(desc, rigType)
    end)
    pcall(function() desc:Destroy() end)

    -- dibatalkan / respawn selagi memuat
    if token ~= tryToken or UTIL.char() ~= char then
        if ok and model then model:Destroy() end
        return true -- dibatalkan, bukan gagal
    end
    local cHum = ok and model and model:FindFirstChildOfClass("Humanoid")
    local cHrp = ok and model and model:FindFirstChild("HumanoidRootPart")
    if not (cHum and cHrp) then
        if ok and model then model:Destroy() end
        return false
    end

    model.Name = "INORHub_AvatarClone"

    local isR6 = (rigType == Enum.HumanoidRigType.R6)
    local animIds = AK.resolveIds(model, entry.data and entry.data.anims, isR6)

    pcall(function() cHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end)
    pcall(function() cHum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff end)
    pcall(function() cHum.RequiresNeck = false end)
    pcall(function() cHum.AutomaticScalingEnabled = false end)
    pcall(function() cHum.EvaluateStateMachine = false end)
    pcall(function()
        for _, st in ipairs(Enum.HumanoidStateType:GetEnumItems()) do
            if st ~= Enum.HumanoidStateType.None then cHum:SetStateEnabled(st, false) end
        end
        cHum:ChangeState(Enum.HumanoidStateType.None)
    end)
    pcall(function() cHum.WalkSpeed = 0 end)
    pcall(function() cHum.AutoRotate = false end)
    setupCollisionGroup()

    local cloneParts = {}
    local function prep(d)
        if d:IsA("BasePart") then
            pcall(function() d.CollisionGroup = AV_GROUP end)
            d.Anchored = (d == cHrp)
            d.CanCollide = false
            d.CanTouch = false
            d.CanQuery = false
            d.Massless = true
            table.insert(cloneParts, d)
        elseif d:IsA("Script") or d:IsA("LocalScript") then
            pcall(function() d.Disabled = true end)
        end
    end
    for _, d in ipairs(model:GetDescendants()) do prep(d) end
    table.insert(tryConns, model.DescendantAdded:Connect(function(d)
        if d:IsA("BasePart") then
            pcall(function() d.CollisionGroup = AV_GROUP end)
            d.CanCollide = false
            d.CanQuery = false
            d.CanTouch = false
            d.Massless = true
            table.insert(cloneParts, d)
        end
    end))

    cHrp.CFrame = rHrp.CFrame
    model.Parent = Workspace
    tryModel = model
    RunService.Heartbeat:Wait() -- biarkan rig menyatu dulu
    if token ~= tryToken or UTIL.char() ~= char or not model.Parent then
        if model.Parent then model:Destroy() end
        if tryModel == model then tryModel = nil end
        return true
    end

    if entry.onModel then pcall(entry.onModel, model) end

    local cAnimator = cHum:FindFirstChildOfClass("Animator")
    if not cAnimator then
        cAnimator = Instance.new("Animator")
        cAnimator.Parent = cHum
    end
    local drv, useAnim = nil, false
    if not entry.copyPose then
        drv = AK.newDriver(cAnimator, animIds, isR6, char, rHum)
        useAnim = drv.count() > 0
        if useAnim then
            local rAnimator = rHum:FindFirstChildOfClass("Animator")
            for _, c in ipairs(drv.bindEmotes(rAnimator)) do table.insert(tryConns, c) end
        end
    end
    local joints = useAnim and {} or buildJointPairs(char, model) -- cadangan: salin pose sendi

    -- MODE BONEKA (default untuk model katalog): setiap bagian badan model ditaruh LANGSUNG di posisi dunia
    -- bagian badan karakter asli (lengkap dengan semua gerakan tambahan buatan game: jongkok, miring, angkat
    -- barbel, constraint, dll), tanpa lewat animasi / sendi. false = cara lama (salin sendi).
    local PUPPET_MODE = true
    local PUPPET = PUPPET_MODE and entry.copyPose and not useAnim and #joints > 0
    local puppet = {}
    if PUPPET then
        -- PERBAIKAN BUNDLE: sendi diurutkan dari akar (HumanoidRootPart) ke ujung, lalu tiap bagian badan model
        -- dipasang RELATIF terhadap induknya di model itu sendiri (bukan di titik sendi karakter asli).
        -- Jadi bundle dengan proporsi / ukuran badan berbeda dari karakter asli tetap menyatu rapi
        -- (lengan tidak lepas / melebar dari badan lagi).
        local byPart0 = {}
        for i = 1, #joints do
            local rm, cm = joints[i][1], joints[i][2]
            if rm.Part0 and rm.Part1 and cm.Part0 and cm.Part1
                and cm.Part0:IsA("BasePart") and cm.Part1:IsA("BasePart") then
                local list = byPart0[cm.Part0]
                if not list then list = {} byPart0[cm.Part0] = list end
                list[#list + 1] = { rm, cm }
            end
        end
        local queue, qi, seenP = { cHrp }, 1, { [cHrp] = true }
        while qi <= #queue do
            local p0 = queue[qi]
            qi += 1
            for _, e in ipairs(byPart0[p0] or {}) do
                local c1 = e[2].Part1
                if not seenP[c1] then
                    seenP[c1] = true
                    puppet[#puppet + 1] = e
                    queue[#queue + 1] = c1
                end
            end
        end
        for i = 1, #puppet do
            local cm = puppet[i][2]
            pcall(function() cm.Enabled = false end) -- lepas sendi model: posisi bagian badan diatur langsung
            pcall(function() cm.Part1.Anchored = true end)
        end
        if #puppet == 0 then PUPPET = false end
    end
    -- HALUSKAN: aksesoris / baju berlapis model (rambut, rompi, dll) menempel lewat Weld pada bagian badan yang
    -- diposisikan manual. Weld baru ikut bergerak di langkah fisika berikutnya (telat 1 frame -> terlihat bergetar /
    -- tertinggal). Jadi posisi gagang aksesoris dihitung langsung di frame yang sama dengan badan.
    local accW, accSeen = {}, {}
    local function addAccW(d)
        if accSeen[d] or not d:IsA("Weld") then return end
        if not d:FindFirstAncestorOfClass("Accessory") then return end
        accSeen[d] = true
        accW[#accW + 1] = d
    end
    if PUPPET then
        for _, d in ipairs(model:GetDescendants()) do addAccW(d) end
        table.insert(tryConns, model.DescendantAdded:Connect(function(d)
            task.defer(function() if d.Parent then addAccW(d) end end)
        end))
    end
    local function puppetStep()
        cHrp.CFrame = rHrp.CFrame * CFrame.new(0, (cHum.HipHeight + cHrp.Size.Y / 2) - (rHum.HipHeight + rHrp.Size.Y / 2), 0)
        for i = 1, #puppet do
            local e = puppet[i]
            local rm, cm = e[1], e[2]
            local rp0, rp1, cp0, cp1 = rm.Part0, rm.Part1, cm.Part0, cm.Part1
            if rp0 and rp1 and rp0.Parent and rp1.Parent and cp0 and cp1 and cp0.Parent and cp1.Parent then
                -- pose nyata sendi karakter asli (animasi + efek script game), dipakai di sendi model katalog
                local pose = (rp0.CFrame * rm.C0):Inverse() * (rp1.CFrame * rm.C1)
                cp1.CFrame = cp0.CFrame * cm.C0 * pose * cm.C1:Inverse()
            end
        end
        for i = #accW, 1, -1 do
            local w = accW[i]
            local p0, p1 = w.Parent and w.Part0, w.Parent and w.Part1
            if p0 and p1 then
                local h0 = p0.Parent and p0.Parent:IsA("Accessory") and p0.Name == "Handle"
                local h1 = p1.Parent and p1.Parent:IsA("Accessory") and p1.Name == "Handle"
                if h0 and not h1 then
                    p0.CFrame = p1.CFrame * w.C1 * w.C0:Inverse()
                elseif h1 and not h0 then
                    p1.CFrame = p0.CFrame * w.C0 * w.C1:Inverse()
                end
            else
                accSeen[w] = nil
                table.remove(accW, i)
            end
        end
    end

    -- true (default) = track animasi karakter asli diputar ulang di model katalog (ini yang menggerakkan model).
    -- Salinan sendi (syncPose) berjalan setelahnya dan menambahkan gerakan buatan script game (C0 / C1).
    local MIRROR_TRACKS = true
    local mirrorTracks = {}
    local function mirrorStep()
        local rAn = rHum:FindFirstChildOfClass("Animator")
        if not (rAn and cAnimator and cAnimator.Parent) then return end
        local okP, playing = pcall(function() return rAn:GetPlayingAnimationTracks() end)
        if not okP then return end
        local alive = {}
        for _, rt in ipairs(playing) do
            local okA, id = pcall(function() return rt.Animation.AnimationId end)
            if okA and id and id ~= "" then
                alive[rt] = true
                local ct = mirrorTracks[rt]
                if not ct then
                    local a = Instance.new("Animation")
                    a.AnimationId = id
                    local okL, tr = pcall(function() return cAnimator:LoadAnimation(a) end)
                    if okL and tr then
                        ct = tr
                        mirrorTracks[rt] = tr
                        pcall(function() tr.Priority = rt.Priority end)
                        pcall(function() tr.Looped = rt.Looped end)
                        pcall(function() tr:Play(0, math.max(rt.WeightCurrent, 0.001), rt.Speed) end)
                    else
                        mirrorTracks[rt] = false
                    end
                end
                if ct then
                    if not ct.IsPlaying then pcall(function() ct:Play(0.1, math.max(rt.WeightCurrent, 0.001), rt.Speed) end) end
                    pcall(function() ct:AdjustWeight(math.max(rt.WeightCurrent, 0.001), 0) end)
                    pcall(function() ct:AdjustSpeed(rt.Speed) end)
                    pcall(function()
                        if rt.Length > 0 and ct.Length > 0 and math.abs(rt.TimePosition - ct.TimePosition) > 0.2 then
                            ct.TimePosition = math.min(rt.TimePosition, ct.Length)
                        end
                    end)
                end
            end
        end
        for rt, ct in pairs(mirrorTracks) do
            if not alive[rt] then
                mirrorTracks[rt] = nil
                if ct then pcall(function() ct:Stop(0.15) end) end
            end
        end
    end

    -- SINKRON SENDI: sendi karakter asli disalin ke model katalog (urutan sama seperti v3), ditambah perubahan C0 / C1
    -- yang dibuat script game (angkat barbel, pose tool, efek, dll). Jadi bundle / bagian badan bundle tidak
    -- lagi "menutup" gerakan: yang tampil sama persis dengan karakter asli.
    local function syncPose()
        for i = 1, #joints do
            local j = joints[i]
            local rm, cm = j[1], j[2]
            if rm.Parent and cm.Parent then
                -- Transform di model katalog ditimpa animator-nya sendiri, jadi gerakan yang TIDAK ikut
                -- terputar di sana (animasi / script game seperti angkat barbel) ditanam lewat C0:
                -- C0' * Tmodel = C0 * Treal  =>  C0' = C0 * Treal * Tmodel^-1  (selisih ~0 kalau sudah sama)
                -- pose sendi asli: pakai Transform; kalau bagian badan asli ternyata digeser game lewat cara lain
                -- (constraint / CFrame langsung / sendi diubah), pakai pose nyata dari posisi kedua bagian badannya.
                local treal = rm.Transform
                local p0, p1 = rm.Part0, rm.Part1
                if p0 and p1 and p0.Parent and p1.Parent then
                    local te = (p0.CFrame * rm.C0):Inverse() * (p1.CFrame * rm.C1)
                    local dd = treal:Inverse() * te
                    if dd.Position.Magnitude > 0.05
                        or (dd.RightVector - Vector3.xAxis).Magnitude > 0.05
                        or (dd.UpVector - Vector3.yAxis).Magnitude > 0.05 then
                        treal = te
                    end
                end
                local dx = treal * cm.Transform:Inverse()
                local moved = dx.Position.Magnitude > 0.001
                    or (dx.RightVector - Vector3.xAxis).Magnitude > 0.002
                    or (dx.UpVector - Vector3.yAxis).Magnitude > 0.002
                local c0, c1 = rm.C0, rm.C1
                local base0, ch0 = j[5], false
                if j[3] and c0 ~= j[3] then
                    base0 = j[5] * (j[3]:Inverse() * c0)
                    ch0 = true
                end
                if moved or ch0 or j.m0 then
                    cm.C0 = moved and (base0 * dx) or base0
                end
                j.m0 = (moved or ch0) or nil
                if j[4] and c1 ~= j[4] then
                    cm.C1 = j[6] * (j[4]:Inverse() * c1)
                    j.m1 = true
                elseif j.m1 then
                    cm.C1 = j[6]
                    j.m1 = nil
                end
            end
        end
    end
    local lastColT = 0
    table.insert(tryConns, RunService.Heartbeat:Connect(function()
        local t = os.clock()
        if t - lastColT < 0.1 then return end
        lastColT = t
        for i = 1, #cloneParts do
            local p = cloneParts[i]
            if p and p.CanCollide then p.CanCollide = false end
        end
    end))

    -- nama bagian badan asli: hanya ini (dan aksesoris avatar yang ada juga di model katalog) yang disembunyikan.
    -- Item buatan GAME (aksesoris event, sayap, aura, efek, tool) tetap tampil dan ikut bergerak bersama karakter asli.
    local BODY_NAMES = {
        Head = true, UpperTorso = true, LowerTorso = true, Torso = true,
        LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
        RightUpperArm = true, RightLowerArm = true, RightHand = true,
        LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
        RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
        ["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true,
    }
    local function handleSig(acc)
        local h = acc:FindFirstChild("Handle")
        if not h then return nil end
        if h:IsA("MeshPart") then return tostring(h.MeshId) end
        local sm = h:FindFirstChildOfClass("SpecialMesh")
        return sm and tostring(sm.MeshId) or nil
    end
    local function cloneHasAcc(acc)
        local sig = handleSig(acc)
        for _, a in ipairs(model:GetChildren()) do
            if a:IsA("Accessory") then
                if a.Name == acc.Name then return true end
                if sig and sig ~= "" and handleSig(a) == sig then return true end
            end
        end
        return false
    end
    local function gameOwned(d)
        if not (UTIL.gameItems and UTIL.gameItems.on) then return false end
        local top = d
        while top.Parent and top.Parent ~= char do top = top.Parent end
        if top.Parent ~= char then return false end
        if top:GetAttribute("INORHub") then return false end
        if top:IsA("Accessory") then
            local okT, tn = pcall(function() return top.AccessoryType.Name end)
            local st = UTIL.stripTypes and UTIL.stripTypes()
            if okT and st and st[tn] then return false end -- sengaja dilepas lewat katalog
            if okT and (tn == "Hair" or tn == "Eyebrow" or tn == "Eyelash") then return false end -- diganti rambut / alis model katalog
            return not cloneHasAcc(top)
        end
        if top:IsA("BasePart") then return not BODY_NAMES[top.Name] end
        if top:IsA("Model") or top:IsA("Folder") then return true end
        return false
    end
    local function hideInst(d)
        if (d:IsA("BasePart") and d.Name ~= "HumanoidRootPart")
            or d:IsA("Decal") or d:IsA("Texture") then
            if d:FindFirstAncestorOfClass("Tool") then return end
            if gameOwned(d) then return end
            if hidden[d] == nil then hidden[d] = UTIL.recOrig(d) end
            d.Transparency = 1
        end
    end
    for _, d in ipairs(char:GetDescendants()) do hideInst(d) end
    table.insert(tryConns, char.DescendantAdded:Connect(function(d)
        task.defer(hideInst, d)
    end))
    table.insert(tryConns, rHum.Died:Connect(function()
        stopTryOn(true)
        setStatus("Karakter mati. Avatar dipasang lagi saat respawn.", C.sub)
    end))

    local lastClose, lastEnforce, headC = false, 0, nil
    table.insert(tryConns, RunService.RenderStepped:Connect(function()
        if not (cHrp.Parent and rHrp.Parent) then return end

        local off = (cHum.HipHeight + cHrp.Size.Y / 2) - (rHum.HipHeight + rHrp.Size.Y / 2)
        cHrp.CFrame = rHrp.CFrame * CFrame.new(0, off, 0)

        -- kamera orang pertama: sembunyikan model supaya tidak menutupi layar
        local cam = Workspace.CurrentCamera
        local head = headC
        if not (head and head.Parent == model) then head = model:FindFirstChild("Head") headC = head end
        if cam and head then
            local close = (cam.CFrame.Position - head.Position).Magnitude < 1.5
            if close ~= lastClose then
                lastClose = close
                for _, p in ipairs(cloneParts) do
                    p.LocalTransparencyModifier = close and 1 or 0
                end
            end
        end

        if useAnim then drv.update() end

        local now = os.clock()
        if now - lastEnforce > 0.3 then
            lastEnforce = now
            for inst in pairs(hidden) do
                if inst.Parent and inst.Transparency ~= 1 then inst.Transparency = 1 end
            end
        end
    end))

    -- salin pose di prioritas TERAKHIR: setelah semua script game (angkat barbel, pose tool, dll) selesai
    -- mengubah sendi karakter asli di frame yang sama, supaya model katalog tidak telat / tertimpa.
    local syncName = "INORHub_PoseSync_" .. tostring(token)
    pcall(function() RunService:UnbindFromRenderStep(syncName) end)
    RunService:BindToRenderStep(syncName, Enum.RenderPriority.Last.Value, function()
        if token ~= tryToken or not model.Parent then return end
        if PUPPET then
            puppetStep()
        elseif not useAnim then
            if MIRROR_TRACKS and entry.copyPose then pcall(mirrorStep) end
            syncPose()
        end
    end)
    table.insert(tryConns, { Disconnect = function()
        pcall(function() RunService:UnbindFromRenderStep(syncName) end)
    end })

    if entry.copyPose and not useAnim then
        task.spawn(AK.watchPose, char, rHum, joints, function()
            return token == tryToken and model.Parent ~= nil
        end)
        task.spawn(function()
            if PUPPET then return end -- model boneka tidak punya animasi sendiri, tidak ada yang perlu dicek kaku
            local cj = {} -- sendi MODEL katalog langsung
            for _, d in ipairs(model:GetDescendants()) do
                if d:IsA("Motor6D") and not d:FindFirstAncestorOfClass("Accessory") then cj[#cj + 1] = { d, nil, d.C0, d.C1 } end
            end
            local bad = 0
            task.wait(2)
            while token == tryToken and model.Parent and not useAnim do
                if char:FindFirstChildOfClass("Tool") then bad = 0
                elseif AK.isStiff(cj) then bad += 1 else bad = 0 end
                if bad >= 3 then
                    setStatus(("Model kaku terdeteksi (sendi %d/%d) - mencoba pemutar sendiri..."):format(#joints, #cj), C.orange)
                    local nd = AK.newDriver(cAnimator, AK.packIds(UTIL.packMaps, isR6), isR6, char, rHum)
                    if nd.count() > 0 then
                        drv, useAnim = nd, true
                        local rAnimator = rHum:FindFirstChildOfClass("Animator")
                        for _, c in ipairs(drv.bindEmotes(rAnimator)) do table.insert(tryConns, c) end
                        task.wait(2)
                    end
                    local bad2 = 0
                    for _ = 1, 4 do
                        if not (token == tryToken and model.Parent) then return end
                        if AK.isStiff(cj) then
                            bad2 += 1
                        else
                            bad2 = 0
                            break
                        end
                        task.wait(0.5)
                    end
                    if bad2 >= 4 and token == tryToken and UTIL.onCloneStiff then pcall(UTIL.onCloneStiff) end
                    break
                end
                task.wait(0.5)
            end
        end)
    end

    setStatus("Memakai: " .. entry.name .. (useAnim and " (+ animasi)" or (entry.copyPose and " (semua animasi)" or "")), C.on)
    return true
end

UTIL.slice()
local function startTryOn(entry)
    stopTryOn(true)
    local char = UTIL.char()
    local rHum = char and char:FindFirstChildOfClass("Humanoid")
    local rHrp = char and char:FindFirstChild("HumanoidRootPart")
    if not (rHum and rHrp) or not isAlive(rHum) then
        currentEntry = nil
        refreshWearUI()
        setStatus("Karakter belum siap.", C.orange)
        return
    end
    currentEntry = entry
    lastStartAt = os.clock()
    busy = true
    refreshWearUI()
    local token = tryToken
    setStatus("Memuat avatar...", C.sub)

    task.spawn(function()
        local okClone = runClone(entry, char, rHum, rHrp, token)
        if okClone == false and token == tryToken and UTIL.char() == char then
            if not tryNative(entry, char, rHum, token) and token == tryToken then
                currentEntry = nil
                refreshWearUI()
                setStatus("Gagal membuat avatar ini.", C.orange)
            end
        end
        if token == tryToken then busy = false end
    end)
end

UTIL.slice()
UTIL.startTryOn, UTIL.stopTryOn, UTIL.serializeDesc = startTryOn, stopTryOn, serializeDescription
function UTIL.cloneModel() return tryModel end
function UTIL.cloneEntryActive()
    local e = currentEntry
    return e ~= nil and tostring(e.id):sub(1, 8) == "catalog_"
end

-- respawn: avatar yang aktif dipasang lagi otomatis, sampai kamu melepasnya sendiri
track(Player.CharacterAdded:Connect(function(c)
    if not currentEntry then return end
    c:WaitForChild("Humanoid", 10)
    c:WaitForChild("HumanoidRootPart", 10)
    local t0 = os.clock()
    while not Player:HasAppearanceLoaded() and os.clock() - t0 < 8 do task.wait(0.2) end
    task.wait(0.5)
    if currentEntry and UTIL.char() == c then startTryOn(currentEntry) end
end))

task.spawn(function()
    while ScreenGui.Parent do
        task.wait(1.5)
        local entry = currentEntry
        local char = UTIL.char()
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if entry and hum and isAlive(hum) and not busy and not tryModel
            and char:GetAttribute("INORHub_Avatar") ~= entry.id
            and os.clock() - lastStartAt > 6 then
            startTryOn(entry)
        end
    end
end)

-- menyimpan avatar
UTIL.slice()
local function addEntry(name, user, userId, data)
    local entry = {
        id = HttpService:GenerateGUID(false), name = name, user = user,
        userId = userId, data = data,
    }
    table.insert(avatars, 1, entry)
    saveAll()
    rebuildCards()
    return entry
end

task.wait()
local function descFromPlayer(p)
    local char = p.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        local ok, d = pcall(function() return hum:GetAppliedDescription() end)
        if ok and d then return d, false end
    end
    local ok, d = pcall(function() return Players:GetHumanoidDescriptionFromUserId(p.UserId) end)
    if ok and d then return d, true end
end

local function savePlayerAvatar(p, btn, idleText)
    task.spawn(function()
        local desc, fromWeb = descFromPlayer(p)
        if not desc then
            flash(btn, "GAGAL", C.off, 0.8, idleText, C.blue)
            setStatus("Tidak bisa mengambil avatar " .. p.DisplayName .. ".", C.orange)
            return
        end
        addEntry(p.DisplayName, p.Name, p.UserId, serializeDescription(desc))
        flash(btn, "TERSIMPAN ✓", C.on, 0.8, idleText, C.blue)
        setStatus(fromWeb and ("Tersimpan (avatar web): " .. p.DisplayName)
            or ("Tersimpan: " .. p.DisplayName), C.on)
    end)
end

UTIL.slice()
local function wearPlayerAvatar(p, btn, idleText, idleColor)
    task.spawn(function()
        local desc = descFromPlayer(p)
        if not desc then
            flash(btn, "GAGAL", C.off, 0.8, idleText, idleColor)
            setStatus("Tidak bisa mengambil avatar " .. p.DisplayName .. ".", C.orange)
            return
        end
        startTryOn({
            id = HttpService:GenerateGUID(false), name = p.DisplayName, user = p.Name,
            userId = p.UserId, data = serializeDescription(desc), temp = true,
        })
        flash(btn, "DIPAKAI ✓", C.on, 0.8, idleText, idleColor)
    end)
end

local function fetchUserAvatar(name)
    local okId, userId = pcall(function() return Players:GetUserIdFromNameAsync(name) end)
    if not (okId and userId) then return nil, "Username tidak ditemukan." end
    local okD, desc = pcall(function() return Players:GetHumanoidDescriptionFromUserId(userId) end)
    if not (okD and desc) then return nil, "Tidak bisa mengambil avatar username itu." end
    local okN, canon = pcall(function() return Players:GetNameFromUserIdAsync(userId) end)
    return desc, (okN and canon) or name, userId
end

-- daftar kartu avatar
local function createCard(entry, order)
    local card = new("Frame", {
        Size = UDim2.new(1, 0, 0, 94), BackgroundColor3 = C.panel,
        BorderSizePixel = 0, LayoutOrder = order,
    }, listFrame)
    round(card, 10)
    outline(card, Color3.new(1, 1, 1), 0.92)

    local thumb = new("ImageLabel", {
        Size = UDim2.new(0, 44, 0, 44), Position = UDim2.new(0, 8, 0, 8),
        BackgroundColor3 = C.bg, BorderSizePixel = 0,
        Image = thumbCache[entry.userId or 0] or "",
    }, card)
    round(thumb, 8)
    if entry.userId and not thumbCache[entry.userId] then
        task.spawn(function()
            local ok, url = pcall(function()
                return Players:GetUserThumbnailAsync(entry.userId,
                    Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
            end)
            if ok and url then
                thumbCache[entry.userId] = url
                if thumb.Parent then thumb.Image = url end
            end
        end)
    end

    local nameBox = new("TextBox", {
        Position = UDim2.new(0, 60, 0, 8), Size = UDim2.new(1, -68, 0, 22),
        BackgroundTransparency = 1, Text = entry.name, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd, BorderSizePixel = 0,
    }, card)
    local accCount = (entry.data and entry.data.acc) and #entry.data.acc or 0
    local sub = label(card, ("@%s · %d aksesori"):format(entry.user or "?", accCount), 10, C.sub)
    sub.Position = UDim2.new(0, 60, 0, 30)
    sub.Size = UDim2.new(1, -68, 0, 16)
    sub.TextTruncate = Enum.TextTruncate.AtEnd

    local wear = button(card, "WEAR", C.accent, UDim2.new(0, 8, 0, 56), UDim2.new(1, -124, 0, 28))
    local edit = button(card, "NAMA", C.panel2, UDim2.new(1, -110, 0, 56), UDim2.new(0, 48, 0, 28))
    local del = button(card, "HAPUS", Color3.fromRGB(95, 30, 40), UDim2.new(1, -56, 0, 56), UDim2.new(0, 48, 0, 28))
    edit.TextSize = 10
    del.TextSize = 10
    cardWear[entry] = wear

    wear.MouseButton1Click:Connect(function()
        if currentEntry == entry then
            stopTryOn(false)
            setStatus("Avatar dilepas.", C.sub)
        else
            startTryOn(entry)
        end
    end)

    edit.MouseButton1Click:Connect(function() nameBox:CaptureFocus() end)
    nameBox.FocusLost:Connect(function()
        local txt = nameBox.Text:match("^%s*(.-)%s*$"):sub(1, 40)
        if txt == "" then
            nameBox.Text = entry.name
        else
            entry.name = txt
            nameBox.Text = txt
            saveAll()
            refreshWearUI()
        end
    end)

    local confirming = false
    del.MouseButton1Click:Connect(function()
        if not confirming then
            confirming = true
            del.Text = "YAKIN?"
            task.delay(2, function()
                if del.Parent and confirming then
                    confirming = false
                    del.Text = "HAPUS"
                end
            end)
            return
        end
        if currentEntry == entry then stopTryOn(false) end
        for i, e in ipairs(avatars) do
            if e == entry then table.remove(avatars, i) break end
        end
        saveAll()
        rebuildCards()
        setStatus("Avatar dihapus.", C.sub)
    end)
end

UTIL.slice()
rebuildCards = function()
    for _, ch in ipairs(listFrame:GetChildren()) do
        if ch:IsA("GuiObject") then ch:Destroy() end
    end
    table.clear(cardWear)
    local q = searchBox.Text:lower()
    local shown = 0
    for _, entry in ipairs(avatars) do
        if q == "" or entry.name:lower():find(q, 1, true)
            or (entry.user or ""):lower():find(q, 1, true) then
            shown += 1
            createCard(entry, shown)
        end
    end
    listHead.Text = ("AVATAR TERSIMPAN (%d)"):format(#avatars)
    if shown == 0 then
        local empty = label(listFrame, #avatars == 0 and "Belum ada avatar tersimpan." or "Tidak ada yang cocok.",
            11, C.sub, Enum.TextXAlignment.Center)
        empty.Size = UDim2.new(1, 0, 0, 28)
    end
    refreshWearUI()
end

local function refreshDdHeader()
    local n = (pickedPlayer and pickedPlayer.Parent) and pickedPlayer.DisplayName or "PILIH PLAYER"
    ddHeader.Text = n .. "  (" .. ddCount .. ")  " .. (ddOpen and "–" or "+")
end

local function rebuildDd()
    for _, ch in ipairs(ddList:GetChildren()) do
        if ch:IsA("GuiObject") then ch:Destroy() end
    end
    if pickedPlayer and not pickedPlayer.Parent then pickedPlayer = nil end
    local count = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player then
            count += 1
            local item = button(ddList, "",
                p == pickedPlayer and C.accent or C.panel2, UDim2.new(), UDim2.new(1, 0, 0, 34))
            item.LayoutOrder = count

            -- foto avatar (bulat)
            local avatar = new("ImageLabel", {
                Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(0, 6, 0.5, -13),
                BackgroundColor3 = C.bg, BorderSizePixel = 0, Image = thumbCache[p.UserId] or "",
            }, item)
            round(avatar, 13)

            -- teks: nama | username
            local nameLbl = label(item, p.DisplayName .. " | " .. p.Name, 11, C.text)
            nameLbl.Size = UDim2.new(1, -44, 1, 0)
            nameLbl.Position = UDim2.new(0, 38, 0, 0)
            nameLbl.TextTruncate = Enum.TextTruncate.AtEnd

            if not thumbCache[p.UserId] then
                task.spawn(function()
                    local ok, url = pcall(function()
                        return Players:GetUserThumbnailAsync(p.UserId,
                            Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
                    end)
                    if ok and url then
                        thumbCache[p.UserId] = url
                        if avatar.Parent then avatar.Image = url end
                    end
                end)
            end

            item.MouseButton1Click:Connect(function()
                pickedPlayer = p
                ddOpen = false
                ddList.Visible = false
                rebuildDd()
            end)
        end
    end
    if count == 0 then
        local empty = label(ddList, "Tidak ada player lain di map", 11, C.sub, Enum.TextXAlignment.Center)
        empty.Size = UDim2.new(1, 0, 0, 28)
    end
    ddCount = count
    ddList.Size = UDim2.new(1, 0, 0, math.clamp(math.max(count, 1) * 38 + 8, 40, 170))
    refreshDdHeader()
end

UTIL.slice()
ddHeader.MouseButton1Click:Connect(function()
    ddOpen = not ddOpen
    rebuildDd()
    ddList.Visible = ddOpen
    refreshDdHeader()
end)
track(Players.PlayerAdded:Connect(function() rebuildDd() end))
track(Players.PlayerRemoving:Connect(function() task.delay(0.1, rebuildDd) end))

-- tombol
wearBtn.MouseButton1Click:Connect(function()
    if currentEntry and not isCatalogEntry(currentEntry) then
        stopTryOn(false)
        setStatus("Avatar dilepas.", C.sub)
    end
end)

savePlayerBtn.MouseButton1Click:Connect(function()
    if not (pickedPlayer and pickedPlayer.Parent) then
        flash(savePlayerBtn, "PILIH DULU", C.off, 0.8, "SAVE", C.blue)
        return
    end
    savePlayerAvatar(pickedPlayer, savePlayerBtn, "SAVE")
end)

wearPlayerBtn.MouseButton1Click:Connect(function()
    if not (pickedPlayer and pickedPlayer.Parent) then
        flash(wearPlayerBtn, "PILIH DULU", C.off, 0.8, "WEAR", C.accent)
        return
    end
    wearPlayerAvatar(pickedPlayer, wearPlayerBtn, "WEAR", C.accent)
end)

UTIL.slice()
saveUserBtn.MouseButton1Click:Connect(function()
    local name = userBox.Text:match("^%s*(.-)%s*$")
    if name == "" then
        flash(saveUserBtn, "ISI NAMA", C.off, 0.8, "SAVE", C.blue)
        return
    end
    task.spawn(function()
        local desc, uname, userId = fetchUserAvatar(name)
        if not desc then
            flash(saveUserBtn, "GAGAL", C.off, 0.8, "SAVE", C.blue)
            setStatus(uname, C.orange)
            return
        end
        addEntry(uname, uname, userId, serializeDescription(desc))
        userBox.Text = ""
        flash(saveUserBtn, "TERSIMPAN ✓", C.on, 0.8, "SAVE", C.blue)
        setStatus("Tersimpan: " .. uname, C.on)
    end)
end)

wearUserBtn.MouseButton1Click:Connect(function()
    local name = userBox.Text:match("^%s*(.-)%s*$")
    if name == "" then
        flash(wearUserBtn, "ISI NAMA", C.off, 0.8, "WEAR", C.accent)
        return
    end
    task.spawn(function()
        local desc, uname, userId = fetchUserAvatar(name)
        if not desc then
            flash(wearUserBtn, "GAGAL", C.off, 0.8, "WEAR", C.accent)
            setStatus(uname, C.orange)
            return
        end
        startTryOn({
            id = HttpService:GenerateGUID(false), name = uname, user = uname,
            userId = userId, data = serializeDescription(desc), temp = true,
        })
        flash(wearUserBtn, "DIPAKAI ✓", C.on, 0.8, "WEAR", C.accent)
    end)
end)

UTIL.slice()
task.wait()
searchBox:GetPropertyChangedSignal("Text"):Connect(function() rebuildCards() end)

ScreenGui.Destroying:Connect(function() stopTryOn(false) end)

-- RAPIKAN TAB AVATAR: grup lipat
do
    local P = PageAvatar
    UIK.hide(P, 2) -- judul kecil lama "SIMPAN AVATAR"
    status.LayoutOrder = 2
    status.Size = UDim2.new(1, 0, 0, 0)
    status.AutomaticSize = Enum.AutomaticSize.Y

    -- fitur PLAYER digabung ke tab AVATAR
    do
        UIK.hide(PagePlayer, 5) -- judul kecil lama "TP PLAYER"
        UIK.hide(PagePlayer, 11) -- judul kecil lama "SET POSISI JUMP"
        local flat = {}
        for idx, ch in ipairs(PagePlayer:GetChildren()) do
            if ch:IsA("GuiObject") and ch.LayoutOrder >= 0 and ch.LayoutOrder <= 9 then
                flat[#flat + 1] = { ch = ch, idx = idx }
            end
        end
        table.sort(flat, function(a, b)
            if a.ch.LayoutOrder ~= b.ch.LayoutOrder then return a.ch.LayoutOrder < b.ch.LayoutOrder end
            return a.idx < b.idx
        end)
        for n, it in ipairs(flat) do
            it.ch.LayoutOrder = 1020 + n
            it.ch.Parent = P
        end
        local gJump = UIK.group(P, "TOMBOL JUMP", 1100, false, "Atur posisi & ukuran tombol")
        UIK.adopt(PagePlayer, gJump.body, 10, 12)
        local gTitle = UIK.group(P, "TITLE KEPALA", 1110, false, "Teks & warna di atas kepala")
        UIK.adopt(PagePlayer, gTitle.body, 13, 30)

        -- sub-tab: AVATAR (pakai & simpan) | PLAYER (free cam, TP, spectate) | JUMP | TITLE
        UIK.subtabs(P, {
            { name = "AVATAR", orders = { -100000, 1019 } },
            { name = "PLAYER", orders = { 1020, 1099 } },
            { name = "JUMP", group = gJump },
            { name = "TITLE", group = gTitle },
        })
    end
end

UTIL.slice()
loadAll()
rebuildCards()
rebuildDd()
end

task.wait()
-- PAGE 5: CLOTHES (katalog). Efek hanya di layarmu. Dibungkus fungsi sendiri (batas 200 local)
do
local function buildClothesPage()
local AK = UTIL.AK
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")
local AES
pcall(function() AES = game:GetService("AvatarEditorService") end)

local PageClothes = new("ScrollingFrame", {
    Size = UDim2.new(1, -16, 0, PAGE_H), Position = UDim2.new(0, 8, 0, PAGE_Y),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.accent, CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
}, Main)
pages[5] = PageClothes
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, PageClothes)
new("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, PageClothes)

do
    local ch0 = UTIL.char()
    local f0 = ch0 and ch0:FindFirstChild("INORHub_Clothes")
    if f0 then f0:Destroy() end
end

UTIL.slice()
local TYPES = {
    [8] = { "acc", "TOPI", "Hat" }, [41] = { "acc", "RAMBUT", "Hair" },
    [42] = { "acc", "AKSESORI WAJAH", "Face" }, [43] = { "acc", "LEHER", "Neck" },
    [44] = { "acc", "BAHU", "Shoulder" }, [45] = { "acc", "DEPAN", "Front" },
    [46] = { "acc", "PUNGGUNG", "Back" }, [47] = { "acc", "PINGGANG", "Waist" },
    [64] = { "acc", "KAOS 3D", "TShirt", true }, [65] = { "acc", "KEMEJA 3D", "Shirt", true },
    [66] = { "acc", "CELANA 3D", "Pants", true }, [67] = { "acc", "JAKET 3D", "Jacket", true },
    [68] = { "acc", "SWEATER 3D", "Sweater", true }, [69] = { "acc", "SHORTS 3D", "Shorts", true },
    [70] = { "acc", "SEPATU KIRI", "LeftShoe", true }, [71] = { "acc", "SEPATU KANAN", "RightShoe", true },
    [72] = { "acc", "ROK 3D", "DressSkirt", true }, [76] = { "acc", "ALIS", "Eyebrow" },
    [77] = { "acc", "BULU MATA", "Eyelash" },
    [2] = { "prop", "KAOS GRAFIS", "GraphicTShirt" }, [11] = { "prop", "BAJU", "Shirt" },
    [12] = { "prop", "CELANA", "Pants" }, [18] = { "prop", "WAJAH", "Face" },
    [17] = { "prop", "KEPALA", "Head" }, [79] = { "prop", "KEPALA", "Head" },
    [27] = { "prop", "BADAN", "Torso" }, [28] = { "prop", "LENGAN KANAN", "RightArm" },
    [29] = { "prop", "LENGAN KIRI", "LeftArm" }, [30] = { "prop", "KAKI KIRI", "LeftLeg" },
    [31] = { "prop", "KAKI KANAN", "RightLeg" },
    [19] = { "gear", "PERLENGKAPAN", "Gear" }, -- pedang, obor, gitar, dll (Tool)
}
local NAME2ID = {
    Hat = 8, HairAccessory = 41, FaceAccessory = 42, NeckAccessory = 43, ShoulderAccessory = 44,
    FrontAccessory = 45, BackAccessory = 46, WaistAccessory = 47, Shirt = 11, TShirt = 2, ShirtAccessory = 65,
    TShirtAccessory = 64, JacketAccessory = 67, SweaterAccessory = 68, Pants = 12, PantsAccessory = 66,
    ShortsAccessory = 69, DressSkirtAccessory = 72, LeftShoeAccessory = 70, RightShoeAccessory = 71, Face = 18,
    EyebrowAccessory = 76, EyelashAccessory = 77, Head = 17, Torso = 27, LeftArm = 29, RightArm = 28,
    LeftLeg = 30, RightLeg = 31, DynamicHead = 79, Gear = 19,
}

local CATS = {
    { "SEMUA" },
    { "FAVORIT", favorites = true }, -- item yang kamu beri tanda ♥ (tersimpan di file)
    { "AKSESORIS", types = { "Hat", "FaceAccessory", "NeckAccessory", "ShoulderAccessory", "FrontAccessory",
        "BackAccessory", "WaistAccessory" },
        subs = { { "SEMUA" }, { "KEPALA", types = { "Hat" } }, { "BELAKANG", types = { "BackAccessory" } },
            { "PINGGANG", types = { "WaistAccessory" } }, { "BAHU", types = { "ShoulderAccessory" } },
            { "DEPAN", types = { "FrontAccessory" } }, { "LEHER", types = { "NeckAccessory" } },
            { "WAJAH", types = { "FaceAccessory" } } } },
    { "RAMBUT", types = { "HairAccessory" } },
    { "BAJU", types = { "Shirt", "TShirt", "ShirtAccessory", "TShirtAccessory", "JacketAccessory",
        "SweaterAccessory" },
        subs = { { "SEMUA" }, { "KEMEJA KLASIK", types = { "Shirt" } }, { "KAUS KLASIK", types = { "TShirt" } },
            { "KAOS 3D", types = { "TShirtAccessory" } }, { "KEMEJA 3D", types = { "ShirtAccessory" } },
            { "JAKET", types = { "JacketAccessory" } }, { "SWEATER", types = { "SweaterAccessory" } } } },
    { "CELANA", types = { "Pants", "PantsAccessory", "ShortsAccessory", "DressSkirtAccessory",
        "LeftShoeAccessory", "RightShoeAccessory" },
        subs = { { "SEMUA" }, { "CELANA PANJANG KLASIK", types = { "Pants" } },
            { "CELANA 3D", types = { "PantsAccessory" } },
            { "SHORTS", types = { "ShortsAccessory" } }, { "ROK", types = { "DressSkirtAccessory" } },
            { "SEPATU", types = { "LeftShoeAccessory", "RightShoeAccessory" } } } },
    { "WAJAH", types = { "Face", "EyebrowAccessory", "EyelashAccessory" },
        subs = { { "SEMUA" }, { "WAJAH", types = { "Face" } }, { "ALIS", types = { "EyebrowAccessory" } },
            { "BULU MATA", types = { "EyelashAccessory" } } } },
    { "BADAN", types = { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg", "DynamicHead" },
        subs = { { "SEMUA" }, { "KEPALA", types = { "Head", "DynamicHead" } }, { "BADAN", types = { "Torso" } },
            { "LENGAN", types = { "LeftArm", "RightArm" } }, { "KAKI", types = { "LeftLeg", "RightLeg" } } } },
    { "WARNA KULIT", skin = true }, -- pilih bagian badan lalu ganti warna kulit
    { "PERLENGKAPAN", types = { "Gear" } }, -- pedang, obor, gitar, dll
    { "BUNDLE", bundle = true },
}

UTIL.slice()
local SOURCES = {
    { "UGC POPULER", sort = "Bestselling", agg = "PastWeek", filter = "CommunityCreations", ugc = true, http = true },
    { "UGC VIRAL", sort = "Bestselling", agg = "PastDay", filter = "CommunityCreations", ugc = true, http = true },
    { "VIRAL HARI INI", sort = "Bestselling", agg = "PastDay", http = true },
    { "VIRAL MINGGU INI", sort = "Bestselling", agg = "PastWeek", http = true },
    { "UGC TERBARU", sort = "RecentlyCreated", filter = "CommunityCreations", ugc = true },
    { "POPULER", sort = "Bestselling", agg = "PastWeek" }, -- laris 7 hari (bukan all-time klasik)
    { "TERBARU", sort = "RecentlyCreated" },
    { "LIMITED", sort = "Bestselling", agg = "PastWeek", sales = "Collectibles", limited = true, http = true },
    { "DITAMPILKAN", sort = "Bestselling", filter = "Featured" },
    { "KOLEKTIBEL", sort = "Bestselling", filter = "Collectibles" },
    { "UGC LIMITED", sort = "RecentlyCreated", filter = "CommunityCreations", sales = "Collectibles",
        limited = true, ugc = true, http = true },
    { "RESMI ROBLOX", sort = "Bestselling", creator = "Roblox" },
}

local PARAMS = {
    { "px", "GESER X", 0.05, -5, 5, "%.2f" }, { "py", "GESER Y (NAIK)", 0.05, -5, 5, "%.2f" },
    { "pz", "GESER Z", 0.05, -5, 5, "%.2f" }, { "rx", "PUTAR X", 5, -180, 180, "%.0f" },
    { "ry", "PUTAR Y", 5, -180, 180, "%.0f" }, { "rz", "PUTAR Z", 5, -180, 180, "%.0f" },
    { "s", "UKURAN", 0.05, 0.1, 5, "%.2f" },
    { "fx", "UKURAN EFEK", 0.05, 0.1, 5, "%.2f" },
}

-- state
local worn = {} -- item yang sedang dicoba (urutan pemakaian)
UTIL.wornList = worn -- dipakai lib InspectSync (daftar item untuk menu Roblox)
local selected = nil -- aksesoris yang sedang diatur posisinya
local D = { props = {}, colors = {}, accs = {}, base = nil, baseChar = nil, running = false, again = false, dirty = false }
local autoRe = true
local stepMul = 1
UTIL.slice()
local trying = false
local Q = { cat = 1, sub = 1, src = 1, kw = "", pages = nil, http = false, cursor = nil, loading = false, done = false,
    token = 0, fill = 0, count = 0 }
local W = { yaw = 0, pvTok = 0, want = false, cards = {} } -- jendela katalog
local statusLbl -- status di halaman kecil
local X = {
    manual = { hair = false, head = false, acc = false, cloth = false, body = false },
    auto = true, -- otomatis ganti slot bawaan saat item katalog dipakai
    save = true, -- AUTO SAVE & LOAD
    loaded = false, saveTok = 0, setters = {},
    gone = {}, -- id item bundle yang dilepas satu-satu
    orig = setmetatable({}, { __mode = "k" }), -- transparansi asli bagian yang disembunyikan
    ALL_ACC = { "Hat", "Face", "Neck", "Shoulder", "Front", "Back", "Waist" },
    CLOTH_ACC = { "TShirt", "Shirt", "Pants", "Jacket", "Sweater", "Shorts", "DressSkirt", "LeftShoe", "RightShoe" },
    AUTO_SLOT = { Hair = true, Eyebrow = true, Eyelash = true },
    BODY = { "UpperTorso", "LowerTorso", "Torso", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm",
        "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg",
        "RightFoot", "Left Arm", "Right Arm", "Left Leg", "Right Leg" },
}
local STATE_FILE = "INORHub/INORHub_clothes_state.json"
local infoCache, objCache = {}, {}
local onChanged -- diisi di bawah

local function setStatus(text, color)
    color = color or C.sub
    if statusLbl then statusLbl.Text = text statusLbl.TextColor3 = color end
    if W.status then W.status.Text = text W.status.TextColor3 = color end
end

local function trim(s) return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")) end

UTIL.slice()
local function charHum()
    local ch = UTIL.char()
    local h = ch and ch:FindFirstChildOfClass("Humanoid")
    if ch and h then return ch, h end
end

local function findWorn(id)
    for i, it in ipairs(worn) do
        if it.id == id then return it, i end
    end
end

X.GROUPS = {
    upper = { acc = { "TShirt", "Shirt", "Jacket", "Sweater" }, props = { "Shirt", "GraphicTShirt" } },
    lower = { acc = { "Pants", "Shorts", "DressSkirt" }, props = { "Pants" } },
    shoes = { acc = { "LeftShoe", "RightShoe" }, props = {} },
}
X.SLOT_OF = { TShirt = "upper", Shirt = "upper", Jacket = "upper", Sweater = "upper", GraphicTShirt = "upper",
    Pants = "lower", Shorts = "lower", DressSkirt = "lower", LeftShoe = "shoes", RightShoe = "shoes" }
X.LAYER_ORDER = { TShirt = 1, Shirt = 2, Sweater = 3, Jacket = 4, Pants = 1, Shorts = 2, DressSkirt = 3,
    LeftShoe = 1, RightShoe = 1 }

X.UP_WORDS = { "shirt", "shirts", "tee", "tshirt", "hoodie", "jacket", "sweater", "jersey", "blouse", "cardigan" }
X.LOW_WORDS = { "pants", "jeans", "shorts", "skirt", "trousers", "leggings" }
function X.nameSlot(it, sp)
    if not sp or sp[1] ~= "acc" then return nil end
    local t = sp[3]
    if X.AUTO_SLOT[t] or t == "Hat" or t == "Face" then return nil end
    local n = " " .. string.lower(tostring(it.name or "")):gsub("[^%a]", " ") .. " "
    for _, w in ipairs(X.UP_WORDS) do
        if n:find(" " .. w .. " ", 1, true) then return "upper" end
    end
    for _, w in ipairs(X.LOW_WORDS) do
        if n:find(" " .. w .. " ", 1, true) then return "lower" end
    end
    return nil
end

UTIL.slice()
function X.strip()
    local types, props, slots = {}, {}, {}
    local m = X.manual
    if m.hair then types.Hair = true end
    if m.acc then for _, n in ipairs(X.ALL_ACC) do types[n] = true end end
    if m.cloth then
        for _, n in ipairs(X.CLOTH_ACC) do types[n] = true end
        props.Shirt, props.Pants, props.GraphicTShirt = true, true, true
        slots.upper, slots.lower, slots.shoes = true, true, true
    end
    if X.auto then
        for _, it in ipairs(worn) do
            local sp = TYPES[it.typeId]
            if sp and sp[1] == "acc" and X.AUTO_SLOT[sp[3]] then types[sp[3]] = true end
            local g = sp and X.SLOT_OF[sp[3]]
            if not g then g = X.nameSlot(it, sp) end
            if g then
                for _, n in ipairs(X.GROUPS[g].acc) do types[n] = true end
                -- classic hanya dikosongkan lewat m.cloth
            end
        end
    end
    return types, props, slots
end

UTIL.stripTypes = function() local t = X.strip() return t end

X.clo = setmetatable({}, { __mode = "k" })
X.CLASSIC = { Shirt = { "Shirt", "ShirtTemplate" }, Pants = { "Pants", "PantsTemplate" },
    GraphicTShirt = { "ShirtGraphic", "Graphic" } }
X.clCache, X.clViaDesc, X.cl = {}, {}, {}
X.hidden = setmetatable({}, { __mode = "k" }) -- instance -> true (legacy)
UTIL.slice()
X.hiddenKeys = {}
X.removed = {} -- instance -> parent asli (LEPAS manual)
X.removedKeys = {}
X.detached = {}
X.hideBody = {} -- kunci grup badan -> true
function X.instKey(inst)
    if not inst then return nil end
    local cls = inst.ClassName
    if cls == "Accessory" then
        local okT, tn = pcall(function() return inst.AccessoryType.Name end)
        return "Acc:" .. tostring(inst.Name) .. ":" .. (okT and tn or "?")
    elseif cls == "Shirt" or cls == "Pants" or cls == "ShirtGraphic" then
        return cls .. ":" .. tostring(inst.Name)
    elseif cls == "Decal" or cls == "Texture" then
        return cls .. ":" .. tostring(inst.Name) .. ":" .. tostring(inst.Parent and inst.Parent.Name or "")
    end
    return cls .. ":" .. tostring(inst.Name)
end
function X.isHiddenInst(inst)
    if not inst then return false end
    if X.hidden[inst] then return true end
    local k = X.instKey(inst)
    return k and (X.hiddenKeys[k] == true or X.removedKeys[k] == true)
end
function X.isBannedKey(k)
    return k and (X.hiddenKeys[k] == true or X.removedKeys[k] == true)
end
function X.setHiddenInst(inst, on)
    if not inst then return end
    local k = X.instKey(inst)
    if on then
        X.hidden[inst] = true
        if k then
            X.hiddenKeys[k] = true
            if inst.Parent then
                X.detached[k] = inst
                pcall(function() inst.Parent = nil end)
            elseif not X.detached[k] then
                X.detached[k] = inst
            end
        end
    else
        X.hidden[inst] = nil
        if k then
            X.hiddenKeys[k] = nil
            local d = X.detached[k]
            X.detached[k] = nil
            local char = UTIL.char()
            if d and char and not d.Parent then
                pcall(function() d.Parent = char end)
            elseif inst and char and not inst.Parent then
                pcall(function() inst.Parent = char end)
            end
        end
    end
end
UTIL.slice()
function X.enforceBanned()
    local char = UTIL.char()
    if not char then return end
    if not next(X.hiddenKeys) and not next(X.removedKeys) then return end
    for _, c in ipairs(char:GetChildren()) do
        local k = X.instKey(c)
        if X.isBannedKey(k) then
            if c:IsA("Accessory") or c:IsA("Shirt") or c:IsA("Pants") or c:IsA("ShirtGraphic") then
                X.detached[k] = c
                pcall(function() c.Parent = nil end)
            end
        end
    end
    -- wajah (Decal di Head)
    local head = char:FindFirstChild("Head")
    if head then
        for _, d in ipairs(head:GetChildren()) do
            if d:IsA("Decal") or d:IsA("Texture") then
                local k = X.instKey(d)
                if X.isBannedKey(k) then
                    X.detached[k] = d
                    pcall(function() d.Parent = nil end)
                end
            end
        end
    end
end
X.BODYGROUPS = {
    { "head", "KEPALA", { "Head" } },
    { "torso", "BADAN", { "UpperTorso", "LowerTorso", "Torso" } },
    { "larm", "TANGAN KIRI", { "LeftUpperArm", "LeftLowerArm", "LeftHand", "Left Arm" } },
    { "rarm", "TANGAN KANAN", { "RightUpperArm", "RightLowerArm", "RightHand", "Right Arm" } },
    { "lleg", "KAKI KIRI", { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "Left Leg" } },
    { "rleg", "KAKI KANAN", { "RightUpperLeg", "RightLowerLeg", "RightFoot", "Right Leg" } },
}
UTIL.slice()
-- PATCH: bagian badan satuan (kaki Korblox dll, bukan bundle) dipasang sebagai lapisan visual di bagian badan asli
-- (ensureBody), TANPA ApplyDescription dan TANPA model klon. Sendi / animasi / kepala asli game tidak disentuh.
-- PATCH v2: bagian badan satuan (kaki Korblox dll) sekarang DIGANTI LANGSUNG di karakter lewat ApplyDescription
-- (kaki asli benar-benar berganti, jadi pakaian berlapis / aksesori "untuk Korblox" ikut bentuk kaki baru).
-- Lapisan visual (overlay) hanya dipakai sebagai cadangan kalau game menolak ApplyDescription (X.descFail).
-- ===== SKALA MANUAL (diatur sendiri lewat kartu SKALA di tab CLOTHES) =====
-- X.userAll  : pengali ukuran SELURUH badan (tinggi/lebar/kedalaman/kepala) - dipakai untuk full bundle. nil = ikut bundle / avatar asli
-- X.userPart : pengali per bagian { Head, Torso, LeftArm, RightArm, LeftLeg, RightLeg } - ukuran bagian itu saja
do
    X.userAll = nil
    X.userPart = {}
    X.psRec = setmetatable({}, { __mode = "k" }) -- bagian badan -> { k = skala terpasang, size = ukuran setelah diskalakan }
    X.SG = {
        { key = "Head", names = { "Head" } },
        { key = "Torso", names = { "UpperTorso", "LowerTorso", "Torso" } },
        { key = "LeftArm", names = { "LeftUpperArm", "LeftLowerArm", "LeftHand", "Left Arm" } },
        { key = "RightArm", names = { "RightUpperArm", "RightLowerArm", "RightHand", "Right Arm" } },
        { key = "LeftLeg", names = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "Left Leg" } },
        { key = "RightLeg", names = { "RightUpperLeg", "RightLowerLeg", "RightFoot", "Right Leg" } },
    }
    X.SGK = {}
    for _, g in ipairs(X.SG) do X.SGK[g.key] = true end

    -- skala badan yang dipakai: skala bundle (kalau ada), lalu SEMUA buatan sendiri menimpa
    function X.effScale()
        if X.charRig and X.charRig() == "R6" then return nil end -- PATCH v13: skala badan hanya untuk R15
        -- PATCH RESET ASLI: setelah RESET (X.scaleOrig) skala bundle diabaikan -> proporsi avatar asli dipakai
        local base = (not X.scaleOrig and type(D.scale) == "table" and next(D.scale)) and D.scale or nil
        local k = X.userAll
        if not k then return base end
        local out = {}
        if base then for kk, v in pairs(base) do out[kk] = v end end
        out.HeightScale, out.WidthScale, out.DepthScale, out.HeadScale = k, k, k, k
        return out
    end

    local function cfScale(cf, r)
        return CFrame.new(cf.Position * r) * (cf - cf.Position)
    end

    -- skalakan SATU bagian badan (ukuran + titik tempel + sendi), seperti cara Roblox menskalakan karakter
    function X.psScalePart(model, p, target)
        local rec = X.psRec[p]
        if rec and (p.Size - rec.size).Magnitude > 0.02 then -- ukuran dikembalikan engine -> anggap belum diskalakan
            rec = nil
            X.psRec[p] = nil
        end
        local cur = rec and rec.k or 1
        if math.abs(cur - target) < 0.0005 then return end
        local r = target / cur
        p.Size = p.Size * r
        for _, d in ipairs(p:GetChildren()) do
            if d:IsA("Attachment") then d.CFrame = cfScale(d.CFrame, r) end
        end
        for _, m in ipairs(model:GetDescendants()) do
            if m:IsA("JointInstance") then
                if m.Part0 == p then m.C0 = cfScale(m.C0, r) end
                if m.Part1 == p then m.C1 = cfScale(m.C1, r) end
                -- lapisan visual katalog (INORHub_*) yang menempel di bagian ini ikut membesar / mengecil
                if m:IsA("Weld") and m.Part0 == p and m.Part1 and m.Part1:IsA("BasePart")
                    and m.Part1.Name:sub(1, 8) == "INORHub_" then
                    m.Part1.Size = m.Part1.Size * r
                end
            end
        end
        X.psRec[p] = { k = target, size = p.Size }
    end

    function X.psApply(model)
        if not (model and model.Parent) then return end
        for _, g in ipairs(X.SG) do
            local want = X.userPart[g.key]
            for _, n in ipairs(g.names) do
                local p = model:FindFirstChild(n)
                if p and p:IsA("BasePart") then
                    local target = want
                    if target == nil and X.psRec[p] then target = 1 end -- skala dibatalkan -> kembalikan
                    if target ~= nil then
                        pcall(X.psScalePart, model, p, target)
                        if target == 1 then X.psRec[p] = nil end
                    end
                end
            end
        end
    end

    function X.psApplyAll()
        pcall(X.psApply, UTIL.char())
        local cm = UTIL.cloneModel and UTIL.cloneModel()
        if cm and cm.Parent then pcall(X.psApply, cm) end
    end

    -- PATCH RESPAWN SKALA: setelah respawn karakter baru memakai ukuran asli lagi -> skala per bagian (kaki, tangan, dst.)
    -- dipasang ulang berulang sampai pemasangan avatar / bundle selesai, bukan hanya tiap 0,5 detik.
    function X.psBurst(secs)
        X.psBurstTok = (X.psBurstTok or 0) + 1
        local my = X.psBurstTok
        task.spawn(function()
            local t0 = os.clock()
            while os.clock() - t0 < (secs or 15) and my == X.psBurstTok do
                if next(X.userPart) ~= nil then pcall(X.psApplyAll) end
                task.wait(0.2)
            end
        end)
    end
    track(Player.CharacterAdded:Connect(function()
        X.psRec = setmetatable({}, { __mode = "k" }) -- bagian badan lama sudah tidak ada
        X.psBurst(20)
    end))

    function X.resetScales()
        X.userAll = nil
        for k in pairs(X.userPart) do X.userPart[k] = 1 end
        pcall(X.psApplyAll)
        X.userPart = {}
        if X.scRefresh then pcall(X.scRefresh) end
    end
end

function X.overlayOnly(k)
    local ch = UTIL.char()
    if ch and UTIL.rigOfModel(ch) == "R6" then return false end -- R6 memakai X.r6Apply
    return X.descFail == true and X.bodyMap ~= nil and X.bodyMap[k] ~= nil and not X.cloneOn
end
function X.hasDescProps()
    for k, v in pairs(D.props) do
        if X.overlayOnly(k) then
            -- lewat overlay, bukan deskripsi
        elseif not X.CLASSIC[k] or X.clViaDesc[v] then return true end
    end
    return false
end
function X.loadClassic(id, prop)
    local c = X.clCache[id]
    if c ~= nil then return c or nil end
    local cls = X.CLASSIC[prop][1]
    local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
    local found
    if ok and type(objs) == "table" then
        for _, o in ipairs(objs) do
            if o.ClassName == cls then found = o break end
            local f = o:FindFirstChildWhichIsA(cls, true)
            if f then found = f break end
        end
    end
    if found then pcall(function() found.Parent = nil end) end
    X.clCache[id] = found or false
    return found
end
function X.ensureClassic()
    local char = UTIL.char()
    for prop in pairs(X.CLASSIC) do
        local id = D.props[prop]
        local cur = X.cl[prop]
        if not (char and id) or X.clViaDesc[id] then
            if cur then pcall(function() cur.inst:Destroy() end) X.cl[prop] = nil end
        elseif not (cur and cur.id == id and cur.inst.Parent == char) then
            if cur then pcall(function() cur.inst:Destroy() end) X.cl[prop] = nil end
            local tpl = X.loadClassic(id, prop)
            if tpl then
                local c = tpl:Clone()
                c.Name = "INORHub_" .. prop
                c.Parent = char
                X.cl[prop] = { id = id, inst = c }
            end
        end
    end
end
UTIL.slice()
X.CLO = { Shirt = { "ShirtTemplate", "upper", "Shirt" }, ShirtGraphic = { "Graphic", "upper", "GraphicTShirt" },
    Pants = { "PantsTemplate", "lower", "Pants" } }
function X.classicStep(slots)
    for inst, rec in pairs(X.clo) do
        local pid = D.props[rec.dp]
        local keep = slots[rec.slot] or (pid and not X.clViaDesc[pid]) or X.isHiddenInst(inst)
        if not inst.Parent or not keep then
            if inst.Parent then pcall(function() inst[rec.prop] = rec.orig end) end
            X.clo[inst] = nil
        end
    end
    local char = UTIL.char()
    if not char then return end
    for _, ch in ipairs(char:GetChildren()) do
        local def = X.CLO[ch.ClassName]
        if def and ch.Name:sub(1, 8) ~= "INORHub_" then
            local pid = D.props[def[3]]
            local viaDesc = pid and X.clViaDesc[pid]
            if ((slots[def[2]] or pid) and not viaDesc) or X.isHiddenInst(ch) then
                pcall(function()
                    local cur = ch[def[1]]
                    if cur ~= "" then
                        if X.clo[ch] == nil then
                            X.clo[ch] = { prop = def[1], orig = cur, slot = def[2], dp = def[3] }
                        end
                        ch[def[1]] = ""
                    end
                end)
            end
        end
    end
end

UTIL.slice()
function X.anyHide()
    for _, v in pairs(X.manual) do if v then return true end end
    if next(X.hidden) or next(X.hiddenKeys) or next(X.removedKeys) or next(X.hideBody) then return true end
    if X.hm or next(X.bm) then return true end
    local t, p = X.strip()
    if next(t) or next(p) then return true end
    for _, it in ipairs(worn) do if X.headLike(it) then return true end end
    return false
end

function X.needDesc()
    local t, p = X.strip()
    local hasScale = X.effScale() ~= nil
    local hasColors = type(D.colors) == "table" and next(D.colors) ~= nil
    return X.hasDescProps() or hasScale or hasColors or next(D.accs) ~= nil or next(t) ~= nil or next(p) ~= nil
end

function X.headLike(it)
    if it.kind ~= "acc" and it.kind ~= "descacc" then return false end
    local sp = TYPES[it.typeId]
    if not sp or (sp[3] ~= "Hat" and sp[3] ~= "Face") then return false end
    local n = " " .. string.lower(tostring(it.name or "")):gsub("[^%a]", " ") .. " "
    return n:find(" head ", 1, true) ~= nil or n:find(" heads ", 1, true) ~= nil
        or n:find(" headless ", 1, true) ~= nil or n:find(" kepala ", 1, true) ~= nil
end

function X.want()
    local want = {}
    local char = UTIL.char()
    if not char then return want end
    local m = X.manual
    local headHide = m.head
    if X.auto and not headHide then
        for _, it in ipairs(worn) do
            if X.headLike(it) then headHide = true break end
        end
    end
    if headHide then
        local h = char:FindFirstChild("Head")
        if h and h:IsA("BasePart") then
            want[h] = true
            for _, d in ipairs(h:GetChildren()) do
                if d:IsA("Decal") or d:IsA("Texture") then want[d] = true end
            end
            local hs = h.Size
            for _, a in ipairs(char:GetChildren()) do
                if a:IsA("Accessory") then
                    local okT, tn = pcall(function() return a.AccessoryType.Name end)
                    local hd = a:FindFirstChild("Handle")
                    if okT and (tn == "Hat" or tn == "Face") and hd and hd:IsA("BasePart") then
                        local z = hd.Size
                        if z.X >= hs.X * 0.85 and z.Y >= hs.Y * 0.85 and z.Z >= hs.Z * 0.85 then want[hd] = true end
                    end
                end
            end
        end
    end
    if m.body then
        for _, n in ipairs(X.BODY) do
            local p = char:FindFirstChild(n)
            if p and p:IsA("BasePart") then want[p] = true end
        end
    end
    for _, g in ipairs(X.BODYGROUPS) do
        if X.hideBody[g[1]] then
            for _, n in ipairs(g[3]) do
                local bp = char:FindFirstChild(n)
                if bp and bp:IsA("BasePart") then
                    want[bp] = true
                    if n == "Head" then
                        for _, d in ipairs(bp:GetChildren()) do
                            if d:IsA("Decal") or d:IsA("Texture") then want[d] = true end
                        end
                    end
                end
            end
        end
    end
    local function hideOne(inst)
        if not (inst and inst.Parent and inst:IsDescendantOf(char)) then return end
        if inst:IsA("BasePart") or inst:IsA("Decal") or inst:IsA("Texture") then
            want[inst] = true
        elseif inst:IsA("Accessory") then
            for _, d in ipairs(inst:GetDescendants()) do
                if d:IsA("BasePart") then want[d] = true end
            end
        elseif inst:IsA("Shirt") or inst:IsA("Pants") or inst:IsA("ShirtGraphic") then
        end
    end
    for inst in pairs(X.hidden) do hideOne(inst) end
    if next(X.hiddenKeys) then
        for _, c in ipairs(char:GetChildren()) do
            if X.isHiddenInst(c) then hideOne(c) end
            if c.Name == "Head" then
                for _, d in ipairs(c:GetChildren()) do
                    if (d:IsA("Decal") or d:IsA("Texture")) and X.isHiddenInst(d) then hideOne(d) end
                end
            end
        end
    end
    if X.hm and X.hm.Parent then
        -- PATCH KEPALA: kepala asli rig (R6 / R15) wajib disembunyikan saat kepala katalog terpasang.
        -- (dulu hanya headHide = true di sini, padahal blok penyembunyi kepala di atas sudah lewat -> kepala asli tetap tampak)
        headHide = true
        local nh = X.hmHead
        if not (nh and nh.Parent and nh:IsDescendantOf(char)) then nh = char:FindFirstChild("Head") end
        if nh and nh:IsA("BasePart") and nh ~= X.hm then
            want[nh] = true
            for _, d in ipairs(nh:GetChildren()) do
                if d:IsA("Decal") or d:IsA("Texture") then want[d] = true end
            end
        end
    end
    for _, cur in pairs(X.bm) do
        for _, nat in ipairs(cur.natives) do
            if nat.Parent then
                want[nat] = true
                for _, d in ipairs(nat:GetChildren()) do
                    if d:IsA("Decal") or d:IsA("Texture") then want[d] = true end
                end
            end
        end
    end
    local types = X.strip()
    if next(types) then
        local ours = {}
        for _, it in ipairs(worn) do
            if it.kind == "descacc" and not it.lay then
                local sp = TYPES[it.typeId]
                if sp then ours[sp[3]] = true end
            end
        end
        for _, a in ipairs(char:GetChildren()) do
            if a:IsA("Accessory") then
                local okT, tn = pcall(function() return a.AccessoryType.Name end)
                if okT and types[tn] and not ours[tn] and not a:GetAttribute("INORHub") then
                    for _, d in ipairs(a:GetDescendants()) do
                        if d:IsA("BasePart") then want[d] = true end
                    end
                end
            end
        end
    end
    return want
end

UTIL.slice()
X.bm, X.bodyTpl = {}, {}
X.bodyMap = {
    Torso = { "UpperTorso", "LowerTorso" },
    LeftArm = { "LeftUpperArm", "LeftLowerArm", "LeftHand" },
    RightArm = { "RightUpperArm", "RightLowerArm", "RightHand" },
    LeftLeg = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot" },
    RightLeg = { "RightUpperLeg", "RightLowerLeg", "RightFoot" },
}

function X.loadBody(prop, id)
    local key = prop .. id
    if X.bodyTpl[key] ~= nil then return X.bodyTpl[key] or nil end
    local res
    local okM, mdl = pcall(function()
        local d = Instance.new("HumanoidDescription")
        d[prop] = id
        local okA, m = pcall(function()
            return Players:CreateHumanoidModelFromDescriptionAsync(d, Enum.HumanoidRigType.R15)
        end)
        if okA and m then return m end
        return Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
    end)
    if okM and mdl then
        res = {}
        for _, name in ipairs(X.bodyMap[prop]) do
            local p = mdl:FindFirstChild(name)
            if p and p:IsA("MeshPart") then
                local c = p:Clone()
                for _, d in ipairs(c:GetDescendants()) do
                    if d:IsA("LuaSourceContainer") or d:IsA("JointInstance") or d:IsA("WeldConstraint") then
                        pcall(function() d:Destroy() end)
                    end
                end
                res[name] = c
            end
        end
        pcall(function() mdl:Destroy() end)
        if next(res) == nil then res = nil end
    end
    X.bodyTpl[key] = res or false
    return res
end

UTIL.slice()
task.wait()
-- PATCH: titik tempel (Attachment) bagian badan asli disamakan dengan bagian katalog (mis. kaki Korblox).
-- Aksesori "untuk Korblox" (dan aksesori lain di kaki) jadi menempel di posisi kaki BARU, bukan membaca kaki lama.
X.bodyAtt = {} -- prop -> { [Attachment asli] = CFrame asli }
X.attDirty = false
function X.cfDiffers(a, b)
    return (a.Position - b.Position).Magnitude > 0.002
        or (a.LookVector - b.LookVector).Magnitude > 0.002
        or (a.UpVector - b.UpVector).Magnitude > 0.002
end

function X.restoreBodyAtt(prop)
    local rec = X.bodyAtt[prop]
    if not rec then return end
    X.bodyAtt[prop] = nil
    for a, cf in pairs(rec) do
        if a.Parent then pcall(function() a.CFrame = cf end) end
    end
    X.attDirty = true
end

function X.syncBodyAtt(prop, tpl)
    local char = UTIL.char()
    if not (char and tpl) then return end
    for name, t in pairs(tpl) do
        local nat = char:FindFirstChild(name)
        if nat and nat:IsA("BasePart") then
            local s = X.partScale(nat)
            for _, ta in ipairs(t:GetChildren()) do
                -- RigAttachment = sendi rig R15, jangan disentuh; hanya titik tempel aksesori
                if ta:IsA("Attachment") and ta.Name:sub(-13) ~= "RigAttachment" then
                    local na = nat:FindFirstChild(ta.Name)
                    if na and na:IsA("Attachment") and not (X.skel and X.skel.a[na]) then
                        local tcf = ta.CFrame
                        local want = CFrame.new(tcf.Position * s) * (tcf - tcf.Position)
                        if X.cfDiffers(na.CFrame, want) then
                            local rec = X.bodyAtt[prop]
                            if not rec then
                                rec = setmetatable({}, { __mode = "k" })
                                X.bodyAtt[prop] = rec
                            end
                            if rec[na] == nil then rec[na] = na.CFrame end
                            pcall(function() na.CFrame = want end)
                            X.attDirty = true
                        end
                    end
                end
            end
        end
    end
end

function X.clearBody(prop, keepAtt)
    if not keepAtt then X.restoreBodyAtt(prop) end
    local cur = X.bm[prop]
    if cur then
        for _, p in ipairs(cur.parts) do pcall(function() p:Destroy() end) end
        for _, e in ipairs(cur.fx or {}) do pcall(function() e:Destroy() end) end
        for _, o in ipairs(cur.orig or {}) do X.restoreNative(o) end
        X.bm[prop] = nil
    end
end

-- PATCH LANGSUNG: bagian badan asli (R6 = Part, R15 = MeshPart) diubah di tempat, bukan dibuat salinan
function X.snapNative(nat)
    local o = { nat = nat, sa = {}, added = {}, dec = {} }
    pcall(function()
        o.MeshId, o.TextureID, o.Size = nat.MeshId, nat.TextureID, nat.Size
        o.Transparency, o.Color, o.Material = nat.Transparency, nat.Color, nat.Material
    end)
    return o
end

function X.restoreNative(o)
    local nat = o.nat
    for _, a in ipairs(o.added) do pcall(function() a:Destroy() end) end
    if not (nat and nat.Parent) then return end
    pcall(function()
        if o.MeshId ~= nil then nat.MeshId = o.MeshId end
        if o.TextureID ~= nil then nat.TextureID = o.TextureID end
        if o.Size then nat.Size = o.Size end
        if o.Transparency ~= nil then nat.Transparency = o.Transparency end
        if o.Color then nat.Color = o.Color end
        if o.Material then nat.Material = o.Material end
    end)
    for _, sa in ipairs(o.sa) do pcall(function() sa.Parent = nat end) end
    for d, tr in pairs(o.dec) do if d.Parent then pcall(function() d.Transparency = tr end) end end
end

function X.morphNative(o, t, size, color)
    local nat = o.nat
    if not (nat and nat:IsA("MeshPart") and t:IsA("MeshPart")) then return false end
    pcall(function() nat.MeshId = t.MeshId end)
    if nat.MeshId ~= t.MeshId then pcall(function() nat:ApplyMesh(t) end) end
    if nat.MeshId ~= t.MeshId then return false end -- game memblokir perubahan mesh langsung
    pcall(function() nat.TextureID = t.TextureID end)
    pcall(function() nat.Material = t.Material end)
    pcall(function() nat.Transparency = t.Transparency end)
    if size then pcall(function() nat.Size = size end) end
    if color then pcall(function() nat.Color = color end) end
    for _, d in ipairs(nat:GetChildren()) do
        if d:IsA("SurfaceAppearance") and not d:GetAttribute("INORHub") then
            table.insert(o.sa, d)
            pcall(function() d.Parent = nil end)
        end
    end
    for _, d in ipairs(t:GetChildren()) do
        if d:IsA("SurfaceAppearance") or d:IsA("Decal") or d:IsA("Texture") then
            local c = d:Clone()
            pcall(function() c:SetAttribute("INORHub", true) end)
            c.Parent = nat
            table.insert(o.added, c)
        end
    end
    return true
end

-- cadangan bila mesh asli tidak boleh diubah: salinan menempel di badan (tetap langsung di karakter, tanpa folder)
function X.overlayNative(o, t, size, color, name, parts)
    local nat = o.nat
    local c = t:Clone()
    c.Name = "INORHub_" .. name
    pcall(function()
        c.CanCollide, c.CanTouch, c.CanQuery, c.Massless, c.Anchored = false, false, false, true, false
        if size then c.Size = size end
        if color then c.Color = color end
    end)
    local w = Instance.new("Weld")
    w.Part0, w.Part1 = nat, c
    w.Parent = c
    c.Parent = nat.Parent
    table.insert(parts, c)
    pcall(function() nat.Transparency = 1 end)
    for _, d in ipairs(nat:GetChildren()) do
        if d:IsA("Decal") or d:IsA("Texture") then
            o.dec[d] = d.Transparency
            pcall(function() d.Transparency = 1 end)
        end
    end
end

function X.partDiffers(nat, t)
    local ok, diff = pcall(function()
        if nat.MeshId ~= t.MeshId or nat.TextureID ~= t.TextureID then return true end
        if nat.Material ~= t.Material then return true end
        local function deco(part)
            local n = 0
            for _, d in ipairs(part:GetDescendants()) do
                if d:IsA("SurfaceAppearance") or d:IsA("Decal") or d:IsA("Texture") then n += 1 end
            end
            return n
        end
        if deco(t) ~= deco(nat) then return true end
        local a, b = nat:FindFirstChildWhichIsA("SurfaceAppearance"), t:FindFirstChildWhichIsA("SurfaceAppearance")
        if a and b then
            for _, k in ipairs({ "ColorMap", "NormalMap", "MetalnessMap", "RoughnessMap", "EmissiveMaskContent" }) do
                local okK, same = pcall(function() return tostring(a[k]) == tostring(b[k]) end)
                if okK and not same then return true end
            end
        end
        return false
    end)
    return (not ok) or diff == true
end

UTIL.slice()
function X.transplantFx(nat, t)
    local out = {}
    pcall(function()
        local list = X.fxList(t)
        if #list <= #X.fxList(nat) then return end -- bagian asli sudah punya efek yang sama
        local done = {}
        for _, e in ipairs(list) do
            local holder = e.Parent
            local c
            if holder and holder:IsA("Attachment") then
                if not done[holder] then
                    done[holder] = true
                    c = holder:Clone()
                    c.Name = "INORHub_fx_" .. holder.Name
                end
            else
                c = e:Clone()
            end
            if c then
                pcall(function() c:SetAttribute("INORHub", true) end)
                c.Parent = nat
                table.insert(out, c)
            end
        end
    end)
    return out
end

function X.ensureBody()
    if X.cloneOn then
        for prop in pairs(X.bm) do X.clearBody(prop) end
        return
    end
    local char = UTIL.char()
    local OT = D.outfitDesc and X.outfitModel()
    for prop, map in pairs(X.bodyMap) do
        local id = D.props[prop]
        if not (char and id and X.overlayOnly(prop)) then
            X.clearBody(prop)
        else
            local cur = X.bm[prop]
            local ok = cur ~= nil and cur.char == char and cur.id == id and cur.od == D.outfitDesc
            if ok then
                for i, p in ipairs(cur.parts) do
                    local nat = cur.natives[i]
                    if not (p.Parent and nat and nat.Parent and nat:IsDescendantOf(char)) then ok = false break end
                end
                for _, e in ipairs(cur.fx or {}) do
                    if not (e.Parent and e:IsDescendantOf(char)) then ok = false break end
                end
            end
            if not ok then
                X.clearBody(prop, true) -- true = titik tempel jangan dipulihkan dulu (disinkronkan ulang di bawah)
                local tpl = X.loadBody(prop, id)
                if tpl then
                    local parts, natives, fxs = {}, {}, {}
                    for _, name in ipairs(map) do
                        local nat = char:FindFirstChild(name)
                        local t = tpl[name]
                        local same = false
                        pcall(function()
                            same = nat:IsA("MeshPart") and t:IsA("MeshPart") and nat.MeshId ~= "" and nat.MeshId == t.MeshId
                                and not X.partDiffers(nat, t)
                        end)
                        if nat and nat:IsA("BasePart") and t and not same then
                            local c = t:Clone()
                            c.Name = name
                            pcall(function()
                                c.CanCollide, c.CanTouch, c.CanQuery, c.Massless, c.Anchored = false, false, false, true, false
                                c.Transparency = t.Transparency -- PATCH: Korblox menyembunyikan LowerLeg/Foot (transparan); jangan dipaksa terlihat
                                local geo = OT and OT:FindFirstChild(name)
                                c.Size = (geo and geo:IsA("BasePart") and geo.Size) or (t.Size * X.partScale(nat))
                                if not c:FindFirstChildWhichIsA("SurfaceAppearance") and c.TextureID == "" then
                                    local ck = ({ Torso = "TorsoColor", LeftArm = "LeftArmColor", RightArm = "RightArmColor",
                                        LeftLeg = "LeftLegColor", RightLeg = "RightLegColor" })[prop]
                                    local keepC = X.keepColors(char)
                                    c.Color = (D.colors and ck and D.colors[ck]) or (keepC and ck and keepC[ck]) or nat.Color
                                else -- PATCH TEKSTUR: bagian bertekstur selalu putih supaya tekstur asli bundle tampil (tidak gelap / hitam)
                                    c.Color = Color3.new(1, 1, 1)
                                end
                            end)
                            local w = Instance.new("Weld")
                            w.Part0, w.Part1 = nat, c
                            w.Parent = c
                            c.Parent = X.accFolder(char)
                            table.insert(parts, c)
                            table.insert(natives, nat)
                        elseif nat and nat:IsA("BasePart") and t and same then
                            for _, e in ipairs(X.transplantFx(nat, t)) do table.insert(fxs, e) end
                        end
                    end
                    pcall(X.syncBodyAtt, prop, tpl) -- PATCH: aksesori membaca titik tempel kaki katalog
                    if #parts > 0 or #fxs > 0 then
                        X.bm[prop] = { id = id, char = char, parts = parts, natives = natives, fx = fxs, od = D.outfitDesc }
                    end
                end
            end
        end
    end
    -- PATCH: titik tempel berubah (dipasang / dilepas) -> aksesori manual dipasang ulang ke posisi yang benar
    if X.attDirty and X.refitAcc then pcall(X.refitAcc) end
    pcall(X.syncOverlaySkel)
    if X.bodyOffUsed and X.applyBodyOff then pcall(X.applyBodyOff) end
    UTIL.mirrorDirty = true
end

UTIL.slice()
X.headTpl = {}
-- PATCH: kepala dinamis hasil salinan (INORHub_Head) ada di dalam karakter, jadi FaceControls-nya ikut digerakkan
-- animasi wajah karakter asli dan bentuk kepala jadi rusak. FaceControls salinan dihapus -> wajah statis/netral.
function X.freezeFace(c)
    for _, d in ipairs(c:GetDescendants()) do
        if d.ClassName == "FaceControls" then pcall(function() d:Destroy() end) end
    end
end

function X.loadHead(id)
    if X.headTpl[id] ~= nil then return X.headTpl[id] or nil end
    local found
    do -- cara utama: bangun model R15 dari deskripsi
        local okM, mdl = pcall(function()
            local d = Instance.new("HumanoidDescription")
            d.Head = id
            return Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
        end)
        if okM and mdl then
            local h = mdl:FindFirstChild("Head")
            if h and h:IsA("MeshPart") then found = h:Clone() end
            pcall(function() mdl:Destroy() end)
        end
    end
    local ok, objs = true, {}
    if not found then ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end) end
    if not found and ok and type(objs) == "table" then
        for _, o in ipairs(objs) do
            if o:IsA("MeshPart") then found = o break end
            local f = o:FindFirstChild("Head", true)
            if f and f:IsA("MeshPart") then found = f break end
            local m = o:FindFirstChildWhichIsA("MeshPart", true)
            if m then found = m break end
        end
    end
    if found then
        pcall(function() found.Parent = nil end)
        for _, d in ipairs(found:GetDescendants()) do
            if d:IsA("LuaSourceContainer") then pcall(function() d:Destroy() end) end
        end
    end
    X.headTpl[id] = found or false
    return found
end

UTIL.slice()
function X.ensureHead()
    local char = UTIL.char()
    local id = D.props.Head
    local old = X.hm
    -- rig R6: kalau item punya mesh R6 (X.r6HeadOk == true) -> dipakai lewat SpecialMesh, tanpa lapisan.
    -- PATCH KEPALA: kalau item tidak punya mesh R6 (X.r6HeadOk false / belum terbaca) kepala katalog ditempel sebagai lapisan
    -- di kepala R6 (rig TIDAK diubah) dan kepala R6 asli disembunyikan (lihat X.want).
    local isR6 = char and UTIL.rigOfModel(char) == "R6"
    if not (char and id) or (isR6 and X.r6HeadOk == true) then
        if old then pcall(function() old:Destroy() end) X.hm, X.hmHead = nil, nil end
        if X.bodyAtt.Head then X.restoreBodyAtt("Head") end
        return
    end
    local head = char:FindFirstChild("Head")
    local tpl = X.loadHead(id)
    if not (head and head:IsA("BasePart") and tpl) then return end
    if old and old.Parent and X.hmHead == head then return end
    if old then pcall(function() old:Destroy() end) end
    local c = tpl:Clone()
    for _, d in ipairs(c:GetDescendants()) do
        if d:IsA("JointInstance") or d:IsA("WeldConstraint") then pcall(function() d:Destroy() end) end
    end
    X.freezeFace(c)
    c.Name = "Head"
    pcall(function() c:SetAttribute("INOR_HeadOverlay", true) end) -- penanda: dipertahankan saat disalin ke rig R6 lain
    pcall(function()
        c.CanCollide, c.CanTouch, c.CanQuery, c.Massless, c.Anchored = false, false, false, true, false
        c.Transparency = tpl.Transparency -- PATCH: Kepala Tanpa Kepala / Deathwalker transparan bawaan; jangan dipaksa terlihat (jadi tampak leher)
        local OT = D.outfitDesc and X.outfitModel()
        local hg = OT and OT:FindFirstChild("Head")
        c.Size = (hg and hg:IsA("BasePart") and hg.Size) or (tpl.Size * X.partScale(head))
        if not c:FindFirstChildWhichIsA("SurfaceAppearance") and c.TextureID == "" then -- PATCH WARNA ASLI
            local keepC = X.keepColors(char)
            c.Color = (D.colors and D.colors.HeadColor) or (keepC and keepC.HeadColor) or head.Color
        else
            c.Color = Color3.new(1, 1, 1) -- PATCH TEKSTUR
        end
    end)
    local w = Instance.new("Weld")
    w.Part0, w.Part1 = head, c
    w.Parent = c
    c.Parent = X.accFolder(char)
    X.hm, X.hmHead = c, head
    pcall(X.syncBodyAtt, "Head", { Head = tpl }) -- PATCH RAMBUT: titik tempel rambut / topi / wajah mengikuti kepala bundle
    pcall(X.syncOverlaySkel)
    if X.bodyOffUsed and X.applyBodyOff then pcall(X.applyBodyOff) end
    UTIL.mirrorDirty = true
end

UTIL.slice()
-- PATCH DOBEL: ensureHead / ensureBody bisa menunggu (muat aset) lalu dipanggil lagi sebelum selesai,
-- sehingga lapisan dibuat 2x. Sekarang antre satu per satu, lalu sisa dobel dibuang.
do
    local function sweep(keep)
        if not keep or not keep.Parent then return end
        for _, d in ipairs(keep.Parent:GetChildren()) do
            if d ~= keep and d.Name == keep.Name and d:IsA("BasePart") then d:Destroy() end
        end
    end
    local function locked(fn, after)
        local busy, since = false, 0
        return function(...)
            while busy and os.clock() - since < 10 do task.wait() end
            busy, since = true, os.clock()
            local ok, err = pcall(fn, ...)
            if ok then pcall(after) end
            busy = false
            if not ok then warn("[INORHub] lapisan badan gagal: " .. tostring(err)) end
        end
    end
    X.ensureHead = locked(X.ensureHead, function()
        sweep(X.hm)
        pcall(X.dedupeClothes, UTIL.char())
    end)
    X.ensureBody = locked(X.ensureBody, function()
        for _, cur in pairs(X.bm) do
            for _, p in ipairs(cur.parts) do
                if p.Parent and p.Parent.Name == "INORHub_Clothes" then sweep(p) end
            end
        end
        pcall(X.dedupeClothes, UTIL.char())
    end)
end

UTIL.slice()
function X.hideStep()
    local now = os.clock()
    if now - (X.dedupT or 0) > 3 and not X.cloneOn then -- sisa dobel dari reset game dibuang berkala
        X.dedupT = now
        pcall(X.dedupeClothes, UTIL.char())
        pcall(X.syncOverlaySkel)
    end
    -- skeleton sync (jarang)
    if (D.outfitDesc or next(X.skel.m) or next(X.skel.a)) and now - (X.skelT or 0) > 1.2 then
        X.skelT = now
        pcall(X.syncSkeleton)
    end
    -- kepala / badan katalog (jarang)
    local needEnsure = D.props.Head ~= nil or X.hm ~= nil
    if not needEnsure then
        for prop in pairs(X.bodyMap) do
            if D.props[prop] or X.bm[prop] then needEnsure = true break end
        end
    end
    if needEnsure and not D.running and now - (X.hmT or 0) > 2.5 then
        X.hmT = now
        pcall(X.ensureHead)
        pcall(X.ensureBody)
        local ch = UTIL.char()
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        if hum and hum.RigType == Enum.HumanoidRigType.R6 then
            for k in pairs(X.R6PART) do
                local id = k ~= "Head" and tonumber(D.props[k])
                local tpl = id and X.r6Tpl[k .. id]
                if tpl and not X.r6Has(ch, k, tpl) then pcall(X.r6Apply, ch, hum) break end
            end
        end
    end
    -- pakaian 3D: throttle (paling mahal)
    local layHz = tonumber(PERF_CONFIG.LayeredHz) or 2
    if layHz > 0 and now - (X.layT or 0) >= (1 / layHz) then
        X.layT = now
        pcall(X.verifyLayered, charHum())
    end
    pcall(X.ensureClassic)
    local _, _, slots = X.strip()
    pcall(X.classicStep, slots)
    if next(X.hiddenKeys) or next(X.removedKeys) then
        pcall(X.enforceBanned)
    end
    if next(X.orig) == nil and not X.anyHide() then return end
    local want = X.want()
    for part in pairs(want) do
        if X.orig[part] == nil then X.orig[part] = UTIL.recOrig(part) end
        if part.Transparency ~= 1 then part.Transparency = 1 end
        if part:IsA("BasePart") then pcall(function() part.LocalTransparencyModifier = 1 end) end
    end
    for part, v in pairs(X.orig) do
        if not want[part] then
            if part.Parent then
                pcall(function()
                    part.Transparency = v
                    if part:IsA("BasePart") then part.LocalTransparencyModifier = 0 end
                end)
            end
            X.orig[part] = nil
        end
    end
end

-- AUTO SAVE
UTIL.slice()
function X.writeState()
    if not writefile then return end
    local data = {
        version = 3,
        save = X.save,
        auto = X.auto,
        manual = X.manual,
        worn = {},
        -- status SEMBUNYI / LEPAS bawaan (persist across script reload)
        hiddenKeys = {},
        removedKeys = {},
        hideBody = {},
    }
    if X.save then
        for _, it in ipairs(worn) do
            table.insert(data.worn, {
                id = it.id, name = it.name, typeId = it.typeId, adj = (it.kind == "acc" or it.kind == "prop") and it.adj or nil,
            })
        end
        for k, v in pairs(X.hiddenKeys) do
            if v then data.hiddenKeys[#data.hiddenKeys + 1] = k end
        end
        for k, v in pairs(X.removedKeys) do
            if v then data.removedKeys[#data.removedKeys + 1] = k end
        end
        for k, v in pairs(X.hideBody) do
            if v then data.hideBody[#data.hideBody + 1] = k end
        end
        -- PATCH: skala manual (SEMUA + per bagian) ikut tersimpan
        data.scale = { all = X.userAll, part = {} }
        for k, v in pairs(X.userPart) do data.scale.part[k] = v end
    end
    pcall(function() writefile(STATE_FILE, HttpService:JSONEncode(data)) end)
end

function X.queueSave()
    if not (X.loaded and X.save and writefile) then return end
    X.saveTok += 1
    local my = X.saveTok
    task.delay(0.6, function()
        if my == X.saveTok then X.writeState() end
    end)
end

-- info item
local function getInfo(id)
    if infoCache[id] then return infoCache[id] end
    local ok, d = pcall(function() return MarketplaceService:GetProductInfo(id, Enum.InfoType.Asset) end)
    if ok and type(d) == "table" then
        infoCache[id] = { name = d.Name or ("Item " .. id), typeId = tonumber(d.AssetTypeId) }
        return infoCache[id]
    end
end

UTIL.slice()
local function typeIdOf(at)
    if typeof(at) == "EnumItem" then return at.Value end
    if type(at) == "number" then return at end
    if type(at) == "string" then
        local ok, e = pcall(function() return Enum.AvatarAssetType[at] end)
        if ok and e then return e.Value end
    end
end

-- muat Accessory (GetObjects)
local function loadAccessory(id)
    if objCache[id] then return objCache[id] end
    local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
    if not ok or type(objs) ~= "table" then return nil end
    local acc
    for _, o in ipairs(objs) do
        if o:IsA("Accoutrement") then acc = o break end
        local f = o:FindFirstChildWhichIsA("Accoutrement", true)
        if f then acc = f break end
    end
    if not acc then
        for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end
        return nil
    end
    pcall(function() acc.Parent = nil end)
    for _, d in ipairs(acc:GetDescendants()) do -- aksesoris tidak perlu skrip
        if d:IsA("LuaSourceContainer") then pcall(function() d:Destroy() end) end
    end
    objCache[id] = acc
    return acc
end

-- Pasang & atur aksesoris: Handle dilas ke badan lewat Attachment, ukuran ikut skala badan
UTIL.slice()
local function newAdj() return { px = 0, py = 0, pz = 0, rx = 0, ry = 0, rz = 0, s = 1, fx = 1 } end

local function accFolder(char)
    local f = char:FindFirstChild("INORHub_Clothes")
    if not f then
        f = Instance.new("Folder")
        f.Name = "INORHub_Clothes"
        f.Parent = char
    end
    return f
end

local function partScale(part)
    local os = part:FindFirstChild("OriginalSize")
    if os and os:IsA("Vector3Value") then
        local v = os.Value
        local sum = v.X + v.Y + v.Z
        if sum > 0 then
            local cur = part.Size
            local b, a = part:GetAttribute("INOR_SZB"), part:GetAttribute("INOR_SZA")
            if typeof(b) == "Vector3" and typeof(a) == "Vector3" and (cur - a).Magnitude < 0.002 then cur = b end -- ukuran dasar (sebelum diperbesar / diperkecil lewat ATUR)
            local r = (cur.X + cur.Y + cur.Z) / sum
            if r > 0.2 and r < 5 then return r end
        end
    end
    return 1
end

X.partScale, X.accFolder = partScale, accFolder

-- PATCH ANTI-TUMPUK: saat reset (tiap menit / saat mati) game ikut meng-clone karakter / rig, sehingga folder
-- INORHub_Clothes dan aksesoris katalog lama ikut tersalin LALU script memasang yang baru -> dobel bertumpuk.
-- Di sini sisa dobel dibuang: hanya SATU salinan per item yang disimpan (yang sedang dipakai script diutamakan).
function X.dedupeClothes(char)
    if X.cloneOn or not (char and char.Parent) then return end
    local keep = {}
    for _, it in ipairs(worn) do
        if it.model then keep[it.model] = true end
    end
    for _, cur in pairs(X.bm or {}) do
        for _, pt in ipairs(cur.parts or {}) do keep[pt] = true end
    end
    if X.hm then keep[X.hm] = true end
    for _, c in pairs(X.fbAcc or {}) do keep[c] = true end
    -- buang anggota dobel dari satu kelompok: yang dipakai script dipertahankan, kalau tidak ada -> yang terakhir
    local function trim(list)
        if #list < 2 then return end
        local has = false
        for _, c in ipairs(list) do
            if keep[c] then has = true break end
        end
        for i, c in ipairs(list) do
            if not keep[c] and (has or i < #list) then pcall(function() c:Destroy() end) end
        end
    end
    -- 1) folder INORHub_Clothes kembar -> satukan
    local folders = {}
    for _, ch in ipairs(char:GetChildren()) do
        if ch:IsA("Folder") and ch.Name == "INORHub_Clothes" then folders[#folders + 1] = ch end
    end
    local main = folders[1]
    if #folders > 1 then
        local bestN = -1
        for _, f in ipairs(folders) do
            local n = #f:GetChildren()
            for _, c in ipairs(f:GetChildren()) do
                if keep[c] then n += 1000 end
            end
            if n > bestN then main, bestN = f, n end
        end
        for _, f in ipairs(folders) do
            if f ~= main then
                for _, c in ipairs(f:GetChildren()) do
                    if keep[c] then pcall(function() c.Parent = main end) end
                end
                pcall(function() f:Destroy() end)
            end
        end
    end
    -- 2) bagian dengan nama sama di dalam folder
    if main and main.Parent then
        local byName = {}
        for _, c in ipairs(main:GetChildren()) do
            if c:IsA("BasePart") then
                byName[c.Name] = byName[c.Name] or {}
                table.insert(byName[c.Name], c)
            end
        end
        for _, list in pairs(byName) do trim(list) end
    end
    -- 3) aksesoris katalog dengan id aset sama
    local byId = {}
    for _, c in ipairs(char:GetChildren()) do
        if c:IsA("Accessory") then
            local aid = c:GetAttribute("INOR_AssetId")
            if aid ~= nil then
                byId[aid] = byId[aid] or {}
                table.insert(byId[aid], c)
            end
        end
    end
    for _, list in pairs(byId) do trim(list) end
end

X.FX_CLASSES = { "ParticleEmitter", "Trail", "Beam", "PointLight", "SpotLight", "SurfaceLight", "Fire", "Smoke" }

function X.fxList(m)
    local list = {}
    for _, d in ipairs(m:GetDescendants()) do
        for _, c in ipairs(X.FX_CLASSES) do
            if d:IsA(c) then list[#list + 1] = d break end
        end
    end
    return list
end

UTIL.slice()
function X.fxSeq(seq, r)
    local k = {}
    for i, kp in ipairs(seq.Keypoints) do
        k[i] = NumberSequenceKeypoint.new(kp.Time, kp.Value * r, kp.Envelope * r)
    end
    return NumberSequence.new(k)
end

function X.fxScale(list, r)
    for _, e in ipairs(list) do
        pcall(function()
            if e:IsA("ParticleEmitter") then
                e.Size = X.fxSeq(e.Size, r)
                e.Speed = NumberRange.new(e.Speed.Min * r, e.Speed.Max * r)
            elseif e:IsA("Trail") then
                e.WidthScale = X.fxSeq(e.WidthScale, r)
            elseif e:IsA("Beam") then
                e.Width0, e.Width1 = e.Width0 * r, e.Width1 * r
            elseif e:IsA("PointLight") or e:IsA("SpotLight") or e:IsA("SurfaceLight") then
                e.Range = e.Range * r
            elseif e:IsA("Fire") or e:IsA("Smoke") then
                e.Size = e.Size * r
            end
        end)
    end
end

-- UKURAN aksesoris: Accessory bukan Model (tidak punya ScaleTo), jadi part / attachment / mesh diskalakan manual
-- dari ukuran awal salinan (disimpan di it.sclBase) -> hasilnya mutlak, bukan berlipat ganda
function X.scaleAcc(it, m, S)
    if m:IsA("Model") then
        pcall(function() m:ScaleTo(S) end)
        return
    end
    local sb = it.sclBase
    if not sb or sb.m ~= m then
        sb = { m = m, parts = {}, atts = {}, meshes = {}, joints = {} }
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("BasePart") then
                sb.parts[d] = d.Size
            elseif d:IsA("Attachment") then
                sb.atts[d] = d.Position
            elseif d:IsA("SpecialMesh") then
                sb.meshes[d] = { d.Scale, d.Offset }
            elseif d:IsA("JointInstance") and d.Name ~= "AccessoryWeld" then
                sb.joints[d] = { d.C0, d.C1 }
            end
        end
        it.sclBase = sb
    end
    for part, sz in pairs(sb.parts) do
        if part.Parent then pcall(function() part.Size = sz * S end) end
    end
    for att, pos in pairs(sb.atts) do
        if att.Parent then pcall(function() att.Position = pos * S end) end
    end
    for mesh, v in pairs(sb.meshes) do
        if mesh.Parent then
            pcall(function()
                if mesh.MeshType == Enum.MeshType.FileMesh then mesh.Scale = v[1] * S end
                mesh.Offset = v[2] * S
            end)
        end
    end
    for j, v in pairs(sb.joints) do
        if j.Parent then
            pcall(function()
                j.C0 = v[1].Rotation + v[1].Position * S
                j.C1 = v[2].Rotation + v[2].Position * S
            end)
        end
    end
end

local function applyAdj(it)
    local m, w, b = it.model, it.weld, it.base
    if not (m and m.Parent and w and w.Parent and b) then return end
    local a = it.adj
    local S = (it.fit or 1) * a.s
    X.scaleAcc(it, m, S)
    if it.fxList then
        local want = a.fx or 1
        local r = want / (it.fxApplied or 1)
        if math.abs(r - 1) > 0.0001 then
            X.fxScale(it.fxList, r)
            it.fxApplied = want
        end
    end
    local off = CFrame.new(a.px, a.py, a.pz) * CFrame.Angles(math.rad(a.rx), math.rad(a.ry), math.rad(a.rz))
    pcall(function()
        if b.att then
            w.C1 = b.att.CFrame
        else
            w.C1 = CFrame.new(b.c1.Position * S) * (b.c1 - b.c1.Position)
        end
        w.C0 = b.c0 * off
    end)
end

UTIL.slice()
local function detachAcc(it)
    if it.model then pcall(function() it.model:Destroy() end) end
    it.model, it.weld, it.base, it.adjustable = nil, nil, nil, false
    it.sclBase = nil
    it.fxList, it.fxApplied, it.hasFx = nil, nil, false
end

local function attachAcc(it, char)
    detachAcc(it)
    local acc = it.template:Clone()
    local h = acc:FindFirstChild("Handle")
    if not h then acc:Destroy() return false end
    local att, bodyAtt, bodyPart
    for _, a in ipairs(h:GetChildren()) do
        if a:IsA("Attachment") then
            for _, p in ipairs(char:GetChildren()) do
                if p:IsA("BasePart") then
                    local ba = p:FindFirstChild(a.Name)
                    if ba and ba:IsA("Attachment") then att, bodyAtt, bodyPart = a, ba, p break end
                end
            end
            if att then break end
        end
    end
    local base = {}
    if att then
        base.att, base.c0 = att, bodyAtt.CFrame
    else
        bodyPart = char:FindFirstChild("Head")
        if not bodyPart then acc:Destroy() return false end
        local okP, ap = pcall(function() return acc.AttachmentPoint end)
        base.c0 = CFrame.new(0, bodyPart.Size.Y / 2, 0)
        base.c1 = (okP and typeof(ap) == "CFrame") and ap or CFrame.new()
    end
    -- PATCH LANGSUNG: aksesoris dipasang sebagai Accessory langsung di karakter (workspace.<Karakter>["Accessory (nama)"])
    local m = acc
    local nm = tostring(acc.Name)
    if nm:sub(1, 9) ~= "Accessory" then nm = "Accessory (" .. tostring(it.name or it.id) .. ")" end
    m.Name = nm
    pcall(function() m:SetAttribute("INORHub", true) end)
    pcall(function()
        h.CanCollide, h.CanTouch, h.CanQuery, h.Massless, h.Anchored = false, false, false, true, false
    end)
    local w = Instance.new("Weld")
    w.Name = "AccessoryWeld"
    w.Part0, w.Part1 = bodyPart, h
    w.C0 = base.c0
    w.C1 = att and att.CFrame or base.c1
    w.Parent = h
    m.Parent = char
    -- tandai AssetId supaya InspectSync / menu native bisa mengenali item katalog
    pcall(function()
        m:SetAttribute("INOR_AssetId", it.id)
        m:SetAttribute("AssetId", it.id)
    end)
    it.model, it.weld, it.base, it.adjustable = m, w, base, true
    it.fit = partScale(bodyPart)
    it.fxList, it.fxApplied = X.fxList(m), 1 -- daftar efek di aksesoris ini
    it.hasFx = #it.fxList > 0
    applyAdj(it)
    pcall(X.dedupeClothes, char) -- buang sisa salinan lama (hasil clone saat reset)
    return true
end

UTIL.slice()
task.wait()
local function accRoot(char)
    if X.cloneOn and X.cloneRoot and X.cloneRoot.Parent then return X.cloneRoot end
    return char
end

local function accOk(it, char)
    local root = accRoot(char)
    return it.model ~= nil and it.model:IsDescendantOf(root)
        and it.weld ~= nil and it.weld.Parent ~= nil
        and it.weld.Part0 ~= nil and it.weld.Part0:IsDescendantOf(root)
end

local attachLock = false
local function reattachAcc()
    if attachLock then return end
    local char, hum = charHum()
    if not hum then return end
    attachLock = true
    for _, it in ipairs(worn) do
        if it.kind == "acc" and not accOk(it, char) then pcall(attachAcc, it, accRoot(char)) end
    end
    attachLock = false
end

-- PATCH: pasang ulang SEMUA aksesori manual setelah titik tempel badan berubah (kaki Korblox dipasang / dilepas),
-- supaya posisinya dihitung dari kaki yang sekarang terlihat, bukan dari kaki lama.
function X.refitAcc()
    X.attDirty = false
    if attachLock or X.cloneOn then return end
    local char, hum = charHum()
    if not hum then return end
    attachLock = true
    for _, it in ipairs(worn) do
        if it.kind == "acc" and it.template then pcall(attachAcc, it, accRoot(char)) end
    end
    attachLock = false
end

function X.weldLayered(c, char)
    local h = c:FindFirstChild("Handle")
    if not (h and h:IsA("BasePart")) then return false end
    for _, d in ipairs(h:GetChildren()) do
        if d:IsA("JointInstance") or d:IsA("WeldConstraint") then pcall(function() d:Destroy() end) end
    end
    pcall(function()
        h.CanCollide, h.CanTouch, h.CanQuery, h.Massless, h.Anchored = false, false, false, true, false
    end)
    local att, bodyAtt, bodyPart
    for _, a in ipairs(h:GetChildren()) do
        if a:IsA("Attachment") then
            for _, bp in ipairs(char:GetChildren()) do
                if bp:IsA("BasePart") then
                    local ba = bp:FindFirstChild(a.Name)
                    if ba and ba:IsA("Attachment") then att, bodyAtt, bodyPart = a, ba, bp break end
                end
            end
            if att then break end
        end
    end
    if not bodyPart then
        bodyPart = char:FindFirstChild("LowerTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
        if not bodyPart then return false end
    end
    local w = Instance.new("Weld")
    w.Name = "AccessoryWeld"
    w.Part0, w.Part1 = bodyPart, h
    w.C0 = bodyAtt and bodyAtt.CFrame or CFrame.new()
    w.C1 = att and att.CFrame or CFrame.new()
    w.Parent = h
    c.Parent = char
    return true
end

UTIL.slice()
X.skel = { m = {}, a = {} }
function X.outfitModel()
    local od = D.outfitDesc
    if not od then return nil end
    if X.omDesc == od then return X.om or nil end
    X.omDesc, X.om = od, false
    local ok, mdl = pcall(function()
        return Players:CreateHumanoidModelFromDescription(od, Enum.HumanoidRigType.R15)
    end)
    if ok and mdl then
        for _, d in ipairs(mdl:GetDescendants()) do
            if d:IsA("LuaSourceContainer") then pcall(function() d:Destroy() end) end
        end
        X.om = mdl
    end
    return X.om or nil
end

-- PATCH SUSUNAN BADAN BUNDLE: bagian badan katalog (lapisan di folder INORHub_Clothes) punya titik sambung
-- (RigAttachment) sendiri yang posisinya beda dari badan R15 standar (bahu, siku, leher, pinggang bundle seperti
-- Korblox Deathspeaker). Badan asli tetap dipakai (hanya disembunyikan), jadi sambungannya (Motor6D) dicocokkan
-- dengan titik sambung bagian katalog - cara yang sama dipakai Roblox menyusun rig R15 - supaya lengan, kepala
-- dan torso tersusun persis seperti bundle aslinya. Hasil: { [Motor6D] = { C0, C1 } }
function X.overlaySkel(model, folder, getR)
    local out = {}
    if not (model and folder) then return out end
    local ov = {}
    for _, pt in ipairs(folder:GetChildren()) do
        if pt:IsA("BasePart") then ov[pt.Name] = pt end
    end
    if next(ov) == nil then return out end
    local function att(owner, native, an)
        local a = owner:FindFirstChild(an)
        if not (a and a:IsA("Attachment")) then return nil end
        local cf = a.CFrame
        if owner ~= native then -- titik sambung lapisan katalog ikut skala badan (ukuran lapisan = ukuran asli x skala)
            local r = getR and getR(native) or 1
            if r ~= 1 then cf = cf.Rotation + cf.Position * r end
        end
        return cf
    end
    for _, j in ipairs(model:GetDescendants()) do
        if j:IsA("Motor6D") and j.Part0 and j.Part1 and j.Part0.Parent == model and j.Part1.Parent == model
            and not j:FindFirstAncestorOfClass("Accessory") then
            local o0, o1 = ov[j.Part0.Name], ov[j.Part1.Name]
            if o0 or o1 then
                local an = j.Name .. "RigAttachment"
                local c0 = att(o0 or j.Part0, j.Part0, an)
                local c1 = att(o1 or j.Part1, j.Part1, an)
                if c0 and c1 then out[j] = { c0, c1 } end
            end
        end
    end
    return out
end

-- terapkan ke karakter utama (R15). noApply = true -> hanya perbarui nilai dasar sambungan (dipanggil dari applyBodyOff)
-- OPTIMASI: daftar Motor6D karakter disimpan (cache) dan hanya dibaca ulang kalau ada sendi ditambah / dibuang,
-- supaya char:GetDescendants() tidak dipanggil berkali-kali tiap 0,5 detik.
function X.motors(char)
    local c = X.motorC
    if not (c and c.char == char and not c.dirty) then
        if not c or c.char ~= char then
            if c then
                for _, cn in ipairs(c.conns) do pcall(function() cn:Disconnect() end) end
            end
            c = { char = char, conns = {}, dirty = true }
            c.conns[1] = char.DescendantAdded:Connect(function(d) if d.ClassName == "Motor6D" then c.dirty = true end end)
            c.conns[2] = char.DescendantRemoving:Connect(function(d) if d.ClassName == "Motor6D" then c.dirty = true end end)
            X.motorC = c
        end
        local list = {}
        for _, j in ipairs(char:GetDescendants()) do
            if j:IsA("Motor6D") then list[#list + 1] = j end
        end
        c.list, c.dirty = list, false
    end
    return c.list
end

function X.syncOverlaySkel(noApply)
    if X.cloneOn then return end
    local char = UTIL.char()
    if not (char and char.Parent) or UTIL.rigOfModel(char) ~= "R15" then return end
    local folder = char:FindFirstChild("INORHub_Clothes")
    local want = folder and X.overlaySkel(char, folder, X.partScale) or {}
    local changed = false
    for j, w in pairs(want) do
        if j:GetAttribute("INOR_OC0") == nil then -- simpan posisi sambungan asli (untuk dikembalikan saat bagian dilepas)
            j:SetAttribute("INOR_OC0", j:GetAttribute("INOR_C0") or j.C0)
            j:SetAttribute("INOR_OC1", j:GetAttribute("INOR_C1") or j.C1)
        end
        if j:GetAttribute("INOR_C0") ~= w[1] or j:GetAttribute("INOR_C1") ~= w[2] then
            j:SetAttribute("INOR_C0", w[1])
            j:SetAttribute("INOR_C1", w[2])
            changed = true
        end
    end
    if next(want) ~= nil then X.bodyOffUsed = true end
    for _, j in ipairs(X.motors(char)) do -- bagian katalog sudah dilepas -> sambungan kembali seperti semula
        if j.Parent and not want[j] and j:GetAttribute("INOR_OC0") ~= nil then
            j:SetAttribute("INOR_C0", j:GetAttribute("INOR_OC0"))
            j:SetAttribute("INOR_C1", j:GetAttribute("INOR_OC1"))
            j:SetAttribute("INOR_OC0", nil)
            j:SetAttribute("INOR_OC1", nil)
            changed = true
        end
    end
    if changed and not noApply and X.applyBodyOff then pcall(X.applyBodyOff) end
end

function X.restoreSkeleton()
    for m, o in pairs(X.skel.m) do
        if m.Parent then pcall(function() m.C0, m.C1 = o[1], o[2] end) end
    end
    for a, cf in pairs(X.skel.a) do
        if a.Parent then pcall(function() a.CFrame = cf end) end
    end
    X.skel.m, X.skel.a = {}, {}
end

function X.syncSkeleton()
    local char = UTIL.char()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local T = D.outfitDesc and X.outfitModel()
    if not (char and hum and T and hum.RigType == Enum.HumanoidRigType.R15) then
        if next(X.skel.m) or next(X.skel.a) then X.restoreSkeleton() end
        return
    end
    local changed = false
    local mc = {}
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("Motor6D") and not d:FindFirstAncestorOfClass("Accessory") and not d:FindFirstAncestor("INORHub_Clothes") then
            mc[d.Name] = d
        end
    end
    for _, mt in ipairs(T:GetDescendants()) do
        if mt:IsA("Motor6D") and not mt:FindFirstAncestorOfClass("Accessory") then
            local m = mc[mt.Name]
            if m and (m.C0 ~= mt.C0 or m.C1 ~= mt.C1) then
                if not X.skel.m[m] then X.skel.m[m] = { m.C0, m.C1 } end
                pcall(function() m.C0, m.C1 = mt.C0, mt.C1 end)
                changed = true
            end
        end
    end
    for _, tp in ipairs(T:GetChildren()) do
        if tp:IsA("BasePart") then
            local np = char:FindFirstChild(tp.Name)
            if np and np:IsA("BasePart") then
                for _, ta in ipairs(tp:GetChildren()) do
                    if ta:IsA("Attachment") then
                        local na = np:FindFirstChild(ta.Name)
                        if na and na:IsA("Attachment") and na.CFrame ~= ta.CFrame then
                            if not X.skel.a[na] then X.skel.a[na] = na.CFrame end
                            pcall(function() na.CFrame = ta.CFrame end)
                            changed = true
                        end
                    end
                end
            end
        end
    end
    if changed then
        for _, it in ipairs(worn) do
            if it.kind == "acc" and it.template then pcall(attachAcc, it, char) end
        end
        X.hmT = 0
    end
end

UTIL.slice()
X.fbAcc = {}
function X.verifyLayered(char, hum)
    for id, inst in pairs(X.fbAcc) do
        local keep = false
        for _, it in ipairs(worn) do
            if it.id == id and it.lay then keep = true break end
        end
        if not keep then pcall(function() inst:Destroy() end) X.fbAcc[id] = nil end
    end
    if not (char and hum) then return end
    for _, it in ipairs(worn) do
        if it.lay then
            local fb = X.fbAcc[it.id]
            local okW = false
            if fb and fb.Parent == char then
                local hd = fb:FindFirstChild("Handle")
                local w0 = hd and hd:FindFirstChild("AccessoryWeld")
                okW = w0 ~= nil and w0.Part0 ~= nil and w0.Part0:IsDescendantOf(char)
            end
            if not okW then
                if fb then pcall(function() fb:Destroy() end) X.fbAcc[it.id] = nil end
                local c = it.lay:Clone()
                pcall(function() c:SetAttribute("INORHub", true) end)
                if it.entry then
                    for _, wl in ipairs(c:GetDescendants()) do
                        if wl:IsA("WrapLayer") then
                            pcall(function()
                                if it.entry.Order then wl.Order = it.entry.Order end
                                if it.entry.Puffiness then wl.Puffiness = it.entry.Puffiness end
                            end)
                        end
                    end
                end
                if X.weldLayered(c, char) then X.fbAcc[it.id] = c else pcall(function() c:Destroy() end) end
            end
        end
    end
end

UTIL.slice()
function X.stopClone()
    local was = X.cloneOn
    X.cloneOn, X.cloneName, X.cloneKey, X.cloneRoot = false, nil, nil, nil
    if was and UTIL.cloneEntryActive and UTIL.cloneEntryActive() then pcall(UTIL.stopTryOn, false) end
end

-- ===== PERBAIKAN BUNDLE / BAGIAN BADAN =====
-- Masalah lama: saat bundle dipakai, model katalog dibangun HANYA dari outfit bundle
-- (warna bawaan abu-abu + tanpa baju/aksesoris pemain). Sekarang: avatar pemain jadi dasar,
-- lalu bagian bundle ditimpa di atasnya (badan, kepala, wajah, ukuran, animasi, aksesori bundle).
X.GRAY = { 163 / 255, 162 / 255, 165 / 255 }
function X.isDefaultGray(c)
    if type(c) ~= "table" then return true end
    return math.abs(c[1] - X.GRAY[1]) < 0.02 and math.abs(c[2] - X.GRAY[2]) < 0.02 and math.abs(c[3] - X.GRAY[3]) < 0.02
end

-- warna kulit yang benar-benar terlihat di karakter asli
function X.realColors(char)
    local out = {}
    if not char then return out end
    local bc = char:FindFirstChildOfClass("BodyColors")
    local keys = {
        HeadColor = { "HeadColor3", { "Head" } },
        TorsoColor = { "TorsoColor3", { "UpperTorso", "Torso" } },
        LeftArmColor = { "LeftArmColor3", { "LeftUpperArm", "Left Arm" } },
        RightArmColor = { "RightArmColor3", { "RightUpperArm", "Right Arm" } },
        LeftLegColor = { "LeftLegColor3", { "LeftUpperLeg", "Left Leg" } },
        RightLegColor = { "RightLegColor3", { "RightUpperLeg", "Right Leg" } },
    }
    for k, def in pairs(keys) do
        local c
        if bc then
            local ok, v = pcall(function() return bc[def[1]] end)
            if ok and typeof(v) == "Color3" then c = v end
        end
        if not c then
            for _, nm in ipairs(def[2]) do
                local p = char:FindFirstChild(nm)
                if p and p:IsA("BasePart") then c = p.Color break end
            end
        end
        if c then out[k] = { c.R, c.G, c.B } end
    end
    return out
end

-- PATCH WARNA ASLI: warna badan avatar disimpan SEBELUM bundle dipasang (per karakter), lalu dipakai lagi di
-- deskripsi, di part badan, dan di lapisan katalog supaya bundle tidak mengubah warna kulit. Kalau warna yang
-- terbaca ternyata hampir semua hitam (sisa pewarnaan lama di karakter yang sama), dipakai warna avatar akun.
X.origCol = setmetatable({}, { __mode = "k" })
function X.captureOrig(char)
    if not char or X.origCol[char] then return end
    local t, dark = {}, 0
    for k, v in pairs(X.realColors(char)) do
        local c = Color3.new(v[1], v[2], v[3])
        t[k] = c
        if c.R < 0.1 and c.G < 0.1 and c.B < 0.1 then dark += 1 end
    end
    if dark >= 3 then
        if X.userDesc == nil then
            local okU, du = pcall(function() return Players:GetHumanoidDescriptionFromUserId(Player.UserId) end)
            X.userDesc = (okU and du) or false
        end
        if X.userDesc then
            for k in pairs(t) do
                local okV, v = pcall(function() return X.userDesc[k] end)
                if okV and typeof(v) == "Color3" then t[k] = v end
            end
        end
    end
    if next(t) then X.origCol[char] = t end
end
-- warna asli yang dipertahankan selama bundle dipakai (nil = fitur mati / tidak ada bundle)
-- PATCH TANPA HITAM: warna kulit asli yang terbaca hampir hitam (sisa pewarnaan bundle lama / game) diganti warna kulit
-- avatar yang sebenarnya, supaya bundle selalu memakai warna badan kita, bukan hitam.
X.BUNDLE_NO_BLACK = true
function X.isDark(c)
    return typeof(c) == "Color3" and c.R < 0.12 and c.G < 0.12 and c.B < 0.12
end
X.noBlackCache = setmetatable({}, { __mode = "k" })
function X.noBlack(char, t)
    if not (X.BUNDLE_NO_BLACK and t) then return t end
    local hit = X.noBlackCache[char]
    if hit and hit.src == t then return hit.out end
    local keys = { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" }
    local anyDark = false
    for _, k in ipairs(keys) do
        if X.isDark(t[k]) then anyDark = true break end
    end
    if not anyDark then return t end
    if X.userDesc == nil then
        local okU, du = pcall(function() return Players:GetHumanoidDescriptionFromUserId(Player.UserId) end)
        X.userDesc = (okU and du) or false
    end
    local function from(src, k)
        if not src then return nil end
        local ok, v = pcall(function() return src[k] end)
        if ok and typeof(v) == "Color3" and not X.isDark(v) then return v end
    end
    local fb
    for _, k in ipairs(keys) do
        if typeof(t[k]) == "Color3" and not X.isDark(t[k]) then fb = t[k] break end
    end
    if not fb then
        for _, src in ipairs({ X.userDesc, X.pristine, D.base }) do
            for _, k in ipairs(keys) do
                fb = fb or from(src, k)
            end
            if fb then break end
        end
    end
    fb = fb or Color3.fromRGB(163, 162, 165)
    local out = {}
    for _, k in ipairs(keys) do
        local c = t[k]
        if c == nil then
            out[k] = nil
        elseif X.isDark(c) then
            out[k] = from(X.userDesc, k) or fb
        else
            out[k] = c
        end
    end
    X.noBlackCache[char] = { src = t, out = out }
    return out
end
function X.keepColors(char)
    if not (X.BUNDLE_KEEP_COLOR and X.bundleDesc and char) then return nil end
    return X.noBlack(char, X.origCol[char])
end

-- deskripsi avatar asli (sebelum item kita diterapkan) + pengecekan apakah deskripsi baru sudah membawa item kita
function X.pristineHasOurs(d)
    local P = X.pristine
    if not (P and d) then return false end
    for k, v in pairs(X.lastApplied or {}) do
        local okA, a = pcall(function() return d[k] end)
        local okB, b = pcall(function() return P[k] end)
        if okA and okB and tonumber(a) == tonumber(v) and tonumber(b) ~= tonumber(v) then return true end
    end
    if next(X.lastAccs or {}) ~= nil then
        local okG, la = pcall(function() return d:GetAccessories(true) end)
        local okH, lb = pcall(function() return P:GetAccessories(true) end)
        if okG and okH and type(la) == "table" and type(lb) == "table" then
            local had = {}
            for _, a in ipairs(lb) do had[tonumber(a.AssetId) or a.AssetId] = true end
            for _, a in ipairs(la) do
                local id = tonumber(a.AssetId) or a.AssetId
                if X.lastAccs[id] and not had[id] then return true end
            end
        end
    end
    return false
end

-- avatar pemain saat ini (baju, aksesoris, warna, badan) dalam bentuk data
UTIL.slice()
function X.playerData()
    local char, hum = charHum()
    local data
    if hum then
        local okD, d = pcall(function() return hum:GetAppliedDescription() end)
        if okD and d then data = UTIL.serializeDesc(d) end
    end
    data = data or { ids = {}, colors = {}, scales = {}, acc = {}, anims = {} }
    -- cadangan: kalau game tidak menyimpan deskripsi (baju / aksesoris tidak terbaca), pakai avatar akun
    local hasLook = (data.ids.Shirt or 0) ~= 0 or (data.ids.Pants or 0) ~= 0 or (data.ids.GraphicTShirt or 0) ~= 0
        or #data.acc > 0
    local realDressed = false
    if char then
        for _, c in ipairs(char:GetChildren()) do
            if c:IsA("Shirt") or c:IsA("Pants") or c:IsA("ShirtGraphic") or (c:IsA("Accessory") and not c:GetAttribute("INORHub")) then
                realDressed = true break
            end
        end
    end
    if not hasLook and realDressed then
        if X.userDesc == nil then
            local okU, du = pcall(function() return Players:GetHumanoidDescriptionFromUserId(Player.UserId) end)
            X.userDesc = (okU and du) or false
        end
        if X.userDesc then
            local u = UTIL.serializeDesc(X.userDesc)
            for _, k in ipairs({ "Shirt", "Pants", "GraphicTShirt", "Face" }) do
                if (data.ids[k] or 0) == 0 and (u.ids[k] or 0) ~= 0 then data.ids[k] = u.ids[k] end
            end
            if #data.acc == 0 then data.acc = u.acc end
        end
    end
    -- warna: pakai warna asli yang terlihat, bukan abu-abu bawaan
    local rc = X.realColors(char)
    for k, v in pairs(rc) do data.colors[k] = v end
    return data
end

-- gabungkan avatar pemain + bundle (bundle menimpa badan, baju & aksesoris pemain tetap)
UTIL.slice()
function X.mergedBaseData()
    local data = X.playerData()
    local bd = X.bundleDesc
    if not bd then return data end
    local b = UTIL.serializeDesc(bd)
    for _, k in ipairs({ "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg", "Face", "Shirt", "Pants", "GraphicTShirt" }) do
        local v = b.ids[k]
        if v and v ~= 0 then data.ids[k] = v end
    end
    for k, c in pairs(b.colors) do
        if not X.BUNDLE_KEEP_COLOR and not X.isDefaultGray(c) then data.colors[k] = c end -- abu-abu = "tidak diatur", warna kulit tetap milik pemain
    end
    if next(b.scales) then data.scales = b.scales end
    for k, v in pairs(b.anims) do data.anims[k] = v end
    -- aksesori bundle: rambut / alis / bulu mata bundle menggantikan yang lama, lainnya ditambahkan
    local replace = {}
    for _, a in ipairs(b.acc) do
        if a.AccessoryType == "Hair" or a.AccessoryType == "Eyebrow" or a.AccessoryType == "Eyelash" then
            replace[a.AccessoryType] = true
        end
    end
    local list, seen = {}, {}
    for _, a in ipairs(data.acc) do
        if not replace[a.AccessoryType] then
            list[#list + 1] = a
            seen[a.AssetId] = true
        end
    end
    for _, a in ipairs(b.acc) do
        if not seen[a.AssetId] then
            list[#list + 1] = a
            seen[a.AssetId] = true
        end
    end
    data.acc = list
    return data
end

UTIL.slice()
function X.buildCloneData()
    local data = X.mergedBaseData()
    for k, c in pairs(X.skin or {}) do data.colors[k] = { c.R, c.G, c.B } end
    local have, wornAcc, wornProp, wornManual = {}, {}, {}, {}
    for _, a in ipairs(data.acc) do have[a.AssetId] = a end
    for _, it in ipairs(worn) do
        local sp = TYPES[it.typeId]
        if sp then
            if sp[1] == "acc" then
                wornAcc[it.id] = true
                if it.kind == "acc" then
                    wornManual[it.id] = true -- dipasang manual di model
                elseif not have[it.id] then
                    local layered = (sp[4] == true) or it.layered == true or it.lay ~= nil
                    local e = { AssetId = it.id, AccessoryType = sp[3], IsLayered = layered }
                    if layered then
                        e.Order = (it.entry and it.entry.Order) or X.LAYER_ORDER[sp[3]] or 1
                        e.Puffiness = (it.entry and it.entry.Puffiness) or 1
                    end
                    table.insert(data.acc, e)
                    have[it.id] = e
                end
            elseif it.prop then
                data.ids[it.prop] = it.id
                wornProp[it.prop] = true
            end
        end
    end
    if next(wornManual) then
        local nm = {}
        for _, a in ipairs(data.acc) do
            if not wornManual[a.AssetId] then table.insert(nm, a) end
        end
        data.acc = nm
    end
    if X.bundleDesc and next(X.gone) then
        local base
        local _, hum2 = charHum()
        local okB, bd = pcall(function() return hum2:GetAppliedDescription() end)
        if okB and bd then base = UTIL.serializeDesc(bd) end
        local colorOf = { Head = "HeadColor", Torso = "TorsoColor", LeftArm = "LeftArmColor", RightArm = "RightArmColor",
            LeftLeg = "LeftLegColor", RightLeg = "RightLegColor" }
        local bodyGone = false
        for prop in pairs(X.PROP_TYPE) do
            local id = data.ids[prop]
            if id and id ~= 0 and X.gone[id] and not wornProp[prop] then
                data.ids[prop] = (base and base.ids[prop]) or 0
                local ck = colorOf[prop]
                if ck then
                    bodyGone = true
                    if base and base.colors[ck] then data.colors[ck] = base.colors[ck] end
                end
            end
        end
        if bodyGone and base then data.scales = base.scales end
        local left = {}
        for _, a in ipairs(data.acc) do
            if not (X.gone[a.AssetId] and not wornAcc[a.AssetId]) then table.insert(left, a) end
        end
        data.acc = left
    end
    local sT, sP = X.strip()
    local keep = {}
    for _, a in ipairs(data.acc) do
        if not (sT[a.AccessoryType] and not wornAcc[a.AssetId]) then table.insert(keep, a) end
    end
    data.acc = keep
    for k in pairs(sP) do
        if not wornProp[k] then data.ids[k] = 0 end
    end
    if X.userAll then -- skala SEMUA buatan sendiri menang atas skala bundle di model katalog
        local es = X.effScale()
        if es then
            data.scales = data.scales or {}
            for k, v in pairs(es) do data.scales[k] = v end
        end
    end
    return data
end

-- pasang aksesoris (yang bisa diatur) langsung di model katalog, lengkap dengan posisi / ukuran hasil ATUR
UTIL.slice()
function X.attachClone(model)
    X.cloneRoot = model
    pcall(X.psApply, model) -- skala per bagian juga dipakai di model katalog
    for _, it in ipairs(worn) do
        if it.kind == "acc" and it.template then pcall(attachAcc, it, model) end
    end
end

function X.pushClone()
    if not (X.cloneOn and UTIL.startTryOn) then return end
    local entry = { id = "catalog_" .. tostring(X.cloneKey or "mix"), name = tostring(X.cloneName or "Katalog"),
        data = X.buildCloneData(), copyPose = true, onModel = X.attachClone }
    setStatus("Memasang model katalog...", C.sub)
    UTIL.startTryOn(entry)
end

-- skala avatar ASLI (sebelum bundle / skala buatan sendiri), dibaca dari deskripsi dasar
function X.baseScale()
    local b = D.base or X.pristine
    if not b then return nil end
    local out = {}
    for _, k in ipairs({ "HeightScale", "WidthScale", "DepthScale", "HeadScale", "BodyTypeScale", "ProportionScale" }) do
        local ok, v = pcall(function() return b[k] end)
        if ok and type(v) == "number" then out[k] = v end
    end
    return next(out) and out or nil
end

function X.forceScale(hum)
    local sc = X.effScale()
    if sc == nil and X.scaleOrig then sc = X.baseScale() end -- PATCH RESET ASLI: paksa kembali ke skala avatar asli
    if not (hum and type(sc) == "table") then return end
    local map = { HeightScale = "BodyHeightScale", WidthScale = "BodyWidthScale", DepthScale = "BodyDepthScale",
        HeadScale = "HeadScale", BodyTypeScale = "BodyTypeScale", ProportionScale = "BodyProportionScale" }
    for k, n in pairs(map) do
        if type(sc[k]) == "number" then
            local v = hum:FindFirstChild(n)
            if not (v and v:IsA("NumberValue")) then
                v = Instance.new("NumberValue")
                v.Name = n
                v.Parent = hum
            end
            pcall(function() v.Value = sc[k] end)
        end
    end
end

UTIL.slice()
local COLOR_PARTS = {
    HeadColor = { "Head" },
    TorsoColor = { "UpperTorso", "LowerTorso", "Torso" },
    LeftArmColor = { "LeftUpperArm", "LeftLowerArm", "LeftHand", "Left Arm" },
    RightArmColor = { "RightUpperArm", "RightLowerArm", "RightHand", "Right Arm" },
    LeftLegColor = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "Left Leg" },
    RightLegColor = { "RightUpperLeg", "RightLowerLeg", "RightFoot", "Right Leg" },
}
UTIL.BX, UTIL.BD = X, D -- dipakai salinan rig (map khusus)
function X.forceColors(char)
    local cols = D.colors
    local keepC = X.keepColors(char)
    if keepC then -- warna asli dulu, warna kulit pilihan pemain menimpa di atasnya
        local m = {}
        for k, c in pairs(keepC) do m[k] = c end
        for k, c in pairs(cols or {}) do m[k] = c end
        cols = m
    end
    if not (char and type(cols) == "table" and next(cols)) then return end
    local bc = char:FindFirstChildOfClass("BodyColors")
    for prop, names in pairs(COLOR_PARTS) do
        local c = cols[prop]
        if typeof(c) == "Color3" then
            if bc then
                local ok = pcall(function() bc[prop .. "3"] = c end)
                if not ok then pcall(function() bc[prop] = BrickColor.new(c) end) end
            end
            for _, nm in ipairs(names) do
                local p = char:FindFirstChild(nm)
                if p and p:IsA("BasePart") then
                    -- PATCH TEKSTUR: bagian bertekstur (bundle boneka dll) TIDAK diwarnai, kalau tidak teksturnya jadi hitam
                    if X.bundleTexOn() and X.isTextured(p) and not X.skin[prop] then
                        pcall(function() p.Color = Color3.new(1, 1, 1) end)
                    else
                        pcall(function() p.Color = c end)
                    end
                end
            end
        end
    end
end

-- PATCH TEKSTUR: apakah bagian ini memakai tekstur (TextureID / SurfaceAppearance / SpecialMesh bertekstur)
function X.isTextured(p)
    local ok, r = pcall(function()
        if p:IsA("MeshPart") and p.TextureID ~= "" then return true end
        if p:FindFirstChildWhichIsA("SurfaceAppearance") then return true end
        local sm = p:FindFirstChildWhichIsA("SpecialMesh")
        return sm ~= nil and sm.TextureId ~= ""
    end)
    return ok and r == true
end
-- fitur putihkan tekstur aktif hanya selama ada bundle / bagian badan katalog yang dipakai
function X.bundleTexOn()
    if X.bundleDesc then return true end
    for prop in pairs(X.PROP_TYPE or {}) do
        if D.props[prop] and prop ~= "Shirt" and prop ~= "Pants" and prop ~= "GraphicTShirt" and prop ~= "Face" then return true end
    end
    return false
end
function X.fixTexturedColors(char)
    if not (char and X.bundleTexOn()) then return end
    for prop, names in pairs(COLOR_PARTS) do
        if not X.skin[prop] then
            for _, nm in ipairs(names) do
                local p = char:FindFirstChild(nm)
                if p and p:IsA("BasePart") and X.isTextured(p) then
                    local c = p.Color
                    if c.R < 0.999 or c.G < 0.999 or c.B < 0.999 then pcall(function() p.Color = Color3.new(1, 1, 1) end) end
                end
            end
        end
    end
end
task.spawn(function() -- engine / game bisa mewarnai ulang bagian badan: putihkan lagi bagian bertekstur berkala
    while true do
        task.wait(0.6)
        if X.bundleTexOn() then pcall(X.fixTexturedColors, UTIL.char()) end
    end
end)

X.skin, X.skinSel, X.skinTok = {}, { HeadColor = true, TorsoColor = true, LeftArmColor = true,
    RightArmColor = true, LeftLegColor = true, RightLegColor = true }, 0
function X.applySkin() -- warna kulit pilihan pemain selalu menang (bundle boleh mengganti D.colors)
    D.colors = D.colors or {}
    for k, c in pairs(X.skin) do D.colors[k] = c end
end

-- PATCH v15: karakter TIDAK PERNAH dipaksa jadi R6 (rig map tetap dipakai apa adanya, R6 maupun R15).
-- Yang "support R6" adalah ITEM / BUNDLE-nya: kalau ApplyDescription di karakter R6 bawaan game tidak menampilkan
-- bagian badan (Korblox dll), mesh bagian badan R6-nya (CharacterMesh) diambil dari model R6 sementara (tidak dipasang
-- ke karakter, langsung dibuang) lalu ditempel ke karakter R6 yang sedang dipakai. Rig karakter tidak diubah sama sekali.
X.R6PART = { Head = "Head", Torso = "Torso", LeftArm = "Left Arm", RightArm = "Right Arm", LeftLeg = "Left Leg", RightLeg = "Right Leg" }
X.R6TAG = "INOR_R6Item" -- tanda objek tempelan script (supaya bisa dibersihkan saat item dilepas)
X.r6HeadSave = setmetatable({}, { __mode = "k" }) -- Head (Part R6) -> SpecialMesh asli yang dicopot sementara
X.r6Save = setmetatable({}, { __mode = "k" }) -- karakter -> { {mesh asli, parent} }

function X.meshNum(v) return tostring(v):match("(%d+)%D*$") end

-- true kalau mesh item sudah ada di bagian tersebut
function X.r6Has(char, key, tpl)
    local cm = tpl.cms[1]
    local want = X.meshNum(cm and cm.MeshId or (tpl.sm and tpl.sm.MeshId))
    if not want then return true end
    local part = char:FindFirstChild(X.R6PART[key])
    local sm = part and part:FindFirstChildOfClass("SpecialMesh")
    if sm and X.meshNum(sm.MeshId) == want then return true end
    for _, c in ipairs(char:GetChildren()) do
        if c:IsA("CharacterMesh") and c.BodyPart.Name == key then return X.meshNum(c.MeshId) == want end
    end
    return false
end

X.r6Tpl = {} -- "RightLeg12345" -> { cms = {CharacterMesh}, sm = SpecialMesh|nil } | false (tidak ada mesh R6)

function X.r6Sig(char, key)
    local nm = X.R6PART[key]
    local p = char and nm and char:FindFirstChild(nm)
    if not p then return "-" end
    local s = { p.ClassName }
    pcall(function()
        if p:IsA("MeshPart") then s[#s + 1] = tostring(p.MeshId) .. tostring(p.TextureID) end
        for _, d in ipairs(p:GetChildren()) do
            if d:IsA("SpecialMesh") then s[#s + 1] = tostring(d.MeshId) .. tostring(d.TextureId) end
        end
        for _, d in ipairs(char:GetChildren()) do
            if d:IsA("CharacterMesh") and d.BodyPart.Name == key then
                s[#s + 1] = tostring(d.MeshId) .. tostring(d.BaseTextureId) .. tostring(d.OverlayTextureId)
            end
        end
    end)
    return table.concat(s, "|") -- ada "|" = bagian sudah memakai mesh khusus (bukan blok bawaan)
end

-- buang semua tempelan R6 milik script ini (dipanggil sebelum menempel ulang / saat item dilepas)
function X.r6Clean(char)
    if not char then return end
    if char == UTIL.char() then X.r6HeadOk = nil end
    for _, e in ipairs(X.r6Save[char] or {}) do
        pcall(function() e[1].Parent = e[2] end)
    end
    X.r6Save[char] = nil
    pcall(function() -- kepala: buang mesh tempelan, kembalikan mesh asli
        local head = char:FindFirstChild("Head")
        if head then
            for _, d in ipairs(head:GetChildren()) do
                if d:IsA("SpecialMesh") and d:GetAttribute(X.R6TAG) then d:Destroy() end
            end
            local old = X.r6HeadSave[head]
            if old then
                X.r6HeadSave[head] = nil
                if not old.Parent then old.Parent = head end
            end
        end
    end)
    pcall(function()
        for _, d in ipairs(char:GetChildren()) do
            if d:IsA("CharacterMesh") and d:GetAttribute(X.R6TAG) then d:Destroy() end
        end
        for _, nm in pairs(X.R6PART) do
            local p = char:FindFirstChild(nm)
            if p then
                for _, d in ipairs(p:GetChildren()) do
                    if d:IsA("SpecialMesh") and d:GetAttribute(X.R6TAG) then d:Destroy() end
                end
            end
        end
    end)
end

-- ambil mesh R6 sebuah item badan dari model R6 sementara (di-cache; model langsung dibuang)
function X.r6Template(prop, id)
    local key = prop .. tostring(id)
    local cached = X.r6Tpl[key]
    if cached ~= nil then return cached or nil end
    local res
    local okM, mdl = pcall(function()
        local d = Instance.new("HumanoidDescription")
        d[prop] = tonumber(id) or id
        local m
        local okA, mm = pcall(function()
            return Players:CreateHumanoidModelFromDescriptionAsync(d, Enum.HumanoidRigType.R6)
        end)
        if okA and mm then
            m = mm
        else
            m = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R6)
        end
        pcall(function() d:Destroy() end)
        return m
    end)
    if okM and mdl then
        res = { cms = {}, sm = nil }
        pcall(function()
            for _, c in ipairs(mdl:GetChildren()) do
                if c:IsA("CharacterMesh") and c.BodyPart.Name == prop then res.cms[#res.cms + 1] = c:Clone() end
            end
            local p = mdl:FindFirstChild(X.R6PART[prop])
            local sm = p and p:FindFirstChildOfClass("SpecialMesh")
            if sm then res.sm = sm:Clone() end
        end)
        pcall(function() mdl:Destroy() end)
    end
    res = res or { cms = {}, sm = nil }
    if prop ~= "Head" and #res.cms == 0 then
        pcall(function()
            for _, o in ipairs(game:GetObjects("rbxassetid://" .. tostring(id))) do
                local list = o:GetDescendants()
                table.insert(list, o)
                for _, c in ipairs(list) do
                    if c:IsA("CharacterMesh") and c.BodyPart.Name == prop then res.cms[#res.cms + 1] = c:Clone() end
                end
            end
        end)
    end
    if #res.cms == 0 and not res.sm then res = nil end
    if res or okM then X.r6Tpl[key] = res or false end
    return res
end

-- tempel mesh bagian badan R6 ke karakter R6 yang sedang dipakai (rig TIDAK diganti). R15 -> tidak melakukan apa-apa.
function X.r6Apply(char, hum)
    if not (char and hum) then return 0 end
    X.r6Clean(char)
    if hum.RigType ~= Enum.HumanoidRigType.R6 then return 0 end
    local n = 0
    local isMain = (char == UTIL.char())
    if isMain then X.r6HeadOk = false end
    -- kepala bundle: dipakai di R6 hanya bila item punya mesh R6 (SpecialMesh).
    -- PATCH KEPALA: kalau item TIDAK punya mesh R6 (mis. Korblox Deathwalker), X.r6HeadOk tetap false dan
    -- X.ensureHead menempelkan kepala katalog sebagai lapisan di kepala R6 + menyembunyikan kepala asli.
    pcall(function()
        local hid = tonumber(D.props.Head)
        local head = char:FindFirstChild("Head")
        if hid and hid > 0 and head and head:IsA("BasePart") then
            local tpl = X.r6Template("Head", hid)
            local dyn = X.loadHead(hid)
            if dyn and dyn.Transparency >= 0.9 then tpl = nil end -- headless: pakai lapisan transparan
            if tpl and tpl.sm and tpl.sm.MeshId ~= "" then
                if isMain then X.r6HeadOk = true end
                local old = head:FindFirstChildOfClass("SpecialMesh")
                if not (old and old.MeshId == tpl.sm.MeshId) then
                    if old then
                        X.r6HeadSave[head] = old
                        old.Parent = nil
                    end
                    local sm = tpl.sm:Clone()
                    sm:SetAttribute(X.R6TAG, true)
                    sm.Parent = head
                    n += 1
                end
            end
        end
    end)
    for k, nm in pairs(X.R6PART) do
        local id = k ~= "Head" and tonumber(D.props[k])
        if id and id > 0 then
            local tpl = X.r6Template(k, id)
            local p = char:FindFirstChild(nm)
            if tpl and p and p:IsA("BasePart") and not X.r6Has(char, k, tpl) then
                pcall(function()
                    local save = X.r6Save[char] or {}
                    X.r6Save[char] = save
                    local function detach(c)
                        save[#save + 1] = { c, c.Parent }
                        c.Parent = nil
                    end
                    for _, c in ipairs(char:GetChildren()) do
                        if c:IsA("CharacterMesh") and c.BodyPart.Name == k then detach(c) end
                    end
                    local old = p:FindFirstChildOfClass("SpecialMesh")
                    if old then detach(old) end
                    local cm = tpl.cms[1]
                    local sm
                    if cm and cm.OverlayTextureId ~= 0 then -- bertekstur (mis. Korblox): SpecialMesh pasti tampil
                        sm = Instance.new("SpecialMesh")
                        sm.MeshType = Enum.MeshType.FileMesh
                        sm.MeshId = "rbxassetid://" .. cm.MeshId
                        sm.TextureId = "rbxassetid://" .. cm.OverlayTextureId
                    elseif cm then
                        sm = cm:Clone()
                    else
                        sm = tpl.sm:Clone()
                    end
                    sm:SetAttribute(X.R6TAG, true)
                    sm.Parent = sm:IsA("CharacterMesh") and char or p
                    n += 1
                end)
            end
        end
    end
    return n
end

UTIL.slice()
-- PATCH PAKAIAN KLASIK: ApplyDescription menghapus Shirt / Pants / ShirtGraphic kalau deskripsi karakter tidak memuat
-- id-nya (baju dipasang game lewat instance). Salinannya disimpan sebelum diterapkan, lalu dikembalikan bila hilang.
X.CLASSIC_PROP = { Shirt = "Shirt", Pants = "Pants", ShirtGraphic = "GraphicTShirt" }
function X.snapClassic(char, sP)
    local keep = {}
    if not char then return keep end
    for _, ch in ipairs(char:GetChildren()) do
        local prop = X.CLASSIC_PROP[ch.ClassName]
        if prop and ch.Name:sub(1, 8) ~= "INORHub_" and not ch:GetAttribute("INORHub")
            and not (sP and sP[prop]) and not D.props[prop] and not X.manual.cloth then
            local ok, c = pcall(function() return ch:Clone() end)
            if ok and c then keep[#keep + 1] = c end
        end
    end
    return keep
end
function X.restoreClassic(char, keep)
    if not (char and keep) then return end
    for _, c in ipairs(keep) do
        local has = false
        for _, ch in ipairs(char:GetChildren()) do
            if ch.ClassName == c.ClassName and ch.Name:sub(1, 8) ~= "INORHub_" then has = true break end
        end
        if not has then pcall(function() c.Parent = char end) end
    end
end

local function doRebuild()
    X.applySkin()
    if X.cloneOn and UTIL.startTryOn then
        pcall(X.pushClone)
        if onChanged then onChanged() end
        return
    end
    local char, hum = charHum()
    if not hum then setStatus("Karakter belum siap", C.accent2) return end
    pcall(X.captureOrig, char)
    if UTIL.snapAnimate then pcall(UTIL.snapAnimate, char) end -- animasi bawaan game disimpan dulu
    local sT, sP = X.strip()
    local hasScale = X.effScale() ~= nil
    local hasColors = type(D.colors) == "table" and next(D.colors) ~= nil
    if not (X.hasDescProps() or hasScale or hasColors or next(D.accs) or next(sT) or next(sP)) then
        if D.base then
            local b = D.base
            D.base = nil
            setStatus("Mengembalikan tampilan asli...", C.sub)
            pcall(function() hum:ApplyDescription(b) end)
            task.wait(0.15)
            if UTIL.restoreAnimSnap then pcall(UTIL.restoreAnimSnap) end -- animasi bawaan game kembali
            AK.refreshAnimations(char, hum)
            setStatus("Tampilan asli dipulihkan", C.on)
        end
        pcall(X.r6Clean, char) -- PATCH v15: lepas tempelan mesh R6
        reattachAcc()
        pcall(X.ensureHead)
        pcall(X.ensureBody)
        pcall(X.hideStep)
        if onChanged then onChanged() end
        return
    end
    if not D.base or D.baseChar ~= char then
        local okD, d = pcall(function() return hum:GetAppliedDescription() end)
        if not (okD and d) then setStatus("Gagal membaca avatar saat ini", C.accent2) return end
        -- PATCH RESPAWN: kalau game memulihkan avatar dari deskripsi terakhir, karakter baru SUDAH membawa item kita.
        -- Dasar (D.base) harus tetap avatar asli, kalau tidak item itu tidak bisa dilepas lagi.
        if X.pristine and X.pristineHasOurs(d) then
            d = X.pristine:Clone()
        elseif not X.pristine or (next(X.lastApplied or {}) == nil and next(X.lastAccs or {}) == nil) then
            X.pristine = d:Clone()
        end
        D.base, D.baseChar = d, char
    end
    local desc = D.base:Clone()
    for k in pairs(sP) do pcall(function() desc[k] = 0 end) end -- baju / celana bawaan dilepas
    local effSc = X.effScale() -- skala bundle + SEMUA buatan sendiri
    if effSc then
        for k, v in pairs(effSc) do pcall(function() desc[k] = v end) end
    end
    local keepC = X.keepColors(char)
    if keepC then
        for k, c in pairs(keepC) do pcall(function() desc[k] = c end) end -- PATCH WARNA ASLI: bundle tidak mengubah warna kulit
    end
    for k, v in pairs(D.colors or {}) do pcall(function() desc[k] = v end) end -- warna kulit pilihan pemain
    for k, v in pairs(D.props) do
        if not X.overlayOnly(k) and (not X.CLASSIC[k] or X.clViaDesc[v]) then pcall(function() desc[k] = v end) end
    end
    for k, v in pairs(D.anims or {}) do pcall(function() desc[k] = v end) end -- PATCH BUNDLE ASLI: animasi bundle
    if next(D.accs) or next(sT) then
        local list = {}
        local okG, cur = pcall(function() return desc:GetAccessories(true) end)
        if okG and type(cur) == "table" then
            for _, a in ipairs(cur) do
                local okN, tn = pcall(function()
                    local at = a.AccessoryType
                    return (typeof(at) == "EnumItem") and at.Name or tostring(at)
                end)
                if not (okN and sT[tn]) then table.insert(list, a) end -- tipe yang dilepas tidak ikut
            end
        end
        for _, a in pairs(D.accs) do table.insert(list, a) end
        pcall(function() desc:SetAccessories(list, true) end)
    end
    X.lastApplied, X.lastAccs = {}, {}
    for k, v in pairs(D.props) do X.lastApplied[k] = v end
    for aid in pairs(D.accs) do X.lastAccs[tonumber(aid) or aid] = true end
    setStatus("Menerapkan item...", C.sub)
    local classicKeep = X.snapClassic(char, sP) -- PATCH PAKAIAN KLASIK: baju / celana asli dicatat dulu
    local okA = pcall(function() hum:ApplyDescription(desc) end)
    X.descFail = not okA -- gagal -> bagian badan memakai lapisan visual cadangan
    if not okA then
        setStatus("Game menolak ApplyDescription - memakai mode manual", C.orange)
    end
    task.wait(0.15)
    pcall(X.restoreClassic, char, classicKeep) -- PATCH PAKAIAN KLASIK: baju / celana yang ikut terhapus dipasang lagi
    if not (D.anims and next(D.anims)) and UTIL.restoreAnimSnap then pcall(UTIL.restoreAnimSnap) end -- bundle tanpa animasi: animasi game tetap
    pcall(X.r6Apply, char, hum) -- PATCH v15: item R6 ditempel ke karakter R6 yang ada (rig tidak diganti)
    pcall(X.forceScale, hum) -- pastikan proporsi benar-benar terpasang
    pcall(X.forceColors, char) -- warna kulit langsung ke part (cadangan)
    if okA then AK.refreshAnimations(char, hum) end
    pcall(X.verifyLayered, char, hum)
    reattachAcc()
    X.hmT = 0
    pcall(X.ensureHead)
    pcall(X.ensureBody)
    pcall(X.hideStep)
    if next(X.userPart) ~= nil then -- PATCH RESPAWN SKALA: ukuran per bagian dipasang lagi setelah deskripsi diterapkan
        pcall(X.psApplyAll)
        X.psBurst(6)
    end
    if okA then
        setStatus(("Selesai - %d item dicoba"):format(#worn), C.on)
    else
        setStatus(("Mode manual - %d item dipasang"):format(#worn), C.orange)
    end
    if onChanged then onChanged() end
end

UTIL.slice()
local function runDesc()
    if D.running then D.again = true return end
    D.running = true
    repeat
        D.again = false
        pcall(doRebuild)
    until not D.again
    D.running = false
end

local function flushDesc()
    if D.dirty then
        D.dirty = false
        runDesc()
    end
end
X.flushDesc = flushDesc

-- pakai / lepas item
local unwear
local function prepGearTool(tool)
    if not (tool and tool:IsA("Tool")) then return end
    pcall(function()
        tool.CanBeDropped = true
        tool.Enabled = true
    end)
    for _, d in ipairs(tool:GetDescendants()) do
        if d:IsA("LocalScript") then
            pcall(function() d.Disabled = false end)
        elseif d:IsA("Script") then
            pcall(function() d.Disabled = true end)
        end
    end
end
UTIL.slice()
local function loadGearTool(id)
    local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(id)) end)
    if not (ok and type(objs) == "table") then return nil end
    local tool
    for _, o in ipairs(objs) do
        if o:IsA("Tool") then tool = o break end
        local t = o:FindFirstChildWhichIsA("Tool", true)
        if t then tool = t break end
    end
    if not tool then return nil end
    pcall(function() tool.Parent = nil end)
    prepGearTool(tool)
    return tool
end
local function equipGear(it)
    local char, hum = charHum()
    if not (char and it and it.tool) then return false end
    local bp = Player:FindFirstChild("Backpack")
    for _, w in ipairs(worn) do
        if w ~= it and w.kind == "gear" and w.tool and w.tool.Parent and bp then
            pcall(function() w.tool.Parent = bp end)
        end
    end
    pcall(function()
        if bp then it.tool.Parent = bp end
        it.tool.Parent = char
        if hum then hum:EquipTool(it.tool) end
    end)
    return it.tool.Parent ~= nil
end
UTIL.slice()
local function wearAsset(id, info)
    if not (info and info.typeId) then return false, "Tipe item tidak terbaca" end
    local spec = TYPES[info.typeId]
    if not spec then return false, "Tipe item ini belum didukung (bukan pakaian / aksesoris / badan / perlengkapan)" end
    local char, hum = charHum()
    if not hum then return false, "Karakter belum siap" end
    if findWorn(id) then return true end
    X.gone[id] = nil
    local it = { id = id, name = info.name or ("Item " .. id), typeId = info.typeId, label = spec[2], adj = newAdj() }
    if spec[1] == "gear" then
        local tpl = loadGearTool(id)
        if not tpl then return false, "Gagal memuat perlengkapan (bukan Tool / GetObjects gagal)" end
        local tool = tpl:Clone()
        tool.Name = "INORHub_Gear_" .. tostring(id)
        it.kind, it.tool = "gear", tool
        if not equipGear(it) then
            pcall(function() tool:Destroy() end)
            return false, "Gagal memasang perlengkapan ke karakter"
        end
        table.insert(worn, it)
        selected = it
        return true
    end
    if spec[1] == "acc" and spec[4] == true then -- pakaian berlapis: yang sejenis diganti, bukan ditumpuk
        for i = #worn, 1, -1 do
            local w = worn[i]
            local ws = TYPES[w.typeId]
            if w.kind == "descacc" and ws and ws[3] == spec[3] then unwear(w) end
        end
    end
    if spec[1] == "acc" then
        local layered = spec[4] == true
        local tpl = (not layered) and loadAccessory(id) or nil
        if tpl and tpl:FindFirstChildWhichIsA("WrapLayer", true) then layered, tpl = true, nil end
        if tpl and not tpl:FindFirstChild("Handle") then tpl = nil end
        if tpl then
            it.kind, it.template = "acc", tpl
            if not attachAcc(it, char) then
                return false, "Gagal memasang: aksesoris ini tidak punya titik tempel yang cocok di avatarmu"
            end
            selected = it
            if X.auto and X.AUTO_SLOT[spec[3]] then D.dirty = true end
        else
            local lay = loadAccessory(id)
            if lay and lay:FindFirstChild("Handle") then
                it.kind, it.layered, it.lay = "descacc", true, lay
                D.dirty = true
            else
                local okE, at = pcall(function() return Enum.AccessoryType[spec[3]] end)
                if not (okE and at) then return false, "GetObjects gagal dan tipe aksesoris tidak dikenal" end
                local entry = { AssetId = id, AccessoryType = at, IsLayered = layered }
                if layered then entry.Order = X.LAYER_ORDER[spec[3]] or 1 entry.Puffiness = 1 end
                it.kind, it.layered = "descacc", layered
                D.accs[id] = entry
                D.dirty = true
            end
        end
    else
        it.kind, it.prop = "prop", spec[3]
        for i = #worn, 1, -1 do -- item lama yang menempati properti sama diganti
            if worn[i].kind == "prop" and worn[i].prop == it.prop then
                if selected == worn[i] then selected = nil end
                table.remove(worn, i)
            end
        end
        D.props[it.prop] = id
        if X.BODY_CLONE[it.prop] then X.ensureBodyClone() end
        if X.CLASSIC[it.prop] and not X.loadClassic(id, it.prop) then X.clViaDesc[id] = true end -- gagal dimuat: lewat deskripsi
        D.dirty = true
    end
    table.insert(worn, it)
    return true
end

UTIL.slice()
function unwear(it)
    if X.bundleDesc then X.gone[it.id] = true end
    for i, w in ipairs(worn) do
        if w == it then table.remove(worn, i) break end
    end
    if it.kind == "acc" then
        detachAcc(it)
        local sp = TYPES[it.typeId]
        if sp and X.AUTO_SLOT[sp[3]] then D.dirty = true end -- yang bawaan dipulihkan
    elseif it.kind == "gear" then
        if it.tool then
            pcall(function() it.tool:Destroy() end)
            it.tool = nil
        end
    elseif it.kind == "prop" then
        D.props[it.prop] = nil
        if X.noClone and not X.anyBodyProp() then X.noClone = nil end
        D.dirty = true
    elseif it.kind == "descacc" then
        D.accs[it.id] = nil
        D.dirty = true
    end
    if selected == it then selected = nil end
end

X.bundles = {} -- id bundle -> daftar id aset yang dipakai

X.BODY_CLONE = { Torso = true, LeftArm = true, RightArm = true, LeftLeg = true, RightLeg = true }

function X.anyBodyProp()
    for k in pairs(X.BODY_CLONE) do
        if D.props[k] then return true end
    end
    return false
end

UTIL.slice()
function X.ensureBodyClone()
    -- PATCH LANGSUNG: tidak pernah membuat model klon / folder lagi.
    -- Bagian badan (R6 = Part, R15 = MeshPart) dan aksesoris diganti LANGSUNG di karakter asli lewat ApplyDescription.
    return
end

function X.afterRemove()
    -- PATCH LANGSUNG: tanpa klon. Kalau semua isi bundle sudah dilepas satu-satu, bundle dianggap lepas
    if not X.bundleDesc then return end
    D.dirty = true
    local any = false
    for _, ids in pairs(X.bundles) do
        for _, aid in ipairs(ids) do
            if findWorn(aid) then any = true break end
        end
        if any then break end
    end
    if not any then
        X.bundles = {}
        X.gone, X.bundleDesc = {}, nil
        D.scale, D.colors = nil, {}
        D.anims = nil -- animasi bundle ikut lepas (animasi bawaan game dipulihkan saat deskripsi dibangun ulang)
        -- PATCH RESET ASLI: bundle lepas total -> skala buatan sendiri & geseran badan juga kembali ke avatar semula
        pcall(X.resetScales)
        X.scaleOrig = nil
        X.bodyOff, X.bodyOffKey, X.bodyScl, X.bodySclKey = {}, {}, {}, {}
        if X.bodyOffUsed then pcall(X.applyBodyOff) end
    end
end
UTIL.slice()
function UTIL.onCloneStiff()
    if X.bundleDesc or not X.cloneOn or not X.anyBodyProp() then return end
    X.noClone = true
    X.stopClone()
    D.dirty = true
    task.spawn(flushDesc)
    setStatus("Model katalog kaku di game ini - memakai mode manual", C.orange)
end

X.PROP_TYPE = { Head = 17, Torso = 27, RightArm = 28, LeftArm = 29, LeftLeg = 30, RightLeg = 31, Face = 18,
    Shirt = 11, Pants = 12, GraphicTShirt = 2 }

-- isi bundle dibaca lewat lib BundleKit (dimuat malas saat bundle pertama dibuka / dipakai)
function X.BK() return UTIL.Lib.require("BundleKit") end
function X.charRig() -- rig karakter ASLI (bukan mode preview)
    local _, hm = charHum()
    return (hm and hm.RigType == Enum.HumanoidRigType.R6) and "R6" or "R15"
end

UTIL.slice()
local function shoeKey(n)
    n = string.lower(tostring(n or "")):gsub("left", ""):gsub("right", ""):gsub("kiri", ""):gsub("kanan", "")
    return (n:gsub("[^%w]", ""))
end
local function wearShoePair(id, info)
    local sp = TYPES[info.typeId]
    if not sp or (sp[3] ~= "LeftShoe" and sp[3] ~= "RightShoe") then return end
    local want = (sp[3] == "LeftShoe") and 71 or 70
    for _, d in ipairs({ 1, -1, 2, -2, 3, -3 }) do
        local oid = id + d
        local oi = getInfo(oid)
        if oi and oi.typeId == want and (math.abs(d) == 1 or shoeKey(oi.name) == shoeKey(info.name)) then
            wearAsset(oid, oi)
            return
        end
    end
end

-- PATCH BUNDLE ASLI: aksesoris isi bundle (topi, bahu, dll) dulu dipasang dengan posisi / rotasi / skala DEFAULT,
-- padahal outfit bundle asli menyimpan Position, Rotation dan Scale per aksesoris (AccessoryDescription).
-- Sekarang nilai itu ikut dipakai supaya skala dan posisinya sama seperti bundle aslinya.
function X.applyBundleAccTransform(it, ent)
    local pos, rot, scl = ent.Position, ent.Rotation, ent.Scale
    if typeof(pos) ~= "Vector3" then pos = Vector3.new(0, 0, 0) end
    if typeof(rot) ~= "Vector3" then rot = Vector3.new(0, 0, 0) end
    if typeof(scl) ~= "Vector3" then scl = Vector3.new(1, 1, 1) end
    if pos == Vector3.new(0, 0, 0) and rot == Vector3.new(0, 0, 0) and scl == Vector3.new(1, 1, 1) then return end
    if it.kind == "acc" then
        local a = it.adj
        a.px, a.py, a.pz = pos.X, pos.Y, pos.Z
        -- Rotation outfit = Orientation (derajat); panel ATUR memakai CFrame.Angles -> dikonversi
        local rcf = CFrame.fromOrientation(math.rad(rot.X), math.rad(rot.Y), math.rad(rot.Z))
        local ex, ey, ez = rcf:ToEulerAnglesXYZ()
        a.rx, a.ry, a.rz = math.deg(ex), math.deg(ey), math.deg(ez)
        local sc = (scl.X + scl.Y + scl.Z) / 3
        if sc > 0.01 then a.s = sc end
        applyAdj(it)
    elseif it.kind == "descacc" and not it.lay then
        local e = D.accs[it.id]
        if e then e.Position, e.Rotation, e.Scale = pos, rot, scl end
    end
end

-- PATCH WARNA ASLI: bundle sering membawa warna badan sendiri (mis. boneka = hitam) yang menimpa warna kulit avatar.
-- true  = warna bundle DIABAIKAN, warna kulit avatar asli tetap dipakai (bagian bertekstur tetap memakai teksturnya)
-- false = warna bundle ikut dipakai seperti dulu
X.BUNDLE_KEEP_COLOR = true

local function tryRow(rw)
    if rw.itemType == "Bundle" then
        pcall(function() X.captureOrig((charHum())) end) -- warna asli disimpan sebelum bundle dipasang
        -- lib BundleKit: baca isi bundle + sesuaikan dengan rig karakter (R6 melewati bagian khusus R15)
        local okK, B = pcall(function() return X.BK().collect(rw.id, X.PROP_TYPE, rw.name, X.charRig()) end)
        if not (okK and type(B) == "table") then return false, "Isi bundle tidak terbaca" end
        local bname = B.name
        local assets, scale, colors, accEntry = B.assets, B.scale, B.colors, B.accEntry
        X.bundleDesc = B.desc
        X.scaleOrig = nil -- bundle baru: skala bundle dipakai lagi
        X.gone = {}
        -- PATCH BUNDLE ASLI: animasi bundle (mis. 7 animasi Rthro Korblox Deathwalker) dulu dilewati ("dilewati") sehingga
        -- pose / posisi tangan dan kaki beda dari bundle asli. Sekarang id animasinya diambil dari outfit bundle.
        D.anims = nil
        if B.desc then
            local an = {}
            for _, k in ipairs({ "IdleAnimation", "WalkAnimation", "RunAnimation", "JumpAnimation", "FallAnimation",
                "ClimbAnimation", "SwimAnimation", "MoodAnimation" }) do
                local okA, v = pcall(function() return B.desc[k] end)
                if okA and type(v) == "number" and v ~= 0 then an[k] = v end
            end
            if next(an) then D.anims = an end
        end
        if #assets == 0 then return false, "Isi bundle tidak terbaca" end
        local infos = {}
        if AES then -- satu panggilan batch untuk semua tipe aset
            local idList = {}
            for _, a in ipairs(assets) do table.insert(idList, a.id) end
            local okB, res = pcall(function() return AES:GetBatchItemDetails(idList, Enum.AvatarItemType.Asset) end)
            if okB and type(res) == "table" then
                for _, d in ipairs(res) do
                    local i = tonumber(d.Id)
                    if i then infos[i] = { name = d.Name, typeId = typeIdOf(d.AssetType) } end
                end
            end
        end
        local good, skip, used, skipNames = 0, 0, {}, {}
        for _, a in ipairs(assets) do
            local info = infos[a.id]
            if not (info and info.typeId and TYPES[info.typeId]) then info = getInfo(a.id) end
            if not (info and info.typeId and TYPES[info.typeId]) and a.hint then
                info = { name = bname, typeId = a.hint }
            end
            local ent = accEntry[a.id]
            local okW, whyW = false, nil
            if info and info.typeId and TYPES[info.typeId] then
                okW, whyW = wearAsset(a.id, info)
            else
                whyW = "tipe item tidak didukung"
            end
            if okW then
                local itw = findWorn(a.id)
                if itw and ent and ent.IsLayered == true then itw.entry = ent end
                if itw and ent then pcall(X.applyBundleAccTransform, itw, ent) end -- PATCH BUNDLE ASLI
                good += 1
                table.insert(used, a.id)
            else
                skip += 1
                -- PATCH LAPORAN: sebut item bundle yang tidak terpasang + alasannya (supaya tahu bagian apa yang hilang)
                local nm = (info and info.name) or ("id " .. tostring(a.id))
                local sp0 = info and info.typeId and TYPES[info.typeId]
                skipNames[#skipNames + 1] = nm .. (sp0 and (" [" .. sp0[2] .. "]") or "") .. ": " .. tostring(whyW or "gagal")
                warn("[INORHub] bundle: item dilewati -> " .. skipNames[#skipNames])
            end
        end
        if good == 0 and not X.bundleDesc then return false, "Isi bundle tidak terbaca atau tidak didukung" end
        X.bundles[rw.id] = used
        -- PATCH LANGSUNG: bundle TIDAK memakai model klon. Semua isi bundle (kepala, badan, tangan, kaki, wajah,
        -- aksesoris) dipasang langsung ke karakter asli (workspace.<NamaKarakter>) lewat ApplyDescription:
        -- R6 -> Part (Head, Torso, Left/Right Arm, Left/Right Leg), R15 -> MeshPart (UpperTorso, LeftUpperArm, dst.)
        if X.bundleDesc then D.dirty = true end
        local hasBody = false
        for prop in pairs(X.PROP_TYPE) do
            if D.props[prop] and prop ~= "Shirt" and prop ~= "Pants" and prop ~= "GraphicTShirt" and prop ~= "Face" then hasBody = true end
        end
        if not (scale and next(scale)) and hasBody and X.charRig() ~= "R6" then
            scale = { HeightScale = 1, WidthScale = 1, DepthScale = 1, HeadScale = 1, BodyTypeScale = 0, ProportionScale = 0 }
        end
        if scale and next(scale) then D.scale = scale D.dirty = true end -- proporsi badan ikut bundle
        if colors and next(colors) and not X.BUNDLE_KEEP_COLOR then D.colors = colors D.dirty = true end
        flushDesc()
        return true, ("Bundle %s: %d item dipakai%s - tap lagi untuk melepas"):format(tostring(bname), good,
            (skip > 0 and (", " .. skip .. " dilewati (" .. table.concat(skipNames, "; ") .. ")") or "") .. X.BK().note(B))
    end
    local info = (rw.typeId and rw.name) and rw or getInfo(rw.id)
    if not info then return false, "Info item tidak terbaca (ID salah atau item dihapus)" end
    local okW, why = wearAsset(rw.id, { name = info.name, typeId = info.typeId })
    if not okW then return false, why end
    pcall(wearShoePair, rw.id, { name = info.name, typeId = info.typeId })
    flushDesc()
    local it = findWorn(rw.id)
    if it and it.kind == "acc" and it.adjustable then
        return true, "Dipakai: " .. tostring(info.name) .. " - tekan ATUR untuk menggeser / memutar"
    end
    if it and it.kind == "descacc" then
        return true, "Dipakai: " .. tostring(info.name) .. " (mengikuti bentuk badan, tidak bisa digeser)"
    end
    if it and X.adjOK(it) then
        return true, "Dipakai: " .. tostring(info.name) .. " - tap item di bawah lalu ATUR untuk menggeser posisi / mengubah ukuran"
    end
    if it and it.kind == "gear" then
        return true, "Dipakai: " .. tostring(info.name) .. " (tangan / inventory)"
    end
    return true, "Dipakai: " .. tostring(info.name)
end

-- ===== GESER POSISI BADAN (kanan/kiri, atas/bawah, depan/belakang) =====
X.bodyOff = {}
X.bodyScl, X.bodySclKey = {}, {} -- ukuran (scale) per nama part / per kelompok badan
-- nama part (R15 / R6) yang dimiliki satu item badan
function X.propParts(prop)
    local char = UTIL.char()
    if prop == "Head" then return { "Head" } end
    if char and char:FindFirstChild("UpperTorso") then return X.bodyMap[prop] end
    return ({ Torso = { "Torso" }, LeftArm = { "Left Arm" }, RightArm = { "Right Arm" },
        LeftLeg = { "Left Leg" }, RightLeg = { "Right Leg" } })[prop]
end
-- item yang bisa diatur di panel ATUR: aksesoris (acc) atau bagian badan (prop)
function X.adjOK(it)
    if not it then return false end
    if it.kind == "acc" then return it.adjustable == true end
    return it.kind == "prop" and X.propParts(it.prop) ~= nil
end
function X.syncBodyOff()
    local t, kOff, sc, kSc = {}, {}, {}, {}
    for _, it in ipairs(worn) do
        if it.kind == "prop" and it.adj then
            local a = it.adj
            local parts = X.propParts(it.prop)
            if a.px ~= 0 or a.py ~= 0 or a.pz ~= 0 then
                kOff[it.prop] = Vector3.new(a.px, a.py, a.pz) -- PATCH MAP KHUSUS: dipakai rig salinan R15 / R6
                if parts then
                    for _, n in ipairs(parts) do t[n] = Vector3.new(a.px, a.py, a.pz) end
                end
            end
            local s = tonumber(a.s) or 1
            if math.abs(s - 1) > 0.001 then -- UKURAN badan (diperbesar / diperkecil)
                kSc[it.prop] = s
                if parts then
                    for _, n in ipairs(parts) do sc[n] = s end
                end
            end
        end
    end
    X.bodyOff, X.bodyOffKey = t, kOff
    X.bodyScl, X.bodySclKey = sc, kSc
    if next(t) ~= nil or next(kOff) ~= nil or next(sc) ~= nil or next(kSc) ~= nil then X.bodyOffUsed = true end
end
function X.bodyParts()
    local char = UTIL.char()
    if char and char:FindFirstChild("UpperTorso") then
        return { "Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm",
            "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }
    end
    return { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }
end

-- ukuran satu part: ukuran asli disimpan di atribut INOR_SZB, hasil terakhir di INOR_SZA.
-- Kalau ukuran sekarang bukan hasil kita (game / salinan baru mengubahnya) -> dianggap ukuran dasar yang baru.
function X.setPartScale(part, sc)
    if not (part and part:IsA("BasePart")) then return end
    local b, a = part:GetAttribute("INOR_SZB"), part:GetAttribute("INOR_SZA")
    local cur = part.Size
    local base = cur
    if typeof(b) == "Vector3" and typeof(a) == "Vector3" and (cur - a).Magnitude < 0.002 then base = b end
    if math.abs(sc - 1) < 0.001 then
        if typeof(b) == "Vector3" then
            if base ~= cur then pcall(function() part.Size = base end) end
            part:SetAttribute("INOR_SZB", nil)
            part:SetAttribute("INOR_SZA", nil)
        end
        return
    end
    local want = base * sc
    part:SetAttribute("INOR_SZB", base)
    part:SetAttribute("INOR_SZA", want)
    if (cur - want).Magnitude > 0.0005 then pcall(function() part.Size = want end) end
end
-- skala posisi sambungan (rotasi tetap)
function X.scaleCF(cf, s)
    if s == 1 then return cf end
    return cf.Rotation + cf.Position * s
end

function X.applyBodyOff()
    local char = UTIL.char()
    if not char then return end
    pcall(X.syncOverlaySkel, true) -- susunan sambungan badan mengikuti bagian katalog yang dipakai
    X.syncBodyOff()
    local folder = char:FindFirstChild("INORHub_Clothes")
    -- 1) ukuran part (asli + salinan katalog)
    for _, name in ipairs(X.bodyParts()) do
        local sc = X.bodyScl[name] or 1
        local nat = char:FindFirstChild(name)
        local ov = folder and folder:FindFirstChild(name)
        if nat then X.setPartScale(nat, sc) end
        if ov then X.setPartScale(ov, sc) end
    end
    -- 2) sambungan badan: posisi digeser + jaraknya ikut skala
    for _, j in ipairs(X.motors(char)) do
        if j.Parent and j.Part1 and j.Part1.Parent == char and not j:FindFirstAncestorOfClass("Accessory") then
            local name = j.Part1.Name
            local p0 = j.Part0
            local s1 = X.bodyScl[name] or 1
            local s0 = (p0 and p0.Parent == char and X.bodyScl[p0.Name]) or 1
            local off = X.bodyOff[name] or Vector3.zero
            local ov = folder and folder:FindFirstChild(name)
            local w = ov and ov:IsA("BasePart") and ov:FindFirstChildOfClass("Weld")
            local need = off ~= Vector3.zero or s0 ~= 1 or s1 ~= 1
            local b0, b1 = j:GetAttribute("INOR_C0"), j:GetAttribute("INOR_C1")
            if need then
                if not b0 then
                    b0 = j.C0
                    j:SetAttribute("INOR_C0", b0)
                end
                if not b1 then
                    b1 = j.C1
                    j:SetAttribute("INOR_C1", b1)
                end
            end
            if not need and (b0 or b1) then
                -- PATCH RESET ASLI: tidak ada geseran / skala lagi -> sambungan dikembalikan SEKALI ke posisi asli, lalu
                -- catatan lama dihapus (dulu terus dipaksa tiap 0,5 dtk sehingga skala / bentuk badan baru ikut rusak)
                if b0 then pcall(function() j.C0 = b0 end) j:SetAttribute("INOR_C0", nil) end
                if b1 then pcall(function() j.C1 = b1 end) j:SetAttribute("INOR_C1", nil) end
                if w then pcall(function() w.C0 = CFrame.new() end) end
            elseif w then -- bagian katalog (salinan di folder): geser lewat sambungannya sendiri
                pcall(function() w.C0 = CFrame.new(off) end)
                if b0 then pcall(function() j.C0 = X.scaleCF(b0, s0) end) end
            elseif b0 then -- bagian asli: geser lewat sambungan badan
                pcall(function() j.C0 = X.scaleCF(b0, s0) + off end)
            end
            if b1 then pcall(function() j.C1 = X.scaleCF(b1, s1) end) end
        end
    end
end

task.spawn(function() -- sambungan / salinan bisa dibuat ulang game atau skrip: terapkan lagi berkala
    while true do
        task.wait(0.5)
        if X.bodyOffUsed then pcall(X.applyBodyOff) end
    end
end)

UTIL.slice()
local function toggleRow(rw)
    if trying then return end
    if rw.itemType == "Bundle" and X.bundles[rw.id] then -- bundle sudah dipakai: lepas semua isinya
        local used = X.bundles[rw.id]
        X.bundles[rw.id] = nil
        for _, aid in ipairs(used) do
            local it0 = findWorn(aid)
            if it0 then unwear(it0) end
        end
        D.scale = nil
        D.anims = nil
        D.colors = {}
        X.bundleDesc = nil
        X.gone = {}
        X.stopClone()
        X.ensureBodyClone()
        D.dirty = true
        onChanged()
        if D.dirty then task.spawn(flushDesc) end
        setStatus("Bundle dilepas", C.sub)
        return
    end
    local have = (rw.itemType ~= "Bundle") and findWorn(rw.id)
    if have then
        unwear(have)
        X.afterRemove()
        onChanged()
        if D.dirty then task.spawn(flushDesc) end
        return
    end
    trying = true
    setStatus("Memasang...", C.sub)
    task.spawn(function()
        local ok, success, msg = pcall(tryRow, rw)
        trying = false
        if not ok then success, msg = false, tostring(success) end
        setStatus(msg or "", success and C.on or C.accent2)
        onChanged()
    end)
end

-- UI: pembantu
UTIL.slice()
local function makeRow(parent, h, order)
    local r = new("Frame", {
        Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = C.panel, BorderSizePixel = 0, LayoutOrder = order or 0,
    }, parent)
    round(r, 10)
    outline(r, Color3.new(1, 1, 1), 0.92)
    return r
end

local function thumbImg(id, isBundle)
    return ("rbxthumb://type=%s&id=%d&w=150&h=150"):format(isBundle and "BundleThumbnail" or "Asset", id)
end

local function pressing(i)
    return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1
end

local holdId = 0
local function holdRepeat(btn, fn) -- tahan tombol = ulangi terus
    btn.InputBegan:Connect(function(i)
        if not pressing(i) then return end
        holdId += 1
        local my = holdId
        fn()
        task.delay(0.4, function()
            while holdId == my and btn.Parent do
                fn()
                task.wait(0.07)
            end
        end)
    end)
end
UTIL.slice()
track(UserInputService.InputEnded:Connect(function(i)
    if pressing(i) then holdId += 1 end
end))

local function tapGuard(btn, fn)
    local pin, pos
    btn.InputBegan:Connect(function(i)
        if pressing(i) then pin, pos = i, i.Position end
    end)
    btn.MouseButton1Click:Connect(function()
        if pin and (pin.Position - pos).Magnitude > 12 then pin = nil return end
        pin = nil
        playClickSound()
        fn()
    end)
end

local openBtn = button(PageClothes, "BUKA KATALOG", C.accent, UDim2.new(), UDim2.new(1, 0, 0, 40))
openBtn.LayoutOrder = 1
openBtn.TextSize = 13
local favBtn = button(PageClothes, "♥  BUKA FAVORIT", C.accent2, UDim2.new(), UDim2.new(1, 0, 0, 34))
favBtn.LayoutOrder = 2
favBtn.TextSize = 12
local hubBaw = button(PageClothes, "LEPAS BAWAAN AVATAR", C.orange, UDim2.new(), UDim2.new(1, 0, 0, 34))
hubBaw.LayoutOrder = 3
hubBaw.TextSize = 12
-- PATCH: tombol BUKA FAVORIT & LEPAS BAWAAN AVATAR sudah ada di dalam katalog, jadi disembunyikan di sini
favBtn.Visible = false
hubBaw.Visible = false
statusLbl = label(PageClothes, "Tekan BUKA KATALOG untuk membuka katalog.", 10, C.sub)
statusLbl.Size = UDim2.new(1, 0, 0, 0)
statusLbl.AutomaticSize = Enum.AutomaticSize.Y
statusLbl.TextWrapped = true
UTIL.slice()
statusLbl.TextYAlignment = Enum.TextYAlignment.Top
statusLbl.LayoutOrder = 4

local gWorn = UIK.group(PageClothes, "DIPAKAI (0)", 5, true, "Item yang sedang kamu coba")
local wBody = gWorn.body
-- PATCH: daftar DIPAKAI langsung tampil (tanpa dropdown / header)
gWorn.flat = true
gWorn.open = true
gWorn.body.Visible = true
gWorn.head.Visible = false
local wornList = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1,
}, wBody)
task.wait()
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, wornList)
local clearBtn = button(wBody, "LEPAS SEMUA & KEMBALI KE AVATAR ASLI", C.accent2, UDim2.new(), UDim2.new(1, 0, 0, 34))
clearBtn.LayoutOrder = 2
clearBtn.TextSize = 11

-- KARTU SKALA: atur ukuran sendiri. SEMUA = seluruh badan (full bundle), pilihan lain = hanya bagian itu
do
    local card = new("Frame", {
        Name = "ScaleCard", Size = UDim2.new(1, 0, 0, 170), BackgroundColor3 = C.panel,
        BorderSizePixel = 0, LayoutOrder = 3,
    }, wBody)
    round(card, 10)
    local ttl = label(card, "SKALA (UKURAN BADAN)", 11, C.sub)
    ttl.Size = UDim2.new(1, -16, 0, 18)
    ttl.Position = UDim2.new(0, 10, 0, 6)

    local sels = { { "ALL", "SEMUA" }, { "Head", "KEPALA" }, { "Torso", "BADAN" },
        { "LeftArm", "T.KIRI" }, { "RightArm", "T.KANAN" }, { "LeftLeg", "K.KIRI" }, { "RightLeg", "K.KANAN" } }
    X.scSel = X.scSel or "ALL"
    local selBtns, box = {}, nil

    local function fmt(n) return tostring(math.floor(n * 100 + 0.5) / 100) end
    local function curVal()
        if X.scSel == "ALL" then
            if X.userAll then return X.userAll end
            local es = X.effScale()
            if es and type(es.HeightScale) == "number" then return es.HeightScale end
            local _, hm = charHum()
            local v = hm and hm:FindFirstChild("BodyHeightScale")
            if v and v:IsA("NumberValue") then return v.Value end
            return 1
        end
        return X.userPart[X.scSel] or 1
    end
    X.scRefresh = function()
        for i, s in ipairs(sels) do
            if selBtns[i] then selBtns[i].BackgroundColor3 = (s[1] == X.scSel) and C.accent or C.panel2 end
        end
        if box then box.Text = fmt(curVal()) end
    end
    local function rebuildAll()
        D.dirty = true
        task.spawn(function()
            flushDesc()
            task.wait(0.4)
            pcall(X.psApplyAll)
        end)
    end
    local function setVal(n)
        n = math.floor(math.clamp(n, 0.1, 5) * 100 + 0.5) / 100
        if X.scSel == "ALL" then
            X.userAll = n
            rebuildAll()
        else
            X.userPart[X.scSel] = n
            pcall(X.psApplyAll)
        end
        pcall(X.queueSave)
        X.scRefresh()
    end

    for i, s in ipairs(sels) do
        local row = (i <= 3) and 1 or 2
        local idx = (row == 1) and i or (i - 3)
        local n = (row == 1) and 3 or 4
        local b = button(card, s[2], C.panel2, UDim2.new((idx - 1) / n, 6, 0, row == 1 and 26 or 56),
            UDim2.new(1 / n, -4, 0, 26))
        b.TextSize = 10
        b.MouseButton1Click:Connect(function()
            X.scSel = s[1]
            X.scRefresh()
        end)
        selBtns[i] = b
    end

    local minus = button(card, "-", C.panel2, UDim2.new(0, 8, 0, 90), UDim2.new(0, 36, 0, 32))
    minus.TextSize = 16
    minus.MouseButton1Click:Connect(function() setVal(curVal() - 0.05) end)
    box = numberBox(card, UDim2.new(0, 48, 0, 90), UDim2.new(1, -(48 + 120), 0, 32), "1",
        function(n) setVal(n) end, function() return fmt(curVal()) end)
    local plus = button(card, "+", C.panel2, UDim2.new(1, -112, 0, 90), UDim2.new(0, 36, 0, 32))
    plus.TextSize = 16
    plus.MouseButton1Click:Connect(function() setVal(curVal() + 0.05) end)
    local rst = button(card, "RESET", C.accent2, UDim2.new(1, -72, 0, 90), UDim2.new(0, 64, 0, 32))
    rst.TextSize = 10
    rst.MouseButton1Click:Connect(function()
        if X.scSel == "ALL" then
            -- PATCH RESET ASLI: SEMUA dikembalikan ke avatar semula (skala bundle, skala per bagian, geseran & ukuran badan)
            pcall(X.resetScales)
            X.scaleOrig = true
            for _, it in ipairs(worn) do
                if it.kind == "prop" and it.adj then it.adj = newAdj() end
            end
            X.bodyOff, X.bodyOffKey, X.bodyScl, X.bodySclKey = {}, {}, {}, {}
            if X.bodyOffUsed then pcall(X.applyBodyOff) end
            UTIL.mirrorDirty = true
            rebuildAll()
        else
            X.userPart[X.scSel] = 1
            pcall(X.psApplyAll)
            X.userPart[X.scSel] = nil
        end
        pcall(X.queueSave)
        X.scRefresh()
    end)

    local hint = label(card, "SEMUA = seluruh badan (full bundle). Pilihan lain = hanya bagian itu saja. Angka 1 = ukuran normal.", 10, C.sub)
    hint.Size = UDim2.new(1, -16, 0, 34)
    hint.Position = UDim2.new(0, 8, 0, 128)
    hint.TextWrapped = true
    hint.TextYAlignment = Enum.TextYAlignment.Top
    X.scRefresh()

    -- jaga ukuran per bagian tetap terpasang (ApplyDescription / respawn mengembalikan ukuran asli)
    local acc = 0
    track(RunService.Heartbeat:Connect(function(dt)
        acc += dt
        if acc < 0.5 then return end
        acc = 0
        if next(X.userPart) ~= nil then pcall(X.psApplyAll) end
    end))
end

-- JENDELA KATALOG (overlay besar) - tampilan ala editor avatar Roblox:
-- kiri = preview real-time + toolbar + deretan item dipakai, kanan = kartu pencarian + tab + grid item
local CAT_W, CAT_H, CAT_LEFT = 880, 420, 262
UTIL.CAT_FILE = "INORHub/INORHub_catalog_ui.json"
if not UTIL.catScale then -- muat ukuran terakhir yang disimpan
    pcall(function()
        if isfile and readfile and isfile(UTIL.CAT_FILE) then
            local d = HttpService:JSONDecode(readfile(UTIL.CAT_FILE))
            if type(d) == "table" and tonumber(d.scale) then UTIL.catScale = math.clamp(tonumber(d.scale), 0.6, 1.6) end
            if type(d) == "table" and (d.rig == "R6" or d.rig == "R15") then UTIL.catRig = d.rig end
        end
    end)
end
UTIL.catScale = UTIL.catScale or 1.1
UTIL.saveTok = 0
function UTIL.saveCatScale() -- auto save (ditunda 0.6 dtk supaya tidak menulis file tiap tap)
    UTIL.saveTok += 1
    local my = UTIL.saveTok
    task.delay(0.6, function()
        if my ~= UTIL.saveTok then return end
        pcall(function()
            if not (writefile and makefolder) then return end
            if isfolder and not isfolder("INORHub") then makefolder("INORHub") end
            writefile(UTIL.CAT_FILE, HttpService:JSONEncode({ scale = UTIL.catScale, rig = UTIL.catRig }))
        end)
    end)
end
UTIL.slice()
W.CARD = Color3.fromRGB(19, 22, 31)   -- warna kartu kanan
W.TILE = Color3.fromRGB(33, 37, 51)   -- warna kotak gambar item
W.DARK = Color3.fromRGB(42, 47, 65)   -- warna tombol ikon

function UTIL.flat(b, ts) -- tombol tanpa latar (ikon / teks saja)
    b.BackgroundTransparency = 1
    local st = b:FindFirstChildOfClass("UIStroke")
    if st then st:Destroy() end
    b.AutoButtonColor = false
    b.TextColor3 = Color3.fromRGB(238, 242, 255)
    if ts then b.TextSize = ts end
    return b
end
function UTIL.drawX(parent, box, thick, color) -- ikon X digambar dari 2 garis (tidak pakai font, jadi selalu kelihatan)
    local len = math.floor(box * 0.62)
    for _, rot in ipairs({ 45, -45 }) do
        local bar = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.fromOffset(len, thick or 3), Rotation = rot, BackgroundColor3 = color or Color3.new(1, 1, 1),
            BorderSizePixel = 0, ZIndex = (parent.ZIndex or 1) + 1,
        }, parent)
        round(bar, 2)
    end
end
function UTIL.drawCheck(parent, box, thick, color) -- ikon centang dari 2 garis
    local u = box / 10
    local a = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, -u * 1.5, 0.5, u * 0.9),
        Size = UDim2.fromOffset(u * 3.2, thick or 2.5), Rotation = 45, BackgroundColor3 = color or Color3.new(1, 1, 1),
        BorderSizePixel = 0, ZIndex = (parent.ZIndex or 1) + 1,
    }, parent)
    local b = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, u * 1.1, 0.5, 0),
        Size = UDim2.fromOffset(u * 6.2, thick or 2.5), Rotation = -50, BackgroundColor3 = color or Color3.new(1, 1, 1),
        BorderSizePixel = 0, ZIndex = (parent.ZIndex or 1) + 1,
    }, parent)
    round(a, 2) round(b, 2)
end
UTIL.slice()
UTIL.GLYPH2ICON = { ["⚙"] = "gear", ["🔄"] = "refresh", ["👕"] = "shirt", ["🗑"] = "trash", ["★"] = "star" }
function UTIL.iconBtn(parent, glyph, cap, w) -- tombol ikon + keterangan kecil di bawahnya
    local ico = UTIL.GLYPH2ICON[glyph]
    local b = button(parent, ico and "" or glyph, W.DARK, UDim2.new(), UDim2.fromOffset(w or 46, 44))
    b.TextSize = 17
    b.TextYAlignment = Enum.TextYAlignment.Top
    b.TextColor3 = C.text
    new("UIPadding", { PaddingTop = UDim.new(0, 5) }, b)
    if ico then
        local ib = UTIL.icon(b, ico, 18, C.text, 2)
        if ib then ib.Position = UDim2.new(0.5, 0, 0, 14) end
    end
    if cap then
        local c = label(b, cap, 8, Color3.fromRGB(170, 178, 200), Enum.TextXAlignment.Center)
        c.Name = "Cap"
        c.Position = UDim2.new(0, 0, 1, -13)
        c.Size = UDim2.new(1, 0, 0, 10)
    end
    return b
end

W.root = new("Frame", {
    Name = "INORHub_Catalog", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.fromOffset(CAT_W, CAT_H), BackgroundColor3 = C.bg, BackgroundTransparency = 1,
    BorderSizePixel = 0, Active = true, Visible = false, ZIndex = 20,
}, ScreenGui)
W.uiScale = new("UIScale", { Scale = 1 }, W.root)

local L = new("Frame", {
    Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(0, CAT_LEFT, 1, 0), BackgroundTransparency = 1,
}, W.root)

-- KIRI: kotak preview (latar gradasi) + tombol fokus wajah & reset tampilan
W.vpBack = new("Frame", {
    Size = UDim2.new(1, 0, 1, -122), BackgroundColor3 = Color3.fromRGB(40, 46, 72), BorderSizePixel = 0,
}, L)
UTIL.slice()
round(W.vpBack, 16)
outline(W.vpBack, Color3.new(1, 1, 1), 0.9)
new("UIGradient", {
    Rotation = 90,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(31, 26, 58)),
        ColorSequenceKeypoint.new(0.6, Color3.fromRGB(58, 47, 107)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(98, 80, 160)),
    }),
}, W.vpBack)
W.vp = new("ViewportFrame", {
    Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
    Ambient = Color3.fromRGB(190, 190, 190), LightColor = Color3.fromRGB(255, 255, 255),
}, W.vpBack)
round(W.vp, 16)
W.cam = new("Camera", { FieldOfView = 40 }, W.vp)
W.vp.CurrentCamera = W.cam
W.pvHint = label(W.vpBack, "Geser untuk memutar", 9, C.sub, Enum.TextXAlignment.Center)
W.pvHint.Size = UDim2.new(1, 0, 0, 14)
W.pvHint.Position = UDim2.new(0, 0, 1, -18)
W.pvHint.TextTransparency = 0.35
W.pvHint.ZIndex = 3
W.faceBtn = button(W.vpBack, "", Color3.fromRGB(14, 16, 24), UDim2.new(0, 10, 0, 10), UDim2.fromOffset(38, 38))
W.faceBtn.TextSize = 22
W.faceBtn.BackgroundTransparency = 0.2
W.faceBtn.ZIndex = 6
UTIL.icon(W.faceBtn, "face", 22, C.text)
W.resetBtn = button(W.vpBack, "", Color3.fromRGB(14, 16, 24), UDim2.new(1, -48, 0, 10), UDim2.fromOffset(38, 38))
W.resetBtn.TextSize = 22
W.resetBtn.BackgroundTransparency = 0.2
W.resetBtn.ZIndex = 6
UTIL.icon(W.resetBtn, "undo", 22, C.text)
-- pilihan mode model preview: AUTO (ikut rig karakter) / R6 / R15
W.rigBtns = {}
for i, nm in ipairs({ "AUTO", "R6", "R15" }) do
    local rb = button(W.vpBack, nm, Color3.fromRGB(14, 16, 24), UDim2.new(0.5, -73 + (i - 1) * 50, 0, 10), UDim2.fromOffset(46, 38))
    rb.TextSize = 12
    rb.BackgroundTransparency = 0.2
    rb.ZIndex = 6
    rb.MouseButton1Click:Connect(function() W.setRig(nm) end)
    W.rigBtns[nm] = rb
end

-- KIRI: toolbar ikon (PRESET, ATUR, PREVIEW, LEPAS BAWAAN, LEPAS)
UTIL.slice()
local utilRow = new("Frame", {
    Position = UDim2.new(0, 0, 1, -114), Size = UDim2.new(1, 0, 0, 56),
    BackgroundColor3 = Color3.fromRGB(26, 30, 42), BorderSizePixel = 0,
}, L)
round(utilRow, 12)
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
}, utilRow)
X.presetSlot = utilRow
-- LayoutOrder: 1 = PRESET (dibuat nanti), 2 = ATUR, 3 = PREVIEW, 4 = LEPAS BAWAAN, 5 = LEPAS
local adjBtn = UTIL.iconBtn(utilRow, "⚙", "ATUR")
adjBtn.LayoutOrder = 2
local refreshBtn = UTIL.iconBtn(utilRow, "🔄", "PREVIEW")
refreshBtn.LayoutOrder = 3
X.bawBtn = UTIL.iconBtn(utilRow, "👕", "BAWAAN")
X.bawBtn.LayoutOrder = 4
local trashBtn = UTIL.iconBtn(utilRow, "🗑", "LEPAS")
trashBtn.LayoutOrder = 5

-- KIRI: deretan item yang sedang dipakai
W.stripBox = new("Frame", {
    Position = UDim2.new(0, 0, 1, -54), Size = UDim2.new(1, 0, 0, 54),
    BackgroundColor3 = Color3.fromRGB(26, 30, 42), BorderSizePixel = 0,
}, L)
round(W.stripBox, 12)
W.strip = new("ScrollingFrame", {
    Position = UDim2.new(0, 7, 0, 0), Size = UDim2.new(1, -14, 1, 0), BackgroundTransparency = 1,
    BorderSizePixel = 0, ScrollBarThickness = 0, ScrollBarImageColor3 = C.accent,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.X,
    ScrollingDirection = Enum.ScrollingDirection.X,
}, W.stripBox)
UTIL.slice()
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Center,
}, W.strip)

-- KANAN: kartu gelap (isinya dibungkus R supaya semua panel lama tetap pas)
W.rcard = new("Frame", {
    Position = UDim2.new(0, CAT_LEFT + 10, 0, 0), Size = UDim2.new(1, -(CAT_LEFT + 10), 1, 0),
    BackgroundColor3 = W.CARD, BorderSizePixel = 0,
}, W.root)
round(W.rcard, 18)
outline(W.rcard, Color3.new(1, 1, 1), 0.92)
W.rcard:SetAttribute("AlphaBg", true) -- ikut slider TRANSPARAN
W.rcard:SetAttribute("AlphaScale", 0.4) -- kartu katalog dibuat lebih pekat: slider 50% = tembus ~20% (supaya tidak campur dengan jendela di belakang)
local R = new("Frame", {
    Position = UDim2.new(0, 14, 0, 12), Size = UDim2.new(1, -28, 1, -24), BackgroundTransparency = 1,
}, W.rcard)

-- baris atas: panah (kategori) | kolom cari | tab | X
local topRow = new("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1 }, R)
local TOP_H, SEARCH_W, CLOSE_W = 36, 190, 36
W.backBtn = button(topRow, "", W.DARK, UDim2.new(0, 0, 0, 0), UDim2.fromOffset(34, TOP_H))
UTIL.flat(W.backBtn, 24)
UTIL.icon(W.backBtn, "back", 22, C.text)
W.search = new("TextBox", {
    Position = UDim2.new(0, 40, 0, 0), Size = UDim2.new(0, SEARCH_W, 1, 0), Text = "", PlaceholderText = "Cari..",
    PlaceholderColor3 = Color3.fromRGB(128, 136, 160), BackgroundColor3 = Color3.fromRGB(28, 32, 45),
    TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 13, ClearTextOnFocus = false,
    BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left,
}, topRow)
round(W.search, 10)
UTIL.slice()
do
    local st = outline(W.search, C.accent, 0.55)
    st.Thickness = 1.5
end
new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 34) }, W.search)
local goBtn = button(topRow, "", W.DARK, UDim2.new(0, 40 + SEARCH_W - 32, 0.5, -15), UDim2.fromOffset(30, 30))
UTIL.flat(goBtn, 15)
goBtn.ZIndex = 3
UTIL.icon(goBtn, "search", 18, C.sub)
-- tombol tutup: bulat, X digambar sendiri, selalu di pojok kanan atas dan di atas tab
local closeBtn = button(topRow, "", W.DARK, UDim2.new(1, -CLOSE_W, 0, 0), UDim2.fromOffset(CLOSE_W, TOP_H))
closeBtn.Text = ""
closeBtn.ZIndex = 8
closeBtn.BackgroundTransparency = 0
closeBtn.BackgroundColor3 = Color3.fromRGB(52, 58, 78)
round(closeBtn, 18)
UTIL.drawX(closeBtn, CLOSE_W, 3, Color3.fromRGB(238, 242, 255))

W.tabs = new("ScrollingFrame", {
    Position = UDim2.new(0, 40 + SEARCH_W + 10, 0, 0), Size = UDim2.new(1, -(40 + SEARCH_W + 10 + CLOSE_W + 8), 1, 0),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, ClipsDescendants = true,
}, topRow)
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Center,
}, W.tabs)

W.subs = new("ScrollingFrame", {
    Position = UDim2.new(0, 0, 0, 42), Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1,
    BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, Visible = false,
}, R)
UTIL.slice()
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
}, W.subs)

W.grid = new("ScrollingFrame", {
    Position = UDim2.new(0, 0, 0, 44), Size = UDim2.new(1, 0, 1, -(44 + 44)), BackgroundTransparency = 1,
    BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = C.accent,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, R)
W.gridLayout = new("UIGridLayout", {
    CellSize = UDim2.new(0, 110, 0, 152), CellPadding = UDim2.new(0, 6, 0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
}, W.grid)
new("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8) }, W.grid)
local function fitGridCells()
    local lay = W.gridLayout
    if not lay then return end
    local pad, cols = 6, 5
    local gridW = CAT_W - (CAT_LEFT + 10) - 28 - 10
    local cellW = math.floor((gridW - (cols - 1) * pad) / cols)
    lay.CellSize = UDim2.fromOffset(cellW, cellW + 42) -- kotak gambar persegi + nama + harga
    lay.CellPadding = UDim2.fromOffset(pad, pad)
end
local function fitCatalogScale()
    local cam = workspace.CurrentCamera
    local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
    local maxFit = math.min(vp.X * 0.96 / CAT_W, vp.Y * 0.88 / CAT_H)
    maxFit = math.clamp(maxFit, 0.55, 1.6)
    local user = tonumber(UTIL.catScale) or 1.1
    local s = math.clamp(user, 0.6, maxFit)
    UTIL.catScale = s
    if W.uiScale then W.uiScale.Scale = s end
    fitGridCells()
end
UTIL.slice()
UTIL.fitCatalog = fitCatalogScale

-- baris bawah: kolom tautan | PAKAI | status ........ sumber item | zoom - | zoom +
local foot = new("Frame", {
    Position = UDim2.new(0, 0, 1, -36), Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1,
}, R)
W.link = new("TextBox", {
    AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(0, 150, 0, 34), Text = "", PlaceholderText = "Masukkan Tautan Item..",
    PlaceholderColor3 = Color3.fromRGB(128, 136, 160), BackgroundColor3 = W.TILE, TextColor3 = C.text,
    Font = Enum.Font.GothamMedium, TextSize = 11, ClearTextOnFocus = false, BorderSizePixel = 0,
    TextXAlignment = Enum.TextXAlignment.Left,
}, foot)
round(W.link, 10)
new("UIPadding", { PaddingLeft = UDim.new(0, 10) }, W.link)
local useBtn = button(foot, "PAKAI", W.DARK, UDim2.new(0, 156, 0.5, -17), UDim2.new(0, 56, 0, 34))
useBtn.TextSize = 10
useBtn.TextColor3 = Color3.fromRGB(238, 242, 255)
W.status = label(foot, "", 9, C.sub)
W.status.Position = UDim2.new(0, 218, 0, 0)
W.status.Size = UDim2.new(1, -(218 + 190 + 6), 1, 0)
W.status.TextWrapped = true
W.status.TextYAlignment = Enum.TextYAlignment.Center
W.footIcons = new("Frame", {
    AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 190, 1, 0),
    BackgroundTransparency = 1,
}, foot)
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right,
    VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
}, W.footIcons)
UTIL.slice()
local srcBtn = button(W.footIcons, "⚙ " .. SOURCES[1][1], W.DARK, UDim2.new(), UDim2.new(0, 108, 0, 34))
srcBtn.TextSize = 9
srcBtn.TextTruncate = Enum.TextTruncate.AtEnd
srcBtn.TextColor3 = Color3.fromRGB(238, 242, 255)
srcBtn.LayoutOrder = 1
local catMinus = button(W.footIcons, "", W.DARK, UDim2.new(), UDim2.fromOffset(34, 34))
catMinus.TextSize = 20
catMinus.TextColor3 = Color3.fromRGB(238, 242, 255)
catMinus.LayoutOrder = 2
UTIL.icon(catMinus, "minus", 16, C.text, 2.6)
local catPlus = button(W.footIcons, "", W.DARK, UDim2.new(), UDim2.fromOffset(34, 34))
catPlus.TextSize = 20
catPlus.TextColor3 = Color3.fromRGB(238, 242, 255)
catPlus.LayoutOrder = 3
UTIL.icon(catPlus, "plus", 16, C.text, 2.6)
catMinus.MouseButton1Click:Connect(function()
    playClickSound()
    UTIL.catScale = math.max(0.6, (tonumber(UTIL.catScale) or 1.1) - 0.08)
    fitCatalogScale()
    UTIL.saveCatScale()
end)
catPlus.MouseButton1Click:Connect(function()
    playClickSound()
    UTIL.catScale = math.min(1.6, (tonumber(UTIL.catScale) or 1.1) + 0.08)
    fitCatalogScale()
    UTIL.saveCatScale()
end)
track(W.grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitGridCells))
pcall(function()
    local cam = workspace.CurrentCamera
    if cam then
        track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            task.defer(fitCatalogScale)
        end))
    end
end)
UTIL.slice()
task.defer(fitCatalogScale)

-- panel ATUR POSISI (menutupi grid)
local A = new("Frame", {
    Position = UDim2.new(0, 0, 0, 38), Size = UDim2.new(1, 0, 1, -38), BackgroundColor3 = W.CARD,
    BorderSizePixel = 0, Visible = false, ZIndex = 5,
}, R)
round(A, 12)
local aHead = new("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1 }, A)
local aBack = button(aHead, "< KEMBALI", C.panel2, UDim2.new(0, 0, 0, 0), UDim2.new(0, 84, 1, 0))
aBack.TextSize = 10
local aReset = button(aHead, "RESET", C.accent2, UDim2.new(1, -62, 0, 0), UDim2.new(0, 62, 1, 0))
aReset.TextSize = 10
local adjTitle = label(aHead, "", 11, C.text)
adjTitle.Position = UDim2.new(0, 92, 0, 0)
adjTitle.Size = UDim2.new(1, -(92 + 70), 1, 0)
adjTitle.TextTruncate = Enum.TextTruncate.AtEnd

local aStep = new("Frame", { Position = UDim2.new(0, 0, 0, 38), Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 }, A)
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
}, aStep)
local stepBtns = {}
local STEPS = { { "HALUS", 0.2 }, { "NORMAL", 1 }, { "KASAR", 5 } }
local function refreshSteps()
    for i, b in ipairs(stepBtns) do
        local on = (STEPS[i][2] == stepMul)
        b.BackgroundColor3 = on and C.accent or C.panel2
        b.TextColor3 = UTIL.onColor(b.BackgroundColor3)
    end
end
UTIL.slice()
for i, s in ipairs(STEPS) do
    local b = button(aStep, "LANGKAH " .. s[1], C.panel2, UDim2.new(), UDim2.new(1 / 3, -4, 1, 0))
    b.TextSize = 9
    b.LayoutOrder = i
    stepBtns[i] = b
    b.MouseButton1Click:Connect(function()
        stepMul = s[2]
        refreshSteps()
    end)
end

local aList = new("ScrollingFrame", {
    Position = UDim2.new(0, 0, 0, 72), Size = UDim2.new(1, 0, 1, -72), BackgroundTransparency = 1,
    BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, A)
new("UIGridLayout", {
    CellSize = UDim2.new(0.5, -4, 0, 36), CellPadding = UDim2.new(0, 8, 0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
}, aList)

local boxes = {}
local function refreshAdj()
    local it = selected
    local ok = X.adjOK(it)
    local body = ok and it.kind == "prop"
    if not it then
        adjTitle.Text = "Belum ada aksesoris dipilih"
    elseif ok then
        adjTitle.Text = it.name .. "  ·  " .. it.label
    else
        adjTitle.Text = it.name .. " (ikut bentuk badan, tidak bisa diatur)"
    end
    for _, p in ipairs(PARAMS) do
        local has = ok and (p[1] ~= "fx" or it.hasFx) -- UKURAN EFEK hanya aktif kalau aksesoris punya efek
        if body then has = (p[1] == "px" or p[1] == "py" or p[1] == "pz" or p[1] == "s") end -- bagian badan: geser + UKURAN
        boxes[p[1]].Text = has and string.format(p[6], it.adj[p[1]] or 1) or "-"
    end
end

UTIL.slice()
local function setParam(p, v)
    local it = selected
    if not X.adjOK(it) then return end
    if it.kind == "prop" and not (p[1] == "px" or p[1] == "py" or p[1] == "pz" or p[1] == "s") then
        setStatus("Bagian badan hanya bisa digeser (X / Y / Z) dan diubah UKURAN-nya", C.sub)
        return
    end
    if p[1] == "fx" and not it.hasFx then
        setStatus("Aksesoris ini tidak punya efek", C.sub)
        return
    end
    it.adj[p[1]] = math.floor(math.clamp(v, p[4], p[5]) * 1000 + 0.5) / 1000
    if it.kind == "prop" then
        pcall(X.applyBodyOff)
        UTIL.mirrorDirty = true
    else
        applyAdj(it)
    end
    refreshAdj()
    X.queueSave()
end

for idx, p in ipairs(PARAMS) do
    local r = makeRow(aList, 36, idx)
    local l = label(r, p[2], 10, C.text)
    l.Position = UDim2.new(0, 8, 0, 0)
    l.Size = UDim2.new(1, -128, 1, 0)
    l.TextTruncate = Enum.TextTruncate.AtEnd
    local minus = button(r, "–", C.panel2, UDim2.new(1, -122, 0.5, -12), UDim2.new(0, 26, 0, 24))
    minus.TextSize = 15
    local box = new("TextBox", {
        Size = UDim2.new(0, 54, 0, 24), Position = UDim2.new(1, -92, 0.5, -12), Text = "-", ClearTextOnFocus = false,
        BackgroundColor3 = C.panel2, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 11, BorderSizePixel = 0,
    }, r)
    round(box, 8)
    outline(box, C.accent, 0.6)
    local plus = button(r, "+", C.panel2, UDim2.new(1, -32, 0.5, -12), UDim2.new(0, 26, 0, 24))
    plus.TextSize = 15
    boxes[p[1]] = box
    holdRepeat(minus, function()
        if X.adjOK(selected) then setParam(p, (selected.adj[p[1]] or 1) - p[3] * stepMul) end
    end)
    holdRepeat(plus, function()
        if X.adjOK(selected) then setParam(p, (selected.adj[p[1]] or 1) + p[3] * stepMul) end
    end)
    box.FocusLost:Connect(function()
        local n = tonumber(box.Text)
        if n then setParam(p, n) else refreshAdj() end
    end)
end

UTIL.slice()
aReset.MouseButton1Click:Connect(function()
    local it = selected
    if X.adjOK(it) then
        it.adj = newAdj()
        if it.kind == "prop" then
            pcall(X.applyBodyOff)
            UTIL.mirrorDirty = true
        else
            applyAdj(it)
        end
        refreshAdj()
        X.queueSave()
    end
end)
aBack.MouseButton1Click:Connect(function() A.Visible = false end)

-- panel LEPAS BAWAAN (menutupi grid)
function X.apply(descToo)
    X.queueSave()
    if descToo then D.dirty = true end
    task.spawn(function()
        if D.dirty then flushDesc() end
        pcall(X.hideStep)
        onChanged()
    end)
end

do
    X.panel = new("Frame", {
        Position = UDim2.new(0, 0, 0, 38), Size = UDim2.new(1, 0, 1, -38), BackgroundColor3 = W.CARD,
        BorderSizePixel = 0, Visible = false, ZIndex = 5,
    }, R)
    round(X.panel, 12)
    local sHead = new("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1 }, X.panel)
    local sBack = button(sHead, "< KEMBALI", C.panel2, UDim2.new(0, 0, 0, 0), UDim2.new(0, 84, 1, 0))
    sBack.TextSize = 10
    local sTitle = label(sHead, "LEPAS BAWAAN AVATAR", 11, C.text)
    sTitle.Position = UDim2.new(0, 92, 0, 0)
    sTitle.Size = UDim2.new(1, -92, 1, 0)
    X.vp = new("ViewportFrame", {
        Position = UDim2.new(0, 0, 0, 38), Size = UDim2.new(0.4, -4, 1, -38), BackgroundColor3 = C.panel2,
        BorderSizePixel = 0, Ambient = Color3.fromRGB(190, 190, 190), LightColor = Color3.fromRGB(255, 255, 255),
    }, X.panel)
    round(X.vp, 12)
    outline(X.vp, Color3.new(1, 1, 1), 0.85)
    X.vcam = new("Camera", { FieldOfView = 40 }, X.vp)
    X.vp.CurrentCamera = X.vcam
    X.vyaw, X.vdist, X.vcenter, X.vtok = 0, 8, Vector3.new(0, 5, 0), 0
    X.vHint = label(X.vp, "Geser untuk memutar", 9, C.sub, Enum.TextXAlignment.Center)
    X.vHint.Size = UDim2.new(1, 0, 0, 14)
    X.vHint.Position = UDim2.new(0, 0, 1, -16)
    local sList = new("ScrollingFrame", {
        Position = UDim2.new(0.4, 4, 0, 38), Size = UDim2.new(0.6, -4, 1, -38), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, X.panel)
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, sList)
    new("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8) }, sList)

    local function note(text, order)
        local l = label(sList, text, 9, C.sub)
        l.Size = UDim2.new(1, 0, 0, 0)
        l.AutomaticSize = Enum.AutomaticSize.Y
        l.TextWrapped = true
        l.TextYAlignment = Enum.TextYAlignment.Top
        l.LayoutOrder = order
        return l
    end
    note("Nyalakan untuk MELEPAS bagian bawaan karakter, supaya rambut / kepala / baju / badan dari katalog tidak tertimpa. Matikan lagi untuk memulihkan.", 0)

    local defs = {
        { "hair", "LEPAS RAMBUT BAWAAN", true },
        { "acc", "LEPAS TOPI & AKSESORIS BAWAAN", true },
        { "head", "SEMBUNYIKAN KEPALA BAWAAN", false },
        { "cloth", "LEPAS BAJU & CELANA BAWAAN", true },
        { "body", "SEMBUNYIKAN BADAN BAWAAN", false },
    }
    for i, d in ipairs(defs) do
        X.setters[d[1]] = createToggle(d[2], i, function(on)
            X.manual[d[1]] = on
            X.apply(d[3])
        end, sList)
    end
    note("OTOMATIS: memakai rambut / alis / bulu mata katalog melepas yang bawaan; memakai baju / jaket / celana / rok / sepatu katalog melepas baju, celana & sepatu bawaan di slot yang sama; memakai aksesoris berjudul \"head\" menyembunyikan kepala bawaan. Kepala dari kategori BADAN sudah otomatis menggantikan kepala asli.", 9)
    X.setters.auto = createToggle("OTOMATIS GANTI BAWAAN", 10, function(on)
        X.auto = on
        X.apply(true)
    end, sList)
    X.setters.auto(true)
    note("AUTO SAVE & LOAD: item yang dipakai & pengaturan di atas disimpan ke file dan dipasang lagi otomatis saat script dijalankan.", 11)
UTIL.slice()
task.wait()
    X.setters.save = createToggle("AUTO SAVE & LOAD ITEM", 12, function(on)
        X.save = on
        if X.loaded then X.writeState() end
        setStatus(on and "AUTO SAVE & LOAD aktif" or "AUTO SAVE & LOAD mati (data tersimpan dihapus)", on and C.on or C.sub)
    end, sList)
    X.setters.save(true)
    X.setters.gitem = createToggle("ITEM & EFEK GAME IKUT TAMPIL", 12, function(on)
        UTIL.gameItems.on = on
        if X.cloneOn and X.pushClone then pcall(X.pushClone) end
    end, sList)
    X.setters.gitem(false)
    note("Nyalakan supaya aksesoris / efek buatan game tetap terlihat di atas model katalog. Kalau muncul item atau kepala ganda, matikan.", 12)

    local dBtn = button(sList, "DIAGNOSA KEPALA (juga disalin ke clipboard)", C.panel2, UDim2.new(), UDim2.new(1, 0, 0, 34))
    dBtn.LayoutOrder = 13
    dBtn.TextSize = 10
    local dOut = note("", 14)
    dBtn.MouseButton1Click:Connect(function()
        local lines = {}
        local ch = UTIL.char()
        local hm = ch and ch:FindFirstChildOfClass("Humanoid")
        local h = ch and ch:FindFirstChild("Head")
        table.insert(lines, "Rig: " .. tostring(hm and hm.RigType) .. " | prop Head=" .. tostring(D.props.Head)
            .. " | overlay=" .. tostring(X.hm ~= nil and X.hm.Parent ~= nil)
            .. " | templat=" .. tostring(D.props.Head ~= nil and X.headTpl[D.props.Head] ~= nil and X.headTpl[D.props.Head] ~= false))
        if h then
            table.insert(lines, ("Head %s mesh=%s tr=%.2f ltm=%.2f size=%s anak=%d"):format(h.ClassName,
                h:IsA("MeshPart") and tostring(h.MeshId) or "-", h.Transparency,
                h:IsA("BasePart") and h.LocalTransparencyModifier or 0, tostring(h.Size), #h:GetChildren()))
        else
            table.insert(lines, "Head: TIDAK ADA")
        end
        for _, c in ipairs(ch and ch:GetChildren() or {}) do
            if c:IsA("Accessory") then
                local okT, tn = pcall(function() return c.AccessoryType.Name end)
                local hd = c:FindFirstChild("Handle")
                table.insert(lines, ("Acc %s tipe=%s size=%s tr=%s"):format(c.Name, okT and tn or "?",
                    hd and hd:IsA("BasePart") and tostring(hd.Size) or "-", hd and hd:IsA("BasePart") and tostring(hd.Transparency) or "-"))
            elseif c:IsA("BasePart") then
                table.insert(lines, ("Part %s tr=%.2f"):format(c.Name, c.Transparency))
            elseif not c:IsA("Humanoid") then
                table.insert(lines, c.ClassName .. " " .. c.Name)
            end
        end
        local out = table.concat(lines, "\n")
        dOut.Text = out
        pcall(function() if setclipboard then setclipboard(out) end end)
    end)

    local gBtn = button(sList, "DIAGNOSA GERAKAN (disalin ke clipboard)", C.panel2, UDim2.new(), UDim2.new(1, 0, 0, 34))
    gBtn.LayoutOrder = 15
    gBtn.TextSize = 10
    local gOut = note("", 16)
    gBtn.MouseButton1Click:Connect(function()
        local lines = {}
        local function add(t) lines[#lines + 1] = t end
        local ch = UTIL.char()
        local hm = ch and ch:FindFirstChildOfClass("Humanoid")
        local cm = UTIL.cloneModel and UTIL.cloneModel()
        add("Rig: " .. tostring(hm and hm.RigType) .. " | model katalog aktif: " .. tostring(cm ~= nil))
        -- semua pemutar animasi di karakter asli
        for _, d in ipairs(ch and ch:GetDescendants() or {}) do
            if d:IsA("Animator") or d:IsA("AnimationController") then
                add("Pemutar: " .. d:GetFullName())
                if d:IsA("Animator") then
                    local ok, tr = pcall(function() return d:GetPlayingAnimationTracks() end)
                    for _, t in ipairs(ok and tr or {}) do
                        local id = "?"
                        pcall(function() id = t.Animation.AnimationId end)
                        add(("  track %s id=%s prio=%s w=%.2f spd=%.2f"):format(tostring(t.Name), tostring(id),
                            tostring(t.Priority.Name), t.WeightCurrent, t.Speed))
                    end
                end
            end
        end
        -- tool yang dipegang
        for _, c in ipairs(ch and ch:GetChildren() or {}) do
            if c:IsA("Tool") then add("Tool: " .. c.Name) end
        end
        -- sendi: apakah bergerak, apakah C0 / C1 diubah game
        local mv, st = 0, 0
        for _, d in ipairs(ch and ch:GetDescendants() or {}) do
            if d:IsA("Motor6D") and not d:FindFirstAncestorOfClass("Accessory") then
                local t = d.Transform
                local rx, ry, rz = t:ToEulerAnglesXYZ()
                local moved = t.Position.Magnitude > 0.002 or math.abs(rx) + math.abs(ry) + math.abs(rz) > 0.004
                if moved then mv += 1 else st += 1 end
                local cj = cm and cm:FindFirstChild(d.Name, true)
                local info = ""
                if cj and cj:IsA("Motor6D") then
                    info = (" | model: tr=%s"):format(tostring(cj.Transform ~= CFrame.new()))
                end
                add(("Sendi %s: bergerak=%s%s"):format(d.Name, tostring(moved), info))
            end
        end
        add(("Ringkas: %d sendi bergerak, %d diam"):format(mv, st))
        if cm then
            local ca = cm:FindFirstChildWhichIsA("Animator", true)
            local ok, tr = pcall(function() return ca and ca:GetPlayingAnimationTracks() or {} end)
            add("Track di model katalog: " .. tostring(ok and #tr or "?"))
        end
        local out = table.concat(lines, "\n")
        gOut.Text = out
        pcall(function() if setclipboard then setclipboard(out) end end)
    end)

    -- PREVIEW karakter di panel ini
    function X.pvCam()
        local d, c = X.vdist, X.vcenter
        X.vcam.CFrame = CFrame.lookAt(c + Vector3.new(math.sin(X.vyaw) * d, d * 0.08, -math.cos(X.vyaw) * d), c)
    end
    function X.pvBuild()
        local char = UTIL.char()
        local old = X.vp:FindFirstChild("PV")
        if old then old:Destroy() end
        if not (char and X.panel.Visible) then return end
        local arch = char.Archivable
        char.Archivable = true
        local ok, clone = pcall(function() return char:Clone() end)
        char.Archivable = arch
        if not (ok and clone) then return end
        clone.Name = "PV"
        for _, d in ipairs(clone:GetDescendants()) do
            if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") then pcall(function() d:Destroy() end) end
        end
        local hum = clone:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end) end
        pcall(function() clone:PivotTo(CFrame.new(0, 5, 0)) end)
        clone.Parent = X.vp
        local lo, hi
        local function acc(part)
            if part and part:IsA("BasePart") then
                local h = part.Size / 2
                local a, b = part.Position - h, part.Position + h
                lo = lo and Vector3.new(math.min(lo.X, a.X), math.min(lo.Y, a.Y), math.min(lo.Z, a.Z)) or a
                hi = hi and Vector3.new(math.max(hi.X, b.X), math.max(hi.Y, b.Y), math.max(hi.Z, b.Z)) or b
            end
        end
        acc(clone:FindFirstChild("Head"))
        for _, n in ipairs(X.BODY) do acc(clone:FindFirstChild(n)) end
        if lo and hi then
            X.vcenter = (lo + hi) / 2
            X.vdist = math.max((hi.Y - lo.Y) * 1.45 + 1.5, 4)
        end
        X.pvCam()
    end
    function X.pvSchedule(delay)
        X.vtok += 1
        local my = X.vtok
        task.delay(delay or 0.2, function()
            if my == X.vtok and X.panel.Visible then pcall(X.pvBuild) end
        end)
    end
    X.vp.InputBegan:Connect(function(i)
        if pressing(i) then X.vdrag, X.vlastX = i, i.Position.X end
    end)
    track(UserInputService.InputChanged:Connect(function(i)
        if X.vdrag == i or (X.vdrag and i.UserInputType == Enum.UserInputType.MouseMovement) then
            local x = i.Position.X
            X.vyaw = X.vyaw - (x - (X.vlastX or x)) * 0.012
            X.vlastX = x
            X.pvCam()
        end
    end))
    track(UserInputService.InputEnded:Connect(function(i)
        if X.vdrag and pressing(i) then X.vdrag = nil end
    end))

    X.hdr = label(sList, "BAGIAN AVATAR ASLI", 11, C.text)
    X.hdr.Size = UDim2.new(1, 0, 0, 20)
    X.hdr.LayoutOrder = 20
    note("SEMBUNYI / LEPAS = item dicabut dari karakter (termasuk baju 3D & holdable). Tap TAMPIL / PULIHKAN untuk mengembalikan. Tidak hilang permanen di akun — hanya di layarmu.", 21)
    X.allBtn = button(sList, "PULIHKAN SEMUA BAGIAN", C.accent, UDim2.new(), UDim2.new(1, 0, 0, 32))
    X.allBtn.LayoutOrder = 22
    X.allBtn.TextSize = 10
    X.rBtn = button(sList, "MUAT ULANG DAFTAR", C.panel2, UDim2.new(), UDim2.new(1, 0, 0, 30))
    X.rBtn.LayoutOrder = 23
    X.rBtn.TextSize = 10
    X.rows = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, LayoutOrder = 24 }, sList)
    new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, X.rows)

    function X.nativeList()
        local char = UTIL.char()
        local list = {}
        if not char then return list end
        for _, g in ipairs(X.BODYGROUPS) do
            for _, n in ipairs(g[3]) do
                if char:FindFirstChild(n) then
                    table.insert(list, { title = g[2], sub = "BAGIAN BADAN", key = g[1] })
                    break
                end
            end
        end
        local head = char:FindFirstChild("Head")
        if head then
            for _, d in ipairs(head:GetChildren()) do
                if d:IsA("Decal") then table.insert(list, { title = "WAJAH (" .. d.Name .. ")", sub = "WAJAH", inst = d }) end
            end
        end
        for _, c in ipairs(char:GetChildren()) do
            if c.Name:sub(1, 8) ~= "INORHub_" and not c:GetAttribute("INORHub") then
                if c:IsA("Accessory") then
                    local okT, tn = pcall(function() return c.AccessoryType.Name end)
                    local lay = c:FindFirstChildWhichIsA("WrapLayer", true) ~= nil
                    table.insert(list, { title = c.Name, sub = (okT and tn or "Aksesoris") .. (lay and " · BAJU 3D" or ""),
                        inst = c, remove = true })
                elseif c:IsA("Shirt") then
                    table.insert(list, { title = "BAJU (classic)", sub = "BAJU", inst = c, remove = true })
                elseif c:IsA("Pants") then
                    table.insert(list, { title = "CELANA (classic)", sub = "CELANA", inst = c, remove = true })
                elseif c:IsA("ShirtGraphic") then
                    table.insert(list, { title = "KAOS GRAFIS", sub = "BAJU", inst = c, remove = true })
                end
            end
        end
        local seen = {}
        for _, it in ipairs(list) do
            if it.inst then seen[X.instKey(it.inst) or it.inst] = true end
        end
        for inst, par in pairs(X.removed) do -- yang sudah di-LEPAS tetap tampil supaya bisa dipulihkan
            local k = X.instKey(inst)
            if par and (par.Parent or UTIL.char()) and not seen[k or inst] then
                table.insert(list, { title = inst.Name, sub = "DILEPAS", inst = inst, remove = true })
                if k then seen[k] = true end
            elseif not par then
                X.removed[inst] = nil
            end
        end
        for k, inst in pairs(X.detached) do -- SEMBUNYI yang sudah di-detach
            if inst and not seen[k] and (X.hiddenKeys[k] or X.removedKeys[k]) then
                local sub = X.removedKeys[k] and "DILEPAS" or "DISEMBUNYIKAN"
                table.insert(list, { title = tostring(inst.Name), sub = sub, inst = inst, remove = true })
                seen[k] = true
            end
        end
        return list
    end

    function X.thumb(parent, it)
        local box = new("Frame", { Position = UDim2.new(0, 6, 0.5, -20), Size = UDim2.new(0, 40, 0, 40),
            BackgroundColor3 = C.panel2, BorderSizePixel = 0, ClipsDescendants = true }, parent)
        round(box, 8)
        local inst = it.inst
        local img
        if inst then
            local cls = inst.ClassName
            local rec = X.clo[inst]
            if cls == "Shirt" then img = rec and rec.orig or inst.ShirtTemplate
            elseif cls == "Pants" then img = rec and rec.orig or inst.PantsTemplate
            elseif cls == "ShirtGraphic" then img = rec and rec.orig or inst.Graphic
            elseif cls == "Decal" then img = inst.Texture end
        end
        if img and img ~= "" then
            new("ImageLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = img,
                ScaleType = Enum.ScaleType.Fit }, box)
            return
        end
        local char = UTIL.char()
        local srcs, isBody = {}, false
        if it.key then
            isBody = true
            for _, g in ipairs(X.BODYGROUPS) do
                if g[1] == it.key then
                    for _, n in ipairs(g[3]) do
                        local pp = char and char:FindFirstChild(n)
                        if pp then table.insert(srcs, pp) end
                    end
                end
            end
        elseif inst then
            table.insert(srcs, inst)
        end
        if #srcs == 0 then return end
        local vp = new("ViewportFrame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
            Ambient = Color3.fromRGB(200, 200, 200), LightColor = Color3.fromRGB(255, 255, 255) }, box)
        local cam = new("Camera", { FieldOfView = 30 }, vp)
        vp.CurrentCamera = cam
        local model = new("Model", {}, vp)
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local rootCF = hrp and hrp.CFrame or CFrame.new()
        local lo, hi
        for _, o in ipairs(srcs) do
            local okC, c = pcall(function() return o:Clone() end)
            if okC and c then
                local ol, cl = { o }, { c }
                for _, d in ipairs(o:GetDescendants()) do ol[#ol + 1] = d end
                for _, d in ipairs(c:GetDescendants()) do cl[#cl + 1] = d end
                for i, d in ipairs(ol) do
                    local v = X.orig[d]
                    local cd = cl[i]
                    if v ~= nil and cd and cd.ClassName == d.ClassName then pcall(function() cd.Transparency = v end) end
                end
                for _, d in ipairs(c:GetDescendants()) do
                    if d:IsA("LuaSourceContainer") or d:IsA("JointInstance") or d:IsA("WeldConstraint") then
                        pcall(function() d:Destroy() end)
                    end
                end
                c.Parent = model
                local base
                if isBody then
                    base = rootCF
                else
                    local h = c:IsA("BasePart") and c or c:FindFirstChild("Handle")
                    base = h and h:IsA("BasePart") and h.CFrame or CFrame.new()
                end
                local parts = {}
                if c:IsA("BasePart") then table.insert(parts, c) end
                for _, d in ipairs(c:GetDescendants()) do
                    if d:IsA("BasePart") then table.insert(parts, d) end
                end
                for _, bp in ipairs(parts) do
                    pcall(function()
                        bp.Anchored = true
                        bp.CFrame = base:ToObjectSpace(bp.CFrame)
                        local h = bp.Size / 2
                        local a, b = bp.Position - h, bp.Position + h
                        lo = lo and Vector3.new(math.min(lo.X, a.X), math.min(lo.Y, a.Y), math.min(lo.Z, a.Z)) or a
                        hi = hi and Vector3.new(math.max(hi.X, b.X), math.max(hi.Y, b.Y), math.max(hi.Z, b.Z)) or b
                    end)
                end
            end
        end
        if not (lo and hi) then box:Destroy() return end
        local center = (lo + hi) / 2
        local sz = hi - lo
        local ext = math.max(sz.X, sz.Y, sz.Z, 0.5)
        cam.CFrame = CFrame.lookAt(center + Vector3.new(0, ext * 0.15, -ext * 2.1), center)
    end

    function X.rebuildRows()
        if not X.panel.Visible then return end
        for _, c in ipairs(X.rows:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() end
        end
        for i, it in ipairs(X.nativeList()) do
            local row = makeRow(X.rows, 50, i)
            local t = label(row, tostring(it.title), 10, C.text)
            t.Position = UDim2.new(0, 54, 0, 5)
            t.Size = UDim2.new(1, -196, 0, 18)
            t.TextTruncate = Enum.TextTruncate.AtEnd
            local s = label(row, tostring(it.sub), 8, C.sub)
            s.Position = UDim2.new(0, 54, 0, 24)
            s.Size = UDim2.new(1, -196, 0, 14)
            pcall(X.thumb, row, it)
            local kInst = it.inst and X.instKey(it.inst)
            local isRemoved = (it.inst ~= nil and X.removed[it.inst] ~= nil)
                or (kInst and X.removedKeys[kInst] == true)
            local isHid = (it.key and X.hideBody[it.key])
                or (it.inst and X.hiddenKeys[kInst or ""] == true)
                or (it.inst and X.hidden[it.inst])
                or false
            local hb = button(row, isHid and "TAMPIL" or "SEMBUNYI", isHid and C.accent or C.panel2,
                UDim2.new(1, it.remove and -140 or -72, 0.5, -15), UDim2.new(0, 64, 0, 30))
            hb.TextSize = 8
            hb.Visible = not isRemoved
            hb.MouseButton1Click:Connect(function()
                if it.key then
                    X.hideBody[it.key] = (not X.hideBody[it.key]) or nil
                else
                    local nowOn = not (X.hiddenKeys[X.instKey(it.inst) or ""] or X.hidden[it.inst])
                    X.setHiddenInst(it.inst, nowOn)
                end
                X.nativeApply()
            end)
            if it.remove then
                local k0 = it.inst and X.instKey(it.inst)
                local isRem = isRemoved or (k0 and X.removedKeys[k0])
                local rb = button(row, isRem and "PULIHKAN" or "LEPAS", isRem and C.on or C.orange,
                    UDim2.new(1, isRem and -72 or -70, 0.5, -15), UDim2.new(0, isRem and 64 or 64, 0, 30))
                rb.TextSize = 8
                rb.MouseButton1Click:Connect(function()
                    local inst = it.inst
                    local k = X.instKey(inst)
                    if X.removed[inst] or (k and X.removedKeys[k]) then
                        -- PULIHKAN
                        if k then X.removedKeys[k] = nil end
                        X.removed[inst] = nil
                        X.setHiddenInst(inst, false)
                        local char = UTIL.char()
                        if inst and char and not inst.Parent then
                            pcall(function() inst.Parent = char end)
                        end
                        -- minta deskripsi pasang ulang item bawaan
                        D.dirty = true
                    else
                        local par = inst and inst.Parent
                        if k then
                            X.removedKeys[k] = true
                            X.hiddenKeys[k] = nil
                            X.detached[k] = inst
                        end
                        if inst then
                            X.removed[inst] = par or UTIL.char()
                            X.hidden[inst] = nil
                            pcall(function() inst.Parent = nil end)
                        end
                    end
                    X.nativeApply()
                end)
            end
        end
    end

    function X.nativeApply()
        task.spawn(function()
            pcall(X.hideStep)
            pcall(X.enforceBanned)
            if D.dirty then pcall(function() flushDesc() end) end
            X.rebuildRows()
            X.pvSchedule(0.2)
            -- auto-save status SEMBUNYI / LEPAS / hideBody
            pcall(X.queueSave)
        end)
    end

    function X.restoreNative()
        X.hideBody = {}
        for inst in pairs(X.hidden) do X.hidden[inst] = nil end
        for k in pairs(X.hiddenKeys) do X.hiddenKeys[k] = nil end
        for k in pairs(X.removedKeys) do X.removedKeys[k] = nil end
        local char = UTIL.char()
        for inst, par in pairs(X.removed) do
            X.removed[inst] = nil
            local p = (par and par.Parent) and par or char
            if p then pcall(function() inst.Parent = p end) end
        end
        for k, inst in pairs(X.detached) do
            X.detached[k] = nil
            if inst and char and not inst.Parent then
                pcall(function() inst.Parent = char end)
            end
        end
        D.dirty = true
    end

    X.allBtn.MouseButton1Click:Connect(function()
        X.restoreNative()
        X.nativeApply()
    end)
    X.rBtn.MouseButton1Click:Connect(function()
        X.rebuildRows()
        X.pvSchedule(0.05)
    end)
    X.panel:GetPropertyChangedSignal("Visible"):Connect(function()
        if X.panel.Visible then
            X.rebuildRows()
            X.pvSchedule(0.15)
        else
            local pv = X.vp:FindFirstChild("PV")
            if pv then pv:Destroy() end
        end
    end)
    track(Player.CharacterAdded:Connect(function()
        task.wait(2)
        if X.panel.Visible then
            X.rebuildRows()
            X.pvSchedule(0.1)
        end
    end))

    sBack.MouseButton1Click:Connect(function() X.panel.Visible = false end)
    X.bawBtn.MouseButton1Click:Connect(function()
        A.Visible = false
        X.panel.Visible = true
    end)
end

-- preview avatar (ViewportFrame) - MODEL 3D REAL-TIME, mode AUTO / R6 / R15  (lib: Preview + Rig)
--  * AUTO   : salinan persis karakter yang tampil (pose ikut gerakanmu: idle, jalan, emote)
--  * R6/R15 : model dibangun dari deskripsi avatar untuk rig pilihan (seperti tombol R6/R15 di Avatar Editor)
--  * item baru / dilepas / berubah langsung muncul (dipantau otomatis)
UTIL.slice()
W.dark, W.blue = Color3.fromRGB(14, 16, 24), Color3.fromRGB(70, 110, 200)
function W.paintRig(m)
    for nm, b in pairs(W.rigBtns) do
        b.BackgroundColor3 = (nm == m) and W.blue or W.dark
    end
end
W.paintRig(UTIL.catRig or "AUTO")

function W.pv() -- objek preview dibuat saat pertama dibutuhkan (lib baru dimuat saat jendela katalog dibuka)
    if W.pvObj then return W.pvObj end
    local Preview = UTIL.Lib.try("Preview")
    if not Preview then return nil end
    W.pvObj = Preview.new({
        vp = W.vp, cam = W.cam,
        getChar = function() return UTIL.char() end,
        getSource = function() return UTIL.cloneModel and UTIL.cloneModel() end,
        isVisible = function() return W.root ~= nil and W.root.Visible end,
        track = track,
        mode = UTIL.catRig or "AUTO",
        hz = tonumber(PERF_CONFIG.PreviewHz) or 24,
        watch = math.max(0.25, tonumber(PERF_CONFIG.LiveWatch) or 0.25),
        debounce = tonumber(PERF_CONFIG.LiveWatch) or 0.25,
        delay = tonumber(PERF_CONFIG.PreviewDelay) or 0.12,
        onMode = function(m) W.paintRig(m) end,
    })
    W.pvObj:start()
    W.paintRig(W.pvObj:getMode())
    return W.pvObj
end

-- Simpan deskripsi avatar ASLI (sebelum force R6/R15) supaya bisa dikembalikan persis.
UTIL._forceOrig = UTIL._forceOrig or nil -- { desc = HumanoidDescription, rig = "R6"|"R15", cf = CFrame }

local function saveForceOriginal(char, hum, RigLib)
    if UTIL._forceOrig then return end -- sudah tersimpan
    -- prioritaskan deskripsi AKUN (avatar Roblox asli), bukan yang sudah dimodifikasi katalog
    local d
    pcall(function()
        d = Players:GetHumanoidDescriptionFromUserId(Player.UserId)
    end)
    if not d then d = RigLib.describe(char) end
    if not d then return end
    local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char.PrimaryPart
    -- rig asli dari setting akun: coba deteksi dari deskripsi / karakter saat ini
    local rig = RigLib.rigOf(char) or "R15"
    UTIL._forceOrig = {
        desc = d:Clone(),
        rig = rig,
        cf = hrp and hrp.CFrame or nil,
        displayName = hum.DisplayName,
    }
end

-- Driver animasi R6/R15 sederhana (walk/run/jump/fall/idle) — dipakai setelah force karakter
-- karena Animate LocalScript sering tidak jalan di model yang dibuat client-side.
local function startRigAnimDriver(model, rig)
    local hum = model and model:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    -- hentikan driver lama
    if UTIL._rigAnimStop then pcall(UTIL._rigAnimStop) UTIL._rigAnimStop = nil end

    local an = hum:FindFirstChildOfClass("Animator")
    if not an then
        an = Instance.new("Animator")
        an.Parent = hum
    end
    -- ID animasi default Roblox
    local IDS = (rig == "R6") and {
        idle = "rbxassetid://180435571",
        walk = "rbxassetid://180426354",
        run  = "rbxassetid://180426354",
        jump = "rbxassetid://125750702",
        fall = "rbxassetid://180436148",
        climb= "rbxassetid://180436334",
    } or {
        idle = "rbxassetid://507766388",
        walk = "rbxassetid://507777826",
        run  = "rbxassetid://507767714",
        jump = "rbxassetid://507765000",
        fall = "rbxassetid://507767968",
        climb= "rbxassetid://507765644",
    }
    local tracks = {}
    for name, id in pairs(IDS) do
        local a = Instance.new("Animation")
        a.AnimationId = id
        local ok, tr = pcall(function() return an:LoadAnimation(a) end)
        if ok and tr then
            tr.Looped = (name == "idle" or name == "walk" or name == "run" or name == "climb")
            tracks[name] = tr
        end
    end
    local current
    local function play(name, fade)
        local tr = tracks[name]
        if not tr then return end
        if current == tr and tr.IsPlaying then return end
        if current and current ~= tr then pcall(function() current:Stop(fade or 0.15) end) end
        current = tr
        pcall(function() tr:Play(fade or 0.15) end)
    end
    if tracks.idle then play("idle", 0) end

    local conns = {}
    local function stopAll()
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        for _, tr in pairs(tracks) do pcall(function() tr:Stop(0) end) end
        if UTIL._rigAnimStop == stopAll then UTIL._rigAnimStop = nil end
    end
    UTIL._rigAnimStop = stopAll

    conns[#conns + 1] = hum.Running:Connect(function(speed)
        if not model.Parent then stopAll() return end
        if hum.FloorMaterial == Enum.Material.Air then return end
        if speed > 16 then play("run", 0.2)
        elseif speed > 0.5 then play("walk", 0.2)
        else play("idle", 0.25) end
    end)
    conns[#conns + 1] = hum.StateChanged:Connect(function(_, new)
        if not model.Parent then stopAll() return end
        if new == Enum.HumanoidStateType.Jumping then play("jump", 0.1)
        elseif new == Enum.HumanoidStateType.Freefall then play("fall", 0.15)
        elseif new == Enum.HumanoidStateType.Climbing then play("climb", 0.15)
        elseif new == Enum.HumanoidStateType.Landed or new == Enum.HumanoidStateType.Running then
            local sp = hum.MoveDirection.Magnitude * (hum.WalkSpeed or 16)
            if sp > 16 then play("run", 0.15)
            elseif sp > 0.5 then play("walk", 0.15)
            else play("idle", 0.2) end
        end
    end)
    conns[#conns + 1] = model.AncestryChanged:Connect(function(_, parent)
        if not parent then stopAll() end
    end)
    return stopAll
end

-- Pastikan folder Animate ada & aktif + driver animasi jalan/loncat/lari
local function ensureAnimate(model, rig)
    local hum = model and model:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local animate = model:FindFirstChild("Animate")
    if not animate then
        local src
        pcall(function()
            local scs = game:GetService("StarterPlayer"):FindFirstChild("StarterCharacterScripts")
            src = scs and scs:FindFirstChild("Animate")
        end)
        if src then
            pcall(function()
                animate = src:Clone()
                animate.Parent = model
            end)
        end
    end
    if animate then
        -- Animate bawaan sering tidak jalan di model client → nonaktifkan, pakai driver kita
        pcall(function() animate.Disabled = true end)
    end
    local an = hum:FindFirstChildOfClass("Animator")
    if not an then
        pcall(function()
            an = Instance.new("Animator")
            an.Parent = hum
        end)
    end
    -- driver custom (walk/run/jump/fall/idle)
    startRigAnimDriver(model, rig)
    if AK and AK.refreshAnimations then
        -- jangan biarkan AK menimpa driver; cukup stop track lama
        pcall(function()
            local tracks = an and an:GetPlayingAnimationTracks()
            -- driver sudah handle
        end)
    end
end

-- Ganti karakter ke model baru dari deskripsi + rig
local function swapToModel(newModel, oldChar, hum, nh)
    local hrp = oldChar:FindFirstChild("HumanoidRootPart") or oldChar:FindFirstChild("Torso") or oldChar.PrimaryPart
    local nhrp = newModel:FindFirstChild("HumanoidRootPart") or newModel:FindFirstChild("Torso") or newModel.PrimaryPart
    if hrp and nhrp then pcall(function() nhrp.CFrame = hrp.CFrame end) end
    newModel.Name = oldChar.Name
    if nh then
        pcall(function() nh.DisplayName = hum.DisplayName end)
        pcall(function() nh.DisplayDistanceType = hum.DisplayDistanceType end)
        pcall(function() nh.WalkSpeed = hum.WalkSpeed end)
        pcall(function() nh.JumpPower = hum.JumpPower end)
        pcall(function() nh.JumpHeight = hum.JumpHeight end)
    end
    for _, t in ipairs(oldChar:GetChildren()) do
        if t:IsA("Tool") then pcall(function() t.Parent = newModel end) end
    end
    newModel.Parent = workspace
    Player.Character = newModel
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam and nh then cam.CameraSubject = nh end
    end)
    task.defer(function()
        pcall(function() if oldChar and oldChar.Parent then oldChar:Destroy() end end)
    end)
end

function W.forceCharacterRig(rig, forceRebuild) -- hanya dipanggil dari tombol R6/R15 buatan pengguna (tidak ada pemaksaan otomatis lagi sejak PATCH v15)
    if rig ~= "R6" and rig ~= "R15" then return false, "rig tidak valid" end
    local char = UTIL.char()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (char and hum) then return false, "karakter belum siap" end
    local RigLib = UTIL.Lib and UTIL.Lib.try and UTIL.Lib.try("Rig")
    if not RigLib then return false, "lib Rig tidak tersedia" end

    -- simpan avatar akun SEBELUM force pertama kali
    saveForceOriginal(char, hum, RigLib)
    if not forceRebuild then UTIL._forceWantedRig = rig end -- diingat untuk respawn (hanya untuk pilihan manual pengguna)

    local current = RigLib.rigOf(char)

    -- Sumber deskripsi: SELALU dari avatar akun (bukan karakter yang sudah di-adapt R6),
    -- supaya R15 tidak jadi "aneh" setelah dari R6.
    local baseDesc
    if UTIL._forceOrig and UTIL._forceOrig.desc then
        baseDesc = UTIL._forceOrig.desc:Clone()
    else
        pcall(function() baseDesc = Players:GetHumanoidDescriptionFromUserId(Player.UserId) end)
        if not baseDesc then baseDesc = RigLib.describe(char) end
    end
    if not baseDesc then return false, "gagal baca deskripsi akun" end

    -- Kalau target = rig akun asli dan sudah sama, cukup pastikan animasi + re-apply katalog
    local origRig = (UTIL._forceOrig and UTIL._forceOrig.rig) or current
    if current == rig and rig == origRig and not UTIL._forceDirty and not forceRebuild then
        ensureAnimate(char, rig)
        task.delay(0.2, function()
            pcall(function()
                if D and D.dirty ~= nil then D.dirty = true end
                if onChanged then onChanged(true) end
            end)
        end)
        return true, "sudah " .. rig
    end

    local adapted = RigLib.adapt(baseDesc, rig)
    local enumRig = (rig == "R6") and Enum.HumanoidRigType.R6 or Enum.HumanoidRigType.R15

    local newModel
    local okBuild, errBuild = pcall(function()
        if Players.CreateHumanoidModelFromDescriptionAsync then
            newModel = Players:CreateHumanoidModelFromDescriptionAsync(adapted, enumRig)
        else
            newModel = Players:CreateHumanoidModelFromDescription(adapted, enumRig)
        end
    end)
    pcall(function() adapted:Destroy() end)
    pcall(function() baseDesc:Destroy() end)
    if not (okBuild and newModel) then
        return false, "gagal bangun model " .. rig .. ": " .. tostring(errBuild)
    end

    local nh = newModel:FindFirstChildOfClass("Humanoid")
    swapToModel(newModel, char, hum, nh)
    task.wait(0.15)

    if rig == "R6" then
        ensureAnimate(newModel, "R6") -- driver custom R6
    else
        -- R15: pakai Animate bawaan, jangan pakai driver R6
        if UTIL._rigAnimStop then pcall(UTIL._rigAnimStop) UTIL._rigAnimStop = nil end
        local animate = newModel:FindFirstChild("Animate")
        if animate then pcall(function() animate.Disabled = false end) end
        if AK and AK.refreshAnimations and nh then
            pcall(function() AK.refreshAnimations(newModel, nh) end)
        end
    end

    UTIL._forceDirty = false
    -- pasang ulang item katalog di atas avatar akun
    task.delay(0.45, function()
        pcall(function()
            if D and D.dirty ~= nil then D.dirty = true end
            if onChanged then onChanged(true) end
        end)
    end)
    return true, "karakter diganti ke " .. rig
end

-- Kembalikan karakter ke avatar ASLI akun Roblox (sebelum force R6/R15)
function W.restoreOriginalCharacter()
    local fo = UTIL._forceOrig
    local char = UTIL.char()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (char and hum) then return false, "karakter belum siap" end

    -- hentikan driver animasi force
    if UTIL._rigAnimStop then pcall(UTIL._rigAnimStop) UTIL._rigAnimStop = nil end
    UTIL._forceWantedRig = nil -- tidak force lagi setelah restore / AUTO

    -- ambil deskripsi akun terbaru (lebih akurat dari backup)
    local desc
    pcall(function() desc = Players:GetHumanoidDescriptionFromUserId(Player.UserId) end)
    if not desc and fo and fo.desc then desc = fo.desc:Clone() end
    if not desc then
        -- last resort: respawn karakter
        pcall(function() Player:LoadCharacter() end)
        UTIL._forceOrig = nil
        return true, "respawn (LoadCharacter)"
    end

    local rig = (fo and fo.rig) or "R15"
    -- deteksi rig dari humanoid description scale / coba R15 dulu
    local enumRig = (rig == "R6") and Enum.HumanoidRigType.R6 or Enum.HumanoidRigType.R15
    local newModel
    local okBuild, errBuild = pcall(function()
        if Players.CreateHumanoidModelFromDescriptionAsync then
            newModel = Players:CreateHumanoidModelFromDescriptionAsync(desc, enumRig)
        else
            newModel = Players:CreateHumanoidModelFromDescription(desc, enumRig)
        end
    end)
    -- kalau gagal dengan rig backup, coba R15
    if not (okBuild and newModel) and enumRig ~= Enum.HumanoidRigType.R15 then
        okBuild, errBuild = pcall(function()
            if Players.CreateHumanoidModelFromDescriptionAsync then
                newModel = Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
            else
                newModel = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
            end
        end)
        rig = "R15"
    end
    pcall(function() desc:Destroy() end)
    if not (okBuild and newModel) then
        pcall(function() Player:LoadCharacter() end)
        UTIL._forceOrig = nil
        return true, "respawn fallback"
    end
    local nh = newModel:FindFirstChildOfClass("Humanoid")
    if nh and fo and fo.displayName then pcall(function() nh.DisplayName = fo.displayName end) end
    swapToModel(newModel, char, hum, nh)
    task.wait(0.2)
    -- biarkan Animate bawaan jalan (karakter dari deskripsi akun biasanya punya Animate yang valid)
    local animate = newModel:FindFirstChild("Animate")
    if animate then pcall(function() animate.Disabled = false end) end
    if AK and AK.refreshAnimations and nh then
        pcall(function() AK.refreshAnimations(newModel, nh) end)
    end
    UTIL._forceOrig = nil
    task.delay(0.5, function()
        pcall(function()
            if D and D.dirty ~= nil then D.dirty = true end
            if onChanged then onChanged(true) end
        end)
    end)
    return true, "avatar akun dipulihkan (" .. tostring(rig) .. ")"
end

function W.setRig(m)
    local p = W.pv()
    if not p then return end
    p:setMode(m)
    UTIL.catRig = (m == "R6" or m == "R15") and m or nil
    UTIL.saveCatScale()

    if m == "AUTO" then
        -- AUTO = kembalikan karakter ke avatar asli (jika pernah di-force)
        if UTIL._forceOrig then
            setStatus("Memulihkan avatar asli…", C.orange or C.sub)
            task.spawn(function()
                local ok, msg = W.restoreOriginalCharacter()
                if ok then
                    setStatus("Avatar asli dipulihkan · preview AUTO real-time", C.on or Color3.fromRGB(120, 220, 140))
                    pcall(function() W.paintRig("AUTO") end)
                    task.delay(0.25, function() schedulePreview(0.05) end)
                else
                    setStatus("AUTO (restore gagal: " .. tostring(msg) .. ")", C.sub)
                end
            end)
        else
            setStatus("Model preview: AUTO (real-time ikut karakter)", C.sub)
        end
        return
    end

    -- R6 / R15: ganti preview + karakter asli
    setStatus("Mengganti karakter ke " .. m .. "…", C.orange or C.sub)
    task.spawn(function()
        local ok, msg = W.forceCharacterRig(m)
        if ok then
            setStatus("Karakter: " .. m .. " · animasi diaktifkan", C.on or Color3.fromRGB(120, 220, 140))
            pcall(function()
                p:setMode("AUTO") -- preview ikut gerakan real-time
                UTIL.catRig = m
                W.paintRig(m)
            end)
            task.delay(0.25, function() schedulePreview(0.05) end)
        else
            setStatus("Preview " .. m .. " (force gagal: " .. tostring(msg) .. ")", C.sub)
        end
    end)
end

local function schedulePreview(delay)
    if W.root and not W.root.Visible then return end
    local p = W.pv()
    if p then p:refresh(delay) end
end

-- tombol di atas preview: fokus wajah & reset tampilan
W.faceBtn.MouseButton1Click:Connect(function()
    local p = W.pv()
    if not p then return end
    p:setFace(not p.faceFocus)
    W.faceBtn.BackgroundColor3 = p.faceFocus and W.blue or W.dark
end)
W.resetBtn.MouseButton1Click:Connect(function()
    local p = W.pv()
    if not p then return end
    p:resetView()
    W.faceBtn.BackgroundColor3 = W.dark
    p:refresh(0.02)
end)

-- FAVORIT
local FAV_FILE = "INORHub/INORHub_favorites.json"
local FAVS = { list = {}, set = {} } -- list = baris item (terbaru di depan), set = kunci cepat

local function favKey(rw) return ((rw.itemType == "Bundle") and "B" or "A") .. tostring(rw.id) end

pcall(function()
    if isfile and readfile and isfile(FAV_FILE) then
        local d = HttpService:JSONDecode(readfile(FAV_FILE))
        if type(d) == "table" then
            for _, f in ipairs(d) do
                if type(f) == "table" and tonumber(f.id) then
                    local row = {
                        id = tonumber(f.id), itemType = (f.itemType == "Bundle") and "Bundle" or "Asset",
                        name = (type(f.name) == "string" and f.name ~= "") and f.name or ("Item " .. tonumber(f.id)),
                        typeId = tonumber(f.typeId), price = tonumber(f.price), offsale = (f.offsale == true) or nil,
                    }
                    if not FAVS.set[favKey(row)] then
                        table.insert(FAVS.list, row)
                        FAVS.set[favKey(row)] = true
                    end
                end
            end
        end
    end
end)

UTIL.slice()
local function saveFavs()
    pcall(function()
        if writefile then writefile(FAV_FILE, HttpService:JSONEncode(FAVS.list)) end
    end)
end

local function paintHeart(btn, on)
    btn.TextColor3 = on and Color3.fromRGB(255, 80, 120) or Color3.fromRGB(235, 235, 245)
    btn.BackgroundTransparency = on and 0.2 or 0.5
end

local function refreshHearts()
    for _, cont in ipairs({ W.grid, W.strip }) do
        for _, c in ipairs(cont:GetChildren()) do
            local k = c:GetAttribute("FavKey")
            local h = k and c:FindFirstChild("Fav")
            if h then paintHeart(h, FAVS.set[k] == true) end
        end
    end
end

local function toggleFav(rw)
    local key = favKey(rw)
    if FAVS.set[key] then
        FAVS.set[key] = nil
        for i, f in ipairs(FAVS.list) do
            if favKey(f) == key then table.remove(FAVS.list, i) break end
        end
        setStatus("Dihapus dari favorit", C.sub)
        if CATS[Q.cat].favorites then -- sedang melihat FAVORIT: kartunya ikut hilang
            for _, c in ipairs(W.grid:GetChildren()) do
                if c:GetAttribute("FavKey") == key then c:Destroy() end
            end
            W.cards[rw.id] = nil
        end
    else
        FAVS.set[key] = true
        table.insert(FAVS.list, 1, {
            id = rw.id, itemType = (rw.itemType == "Bundle") and "Bundle" or "Asset",
            name = rw.name or ("Item " .. rw.id), typeId = rw.typeId, price = rw.price, offsale = rw.offsale,
        })
        if #FAVS.list > 300 then -- batas 300 favorit: yang paling lama dibuang
            local old = table.remove(FAVS.list)
            FAVS.set[favKey(old)] = nil
        end
        setStatus("Ditambahkan ke favorit ♥", C.on)
    end
    saveFavs()
    refreshHearts()
end

UTIL.slice()
local function rebuildStrip()
    for _, c in ipairs(W.strip:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    for i, it in ipairs(worn) do
        local b = new("TextButton", {
            Size = UDim2.new(0, 42, 0, 42), Text = "", AutoButtonColor = false,
            BackgroundColor3 = C.panel2, BorderSizePixel = 0, LayoutOrder = i,
        }, W.strip)
        round(b, 8)
        new("ImageLabel", {
            Size = UDim2.new(1, -4, 1, -4), Position = UDim2.new(0, 2, 0, 2), BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Fit, Image = thumbImg(it.id),
        }, b)
        local sel = (it == selected)
        local st = outline(b, sel and C.accent or Color3.new(1, 1, 1), sel and 0 or 0.85)
        st.Thickness = sel and 2.5 or 1
        local frw = { id = it.id, itemType = "Asset", name = it.name, typeId = it.typeId }
        local fkey = favKey(frw)
        b:SetAttribute("FavKey", fkey)
        local fh = new("TextButton", {
            Name = "Fav", Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(1, -17, 0, 1),
            BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Text = "♥", TextSize = 10,
            Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 3,
        }, b)
        round(fh, 8)
        paintHeart(fh, FAVS.set[fkey] == true)
        tapGuard(fh, function() toggleFav(frw) end)
        tapGuard(b, function()
            selected = (selected == it) and nil or it
            rebuildStrip()
            refreshAdj()
        end)
    end
end

UTIL.slice()
local function rebuildWorn()
    for _, c in ipairs(wornList:GetChildren()) do
        if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end
    end
    gWorn.title.Text = ("DIPAKAI (%d)"):format(#worn)
    if #worn == 0 then
        local e = label(wornList, "Belum ada item. Buka katalog lalu tap item untuk mencoba.", 10, C.sub)
        e.Size = UDim2.new(1, 0, 0, 30)
        e.TextWrapped = true
        e.TextYAlignment = Enum.TextYAlignment.Top
        return
    end
    for i, it in ipairs(worn) do
        local r = makeRow(wornList, 52, i)
        local t = new("ImageLabel", {
            Size = UDim2.new(0, 44, 0, 44), Position = UDim2.new(0, 6, 0.5, -22), BackgroundColor3 = C.panel2,
            BorderSizePixel = 0, ScaleType = Enum.ScaleType.Fit, Image = thumbImg(it.id),
        }, r)
        round(t, 8)
        local sgKey = (it.kind == "prop") and it.prop or nil
        local isBody = sgKey ~= nil and X.SGK[sgKey] == true
        local btnW = (it.kind == "acc" or isBody) and 112 or 58
        local nm = label(r, it.name, 11, C.text)
        nm.Position = UDim2.new(0, 56, 0, 7)
        nm.Size = UDim2.new(1, -(56 + btnW + 6), 0, 16)
        nm.TextTruncate = Enum.TextTruncate.AtEnd
        local sb = label(r, it.label .. (it.kind == "descacc" and " · ikut bentuk badan" or ""), 9, C.sub)
        sb.Position = UDim2.new(0, 56, 0, 26)
        sb.Size = UDim2.new(1, -(56 + btnW + 6), 0, 14)
        sb.TextTruncate = Enum.TextTruncate.AtEnd
        local rm = button(r, "LEPAS", C.accent2, UDim2.new(1, -58, 0.5, -14), UDim2.new(0, 52, 0, 28))
        rm.TextSize = 10
        rm.MouseButton1Click:Connect(function()
            unwear(it)
            X.afterRemove()
            onChanged()
            if D.dirty then task.spawn(flushDesc) end
        end)
        if it.kind == "acc" then
            local ad = button(r, "ATUR", C.accent, UDim2.new(1, -114, 0.5, -14), UDim2.new(0, 52, 0, 28))
            ad.TextSize = 10
            ad.MouseButton1Click:Connect(function()
                selected = it
                W.openAdjust = true
                W.want = true
                W.syncOpen()
            end)
        end
        if isBody then
            local sc = button(r, "SKALA", C.accent, UDim2.new(1, -114, 0.5, -14), UDim2.new(0, 52, 0, 28))
            sc.TextSize = 10
            sc.MouseButton1Click:Connect(function()
                X.scSel = sgKey
                if X.scRefresh then X.scRefresh() end
            end)
        end
    end
end

UTIL.slice()
local function setBadge(card, on)
    local b = card:FindFirstChild("Badge")
    if on then
        if not b then
            b = new("Frame", {
                Name = "Badge", Size = UDim2.new(0, 22, 0, 22), Position = UDim2.new(1, -28, 0, 6),
                BackgroundColor3 = Color3.fromRGB(46, 196, 110), BorderSizePixel = 0,
            }, card)
            round(b, 11)
            UTIL.drawCheck(b, 22, 2.5, Color3.new(1, 1, 1))
        end
    elseif b then
        b:Destroy()
    end
end

local function refreshBadges()
    for id, card in pairs(W.cards) do
        if card.Parent then setBadge(card, findWorn(id) ~= nil) end
    end
end

local _onChTok, _onChPend = 0, false
onChanged = function(immediate)
    if UTIL.share then UTIL.share.dirty = true end
    X.queueSave()
    local function bumpInspect()
        -- pastikan daftar item di menu native Roblox ikut diperbarui saat baju/aksesoris berubah
        pcall(function()
            local IS = UTIL.Lib and UTIL.Lib.cache and UTIL.Lib.cache.InspectSync
            if IS and IS.active and IS.refresh then IS.refresh() end
        end)
    end
    if immediate then
        _onChTok += 1
        _onChPend = false
        rebuildStrip()
        rebuildWorn()
        refreshAdj()
        refreshBadges()
        schedulePreview()
        bumpInspect()
        return
    end
    if _onChPend then return end
    _onChPend = true
    _onChTok += 1
    local my = _onChTok
    local deb = tonumber(PERF_CONFIG.OnChangedDebounce) or 0.18
    task.delay(deb, function()
        if my ~= _onChTok then return end
        _onChPend = false
        rebuildStrip()
        rebuildWorn()
        refreshAdj()
        refreshBadges()
        schedulePreview()
        bumpInspect()
    end)
end

-- ===== ISI BUNDLE (SEE ITEMS) =====
-- Ketuk kartu bundle -> jendela daftar isi bundle. Tiap bagian (badan, lengan, kaki, kepala, wajah, aksesori)
-- bisa dipakai / dilepas SATU-SATU. Tombol PAKAI SEMUA = cara lama (seluruh bundle sekaligus).
UTIL.slice()
X.bpCache, X.bpTok = {}, 0

function X.bundlePieces(rw)
    local cached = X.bpCache[rw.id]
    if cached then return cached end
    local B = X.BK().collect(rw.id, X.PROP_TYPE, rw.name, X.charRig(), { idsFirst = true })
    local bname, assets = B.name, B.assets
    local infos = {}
    if AES and #assets > 0 then
        local idList = {}
        for _, a in ipairs(assets) do idList[#idList + 1] = a.id end
        local okB, res = pcall(function() return AES:GetBatchItemDetails(idList, Enum.AvatarItemType.Asset) end)
        if okB and type(res) == "table" then
            for _, d in ipairs(res) do
                local i = tonumber(d.Id)
                if i then infos[i] = { name = d.Name, typeId = typeIdOf(d.AssetType) } end
            end
        end
    end
    local list = {}
    for _, a in ipairs(assets) do
        local info = infos[a.id]
        if not (info and info.typeId and TYPES[info.typeId]) then info = getInfo(a.id) end
        if not (info and info.typeId and TYPES[info.typeId]) and a.hint and TYPES[a.hint] then
            info = { name = bname .. " - " .. TYPES[a.hint][2], typeId = a.hint }
        end
        if info and info.typeId and TYPES[info.typeId] then
            list[#list + 1] = { id = a.id, name = info.name or ("Item " .. a.id), typeId = info.typeId }
        end
    end
    local out = { name = bname, list = list, note = X.BK().note(B) }
    if #list > 0 then X.bpCache[rw.id] = out end
    return out
end

function X.bpRefresh()
    local bp = X.bp
    if not bp then return end
    for _, c in ipairs(bp.grid:GetChildren()) do
        if c:IsA("TextButton") then
            local pid = c:GetAttribute("PieceId")
            if pid then setBadge(c, findWorn(pid) ~= nil) end
        end
    end
    if bp.rw then
        bp.all.Text = X.bundles[bp.rw.id] and "LEPAS SEMUA" or "PAKAI SEMUA"
    end
end

function X.bpClose()
    X.bpTok += 1
    if X.bp then X.bp.back.Visible = false end
end

function X.bpToggle(p)
    if X.pieceBusy or trying then return end
    local have = findWorn(p.id)
    if have then
        unwear(have)
        X.afterRemove()
        onChanged()
        if D.dirty then task.spawn(flushDesc) end
        X.bpRefresh()
        setStatus("Dilepas: " .. tostring(p.name), C.sub)
        return
    end
    X.pieceBusy = true
    setStatus("Memasang...", C.sub)
    task.spawn(function()
        local ok, okW, why = pcall(function()
            local a, b = wearAsset(p.id, { name = p.name, typeId = p.typeId })
            if a then flushDesc() end
            return a, b
        end)
        X.pieceBusy = false
        if ok and okW then
            setStatus("Dipakai: " .. tostring(p.name), C.on)
        else
            setStatus(tostring(ok and why or okW or "Gagal memasang bagian ini"), C.accent2)
        end
        onChanged()
        X.bpRefresh()
    end)
end

function X.bpCell(p, order)
    local bp = X.bp
    local cell = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = order,
    }, bp.grid)
    cell:SetAttribute("PieceId", p.id)
    local im = new("Frame", {
        Name = "Tile", Size = UDim2.new(1, 0, 1, -34), BackgroundColor3 = W.TILE, BorderSizePixel = 0,
    }, cell)
    round(im, 10)
    new("ImageLabel", {
        Position = UDim2.new(0, 5, 0, 5), Size = UDim2.new(1, -10, 1, -10), BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Fit, Image = thumbImg(p.id, false),
    }, im)
    local nm = label(cell, tostring(p.name), 9, Color3.fromRGB(238, 242, 255))
    nm.Position = UDim2.new(0, 2, 1, -32)
    nm.Size = UDim2.new(1, -4, 0, 30)
    nm.TextWrapped = true
    nm.TextYAlignment = Enum.TextYAlignment.Top
    nm.TextTruncate = Enum.TextTruncate.AtEnd
    tapGuard(cell, function() X.bpToggle(p) end)
    return cell
end

function X.bpBuild()
    if X.bp then return X.bp end
    local bp = {}
    bp.back = new("TextButton", {
        Name = "INORHub_BundlePop", Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4, BorderSizePixel = 0,
        Visible = false, ZIndex = 30,
    }, W.rcard)
    round(bp.back, 18)
    bp.panel = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(460, 332),
        BackgroundColor3 = Color3.fromRGB(28, 32, 45), BorderSizePixel = 0, Active = true,
    }, bp.back)
    round(bp.panel, 16)
    outline(bp.panel, Color3.new(1, 1, 1), 0.88)
    bp.title = label(bp.panel, "Bundle", 15, C.text)
    bp.title.Position = UDim2.new(0, 14, 0, 8)
    bp.title.Size = UDim2.new(1, -60, 0, 26)
    bp.title.TextTruncate = Enum.TextTruncate.AtEnd
    bp.hint = label(bp.panel, "", 9, C.sub)
    bp.hint.Position = UDim2.new(0, 14, 0, 34)
    bp.hint.Size = UDim2.new(1, -28, 0, 14)
    local x = new("TextButton", {
        Text = "", AutoButtonColor = false, Position = UDim2.new(1, -40, 0, 6), Size = UDim2.fromOffset(30, 30),
        BackgroundColor3 = Color3.fromRGB(52, 58, 78), BorderSizePixel = 0,
    }, bp.panel)
    round(x, 15)
    UTIL.drawX(x, 30, 3, Color3.fromRGB(238, 242, 255))
    x.MouseButton1Click:Connect(X.bpClose)
    bp.back.MouseButton1Click:Connect(X.bpClose)
    bp.grid = new("ScrollingFrame", {
        Position = UDim2.new(0, 12, 0, 54), Size = UDim2.new(1, -24, 1, -54 - 52), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, bp.panel)
    new("UIGridLayout", {
        CellSize = UDim2.fromOffset(104, 128), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder,
    }, bp.grid)
    new("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 6) }, bp.grid)
    bp.all = button(bp.panel, "PAKAI SEMUA", W.DARK, UDim2.new(0, 12, 1, -44), UDim2.new(1, -24, 0, 34))
    bp.all.TextSize = 11
    bp.all.TextColor3 = Color3.fromRGB(238, 242, 255)
    bp.all.MouseButton1Click:Connect(function()
        if not bp.rw or trying then return end
        toggleRow(bp.rw) -- pakai seluruh bundle (ketuk lagi = lepas semua)
        task.spawn(function()
            local t0 = os.clock()
            repeat task.wait(0.2) until not trying or os.clock() - t0 > 30
            X.bpRefresh()
        end)
    end)
    X.bp = bp
    return bp
end

function X.openBundle(rw)
    local bp = X.bpBuild()
    X.bpTok += 1
    local my = X.bpTok
    bp.rw = rw
    bp.title.Text = tostring(rw.name or "Bundle")
    bp.hint.Text = "Memuat isi bundle..."
    for _, c in ipairs(bp.grid:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    bp.all.Text = X.bundles[rw.id] and "LEPAS SEMUA" or "PAKAI SEMUA"
    bp.back.Visible = true
    task.spawn(function()
        local ok, res = pcall(X.bundlePieces, rw)
        if my ~= X.bpTok then return end -- sudah ditutup / diganti bundle lain
        if not (ok and type(res) == "table" and #res.list > 0) then
            bp.hint.Text = "Isi bundle tidak terbaca atau tidak didukung"
            return
        end
        if not rw.name and res.name then bp.title.Text = tostring(res.name) end
        bp.hint.Text = "Ketuk satu bagian untuk memakai / melepas (centang = sedang dipakai)" .. (res.note or "")
        for i, p in ipairs(res.list) do X.bpCell(p, i) end
        X.bpRefresh()
    end)
end

-- grid katalog
UTIL.slice()
task.wait()
local function makeCard(rw, order)
    local isB = rw.itemType == "Bundle"
    -- kartu transparan: kotak gambar persegi di atas, nama + harga (ikon koin) di bawah
    local card = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
        BorderSizePixel = 0, LayoutOrder = order,
    }, W.grid)
    local im = new("Frame", {
        Name = "Tile", Size = UDim2.new(1, 0, 1, -42), BackgroundColor3 = W.TILE, BorderSizePixel = 0,
    }, card)
    round(im, 12)
    new("ImageLabel", {
        Position = UDim2.new(0, 6, 0, 6), Size = UDim2.new(1, -12, 1, -12), BackgroundTransparency = 1,
        ScaleType = Enum.ScaleType.Fit, Image = thumbImg(rw.id, isB),
    }, im)
    if rw.limited or (SOURCES[Q.src].limited and not CATS[Q.cat].favorites) then
        local lb = label(im, "LIMITED", 8, Color3.fromRGB(10, 30, 15), Enum.TextXAlignment.Center)
        lb.BackgroundTransparency = 0
        lb.BackgroundColor3 = Color3.fromRGB(74, 222, 128)
        lb.Position = UDim2.new(0, 6, 1, -20)
        lb.Size = UDim2.new(0, 46, 0, 14)
        round(lb, 4)
    end
    if isB then
        local bt = label(im, "BUNDLE", 8, Color3.fromRGB(235, 235, 245), Enum.TextXAlignment.Center)
        bt.BackgroundTransparency = 0
        bt.BackgroundColor3 = Color3.fromRGB(88, 92, 108)
        bt.Position = UDim2.new(1, -52, 0, 6)
        bt.Size = UDim2.new(0, 46, 0, 14)
        round(bt, 4)
    end
    local nm = label(card, rw.name or ("Item " .. rw.id), 9, Color3.fromRGB(238, 242, 255))
    nm.Position = UDim2.new(0, 3, 1, -39)
    nm.Size = UDim2.new(1, -6, 0, 24)
    nm.TextWrapped = true
    nm.TextYAlignment = Enum.TextYAlignment.Top
    nm.TextTruncate = Enum.TextTruncate.AtEnd
    local coin, ptxt, pcol = false, "", C.sub
    if rw.offsale then
        ptxt = "Tidak Dijual"
    elseif type(rw.price) == "number" then
        if rw.price == 0 then
            ptxt, pcol = "Gratis", Color3.fromRGB(110, 228, 150)
        else
            coin, ptxt, pcol = true, tostring(rw.price), Color3.fromRGB(238, 242, 255)
        end
    end
    local pr = new("Frame", {
        Position = UDim2.new(0, 3, 1, -16), Size = UDim2.new(1, -6, 0, 14), BackgroundTransparency = 1,
    }, card)
    local off = 0
    if coin then -- ikon koin Robux sederhana
        local c1 = new("Frame", {
            Position = UDim2.new(0, 0, 0.5, -6), Size = UDim2.fromOffset(12, 12),
            BackgroundColor3 = Color3.fromRGB(158, 166, 190), BorderSizePixel = 0,
        }, pr)
        round(c1, 6)
        local c2 = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(6, 6),
            BackgroundColor3 = Color3.fromRGB(33, 37, 51), BorderSizePixel = 0,
        }, c1)
        round(c2, 2)
        off = 16
    end
    local pl = label(pr, ptxt, 11, pcol)
    pl.Position = UDim2.new(0, off, 0, 0)
    pl.Size = UDim2.new(1, -off, 1, 0)
    pl.TextTruncate = Enum.TextTruncate.AtEnd
    if not isB then
        W.cards[rw.id] = card
        if findWorn(rw.id) then setBadge(card, true) end
    end
    local fkey = favKey(rw)
    card:SetAttribute("FavKey", fkey)
    local heart = new("TextButton", {
        Name = "Fav", Size = UDim2.new(0, 22, 0, 22), Position = UDim2.new(0, 6, 0, 6),
        BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Text = "♥", TextSize = 13,
        Font = Enum.Font.GothamBold, AutoButtonColor = false,
    }, card)
    round(heart, 11)
    paintHeart(heart, FAVS.set[fkey] == true)
    tapGuard(heart, function() toggleFav(rw) end)
    tapGuard(card, function()
        if isB then X.openBundle(rw) else toggleRow(rw) end -- bundle: buka isinya, pakai satu-satu
    end)
    return card
end

UTIL.slice()
local function clearGrid()
    for _, c in ipairs(W.grid:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    table.clear(W.cards)
    Q.count = 0
    W.grid.CanvasPosition = Vector2.zero
end

-- kartu dibuat bertahap (beberapa per frame) supaya tidak ada hentakan / lag saat hasil katalog muncul
local function addCards(rows, my)
    local chunk = math.max(1, math.floor(tonumber(PERF_CONFIG.CardChunk) or 5))
    for i, rw in ipairs(rows) do
        if my and Q.token ~= my then return false end -- pencarian baru sudah menggantikan: berhenti
        Q.count += 1
        makeCard(rw, Q.count)
        if i % chunk == 0 then task.wait() end
    end
    return my == nil or Q.token == my
end

-- ambil data katalog
local function enumItem(enum, name)
    local ok, e = pcall(function() return enum[name] end)
    if ok then return e end
end

local function curTypes()
    local c = CATS[Q.cat]
    local s = c.subs and c.subs[Q.sub]
    return (s and s.types) or c.types, c.bundle
end

UTIL.slice()
local function makeParams(kw)
    local src = SOURCES[Q.src]
    local p = CatalogSearchParams.new()
    p.SearchKeyword = kw
    local sortName = src.sort or "Bestselling"
    if kw ~= "" and sortName == "Bestselling" then sortName = "Relevance" end -- ada kata kunci: urut relevansi
    local so = enumItem(Enum.CatalogSortType, sortName)
    if so then pcall(function() p.SortType = so end) end
    if src.filter then
        local f = enumItem(Enum.CatalogCategoryFilter, src.filter)
        if f then pcall(function() p.CategoryFilter = f end) end
    end
    if src.creator then pcall(function() p.CreatorName = src.creator end) end
    if src.agg then
        local ag = enumItem(Enum.CatalogSortAggregation, src.agg)
        if ag then pcall(function() p.SortAggregation = ag end) end
    end
    if src.sales then
        local sf = enumItem(Enum.SalesTypeFilter, src.sales)
        if sf then pcall(function() p.SalesTypeFilter = sf end) end
    end
    pcall(function() p.IncludeOffSale = (kw ~= "") end)
    pcall(function() p.Limit = 30 end)
    local types, bundle = curTypes()
    if bundle then
        local list = {}
        for _, n in ipairs({ "BodyParts", "DynamicHead", "DynamicHeadAvatar" }) do
            local e = enumItem(Enum.BundleType, n)
            if e then table.insert(list, e) end
        end
        if #list > 0 then pcall(function() p.BundleTypes = list end) end
    elseif types then
        local list = {}
        for _, n in ipairs(types) do
            local e = enumItem(Enum.AvatarAssetType, n)
            if e then table.insert(list, e) end
        end
        if #list > 0 then pcall(function() p.AssetTypes = list end) end
    end -- kategori SEMUA: tanpa filter tipe
    return p
end

UTIL.slice()
local function enrichRows(rows)
    if not AES then return end
    local byId, aids, bids = {}, {}, {}
    for _, r in ipairs(rows) do
        byId[r.id] = r
        if r.itemType == "Bundle" then
            table.insert(bids, r.id)
        elseif not (r.name and r.typeId) then
            table.insert(aids, r.id)
        end
    end
    local function absorb(list)
        if type(list) ~= "table" then return end
        for _, d in ipairs(list) do
            local r = byId[tonumber(d.Id)]
            if r then
                r.name = d.Name or r.name
                r.typeId = typeIdOf(d.AssetType) or r.typeId
                r.price = d.Price or r.price
                if d.IsForSale == false or tostring(d.PriceStatus or ""):lower():find("off") then r.offsale = true end
            end
        end
    end
    if #aids > 0 then
        local ok, res = pcall(function() return AES:GetBatchItemDetails(aids, Enum.AvatarItemType.Asset) end)
        if ok then absorb(res) end
    end
    if #bids > 0 then
        local ok, res = pcall(function() return AES:GetBatchItemDetails(bids, Enum.AvatarItemType.Bundle) end)
        if ok then absorb(res) end
    end
end

UTIL.slice()
-- pencarian katalog lewat HTTP: seluruh logika URL / parsing ada di lib CatalogAPI (lib Http: cache + retry)
local function httpSearch(kw, cursor)
    local API = UTIL.Lib.try("CatalogAPI")
    if not API then return nil end
    local types, bundle = curTypes()
    return API.search({ src = SOURCES[Q.src], types = types, bundle = bundle, kw = kw, cursor = cursor })
end

UTIL.slice()
local function isEvergreenName(name)
    local nm = tostring(name or ""):lower()
    local keys = {
        "silly fun", "man face", "woman face", "super fun face", "chill face",
        "beautiful hair for beautiful people", "brown hair", "black hair",
        "blonde hair", "red hair", "pal hair", "purple hair",
        "roblox visor", "clockwork", "tix", "guest",
        "default", "blockhead", "noob",
        "bicycle helmet", "hard hat", "paper bag",
        "pizza face", "awesome face", "troll face",
        "shaggy", "bacon hair", "free UGC item",
    }
    for _, k in ipairs(keys) do
        if nm:find(k, 1, true) then return true end
    end
    return false
end
local function filterRows(rows)
    local types, bundle = curTypes()
    local src = SOURCES[Q.src]
    local viralMode = src and (src.agg ~= nil or src.ugc) and not src.limited
    local allowed
    if types then
        allowed = {}
        for _, n in ipairs(types) do
            if NAME2ID[n] then allowed[NAME2ID[n]] = true end
        end
    end
    local out = {}
    for _, r in ipairs(rows) do
        local skip = false
        if viralMode and not r.limited then
            if isEvergreenName(r.name) then
                skip = true
            elseif r.price == 0 and isEvergreenName(r.name) then
                skip = true
            end
        end
        if not skip then
            if r.itemType == "Bundle" then
                if bundle or not types then table.insert(out, r) end
            elseif not bundle then
                if not r.typeId then
                    table.insert(out, r)
                elseif TYPES[r.typeId] and (not allowed or allowed[r.typeId]) then
                    table.insert(out, r)
                end
            end
        end
    end
    return out
end

UTIL.slice()
local function parseRef(s)
    s = trim(s)
    local b = s:match("bundles/(%d+)")
    if b then return "Bundle", tonumber(b) end
    local a = s:match("catalog/(%d+)") or s:match("library/(%d+)") or s:match("[?&]id=(%d+)") or s:match("^(%d+)$")
    if a then return "Asset", tonumber(a) end
end

local function fetchRows(my, reset)
    local kw = Q.kw
    if CATS[Q.cat].favorites then
        local out, k = {}, kw:lower()
        for _, f in ipairs(FAVS.list) do
            if k == "" or tostring(f.name or ""):lower():find(k, 1, true) then table.insert(out, f) end
        end
        return out, false
    end
    -- ID / link yang diketik di kolom cari
    if reset then
        local kind, id = parseRef(kw)
        if kind then
            if kind == "Bundle" then
                local ok, d = pcall(function() return MarketplaceService:GetProductInfo(id, Enum.InfoType.Bundle) end)
                return { { id = id, itemType = "Bundle", name = (ok and d and d.Name) or ("Bundle " .. id) } }, false
            end
            local info = getInfo(id)
            if not info then return {}, false end
            return { { id = id, itemType = "Asset", name = info.name, typeId = info.typeId } }, false
        end
    end
    local pages, cursor, http = Q.pages, Q.cursor, Q.http
    local rows
    local src = SOURCES[Q.src]
    local function pullAES(resetPages)
        if not AES then return nil, nil end
        local pg = pages
        if resetPages then
            local okS, p = pcall(function() return AES:SearchCatalog(makeParams(kw)) end)
            pg = okS and p or nil
        else
            if not pg or pg.IsFinished then return nil, pg end
            if not pcall(function() pg:AdvanceToNextPageAsync() end) then return nil, pg end
        end
        if not pg then return nil, nil end
        local okP, page = pcall(function() return pg:GetCurrentPage() end)
        if not (okP and type(page) == "table") then return nil, pg end
        local list = {}
        for _, it in ipairs(page) do
            local id = tonumber(it.Id or it.id)
            if id then
                table.insert(list, {
                    id = id, itemType = tostring(it.ItemType or it.itemType or "Asset"),
                    name = it.Name or it.name, price = it.Price or it.price, typeId = typeIdOf(it.AssetType),
                })
            end
        end
        enrichRows(list)
        return list, pg
    end
    if not http then
        local list, pg = pullAES(reset)
        rows, pages = list, pg
        local filtered = rows and filterRows(rows) or {}
        if reset and (src and src.http or #filtered < 10 or (src and src.ugc and #filtered < 15)) then
            local r2, cur2 = httpSearch(kw, nil)
            if r2 and #filterRows(r2) > #filtered then
                rows, cursor, http, pages = r2, cur2, true, nil
            end
        end
    end
    -- 3) mode HTTP pagination (gulir lanjut)
    if http and not rows then
        local r, cur = httpSearch(kw, (not reset) and cursor or nil)
        if r then
            rows, cursor = r, cur
        elseif reset then
            http = false
            local list, pg = pullAES(true)
            rows, pages = list, pg
        end
    end
    if not rows then rows = {} end
    if my == Q.token then Q.pages, Q.cursor, Q.http = pages, cursor, http end
    local hasMore
    if http then hasMore = cursor ~= nil else hasMore = pages ~= nil and not pages.IsFinished end
    return filterRows(rows), hasMore
end

UTIL.slice()
local function startLoad(reset)
    if CATS[Q.cat] and CATS[Q.cat].skin then -- tab WARNA KULIT: tidak ada daftar item
        Q.token += 1
        Q.loading = false
        return
    end
    if reset then
        Q.token += 1
        Q.pages, Q.cursor, Q.http, Q.done, Q.fill = nil, nil, false, false, 0
        clearGrid()
    elseif Q.loading or Q.done then
        return
    end
    local my = Q.token
    Q.loading = true
    local srcName = SOURCES[Q.src] and SOURCES[Q.src][1] or "katalog"
    setStatus(reset and ("Memuat " .. srcName .. "...") or "Memuat lagi...", C.sub)
    task.spawn(function()
        local ok, rows, hasMore = pcall(fetchRows, my, reset)
        if my ~= Q.token then return end -- digantikan pencarian baru
        Q.loading = false
        if not ok or rows == nil then
            setStatus(ok and "Gagal memuat katalog. Coba lagi, atau tempel ID / link item di kolom bawah."
                or ("Gagal: " .. tostring(rows)), C.accent2)
            return
        end
        Q.done = not hasMore
        if addCards(rows, my) == false then return end
        local capped = false
        if Q.count >= 180 and not Q.done then -- batas jumlah kartu supaya tetap ringan
            Q.done, capped = true, true
        end
        if Q.count == 0 and Q.done then
            if CATS[Q.cat].favorites then
                setStatus(#FAVS.list == 0 and "Belum ada favorit. Tap ♥ pada item untuk menyimpannya."
                    or "Tidak ada favorit yang cocok", C.sub)
            else
                setStatus("Tidak ada hasil", C.sub)
            end
        elseif capped then
            setStatus("180 item (batas). Pakai kolom cari / tab kategori untuk menyaring.", C.sub)
        else
            setStatus(("%d item"):format(Q.count) .. (Q.done and "" or " (gulir untuk lagi)"), C.sub)
        end
        if hasMore and Q.fill < 3 then
            task.wait(0.2)
            if my == Q.token and W.grid.AbsoluteCanvasSize.Y <= W.grid.AbsoluteWindowSize.Y + 30 then
                Q.fill += 1
                startLoad(false)
            end
        end
    end)
end

UTIL.slice()
task.wait()
local function layoutGrid(hasSubs) -- grid turun sedikit kalau baris sub-kategori tampil
    if CATS[Q.cat] and CATS[Q.cat].skin then hasSubs = false end
    local top = hasSubs and 72 or 44
    W.grid.Position = UDim2.new(0, 0, 0, top)
    W.grid.Size = UDim2.new(1, 0, 1, -(top + 44))
    W.subs.Visible = hasSubs
end

local tabBtns, subBtns = {}, {}
local function refreshTabs() -- tab teks dengan garis bawah (FAVORIT berwarna tosca seperti "Inventaris")
    if X.skinShow then X.skinShow(CATS[Q.cat] and CATS[Q.cat].skin == true) end
    for i, b in ipairs(tabBtns) do
        local on = (i == Q.cat)
        if CATS[i].favorites then
            b.TextColor3 = Color3.fromRGB(110, 228, 216)
        else
            b.TextColor3 = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 158, 184)
        end
        local ul = b:FindFirstChild("UL")
        if ul then ul.Visible = on end
    end
end
local function refreshSubs()
    for i, b in ipairs(subBtns) do
        b.BackgroundColor3 = (i == Q.sub) and C.accent or W.DARK
        b.TextColor3 = UTIL.onColor(b.BackgroundColor3)
    end
end
local function rebuildSubs()
    for _, b in ipairs(subBtns) do b:Destroy() end
    subBtns = {}
    local c = CATS[Q.cat]
    if not c.subs then layoutGrid(false) return end
    for j, s in ipairs(c.subs) do
        local b = button(W.subs, s[1], C.panel2, UDim2.new(), UDim2.new(0, math.max(48, 16 + #s[1] * 6.5), 1, 0))
        b.TextSize = 9
        b.LayoutOrder = j
        subBtns[j] = b
        b.MouseButton1Click:Connect(function()
            Q.sub = j
            refreshSubs()
            startLoad(true)
        end)
    end
    refreshSubs()
    layoutGrid(true)
end
UTIL.slice()
for i, c in ipairs(CATS) do
    local tabName = c[1]:sub(1, 1) .. c[1]:sub(2):lower() -- tampil "Aksesoris", bukan "AKSESORIS"
    local b = button(W.tabs, tabName, C.panel2, UDim2.new(), UDim2.new(0, math.max(54, 22 + #tabName * 7.4), 1, 0))
    UTIL.flat(b, 12)
    b.Font = Enum.Font.GothamMedium
    do
        local ul = new("Frame", {
            Name = "UL", Position = UDim2.new(0, 4, 0.5, 11), Size = UDim2.new(1, -8, 0, 2),
            BackgroundColor3 = C.accent3, BorderSizePixel = 0, Visible = false,
        }, b)
        round(ul, 1)
    end
    b.LayoutOrder = i
    tabBtns[i] = b
    b.MouseButton1Click:Connect(function()
        Q.cat, Q.sub = i, 1
        if c.favorites then Q.kw, W.search.Text = "", "" end -- sisa kata cari lama tidak boleh menyaring favorit
        refreshTabs()
        rebuildSubs()
        startLoad(true)
    end)
end
-- ===== PANEL WARNA KULIT (pilih bagian badan -> pilih warna) =====
do
    local SK = {
        { "Head", "HeadColor", 53, 0, 44, 44 },
        { "Torso", "TorsoColor", 40, 48, 70, 84 },
        { "RightArm", "RightArmColor", 8, 48, 28, 84 },
        { "LeftArm", "LeftArmColor", 114, 48, 28, 84 },
        { "RightLeg", "RightLegColor", 40, 136, 34, 84 },
        { "LeftLeg", "LeftLegColor", 76, 136, 34, 84 },
    }
    local PAL = {
        { 85, 71, 63 }, { 126, 94, 73 }, { 176, 146, 128 }, { 205, 142, 104 }, { 234, 184, 146 }, { 88, 64, 53 },
        { 111, 66, 38 }, { 190, 155, 95 }, { 199, 172, 120 }, { 216, 198, 150 }, { 150, 119, 113 }, { 164, 76, 76 },
        { 219, 133, 118 }, { 253, 196, 196 }, { 255, 148, 216 }, { 117, 134, 162 }, { 80, 125, 180 }, { 130, 186, 225 },
        { 170, 160, 255 }, { 160, 90, 160 }, { 0, 140, 160 }, { 85, 155, 75 }, { 125, 160, 110 }, { 160, 200, 140 },
        { 242, 217, 196 }, { 255, 204, 153 }, { 245, 205, 48 }, { 255, 255, 255 }, { 163, 162, 165 }, { 30, 30, 30 },
    }
    X.skinPanel = new("Frame", {
        Name = "SkinPanel", Position = UDim2.new(0, 0, 0, 48), Size = UDim2.new(1, 0, 1, -(48 + 44)),
        BackgroundTransparency = 1, Visible = false,
    }, R)
    local pn = X.skinPanel
    local bodyBox = new("Frame", { Position = UDim2.new(0, 14, 0, 6), Size = UDim2.fromOffset(150, 222), BackgroundTransparency = 1 }, pn)
    local partBtns = {}
    local function cur(key)
        if X.skin[key] then return X.skin[key] end
        local rc = X.realColors(UTIL.char())[key]
        return rc and Color3.new(rc[1], rc[2], rc[3]) or Color3.fromRGB(242, 217, 196)
    end
    function X.skinPaint()
        for _, b in ipairs(partBtns) do
            b.btn.BackgroundColor3 = cur(b.key)
            b.stroke.Thickness = X.skinSel[b.key] and 3 or 1
            b.stroke.Color = X.skinSel[b.key] and Color3.new(1, 1, 1) or Color3.fromRGB(16, 18, 27)
            b.stroke.Transparency = X.skinSel[b.key] and 0 or 0.4
        end
    end
    for _, d in ipairs(SK) do
        local b = new("TextButton", {
            Text = "", AutoButtonColor = false, BorderSizePixel = 0,
            Position = UDim2.fromOffset(d[3], d[4]), Size = UDim2.fromOffset(d[5], d[6]),
            BackgroundColor3 = Color3.fromRGB(242, 217, 196),
        }, bodyBox)
        round(b, 6)
        local st = new("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
        table.insert(partBtns, { btn = b, stroke = st, key = d[2] })
        b.MouseButton1Click:Connect(function()
            playClickSound()
            X.skinSel[d[2]] = (not X.skinSel[d[2]]) or nil
            X.skinPaint()
        end)
    end
    local function skinStatus(t) if W.status then W.status.Text = t end end
    function X.skinPush()
        X.skinTok += 1
        local my = X.skinTok
        task.delay(0.35, function()
            if my ~= X.skinTok then return end
            D.dirty = true
            flushDesc()
        end)
    end
    local function applyColor(c)
        local n = 0
        for k in pairs(X.skinSel) do X.skin[k] = c n += 1 end
        if n == 0 then skinStatus("Pilih bagian badan dulu") return end
        X.applySkin()
        X.skinPaint()
        X.skinPush()
        skinStatus("Warna kulit diubah")
    end
    local allBtn = button(pn, "SEMUA", C.panel2, UDim2.new(0, 14, 0, 234), UDim2.fromOffset(70, 26))
    allBtn.TextSize = 10
    allBtn.MouseButton1Click:Connect(function()
        for _, d in ipairs(SK) do X.skinSel[d[2]] = true end
        X.skinPaint()
    end)
    local resetBtn = button(pn, "RESET", C.panel2, UDim2.new(0, 90, 0, 234), UDim2.fromOffset(70, 26))
    resetBtn.TextSize = 10
    resetBtn.MouseButton1Click:Connect(function()
        local any = false
        for k in pairs(X.skinSel) do
            if X.skin[k] then any = true end
            X.skin[k] = nil
            if D.colors then D.colors[k] = nil end
        end
        X.skinPaint()
        if any then X.skinPush() skinStatus("Warna kulit dikembalikan") end
    end)
    local pal = new("ScrollingFrame", {
        Position = UDim2.new(0, 180, 0, 6), Size = UDim2.new(1, -190, 1, -52), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, pn)
    new("UIGridLayout", { CellSize = UDim2.fromOffset(44, 44), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, pal)
    new("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2) }, pal)
    for i, rgb in ipairs(PAL) do
        local col = Color3.fromRGB(rgb[1], rgb[2], rgb[3])
        local c = new("TextButton", { Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = col, LayoutOrder = i }, pal)
        round(c, 22)
        c.MouseButton1Click:Connect(function()
            playClickSound()
            applyColor(col)
        end)
    end
    local hex = new("TextBox", {
        Position = UDim2.new(0, 180, 1, -34), Size = UDim2.new(0, 170, 0, 30), Text = "",
        PlaceholderText = "Warna kustom: #F2D9C4 atau 242,217,196", PlaceholderColor3 = Color3.fromRGB(128, 136, 160),
        BackgroundColor3 = W.TILE, TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 10,
        ClearTextOnFocus = false, BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left,
    }, pn)
    round(hex, 8)
    new("UIPadding", { PaddingLeft = UDim.new(0, 8) }, hex)
    local function parseColor(t)
        t = tostring(t or ""):gsub("%s", "")
        local h = t:match("^#?(%x%x%x%x%x%x)$")
        if h then
            return Color3.fromRGB(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16))
        end
        local r, g, b = t:match("^(%d+),(%d+),(%d+)$")
        if r then return Color3.fromRGB(math.min(255, tonumber(r)), math.min(255, tonumber(g)), math.min(255, tonumber(b))) end
    end
    local okBtn = button(pn, "TERAPKAN", C.panel2, UDim2.new(0, 356, 1, -34), UDim2.fromOffset(80, 30))
    okBtn.TextSize = 10
    local function applyHex()
        local c = parseColor(hex.Text)
        if c then applyColor(c) else skinStatus("Format warna salah. Contoh: #F2D9C4") end
    end
    okBtn.MouseButton1Click:Connect(applyHex)
    hex.FocusLost:Connect(function(enter) if enter then applyHex() end end)
    function X.skinShow(on)
        pn.Visible = on
        W.grid.Visible = not on
        if on then
            W.subs.Visible = false
            X.skinPaint()
        end
    end
end
UTIL.slice()
X.srcCatch = new("TextButton", { -- lapisan transparan: tap di luar daftar = tutup
    Text = "", BackgroundTransparency = 1, AutoButtonColor = false, Size = UDim2.new(1, 0, 1, 0),
    Visible = false, ZIndex = 11,
}, R)
X.srcDD = new("Frame", {
    Name = "SrcDropdown", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, -40),
    Size = UDim2.new(0, 150, 0, math.min(#SOURCES * 29 + 8, 232)), BackgroundColor3 = C.bg,
    BorderSizePixel = 0, Visible = false, ZIndex = 12,
}, R)
round(X.srcDD, 10)
outline(X.srcDD, C.accent, 0.4)
X.srcList = new("ScrollingFrame", {
    Position = UDim2.new(0, 4, 0, 4), Size = UDim2.new(1, -8, 1, -8), BackgroundTransparency = 1,
    BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 13,
}, X.srcDD)
new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, X.srcList)
X.srcItems = {}
function X.srcClose() X.srcDD.Visible = false X.srcCatch.Visible = false end
function X.srcRefresh()
    for i, b in ipairs(X.srcItems) do
        local col = (i == Q.src) and C.blue or C.panel2
        b.BackgroundColor3 = col
        b.TextColor3 = UTIL.onColor(col)
    end
end
for i, sc in ipairs(SOURCES) do
    local b = button(X.srcList, sc[1], C.panel2, UDim2.new(), UDim2.new(1, -2, 0, 26))
    b.TextSize = 10
    b.LayoutOrder = i
    b.ZIndex = 14
    X.srcItems[i] = b
    b.MouseButton1Click:Connect(function()
        X.srcClose()
        if Q.src == i then return end
        Q.src = i
        srcBtn.Text = "⚙ " .. sc[1]
        X.srcRefresh()
        setStatus("Sumber item: " .. sc[1], C.sub)
        startLoad(true)
    end)
end
UTIL.slice()
X.srcCatch.MouseButton1Click:Connect(X.srcClose)
closeBtn.MouseButton1Click:Connect(X.srcClose)
srcBtn.MouseButton1Click:Connect(function()
    if X.srcDD.Visible then X.srcClose() return end
    X.srcRefresh()
    X.srcCatch.Visible = true
    X.srcDD.Visible = true
end)

local function doSearch()
    Q.kw = trim(W.search.Text)
    startLoad(true)
end
goBtn.MouseButton1Click:Connect(doSearch)
W.search.FocusLost:Connect(function(enter) if enter then doSearch() end end)

local function useLink()
    local kind, id = parseRef(W.link.Text)
    if not kind then
        setStatus("Tempel link katalog atau ID item dulu", C.accent2)
        return
    end
    if trying then return end
    task.spawn(function()
        local rw = { id = id, itemType = kind }
        if kind == "Asset" then
            local info = getInfo(id)
            if not info then setStatus("Item tidak ditemukan (ID salah atau dihapus)", C.accent2) return end
            rw.name, rw.typeId = info.name, info.typeId
        end
        if kind == "Bundle" then X.openBundle(rw) return end -- link bundle: buka isinya
        toggleRow(rw)
    end)
end
UTIL.slice()
useBtn.MouseButton1Click:Connect(useLink)
W.link.FocusLost:Connect(function(enter) if enter then useLink() end end)

-- gulir ke bawah = muat halaman berikutnya
W.grid:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
    if Q.loading or Q.done or Q.count == 0 then return end
    local g = W.grid
    if g.CanvasPosition.Y + g.AbsoluteWindowSize.Y >= g.AbsoluteCanvasSize.Y - 160 then startLoad(false) end
end)

-- tombol aksi
local function lastAdjustable()
    for i = #worn, 1, -1 do
        if X.adjOK(worn[i]) then return worn[i] end
    end
end
adjBtn.MouseButton1Click:Connect(function()
    if not X.adjOK(selected) then
        selected = lastAdjustable()
        rebuildStrip()
    end
    if selected then
        refreshAdj()
        A.Visible = true
    else
        setStatus("Belum ada yang bisa diatur. Tap aksesoris atau bagian badan (kepala, lengan, kaki) dulu.", C.accent2)
    end
end)

-- PATCH LEPAS SEMUA: buang semua tempelan lalu samakan badan dengan avatar asli,
-- tidak bergantung pada daftar item (sisa dari eksekusi lama pun ikut dibersihkan).
function X.fullRestore()
    local char = UTIL.char()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    for prop in pairs(X.bodyMap) do pcall(X.clearBody, prop) end
    if X.hm then pcall(function() X.hm:Destroy() end) X.hm, X.hmHead = nil, nil end
    for _, d in ipairs(char:GetDescendants()) do
        local mine = d.Name == "INORHub_Clothes" or d.Name:sub(1, 11) == "INORHub_fx_"
            or d:GetAttribute("INORHub") or d:GetAttribute("INOR_HeadOverlay") or d:GetAttribute("INOR_R6Item")
            or (d:IsA("BasePart") and d.Name:sub(1, 8) == "INORHub_")
        if mine and not d:IsA("LayerCollector") then pcall(function() d:Destroy() end) end
    end
    pcall(X.hideStep)
    -- PATCH RESET ASLI: ukuran / geseran badan buatan script ikut dikembalikan
    X.scaleOrig = nil
    X.bodyOff, X.bodyOffKey, X.bodyScl, X.bodySclKey = {}, {}, {}, {}
    for _, n in ipairs(X.bodyParts()) do
        pcall(X.setPartScale, char:FindFirstChild(n), 1)
    end
    if X.bodyOffUsed then pcall(X.applyBodyOff) end
    local ok, ref = pcall(function()
        local desc = Players:GetHumanoidDescriptionFromUserId(Player.UserId)
        return Players:CreateHumanoidModelFromDescription(desc, hum.RigType)
    end)
    if not (ok and ref) then warn("[INORHub] avatar asli gagal dimuat: " .. tostring(ref)) return end
    for _, r in ipairs(ref:GetChildren()) do
        local p = char:FindFirstChild(r.Name)
        if r:IsA("BasePart") and r.Name ~= "HumanoidRootPart" and p and p:IsA("BasePart") then
            if p:IsA("MeshPart") and r:IsA("MeshPart") and p.MeshId ~= r.MeshId then
                pcall(X.morphNative, { nat = p, sa = {}, added = {} }, r, r.Size)
            end
            pcall(function() p.Transparency, p.LocalTransparencyModifier = r.Transparency, 0 end)
            for _, c in ipairs(r:GetChildren()) do
                if c:IsA("Decal") or c:IsA("SpecialMesh") then
                    local mine = p:FindFirstChildOfClass(c.ClassName)
                    if not mine then
                        c:Clone().Parent = p
                    elseif c:IsA("Decal") then
                        pcall(function() mine.Transparency = c.Transparency end)
                    end
                end
            end
        elseif r:IsA("CharacterMesh") or r:IsA("Shirt") or r:IsA("Pants") then
            local found
            for _, c in ipairs(char:GetChildren()) do
                if c.ClassName == r.ClassName and (not r:IsA("CharacterMesh") or c.BodyPart == r.BodyPart) then found = c break end
            end
            if not found then
                r:Clone().Parent = char
            elseif r:IsA("Shirt") then
                found.ShirtTemplate = r.ShirtTemplate
            elseif r:IsA("Pants") then
                found.PantsTemplate = r.PantsTemplate
            end
        end
    end
    ref:Destroy()
    UTIL.mirrorDirty = true
end

local function clearAll()
    local anyManual = false
    for _, v in pairs(X.manual) do if v then anyManual = true end end
    for k in pairs(X.manual) do -- semua yang dilepas / disembunyikan dikembalikan
        X.manual[k] = false
        if X.setters[k] then X.setters[k](false) end
    end
    for i = #worn, 1, -1 do unwear(worn[i]) end
    D.props, D.accs, D.dirty = {}, {}, true
    pcall(X.resetScales) -- skala manual ikut dikembalikan
    X.scaleOrig = nil
    X.bundles = {}
    X.gone = {}
    D.scale = nil
    D.anims = nil -- PATCH BUNDLE ASLI
    D.colors = {}
    X.bundleDesc = nil
    X.stopClone()
    X.bodyOff = {}
    if X.bodyOffUsed then pcall(X.applyBodyOff) end
    selected = nil
    A.Visible = false
    onChanged()
    task.spawn(function()
        pcall(flushDesc)
        task.wait(0.5) -- tunggu pemasangan yang masih berjalan
        local t = os.clock()
        while D.running and os.clock() - t < 5 do task.wait(0.1) end
        if #worn == 0 then
            local ok, err = pcall(X.fullRestore)
            if not ok then warn("[INORHub] lepas semua: " .. tostring(err)) end
            setStatus("Kembali ke avatar asli", C.sub)
        end
    end)
end
UTIL.slice()
trashBtn.MouseButton1Click:Connect(function()
    local it = selected
    if not (it and findWorn(it.id) == it) then
        setStatus("Pilih dulu item di baris bawah (tap item), lalu tekan LEPAS", C.accent2)
        return
    end
    unwear(it)
    X.afterRemove()
    A.Visible = false
    onChanged()
    if D.dirty then task.spawn(flushDesc) end
    setStatus("Dilepas: " .. tostring(it.name), C.sub)
end)
clearBtn.MouseButton1Click:Connect(clearAll)
refreshBtn.MouseButton1Click:Connect(function() schedulePreview(0.05) end)

do
    local PRESET_FILE = "INORHub/INORHub_clothes_presets.json"
    local MAX_PRESET = 40
    local P = { list = {}, busy = false }

    local function readPresets()
        if not (readfile and isfile) then return end
        local ok, d = pcall(function()
            if isfile(PRESET_FILE) then return HttpService:JSONDecode(readfile(PRESET_FILE)) end
        end)
        if ok and type(d) == "table" and type(d.list) == "table" then
            for _, e in ipairs(d.list) do
                if type(e) == "table" and type(e.name) == "string" and type(e.worn) == "table" then
                    table.insert(P.list, e)
                end
            end
        end
    end
    local function writePresets()
        if not writefile then return false end
        return (pcall(function()
            writefile(PRESET_FILE, HttpService:JSONEncode({ version = 1, list = P.list }))
        end))
    end
    readPresets()

    local function capture(name)
        local e = { name = name, time = os.time(), auto = X.auto, manual = {}, worn = {} }
        for k, v in pairs(X.manual) do e.manual[k] = (v == true) end
        -- PATCH: SEMBUNYI / LEPAS bagian bawaan avatar + skala ikut tersimpan di preset
        e.hiddenKeys, e.removedKeys, e.hideBody = {}, {}, {}
        for k, v in pairs(X.hiddenKeys) do if v then e.hiddenKeys[#e.hiddenKeys + 1] = k end end
        for k, v in pairs(X.removedKeys) do if v then e.removedKeys[#e.removedKeys + 1] = k end end
        for k, v in pairs(X.hideBody) do if v then e.hideBody[#e.hideBody + 1] = k end end
        e.scale = { all = X.userAll, part = {} }
        for k, v in pairs(X.userPart) do e.scale.part[k] = v end
        for _, it in ipairs(worn) do
            local w = { id = it.id, name = it.name, typeId = it.typeId }
            if it.kind == "acc" or it.kind == "prop" then
                w.adj = {}
                for k, v in pairs(it.adj) do w.adj[k] = v end
            end
            table.insert(e.worn, w)
        end
        return e
    end

    local function adjustedCount(e)
        local n = 0
        for _, w in ipairs(e.worn) do
            if type(w.adj) == "table" then
                local d = false
                for k, v in pairs(w.adj) do
                    if tonumber(v) ~= ((k == "s" or k == "fx") and 1 or 0) then d = true break end
                end
                if d then n += 1 end
            end
        end
        return n
    end

    local function anyManual(e)
        if type(e.manual) == "table" then
            for _, v in pairs(e.manual) do if v == true then return true end end
        end
        -- PATCH: SEMBUNYI / LEPAS bawaan & skala juga dihitung (preset boleh berisi itu saja)
        for _, key in ipairs({ "hiddenKeys", "removedKeys", "hideBody" }) do
            if type(e[key]) == "table" and #e[key] > 0 then return true end
        end
        if type(e.scale) == "table" and (tonumber(e.scale.all)
            or (type(e.scale.part) == "table" and next(e.scale.part) ~= nil)) then
            return true
        end
        return false
    end

    -- pasang isi preset (outfit sekarang dilepas dulu)
    function P.apply(e)
        if P.busy then setStatus("Preset sedang dipasang, tunggu sebentar...", C.sub) return end
        P.busy = true
        task.spawn(function()
            local good, total = 0, #e.worn
            local ok, err = pcall(function()
                clearAll()
                local t0 = os.clock()
                while D.running and os.clock() - t0 < 4 do task.wait(0.1) end
                task.wait(0.25)
                local wantAuto = (e.auto ~= false)
                if X.auto ~= wantAuto then
                    X.auto = wantAuto
                    X.setters.auto(wantAuto)
                end
                if type(e.manual) == "table" then
                    for k in pairs(X.manual) do
                        local v = (e.manual[k] == true)
                        if X.manual[k] ~= v then
                            X.manual[k] = v
                            if X.setters[k] then X.setters[k](v) end
                        end
                    end
                end
                -- PATCH: SEMBUNYI / LEPAS bagian bawaan + skala langsung dipasang dari preset (tidak perlu hide manual lagi)
                if X.restoreNative then pcall(X.restoreNative) end
                for _, key in ipairs({ "hiddenKeys", "removedKeys" }) do
                    if type(e[key]) == "table" then
                        for _, k in ipairs(e[key]) do
                            if type(k) == "string" and k ~= "" then X[key][k] = true end
                        end
                    end
                end
                if type(e.hideBody) == "table" then
                    for _, k in ipairs(e.hideBody) do
                        if type(k) == "string" and k ~= "" then X.hideBody[k] = true end
                    end
                end
                if type(e.scale) == "table" then
                    local a = tonumber(e.scale.all)
                    X.userAll = a and math.clamp(a, 0.1, 5) or nil
                    X.userPart = {}
                    if type(e.scale.part) == "table" then
                        for k, v in pairs(e.scale.part) do
                            local n = tonumber(v)
                            if n and X.SGK[k] then X.userPart[k] = math.clamp(n, 0.1, 5) end
                        end
                    end
                    if X.scRefresh then pcall(X.scRefresh) end
                end
                trying = true
                for i, w in ipairs(e.worn) do
                    local id = type(w) == "table" and tonumber(w.id)
                    if id and not findWorn(id) then
                        setStatus(("Memuat preset \"%s\" (%d/%d)..."):format(e.name, i, total), C.sub)
                        local info = { name = w.name, typeId = tonumber(w.typeId) }
                        if not (info.typeId and TYPES[info.typeId]) then
                            local gi = getInfo(id)
                            if gi then info = gi end
                        end
                        local done = false
                        for _ = 1, 3 do
                            local okc, res = pcall(wearAsset, id, info)
                            if okc and res then done = true break end
                            task.wait(1)
                        end
                        if done then
                            good += 1
                            local it = findWorn(id)
                            if it and (it.kind == "acc" or it.kind == "prop") and type(w.adj) == "table" then
                                for k in pairs(it.adj) do
                                    local nv = tonumber(w.adj[k])
                                    if nv then it.adj[k] = nv end
                                end
                                if it.kind == "acc" then pcall(applyAdj, it) else X.bodyOffUsed = true end
                            end
                        end
                    end
                end
            end)
            trying = false
            pcall(function()
                if X.needDesc() then D.dirty = true end
                flushDesc()
                pcall(X.enforceBanned)
                pcall(X.hideStep)
                pcall(X.psApplyAll)
                if X.nativeApply then pcall(X.nativeApply) end
                onChanged()
                X.queueSave()
            end)
            P.busy = false
            if ok then
                setStatus(("Preset \"%s\": %d/%d item terpasang"):format(e.name, good, total),
                    good == total and C.on or C.accent2)
            else
                setStatus("Preset gagal dipasang: " .. tostring(err), C.accent2)
            end
        end)
    end

    P.panel = new("Frame", {
        Position = UDim2.new(0, 0, 0, 38), Size = UDim2.new(1, 0, 1, -38), BackgroundColor3 = W.CARD,
        BorderSizePixel = 0, Visible = false, ZIndex = 5,
    }, R)
    round(P.panel, 12)
    local pHead = new("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1 }, P.panel)
    local pBack = button(pHead, "< KEMBALI", C.panel2, UDim2.new(0, 0, 0, 0), UDim2.new(0, 84, 1, 0))
    pBack.TextSize = 10
    local pTitle = label(pHead, "PRESET OUTFIT", 11, C.text)
    pTitle.Position = UDim2.new(0, 92, 0, 0)
    pTitle.Size = UDim2.new(1, -92, 1, 0)

    local pSave = new("Frame", { Position = UDim2.new(0, 0, 0, 38), Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, P.panel)
    local nameBox = new("TextBox", {
        Size = UDim2.new(1, -96, 1, 0), Text = "", PlaceholderText = "Nama preset (mis. Outfit Santai)...",
        PlaceholderColor3 = C.sub, BackgroundColor3 = C.panel2, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 11, ClearTextOnFocus = false, BorderSizePixel = 0,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, pSave)
    round(nameBox, 12)
    outline(nameBox, C.accent, 0.6)
    new("UIPadding", { PaddingLeft = UDim.new(0, 10) }, nameBox)
    local saveBtn = button(pSave, "SIMPAN", C.on, UDim2.new(1, -90, 0, 0), UDim2.new(0, 90, 1, 0))
    saveBtn.TextSize = 11

    local pList = new("ScrollingFrame", {
        Position = UDim2.new(0, 0, 0, 78), Size = UDim2.new(1, 0, 1, -78), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, P.panel)
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, pList)
    new("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8) }, pList)

    local function confirmBtn(btn, idleText, fn)
        local tok = 0
        btn.MouseButton1Click:Connect(function()
            if btn.Text ~= idleText then
                tok += 1
                btn.Text = idleText
                fn()
                return
            end
            tok += 1
            local my = tok
            btn.Text = "YAKIN?"
            task.delay(2.5, function()
                if my == tok and btn.Parent then btn.Text = idleText end
            end)
        end)
    end

    local function rebuild()
        for _, c in ipairs(pList:GetChildren()) do
            if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then c:Destroy() end
        end
        local info = label(pList, writefile and "Preset tersimpan di file & tetap ada saat script dijalankan lagi."
            or "Executor-mu tidak mendukung writefile: preset hanya bertahan selama script berjalan.", 9, C.sub)
        info.Size = UDim2.new(1, 0, 0, 0)
        info.AutomaticSize = Enum.AutomaticSize.Y
        info.TextWrapped = true
        info.TextYAlignment = Enum.TextYAlignment.Top
        info.LayoutOrder = 0
        if #P.list == 0 then
            local empty = label(pList, "Belum ada preset. Pakai beberapa item, atur posisinya lewat ATUR, lalu ketik nama di atas & tekan SIMPAN.", 10, C.text)
            empty.Size = UDim2.new(1, 0, 0, 0)
            empty.AutomaticSize = Enum.AutomaticSize.Y
            empty.TextWrapped = true
            empty.TextYAlignment = Enum.TextYAlignment.Top
            empty.LayoutOrder = 1
            return
        end
        for i, e in ipairs(P.list) do
            local r = makeRow(pList, 46, i)
            local nm = label(r, e.name, 11, C.text)
            nm.Position = UDim2.new(0, 10, 0, 5)
            nm.Size = UDim2.new(1, -190, 0, 18)
            nm.TextTruncate = Enum.TextTruncate.AtEnd
            local sub = label(r, ("%d item · %d diatur posisinya%s"):format(#e.worn, adjustedCount(e),
                anyManual(e) and " · bawaan/skala" or ""), 9, C.sub)
            sub.Position = UDim2.new(0, 10, 0, 24)
            sub.Size = UDim2.new(1, -190, 0, 16)
            sub.TextTruncate = Enum.TextTruncate.AtEnd
            local useB = button(r, "PAKAI", C.blue, UDim2.new(1, -180, 0.5, -14), UDim2.new(0, 58, 0, 28))
            local ovB = button(r, "TIMPA", C.orange, UDim2.new(1, -118, 0.5, -14), UDim2.new(0, 52, 0, 28))
            local delB = button(r, "HAPUS", C.accent2, UDim2.new(1, -62, 0.5, -14), UDim2.new(0, 52, 0, 28))
            for _, b in ipairs({ useB, ovB, delB }) do b.TextSize = 9 end
            useB.MouseButton1Click:Connect(function() P.apply(e) end)
            confirmBtn(ovB, "TIMPA", function()
                if #worn == 0 and not anyManual(capture("")) then
                    setStatus("Tidak ada item yang dipakai untuk disimpan", C.accent2)
                    return
                end
                local ne = capture(e.name)
                for k in pairs(e) do e[k] = nil end
                for k, v in pairs(ne) do e[k] = v end
                writePresets()
                setStatus(("Preset \"%s\" ditimpa dengan outfit sekarang"):format(e.name), C.on)
                rebuild()
            end)
            confirmBtn(delB, "HAPUS", function()
                local idx = table.find(P.list, e)
                if idx then table.remove(P.list, idx) end
                writePresets()
                setStatus(("Preset \"%s\" dihapus"):format(e.name), C.sub)
                rebuild()
            end)
        end
    end

    saveBtn.MouseButton1Click:Connect(function()
        local cur = capture("")
        if #cur.worn == 0 and not anyManual(cur) then
            setStatus("Belum ada item yang dipakai. Pakai item dulu, baru simpan.", C.accent2)
            return
        end
        local name = trim(nameBox.Text):sub(1, 30)
        if name == "" then name = "Preset " .. (#P.list + 1) end
        cur.name = name
        local replaced = false
        for i, e in ipairs(P.list) do
            if e.name == name then P.list[i] = cur replaced = true break end
        end
        if not replaced then
            if #P.list >= MAX_PRESET then
                setStatus("Jumlah preset penuh (" .. MAX_PRESET .. "), hapus salah satu dulu", C.accent2)
                return
            end
            table.insert(P.list, cur)
        end
        local okW = writePresets()
        nameBox.Text = ""
        setStatus(("Preset \"%s\" %s (%d item)"):format(name, replaced and "ditimpa" or "tersimpan", #cur.worn)
            .. ((writefile and not okW) and " - gagal menulis file" or ""), C.on)
        rebuild()
    end)

    function P.open()
        A.Visible = false
        X.panel.Visible = false
        if X.bodyPanel then X.bodyPanel.Visible = false end
        rebuild()
        P.panel.Visible = true
        W.want = true
        W.syncOpen()
    end
    pBack.MouseButton1Click:Connect(function() P.panel.Visible = false end)

    local winBtn = UTIL.iconBtn(X.presetSlot or L, "★", "PRESET")
    winBtn.LayoutOrder = 1
    winBtn.MouseButton1Click:Connect(P.open)
    local hubBtn = button(PageClothes, "PRESET OUTFIT (SIMPAN / MUAT)", C.blue, UDim2.new(), UDim2.new(1, 0, 0, 34))
    hubBtn.LayoutOrder = 4
    hubBtn.TextSize = 12
    hubBtn.MouseButton1Click:Connect(P.open)
    hubBtn.Visible = false -- PATCH: sudah ada di dalam katalog
    statusLbl.LayoutOrder = 5
    for _, ch in ipairs(PageClothes:GetChildren()) do
        if ch:GetAttribute("UIKGroup") then ch.LayoutOrder = 6 end
    end

    for _, b in ipairs({ adjBtn, X.bawBtn, goBtn, closeBtn, srcBtn, favBtn }) do
        if b then b.MouseButton1Click:Connect(function() P.panel.Visible = false end) end
    end
end

-- buka / tutup jendela katalog
UTIL.slice()
function W.syncOpen()
    local show = W.want and Main.Visible
    local was = W.root.Visible
    W.root.Visible = show
    if show and not was then
        if W.hubHide then W.hubHide() end -- selalu mulai dari tampilan depan (grid)
        if Q.count == 0 and not Q.loading then startLoad(true) end
        rebuildStrip()
        refreshBadges()
        schedulePreview(0.15)
        task.defer(fitCatalogScale) -- 5 kolom + auto-scale DPI
    end
    if was and not show then -- ditutup: buang preview (hemat memori & render)
        X.bpClose()
        if W.pvObj then W.pvObj:stop() end
    end
    if show and W.openAdjust then
        W.openAdjust = nil
        refreshAdj()
        A.Visible = true
    end
end
local function openCatalog() W.want = true W.syncOpen() end
local function closeCatalog() W.want = false W.syncOpen() end

closeBtn.MouseButton1Click:Connect(closeCatalog)
openBtn.MouseButton1Click:Connect(openCatalog)
-- pegangan untuk tutorial (menunjuk tombol & membuka jendela katalog)
UTIL.tut = {
    openBtn = openBtn, closeBtn = closeBtn, useBtn = useBtn, srcBtn = srcBtn,
    search = W.search, tabs = W.tabs, subs = W.subs, grid = W.grid, link = W.link, root = W.root,
    open = openCatalog, close = closeCatalog,
    skinPanel = function() return X.skinPanel end,
    selectCat = function(name)
        for i, c in ipairs(CATS) do
            if c[1] == name then
                Q.cat, Q.sub = i, 1
                refreshTabs()
                rebuildSubs()
                startLoad(true)
                return true
            end
        end
    end,
}
UTIL.slice()
favBtn.MouseButton1Click:Connect(function()
    Q.cat, Q.sub = 2, 1
    Q.kw, W.search.Text = "", ""
    refreshTabs()
    rebuildSubs()
    openCatalog()
    startLoad(true)
end)
hubBaw.MouseButton1Click:Connect(function()
    A.Visible = false
    X.panel.Visible = true
    openCatalog()
end)
-- LAYAR KATEGORI: tombol panah (←) di kiri atas membuka kotak-kotak kategori (seperti foto ke-2)
do
    -- { judul, x, y, lebar, tinggi, warna(p=ungu,o=oranye), ikon, kategori, sumber, kata cari, ukuran judul, posisi-y ikon }
    local TILES = {
        { "DIPERKENALKAN", 0.000, 0.000, 0.350, 0.677, "p", "⭐", "SEMUA", "DITAMPILKAN", nil, 14, 0.62 },
        { "RAMBUT", 0.375, 0.000, 0.300, 0.3256, "p", "💇", "RAMBUT", nil, nil, 14, 0.64 },
        { "Pakaian", 0.375, 0.351, 0.300, 0.3256, "o", "👕", "BAJU", nil, nil, 24, 0.66 },
        { "Halloween", 0.700, 0.000, 0.300, 0.5747, "o", "🎃", "SEMUA", nil, "halloween", 24, 0.84 },
        { "Wajah", 0.700, 0.6014, 0.300, 0.3986, "p", "😊", "WAJAH", nil, nil, 22, 0.64 },
        { "Aksesori", 0.000, 0.7022, 0.675, 0.2978, "o", "🎩  👓  🧢", "AKSESORIS", nil, nil, 20, 0.62 },
    }
    W.hub = new("Frame", {
        Name = "Hub", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = W.CARD, BorderSizePixel = 0,
        Visible = false, ZIndex = 8,
    }, W.rcard)
    round(W.hub, 18)
    local hin = new("Frame", {
        Position = UDim2.new(0, 14, 0, 12), Size = UDim2.new(1, -28, 1, -24), BackgroundTransparency = 1,
    }, W.hub)

    local function goTile(t)
        local ci, si = 1, nil
        for i, c in ipairs(CATS) do
            if c[1] == t[8] then ci = i end
        end
        if t[9] then
            for i, sc in ipairs(SOURCES) do
                if sc[1] == t[9] then si = i end
            end
        end
        Q.cat, Q.sub = ci, 1
        if si then
            Q.src = si
            srcBtn.Text = "⚙ " .. SOURCES[si][1]
            X.srcRefresh()
        end
        Q.kw = t[10] or ""
        W.search.Text = Q.kw
        W.hub.Visible = false
        refreshTabs()
        rebuildSubs()
        startLoad(true)
    end

    for _, t in ipairs(TILES) do
        local purple = (t[6] == "p")
        local b = new("TextButton", {
            Text = "", AutoButtonColor = false, Position = UDim2.new(t[2], 0, t[3], 0),
            Size = UDim2.new(t[4], 0, t[5], 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
            ClipsDescendants = true,
        }, hin)
        round(b, 14)
        new("UIGradient", {
            Rotation = purple and 90 or 55,
            Color = purple and ColorSequence.new(Color3.fromRGB(84, 104, 255), Color3.fromRGB(152, 90, 246))
                or ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 184, 108)),
                    ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255, 140, 78)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(228, 86, 92)),
                }),
        }, b)
        local title = label(b, t[1], t[11], Color3.new(1, 1, 1))
        title.Font = Enum.Font.GothamBlack
        title.Position = UDim2.new(0, 14, 0, 10)
        title.Size = UDim2.new(1, -28, 0, t[11] + 8)
        local gs = math.floor(math.clamp(t[5] * 396 * 0.42, 30, 72))
        local gname = ({ ["⭐"] = "star", ["💇"] = "user", ["👕"] = "shirt", ["🎃"] = "ghost", ["😊"] = "face",
            ["🎩  👓  🧢"] = "glasses" })[t[7]]
        local g = label(b, gname and "" or t[7], gs, Color3.new(1, 1, 1), Enum.TextXAlignment.Center)
        g.AnchorPoint = Vector2.new(0.5, 0.5)
        g.Position = UDim2.new(0.5, 0, t[12], 0)
        g.Size = UDim2.new(1, 0, 0, gs + 10)
        if gname then UTIL.icon(g, gname, math.floor(gs * 0.95), Color3.new(1, 1, 1), 1.7) end
        if t[1] == "Halloween" then -- stiker "HAPPY HALLOWEEN!"
            local p1 = label(b, "HAPPY", 15, Color3.fromRGB(28, 18, 10), Enum.TextXAlignment.Center)
            p1.Font = Enum.Font.GothamBlack
            p1.BackgroundTransparency = 0
            p1.BackgroundColor3 = Color3.fromRGB(255, 128, 28)
            p1.Position = UDim2.new(0.38, 0, 0.30, 0)
            p1.Size = UDim2.new(0.56, 0, 0, 28)
            round(p1, 14)
            local p2 = label(b, "HALLOWEEN!", 15, Color3.fromRGB(28, 18, 10), Enum.TextXAlignment.Center)
            p2.Font = Enum.Font.GothamBlack
            p2.BackgroundTransparency = 0
            p2.BackgroundColor3 = Color3.fromRGB(255, 128, 28)
            p2.Position = UDim2.new(0.08, 0, 0.46, 0)
            p2.Size = UDim2.new(0.84, 0, 0, 30)
            round(p2, 15)
        end
        b.MouseButton1Click:Connect(function()
            playClickSound()
            goTile(t)
        end)
    end

    -- tombol X (takik di pojok kanan atas)
    local hx = new("TextButton", {
        Text = "", Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = Color3.new(1, 1, 1),
        AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.fromOffset(46, 44), BackgroundColor3 = W.CARD, BorderSizePixel = 0, ZIndex = 3,
    }, W.hub)
    round(hx, 16)
    UTIL.drawX(hx, 40, 3, Color3.new(1, 1, 1))
    hx.MouseButton1Click:Connect(function()
        playClickSound()
        closeCatalog()
    end)

    function W.hubHide()
        if W.hub then W.hub.Visible = false end
    end
    W.backBtn.MouseButton1Click:Connect(function()
        X.srcClose()
        W.hub.Visible = not W.hub.Visible
    end)
end

UTIL.slice()
track(Main:GetPropertyChangedSignal("Visible"):Connect(W.syncOpen))
-- tab CLOTHES dipilih -> katalog terbuka otomatis; tab lain -> katalog tertutup
UTIL.onTab = function(n)
    if n ~= 5 then closeCatalog() end -- katalog hanya dibuka lewat tombol BUKA KATALOG
end

-- auto pasang ulang (respawn & saat avatar diganti dari tab lain)
local reWrap = new("Frame", { Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, LayoutOrder = 3 }, wBody)
local reToggle = createToggle("PASANG ULANG SAAT RESPAWN", 1, function(on) autoRe = on end, reWrap)
reToggle(true)

local function onRespawn()
    if #worn == 0 and not D.base and not X.needDesc() then return end
    if not autoRe then
        for i = #worn, 1, -1 do
            local w = worn[i]
            if w.kind == "gear" and w.tool then pcall(function() w.tool:Destroy() end) end
            table.remove(worn, i)
        end
        D.props, D.accs, D.base, D.baseChar = {}, {}, nil, nil
        selected = nil
        onChanged()
        return
    end
    task.wait(1.5)
    for _, it in ipairs(worn) do it.model, it.weld = nil, nil end
    D.base, D.baseChar = nil, nil
    if X.needDesc() then runDesc() else reattachAcc() end
    -- pasang ulang gear (Tool hilang saat respawn)
    for _, it in ipairs(worn) do
        if it.kind == "gear" then
            if it.tool then pcall(function() it.tool:Destroy() end) it.tool = nil end
            local tpl = loadGearTool(it.id)
            if tpl then
                local tool = tpl:Clone()
                tool.Name = "INORHub_Gear_" .. tostring(it.id)
                it.tool = tool
                equipGear(it)
            end
        end
    end
    pcall(X.hideStep)
    onChanged()
end
UTIL.slice()
track(Player.CharacterAdded:Connect(function() task.spawn(onRespawn) end))

task.spawn(function()
    local gi = tonumber(PERF_CONFIG.GuardInterval) or 2.0
    while ScreenGui.Parent do
        task.wait(gi)
        if autoRe and #worn > 0 and not D.running and not attachLock then
            local char = UTIL.char()
            if char and char.Parent then
                local lost = false
                for _, it in ipairs(worn) do
                    if it.kind == "acc" and not accOk(it, char) then lost = true break end
                    if it.kind == "gear" and (not it.tool or not it.tool.Parent) then
                        local tpl = loadGearTool(it.id)
                        if tpl then
                            local tool = tpl:Clone()
                            tool.Name = "INORHub_Gear_" .. tostring(it.id)
                            it.tool = tool
                            equipGear(it)
                        end
                    end
                end
                if lost then
                    pcall(reattachAcc)
                    onChanged()
                end
            end
        end
    end
end)

UTIL.slice()
refreshTabs()
rebuildSubs()
refreshSteps()
onChanged()

-- AUTO LOAD: pasang lagi item yang tersimpan saat script dijalankan
function X.load()
    local data
    pcall(function()
        if isfile and readfile and isfile(STATE_FILE) then data = HttpService:JSONDecode(readfile(STATE_FILE)) end
    end)
    if type(data) ~= "table" then X.loaded = true return end
    if data.save == false then -- AUTO SAVE & LOAD dimatikan terakhir kali
        X.save = false
        X.setters.save(false)
        X.loaded = true
        return
    end
    if data.auto == false then X.auto = false X.setters.auto(false) end
    if type(data.manual) == "table" then
        for k in pairs(X.manual) do
            X.manual[k] = (data.manual[k] == true)
            if X.setters[k] then X.setters[k](X.manual[k]) end
        end
    end
    -- restore SEMBUNYI / LEPAS / hideBody yang tersimpan
    if type(data.hiddenKeys) == "table" then
        for _, k in ipairs(data.hiddenKeys) do
            if type(k) == "string" and k ~= "" then X.hiddenKeys[k] = true end
        end
    end
    if type(data.removedKeys) == "table" then
        for _, k in ipairs(data.removedKeys) do
            if type(k) == "string" and k ~= "" then X.removedKeys[k] = true end
        end
    end
    if type(data.hideBody) == "table" then
        for _, k in ipairs(data.hideBody) do
            if type(k) == "string" and k ~= "" then X.hideBody[k] = true end
        end
    end
    -- PATCH: skala manual tersimpan dipasang lagi otomatis
    if type(data.scale) == "table" then
        local a = tonumber(data.scale.all)
        X.userAll = a and math.clamp(a, 0.1, 5) or nil
        X.userPart = {}
        if type(data.scale.part) == "table" then
            for k, v in pairs(data.scale.part) do
                local n = tonumber(v)
                if n and X.SGK[k] then X.userPart[k] = math.clamp(n, 0.1, 5) end
            end
        end
        if X.scRefresh then pcall(X.scRefresh) end
    end
    local list = type(data.worn) == "table" and data.worn or {}
    trying = true
    local good = 0
    for i, e in ipairs(list) do
        local id = type(e) == "table" and tonumber(e.id)
        if id and not findWorn(id) then
            setStatus(("Memuat item tersimpan (%d/%d)..."):format(i, #list), C.sub)
            local info = { name = e.name, typeId = tonumber(e.typeId) }
            if not (info.typeId and TYPES[info.typeId]) then
                local gi = getInfo(id)
                if gi then info = gi end
            end
            local done = false
            for _ = 1, 3 do
                local okc, res = pcall(wearAsset, id, info)
                if okc and res then done = true break end
                task.wait(1)
            end
            if done then
                good += 1
                local it = findWorn(id)
                if it and (it.kind == "acc" or it.kind == "prop") and type(e.adj) == "table" then
                    for k, v in pairs(it.adj) do
                        local nv = tonumber(e.adj[k])
                        if nv then it.adj[k] = nv end
                    end
                    if it.kind == "acc" then pcall(applyAdj, it) else X.bodyOffUsed = true end
                end
            end
        end
    end
    trying = false
    if X.needDesc() then D.dirty = true end
    flushDesc()
    pcall(X.hideStep)
    -- terapkan SEMBUNYI/LEPAS tersimpan ke karakter
    pcall(X.enforceBanned)
    pcall(X.hideStep)
    pcall(X.psApplyAll)
    X.loaded = true
    onChanged()
    local nHide = 0
    for _ in pairs(X.hiddenKeys) do nHide = nHide + 1 end
    for _ in pairs(X.removedKeys) do nHide = nHide + 1 end
    for _ in pairs(X.hideBody) do nHide = nHide + 1 end
    if #list > 0 or X.needDesc() or nHide > 0 then
        setStatus(("Auto load: %d item · %d bagian disembunyikan"):format(good, nHide), C.on)
    end
end

UTIL.slice()
task.spawn(function() -- tunggu UI selesai, lalu karakter & penampilannya siap, baru auto load
    while not UTIL.ready and ScreenGui.Parent do task.wait(0.1) end
    task.wait(0.5)
    local char = UTIL.char() or Player.CharacterAdded:Wait()
    local hum = char:WaitForChild("Humanoid", 15)
    char:WaitForChild("HumanoidRootPart", 15)
    if not hum then X.loaded = true return end
    local t0 = os.clock()
    while os.clock() - t0 < 8 do
        local okA, ha = pcall(function() return Player.HasAppearanceLoaded end)
        if not okA or ha then break end
        task.wait(0.25)
    end
    task.wait(1)
    local okL, errL = pcall(X.load)
    if not okL then
        X.loaded = true
        trying = false
        warn("[INORHub] auto load CLOTHES gagal: " .. tostring(errL))
    end
end)

task.wait()
task.spawn(function()
    local hi = tonumber(PERF_CONFIG.HideInterval) or 1.2
    while ScreenGui.Parent do
        task.wait(hi)
        if X.anyHide() or next(X.orig) or next(X.fbAcc or {}) or X.hm or next(X.bm) then
            pcall(X.hideStep)
        end
    end
end)

UTIL.slice()
local okSh, errSh = pcall(function()
    local SH = { on = SHARE_CONFIG.Share ~= false, view = SHARE_CONFIG.View ~= false, interval = 6, dirty = true, busy = false, relay = "",
        remote = {}, want = {}, status = "" }
    UTIL.share = SH
    local reqFn = request or http_request or (syn and syn.request) or (http and http.request)
        or (fluxus and fluxus.request)

    local function cleanUrl(u)
        u = (trim(u):gsub("/+$", ""))
        if u:match("^https://[%w%-%.]+") then return u end
        return ""
    end
    SH.relay = cleanUrl("https://inorhub-relay.ndranih.workers.dev")
    local function setSt(t)
        SH.status = t
        if SH.onStatus then pcall(SH.onStatus, t) end
    end
    setSt(SH.relay == "" and "URL relay belum diisi di dalam script" or "Menghubungkan ke relay...")

    local function roomId()
        local j = game.JobId
        if j == "" then j = "place" .. tostring(game.PlaceId) end
        return j
    end

    -- kirim: ringkasan item yang kamu pakai
    SH.PROPT = { Head = 17, Torso = 27, RightArm = 28, LeftArm = 29, LeftLeg = 30, RightLeg = 31, Face = 18 }
    SH.BODYT = { [17] = "Head", [79] = "Head", [27] = "Torso", [28] = "RightArm", [29] = "LeftArm",
        [30] = "LeftLeg", [31] = "RightLeg", [18] = "Face" }
    local function r3(n) return math.floor((tonumber(n) or 0) * 1000 + 0.5) / 1000 end
    local function snapshot()
        local items = {}
        local function push(e)
            if #items < 80 then items[#items + 1] = e end
        end
        for _, it in ipairs(worn) do
            if it.kind == "acc" then
                local a = it.adj or {}
                push({ k = "acc", i = it.id, t = it.typeId,
                    a = { r3(a.px), r3(a.py), r3(a.pz), r3(a.rx), r3(a.ry), r3(a.rz), r3(a.s or 1) } })
            elseif it.kind == "descacc" then
                push({ k = "lay", i = it.id, t = it.typeId })
            elseif it.kind == "prop" and X.CLASSIC[it.prop] then
                push({ k = "prop", i = it.id, p = it.prop })
            elseif it.kind == "prop" and SH.PROPT[it.prop] then
                local tid = (it.typeId == 79 and it.prop == "Head") and 79 or SH.PROPT[it.prop]
                push({ k = "lay", i = it.id, t = tid })
                push({ k = "prop", i = it.id, p = it.prop })
            elseif it.kind == "gear" then
                push({ k = "gear", i = it.id })
            end
        end
        -- skala badan (tinggi/lebar/...)
        if type(D.scale) == "table" and next(D.scale) then
            local s = {}
            for k, v in pairs(D.scale) do
                if type(v) == "number" then s[k] = r3(v) end
            end
            if next(s) then push({ k = "scale", s = s }) end
        end
        -- warna kulit
        if type(D.colors) == "table" and next(D.colors) then
            local c = {}
            for k, v in pairs(D.colors) do
                if typeof(v) == "Color3" then
                    c[k] = { r3(v.R), r3(v.G), r3(v.B) }
                end
            end
            if next(c) then push({ k = "col", c = c }) end
        end
        return items
    end

    local function cleanItems(list)
        local out = {}
        if type(list) ~= "table" then return out end
        for _, e in ipairs(list) do
            if #out >= 80 then break end
            if type(e) == "table" then
                if e.k == "scale" and type(e.s) == "table" then
                    local s = {}
                    for k, v in pairs(e.s) do
                        if type(k) == "string" and type(v) == "number" and v == v then
                            s[k] = math.clamp(v, 0.05, 5)
                        end
                    end
                    if next(s) then out[#out + 1] = { k = "scale", s = s } end
                elseif e.k == "col" and type(e.c) == "table" then
                    local c = {}
                    for k, v in pairs(e.c) do
                        if type(k) == "string" and type(v) == "table" then
                            local r, g, b = tonumber(v[1]), tonumber(v[2]), tonumber(v[3])
                            if r and g and b then
                                c[k] = {
                                    math.clamp(r, 0, 1), math.clamp(g, 0, 1), math.clamp(b, 0, 1)
                                }
                            end
                        end
                    end
                    if next(c) then out[#out + 1] = { k = "col", c = c } end
                else
                    local id = tonumber(e.i)
                    if id and id > 0 and id < 1e15 and id == math.floor(id) then
                        if e.k == "acc" then
                            local a = {}
                            if type(e.a) == "table" then
                                for n = 1, 7 do a[n] = tonumber(e.a[n]) end
                            end
                            out[#out + 1] = { k = "acc", i = id, a = a }
                        elseif e.k == "lay" then
                            out[#out + 1] = { k = "lay", i = id, t = tonumber(e.t) }
                        elseif e.k == "gear" then
                            out[#out + 1] = { k = "gear", i = id }
                        elseif e.k == "prop" and type(e.p) == "string"
                            and (X.CLASSIC[e.p] or X.bodyMap[e.p] or e.p == "Head" or e.p == "Face") then
                            out[#out + 1] = { k = "prop", i = id, p = e.p }
                        end
                    end
                end
            end
        end
        return out
    end
    local function adjOf(a)
        local function g(n, d, lo, hi)
            local v = a[n]
            if type(v) ~= "number" or v ~= v then return d end
            return math.clamp(v, lo, hi)
        end
        return { px = g(1, 0, -50, 50), py = g(2, 0, -50, 50), pz = g(3, 0, -50, 50),
            rx = g(4, 0, -360, 360), ry = g(5, 0, -360, 360), rz = g(6, 0, -360, 360), s = g(7, 1, 0.05, 10) }
    end

    local function clearRec(rec)
        if not rec then return end
        for _, o in ipairs(rec.objs) do pcall(function() o:Destroy() end) end
        for inst, r in pairs(rec.blank) do -- baju / celana klasik asli pemain itu dipulihkan
            if inst.Parent then pcall(function() inst[r[1]] = r[2] end) end
        end
        for inst, v in pairs(rec.hid or {}) do
            if inst.Parent then pcall(function() inst.Transparency = v end) end
        end
    end

    -- pasang satu paket outfit ke karakter pemain lain (hanya terlihat di layarmu)
    local function applyRec(plr, items, sig)
        local char = plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (hum and char:FindFirstChild("HumanoidRootPart")) then return nil end
        local rec = { sig = sig, char = char, objs = {}, blank = {}, hid = {} }
        local seenBody = {} -- cegah pasang ganda badan
        for _, e0 in ipairs(items) do
            local e = e0
            if e0.k == "lay" and SH.BODYT[e0.t or 0] then e = { k = "prop", i = e0.i, p = SH.BODYT[e0.t] } end
            local skipDup = false
            if e.k == "prop" and (X.bodyMap[e.p] or e.p == "Head" or e.p == "Face") then
                local key = tostring(e.p) .. ":" .. tostring(e.i)
                if seenBody[key] then
                    skipDup = true
                else
                    seenBody[key] = true
                end
            end
            if not skipDup then
            if plr.Character ~= char then break end -- pemain respawn saat item dimuat
            local okI, errI = pcall(function()
            if e.k == "acc" then
                local tpl = loadAccessory(e.i)
                if not (tpl and tpl:FindFirstChild("Handle")) then SH.lastErr = "gagal memuat aksesoris " .. tostring(e.i) end
                if tpl and tpl:FindFirstChild("Handle") then
                    if tpl:FindFirstChildWhichIsA("WrapLayer", true) then
                        local c = tpl:Clone()
                        pcall(function() c:SetAttribute("INORHub", true) end)
                        if X.weldLayered(c, char) then table.insert(rec.objs, c) else pcall(function() c:Destroy() end) end
                    else
                        local pit = { id = e.i, template = tpl, adj = adjOf(e.a) }
                        if attachAcc(pit, char) and pit.model then table.insert(rec.objs, pit.model) end
                    end
                end
            elseif e.k == "lay" then
                local lay = loadAccessory(e.i)
                if lay and lay:FindFirstChild("Handle") then
                    local c = lay:Clone()
                    pcall(function() c:SetAttribute("INORHub", true) end)
                    if X.weldLayered(c, char) then table.insert(rec.objs, c) else pcall(function() c:Destroy() end) end
                end
            elseif e.k == "prop" and X.bodyMap[e.p] then
                local tpl = X.loadBody(e.p, e.i)
                if tpl then
                    for _, name in ipairs(X.bodyMap[e.p]) do
                        local nat, t = char:FindFirstChild(name), tpl[name]
                        if nat and nat:IsA("BasePart") and t then
                            local c = t:Clone()
                            c.Name = "INORHub_R_" .. name
                            pcall(function()
                                c.CanCollide, c.CanTouch, c.CanQuery, c.Massless, c.Anchored = false, false, false, true, false
                                c.Transparency = 0
                                c.Size = t.Size * X.partScale(nat)
                                if not c:FindFirstChildWhichIsA("SurfaceAppearance") and c.TextureID == "" then c.Color = nat.Color end
                            end)
                            local w = Instance.new("Weld")
                            w.Part0, w.Part1 = nat, c
                            w.Parent = c
                            c.Parent = X.accFolder(char)
                            table.insert(rec.objs, c)
                            if rec.hid[nat] == nil then rec.hid[nat] = nat.Transparency end
                            nat.Transparency = 1
                        end
                    end
                else
                    SH.lastErr = "gagal memuat bagian badan " .. tostring(e.i)
                end
            elseif e.k == "prop" and e.p == "Head" then
                local head = char:FindFirstChild("Head")
                local tpl = X.loadHead(e.i)
                if head and head:IsA("BasePart") and tpl then
                    local c = tpl:Clone()
                    for _, d in ipairs(c:GetDescendants()) do
                        if d:IsA("JointInstance") or d:IsA("WeldConstraint") then pcall(function() d:Destroy() end) end
                    end
                    X.freezeFace(c)
                    c.Name = "INORHub_R_Head"
                    pcall(function()
                        c.CanCollide, c.CanTouch, c.CanQuery, c.Massless, c.Anchored = false, false, false, true, false
                        c.Transparency = 0
                        c.Size = tpl.Size * X.partScale(head)
                    end)
                    local w = Instance.new("Weld")
                    w.Part0, w.Part1 = head, c
                    w.Parent = c
                    c.Parent = X.accFolder(char)
                    table.insert(rec.objs, c)
                    if rec.hid[head] == nil then rec.hid[head] = head.Transparency end
                    head.Transparency = 1
                    for _, d in ipairs(head:GetChildren()) do
                        if d:IsA("Decal") and d.Name:sub(1, 8) ~= "INORHub_" and rec.hid[d] == nil then
                            rec.hid[d] = d.Transparency
                            d.Transparency = 1
                        end
                    end
                else
                    SH.lastErr = "gagal memuat kepala " .. tostring(e.i)
                end
            elseif e.k == "prop" and e.p == "Face" then
                local head = char:FindFirstChild("Head")
                SH.faceTpl = SH.faceTpl or {}
                local dec = SH.faceTpl[e.i]
                if dec == nil then
                    local okG, objs = pcall(function() return game:GetObjects("rbxassetid://" .. e.i) end)
                    if okG and type(objs) == "table" then
                        for _, o in ipairs(objs) do
                            if o:IsA("Decal") then dec = o break end
                            local f = o:FindFirstChildWhichIsA("Decal", true)
                            if f then dec = f break end
                        end
                    end
                    if dec then pcall(function() dec.Parent = nil end) end
                    SH.faceTpl[e.i] = dec or false
                end
                if head and dec then
                    for _, d in ipairs(head:GetChildren()) do
                        if d:IsA("Decal") and d.Name:sub(1, 8) ~= "INORHub_" and rec.hid[d] == nil then
                            rec.hid[d] = d.Transparency
                            d.Transparency = 1
                        end
                    end
                    local c = dec:Clone()
                    c.Name = "INORHub_R_Face"
                    pcall(function() c.Face = Enum.NormalId.Front c.Transparency = 0 end)
                    c.Parent = head
                    table.insert(rec.objs, c)
                end
            elseif e.k == "prop" and X.CLASSIC[e.p] then
                local tpl = X.loadClassic(e.i, e.p)
                if tpl then
                    local cls, tprop = X.CLASSIC[e.p][1], X.CLASSIC[e.p][2]
                    for _, ch in ipairs(char:GetChildren()) do
                        if ch.ClassName == cls and ch.Name:sub(1, 8) ~= "INORHub_" and rec.blank[ch] == nil then
                            local okG, cur = pcall(function() return ch[tprop] end)
                            if okG and cur ~= "" then
                                rec.blank[ch] = { tprop, cur }
                                pcall(function() ch[tprop] = "" end)
                            end
                        end
                    end
                    local c = tpl:Clone()
                    c.Name = "INORHub_R_" .. e.p
                    c.Parent = char
                    table.insert(rec.objs, c)
                end
            elseif e.k == "gear" then
                local okT, objs = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(e.i)) end)
                local tool
                if okT and type(objs) == "table" then
                    for _, o in ipairs(objs) do
                        if o:IsA("Tool") then tool = o break end
                        local t = o:FindFirstChildWhichIsA("Tool", true)
                        if t then tool = t break end
                    end
                end
                if tool then
                    local c = tool:Clone()
                    c.Name = "INORHub_R_Gear_" .. tostring(e.i)
                    pcall(function() c:SetAttribute("INORHub", true) end)
                    for _, d in ipairs(c:GetDescendants()) do
                        if d:IsA("BaseScript") and not d:IsA("LocalScript") then
                            pcall(function() d.Disabled = true end)
                        end
                    end
                    c.Parent = char
                    local oh = char:FindFirstChildOfClass("Humanoid")
                    if oh then pcall(function() oh:EquipTool(c) end) end
                    table.insert(rec.objs, c)
                else
                    SH.lastErr = "gagal memuat gear " .. tostring(e.i)
                end
            elseif e.k == "scale" and type(e.s) == "table" then
                local map = {
                    HeightScale = "BodyHeightScale", WidthScale = "BodyWidthScale", DepthScale = "BodyDepthScale",
                    HeadScale = "HeadScale", BodyTypeScale = "BodyTypeScale", ProportionScale = "BodyProportionScale",
                }
                for k, n in pairs(map) do
                    if type(e.s[k]) == "number" then
                        local v = hum:FindFirstChild(n)
                        if not (v and v:IsA("NumberValue")) then
                            v = Instance.new("NumberValue")
                            v.Name = n
                            v.Parent = hum
                        end
                        pcall(function() v.Value = e.s[k] end)
                    end
                end
            elseif e.k == "col" and type(e.c) == "table" then
                local parts = {
                    HeadColor = { "Head" },
                    TorsoColor = { "UpperTorso", "LowerTorso", "Torso" },
                    LeftArmColor = { "LeftUpperArm", "LeftLowerArm", "LeftHand", "Left Arm" },
                    RightArmColor = { "RightUpperArm", "RightLowerArm", "RightHand", "Right Arm" },
                    LeftLegColor = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "Left Leg" },
                    RightLegColor = { "RightUpperLeg", "RightLowerLeg", "RightFoot", "Right Leg" },
                }
                local bc = char:FindFirstChildOfClass("BodyColors")
                for prop, names in pairs(parts) do
                    local rgb = e.c[prop]
                    if type(rgb) == "table" and rgb[1] then
                        local col = Color3.new(rgb[1], rgb[2], rgb[3])
                        if bc then
                            pcall(function() bc[prop .. "3"] = col end)
                        end
                        for _, nm in ipairs(names) do
                            local p = char:FindFirstChild(nm)
                            if p and p:IsA("BasePart") then pcall(function() p.Color = col end) end
                        end
                    end
                end
            end
            end)
            if not okI then SH.lastErr = ("item %s: %s"):format(tostring(e.i), tostring(errI)) end
            end -- not skipDup
        end
        return rec
    end

    function SH.reconcile()
        if SH.busy then return end
        SH.busy = true
        local okR, errR = pcall(function()
            for uid, rec in pairs(SH.remote) do
                if not SH.view or not SH.want[uid] then
                    clearRec(rec)
                    SH.remote[uid] = nil
                end
            end
            if not SH.view then return end
            for uid, w in pairs(SH.want) do
                local plr = Players:GetPlayerByUserId(uid)
                if not plr then
                    SH.want[uid] = nil
                else
                    local rec = SH.remote[uid]
                    local ok = rec ~= nil and rec.sig == w.sig and plr.Character == rec.char
                    if ok then
                        for _, o in ipairs(rec.objs) do
                            if not o:IsDescendantOf(rec.char) then ok = false break end
                        end
                        for inst in pairs(rec.hid or {}) do
                            if inst.Parent and inst.Transparency ~= 1 then pcall(function() inst.Transparency = 1 end) end
                        end
                    end
                    if not ok and (w.n or 0) < 20 then
                        w.n = (w.n or 0) + 1
                        if rec then clearRec(rec) SH.remote[uid] = nil end
                        SH.remote[uid] = applyRec(plr, w.items, w.sig)
                    end
                end
            end
        end)
        if not okR then SH.lastErr = tostring(errR) end
        SH.busy = false
    end

    function SH.setWanted(players)
        local seen = {}
        for _, p in ipairs(players) do
            local uid = type(p) == "table" and tonumber(p.uid)
            if uid and uid ~= Player.UserId then
                local items = cleanItems(p.items)
                if #items > 0 then
                    local sig = HttpService:JSONEncode(items)
                    seen[uid] = true
                    local w = SH.want[uid]
                    if not w or w.sig ~= sig then SH.want[uid] = { items = items, sig = sig, n = 0 } end
                end
            end
        end
        for uid in pairs(SH.want) do
            if not seen[uid] then SH.want[uid] = nil end
        end
    end

    local function post(body)
        if not reqFn then return nil, "Executor tidak mendukung request HTTP" end
        local okE, enc = pcall(function() return HttpService:JSONEncode(body) end)
        if not okE then return nil, "Gagal menyiapkan data" end
        local ok, res = pcall(reqFn, { Url = SH.relay .. "/sync", Method = "POST",
            Headers = { ["Content-Type"] = "application/json" }, Body = enc })
        if not ok or type(res) ~= "table" then return nil, "Relay tidak bisa dihubungi: " .. tostring(res):sub(1, 70) end
        local code = res.StatusCode or res.Status_Code
        if not (res.Success == true or code == 200) then
            return nil, "Relay membalas kode " .. tostring(code) .. ": " .. tostring(res.Body or ""):sub(1, 70)
        end
        local okD, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
        if not okD or type(data) ~= "table" then return nil, "Balasan relay tidak valid" end
        return data
    end

    task.spawn(function()
        local last, lastSig, active = -100, nil, false
        while not UTIL.ready and ScreenGui.Parent do task.wait(0.2) end
        task.wait(2)
        while ScreenGui.Parent do
            task.wait(1)
            if SH.relay ~= "" and (SH.on or SH.view) then
                active = true
                local items = SH.on and snapshot() or {}
                local sig = HttpService:JSONEncode(items)
                local now = os.clock()
                if (SH.dirty or sig ~= lastSig or now - last >= SH.interval) and now - last >= 2 then
                    SH.dirty, last, lastSig = false, now, sig
                    local data, err = post({ room = roomId(), uid = Player.UserId, name = Player.Name,
                        share = SH.on, items = items })
                    if data then
                        SH.setWanted(SH.view and type(data.players) == "table" and data.players or {})
                        SH.reconcile()
                        local nGot, nShown = 0, 0
                        local bodyOut, bodyIn = 0, 0
                        for _, it in ipairs(items) do
                            if it.k == "lay" and SH.BODYT[it.t or 0] then bodyOut += 1 end
                        end
                        for _, w in pairs(SH.want) do
                            for _, it in ipairs(w.items) do
                                if (it.k == "lay" and SH.BODYT[it.t or 0]) or (it.k == "prop" and not X.CLASSIC[it.p]) then
                                    bodyIn += 1
                                end
                            end
                        end
                        for _ in pairs(SH.want) do nGot += 1 end
                        for _ in pairs(SH.remote) do nShown += 1 end
                        setSt(("Terhubung · kirim %d item (%d badan) · terima %d pemain (%d badan) · terpasang %d%s"):format(
                            #items, bodyOut, nGot, bodyIn, nShown, SH.lastErr and ("\nERR: " .. SH.lastErr) or ""))
                    else
                        setSt(err or "Gagal")
                    end
                end
            else
                if active and SH.relay ~= "" then -- semua dimatikan: hapus datamu dari relay satu kali
                    active = false
                    post({ room = roomId(), uid = Player.UserId, name = Player.Name, share = false, items = {} })
                end
                if next(SH.want) then SH.want = {} end
                SH.reconcile()
                if SH.relay == "" then
                    setSt("URL relay belum diisi di dalam script")
                else
                    setSt("Nonaktif")
                end
            end
        end
    end)
    task.spawn(function()
        while ScreenGui.Parent do
            task.wait(2)
            if SH.view and next(SH.want) then SH.reconcile() end
        end
    end)
    ScreenGui.Destroying:Connect(function()
        for _, rec in pairs(SH.remote) do clearRec(rec) end
        SH.remote, SH.want = {}, {}
        if SH.relay ~= "" and reqFn then
            task.spawn(post, { room = roomId(), uid = Player.UserId, name = Player.Name, share = false, items = {} })
        end
    end)
end)
UTIL.slice()
if not okSh then warn("[INORHub] fitur BAGIKAN KATALOG gagal dimuat: " .. tostring(errSh)) end
end

local okC, errC = pcall(buildClothesPage)
if not okC then
    -- tab lain tetap jalan; pesan error ditampilkan di tab CLOTHES supaya mudah dilaporkan
    warn("[INORHub] tab CLOTHES gagal dibuat: " .. tostring(errC))
    if not pages[5] then
        pages[5] = new("Frame", {
            Size = UDim2.new(1, -16, 0, PAGE_H), Position = UDim2.new(0, 8, 0, PAGE_Y),
            BackgroundTransparency = 1, Visible = false,
        }, Main)
    end
    local el = label(pages[5], "Tab CLOTHES gagal dimuat:\n" .. tostring(errC), 11, C.accent2)
    el.Size = UDim2.new(1, -16, 0, 140)
    el.Position = UDim2.new(0, 8, 0, 8)
    el.TextWrapped = true
    el.TextYAlignment = Enum.TextYAlignment.Top
end
end

task.wait()
-- PAGE 6: EMOTE (emote, animasi, set CUSTOM). Efek hanya di layarmu. Dibungkus fungsi sendiri (batas 200 local)
do
local function buildEmotePage()
local PageEmote = new("ScrollingFrame", {
    Size = UDim2.new(1, -16, 0, PAGE_H), Position = UDim2.new(0, 8, 0, PAGE_Y),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.accent, CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
}, Main)
UTIL.slice()
pages[6] = PageEmote
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, PageEmote)
new("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, PageEmote)

-- konstanta
local DATA_FILE   = "INORHub/INORHub_Emote.json" -- favorit, set custom, pengaturan
local EMOTE_CACHE = "INORHub/INORHub_EmoteList.json" -- cache daftar emote
local ANIM_CACHE  = "INORHub/INORHub_AnimList.json" -- cache daftar paket animasi
local MAP_CACHE   = "INORHub/INORHub_AnimMap.json" -- cache isi paket animasi (id animasi per slot)
local BASE_URL    = "https://raw.githubusercontent.com/7yd7/sniper-Emote/refs/heads/test/"
local URL_EMOTE   = BASE_URL .. "EmoteSniper.json"
local URL_ANIM    = BASE_URL .. "AnimationSniper.json"
local URL_ANIM2   = BASE_URL .. "AnimationSniperoffsale.json"

local SLOTS = {
    { "idle", "Animation1", "IDLE 1" }, { "idle", "Animation2", "IDLE 2" },
    { "walk", "WalkAnim", "WALK" }, { "run", "RunAnim", "RUN" },
    { "jump", "JumpAnim", "JUMP" }, { "fall", "FallAnim", "FALL" },
    { "climb", "ClimbAnim", "CLIMB" }, { "swimidle", "SwimIdle", "SWIM IDLE" },
    { "swim", "Swim", "SWIM" },
}

-- state
local E = {
    emotes = {}, anims = {}, owned = {},
    fav = nil,
    favAnims = {},
    custom = nil,
    cfg = { speed = 1, autoReload = true, randomSrc = 1, last = nil },
    walkOn = false, speedOn = false,
    mapCache = {}, resolveCache = {},
    favSetE = {}, favSetA = {},
    sel = nil, -- item terpilih (untuk mengisi slot custom)
    track = nil, preview = nil, previewKey = nil,
    snap = nil, snapChar = nil,
    activeName = nil, applying = false, loading = false,
}

-- utilitas
UTIL.slice()
local function fmtId(v)
    if type(v) == "number" then return string.format("%.0f", v) end
    return (tostring(v or ""):gsub("%D", ""))
end

local function trailingId(s)
    return tostring(s or ""):match("(%d+)%s*$") or ""
end

local function cleanName(n)
    n = tostring(n or "")
    n = n:gsub("%s*%-%s*⭐%s*$", "")
    return n
end

local function trim(s)
    s = tostring(s or "")
    s = s:gsub("^%s+", "")
    s = s:gsub("%s+$", "")
    return s
end

local function smartMatch(name, term)
    name = tostring(name or ""):lower()
    for w in term:gmatch("%S+") do
        if not name:find(w, 1, true) then return false end
    end
    return true
end

UTIL.slice()
local function readJson(path)
    if not (readfile and isfile) then return nil end
    local ok, data = pcall(function()
        if not isfile(path) then return nil end
        return HttpService:JSONDecode(readfile(path))
    end)
    if ok then return data end
    return nil
end

local function writeJson(path, data)
    if not writefile then return false end
    return (pcall(function() writefile(path, HttpService:JSONEncode(data)) end))
end

-- baris status di atas halaman
local statusLbl = label(PageEmote, "", 10, C.sub)
statusLbl.Font = Enum.Font.GothamMedium
statusLbl.Size = UDim2.new(1, 0, 0, 26)
statusLbl.TextWrapped = true
statusLbl.TextYAlignment = Enum.TextYAlignment.Top
statusLbl.LayoutOrder = 1
statusLbl.Visible = false

local statusTok = 0
local function say(text, color)
    statusTok = statusTok + 1
    local my = statusTok
    statusLbl.Text = tostring(text)
    statusLbl.TextColor3 = color or C.sub
    statusLbl.Visible = true
    task.delay(6, function()
        if my == statusTok and statusLbl.Parent then
            statusLbl.Visible = false
        end
    end)
end

-- jaringan
UTIL.slice()
local function looksHtml(b)
    local low = b:sub(1, 120):lower()
    return low:find("<!doctype", 1, true) ~= nil or low:find("<html", 1, true) ~= nil
end

local function fetch(url)
    local Http = UTIL.Lib.try("Http") -- lib jaringan: cache + retry
    if Http then
        local body = Http.get(url, { ttl = 60, headers = { ["User-Agent"] = "Roblox/WinInet" } })
        if body and not looksHtml(body) then return body end
        return nil
    end
    local req = request or http_request or (syn and syn.request)
    if type(req) == "function" then
        local ok, res = pcall(req, { Url = url, Method = "GET", Headers = { ["User-Agent"] = "Roblox/WinInet" } })
        if ok and type(res) == "table" and (res.StatusCode == 200 or res.Status == 200)
            and type(res.Body) == "string" and #res.Body > 0 and not looksHtml(res.Body) then
            return res.Body
        end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" and #body > 0 and not looksHtml(body) then return body end
    return nil
end

local function decodeData(body)
    if not body then return nil end
    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok or type(data) ~= "table" then return nil end
    if type(data.data) == "table" then return data.data end
    return data
end

local function parseEmotes(arr)
    local out, seen = {}, {}
    for _, it in pairs(arr) do
        local id = type(it) == "table" and tonumber(it.id)
        if id and id > 0 and not seen[id] then
            seen[id] = true
            out[#out + 1] = { id = id, name = tostring(it.name or ("Emote_" .. fmtId(id))) }
        end
    end
    return out
end

UTIL.slice()
local function parseAnims(arr, out, seen)
    for _, it in pairs(arr) do
        local id = type(it) == "table" and tonumber(it.id)
        if id and id > 0 and not seen[id] then
            seen[id] = true
            out[#out + 1] = { id = id, name = tostring(it.name or ("Animation_" .. fmtId(id))), bundledItems = it.bundledItems }
        end
    end
    return out
end

-- penyimpanan
local function newPages()
    return { Sets = { Default = {} }, Order = { "Default" }, Selected = "Default" }
end
E.fav = newPages()
E.custom = { Sets = {}, Order = {}, Selected = nil }

local function animKey(it)
    if it.isCustomSet or (tonumber(it.id) or 0) < 0 then
        return "c:" .. tostring(it.customSetName or it.name)
    end
    return fmtId(it.id)
end

local function rebuildFavSets()
    E.favSetE, E.favSetA = {}, {}
    for _, f in ipairs(E.fav.Sets[E.fav.Selected] or {}) do E.favSetE[fmtId(f.id)] = true end
    for _, f in ipairs(E.favAnims) do E.favSetA[animKey(f)] = true end
end

UTIL.slice()
local saveTok = 0
local function saveData()
    saveTok = saveTok + 1
    local my = saveTok
    task.delay(0.5, function()
        if my ~= saveTok then return end
        writeJson(DATA_FILE, { version = 1, cfg = E.cfg, fav = E.fav, favAnims = E.favAnims, custom = E.custom })
    end)
end

local function saveMapCache()
    writeJson(MAP_CACHE, E.mapCache)
end

local function uniqueName(tbl, base)
    if not tbl[base] then return base end
    local i = 2
    while tbl[base .. " (" .. i .. ")"] do i = i + 1 end
    return base .. " (" .. i .. ")"
end

local function normSet(src)
    local set = {}
    for _, s in ipairs(SLOTS) do
        local v = nil
        if type(src) == "table" and type(src[s[1]]) == "table" then v = src[s[1]][s[2]] end
        local str = (v ~= nil and v ~= false) and fmtId(v) or ""
        if str == "" then str = "0" end
        set[s[1]] = set[s[1]] or {}
        set[s[1]][s[2]] = str
    end
    if type(src) == "table" then
        for cat, anims in pairs(src) do
            if cat ~= "__meta" and type(anims) == "table" then
                for name, v in pairs(anims) do
                    if not (set[cat] and set[cat][name]) then
                        local str = fmtId(v)
                        if str ~= "" and str ~= "0" then
                            set[cat] = set[cat] or {}
                            set[cat][name] = str
                        end
                    end
                end
            end
        end
    end
    return set
end

UTIL.slice()
local function setIsEmpty(set)
    for _, s in ipairs(SLOTS) do
        if set[s[1]] and set[s[1]][s[2]] ~= "0" then return false end
    end
    return true
end

local function addCustomSet(name, data)
    name = uniqueName(E.custom.Sets, name)
    E.custom.Sets[name] = normSet(data)
    E.custom.Order[#E.custom.Order + 1] = name
    return name
end

local function mergePages(src)
    if type(src) ~= "table" then return 0 end
    local sets = src.Sets
    if type(sets) ~= "table" then
        if #src > 0 then sets = { Default = src } else return 0 end
    end
    local added = 0
    for name, list in pairs(sets) do
        if type(name) == "string" and type(list) == "table" then
            local dst = E.fav.Sets[name]
            if not dst then
                dst = {}
                E.fav.Sets[name] = dst
                E.fav.Order[#E.fav.Order + 1] = name
            end
            local have = {}
            for _, f in ipairs(dst) do have[fmtId(f.id)] = true end
            for _, f in ipairs(list) do
                local idn = type(f) == "table" and tonumber(f.id)
                if idn and idn > 0 and not have[fmtId(idn)] then
                    have[fmtId(idn)] = true
                    dst[#dst + 1] = { id = idn, name = cleanName(f.name) ~= "" and cleanName(f.name) or ("Emote_" .. fmtId(idn)) }
                    added = added + 1
                end
            end
        end
    end
    return added
end

UTIL.slice()
local function mergeFavAnims(list)
    if type(list) ~= "table" then return 0 end
    local added = 0
    local have = {}
    for _, f in ipairs(E.favAnims) do have[animKey(f)] = true end
    for _, f in ipairs(list) do
        if type(f) == "table" and f.id ~= nil then
            local nm = cleanName(f.name)
            local isC = (f.isCustomSet or (tonumber(f.id) or 0) < 0) and true or nil
            local entry = {
                id = tonumber(f.id) or 0, name = nm, bundledItems = f.bundledItems,
                isCustomSet = isC, customSetName = isC and (f.customSetName and cleanName(f.customSetName) or nm) or nil,
            }
            local k = animKey(entry)
            if (isC or entry.id > 0) and not have[k] then
                have[k] = true
                E.favAnims[#E.favAnims + 1] = entry
                added = added + 1
            end
        end
    end
    return added
end

task.wait()
local function mergeCustom(src)
    if type(src) ~= "table" then return 0 end
    local sets = src.Sets or src
    if type(sets) ~= "table" then return 0 end
    local order = {}
    if type(src.Order) == "table" then
        for _, n in ipairs(src.Order) do order[#order + 1] = n end
    end
    for n in pairs(sets) do
        local dup = false
        for _, o in ipairs(order) do if o == n then dup = true break end end
        if not dup then order[#order + 1] = n end
    end
    local added = 0
    for _, n in ipairs(order) do
        local data = sets[n]
        if type(n) == "string" and type(data) == "table" and n ~= "Default" then
            local norm = normSet(data)
            local same = false
            local ex = E.custom.Sets[n]
            if ex then
                same = true
                for _, s in ipairs(SLOTS) do
                    if ex[s[1]][s[2]] ~= norm[s[1]][s[2]] then same = false break end
                end
            end
            if not same then
                addCustomSet(n, data)
                added = added + 1
            end
        end
    end
    return added
end

UTIL.slice()
local function sanitize()
    if type(E.fav) ~= "table" or type(E.fav.Sets) ~= "table" then E.fav = newPages() end
    if type(E.fav.Sets.Default) ~= "table" then E.fav.Sets.Default = {} end
    local order, seen = { "Default" }, { Default = true }
    if type(E.fav.Order) == "table" then
        for _, n in ipairs(E.fav.Order) do
            if E.fav.Sets[n] and not seen[n] then seen[n] = true order[#order + 1] = n end
        end
    end
    for n in pairs(E.fav.Sets) do
        if not seen[n] then seen[n] = true order[#order + 1] = n end
    end
    E.fav.Order = order
    if type(E.fav.Selected) ~= "string" or not E.fav.Sets[E.fav.Selected] then E.fav.Selected = "Default" end
    if type(E.favAnims) ~= "table" then E.favAnims = {} end

    if type(E.custom) ~= "table" or type(E.custom.Sets) ~= "table" then
        E.custom = { Sets = {}, Order = {}, Selected = nil }
    end
    local corder, cseen, csets = {}, {}, {}
    local srcOrder = type(E.custom.Order) == "table" and E.custom.Order or {}
    for _, n in ipairs(srcOrder) do
        if type(E.custom.Sets[n]) == "table" and not cseen[n] then
            cseen[n] = true
            corder[#corder + 1] = n
        end
    end
    for n, d in pairs(E.custom.Sets) do
        if type(n) == "string" and type(d) == "table" and not cseen[n] then
            cseen[n] = true
            corder[#corder + 1] = n
        end
    end
    for _, n in ipairs(corder) do csets[n] = normSet(E.custom.Sets[n]) end
    E.custom.Sets, E.custom.Order = csets, corder
    if #E.custom.Order == 0 then
        E.custom.Sets["Custom 1"] = normSet(nil)
        E.custom.Order[1] = "Custom 1"
    end
    if not E.custom.Selected or not E.custom.Sets[E.custom.Selected] then E.custom.Selected = E.custom.Order[1] end

    local sp = tonumber(E.cfg.speed)
    if not sp or sp <= 0 then sp = 1 end
    E.cfg.speed = sp
    if E.cfg.autoLoadV2 ~= true then -- sekali saja: nyalakan auto load untuk data lama
        E.cfg.autoLoadV2 = true
        E.cfg.autoReload = true
    end
    E.cfg.autoReload = E.cfg.autoReload and true or false
    E.cfg.randomSrc = (E.cfg.randomSrc == 2) and 2 or 1
    if type(E.cfg.last) ~= "table" then E.cfg.last = nil end
end

UTIL.slice()
local function migrate7yd7()
    if not (readfile and isfile) then return false end
    local any = false
    local def = readJson("FavoriteEmotes.json")
    if type(def) == "table" then mergePages({ Sets = { Default = def } }) any = true end
    local pg = readJson("7yd7/EmotePages.json")
    if type(pg) == "table" then mergePages(pg) any = true end
    local fa = readJson("FavoriteAnimations.json")
    if type(fa) == "table" then mergeFavAnims(fa) any = true end
    local ca = readJson("7yd7/CustomAnimations.json")
    if type(ca) == "table" then mergeCustom(ca) any = true end
    return any
end

local migrated = false
local function loadData()
    local d = readJson(DATA_FILE)
    if type(d) == "table" then
        if type(d.cfg) == "table" then
            for k, v in pairs(d.cfg) do E.cfg[k] = v end
        end
        if type(d.fav) == "table" then E.fav = d.fav end
        if type(d.favAnims) == "table" then E.favAnims = d.favAnims end
        if type(d.custom) == "table" then E.custom = d.custom end
    else
        migrated = migrate7yd7()
    end
    sanitize()
    rebuildFavSets()
    if migrated then saveData() end
    local mc = readJson(MAP_CACHE)
    if type(mc) == "table" then E.mapCache = mc end
end

-- daftar emote & paket animasi
UTIL.slice()
local function loadLists()
    local ce = readJson(EMOTE_CACHE)
    if type(ce) == "table" then
        local l = parseEmotes(ce)
        if #l > 0 then E.emotes = l end
    end
    local ca = readJson(ANIM_CACHE)
    if type(ca) == "table" then
        E.anims = parseAnims(ca, {}, {})
    end
    if #E.emotes == 0 then
        E.emotes = {
            { id = 3360686498, name = "Stadium" }, { id = 3360692915, name = "Tilt" },
            { id = 3576968026, name = "Shrug" }, { id = 3360689775, name = "Salute" },
        }
    end
end

local LIST_META = "INORHub/INORHub_ListMeta.json" -- kapan daftar terakhir diunduh
local LIST_TTL = 12 * 3600
local function listsFresh()
    if #E.anims == 0 or #E.emotes <= 4 then return false end
    local m = readJson(LIST_META)
    local t = (type(m) == "table") and tonumber(m.t) or nil
    return t ~= nil and os.time() >= t and os.time() - t < LIST_TTL
end

local function fetchLists(manual)
    if E.loading then return end
    if not manual and listsFresh() then return end -- cache masih baru: hemat jaringan & CPU saat loading
    E.loading = true
    task.spawn(function()
        while not UTIL.ready and ScreenGui.Parent do task.wait(0.2) end
        task.wait(3) -- beri waktu UI tampil dulu
        local gotE, gotA = false, false
        for attempt = 1, 4 do
            if not gotE then
                local body = fetch(URL_EMOTE)
                task.wait()
                local arr = decodeData(body)
                task.wait()
                if arr then
                    local l = parseEmotes(arr)
                    task.wait()
                    if #l > 0 then
                        E.emotes, gotE = l, true
                        writeJson(EMOTE_CACHE, l)
                        task.wait()
                        if E.refreshEmotes then E.refreshEmotes() end
                    end
                end
            end
            if not gotA then
                local b1 = fetch(URL_ANIM)
                task.wait()
                local a1 = decodeData(b1)
                task.wait()
                local b2 = fetch(URL_ANIM2)
                task.wait()
                local a2 = decodeData(b2)
                task.wait()
                if a1 or a2 then
                    local out, seen = {}, {}
                    if a1 then parseAnims(a1, out, seen) end
                    task.wait()
                    if a2 then parseAnims(a2, out, seen) end
                    task.wait()
                    if #out > 0 then
                        E.anims, gotA = out, true
                        writeJson(ANIM_CACHE, out)
                        task.wait()
                        if E.refreshAnims then E.refreshAnims() end
                    end
                end
            end
            if gotE and gotA then break end
            if attempt < 4 then task.wait(2 * attempt) end
        end
        E.loading = false
        if gotE and gotA then
            writeJson(LIST_META, { t = os.time() })
            say("Daftar dimuat: " .. #E.emotes .. " emote, " .. #E.anims .. " paket animasi", C.on)
        elseif gotE or gotA then
            say("Sebagian daftar gagal dimuat, memakai cache yang ada", C.orange)
        elseif manual or #E.anims == 0 then
            say("Gagal memuat daftar (cek koneksi / executor). Cache dipakai kalau ada.", C.orange)
        end
        if E.refreshInfo then E.refreshInfo() end
    end)
end

-- karakter / track
UTIL.slice()
local function charHum()
    local c = UTIL.char()
    if not c then return nil end
    local h = c:FindFirstChildOfClass("Humanoid")
    if not h then return nil end
    return c, h
end

local function inTool(tr)
    local a = tr.Animation
    local cur = a and a.Parent
    while cur do
        if cur:IsA("Tool") then return true end
        cur = cur.Parent
    end
    return false
end

local function toolAnimIds()
    local set = {}
    local function add(container)
        if not container then return end
        for _, tool in ipairs(container:GetChildren()) do
            if tool:IsA("Tool") then
                for _, o in ipairs(tool:GetDescendants()) do
                    if o:IsA("Animation") then
                        local id = trailingId(o.AnimationId)
                        if id ~= "" and id ~= "0" then set[id] = true end
                    end
                end
            end
        end
    end
    add(UTIL.char())
    add(Player:FindFirstChild("Backpack"))
    return set
end

UTIL.slice()
local function isDancing(char, tr)
    local animate = char and char:FindFirstChild("Animate")
    local a = tr and tr.Animation
    if not (animate and a) then return false end
    if inTool(tr) then return false end
    local id = trailingId(a.AnimationId)
    if toolAnimIds()[id] then return false end
    local tools = animate:FindFirstChild("Tools")
    if tools then
        for _, o in ipairs(tools:GetDescendants()) do
            if o:IsA("Animation") and trailingId(o.AnimationId) == id then return false end
        end
    end
    for _, holder in ipairs(animate:GetChildren()) do
        if holder:IsA("StringValue") then
            for _, an in ipairs(holder:GetChildren()) do
                if an:IsA("Animation") and trailingId(an.AnimationId) == id then return false end
            end
        end
    end
    return true
end

local function stopCustom()
    if E.track then
        pcall(function() E.track:Stop() end)
        E.track = nil
    end
end

UTIL.slice()
local function stopPreview()
    if E.preview then
        pcall(function() E.preview:Stop() end)
        E.preview = nil
    end
    E.previewKey = nil
end

local function stopDance()
    local c, h = charHum()
    if not h then return end
    for _, t in ipairs(h:GetPlayingAnimationTracks()) do
        local ok, dancing = pcall(isDancing, c, t)
        if ok and dancing then pcall(function() t:Stop() end) end
    end
end

local function customPlay(h, animId)
    stopCustom()
    stopDance()
    local animator = h:FindFirstChildOfClass("Animator")
    if not animator then return false end
    local a = Instance.new("Animation")
    a.AnimationId = "rbxassetid://" .. tostring(animId)
    local ok, tr = pcall(function() return animator:LoadAnimation(a) end)
    if not ok or not tr then return false end
    E.track = tr -- diset sebelum Play supaya hook tidak memprosesnya lagi
    tr.Priority = Enum.AnimationPriority.Action
    tr.Looped = true
    tr:Play()
    if E.speedOn then pcall(function() tr:AdjustSpeed(E.cfg.speed) end) end
    return true
end

UTIL.slice()
local function onPlayed(char, hum, tr)
    if not (E.walkOn or E.speedOn) then return end
    if tr == E.track or tr == E.preview then return end
    if char ~= UTIL.char() then return end
    if char:FindFirstChildOfClass("Tool") then return end
    local okD, dancing = pcall(isDancing, char, tr)
    if not okD or not dancing then return end
    local id = trailingId(tr.Animation.AnimationId)
    if id == "" or id == "0" then return end
    if E.track and E.track.IsPlaying and trailingId(E.track.Animation.AnimationId) == id then return end
    customPlay(hum, id)
end

task.wait()
local function resolveEmoteAnimId(emoteId)
    local idStr = fmtId(emoteId)
    if idStr == "" then return nil end
    if E.resolveCache[idStr] then return E.resolveCache[idStr] end
    local function findAnim(obj)
        if obj:IsA("Animation") then
            local a = trailingId(obj.AnimationId)
            if a ~= "" and a ~= "0" then return a end
        end
        for _, ch in ipairs(obj:GetChildren()) do
            local f = findAnim(ch)
            if f then return f end
        end
        return nil
    end
    local result = idStr
    for _, url in ipairs({ "rbxassetid://" .. idStr, "http://www.roblox.com/asset/?id=" .. idStr }) do
        local ok, objs = pcall(function() return game:GetObjects(url) end)
        if ok and type(objs) == "table" and #objs > 0 then
            local found = nil
            for _, o in ipairs(objs) do
                if not found then
                    local okF, f = pcall(findAnim, o)
                    if okF then found = f end
                end
                pcall(function() o:Destroy() end)
            end
            if found then result = found end
            break
        end
    end
    E.resolveCache[idStr] = result
    return result
end

UTIL.slice()
local function lookupName(id)
    local ok, info = pcall(function()
        return game:GetService("MarketplaceService"):GetProductInfo(tonumber(id))
    end)
    if ok and type(info) == "table" and info.Name then return tostring(info.Name) end
    return "Emote_" .. fmtId(id)
end

-- putar emote
local function playEmote(item)
    local _, h = charHum()
    if not h then say("Karakter tidak ada", C.orange) return end
    if h.RigType == Enum.HumanoidRigType.R6 then
        say("Emote hanya untuk karakter R15 (karaktermu R6)", C.orange)
        return
    end
    task.spawn(function()
        stopCustom()
        stopDance()
        stopPreview()
        local ok, a, b = pcall(function() return h:PlayEmoteAndGetAnimTrackById(tonumber(item.id) or 0) end)
        local played = ok and (a == true or typeof(a) == "Instance" or typeof(b) == "Instance")
        if played then
            say("Memutar: " .. item.name, C.on)
            return
        end
        local aid = resolveEmoteAnimId(item.id)
        if aid and customPlay(h, aid) then
            say("Memutar (mode cadangan): " .. item.name, C.on)
            return
        end
        say("Gagal memutar emote ini (mungkin tidak bisa dipakai di game ini)", C.orange)
    end)
end

UTIL.slice()
local function stopAllEmotes()
    stopCustom()
    stopPreview()
    stopDance()
end

-- paket animasi
local function resolveMappings(bundled)
    local out = {}
    for _, assetIds in pairs(bundled) do
        if type(assetIds) ~= "table" then assetIds = { assetIds } end
        for _, assetId in pairs(assetIds) do
            local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. fmtId(assetId)) end)
            if ok and type(objs) == "table" then
                local function walk(parent)
                    for _, ch in ipairs(parent:GetChildren()) do
                        if ch:IsA("Animation") then
                            local ws = {}
                            for _, w in ipairs(ch:GetChildren()) do
                                if w:IsA("NumberValue") and w.Name == "Weight" then ws[#ws + 1] = w.Value end
                            end
                            out[#out + 1] = { category = parent.Name, name = ch.Name, animationId = ch.AnimationId, weights = ws }
                        elseif #ch:GetChildren() > 0 then
                            walk(ch)
                        end
                    end
                end
                for _, o in ipairs(objs) do
                    pcall(walk, o)
                    pcall(function() o:Destroy() end)
                end
            end
        end
    end
    return out
end

UTIL.slice()
local function getMappings(item)
    local key = fmtId(item.id)
    local cached = E.mapCache[key]
    if type(cached) == "table" and cached.v == 2 and type(cached.list) == "table" and #cached.list > 0 then
        return cached.list
    end
    if type(item.bundledItems) ~= "table" then return nil end
    local list = resolveMappings(item.bundledItems)
    if #list > 0 then
        E.mapCache[key] = { v = 2, list = list }
        task.spawn(saveMapCache)
    end
    return list
end

local function customMappings(setName)
    local set = E.custom.Sets[setName]
    if not set then return {} end
    local list, known = {}, {}
    for _, s in ipairs(SLOTS) do
        known[s[1] .. "." .. s[2]] = true
        local v = set[s[1]] and set[s[1]][s[2]]
        if v and v ~= "0" and v ~= "" then
            list[#list + 1] = { category = s[1], name = s[2], animationId = "rbxassetid://" .. v }
        end
    end
    for cat, anims in pairs(set) do
        if type(anims) == "table" then
            for name, v in pairs(anims) do
                if not known[cat .. "." .. name] and v ~= "0" and v ~= "" then
                    list[#list + 1] = { category = cat, name = name, animationId = "rbxassetid://" .. v }
                end
            end
        end
    end
    return list
end

UTIL.slice()
local function mappingsOf(item)
    if item.isCustomSet or (tonumber(item.id) or 0) < 0 then
        return customMappings(item.customSetName or item.name)
    end
    return getMappings(item)
end

local function findFolder(animate, name)
    local f = animate:FindFirstChild(name)
    if f then return f end
    local low = tostring(name):lower()
    for _, ch in ipairs(animate:GetChildren()) do
        if ch.Name:lower() == low then return ch end
    end
    return nil
end

local function setAnimObj(obj, animId, weights)
    obj.AnimationId = animId
    if weights ~= nil then
        for _, ch in ipairs(obj:GetChildren()) do
            if ch:IsA("NumberValue") and ch.Name == "Weight" then ch:Destroy() end
        end
        for _, w in ipairs(weights) do
            local nv = Instance.new("NumberValue")
            nv.Name = "Weight"
            nv.Value = w
            nv.Parent = obj
        end
    end
end

UTIL.slice()
local function writeMappings(animate, maps)
    local byCat = {}
    for _, m in ipairs(maps) do
        local key = tostring(m.category):lower()
        local g = byCat[key]
        if not g then
            g = { folder = m.category, items = {} }
            byCat[key] = g
        end
        g.items[tostring(m.name):lower()] = m
    end
    for _, g in pairs(byCat) do
        local folder = findFolder(animate, g.folder)
        if folder then
            local pending = {}
            for k, m in pairs(g.items) do pending[k] = m end
            for _, obj in ipairs(folder:GetChildren()) do
                if obj:IsA("Animation") then
                    local key = obj.Name:lower()
                    local m = pending[key]
                    if m then
                        pending[key] = nil
                        setAnimObj(obj, m.animationId, m.weights)
                        if obj.Name ~= m.name then obj.Name = m.name end
                    else
                        obj:Destroy()
                    end
                end
            end
            for _, m in pairs(pending) do
                local obj = Instance.new("Animation")
                obj.Name = m.name
                setAnimObj(obj, m.animationId, m.weights)
                obj.Parent = folder
            end
        end
    end
end

-- simpan animasi bawaan karakter (sekali per karakter) supaya bisa di-RESET
UTIL.slice()
local function snapshotAnimate(char, animate)
    if E.snap and E.snapChar == char then return end
    local snap = {}
    for _, folder in ipairs(animate:GetChildren()) do
        local list = {}
        for _, a in ipairs(folder:GetChildren()) do
            if a:IsA("Animation") then
                local ws = {}
                for _, w in ipairs(a:GetChildren()) do
                    if w:IsA("NumberValue") and w.Name == "Weight" then ws[#ws + 1] = w.Value end
                end
                list[#list + 1] = { name = a.Name, id = a.AnimationId, weights = ws }
            end
        end
        if #list > 0 then snap[folder.Name] = list end
    end
    E.snap, E.snapChar = snap, char
end

-- PATCH ANIMASI: animasi bawaan game disimpan SEBELUM bundle / ApplyDescription menimpa folder Animate
-- (dulu disimpan baru saat paket animasi dipasang -> yang tersimpan sudah animasi hasil timpaan, jadi
-- RESET BAWAAN tidak mengembalikan animasi game yang sebenarnya).
function UTIL.snapAnimate(char)
    local animate = char and char:FindFirstChild("Animate")
    if animate then snapshotAnimate(char, animate) end
end

UTIL.AK.PACK_KEYS = { idle = "Idle", walk = "Walk", run = "Run", jump = "Jump", fall = "Fall", climb = "Climb",
    swim = "Swim", swimidle = "SwimIdle", sit = "Sit" }
function UTIL.AK.packIds(maps, isR6)
    local ids = UTIL.AK.resolveIds(nil, nil, isR6)
    if type(maps) == "table" and not isR6 then -- PATCH v15: paket animasi katalog = R15, jangan dipakai di rig R6
        local got = {}
        for _, m in ipairs(maps) do
            local key = UTIL.AK.PACK_KEYS[tostring(m.category):lower():gsub("[%s_%-]", "")]
            if key and not got[key] and tostring(m.animationId or "") ~= "" then
                got[key] = true
                ids[key] = m.animationId
            end
        end
    end
    return ids
end

UTIL.slice()
local function kickAnimate(animate, hum, maps)
    local char = animate.Parent
    for _, t in ipairs(hum:GetPlayingAnimationTracks()) do pcall(function() t:Stop(0) end) end
    pcall(function() animate.Disabled = true end)
    task.wait(0.1)
    pcall(function() animate.Disabled = false end)
    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Landed) end)
    task.delay(1.2, function()
        if not (char and char.Parent and hum.Parent and isAlive(hum)) then return end
        if UTIL.AK.countTracks(hum) > 0 then return end
        local an2 = char:FindFirstChild("Animate")
        if an2 then
            pcall(function() an2.Disabled = true end)
            task.wait(0.1)
            pcall(function() an2.Disabled = false end)
        end
        task.wait(1)
        if char.Parent and hum.Parent and isAlive(hum) and UTIL.AK.countTracks(hum) == 0 then
            UTIL.AK.startFallbackAnim(char, hum, UTIL.AK.packIds(maps, hum.RigType == Enum.HumanoidRigType.R6))
        end
    end)
end

local function applyAnim(item, silent)
    if E.applying then return false end
    local c, h = charHum()
    local animate = c and c:FindFirstChild("Animate")
    if not (c and h and animate) then
        say("Animate / Humanoid tidak ditemukan", C.orange)
        return false
    end
    -- PATCH v15: paket animasi katalog berisi animasi R15. Ditulis ke Animate karakter R6 (yang sekarang tidak
    -- diganti paksa lagi) animasi R15 tidak bisa jalan -> animasi jalan/idle hilang. Jadi R6 dibiarkan pakai bawaan map.
    if h.RigType == Enum.HumanoidRigType.R6 then
        if not silent then say("Paket animasi hanya untuk karakter R15 (kamu R6) - animasi bawaan map dipertahankan", C.orange) end
        return false
    end
    E.applying = true
    local ok, res = pcall(function()
        local maps = mappingsOf(item)
        if not maps or #maps == 0 then
            if item.isCustomSet or (tonumber(item.id) or 0) < 0 then
                say("Set custom \"" .. tostring(item.name) .. "\" kosong / sudah dihapus. Isi slot dulu.", C.orange)
            else
                say("Paket animasi gagal dimuat (tidak ada data)", C.orange)
            end
            return false
        end
        if UTIL.char() ~= c or not animate.Parent then return false end
        snapshotAnimate(c, animate)
        UTIL.AK.stopFallbackAnim()
        for _, t in ipairs(h:GetPlayingAnimationTracks()) do pcall(function() t:Stop() end) end
        E.track = nil
        writeMappings(animate, maps)
        kickAnimate(animate, h, maps)
        return true
    end)
    E.applying = false
    if not ok then
        say("Gagal memasang animasi: " .. tostring(res):sub(1, 60), C.orange)
        return false
    end
    if res then
        E.cfg.last = {
            id = item.id, name = item.name, bundledItems = item.bundledItems,
            isCustomSet = (item.isCustomSet or (tonumber(item.id) or 0) < 0) and true or nil,
            customSetName = item.customSetName or ((tonumber(item.id) or 0) < 0 and item.name or nil),
        }
        E.activeName = item.name
        UTIL.packMaps = mappingsOf(item)
        if E.refreshActive then E.refreshActive() end
        saveData()
        if not silent then say("Animasi dipasang: " .. item.name, C.on) end
    end
    return res
end

UTIL.slice()
local function resetAnim()
    local c, h = charHum()
    local animate = c and c:FindFirstChild("Animate")
    if not (c and h and animate) then say("Animate tidak ditemukan", C.orange) return end
    if not (E.snap and E.snapChar == c) then
        say("Belum ada animasi yang dipasang di karakter ini", C.orange)
        return
    end
    for cat, list in pairs(E.snap) do
        local folder = findFolder(animate, cat)
        if folder then
            for _, ch in ipairs(folder:GetChildren()) do
                if ch:IsA("Animation") then ch:Destroy() end
            end
            for _, d in ipairs(list) do
                local a = Instance.new("Animation")
                a.Name = d.name
                setAnimObj(a, d.id, d.weights)
                a.Parent = folder
            end
        end
    end
    UTIL.AK.stopFallbackAnim()
    kickAnimate(animate, h)
    E.cfg.last = nil
    E.activeName = nil
    UTIL.packMaps = nil
    if E.refreshActive then E.refreshActive() end
    saveData()
    say("Animasi dikembalikan ke bawaan karakter", C.on)
end

-- kembalikan animasi bawaan game dari salinan awal TANPA menghapus paket animasi pilihan (dipasang ulang otomatis)
function UTIL.restoreAnimSnap()
    local c, h = charHum()
    local animate = c and c:FindFirstChild("Animate")
    if not (c and h and animate and E.snap and E.snapChar == c) then return end
    for cat, list in pairs(E.snap) do
        local folder = findFolder(animate, cat)
        if folder then
            for _, ch in ipairs(folder:GetChildren()) do
                if ch:IsA("Animation") then ch:Destroy() end
            end
            for _, d in ipairs(list) do
                local a = Instance.new("Animation")
                a.Name = d.name
                setAnimObj(a, d.id, d.weights)
                a.Parent = folder
            end
        end
    end
    UTIL.AK.stopFallbackAnim()
    kickAnimate(animate, h)
end

UTIL.slice()
function UTIL.reapplyEmoteAnim()
    local last = E.cfg.last
    if type(last) ~= "table" then return end
    local c = UTIL.char()
    if not c then return end
    UTIL.emoteSyncTok = (UTIL.emoteSyncTok or 0) + 1
    local my = UTIL.emoteSyncTok
    task.spawn(function()
        local animate = c:WaitForChild("Animate", 6)
        if not animate or UTIL.char() ~= c then return end
        task.wait(0.35)
        for _ = 1, 2 do
            if my ~= UTIL.emoteSyncTok or UTIL.char() ~= c or not E.cfg.last then return end
            local w = 0
            while E.applying and w < 30 do task.wait(0.1) w += 1 end
            applyAnim(E.cfg.last, true)
            task.wait(1.2)
        end
    end)
end

task.wait()
local function previewAnim(item)
    local _, h = charHum()
    if not h then say("Karakter tidak ada", C.orange) return end
    local animator = h:FindFirstChildOfClass("Animator")
    if not animator then return end
    local key = animKey(item)
    if E.preview and E.previewKey == key then
        stopPreview()
        say("Preview dihentikan")
        return
    end
    task.spawn(function()
        local maps = mappingsOf(item)
        if not maps or #maps == 0 then say("Tidak ada animasi untuk dipreview", C.orange) return end
        local pick = nil
        for _, m in ipairs(maps) do
            if tostring(m.category):lower() == "idle" then pick = m break end
        end
        pick = pick or maps[1]
        stopPreview()
        stopCustom()
        local a = Instance.new("Animation")
        a.AnimationId = pick.animationId
        local ok, tr = pcall(function() return animator:LoadAnimation(a) end)
        if not (ok and tr) then say("Preview gagal dimuat", C.orange) return end
        E.preview, E.previewKey = tr, key
        tr.Priority = Enum.AnimationPriority.Action
        tr.Looped = true
        tr:Play()
        say("Preview: " .. item.name .. " (ketuk PV lagi untuk berhenti)")
        task.delay(8, function()
            if E.preview == tr then stopPreview() end
        end)
    end)
end

-- emote milikmu (dari HumanoidDescription)
UTIL.slice()
local function gatherOwned(char)
    task.spawn(function()
        local hum = char:WaitForChild("Humanoid", 8)
        if not hum then return end
        local desc = hum:WaitForChild("HumanoidDescription", 8)
        if not desc then
            local okD, d = pcall(function() return hum:GetAppliedDescription() end)
            desc = okD and d or nil
        end
        if not desc then return end
        local okA, all = pcall(function() return desc:GetEmotes() end)
        if not okA or type(all) ~= "table" then return end
        local owned, seen = {}, {}
        local function add(name, ids)
            local id = type(ids) == "table" and ids[1]
            local n = id and tonumber((tostring(id):gsub("rbxassetid://", "")))
            if n and n > 0 and not seen[n] then
                seen[n] = true
                owned[#owned + 1] = { id = n, name = tostring(name) }
            end
        end
        local okE, equipped = pcall(function() return desc:GetEquippedEmotes() end)
        if okE and type(equipped) == "table" then
            for _, e in ipairs(equipped) do add(e.Name, all[e.Name]) end
        end
        local rest = {}
        for name in pairs(all) do rest[#rest + 1] = name end
        table.sort(rest)
        for _, name in ipairs(rest) do add(name, all[name]) end
        if #owned > 0 then
            E.owned = owned
            if E.refreshEmotes then E.refreshEmotes() end
        end
    end)
end

-- UI TAB EMOTE
UTIL.slice()
loadData()
loadLists()

local emoteP, animP -- pager daftar (diisi di bawah)
local selLbl -- label "terpilih" di editor custom
local refreshCustomUI, refreshPagesUI

local function safe(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then say("Error: " .. tostring(err):sub(1, 70), C.accent2) end
    end
end

local function bind(btn, fn)
    local run = safe(fn)
    local pInput, pPos, pCanvas
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            pInput, pPos, pCanvas = input, input.Position, PageEmote.CanvasPosition
        end
    end)
    btn.MouseButton1Click:Connect(function()
        if pInput then
            local drift = (pInput.Position - pPos).Magnitude
            local scrolled = (PageEmote.CanvasPosition - pCanvas).Magnitude
            pInput = nil
            if drift > 12 or scrolled > 3 then return end
        end
        if os.clock() - (UIK.moved[PageEmote] or 0) < 0.12 then return end
        run()
    end)
end

UTIL.slice()
local function btnRow(parent, order, defs, h)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, h or 34), BackgroundTransparency = 1, LayoutOrder = order,
    }, parent)
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, row)
    local n, out = #defs, {}
    for i, d in ipairs(defs) do
        local b = button(row, d[1], d[2], UDim2.new(0, 0, 0, 0),
            UDim2.new(1 / n, -(6 * (n - 1)) / n, 1, 0))
        b.LayoutOrder = i
        if d[3] then b.TextSize = d[3] end
        out[i] = b
    end
    return out, row
end

local function textBox(parent, placeholder, order, h)
    local tb = new("TextBox", {
        Size = UDim2.new(1, 0, 0, h or 34), Text = "", PlaceholderText = placeholder,
        PlaceholderColor3 = C.sub, BackgroundColor3 = C.panel2, TextColor3 = C.text,
        Font = Enum.Font.GothamBold, TextSize = 12, ClearTextOnFocus = false,
        BorderSizePixel = 0, LayoutOrder = order,
    }, parent)
    round(tb, 8)
    outline(tb, C.accent, 0.6)
    return tb
end

UTIL.slice()
local DEL_COLOR = Color3.fromRGB(95, 30, 40)

-- pilih item (dipakai mengisi slot custom)
local function selectItem(kind, item, key)
    E.sel = { kind = kind, item = item, key = key }
    if selLbl then
        selLbl.Text = "TERPILIH: " .. item.name .. (kind == "emote" and "  (emote)" or "  (paket)")
        selLbl.TextColor3 = C.text
    end
    if emoteP then emoteP.markSel() end
    if animP then animP.markSel() end
    say("Terpilih: " .. item.name .. "  ·  isi slot di ANIMASI CUSTOM lewat tombol ISI")
end

-- sumber daftar
local function emoteSource(chip, term)
    local base
    if chip == 2 then base = E.fav.Sets[E.fav.Selected] or {}
    elseif chip == 3 then base = E.owned
    else base = E.emotes end
    if term == "" then return base end
    local out = {}
    if term:match("^%d+$") then
        for _, e in ipairs(base) do
            if fmtId(e.id) == term then out[#out + 1] = e end
        end
        if #out == 0 and chip == 1 then
            out[1] = { id = tonumber(term), name = "Emote " .. term, manual = true }
        end
    else
        for _, e in ipairs(base) do
            if smartMatch(e.name, term) then out[#out + 1] = e end
        end
    end
    return out
end

UTIL.slice()
local function customItems()
    local out = {}
    for i, name in ipairs(E.custom.Order) do
        out[#out + 1] = { id = -1000 - i, name = name, isCustomSet = true, customSetName = name }
    end
    return out
end

local function animSource(chip, term)
    local base
    if chip == 2 then
        base = E.favAnims
    elseif chip == 3 then
        base = customItems()
    else
        base = customItems()
        for _, a in ipairs(E.anims) do base[#base + 1] = a end
    end
    if term == "" then return base end
    local out = {}
    local isId = term:match("^%d+$") ~= nil
    for _, a in ipairs(base) do
        if isId then
            if fmtId(a.id) == term then out[#out + 1] = a end
        elseif smartMatch(a.name, term) then
            out[#out + 1] = a
        end
    end
    return out
end

UTIL.slice()
local ROW_H, THUMB = 46, 36

local function makePager(grp, base, cfg)
    local body = grp.body
    local P = { page = 1, chip = 1, term = "", items = {}, rows = {}, perPage = cfg.perPage or 5 }

    local sb = textBox(body, cfg.placeholder, base)
    P.box = sb

    -- chip filter
    local chipRow = new("Frame", {
        Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = base + 1,
    }, body)
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, chipRow)
    local nChips = #cfg.chips
    local chipBtns = {}
    for i, name in ipairs(cfg.chips) do
        local b = button(chipRow, name, i == 1 and C.accent or C.panel2, UDim2.new(0, 0, 0, 0),
            UDim2.new(1 / nChips, -(4 * (nChips - 1)) / nChips, 1, 0))
        b.LayoutOrder = i
        b.TextSize = 11
        chipBtns[i] = b
    end

    local info = label(body, "", 10, C.sub)
    info.Font = Enum.Font.GothamMedium
    info.Size = UDim2.new(1, 0, 0, 14)
    info.LayoutOrder = base + 2

    local list = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, LayoutOrder = base + 3,
    }, body)
    new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, list)

    -- lebar area tombol kanan
    local rightW = 10
    for i, d in ipairs(cfg.btns) do rightW = rightW + d.w + (i > 1 and 4 or 0) end

    for i = 1, P.perPage do
        local fr = new("Frame", {
            Size = UDim2.new(1, 0, 0, ROW_H), BackgroundColor3 = C.panel, BorderSizePixel = 0,
            LayoutOrder = i, Visible = false,
        }, list)
        round(fr, 11)
        local st = outline(fr, Color3.new(1, 1, 1), 0.92)

        local thumb = new("ImageLabel", {
            Size = UDim2.new(0, THUMB, 0, THUMB), Position = UDim2.new(0, 6, 0.5, -THUMB / 2),
            BackgroundColor3 = C.panel2, BorderSizePixel = 0, Image = "",
            ScaleType = Enum.ScaleType.Fit,
        }, fr)
        round(thumb, 8)
        local tTxt = label(thumb, "", 15, C.sub, Enum.TextXAlignment.Center)
        tTxt.Size = UDim2.new(1, 0, 1, 0)

        local title = label(fr, "", 11, C.text)
        title.Size = UDim2.new(1, -(THUMB + 14 + rightW), 0, 16)
        title.Position = UDim2.new(0, THUMB + 14, 0, 7)
        title.TextTruncate = Enum.TextTruncate.AtEnd

        local sub = label(fr, "", 9, C.sub)
        sub.Font = Enum.Font.GothamMedium
        sub.Size = UDim2.new(1, -(THUMB + 14 + rightW), 0, 12)
        sub.Position = UDim2.new(0, THUMB + 14, 0, 25)
        sub.TextTruncate = Enum.TextTruncate.AtEnd

        local r = { frame = fr, stroke = st, thumb = thumb, tTxt = tTxt, title = title, sub = sub, btns = {}, item = nil }

        -- ketuk bagian kiri baris = pilih item
        local hit = new("TextButton", {
            Size = UDim2.new(1, -rightW, 1, 0), BackgroundTransparency = 1, Text = "", BorderSizePixel = 0,
        }, fr)
        bind(hit, function()
            if r.item and cfg.onSelect then cfg.onSelect(r.item) end
        end)

        local x = 6
        for bi = #cfg.btns, 1, -1 do
            local d = cfg.btns[bi]
            local b = button(fr, "", C.panel2, UDim2.new(1, -(x + d.w), 0.5, -14), UDim2.new(0, d.w, 0, 28))
            b.TextSize = d.size or 10
            bind(b, function()
                if r.item then d.click(r.item) end
            end)
            r.btns[bi] = b
            x = x + d.w + 4
        end
        P.rows[i] = r
    end

    -- navigasi halaman
    local nav = new("Frame", {
        Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = base + 4,
    }, body)
    local prevB = button(nav, "<", C.panel2, UDim2.new(0, 0, 0, 0), UDim2.new(0, 56, 1, 0))
    local nextB = button(nav, ">", C.panel2, UDim2.new(1, -56, 0, 0), UDim2.new(0, 56, 1, 0))
    prevB.TextSize, nextB.TextSize = 16, 16
    local pageBox = new("TextBox", {
        Size = UDim2.new(0, 48, 0, 28), Position = UDim2.new(0.5, -52, 0.5, -14), Text = "1",
        BackgroundColor3 = C.panel2, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12,
        ClearTextOnFocus = false, BorderSizePixel = 0,
    }, nav)
    round(pageBox, 8)
    outline(pageBox, C.accent, 0.6)
    local totalLbl = label(nav, "/ 1", 12, C.sub)
    totalLbl.Position = UDim2.new(0.5, 2, 0, 0)
    totalLbl.Size = UDim2.new(0, 70, 1, 0)

    local function fill(r, item)
        r.item = item
        r.frame.Visible = item ~= nil
        if not item then return end
        r.title.Text = tostring(item.name)
        r.sub.Text = cfg.sub(item)
        local img = cfg.thumb(item)
        if img then
            r.thumb.Image = img
            r.tTxt.Text = ""
        else
            r.thumb.Image = ""
            r.tTxt.Text = tostring(item.name):sub(1, 1):upper()
        end
        for i, b in ipairs(r.btns) do
            b.Text = cfg.btns[i].text(item)
            b.BackgroundColor3 = cfg.btns[i].color(item)
        end
        local sel = E.sel and E.sel.key == cfg.key(item)
        r.stroke.Color = sel and C.accent or Color3.new(1, 1, 1)
        r.stroke.Transparency = sel and 0.05 or 0.92
        r.stroke.Thickness = sel and 1.6 or 1
    end

    function P.markSel()
        for _, r in ipairs(P.rows) do
            if r.item then
                local sel = E.sel and E.sel.key == cfg.key(r.item)
                r.stroke.Color = sel and C.accent or Color3.new(1, 1, 1)
                r.stroke.Transparency = sel and 0.05 or 0.92
                r.stroke.Thickness = sel and 1.6 or 1
            end
        end
    end

    function P.render()
        local total = math.max(1, math.ceil(#P.items / P.perPage))
        if P.page > total then P.page = total end
        if P.page < 1 then P.page = 1 end
        local start = (P.page - 1) * P.perPage
        for i, r in ipairs(P.rows) do fill(r, P.items[start + i]) end
        pageBox.Text = tostring(P.page)
        totalLbl.Text = "/ " .. total
        info.Text = (#P.items == 0) and cfg.empty(P) or (#P.items .. " " .. cfg.unit .. (P.term ~= "" and "  ·  hasil pencarian" or ""))
    end

    function P.refresh()
        P.items = cfg.source(P.chip, P.term) or {}
        P.render()
    end

    function P.setChip(i)
        P.chip = i
        P.page = 1
        for k, b in ipairs(chipBtns) do b.BackgroundColor3 = (k == i) and C.accent or C.panel2 end
        P.refresh()
    end

    for i, b in ipairs(chipBtns) do bind(b, function() P.setChip(i) end) end
    bind(prevB, function() P.page = P.page - 1 P.render() end)
    bind(nextB, function() P.page = P.page + 1 P.render() end)
    pageBox.FocusLost:Connect(function()
        local n = tonumber(pageBox.Text)
        if n then P.page = math.floor(n) end
        P.render()
    end)

    local tok = 0
    sb:GetPropertyChangedSignal("Text"):Connect(function()
        tok = tok + 1
        local my = tok
        task.delay(0.3, function()
            if my ~= tok then return end
            P.term = trim(sb.Text):lower()
            P.page = 1
            P.refresh()
        end)
    end)

    P.nextOrder = base + 5
    return P
end

-- favorit
UTIL.slice()
task.wait()
local function toggleFavEmote(item)
    local list = E.fav.Sets[E.fav.Selected]
    local sid = fmtId(item.id)
    for i, f in ipairs(list) do
        if fmtId(f.id) == sid then
            table.remove(list, i)
            rebuildFavSets()
            saveData()
            emoteP.refresh()
            refreshPagesUI()
            say("Dihapus dari favorit: " .. tostring(item.name))
            return
        end
    end
    local entry = { id = item.id, name = tostring(item.name) }
    list[#list + 1] = entry
    rebuildFavSets()
    saveData()
    emoteP.refresh()
    refreshPagesUI()
    say("Ditambah ke favorit: " .. entry.name, C.on)
    if item.manual then
        task.spawn(function()
            entry.name = lookupName(item.id)
            saveData()
            emoteP.refresh()
        end)
    end
end

UTIL.slice()
local function toggleFavAnim(item)
    local k = animKey(item)
    for i, f in ipairs(E.favAnims) do
        if animKey(f) == k then
            table.remove(E.favAnims, i)
            rebuildFavSets()
            saveData()
            animP.refresh()
            refreshPagesUI()
            say("Dihapus dari favorit: " .. tostring(item.name))
            return
        end
    end
    local isC = item.isCustomSet or (tonumber(item.id) or 0) < 0
    E.favAnims[#E.favAnims + 1] = {
        id = item.id, name = item.name, bundledItems = item.bundledItems,
        isCustomSet = isC and true or nil, customSetName = isC and (item.customSetName or item.name) or nil,
    }
    rebuildFavSets()
    saveData()
    animP.refresh()
    refreshPagesUI()
    say("Ditambah ke favorit: " .. tostring(item.name), C.on)
end

local function pickRandom(list)
    if #list == 0 then return nil end
    return list[math.random(1, #list)]
end

-- GRUP 1: EMOTE
UTIL.slice()
do
local gEmote = UIK.group(PageEmote, "EMOTE", 1000, true, "Cari · putar · favorit")

emoteP = makePager(gEmote, 10, {
    placeholder = "Cari emote (nama atau ID)...",
    chips = { "SEMUA", "FAVORIT", "MILIKKU" },
    unit = "emote", perPage = 5,
    source = emoteSource,
    key = function(it) return "e:" .. fmtId(it.id) end,
    thumb = function(it) return "rbxthumb://type=Asset&id=" .. fmtId(it.id) .. "&w=150&h=150" end,
    sub = function(it)
        return "ID " .. fmtId(it.id) .. (it.manual and "  ·  tidak ada di daftar" or "")
    end,
    empty = function(P)
        if P.chip == 2 then return "Belum ada favorit di halaman ini (ketuk ★ pada emote)" end
        if P.chip == 3 then return "Emote milikmu belum terbaca (ganti karakter / tunggu sebentar)" end
        return "Tidak ada hasil"
    end,
    onSelect = function(it) selectItem("emote", it, "e:" .. fmtId(it.id)) end,
    btns = {
        { w = 46, text = function() return "PLAY" end, color = function() return C.accent end,
            click = function(it) playEmote(it) end },
        { w = 28, text = function() return "★" end,
            color = function(it) return E.favSetE[fmtId(it.id)] and C.orange or C.panel2 end,
            click = function(it) toggleFavEmote(it) end },
    },
})
E.refreshEmotes = function() emoteP.refresh() end

local emoteAct = btnRow(gEmote.body, emoteP.nextOrder, {
    { "ACAK", C.blue }, { "STOP EMOTE", DEL_COLOR },
})
UTIL.slice()
bind(emoteAct[1], function()
    local list = emoteSource(emoteP.chip == 2 and 2 or 1, emoteP.term)
    local it = pickRandom(list)
    if not it then say("Daftar kosong, tidak ada yang bisa diacak", C.orange) return end
    playEmote(it)
end)
bind(emoteAct[2], function()
    stopAllEmotes()
    say("Emote dihentikan")
end)
end

-- GRUP 2: KONTROL
do
local gCtl = UIK.group(PageEmote, "KONTROL", 1010, false, "Walk · Speed · Auto save & load")
local cb = gCtl.body

createToggle("EMOTE WALK", 1, function(on)
    E.walkOn = on
    stopCustom()
    say(on and "EMOTE WALK ON: emote tetap berjalan saat kamu bergerak" or "EMOTE WALK OFF", on and C.on or C.sub)
end, cb)

createToggle("SPEED", 2, function(on)
    E.speedOn = on
    stopCustom()
    say(on and ("SPEED EMOTE ON (x" .. E.cfg.speed .. ")") or "SPEED EMOTE OFF", on and C.on or C.sub)
end, cb, {
    caption = "KECEPATAN",
    box = {
        value = E.cfg.speed,
        onChange = function(n)
            n = math.clamp(n, 0.05, 50)
            E.cfg.speed = n
            if E.track and E.speedOn then pcall(function() E.track:AdjustSpeed(n) end) end
            saveData()
        end,
        get = function() return E.cfg.speed end,
    },
})

UTIL.slice()
local setAutoReload = createToggle("AUTO SAVE & LOAD ANIM", 3, function(on)
    E.cfg.autoReload = on
    saveData()
    say(on and "AUTO LOAD ON: animasi terakhir dipasang otomatis saat script dijalankan & setelah respawn" or "AUTO LOAD OFF", on and C.on or C.sub)
end, cb)
if E.cfg.autoReload then setAutoReload(true) end

end

-- GRUP 3: ANIMASI
do
local gAnim = UIK.group(PageEmote, "ANIMASI", 1020, false, "Paket idle / walk / run / jump ...")

animP = makePager(gAnim, 10, {
    placeholder = "Cari paket animasi (nama atau ID)...",
    chips = { "SEMUA", "FAVORIT", "CUSTOM" },
    unit = "paket", perPage = 5,
    source = animSource,
    key = function(it) return "a:" .. animKey(it) end,
    thumb = function(it)
        if it.isCustomSet or (tonumber(it.id) or 0) < 0 then return nil end
        return "rbxthumb://type=BundleThumbnail&id=" .. fmtId(it.id) .. "&w=150&h=150"
    end,
    sub = function(it)
        if it.isCustomSet or (tonumber(it.id) or 0) < 0 then
            local set = E.custom.Sets[it.customSetName or it.name]
            local n = 0
            if set then
                for _, s in ipairs(SLOTS) do
                    if set[s[1]] and set[s[1]][s[2]] ~= "0" then n = n + 1 end
                end
            end
            return "SET CUSTOM  ·  " .. n .. " slot terisi"
        end
        return "PAKET  ·  ID " .. fmtId(it.id)
    end,
    empty = function(P)
        if P.chip == 2 then return "Belum ada favorit animasi (ketuk ★)" end
        if P.chip == 3 then return "Belum ada set custom" end
        return "Tidak ada hasil (daftar paket belum termuat?)"
    end,
    onSelect = function(it) selectItem("anim", it, "a:" .. animKey(it)) end,
    btns = {
        { w = 44, text = function() return "PAKAI" end, color = function() return C.accent end,
            click = function(it)
                say("Memasang " .. tostring(it.name) .. " ...")
                task.spawn(function()
                    if applyAnim(it) and E.fillCustomFromPack then E.fillCustomFromPack(it) end
                end)
            end },
        { w = 28, text = function() return "PV" end, color = function() return C.blue end,
            click = function(it) previewAnim(it) end },
        { w = 28, text = function() return "★" end,
            color = function(it) return E.favSetA[animKey(it)] and C.orange or C.panel2 end,
            click = function(it) toggleFavAnim(it) end },
    },
})
UTIL.slice()
E.refreshAnims = function() animP.refresh() end

local activeLbl = label(gAnim.body, "", 10, C.sub)
activeLbl.Font = Enum.Font.GothamMedium
activeLbl.Size = UDim2.new(1, 0, 0, 14)
activeLbl.LayoutOrder = animP.nextOrder
E.refreshActive = function()
    if E.activeName then
        activeLbl.Text = "AKTIF: " .. E.activeName
        activeLbl.TextColor3 = C.on
    else
        activeLbl.Text = "AKTIF: bawaan karakter"
        activeLbl.TextColor3 = C.sub
    end
end
E.refreshActive()

local animAct = btnRow(gAnim.body, animP.nextOrder + 1, {
    { "ACAK", C.blue }, { "RESET BAWAAN", DEL_COLOR, 11 },
})
bind(animAct[1], function()
    local list = animSource(animP.chip == 2 and 2 or 1, animP.term)
    local ok = {}
    for _, a in ipairs(list) do
        if a.bundledItems or a.isCustomSet or (tonumber(a.id) or 0) < 0 then ok[#ok + 1] = a end
    end
    local it = pickRandom(ok)
    if not it then say("Daftar kosong, tidak ada yang bisa diacak", C.orange) return end
    say("Memasang " .. tostring(it.name) .. " ...")
    task.spawn(function()
        if applyAnim(it) and E.fillCustomFromPack then E.fillCustomFromPack(it) end
    end)
end)
UTIL.slice()
bind(animAct[2], function() resetAnim() end)
end

-- GRUP 4: ANIMASI CUSTOM
do
local gCus = UIK.group(PageEmote, "ANIMASI CUSTOM", 1030, false, "Rakit set animasi sendiri")
local cu = gCus.body

local setRow = new("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 1 }, cu)
local setPrev = button(setRow, "<", C.panel2, UDim2.new(0, 0, 0, 0), UDim2.new(0, 44, 1, 0))
local setNext = button(setRow, ">", C.panel2, UDim2.new(1, -44, 0, 0), UDim2.new(0, 44, 1, 0))
local setBox = new("Frame", {
    Position = UDim2.new(0, 50, 0, 0), Size = UDim2.new(1, -100, 1, 0),
    BackgroundColor3 = C.panel, BorderSizePixel = 0,
}, setRow)
round(setBox, 10)
outline(setBox, Color3.new(1, 1, 1), 0.92)
local setLbl = label(setBox, "", 12, C.text, Enum.TextXAlignment.Center)
setLbl.Size = UDim2.new(1, -8, 1, 0)
setLbl.Position = UDim2.new(0, 4, 0, 0)
setLbl.TextTruncate = Enum.TextTruncate.AtEnd

local nameBox = textBox(cu, "Nama set (untuk BARU / UBAH NAMA)...", 2)
local opB = btnRow(cu, 3, { { "BARU", C.accent }, { "UBAH NAMA", C.blue, 10 }, { "HAPUS", DEL_COLOR } })
local useB = btnRow(cu, 4, { { "PAKAI SET", C.accent }, { "KOSONGKAN SLOT", C.panel2, 10 } })

selLbl = label(cu, "TERPILIH: -  (ketuk baris di grup EMOTE / ANIMASI)", 10, C.sub)
selLbl.Font = Enum.Font.GothamMedium
selLbl.Size = UDim2.new(1, 0, 0, 16)
selLbl.LayoutOrder = 5
UTIL.slice()
selLbl.TextTruncate = Enum.TextTruncate.AtEnd

local copyAllRow = btnRow(cu, 7, { { "SALIN SEMUA ID", C.blue } })

local slotBoxes = {}
task.wait()
local function curSet() return E.custom.Sets[E.custom.Selected] end

local function copyText(text)
    local fn = setclipboard or toclipboard or (syn and syn.write_clipboard) or (Clipboard and Clipboard.set)
    if not fn then return false end
    return (pcall(fn, text))
end

local function animIdFromSelection(sel, s)
    local it = sel.item
    if sel.kind == "emote" then return resolveEmoteAnimId(it.id) end
    local maps = mappingsOf(it)
    if not maps then return nil end
    local best = nil
    for _, m in ipairs(maps) do
        if tostring(m.category):lower() == s[1] and tostring(m.name):lower() == s[2]:lower() then best = m break end
    end
    if not best then
        for _, m in ipairs(maps) do
            if tostring(m.category):lower() == s[1] then best = m break end
        end
    end
    if not best then return nil end
    local id = trailingId(best.animationId)
    if id == "" then return nil end
    return id
end

UTIL.slice()
for i, s in ipairs(SLOTS) do
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.panel, BorderSizePixel = 0, LayoutOrder = 9 + i,
    }, cu)
    round(row, 10)
    outline(row, Color3.new(1, 1, 1), 0.92)
    local l = label(row, s[3], 10, C.text)
    l.Position = UDim2.new(0, 8, 0, 0)
    l.Size = UDim2.new(0, 58, 1, 0)
    local box = new("TextBox", {
        Position = UDim2.new(0, 68, 0.5, -12), Size = UDim2.new(1, -174, 0, 24), Text = "0",
        PlaceholderText = "ID animasi", PlaceholderColor3 = C.sub, BackgroundColor3 = C.panel2,
        TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 11, ClearTextOnFocus = false,
        BorderSizePixel = 0,
    }, row)
    round(box, 6)
    outline(box, C.accent, 0.7)
    local copyB = button(row, "SALIN", C.blue, UDim2.new(1, -102, 0.5, -12), UDim2.new(0, 38, 0, 24))
    copyB.TextSize = 9
    local fillB = button(row, "ISI", C.accent, UDim2.new(1, -62, 0.5, -12), UDim2.new(0, 28, 0, 24))
    fillB.TextSize = 10
    local clrB = button(row, "X", C.panel2, UDim2.new(1, -30, 0.5, -12), UDim2.new(0, 24, 0, 24))
    clrB.TextSize = 10
    slotBoxes[i] = box

    box.FocusLost:Connect(function()
        local set = curSet()
        if not set then return end
        local setName = E.custom.Selected
        local v = fmtId(box.Text)
        if v == "" then v = "0" end
        set[s[1]][s[2]] = v
        box.Text = v
        saveData()
        if animP then animP.refresh() end
        if v ~= "0" then
            task.spawn(function()
                local r = resolveEmoteAnimId(v)
                local cur = E.custom.Sets[setName]
                if r and r ~= v and cur and cur[s[1]][s[2]] == v then
                    cur[s[1]][s[2]] = r
                    if E.custom.Selected == setName then box.Text = r end
                    saveData()
                    say(s[3] .. ": ID emote dikonversi ke ID animasi", C.on)
                end
            end)
        end
    end)

    bind(fillB, function()
        local sel = E.sel
        if not sel then
            say("Pilih emote / paket dulu (ketuk barisnya di grup EMOTE / ANIMASI)", C.orange)
            return
        end
        local setName = E.custom.Selected
        say("Mengambil animasi dari " .. tostring(sel.item.name) .. " ...")
        task.spawn(function()
            local id = animIdFromSelection(sel, s)
            local cur = E.custom.Sets[setName]
            if not id then say("Pilihan ini tidak punya animasi untuk slot " .. s[3], C.orange) return end
            if not cur then return end
            cur[s[1]][s[2]] = id
            if E.custom.Selected == setName then box.Text = id end
            saveData()
            if animP then animP.refresh() end
            say(s[3] .. " diisi dari " .. tostring(sel.item.name), C.on)
        end)
    end)

    bind(copyB, function()
        local v = fmtId(box.Text)
        if v == "" or v == "0" then say(s[3] .. ": slot kosong, tidak ada ID untuk disalin", C.orange) return end
        if copyText(v) then
            say(s[3] .. ": ID " .. v .. " disalin", C.on)
        else
            say("Executor tidak mendukung clipboard. Tahan kolom ID lalu pilih salin.", C.orange)
        end
    end)

    bind(clrB, function()
        local set = curSet()
        if not set then return end
        set[s[1]][s[2]] = "0"
        box.Text = "0"
        saveData()
        if animP then animP.refresh() end
    end)
end

UTIL.slice()
function E.fillCustomFromPack(item)
    if item.isCustomSet or (tonumber(item.id) or 0) < 0 then return end -- set custom tidak menimpa dirinya sendiri
    local set = curSet()
    if not set then return end
    local setName = E.custom.Selected
    local fake = { kind = "anim", item = item }
    local filled = 0
    for _, s in ipairs(SLOTS) do
        local okId, id = pcall(animIdFromSelection, fake, s)
        set[s[1]] = set[s[1]] or {}
        if okId and id and id ~= "" then
            set[s[1]][s[2]] = id
            filled += 1
        else
            set[s[1]][s[2]] = "0"
        end
    end
    saveData()
    if E.custom.Selected == setName then refreshCustomUI() end
    say("Set custom \"" .. tostring(setName) .. "\" terisi " .. filled .. " slot dari " .. tostring(item.name), C.on)
end

bind(copyAllRow[1], function()
    local set = curSet()
    if not set then return end
    local lines = {}
    for _, s in ipairs(SLOTS) do
        local v = set[s[1]] and set[s[1]][s[2]] or "0"
        if v ~= "0" and v ~= "" then lines[#lines + 1] = s[3] .. ": " .. v end
    end
    if #lines == 0 then say("Semua slot masih kosong", C.orange) return end
    if copyText(table.concat(lines, "\n")) then
        say(#lines .. " ID disalin", C.on)
    else
        say("Executor tidak mendukung clipboard", C.orange)
    end
end)

UTIL.slice()
function refreshCustomUI()
    local n = #E.custom.Order
    local idx = 1
    for i, nm in ipairs(E.custom.Order) do
        if nm == E.custom.Selected then idx = i end
    end
    setLbl.Text = tostring(E.custom.Selected) .. "  (" .. idx .. "/" .. n .. ")"
    local set = curSet()
    for i, s in ipairs(SLOTS) do
        slotBoxes[i].Text = set and set[s[1]][s[2]] or "0"
    end
    if animP then animP.refresh() end
end

local function cycleSet(dir)
    local n = #E.custom.Order
    local idx = 1
    for i, nm in ipairs(E.custom.Order) do
        if nm == E.custom.Selected then idx = i end
    end
    idx = ((idx - 1 + dir) % n) + 1
    E.custom.Selected = E.custom.Order[idx]
    refreshCustomUI()
    saveData()
end
bind(setPrev, function() cycleSet(-1) end)
bind(setNext, function() cycleSet(1) end)

bind(opB[1], function()
    local nm = trim(nameBox.Text)
    if nm == "" then
        local i = #E.custom.Order + 1
        nm = "Custom " .. i
        while E.custom.Sets[nm] do
            i = i + 1
            nm = "Custom " .. i
        end
    elseif E.custom.Sets[nm] then
        say("Nama set sudah dipakai", C.orange)
        return
    end
    E.custom.Sets[nm] = normSet(nil)
    E.custom.Order[#E.custom.Order + 1] = nm
    E.custom.Selected = nm
    nameBox.Text = ""
    refreshCustomUI()
    saveData()
    say("Set dibuat: " .. nm, C.on)
end)

UTIL.slice()
bind(opB[2], function()
    local old = E.custom.Selected
    local nm = trim(nameBox.Text)
    if nm == "" then say("Isi nama baru dulu di kotak nama", C.orange) return end
    if nm == old then return end
    if E.custom.Sets[nm] then say("Nama set sudah dipakai", C.orange) return end
    E.custom.Sets[nm] = E.custom.Sets[old]
    E.custom.Sets[old] = nil
    for i, n in ipairs(E.custom.Order) do
        if n == old then E.custom.Order[i] = nm end
    end
    E.custom.Selected = nm
    for _, f in ipairs(E.favAnims) do
        if f.isCustomSet and f.customSetName == old then f.customSetName, f.name = nm, nm end
    end
    local last = E.cfg.last
    if last and last.isCustomSet and last.customSetName == old then last.customSetName, last.name = nm, nm end
    if E.activeName == old then E.activeName = nm end
    nameBox.Text = ""
    rebuildFavSets()
    refreshCustomUI()
    if E.refreshActive then E.refreshActive() end
    saveData()
    say("Set diganti nama: " .. nm, C.on)
end)

local delSetArmed = false
bind(opB[3], function()
    local btn = opB[3]
    if not delSetArmed then
        delSetArmed = true
        btn.Text = "YAKIN?"
        task.delay(3, function()
            delSetArmed = false
            if btn.Parent then btn.Text = "HAPUS" end
        end)
        return
    end
    delSetArmed = false
    btn.Text = "HAPUS"
    local old = E.custom.Selected
    E.custom.Sets[old] = nil
    for i, n in ipairs(E.custom.Order) do
        if n == old then table.remove(E.custom.Order, i) break end
    end
    for i = #E.favAnims, 1, -1 do
        local f = E.favAnims[i]
        if f.isCustomSet and f.customSetName == old then table.remove(E.favAnims, i) end
    end
    if #E.custom.Order == 0 then
        E.custom.Sets["Custom 1"] = normSet(nil)
        E.custom.Order[1] = "Custom 1"
    end
    E.custom.Selected = E.custom.Order[1]
    rebuildFavSets()
    refreshCustomUI()
    saveData()
    say("Set dihapus: " .. old)
end)

UTIL.slice()
bind(useB[1], function()
    local nm = E.custom.Selected
    local set = curSet()
    if not set or setIsEmpty(set) then say("Set masih kosong, isi minimal satu slot", C.orange) return end
    say("Memasang set " .. nm .. " ...")
    task.spawn(function()
        applyAnim({ id = -1000, name = nm, isCustomSet = true, customSetName = nm })
    end)
end)

local clearArmed = false
bind(useB[2], function()
    local btn = useB[2]
    if not clearArmed then
        clearArmed = true
        btn.Text = "YAKIN?"
        task.delay(3, function()
            clearArmed = false
            if btn.Parent then btn.Text = "KOSONGKAN SLOT" end
        end)
        return
    end
    clearArmed = false
    btn.Text = "KOSONGKAN SLOT"
    E.custom.Sets[E.custom.Selected] = normSet(nil)
    refreshCustomUI()
    saveData()
    say("Semua slot dikosongkan")
end)

end

UTIL.slice()
function refreshPagesUI() end
E.refreshInfo = refreshPagesUI

-- SUB-TAB EMOTE
do
    local names = { "EMOTE", "KONTROL", "ANIMASI", "CUSTOM" }
    local defs = {}
    for i, g in ipairs(UIK.groups[PageEmote] or {}) do
        defs[#defs + 1] = { name = names[i] or g.title.Text, group = g }
    end
    if #defs > 0 then UIK.subtabs(PageEmote, defs) end
end

-- HOOK KARAKTER
do
local function autoReload(char)
    if not (E.cfg.autoReload and type(E.cfg.last) == "table") then return end
    task.spawn(function()
        local t0 = os.clock()
        while os.clock() - t0 < 8 and char.Parent do
            local ok, loaded = pcall(function() return Player:HasAppearanceLoaded() end)
            if not ok or loaded then break end
            task.wait(0.25)
        end
        local animate = char:WaitForChild("Animate", 10)
        char:WaitForChild("HumanoidRootPart", 10)
        if not animate or UTIL.char() ~= char then return end
        task.wait(0.2)
        local last = E.cfg.last
        if not last then return end
        if applyAnim(last, true) then
            say("Auto reload: " .. tostring(last.name) .. " dipasang lagi", C.on)
        end
        task.wait(1.5)
        if UTIL.char() == char and E.cfg.autoReload and E.cfg.last then
            applyAnim(E.cfg.last, true)
        end
    end)
end

UTIL.slice()
local function hookChar(char)
    stopCustom()
    stopPreview()
    task.spawn(function()
        local hum = char:WaitForChild("Humanoid", 10)
        if not hum then return end
        local animator = hum:WaitForChild("Animator", 10)
        if not animator then return end
        if E.playedConn then E.playedConn:Disconnect() end
        E.playedConn = animator.AnimationPlayed:Connect(function(tr)
            pcall(onPlayed, char, hum, tr)
        end)
        track(E.playedConn)
        track(hum.Died:Connect(function()
            stopCustom()
            stopPreview()
        end))
    end)
    gatherOwned(char)
    autoReload(char)
end

task.wait()
if UTIL.char() then hookChar(UTIL.char()) end
track(Player.CharacterAdded:Connect(hookChar))

ScreenGui.Destroying:Connect(function()
    stopCustom()
    stopPreview()
    if E.playedConn then E.playedConn:Disconnect() end
end)

end

-- tampilan awal
UTIL.slice()
emoteP.refresh()
animP.refresh()
refreshCustomUI()
refreshPagesUI()
fetchLists(false)
if migrated then say("Favorit & set custom lama dari script Emotes (7yd7) berhasil diimpor", C.on) end
end

local okE, errE = pcall(buildEmotePage)
if not okE then
    -- tab lain tetap jalan; pesan error ditampilkan di tab EMOTE supaya mudah dilaporkan
    warn("[INORHub] tab EMOTE gagal dibuat: " .. tostring(errE))
    if not pages[6] then
        pages[6] = new("Frame", {
            Size = UDim2.new(1, -16, 0, PAGE_H), Position = UDim2.new(0, 8, 0, PAGE_Y),
            BackgroundTransparency = 1, Visible = false,
        }, Main)
    end
    local el = label(pages[6], "Tab EMOTE gagal dimuat:\n" .. tostring(errE), 11, C.accent2)
    el.Size = UDim2.new(1, -16, 0, 140)
    el.Position = UDim2.new(0, 8, 0, 8)
    el.TextWrapped = true
    el.TextYAlignment = Enum.TextYAlignment.Top
end
end

task.wait()
-- PAGE 7: MISC
do
local PageMisc = new("ScrollingFrame", {
    Size = UDim2.new(1, -16, 0, PAGE_H), Position = UDim2.new(0, 8, 0, PAGE_Y),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.accent, CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
}, Main)
UTIL.slice()
pages[7] = PageMisc
new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, PageMisc)
new("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, PageMisc)
do
    local SH = UTIL.share
    if SH then
        local card = new("Frame", {
            Size = UDim2.new(1, 0, 0, 64), BackgroundColor3 = C.panel, BorderSizePixel = 0, LayoutOrder = 8,
        }, PageMisc)
        round(card, 10)
        local st = label(card, SH.status, 10, C.sub)
        st.Size = UDim2.new(1, -20, 1, -12)
        st.Position = UDim2.new(0, 10, 0, 6)
        st.TextWrapped = true
        st.TextYAlignment = Enum.TextYAlignment.Top
        SH.onStatus = function(t) st.Text = t end
    end
end
-- KAMERA (jarak zoom + mode oklusi)
do
    local camLbl = label(PageMisc, "KAMERA", 11, C.sub)
    camLbl.Size = UDim2.new(1, 0, 0, 18)
    camLbl.Position = UDim2.new(0, 4, 0, 0)
    camLbl.LayoutOrder = -26

    local camCard = new("Frame", {
        Size = UDim2.new(1, 0, 0, 132), BackgroundColor3 = C.panel,
        BorderSizePixel = 0, LayoutOrder = -25,
    }, PageMisc)
    round(camCard, 10)

    local distLbl = label(camCard, "JARAK ZOOM", 11, C.sub)
    distLbl.Size = UDim2.new(0, 110, 0, 32)
    distLbl.Position = UDim2.new(0, 12, 0, 8)
    numberBox(camCard, UDim2.new(0, 126, 0, 8), UDim2.new(0, 140, 0, 32), CAM.dist,
        function(n)
            CAM.dist = math.clamp(n, 1, 100000)
            CAM.apply()
        end, function() return CAM.dist end)

    local camModes = { "Zoom", "Invisicam" }
    local camHints = {
        Zoom = "Zoom: kamera maju mendekat kalau terhalang tembok/objek.",
        Invisicam = "Invisicam: kamera tetap di jarak, objek penghalang jadi transparan.",
    }
    local camHint = label(camCard, camHints[CAM.mode], 10, C.sub)
    camHint.Size = UDim2.new(1, -16, 0, 34)
    camHint.Position = UDim2.new(0, 8, 0, 90)
    camHint.TextWrapped = true
    camHint.TextYAlignment = Enum.TextYAlignment.Top

    local camBtns = {}
    local function selectCamMode(m)
        CAM.mode = m
        for i, name in ipairs(camModes) do
            camBtns[i].BackgroundColor3 = (name == m) and C.accent or C.panel2
        end
        camHint.Text = camHints[m]
        CAM.apply()
    end
    for i, name in ipairs(camModes) do
        local b = button(camCard, name:upper(), C.panel2,
            UDim2.new((i - 1) * 0.5, (i == 1) and 8 or 4, 0, 48), UDim2.new(0.5, -12, 0, 34))
        b.TextSize = 11
        b.MouseButton1Click:Connect(function() selectCamMode(name) end)
        camBtns[i] = b
    end
    selectCamMode(CAM.mode)
end
-- SERVER HOP
UTIL.slice()
local TeleportService = game:GetService("TeleportService")
local requestFunc = (syn and syn.request) or (http and http.request) or http_request or request
    or (fluxus and fluxus.request)

local hopLbl = label(PageMisc, "SERVER HOP", 11, C.sub)
hopLbl.Size = UDim2.new(1, 0, 0, 18)
hopLbl.Position = UDim2.new(0, 4, 0, 0)
hopLbl.LayoutOrder = 6

local hopCard = new("Frame", {
    Size = UDim2.new(1, 0, 0, 184), BackgroundColor3 = C.panel,
    BorderSizePixel = 0, LayoutOrder = 7,
}, PageMisc)
round(hopCard, 10)

local hopMode, hopCount, hopBusy = 1, 1, false
local modeNames = { "JUMLAH", "REJOIN", "RANDOM" }
local modeHints = {
    "Pindah ke server yang isinya tepat sejumlah player di kolom (mis. 1 = server dengan 1 orang).",
    "Masuk lagi ke server ini. Kalau kamu sendirian, otomatis ke server baru.",
    "Pindah ke server acak, berapa pun isi player-nya.",
}
local goTexts = { "CARI & PINDAH", "REJOIN SERVER", "PINDAH KE SERVER ACAK" }

local hopStatus = label(hopCard, modeHints[1], 11, C.sub)
hopStatus.Size = UDim2.new(1, -16, 0, 40)
hopStatus.Position = UDim2.new(0, 8, 0, 136)
hopStatus.TextWrapped = true
hopStatus.TextYAlignment = Enum.TextYAlignment.Top

UTIL.slice()
local function setHopStatus(text, color)
    hopStatus.Text = text
    hopStatus.TextColor3 = color or C.sub
end

local modeBtns = {}
for i, name in ipairs(modeNames) do
    modeBtns[i] = button(hopCard, name, C.panel2, UDim2.new(0, 8 + (i - 1) * 88, 0, 8), UDim2.new(0, 82, 0, 32))
    modeBtns[i].TextSize = 11
end

local countLabel = label(hopCard, "JUMLAH PLAYER", 11, C.sub)
countLabel.Size = UDim2.new(0, 110, 0, 32)
countLabel.Position = UDim2.new(0, 12, 0, 48)
local countBox = numberBox(hopCard, UDim2.new(0, 126, 0, 48), UDim2.new(0, 140, 0, 32), hopCount,
    function(n) hopCount = math.max(1, math.floor(n)) end, function() return hopCount end)

local goBtn = button(hopCard, goTexts[1], C.accent, UDim2.new(0, 8, 0, 90), UDim2.new(1, -16, 0, 38))

local function resetGo()
    hopBusy = false
    goBtn.Text = goTexts[hopMode]
    goBtn.BackgroundColor3 = C.accent
end

local function selectHopMode(m)
    hopMode = m
    for i, b in ipairs(modeBtns) do
        b.BackgroundColor3 = (i == m) and C.accent or C.panel2
    end
    countLabel.Visible = (m == 1)
    countBox.Visible = (m == 1)
    if not hopBusy then
        goBtn.Text = goTexts[m]
        setHopStatus(modeHints[m], C.sub)
    end
end
UTIL.slice()
for i, b in ipairs(modeBtns) do
    b.MouseButton1Click:Connect(function() selectHopMode(i) end)
end

local function fetchServers(cursor, sortOrder)
    local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100&excludeFullGames=true")
        :format(game.PlaceId, sortOrder)
    if cursor then url = url .. "&cursor=" .. cursor end
    for _ = 1, 3 do
        local ok, res = pcall(function() return requestFunc({ Url = url, Method = "GET" }) end)
        if ok and res and res.StatusCode == 200 then
            local ok2, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
            if ok2 and type(data) == "table" then return data end
        end
        task.wait((ok and res and res.StatusCode == 429) and 2 or 1)
    end
    return nil
end

local function findServerByCount(n)
    local cursor
    for page = 1, 20 do
        setHopStatus(("Mencari server dengan %d player... (halaman %d)"):format(n, page), C.sub)
        local data = fetchServers(cursor, "Asc")
        if not data then return nil, "Gagal mengambil daftar server. Coba lagi sebentar." end
        local matches, passed = {}, false
        for _, s in ipairs(data.data or {}) do
            if s.id ~= game.JobId and s.playing == n then table.insert(matches, s) end
            if s.playing and s.playing > n then passed = true end
        end
        if #matches > 0 then return matches[math.random(#matches)].id end
        if passed or not data.nextPageCursor then break end
        cursor = data.nextPageCursor
        task.wait(0.4)
    end
    return nil, ("Tidak ada server dengan %d player saat ini."):format(n)
end

-- mode 3: server acak
UTIL.slice()
local function findRandomServer()
    local order = (math.random(2) == 1) and "Asc" or "Desc"
    local cursor, pool = nil, {}
    for page = 1, 3 do
        setHopStatus("Mencari server acak...", C.sub)
        local data = fetchServers(cursor, order)
        if not data then break end
        for _, s in ipairs(data.data or {}) do
            if s.id ~= game.JobId and s.playing and s.maxPlayers and s.playing < s.maxPlayers then
                table.insert(pool, s)
            end
        end
        if not data.nextPageCursor then break end
        cursor = data.nextPageCursor
        task.wait(0.4)
    end
    if #pool == 0 then return nil, "Tidak ada server tersedia." end
    return pool[math.random(#pool)].id
end

task.wait()
track(TeleportService.TeleportInitFailed:Connect(function(plr, result, msg)
    if plr == Player then
        setHopStatus("Teleport gagal: " .. tostring(msg or result), C.orange)
        resetGo()
    end
end))

goBtn.MouseButton1Click:Connect(function()
    if hopBusy then return end
    hopBusy = true
    goBtn.Text = "MEMPROSES..."
    goBtn.BackgroundColor3 = C.off

    task.spawn(function()
        local serverId, err

        if hopMode == 2 then
            setHopStatus("Rejoin...", C.sub)
            local alone = #Players:GetPlayers() <= 1
            local ok, e = pcall(function()
                if alone then
                    TeleportService:Teleport(game.PlaceId, Player)
                else
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Player)
                end
            end)
            if not ok then err = tostring(e) end
        else
            if not requestFunc then
                err = "Executor tidak mendukung request HTTP, jadi daftar server tidak bisa diambil."
            elseif hopMode == 1 then
                serverId, err = findServerByCount(hopCount)
            else
                serverId, err = findRandomServer()
            end
            if serverId then
                setHopStatus("Server ditemukan, memindahkan...", C.on)
                local ok, e = pcall(function()
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, serverId, Player)
                end)
                if not ok then err = tostring(e) end
            end
        end

        if err then
            setHopStatus(err, C.orange)
            resetGo()
        else
            task.delay(10, function() if hopBusy then resetGo() end end)
        end
    end)
end)

UTIL.slice()
selectHopMode(1)

-- LATAR UI: gradasi + motif Monokrom (statis)
do
local function c3(t) return Color3.fromRGB(t[1], t[2], t[3]) end

local FX = {}

function FX.mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
function FX.bar(p, cx, cy, w, h, rot, col, a)
    local o = FX.mk("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(cx, 0, cy, 0),
        Size = UDim2.fromOffset(w, h), Rotation = rot, BackgroundColor3 = col, BackgroundTransparency = a,
        BorderSizePixel = 0, Active = false,
    }, p)
    FX.mk("UICorner", { CornerRadius = UDim.new(0.5, 0) }, o)
    return o
end

FX.root = FX.mk("Frame", {
    Name = "Backdrop", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1),
    BorderSizePixel = 0, ZIndex = 0, Active = false, ClipsDescendants = true,
}, Main)
FX.mk("UICorner", { CornerRadius = UDim.new(0, 18) }, FX.root)
FX.grad = FX.mk("UIGradient", { Rotation = 90 }, FX.root)
UTIL.slice()
FX.layer = FX.mk("Frame", {
    Name = "Deco", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, Active = false,
}, FX.root)

-- sky Monokrom
FX.grad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, c3({ 46, 46, 52 })),
    ColorSequenceKeypoint.new(0.55, c3({ 17, 17, 20 })),
    ColorSequenceKeypoint.new(1, c3({ 31, 31, 36 })),
})

-- motif Monokrom: guratan logam + bingkai tipis
do
    local L = FX.layer
    local white = Color3.fromRGB(255, 255, 255)
    for _, s in ipairs({ { 0.2, 40, 0.96 }, { 0.5, 22, 0.97 }, { 0.8, 36, 0.96 } }) do
        FX.bar(L, s[1], 0.5, s[2], 580, 24, white, s[3])
    end
    local sheen = FX.mk("Frame", {
        Position = UDim2.new(0, 20, 0, 0), Size = UDim2.new(1, -40, 0, 120),
        BackgroundColor3 = white, BackgroundTransparency = 0, BorderSizePixel = 0,
    }, L)
    FX.mk("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 1) }) }, sheen)
    local fr = FX.mk("Frame", {
        Position = UDim2.new(0, 5, 0, 5), Size = UDim2.new(1, -10, 1, -10),
        BackgroundTransparency = 1, BorderSizePixel = 0,
    }, L)
    FX.mk("UICorner", { CornerRadius = UDim.new(0, 14) }, fr)
    FX.mk("UIStroke", { Color = white, Thickness = 1, Transparency = 0.9, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, fr)
end

-- simpan / muat pengaturan (skala, layout, transparan)
UTIL.slice()
local SETTINGS_FILE = "INORHub/INORHub_settings.json"
local SCALE_MIN, SCALE_MAX = 0.6, 1.4
local settings = { scale = 1, layout = "potrait", alpha = 0 }
pcall(function()
    if isfile and readfile and isfile(SETTINGS_FILE) then
        local d = HttpService:JSONDecode(readfile(SETTINGS_FILE))
        if type(d) == "table" then
            if type(d.scale) == "number" then settings.scale = d.scale end
            if type(d.layout) == "string" then settings.layout = d.layout end
            if type(d.alpha) == "number" then settings.alpha = math.clamp(d.alpha, 0, 0.9) end
            -- PATCH: inspect / inspectPic / inspectCard tidak dibaca dari file lagi (selalu AKTIF otomatis)
            if d.inspectMode == "APPEND" then settings.inspectMode = "APPEND" end
        end
    end
end)
local function saveSettings()
    pcall(function()
        if writefile then writefile(SETTINGS_FILE, HttpService:JSONEncode(settings)) end
    end)
end

-- kartu UKURAN
local sizeLbl = label(PageMisc, "UKURAN UI", 11, C.sub)
sizeLbl.Size = UDim2.new(1, 0, 0, 18)
sizeLbl.Position = UDim2.new(0, 4, 0, 0)
sizeLbl.LayoutOrder = -18

local sizeCard = new("Frame", {
    Size = UDim2.new(1, 0, 0, 94), BackgroundColor3 = C.panel,
    BorderSizePixel = 0, LayoutOrder = -17,
}, PageMisc)
round(sizeCard, 12)
UTIL.slice()
outline(sizeCard, Color3.new(1, 1, 1), 0.92)

local presetRow = new("Frame", {
    Size = UDim2.new(1, -16, 0, 34), Position = UDim2.new(0, 8, 0, 8), BackgroundTransparency = 1,
}, sizeCard)
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, presetRow)

local stepRow = new("Frame", {
    Size = UDim2.new(1, -16, 0, 34), Position = UDim2.new(0, 8, 0, 50), BackgroundTransparency = 1,
}, sizeCard)

local sizeValLbl = label(stepRow, "UKURAN  100%", 12, C.text, Enum.TextXAlignment.Center)
sizeValLbl.Position = UDim2.new(0, 62, 0, 0)
sizeValLbl.Size = UDim2.new(1, -124, 1, 0)

local function maxFit()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
    return math.max(SCALE_MIN, math.min(SCALE_MAX, (vp.X - 16) / W, (vp.Y - 16) / H))
end

local function setUiScale(s, save)
    s = math.clamp(math.floor(s * 20 + 0.5) / 20, SCALE_MIN, maxFit())
    local old = MainScale:GetAttribute("Target") or 1
    MainScale:SetAttribute("Target", s)
    local dx, dy = W * (s - old) / 2, H * (s - old) / 2
    local p = Main.Position
    Main.Position = UDim2.new(p.X.Scale, p.X.Offset - dx, p.Y.Scale, p.Y.Offset - dy)
    TweenService:Create(MainScale, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Scale = s,
    }):Play()
    sizeValLbl.Text = "UKURAN  " .. math.floor(s * 100 + 0.5) .. "%"
    settings.scale = s
    pcall(function() if UTIL.fitCatalog then UTIL.fitCatalog() end end)
    if save then saveSettings() end
end

UTIL.slice()
local presets = { { "KECIL", 0.8 }, { "NORMAL", 1 }, { "BESAR", 1.2 } }
for i, pr in ipairs(presets) do
    local pb = button(presetRow, pr[1], C.panel2, UDim2.new(0, 0, 0, 0), UDim2.new(1 / 3, -4, 1, 0))
    pb.LayoutOrder = i
    pb.MouseButton1Click:Connect(function() setUiScale(pr[2], true) end)
end

local minusBtn = button(stepRow, "–", C.panel2, UDim2.new(0, 0, 0, 0), UDim2.new(0, 56, 1, 0))
minusBtn.TextSize = 18
minusBtn.MouseButton1Click:Connect(function()
    setUiScale((MainScale:GetAttribute("Target") or 1) - 0.05, true)
end)
local plusBtn = button(stepRow, "+", C.panel2, UDim2.new(1, -56, 0, 0), UDim2.new(0, 56, 1, 0))
plusBtn.TextSize = 18
plusBtn.MouseButton1Click:Connect(function()
    setUiScale((MainScale:GetAttribute("Target") or 1) + 0.05, true)
end)

-- kartu MODEL UI (potret / landscape)
local LAYOUTS = {
    potrait   = { w = 300, h = 424, name = "POTRAIT", hint = "jendela tinggi / vertikal" },
    landscape = { w = 440, h = 312, name = "LANDSCAPE", hint = "jendela lebar / horizontal" },
}
local layoutKeys = { "potrait", "landscape" }

local layoutLbl = label(PageMisc, "MODEL UI", 11, C.sub)
layoutLbl.Size = UDim2.new(1, 0, 0, 18)
layoutLbl.Position = UDim2.new(0, 4, 0, 0)
layoutLbl.LayoutOrder = -16

UTIL.slice()
local layoutCard = new("Frame", {
    Size = UDim2.new(1, 0, 0, 78), BackgroundColor3 = C.panel,
    BorderSizePixel = 0, LayoutOrder = -15,
}, PageMisc)
round(layoutCard, 12)
outline(layoutCard, Color3.new(1, 1, 1), 0.92)

local layoutRow = new("Frame", {
    Size = UDim2.new(1, -16, 0, 34), Position = UDim2.new(0, 8, 0, 8), BackgroundTransparency = 1,
}, layoutCard)
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, layoutRow)

local layoutInfo = label(layoutCard, "", 10, C.sub, Enum.TextXAlignment.Center)
layoutInfo.Size = UDim2.new(1, -16, 0, 20)
layoutInfo.Position = UDim2.new(0, 8, 0, 50)

local layoutBtns = {}
local function setLayout(key, save)
    if not LAYOUTS[key] then key = "potrait" end
    local Lo = LAYOUTS[key]
    local oldW, oldH = W, H
    W, H = Lo.w, Lo.h
    PAGE_H = H - PAGE_Y - 78
    local s = MainScale:GetAttribute("Target") or 1
    local p = Main.Position
    Main.Size = UDim2.new(0, W, 0, H)
    Main.Position = UDim2.new(p.X.Scale, p.X.Offset - (W - oldW) * s / 2, p.Y.Scale, p.Y.Offset - (H - oldH) * s / 2)
    for _, pg in pairs(pages) do
        pg.Size = UDim2.new(pg.Size.X.Scale, pg.Size.X.Offset, 0, PAGE_H - (pg:GetAttribute("SubOff") or 0))
    end
    for i, k in ipairs(layoutKeys) do
        if layoutBtns[i] then layoutBtns[i].BackgroundColor3 = (k == key) and C.accent or C.panel2 end
    end
    layoutInfo.Text = "MODEL: " .. Lo.name .. "  (" .. Lo.hint .. ")"
    settings.layout = key
    setUiScale(s, false) -- sesuaikan lagi supaya jendela tetap muat di layar
    if save then saveSettings() end
end
UTIL.slice()
for i, k in ipairs(layoutKeys) do
    local lb = button(layoutRow, LAYOUTS[k].name, C.panel2, UDim2.new(0, 0, 0, 0), UDim2.new(1 / 2, -3, 1, 0))
    lb.LayoutOrder = i
    lb.MouseButton1Click:Connect(function() setLayout(k, true) end)
    layoutBtns[i] = lb
end

-- kartu TRANSPARAN (atur tembus pandang jendela)
local ALPHA_MAX = 0.9
local alphaLbl = label(PageMisc, "TRANSPARAN", 11, C.sub)
alphaLbl.Size = UDim2.new(1, 0, 0, 18)
alphaLbl.Position = UDim2.new(0, 4, 0, 0)
alphaLbl.LayoutOrder = -14

local alphaCard = new("Frame", {
    Size = UDim2.new(1, 0, 0, 98), BackgroundColor3 = C.panel,
    BorderSizePixel = 0, LayoutOrder = -13,
}, PageMisc)
round(alphaCard, 12)
outline(alphaCard, Color3.new(1, 1, 1), 0.92)

local alphaRow = new("Frame", {
    Size = UDim2.new(1, -16, 0, 34), Position = UDim2.new(0, 8, 0, 8), BackgroundTransparency = 1,
}, alphaCard)
local alphaVal = label(alphaRow, "TRANSPARAN  0%", 12, C.text, Enum.TextXAlignment.Center)
alphaVal.Position = UDim2.new(0, 62, 0, 0)
alphaVal.Size = UDim2.new(1, -124, 1, 0)

local aSlide = new("TextButton", {
    Text = "", AutoButtonColor = false, Position = UDim2.new(0, 18, 0, 64), Size = UDim2.new(1, -36, 0, 10),
    BackgroundColor3 = C.panel2, BorderSizePixel = 0,
}, alphaCard)
UTIL.slice()
round(aSlide, 5)
local aFill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, aSlide)
round(aFill, 5)
new("UIGradient", { Color = accentSeq() }, aFill)
local aKnob = new("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(22, 22),
    BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 3,
}, aSlide)
round(aKnob, 11)
outline(aKnob, Color3.fromRGB(150, 165, 225), 0.45)

local alphaList = {}
local function isWindowShell(inst)
    if not (inst and inst:IsA("GuiObject")) then return false end
    if inst:GetAttribute("NoAlpha") then return false end
    -- tolak semua kontrol / konten
    if inst:IsA("TextButton") or inst:IsA("TextBox") or inst:IsA("ImageButton") then return false end
    if inst:IsA("TextLabel") or inst:IsA("ImageLabel") then return false end
    if inst:IsA("ViewportFrame") then return false end
    if inst:IsA("ScrollingFrame") then return false end
    local n = inst.Name
    if n == "Main" or n == "Backdrop" or n == "INORHub_Catalog" then return true end
    if inst:GetAttribute("AlphaBg") == true then return true end
    return false
end
local function registerAlpha(inst)
    if not isWindowShell(inst) then return end
    if inst:GetAttribute("AlphaReg") then return end
    if inst:GetAttribute("AlphaBase") == nil then
        local base = inst.BackgroundTransparency
        if base >= 1 then return end
        inst:SetAttribute("AlphaBase", base)
    end
    inst:SetAttribute("AlphaReg", true)
    table.insert(alphaList, inst)
end
UTIL.slice()
local function applyOneAlpha(inst, a)
    if not (inst and inst.Parent) then return end
    local base = inst:GetAttribute("AlphaBase")
    if type(base) ~= "number" then
        base = inst.BackgroundTransparency
        if base >= 1 then return end
        inst:SetAttribute("AlphaBase", base)
    end
    local k = inst:GetAttribute("AlphaScale")
    if type(k) == "number" then a = a * k end
    inst.BackgroundTransparency = base + (1 - base) * a
end
local function rebuildAlphaList()
    table.clear(alphaList)
    for _, inst in ipairs(ScreenGui:GetDescendants()) do
        if inst:GetAttribute("AlphaReg") then inst:SetAttribute("AlphaReg", nil) end
    end
    for _, inst in ipairs({ Main, FX.root, ScreenGui:FindFirstChild("INORHub_Catalog") }) do
        if inst then registerAlpha(inst) end
    end
    for _, inst in ipairs(ScreenGui:GetDescendants()) do
        if inst:GetAttribute("AlphaBg") then registerAlpha(inst) end
    end
end
local function setAlpha(a, save, force)
    a = math.clamp(math.floor(a * 20 + 0.5) / 20, 0, ALPHA_MAX)
    if a == settings.alpha and not force then return end
    settings.alpha = a
    if force or #alphaList == 0 then
        rebuildAlphaList()
    end
    local catRoot = ScreenGui:FindFirstChild("INORHub_Catalog")
    for _, inst in ipairs({ Main, FX.root, catRoot }) do
        if inst then registerAlpha(inst) end
    end
    local alive = {}
    for _, inst in ipairs(alphaList) do
        if inst and inst.Parent then
            applyOneAlpha(inst, a)
            alive[#alive + 1] = inst
        end
    end
    alphaList = alive
    local r = a / ALPHA_MAX
    aFill.Size = UDim2.new(r, 0, 1, 0)
    aKnob.Position = UDim2.new(r, 0, 0.5, 0)
    alphaVal.Text = "TRANSPARAN  " .. math.floor(a * 100 + 0.5) .. "%"
    if save then saveSettings() end
end

UTIL.slice()
local aMinus = button(alphaRow, "–", C.panel2, UDim2.new(0, 0, 0, 0), UDim2.new(0, 56, 1, 0))
aMinus.TextSize = 18
aMinus.MouseButton1Click:Connect(function() setAlpha(settings.alpha - 0.05, true) end)
local aPlus = button(alphaRow, "+", C.panel2, UDim2.new(1, -56, 0, 0), UDim2.new(0, 56, 1, 0))
aPlus.TextSize = 18
aPlus.MouseButton1Click:Connect(function() setAlpha(settings.alpha + 0.05, true) end)

do -- geser slider (sentuh / mouse)
    local dragging = false
    local function fromX(x)
        local w = math.max(aSlide.AbsoluteSize.X, 1)
        setAlpha(math.clamp((x - aSlide.AbsolutePosition.X) / w, 0, 1) * ALPHA_MAX, false)
    end
    aSlide.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            fromX(i.Position.X)
        end
    end)
    track(UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
            fromX(i.Position.X)
        end
    end))
    track(UIS.InputEnded:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
            saveSettings()
        end
    end))
end

-- TOMBOL UI: tombol buka KATALOG. Dua fitur terpisah, satu tempat (MISC > TOMBOL):
--   OTOMATIS = cuma on/off (bawaan: ON) -> ukuran & tempat tombol diatur sendiri
--   MANUAL   = atur ukuran bulatan, ukuran ikon & posisi, lalu SAVE untuk mengunci
-- Mode terakhir yang dipilih tersimpan & dimuat otomatis (manual tetap manual sampai OTOMATIS dinyalakan lagi).
UTIL.slice()
;(function() -- dibungkus fungsi sendiri supaya tidak menambah jumlah variabel lokal fungsi induk (batas 200)
    local TopW = UTIL.topbar
    if not (TopW and TopW.manual) then return end
    local m = TopW.manual
    local SIZE_MIN, SIZE_MAX = 24, 90 -- px
    local ICON_MIN, ICON_MAX = 20, 80 -- persen dari bulatan

    local tbLbl = label(PageMisc, "TOMBOL UI", 11, C.sub)
    tbLbl.Size = UDim2.new(1, 0, 0, 18)
    tbLbl.Position = UDim2.new(0, 4, 0, 0)
    tbLbl.LayoutOrder = 20

    -- PATCH: tombol buka di DALAM menu Roblox (ikon hamburger). Matikan kalau mau tombol luar lagi.
    do
        local mbSet = createToggle("TOMBOL DI DALAM MENU ROBLOX", 25, function(on)
            if UTIL.menuBtn then UTIL.menuBtn.setEnabled(on) end
        end, PageMisc)
        mbSet(not UTIL.menuBtn or UTIL.menuBtn.enabled ~= false)
    end

    local setAutoSwitch, refresh, tbStatus, lockLayer
    local boxSize, boxIcon, boxX, boxY
    local shownAuto
    local function r1(v) return math.floor(v * 10 + 0.5) / 10 end
    local function iconPct() return math.floor(m.icon * 100 + 0.5) end

    local function report()
        if not tbStatus then return end
        if not m.on then
            tbStatus.Text = "OTOMATIS aktif - ukuran & tempat diatur sendiri"
            tbStatus.TextColor3 = C.on
        elseif TopW.dirty() then
            tbStatus.Text = "MANUAL - belum disimpan, tekan SAVE"
            tbStatus.TextColor3 = C.orange
        else
            tbStatus.Text = "MANUAL - tersimpan & terkunci ✓"
            tbStatus.TextColor3 = C.on
        end
    end

    function refresh()
        if lockLayer then lockLayer.Visible = not m.on end
        if shownAuto ~= (not m.on) then
            shownAuto = not m.on
            if setAutoSwitch then setAutoSwitch(shownAuto) end
        end
        if boxSize then boxSize.Text = tostring(m.size) end
        if boxIcon then boxIcon.Text = tostring(iconPct()) end
        if boxX then boxX.Text = tostring(r1(m.x)) end
        if boxY then boxY.Text = tostring(r1(m.y)) end
    end

    local function setAuto(on)
        if not on and not m.seeded then TopW.seed() end -- masuk MANUAL: mulai dari ukuran & posisi tombol sekarang
        m.on = not on
        if m.on and not TopW.saved then TopW.save(true) else TopW.save() end -- simpan pilihan mode
        refresh()
        TopW.apply()
        report()
    end

    -- ===== OTOMATIS (on / off) =====
    setAutoSwitch = createToggle("MODE OTOMATIS", 21, setAuto, PageMisc)
    local hintA = label(PageMisc, "ON (bawaan): ukuran tombol mengikuti topbar Roblox dan tempatnya dicari sendiri, menghindari tombol lain. Matikan untuk mengatur manual.", 10, C.sub)
    hintA.Size = UDim2.new(1, -8, 0, 42)
    hintA.TextWrapped = true
    hintA.TextYAlignment = Enum.TextYAlignment.Top
    hintA.LayoutOrder = 22

    -- ===== MANUAL =====
    local mLbl = label(PageMisc, "MANUAL", 11, C.sub)
    mLbl.Size = UDim2.new(1, 0, 0, 18)
    mLbl.Position = UDim2.new(0, 4, 0, 0)
    mLbl.LayoutOrder = 23

    local card = new("Frame", {
        Size = UDim2.new(1, 0, 0, 282), BackgroundColor3 = C.panel,
        BorderSizePixel = 0, LayoutOrder = 24,
    }, PageMisc)
    round(card, 12)
    outline(card, Color3.new(1, 1, 1), 0.92)

    local hintM = label(card, "Atur ukuran bulatan, ikon & posisi (X/Y = persen layar, X 0 = kiri, Y 0 = atas). Tekan SAVE untuk mengunci: posisi & ukuran tetap dan dimuat otomatis.", 10, C.sub)
    hintM.Size = UDim2.new(1, -16, 0, 42)
    hintM.Position = UDim2.new(0, 8, 0, 6)
    hintM.TextWrapped = true
    hintM.TextYAlignment = Enum.TextYAlignment.Top

    tbStatus = label(card, "", 10, C.sub)
    tbStatus.Size = UDim2.new(1, -16, 0, 18)
    tbStatus.Position = UDim2.new(0, 8, 0, 258)

    local function live() -- perubahan manual langsung terlihat (belum disimpan sampai SAVE)
        refresh()
        TopW.apply()
        report()
    end
    local function setSize(v)
        if not m.on then return end
        m.size = math.clamp(math.floor(v + 0.5), SIZE_MIN, SIZE_MAX)
        live()
    end
    local function setIcon(pct)
        if not m.on then return end
        m.icon = math.clamp(math.floor(pct + 0.5), ICON_MIN, ICON_MAX) / 100
        live()
    end
    local function setPos(nx, ny)
        if not m.on then return end
        if nx then m.x = math.clamp(r1(nx), 0, 100) end
        if ny then m.y = math.clamp(r1(ny), 0, 100) end
        m.seeded = true
        live()
    end

    local function repeatBtn(btn, fn) -- tahan = ulang terus
        local token = 0
        btn.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
                token += 1
                local id = token
                fn()
                task.spawn(function()
                    task.wait(0.4)
                    while token == id and btn.Parent do
                        fn()
                        task.wait(0.05)
                    end
                end)
            end
        end)
        btn.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
                token += 1
            end
        end)
    end

    UTIL.slice()
    -- baris UKURAN BULATAN:  [-] [angka] [+]
    local function stepRow(y, title, step, onStep, onBox, getText)
        local l = label(card, title, 11, C.sub)
        l.Size = UDim2.new(0, 88, 0, 34)
        l.Position = UDim2.new(0, 8, 0, y)
        local minus = button(card, "–", C.panel2, UDim2.new(0, 98, 0, y), UDim2.new(0, 36, 0, 34))
        minus.TextSize = 18
        repeatBtn(minus, function() onStep(-step) end)
        local box = numberBox(card, UDim2.new(0, 138, 0, y + 1), UDim2.new(0, 58, 0, 32), getText(), onBox, getText)
        local plus = button(card, "+", C.panel2, UDim2.new(0, 200, 0, y), UDim2.new(0, 36, 0, 34))
        plus.TextSize = 18
        repeatBtn(plus, function() onStep(step) end)
        return box
    end
    boxSize = stepRow(52, "BULATAN px", 1, function(d) setSize(m.size + d) end,
        function(n) setSize(n) end, function() return tostring(m.size) end)
    boxIcon = stepRow(92, "IKON %", 5, function(d) setIcon(iconPct() + d) end,
        function(n) setIcon(n) end, function() return tostring(iconPct()) end)

    UTIL.slice()
    -- baris POSISI: X [..] Y [..]
    local function small(text, x, y, w)
        local l = label(card, text, 11, C.sub)
        l.Size = UDim2.new(0, w, 0, 32)
        l.Position = UDim2.new(0, x, 0, y)
        return l
    end
    small("X", 8, 134, 14)
    boxX = numberBox(card, UDim2.new(0, 24, 0, 134), UDim2.new(0, 56, 0, 32), r1(m.x),
        function(n) setPos(n, nil) end, function() return tostring(r1(m.x)) end)
    small("Y", 92, 134, 14)
    boxY = numberBox(card, UDim2.new(0, 108, 0, 134), UDim2.new(0, 56, 0, 32), r1(m.y),
        function(n) setPos(nil, n) end, function() return tostring(r1(m.y)) end)

    -- panah geser posisi
    local arrows = {
        { "◀", -0.5, 0 }, { "▶", 0.5, 0 }, { "▲", 0, -0.5 }, { "▼", 0, 0.5 },
    }
    for idx, a in ipairs(arrows) do
        local b = button(card, a[1], C.panel2, UDim2.new(0, 8 + (idx - 1) * 43, 0, 174), UDim2.new(0, 38, 0, 34))
        b.TextSize = 16
        repeatBtn(b, function() setPos(m.x + a[2], m.y + a[3]) end)
    end

    -- SAVE (kunci manual) & RESET
    local saveBtn = button(card, "SAVE", C.accent, UDim2.new(0, 8, 0, 216), UDim2.new(0.5, -12, 0, 36))
    saveBtn.TextSize = 13
    saveBtn.MouseButton1Click:Connect(function()
        if not m.on then return end
        m.seeded = true
        TopW.save(true)
        report()
    end)
    local resetTb = button(card, "RESET", Color3.fromRGB(95, 30, 40), UDim2.new(0.5, 4, 0, 216), UDim2.new(0.5, -12, 0, 36))
    resetTb.MouseButton1Click:Connect(function() -- kembali ke OTOMATIS & hapus simpanan manual
        m.on, m.seeded, m.x, m.y, m.size, m.icon = false, false, 12, 6, 44, TOPBAR_CONFIG.IconSize or 0.4
        TopW.saved = nil
        pcall(function() if delfile and isfile and isfile(TopW.POS_FILE) then delfile(TopW.POS_FILE) end end)
        TopW.save()
        refresh()
        TopW.apply()
        report()
    end)

    -- selimut: selama OTOMATIS menyala, kartu MANUAL terkunci (tidak bisa disentuh)
    lockLayer = new("TextButton", {
        Text = "OTOMATIS AKTIF\nmatikan MODE OTOMATIS untuk mengatur manual",
        TextSize = 11, Font = Enum.Font.GothamBold, TextColor3 = C.text, TextWrapped = true,
        BackgroundColor3 = C.panel, BackgroundTransparency = 0.3, AutoButtonColor = false,
        BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, 0), ZIndex = 10,
    }, card)
    round(lockLayer, 12)

    refresh()
    report()
end)()

-- sub-tab MISC: KAMERA | SERVER | TAMPILAN | TOMBOL (tema, ukuran, model UI, transparan, posisi tombol)
UTIL.slice()
UIK.subtabs(PageMisc, {
    { name = "KAMERA", orders = { -26, -25 }, dropLabel = true },
    { name = "SERVER", orders = { 6, 8 }, dropLabel = true },
    { name = "TAMPILAN", orders = { -22, -13 } },
    { name = "TOMBOL", orders = { 20, 25 }, dropLabel = true },
})

-- SINKRON MENU ROBLOX: item & model 3D yang kamu pakai ikut tampil di menu "Avatar <nama>" dan kartu pemain (lib InspectSync)
-- settings.inspectMode: "REPLACE" (daftar diganti item yang sedang dipakai) atau "APPEND" (ditambahkan di bawah daftar asli)
do
    local function applyInspect(on, quiet)
        settings.inspect = on and true or false
        if not quiet then saveSettings() end
        if on then
            local IS = UTIL.Lib.try("InspectSync")
            if IS then
                IS.start({
                    -- prioritaskan model try-on AVATAR tab; kalau tidak ada, pakai karakter yang sedang tampil
                    -- (termasuk item katalog yang sudah dipasang)
                    getSource = function()
                        local tm = UTIL.cloneModel and UTIL.cloneModel()
                        if tm and tm.Parent then return tm end
                        return UTIL.char()
                    end,
                    getExtra = function()
                        local t, seen = {}, {}
                        for _, it in ipairs(UTIL.wornList or {}) do
                            local id = tonumber(it.id)
                            if id and id > 0 and it.kind ~= "gear" and not seen[id] then
                                seen[id] = true
                                t[#t + 1] = id
                            end
                        end
                        return t
                    end,
                    mode = settings.inspectMode or "REPLACE",
                    pic = settings.inspectPic ~= false,   -- foto/3D di menu "Avatar <nama>"
                    card = settings.inspectCard == true,  -- kartu pemain di daftar pemain
                })
            end
        else
            local IS = UTIL.Lib.cache.InspectSync
            if IS then IS.stop() end
        end
    end
    -- PATCH: toggle SINKRON MENU ROBLOX / PROFIL 3D IKUT KATALOG / KARTU PEMAIN IKUT KATALOG tidak ditampilkan lagi,
    -- ketiganya selalu AKTIF otomatis.
    settings.inspect, settings.inspectPic, settings.inspectCard = true, true, true
    task.delay(2, function() applyInspect(true, true) end)
end

-- pasang pengaturan tersimpan
setUiScale(settings.scale, false)
setLayout(settings.layout, false)
setAlpha(settings.alpha, false, true)
end
end

task.wait()
-- RESPAWN HANDLER
track(Player.CharacterAdded:Connect(function(char)
    if X.userAll then -- skala SEMUA buatan sendiri dipasang lagi di karakter baru
        task.delay(1.6, function()
            D.dirty = true
            if X.flushDesc then task.spawn(X.flushDesc) end
        end)
    end
    stopFreecam()
    task.delay(1, restoreControls)
    -- setelah respawn: terapkan lagi SEMBUNYI/LEPAS yang tersimpan
    task.delay(1.2, function()
        if not (UTIL.char() and UTIL.char().Parent) then return end
        pcall(X.enforceBanned)
        pcall(X.hideStep)
    end)
    -- setelah respawn: kalau user sedang force R6/R15, pasang ulang
    task.delay(1.4, function()
        local want = UTIL._forceWantedRig
        if not want then return end
        if not (UTIL.char() and UTIL.char().Parent) then return end
        pcall(function()
            setStatus("Respawn → pasang ulang " .. want .. "…", C.sub)
            W.forceCharacterRig(want)
            task.delay(0.5, function()
                pcall(X.enforceBanned)
                pcall(X.hideStep)
                if onChanged then onChanged(true) end
                if W.pvObj then W.pvObj:refresh(0.05) end
            end)
        end)
    end)
end))

ScreenGui.Destroying:Connect(function()
    stopFreecam()
    for _, c in ipairs(connections) do c:Disconnect() end
    if clickSound then clickSound:Destroy() end
end)

-- ===== TUTORIAL PERTAMA KALI =====
-- Muncul sekali saja (ditandai file INORHub/INORHub_tutorial.json). Hapus file itu / set Force = true untuk melihat lagi.
do
    local TC = TUTORIAL_CONFIG
    local TFILE = "INORHub/INORHub_tutorial.json"
    local function tutSeen()
        if TC.Force then return false end
        local ok, r = pcall(function()
            if isfile and isfile(TFILE) then return true end
            if getgenv and getgenv().__INORHUB_TUT_DONE then return true end
            return false
        end)
        return ok and r == true
    end
    local function tutMark()
        pcall(function() if getgenv then getgenv().__INORHUB_TUT_DONE = true end end)
        pcall(function()
            if not writefile then return end
            if makefolder and isfolder and not isfolder("INORHub") then makefolder("INORHub") end
            writefile(TFILE, HttpService:JSONEncode({ done = true }))
        end)
    end
    local function tgt() return UTIL.tut or {} end
    -- posisi & ukuran objek dalam koordinat layar penuh.
    -- Roblox melaporkan AbsolutePosition tanpa inset topbar (selisih ~58px) padahal Position kita dihitung dari ujung layar.
    -- Selisihnya diukur langsung lewat "probe" di (0,0) supaya otomatis benar di semua HP / versi Roblox.
    local probe
    local function absRect(o)
        local p, sz = o.AbsolutePosition, o.AbsoluteSize
        if probe and probe.Parent then
            local q = probe.AbsolutePosition
            if math.abs(q.X) < 200 and math.abs(q.Y) < 200 then p = p - q end
        end
        return p, sz
    end
    local function vis(o)
        return o and o.Parent and o.AbsoluteSize.X > 4 and o.AbsoluteSize.Y > 4 and o:IsDescendantOf(game)
    end
    local function ensureMain()
        if Main.Visible then return end
        Main.Visible = true
        pcall(function() ShowBtn.Visible = false end)
        local g = MainScale:GetAttribute("Target") or 1
        MainScale.Scale = g * 0.9
        TweenService:Create(MainScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = g }):Play()
        task.wait(0.4)
    end
    local function openCat()
        ensureMain()
        selectTab(5)
        if tgt().open then tgt().open() end
        task.wait(0.6)
    end
    local function catPick(name)
        openCat()
        if tgt().selectCat then tgt().selectCat(name) end
        task.wait(0.35)
    end
    -- { judul, isi, fungsi-target (boleh nil), fungsi-persiapan (boleh nil) }
    local STEPS = {
        { "Selamat datang! 👋", "Ini <b>KATALOG</b>: coba baju, rambut, aksesoris & badan dari katalog Roblox di avatarmu — <b>tanpa beli</b>.\nIkuti panah kuning ya, cuma 1 menit.", nil, nil },
        { "Tombol menu", "Ketuk <b>tombol ini</b> untuk <b>buka / tutup</b> menu KATALOG.", function()
            if vis(UTIL.tutIcon) then return UTIL.tutIcon end
            if vis(ShowBtn) then return ShowBtn end
            return vis(Main) and Header or nil
        end, function() if tgt().close then tgt().close() end end },
        { "4 tab utama", "<b>CLOTHES</b> = katalog item\n<b>EMOTE</b> = emote & animasi\n<b>AVATAR</b> = salin avatar orang\n<b>MISC</b> = kamera & server", function() return TabBar end, ensureMain },
        { "Buka katalog", "Di tab CLOTHES, tekan <b>BUKA KATALOG</b>.\n(Coba tekan sendiri, atau tekan LANJUT.)", function() return tgt().openBtn end, function()
            ensureMain() selectTab(5) if tgt().close then tgt().close() end end },
        { "Cari item", "Ketik nama item di sini lalu <b>Enter</b>.\nContoh: <i>hoodie</i>, <i>white hair</i>.", function() return tgt().search end, openCat },
        { "Kategori", "Geser tab ini untuk pindah kategori:\n<b>Aksesoris, Rambut, Baju, Celana, Badan, Bundle</b>.", function() return tgt().tabs end, function() catPick("SEMUA") end },
        { "Sub-tab Klasik", "Di <b>Baju</b> & <b>Celana</b> ada sub-tab\n<b>Kemeja / Kaus / Celana Panjang Klasik</b> dan versi 3D.", function() return tgt().subs end, function() catPick("BAJU") end },
        { "Pakai item", "<b>Ketuk kartu</b> = pakai.\n<b>Ketuk lagi</b> = lepas.\n<b>♥</b> di kartu = simpan ke Favorit.\nBundle = ganti badan, baju tetap.", function() return tgt().grid end, function() catPick("BAJU") end },
        { "Punya link / ID?", "Tempel <b>link atau ID item</b> di kolom ini, lalu tekan <b>PAKAI</b>.", function() return tgt().link end, openCat },
        { "Sumber item", "Tombol <b>⚙</b> ini mengganti sumber: populer, terbaru, UGC, limited, dll.", function() return tgt().srcBtn end, openCat },
        { "Warna kulit", "Buka tab <b>Warna kulit</b>.\n1) Ketuk bagian badan\n2) Pilih warna di palet\n(<b>RESET</b> = warna asli)", function()
            local f = tgt().skinPanel return f and f() end, function() catPick("WARNA KULIT") end },
        { "Selesai! 🎉", "Kamu siap! Tutup katalog dengan tombol <b>X</b>.\nSelamat bereksperimen dengan avatarmu.", nil, function()
            if tgt().close then tgt().close() end end },
    }
    local function runTutorial()
        local t0 = os.clock()
        while ScreenGui.Parent and ScreenGui:FindFirstChild("Splash") and os.clock() - t0 < 20 do task.wait(0.2) end
        task.wait(0.5)
        if not ScreenGui.Parent then return end
        local Z = 290
        local gui = new("Folder", { Name = "INORHub_Tutorial" }, ScreenGui)
        probe = new("Frame", {
            Name = "Probe", BackgroundTransparency = 1, BorderSizePixel = 0, Active = false,
            Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(1, 1),
        }, gui)
        local dims = {}
        for k = 1, 4 do
            dims[k] = new("Frame", {
                BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0,
                ZIndex = Z, Active = false,
            }, gui)
        end
        local ring = new("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = Z + 5, Visible = false }, gui)
        round(ring, 10)
        local rst = new("UIStroke", { Color = Color3.fromRGB(255, 226, 120), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, ring)
        TweenService:Create(rst, TweenInfo.new(0.55, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.7 }):Play()
        local arrow = new("TextLabel", {
            BackgroundTransparency = 1, Text = "▼", TextSize = 34, Font = Enum.Font.GothamBlack,
            TextColor3 = Color3.fromRGB(255, 226, 120), Size = UDim2.fromOffset(40, 40),
            AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = Z + 6, Visible = false,
        }, gui)
        new("UIStroke", { Color = Color3.fromRGB(0, 0, 0), Thickness = 2 }, arrow)

        local CW, CH = 340, 250
        local card = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.fromOffset(CW, CH), BackgroundColor3 = Color3.fromRGB(18, 21, 30),
            BorderSizePixel = 0, ZIndex = Z + 10, Active = true,
        }, gui)
        round(card, 14)
        outline(card, C.accent, 0.2).Thickness = 2
        local csc = new("UIScale", { Scale = 1 }, card) -- diatur otomatis sesuai ukuran layar
        local fit = 1
        local title = label(card, "", 17, Color3.new(1, 1, 1))
        title.Position, title.Size, title.ZIndex = UDim2.new(0, 16, 0, 12), UDim2.new(1, -32, 0, 26), Z + 11
        local body = label(card, "", 13, Color3.fromRGB(225, 226, 232))
        body.Font = Enum.Font.GothamMedium
        body.RichText = true
        body.Position, body.Size, body.ZIndex = UDim2.new(0, 16, 0, 44), UDim2.new(1, -32, 0, 128), Z + 11
        body.TextWrapped, body.TextYAlignment = true, Enum.TextYAlignment.Top
        local prog = new("Frame", { Position = UDim2.new(0, 16, 1, -64), Size = UDim2.new(1, -32, 0, 4),
            BackgroundColor3 = Color3.fromRGB(42, 47, 65), BorderSizePixel = 0, ZIndex = Z + 11 }, card)
        round(prog, 2)
        local fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255, 200, 70),
            BorderSizePixel = 0, ZIndex = Z + 12 }, prog)
        round(fill, 2)
        local cnt = label(card, "", 10, Color3.fromRGB(128, 136, 160))
        cnt.Position, cnt.Size, cnt.ZIndex = UDim2.new(0, 16, 1, -80), UDim2.new(1, -32, 0, 14), Z + 11
        local skip = button(card, "LEWATI", Color3.fromRGB(42, 47, 65), UDim2.new(0, 16, 1, -50), UDim2.fromOffset(70, 34))
        local back = button(card, "KEMBALI", Color3.fromRGB(42, 47, 65), UDim2.new(1, -184, 1, -50), UDim2.fromOffset(80, 34))
        local nxt = button(card, "LANJUT", C.accent, UDim2.new(1, -96, 1, -50), UDim2.fromOffset(80, 34))
        for _, b in ipairs({ skip, back, nxt }) do b.TextSize = 11 b.ZIndex = Z + 12 end

        local cur, side = nil, "none"
        local i, tok, alive = 1, 0, true
        local cpos = Vector2.new(0, 0)
        local conn
        local function close()
            if not alive then return end
            alive = false
            tutMark()
            if conn then conn:Disconnect() end
            pcall(function() if tgt().close then tgt().close() end end)
            task.wait(0.05)
            gui:Destroy()
        end
        local function placeFrame(r, vp, cw, ch)
            -- pilih sisi untuk kartu: bawah, atas, kanan, kiri (yang muat), kalau tidak ada ambil yang terluas
            local sp = { bottom = vp.Y - (r.Y + r.H), top = r.Y, right = vp.X - (r.X + r.W), left = r.X }
            local need = { bottom = ch + 50 * fit, top = ch + 50 * fit, right = cw + 50 * fit, left = cw + 50 * fit }
            local pick
            for _, k in ipairs({ "bottom", "top", "right", "left" }) do
                if sp[k] >= need[k] then pick = k break end
            end
            if not pick then
                local best = -1
                for k, v in pairs(sp) do
                    local frac = v / need[k]
                    if frac > best then best, pick = frac, k end
                end
            end
            return pick
        end
        local function step(dt)
            if not alive then return end
            local vp = ScreenGui.AbsoluteSize
            -- auto-scale: kartu mengecil / membesar mengikuti ukuran layar HP
            fit = math.clamp(math.min(vp.Y / 430, vp.X / 760), 0.6, 1.15)
            if math.abs(csc.Scale - fit) > 0.005 then csc.Scale = fit end
            local cw, ch = CW * fit, CH * fit
            local o = cur
            local want
            if o and vis(o) then
                local p, sz = absRect(o)
                local pad = 6 * fit
                local r = { X = p.X - pad, Y = p.Y - pad, W = sz.X + pad * 2, H = sz.Y + pad * 2 }
                dims[1].Position, dims[1].Size = UDim2.fromOffset(0, 0), UDim2.fromOffset(vp.X, math.max(0, r.Y))
                dims[2].Position, dims[2].Size = UDim2.fromOffset(0, r.Y + r.H), UDim2.fromOffset(vp.X, math.max(0, vp.Y - r.Y - r.H))
                dims[3].Position, dims[3].Size = UDim2.fromOffset(0, r.Y), UDim2.fromOffset(math.max(0, r.X), r.H)
                dims[4].Position, dims[4].Size = UDim2.fromOffset(r.X + r.W, r.Y), UDim2.fromOffset(math.max(0, vp.X - r.X - r.W), r.H)
                ring.Visible = true
                ring.Position, ring.Size = UDim2.fromOffset(r.X, r.Y), UDim2.fromOffset(r.W, r.H)
                side = placeFrame(r, vp, cw, ch)
                local cx = math.clamp(r.X + r.W / 2, cw / 2 + 10, vp.X - cw / 2 - 10)
                local cy = math.clamp(r.Y + r.H / 2, ch / 2 + 10, vp.Y - ch / 2 - 10)
                local bob = math.sin(os.clock() * 7) * 5 * fit
                local gap, ag = 34 * fit, 18 * fit
                arrow.Visible = true
                arrow.Size = UDim2.fromOffset(40 * fit, 40 * fit)
                arrow.TextSize = math.floor(34 * fit)
                if side == "bottom" then
                    want = Vector2.new(cx, r.Y + r.H + gap + ch / 2)
                    arrow.Text, arrow.Position = "▲", UDim2.fromOffset(r.X + r.W / 2, r.Y + r.H + ag + bob)
                elseif side == "top" then
                    want = Vector2.new(cx, r.Y - gap - ch / 2)
                    arrow.Text, arrow.Position = "▼", UDim2.fromOffset(r.X + r.W / 2, r.Y - ag - bob)
                elseif side == "right" then
                    want = Vector2.new(r.X + r.W + gap + cw / 2, cy)
                    arrow.Text, arrow.Position = "◀", UDim2.fromOffset(r.X + r.W + ag + bob, r.Y + r.H / 2)
                else
                    want = Vector2.new(r.X - gap - cw / 2, cy)
                    arrow.Text, arrow.Position = "▶", UDim2.fromOffset(r.X - ag - bob, r.Y + r.H / 2)
                end
                want = Vector2.new(math.clamp(want.X, cw / 2 + 6, vp.X - cw / 2 - 6), math.clamp(want.Y, ch / 2 + 6, vp.Y - ch / 2 - 6))
            else
                for k = 1, 4 do dims[k].Position, dims[k].Size = UDim2.fromOffset(0, 0), UDim2.fromOffset(k == 1 and vp.X or 0, k == 1 and vp.Y or 0) end
                ring.Visible, arrow.Visible = false, false
                want = Vector2.new(vp.X / 2, vp.Y / 2)
            end
            if cpos.X == 0 then cpos = want end
            cpos = cpos:Lerp(want, math.clamp(dt * 12, 0, 1))
            card.Position = UDim2.fromOffset(cpos.X, cpos.Y)
        end
        local busy = false
        local function show()
            tok += 1
            local my = tok
            busy = true
            local d = STEPS[i]
            title.Text, body.Text = d[1], d[2]
            cnt.Text = ("LANGKAH %d / %d"):format(i, #STEPS)
            TweenService:Create(fill, TweenInfo.new(0.25), { Size = UDim2.new(i / #STEPS, 0, 1, 0) }):Play()
            back.Visible = i > 1
            nxt.Text = (i == #STEPS) and "MULAI" or "LANJUT"
            skip.Visible = i < #STEPS
            cur = nil
            if d[4] then pcall(d[4]) end
            if my ~= tok or not alive then return end
            local okT, t = pcall(function() return d[3] and d[3]() end)
            cur = okT and t or nil
            busy = false
        end
        nxt.MouseButton1Click:Connect(function()
            if busy then return end
            if i >= #STEPS then close() else i += 1 task.spawn(show) end
        end)
        back.MouseButton1Click:Connect(function()
            if busy then return end
            if i > 1 then i -= 1 task.spawn(show) end
        end)
        skip.MouseButton1Click:Connect(close)
        conn = RunService.RenderStepped:Connect(function(dt) pcall(step, dt) end)
        ScreenGui.Destroying:Connect(function() alive = false if conn then conn:Disconnect() end end)
        task.spawn(show)
    end
    if TC.Enabled ~= false and not tutSeen() then
        task.spawn(function() pcall(runTutorial) end)
    end
end

selectTab(UTIL.defaultTab) -- tampilan awal (diatur TAB_CONFIG.Default)
-- ===== SALINAN KHUSUS MAP 9872472334: Rigs.INOREXe (utama) -> PlayerCache.INOREXe.Player & .R6 =====
-- Auto load: semua yang dipakai di avatar (badan, kepala, aksesoris, baju, posisi geser) otomatis ditiru ke rig ini.
-- Rig R15 -> bagian katalog ditempel; rig R6 -> mesh R6 (CharacterMesh / SpecialMesh) ditempel, bagian R15 tidak dipaksa.
if game.PlaceId == UTIL.SPECIAL_PLACE then
    task.spawn(function()
        while not UTIL.ready do task.wait(0.5) end
        local origT, hidden = {}, {}
        local DESC_KEYS = { "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg", "HatAccessory", "HairAccessory",
            "FaceAccessory", "NeckAccessory", "ShouldersAccessory", "FrontAccessory", "BackAccessory", "WaistAccessory",
            "Face", "Shirt", "Pants", "GraphicTShirt", "HeightScale", "WidthScale", "DepthScale", "HeadScale",
            "BodyTypeScale", "ProportionScale", "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor",
            "LeftLegColor", "RightLegColor" }
        local function getTargets(src) -- salinan: PlayerCache.INOREXe.Player dan .R6
            local out = {}
            local holder = UTIL.specialChild(Workspace:FindFirstChild("PlayerCache"))
            if holder then
                for _, nm in ipairs({ "Player", "R6" }) do
                    local m = holder:FindFirstChild(nm)
                    if m and m:IsA("Model") and m ~= src then out[#out + 1] = m end
                end
            end
            return out
        end
        local function tagged(ch)
            return ch:GetAttribute("INORHub") == true or ch:GetAttribute("INORMirror") == true or ch.Name:sub(1, 8) == "INORHub_"
        end
        local descSig = ""
        local function sigOf(src, rig, withDesc)
            local t = { tostring(rig), tostring(#rig:GetChildren()), tostring(UTIL.rigOfModel(rig)) }
            for _, ch in ipairs(src:GetChildren()) do
                if ch:IsA("BasePart") then
                    t[#t + 1] = ch.Name .. ":" .. tostring(ch.Transparency)
                elseif ch:IsA("CharacterMesh") then
                    t[#t + 1] = "cm" .. tostring(ch.BodyPart) .. tostring(ch.MeshId)
                elseif tagged(ch) then
                    t[#t + 1] = ch.Name .. ch.ClassName
                    for _, d in ipairs(ch:GetDescendants()) do
                        if d:IsA("BasePart") then
                            local mid = ""
                            pcall(function() mid = d.MeshId end)
                            t[#t + 1] = d.Name .. mid .. tostring(d.Size) .. tostring(d.Transparency) .. tostring(d.Color)
                        elseif d:IsA("Weld") or d:IsA("Motor6D") then
                            t[#t + 1] = tostring(d.C0)
                        end
                    end
                elseif ch:IsA("Accessory") then
                    local h = ch:FindFirstChild("Handle")
                    t[#t + 1] = ch.Name .. (h and tostring(h.Transparency) or "")
                end
            end
            local sh = src:FindFirstChildOfClass("Humanoid")
            if sh and withDesc then
                pcall(function()
                    local d = sh:GetAppliedDescription()
                    local dt = {}
                    for _, k in ipairs(DESC_KEYS) do dt[#dt + 1] = tostring(d[k]) end
                    descSig = table.concat(dt, ",")
                end)
            end
            t[#t + 1] = descSig
            return table.concat(t, "|")
        end
        -- sambungkan salinan katalog ke bagian rig yang namanya sama; bagian tanpa pasangan (mis. R15 di rig R6) dibuang
        local function retarget(clone, src, rig)
            local drop = {}
            for _, d in ipairs(clone:GetDescendants()) do
                if d:IsA("Weld") or d:IsA("Motor6D") or d:IsA("WeldConstraint") then
                    local p0 = d.Part0
                    if p0 and p0:IsDescendantOf(src) then
                        local rp = rig:FindFirstChild(p0.Name)
                        if rp and rp:IsA("BasePart") then
                            d.Part0 = rp
                        elseif d.Part1 and d.Part1:IsDescendantOf(clone) then
                            drop[#drop + 1] = d.Part1
                        end
                    end
                end
                if d:IsA("BasePart") then
                    pcall(function() d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = false, false, false, false end)
                end
            end
            for _, p in ipairs(drop) do pcall(function() p:Destroy() end) end
        end
        local function clearMirror(rig)
            for _, ch in ipairs(rig:GetChildren()) do
                if tagged(ch) or (ch:IsA("CharacterMesh") and ch:GetAttribute("INORMirror")) then
                    pcall(function() ch:Destroy() end) -- semua tempelan lama (termasuk duplikat) dibuang
                end
            end
            for _, p in ipairs(rig:GetChildren()) do
                if p:IsA("BasePart") then
                    for _, d in ipairs(p:GetChildren()) do
                        if d:IsA("SpecialMesh") and d:GetAttribute("INORMirror") then pcall(function() d:Destroy() end) end
                    end
                end
            end
        end
        -- PATCH ANTI-TUMPUK: satu salinan per item (kelas + nama + id aset). Kalau ada dobel (sisa clone game saat
        -- reset), ambil yang isinya paling banyak; sama banyak -> yang terakhir.
        local function uniqueTagged(parent)
            local best, order = {}, {}
            for _, ch in ipairs(parent:GetChildren()) do
                if tagged(ch) then
                    local key = ch.ClassName .. "|" .. ch.Name .. "|" .. tostring(ch:GetAttribute("INOR_AssetId") or "")
                    local cur = best[key]
                    if not cur then
                        best[key] = ch
                        order[#order + 1] = key
                    elseif #ch:GetDescendants() >= #cur:GetDescendants() then
                        best[key] = ch
                    end
                end
            end
            local out = {}
            for _, key in ipairs(order) do out[#out + 1] = best[key] end
            return out
        end
        local function dedupeRig(rig)
            local keepSet = {}
            for _, ch in ipairs(uniqueTagged(rig)) do keepSet[ch] = true end
            for _, ch in ipairs(rig:GetChildren()) do
                if tagged(ch) and not keepSet[ch] then pcall(function() ch:Destroy() end) end
            end
        end
        -- target R15 dari sumber R6: kepala & badan katalog dibangun langsung dari item yang dipakai (D.props)
        local function buildR15(target)
            local BX, BD = UTIL.BX, UTIL.BD
            if not (BX and BD and BX.bodyMap) then return end
            for _, old in ipairs(target:GetChildren()) do -- folder lama (sisa clone game) jangan ditumpuk
                if old.Name == "INORHub_Clothes" then pcall(function() old:Destroy() end) end
            end
            local folder = Instance.new("Folder")
            folder.Name = "INORHub_Clothes"
            folder:SetAttribute("INORMirror", true)
            local function attach(tpl, name, nat)
                local c = tpl:Clone()
                c.Name = name
                for _, d in ipairs(c:GetDescendants()) do
                    if d:IsA("JointInstance") or d:IsA("WeldConstraint") then pcall(function() d:Destroy() end) end
                end
                pcall(function()
                    c.CanCollide, c.CanTouch, c.CanQuery, c.Massless, c.Anchored = false, false, false, true, false
                    c.Transparency = tpl.Transparency
                    c.Size = tpl.Size * BX.partScale(nat)
                end)
                local w = Instance.new("Weld")
                w.Part0, w.Part1 = nat, c
                w.Parent = c
                c.Parent = folder
                if origT[nat] == nil then origT[nat] = nat.Transparency end
                hidden[nat] = true -- bagian asli rig diganti
                return c
            end
            local hid = BD.props.Head
            if hid and BX.loadHead then
                local nat, tpl = target:FindFirstChild("Head"), BX.loadHead(hid)
                if nat and nat:IsA("BasePart") and tpl then
                    local c = attach(tpl, "Head", nat)
                    if BX.freezeFace then pcall(BX.freezeFace, c) end
                end
            end
            for prop, names in pairs(BX.bodyMap) do
                local id = BD.props[prop]
                local tpl = id and BX.loadBody(prop, id)
                if tpl then
                    for _, name in ipairs(names) do
                        local nat, t = target:FindFirstChild(name), tpl[name]
                        if nat and nat:IsA("BasePart") and t then attach(t, name, nat) end
                    end
                end
            end
            folder.Parent = target
        end
        local function rebuild(src, rig)
            local tgtR6, srcR6 = UTIL.rigOfModel(rig) == "R6", UTIL.rigOfModel(src) == "R6"
            local sameType = (tgtR6 == srcR6)
            for rp in pairs(hidden) do -- lepas dulu bagian rig ini yang disembunyikan; dihitung ulang di bawah
                if rp:IsDescendantOf(rig) then
                    hidden[rp] = nil
                    pcall(function()
                        if origT[rp] ~= nil then rp.Transparency = origT[rp] end
                        rp.LocalTransparencyModifier = 0
                    end)
                end
            end
            local sh = src:FindFirstChildOfClass("Humanoid")
            local rh = rig:FindFirstChildOfClass("Humanoid")
            if sh and rh then -- jalur resmi dulu (kalau game mengizinkan)
                local ok, d = pcall(function() return sh:GetAppliedDescription() end)
                if ok and d then pcall(function() rh:ApplyDescription(d) end) end
            end
            clearMirror(rig)
            -- bagian asli rig disembunyikan sama seperti di avatar
            for _, p in ipairs(src:GetChildren()) do
                if p:IsA("BasePart") and sameType then
                    local rp = rig:FindFirstChild(p.Name)
                    if rp and rp:IsA("BasePart") then
                        if origT[rp] == nil then origT[rp] = rp.Transparency end
                        pcall(function() rp.Transparency = p.Transparency end)
                        if p.Transparency >= 1 then
                            hidden[rp] = true -- dijaga tiap frame (game bisa mengembalikan transparansi rig)
                        elseif hidden[rp] then
                            hidden[rp] = nil
                            pcall(function() rp.LocalTransparencyModifier = 0 end)
                        end
                        for _, dc in ipairs(p:GetChildren()) do
                            if dc:IsA("Decal") or dc:IsA("Texture") then
                                local rd = rp:FindFirstChild(dc.Name)
                                if rd and (rd:IsA("Decal") or rd:IsA("Texture")) then
                                    pcall(function() rd.Transparency = dc.Transparency end)
                                end
                            end
                        end
                    end
                elseif p:IsA("Accessory") and not tagged(p) then
                    local ra = rig:FindFirstChild(p.Name)
                    local h, rhd = p:FindFirstChild("Handle"), ra and ra:FindFirstChild("Handle")
                    if h and rhd then pcall(function() rhd.Transparency = h.Transparency end) end
                end
            end
            -- sambungan badan yang digeser: lihat applyOffsets (berlaku untuk rig R15 maupun R6)
            -- warna kulit, baju, celana
            local sb, rb = src:FindFirstChildOfClass("BodyColors"), rig:FindFirstChildOfClass("BodyColors")
            if sb and rb then
                for _, k in ipairs({ "HeadColor3", "TorsoColor3", "LeftArmColor3", "RightArmColor3", "LeftLegColor3", "RightLegColor3" }) do
                    pcall(function() rb[k] = sb[k] end)
                end
            end
            for cls, prop in pairs({ Shirt = "ShirtTemplate", Pants = "PantsTemplate" }) do
                local sN, rN
                for _, ch in ipairs(src:GetChildren()) do
                    if ch:IsA(cls) and not tagged(ch) then sN = ch break end
                end
                for _, ch in ipairs(rig:GetChildren()) do
                    if ch:IsA(cls) and not ch:GetAttribute("INORMirror") then rN = ch break end
                end
                if sN and rN then pcall(function() rN[prop] = sN[prop] end) end
            end
            -- salinan katalog (folder INORHub_Clothes, Accessory, baju / celana katalog)
            for _, ch in ipairs(uniqueTagged(src)) do
                if not (srcR6 and not tgtR6 and ch:IsA("Folder")) then
                    local c = ch:Clone()
                    c:SetAttribute("INORHub", nil)
                    c:SetAttribute("INORMirror", true)
                    retarget(c, src, rig)
                    if tgtR6 then -- rig R6: bagian R15 tidak dipaksa; hanya aksesoris / baju yang ikut
                        for _, d in ipairs(c:GetDescendants()) do
                            -- PATCH KEPALA: lapisan kepala katalog (INOR_HeadOverlay) dipertahankan di rig R6
                            if d:IsA("BasePart") and not d:FindFirstAncestorOfClass("Accessory")
                                and not d:GetAttribute("INOR_HeadOverlay") then
                                pcall(function() d:Destroy() end)
                            end
                        end
                    end
                    c.Parent = rig
                end
            end
            if not tgtR6 and srcR6 then pcall(buildR15, rig) end
            -- rig R6: mesh R6 (CharacterMesh) dari model R6 sumber, lalu cadangan dari item yang dipakai
            if tgtR6 then
                for _, ch in ipairs(src:GetChildren()) do
                    if ch:IsA("CharacterMesh") and not ch:GetAttribute("INOR_R6Item") then
                        local c = ch:Clone()
                        c:SetAttribute("INORMirror", true)
                        c.Parent = rig
                    end
                end
                local BX = UTIL.BX
                if BX and BX.r6Apply and rh then
                    local okR, err = pcall(BX.r6Apply, rig, rh)
                    if not okR then warn("[INORHub] mesh R6 rig gagal: " .. tostring(err)) end
                end
                -- PATCH KEPALA: kepala katalog di rig R6 salinan.
                -- Ada mesh R6 (SpecialMesh) -> lapisan dibuang; tidak ada -> kepala R6 salinan disembunyikan, lapisan yang tampil.
                local rHead = rig:FindFirstChild("Head")
                if rHead and rHead:IsA("BasePart") then
                    local r6Mesh = false
                    for _, d in ipairs(rHead:GetChildren()) do
                        if d:IsA("SpecialMesh") and d:GetAttribute(UTIL.BX and UTIL.BX.R6TAG or "INOR_R6Item") then r6Mesh = true break end
                    end
                    local overlays = {}
                    for _, d in ipairs(rig:GetDescendants()) do
                        if d:IsA("BasePart") and d:GetAttribute("INOR_HeadOverlay") then overlays[#overlays + 1] = d end
                    end
                    if #overlays > 0 then
                        if r6Mesh then
                            for _, o in ipairs(overlays) do pcall(function() o:Destroy() end) end
                        else
                            if origT[rHead] == nil then origT[rHead] = rHead.Transparency end
                            hidden[rHead] = true
                            for _, dc in ipairs(rHead:GetChildren()) do
                                if dc:IsA("Decal") or dc:IsA("Texture") then pcall(function() dc.Transparency = 1 end) end
                            end
                        end
                    end
                end
            end
            pcall(dedupeRig, rig) -- pastikan tidak ada salinan dobel di rig setelah dibangun ulang
        end
        local okHb = pcall(function()
            RunService.Heartbeat:Connect(function()
                for rp in pairs(hidden) do
                    if rp.Parent then
                        pcall(function()
                            if rp.Transparency ~= 1 then rp.Transparency = 1 end
                            if rp.LocalTransparencyModifier ~= 1 then rp.LocalTransparencyModifier = 1 end
                        end)
                    else
                        hidden[rp] = nil
                    end
                end
            end)
        end)
        -- ===== UBAH POSISI BADAN ikut ke rig salinan =====
        -- Posisi yang diatur (tombol ATUR bagian badan: X / Y / Z) diterapkan juga ke
        --   R15 -> workspace.PlayerCache.INOREXe.Player      R6 -> workspace.PlayerCache.INOREXe.R6
        -- Nama bagian R15 dan R6 dipetakan per kelompok (Torso = UpperTorso / LowerTorso / Torso, dst) sehingga rig
        -- yang tipenya beda dengan Rigs.INOREXe tetap ikut bergeser. Dicek tiap 0.25 detik: kalau game mengembalikan
        -- posisi sendi, posisi diterapkan lagi. Posisi terakhir tersimpan otomatis lewat AUTO SAVE & LOAD ITEM.
        local OFF_GROUPS = {
            Head = { "Head" },
            Torso = { "UpperTorso", "LowerTorso", "Torso" },
            LeftArm = { "LeftUpperArm", "LeftLowerArm", "LeftHand", "Left Arm" },
            RightArm = { "RightUpperArm", "RightLowerArm", "RightHand", "Right Arm" },
            LeftLeg = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "Left Leg" },
            RightLeg = { "RightUpperLeg", "RightLowerLeg", "RightFoot", "Right Leg" },
        }
        local function applyOffsets(rig, st)
            local BX = UTIL.BX
            if not BX then return end
            local byName, sclName, any = {}, {}, false
            for key, v in pairs(BX.bodyOffKey or {}) do
                for _, n in ipairs(OFF_GROUPS[key] or {}) do
                    byName[n] = v
                    any = true
                end
            end
            for key, s in pairs(BX.bodySclKey or {}) do -- UKURAN badan ikut ke rig salinan
                for _, n in ipairs(OFF_GROUPS[key] or {}) do
                    sclName[n] = s
                    any = true
                end
            end
            local folder = rig:FindFirstChild("INORHub_Clothes")
            local hasOv = folder ~= nil and #folder:GetChildren() > 0
            if not any and not st.offOn and not hasOv then return end
            -- susunan sambungan badan mengikuti titik sambung bagian katalog (lihat X.overlaySkel)
            local skel = (hasOv and UTIL.rigOfModel(rig) == "R15") and BX.overlaySkel(rig, folder, BX.partScale) or {}
            -- bagian katalog (salinan di folder INORHub_Clothes) bergeser lewat sambungannya sendiri
            local overlay = {}
            if folder then
                for _, ov in ipairs(folder:GetChildren()) do
                    if ov:IsA("BasePart") then
                        local w = ov:FindFirstChildOfClass("Weld")
                        if w then overlay[ov.Name] = w end
                    end
                end
            end
            local stillOn = false
            -- ukuran part rig (asli + salinan katalog)
            for _, rp in ipairs(rig:GetChildren()) do
                if rp:IsA("BasePart") then BX.setPartScale(rp, sclName[rp.Name] or 1) end
            end
            if folder then
                for _, ov in ipairs(folder:GetChildren()) do
                    if ov:IsA("BasePart") then BX.setPartScale(ov, sclName[ov.Name] or 1) end
                end
            end
            for _, j in ipairs(rig:GetDescendants()) do
                if j:IsA("Motor6D") and j.Part1 and j.Part1.Parent == rig and not j:FindFirstAncestorOfClass("Accessory") then
                    local name = j.Part1.Name
                    local p0 = j.Part0
                    local s1 = sclName[name] or 1
                    local s0 = (p0 and p0.Parent == rig and sclName[p0.Name]) or 1
                    local off = byName[name]
                    local base, base1 = j:GetAttribute("INOR_MC0"), j:GetAttribute("INOR_MC1")
                    local sk = skel[j]
                    if sk then
                        if j:GetAttribute("INOR_MO0") == nil then -- simpan sambungan asli rig
                            j:SetAttribute("INOR_MO0", base or j.C0)
                            j:SetAttribute("INOR_MO1", base1 or j.C1)
                        end
                        base, base1 = sk[1], sk[2]
                        if j:GetAttribute("INOR_MC0") ~= base then j:SetAttribute("INOR_MC0", base) end
                        if j:GetAttribute("INOR_MC1") ~= base1 then j:SetAttribute("INOR_MC1", base1) end
                    elseif j:GetAttribute("INOR_MO0") ~= nil then -- bagian katalog hilang -> kembali ke sambungan asli rig
                        base, base1 = j:GetAttribute("INOR_MO0"), j:GetAttribute("INOR_MO1")
                        j:SetAttribute("INOR_MO0", nil)
                        j:SetAttribute("INOR_MO1", nil)
                        j:SetAttribute("INOR_MC0", base)
                        j:SetAttribute("INOR_MC1", base1)
                    end
                    if sk or off or s0 ~= 1 or s1 ~= 1 then
                        if not base then
                            base = j.C0
                            j:SetAttribute("INOR_MC0", base)
                        end
                        if not base1 then
                            base1 = j.C1
                            j:SetAttribute("INOR_MC1", base1)
                        end
                        local want = BX.scaleCF(base, s0)
                        if off and overlay[name] == nil then want = want + off end
                        if j.C0 ~= want then pcall(function() j.C0 = want end) end
                        local want1 = BX.scaleCF(base1, s1)
                        if j.C1 ~= want1 then pcall(function() j.C1 = want1 end) end
                        stillOn = true
                    elseif base or base1 then -- posisi & ukuran dikembalikan
                        if base then pcall(function() j.C0 = base end) end
                        if base1 then pcall(function() j.C1 = base1 end) end
                        j:SetAttribute("INOR_MC0", nil)
                        j:SetAttribute("INOR_MC1", nil)
                    end
                end
            end
            for name, w in pairs(overlay) do
                local off = byName[name]
                local want = off and CFrame.new(off) or CFrame.new()
                if w.C0 ~= want then pcall(function() w.C0 = want end) end
            end
            st.offOn = stillOn
        end
        local states = setmetatable({}, { __mode = "k" })
        local tick = 0
        local warnedNoTarget = false
        while true do
            task.wait(0.25)
            tick += 1
            local force = UTIL.mirrorDirty
            UTIL.mirrorDirty = false
            local src = UTIL.char()
            local targets = src and getTargets(src) or {}
            if #targets == 0 and not warnedNoTarget then
                warnedNoTarget = true
                warn("[INORHub] workspace.PlayerCache." .. UTIL.SPECIAL_NAME .. ".Player / .R6 tidak ditemukan - salinan menunggu")
            end
            for _, rig in ipairs(targets) do
                if rig ~= src and not rig:IsDescendantOf(src) and not src:IsDescendantOf(rig) then
                    local st = states[rig]
                    if not st then
                        st = {}
                        states[rig] = st
                    end
                    local ok, sg = pcall(sigOf, src, rig, force or tick % 4 == 0)
                    if ok and (sg ~= st.sig or src ~= st.src) then
                        st.sig, st.src = sg, src
                        local okR, err = pcall(rebuild, src, rig)
                        if not okR then warn("[INORHub] salinan ke " .. rig:GetFullName() .. " gagal: " .. tostring(err)) end
                    end
                    pcall(applyOffsets, rig, st) -- PATCH: posisi badan ikut ke rig salinan (R15 / R6)
                end
            end
        end
    end)
end

UTIL.ready = true -- UI selesai dibangun: tugas latar (auto load, daftar emote, relay) boleh mulai

    if getgenv then getgenv().__INORHUB_RUNNING = true end
    return INORHub
end

function INORHub.Stop()
    local places = { game:GetService("CoreGui") }
    local okUi, ui = pcall(function() return gethui and gethui() end)
    if okUi and ui then places[#places + 1] = ui end
    local pg = game:GetService("Players").LocalPlayer
    pg = pg and pg:FindFirstChild("PlayerGui")
    if pg then places[#places + 1] = pg end
    for _, parent in ipairs(places) do
        local g = parent:FindFirstChild("INORHub_UI")
        if g then pcall(function() g:Destroy() end) end
    end
    if getgenv then getgenv().__INORHUB_RUNNING = nil end
end

if not (getgenv and getgenv().INORHUB_NO_AUTOSTART) then
    INORHub.Start()
end

return INORHub
