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

  scenario "Update a debate translation using Malaga labels" do
    debate = create(:debate, author: user)
    debate.update!(title_en: "Title in English", title_es: "Título en español",
                   description_en: "Description in English", description_es: "Descripción en español")

    visit edit_debate_path(debate)

    select "Español", from: "Current language"

    fill_in "Debate title", with: "Título corregido"
    fill_in_ckeditor "Initial debate text", with: "Texto corregido"

    click_button "Save changes"

    expect(page).to have_content "Debate updated successfully"

    visit edit_debate_path(debate)

    expect(page).to have_field "Debate title", with: "Title in English"

    select "Español", from: "Language:"

    expect(page).to have_field "Título de la Propuesta Ciudadana", with: "Título corregido"
    expect(page).to have_ckeditor "Texto inicial de la Propuesta Ciudadana", with: "Texto corregido"
  end
end
