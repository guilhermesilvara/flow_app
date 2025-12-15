module Ai
  module Providers
    class OpenAi < Base
      def chat(content:, system_prompt:, context_data: nil)
        client = OpenAI::Client.new(access_token: @config['api_key'] || ENV['OPENAI_ACCESS_TOKEN'])
        model = @config['model'] || 'gpt-4o'
        
        messages = [{ role: 'system', content: system_prompt }]
        
        if context_data.present?
          messages << { role: 'system', content: "Context: #{context_data.to_json}" }
        end
        
        # content here is expected to be an array of hashes {local_role: '...', content: '...'} 
        # but to keep it compatible with existing service logic let's allow it to be flexible.
        # Actually better: The service builds the messages array.
        # But wait, different providers have different message structures.
        # Refinement: Let the service provide the conversation history.
        
        # Let's stick to the interface:
        # chat(messages_history)
        
        # Re-evaluating the interface based on the existing service which builds messages.
        # The existing service builds an array of { role: ..., content: ... }.
        # OpenAI expects that exactly.
        # Gemini expects parts: [{ text: ... }].
        
        # So I should pass the raw ingredients: 
        # system_prompt, context_data, and the active record conversation/messages.
        
        # Let's adjust the Base interface in my mind, but for now implementing what was planned.
        # Actually, `content` argument in my plan was ambiguous.
        
        # Let's change the interface to `generate_response(conversation:)` 
        # and let the provider handle the message history formatting.
        
        raise "This class expects the conversation object (or message history) handling inside." unless content.is_a?(Array)

        # Assuming `content` is the array of messages already formatted for OpenAI by the service?
        # No, that defeats the purpose of Strategy if the Service has to know how to format for OpenAI.
        
        # Better Strategy:
        # Service calls: provider.generate_response(conversation)
        
        # I'll update the plan in my head.
        # But for this file write, I will write the implementation that assumes `content` is the list of messages 
        # and `system_prompt` is separate. 
        # Wait, if I do that, the Service still constructs OpenAI style messages.
        
        # Let's try to be generic. 
        # Input: `conversation` object.
        
        response = client.chat(
          parameters: {
            model: model,
            messages: normalize_messages(content, system_prompt, context_data)
          }
        )
        
        response.dig("choices", 0, "message", "content")
      end

      private

      def normalize_messages(messages, system_prompt, context_data)
        msgs = [{ role: "system", content: system_prompt }]
        if context_data.present?
          msgs << { role: "system", content: "Context: #{context_data.to_json}" }
        end
        msgs.concat(messages)
        msgs
      end
    end
  end
end
