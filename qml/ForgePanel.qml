pragma ComponentBehavior: Bound

import QtQuick

Rectangle {
    id: panel
    property bool compact: false
    readonly property int cornerSize: compact ? 34 : 52
    radius: compact ? 9 : 13
    gradient: Gradient {
        GradientStop { position: 0; color: "#133047" }
        GradientStop { position: 0.54; color: "#101f32" }
        GradientStop { position: 1; color: "#12283c" }
    }
    border.color: "#296583"

    Image {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.top
        visible: !panel.compact
        source: "../assets/icons/crest.svg"
    }

    Repeater {
        model: 4
        delegate: Image {
            required property int index
            x: index === 1 || index === 2 ? panel.width - width : 0
            y: index > 1 ? panel.height - height : 0
            source: "../assets/icons/corner.svg"
            sourceSize: Qt.size(panel.cornerSize, panel.cornerSize)
            rotation: index * 90
        }
    }
}
