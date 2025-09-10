class AddUniversityToAssignments < ActiveRecord::Migration[6.1]
  def change
    add_reference :assignments, :university, null: true, foreign_key: true
  end
end
