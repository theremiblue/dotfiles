import QtQuick

import qs.config as Config
import qs.ui.primitives as UIPrimitives
import qs.services as Services

UIPrimitives.IconButton {
    id: root

    readonly property color enabledTextColor: Config.Theme.base09
    readonly property color disabledTextColor: Config.Theme.barMuted
    readonly property url enabledIcon: Config.Theme.tablerIcon("idle-enabled")
    readonly property url disabledIcon: Config.Theme.tablerIcon("idle-disabled")

    iconSource: Services.IdleInhibitor.enabled ? enabledIcon : disabledIcon
    textColor: Services.IdleInhibitor.enabled ? enabledTextColor : disabledTextColor
    hoverTextColor: textColor
    underlineColor: textColor
    iconSize: Config.Theme.statusIconSize

    onClicked: Services.IdleInhibitor.toggle()
}
