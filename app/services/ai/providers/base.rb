module Ai
  module Providers
    class Base
      def initialize(config)
        @config = config
      end

      def chat(content:, system_prompt:, context_data: nil)
        raise NotImplementedError
      end
    end
  end
end
