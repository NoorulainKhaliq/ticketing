class CreatePerformances < ActiveRecord::Migration[8.1]
  def change
    create_table :performances do |t|
      t.references :event, null: false, foreign_key: true
      t.references :artist, null: false, foreign_key: true
      t.string :role, null: false
      t.timestamps
    end
    add_index :performances, [ :event_id, :artist_id ], unique: true
  end
end
