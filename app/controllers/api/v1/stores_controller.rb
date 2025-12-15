module Api
  module V1
    class StoresController < ApplicationController
      before_action :set_store, only: %i[show update destroy]

      # GET /api/v1/stores
      def index
        @stores = Store.all
        render json: @stores
      end

      # GET /api/v1/stores/1
      def show
        render json: @store
      end

      # POST /api/v1/stores
      def create
        @store = Store.new(store_params)

        if @store.save
          render json: @store, status: :created
        else
          render json: @store.errors, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/stores/1
      def update
        if @store.update(store_params)
          render json: @store
        else
          render json: @store.errors, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/stores/1
      def destroy
        @store.destroy
      end

      private

      def set_store
        @store = Store.find(params[:id])
      end

      def store_params
        params.require(:store).permit(:name, :system_prompt, whatsapp_config: {})
      end
    end
  end
end
