load Rails.root.join("app", "components", "admin", "menu_component.rb")

class Admin::MenuComponent
  private
    def tags_link
      [
        t("admin.menu.debates_topics"),
        admin_debates_tags_path,
        controller_name == "debates_tags"
      ]
    end
end
