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

  describe "artist availability" do
    let(:artist) { create(:artist) }
    let(:now) { Time.current }

    # The artist is already booked from 1 to 3 hours from now.
    before do
      booked_event = create(:event, starts_at: now + 1.hour, ends_at: now + 3.hours)
      create(:performance, artist: artist, event: booked_event)
    end

    def build_performance(artist:, starts_at:, ends_at:)
      event = create(:event, starts_at: starts_at, ends_at: ends_at)
      build(:performance, artist: artist, event: event)
    end

    it "is invalid if the artist has two performances at overlapping times" do
      performance = build_performance(artist: artist, starts_at: now + 2.hours, ends_at: now + 4.hours)

      expect(performance).to be_invalid
      expect(performance.errors[:base]).to include("Artist is already playing an event at this time elsewhere")
    end

    it "is valid if the artist's performances don't overlap" do
      performance = build_performance(artist: artist, starts_at: now + 3.hours, ends_at: now + 4.hours)

      expect(performance).to be_valid
    end

    it "is valid if different artists have overlapping performances" do
      performance = build_performance(artist: create(:artist), starts_at: now + 2.hours, ends_at: now + 4.hours)

      expect(performance).to be_valid
    end
  end
end
