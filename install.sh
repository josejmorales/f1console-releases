#!/usr/bin/env bash
# Installs the latest F1 Console release (macOS, Apple Silicon).
#
# F1 Console is a folder (the program plus the files it loads), installed to ~/.local/share/f1console, with an
# `f1console` link in ~/.local/bin so that typing `f1console` works. `f1console uninstall` removes both.
#
# This file is published from the f1console-releases repo; keep the two copies the same.
set -euo pipefail

REPO="josejmorales/f1console-releases"

if [ "$(uname -s)-$(uname -m)" != "Darwin-arm64" ]; then
  echo "This installer supports macOS on Apple Silicon only (found $(uname -s) $(uname -m))." >&2
  exit 1
fi

asset="f1console-macos-arm64.tar.gz"
app="${F1CONSOLE_APP_DIR:-$HOME/.local/share/f1console}"
dir="${F1CONSOLE_INSTALL_DIR:-$HOME/.local/bin}"   # where the `f1console` link goes
base="${F1CONSOLE_DOWNLOAD_BASE:-https://github.com/$REPO/releases/latest/download}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Downloading F1 Console..."
curl -fsSL "$base/$asset" -o "$tmp/$asset"
curl -fsSL "$base/SHA256SUMS" -o "$tmp/SHA256SUMS"

expected="$(awk -v a="$asset" '$2 == a { print $1 }' "$tmp/SHA256SUMS")"
actual="$(shasum -a 256 "$tmp/$asset" | awk '{ print $1 }')"
if [ -z "$expected" ] || [ "$expected" != "$actual" ]; then
  echo "Checksum mismatch, not installing." >&2
  exit 1
fi

tar -xzf "$tmp/$asset" -C "$tmp"
if [ ! -x "$tmp/f1console/f1console" ] || [ ! -d "$tmp/f1console/_internal" ]; then
  echo "The download didn't contain the program, not installing." >&2
  exit 1
fi

# Replace any earlier copy: the whole folder, so no stale files are left behind. Only a folder that holds an earlier
# install is removed, in case F1CONSOLE_APP_DIR points somewhere else by mistake.
if [ -e "$app" ] && [ ! -x "$app/f1console" ]; then
  echo "$app exists and isn't an F1 Console install, not replacing it." >&2
  exit 1
fi
mkdir -p "$(dirname "$app")" "$dir"
rm -rf "$app"
mv "$tmp/f1console" "$app"

rm -f "$dir/f1console"
ln -s "$app/f1console" "$dir/f1console"
echo "Installed F1 Console to $app"
echo "Linked $dir/f1console"

# macOS doesn't put ~/.local/bin on the PATH, so add it to the shell's startup file. pitchside installs to the same
# folder and its uninstall removes its own PATH line, so if that line is what put it there, add ours as well.
on_path=no
case ":$PATH:" in *":$dir:"*) on_path=yes ;; esac
if grep -qF "added by the pitchside installer" "$HOME/.zshrc" "$HOME/.bash_profile" 2>/dev/null; then
  on_path=no
fi
case "$on_path" in
  no)
    case "$(basename "${SHELL:-/bin/zsh}")" in
      zsh)  rc="$HOME/.zshrc" ;;
      bash) rc="$HOME/.bash_profile" ;;
      *)    rc="" ;;
    esac
    line="export PATH=\"$dir:\$PATH\"  # added by the F1 Console installer"
    if [ -z "$rc" ]; then
      echo
      echo "Add $dir to your PATH to run 'f1console' from anywhere:"
      echo "  export PATH=\"$dir:\$PATH\""
    else
      if grep -qF "added by the F1 Console installer" "$rc" 2>/dev/null; then
        echo "$dir is already set up in $rc."
      else
        printf '\n%s\n' "$line" >> "$rc"
        echo "Added $dir to your PATH in $rc."
      fi
      echo "Open a NEW Terminal window (or run: source $rc) before using it."
    fi
    ;;
esac

echo
echo "Then type: f1console"
