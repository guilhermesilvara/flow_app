module Api
  module V1
    module Whatsapp
      class PhoneNumbersController < ApplicationController
        before_action :set_waba_for_sync, only: [:sync]

        def index
          render json: WhatsappPhoneNumber.all
        end

        def show
          render json: WhatsappPhoneNumber.find(params[:id])
        end

        def sync
          service = ::Whatsapp::AccountService.new(@waba)
          service.sync_phone_numbers
          render json: @waba.whatsapp_phone_numbers
        rescue => e
          render json: { error: e.message }, status: :unprocessable_entity
        end

        private

        def set_waba_for_sync
          # Assuming we pass waba_id param to identify which account to sync
          @waba = WhatsappBusinessAccount.find(params[:whatsapp_business_account_id])
        end
      end
    end
  end
end
