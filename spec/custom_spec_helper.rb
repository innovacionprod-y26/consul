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

RSpec.configure do |config|
  # Add the :consul tag to tests which make sense in the original
  # version of CONSUL DEMOCRACY but don't make sense in your application
  # due to the custom changes you've implemented.
  #
  # Using this tag will help maintaining the test suite when doing custom
  # changes and when upgrading to a newer version of CONSUL DEMOCRACY
  config.filter_run_excluding consul: true
end
