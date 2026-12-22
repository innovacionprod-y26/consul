require "rails_helper"

describe "Executions (Málaga)" do
  let(:budget)  { create(:budget, :finished) }
  let(:group)   { create(:budget_group, budget: budget) }
  let(:heading) { create(:budget_heading, group: group) }

  let!(:investment1) { create(:budget_investment, :winner,       heading: heading) }
  let!(:investment2) { create(:budget_investment, :winner,       heading: heading) }
  let!(:investment3) { create(:budget_investment, :incompatible, heading: heading) }
  let!(:investment4) { create(:budget_investment, :winner,       heading: heading) }

  # The "See results" link opens the results in a new tab
  def visit_results_in_new_tab
    visit budget_path(budget)
    new_window = window_opened_by { click_link "See results" }
    switch_to_window new_window
  end

  scenario "only displays investments with milestones" do
    create(:milestone, milestoneable: investment1)

    visit_results_in_new_tab

    expect(page).to have_content(investment1.title)
    expect(page).to have_content(investment2.title)
    expect(page).to have_content(investment4.title)

    visit budget_executions_path(budget)

    expect(page).not_to have_content(investment2.title)
    expect(page).not_to have_content(investment3.title)
    expect(page).not_to have_content(investment4.title)
    expect(page).to have_content(investment1.title)
  end

  scenario "Do not display headings with no winning investments for selected status" do
    create(:milestone, milestoneable: investment1)

    empty_group   = create(:budget_group, budget: budget)
    empty_heading = create(:budget_heading, group: empty_group, price: 1000)

    visit_results_in_new_tab

    expect(page).to have_content(heading.name)
    expect(page).to have_content(empty_heading.name)

    visit budget_executions_path(budget)

    expect(page).to have_content(heading.name)
    expect(page).not_to have_content(empty_heading.name)
  end
end
