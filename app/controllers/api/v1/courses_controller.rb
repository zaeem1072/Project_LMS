class Api::V1::CoursesController < ApplicationController
  before_action :set_current_university
  load_and_authorize_resource
  
  
  def index
    university_id = current_user&.university_id
    if university_id
      @courses = Course.accessible_by(current_ability).where(university_id: university_id)
    else
      @courses = Course.none
    end
    render json: @courses, status: :ok
  end


  def show
    render json: @course, status: :ok
  end

  def create
    @course.user = current_user
    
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
    params.require(:course).permit(:title, :description, :syllabus, files: [], syllabus_file: nil)
  end
end
