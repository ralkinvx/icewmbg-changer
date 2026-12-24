# icewmbg-changer

A simple tool that allows you to change between two desktop background images with a keybind using `prefoverride` in IceWM.

## Installation:

- Download the latest [release](https://github.com/ralkinvx/icewmbg-changer/releases).
- Run `setup.sh`.
- Follow the installation wizard.

`setup.sh` will set the background to the specified **PLACEHOLDER** image when the script finishes.

## Uninstall:

Run `uninstaller.sh`. It will delete the tool directory (`~/.icewmbg-changer`) and the script from `~/.local/bin` automatically.

## Usage:

After installation, the background is changed using **Super+Alt+X** or running `icewmbg-changer` on terminal. The keybind can be configured on `~/.icewm/keys`.

Toggle script will override any change to `DesktopBackgroundImage` and `DesktopBackgroundScaled` lines in `prefoverride`. Make your changes using `CONFIG` file in the tool directory or run `setup.sh` again to reconfigure instead.

Currently, the script only modifies `DesktopBackgroundImage` and `DesktopBackgroundScaled`. Other lines in `prefoverride` stays as is and is not deleted.

## Known issues and limitations

- Background change might take up to ~2 seconds after the script is triggered. Desktop becomes unresponsive during that period. *This only happens if the background is not changed within a few minutes.*

---
---

Copyright (c) 2026 Ralkin, licensed under [GNU GPL-3.0](LICENSE)
