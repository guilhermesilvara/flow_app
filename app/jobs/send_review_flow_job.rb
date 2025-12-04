class SendReviewFlowJob < ApplicationJob
  queue_as :default

  def perform(customer_phone, product_name, flow_id, flow_cta="Iniciar Avaliação")
    token = ENV['WHATSAPP_ACCESS_TOKEN']
    phone_id = ENV['WHATSAPP_PHONE_NUMBER_ID']
    
    raise "WHATSAPP_ACCESS_TOKEN environment variable not set" unless token
    raise "WHATSAPP_PHONE_NUMBER_ID environment variable not set" unless phone_id
    
    api_url = "https://graph.facebook.com/v22.0/#{phone_id}/messages"
    
    payload = {
        messaging_product: "whatsapp",
        to: customer_phone,
        type: "template",
        template: {
            name: "review_de_produto", # Template aprovado
            language: { code: "pt_BR" },
            components: [
                { # Componente HEADER (Imagem dinâmica)
                    type: "header",
                    parameters: [
                        {
                            type: "image",
                            image: {
                                link: "https://sualoja.com/imagens/produto_review_123.jpg" # URL pública da imagem
                            }
                        }
                    ]
                },
                { # Componente BODY (Variáveis de texto)
                    type: "body",
                    parameters: [
                        { type: "text", text: "Nome do Cliente" }, 
                        { type: "text", text: "Nome da Sua Loja" } 
                    ]
                },
                { # Componente BUTTON (Inicia o Flow)
                    type: "button",
                    sub_type: "flow",
                    index: 0,
                    parameters: [
                        { type: "payload", payload: "review_for_#{product_name}" },
                        { type: "flow_action", 
                          flow_id: flow_id, # ID do Flow
                          flow_message_version: "3.0",
                          flow_cta: flow_cta 
                        }
                    ]
                }
            ]
        }
    }

    response = Faraday.post(api_url, payload.to_json, {
        'Content-Type' => 'application/json',
        'Authorization' => "Bearer #{token}"
    })

    unless response.success?
        Rails.logger.error("WhatsApp API Error: #{response.status} - #{response.body}")
        raise "WhatsApp API failed to send message." 
    end
  end
end