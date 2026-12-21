require "rails_helper"

describe "Public area translatable records (Málaga)" do
  let(:user) { create(:user, :in_census) }
  let(:budget) { create(:budget_heading, name: "Everywhere").group.budget }

  before do
    Setting["feature.translation_interface"] = true
    login_as(user)
  end

  scenario "Add multiple translations at once" do
    visit new_budget_investment_path(budget)

    fill_in_new_investment_title with: "My awesome project"
    fill_in_ckeditor "Description", with: "Everything is awesome!"

    select "Français", from: "Add language"
    fill_in_new_investment_title with: "Titre en Français"
    fill_in_ckeditor "Description", with: "Contenu en Français"

    check "budget_investment_terms_of_service"
    choose_budget_investment_category
    click_button "Create Investment"

    expect(page).to have_content "Budget Investment created successfully"
  end

  scenario "Add a translation for a locale with non-underscored name" do
    visit new_budget_investment_path(budget)
    click_link "Remove language"
    select "Português brasileiro", from: "Add language"
    fill_in_new_investment_title with: "Titre en Français"
    fill_in_ckeditor "Description", with: "Contenu en Français"

    check "budget_investment_terms_of_service"
    choose_budget_investment_category
    click_button "Create Investment"

    expect(page).to have_content "Budget Investment created successfully"
  end
end
