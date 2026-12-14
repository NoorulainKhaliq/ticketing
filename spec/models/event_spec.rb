require 'rails_helper'

RSpec.describe Event, type: :model do
  describe "validations" do
    it "is valid with a name, venue, start and end" do
      event = build(:event)
      expect(event).to be_valid
    end

    it "is invalid without a name" do
      event = build(:event, name: nil)
      expect(event).to be_invalid
    end

    it "is invalid if starts_at is after ends_at" do
      event = build(:event, starts_at: 1.day.ago, ends_at: 2.days.ago)
      expect(event).to be_invalid
    end

    it "is invalid without starts_at" do
      event = build(:event, starts_at: nil, ends_at: 1.day.from_now)
      expect(event).to be_invalid
    end

    it "is invalid without ends_at" do
      event = build(:event, starts_at: 1.day.from_now, ends_at: nil)
      expect(event).to be_invalid
    end
  end

  describe "overlapping events" do
    let!(:jazzy_night) { create(:event) }

    it "is invalid during another event at the same venue" do
      garden_night = build(:event, venue: jazzy_night.venue, starts_at: jazzy_night.starts_at + 1.hour, ends_at: jazzy_night.ends_at - 1.hour)
      garden_night.validate
      expect(garden_night.errors[:base]).to include("Venue is already booked at that time.")
    end

    it "is valid right after another event at the same venue" do
      garden_night = build(:event, venue: jazzy_night.venue, starts_at: jazzy_night.ends_at)
      expect(garden_night).to be_valid
    end

    it "is valid at the same time at a different venue" do
      citi_field = create(:venue, name: "Citi Field")
      citi_show = build(:event, venue: citi_field, starts_at: jazzy_night.starts_at, ends_at: jazzy_night.ends_at)

      expect(citi_show).to be_valid
    end

    it "is valid when renamed without changing its times" do
      jazzy_night.name = "pop_night"
      expect(jazzy_night).to be_valid
    end

    it "is invalid when it covers another event at the same venue" do
      garden_night = build(:event, venue: jazzy_night.venue, starts_at: jazzy_night.starts_at - 1.hour, ends_at: jazzy_night.ends_at + 1.hour)
      expect(garden_night).to be_invalid
      expect(garden_night.errors[:base]).to include("Venue is already booked at that time.")
    end
  end
end
