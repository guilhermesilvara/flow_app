class Conversation < ApplicationRecord
  belongs_to :customer
  belongs_to :store
  has_many :messages, dependent: :destroy
end
