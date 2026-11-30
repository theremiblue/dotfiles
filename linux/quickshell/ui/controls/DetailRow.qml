import Quickshell
import QtQuick
import QtQuick.Layouts

import qs.config as Config
import qs.ui.primitives as UIPrimitives

MouseArea {
    id: root

    property string name: ""
    property string value: ""
    property string fallbackValue: "Unavailable"
    property int nameWidth: Config.Theme.detailLabelWidth
    property bool copyable: false

    property bool copied: false
    readonly property bool copyEnabled: copyable && value.length > 0 && value !== "--"

    function displayValue() {
        if (value && value.length > 0 && value !== "--") {
            return value;
        }

        return fallbackValue;
    }

    function copy() {
        if (!copyEnabled) {
            return;
        }

        Quickshell.clipboardText = value;
        copied = true;
        copiedTimer.restart();
    }

    Layout.fillWidth: true
    implicitHeight: Math.max(label.implicitHeight, field.implicitHeight) + (copyable ? Config.Theme.padding : 0)
    hoverEnabled: copyable
    cursorShape: copyEnabled ? Qt.PointingHandCursor : Qt.ArrowCursor

    onClicked: root.copy()

    Rectangle {
        anchors.fill: parent
        radius: Config.Theme.radius
        color: root.copyEnabled && root.containsMouse ? Config.Theme.base01 : "transparent"
    }

    RowLayout {
        anchors.fill: parent
        spacing: Config.Theme.spacing * 2

        UIPrimitives.AppText {
            id: label

            Layout.preferredWidth: root.nameWidth

            text: root.name
            color: Config.Theme.barMuted
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignLeft
        }

        UIPrimitives.AppText {
            id: field

            Layout.fillWidth: true

            text: root.displayValue()
            color: root.copied ? Config.Theme.base0B : Config.Theme.barForeground
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignLeft
        }
    }

    Timer {
        id: copiedTimer

        interval: Config.Theme.notificationTimeout / 5

        onTriggered: root.copied = false
    }
}
