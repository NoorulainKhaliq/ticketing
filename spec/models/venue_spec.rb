require 'rails_helper'

RSpec.describe Venue, type: :model do
  describe "validations" do
    it "is invalid without a name" do
      venue = build(:venue, name: nil)
      expect(venue).to be_invalid
    end

    it "is invalid without a city" do
      venue = build(:venue, city: nil)
      expect(venue).to be_invalid
    end

    it "is invalid without a state" do
      venue = build(:venue, state: nil)
      expect(venue).to be_invalid
    end

    it "is valid without an address" do
      venue = build(:venue, address: nil)
      expect(venue).to be_valid
    end

    it "is valid without a zip_code" do
      venue = build(:venue, zip_code: nil)
      expect(venue).to be_valid
    end

    it "is invalid with an unrecognized time zone" do
      venue = build(:venue, time_zone: "banana")
      expect(venue).to be_invalid
    end
  end
end
