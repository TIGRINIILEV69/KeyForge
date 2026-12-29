pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic

Row {
    id: root
    required property var forge
    required property int length
    required property int groups
    signal chooseLength(int value)

    readonly property var levels: [
        { name: "Copper", bits: 0, color: "#a83a1a", top: "#f1783b", rim: "#ff6327",
          sheen: "#ff9d72", shadow: "#581b25", patina: "#4aa99c" },
        { name: "Bronze", bits: 28, color: "#875323", top: "#ca843a", rim: "#ffb744",
          sheen: "#e58a2e", shadow: "#3d231d", patina: "#798647" },
        { name: "Iron", bits: 40, color: "#545562", top: "#92949b", rim: "#a3b8c9",
          sheen: "#dac4ae", shadow: "#282536", patina: "#38415b" },
        { name: "Steel", bits: 52, color: "#245192", top: "#699ade", rim: "#5596ff",
          sheen: "#90e6ff", shadow: "#101e47", polished: true },
        { name: "Silver", bits: 64, color: "#8595aa", top: "#d9e3ed", rim: "#faffff",
          sheen: "#c5d6ff", shadow: "#29344c", polished: true },
        { name: "Gold", bits: 76, color: "#ce7508", top: "#ffc337", rim: "#ffab17",
          sheen: "#ffdf42", shadow: "#6b2a05", polished: true },
        { name: "Platinum", bits: 88, color: "#367a97", top: "#8fd8ed", rim: "#55edff",
          sheen: "#c9afff", shadow: "#2b345d", polished: true },
        { name: "Titanium", bits: 100, color: "#25414c", top: "#8594a8",
          rim: "#b2e4ed", sheen: "#c7b5dd", outline: "#0b1b2d" },
        { name: "Black-steel", bits: 112, color: "#212738", rim: "#699cff",
          sheen: "#143eab", label: "#507eee" },
        { name: "Mithril", bits: 128, color: "#038368", top: "#14e7a5", rim: "#56ff9c",
          sheen: "#15e7df", shadow: "#073957", inlay: "wings" },
        { name: "Orichalcum", bits: 144, color: "#b41778", top: "#ff48ad", rim: "#ff48dc",
          sheen: "#ff987b", label: "#ff639e", shadow: "#4a125b", inlay: "star" },
        { name: "Adamantite", bits: 160, color: "#b9032a", top: "#f4103b", rim: "#ff3057",
          sheen: "#ff5613", label: "#ff2335", shadow: "#440323", polished: true, cornerGlint: true },
        { name: "Ebony", bits: 192, color: "#17225e", top: "#006a87", rim: "#00ffda",
          sheen: "#00dfff", shadow: "#08091f", polished: true, cornerGlint: true }
    ]
    readonly property int bits: forge.bits(length, groups)
    readonly property int rank: levels.filter(level => level.bits <= bits).length - 1
    readonly property var metal: levels[rank]
    readonly property bool editing: menu.visible || combinations.expanded
    spacing: 7

    component MetalLabel: Text {
        required property var level
        anchors.verticalCenter: parent.verticalCenter
        Accessible.name: level.name
        textFormat: Text.StyledText
        text: {
            // Pick up both edge reflections with a silver highlight in the middle.
            const right = level.label ?? level.sheen
            return Array.from(level.name, (letter, i) => {
                const x = 2 * i / (level.name.length - 1) - 1
                const glint = Qt.rgba(1, 1, 1, 0.12 + 0.74 * (1 - Math.abs(x)) ** 2)
                const ink = Qt.tint(x < 0 ? level.rim : right, glint)
                return `<font color="${ink}">${letter}</font>`
            }).join("")
        }
    }

    Button {
        id: tier
        objectName: "tier"
        height: 34
        padding: 0
        Accessible.name: root.metal.name + ", choose strength"
        ToolTip.visible: hovered && !menu.opened
        ToolTip.delay: 450
        ToolTip.text: "Choose a metal to set the password length"
        onClicked: menu.open()

        background: Rectangle {
            radius: 5
            color: tier.hovered || tier.visualFocus ? "#12ffffff" : "transparent"
            border.color: tier.visualFocus ? root.metal.rim : "transparent"
        }
        contentItem: Row {
            spacing: 7
            Ingot { anchors.verticalCenter: parent.verticalCenter; metal: root.metal }
            MetalLabel {
                level: root.metal
                font.bold: true
                font.pixelSize: 16
            }
            Image {
                anchors.verticalCenter: parent.verticalCenter
                source: "../assets/icons/arrow.svg"
                sourceSize: Qt.size(14, 14)
                rotation: menu.visible ? 180 : 0
            }
        }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
    }

    component Separator: Rectangle {
        width: 3
        height: 3
        radius: 2
        anchors.verticalCenter: parent.verticalCenter
        color: root.palette.midlight
    }
    Separator {}
    Text {
        objectName: "entropy"
        anchors.verticalCenter: parent.verticalCenter
        color: root.palette.placeholderText
        text: root.bits + " bits"
        font.pixelSize: 14
    }
    Separator {}
    Combinations {
        id: combinations
        objectName: "combinations"
        count: root.forge.combinations(root.length, root.groups)
        width: Math.min(implicitWidth, root.width - x)
        height: tier.height
    }

    Popup {
        id: menu
        objectName: "tierMenu"
        x: -6
        y: tier.height + 2
        padding: 6
        margins: 4
        width: 263
        modal: true
        focus: true
        onOpened: options.itemAt(root.rank).forceActiveFocus(Qt.PopupFocusReason)
        background: Rectangle {
            radius: 10
            border.color: root.palette.midlight
            color: root.palette.button
        }
        contentItem: Column {
            Repeater {
                id: options
                model: root.levels
                delegate: Button {
                    id: item
                    required property var modelData
                    required property int index
                    objectName: "choose" + modelData.name
                    Accessible.name: modelData.name + ", " + modelData.bits + " bits or more"
                    width: parent.width
                    height: Math.min(35, Math.floor((root.Window.height - 24) / options.count))
                    padding: 0
                    background: Rectangle {
                        radius: 5
                        color: item.hovered || item.visualFocus ? root.palette.mid
                              : root.rank === item.index ? root.palette.alternateBase : "transparent"
                    }
                    contentItem: Item {
                        Ingot {
                            x: 7
                            anchors.verticalCenter: parent.verticalCenter
                            width: 34
                            height: 25
                            metal: item.modelData
                        }
                        MetalLabel {
                            x: 50
                            level: item.modelData
                            font.pixelSize: 14
                        }
                        Text {
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            text: item.modelData.bits + "+ bits"
                            color: root.palette.placeholderText
                            font.pixelSize: 12
                        }
                    }
                    onClicked: {
                        let n = 4
                        while (n < 64 && root.forge.bits(n, root.groups) < modelData.bits)
                            ++n
                        root.chooseLength(n)
                        menu.close()
                    }
                    Keys.onUpPressed: options.itemAt((index + options.count - 1) % options.count).forceActiveFocus(Qt.TabFocusReason)
                    Keys.onDownPressed: options.itemAt((index + 1) % options.count).forceActiveFocus(Qt.TabFocusReason)
                    HoverHandler { cursorShape: Qt.PointingHandCursor }
                }
            }
        }
    }
}
