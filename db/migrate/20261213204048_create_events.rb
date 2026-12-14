class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :events do |t|
      t.string :name, null: false
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.references :venue, null: false, foreign_key: true
      t.timestamps
    end
    add_index :events, [ :venue_id, :starts_at ], unique: true
  end
end
