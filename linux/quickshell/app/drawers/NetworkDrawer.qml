import QtQuick
import QtQuick.Layouts

import qs.config as Config
import qs.services as Services
import qs.ui.controls as Controls
import qs.ui.primitives as UIPrimitives

UIPrimitives.Drawer {
    id: root

    function statusText() {
        if (!Services.Network.ethernetConnected) {
            return "Disconnected";
        }

        const state = Services.Network.ethernetState;
        return state && state.length > 0 && state !== "--" ? state : "Unavailable";
    }

    function linkText() {
        const parts = [];

        if (Services.Network.ethernetSpeed && Services.Network.ethernetSpeed.length > 0) {
            parts.push(Services.Network.ethernetSpeed);
        }

        if (Services.Network.ethernetMtu && Services.Network.ethernetMtu.length > 0) {
            parts.push("MTU " + Services.Network.ethernetMtu);
        }

        return parts.join(" / ");
    }

    drawerType: Services.Drawers.network
    drawerSize: UIPrimitives.Drawer.Size.Small
    drawerPosition: UIPrimitives.Drawer.Position.AnchorCenter
    borderColor: Config.Theme.barBorder

    onDrawerActivated: Services.Network.refresh()

    ColumnLayout {
        anchors.fill: parent
        spacing: Config.Theme.spacing * 2

        RowLayout {
            Layout.fillWidth: true
            spacing: Config.Theme.spacing * 2

            UIPrimitives.Icon {
                Layout.preferredWidth: Config.Theme.drawerIconSize
                Layout.preferredHeight: Config.Theme.drawerIconSize

                source: Services.Network.ethernetConnected ? Config.Theme.tablerIcon("network-popout-connected") : Config.Theme.tablerIcon("network-popout-disconnected")
                implicitSize: Config.Theme.drawerIconSize
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                UIPrimitives.AppText {
                    Layout.fillWidth: true

                    text: "Cable"
                    color: Config.Theme.base06
                    font.pixelSize: Config.Theme.fontSize + 2
                    horizontalAlignment: Text.AlignLeft
                }

                UIPrimitives.AppText {
                    Layout.fillWidth: true

                    text: root.statusText()
                    color: Services.Network.ethernetConnected ? Config.Theme.base0B : Config.Theme.barMuted
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                }
            }

        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1

            color: Config.Theme.barBorder
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Config.Theme.spacing

            Controls.DetailRow {
                name: "Interface"
                value: Services.Network.ethernetInterface
            }

            Controls.DetailRow {
                name: "Profile"
                value: Services.Network.ethernetConnection
            }

            Controls.DetailRow {
                name: "IPv4"
                value: Services.Network.ethernetAddress
                copyable: true
            }

            Controls.DetailRow {
                name: "Gateway"
                value: Services.Network.ethernetGateway
                copyable: true
            }

            Controls.DetailRow {
                name: "DNS"
                value: Services.Network.ethernetDns
                copyable: true
            }

            Controls.DetailRow {
                name: "Link"
                value: root.linkText()
            }

            Controls.DetailRow {
                name: "MAC"
                value: Services.Network.ethernetMac
                copyable: true
            }
        }
    }
}
