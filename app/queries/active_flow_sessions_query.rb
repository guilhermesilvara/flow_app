class ActiveFlowSessionsQuery
  def self.call(relation = FlowSession.all)
    relation.where(status: [ "pending", "product_complete" ])
            .where("updated_at > ?", 24.hours.ago)
            .order(updated_at: :desc)
  end
end
