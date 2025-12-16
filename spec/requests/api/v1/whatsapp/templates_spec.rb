require 'swagger_helper'

RSpec.describe 'api/v1/whatsapp/templates', type: :request do
  path '/api/v1/whatsapp/templates' do
    get('list templates') do
      tags 'WhatsApp Templates'
      security [Bearer: []]
      produces 'application/json'
      parameter name: :whatsapp_business_account_id, in: :query, type: :string, required: false

      response(200, 'successful') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:whatsapp_business_account_id) { nil }
        run_test!
      end
    end

    post('create template') do
      tags 'WhatsApp Templates'
      security [Bearer: []]
      consumes 'application/json'
      parameter name: :payload, in: :body, schema: {
        type: :object,
        properties: {
          whatsapp_business_account_id: { type: :integer },
          name: { type: :string },
          category: { type: :string },
          language: { type: :string },
          components: { type: :array, items: { type: :object } }
        },
        required: %w[whatsapp_business_account_id name category components]
      }

      response(201, 'created') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:waba) { create(:whatsapp_business_account) }
        let(:payload) { 
          { 
            whatsapp_business_account_id: waba.id, 
            name: 'hello_world', 
            category: 'MARKETING', 
            components: [], 
            language: 'en_US' 
          } 
        }
        
        before do
          allow_any_instance_of(Whatsapp::TemplateService).to receive(:create_template).and_return(
            create(:whatsapp_template, whatsapp_business_account: waba, name: 'hello_world')
          )
        end

        run_test!
      end
    end
  end

  path '/api/v1/whatsapp/templates/sync' do
    post('sync templates') do
      tags 'WhatsApp Templates'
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
          allow_any_instance_of(Whatsapp::TemplateService).to receive(:sync_templates).and_return(true)
        end

        run_test!
      end
    end
  end

  path '/api/v1/whatsapp/templates/{id}' do
    parameter name: :id, in: :path, type: :string

    get('show template') do
      tags 'WhatsApp Templates'
      security [Bearer: []]
      produces 'application/json'

      response(200, 'successful') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:tpl) { create(:whatsapp_template) }
        let(:id) { tpl.id }
        run_test!
      end
    end

    delete('delete template') do
      tags 'WhatsApp Templates'
      security [Bearer: []]

      response(204, 'no content') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:tpl) { create(:whatsapp_template) }
        let(:id) { tpl.id }

        before do
          allow_any_instance_of(Whatsapp::TemplateService).to receive(:delete_template).and_return(true)
        end
      end
    end
  end
end
