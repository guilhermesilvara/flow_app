require 'swagger_helper'

RSpec.describe 'api/v1/whatsapp/flows', type: :request do
  path '/api/v1/whatsapp/flows' do
    get('list flows') do
      tags 'WhatsApp Flows'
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

    post('create flow') do
      tags 'WhatsApp Flows'
      security [Bearer: []]
      consumes 'application/json'
      parameter name: :payload, in: :body, schema: {
        type: :object,
        properties: {
          whatsapp_business_account_id: { type: :integer },
          name: { type: :string },
          categories: { type: :array, items: { type: :string } }
        },
        required: %w[whatsapp_business_account_id name]
      }

      response(201, 'created') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:waba) { create(:whatsapp_business_account) }
        let(:payload) { 
          { 
            whatsapp_business_account_id: waba.id, 
            name: 'survey_flow', 
            categories: ['SURVEY']
          } 
        }
        
        before do
          allow_any_instance_of(Whatsapp::FlowService).to receive(:create_flow).and_return(
            create(:whatsapp_flow, whatsapp_business_account: waba, name: 'survey_flow')
          )
        end

        run_test!
      end
    end
  end

  path '/api/v1/whatsapp/flows/sync' do
    post('sync flows') do
      tags 'WhatsApp Flows'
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
          allow_any_instance_of(Whatsapp::FlowService).to receive(:list_flows).and_return(true)
        end

        run_test!
      end
    end
  end

  path '/api/v1/whatsapp/flows/{id}' do
    parameter name: :id, in: :path, type: :string

    get('show flow') do
      tags 'WhatsApp Flows'
      security [Bearer: []]
      produces 'application/json'

      response(200, 'successful') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:flow) { create(:whatsapp_flow) }
        let(:id) { flow.id }
        run_test!
      end
    end
  end

  path '/api/v1/whatsapp/flows/{id}/publish' do
    parameter name: :id, in: :path, type: :string

    post('publish flow') do
      tags 'WhatsApp Flows'
      security [Bearer: []]
      produces 'application/json'

      response(200, 'successful') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:flow) { create(:whatsapp_flow, status: 'DRAFT') }
        let(:id) { flow.id }
        
        before do
          allow_any_instance_of(Whatsapp::FlowService).to receive(:publish_flow).and_return(true)
        end

        run_test!
      end
    end
  end

  path '/api/v1/whatsapp/flows/{id}/deprecate' do
    parameter name: :id, in: :path, type: :string

    post('deprecate flow') do
      tags 'WhatsApp Flows'
      security [Bearer: []]
      produces 'application/json'

      response(200, 'successful') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:flow) { create(:whatsapp_flow, status: 'PUBLISHED') }
        let(:id) { flow.id }
        
        before do
          allow_any_instance_of(Whatsapp::FlowService).to receive(:deprecate_flow).and_return(true)
        end

        run_test!
      end
    end
  end
end
