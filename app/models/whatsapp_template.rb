class WhatsappTemplate < ApplicationRecord
  belongs_to :whatsapp_business_account

  validates :template_id, presence: true, uniqueness: true
  validates :name, presence: true
  validates :language, presence: true
  validates :status, presence: true
end
