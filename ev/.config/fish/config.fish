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


fzf --fish | source
starship init fish | source
zoxide init fish | source
