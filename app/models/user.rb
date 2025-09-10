class User < ApplicationRecord
  include Devise::JWT::RevocationStrategies::JTIMatcher
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :jwt_authenticatable, jwt_revocation_strategy: self

  belongs_to :university, optional: true
  has_many :courses, dependent: :destroy
  has_many :enrollments, dependent: :destroy
  has_many :assignments, through: :courses
  has_many :submissions, dependent: :destroy

  enum role: { student: 0, teacher: 1 , admin: 2, mini_admin: 3 }
  
  validates :role, presence: true

end
