import qs.config
import qs.components
import qs.services
import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    spacing: Theme.spaceStat

    PanelAnchor { name: "system"; target: root }

    HoverHandler { cursorShape: Qt.PointingHandCursor }
    TapHandler {
        acceptedButtons: Qt.LeftButton
        onTapped: Panels.toggle("system")
    }

    StatItem { icon: Theme.iconMemory; value: SystemMonitor.memUsage + "%"; widest: "99%" }
    StatItem { icon: Theme.iconTemp; value: SystemMonitor.temp + "°"; widest: "99°"; visible: SystemMonitor.tempSensor !== "" }
    StatItem { icon: Theme.iconCpu; value: SystemMonitor.cpuUsage + "%"; widest: "99%"; valueAlignment: Text.AlignLeft }
}
