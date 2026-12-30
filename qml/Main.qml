pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtMultimedia
import QtCore

ApplicationWindow {
    id: window
    required property var forge
    title: "KeyForge"
    visible: true
    readonly property int defaultWidth: 520
    readonly property int defaultHeight: 627
    width: Math.min(defaultWidth, Screen.desktopAvailableWidth - 12)
    height: Math.min(defaultHeight, Screen.desktopAvailableHeight - 60)
    minimumWidth: 350
    minimumHeight: 420
    color: "#0a1220"
    font.family: Qt.platform.os === "windows" ? "Segoe UI" : "Noto Sans"
    // Popups inherit the blue theme. Only the main controls use the chosen accent.
    palette.window: "#142337"
    palette.base: window.color
    palette.button: "#142337"
    palette.alternateBase: "#1d384e"
    palette.light: "#23516a"
    palette.mid: "#2b475e"
    palette.midlight: "#577e94"
    palette.dark: "#a6bed1"
    palette.shadow: "black"
    palette.text: "#e5f2ff"
    palette.windowText: "#e5f2ff"
    palette.buttonText: "#e5f2ff"
    palette.placeholderText: "#a6bed1"
    palette.brightText: "#78f7fa"
    palette.highlight: "#21617e"
    palette.highlightedText: "white"

    contentItem.palette.highlight: settings.buttonColor
    contentItem.palette.light: colors.light
    contentItem.palette.dark: colors.dark
    contentItem.palette.highlightedText: {
        const c = settings.buttonColor
        function linear(v) {
            return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
        }
        const light = 0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b)
        return light > 0.179 ? "black" : "white"
    }

    property int groups: 15
    property bool concealed: false
    property var passwords: []
    property int copied: -1

    Settings {
        id: settings
        property bool sound: true
        property color buttonColor: colors.presets[0].color
        property int paletteVersion: 0
    }

    MediaDevices { id: devices }
    Loader {
        id: audio
        readonly property SoundEffect effect: item as SoundEffect
        active: devices.audioOutputs.length > 0
        sourceComponent: SoundEffect {
            objectName: "clang"
            source: "../assets/hammer.wav"
            volume: 0.62
        }
    }

    function generate() {
        copied = -1
        passwords = forge.generate(lengthControl.value, quantity.value, groups)
        results.positionViewAtBeginning()
    }

    function strike() {
        generate()
        sparks.strike(hammer)
        if (settings.sound && audio.effect?.status === SoundEffect.Ready) {
            audio.effect.stop()
            audio.effect.play()
        }
    }

    function copy(index) {
        forge.copy(index === -2 ? passwords.join("\n") : passwords[index])
        copied = index
        resetCopy.restart()
    }

    Timer {
        id: resetCopy
        interval: 1500
        onTriggered: window.copied = -1
    }
    Component.onCompleted: {
        // Earlier releases saved the actual RGB value even for a preset.
        if (settings.paletteVersion === 0) {
            const preset = colors.presets.find(p => p.previous == settings.buttonColor)
            if (preset)
                settings.buttonColor = preset.color
            settings.paletteVersion = 1
        }
        generate()
    }
    readonly property bool shortcutsEnabled: !colors.editing && !strength.editing
    Shortcut { sequence: "Ctrl+G"; enabled: window.shortcutsEnabled; onActivated: window.strike() }
    Shortcut { sequences: [StandardKey.Copy]; enabled: window.shortcutsEnabled; onActivated: window.copy(-2) }

    FontLoader { id: cinzel; source: "../assets/fonts/Cinzel.ttf" }

    // Shrink only for compact windows. At normal and larger sizes, render
    // directly in logical pixels and let Qt handle the display pixel ratio.
    Item {
        id: page
        scale: Math.min(1, parent.width / window.defaultWidth, parent.height / window.defaultHeight)
        width: Math.min(960, Math.round(parent.width / scale))
        height: Math.round(parent.height / scale)
        anchors.centerIn: parent

        Row {
            id: brand
            x: 24
            y: 20
            spacing: 12
            Image {
                objectName: "brandIcon"
                source: "../assets/icon.svg"
                sourceSize: Qt.size(52, 52)
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                textFormat: Text.StyledText
                text: 'Key<font color="' + brand.palette.brightText + '">Forge</font>'
                font.family: cinzel.name
                font.weight: Font.Bold
                font.pixelSize: 33
                color: "#f2fbff"
                style: Text.Raised
                styleColor: "#155074"
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        IconButton {
            objectName: "sound"
            anchors.right: parent.right
            anchors.rightMargin: 71
            anchors.verticalCenter: brand.verticalCenter
            glyph: settings.sound && audio.active ? "sound" : "mute"
            hint: !audio.active ? "No audio output available"
                  : settings.sound ? "Mute hammer" : "Enable hammer sound"
            shaded: true
            onClicked: {
                if (audio.active) {
                    settings.sound = !settings.sound
                    if (!settings.sound)
                        audio.effect?.stop()
                }
            }
        }

        IconButton {
            id: paletteButton
            objectName: "paletteButton"
            anchors.right: parent.right
            anchors.rightMargin: 24
            anchors.verticalCenter: brand.verticalCenter
            glyph: "palette"
            hint: "Customize button color"
            shaded: true
            onClicked: colors.open()
        }

        ButtonColors {
            id: colors
            x: page.width - width - 24
            y: paletteButton.y + paletteButton.height + 8
            selected: settings.buttonColor
            onPicked: color => settings.buttonColor = color
        }

        ForgePanel {
            id: panel
            x: 24
            anchors.top: parent.top
            anchors.topMargin: 92
            width: parent.width - 2 * x
            anchors.bottom: ranges.top
            anchors.bottomMargin: 20

            Strength {
                id: strength
                objectName: "strength"
                x: 19
                width: visibilityButton.x - x - 5
                y: 13
                forge: window.forge
                length: lengthControl.value
                groups: window.groups
                onChooseLength: value => lengthControl.value = value
            }

            IconButton {
                id: visibilityButton
                objectName: "visibility"
                anchors.right: parent.right
                anchors.rightMargin: 13
                y: strength.y
                glyph: window.concealed ? "hidden" : "eye"
                hint: window.concealed ? "Show passwords" : "Hide passwords"
                onClicked: window.concealed = !window.concealed
            }

            Passwords {
                id: results
                objectName: "results"
                x: 20
                anchors.top: parent.top
                anchors.topMargin: 49
                anchors.bottom: actions.top
                anchors.bottomMargin: 11
                width: parent.width - x * 2
                model: window.passwords
                concealed: window.concealed
                copied: window.copied
                onCopyRow: index => window.copy(index)
            }

            Row {
                id: actions
                x: 18
                width: parent.width - 2 * x
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 18
                spacing: 12
                ActionButton {
                    id: hammer
                    objectName: "hammer"
                    width: parent.width - parent.spacing - copyButton.width
                    text: "Forge password" + (quantity.value > 1 ? "s" : "")
                    glyph: "hammer"
                    primary: true
                    onClicked: window.strike()
                }
                ActionButton {
                    id: copyButton
                    objectName: "copy"
                    width: Math.round((parent.width - parent.spacing) / 3)
                    text: window.copied === -2 ? "Copied" : quantity.value > 1 ? "Copy all" : "Copy"
                    glyph: window.copied === -2 ? "check" : "copy"
                    onClicked: window.copy(-2)
                }
            }
        }

        Column {
            id: ranges
            x: panel.x
            anchors.bottom: toggles.top
            anchors.bottomMargin: 9
            width: panel.width
            spacing: 12
            RangeControl {
                id: lengthControl
                label: "Length"
                width: parent.width
                minimum: 4
                maximum: 64
                value: 20
                onValueChanged: window.generate()
            }
            RangeControl {
                id: quantity
                label: "Quantity"
                width: parent.width
                minimum: 1
                maximum: 20
                value: 1
                onValueChanged: window.generate()
            }
        }

        Grid {
            id: toggles
            x: panel.x
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 24
            columns: 2
            spacing: 10
            Repeater {
                model: [
                    { name: "Uppercase", sample: "A–Z" },
                    { name: "Lowercase", sample: "a–z" },
                    { name: "Numbers",   sample: "0–9" },
                    { name: "Symbols",   sample: "#$%" }
                ]
                delegate: CharacterToggle {
                    required property var modelData
                    required property int index
                    objectName: modelData.name
                    width: (panel.width - 10) / 2
                    text: modelData.name
                    sample: modelData.sample
                    flag: 1 << index
                    groups: window.groups
                    onChange: newGroups => {
                        window.groups = newGroups
                        window.generate()
                    }
                }
            }
        }

        Sparks {
            id: sparks
            objectName: "sparks"
            anchors.fill: parent
        }
    }
}
