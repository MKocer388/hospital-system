class CreateDoctors < ActiveRecord::Migration[8.0]
  def change
    create_table :doctors do |t|
      t.string :name
      t.string :branch
      t.boolean :is_available

      t.timestamps
    end
  end
end
