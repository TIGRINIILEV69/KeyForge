import QtQuick
import QtQuick.Controls.Basic

Button {
    id: control
    required property string count
    readonly property bool expanded: details.visible

    // Only round the short label. Preserve the integer string for the popup.
    readonly property string grouped: count.replace(/\B(?=(\d{3})+(?!\d))/g, " ")
    readonly property string compact: {
        if (count.length <= 8)
            return grouped.replace(/ /g, ",")
        const [mantissa, exponent] = Number(count).toExponential(2).split("e+")
        const superscript = exponent.replace(/\d/g, digit => "⁰¹²³⁴⁵⁶⁷⁸⁹"[digit])
        return mantissa + " × 10" + superscript
    }

    padding: 0
    Accessible.name: compact + " combinations. Show exact count"
    ToolTip.visible: hovered && !details.visible
    ToolTip.delay: 450
    ToolTip.text: "Show exact number of possible passwords"
    onClicked: details.open()
    HoverHandler { cursorShape: Qt.PointingHandCursor }

    background: Rectangle {
        radius: 5
        color: control.hovered || control.visualFocus ? "#12ffffff" : "transparent"
        border.color: control.visualFocus ? control.palette.brightText : "transparent"
    }
    contentItem: Text {
        textFormat: Text.StyledText
        text: '<font color="' + control.palette.brightText + '">' + control.compact + '</font> combinations'
        color: control.palette.placeholderText
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: 14
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 11
    }

    Popup {
        id: details
        x: control.width - width
        y: control.height + 2
        width: 340
        margins: 4
        padding: 16
        focus: true
        modal: true
        background: Rectangle {
            radius: 10
            border.color: control.palette.midlight
            color: control.palette.button
        }
        contentItem: Column {
            spacing: 9
            Text {
                text: "Possible passwords"
                color: control.palette.text
                font.pixelSize: 16
                font.bold: true
            }
            Text {
                objectName: "exactCombinations"
                width: parent.width
                text: control.grouped
                color: control.palette.brightText
                font.family: Qt.platform.os === "windows" ? "Consolas" : "monospace"
                font.pixelSize: 15
                wrapMode: Text.WordWrap
            }
            Text {
                width: parent.width
                text: "Each password includes at least one character from every selected set."
                color: control.palette.placeholderText
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }
        }
    }
}
