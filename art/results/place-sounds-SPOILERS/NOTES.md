# Place sounds

`src/beds.py outdir [names]` makes the twelve beds (`amb_*.ogg`, 36 s, stereo, seamless) and the sixteen small sounds (`far_*.wav`). Everything is synthesised with numpy; nothing is sampled. Which place gets which is in `game-SPOILERS/sounds.gd`.

Beds are levelled to about -21 LUFS and played 18 dB down. Tunes are evened out with `MUSIC_TRIM` in `main.gd`; a new tune needs an entry there if it isn't close to -16 LUFS. New voices should peak at about -23 dB (`test_sound` checks).
