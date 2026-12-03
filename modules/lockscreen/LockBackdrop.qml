import QtQuick
import QtQuick.Effects

// Blurred, dimmed wallpaper behind the lock and login card. Stays black when
// `source` is empty or fails to load.
Item {
    id: root

    property url source

    Image {
        id: wallpaper
        anchors.fill: parent
        source: root.source
        fillMode: Image.PreserveAspectCrop
        smooth: true
        asynchronous: false
        cache: true

        sourceSize.width: root.width
        sourceSize.height: root.height

        visible: false
    }

    MultiEffect {
        anchors.fill: wallpaper
        source: wallpaper
        blurEnabled: true
        blur: 0.8
        blurMax: 32

        visible: wallpaper.status === Image.Ready
    }

    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.65
    }
}
