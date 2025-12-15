module Whatsapp
  class TemplateService
    def initialize(waba)
      @waba = waba
      @client = Whatsapp::Client.new(@waba.access_token)
    end

    def sync_templates
      # GET /<waba_id>/message_templates
      data = @client.get("#{@waba.waba_id}/message_templates")
      
      return unless data['data']

      data['data'].each do |tpl_data|
        template = @waba.whatsapp_templates.find_or_initialize_by(template_id: tpl_data['id'])
        template.update!(
          name: tpl_data['name'],
          language: tpl_data['language'],
          status: tpl_data['status'],
          category: tpl_data['category'],
          components: tpl_data['components']
        )
      end
    end

    def create_template(name:, category:, components:, language: 'en_US')
      # POST /<waba_id>/message_templates
      payload = {
        name: name,
        category: category,
        components: components,
        language: language,
        allow_category_change: true
      }
      
      response = @client.post("#{@waba.waba_id}/message_templates", payload)
      
      # Should sync immediately or just create local record?
      # Let's create local record from response 'id'
      @waba.whatsapp_templates.create!(
        template_id: response['id'],
        name: name,
        language: language,
        status: 'PENDING', # Initially pending
        category: category,
        components: components
      )
    end

    def delete_template(name)
      # DELETE /<waba_id>/message_templates?name=...
      # Note: API uses name for deletion, not ID usually for templates endpoint v21.0
      @client.delete("#{@waba.waba_id}/message_templates", { name: name })
      
      template = @waba.whatsapp_templates.find_by(name: name)
      template&.destroy
    end
  end
end
