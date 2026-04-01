class CreateObservations < ActiveRecord::Migration[8.1]
  def change
    create_table :observations do |t|
      t.references :day, null: false, foreign_key: true
      t.string :title, null: false
      t.text :detail

      t.timestamps
    end
  end
end
