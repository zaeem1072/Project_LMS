class AddUniversityToSubmissions < ActiveRecord::Migration[6.1]
  def change
    add_reference :submissions, :university, null: true, foreign_key: true
  end
end
