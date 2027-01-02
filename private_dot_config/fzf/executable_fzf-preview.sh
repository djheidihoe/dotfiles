#!/usr/bin/env bash
#
# The purpose of this script is to demonstrate how to preview a file or an
# image in the preview window of fzf.
#
# Dependencies:
# - https://github.com/sharkdp/bat
# - https://github.com/hpjansson/chafa
# - https://iterm2.com/utilities/imgcat
# - https://poppler.freedesktop.org (PDFs)

if [[ $# -ne 1 ]]; then
  >&2 echo "usage: $0 FILENAME[:LINENO][:IGNORED]"
  exit 1
fi

file=${1/#\~\//$HOME/}

# Added to fzf's original: remove the previous picture. chafa doesn't do it, so
# pictures would pile up in terminals with kitty graphics.
if [[ $KITTY_WINDOW_ID || $GHOSTTY_RESOURCES_DIR || $TERM_PROGRAM == WezTerm || $TERM_PROGRAM == rex || $TERM =~ ^xterm-(ghostty|rex)$ ]]; then
  printf '\e_Ga=d,d=A\e\\'
fi

center=0
if [[ ! -r $file ]]; then
  if [[ $file =~ ^(.+):([0-9]+)\ *$ ]] && [[ -r ${BASH_REMATCH[1]} ]]; then
    file=${BASH_REMATCH[1]}
    center=${BASH_REMATCH[2]}
  elif [[ $file =~ ^(.+):([0-9]+):[0-9]+\ *$ ]] && [[ -r ${BASH_REMATCH[1]} ]]; then
    file=${BASH_REMATCH[1]}
    center=${BASH_REMATCH[2]}
  fi
fi

type=$(file --brief --dereference --mime -- "$file")

# Added to fzf's original: PDFs. The first page as a picture, or else the text
# (Git for Windows comes with pdftotext). The picture goes through stdin: fzf
# kills the preview when you move on, so a temp file could be left behind.
icat_stdin=no
if [[ $type =~ ^application/pdf ]]; then
  [[ $file == -* ]] && file=./$file
  has_kitten=
  if [[ $KITTY_WINDOW_ID || $GHOSTTY_RESOURCES_DIR ]] && command -v kitten > /dev/null; then
    has_kitten=1
  fi
  if command -v pdftoppm > /dev/null && { [[ $has_kitten ]] || command -v chafa > /dev/null; } &&
    pdftotext -q -l 1 "$file" - > /dev/null 2>&1; then # can it be opened? (password, damaged)
    exec < <(pdftoppm -q -png -f 1 -l 1 -scale-to 1400 "$file")
    type=image/png
    icat_stdin=yes
    file=-
  elif command -v pdftotext > /dev/null && text=$(pdftotext -q -layout -l 10 "$file" - 2> /dev/null) && [[ $text =~ [^[:space:]] ]]; then
    printf '%s\n' "$text"
    exit
  fi
fi

if [[ ! $type =~ image/ ]]; then
  if [[ $type =~ =binary ]]; then
    file "$1"
    exit
  fi

  # Sometimes bat is installed as batcat.
  if command -v batcat > /dev/null; then
    batname="batcat"
  elif command -v bat > /dev/null; then
    batname="bat"
  else
    cat "$1"
    exit
  fi

  ${batname} --style="${BAT_STYLE:-numbers}" --color=always --pager=never --highlight-line="${center:-0}" -- "$file"
  exit
fi

dim=${FZF_PREVIEW_COLUMNS}x${FZF_PREVIEW_LINES}
if [[ $dim == x ]]; then
  dim=$(stty size < /dev/tty | awk '{print $2 "x" $1}')
elif ! [[ $KITTY_WINDOW_ID ]] && ((FZF_PREVIEW_TOP + FZF_PREVIEW_LINES == $(stty size < /dev/tty | awk '{print $1}'))); then
  # Avoid scrolling issue when the Sixel image touches the bottom of the screen
  # * https://github.com/junegunn/fzf/issues/2544
  dim=${FZF_PREVIEW_COLUMNS}x$((FZF_PREVIEW_LINES - 1))
fi

# 1. Use icat (from Kitty) if kitten is installed
if [[ $KITTY_WINDOW_ID ]] || [[ $GHOSTTY_RESOURCES_DIR ]] && command -v kitten > /dev/null; then
  # 1. 'memory' is the fastest option but if you want the image to be scrollable,
  #    you have to use 'stream'.
  #
  # 2. The last line of the output is the ANSI reset code without newline.
  #    This confuses fzf and makes it render scroll offset indicator.
  #    So we remove the last line and append the reset code to its previous line.
  if [[ $icat_stdin == yes ]]; then set --; else set -- "$file"; fi
  kitten icat --clear --transfer-mode=memory --unicode-placeholder --stdin="$icat_stdin" --place="$dim@0x0" "$@" | sed '$d' | sed $'$s/$/\e[m/'

# 2. Use chafa with Sixel output
elif command -v chafa > /dev/null; then
  # Added to fzf's original: chafa doesn't know Rex, which has kitty graphics
  if [[ $TERM_PROGRAM == rex || $TERM == xterm-rex ]]; then
    chafa -f kitty -s "$dim" "$file"
  else
    chafa -s "$dim" "$file"
  fi
  # Add a new line character so that fzf can display multiple images in the preview window
  echo

# 3. If chafa is not found but imgcat is available, use it on iTerm2
elif command -v imgcat > /dev/null; then
  # NOTE: We should use https://iterm2.com/utilities/it2check to check if the
  # user is running iTerm2. But for the sake of simplicity, we just assume
  # that's the case here.
  imgcat -W "${dim%%x*}" -H "${dim##*x}" "$file"

# 4. Cannot find any suitable method to preview the image
else
  file "$file"
fi
