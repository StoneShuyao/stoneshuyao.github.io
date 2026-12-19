# Preserve local bookmarks, including anchors, when switching from the previous preview.
def redirect(path, folder, title)
  File.write(File.join("_site", path), <<~HTML)
    <!doctype html>
    <html lang="en"><head><meta charset="utf-8">
    <title>Shuyao Shi · #{title}</title>
    <script>location.replace('#{folder}/' + (location.protocol === 'file:' ? 'index.html' : '') + location.search + location.hash);</script>
    </head><body><a href="#{folder}/index.html">#{title}</a></body></html>
  HTML
end
redirect("Publications-Preview.html", "publications", "Publications")
redirect("Projects-Preview.html", "projects", "Projects")
redirect("Teaching-Service-Preview.html", "teaching-service", "Teaching &amp; Service")
redirect("Awards-Preview.html", "awards", "Awards")
Dir.glob("_projects/*.md").each do |path|
  slug = File.basename(path, ".md")
  redirect("projects/#{slug}.html", slug, "Projects")
end
