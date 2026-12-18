class Performance < ApplicationRecord
  belongs_to :artist
  belongs_to :event

  enum :role, { headliner: "headliner", opener: "opener" }, validate: true
end
