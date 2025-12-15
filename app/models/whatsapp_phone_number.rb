class WhatsappPhoneNumber < ApplicationRecord
  belongs_to :whatsapp_business_account

  validates :phone_number_id, presence: true, uniqueness: true
  validates :display_phone_number, presence: true
end
