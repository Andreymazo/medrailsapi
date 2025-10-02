class CreatePatients < ActiveRecord::Migration[7.1]
  def change
    create_table :patients do |t|
      t.string :first_name
      t.string :last_name
      t.text :middle_name
      t.date :birthday
      t.string :gender
      t.integer :height
      t.decimal :weight

      t.timestamps
    end
  end
end
