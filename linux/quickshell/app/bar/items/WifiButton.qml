import QtQuick

import qs.config as Config
import qs.ui.primitives as UIPrimitives
import qs.services as Services

UIPrimitives.IconButton {
    id: root

    required property var drawerLayer

    readonly property color enabledTextColor: Config.Theme.wifiAccent
    readonly property color disabledTextColor: Config.Theme.barMuted
    readonly property url enabledIcon: Config.Theme.tablerIcon("wifi-enabled")
    readonly property url disabledIcon: Config.Theme.tablerIcon("wifi-disabled")

    iconSource: Services.Network.wifiEnabled ? enabledIcon : disabledIcon
    textColor: Services.Network.wifiEnabled ? enabledTextColor : disabledTextColor
    hoverTextColor: textColor
    underlineColor: Services.Drawers.isActive(Services.Drawers.wifi) ? Config.Theme.base0D : textColor
    underlineVisible: containsMouse || Services.Drawers.isActive(Services.Drawers.wifi)
    iconSize: Config.Theme.statusIconSize

    onClicked: drawerLayer.toggle(Services.Drawers.wifi, root)
}
