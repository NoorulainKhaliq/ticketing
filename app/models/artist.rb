class Artist < ApplicationRecord
  has_many :performances, dependent: :destroy
  has_many :events, through: :performances

  validates :name, presence: true, uniqueness: { case_sensitive: false }
end
