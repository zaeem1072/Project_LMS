class Api::V1::AssignmentsController < ApplicationController
  before_action :set_current_university
  before_action :set_course, except: [:my_assignments, :all_assignments]
  before_action :authenticate_user!
  load_and_authorize_resource :course, except: [:my_assignments, :all_assignments]
  load_and_authorize_resource :assignment, through: :course, except: [:my_assignments, :all_assignments]
  authorize_resource class: false, only: [:my_assignments, :all_assignments]

  def index
    # byebug
    
    @assignments = @course.assignments
    render json: @assignments, status: :ok
  end

  def show
    # byebug
    render json: @assignment, status: :ok
  end

  def create
    @assignment.user = current_user
    @assignment.university_id = current_user.university_id

    if @assignment.save
      render json: @assignment, status: :created
    else
      render json: { errors: @assignment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    # byebug
    if @assignment.update(assignment_params)
      render json: @assignment, status: :ok
    else
      render json: @assignment.errors, status: :unprocessable_entity
    end
  end

  def destroy
    # byebug
    @assignment.destroy
    head :no_content
  end

  def my_assignments
    university_id = current_user&.university_id
    assignments = university_id ? 
      Assignment.includes(:course).joins(course: :enrollments)
                .where(enrollments: { user_id: current_user.id }, assignments: { university_id: university_id }) :
      Assignment.none
    
    render json: assignments.map { |a| a.as_json.merge(course_title: a.course.title, course_id: a.course.id) }
  end

  def all_assignments
    assignments = Assignment.includes(:course).joins(:course).where(courses: { user_id: current_user.id })
    assignments = assignments.where(assignments: { university_id: current_user.university_id }) if current_user.university_id
    render json: assignments.map { |a| a.as_json.merge(course_title: a.course.title, course_id: a.course.id) }
  end


  private

  def set_course
    @course = Course.find(params[:course_id])
  end

  def assignment_params
    params.require(:assignment).permit(:title, :description, :due_date, :university_id, files: [], instruction_file: nil)
  end
end
