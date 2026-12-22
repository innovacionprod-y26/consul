require "rails_helper"

describe Admin::MachineLearningController do
  before do
    Setting["feature.machine_learning"] = true
    sign_in create(:administrator).user
  end

  describe "POST execute" do
    it "runs a script that is in the scripts folder" do
      expect_any_instance_of(MachineLearning).to receive(:run)

      post :execute, params: { script: "proposals_related_content_and_tags_nmf.py" }

      expect(MachineLearningJob.first.script).to eq "proposals_related_content_and_tags_nmf.py"
      expect(response).to redirect_to admin_machine_learning_path
    end

    it "does not run a script that is not in the scripts folder" do
      expect_any_instance_of(MachineLearning).not_to receive(:run)

      post :execute, params: { script: "proposals_related_content_and_tags_nmf.py; touch /tmp/hacked" }

      expect(MachineLearningJob.count).to eq 0
      expect(response).to redirect_to admin_machine_learning_path
      expect(flash[:alert]).to be_present
    end
  end
end
