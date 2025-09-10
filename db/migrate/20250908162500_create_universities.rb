class CreateUniversities < ActiveRecord::Migration[6.1]
  def change
    create_table :universities do |t|
      t.string :name
      t.string :subdomain
      t.string :domain
      t.boolean :active

      t.timestamps
    end
  end
end
