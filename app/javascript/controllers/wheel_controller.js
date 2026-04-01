import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["svg"]
  static values = {
    scores: Object,
    spheres: Object,
    animate: { type: Boolean, default: false }
  }

  connect() {
    this.draw()
  }

  scoresValueChanged() {
    this.draw()
  }

  draw() {
    const svg = this.svgTarget
    const cx = 200, cy = 200, maxR = 170
    const sphereKeys = Object.keys(this.spheresValue)
    const n = sphereKeys.length
    const angleStep = (2 * Math.PI) / n

    let html = ""

    // Background circles
    for (let i = 1; i <= 4; i++) {
      const r = (maxR / 4) * i
      html += `<circle cx="${cx}" cy="${cy}" r="${r}" fill="none" stroke="#e7e5e4" stroke-width="1" stroke-dasharray="4,4"/>`
    }

    // Axis lines and labels
    sphereKeys.forEach((key, i) => {
      const angle = angleStep * i - Math.PI / 2
      const x2 = cx + maxR * Math.cos(angle)
      const y2 = cy + maxR * Math.sin(angle)
      html += `<line x1="${cx}" y1="${cy}" x2="${x2}" y2="${y2}" stroke="#e7e5e4" stroke-width="1"/>`

      const labelR = maxR + 20
      const lx = cx + labelR * Math.cos(angle)
      const ly = cy + labelR * Math.sin(angle)
      const sphere = this.spheresValue[key]
      html += `<text x="${lx}" y="${ly}" text-anchor="middle" dominant-baseline="middle" fill="${sphere.accent_color}" font-size="11" font-weight="500">${sphere.name}</text>`
    })

    // Data polygon
    const scores = this.scoresValue
    const points = sphereKeys.map((key, i) => {
      const angle = angleStep * i - Math.PI / 2
      const value = (scores[key] || 0) / 100
      const r = maxR * value
      return `${cx + r * Math.cos(angle)},${cy + r * Math.sin(angle)}`
    }).join(" ")

    if (points) {
      html += `<polygon points="${points}" fill="rgba(217, 119, 6, 0.15)" stroke="#d97706" stroke-width="2.5" stroke-linejoin="round"${this.animateValue ? ' class="wheel-polygon-animate"' : ""}/>`

      // Data points
      sphereKeys.forEach((key, i) => {
        const angle = angleStep * i - Math.PI / 2
        const value = (scores[key] || 0) / 100
        const r = maxR * value
        const px = cx + r * Math.cos(angle)
        const py = cy + r * Math.sin(angle)
        const sphere = this.spheresValue[key]
        html += `<circle cx="${px}" cy="${py}" r="5" fill="${sphere.accent_color}" stroke="white" stroke-width="2">
          <title>${sphere.name}: ${scores[key] || 0}%</title>
        </circle>`
      })
    }

    svg.innerHTML = html
  }
}
