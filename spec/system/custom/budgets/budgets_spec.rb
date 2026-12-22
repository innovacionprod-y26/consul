require "rails_helper"

describe "Budgets (Málaga)" do
  let(:budget) { create(:budget) }

  scenario "Main link opens the defined URL in a new tab" do
    budget.update!(main_link_text: "See other budgets!", main_link_url: budgets_path)

    visit budget_path(budget)
    new_window = window_opened_by { click_link "See other budgets!" }

    within_window(new_window) do
      expect(page).to have_current_path budgets_path
    end
  end
end
