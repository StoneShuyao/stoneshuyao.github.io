require "open3"

# Use the last change to the site, even when a README edit triggers a build.
Jekyll::Hooks.register :site, :post_read do |site|
  paths = %w[_pages _projects _data _bibliography _includes _layouts _plugins
             _production assets favicon.ico _config.yml _config.production.yml Gemfile.lock]
  stamp, _, status = Open3.capture3("git", "log", "-1", "--format=%ct", "--", *paths,
                                   chdir: site.source)
  site.data["last_updated"] = Time.at(stamp.to_i).localtime if status.success? && stamp.to_i.positive?
rescue Errno::ENOENT
  # In a source archive without Git, the template falls back to the build time.
end
