<img src="assets/icon.svg" width="64" height="64" alt="">

# KeyForge

A single-window password generator for the Linux desktop. It runs locally and uses Qt 6 for the interface, graphics and sound.

## Using KeyForge

- Click **Forge password** or press **Ctrl+G** for a fresh password, a hammer strike and a burst of sparks. The speaker button remembers your mute preference.
- Click the **palette** beside the speaker to change the buttons, sliders and checkboxes. Choose a preset, enter a six-digit hex color, or open **More colors…**. KeyForge remembers your choice. **Reset** restores red. Metal colors stay independent.
- Set **Length** from 4 to 64 and **Quantity** from 1 to 20 with the sliders, step buttons or number fields. Adjustments generate fresh passwords silently. Each password includes at least one character from every selected set.
- Click the colored metal name to see all 13 tiers from Copper through Ebony. Selecting a tier sets the shortest length that reaches it with your current character sets.
- The eye hides or reveals the results. **Copy** or **Ctrl+C** copies the current results. In a batch, scroll to see more passwords and use each row's copy icon to copy just that password. **Copy all** separates passwords with line breaks.

KeyForge starts at 20 characters with all four character sets. The app keeps no password history. Copied passwords go to the system clipboard. KeyForge marks the clipboard contents as secret for KDE and leaves clipboard clearing to you and your clipboard manager.

## How strength is calculated

KeyForge draws each character using [libsodium's uniform random number generator](https://doc.libsodium.org/generating_random_data). It discards candidates that omit a required character type. The displayed bit count is the rounded-down base-2 logarithm of the number of valid strings under those rules. The metals are KeyForge's own labels for ranges of that count.

## Build and install

On CachyOS or Arch Linux, the build uses `base-devel`, `qt6-base`, `qt6-declarative`, `qt6-multimedia`, `qt6-svg` and `libsodium`. A working Qt multimedia backend is needed for audio.

Run `./install.sh --desktop` to build, install for your account and add a desktop shortcut. Omit `--desktop` to install only the app and its menu entry. Launch **KeyForge** from the desktop or applications menu, or run `~/.local/bin/keyforge`. To run directly from the project, use the commands below.

```sh
mkdir -p build
cd build
qmake6 ../keyforge.pro
make -j4
./keyforge
```

## Tests

From the repository root, run the following commands. The Qt tests use an offscreen window and a private clipboard. The playback test requires an audio output device and runs at zero volume.

```sh
mkdir -p build/test
cd build/test
qmake6 ../../keyforge.pro CONFIG+=keyforge_tests
make -j4
./tst_keyforge
```

## Assets

See [artwork and sound credits](assets/credits.md) for generation prompts and the [Cinzel license](assets/fonts/OFL.txt) for the bundled typeface.
