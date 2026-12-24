class Performance < ApplicationRecord
  belongs_to :artist
  belongs_to :event

  validate :artist_must_be_free

  enum :role, { headliner: "headliner", opener: "opener" }, validate: true

  def artist_double_booked?
    artist.events
      .where.not(id: event.id)
      .where("ends_at > ? AND starts_at < ?", event.starts_at, event.ends_at)
      .exists?
  end

  private

    def artist_must_be_free
      return unless artist && event
      errors.add(:base, "Artist is already playing an event at this time elsewhere") if artist_double_booked?
    end
end
