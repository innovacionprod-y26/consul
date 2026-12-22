require "rails_helper"

describe "Admin poll questions (Málaga)", :admin do
  scenario "Poll select box translates the poll name in options" do
    poll = create(:poll, :future, name_en: "Name in English", name_es: "Nombre en Español")
    proposal = create(:proposal)

    visit admin_proposal_path(proposal)
    click_link "Add this proposal to a poll to be voted"

    expect(page).to have_select("poll_question_poll_id", options: ["Select Poll", poll.name_en])

    select "Español", from: "Language:"

    expect(page).to have_select("poll_question_poll_id",
                                options: ["Seleccionar sondeo", poll.name_es])
  end
end
