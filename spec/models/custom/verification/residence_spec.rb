require "rails_helper"

describe Verification::Residence do
  before { create(:geozone, census_code: "01") }
  let(:invalid_census_response) { CensusCaller::Response.new }

  def stub_census_response(response)
    allow_any_instance_of(CensusCaller).to receive(:call).and_return(response)
  end

  describe "validations" do
    it "is valid when the census confirms the resident" do
      residence = build(:verification_residence, document_number: "12345678Z")

      expect(residence).to be_valid
    end

    it "is not valid when the census does not confirm the resident" do
      stub_census_response(invalid_census_response)
      residence = build(:verification_residence, document_number: "12345678Z")

      expect(residence).not_to be_valid
      expect(residence.errors[:local_residence]).to be_present
    end

    it "accepts the terms of service by default" do
      residence = build(:verification_residence, document_number: "12345678Z", terms_of_service: nil)

      expect(residence).to be_valid
    end
  end

  describe "failed census calls" do
    it "stores the failed call" do
      stub_census_response(invalid_census_response)
      residence = build(:verification_residence, document_number: "12345678Z")

      residence.valid?

      expect(FailedCensusCall.count).to eq 1
      expect(FailedCensusCall.first).to have_attributes(user_id: residence.user.id,
                                                        document_number: "12345678Z")
    end

    it "increases the user's tries" do
      stub_census_response(invalid_census_response)
      residence = build(:verification_residence, document_number: "12345678Z")

      residence.valid?

      expect(residence.user.lock.tries).to eq 1
    end

    it "does not store failed calls nor increase tries when the census confirms the resident" do
      residence = build(:verification_residence, document_number: "12345678Z")

      residence.valid?

      expect(FailedCensusCall.count).to eq 0
      expect(residence.user.lock).to be nil
    end
  end
end
