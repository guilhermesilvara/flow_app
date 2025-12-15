module Whatsapp
  class Client
    BASE_URL = 'https://graph.facebook.com/v21.0'

    def initialize(access_token)
      @access_token = access_token
    end

    def get(path, params = {})
      response = connection.get(path, params)
      handle_response(response)
    end

    def post(path, body = {})
      response = connection.post(path) do |req|
        req.idempotent = true # For retry
        req.body = body.to_json
      end
      handle_response(response)
    end

    def delete(path, params = {})
      response = connection.delete(path, params)
      handle_response(response)
    end

    private

    def connection
      @connection ||= Faraday.new(url: BASE_URL) do |conn|
        conn.request :authorization, 'Bearer', @access_token
        conn.request :json
        conn.response :json
        conn.adapter Faraday.default_adapter
      end
    end

    def handle_response(response)
      if response.success?
        response.body
      else
        error_message = response.body.dig('error', 'message') || "Unknown error"
        raise "WhatsApp API Error: #{error_message}"
      end
    end
  end
end
