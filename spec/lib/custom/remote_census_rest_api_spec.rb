require "rails_helper"

describe RemoteCensusRestApi do
  let(:api) { RemoteCensusRestApi.new }
  let(:endpoint) { "https://padron.example.org/census" }

  before do
    Setting["remote_census.general.endpoint"] = endpoint
    Setting["remote_census.request.structure"] =
      '{ "request": { "document_number": "nil", "date_of_birth": "nil" } }'
    Setting["remote_census.request.document_number"] = "request.document_number"
    Setting["remote_census.request.date_of_birth"] = "request.date_of_birth"
    Setting["remote_census.response.valid"] = "par.valido"
    Setting["remote_census.response.postal_code"] = "par.cp"
    Setting["remote_census.response.date_of_birth"] = "par.fecha"
  end

  def stub_census_response(body)
    allow(RestClient::Request).to receive(:execute).and_return(double(body: body.to_json))
  end

  describe "#call" do
    it "returns a valid response when the census confirms the document" do
      stub_census_response(par: { valido: "-1", estado: 1, cp: "29001", fecha: "31/12/1980" })

      response = api.call("1", "12345678Z", Date.new(1980, 12, 31), "29001")

      expect(response).to be_valid
      expect(response.postal_code).to eq "29001"
      expect(response.date_of_birth).to eq Date.new(1980, 12, 31)
    end

    it "returns an invalid response when the census does not confirm the document" do
      stub_census_response(par: { valido: "0", estado: 0 })

      expect(api.call("1", "12345678Z", Date.new(1980, 12, 31), "29001")).not_to be_valid
    end

    it "sends the document in base64 and the date as YYYYMMDD000000" do
      stub_census_response(par: {})

      api.call("1", "12345678Z", Date.new(1980, 12, 31), "29001")

      expect(RestClient::Request).to have_received(:execute) do |args|
        expect(args[:url]).to eq endpoint
        request = JSON.parse(args[:payload])["par"]["request"]
        expect(request["document_number"]).to eq Base64.strict_encode64("12345678Z")
        expect(request["date_of_birth"]).to eq "19801231000000"
      end
    end

    it "returns an invalid response without calling when no endpoint is defined" do
      Setting["remote_census.general.endpoint"] = ""
      allow(RestClient::Request).to receive(:execute)

      expect(api.call("1", "12345678Z", Date.new(1980, 12, 31), "29001")).not_to be_valid
      expect(RestClient::Request).not_to have_received(:execute)
    end
  end
end
