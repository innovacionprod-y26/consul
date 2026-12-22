require "rails_helper"

describe Shared::AgreeWithTermsOfServiceFieldComponent do
  before do
    dummy_model = Class.new do
      include ActiveModel::Model

      attr_accessor :terms_of_service
    end

    stub_const("DummyModel", dummy_model)
  end

  let(:form) { ConsulFormBuilder.new(:dummy, DummyModel.new, ApplicationController.new.view_context, {}) }
  let(:component) { Shared::AgreeWithTermsOfServiceFieldComponent.new(form) }

  it "links to the Malaga privacy policy and to the conditions page" do
    render_inline component

    expect(page).to have_link "Privacy Policy",
                              href: "https://www.malaga.eu/informacion-general/politica-de-privacidad/"
    expect(page).to have_link "Terms and conditions of use", href: "/conditions"
  end

  it "contains links that open in a new window" do
    render_inline component

    expect(page).to have_css "a[target=blank]", count: 2
  end

  it "has a translated title" do
    render_inline component

    expect(page).to have_css "input[type=checkbox][title]"
    expect(page).not_to have_css "input[title*='translation_missing']"
  end
end
