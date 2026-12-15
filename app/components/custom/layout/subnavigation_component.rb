load Rails.root.join("app", "components", "layout", "subnavigation_component.rb")

class Layout::SubnavigationComponent
  delegate :content_block, :layout_menu_link_to, to: :helpers

  def render?
    !Rails.application.multitenancy_management_mode?
  end
end
