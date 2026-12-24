# Creation - Spinning Icons (Wallpaper Engine)

<p align="center">
  <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3862583493">
    <img src="https://img.shields.io/badge/Steam_Workshop-Subscribe-1b2838?style=for-the-badge&logo=steam&logoColor=white" alt="Subscribe on Steam Workshop" height="44">
  </a>
</p>

A web wallpaper for Wallpaper Engine: the icons of your running programs spin in 3D between two hands, with a clock, date and "now playing" display.

[![Preview](preview.jpg)](https://steamcommunity.com/sharedfiles/filedetails/?id=3862583493)

## Features
- 3D spinning icons of running programs (unknown programs use their own .exe icon)
- Display modes: combination, cycle, orbit, last used
- Option to show only programs that are in the taskbar
- Clock, date and now playing with audio bars; position and font are adjustable
- Your own background image or video, and your own icons (`myicons` folder)

## Display modes

| Combination | Cycle |
|:---:|:---:|
| ![Combination mode](docs/mode-combo.gif) | ![Cycle mode](docs/mode-cycle.gif) |
| Last used program in the middle, the others around it | One icon at a time, switching at a set interval |

| Orbit | Last used |
|:---:|:---:|
| ![Orbit mode](docs/mode-orbit.gif) | ![Last used mode](docs/mode-last.gif) |
| All icons circle around the middle | Only the program you used last |

## Backgrounds

Select one under *Background* in the wallpaper settings, or use your own image or video.

### Creation
![Creation](docs/background-hands.jpg)

### Skeleton hand
![Skeleton hand](docs/background-skeleton.jpg)

### Dark claw
![Dark claw](docs/background-monster.jpg)

### Painted hands
![Painted hands](docs/background-cross.jpg)

### Wings
![Wings](docs/background-wings.jpg)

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
Select the wallpaper in Wallpaper Engine and change the options in the right panel.

### Background
| Setting | Options | Default | What it does |
|---|---|---|---|
| Background | Creation, Skeleton hand, Dark claw, Painted hands, Wings, Custom image or video | Creation | Choose the artwork or use your own |
| Custom image | File | none | Your own picture (only with *Custom*) |
| Custom video (takes priority) | File | none | Your own video, used instead of the picture (only with *Custom*) |

### Icons
| Setting | Options | Default | What it does |
|---|---|---|---|
| Display mode | Combination, Cycle, Orbit, Last used | Combination | How several programs are shown |
| Switch interval (seconds) | 2 to 30 | 5 | Time per icon in *Cycle* mode |
| Maximum number of icons | 1 to 10 | 6 | Limit for icons shown in *Combination* and *Orbit* |
| Icon size (%) | 40 to 180 | 100 | Size of the icons in percent |
| Icon spin speed | 0 to 60 | 12 | Rotations per minute, 0 stops the icons |
| Shine | 0 to 200 | 100 | Strength of the reflections |
| Floating | On / Off | On | Gentle up and down movement |
| Icon left / right | -50 to 50 | 0 | Move the icons horizontally |
| Icon down / up | -50 to 50 | 0 | Move the icons vertically |

### Programs
| Setting | Options | Default | What it does |
|---|---|---|---|
| When nothing is running | Default icon, Original object of the image, Nothing | Default icon | What appears if no program is detected |
| Show all programs (including unknown) | On / Off | On | Also show programs without a built-in icon |
| Only programs in the taskbar | On / Off | On | Hide background and tray programs |
| Test mode (sample icons) | On / Off | Off | Shows sample icons without the detection |

### Clock and now playing
| Setting | Options | Default | What it does |
|---|---|---|---|
| Show clock and date | On / Off | On | Clock and date on or off |
| Clock position | Left, Center, Right | Center | Position of clock and date |
| Show now playing | On / Off | On | Track, artist and audio bars on or off |
| Now playing position | Left, Center, Right | Center | Position of the now playing display |
| Font | Elegant, Modern, Classic, Mono | Elegant | Font of clock and track title |

For *now playing*, media integration must be enabled in the Wallpaper Engine settings (on by default).

## Privacy
The detection writes the names and icons of your running programs to `state.js` and `icons.js` inside the wallpaper folder. The scripts send nothing over the network. Do not share these two files after running the detection.

## Licenses
See [licenses](licenses/README.md).
