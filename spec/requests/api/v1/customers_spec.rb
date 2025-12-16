require 'swagger_helper'

RSpec.describe 'api/v1/customers', type: :request do
  path '/api/v1/customers' do
    get('list customers') do
      tags 'Customers'
      security [Bearer: []]
      produces 'application/json'

      response(200, 'successful') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        run_test!
      end
    end

    post('create customer') do
      tags 'Customers'
      security [Bearer: []]
      consumes 'application/json'
      parameter name: :customer, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          phone_number: { type: :string },
          store_id: { type: :integer },
          metadata: { type: :object }
        },
        required: [ 'name', 'store_id' ]
      }

      response(201, 'created') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:store) { create(:store) }
        let(:customer) { { name: 'John Doe', phone_number: '123456789', store_id: store.id, metadata: {} } }
        run_test!
      end
    end
  end

  path '/api/v1/customers/{id}' do
    parameter name: :id, in: :path, type: :string

    get('show customer') do
      tags 'Customers'
      security [Bearer: []]
      produces 'application/json'

      response(200, 'successful') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:id) { create(:customer).id }
        run_test!
      end
    end

    patch('update customer') do
      tags 'Customers'
      security [Bearer: []]
      consumes 'application/json'
      parameter name: :customer, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          phone_number: { type: :string }
        }
      }

      response(200, 'successful') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:id) { create(:customer).id }
        let(:customer) { { name: 'Jane Doe' } }
        run_test!
      end
    end

    delete('delete customer') do
      tags 'Customers'
      security [Bearer: []]

      response(204, 'no content') do
        let(:user) { create(:user) }
        let(:Authorization) { authenticated_header(user)['Authorization'] }
        let(:id) { create(:customer).id }
        run_test!
      end
    end
  end
end
