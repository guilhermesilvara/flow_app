module Whatsapp
  class AccountService
    def initialize(waba)
      @waba = waba
      @client = Whatsapp::Client.new(@waba.access_token)
    end

    def sync_phone_numbers
      # GET /<waba_id>/phone_numbers
      data = @client.get("#{@waba.waba_id}/phone_numbers")
      
      return unless data['data']

      data['data'].each do |phone_data|
        phone = @waba.whatsapp_phone_numbers.find_or_initialize_by(phone_number_id: phone_data['id'])
        phone.update!(
          display_phone_number: phone_data['display_phone_number'],
          verified_name: phone_data['verified_name'],
          quality_rating: phone_data['quality_rating'],
          status: phone_data['code_verification_status'] || 'UNKNOWN' # API field varies slightly
        )
      end
    end

    def get_waba_details
      # GET /<waba_id>
      @client.get(@waba.waba_id)
    end
  end
end
