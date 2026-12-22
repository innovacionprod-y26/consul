require "rails_helper"

describe "Home (Málaga)" do
  scenario "Welcome message links to the city council website" do
    visit root_path

    expect(page).to have_link "www.malaga.eu"
    expect(page).to have_css "a[alt='Ayuntamiento de Málaga'], img[alt='Ayuntamiento de Málaga']"
  end
end
