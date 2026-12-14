require "rails_helper"

RSpec.describe "db/seeds.rb", type: :model do
  include ActiveSupport::Testing::TimeHelpers

  it "adds no duplicates when run again on another day" do
    Rails.application.load_seed
    expect(Event.count).to be_positive

    travel 1.day do
      expect { Rails.application.load_seed }.not_to change { [ Venue.count, Event.count ] }
    end
  end
end
