import Quickshell
import QtQuick
import QtQuick.Layouts

import qs.config as Config
import qs.services as Services
import qs.ui.controls as Controls
import qs.ui.primitives as UIPrimitives

UIPrimitives.Drawer {
    id: root

    function hideAndRun(command) {
        root.dismiss();
        Quickshell.execDetached(command);
    }

    function logout() {
        root.dismiss();
        Services.Niri.logout();
    }

    drawerType: Services.Drawers.power
    drawerSize: UIPrimitives.Drawer.Size.Small
    drawerPosition: UIPrimitives.Drawer.Position.ScreenCenter
    backgroundColor: Config.Theme.base00
    borderColor: Config.Theme.barBorder

    RowLayout {
        anchors.fill: parent
        spacing: Config.Theme.spacing

        Controls.ActionTile {
            Layout.fillWidth: true

            iconSource: Config.Theme.tablerIcon("sleep")
            label: "Sleep"
            accentColor: Config.Theme.base0D

            onTriggered: root.hideAndRun(["systemctl", "suspend"])
        }

        Controls.ActionTile {
            Layout.fillWidth: true

            iconSource: Config.Theme.tablerIcon("logout")
            label: "Logout"
            accentColor: Config.Theme.base0A

            onTriggered: root.logout()
        }

        Controls.ActionTile {
            Layout.fillWidth: true

            iconSource: Config.Theme.tablerIcon("reboot")
            label: "Reboot"
            accentColor: Config.Theme.base09

            onTriggered: root.hideAndRun(["systemctl", "reboot"])
        }

        Controls.ActionTile {
            Layout.fillWidth: true

            iconSource: Config.Theme.tablerIcon("power")
            label: "Turn Off"
            accentColor: Config.Theme.base08

            onTriggered: root.hideAndRun(["systemctl", "poweroff"])
        }
    }
}
