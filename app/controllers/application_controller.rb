class ApplicationController < ActionController::Base
  protect_from_forgery with: :null_session
  respond_to :json
  
  before_action :set_current_university
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :authenticate_request, if: -> { request.path.start_with?('/api/') }

  def respond_with(current_user, _opts = {})
    if resource.persisted?
      render json: {
        status: {code: 200, message: 'Signed up successfully.'},
        data: UserSerializer.new(current_user).serializable_hash[:data][:attributes]
      }
    else
      render json: {
        status: {message: "User couldn't be created successfully. #{current_user.errors.full_messages.to_sentence}"}
      }, status: :unprocessable_entity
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
    
    # Set the current university based on subdomain
    if subdomain.present? && subdomain != 'www'
      @current_university = University.find_by(subdomain: subdomain)
    end
  end

  def current_university
    @current_university
  end



  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:email, :password, :password_confirmation, :role])
    devise_parameter_sanitizer.permit(:sign_in, keys: [:email, :password])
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

  def authenticate_request
    if request.headers['Authorization'].present?
      token = request.headers['Authorization'].split(' ').last
      puts token
      begin
        jwt_secret = "9a3fe590768e97beb8da973cd921be67e52eb330cd8daf241e8eb99f927163c1c0d09079e59c8eee74c54eab4127edbfa76a996abc8cc4f8dd6ba2a938dc789c"
        # puts Rails.application.credentials.jwt_secret_key!
        jwt_payload = JWT.decode(token, jwt_secret).first
        @current_user = User.find(jwt_payload['sub'])
        Rails.logger.info "JWT Auth Success: User #{@current_user.id} authenticated"
      rescue JWT::DecodeError => e
        Rails.logger.error "JWT Decode Error: #{e.message}"
        @current_user = nil
      rescue ActiveRecord::RecordNotFound => e
        Rails.logger.error "User not found: #{e.message}"
        @current_user = nil
      end
    else
      Rails.logger.info "No Authorization header present"
      @current_user = nil
    end
  end
end
