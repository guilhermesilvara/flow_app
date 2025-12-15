class AiConversationService
  def initialize(conversation)
    @conversation = conversation
    @client = OpenAI::Client.new
  end

  def call
    response = @client.chat(
      parameters: {
        model: "gpt-4o",
        messages: build_messages
      }
    )
    
    response.dig("choices", 0, "message", "content")
  end

  private

  def build_messages
    system_prompt = @conversation.store.system_prompt.presence || "You are a helpful assistant."
    
    msgs = [{ role: "system", content: system_prompt }]
    
    # Context data can provide RAG info
    if @conversation.context_data.present?
      msgs << { role: "system", content: "Context: #{@conversation.context_data.to_json}" }
    end

    @conversation.messages.order(:created_at).each do |m|
      msgs << { role: m.role, content: m.content }
    end
    
    msgs
  end
end
