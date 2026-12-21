require "rails_helper"

describe "Residence (Málaga)" do
  before do
    create(:geozone)
    allow(I18n.fallbacks).to receive(:[]).and_return([:es])
  end

  def fill_residence_form(document_number: "12345678Z", postal_code: "28013")
    select "DNI", from: "residence_document_type"
    fill_in "residence_document_number", with: document_number
    fill_in "residence_date_of_birth", with: Date.new(1980, 12, 31)
    fill_in "residence_postal_code", with: postal_code
  end

  scenario "Verify resident" do
    login_as(create(:user))

    visit new_residence_path(locale: :es)
    fill_residence_form
    click_button "new_residence_submit"

    expect(page).to have_content "Tu cuenta ya está verificada"
  end

  scenario "Verify resident through the remote census REST API", :remote_census do
    login_as(create(:user))
    allow_any_instance_of(RemoteCensusRestApi).to receive(:get_response_body).and_return(
      par: { estado: 1 },
      response: { data: { document_number: "-1",
                          date_of_birth: "31/12/1980",
                          postal_code: "28013",
                          district_code: "01",
                          gender: "Varón",
                          name: "William",
                          surname: "Widmore" }}
    )

    visit new_residence_path(locale: :es)
    fill_residence_form
    click_button "new_residence_submit"

    expect(page).to have_content "Tu cuenta ya está verificada"
  end

  scenario "When trying to verify a deregistered account old votes are reassigned" do
    erased_user = create(:user, document_number: "12345678Z", document_type: "1", erased_at: Time.current)
    new_user = create(:user)
    debate = create(:debate, title: "Improve everything")
    create(:vote, voter: erased_user, votable: debate)

    login_as(new_user)

    visit debate_path(debate, locale: :es)
    expect(page).to have_css "button[aria-pressed='false']", exact_text: "Estoy de acuerdo"

    visit new_residence_path(locale: :es)
    fill_residence_form
    click_button "new_residence_submit"

    expect(page).to have_content "Tu cuenta ya está verificada"

    visit debate_path(debate, locale: :es)
    expect(page).to have_css "button[aria-pressed='true']", exact_text: "Estoy de acuerdo"
  end

  scenario "Error on postal code not in census" do
    Setting["postal_codes"] = "29001:29999"
    login_as(create(:user))

    visit new_residence_path(locale: :es)
    fill_residence_form(postal_code: "28013")
    click_button "new_residence_submit"

    expect(page).to have_content "Para verificarte debes estar empadronado."
  end

  scenario "Error on census" do
    login_as(create(:user))

    visit new_residence_path(locale: :es)
    fill_residence_form(document_number: "99999999Z")
    click_button "new_residence_submit"

    expect(page).to have_content "El Padrón no pudo verificar tu información"
  end

  scenario "5 tries allowed" do
    login_as(create(:user))

    visit new_residence_path(locale: :es)

    5.times do
      fill_residence_form(document_number: "99999999Z")
      click_button "new_residence_submit"
      expect(page).to have_content "El Padrón no pudo verificar tu información"

      within("#error_explanation") { click_button "Cerrar" }
      expect(page).not_to have_content "El Padrón no pudo verificar tu información"
    end

    click_button "new_residence_submit"
    expect(page).to have_content I18n.t("verification.alert.lock", locale: :es)
    expect(page).to have_current_path(account_path)
  end
end
