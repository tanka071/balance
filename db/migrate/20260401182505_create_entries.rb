class CreateEntries < ActiveRecord::Migration[8.1]
  def change
    create_table :entries do |t|
      t.references :day, null: false, foreign_key: true
      t.integer :sphere, null: false
      t.string :task, null: false
      t.string :feelings
      t.text :notes

      t.timestamps
    end
  end
end
