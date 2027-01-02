# config.fish from Andreas
#   __ _     _                      __ _
#  / _(_)___| |__   ___ ___  _ __  / _(_) __ _
# | |_| / __| '_ \ / __/ _ \| '_ \| |_| |/ _` |
# |  _| \__ \ | | | (_| (_) | | | |  _| | (_| |
# |_| |_|___/_| |_|\___\___/|_| |_|_| |_|\__, |
#                                        |___/
#
# Kept in step with ~/.bashrc (bash is the main shell, fish the second one).
# Part 1 runs for every fish, Part 2 only in interactive shells.

# ─── Part 1: environment, PATH, functions ────────────────────────────────────

# Homebrew first, ahead of /usr/local/bin (bash gets this from ~/.profile)
for brew in /opt/homebrew/bin/brew /home/linuxbrew/.linuxbrew/bin/brew
    test -x $brew; and $brew shellenv fish | source; and break
end
set -e brew

# No locale from the terminal? Use UTF-8, like bash
set -q LC_ALL; or set -q LC_CTYPE; or set -q LANG; or set -gx LANG en_US.UTF-8

# Homebrew automatic cleanup
set -gx HOMEBREW_CLEANUP_PERIODIC_FULL_DAYS 1
set -gx HOMEBREW_CLEANUP_MAX_AGE_DAYS 7

set -gx ANDROID_HOME $HOME/git/android_sdk
set -gx ZED_VAR $HOME/git/ad

# fish_add_path skips folders that are missing. -P changes PATH itself, so
# nothing piles up in the universal fish_user_paths; -m moves folders that are
# already there, so these come before Homebrew, in the same order as in bash.
fish_add_path -P -a $HOME/.docker/bin $HOME/Nextcloud/Files/terminal
fish_add_path -P -m \
    $HOME/.pdtm/go/bin \
    /Library/Frameworks/Python.framework/Versions/3.12/bin \
    /opt/homebrew/opt/bison/bin \
    $ANDROID_HOME/cmdline-tools/latest/bin \
    $ANDROID_HOME/platform-tools \
    $ANDROID_HOME/emulator \
    $HOME/.cargo/bin
# Generated for pdtm. Do not edit.
fish_add_path /Users/andreas/.pdtm/go/bin

set -gx BAT_THEME ansi
if type -q bat
    set -gx MANROFFOPT -c
    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
end

# Best editor that is installed (after PATH is complete)
for editor in nvim vim vi nano
    if type -q $editor
        set -gx EDITOR $editor
        break
    end
end
set -gx VISUAL $EDITOR
set -gx SUDO_EDITOR $EDITOR

# Local, untracked settings (secrets, work/obsidian paths). Same file bash uses.
test -f ~/.config/fish/config.fish.ignored; and source ~/.config/fish/config.fish.ignored

# HTTP status lookup from the copy in this repo
function ipcurl
    set -l q (string join ' ' $argv)
    test -n "$q"; or set q .
    curl -s https://raw.githubusercontent.com/djheidihoe/dotfiles/refs/heads/main/private_dot_config/http-status.md |
        grep -iE -- $q
end

# HTTP status lookup from Python's table. "ipscat 4xx", "ipscat teapot"
function ipscat
    set -l py (command -s python3 python py)[1]
    if test -z "$py"
        echo "no python found" >&2
        return 1
    end
    set -l q (string join ' ' $argv)
    test -n "$q"; or set q '^'
    string match -qr '^[0-9xX]{1,3}$' -- $q; and set q '^'(string replace -ar '[xX]' '[0-9]' -- $q)
    $py -c "from http import HTTPStatus as H; [print(s.value, s.phrase, '-', s.description) for s in H]" | grep -iE -- $q
end

# ─── Part 2: interactive only ────────────────────────────────────────────────
status is-interactive; or return

set -g fish_key_bindings fish_vi_key_bindings

# Ghostty shell integration (Ghostty usually loads it by itself)
if set -q GHOSTTY_RESOURCES_DIR
    and test -r $GHOSTTY_RESOURCES_DIR/shell-integration/fish/vendor_conf.d/ghostty-shell-integration.fish
    source $GHOSTTY_RESOURCES_DIR/shell-integration/fish/vendor_conf.d/ghostty-shell-integration.fish
end

# fzf: Ctrl-T files, Ctrl-R history, Alt-C folders
type -q fzf; and fzf --fish | source

# Prompt: green cwd + git status, like the bash prompt
set __fish_git_prompt_showdirtystate yes
set __fish_git_prompt_showstashstate yes
set __fish_git_prompt_showuntrackedfiles yes
set __fish_git_prompt_showupstream yes
set __fish_git_prompt_color_branch yellow
set __fish_git_prompt_color_upstream_ahead green
set __fish_git_prompt_color_upstream_behind red
set __fish_git_prompt_char_dirtystate '⚡'
set __fish_git_prompt_char_stagedstate '→'
set __fish_git_prompt_char_untrackedfiles '☡'
set __fish_git_prompt_char_stashstate '↩'
set __fish_git_prompt_char_upstream_ahead '+'
set __fish_git_prompt_char_upstream_behind '-'

function fish_prompt
    set_color $fish_color_cwd
    printf '%s' (prompt_pwd)
    set_color normal
    printf '%s ' (__fish_git_prompt)
end
# Starship replaces the prompt above if it is installed
type -q starship; and starship init fish | source

# Share history between open terminals: load the others' commands after each one
function history_sync --on-event fish_postexec
    history merge
end

# zoxide: "z name" jumps to a folder you visit often, "zi" picks with fzf
type -q zoxide; and zoxide init fish | source

# Find files with a preview: text through bat, images in Ghostty, kitty and others
# if kitten or chafa is installed, PDFs with poppler (the script comes from fzf)
function ff
    fzf --preview "bash '$HOME/.config/fzf/fzf-preview.sh' {}" $argv
    set -l result $status
    # Remove the last picture from the screen (kitty graphics)
    if set -q KITTY_WINDOW_ID; or set -q GHOSTTY_RESOURCES_DIR; or contains -- "$TERM_PROGRAM" WezTerm rex; or contains -- "$TERM" xterm-ghostty xterm-rex
        printf '\e_Ga=d,d=A\e\\' >/dev/tty
    end
    return $result
end

# Find a file and open it in the editor
function eff
    set -l file (ff); and test -n "$file"; and $EDITOR $file $argv
end

# Find a file, newest first, and send it with scp
function sff
    if test (count $argv) -eq 0
        echo "Usage: sff <destination> (e.g. sff host:/tmp/)"
        return 1
    end
    set -l file (
        if find --version >/dev/null 2>&1
            find . -type f -printf '%T@\t%p\n'
        else # macOS
            find . -type f -exec stat -f '%m%t%N' {} +
        end | sort -rn | cut -f2- | ff
    ); and test -n "$file"; and scp $file $argv[1]
end

# Print the clipboard on every OS. macOS has a real pbpaste, so keep that one.
if not type -q pbpaste
    function pbpaste
        if test -r /dev/clipboard # Windows: Git Bash, Cygwin
            tr -d '\r' </dev/clipboard
        else if set -q WAYLAND_DISPLAY; and type -q wl-paste
            wl-paste --no-newline
        else if set -q DISPLAY; and type -q xclip
            xclip -selection clipboard -o
        else if set -q DISPLAY; and type -q xsel
            xsel --clipboard --output
        else if type -q powershell.exe # WSL
            powershell.exe -NoProfile -Command Get-Clipboard | tr -d '\r'
        else
            echo "pbpaste: no clipboard tool found (install wl-clipboard, xclip or xsel)" >&2
            return 1
        end
    end
end

# Open files, folders and links with their default app, like open on macOS:
# "open .", "open photo.png", "open https://example.com"
if test (uname) != Darwin
    function open
        if test (count $argv) -eq 0
            echo "Usage: open <file, folder or link>..." >&2
            return 1
        end
        set -l result 0
        for target in $argv
            set -l is_link (string match -qr '://|^mailto:' -- $target; and echo yes)
            if test -z "$is_link"; and not test -e $target
                echo "open: $target does not exist" >&2
                set result 1
                continue
            end
            if set -q WSL_DISTRO_NAME
                if test -n "$is_link"
                    rundll32.exe url.dll,FileProtocolHandler $target
                else
                    explorer.exe (wslpath -w $target); or true # explorer reports an error even when it worked
                end
            else if type -q xdg-open
                xdg-open $target >/dev/null 2>&1 & # keep the terminal free
                disown
            else
                echo "open: xdg-open not found (install xdg-utils)" >&2
                set result 1
            end
        end
        return $result
    end
end

# Edit a config file or folder. If chezmoi manages it, edit the copy in the
# dotfiles repo and apply it afterwards; otherwise edit it directly.
function edit_config
    if type -q chezmoi; and chezmoi source-path $argv[1] >/dev/null 2>&1
        chezmoi edit --apply $argv[1]
    else
        eval $EDITOR (string escape -- $argv[1]) # eval, so "code --wait" works too
    end
end

# mkdir if missing, then cd into it
function mkcd
    mkdir -p $argv[1]; and cd $argv[1]
end

# "compress folder" makes folder.tar.gz, "decompress folder.tar.gz" unpacks it here
function compress
    if not test -e "$argv[1]"
        echo "Usage: compress <file or folder>" >&2
        return 1
    end
    set -l target (string trim -r -c / -- $argv[1])
    tar -czf $target.tar.gz $target
end
function decompress
    if not test -f "$argv[1]"
        echo "Usage: decompress <file.tar.gz>" >&2
        return 1
    end
    tar -xzf $argv[1]
end

# Download the URL on the clipboard with yt-dlp
function ytll
    set -l link (pbpaste)
    echo $link
    yt-dlp $link
end

# Save the web page on the clipboard as Markdown in output.md (or the name given)
function getmd
    echo "Converting clipboard content to Markdown..."
    echo "pandoc -f html -t markdown -o output.md (pbpaste)"
    set -l out output.md
    test -n "$argv[1]"; and set out $argv[1]
    if test -e $out
        echo "getmd: $out already exists" >&2
        return 1
    end
    pandoc -f html -t markdown -o $out (pbpaste); and echo "Saved $out"
end

# Transcribe the YouTube link on the clipboard into a file
function ytsf
    read -l -P "Enter filename for transscript: " name
    set -l link (pbpaste)
    echo $name
    echo $link
    mash ai youtube-transcribe $link | tee $name
end

# Commit and push all dotfile changes: chepush "message"
function chepush
    if test -z "$argv[1]"
        echo 'Usage: chepush "message"' >&2
        return 1
    end
    chezmoi git -- add -A
    and chezmoi git -- commit -m $argv[1]
    and chezmoi git -- push
end

# Edit the last command in $EDITOR and run it
function fc
    set -l tmp (mktemp)
    history | string match -rv '^fc\b' | head -n 1 | string trim >$tmp
    $EDITOR $tmp
    set -l new_cmd (cat $tmp)
    rm $tmp
    eval $new_cmd
end

# Abbreviations (the bash aliases)
abbr py python3
abbr dtoday "find . -ctime -1 -type d -not -path '*alte*' | sort"
abbr ftoday "find . -ctime -1 -type f -not -path '*alte*' | sort"
if type -q eza
    abbr ls "eza --icons=auto --group-directories-first"
    abbr ll "eza -al --git --icons=auto --group-directories-first"
    abbr llt "eza -al --git --icons=auto --group-directories-first --sort=modified"
    abbr ltree "eza --tree --level=2 --git-ignore --icons=auto --group-directories-first"
else
    abbr ll "ls -al"
    abbr llt "ls -altr"
    abbr ltree 'find . -maxdepth 2 -not -path "*/.*"'
end
abbr gd "git diff"
abbr glg "git log --oneline --decorate --graph --parents --all"
abbr glo "git log --oneline "
abbr nv nvim
abbr nvk "NVIM_APPNAME=nvim-kickstart nvim"
abbr nvl "NVIM_APPNAME=nvim-lazy nvim"
abbr nvq "NVIM_APPNAME=nvim-quarto nvim"
abbr ebc "edit_config ~/.bashrc"
abbr efc "edit_config ~/.config/fish/config.fish; and exec fish"
abbr enc "edit_config ~/.config/nvim"
abbr privO 'cd $privobs'
abbr privB 'cd $privbew'
abbr workO 'cd $workobs'
abbr workN 'cd $workdir'
abbr nvwork 'cd $workobs; and nvim .'
abbr cdf 'cd (find * -type d | fzf)'
abbr df "df -h"
abbr ds "du -hs"
abbr sa "du -hd 1"
abbr mv "mv -iv"
abbr cp "cp -iv"
abbr desktop "cd ~/Desktop/"
abbr music "cd ~/Music/"
abbr .. "cd .."
abbr ... "cd ../.."
abbr .... "cd ../../.."
abbr numFiles "ls -1 | wc -l"
abbr hacker "docker run --rm -it bcbcarl/hollywood"
abbr cmm chezmoi

# Fish only
# browser-sync (with p5.js)
abbr bss 'browser-sync start --server --files "*.js, *.html, *.css"'
# https://github.com/hyper-neutrino/advent-of-code
abbr aos 'python3 code.py < input.txt'
abbr aot 'echo -ne; python3 code.py < test.txt; echo -ne'
abbr aoc 'echo -ne; python3 code.py < test.txt; echo -ne; python3 code.py < input.txt'
