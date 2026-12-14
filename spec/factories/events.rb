FactoryBot.define do
  factory :event do
    venue
    name { "Jazz Night" }
    starts_at { 1.day.from_now }
    ends_at { starts_at + 3.hours }
  end
end
