## Set values
# Hide welcome message
set fish_greeting
set VIRTUAL_ENV_DISABLE_PROMPT "1"
set -x MANPAGER "sh -c 'col -bx | bat -l man -p'"
set -x MANROFFOPT "-c"

# setting default editor
set -gx EDITOR nvim
set -gx VISUAL nvim

## Export variable need for qt-theme
if type "qtile" >> /dev/null 2>&1
   set -x QT_QPA_PLATFORMTHEME "qt5ct"
end

# Set settings for https://github.com/franciscolourenco/done
set -g __done_min_cmd_duration 10000
set -g __done_notification_urgency_level low


## Environment setup
# Apply .profile: use this to put fish compatible .profile stuff in
if test -f ~/.fish_profile
  source ~/.fish_profile
end

# Adds go to PATH
fish_add_path /usr/local/go/bin

# Adds user bin to PATH
fish_add_path /home/daniel/.local/bin

# Adds user go bin to PATH
fish_add_path /home/daniel/go/bin

# Adds cargo go bin to PATH
fish_add_path /home/daniel/.cargo/bin

# Adds fnm (node version manager like nvm) to PATH
fish_add_path /home/daniel/.local/share/fnm
fnm env --use-on-cd | source


## Starship prompt
if status is-interactive; and type -q starship
    starship init fish | source
end

## Advanced command-not-found hook
#source /usr/share/doc/find-the-command/ftc.fish

##Keybind setup
fish_vi_key_bindings

function fish_user_key_bindings
    # Restore Ctrl+F to its default behaviour (forward one char / accept suggestion)
    bind -M insert ctrl-f forward-char
end

## Functions
# Functions needed for !! and !$ https://github.com/oh-my-fish/plugin-bang-bang
function __history_previous_command
  switch (commandline -t)
  case "!"
    commandline -t $history[1]; commandline -f repaint
  case "*"
    commandline -i !
  end
end

function __history_previous_command_arguments
  switch (commandline -t)
  case "!"
    commandline -t ""
    commandline -f history-token-search-backward
  case "*"
    commandline -i '$'
  end
end

if [ "$fish_key_bindings" = fish_vi_key_bindings ];
  bind -Minsert ! __history_previous_command
  bind -Minsert '$' __history_previous_command_arguments
else
  bind ! __history_previous_command
  bind '$' __history_previous_command_arguments
end

# Fish command history
function history
    if contains -- $argv[1] delete clear clear-session merge save
        builtin history $argv
    else
        builtin history --show-time='%F %T ' $argv
    end
end

function backup --argument filename
    cp $filename $filename.bak
end

# Copy DIR1 DIR2
function copy
    set count (count $argv | tr -d \n)
    if test "$count" = 2; and test -d "$argv[1]"
	set from (echo $argv[1] | trim-right /)
	set to (echo $argv[2])
        command cp -r $from $to
    else
        command cp $argv
    end
end

## Useful aliases
# Replace ls with eza
alias ls='eza -al --color=always --group-directories-first --icons=auto' # preferred listing
alias la='eza -a --color=always --group-directories-first --icons=auto'  # all files and dirs
alias ll='eza -l --color=always --group-directories-first --icons=auto'  # long format
alias lt='eza -aT --color=always --group-directories-first --icons=auto' # tree listing

function l.
    set -l files (command ls -A | string match -r '^\..*')
    if set -q files[1]
        eza -d --color=always --group-directories-first --icons=auto -- $files
    else
        echo "No dotfiles found"
    end
end

alias ip="ip -color"

# Replace some more things with better alternatives
alias cat='bat --style header --style snip --style changes --style header'
[ ! -x /usr/bin/yay ] && [ -x /usr/bin/paru ] && alias yay='paru'

# Common use
alias fixpacman="sudo rm /var/lib/pacman/db.lck"
alias tarnow='tar -acf '
alias untar='tar -xvf '
alias wget='wget -c '
alias rmpkg="sudo pacman -Rns"
alias psmem='ps auxf | sort -nr -k 4'
alias psmem10='ps auxf | sort -nr -k 4 | head -10'
alias upd='/usr/bin/garuda-update'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias ......='cd ../../../../..'
alias dir='dir --color=auto'
alias vdir='vdir --color=auto'
alias grep='grep --color=auto'
alias fgrep='grep -F --color=auto'
alias egrep='grep -E --color=auto'
alias hw='hwinfo --short'                          # Hardware Info
alias big="expac -H M '%m\t%n' | sort -h | nl"     # Sort installed packages according to size in MB
alias gitpkg='pacman -Q | grep -i "\-git" | wc -l' # List amount of -git packages

# Get fastest mirrors
alias mirror="sudo reflector -f 30 -l 30 --number 10 --verbose --save /etc/pacman.d/mirrorlist"
alias mirrord="sudo reflector --latest 50 --number 20 --sort delay --save /etc/pacman.d/mirrorlist"
alias mirrors="sudo reflector --latest 50 --number 20 --sort score --save /etc/pacman.d/mirrorlist"
alias mirrora="sudo reflector --latest 50 --number 20 --sort age --save /etc/pacman.d/mirrorlist"

# Help people new to Arch
alias apt='man pacman'
alias apt-get='man pacman'
alias please='sudo'
alias tb='nc termbin.com 9999'

# Cleanup orphaned packages
alias cleanup='sudo pacman -Rns (pacman -Qtdq)'

# Get the error messages from journalctl
alias jctl="journalctl -p 3 -xb"

# Recent installed packages
alias rip="expac --timefmt='%Y-%m-%d %T' '%l\t%n %v' | sort | tail -200 | nl"


## Run fastfetch if session is interactive
if status --is-interactive && type -q fastfetch
   fastfetch --config dr460nized.jsonc
end


# Quick navigation to common configs
alias gof="cd ~/.config/fish"
alias gon="cd ~/.config/nvim"

# git alias
alias gs="git status"
alias gla="git log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr: %ci) %C(cyan)<%an> (%ae)%Creset' --abbrev-commit --date=relative --all"
alias gd="git diff"

alias kall="kubectl get all"
alias kallapp="kubectl get pod,deployment,ingress,svc,secret,ds"
alias kgp="kubectl get pod"
alias kgd="kubectl get deployment"
alias kgs="kubectl get service"
alias kgi="kubectl get ingress"
alias kapply="kubectl apply -f"
alias kdel="kubectl delete -f"
alias klogs="kubectl logs"
alias kdesc="kubectl describe"

# tmux aliases
alias tl="tmux ls"
alias tns="tmux new -s"
alias tas="tmux a -t"

# yt-dlp alias
alias ytdlp="python /usr/local/bin/yt-dlp"
# Download the best mp4 video available, or the best video if no mp4 available
alias yt="python /usr/local/bin/yt-dlp -f 'bv*[ext=mp4]+ba[ext=m4a]/b[ext=mp4] / bv*+ba/b'"

# history with fzf
alias hf="history | fzf"

# open in nvim with fzf
alias nn="nvim (fzf --preview 'bat --color=always --style=header,numbers --line-range=:500 {}')"

alias conv="uv run --project ~/Workspace/pyffmpeg-wrapper pyffmpeg_wrapper"

alias cs="du -h -d 1 | sort -hr"

# Generated for envman. Do not edit.
test -s ~/.config/envman/load.fish; and source ~/.config/envman/load.fish
