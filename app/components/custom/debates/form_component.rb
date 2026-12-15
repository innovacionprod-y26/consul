load Rails.root.join("app", "components", "debates", "form_component.rb")

class Debates::FormComponent
  include TranslatableFormHelper
  include GlobalizeHelper

  attr_reader :debate
  delegate :suggest_data, to: :helpers

  def initialize(debate)
    @debate = debate
  end

  private
    def areas
      Tag.area.order(:name)
    end
    def districts
      Tag.district.order(:name)
    end
end
