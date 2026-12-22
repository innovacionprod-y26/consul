require "rails_helper"

describe SignatureSheet do
  describe "#verify_signatures with the Malaga REST census" do
    before do
      Setting["feature.remote_census"] = true
      Setting["remote_census.response.valid"] = "par.valido"
      Setting["remote_census.request.date_of_birth"] = "request.date_of_birth"
      Setting["remote_census.request.postal_code"] = "request.postal_code"
      valid_response = RemoteCensusRestApi::Response.new(par: { estado: 1, valido: "-1" })
      allow_any_instance_of(RemoteCensusRestApi).to receive(:call).and_return(valid_response)
    end

    it "creates a signature for each group with document_number, postal_code and date_of_birth" do
      signature_sheet = create(:signature_sheet,
                               required_fields_to_verify: "123A, 01/01/1980, 28001; 456B, 02/02/1990, 28002")

      signature_sheet.verify_signatures

      expect(Signature.count).to eq 2
      expect(Signature.order(:id).map(&:document_number)).to eq %w[123A 456B]
      expect(Signature.order(:id).map(&:postal_code)).to eq %w[28001 28002]
      expect(signature_sheet.reload.processed).to be true
    end
  end
end
