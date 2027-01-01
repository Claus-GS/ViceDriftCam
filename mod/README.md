# ViceDriftCam 1.1.0

A drift chase camera and an in-car view for GTA VI story mode. Only cameras: nothing here changes how a car drives.
It is for people who want just the cameras, without [ViceUnleashed](https://github.com/Claus-GS/ViceUnleashed).
ViceUnleashed has these cameras and everything else, and beside it this mod switches itself off.

Needs ViceHook 0.24.0 or newer, game build 1.0.2.1, and `ViceDriftCam.asi` in the mods folder beside `ViceHook.dll`.

| Pad | Keyboard | |
|---|---|---|
| D-pad up, held about half a second | F11 | The next camera, while you drive: the game's own, drift chase, in-car |
| D-pad up, tapped | | The game's own (the phone), as you let go |
| Right stick | | Turns the chase camera round the car. With a gun out, aims in every view |
| R3, held | | Look behind, back as you let go. The chase camera turns round by itself when you back up from a stop |
| R1 + D-pad right, held half a second | F12 | The menu |

- The chase camera swings with the slide. It is the game's own camera, placed on every frame the game draws, so it is
  as smooth as your frame rate. It fits the vehicle's size and keeps out of walls (that needs ViceHook 0.32 or newer).
- The in-car view is the game's first person: driver's seat, hood or bumper. In the seat your head is thrown about by
  the car (the preset Inertia), or moves like Assetto Corsa's NeckFX (the other presets). Cars only: motorbikes and
  quads have the chase camera.
- From one view to the next the picture glides. Smooth switching in the menu says how long; 0 is a cut. The turn round
  as you look behind, and back, goes by it too.
- The cameras step aside for the phone, cutscenes, shops and garages.
- On foot, with L1 or R1 held, and with the phone or a menu open, D-pad up is the game's at once.
- A DualSense under VODKA needs Controls, Controller, PlayStation controller input: SDL.

The menu's own buttons and key are changed on its first page: press the row, then the new ones. Changes are kept.
`config.lua` has the starting values and the other keys. If something is off,
`ViceHook.log` in the mods folder has a line from `ViceDriftCam` saying why.

MIT licence (LICENSE). A fan-made mod, not affiliated with Rockstar Games or Take-Two Interactive.
