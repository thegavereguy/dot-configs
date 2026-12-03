#!/usr/bin/env bash
# Apply the parts of the Gruvbox theme that aren't plain files in this repo:
#
#   - GTK: the Breeze theme (gtk-3.0/gruvbox.css recolours Breeze) and the dark
#     colour scheme, which libadwaita apps need (gtk-4.0/gruvbox.css).
#   - KDE/Qt: link Gruvbox.colors where KDE looks for colour schemes and write
#     it into kdeglobals. KDE apps outside Plasma also need
#     QT_QPA_PLATFORMTHEME=kde, which hypr/hyprland.lua sets.
#
# Safe to re-run, e.g. after editing Gruvbox.colors. Restart open apps to see it.
set -euo pipefail

scheme=Gruvbox
src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$scheme.colors"
dest_dir="${XDG_DATA_HOME:-$HOME/.local/share}/color-schemes"
dest="$dest_dir/$scheme.colors"

# GTK
gsettings set org.gnome.desktop.interface gtk-theme Breeze
gsettings set org.gnome.desktop.interface color-scheme prefer-dark

# KDE only reads colour schemes from ~/.local/share/color-schemes (and
# /usr/share). Don't replace a real file someone put there.
mkdir -p "$dest_dir"
if [[ -e $dest && ! -L $dest ]]; then
	echo "$dest is a regular file, not a link to $src: move it away first" >&2
	exit 1
fi
ln -sfn "$src" "$dest"

# plasma-apply-colorscheme does nothing if kdeglobals already names this
# scheme, even when the file has changed since. Forget the name so it always
# copies the colours in.
kwriteconfig6 --file kdeglobals --group General --key ColorScheme --delete
plasma-apply-colorscheme "$scheme"
