import qs.config
import qs.components
import qs.services
import QtQuick

StatItem {
    id: root

    visible: Weather.ready
    icon: Weather.icon
    iconWidest: [Theme.iconWeatherClear, Theme.iconWeatherClearNight, Theme.iconWeatherPartlyCloudy,
                 Theme.iconWeatherPartlyCloudyNight, Theme.iconWeatherCloudy, Theme.iconWeatherFog,
                 Theme.iconWeatherRain, Theme.iconWeatherPouring, Theme.iconWeatherSleet,
                 Theme.iconWeatherSnow, Theme.iconWeatherThunder]
    value: Math.round(Weather.temperature) + "°"
    widest: "-99°"
    valueAlignment: Text.AlignLeft

    PanelAnchor { name: "weather"; target: root }

    HoverHandler { cursorShape: Qt.PointingHandCursor }
    TapHandler {
        acceptedButtons: Qt.LeftButton
        onTapped: Panels.toggle("weather")
    }
}
