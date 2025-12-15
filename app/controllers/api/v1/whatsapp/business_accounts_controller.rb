module Api
  module V1
    module Whatsapp
      class BusinessAccountsController < ApplicationController
        before_action :set_waba, only: %i[show update destroy]

        def index
          render json: WhatsappBusinessAccount.all
        end

        def show
          render json: @waba
        end

        def create
          @waba = WhatsappBusinessAccount.new(waba_params)
          if @waba.save
            render json: @waba, status: :created
          else
            render json: @waba.errors, status: :unprocessable_entity
          end
        end

        def update
          if @waba.update(waba_params)
            render json: @waba
          else
            render json: @waba.errors, status: :unprocessable_entity
          end
        end

        def destroy
          @waba.destroy
        end

        private

        def set_waba
          @waba = WhatsappBusinessAccount.find(params[:id])
        end

        def waba_params
          params.require(:whatsapp_business_account).permit(
            :store_id, :waba_id, :name, :timezone_id, :currency, 
            :message_template_namespace, :access_token
          )
        end
      end
    end
  end
end
