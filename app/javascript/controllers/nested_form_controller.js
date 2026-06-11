import { Controller } from "@hotwired/stimulus"

// Agrega/quita filas de un formulario anidado (cocoon-style).
// Uso: un <template data-nested-form-target="template"> con la fila a clonar
// (índice placeholder NEW_RECORD), un contenedor data-nested-form-target="rows",
// y botones con data-action "nested-form#add" / "nested-form#remove".
export default class extends Controller {
  static targets = ["template", "rows"]

  add(event) {
    event.preventDefault()
    const html = this.templateTarget.innerHTML.replace(/NEW_RECORD/g, Date.now().toString())
    this.rowsTarget.insertAdjacentHTML("beforeend", html)
  }

  remove(event) {
    event.preventDefault()
    const row = event.target.closest("[data-nested-form-row]")
    if (!row) return

    const destroyField = row.querySelector("input[name*='_destroy']")
    if (destroyField) {
      destroyField.value = "1"
      row.classList.add("hidden")
    } else {
      row.remove()
    }
  }
}
