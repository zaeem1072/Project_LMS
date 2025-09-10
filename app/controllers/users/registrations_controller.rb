require_relative '../../services/jwt_service'
class Users::RegistrationsController < Devise::RegistrationsController
  protect_from_forgery with: :null_session, if: -> { request.format.json? }
  before_action :set_current_university
  
  
  def create
    if sign_up_params[:role] == "mini_admin" && !(current_user&.admin?)
      return render json: { success: false, message: 'Only admins can create mini_admin users' }, status: :forbidden
    end

    build_resource(sign_up_params)
    resource.university = current_university if current_university && resource.university.blank?

    if resource.save
      if resource.active_for_authentication?
        token = JwtService.encode(user_id: resource.id, exp: 1.hour.from_now.to_i)
        render json: { success: true, token: token, user: resource.slice(:id, :email, :role, :university_id) }, status: :created
      else
        render json: { success: true, message: "Account created; confirmation required" }, status: :accepted
      end
    else
      render json: { success: false, errors: resource.errors.full_messages }, status: :unprocessable_entity
    end
  end


  private

  def current_university
    @current_university
  end

  def set_current_university
    subdomain = request.headers['X-Tenant-Subdomain']
    origin = request.headers['Origin']
    
    unless subdomain
      if request.subdomain.present?
        subdomain = request.subdomain
      elsif origin&.include?('.lvh.me')
        subdomain = URI.parse(origin).host.split('.').first
    end
    
    @current_university = University.find_by(subdomain: subdomain) if subdomain.present? && subdomain != 'www'
  end

  def sign_up_params
    params.require(:user).permit(:email, :password, :password_confirmation, :role, :first_name, :last_name)
  end
end
