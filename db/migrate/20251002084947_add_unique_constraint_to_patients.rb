class AddUniqueConstraintToPatients < ActiveRecord::Migration[7.1]
  def change
    add_index :patients, [:first_name, :last_name, :middle_name, :birthday], unique: true, name: 'index_patients_on_unique_fields'
  end

end
