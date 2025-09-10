require_relative '../../services/jwt_service'
class Users::SessionsController < Devise::SessionsController
  protect_from_forgery with: :null_session, if: -> { request.format.json? }
  

  def destroy
    if request.format.json?
      header = request.headers['Authorization']
      token = header.split(' ').last if header
      JwtService.blacklist_token(token) if token
      render json: {
        success: true,
        message: 'Signed out successfully'
      }
    else
      super
    end
  end

  def create
    self.resource = warden.authenticate!(auth_options)
    if request.format.json? && !validate_university_subdomain(resource)
      sign_out(resource)
      return
    end
    
    set_flash_message!(:notice, :signed_in)
    sign_in(resource_name, resource)
    
    if request.format.json?
      token = JwtService.encode(user_id: resource.id)
      render json: {
        success: true,
        message: 'Signed in successfully',
        token: token,
        user: {
          id: resource.id,
          email: resource.email,
          role: resource.role,
          university_id: resource.university_id,
          created_at: resource.created_at
        }
      }
    else
      yield resource if block_given?
      respond_with resource, location: after_sign_in_path_for(resource)
    end
  end

  private

  def validate_university_subdomain(user)
    current_subdomain = get_current_subdomain
    return true unless current_subdomain
    user_subdomain = user.university&.subdomain
    
    if user_subdomain != current_subdomain
      user_university_name = user.university&.name || 'Unknown'
      current_university_name = University.find_by(subdomain: current_subdomain)&.name || current_subdomain.capitalize
      
      render json: {
        success: false,
        error: 'Access Denied',
        message: "You belong to #{user_university_name} and cannot login from #{current_university_name} subdomain.",
        user_university: user_university_name,
        current_university: current_university_name,
        redirect_url: "http://#{user_subdomain}.lvh.me:#{request.port}"
      }, status: :forbidden
      
      return false
    end
    
    true
  end

  def get_current_subdomain
    subdomain = request.headers['X-Tenant-Subdomain']
    return subdomain if subdomain.present?
    return request.subdomain if request.subdomain.present?
    
    origin = request.headers['Origin']
    if origin&.include?('.lvh.me')
      return URI.parse(origin).host.split('.').first
    end
    nil
  end
end
