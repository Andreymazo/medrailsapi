class CreateBmrRecords < ActiveRecord::Migration[7.1]
  def change
    create_table :bmr_records do |t|
      t.references :patient, null: false, foreign_key: true
      t.float :value
      t.string :formula

      t.timestamps
    end
  end
end
