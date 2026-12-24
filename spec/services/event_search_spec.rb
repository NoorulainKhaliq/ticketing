require "rails_helper"

RSpec.describe EventSearch do
  let(:new_york) { create(:venue, name: "MetLife Stadium", time_zone: "America/New_York") }
  let(:los_angeles) { create(:venue, name: "Hollywood Bowl", city: "Los Angeles", state: "California", time_zone: "America/Los_Angeles") }

  # Creates an event at a local time in the venue's own time zone.
  def event_at(venue, local_time, name: "Show at #{local_time}")
    create(:event, venue: venue, name: name, starts_at: Time.find_zone(venue.time_zone).parse(local_time))
  end

  def search(venue_id:, date:, time: nil)
    described_class.call(venue_id: venue_id, date: date, time: time)
  end

  def names(results)
    results.map { |result| result[:name] }
  end

  describe "results" do
    it "returns the event's name, venue, local start time and artists with their roles" do
      event = event_at(new_york, "2027-01-30 15:00", name: "Skyline Rock Fest")
      create(:performance, event: event, artist: create(:artist, name: "Glass Elevator"), role: "headliner")
      create(:performance, event: event, artist: create(:artist, name: "June Arcade"), role: "opener")

      results = search(venue_id: new_york.id, date: "2027-01-30")

      expect(results.size).to eq(1)
      expect(results.first).to include(name: "Skyline Rock Fest", venue: "MetLife Stadium", start_time: "Saturday Jan 30, 3:00pm")
      expect(results.first[:artists]).to contain_exactly(
        { role: "headliner", name: "Glass Elevator" },
        { role: "opener", name: "June Arcade" }
      )
    end

    it "returns an empty list when nothing is on that day" do
      event_at(new_york, "2027-01-31 15:00")

      expect(search(venue_id: new_york.id, date: "2027-01-30")).to eq([])
    end

    it "only returns events at the requested venue" do
      event_at(new_york, "2027-01-30 15:00", name: "New York show")
      event_at(los_angeles, "2027-01-30 15:00", name: "Los Angeles show")

      expect(names(search(venue_id: new_york.id, date: "2027-01-30"))).to eq([ "New York show" ])
    end
  end

  describe "the venue's local day" do
    it "finds an 11:30pm show on its local date, not the next day (it is stored as the next day in UTC)" do
      event_at(new_york, "2027-01-30 23:30", name: "Late show")

      expect(names(search(venue_id: new_york.id, date: "2027-01-30"))).to eq([ "Late show" ])
      expect(search(venue_id: new_york.id, date: "2027-01-31")).to eq([])
    end

    it "searches a Los Angeles venue on Los Angeles's day, not New York's" do
      # 10pm in Los Angeles is already 1am the next day in New York.
      event_at(los_angeles, "2027-01-30 22:00", name: "LA late show")

      results = search(venue_id: los_angeles.id, date: "2027-01-30")

      expect(names(results)).to eq([ "LA late show" ])
      expect(results.first[:start_time]).to eq("Saturday Jan 30, 10:00pm")
    end
  end

  describe "with a time" do
    before do
      event_at(new_york, "2027-01-30 14:00", name: "Afternoon show")
      event_at(new_york, "2027-01-30 20:00", name: "Evening show")
    end

    it "only returns events within an hour of the requested time" do
      expect(names(search(venue_id: new_york.id, date: "2027-01-30", time: "20:30"))).to eq([ "Evening show" ])
    end

    it "includes an event exactly one hour before or after the requested time" do
      expect(names(search(venue_id: new_york.id, date: "2027-01-30", time: "19:00"))).to eq([ "Evening show" ])
      expect(names(search(venue_id: new_york.id, date: "2027-01-30", time: "21:00"))).to eq([ "Evening show" ])
    end

    it "returns nothing when no event starts within an hour" do
      expect(search(venue_id: new_york.id, date: "2027-01-30", time: "17:00")).to eq([])
    end

    it "searches the whole day when the time is blank" do
      expect(names(search(venue_id: new_york.id, date: "2027-01-30", time: "")))
        .to contain_exactly("Afternoon show", "Evening show")
    end
  end

  it "does not cross midnight into the next day" do
    event_at(new_york, "2027-01-31 00:15", name: "Just after midnight")

    expect(search(venue_id: new_york.id, date: "2027-01-30", time: "23:30")).to eq([])
  end

  describe "errors" do
    it "raises for an unknown venue" do
      expect { search(venue_id: 999_999, date: "2027-01-30") }
        .to raise_error(EventSearch::Error, "Unknown venue_id: 999999")
    end

    [ nil, "" ].each do |date|
      it "raises for a missing date (#{date.inspect})" do
        expect { search(venue_id: new_york.id, date: date) }
          .to raise_error(EventSearch::Error, "Missing date. Use YYYY-MM-DD, like 2027-01-30")
      end
    end

    [ "next friday", "hello", "2027-13-45", "2027-1-30", "2027-01-30abc" ].each do |date|
      it "raises for an invalid date (#{date.inspect})" do
        expect { search(venue_id: new_york.id, date: date) }
          .to raise_error(EventSearch::Error, "Invalid date \"#{date}\". Use YYYY-MM-DD, like 2027-01-30")
      end
    end

    [ "25:00", "9:05", "14:00M", "8pm" ].each do |time|
      it "raises for an invalid time (#{time.inspect})" do
        expect { search(venue_id: new_york.id, date: "2027-01-30", time: time) }
          .to raise_error(EventSearch::Error, "Invalid time \"#{time}\". Use HH:MM (24-hour), like 20:00")
      end
    end
  end
end
