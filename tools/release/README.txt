ENVOY {VERSION}

Install (Fedora Atomic, Bazzite, SteamOS)
1. Unzip this folder anywhere in your home folder.
2. Open a terminal in it and run:  bash install-envoy.sh
   Nothing is installed onto the system image and no password is asked for.
   - If Steam is the Flatpak from Flathub (usual on Fedora Atomic), the game is put inside Steam's own
     folder, ~/.var/app/com.valvesoftware.Steam/Envoy, because Flatpak Steam cannot see ~/Games.
   - Otherwise (Bazzite, SteamOS) it goes to ~/Games/Envoy and is added to Steam automatically when the
     system has the "add to Steam" helper. Steam must be running for that.
3. If it was not added automatically, the installer prints the three steps to add it by hand.
4. On a handheld, return to Gaming Mode. Envoy is under Library > Non-Steam.

To force one layout: bash install-envoy.sh --flatpak   or   bash install-envoy.sh --native

Artwork for the Steam library is in the steam-art folder (cover, wide cover, background, logo, icon).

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
