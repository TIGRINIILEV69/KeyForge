import QtQuick

// A short burst above the whole window, with the button as the emitter.
Canvas {
    id: sparks
    property var particles: []
    property real elapsed: 0
    property point origin

    function strike(button) {
        origin = button.mapToItem(sparks, button.width / 2, button.height / 2)
        const next = []
        for (let i = 0; i < 66; ++i) {
            const angle = Math.PI * (Math.random() * 1.24 - 0.12)
            const speed = 120 + Math.random() * 480
            next.push({
                x: origin.x + (Math.random() - 0.5) * button.width * 0.85,
                y: origin.y + (Math.random() - 0.5) * button.height * 0.9,
                vx: Math.cos(angle) * speed,
                vy: -Math.sin(angle) * speed,
                life: 0.21 + Math.random() * 0.57,
                width: 0.75 + Math.random() * 1.8
            })
        }
        particles = next
        animation.restart()
    }

    NumberAnimation on elapsed {
        id: animation
        running: false
        from: 0
        to: 0.8
        duration: 800
        onFinished: sparks.particles = []
    }
    onElapsedChanged: requestPaint()
    onPaint: {
        const c = getContext("2d")
        c.reset()
        if (!particles.length)
            return
        const t = elapsed
        if (t < 0.15) {
            const glow = c.createRadialGradient(origin.x, origin.y, 0, origin.x, origin.y, 140)
            glow.addColorStop(0, "#ffde8c")
            glow.addColorStop(1, "transparent")
            c.fillStyle = glow
            c.globalAlpha = 0.7 * (1 - t / 0.15)
            c.fillRect(origin.x-140, origin.y-140, 280, 280)
        }
        c.lineCap = "round"
        for (const p of particles) {
            const life = 1 - t / p.life
            if (life <= 0)
                continue
            const x = p.x + p.vx * t
            const y = p.y + p.vy * t + 430 * t * t
            const trail = 0.024 * life
            c.beginPath()
            c.moveTo(x - p.vx * trail, y - (p.vy + 860 * t) * trail)
            c.lineTo(x, y)
            c.globalAlpha = 0.22 * life
            c.lineWidth = p.width * 2.4
            c.strokeStyle = "#ff670c"
            c.stroke()
            c.globalAlpha = Math.min(1, life * 2.8)
            c.lineWidth = p.width
            c.strokeStyle = life > 0.7 ? "#fffac7" : life > 0.4 ? "#ffb332" : "#ff6915"
            c.stroke()
        }
    }
}
