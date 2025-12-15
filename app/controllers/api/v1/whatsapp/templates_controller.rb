module Api
  module V1
    module Whatsapp
      class TemplatesController < ApplicationController
        before_action :set_waba, only: [:create, :sync]

        def index
          # Optionally filter by waba_id if provided
          if params[:whatsapp_business_account_id]
            render json: WhatsappTemplate.where(whatsapp_business_account_id: params[:whatsapp_business_account_id])
          else
            render json: WhatsappTemplate.all
          end
        end

        def show
          render json: WhatsappTemplate.find(params[:id])
        end

        def create
          service = ::Whatsapp::TemplateService.new(@waba)
          template = service.create_template(
            name: params[:name],
            category: params[:category],
            components: params[:components], # Expecting JSON components
            language: params[:language] || 'en_US'
          )
          render json: template, status: :created
        rescue => e
          render json: { error: e.message }, status: :unprocessable_entity
        end

        def sync
          service = ::Whatsapp::TemplateService.new(@waba)
          service.sync_templates
          render json: @waba.whatsapp_templates
        rescue => e
          render json: { error: e.message }, status: :unprocessable_entity
        end
        
        def destroy
          template = WhatsappTemplate.find(params[:id])
          service = ::Whatsapp::TemplateService.new(template.whatsapp_business_account)
          service.delete_template(template.name)
          head :no_content
        rescue => e
          render json: { error: e.message }, status: :unprocessable_entity
        end

        private

        def set_waba
          @waba = WhatsappBusinessAccount.find(params[:whatsapp_business_account_id])
        end
      end
    end
  end
end
