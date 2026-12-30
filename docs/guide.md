# KeyForge guide

[Back to KeyForge](../README.md) · [Download the latest release](https://github.com/TIGRINIILEV69/KeyForge/releases/latest)

## Install on Linux

Run `uname -m` to check your processor. Choose **x86_64** (amd64) for 64-bit Intel or AMD, or **aarch64** (arm64) for 64-bit ARM. Download one package from the release page and run the matching command from your download folder.

The examples below use version 1.0.2. For a different release, use the version in the downloaded filename.

### Flatpak

Install Flatpak through your distribution first. The first install may download the KDE runtime from Flathub.

```sh
flatpak install --user "./KeyForge-1.0.2-$(uname -m).flatpak"
flatpak run io.github.tigriniilev69.KeyForge
```

To update from a downloaded bundle, add `--reinstall` to the install command. To remove KeyForge, run `flatpak uninstall --user io.github.tigriniilev69.KeyForge`.

### Debian 13

```sh
sudo apt install "./keyforge_1.0.2-1_$(dpkg --print-architecture).deb"
```

Open **KeyForge** from the applications menu or run `keyforge`. To remove it, run `sudo apt remove keyforge`. An earlier installation under `~/.local` can take precedence over a system package.

### Verify a download

Download `SHA256SUMS` from the same release into the package folder and run `sha256sum --ignore-missing -c SHA256SUMS`.

## Using KeyForge

- **Length** ranges from 4 to 64 characters. **Quantity** ranges from 1 to 20 passwords. Changing either setting or toggling a character set generates new results silently.
- **Resize** the window vertically to see more rows without changing the generated passwords. A wider window gives long passwords more room.
- **Forge password** (`Ctrl+G`) generates fresh results with sparks and a hammer strike. Use the speaker to mute the sound.
- **Copy** (`Ctrl+C`) copies the current results, one password per line. In a batch, use the copy icon on a row to copy just that password. The eye hides or reveals the results.
- **Button color** changes the buttons, sliders and checkboxes. **Reset** restores the default red shown in the README. KeyForge remembers your color and sound settings.

KeyForge keeps no password history. It marks copied text as secret for KDE and leaves clipboard clearing to you and your clipboard manager.

### Password strength

Click the metal name to pick one of 13 tiers from Copper to Ebony. KeyForge sets the shortest length that reaches that tier with the selected character sets. Click the combination count to see the exact number of possible passwords for those settings.

KeyForge draws characters using [libsodium](https://doc.libsodium.org/generating_random_data) and discards any candidate missing a selected character type. It uses GMP to count the valid strings for one password. The bit count is the base-2 logarithm of that number, rounded down. Quantity has no effect on the count.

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
