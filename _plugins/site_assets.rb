# The custom layouts load only the project's styles and scripts. Skip the
# unused theme bundles and Sass source maps in both preview and release.
Jekyll::Hooks.register :site, :post_read do |site|
  site.pages.reject! { |page| page.relative_path == "assets/css/main.scss" }
  site.static_files.reject! do |file|
    file.relative_path.start_with?("/assets/") && !file.path.start_with?(site.source + "/")
  end
end
