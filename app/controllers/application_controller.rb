require_relative '../services/jwt_service'
class ApplicationController < ActionController::Base
  protect_from_forgery with: :null_session
  respond_to :json
  
  before_action :set_current_university
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :authenticate_request, if: -> { request.path.start_with?('/api/') }
  
  def respond_with(resource, _opts = {})
    if request.format.json? || request.content_type == 'application/json'
      if resource.persisted?
        render json: { 
          success: true, 
          message: 'Success',
          user: {
            id: resource.id,
            email: resource.email,
            role: resource.role,
            created_at: resource.created_at
          }
        }
      else
        render json: { success: false, errors: resource.errors.full_messages }, status: :unprocessable_entity
      end
    else
      super
    end
  end

  private

  def set_current_university
    subdomain = request.headers['X-Tenant-Subdomain']
    origin = request.headers['Origin']
    host = request.host
    
    unless subdomain
      if request.subdomain.present?
        subdomain = request.subdomain
      elsif origin&.include?('.lvh.me')
        subdomain = URI.parse(origin).host.split('.').first
      elsif host.include?('.edu.pk') || host.include?('.edu')
        @current_university = University.find_by(domain: host)
        return if @current_university
      end
    end
    
    if subdomain.present? && subdomain != 'www'
      @current_university = University.find_by(subdomain: subdomain)
    else
      Rails.logger.warn "Tenat Not found"
    end
  end

  def current_university
    @current_university
  end



  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:email, :password, :password_confirmation, :role])
    devise_parameter_sanitizer.permit(:sign_in, keys: [:email, :password])
  end

  def authenticate_request
    header = request.headers['Authorization']
    header = header.split(' ').last if header
    begin
      @decoded = JwtService.decode(header)
      if @decoded
        @current_user = User.find(@decoded[:user_id])
      else
        render json: { errors: 'Unauthorized' }, status: :unauthorized
      end
    rescue ActiveRecord::RecordNotFound => e
      render json: { errors: 'Unauthorized' }, status: :unauthorized
    rescue JWT::DecodeError => e
      render json: { errors: 'Unauthorized' }, status: :unauthorized
    end
  end

  def current_user
    if request.path.start_with?('/api/')
      @current_user
    else
      super rescue @current_user
    end
  end

  def authenticate_user!
    if request.path.start_with?('/api/')
      unless @current_user
        render json: { errors: 'Unauthorized' }, status: :unauthorized
      end
    else
      super
    end
  end

  def current_ability
    @current_ability ||= ::Ability.new(current_user)
  end
end
