# Real US venues with invented shows. Safe to run more than once: existing
# venues and events are left alone.
#
# Show dates are counted from the day you seed. To refresh them, run
# bin/rails db:seed:replant (it deletes everything first).

venues = [
  { name: "Madison Square Garden", address: "4 Pennsylvania Plaza", city: "New York", state: "NY", zip_code: "10001", time_zone: "America/New_York" },
  { name: "MetLife Stadium", address: "1 MetLife Stadium Drive", city: "East Rutherford", state: "NJ", zip_code: "07073", time_zone: "America/New_York" },
  { name: "Citi Field", address: "41 Seaver Way", city: "Queens", state: "NY", zip_code: "11368", time_zone: "America/New_York" },
  { name: "Barclays Center", address: "620 Atlantic Avenue", city: "Brooklyn", state: "NY", zip_code: "11217", time_zone: "America/New_York" },
  { name: "TD Garden", address: "100 Legends Way", city: "Boston", state: "MA", zip_code: "02114", time_zone: "America/New_York" },
  { name: "United Center", address: "1901 West Madison Street", city: "Chicago", state: "IL", zip_code: "60612", time_zone: "America/Chicago" },
  { name: "Bridgestone Arena", address: "501 Broadway", city: "Nashville", state: "TN", zip_code: "37203", time_zone: "America/Chicago" },
  { name: "AT&T Stadium", address: "1 AT&T Way", city: "Arlington", state: "TX", zip_code: "76011", time_zone: "America/Chicago" },
  { name: "Ball Arena", address: "1000 Chopper Circle", city: "Denver", state: "CO", zip_code: "80204", time_zone: "America/Denver" },
  { name: "State Farm Stadium", address: "1 Cardinals Drive", city: "Glendale", state: "AZ", zip_code: "85305", time_zone: "America/Phoenix" },
  { name: "SoFi Stadium", address: "1001 South Stadium Drive", city: "Inglewood", state: "CA", zip_code: "90301", time_zone: "America/Los_Angeles" },
  { name: "Crypto.com Arena", address: "1111 South Figueroa Street", city: "Los Angeles", state: "CA", zip_code: "90015", time_zone: "America/Los_Angeles" },
  { name: "Hollywood Bowl", address: "2301 North Highland Avenue", city: "Los Angeles", state: "CA", zip_code: "90068", time_zone: "America/Los_Angeles" },
  { name: "Chase Center", address: "1 Warriors Way", city: "San Francisco", state: "CA", zip_code: "94158", time_zone: "America/Los_Angeles" },
  { name: "Climate Pledge Arena", address: "334 1st Avenue North", city: "Seattle", state: "WA", zip_code: "98109", time_zone: "America/Los_Angeles" }
]

# Venue name => [ show name, days from today, local start time, length in hours ]
shows_by_venue = {
  "Madison Square Garden" => [
    [ "Neon Harbor: Low Tide Tour", 3, "20:00", 3 ],
    [ "Winter Jazz Matinee", 20, "14:00", 2 ],
    [ "Winter Jazz Evening", 20, "20:00", 3 ],
    [ "Paper Lantern Club", 41, "19:30", 3 ]
  ],
  "MetLife Stadium" => [
    [ "Giants of Brass", 5, "19:00", 4 ],
    [ "Velvet Comet Live", 26, "20:00", 3 ],
    [ "Skyline Rock Fest", 48, "15:00", 8 ]
  ],
  "Citi Field" => [
    [ "Seven Train Sessions", 5, "20:00", 3 ],
    [ "Queens Block Party", 33, "18:00", 4 ]
  ],
  "Barclays Center" => [
    [ "Midnight Bodega", 10, "23:00", 3 ],
    [ "Flatbush Soul Revue", 29, "20:00", 3 ],
    [ "Glass Elevator Tour", 52, "19:30", 3 ]
  ],
  "TD Garden" => [
    [ "Harbor Lights Folk Night", 8, "19:00", 3 ],
    [ "Neon Harbor: Low Tide Tour", 14, "20:00", 3 ],
    [ "The Quiet Riots of Spring", 45, "20:00", 2 ]
  ],
  "United Center" => [
    [ "Lakeshore Blues Summit", 4, "19:00", 4 ],
    [ "Velvet Comet Live", 18, "20:00", 3 ],
    [ "Windy City Synth Night", 37, "21:00", 3 ]
  ],
  "Bridgestone Arena" => [
    [ "Broadway Boots Jamboree", 6, "19:00", 4 ],
    [ "Steel & Honey", 24, "19:30", 3 ],
    [ "Songwriters in the Round", 50, "20:00", 2 ]
  ],
  "AT&T Stadium" => [
    [ "Lone Star Homecoming", 12, "18:30", 5 ],
    [ "Skyline Rock Fest", 34, "15:00", 8 ]
  ],
  "Ball Arena" => [
    [ "Mile High Strings", 9, "19:00", 3 ],
    [ "Neon Harbor: Low Tide Tour", 30, "20:00", 3 ]
  ],
  "State Farm Stadium" => [
    [ "Desert Bloom Festival", 16, "16:00", 7 ],
    [ "Velvet Comet Live", 39, "19:30", 3 ]
  ],
  "SoFi Stadium" => [
    [ "Pacific Standard", 5, "20:00", 3 ],
    [ "Giants of Brass", 22, "19:00", 4 ],
    [ "Glass Elevator Tour", 44, "20:00", 3 ]
  ],
  "Crypto.com Arena" => [
    [ "Figueroa Funk All-Stars", 7, "20:00", 3 ],
    [ "Paper Lantern Club", 28, "19:30", 3 ]
  ],
  "Hollywood Bowl" => [
    [ "Strings Under the Stars", 11, "19:00", 2 ],
    [ "Film Scores by Candlelight", 35, "19:00", 3 ]
  ],
  "Chase Center" => [
    [ "Fog City Electronica", 13, "22:30", 4 ],
    [ "Neon Harbor: Low Tide Tour", 36, "20:00", 3 ],
    [ "Bay Bridge Gospel Choir", 54, "17:00", 2 ]
  ],
  "Climate Pledge Arena" => [
    [ "Rainy Day Records Showcase", 15, "19:00", 3 ],
    [ "Glass Elevator Tour", 38, "19:30", 3 ],
    [ "Evergreen Indie Night", 55, "20:00", 3 ]
  ]
}

# Show name => { artist name => role }. Every event with that name gets this lineup.
lineups = {
  "Neon Harbor: Low Tide Tour" => { "Neon Harbor" => "headliner", "Saltwater Static" => "opener" },
  "Velvet Comet Live" => { "Velvet Comet" => "headliner", "June Arcade" => "opener", "Saltwater Static" => "opener" },
  "Glass Elevator Tour" => { "Glass Elevator" => "headliner", "Morning Ferry" => "opener" },
  "Giants of Brass" => { "Giants of Brass" => "headliner", "Low Orbit Horns" => "opener", "Cass Delgado" => "opener" },
  "Skyline Rock Fest" => { "Glass Elevator" => "headliner", "Velvet Comet" => "headliner", "June Arcade" => "opener" },
  "Winter Jazz Matinee" => { "Ruth Okafor Quartet" => "headliner" },
  "Winter Jazz Evening" => { "Ruth Okafor Quartet" => "headliner", "Cass Delgado" => "opener" },
  "Paper Lantern Club" => { "Paper Lantern Club" => "headliner", "Morning Ferry" => "opener" }
}

ActiveRecord::Base.transaction do
  venues.each do |attributes|
    Venue.find_or_create_by!(name: attributes[:name]) { |venue| venue.assign_attributes(attributes) }
  end

  shows_by_venue.each do |venue_name, shows|
    venue = Venue.find_by!(name: venue_name)

    shows.each do |name, days_from_today, start_time, hours|
      venue.events.find_or_create_by!(name: name) do |event|
        event.starts_at = "#{Date.current + days_from_today} #{start_time}".in_time_zone(venue.time_zone)
        event.ends_at = event.starts_at + hours.hours
      end
    end
  end

  lineups.each do |event_name, lineup|
    Event.where(name: event_name).find_each do |event|
      lineup.each do |artist_name, role|
        artist = Artist.find_or_create_by!(name: artist_name)
        Performance.find_or_create_by!(artist: artist, event: event) { |performance| performance.role = role }
      end
    end
  end
end
