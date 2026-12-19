# For viewers that open one HTML document without serving its sibling assets.
# Leave index.html and the linked pages, videos and PDF files unchanged.

def data_uri(path, type)
  "data:#{type};base64,#{[File.binread(path)].pack('m0')}"
end

Dir.chdir("_site") do
  html = File.read("index.html")
  html.gsub!(%r{<link rel="stylesheet" href="(assets/css/[\w.-]+)">}) do
    css = File.read(Regexp.last_match(1)).gsub("../fonts/roboto.woff2") do
      data_uri("assets/fonts/roboto.woff2", "font/woff2")
    end
    "<style>#{css}</style>"
  end
  html.sub!('href="favicon.ico"') { %(href="#{data_uri("favicon.ico", "image/x-icon")}") }
  # A self-contained preview uses only the embedded original, even on high-DPI screens.
  html.gsub!(/<img [^>]+>/m) { |tag| tag.gsub(/\s+(?:sizes|srcset|loading)="[^"]*"/, "") }
  html.gsub!(%r{src="(assets/(?:img|publications)/[\w.-]+\.(jpg|webp))"}) do
    path, ext = Regexp.last_match.captures
    %(src="#{data_uri(path, ext == "jpg" ? "image/jpeg" : "image/webp")}")
  end
  # Inline scripts do not honor defer, so put them after the image dialog.
  scripts = []
  html.gsub!(%r{<script defer src="(assets/js/[\w.-]+)"></script>}) do
    scripts << File.read(Regexp.last_match(1))
    ""
  end
  html.sub!("</body>") { "<script>\n#{scripts.join("\n")}\n</script>\n</body>" }
  abort "Unresolved preview asset" if html.match?(%r{(?:src="assets/|href="assets/css/|url\(['"]?\.\./fonts/)})
  File.write("About-Preview.html", html)
end
