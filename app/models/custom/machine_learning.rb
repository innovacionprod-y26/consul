load Rails.root.join("app", "models", "machine_learning.rb")

require "open3"

class MachineLearning
  def self.available_scripts
    Dir[SCRIPTS_FOLDER.join("*.py")].map { |path| File.basename(path) }.sort
  end

  private

    # The script comes from a request parameter, so it must be one of the
    # scripts in the scripts folder and it is never passed through a shell.
    def run_machine_learning_scripts
      unless self.class.available_scripts.include?(job.script)
        job.update!(finished_at: Time.current, error: I18n.t("admin.machine_learning.invalid_script"))
        return false
      end

      env = Tenant.default? ? {} : { "CONSUL_TENANT" => Tenant.current_schema }
      output, status = Open3.capture2e(env, "python", job.script, chdir: SCRIPTS_FOLDER.to_s)
      result = status.success?

      unless result
        job.update!(finished_at: Time.current, error: output)
        Mailer.machine_learning_error(user).deliver_later
      end

      result
    end
end
