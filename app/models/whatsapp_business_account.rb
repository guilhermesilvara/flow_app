class WhatsappBusinessAccount < ApplicationRecord
  belongs_to :store
  has_many :whatsapp_phone_numbers, dependent: :destroy
  has_many :whatsapp_templates, dependent: :destroy
  has_many :whatsapp_flows, dependent: :destroy

  validates :waba_id, presence: true, uniqueness: true
  validates :name, presence: true
end
