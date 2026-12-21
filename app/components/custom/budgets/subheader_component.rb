class Budgets::SubheaderComponent < ApplicationComponent; end

load Rails.root.join("app", "components", "budgets", "subheader_component.rb")

class Budgets::SubheaderComponent
  delegate :current_user, :link_to_signin, :link_to_signup, :link_to_verify_account, :can?, to: :helpers
  attr_reader :budget

  def initialize(budget)
    @budget = budget
  end
end
