require "rails_helper"

describe "Results (Málaga)" do
  let(:budget)  { create(:budget, :finished) }
  let(:group)   { create(:budget_group, budget: budget) }
  let(:heading) { create(:budget_heading, group: group, price: 1000) }

  before do
    create(:budget_investment, :selected, title: "First selected",
                                          heading: heading, price: 200, ballot_lines_count: 900)
    create(:budget_investment, :selected, title: "Second selected",
                                          heading: heading, price: 300, ballot_lines_count: 800)
    create(:budget_investment, :incompatible, title: "Incompatible investment",
                                              heading: heading, price: 500, ballot_lines_count: 700)
    create(:budget_investment, :selected, title: "Exceeding price",
                                          heading: heading, price: 600, ballot_lines_count: 600)

    Budget::Result.new(budget, heading).calculate_winners
  end

  # The "See results" link opens the results in a new tab
  def visit_results_in_new_tab
    visit budget_path(budget)
    new_window = window_opened_by { click_link "See results" }
    switch_to_window new_window
  end

  scenario "Diplays winner investments" do
    create(:budget_heading, group: group)

    visit_results_in_new_tab

    expect(page).to have_css "a.is-active", text: heading.name

    within("#budget-investments-compatible") do
      expect(page).to have_content "First selected"
      expect(page).to have_content "Second selected"
      expect(page).not_to have_content "Incompatible investment"
      expect(page).not_to have_content "Exceeding price"

      expect("First selected").to appear_before("Second selected")
    end
  end

  scenario "Show non winner & incompatible investments" do
    visit_results_in_new_tab
    click_link "Show all"

    within("#budget-investments-compatible") do
      expect(page).to have_content "First selected"
      expect(page).to have_content "Second selected"
      expect(page).to have_content "Exceeding price"

      expect("First selected").to appear_before("Second selected")
      expect("Second selected").to appear_before("Exceeding price")
    end

    within("#budget-investments-incompatible") do
      expect(page).to have_content "Incompatible"
    end
  end

  scenario "No incompatible investments" do
    Budget::Investment.incompatible.first.update!(incompatible: false, title: "Compatible investment")

    visit_results_in_new_tab

    expect(page).to have_content "First selected"
    expect(page).to have_content "Second selected"
    expect(page).to have_content "Compatible investment"
    expect(page).not_to have_content "Exceeding price"

    click_link "Show all"

    expect(page).to have_content "Exceeding price"
    expect(page).not_to have_content "Incompatibles"
  end
end
