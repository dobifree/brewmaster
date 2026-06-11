require "rails_helper"

RSpec.describe User, type: :model do
  describe "factory" do
    it "es válida" do
      expect(build(:user)).to be_valid
    end

    it "la trait :admin produce un admin válido" do
      expect(build(:user, :admin)).to be_valid.and be_admin
    end
  end

  describe "roles" do
    it "por defecto es client" do
      expect(User.new.role).to eq("client")
    end

    it "expone predicados de rol" do
      expect(build(:user, :admin)).to be_admin
      expect(build(:user)).to be_client
    end
  end

  describe "validaciones" do
    it "requiere email" do
      expect(build(:user, email: nil)).not_to be_valid
    end

    it "exige email único" do
      create(:user, email: "dup@example.com")
      expect(build(:user, email: "dup@example.com")).not_to be_valid
    end

    it "limita el largo del nombre" do
      expect(build(:user, name: "a" * 101)).not_to be_valid
    end
  end

  describe "#display_name" do
    it "usa el nombre si existe" do
      expect(build(:user, name: "Ana").display_name).to eq("Ana")
    end

    it "cae al usuario del email si no hay nombre" do
      expect(build(:user, name: nil, email: "lupulo@example.com").display_name).to eq("lupulo")
    end
  end
end
