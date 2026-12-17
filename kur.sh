#!/usr/bin/env bash
# Ada-Hyprland kurulumu (Arch Linux).
#   ./kur.sh              dosyaları kurar; değişen eski dosyalar ~/.config/ada-yedek-TARİH/ altına taşınır
#   ./kur.sh --paketler   önce gereken paketleri kurar (sudo ister; AUR için paru ya da yay)
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

PAKETLER=(hyprland hyprpaper hypridle hyprlock hyprpolkitagent xdg-desktop-portal-hyprland quickshell
  kitty fish starship zoxide fzf eza bat fd fastfetch btop dolphin otf-atkinsonhyperlegiblemono-nerd noto-fonts
  cliphist wl-clipboard grim slurp satty wf-recorder imagemagick ffmpeg tesseract tesseract-data-tur tesseract-data-eng
  poppler ghostscript libnotify playerctl python-pyserial mpv yt-dlp libqalculate glow
  network-manager-applet power-profiles-daemon wiremix bluetui)
AUR=(vicinae-bin bibata-cursor-theme-bin hyprmoncfg)

if [[ ${1:-} == --paketler ]]; then
    sudo pacman -S --needed "${PAKETLER[@]}"
    yardimci=$(command -v paru || command -v yay || true)
    if [[ -n $yardimci ]]; then "$yardimci" -S --needed "${AUR[@]}"
    else echo "AUR yardımcısı yok, bunları elle kur: ${AUR[*]}"; fi
fi

eksik=()
for p in hyprland quickshell kitty grim slurp magick; do command -v "$p" >/dev/null || eksik+=("$p"); done
((${#eksik[@]} == 0)) || echo "Uyarı: kurulu değil: ${eksik[*]}  (./kur.sh --paketler)"

yedek="$HOME/.config/ada-yedek-$(date +%Y%m%d-%H%M%S)"
while IFS= read -r -d '' kaynak; do
    yol=${kaynak#ev/}; hedef="$HOME/$yol"
    yeni=$(sed "s|@HOME@|$HOME|g" "$kaynak")
    if [[ -e $hedef ]]; then
        [[ $(cat "$hedef") == "$yeni" ]] && continue
        mkdir -p "$(dirname "$yedek/$yol")"; mv "$hedef" "$yedek/$yol"
    fi
    mkdir -p "$(dirname "$hedef")"
    printf '%s\n' "$yeni" > "$hedef"
    chmod "$(stat -c %a "$kaynak")" "$hedef"
done < <(find ev -type f -print0)

command -v xdg-mime >/dev/null && xdg-mime default md-oku.desktop text/markdown  # .md çift tık: glow
[[ -e $HOME/.config/hypr/kisisel.lua ]] || cp ekstra/kisisel.ornek.lua "$HOME/.config/hypr/kisisel.lua"
satir='[ -r "$HOME/.config/bash/terminal.sh" ] && . "$HOME/.config/bash/terminal.sh"'
grep -qF "$satir" "$HOME/.bashrc" 2>/dev/null || printf '\n%s\n' "$satir" >> "$HOME/.bashrc"

# duvar kâğıdı yoksa sade bir tane
duvar="$HOME/.config/temalar/hepsi"
if ! compgen -G "$duvar/*" >/dev/null && command -v magick >/dev/null; then
    mkdir -p "$duvar"; magick -size 1920x1080 radial-gradient:'#202020-#000000' "$duvar/siyah.png"
fi
"$HOME/.local/bin/tema" amoled 2>/dev/null || echo "Uyarı: tema uygulanamadı; Hyprland içindeyken 'tema amoled' çalıştır"
[[ -d /usr/share/icons/Bibata-Modern-Classic ]] && python3 "$HOME/.local/share/icons/Piksel/uret.py" >/dev/null || true

[[ -d $yedek ]] && echo "Değişen eski dosyalar: $yedek"
echo "Kuruldu. Giriş ekranında Hyprland'i seç. Ekranların için: ~/.config/hypr/kisisel.lua   Kısayollar: Super + K"
