require "rails_helper"

describe "Voters (Málaga)" do
  let(:poll) { create(:poll) }
  let(:booth) { create(:poll_booth) }
  let(:officer) { create(:poll_officer) }

  before do
    create(:geozone, :in_census)
    create(:poll_shift, officer: officer, booth: booth, date: Date.current, task: :vote_collection)
    create(:poll_officer_assignment, officer: officer, poll: poll, booth: booth)
  end

  scenario "A user with verified residence is already level two" do
    user = create(:user,
                  residence_verified_at: Time.current,
                  document_type: "1",
                  document_number: "12345678Z")
    expect(user).to be_level_two_verified

    login_through_form_as_officer(officer)
    set_officing_booth(booth)

    visit new_officing_residence_path
    officing_verify_residence

    expect(page).to have_content "Polls"
    expect(page).to have_content poll.name
  end
end
