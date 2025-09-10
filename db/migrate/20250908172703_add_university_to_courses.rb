class AddUniversityToCourses < ActiveRecord::Migration[6.1]
  def change
    add_reference :courses, :university, null: false, foreign_key: true
  end
end
