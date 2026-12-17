# kitty'de bash'in ardından açılır (~/.config/bash/terminal.sh son satır); PATH ve ortam değişkenleri oradan gelir
status is-interactive; or exit
set -g fish_greeting

# Yazarken renklenme. Renk adları kitty'nin, dolayısıyla "tema"nın renklerini izler
set -g fish_color_command green
set -g fish_color_keyword magenta
set -g fish_color_error red --bold
set -g fish_color_param normal
set -g fish_color_option cyan
set -g fish_color_quote yellow
set -g fish_color_redirection magenta
set -g fish_color_operator magenta
set -g fish_color_end magenta
set -g fish_color_comment brblack
set -g fish_color_autosuggestion brblack
set -g fish_color_valid_path --underline

alias ls='eza --icons --group-directories-first'
alias ll='eza -l --icons --git --group-directories-first --time-style=relative'
alias la='ll -a'
alias agac='eza --tree --level=2 --icons'
alias cat='bat --style=plain --paging=never'
alias ip='ip --color=auto'
alias lg=lazygit

function y --wraps yazi --description 'Dosya yöneticisi; çıkınca gezdiğin klasörde kalır'
    set -l t (mktemp)
    yazi $argv --cwd-file=$t
    set -l d (command cat $t)
    rm -f -- $t
    test -n "$d" -a "$d" != "$PWD"; and cd -- $d
end


# Seçme, her uygulamadaki gibi: Shift + ok / Home / End seçer, Ctrl + Shift + ok kelime kelime, Ctrl + A hepsini.
# Seçiliyken: yazmak yerine yazar, Backspace / Delete siler, Ctrl + C kopyalar, Ctrl + X keser. Seçim yokken Ctrl + C satırı siler.
function __secili
    test -n "$(commandline --current-selection)"
end
function __secerek  # seçim yoksa buradan başlat, sonra imleci oynat
    commandline --selection-start >/dev/null; or commandline -f begin-selection
    commandline -f $argv
end
function __secili_sil --argument-names yoksa
    if __secili
        commandline -f kill-selection end-selection
    else
        commandline -f $yoksa
    end
end
bind shift-left '__secerek backward-char'
bind shift-right '__secerek forward-single-char'
bind shift-home '__secerek beginning-of-line'
bind shift-end '__secerek end-of-line'
bind ctrl-shift-left '__secerek backward-word'
bind ctrl-shift-right '__secerek forward-word'
bind left end-selection backward-char
bind right end-selection forward-char  # satır sonunda öneriyi kabul eder
bind home end-selection beginning-of-line
bind end end-selection end-of-line
bind ctrl-left end-selection backward-token
bind ctrl-right end-selection forward-token
bind ctrl-a end-selection beginning-of-buffer begin-selection end-of-buffer
bind '' kill-selection end-selection self-insert
bind backspace '__secili_sil backward-delete-char'
bind delete '__secili_sil delete-char'
bind ctrl-c 'if __secili; fish_clipboard_copy; commandline -f end-selection; else; commandline -f clear-commandline; end'
bind ctrl-x 'fish_clipboard_copy; __secili; and commandline -f kill-selection end-selection'

fzf --fish | source
starship init fish | source
zoxide init fish | source
