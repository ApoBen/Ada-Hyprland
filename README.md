[English](README.en.md) | [Türkçe](README.md)

<h1 align="center">Ada-Hyprland</h1>

<p align="center">
  KDE alışkanlıklarını terminal sadeliğiyle birleştiren, AMOLED siyahı bir Hyprland masaüstü.<br>
  Dinamik ada · müzik dalgası · donmuş ekran görüntüsü · sağ tıkla dosya dönüştürme · ESP32 seri ekranı
</p>

<p align="center">
  <img alt="Sürüm" src="https://img.shields.io/badge/s%C3%BCr%C3%BCm-0.1.0-1f6feb?style=flat-square">
  <img alt="Lisans" src="https://img.shields.io/badge/lisans-GPL--3.0--or--later-blue?style=flat-square">
  <img alt="Dağıtım" src="https://img.shields.io/badge/da%C4%9F%C4%B1t%C4%B1m-Arch%20Linux-1793D1?style=flat-square&logo=archlinux&logoColor=white">
  <img alt="Hyprland" src="https://img.shields.io/badge/Hyprland-0.57%20Lua-58E1FF?style=flat-square&logo=hyprland&logoColor=black">
  <img alt="Quickshell" src="https://img.shields.io/badge/aray%C3%BCz-Quickshell%20QML-41CD52?style=flat-square&logo=qt&logoColor=white">
  <img alt="Dil" src="https://img.shields.io/badge/aray%C3%BCz%20dili-T%C3%BCrk%C3%A7e-E30A17?style=flat-square">
</p>

<p align="center">
  <img src="docs/ekran/ada-panel.png" width="820" alt="Ekranın tepesindeki ada açılmış: saat, tarih, kulaklık pili, ses çubuğu, çalışma alanları, işlemci ve bellek, hızlı düğmeler">
  <br><sub>Fare adanın üstüne gelince açılır. Bildirimler, çalan şarkı ve takılan kart da burada görünür.</sub>
</p>

> **Not:** Kendi bilgisayarım için yazdım ve her gün kullanıyorum. Arayüz yalnızca Türkçe. Arch Linux, Hyprland 0.57 (Lua ayarı) ve Quickshell 0.3 ile denendi. Ekran düzeni 1920×1080 için ayarlı.

---

## Neler var?

| Parça | Ne yapar |
|---|---|
| **Ada** | Ekranın tepesinde, iPhone'daki dinamik ada gibi. Bildirimleri gösterir; çalan şarkıyı kapağıyla oynatır; sesi, Bluetooth'u, güç profilini, rahatsız etme ve oyun modunu tek tıkla değiştirir. Pencere düzenlerini kaydedip geri kurar. |
| **Müzik dalgası** | Şarkı çalarken adanın iki yanında gerçek sesle (sol / sağ kanal) dalgalanır, rengini albüm kapağından alır. Kısa medyayı müzik, uzununu video sayar; sınırı ayarlardan seçersin. |
| **Ada ayarları** | Dalga, müzik sınırı, adada ne duracağı, hangi değişiklikte açılacağı, tepsi simgeleri ve seri hız; hepsi adanın içinden. |
| **Ekran görüntüsü** | Tuşa basıldığı an ekran donar, alan donmuş görüntüden seçilir: açık menüler de çıkar. Alan / pencere / ekran; görüntü, sesli video ve GIF. Seçilen yerdeki yazıyı da kopyalar (OCR). |
| **Sağ tıkla dönüştür** | Dolphin'de: JPG / PNG / WebP / PDF yap, küçült, yazıyı kopyala, duvar kâğıdı yap; videoyu MP4 / GIF / MP3 yap ya da küçült; PDF'leri birleştir, sayfaları resme çevir. Asıl dosyaya dokunmaz. |
| **Masaüstü menüsü** | Boş masaüstüne sağ tık: uygulamalar, dosyalar, terminal, ekran görüntüsü, düzenler, tema, ayarlar. |
| **Uygulama ızgarası** | Aramaya `all` yaz: bütün uygulamalar. Birini ötekinin üstüne sürükle, Android'deki gibi klasör olsun. |
| **ESP32 / seri kartlar** | Kart takılınca ada adını ve portunu gösterir; tek tıkla seri ekran açılır. |
| **Köşeler** | Sol üst köşe: tüm pencereler. Sağ üst: küçük terminal. Sağ alt: masaüstünü göster. Tam ekranda ve oyunlarda hiçbiri çalışmaz. |
| **KDE alışkanlıkları** | Alt+Tab, pencereyi kenara sürükleyip yarım / çeyrek ekran yapmak, Ctrl+Esc ile masaüstünü göstermek. |
| **Tema** | `tema` komutu 30'dan fazla paletten birini seçip pencere kenarlarına, terminale, adaya, kilit ekranına ve Dolphin'e birlikte uygular. Varsayılanı AMOLED siyah. |
| **Terminal** | kitty + fish + starship; açılışta pencere boyuna göre fastfetch. Yazı her uygulamadaki gibi seçilir: Shift + ok, Ctrl + A, Ctrl + C / X, Backspace. `yt arama` ile YouTube'u terminalden arar, mpv'de oynatır. |
| **Markdown** | `.md` dosyasına çift tıklayınca kitty içinde glow ile karanlık temada açılır. |
| **İmleç** | Kodla çizilen küçük piksel imleç seti (`uret.py`). |

<table>
  <tr>
    <td><img src="docs/ekran/sag-tik.png" alt="Boş masaüstünde sağ tık menüsü"></td>
    <td><img src="docs/ekran/cekim.png" alt="Ekran görüntüsü seçim ekranı: görüntü, video, GIF ve alan, pencere, ekran"></td>
  </tr>
  <tr>
    <td align="center"><sub>Masaüstü menüsü</sub></td>
    <td align="center"><sub>Ekran görüntüsü seçim ekranı (Super + S, S)</sub></td>
  </tr>
</table>

<p align="center">
  <img src="docs/ekran/ada-ayar.png" width="820" alt="Ada ayarları sayfası">
</p>

<p align="center">
  <img src="docs/ekran/uygulamalar.png" width="820" alt="Bütün uygulamaların ızgarası">
</p>

<p align="center">
  <img src="docs/ekran/terminal.png" width="820" alt="İki kitty penceresinde fastfetch">
</p>

## Kısayollar

| Kısayol | Ne yapar |
|---|---|
| `Super` ya da `Super + Space` | Uygulama ara (Vicinae) |
| `Super + Enter` / `B` / `E` | Terminal / tarayıcı / dosyalar |
| `Super + S` | Ekran donar, alan seç, düzenle (`S` bir daha: seçim ekranı) |
| `Super + Shift + S` | Seçilen yerdeki yazıyı kopyala |
| `Super + R` / `Super + Shift + R` | Video / GIF kaydı (bir daha basınca durur) |
| `Print` | Seç, panoya kopyala |
| `Super + C` | Pano geçmişi |
| `Super + P` | Pencereyi köşeye küçült, her alanda üstte tut |
| `Super + D` | Pencere düzeni |
| `Super + T` / `Super + W` | Tema / sıradaki duvar kâğıdı |
| `Super + Shift + G` | Oyun modu |
| `Ctrl + Esc` | Masaüstünü göster |
| `Alt + Tab`, `Super + G` | Pencereler arasında geç / tüm pencereler |
| `Super + K` | Bütün liste |

## Kurulum

```sh
git clone https://github.com/ApoBen/Ada-Hyprland
cd Ada-Hyprland
./kur.sh --paketler   # paketleri de kurar (sudo ister; AUR için paru ya da yay)
```

Paketler zaten kuruluysa yalnız `./kur.sh`. Betik ayarları ev klasörüne kopyalar; üzerine yazdığı dosyaları `~/.config/ada-yedek-TARİH/` altına taşır, yani geri dönmek için o klasörü geri kopyalamak yeter. Sonra giriş ekranında **Hyprland**'i seç.

Ekranlarını, klavye düzenini, tarayıcını ve açılışta başlayacak programları **`~/.config/hypr/kisisel.lua`** içine yaz; kurulum bu dosyaya bir daha dokunmaz.

İsteğe bağlı, siyah giriş ekranı (greetd + tuigreet):

```sh
sudo cp /etc/greetd/config.toml /etc/greetd/config.toml.yedek
sudo install -m644 ekstra/greetd.toml /etc/greetd/config.toml
```

## Yapı

| Yol | Görevi |
|---|---|
| `ev/.config/hypr/` | Hyprland (Lua), kilit ekranı, boşta kalma, kısayol listesi |
| `ev/.config/quickshell/pencereler/` | Ada, dalga, Alt+Tab, pano, uygulama ızgarası, masaüstü menüsü, ekran görüntüsü seçimi (QML) |
| `ev/.local/bin/` | `ekran`, `donustur`, `tema`, `duzen`, `seri`, `ayarlar`, `yt`, `ekran-ocr` |
| `ev/.local/share/kio/servicemenus/` | Dolphin'in "Dönüştür" menüsü |
| `ev/.config/{kitty,fish,bash,fastfetch,btop}`, `starship.toml` | Terminal |
| `ev/.local/share/vicinae/` | AMOLED teması ve `all` komutu |
| `ekstra/` | Örnek `kisisel.lua`, giriş ekranı ayarı |

## Denemeler

```sh
ekran --test      # kesme ve kayıt hesapları
donustur --test   # bütün dönüştürmeler, tuhaf dosya adlarıyla
tema --test       # bütün paletler
seri --test
node ~/.config/quickshell/pencereler/klasor.test.js
```

Hyprland ayarını değiştirince: `Hyprland --verify-config`.

## Teşekkürler

[Hyprland](https://hypr.land), [Quickshell](https://quickshell.org), [Vicinae](https://github.com/vicinaehq/vicinae), [Satty](https://github.com/gabm/Satty), [Bibata](https://github.com/ful1e5/Bibata_Cursor) (piksel setinde çizilmeyen imleçler oradan gelir) ve fikir için [Omarchy](https://omarchy.org).

## Lisans

[GPL-3.0-or-later](LICENSE).
