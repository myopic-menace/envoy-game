ENVOY {VERSION}

Install or update (Steam Deck, Bazzite, Fedora Atomic)
1. The first time: download Envoy-<version>-Linux.zip into Downloads.
2. Unzip it, open the Envoy folder and double-click install-envoy.sh
   (or open a terminal there and run:  bash install-envoy.sh). On a Steam Deck, do this in Desktop Mode.
   Every time after that: double-click "Update Envoy" on the desktop.
   It gets the newest version from GitHub by itself, with nothing to download first.
3. That's all. Each run:
   - installs the newest version over the old one, always in the same place
     (~/Games/Envoy, or ~/.var/app/com.valvesoftware.Steam/Envoy when Steam is the Flatpak);
   - keeps exactly one Envoy in your Steam library, with its cover, background, logo and icon,
     and removes extra Envoy entries left by older installs. Steam closes for a moment while
     its library is updated and opens again by itself;
   - never touches your saves.
4. On a Steam Deck, return to Gaming Mode. Envoy is under Library > Non-Steam.

Options: bash install-envoy.sh --flatpak | --native (force a Steam layout), --no-steam (files only),
or give a zip or folder to install that one instead of the newest download.

Saves
Your saves live in ~/.local/share/godot/app_userdata/Envoy and are never touched by updates.
With Flatpak Steam they are in ~/.var/app/com.valvesoftware.Steam/.local/share/godot/app_userdata/Envoy instead.
The two machines keep separate saves. Extras > Export a save and Import a save move one across.
Saves from earlier versions load in {VERSION}.
Extras > Export a save writes a copy to Documents/Envoy.

If something goes wrong
Pause > Report a problem shows where you were, and can save a report file to Documents/Envoy.

Keyboard and mouse
Arrows or W A S D move. Enter or Space confirms. Esc pauses while playing and goes back in menus.
Shift runs. C opens the Codex, H asks for a hint, M opens the map, L opens the conversation log.
Q and E turn pages. Names can be typed directly. Click menus and choices; right-click goes back.
On a Steam Deck, Steam + X opens Steam's keyboard, which also types into the name screen.

Notes for the maker
Pause > Leave a note saves where you were, the last line, a picture of the screen and a few words if you type them.
Everything goes into one file, Documents/Envoy/envoy-notes.txt, with the pictures beside it. Send that folder back.
