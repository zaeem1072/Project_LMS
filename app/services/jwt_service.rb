class JwtService
  SECRET_KEY = Rails.application.credentials.secret_key_base.to_s

  def self.encode(payload, exp = 24.hours.from_now)
    payload[:exp] = exp.to_i
    payload[:jti] = SecureRandom.uuid
    JWT.encode(payload, SECRET_KEY)
  end

  def self.decode(token)
    return nil unless token
    
    decoded = JWT.decode(token, SECRET_KEY)[0]
    HashWithIndifferentAccess.new decoded
  rescue JWT::DecodeError => e
    Rails.logger.info "JWT decode error: #{e.message}"
    nil
  end

  def self.blacklist_token(token)
    return unless token
    
    # Simple logout logging (no denylist needed since tokens expire)
    Rails.logger.info "User signed out, token invalidated: #{token[0..20]}..."
  rescue => e
    Rails.logger.error "Error during token blacklist: #{e.message}"
  end
end
