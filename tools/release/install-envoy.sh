#!/bin/bash
# Envoy installer for Linux desktops and handhelds: Fedora Atomic (COSMIC, Silverblue, Kinoite), Bazzite, SteamOS.
# Everything goes into your home folder; nothing is layered onto the system image and no root is needed.
set -e
SRC="$(cd "$(dirname "$0")" && pwd)"
FLATPAK_STEAM="$HOME/.var/app/com.valvesoftware.Steam"
MODE="native"
if command -v flatpak >/dev/null 2>&1 && flatpak info com.valvesoftware.Steam >/dev/null 2>&1; then
  MODE="flatpak"
fi
if [ "$1" = "--flatpak" ]; then MODE="flatpak"; fi
if [ "$1" = "--native" ]; then MODE="native"; fi

if [ "$MODE" = "flatpak" ]; then
  # Steam from Flathub runs in a sandbox and cannot see ~/Games, so the game goes inside Steam's own folder.
  DEST="$FLATPAK_STEAM/Envoy"
else
  DEST="$HOME/Games/Envoy"
fi
mkdir -p "$DEST"
cp -f "$SRC/Envoy.x86_64" "$DEST/Envoy.x86_64"
chmod +x "$DEST/Envoy.x86_64"
if [ -d "$SRC/steam-art" ]; then
  rm -rf "$DEST/steam-art"
  cp -r "$SRC/steam-art" "$DEST/steam-art"
fi
[ -f "$SRC/README.txt" ] && cp -f "$SRC/README.txt" "$DEST/README.txt"

# a menu entry, so it can also be started without Steam
mkdir -p "$HOME/.local/share/applications"
DESK="$HOME/.local/share/applications/envoy.desktop"
cat > "$DESK" <<EOD
[Desktop Entry]
Type=Application
Name=Envoy
Comment=A game about being a guest
Exec="$DEST/Envoy.x86_64"
Icon=$DEST/steam-art/icon.png
Categories=Game;
Terminal=false
EOD
chmod +x "$DESK"

echo
echo "Envoy is installed in: $DEST"
echo
ADDED=0
if [ "$MODE" = "native" ] && command -v steamos-add-to-steam >/dev/null 2>&1; then
  if steamos-add-to-steam "$DESK" >/dev/null 2>&1; then
    ADDED=1
    echo "Added to Steam. Look under Library > Non-Steam. (Steam has to be running for this step.)"
  fi
fi
if [ "$ADDED" = "0" ]; then
  echo "Add it to Steam by hand (once):"
  echo "  1. In Steam's desktop window: Games > Add a Non-Steam Game to My Library > Browse"
  echo "  2. Set the file type to All Files and choose:"
  echo "       $DEST/Envoy.x86_64"
  if [ "$MODE" = "flatpak" ]; then
    echo "     (In the file picker this is under your home folder: .var/app/com.valvesoftware.Steam/Envoy."
    echo "      Turn on 'show hidden files' to see .var.)"
  fi
  echo "  3. Rename the entry to Envoy in its Properties if Steam calls it Envoy.x86_64."
fi
echo
echo "Artwork (optional): right-click the game in Steam > Manage > Set custom artwork."
echo "  Cover:      $DEST/steam-art/cover.png"
echo "  Wide cover: $DEST/steam-art/header.png"
echo "  Background: $DEST/steam-art/hero.png"
echo "  Logo:       $DEST/steam-art/logo.png"
echo "Controller: Properties > Controller. The default gamepad layout is right; do not use a keyboard template."
echo
if [ "$MODE" = "flatpak" ]; then
  echo "Saves (when started from Steam): $FLATPAK_STEAM/.local/share/godot/app_userdata/Envoy"
  echo "Notes and photos (when started from Steam) are inside $FLATPAK_STEAM as well."
else
  echo "Saves: $HOME/.local/share/godot/app_userdata/Envoy"
fi
echo "Updates never touch your saves: unzip the new version and run this installer again."
