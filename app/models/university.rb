class University < ApplicationRecord
  has_many :users, dependent: :destroy
  has_many :courses, dependent: :destroy
  has_many :assignments, dependent: :destroy
  has_many :submissions, dependent: :destroy
  has_many :enrollments, dependent: :destroy
  
  validates :name, :subdomain, presence: true
  validates :subdomain, uniqueness: true, format: { with: /\A[a-z0-9]+\z/ }
end
