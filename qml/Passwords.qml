pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic

ListView {
    id: view
    required property bool concealed
    required property int copied
    signal copyRow(int index)

    readonly property bool multiple: count > 1
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar {
        policy: view.contentHeight > view.height ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
        padding: 1
        width: 7
        minimumSize: 0.16
        contentItem: Rectangle { radius: 2; color: view.palette.midlight }
        background: null
    }

    function colorize(password) {
        let result = ""
        for (const c of password) {
            if (/[A-Za-z]/.test(c))
                result += c
            else if (/[0-9]/.test(c))
                result += '<font color="#58f5e1">' + c + '</font>'
            else {
                const safe = c === "&" ? "&amp;" : c === "<" ? "&lt;" : c === ">" ? "&gt;" : c
                result += '<font color="#7abaff">' + safe + '</font>'
            }
        }
        return result
    }

    delegate: Item {
        id: line
        required property int index
        required property string modelData
        width: view.width
        height: view.multiple ? 49 : view.height

        Text {
            id: password
            objectName: "password" + line.index
            width: parent.width - (view.multiple ? 46 : 0)
            height: parent.height
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: view.multiple ? Text.AlignLeft : Text.AlignHCenter
            textFormat: Text.StyledText
            text: view.concealed ? "•".repeat(line.modelData.length) : view.colorize(line.modelData)
            wrapMode: Text.WrapAnywhere
            fontSizeMode: Text.Fit
            minimumPixelSize: 12
            font.family: Qt.platform.os === "windows" ? "Consolas" : "monospace"
            font.bold: true
            font.pixelSize: {
                const columns = line.modelData.length
                const fit = Math.floor(width / (columns * 0.61))
                if (view.multiple)
                    return Math.min(17, Math.max(16, fit))
                return Math.min(40, Math.round(width / 17), Math.max(19, fit))
            }
            color: "#f2fbff"
        }
        IconButton {
            objectName: "copyRow" + line.index
            visible: view.multiple
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            size: 17
            glyph: view.copied === line.index ? "check" : "copy"
            hint: view.copied === line.index ? "Copied" : "Copy password " + (line.index + 1)
            onClicked: view.copyRow(line.index)
        }
        Rectangle {
            visible: line.index > 0
            width: parent.width - 12
            height: 1
            color: view.palette.mid
        }
    }
}
