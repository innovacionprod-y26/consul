load Rails.root.join("app", "components", "budgets", "investments", "map_component.rb")

class Budgets::Investments::MapComponent
  attr_reader :heading, :investments
  delegate :render_map, to: :helpers

  def initialize(investments, heading:)
    @investments = investments
    @heading = heading
  end

  def render?
    map_location&.available?
  end

  private

    def map_location
      MapLocation.from_heading(heading) if heading.present?
    end

    # MODIFIED
    def coordinates
      if investments
        MapLocation.investments_json_data(investments.unscope(:order))
      end
    end

    def geozones_data
      return if heading.geozone.blank?

      [
        {
          outline_points: heading.geozone.outline_points,
          color: heading.geozone.color
        }
      ]
    end
end
