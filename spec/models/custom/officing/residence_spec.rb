require "rails_helper"

describe Officing::Residence do
  before { create(:geozone, census_code: "01") }
  let(:residence) { build(:officing_residence, document_number: "12345678Z") }

  def stub_invalid_census
    allow_any_instance_of(CensusCaller).to receive(:call).and_return(CensusCaller::Response.new)
  end

  describe "validations" do
    it "is valid when the census confirms the resident" do
      expect(residence).to be_valid
    end

    it "is not valid when the census does not confirm the resident" do
      stub_invalid_census

      expect(residence).not_to be_valid
      expect(residence.errors[:local_residence]).to be_present
    end

    it "does not check the allowed age" do
      allow(residence).to receive(:response_date_of_birth).and_return(15.years.ago)

      expect(residence).to be_valid
    end
  end

  describe "#save" do
    it "stores failed census calls" do
      stub_invalid_census
      residence = build(:officing_residence, document_number: "12345678Z")

      residence.valid?

      expect(FailedCensusCall.count).to eq 1
      expect(FailedCensusCall.first).to have_attributes(
        user_id: residence.user.id,
        poll_officer_id: residence.officer.id,
        document_number: "12345678Z",
        document_type: "1"
      )
    end

    it "does not store failed census calls when the census confirms the resident" do
      residence.valid?

      expect(FailedCensusCall.count).to eq 0
    end
  end
end
