module Api
  module V1
    class CustomersController < ApplicationController
      before_action :set_customer, only: %i[show update destroy]

      # GET /api/v1/customers
      def index
        @customers = Customer.limit(50) # Pagination recommended
        render json: @customers
      end

      # GET /api/v1/customers/1
      def show
        render json: @customer
      end

      # POST /api/v1/customers
      def create
        @customer = Customer.new(customer_params)

        if @customer.save
          render json: @customer, status: :created
        else
          render json: @customer.errors, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/customers/1
      def update
        if @customer.update(customer_params)
          render json: @customer
        else
          render json: @customer.errors, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/customers/1
      def destroy
        @customer.destroy
      end

      private

      def set_customer
        @customer = Customer.find(params[:id])
      end

      def customer_params
        params.require(:customer).permit(:name, :phone_number, :store_id, metadata: {})
      end
    end
  end
end
