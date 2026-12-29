import QtQuick

Canvas {
    id: ingot
    required property var metal
    implicitWidth: 42
    implicitHeight: 30
    onMetalChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        ctx.scale(width / 100, height / 72)

        function facet(paint, points) {
            ctx.fillStyle = paint
            ctx.beginPath()
            ctx.moveTo(points[0], points[1])
            for (let i = 2; i < points.length; i += 2)
                ctx.lineTo(points[i], points[i+1])
            ctx.closePath()
            ctx.fill()
        }

        function reflection(x1, y1, x2, y2, stops) {
            const gradient = ctx.createLinearGradient(x1, y1, x2, y2)
            for (const [position, color] of stops)
                gradient.addColorStop(position, color)
            return gradient
        }

        function glint(x, y, size, color) {
            const halo = ctx.createRadialGradient(x, y, 0, x, y, size * 1.5)
            halo.addColorStop(0, Qt.alpha(color, 0.65))
            halo.addColorStop(0.5, Qt.alpha(color, 0.15))
            halo.addColorStop(1, Qt.alpha(color, 0))
            ctx.fillStyle = halo
            ctx.fillRect(x - size * 1.5, y - size * 1.5, size * 3, size * 3)
            ctx.save()
            ctx.translate(x, y)
            ctx.scale(size / 10, size / 10)
            facet("#ffffff", [0,-13, 2,-2, 10,0, 2,2, 0,13, -2,2, -10,0, -2,-2])
            ctx.restore()
        }

        const { color: tint, sheen, rim, polished, patina, inlay, cornerGlint } = metal
        const top = metal.top ?? tint
        const dark = metal.shadow ?? Qt.darker(tint, 2.45)
        const shade = Qt.darker(tint, 1.35)
        const topShade = Qt.darker(top, 1.35)
        const light = Qt.tint(sheen, "#66ffffff")
        const edge = Qt.tint(sheen, "#adffffff")
        const bevel = reflection(14, 30, 86, 23, [
            [0, rim], [0.26, "#e5f4ff"], [0.5, rim], [0.75, edge], [1, sheen]
        ])
        const outline = metal.outline ?? reflection(5, 40, 94, 40, [
            [0, rim], [0.36, shade], [0.68, sheen], [1, dark]
        ])

        // A polished face picks up a sharp dark band directly beside the highlight.
        const side = polished ? [
            [0, dark], [0.1, tint], [0.26, sheen], [0.34, "#fffef3"],
            [0.4, top], [0.49, tint], [0.51, dark], [0.76, shade],
            [0.93, rim], [1, dark]
        ] : [
            [0, dark], [0.14, shade], [0.33, tint], [0.38, light],
            [0.47, sheen], [0.74, shade], [1, dark]
        ]
        facet(outline, [2,52, 12,27, 61,5, 88,17, 98,40, 38,69])
        facet(reflection(6,42,38,53, [
            [0, shade], [0.2, tint], [0.34, rim], [0.45, tint], [1, dark]
        ]), [5,51, 14,29, 41,42, 38,66])
        facet(reflection(39,45,91,57, side), [40,42, 86,18, 95,39, 38,66])
        facet("#50000000", [5,47, 38,61, 93,35, 95,39, 38,66, 5,51])
        facet(rim, [38,65, 40,42, 44,40])
        facet(edge, [86,18, 95,39, 90,32])

        // Use the same casting for each tier, varying the finish along the lower edge.
        if (patina) {
            facet(patina, [6,51, 10,43, 13,49, 18,48, 24,58])
            facet(patina, [69,50, 77,42, 82,43, 91,32, 92,39])
            facet("#70000000", [43,52, 61,40, 49,51])
            facet("#57ffffff", [66,38, 84,26, 78,32])
        } else if (polished) {
            facet(bevel, [6,49, 38,61, 94,36, 94,39, 38,65])
            facet(edge, [14,32, 18,34, 27,55])
        }

        // Top plane, beveled rim and recessed diamond stamp.
        facet(bevel, [12,28, 61,6, 88,18, 41,44])
        facet(reflection(22,20,77,32, [
            [0, top], [0.16, polished ? edge : rim], [0.26, top], [0.52, topShade],
            [0.77, light], [0.88, sheen], [1, topShade]
        ]), [17,28, 61,9, 82,18, 41,40])
        facet("#43ffffff", [22,30, 65,10, 70,12, 27,33])
        facet(edge, [36,26, 48,17, 63,24, 50,32])
        facet(dark, [36,25, 48,16, 63,23, 50,30])
        facet(light, [43,24, 49,20, 56,23, 50,26])
        facet("#ffffff", [22,15, 25,23, 34,24, 25,26, 24,34, 21,27, 13,26, 21,23])
        if (cornerGlint)
            glint(86, 17, 11, sheen)
        else if (polished)
            glint(63, 8, 7, edge)

        switch (inlay) {
        case "wings":
            facet(rim, [39,63, 24,43, 9,34, 17,47])
            facet(edge, [39,63, 57,39, 85,25, 68,40])
            facet(sheen, [47,62, 70,44, 91,35, 77,46])
            facet(edge, [23,26, 55,3, 46,17])
            glint(86, 23, 11, sheen)
            break
        case "star":
            facet(edge, [7,49, 39,59, 92,34, 93,38, 39,65])
            facet(dark, [31,24, 48,11, 69,22, 50,34])
            facet(sheen, [31,24, 45,20, 48,11, 54,19, 69,22, 54,26, 50,34, 45,27])
            glint(49, 23, 10, rim)
            glint(91, 36, 7, sheen)
            break
        }
    }
}
