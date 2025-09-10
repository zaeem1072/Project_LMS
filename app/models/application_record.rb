class ApplicationRecord < ActiveRecord::Base
  self.abstract_class = true
  before_create :assign_university_id

  private

  def assign_university_id
    return unless has_attribute?(:university_id) && university_id.blank?
    
    # Simple: assign from user's university
    if respond_to?(:user) && user&.university_id
      self.university_id = user.university_id
      Rails.logger.info "[TENANT] Auto-assigned #{self.class} to university: #{user.university_id}"
    else
      Rails.logger.warn "[TENANT] No university context for #{self.class}"
    end
  end
end