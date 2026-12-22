require "rails_helper"

describe CensusCaller do
  let(:api) { CensusCaller.new }

  describe "RemoteCensusRestApi", :remote_census do
    let(:valid_body) do
      { par: { estado: 1 }, response: { data: { document_number: "-1" }}}
    end
    let(:invalid_body) { { par: { estado: 0 }, response: { data: {}}} }

    it "returns the remote census REST api response when it is valid" do
      remote_response = RemoteCensusRestApi::Response.new(valid_body)
      allow_any_instance_of(RemoteCensusRestApi).to receive(:call).and_return(remote_response)

      response = api.call(1, "12345678A", Date.parse("01/01/1983"), "28001")

      expect(response).to eq(remote_response)
    end

    it "returns the remote response without date of birth and postal code" do
      remote_response = RemoteCensusRestApi::Response.new(valid_body)
      allow_any_instance_of(RemoteCensusRestApi).to receive(:call).and_return(remote_response)

      response = api.call(1, "12345678A", nil, nil)

      expect(response).to eq(remote_response)
    end

    it "returns the local census record when the remote response is invalid" do
      remote_response = RemoteCensusRestApi::Response.new(invalid_body)
      allow_any_instance_of(RemoteCensusRestApi).to receive(:call).and_return(remote_response)
      local_response = LocalCensus::Response.new(create(:local_census_record))
      allow_any_instance_of(LocalCensus).to receive(:call).and_return(local_response)

      expect(api.call(1, "12345678A", nil, nil)).to eq(local_response)
    end
  end
end
