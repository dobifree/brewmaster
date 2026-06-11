import { Controller } from "@hotwired/stimulus"

// Envía el formulario automáticamente (con debounce) cuando cambia un input.
// Se usa para la validación min/max en vivo de las cantidades del pedido.
export default class extends Controller {
  static values = { delay: { type: Number, default: 400 } }

  submit() {
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => {
      this.element.requestSubmit()
    }, this.delayValue)
  }
}
