#!/usr/bin/env bash
# Install the tools from the list for this OS. Safe to run again.
#   bash "$(chezmoi source-path)/packages/install.sh"
cd "$(dirname "$0")" || exit 1
list() { sed -e 's/#.*//' -e 's/[[:space:]]*$//' -e '/^$/d' "$1"; }

case "$OSTYPE" in
darwin*) brew bundle --file=Brewfile ;;
linux*) sudo pacman -S --needed $(list arch.txt) ;;
msys* | cygwin*)
  # Your user only first (no admin), then normally
  for id in $(list winget.txt); do
    winget list -e --id "$id" >/dev/null 2>&1 && continue # already installed
    opts=(-e --id "$id" --accept-package-agreements --accept-source-agreements)
    winget install "${opts[@]}" --scope user || winget install "${opts[@]}" || failed+=" $id"
  done
  [ -z "$failed" ] || echo "Not installed:$failed" >&2
  echo "Open a new Git Bash window, so the new programs are found."
  ;;
esac
