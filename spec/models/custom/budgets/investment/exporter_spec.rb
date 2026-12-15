require "rails_helper"

describe Budget::Investment::Exporter do
  describe "#to_csv" do
    let(:investment) { create(:budget_investment, title: "Le Investment") }
    let(:exporter) { Budget::Investment::Exporter.new([investment]) }
    let(:csv) { CSV.parse(exporter.to_csv, headers: true) }

    it "includes the description column" do
      expect(csv.headers).to include("Description")
    end

    it "includes the author email column" do
      expect(csv.headers).to include("Email")
    end

    it "includes the investment description (sanitized)" do
      investment.update!(description: "<p>Spend money on this</p>")
      expect(csv.first["Description"]).to eq("Spend money on this")
    end

    it "includes the author email" do
      expect(csv.first["Email"]).to eq(investment.author.email)
    end

    it "generates one row per investment (not per comment)" do
      create(:comment, commentable: investment)
      create(:comment, commentable: investment)
      expect(csv.count).to eq(1)
    end
  end
end