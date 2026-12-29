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
    width: 520
    height: 627
    minimumWidth: 520
    maximumWidth: 520
    minimumHeight: 627
    maximumHeight: 627
    color: "#181719"
    font.family: "Noto Sans"
    palette.highlight: settings.buttonColor
    palette.light: colors.light
    palette.dark: colors.dark
    palette.highlightedText: {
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

    SoundEffect {
        id: clang
        objectName: "clang"
        source: "../assets/hammer.wav"
        volume: 0.62
    }

    function generate() {
        copied = -1
        passwords = forge.generate(lengthControl.value, quantity.value, groups)
        results.positionViewAtBeginning()
    }

    function strike() {
        generate()
        sparks.strike(hammer)
        if (settings.sound) {
            clang.stop()
            clang.play()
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
    Shortcut { sequence: "Ctrl+G"; enabled: !colors.visible; onActivated: window.strike() }
    Shortcut { sequences: [StandardKey.Copy]; enabled: !colors.visible; onActivated: window.copy(-2) }

    FontLoader { id: cinzel; source: "../assets/fonts/Cinzel.ttf" }

    Row {
        id: brand
        x: 21
        y: 20
        spacing: 8
        Image {
            source: "../assets/icons/key.svg"
            sourceSize: Qt.size(38, 52)
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            text: "KeyForge"
            font.family: cinzel.name
            font.weight: Font.Bold
            font.pixelSize: 33
            color: "#ffdda0"
            style: Text.Raised
            styleColor: "#74350c"
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    IconButton {
        objectName: "sound"
        anchors.right: parent.right
        anchors.rightMargin: 71
        anchors.verticalCenter: brand.verticalCenter
        glyph: settings.sound ? "sound" : "mute"
        hint: settings.sound ? "Mute hammer" : "Enable hammer sound"
        shaded: true
        onClicked: {
            settings.sound = !settings.sound
            if (!settings.sound)
                clang.stop()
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
        x: window.width - width - 24
        y: paletteButton.y + paletteButton.height + 8
        selected: settings.buttonColor
        onPicked: color => settings.buttonColor = color
    }

    Rectangle {
        id: panel
        x: 24
        y: 92
        width: parent.width - 2 * x
        height: 226
        radius: 11
        gradient: Gradient {
            GradientStop { position: 0; color: "#282424" }
            GradientStop { position: 0.6; color: "#211f20" }
            GradientStop { position: 1; color: "#25201e" }
        }
        border.color: "#725234"

        Repeater {
            model: 4
            delegate: Image {
                required property int index
                x: index === 1 || index === 2 ? panel.width - width : 0
                y: index > 1 ? panel.height - height : 0
                source: "../assets/icons/corner.svg"
                rotation: index * 90
            }
        }

        Strength {
            id: strength
            objectName: "strength"
            x: 19
            y: 13
            forge: window.forge
            length: lengthControl.value
            groups: window.groups
            onChooseLength: value => lengthControl.value = value
        }

        IconButton {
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
            y: 49
            height: 98
            width: parent.width - x * 2
            model: window.passwords
            concealed: window.concealed
            copied: window.copied
            onCopyRow: index => window.copy(index)
        }

        Row {
            x: 18
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 18
            spacing: 12
            ActionButton {
                id: hammer
                objectName: "hammer"
                width: 282
                text: "Forge password" + (quantity.value > 1 ? "s" : "")
                glyph: "hammer"
                primary: true
                onClicked: window.strike()
            }
            ActionButton {
                objectName: "copy"
                width: 142
                text: window.copied === -2 ? "Copied" : quantity.value > 1 ? "Copy all" : "Copy"
                glyph: window.copied === -2 ? "check" : "copy"
                onClicked: window.copy(-2)
            }
        }
    }

    Column {
        x: panel.x
        y: panel.y + panel.height + 20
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
