require 'rails_helper'

RSpec.describe Ai::ConversationService do
  let(:store) { create(:store) }
  let(:conversation) { create(:conversation, store: store) }
  let(:service) { described_class.new(store: store, conversation: conversation) }

  describe '#generate_initial_prompt' do
    it 'returns a positive message for high rating' do
      msg = service.generate_initial_prompt(5)
      expect(msg).to include("Obrigado pela sua avaliação de 5 estrelas")
    end

    it 'returns a constructive message for low rating' do
      msg = service.generate_initial_prompt(2)
      expect(msg).to include("Sentimos muito que não tenha sido perfeito")
    end
  end

  describe '#process_reply' do
    it 'detects nothing to switch context' do
      result = service.process_reply("Não tenho nada a declarar", [])
      expect(result[:command]).to eq(:transition_to_store)
      expect(result[:response]).to include("sobre a nossa loja")
    end

    it 'continues conversation for detailed feedback' do
      result = service.process_reply("Bom", []) # Short string < 10 chars
      expect(result[:command]).to eq(:continue)
      expect(result[:response]).to include("contar mais detalhes")
    end
  end
end
