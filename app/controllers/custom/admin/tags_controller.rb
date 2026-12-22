load Rails.root.join("app", "controllers", "admin", "tags_controller.rb")

class Admin::TagsController
  def destroy
    if @tag.category?
      @tag.destroy!
      redirect_to admin_proposals_tags_path
    else
      @tag.destroy!
      redirect_to admin_debates_tags_path
    end
  end
end
