class Event < ApplicationRecord
  belongs_to :venue
  has_many :performances, dependent: :destroy
  has_many :artists, through: :performances

  validate :venue_must_be_free
  validates :name, :starts_at, :ends_at, presence: true
  validates :starts_at, comparison: { less_than: :ends_at, message: "must be before the end time" }

  def has_overlapping_event?
    Event.where(venue_id: venue_id)
      .where.not(id: id)
      .where("ends_at > ? AND starts_at < ?", starts_at, ends_at)
      .exists?
  end

  private

    def venue_must_be_free
      errors.add(:base, "Venue is already booked at that time.") if has_overlapping_event?
    end
end
