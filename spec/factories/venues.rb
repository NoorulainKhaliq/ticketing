FactoryBot.define do
  factory :venue do
    name { "Madison Square Garden" }
    city { "New York" }
    state { "New York" }
    zip_code { "10004" }
    time_zone { "America/New_York" }
  end
end
