require "rails_helper"

describe "Voter (Málaga)", :with_frozen_time do
  let(:poll) { create(:poll) }
  let!(:question) { create(:poll_question, :yes_no, poll: poll, title: "Is this question stupid?") }
  let(:booth) { create(:poll_booth) }
  let(:officer) { create(:poll_officer) }

  before do
    create(:geozone, :in_census)
    create(:poll_shift, officer: officer, booth: booth, date: Date.current, task: :vote_collection)
    create(:poll_officer_assignment, officer: officer, poll: poll, booth: booth)
  end

  scenario "Voting in poll and then verifying account in one step" do
    user = create(:user)

    login_through_form_as_officer(officer)
    vote_for_poll_via_booth

    logout
    login_as user
    visit account_path
    click_link "Verify my account"

    select "DNI", from: "residence_document_type"
    fill_in "residence_document_number", with: "12345678Z"
    fill_in "residence_date_of_birth", with: Date.new(1980, 12, 31)
    fill_in "residence_postal_code", with: "28013"
    click_button "new_residence_submit"

    expect(page).to have_content "Your account is already verified"

    visit poll_path(poll)

    within_fieldset "Is this question stupid?" do
      expect(page).to have_field "Yes", type: :radio, disabled: true
      expect(page).to have_field "No", type: :radio, disabled: true
    end

    expect(page).to have_content "You have already participated in a physical booth. " \
                                 "You can not participate again."
  end
end
