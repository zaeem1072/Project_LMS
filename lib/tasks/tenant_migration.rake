namespace :tenants do
  task assign_default: :environment do
    default = University.find_by(subdomain: ENV['DEFAULT_UNI'] || 'comsats')
    [User, Course, Assignment, Submission, Enrollment].each { |m| m.where(university_id: nil).update_all(university_id: default.id) }
  end

  task validate: :environment do
    [User, Course, Assignment, Submission, Enrollment].each { |m| puts "#{m.name}: #{m.where(university_id: nil).count} missing" }
  end
end
