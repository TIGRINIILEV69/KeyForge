<img src="assets/icon.svg" width="64" height="64" alt="">

# KeyForge

A single-window password generator for the Linux desktop. It runs locally and uses Qt 6 for the interface, graphics and sound.

## Install on Linux

Download one package from [GitHub Releases](https://github.com/TIGRINIILEV69/KeyForge/releases/latest). Choose the column matching the output of `uname -m`. The repository is private, so sign in with an account that has access.

| Package | x86_64 (Intel or AMD) | aarch64 (64-bit ARM) |
| --- | --- | --- |
| Flatpak | `KeyForge-1.0.1-x86_64.flatpak` | `KeyForge-1.0.1-aarch64.flatpak` |
| Debian 13 | `keyforge_1.0.1-1_amd64.deb` | `keyforge_1.0.1-1_arm64.deb` |

For an optional integrity check, download `SHA256SUMS` to the same folder and run `sha256sum --ignore-missing -c SHA256SUMS` there.

### Flatpak

This is the recommended option across Linux distributions, including systems that ship older versions of Qt. Install Flatpak through your distribution, then run these commands from the download folder. The first install may also download the shared KDE runtime from Flathub. Any desktop with X11 or Wayland can use the runtime.

```sh
flatpak install --user "./KeyForge-1.0.1-$(uname -m).flatpak"
flatpak run io.github.tigriniilev69.KeyForge
```

For a newer downloaded bundle, add `--reinstall` to the install command. To remove the app, run `flatpak uninstall --user io.github.tigriniilev69.KeyForge`.

### Debian 13

From the download folder, install the matching package with APT so it can resolve the Qt modules and other dependencies.

```sh
sudo apt install "./keyforge_1.0.1-1_$(dpkg --print-architecture).deb"
```

Open **KeyForge** in the applications menu or run `keyforge`. To remove the package, run `sudo apt remove keyforge`. If you already installed from source under `~/.local`, its launcher can take precedence over a system package.

## Using KeyForge

- Click **Forge password** or press **Ctrl+G** for a fresh password, a hammer strike and a burst of sparks. The speaker button remembers your mute preference.
- Click the **palette** beside the speaker to change the buttons, sliders and checkboxes. Choose **Mithril** to match the icy blue key, try another preset, enter a six-digit hex color, or open **More colors…**. KeyForge remembers your choice. **Reset** restores red. Metal colors stay independent.
- Set **Length** from 4 to 64 and **Quantity** from 1 to 20 with the sliders, step buttons or number fields. Adjustments generate fresh passwords silently. Each password includes at least one character from every selected set.
- Click the colored metal name to see all 13 tiers from Copper through Ebony. Selecting a tier sets the shortest length that reaches it with your current character sets.
- The number beside **bits** counts possible combinations for one password. Click it to see every digit. Changing **Quantity** leaves that count unchanged.
- The eye hides or reveals the results. **Copy** or **Ctrl+C** copies the current results. In a batch, scroll to see more passwords and use each row's copy icon to copy just that password. **Copy all** separates passwords with line breaks.

KeyForge starts at 20 characters with all four character sets. The app keeps no password history. Copied passwords go to the system clipboard. KeyForge marks the clipboard contents as secret for KDE and leaves clipboard clearing to you and your clipboard manager.

## How strength is calculated

KeyForge draws each character using [libsodium's uniform random number generator](https://doc.libsodium.org/generating_random_data). It discards candidates that omit a required character type. KeyForge uses GMP to count valid strings exactly and rounds large counts to three significant digits for the compact display. The bit count is the rounded-down base-2 logarithm of the exact count. The metals are KeyForge's own labels for ranges of that count.

## Build from source

KeyForge uses a C++17 compiler, make, pkg-config, Qt 6.8 or later with Quick Controls, Multimedia, the Qt SVG plugin and QML modules, libsodium and GMP with its C++ bindings. Sound is optional. The interface uses software rendering by default, so it can run without OpenGL.

**Arch Linux and CachyOS**

```sh
sudo pacman -S --needed base-devel qt6-base qt6-declarative qt6-multimedia qt6-svg gmp libsodium
```

**Debian 13**

```sh
sudo apt install build-essential pkg-config qt6-base-dev qt6-declarative-dev \
    qt6-multimedia-dev qt6-svg-dev qt6-svg-plugins qt6-wayland qt6-qpa-plugins \
    qml6-module-qtcore qml6-module-qtqml qml6-module-qtqml-models \
    qml6-module-qtqml-workerscript qml6-module-qtquick \
    qml6-module-qtquick-controls qml6-module-qtquick-templates \
    qml6-module-qtquick-window qml6-module-qtquick-layouts qml6-module-qtmultimedia \
    libgmp-dev libsodium-dev fonts-dejavu-core
```

Run `./install.sh --desktop` as your regular user to build, install for your account and add a desktop shortcut. Omit `--desktop` to install only the app and its menu entry. Open **KeyForge** from the applications menu or run `~/.local/bin/keyforge`. You can also build and run without installing.

```sh
mkdir -p build
cd build
qmake6 ../keyforge.pro
make -j4
./keyforge
```

### Tests

Run the following commands from the repository root. Tests use an offscreen window, temporary preferences and a private clipboard. They test muted playback when audio is available and silent generation otherwise.

```sh
mkdir -p build/test
cd build/test
qmake6 ../../keyforge.pro CONFIG+=keyforge_tests
make -j4
QT_QUICK_BACKEND=software ./tst_keyforge
```

### Build packages

Both packaging scripts write to `build/release/`. On Debian 13 with the build dependencies above, run `./packaging/build-deb.sh`. For Flatpak, you need Flatpak, curl, tar, sha256sum and a configured Flathub remote. The script checks the pinned libsodium archive, builds it inside the SDK and runs the Qt tests before exporting a bundle for the host architecture.

```sh
flatpak install --user flathub org.kde.Platform//6.12 org.kde.Sdk//6.12
./packaging/build-flatpak.sh
```

## Assets

See [artwork and sound credits](assets/credits.md) for generation prompts and the [Cinzel license](assets/fonts/OFL.txt) for the bundled typeface.
