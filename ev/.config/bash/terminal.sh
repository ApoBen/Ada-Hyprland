# Terminal görünümü ve kolaylıkları. Kurulu olmayan araç sessizce atlanır.
var() { command -v "$1" >/dev/null; }

# fish'in de kullandığı ortam değişkenleri
var bat && export BAT_THEME=ansi MANPAGER="sh -c 'col -bx | bat -l man -p'" MANROFFOPT=-c  # kitty renklerini izler; renkli man sayfaları
if var fzf; then
    export FZF_DEFAULT_OPTS='--height=45% --layout=reverse --border=rounded --color=16'
    var fd && export FZF_DEFAULT_COMMAND='fd --hidden --exclude .git' FZF_CTRL_T_COMMAND='fd --hidden --exclude .git' FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
fi

# Yeni kitty penceresi: sığıyorsa tam fastfetch, küçükse kısası, çok küçükse hiçbiri
ust=$(ps -o comm= -p $PPID)
if [[ $TERM == xterm-kitty && -z $BASH_EXECUTION_STRING && $ust == kitty ]] && command -v fastfetch >/dev/null; then
    read -r satir sutun < <(stty size)
    if ((sutun >= 90 && satir >= 30)); then fastfetch
    elif ((sutun >= 40 && satir >= 10)); then fastfetch -c ~/.config/fastfetch/kucuk.jsonc
    fi
    unset satir sutun
fi
# kitty'de fish'e geç. fish içinde "bash" yazınca bash'te kalır; fish kurulu değilse hiçbir şey değişmez
if [[ $TERM == xterm-kitty && -z $BASH_EXECUTION_STRING && $ust != fish ]] && command -v fish >/dev/null; then
    exec fish
fi
unset ust

# --- buradan sonrası yalnız bash ---
# Geçmiş: tüm pencereler ortak, tekrarsız, uzun
HISTSIZE=50000 HISTFILESIZE=100000 HISTCONTROL=ignoreboth:erasedups
shopt -s histappend checkwinsize autocd cdspell
[[ $PROMPT_COMMAND == *'history -a'* ]] || PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# Tab: büyük/küçük harf ayırma, seçenekleri renkli göster. Yukarı/aşağı ok: yazdığınla başlayan komutlar
bind 'set completion-ignore-case on'
bind 'set show-all-if-ambiguous on'
bind 'set colored-stats on'
bind 'set menu-complete-display-prefix on'
bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'
[[ -r /usr/share/bash-completion/bash_completion ]] && . /usr/share/bash-completion/bash_completion

if var eza; then
    alias ls='eza --icons --group-directories-first'
    alias ll='eza -l --icons --git --group-directories-first --time-style=relative'
    alias la='ll -a'
    alias agac='eza --tree --level=2 --icons'
fi
if var bat; then
    alias cat='bat --style=plain --paging=never'
fi
if var fzf; then  # Ctrl+R geçmiş, Ctrl+T dosya, Alt+C klasör
    eval "$(fzf --bash)"
fi
alias diff='diff --color=auto' ip='ip --color=auto'
alias ..='cd ..' ...='cd ../..'
var lazygit && alias lg=lazygit
if var yazi; then  # y: dosya yöneticisi; çıkınca gezdiğin klasörde kalır
    y() { local t d; t=$(mktemp); yazi "$@" --cwd-file="$t"; d=$(<"$t"); rm -f -- "$t"; [[ -n $d && $d != "$PWD" ]] && cd -- "$d"; }
fi
[[ $TERM != linux ]] && var starship && eval "$(starship init bash)"
var zoxide && eval "$(zoxide init bash)"  # en sonda olmalı: "z proje" ile sık gidilen klasöre atlar
unset -f var
