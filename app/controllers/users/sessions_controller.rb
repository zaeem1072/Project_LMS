class Users::SessionsController < Devise::SessionsController
  protect_from_forgery with: :null_session, if: -> { request.format.json? }

  private
  def respond_with(current_user, _opts = {})
    render json: {
      status: { 
        code: 200,
        message: 'Logged in successfully.',
        data: { user: UserSerializer.new(current_user).serializable_hash[:data][:attributes] }
      }
    }, status: :ok
  end

  def respond_to_on_destroy
    if request.headers['Authorization'].present?
      token = request.headers['Authorization'].split(' ').last
      begin
        jwt_secret = "9a3fe590768e97beb8da973cd921be67e52eb330cd8daf241e8eb99f927163c1c0d09079e59c8eee74c54eab4127edbfa76a996abc8cc4f8dd6ba2a938dc789c"
        # puts Rails.application.credentials.jwt_secret_key!
        jwt_payload = JWT.decode(token, jwt_secret).first
        current_user = User.find(jwt_payload['sub'])
      rescue JWT::DecodeError
        return render json: { status: 401, message: 'Invalid token or session expired' }, status: :unauthorized
      end
    end

    if current_user
      render json: {
        status: 200,
        message: 'Logged out successfully.'
      }, status: :ok
    else
      render json: {
        status: 401,
        message: "Couldn't find an active session."
      }, status: :unauthorized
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

