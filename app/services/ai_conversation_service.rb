class AiConversationService
  def initialize(conversation)
    @conversation = conversation
    @store = conversation.store
    @config = @store.ai_config || { 'provider' => 'openai' } # Fallback
  end

  def call
    provider = provider_class.new(@config)
    
    system_prompt = @store.system_prompt.presence || "You are a helpful assistant."
    context_data = @conversation.context_data
    messages = build_message_history
    
    provider.chat(
      content: messages, 
      system_prompt: system_prompt, 
      context_data: context_data
    )
  end

  private

  def provider_class
    case @config['provider']
    when 'gemini'
      Ai::Providers::Gemini
    else
      Ai::Providers::OpenAi
    end
  end

  def build_message_history
    # Returns generic format: [{ role: 'user'/'assistant', content: '...' }]
    @conversation.messages.order(:created_at).map do |m|
      { role: m.role, content: m.content }
    end
  end
end
