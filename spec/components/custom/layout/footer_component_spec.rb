require "rails_helper"

describe Layout::FooterComponent do
  describe "link to manage cookies" do
    it "shows a link to the cookies management modal when the cookies consent is enabled" do
      Setting["feature.cookies_consent"] = true

      render_inline Layout::FooterComponent.new

      page.find(".footer-subfooter") do |footer|
        expect(footer).to have_css "a[data-open=cookies_consent_management]", text: "Manage cookies"
      end
    end
  end

  describe "copyright" do
    it "links to the city council website" do
      render_inline Layout::FooterComponent.new

      expect(page).to have_link "© Ayuntamiento de Málaga", href: "https://www.malaga.eu/"
    end
  end

  describe "content blocks" do
    it "renders the footer and footer_legal content blocks" do
      create(:site_customization_content_block, name: "footer", locale: "en", body: "content for footer")
      create(:site_customization_content_block, name: "footer_legal", locale: "en", body: "legal content")

      render_inline Layout::FooterComponent.new

      expect(page).to have_css ".social", text: "content for footer"
      expect(page).to have_css ".legal", text: "legal content"
    end
  end
end
