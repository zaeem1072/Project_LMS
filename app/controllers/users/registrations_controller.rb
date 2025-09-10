class Users::RegistrationsController < Devise::RegistrationsController
  include RackSessionsFix
  # protect_from_forgery with: :null_session, if: -> { request.format.json? }
  
  before_action :set_current_university

  respond_to :json
  private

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


  def set_current_university
    subdomain = request.headers['X-Tenant-Subdomain']
    origin = request.headers['Origin']
    
    unless subdomain
      if request.subdomain.present?
        subdomain = request.subdomain
      elsif origin&.include?('.lvh.me')
        subdomain = URI.parse(origin).host.split('.').first
      end
    end
    @current_university = University.find_by(subdomain: subdomain) if subdomain.present? && subdomain != 'www'
  end

  def current_university
    @current_university
  end

  def sign_up_params
    params.require(:user).permit(:email, :password, :password_confirmation, :role, :first_name, :last_name)
  end
end

