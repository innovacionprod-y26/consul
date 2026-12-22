require "rails_helper"

describe Comments::FormComponent do
  context "Legislation question" do
    let(:process) { create(:legislation_process, :in_debate_phase) }
    let(:question) { create(:legislation_question, process: process) }

    it "lets users without verified residence leave comments" do
      sign_in create(:user)

      render_inline Comments::FormComponent.new(question)

      expect(page).to have_css "form.new_comment textarea"
      expect(page).to have_button I18n.t("legislation.questions.comments.comment_button")
      expect(page).not_to have_content "To participate verify your account"
    end
  end
end
