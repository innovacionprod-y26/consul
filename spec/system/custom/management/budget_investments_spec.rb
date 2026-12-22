require "rails_helper"

describe "Budget Investments (Málaga)" do
  let(:manager) { create(:manager) }
  let(:budget)  { create(:budget, :selecting, name: "2033", slug: "budget_slug") }
  let(:group)   { create(:budget_group, budget: budget, name: "Whole city") }
  let(:heading) { create(:budget_heading, group: group, name: "Health") }
  let(:user)    { create(:user, :level_two) }

  context "Create" do
    before { heading.budget.update(phase: "accepting") }

    scenario "Creating budget investments on behalf of someone, selecting a budget" do
      login_managed_user(user)
      login_as_manager(manager)
      click_link "Create budget investment"
      within "#budget_#{budget.id}" do
        click_link "Create budget investment"
      end

      within(".account-info") do
        expect(page).to have_content "Identified as"
        expect(page).to have_content user.username
        expect(page).to have_content user.email
        expect(page).to have_content user.document_number
      end

      fill_in_new_investment_title with: "Build a park in my neighborhood"
      fill_in_ckeditor "Description", with: "There is no parks here..."
      fill_in "budget_investment_location", with: "City center"
      fill_in "budget_investment_organization_name", with: "T.I.A."
      fill_in "budget_investment_tag_list", with: "green"

      choose "budget_investment_category_parques_infantiles_instalacion"
      click_button "Create Investment"

      expect(page).to have_content "Budget Investment created successfully."

      expect(page).to have_content "Health"
      expect(page).to have_content "Build a park in my neighborhood"
      expect(page).to have_content "There is no parks here..."
      expect(page).to have_content "City center"
      expect(page).to have_content "T.I.A."
      expect(page).to have_content "green"
      expect(page).to have_content user.name
      expect(page).to have_content I18n.l(budget.created_at.to_date)
    end
  end
end
