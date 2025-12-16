require 'swagger_helper'

RSpec.describe 'api/v1/conversations', type: :request do
  path '/api/v1/conversations' do
    get('list conversations') do
      tags 'Conversations'
      security [Bearer: []]
      produces 'application/json'

      response(200, 'successful') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        run_test!
      end
    end

    post('create conversation') do
      tags 'Conversations'
      security [Bearer: []]
      consumes 'application/json'
      parameter name: :conversation, in: :body, schema: {
        type: :object,
        properties: {
          customer_id: { type: :integer },
          store_id: { type: :integer },
          status: { type: :string },
          context_data: { type: :object }
        },
        required: [ 'customer_id', 'store_id' ]
      }

      response(201, 'created') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:my_customer) { create(:customer) }
        let(:my_store) { my_customer.store }
        let(:conversation) { { customer_id: my_customer.id, store_id: my_store.id, status: 'active' } }
        run_test!
      end
    end
  end

  path '/api/v1/conversations/{id}' do
    parameter name: :id, in: :path, type: :string

    get('show conversation') do
      tags 'Conversations'
      security [Bearer: []]
      produces 'application/json'

      response(200, 'successful') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:id) { create(:conversation).id }
        run_test! do |response|
          puts "Response Body: #{response.body}" unless response.status == 200
        end
      end
    end
  end
end
