require 'rails_helper'

RSpec.describe Artist, type: :model do
  describe "validations" do
    it "is valid with a name" do
      artist = build(:artist)
      expect(artist).to be_valid
    end

    it "is invalid without a name" do
      artist = build(:artist, name: nil)
      expect(artist).to be_invalid
      expect(artist.errors[:name]).to include("can't be blank")
    end

    it "is invalid if the name is taken, ignoring case" do
      create(:artist, name: "Neon Harbor")
      artist = build(:artist, name: "NEON HARBOR")
      expect(artist).to be_invalid
      expect(artist.errors[:name]).to include("has already been taken")
    end
  end

  describe "associations" do
    it "destroys its performances when destroyed" do
      performance = create(:performance)
      performance.artist.destroy
      expect(Performance.exists?(performance.id)).to be false
    end
  end
end
