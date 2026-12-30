# The following lines were added by Docker Desktop to add commands to your PATH.
export PATH="$PATH:/Users/andreas/.docker/bin"
# End of Docker Desktop section.

# config.fish from Andreas
#   __ _     _                      __ _
#  / _(_)___| |__   ___ ___  _ __  / _(_) __ _
# | |_| / __| '_ \ / __/ _ \| '_ \| |_| |/ _` |
# |  _| \__ \ | | | (_| (_) | | | |  _| | (_| |
# |_| |_|___/_| |_|\___\___/|_| |_|_| |_|\__, |
#                                        |___/
#
#

set -l ghostty_integration /Applications/Ghostty.app/Contents/Resources/ghostty/shell-integration/fish/vendor_conf.d/ghostty-shell-integration.fish
if test -r $ghostty_integration
    source $ghostty_integration
end


set PATH $PATH /Users/andreas/Nextcloud/Files/terminal

### EXPORT
export EDITOR='nvim'
export VISUAL='nvim'

set -Ux ANDROID_HOME $HOME/git/android_sdk
set -g ZED_VAR ~/git/ad
set -U fish_user_paths $ANDROID_HOME/cmdline-tools/latest/bin $ANDROID_HOME/platform-tools $ANDROID_HOME/emulator $fish_user_paths
set -g fish_key_bindings fish_vi_key_bindings


# Homebrew automatisches Cleanup aktivieren
set -gx HOMEBREW_CLEANUP_PERIODIC_FULL_DAYS 1
set -gx HOMEBREW_CLEANUP_MAX_AGE_DAYS 7



# Check if the ignored configuration file exists
if test -f ~/.config/fish/config.fish.ignored
    # Load the ignored configuration file
    source ~/.config/fish/config.fish.ignored
end


# adding flags
# alias df='df -h'                          # human-readable sizes

### "bat" as manpager
export MANPAGER="sh -c 'col -bx | bat -l man -p'"

alias python="python3.12"
# Abbr'sss
abbr dtoday "find . -ctime -1 -type d -not -path '*alte*' | sort"
abbr ftoday "find . -ctime -1 -type f -not -path '*alte*' | sort"
if type -q lsd
    abbr ls "lsd"
    abbr ll "lsd -al"
    abbr llt "lsd -al -tr"
else
    abbr ll "ls -al"
    abbr llt "ls -altr"
end
abbr gs "git status"
abbr gd "git diff"
abbr glg "git log --oneline --decorate --graph --parents --all"
abbr glo "git log --oneline "
abbr py "python3.12"
abbr nvf 'nvim $(fzf)'
abbr nv "nvim"
abbr nvk "NVIM_APPNAME=nvim-kickstart nvim"
abbr nvl "NVIM_APPNAME=nvim-lazy nvim"
abbr nva "nvim"
abbr nvq "NVIM_APPNAME=nvim-quarto nvim"
abbr efc "$EDITOR ~/.config/fish/config.fish"
abbr enc "$EDITOR ~/.config/nvim/"
abbr privO "cd $privobs"
abbr privB "cd $privbew"
abbr workO "cd $workobs"
abbr workN "cd $workdir"
abbr nvwork "cd $workobs && nvim ."
abbr lg "lazygit"
abbr ld "lazydocker"
abbr ssdmount "sudo diskutil mount -mountpoint /Volumes/ext-hub/ /dev/disk5s1"
abbr cdf 'cd (find * -type d | fzf)'
abbr df "df -h"                          # human-readable sizes
abbr ds "du -hs"
abbr sa "du -hd 1"
abbr mv "mv -iv"
abbr cp "cp -iv"
abbr desktop "cd ~/Desktop/"
abbr music "cd ~/Music/"
abbr .. "cd .."
abbr ... "cd ../.."
abbr .... "cd ../../.."
abbr numFiles "ls -1 | wc -l" # numFiles:     Count of non-hidden files in current dir
abbr tt "taskwarrior-tui"
abbr ts "task sync"
abbr hacker "docker run --rm -it bcbcarl/hollywood"
abbr cmm "chezmoi"
# neofetch
# alias for browser-sync (with p5.js)
abbr bss 'browser-sync start --server --files "*.js, *.html, *.css"'
fish_add_path /opt/homebrew/opt/bison/bin

set normal (set_color normal)
set magenta (set_color magenta)
set yellow (set_color yellow)
set green (set_color green)
set red (set_color red)
set gray (set_color -o black)

# Fish git prompt
set __fish_git_prompt_showdirtystate 'yes'
set __fish_git_prompt_showstashstate 'yes'
set __fish_git_prompt_showuntrackedfiles 'yes'
set __fish_git_prompt_showupstream 'yes'
set __fish_git_prompt_color_branch yellow
set __fish_git_prompt_color_upstream_ahead green
set __fish_git_prompt_color_upstream_behind red

# Status Chars
set __fish_git_prompt_char_dirtystate '⚡'
set __fish_git_prompt_char_stagedstate '→'
set __fish_git_prompt_char_untrackedfiles '☡'
set __fish_git_prompt_char_stashstate '↩'
set __fish_git_prompt_char_upstream_ahead '+'
set __fish_git_prompt_char_upstream_behind '-'


function fish_prompt
  set last_status $status

  set_color $fish_color_cwd
  printf '%s' (prompt_pwd)
  set_color normal

  printf '%s ' (__fish_git_prompt)

  set_color normal
end



# https://github.com/hyper-neutrino/advent-of-code
abbr aos 'python3 code.py < input.txt'
abbr aot 'echo -ne; python3 code.py < test.txt; echo -ne'
abbr aoc 'echo -ne; python3 code.py < test.txt; echo -ne; python3 code.py < input.txt'

# function to mkdir if not existing and cd into it
function mkcd; mkdir -p $argv[1]; and cd $argv[1]; end
# function ytll; yt-dlp
# abbr ytdlp 'yt-dlp "\"(pbpaste)\""'
function ytll; set clipboardlink (pbpaste); echo $clipboardlink; yt-dlp  $clipboardlink; end
function getmd; set clipboardlink (pbpaste); echo $clipboardlink; wget 'https://r.jina.ai/'$clipboardlink; end
function getmd2
    echo "Converting clipboard content to Markdown..."
    echo "pandoc -f html -t markdown -o output.md (pbpaste)"
    pandoc -f html -t markdown -o output.md (pbpaste)
end


function cpecho; read -l -P "Enter filename for transscript: " scriptnamefile; echo $scriptnamefile; end
function ytsf;
    read -l -P "Enter filename for transscript: " scriptnamefile
    set clipboardlink (pbpaste)
    echo $scriptnamefile
    echo $clipboardlink
    mash ai youtube-transcribe $clipboardlink | tee $scriptnamefile
end

# mash ai youtube-transcribe 'https://youtu.be/GH3kpsbbERo?si=rCs6v_gHzM9KJQKx' | tee tmux.md
set -x MODULAR_HOME "$HOME/.modular"
set -x PATH "$MOJO_PATH/bin" $PATH

# Setting PATH for Python 3.12
# The original version is saved in /Users/andreas/.config/fish/config.fish.pysave
set -x PATH "/Library/Frameworks/Python.framework/Versions/3.12/bin" "$PATH"
set -x MODULAR_HOME "/Users/andreas/.modular"
set -x PATH "/Users/andreas/.modular/pkg/packages.modular.com_mojo/bin" $PATH

function fc
    # Create temp file
    set tmp (mktemp)

    # Get the last executed command that is NOT 'fc'
    set last_cmd (history | string match -v '^fc\b' | head -n 1 | string trim)

    # Write it to temp file
    echo $last_cmd > $tmp

    # Open in $EDITOR (nvim)
    $EDITOR $tmp

    # Read the possibly modified command
    set new_cmd (cat $tmp)

    # Remove temp file
    rm $tmp

    # Execute the new command
    eval $new_cmd
end

function ipcurl
    curl -s https://raw.githubusercontent.com/djheidihoe/dotfiles/refs/heads/main/private_dot_config/http-status.md | grep -iE -- (string join ' ' $argv; or echo .)
end

function ipscat
    set -l q (string join ' ' $argv)
    test -z "$q"; and set q '^'
    string match -qr '^[0-9xX]{1,3}$' -- $q; and set q '^'(string replace -ar '[xX]' '[0-9]' -- $q)
    python3 -c "from http import HTTPStatus as H; [print(s.value, s.phrase, '-', s.description) for s in H]" | grep -iE -- $q
end

# Generated for pdtm. Do not edit.
fish_add_path /Users/andreas/.pdtm/go/bin
