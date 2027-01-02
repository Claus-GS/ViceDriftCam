# ViceDriftCam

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
  every frame the game draws, so it is as smooth as your frame rate. It sits further back on a truck than on a car, and
  it keeps out of walls, roofs and the ground.
- **In-car view.** The game's first person, from the driver's seat, the hood or the bumper (picked in the menu). In the
  seat your head is a weight on your neck, thrown about by the car. That is the preset Inertia. Six more, from Steady to
  Drift, sharp, move like Assetto Corsa's NeckFX.
- **Smooth switching.** From one view to the next the picture glides, the game's own camera too, and as you get in and
  out.
- **Look and aim.** The right stick turns the chase camera all the way round. Hold R3 to look behind: the view swings
  round softly and comes back the moment you let go. It turns round by itself when you back up from a stop. With a gun
  out every view stays up, and the right stick aims.
- **Light.** In our test drive version 1.0.0 took about 0.2 ms of each frame, at 56 to 60 FPS.
- **Out of the way.** The chase camera steps aside for the phone, shops and garages.

**Why it exists:** [ViceUnleashed](https://github.com/Claus-GS/ViceUnleashed) has everything, these cameras included.
ViceDriftCam is for people who want just the camera, by itself, without ViceUnleashed. Pick one: with ViceUnleashed
installed, ViceDriftCam switches itself off.

## Controls

| Pad | Keyboard | |
|---|---|---|
| D-pad up, held about half a second | F11 | The next camera |
| D-pad up, tapped | | The phone, as you let go |
| Right stick | | Turns the chase camera round the car. With a gun out, aims in every view |
| R3, held | | Look behind, back as you let go |
| R1 + D-pad right, held half a second | F12 | The menu |

With L1 or R1 held, on foot, and with the phone or a menu open, D-pad up is the game's at once.

## Install

You need GTA VI for PC, build 1.0.2.1, and [ViceHook](https://github.com/0x000NULL/vicehook/releases) 0.24.0 or newer
with ViceLua. Keeping out of walls needs 0.32 or newer.

1. Download the zip from [Releases](https://github.com/Claus-GS/ViceDriftCam/releases), close the game and open the zip.
2. Copy `asi\ViceDriftCam.asi` into your mods folder, the one with `ViceHook.dll` in it.
3. Copy the `scripts\vice-drift-cam` folder into `mods\scripts\`.
4. Start the game and get in a car. The drift chase camera is on from the start.

Or from ViceHook's folder: `install.bat -Mod path\to\ViceDriftCam-1.1.1.zip`

**DualSense on VODKA:** set Controls, Controller, PlayStation controller input to **SDL**.

## Settings

The menu has distance, height, fit to vehicle, field of view, avoid walls, swing, and how fast the right stick turns for
the chase camera; the view, the presets, smoothing, what the head follows and where it sits for the in-car view; and how
long the glide between views takes. Changes are kept.

**To change how the menu opens,** press *Menu buttons* or *Menu key* on its first page, then press the new ones.
`config.lua` has the starting values and the next camera's key.

## Good to know

- Motorbikes and quads have the chase camera, not the in-car view.
- Lamp posts and people don't move the chase camera.
- Version 1.1.1 passes its tests outside the game and hasn't been driven in the game by itself yet.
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
