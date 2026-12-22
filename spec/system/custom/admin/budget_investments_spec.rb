require "rails_helper"

describe "Admin budget investments (Málaga)", :admin do
  let(:budget) { create(:budget) }

  context "Selecting csv", :no_js do
    scenario "Downloading CSV file with description and author email" do
      admin = create(:administrator, user: create(:user, username: "Admin"))
      valuator = create(:valuator, user: create(:user, username: "Valuator"))
      valuator_group = create(:valuator_group, name: "Valuator Group")
      budget_group = create(:budget_group, name: "Budget Group", budget: budget)
      first_heading = create(:budget_heading, group: budget_group, name: "Budget Heading")
      second_heading = create(:budget_heading, group: budget_group, name: "Other Heading")
      first_investment = create(:budget_investment, :feasible, :selected, title: "Le Investment",
                                                                          description: "<p>Le desc</p>",
                                                                          budget: budget, group: budget_group,
                                                                          heading: first_heading,
                                                                          cached_votes_up: 88, price: 99,
                                                                          valuators: [],
                                                                          valuator_groups: [valuator_group],
                                                                          administrator: admin,
                                                                          visible_to_valuators: true)
      second_investment = create(:budget_investment, :unfeasible, title: "Alt Investment",
                                                                  description: "Alt description",
                                                                  budget: budget, group: budget_group,
                                                                  heading: second_heading,
                                                                  cached_votes_up: 66, price: 88,
                                                                  valuators: [valuator],
                                                                  valuator_groups: [],
                                                                  visible_to_valuators: false)

      visit admin_budget_budget_investments_path(budget)

      click_link "Download current selection"

      header = page.response_headers["Content-Disposition"]
      expect(header).to match(/^attachment/)
      expect(header).to match(/filename="budget_investments.csv"/)

      csv_contents = "ID,Title,Description,Supports,Administrator,Valuator,Valuation Group," \
                     "Scope of operation,Feasibility,Val. Fin.,Selected,Show to valuators," \
                     "Author username,Email\n" \
                     "#{first_investment.id},Le Investment,Le desc,88,Admin,-,Valuator Group," \
                     "Budget Heading,Feasible (€99),Yes,Yes,Yes," \
                     "#{first_investment.author.username},#{first_investment.author.email}\n" \
                     "#{second_investment.id},Alt Investment,Alt description,66,No admin assigned," \
                     "Valuator,-,Other Heading,Unfeasible,No,No,No," \
                     "#{second_investment.author.username},#{second_investment.author.email}\n"

      expect(page.body).to eq(csv_contents)
    end
  end
end
