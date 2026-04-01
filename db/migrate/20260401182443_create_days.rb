class CreateDays < ActiveRecord::Migration[8.1]
  def change
    create_table :days do |t|
      t.references :user, null: false, foreign_key: true
      t.date :date, null: false
      t.string :day_of_week
      t.string :dominant_emotion
      t.text :key_insight
      t.text :raw_input
      t.integer :processing_status, null: false, default: 0
      t.json :sphere_scores, default: {}

      t.timestamps
    end

    add_index :days, [:user_id, :date], unique: true
  end
end
