module Api
  module V1
    class ConversationsController < ApplicationController
      before_action :set_conversation, only: %i[show update]

      # GET /api/v1/conversations
      def index
        @conversations = Conversation.limit(50)
        render json: @conversations
      end

      # GET /api/v1/conversations/1
      def show
        render json: @conversation, include: :messages
      end

      # POST /api/v1/conversations
      def create
        @conversation = Conversation.new(conversation_params)

        if @conversation.save
          render json: @conversation, status: :created
        else
          render json: @conversation.errors, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/conversations/1
      def update
        if @conversation.update(conversation_params)
          render json: @conversation
        else
          render json: @conversation.errors, status: :unprocessable_entity
        end
      end

      private

      def set_conversation
        @conversation = Conversation.find(params[:id])
      end

      def conversation_params
        params.require(:conversation).permit(:customer_id, :store_id, :status, context_data: {})
      end
    end
  end
end
