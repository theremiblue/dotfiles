pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Singleton {
    id: root

    property alias enabled: props.enabled

    function toggle() {
        props.enabled = !props.enabled;
    }

    PersistentProperties {
        id: props

        property bool enabled: false

        reloadableId: "idleInhibitor"
    }

    IdleInhibitor {
        enabled: props.enabled

        window: PanelWindow {
            implicitWidth: 0
            implicitHeight: 0
            color: "transparent"
            mask: Region {}
        }
    }
}
