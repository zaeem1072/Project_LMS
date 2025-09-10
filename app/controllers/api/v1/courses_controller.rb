class Api::V1::CoursesController < ApplicationController
  before_action :set_current_university
  load_and_authorize_resource
  
  
  def index
    @courses = Course.accessible_by(current_ability)
    render json: @courses, status: :ok
  end


  def show
    render json: @course, status: :ok
  end

  def create
    @course = Course.new(course_params)
    @course.user = current_user
    @course.university_id = current_user.university_id
    
    if @course.save
      render json: @course, status: :created
    else
      render json: { errors: @course.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @course.update(course_params)
      render json: @course, status: :ok
    else
      render json: { errors: @course.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @course.destroy
    head :no_content
  end

  private

  def course_params
    params.require(:course).permit(:title, :description, :syllabus, :university_id, files: [], syllabus_file: nil)
  end
end
