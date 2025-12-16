class SendProductReviewJob < ApplicationJob
  queue_as :default

  def perform(customer_id:, store_id:, product_id:, order_data:)
    customer = Customer.find(customer_id)
    store = Store.find(store_id)
    product = Product.find_by(id: product_id) # Optional

    # 1. Create Flow Session
    manager = Flow::ManagerService.new(
      customer: customer,
      store: store,
      product: product
    )

    result = manager.start_session

    unless result[:success]
      Rails.logger.error("Failed to start FlowSession: #{result[:error]}")
      return
    end

    session = result[:session]

    # 2. Build Payload
    payload_service = Whatsapp::MetaApiPayloadService.new(
      customer_name: customer.name,
      store_name: store.name,
      order_number: order_data[:order_number],
      delivery_info: order_data[:delivery_info],
      flow_token: session.flow_token
    )

    payload = payload_service.call

    # 3. Simulate Sending (or use real sender if available)
    # Assuming Whatsapp::SenderService exists or we log it for now as per plan
    # simulating call:
    Rails.logger.info("Sending Flow to #{customer.phone_number} with payload: #{payload}")

    # Ideally: Whatsapp::SenderService.new(payload).send(customer.phone_number)
  end
end
