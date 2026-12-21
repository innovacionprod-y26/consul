require "rails_helper"

describe "Emails (Málaga)" do
  let(:author) { create(:user, :level_two) }
  let(:budget) { create(:budget) }

  before do
    reset_mailer
    create(:budget_heading, name: "More hospitals", budget: budget)
  end

  scenario "Investment created" do
    login_as(author)
    visit new_budget_investment_path(budget_id: budget.id)

    fill_in_new_investment_title with: "Build a hospital"
    fill_in_ckeditor "Description", with: "We have lots of people that require medical attention"
    check "budget_investment_terms_of_service"
    choose_budget_investment_category

    click_button "Create Investment"
    expect(page).to have_content "Budget Investment created successfully"

    email = open_last_email

    expect(email).to have_subject("Thank you for creating an investment!")
    expect(email).to deliver_to(author.email)
    expect(email).to have_body_text(author.name)
    expect(email).to have_body_text("Build a hospital")
    expect(email).to have_body_text(budget.name)
    expect(email).to have_body_text(budget_path(budget))
  end
end
