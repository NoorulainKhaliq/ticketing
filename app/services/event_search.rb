class EventSearch
  class Error < StandardError; end

  def initialize(venue_id:, date:, time: nil)
    @venue = Venue.find venue_id
    validate_time!(time)
    @time = time
    validate_date!(date)
    @date = date
  rescue ActiveRecord::RecordNotFound
    raise Error, "Unknown venue_id: #{venue_id}"
  end

  def self.call(venue_id:, date:, time: nil)
    new(venue_id: venue_id, date: date, time: time).call
  end

  def call
    events = Event.includes(performances: :artist)
      .where(venue_id: @venue.id, starts_at: search_window)
    events.map { |e|
      { name: e.name,
        venue: @venue.name,
        start_time: e.starts_at.in_time_zone(venue_timezone).strftime("%A %b %-d, %-I:%M%P"),
        artists: e.performances.map { |p| { role: p.role, name: p.artist.name } }
      }
    }
  end

  private

    def search_window
      return whole_day_range if @time.blank?
      requested_time = venue_timezone.parse("#{@date} #{@time}")
      window_start = [ requested_time - 1.hour, whole_day_range.begin ].max
      window_end = [ requested_time + 1.hour, whole_day_range.end ].min
      window_start..window_end
    end

    def whole_day_range
      venue_timezone.parse(@date).all_day
    end

    def venue_timezone
      Time.find_zone(@venue.time_zone)
    end

    def validate_time!(time)
      return if time.blank?
      fail_with("time", time, "HH:MM (24-hour), like 20:00") unless matches_format?(Time, time, "%H:%M")
    end

    def validate_date!(date)
      raise Error, "Missing date. Use YYYY-MM-DD, like 2027-01-30" if date.blank?
      fail_with("date", date, "YYYY-MM-DD, like 2027-01-30") unless matches_format?(Date, date, "%Y-%m-%d")
    end

    def matches_format?(klass, value, format)
      klass.strptime(value, format).strftime(format) == value
    rescue ArgumentError
      false
    end

    def fail_with(field, value, expected_format)
      raise Error, "Invalid #{field} \"#{value}\". Use #{expected_format}"
    end
end
