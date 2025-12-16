module Ai
  class ConversationService
    def initialize(store:, conversation: nil)
      @store = store
      @conversation = conversation
    end

    def generate_initial_prompt(rating)
      # Simulating AI generation or template selection based on rating and store context
      system_instruction = @store.system_prompt || "You are a helpful assistant."

      # In a real scenario, this would call OpenAI/Gemini
      # For now, deterministic logic as placeholders for 'AI'
      response_text = if rating >= 4
        "Obrigado pela sua avaliação de #{rating} estrelas! Ficamos muito felizes. O que você mais gostou na sua experiência?"
      else
        "Obrigado pelo seu feedback. Sentimos muito que não tenha sido perfeito (Nota: #{rating}). O que poderíamos ter feito melhor?"
      end

      response_text
    end

    def process_reply(message_content, history)
      # Simulating RAG / AI processing
      # Detect transition intents via keyword matching or simulated AI decision

      store_context = @store.ai_config # Mock method or column

      # Mock AI Decision logic
      transition_detected = message_content.downcase.include?("nada") || message_content.length > 10

      if transition_detected
        {
          response: "Entendi, muito obrigado! E sobre a nossa loja física/site, como foi o atendimento?",
          command: :transition_to_store
        }
      else
        {
          response: "Pode me contar mais detalhes sobre o produto?",
          command: :continue
        }
      end
    end
  end
end
