class WhatsappFlow < ApplicationRecord
  belongs_to :whatsapp_business_account

  validates :flow_id, presence: true, uniqueness: true
  validates :name, presence: true
  validates :status, presence: true
end
