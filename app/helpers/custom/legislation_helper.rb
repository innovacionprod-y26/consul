load Rails.root.join("app", "helpers", "legislation_helper.rb")

module Custom
  module LegislationHelper
    def new_legislation_proposal_link_text(process)
      t("legislation.processes.proposals.create")
    end
  end
end
