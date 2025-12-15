module Ai
  module Providers
    class Gemini < Base
      def chat(content:, system_prompt:, context_data: nil)
        # Gem 'gemini-ai' usage:
        # client = Gemini.new(credentials: { service: 'vertex-ai-api', region: 'us-central1', ... })
        # OR simple API key if using Google AI Studio:
        # client = Gemini.new(credentials: { service: 'generative-language-api', api_key: '...' })
        
        api_key = @config['api_key'] || ENV['GEMINI_API_KEY']
        
        client = ::Gemini.new(
          credentials: {
            service: 'generative-language-api',
            api_key: api_key
          },
          options: { model: @config['model'] || 'gemini-pro', server_sent_events: true }
        )

        # Gemini logic:
        # client.stream_generate_content({ contents: { role: 'user', parts: { text: 'hi' } } })
        
        # Construct payload
        full_prompt = build_prompt(content, system_prompt, context_data)
        
        # Simple non-stream call
        result = client.generate_content(
          {
            contents: full_prompt
          }
        )
        
        # Result parsing depends on gemini-ai gem response structure
        # Validating structure usually: result[0]['candidates'][0]['content']['parts'][0]['text']
        # Or check gem documentation/source if needed. 
        # Assuming standard structure for now.
        
        return result.map { |r| r.dig('candidates', 0, 'content', 'parts', 0, 'text') }.join("\n") if result.is_a?(Array)
        result.dig('candidates', 0, 'content', 'parts', 0, 'text')
      rescue => e
        Rails.logger.error("Gemini Error: #{e.message}")
        raise e
      end

      private

      def build_prompt(messages, system_prompt, context_data)
        # Gemini roles: 'user', 'model' (assistant). System prompt is often just prepended to user or setup.
        # Start with system prompt in the first turn or separate.
        
        contents = []
        
        # System instructions as user message or system instruction if supported by model (gemini-1.5-pro supports system_instruction)
        # For compatibility with older gemini-pro, we often prepend to first user message.
        # But let's try to simulate chat history.
        
        intro = system_prompt
        if context_data.present?
          intro += "\n\nContext: #{context_data.to_json}"
        end

        # We need to ensure alternating user/model roles for Gemini mostly.
        # And the first message should be 'user'.
        
        # messages is array of { role: 'user'/'assistant', content: '...' }
        
        setup_done = false
        
        messages.each_with_index do |msg, i|
          role = msg[:role] == 'assistant' ? 'model' : 'user'
          text = msg[:content]
          
          if i == 0 && role == 'user'
             text = "#{intro}\n\n#{text}"
             setup_done = true
          elsif i == 0 && role == 'model'
             # Edge case: conversation starts with assistant? 
             # Prepend a user message with instructions?
             contents << { role: 'user', parts: { text: intro } }
             setup_done = true
          end
          
          contents << { role: role, parts: { text: text } }
        end
        
        unless setup_done
           # If no messages yet?
           contents << { role: 'user', parts: { text: intro } }
        end
        
        contents
      end
    end
  end
end
