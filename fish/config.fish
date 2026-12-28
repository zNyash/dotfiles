# source /usr/share/cachyos-fish-config/cachyos-config.fish
source ~/.config/fish/cliamp.fish

zoxide init --cmd cd fish | source

if status is-interactive
    # Commands to run in interactive sessions can go here
end

# overwrite greeting
# potentially disabling fastfetch
function fish_greeting
    # smth smth
end

function y
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    command yazi $argv --cwd-file="$tmp"
    if read -z cwd <"$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
        builtin cd -- "$cwd"
    end
    command rm -f -- "$tmp"
end

export QT_QPA_PLATFORMTHEME=qt6ct

# Aliases
# Pipewire
alias pw-config='nvim ~/.config/pipewire/pipewire-pulse.conf'
alias pw-default-config='mkdir -p ~/.config/pipewire && cp -rv /usr/share/pipewire/* ~/.config/pipewire/ '
alias pw-restart='systemctl --user restart pipewire pipewire-pulse'
alias otd-restart='systemctl --user restart opentabletdriver.service'

# Configs
alias fish-config='nvim ~/.config/fish/config.fish'
alias hypr-config='nvim ~/.config/hypr'
alias omarchy-hypr-config='nvim /usr/share/omarchy/default/hypr/'
alias ls="eza --icons -l"
alias lsa="eza --icons -a"
alias rsync='rsync --progress'

# local stuff (home server and whatever), not in git
test -f ~/.config/fish/local.fish; and source ~/.config/fish/local.fish

# pnpm
set -gx PNPM_HOME "/home/nyash/.local/share/pnpm"
if not string match -q -- "$PNPM_HOME/bin" $PATH
    set -gx PATH "$PNPM_HOME/bin" $PATH
end
# pnpm end
