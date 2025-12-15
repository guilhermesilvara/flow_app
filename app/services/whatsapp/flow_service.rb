module Whatsapp
  class FlowService
    def initialize(waba)
      @waba = waba
      @client = Whatsapp::Client.new(@waba.access_token)
    end

    def list_flows
      # GET /<waba_id>/flows
      data = @client.get("#{@waba.waba_id}/flows")
      
      return unless data['data']

      data['data'].each do |flow_data|
        flow = @waba.whatsapp_flows.find_or_initialize_by(flow_id: flow_data['id'])
        flow.update!(
          name: flow_data['name'],
          status: flow_data['status'],
          categories: flow_data['categories'],
          validation_errors: flow_data['validation_errors']
        )
      end
    end

    def create_flow(name:, categories: ["OTERS"])
      # POST /<waba_id>/flows
      payload = {
        name: name,
        categories: categories
      }
      
      response = @client.post("#{@waba.waba_id}/flows", payload)
      
      @waba.whatsapp_flows.create!(
        flow_id: response['id'],
        name: name,
        status: 'DRAFT',
        categories: categories
      )
    end

    def publish_flow(flow_id)
      # POST /<flow_id>/publish
      @client.post("#{flow_id}/publish")
      
      flow = @waba.whatsapp_flows.find_by(flow_id: flow_id)
      flow&.update(status: 'PUBLISHED')
    end
    
    def deprecate_flow(flow_id)
      # POST /<flow_id>/deprecate
      @client.post("#{flow_id}/deprecate")
      
      flow = @waba.whatsapp_flows.find_by(flow_id: flow_id)
      flow&.update(status: 'DEPRECATED')
    end
  end
end
