-- Bu bilgisayara özel ayarlar: kur.sh bunu ~/.config/hypr/kisisel.lua olarak kopyalar, sonra sen düzenlersin.
-- Ekran adlarını görmek için: hyprctl monitors
return {
    ekranlar = {
        -- { output = "DP-1", mode = "1920x1080@144", position = "0x0", scale = 1 },
        -- { output = "HDMI-A-1", mode = "1920x1080@60", position = "1920x0", scale = 1 },
    },
    klavye = "tr",           -- us, de ...
    tarayici = "firefox",    -- Super+B
    acilis = {               -- oturum açılınca başlayanlar
        -- "syncthing --no-browser",
    },
}
