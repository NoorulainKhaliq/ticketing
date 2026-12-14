class Venue < ApplicationRecord
  has_many :events, dependent: :destroy

  validates :name, :city, :state, :time_zone, presence: true
  validates :time_zone, inclusion: { in: TZInfo::Timezone.all_identifiers }
end
