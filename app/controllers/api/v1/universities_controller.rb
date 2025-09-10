class Api::V1::UniversitiesController < ApplicationController
  before_action :authenticate_request, except: [:show]

  def index
    @universities = University.where(active: true)
    render json: @universities
  end

  def show
    @university = University.find_by(subdomain: params[:id])
    
    if @university
      render json: @university
    else
      render json: { error: 'University not found' }, status: :not_found
    end
  end
end
