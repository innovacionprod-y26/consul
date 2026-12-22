require "rails_helper"

describe "Custom information texts (Málaga)", :admin do
  # The custom debates index renders the help section twice and the proposals index has none
  scenario "Show custom texts instead of default ones" do
    debate_key = "debates.index.section_footer.title"

    visit admin_site_customization_information_texts_path(tab: "debates")
    fill_in "contents[content_#{debate_key}]values[value_en]", with: "Custom help with debates"
    click_button "Save"

    expect(page).to have_content "Translation updated successfully"

    visit debates_path

    within first("#section_help") do
      expect(page).to have_content "Custom help with debates"
      expect(page).not_to have_content "Help with debates"
    end
  end

  scenario "Remove a translation" do
    create(:i18n_content, key: "debates.index.featured_debates",
                          value_en: "Custom featured",
                          value_es: "Destacar personalizado")

    visit admin_site_customization_information_texts_path(tab: "debates")

    select "Español", from: "Current language"

    expect(page).to have_field "debates.index.featured_debates", with: "Destacar personalizado"

    click_link "Remove language"
    click_button "Save"

    expect(page).to have_content "Translation updated successfully"
    expect(page).to have_select "Current language", options: ["English"]
    expect(page).not_to have_field "debates.index.featured_debates"
  end
end
