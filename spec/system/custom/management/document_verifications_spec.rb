require "rails_helper"

describe "DocumentVerifications (Málaga)" do
  context "Remote census REST API", :remote_census do
    scenario "Verifying a user which exists in the census but not in the db allows sending an email" do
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

      login_as_manager
      visit management_document_verifications_path
      fill_in "document_verification_document_number", with: "12345678Z"
      fill_in "Date of birth", with: Date.new(1980, 12, 31)
      fill_in "document_verification_postal_code", with: "28013"
      click_button "Check document"

      expect(page).to have_content "Please introduce the email used on the account"
    end
  end
end
