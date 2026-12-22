require "selenium/webdriver"
require "capybara/selenium/driver"
require "capybara/selenium/driver_specializations/chrome_driver"

# Chrome 158 rejects the "*" origin which Capybara 3.40.0 sends when resetting
# the session. Remove once a Capybara release includes a fix:
# https://github.com/teamcapybara/capybara/pull/2868
module ChromeWildcardOriginReset
  private

    def execute_cdp(cmd, params = {})
      super
    rescue Selenium::WebDriver::Error::InvalidArgumentError
      raise unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

      super("Network.clearBrowserCookies")
    end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeWildcardOriginReset)

# 1x1 transparent GIF: a tiles provider that doesn't make any request
TRANSPARENT_TILE = "data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7".freeze

RSpec.configure do |config|
  # Add the :consul tag to tests which make sense in the original
  # version of CONSUL DEMOCRACY but don't make sense in your application
  # due to the custom changes you've implemented.
  #
  # Using this tag will help maintaining the test suite when doing custom
  # changes and when upgrading to a newer version of CONSUL DEMOCRACY
  config.filter_run_excluding consul: true

  # Maps need a tiles provider, which normally comes from the secrets file.
  # Use a local fake one when it isn't defined so system specs don't depend on
  # each machine's secrets (nor request tiles from the internet).
  config.before(:each, type: :system) do
    secrets = Rails.application.secrets
    secrets.map_tiles_provider = TRANSPARENT_TILE if secrets.map_tiles_provider.blank?
    secrets.map_tiles_provider_attribution = "© OpenStreetMap contributors" if secrets.map_tiles_provider_attribution.blank?
  end
end
