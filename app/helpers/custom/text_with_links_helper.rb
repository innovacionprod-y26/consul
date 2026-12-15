load Rails.root.join("app", "helpers", "text_with_links_helper.rb")

module Custom
  module TextWithLinksHelper
    def auto_link_already_sanitized_html(html)
      return if html.nil?
      raise "Could not add links because the content is not safe" unless html.html_safe?

      raw Rinku.auto_link(html, :all, 'rel="nofollow"')
    end
  end
end
