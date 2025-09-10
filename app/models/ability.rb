class Ability
  include CanCan::Ability

  def initialize(user)
    return unless user.present?

    case user.role
    when "admin"
      can :manage, :all
      can :manage, User
      can :index, User
      can [:show, :update, :change_password], :profile

    when "teacher"
      can :manage, Course, user_id: user.id, university_id: user.university_id
      can :manage, Assignment, course: { user_id: user.id }, university_id: user.university_id
      can :all_assignments, :assignment
      can :read, Submission, assignment: { course: { user_id: user.id } }, university_id: user.university_id
      can :read, Enrollment, course: { user_id: user.id }, university_id: user.university_id
      can :teacher_stats, :dashboard
      can [:show, :update, :change_password], :profile
      can :index, User, role: ['teacher', 'student'], university_id: user.university_id

    when "student"
      can :read, Course, university_id: user.university_id
      can :manage, Enrollment, user_id: user.id
      can :read, Assignment, university_id: user.university_id
      can :my_assignments, :assignment
      can :my_submissions, :submission
      can :manage, Submission, user_id: user.id, university_id: user.university_id
      can :create, Submission do |submission|
        submission.assignment.course.enrollments.exists?(user_id: user.id) && 
        submission.assignment.university_id == user.university_id
      end
      can :student_stats, :dashboard
      can [:show, :update, :change_password], :profile

    when "mini_admin"
      can :read, Course, university_id: user.university_id
      can :read, Assignment, university_id: user.university_id
      can :read, Submission, university_id: user.university_id
      can :index, User, role: ["teacher", "student"], university_id: user.university_id
      can :show, User, role: ["teacher", "student"], university_id: user.university_id
      can :create, User, role: ["teacher", "student"]
      can :update, User, role: ["teacher", "student"], university_id: user.university_id
      can :destroy, User, role: ["teacher", "student"], university_id: user.university_id
      can [:show, :update, :change_password], :profile
      
      cannot :read, User, role: ["admin", "mini_admin"]
      cannot :manage, User, role: ["admin", "mini_admin"]
    end
  end
end
