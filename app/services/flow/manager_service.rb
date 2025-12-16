module Flow
  class ManagerService
    attr_reader :session

    def initialize(flow_token: nil, customer: nil, store: nil, product: nil)
      @flow_token = flow_token
      @customer = customer
      @store = store
      @product = product
    end

    def start_session
      return { error: "Missing required params" } unless @customer && @store

      @session = FlowSession.create!(
        customer: @customer,
        store: @store,
        product: @product,
        flow_token: @flow_token || SecureRandom.uuid,
        step: 1,
        status: "pending"
      )
      { success: true, session: @session }
    rescue ActiveRecord::RecordInvalid => e
      { success: false, error: e.message }
    end

    def advance_step(flow_token)
      @session = FlowSession.find_by(flow_token: flow_token)
      return { error: "Session not found" } unless @session

      next_step = @session.step + 1
      # Simple logic: assume max step is 2 for now based on reqs
      new_status = next_step > 2 ? "store_complete" : "pending"

      @session.update!(step: next_step, status: new_status)
      { success: true, session: @session }
    end
  end
end
