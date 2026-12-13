# GTA Stories VR for Steam Frame

I brought Liberty City Stories and Vice City Stories to Steam Frame. Each game gets its own shortcut and saves. Both start on a stereoscopic cinema screen. You can switch to full VR in the display settings.

## What you’ll need

Use your US PS2 ISO of Liberty City Stories (SLUS-21423), Vice City Stories (SLUS-21590), or both. Use the same discs for the build and the install. If you own one game, leave out the other game’s flag from both commands.

Download [`GTA-Stories-VR-Steam-Frame-v0.1.0-installer.zip`](https://github.com/astromaddie/GTA-Stories-VR-Steam-Frame/releases) and `SHA256SUMS`. I haven’t included any game data. In the download folder, run `sha256sum --ignore-missing -c SHA256SUMS` and check that the installer says `OK`. Extract the ZIP.

## Build your copy

I’ve included the build tools in the installer ZIP. The executable depends on code generated from your own game, so you’ll need to make it locally. Run the command from the extracted folder with Git and Python 3.11 or later installed.

Use x86-64 Linux with Docker and at least 10 GB of free memory. Replace `my-frame` with your Frame’s SSH host. The build reads development headers and libraries from the headset over SSH. It keeps them on the PC. Rebuild after a SteamOS update if you see an error about FFmpeg or glibc.

```sh
bash build-runtime.sh --host my-frame --lcs "$HOME/Discs/LCS.iso" --vcs "$HOME/Discs/VCS.iso"
```

Copy the extracted installer folder, including its new `runtime` directory, to the Frame. Keep the generated files private. You can also pass `--runtime "/path/to/runtime"` to the installer if you already have the matching ARM64 build. The build script prints the temporary PC workspace path so you can remove it after copying the output.

## Install on the Frame

Keep the game files outside `~/Games/FramePorts`. The installer links to them in place. In Desktop Mode, exit Steam completely. Open a terminal in the extracted folder, adjust the paths below and run

```sh
bash install.sh --check
bash install.sh --lcs "$HOME/Games/Discs/LCS.iso" --vcs "$HOME/Games/Discs/VCS.iso"
```

The first command checks the download. The second installs to `~/Games/FramePorts/GTAStoriesVR` and adds VR shortcuts to each signed-in Steam profile. Restart Steam and look in your library. To leave Steam’s files alone, add `--no-shortcut` and use the printed paths to add the scripts as non-Steam VR games. Leave compatibility overrides off.

## Playing

Open **Display → VR headset → Screen mode** to switch views. You can also set `vr.screen_mode=1` in the game’s `vcs.ini`. The two settings files live in separate `lcs` and `vcs` folders beside the respective saves and `vr.log` files.

Your saves and settings live in `~/.local/share/GTAStoriesVR/saves`.

## Updates and removal

Close the game and Steam. Rerun the installer from a new download, with the new runtime. It remembers your game paths. The previous program stays in a timestamped `.previous-*` folder. To roll back, move the new folder aside and rename that backup to `GTAStoriesVR`. The installer also backs up any Steam files it changes.

To uninstall, remove the non-Steam shortcuts and the `GTAStoriesVR` folder under `~/Games/FramePorts`. Keep your original game files and saves.

## Source

I based this on [batinium/gta-stories-recompiled](https://github.com/batinium/gta-stories-recompiled/tree/8a895d2e3c71cc9aeab83c6a27049c4ee75111e5). See [the release source](https://github.com/astromaddie/GTA-Stories-VR-Steam-Frame/tree/release) for the build notes, patch and licences. The game and its assets belong to their respective owners.
