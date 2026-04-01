import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container", "entry"]

  add() {
    const lastEntry = this.entryTargets[this.entryTargets.length - 1]
    const newEntry = lastEntry.cloneNode(true)
    const index = Date.now()

    newEntry.querySelectorAll("input, select, textarea").forEach(input => {
      input.value = ""
      input.name = input.name.replace(/\[\d+\]/, `[${index}]`)
      input.id = input.id.replace(/_\d+_/, `_${index}_`)
    })
    newEntry.querySelectorAll("label").forEach(label => {
      const forAttr = label.getAttribute("for")
      if (forAttr) {
        label.setAttribute("for", forAttr.replace(/_\d+_/, `_${index}_`))
      }
    })

    this.containerTarget.appendChild(newEntry)
  }

  remove(event) {
    if (this.entryTargets.length > 1) {
      event.target.closest("[data-entries-form-target='entry']").remove()
    }
  }
}
