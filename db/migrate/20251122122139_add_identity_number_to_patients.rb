class AddIdentityNumberToPatients < ActiveRecord::Migration[8.0]
  def change
    add_column :patients, :identity_number, :string
  end
end
