load Rails.root.join("app", "controllers", "admin", "machine_learning_controller.rb")

class Admin::MachineLearningController
  before_action :check_script, only: :execute

  private

    def check_script
      return if MachineLearning.available_scripts.include?(params[:script])

      redirect_to admin_machine_learning_path, alert: t("admin.machine_learning.invalid_script")
    end
end
