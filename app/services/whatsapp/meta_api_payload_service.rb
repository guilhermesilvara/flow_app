module Whatsapp
  class MetaApiPayloadService
    def initialize(customer_name:, store_name:, order_number:, delivery_info:, flow_token:)
      @customer_name = customer_name
      @store_name = store_name
      @order_number = order_number
      @delivery_info = delivery_info
      @flow_token = flow_token
    end

    def call
      {
        type: "template",
        template: {
          name: "product_review",
          language: {
            code: "pt_BR"
          },
          components: [
            {
              type: "body",
              parameters: [
                { type: "text", text: @customer_name },    # {{1}}
                { type: "text", text: @store_name },       # {{2}}
                { type: "text", text: @order_number },     # {{3}}
                { type: "text", text: @delivery_info }     # {{4}}
              ]
            },
            {
              type: "button",
              sub_type: "flow",
              index: 0,
              parameters: [
                {
                  type: "action",
                  action: {
                    flow_token: @flow_token
                  }
                }
              ]
            }
          ]
        }
      }
    end
  end
end
