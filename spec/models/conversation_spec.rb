require "rails_helper"

RSpec.describe Conversation, type: :model do
  it "tiene factory válida" do
    expect(build(:conversation)).to be_valid
  end

  it "permite modo general sin pedido" do
    expect(build(:conversation, mode: :general, order: nil)).to be_valid
  end

  describe "#title" do
    it "describe una consulta general" do
      expect(build(:conversation, mode: :general).title).to eq("Consulta general")
    end

    it "referencia el pedido en modo order_context" do
      conv = create(:conversation, :order_context)
      expect(conv.title).to start_with("Pedido #")
    end
  end
end
