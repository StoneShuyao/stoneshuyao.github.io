# Render a local reference from the last release, using only the site's own assets.
require "yaml"
require "uri"

exit unless File.file?("_site/index.html") && File.file?("_release/sitemap.xml")
paths = YAML.load_file("_data/navigation.yml").map { |item| item.fetch("path") }
paths.concat(Dir.glob("_projects/*.md").sort_by { |file| YAML.load_file(file).fetch("order") }
                .map { |file| "/projects/#{File.basename(file, '.md')}/" })
options = []
examples = paths.map.with_index do |path, i|
  file = File.join("_release", path, "index.html")
  next unless File.file?(file)
  head = File.read(file).split("</head>", 2).first
  meta = head.scan(/<meta (?:property|name)="([^"]+)" content="([^"]*)"/).to_h
  title = head[%r{<title>(.*?)</title>}, 1]
  url = URI(meta.fetch("og:url"))
  image = URI(meta.fetch("og:image")).path.delete_prefix("/")
  label = path == "/" ? "About" : title.split(" · ").last
  options << %(<option value="page-#{i}">#{label}</option>)
  <<~HTML
    <section id="page-#{i}" #{'hidden' unless i.zero?} lang="en">
      <h2 lang="zh">分享卡片</h2>
      <div class="card">
        <img src="#{image}" alt="#{meta.fetch("og:image:alt")}" width="128" height="128">
        <div><small>#{url.host}</small><h3>#{meta.fetch("og:title")}</h3><p>#{meta.fetch("og:description")}</p></div>
      </div>
      <h2 lang="zh">搜索结果</h2>
      <div class="result">
        <small>#{url}</small><h3>#{title}</h3><p>#{meta.fetch("description")}</p>
      </div>
    </section>
  HTML
end
File.write("_site/Sharing-Preview.html", <<~HTML)
  <!doctype html>
  <html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <meta name="robots" content="noindex,nofollow"><title>Shuyao Shi · 搜索与分享预览</title>
  <style>
    body{font:16px/1.5 system-ui,sans-serif;margin:5vh auto;padding:0 20px;max-width:720px;color:#182538}
    a{color:#155a99;text-decoration:none}h1{font-size:27px;margin:18px 0 6px}h2{font-size:16px;margin:30px 0 12px}
    p,small{color:#505e6c;margin:0;overflow-wrap:anywhere}select{font:inherit;padding:10px;width:100%;color:inherit;background:white;border:1px solid #b9c7d5;border-radius:6px;margin-top:18px}
    .card{display:flex;gap:20px;align-items:center;border:1px solid #d5dee8;border-radius:12px;padding:18px}
    img{width:clamp(78px,19vw,128px);height:auto;border-radius:6px;align-self:flex-start}
    h3{font-size:18px;margin:3px 0 6px;line-height:1.35}.result h3{font-size:21px;font-weight:500;color:#184da1}
    @media(max-width:540px){.card{gap:12px;padding:14px}.card p{font-size:14px}h3{font-size:16px}}
  </style></head><body>
  <a href="./">← Shuyao Shi</a>
  <h1>搜索与分享预览</h1>
  <p>内容来自最近一次本地正式构建。不同平台可能会调整标题、截短摘要或裁剪照片。</p>
  <select aria-label="选择页面">#{options.join}</select>
  #{examples.join}
  <script>
    const picker = document.querySelector('select');
    function showPage() {
      document.querySelectorAll('section').forEach(s => s.hidden = s.id !== picker.value);
    }
    picker.addEventListener('change', showPage);
    showPage();
  </script></body></html>
HTML
