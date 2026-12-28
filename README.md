# Vice Drift Cam

A **drift chase camera** and an **in-car view** for GTA VI story mode on PC, as a
[ViceHook](https://github.com/0x000NULL/vicehook) mod. Only cameras: nothing here changes how a car drives.

![The drift chase camera in a slide](docs/media/chase-cam.webp)

![The in-car view: driver's seat, hood, bumper](docs/media/in-car-view.webp)

| Driver's seat | Hood | Bumper |
|---|---|---|
| ![Driver's seat](docs/media/in-car-seat.jpg) | ![Hood](docs/media/in-car-hood.jpg) | ![Bumper](docs/media/in-car-bumper.jpg) |

*Recorded with ViceUnleashed, which has the same cameras.*

**Hold D-pad up** for about half a second while you drive to go to the next camera: drift chase, in-car, the game's
own. A tap of D-pad up still opens the phone.

- **Drift chase camera.** It swings out with the slide, like the chase cams in Assetto Corsa or Forza, and is placed on
  every frame the game draws, so it is as smooth as your frame rate.
- **In-car view.** The game's first person, with your head leaning and looking into the slide like Assetto Corsa's
  NeckFX, from the driver's seat, the hood or the bumper (picked in the menu). Six presets, from Steady to Drift, sharp.
- **Looks without a cut.** The right stick looks left and right, R3 looks behind, and the view turns round by itself when
  you back up from a stop. (Chase camera.)
- **Light.** In our test drive it took about 0.2 ms of each frame, at 56 to 60 FPS.
- **Out of the way.** The chase camera steps aside for the phone, the weapon wheel, shops and garages.

**Why it exists:** [ViceUnleashed](https://github.com/Claus-GS/ViceUnleashed) has everything, these cameras included.
Vice Drift Cam is for people who want just the camera, by itself, without ViceUnleashed. Pick one: with ViceUnleashed
installed, Vice Drift Cam switches itself off.

## Controls

| Pad | Keyboard | |
|---|---|---|
| D-pad up, held about half a second | F11 | The next camera |
| D-pad up, tapped | | The phone, as you let go |
| Right stick, pushed left or right | | Look to that side (chase camera) |
| R3, held | | Look behind (chase camera) |
| R1 + D-pad right, held half a second | F12 | The menu |

With L1 or R1 held, on foot, and with the phone or a menu open, D-pad up is the game's at once.

## Install

You need GTA VI for PC, build 1.0.2.1, and [ViceHook](https://github.com/0x000NULL/vicehook/releases) 0.24.0 or newer
with ViceLua.

1. Download the zip from [Releases](https://github.com/Claus-GS/ViceDriftCam/releases), close the game and open the zip.
2. Copy `asi\ViceDriftCam.asi` into your mods folder, the one with `ViceHook.dll` in it.
3. Copy the `scripts\vice-drift-cam` folder into `mods\scripts\`.
4. Start the game and get in a car. The drift chase camera is on from the start.

Or from ViceHook's folder: `install.bat -Mod path\to\ViceDriftCam-1.0.0.zip`

**DualSense on VODKA:** set Controls, Controller, PlayStation controller input to **SDL**.

## Settings

The menu has swing, swing speed, distance, height, field of view and reverse view for the chase camera; and the view,
the presets, what the head follows and where it sits for the in-car view. Changes are kept.

**To change how the menu opens,** press *Menu buttons* or *Menu key* on its first page, then press the new ones.
`config.lua` has the starting values and the next camera's key.

## Good to know

- Motorbikes and quads have the chase camera, not the in-car view.
- The chase camera doesn't avoid walls.
- With the chase camera on, R3 is the look behind, so the game doesn't get it.
- If a camera can't run, the game's own shows, and the menu or `ViceHook.log` says why.

## Build

`scripts/build.sh` lints, tests, builds `ViceDriftCam.asi` and makes the zip in `dist/`. It needs Lua 5.4, luacheck,
MinGW-w64, g++ and zip. The tests run without the game.

## Licence and credits

MIT (`LICENSE`); third-party material is in `NOTICE.md`. Built on ViceHook by Ethan Aldrich. The in-car view is
inspired by NeckFX from Custom Shaders Patch, written from scratch. Thanks to FirstPersonRealism by watafoki and
fp-drivecam by reqlay for finding the game's cameras.

A fan-made mod, not made by, endorsed by or affiliated with Rockstar Games or Take-Two Interactive.
