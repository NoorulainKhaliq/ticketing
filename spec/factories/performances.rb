FactoryBot.define do
  factory :performance do
    artist
    event
    role { "headliner" }
  end
end
