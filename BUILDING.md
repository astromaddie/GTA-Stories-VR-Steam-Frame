# Building GTA Stories VR

The release is based on [batinium/gta-stories-recompiled at `8a895d2e3c71`](https://github.com/batinium/gta-stories-recompiled/tree/8a895d2e3c71cc9aeab83c6a27049c4ee75111e5). The exact base and patch digest are in [source.json](source.json).

For a source review, open a terminal here and run

```sh
python3 prepare-source.py source
git -C source diff --cached --stat
```

This creates a new directory, checks out the pinned revision and stages the Frame patch. It also fetches the required submodules. Use `--skip-submodules` for a shorter review. The runtime builder below prepares its own fresh source directory. Run it alongside this file.

Use x86-64 Linux with Docker and at least 10 GB of free memory. Replace `my-frame` with your Frame’s SSH host. The build reads development headers and libraries from the headset over SSH. It keeps them on the PC. Rebuild after a SteamOS update if you see an error about FFmpeg or glibc.

```sh
bash build-runtime.sh --host my-frame --lcs "$HOME/Discs/LCS.iso" --vcs "$HOME/Discs/VCS.iso"
```

## Credits

The VR camera uses code from gminustwo/mgs-snakes and sfvr 0.1.0 from steam-frame-vr-playbook revision eb1286f. See notices/ and the loader and JsonCpp terms copied into your build.

Keep the game files outside the checkout. The installer needs Python 3.11 or newer and Bash on SteamOS.
