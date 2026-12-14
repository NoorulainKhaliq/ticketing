class CreateVenues < ActiveRecord::Migration[8.1]
  def change
    create_table :venues do |t|
      t.string :name, null: false
      t.string :address
      t.string :city, null: false
      t.string :state, null: false
      t.string :zip_code
      t.string :time_zone, null: false

      t.timestamps
    end
  end
end
