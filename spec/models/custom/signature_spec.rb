require "rails_helper"

describe Signature do
  let(:valid_response) do
    RemoteCensusRestApi::Response.new(par: { estado: 1, valido: "-1" })
  end
  let(:invalid_response) { RemoteCensusRestApi::Response.new({}) }

  before do
    Setting["feature.remote_census"] = true
    Setting["remote_census.response.valid"] = "par.valido"
  end

  describe "#verify with the Malaga REST census" do
    it "assigns the vote when the census confirms the document" do
      allow_any_instance_of(RemoteCensusRestApi).to receive(:call).and_return(valid_response)
      signature = create(:signature, document_number: "12345678Z",
                                     date_of_birth: "31/12/1980",
                                     postal_code: "28013")

      expect_any_instance_of(Signature).to receive(:assign_vote_to_user).once

      signature.verify
    end

    it "does not assign the vote when the census does not confirm the document" do
      allow_any_instance_of(RemoteCensusRestApi).to receive(:call).and_return(invalid_response)
      signature = create(:signature, document_number: "12345678Z")

      expect_any_instance_of(Signature).not_to receive(:assign_vote_to_user)

      signature.verify
    end
  end
end
