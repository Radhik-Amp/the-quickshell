import qs.config
import qs.services
import QtQuick

// The bar's border, with the bottom edge cut away wherever a tethered panel joins the bar
// (Panels.barGaps, in screen x)
Item {
    id: root

    readonly property var segments: {
        const w = width
        const r = Theme.radius
        const gaps = Object.values(Panels.barGaps)
            .map(g => [Math.max(r, Math.round(g[0] - Theme.padding)), Math.min(w - r, Math.round(g[1] - Theme.padding))])
            .filter(g => g[1] > g[0])
            .sort((a, b) => a[0] - b[0])

        const segs = []
        let x = 0
        for (const [a, b] of gaps) {
            if (a > x) segs.push({ x: x, width: a - x, bottom: true })
            const start = Math.max(a, x)
            if (b > start) segs.push({ x: start, width: b - start, bottom: false })
            x = Math.max(x, b)
        }
        if (w > x) segs.push({ x: x, width: w - x, bottom: true })
        return segs
    }

    Repeater {
        model: root.segments

        Item {
            id: slice
            required property var modelData

            x: modelData.x
            width: modelData.width
            height: root.height - (modelData.bottom ? 0 : Theme.borderWidth)
            clip: true

            Rectangle {
                x: -slice.x
                width: root.width
                height: root.height
                color: "transparent"
                radius: Theme.radius
                border.width: Theme.borderWidth
                border.color: Theme.borderColor
            }
        }
    }
}
