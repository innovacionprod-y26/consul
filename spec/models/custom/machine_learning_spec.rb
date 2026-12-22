require "rails_helper"

describe MachineLearning do
  let(:script) { "proposals_related_content_and_tags_nmf.py" }
  let(:job) { create(:machine_learning_job, script: script) }
  let(:success) { instance_double(Process::Status, success?: true) }

  describe ".available_scripts" do
    it "lists the python scripts in the scripts folder" do
      expect(MachineLearning.available_scripts).to include script
      expect(MachineLearning.available_scripts).to all(end_with(".py"))
    end
  end

  describe "#run_machine_learning_scripts" do
    it "runs an available script without using a shell" do
      expect(Open3).to receive(:capture2e)
        .with({ "CONSUL_TENANT" => nil }.compact, "python", script, chdir: MachineLearning::SCRIPTS_FOLDER.to_s)
        .and_return(["", success])

      expect(MachineLearning.new(job).send(:run_machine_learning_scripts)).to be true
    end

    it "returns false, saves the output and sends an email if the script errored" do
      failure = instance_double(Process::Status, success?: false)
      allow(Open3).to receive(:capture2e).and_return(["error message", failure])

      mailer = double("mailer")
      expect(mailer).to receive(:deliver_later)
      expect(Mailer).to receive(:machine_learning_error).and_return mailer

      expect(MachineLearning.new(job).send(:run_machine_learning_scripts)).to be false

      job.reload
      expect(job.finished_at).to be_present
      expect(job.error).to eq "error message"
    end

    it "passes the tenant schema in the environment" do
      allow(Tenant).to receive_messages(default?: false, current_schema: "mars")

      expect(Open3).to receive(:capture2e)
        .with({ "CONSUL_TENANT" => "mars" }, "python", script, chdir: MachineLearning::SCRIPTS_FOLDER.to_s)
        .and_return(["", success])

      expect(MachineLearning.new(job).send(:run_machine_learning_scripts)).to be true
    end

    it "does not run a script that is not in the scripts folder" do
      job.update!(script: "#{script}; touch tmp/machine_learning_injection")

      expect(Open3).not_to receive(:capture2e)
      expect(MachineLearning.new(job).send(:run_machine_learning_scripts)).to be false
      expect(Rails.root.join("tmp/machine_learning_injection")).not_to exist
      expect(job.reload.error).to be_present
    end

    it "does not run a path outside the scripts folder" do
      job.update!(script: "../../../etc/passwd")

      expect(Open3).not_to receive(:capture2e)
      expect(MachineLearning.new(job).send(:run_machine_learning_scripts)).to be false
    end
  end
end
