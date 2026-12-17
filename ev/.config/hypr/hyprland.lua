-- Hyprland — sade ayar (0.57+ Lua biçimi). KDE oturumu ayrı, buna dokunmaz.
-- Kaydedince anında uygulanır. Örnek/tam liste: /usr/share/hypr/hyprland.lua

-- Bu bilgisayara özel olanlar (ekranlar, klavye, tarayıcı, açılışta başlayanlar): ~/.config/hypr/kisisel.lua
local var, kisisel = pcall(dofile, os.getenv("HOME") .. "/.config/hypr/kisisel.lua")
if not var or type(kisisel) ~= "table" then kisisel = {} end

---------- Ekranlar ----------
for _, m in ipairs(kisisel.ekranlar or {}) do hl.monitor(m) end
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 }) -- adı yazılmamış ekranlar

---------- Uygulamalar ----------
local terminal = "kitty"
local browser  = kisisel.tarayici or "xdg-open https://"
local files    = "dolphin"
local launcher = "vicinae toggle"

---------- Açılışta başlayanlar ----------
hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/lib/pam_kwallet_init") -- giriş şifresiyle açılan KWallet'e oturum ortamını iletir
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("systemctl --user start vicinae") -- çökerse systemd geri açar
    hl.exec_cmd("wl-paste --watch cliphist store")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("qs -c pencereler") -- ada, bildirimler, Alt+Tab, Super+G, sol üst köşe (quickshell paketi)
    for _, k in ipairs(kisisel.acilis or {}) do hl.exec_cmd(k) end
    hl.exec_cmd('"$HOME/.local/bin/duzen" giris') -- adada "açılışta" işaretli düzen varsa kurar
end)

---------- Ortam ----------
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
local imlec_adi = "Piksel" -- kendi çizimimiz (~/.local/share/icons/Piksel/uret.py); sade siyah için: Bibata-Modern-Classic
local imlec = io.open(os.getenv("HOME") .. "/.local/share/icons/" .. imlec_adi .. "/index.theme") or io.open("/usr/share/icons/" .. imlec_adi .. "/index.theme")
if imlec then
    imlec:close()
    hl.env("XCURSOR_THEME", imlec_adi)
    hl.on("hyprland.start", function() hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-theme " .. imlec_adi) end)
end
hl.env("QT_QPA_PLATFORMTHEME", "kde") -- Dolphin vb. tanıdık temayla açılsın

---------- Görünüm, klavye ----------
local renk = dofile(os.getenv("HOME") .. "/.config/hypr/renkler.lua") -- "tema" komutu yazar

hl.config({
    input = {
        kb_layout    = kisisel.klavye or "tr",
        follow_mouse = 1,
        sensitivity  = 0,
        special_fallthrough = true, -- köşe terminali açıkken alttaki pencereler de kullanılabilsin
    },
    general = {
        gaps_in     = 5,
        gaps_out    = 10,
        border_size = 2,
        col = {
            active_border   = { colors = { renk.a, renk.b }, angle = 45 },
            inactive_border = renk.pasif,
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 8,
        blur = { enabled = true, size = 6, passes = 2 },
    },
    animations = { enabled = true },
    dwindle    = { preserve_split = true },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
    },
})

-- Animasyonlar: hızlı başlar, yumuşak durur. speed = 100 ms'lik birim, küçük sayı = daha hızlı
hl.curve("yumusak", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("esnek",   { type = "bezier", points = { { 0.2, 1.15 }, { 0.35, 1 } } })
hl.animation({ leaf = "windowsIn",        enabled = true, speed = 4,   bezier = "esnek",   style = "popin 85%" })
hl.animation({ leaf = "windowsOut",       enabled = true, speed = 2.5, bezier = "yumusak", style = "popin 90%" })
hl.animation({ leaf = "windowsMove",      enabled = true, speed = 4,   bezier = "yumusak" })
hl.animation({ leaf = "fade",             enabled = true, speed = 2.5, bezier = "yumusak" })
hl.animation({ leaf = "border",           enabled = true, speed = 4,   bezier = "yumusak" })
hl.animation({ leaf = "workspaces",       enabled = true, speed = 4,   bezier = "yumusak", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4,   bezier = "yumusak", style = "slidevert" })

hl.window_rule({ name = "kendi-kendine-kaplama", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({ name = "dolphin-seffaf", match = { class = "^org.kde.dolphin$" }, opacity = "0.88 0.82" }) -- odakta / arkada
hl.window_rule({ name = "tui",   match = { class = "^tui$" }, float = true, size = { 1000, 650 }, center = true })
hl.window_rule({ name = "acilir", match = { class = "^acilir$" }, workspace = "special:acilir", float = true, size = { 1400, 520 }, move = { 260, 24 } })
-- Sağ üst köşe terminali: her ekranın kendi terminali, köşede küçük durur
for _, e in ipairs({ "DP-1", "DP-2", "DP-3", "HDMI-A-1", "HDMI-A-2", "eDP-1" }) do -- yaygın ekran adları; olmayanın kuralı boşta kalır
    hl.window_rule({ name = "kose-" .. e, match = { class = "^kose-" .. e .. "$" }, workspace = "special:kose-" .. e, float = true, size = { 640, 360 }, move = { 1270, 26 } })
end
-- Tarayıcının küçük video penceresi: sağ altta, her alanda üstte (YouTube: videoya iki kez sağ tıkla → Pencere içinde pencere)
hl.window_rule({ name = "kosede-video", match = { initial_title = "^([Pp]encere içinde pencere|[Pp]icture.in.[Pp]icture)$" }, float = true, pin = true, no_initial_focus = true, keep_aspect_ratio = true, size = { 480, 270 }, move = { 1420, 790 } })
hl.window_rule({ name = "satty", match = { class = "^com.gabm.satty$" }, float = true, center = true })

---------- Kısayollar ----------
local mod = "SUPER"
local function key(k) return mod .. " + " .. k end

-- Uygulamalar
hl.bind(key("SPACE"),  hl.dsp.exec_cmd(launcher)) -- Raycast benzeri arama
hl.bind("Super_L",      hl.dsp.exec_cmd(launcher), { release = true }) -- tek başına Super
hl.bind(key("RETURN"), hl.dsp.exec_cmd(terminal))
hl.bind(key("B"),      hl.dsp.exec_cmd(browser))
hl.bind(key("E"),      hl.dsp.exec_cmd(files))
hl.bind(key("K"),      hl.dsp.exec_cmd('vicinae dmenu < "$HOME/.config/hypr/kisayollar.txt"')) -- kısayol listesi

hl.bind(key("A"),      hl.dsp.exec_cmd("$HOME/.local/bin/ayarlar"))    -- ses, ekran, bluetooth, ağ...
hl.bind(key("T"),      hl.dsp.exec_cmd("$HOME/.local/bin/tema"))       -- tema seç
hl.bind(key("W"),      hl.dsp.exec_cmd("$HOME/.local/bin/tema duvar")) -- sıradaki duvar kâğıdı

-- Açılır terminal: Super + 1'in solundaki tuş (") ekranın üstünden indirir, tekrar basınca kaldırır
local function terminal_ac_kapa(ad)
    for _, w in ipairs(hl.get_windows()) do
        if w.class == ad then return hl.dispatch(hl.dsp.workspace.toggle_special(ad)) end
    end
    hl.exec_cmd("kitty --class " .. ad)
end
hl.bind(key("code:49"), function() terminal_ac_kapa("acilir") end)

-- Ekranı tamamen kaplayan pencere var mı (tam ekran ya da kenarlıksız oyun). Varsa köşeler ve masaüstünü göster çalışmaz
local function tam_ekran(m)
    for _, w in ipairs(m.active_workspace and hl.get_workspace_windows(m.active_workspace) or {}) do
        if w.fullscreen == 2 or (w.size.x >= m.width / m.scale and w.size.y >= m.height / m.scale) then return true end
    end
    return false
end

-- Masaüstünü göster: her ekran boş bir çalışma alanına geçer, ikinci kez basınca eski yerine döner
local masaustu = {} -- ekran adı -> { eski = , bos = }
function masaustu_goster()
    local odak = hl.get_active_monitor()
    if not odak or tam_ekran(odak) then return end
    local gecis, acik = {}, false
    for _, m in ipairs(hl.get_monitors()) do
        local k = masaustu[m.name]
        if k and m.active_workspace and m.active_workspace.id == k.bos then acik = true; gecis[m.name] = k.eski end
    end
    masaustu = {}
    if not acik then
        local n = 1
        for _, m in ipairs(hl.get_monitors()) do
            local alan, ozel = m.active_workspace, m.active_special_workspace
            if alan and not tam_ekran(m) and (ozel or #hl.get_workspace_windows(alan) > 0) then
                while hl.get_workspace(n) do n = n + 1 end
                gecis[m.name] = n
                masaustu[m.name] = { eski = alan.id, bos = n, ozel = ozel and ozel.name:gsub("^special:", "") }
                n = n + 1
            end
        end
    end
    hl.config({ cursor = { no_warps = true } }) -- ekranlar arasında gezerken fare zıplamasın
    for ad, alan in pairs(gecis) do
        hl.dispatch(hl.dsp.focus({ monitor = ad }))
        if masaustu[ad] and masaustu[ad].ozel then hl.dispatch(hl.dsp.workspace.toggle_special(masaustu[ad].ozel)) end
        hl.dispatch(hl.dsp.focus({ workspace = alan }))
    end
    hl.dispatch(hl.dsp.focus({ monitor = odak.name }))
    hl.config({ cursor = { no_warps = false } })
end
hl.bind("CTRL + ESCAPE", function() masaustu_goster() end, { non_consuming = true }) -- tuş oyuna da gitsin
-- Masaüstü görünürken açılan pencere eski alana gider ve ötekiler geri gelir (KDE'deki gibi)
hl.on("window.open", function(w)
    for _, k in pairs(masaustu) do
        if w.workspace and w.workspace.id == k.bos then
            hl.dispatch(hl.dsp.window.move({ workspace = k.eski, follow = false, window = "address:" .. w.address }))
            return masaustu_goster()
        end
    end
end)

-- Fare bir ekranın sağ üst köşesinde ~0,2 sn durunca o ekranın küçük terminali açılır,
-- fare terminalden ~0,5 sn uzak kalınca gizlenir (içindeki iş sürer). Sağ alt köşe: masaüstünü göster
local kosede, uzakta = 0, {}
function kose_bak(f) -- genel: "hyprctl eval" ile elle denenebilsin
    f = f or hl.get_cursor_pos()
    if not f then return end
    for _, w in ipairs(hl.get_windows()) do
        local ekran = w.class:match("^kose%-(.+)$")
        local m = ekran and hl.get_monitor(ekran)
        if m and m.active_special_workspace and m.active_special_workspace.name == "special:" .. w.class then
            -- 30 piksel pay: köşeden terminale inerken aradaki boşluk "uzak" sayılmasın
            local icinde = f.x >= w.at.x - 30 and f.x < w.at.x + w.size.x + 30 and f.y >= w.at.y - 30 and f.y < w.at.y + w.size.y + 30
            uzakta[ekran] = icinde and 0 or (uzakta[ekran] or 0) + 1
            if uzakta[ekran] >= 4 then
                uzakta[ekran] = 0
                local simdi = hl.get_active_monitor()
                hl.config({ cursor = { no_warps = true } }) -- ekran değiştirirken fare zıplamasın
                hl.dispatch(hl.dsp.focus({ monitor = ekran }))
                hl.dispatch(hl.dsp.workspace.toggle_special(w.class))
                if simdi then hl.dispatch(hl.dsp.focus({ monitor = simdi.name })) end
                hl.config({ cursor = { no_warps = false } })
            end
        end
    end
    for _, e in ipairs(hl.get_monitors()) do
        local sag = e.x + e.width / e.scale
        local alt = e.y + e.height / e.scale
        local ustte = f.x >= sag - 40 and f.x < sag and f.y >= e.y and f.y < e.y + 10
        local altta = f.x >= sag - 100 and f.x < sag and f.y >= alt - 8 and f.y < alt -- geniş: sol ekranda fare buradan yana kayıyor
        if ustte or altta then
            kosede = kosede + 1
            if kosede == 2 and not tam_ekran(e) then
                hl.dispatch(hl.dsp.focus({ monitor = e.name }))
                if ustte then terminal_ac_kapa("kose-" .. e.name) else masaustu_goster() end
            end
            return
        end
    end
    kosede = 0
end
-- DİKKAT: hl.timer ilk açılışta ayar okunurken çağrılırsa Hyprland çöker; o zaman "start" olayını bekle
local function kose_baslat() hl.timer(function() kose_bak() end, { timeout = 120, type = "repeat" }) end
if #hl.get_monitors() > 0 then kose_baslat() else hl.on("hyprland.start", kose_baslat) end
hl.bind(key("C"),         hl.dsp.global("quickshell:pano"))            -- pano geçmişi
hl.bind(key("D"),         hl.dsp.exec_cmd("$HOME/.local/bin/duzen"))   -- pencere düzeni seç (adadan kaydedilir)
hl.bind(key("SHIFT + G"), hl.dsp.global("quickshell:oyun"))            -- oyun modu aç / kapat

-- Pencere işlemleri
hl.bind(key("Q"), hl.dsp.window.close())
hl.bind(key("F"), hl.dsp.window.fullscreen())
hl.bind(key("V"), hl.dsp.window.float({ action = "toggle" }))
hl.bind(key("J"), hl.dsp.layout("togglesplit"))
hl.bind(key("L"), hl.dsp.exec_cmd("hyprlock"))
hl.bind(key("SHIFT + E"), hl.dsp.exit())

-- Super+H: pencereyi arkaya at (çalışmaya devam eder); arkadaki pencerede basınca geri getirir
hl.bind(key("H"), function()
    local w = hl.get_active_window()
    if not w then return end
    if w.workspace and w.workspace.special then
        hl.dispatch(hl.dsp.window.move({ workspace = hl.get_active_workspace().id }))
    else
        hl.dispatch(hl.dsp.window.move({ workspace = "special:arka", follow = false }))
    end
end)
hl.bind(key("SHIFT + H"), hl.dsp.workspace.toggle_special("arka")) -- arkadakileri göster / gizle

-- Odak / taşı / boyut: Super (+Shift / +Ctrl) + ok tuşları
local dirs = { left = { -40, 0 }, right = { 40, 0 }, up = { 0, -40 }, down = { 0, 40 } }
for d, delta in pairs(dirs) do
    hl.bind(key(d),            hl.dsp.focus({ direction = d }))
    hl.bind(key("SHIFT + " .. d), hl.dsp.window.move({ direction = d }))
    hl.bind(key("CTRL + " .. d),  hl.dsp.window.resize({ x = delta[1], y = delta[2], relative = true }), { repeating = true })
end

-- Alt basılıyken Tab: pencereler arasında gez, Alt'ı bırakınca geç. Super+G veya sol üst köşe: tüm pencereler
-- (görünüm: ~/.config/quickshell/pencereler/shell.qml). Super+Tab: önceki çalışma alanı
hl.bind("ALT + TAB",         hl.dsp.global("quickshell:sonraki"), { repeating = true })
hl.bind("ALT + SHIFT + TAB", hl.dsp.global("quickshell:onceki"),  { repeating = true })
hl.bind("ALT + ALT_L",       hl.dsp.global("quickshell:birak"),   { release = true, transparent = true, ignore_mods = true, non_consuming = true })
hl.bind(key("G"),            hl.dsp.global("quickshell:genel"))
hl.bind(key("TAB"),  hl.dsp.focus({ workspace = "previous" }))

-- Çalışma alanları: Super+1..9 geç, Super+Shift+1..9 pencereyi taşı
for i = 1, 9 do
    hl.bind(key(i),               hl.dsp.focus({ workspace = i }))
    hl.bind(key("SHIFT + " .. i), hl.dsp.window.move({ workspace = i }))
end

-- Fare: Super + sol tık taşı, sağ tık boyutlandır
-- Super + sol tık sürüklemeyi kenarda bırakınca KDE'deki gibi: tepe = ekranı kapla, sol/sağ = yarım, köşe = çeyrek.
-- Yaslanmış pencereyi tekrar sürükleyip ortaya bırakınca normal döşemeye döner
local yaslanan = {}
local function yasla()
    local w, f, m = hl.get_active_window(), hl.get_cursor_pos(), nil
    if not w or not f then return end
    for _, e in ipairs(hl.get_monitors()) do
        if f.x >= e.x and f.x < e.x + e.width / e.scale and f.y >= e.y and f.y < e.y + e.height / e.scale then m = e end
    end
    if not m then return end
    local kenar, bosluk, ada = 24, 10, 14 -- kenara kaç piksel kala sayılsın, pencere boşluğu, adanın üst payı (Ada.qml exclusiveZone)
    local W, H, sec = m.width / m.scale, m.height / m.scale - ada, "address:" .. w.address
    local sol, sag = f.x < m.x + kenar, f.x >= m.x + W - kenar
    local ust, alt = f.y < m.y + kenar, f.y >= m.y + ada + H - kenar
    if sol or sag then
        local yarim = ust or alt
        if w.fullscreen ~= 0 then hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset", window = sec })) end
        hl.dispatch(hl.dsp.window.float({ action = "enable", window = sec }))
        hl.dispatch(hl.dsp.window.resize({ x = W / 2 - 1.5 * bosluk, y = yarim and H / 2 - 1.5 * bosluk or H - 2 * bosluk, window = sec }))
        hl.dispatch(hl.dsp.window.move({ x = sag and m.x + W / 2 + bosluk / 2 or m.x + bosluk,
                                         y = m.y + ada + (alt and H / 2 + bosluk / 2 or bosluk), window = sec }))
        yaslanan[w.address] = true
    elseif ust then
        hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "set", window = sec }))
    elseif yaslanan[w.address] then
        yaslanan[w.address] = nil
        hl.dispatch(hl.dsp.window.float({ action = "disable", window = sec }))
    end
end
hl.config({ binds = { drag_threshold = 10 } })
hl.bind(key("mouse:272"), function() -- ekranı kaplamışsa sürüklemeden önce küçült
    local w = hl.get_active_window()
    if w and w.fullscreen == 1 then hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset" })) end
end)
hl.bind(key("mouse:272"), hl.dsp.window.drag(), { mouse = true })
hl.bind(key("mouse:272"), function() hl.timer(yasla, { timeout = 30, type = "oneshot" }) end, { drag = true })
hl.bind(key("mouse:273"), hl.dsp.window.resize(), { mouse = true })

-- Super+P: odaktaki pencereyi sağ alta küçült, her alanda üstte tut; bir daha basınca eski yerine döner
local kucuk = {} -- pencere adresi -> küçülmeden önceki hâli
function kose_video()
    local w = hl.get_active_window()
    if not w or not w.monitor or (w.workspace and w.workspace.special) then return end
    local sec, m, onceki = "address:" .. w.address, w.monitor, kucuk[w.address]
    if w.pinned then
        kucuk[w.address] = nil
        hl.dispatch(hl.dsp.window.pin({ window = sec }))
        if onceki and onceki.yuzen then
            hl.dispatch(hl.dsp.window.resize({ x = onceki.g, y = onceki.b, window = sec }))
            hl.dispatch(hl.dsp.window.move({ x = onceki.x, y = onceki.y, window = sec }))
        else
            hl.dispatch(hl.dsp.window.float({ action = "disable", window = sec }))
        end
        return
    end
    if w.fullscreen ~= 0 then return end
    kucuk[w.address] = { yuzen = w.floating, x = w.at.x, y = w.at.y, g = w.size.x, b = w.size.y }
    local g, b = 480, math.floor(480 * w.size.y / w.size.x)
    if b > 480 then g, b = math.floor(480 * w.size.x / w.size.y), 480 end
    hl.dispatch(hl.dsp.window.float({ action = "enable", window = sec }))
    hl.dispatch(hl.dsp.window.resize({ x = g, y = b, window = sec }))
    hl.dispatch(hl.dsp.window.move({ x = m.x + m.width / m.scale - g - 20, y = m.y + m.height / m.scale - b - 20, window = sec }))
    hl.dispatch(hl.dsp.window.pin({ window = sec }))
end
hl.bind(key("P"), function() kose_video() end)

-- Ekran görüntüsü ve kaydı (~/.local/bin/ekran). Seçimde: pencereye tıkla = pencere, boş yere tıkla = ekran, sürükle = alan
local ekran = "$HOME/.local/bin/ekran "
hl.layer_rule({ match = { namespace = "^ekran-donuk$" }, no_anim = true }) -- donmuş görüntü solarak gelmesin
hl.bind(key("S"),         hl.dsp.exec_cmd(ekran .. "s")) -- alan seç → panoya + Satty'de düzenle (Enter kaydeder); S'ye bir daha basınca seçim ekranı
hl.bind(key("SHIFT + S"), hl.dsp.exec_cmd("$HOME/.local/bin/ekran-ocr")) -- içindeki yazıyı panoya kopyala
hl.bind(key("R"),         hl.dsp.exec_cmd(ekran .. "video"))   -- sesli video; sürerken basınca durdurur
hl.bind(key("SHIFT + R"), hl.dsp.exec_cmd(ekran .. "gif"))     -- GIF; sürerken basınca durdurur
hl.bind("Print",          hl.dsp.exec_cmd(ekran .. "kopyala"))
hl.bind("SHIFT + Print",  hl.dsp.exec_cmd(ekran .. "monitor")) -- farenin olduğu ekran → dosya + pano
hl.bind(key("Print"),     hl.dsp.exec_cmd(ekran .. "ac")) -- seçim ekranı

-- Ses / medya tuşları
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
hl.bind("XF86AudioPlay",        hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext",        hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",        hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
