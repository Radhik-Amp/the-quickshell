import qs.config
import qs.components
import qs.services
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: root

    screen: Quickshell.screens.find(s => s.name === Mango.monitor) ?? null
    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: Theme.padding
        left: Theme.padding
        right: Theme.padding
    }
    implicitHeight: Theme.barHeight
    color: "transparent"

    IdleInhibitor {
        window: root
        enabled: Idle.caffeine
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.background
        radius: Theme.radius

        BarOutline {
            anchors.fill: parent
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Theme.barInset
            anchors.rightMargin: Theme.barInset
            spacing: Theme.spaceMd

            BarSection {
                spacing: Theme.spaceSm

                IconButton {
                    id: wallpaperButton
                    text: Theme.iconWallpaper
                    onClicked: Panels.toggle("wallpaper")

                    PanelAnchor { name: "wallpaper"; target: wallpaperButton }
                }
                Tags {}
                WeatherStat {}
            }

            Clock {}

            BarSection {
                alignRight: true
                edgeMargin: Theme.spaceXs
                spacing: Theme.spaceMd

                Media {}
                RowLayout {
                    spacing: Theme.spaceStat

                    Volume {}
                    SystemStats {}
                }
            }
        }
    }
}
