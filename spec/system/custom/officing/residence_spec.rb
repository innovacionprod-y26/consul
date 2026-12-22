require "rails_helper"

describe "Residence (Málaga)", :with_frozen_time do
  let(:officer) { create(:poll_officer) }

  before do
    create(:poll_officer_assignment, officer: officer)
    login_through_form_as_officer(officer)
    visit officing_root_path
  end

  def fill_in_officing_residence(document_number: "12345678Z")
    within("#side_menu") { click_link "Validate document" }

    select "DNI", from: "residence_document_type"
    fill_in "residence_document_number", with: document_number
  end

  scenario "Year of birth is not checked against the census" do
    within("#side_menu") { click_link "Validate document" }

    select "DNI", from: "residence_document_type"
    fill_in "residence_document_number", with: "12345678Z"
    fill_in "residence_year_of_birth", with: "1981"

    click_button "Validate document"

    expect(page).to have_content "Document verified with Census"
  end

  context "With remote census REST API", :remote_census do
    scenario "Verify voter with date of birth and postal code" do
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

      fill_in_officing_residence
      fill_in "Date of birth", with: Date.new(1980, 12, 31)
      fill_in "residence_postal_code", with: "28013"

      click_button "Validate document"

      expect(page).to have_content "Document verified with Census"
    end
  end
end
