require 'swagger_helper'

RSpec.describe 'api/v1/stores', type: :request do
  path '/api/v1/stores' do
    get('list stores') do
      tags 'Stores'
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

    post('create store') do
      tags 'Stores'
      consumes 'application/json'
      parameter name: :store, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          system_prompt: { type: :string },
          whatsapp_config: { type: :object }
        },
        required: [ 'name' ]
      }

      response(201, 'created') do
        let(:store) { { name: 'My Store', system_prompt: 'You are helpful', whatsapp_config: {} } }
        run_test!
      end

      response(422, 'unprocessable entity') do
        let(:store) { { name: nil } } # invalid
        run_test!
      end
    end
  end

  path '/api/v1/stores/{id}' do
    parameter name: :id, in: :path, type: :string

    get('show store') do
      tags 'Stores'
      produces 'application/json'

      response(200, 'successful') do
        let(:id) { create(:store).id }
        run_test!
      end

      response(404, 'not found') do
        let(:id) { 'invalid' }
        run_test!
      end
    end

    patch('update store') do
      tags 'Stores'
      consumes 'application/json'
      parameter name: :store, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          system_prompt: { type: :string }
        }
      }

      response(200, 'successful') do
        let(:id) { create(:store).id }
        let(:store) { { name: 'Updated Name' } }
        run_test!
      end
    end

    delete('delete store') do
      tags 'Stores'

      response(204, 'no content') do
        let(:id) { create(:store).id }
        run_test!
      end
    end
  end
end
