require 'swagger_helper'

RSpec.describe 'api/v1/whatsapp/phone_numbers', type: :request do
  path '/api/v1/whatsapp/phone_numbers' do
    get('list phone_numbers') do
      tags 'WhatsApp Phone Numbers'
      security [Bearer: []]
      produces 'application/json'

      response(200, 'successful') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        run_test!
      end
    end
  end

  path '/api/v1/whatsapp/phone_numbers/sync' do
    post('sync phone_numbers') do
      tags 'WhatsApp Phone Numbers'
      security [Bearer: []]
      consumes 'application/json'
      parameter name: :payload, in: :body, schema: {
        type: :object,
        properties: {
          whatsapp_business_account_id: { type: :integer }
        },
        required: %w[whatsapp_business_account_id]
      }

      response(200, 'successful') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:waba) { create(:whatsapp_business_account) }
        let(:payload) { { whatsapp_business_account_id: waba.id } }
        
        before do
          allow_any_instance_of(Whatsapp::AccountService).to receive(:sync_phone_numbers).and_return(true)
        end

        run_test!
      end
      
      response(422, 'unprocessable entity') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:waba) { create(:whatsapp_business_account) }
        let(:payload) { { whatsapp_business_account_id: waba.id } }
        
        before do
           # Mock finding the account successfully but service failure
           allow(WhatsappBusinessAccount).to receive(:find).and_return(waba)
           allow_any_instance_of(Whatsapp::AccountService).to receive(:sync_phone_numbers).and_raise("Sync Failed")
        end

        run_test!
      end
    end
  end

  path '/api/v1/whatsapp/phone_numbers/{id}' do
    parameter name: :id, in: :path, type: :string

    get('show phone_number') do
      tags 'WhatsApp Phone Numbers'
      security [Bearer: []]
      produces 'application/json'

      response(200, 'successful') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:phone) { create(:whatsapp_phone_number) }
        let(:id) { phone.id }
        run_test!
      end
    end
  end
end
