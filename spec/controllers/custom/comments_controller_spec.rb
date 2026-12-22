require "rails_helper"

describe CommentsController do
  describe "POST create on legislation questions" do
    let(:legal_process) do
      create(:legislation_process, debate_start_date: Date.current - 3.days,
                                   debate_end_date: Date.current + 2.days)
    end
    let(:question) { create(:legislation_question, process: legal_process) }
    let(:params) do
      { comment: { commentable_id: question.id, commentable_type: "Legislation::Question", body: "a comment" }}
    end

    it "creates a comment for users without verified residence" do
      sign_in create(:user)

      expect { post :create, xhr: true, params: params }.to change { question.reload.comments_count }.by(1)
    end

    it "does not create a comment if the comments are closed" do
      sign_in create(:user)
      legal_process.update!(debate_end_date: Date.current - 1.day)

      expect { post :create, xhr: true, params: params }.not_to change { question.reload.comments_count }
    end

    it "does not create a comment for anonymous users" do
      expect { post :create, xhr: true, params: params }.not_to change { question.reload.comments_count }
    end
  end
end
