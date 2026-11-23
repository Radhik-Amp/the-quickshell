import qs.config
import qs.components
import QtQuick
import QtQuick.Layouts

StyledText {
    // Muted heading above a group of settings rows.
    Layout.fillWidth: true
    Layout.topMargin: Theme.spaceXs
    color: Theme.textMuted
    font.pixelSize: Theme.fontSize - 3
    font.capitalization: Font.AllUppercase
    font.letterSpacing: 1
}
