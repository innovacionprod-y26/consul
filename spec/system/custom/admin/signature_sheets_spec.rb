require "rails_helper"

describe "Signature sheets (Málaga)", :admin do
  context "Create through all required_fields_to_verify of the remote census REST API", :remote_census do
    before do
      valid_document = Base64.encode64("12345678Z").gsub("\n", "")

      api = RemoteCensusRestApi
      allow_any_instance_of(api).to receive(:get_response_body) do |_api, _type, document, *|
        if document == valid_document
          { par: { estado: 1 },
            response: { data: { document_number: "-1",
                                date_of_birth: "31/12/1980",
                                postal_code: "28013",
                                district_code: "01",
                                gender: "Varón",
                                name: "William",
                                surname: "Widmore" }}}
        else
          { par: { estado: 0 }}
        end
      end
    end

    scenario "Proposal" do
      proposal = create(:proposal)
      visit new_admin_signature_sheet_path

      select "Citizen proposal", from: "signature_sheet_signable_type"
      fill_in "signature_sheet_signable_id", with: proposal.id
      fill_in "signature_sheet_required_fields_to_verify",
              with: "12345678Z, 31/12/1980, 28013; 99999999Z, 31/12/1980, 28013"
      click_button "Create signature sheet"

      expect(page).to have_content "Signature sheet created successfully"

      visit proposal_path(proposal)

      expect(page).to have_content "1 support"
    end

    scenario "Budget Investment" do
      investment = create(:budget_investment)
      budget = investment.budget
      budget.update!(phase: "selecting")

      visit new_admin_signature_sheet_path

      select "Investment", from: "signature_sheet_signable_type"
      fill_in "signature_sheet_signable_id", with: investment.id
      fill_in "signature_sheet_required_fields_to_verify",
              with: "12345678Z, 31/12/1980, 28013; 99999999Z, 31/12/1980, 28013"
      click_button "Create signature sheet"

      expect(page).to have_content "Signature sheet created successfully"

      visit budget_investment_path(budget, investment)

      expect(page).to have_content "1 support"
    end
  end
end
