class Users::RegistrationsController < Devise::RegistrationsController
  respond_to :json

  private

  def respond_with(resource, _opts = {})
    if resource.persisted?
      render json: {
        message: "Signed up successfully.",
        user: UserSerializer.new(resource).serializable_hash[:data][:attributes],
        token: request.env["warden-jwt_auth.token"]
      }, status: :ok
    else
      render json: {
        message: "User couldn't be created successfully.",
        errors: resource.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def sign_up(resource_name, resource)
    sign_in(resource_name, resource, store: false)
  end
end
