# Creation - Spinning Icons (Wallpaper Engine)

A web wallpaper for Wallpaper Engine: the icons of your running programs spin in 3D between two hands, with a clock, date and "now playing" display.

![Preview](preview.jpg)

## Features
- 3D spinning icons of running programs (unknown programs use their own .exe icon)
- Display modes: combination, cycle, orbit, last used
- Option to show only programs that are in the taskbar
- Clock, date and now playing with audio bars; position and font are adjustable
- Your own background image or video, and your own icons (`myicons` folder)

## Requirements
- Windows 10 (1809 or newer) or Windows 11
- [Wallpaper Engine](https://store.steampowered.com/app/431960/Wallpaper_Engine/) on Steam

## Installation
1. On this GitHub page click **Code > Download ZIP**.
2. In Steam, right-click **Wallpaper Engine > Manage > Browse local files**, then open `projects\myprojects`.
3. Create a folder named `creation-spinning-icons` and extract the ZIP into it. `project.json` must be directly inside this folder, not in a subfolder.
4. Restart Wallpaper Engine and select **Creation - Spinning Icons** under *Installed*.

## Program detection
A web wallpaper cannot read which programs are running, so a small PowerShell script does it.

1. Open the wallpaper folder.
2. Double-click `start.cmd`. Windows may show a security warning for downloaded scripts. You can read `start.cmd` and `detect.ps1` in this repository before running them.

`start.cmd` starts the detection and **adds it to Windows startup**. You only need to run it once. If you move the folder, run it again.

Without the detection the wallpaper still works and shows a default icon.

## Uninstall
1. Double-click `uninstall.cmd` (stops the detection and removes it from startup).
2. Delete the wallpaper folder.

## Settings
Select the wallpaper in Wallpaper Engine and change the options in the right panel. For *now playing*, media integration must be enabled in the Wallpaper Engine settings (on by default).

## Privacy
The detection writes the names and icons of your running programs to `state.js` and `icons.js` inside the wallpaper folder. The scripts send nothing over the network. Do not share these two files after running the detection.

## Licenses
See [licenses](licenses/README.md).
