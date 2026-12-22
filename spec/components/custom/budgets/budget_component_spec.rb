require "rails_helper"

describe Budgets::BudgetComponent do
  let(:budget) { create(:budget) }

  before { sign_in(create(:user)) }

  # Nokogiri 1.19.5 and later reject the CSS selector used by the core spec
  # to check this, so the style attribute is checked directly.
  it "escapes single quotes in the background image filename" do
    budget.update!(image: create(:image, attachment: fixture_file_upload("clippy_with_'quotes'.jpg")))

    render_inline Budgets::BudgetComponent.new(budget)

    expect(page).to have_css ".budget-header.with-background-image"

    style = page.find(".budget-header")[:style]

    expect(style).to include "background-image:"
    expect(style).to include "clippy_with_\\'quotes\\'.jpg"
  end
end
