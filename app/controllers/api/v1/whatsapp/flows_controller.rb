module Api
  module V1
    module Whatsapp
      class FlowsController < ApplicationController
        before_action :set_waba, only: [:create, :sync]
        before_action :set_flow, only: [:publish, :deprecate, :show]

        def index
          if params[:whatsapp_business_account_id]
            render json: WhatsappFlow.where(whatsapp_business_account_id: params[:whatsapp_business_account_id])
          else
            render json: WhatsappFlow.all
          end
        end

        def show
          render json: @flow
        end

        def create
          service = ::Whatsapp::FlowService.new(@waba)
          flow = service.create_flow(
            name: params[:name],
            categories: params[:categories] || ["OTERS"]
          )
          render json: flow, status: :created
        rescue => e
          render json: { error: e.message }, status: :unprocessable_entity
        end

        def sync
          service = ::Whatsapp::FlowService.new(@waba)
          service.list_flows # This syncs logic
          render json: @waba.whatsapp_flows
        rescue => e
          render json: { error: e.message }, status: :unprocessable_entity
        end

        def publish
          service = ::Whatsapp::FlowService.new(@flow.whatsapp_business_account)
          service.publish_flow(@flow.flow_id)
          render json: @flow.reload
        rescue => e
          render json: { error: e.message }, status: :unprocessable_entity
        end

        def deprecate
          service = ::Whatsapp::FlowService.new(@flow.whatsapp_business_account)
          service.deprecate_flow(@flow.flow_id)
          render json: @flow.reload
        rescue => e
          render json: { error: e.message }, status: :unprocessable_entity
        end

        private

        def set_waba
          @waba = WhatsappBusinessAccount.find(params[:whatsapp_business_account_id])
        end

        def set_flow
          @flow = WhatsappFlow.find(params[:id])
        end
      end
    end
  end
end
