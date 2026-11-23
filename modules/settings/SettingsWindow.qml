pragma ComponentBehavior: Bound

import qs.config
import qs.components
import qs.services
import Quickshell
import QtQuick
import QtQuick.Layouts

// Settings window: sidebar of pages on the left, the selected page on the right. Opened from
// the control center's chevrons or `qs ipc call settings open <page>`; created only while open.
//
// To add a page: write a <Name>Page.qml here whose root has `property bool active` (true while
// the page is on screen) and add an entry to `pages`.
LazyLoader {
    id: loader

    readonly property var pages: [
        { id: "network", label: "Network", icon: Theme.iconWifiStrength[4], source: "NetworkPage.qml" },
        { id: "bluetooth", label: "Bluetooth", icon: Theme.iconBluetooth, source: "BluetoothPage.qml" },
        { id: "audio", label: "Audio", icon: Theme.iconSpeaker, source: "AudioPage.qml" }
    ]
    readonly property int pageIndex: Math.max(0, pages.findIndex(p => p.id === SettingsState.page))

    active: SettingsState.shown

    FloatingWindow {
        id: window

        title: "Settings"
        implicitWidth: 780
        implicitHeight: 560
        minimumSize: Qt.size(560, 400)
        color: Theme.background

        onClosed: SettingsState.close()

        Item {
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: SettingsState.close()

            RowLayout {
                anchors.fill: parent
                spacing: 0

                // Sidebar
                Rectangle {
                    Layout.fillHeight: true
                    Layout.preferredWidth: 200
                    color: Qt.rgba(1, 1, 1, 0.03)

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: Theme.padding
                        spacing: Theme.spaceXs

                        StyledText {
                            Layout.bottomMargin: Theme.spaceSm
                            Layout.leftMargin: Theme.spaceXs
                            text: "Settings"
                            font.bold: true
                            font.pixelSize: Theme.fontSize + 4
                        }

                        Repeater {
                            model: loader.pages

                            Rectangle {
                                id: navItem
                                required property var modelData
                                required property int index
                                readonly property bool current: index === loader.pageIndex

                                Layout.fillWidth: true
                                implicitHeight: 36
                                radius: Theme.radius
                                color: current ? Theme.tagActive
                                     : navHover.hovered ? Theme.tagHover
                                     : "transparent"
                                border.width: current ? Theme.borderWidth : 0
                                border.color: Theme.tagBorderActive

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: Theme.spaceSm
                                    anchors.rightMargin: Theme.spaceSm
                                    spacing: Theme.spaceSm

                                    GlyphText {
                                        Layout.preferredWidth: Theme.fontSize + 6
                                        text: navItem.modelData.icon
                                        font.pixelSize: Theme.fontSize + 2
                                        color: navItem.current ? Theme.text : Theme.textMuted
                                    }
                                    StyledText {
                                        Layout.fillWidth: true
                                        text: navItem.modelData.label
                                        color: navItem.current ? Theme.text : Theme.textMuted
                                        elide: Text.ElideRight
                                    }
                                }

                                HoverHandler {
                                    id: navHover
                                    cursorShape: navItem.current ? Qt.ArrowCursor : Qt.PointingHandCursor
                                }
                                TapHandler {
                                    onTapped: SettingsState.page = navItem.modelData.id
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }
                    }

                    Rectangle {
                        anchors.right: parent.right
                        width: 1
                        height: parent.height
                        color: Theme.borderColorMuted
                    }
                }

                // Page
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.margins: Theme.padding * 2
                    spacing: Theme.padding

                    StyledText {
                        text: loader.pages[loader.pageIndex].label
                        font.bold: true
                        font.pixelSize: Theme.fontSize + 6
                    }

                    StackLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        currentIndex: loader.pageIndex

                        Repeater {
                            model: loader.pages

                            Loader {
                                id: page
                                required property var modelData
                                required property int index
                                source: modelData.source

                                Binding {
                                    target: page.item
                                    property: "active"
                                    value: page.index === loader.pageIndex
                                    when: page.status === Loader.Ready
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
