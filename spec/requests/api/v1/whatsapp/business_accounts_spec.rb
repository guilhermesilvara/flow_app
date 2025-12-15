require 'swagger_helper'

RSpec.describe 'api/v1/whatsapp/business_accounts', type: :request do
  path '/api/v1/whatsapp/business_accounts' do
    get('list business_accounts') do
      tags 'WhatsApp Business Accounts'
      produces 'application/json'

      response(200, 'successful') do
        after do |example|
          example.metadata[:response][:content] = {
            'application/json' => {
              example: JSON.parse(response.body, symbolize_names: true)
            }
          }
        end
        run_test!
      end
    end

    post('create business_account') do
      tags 'WhatsApp Business Accounts'
      consumes 'application/json'
      parameter name: :business_account, in: :body, schema: {
        type: :object,
        properties: {
          store_id: { type: :integer },
          waba_id: { type: :string },
          name: { type: :string },
          timezone_id: { type: :string },
          currency: { type: :string },
          message_template_namespace: { type: :string },
          access_token: { type: :string }
        },
        required: %w[store_id waba_id name]
      }

      response(201, 'created') do
        let(:store) { create(:store) }
        let(:business_account) { { whatsapp_business_account: { store_id: store.id, waba_id: '123456', name: 'My WABA', access_token: 'token' } } }
        run_test!
      end

      response(422, 'unprocessable entity') do
        let(:business_account) { { whatsapp_business_account: { waba_id: nil } } }
        run_test!
      end
    end
  end

  path '/api/v1/whatsapp/business_accounts/{id}' do
    parameter name: :id, in: :path, type: :string

    get('show business_account') do
      tags 'WhatsApp Business Accounts'
      produces 'application/json'

      response(200, 'successful') do
        let(:business_account) { create(:whatsapp_business_account) }
        let(:id) { business_account.id }
        run_test!
      end
    end

    put('update business_account') do
      tags 'WhatsApp Business Accounts'
      consumes 'application/json'
      parameter name: :business_account, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          access_token: { type: :string }
        }
      }

      response(200, 'successful') do
        let(:existing_account) { create(:whatsapp_business_account) }
        let(:id) { existing_account.id }
        let(:business_account) { { whatsapp_business_account: { name: 'Updated Name' } } }
        run_test!
      end
    end

    delete('delete business_account') do
      tags 'WhatsApp Business Accounts'

      response(204, 'no content') do
        let(:business_account) { create(:whatsapp_business_account) }
        let(:id) { business_account.id }
        run_test!
      end
    end
  end
end
