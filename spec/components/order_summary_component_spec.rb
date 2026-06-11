require "rails_helper"

RSpec.describe OrderSummaryComponent, type: :component do
  it "muestra el botón de envío cuando el pedido es enviable" do
    order = create(:order)
    create(:order_ingredient, order: order, ingredient: create(:ingredient), quantity: 1000)

    render_inline(described_class.new(order: order.reload))

    expect(page).to have_text("Resumen del pedido")
    expect(page).to have_button("Enviar pedido")
  end

  it "pide agregar ingredientes cuando el pedido está vacío" do
    render_inline(described_class.new(order: create(:order)))

    expect(page).to have_text("Agrega al menos un ingrediente")
    expect(page).not_to have_button("Enviar pedido")
  end

  it "muestra el estado cuando ya no es borrador" do
    render_inline(described_class.new(order: create(:order, :submitted)))
    expect(page).to have_text("Pedido")
  end
end
