require 'rails_helper'

RSpec.describe Performance, type: :model do
  describe "validations" do
    it "is valid with an artist, event, and role" do
      performance = build(:performance)
      expect(performance).to be_valid
    end

    it "is invalid without a role" do
      performance = build(:performance, role: nil)
      expect(performance).to be_invalid
    end

    it "is invalid without an artist" do
      performance = build(:performance, artist: nil)
      expect(performance).to be_invalid
    end

    it "is invalid without an event" do
      performance = build(:performance, event: nil)
      expect(performance).to be_invalid
    end

    it "is invalid if role is other than headliner or opener" do
      performance = build(:performance, role: "banana")
      expect(performance).to be_invalid
    end
  end
end
