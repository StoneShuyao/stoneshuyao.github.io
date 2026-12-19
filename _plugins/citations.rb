require "cgi"
require "bibtex"

# Publish the original BibTeX verbatim. Jekyll Scholar renders metadata from this same file.
Jekyll::Hooks.register :site, :post_read do |site|
  raw = File.read(site.in_source_dir("_bibliography", "papers.bib"), encoding: "UTF-8")
  citations = {}
  raw.split(/(?=^@\w+\s*\{)/).each do |record|
    next if record.strip.empty?
    key = record[/\A@\w+\s*\{\s*([^,\s]+)\s*,/, 1]
    raise "Missing or duplicate BibTeX key #{key}" unless key && !citations.key?(key)
    citations[key] = record.rstrip
  end
  site.data["citations"] = citations

  # Project pages refer to stable paper IDs even when a preprint gets a new citation key.
  records = BibTeX.parse(raw)
  by_id = {}
  site.data.fetch("papers").each do |key, paper|
    id = paper.fetch("id")
    raise "Invalid paper ID #{id}" unless id.match?(/\A[a-z0-9-]+\z/)
    raise "Duplicate paper ID #{id}" if by_id.key?(id)
    # Keep current downloads through Jekyll's cleanup so cloud sync does not
    # rename the rapidly deleted and recreated bib directory. Retire stale IDs.
    site.keep_files << "assets/bib/#{id}.bib" unless paper["pending"]
    title = paper["display_title"] || paper["title"] || records[key]&.title
    raise "Missing paper title for #{id}" if title.to_s.empty?
    paper["web_title"] = title.to_s.delete("{}")
    by_id[id] = paper
  end
  site.data["papers_by_id"] = by_id
end

# Writing after rendering avoids Jekyll Scholar converting a .bib page to a formatted HTML reference.
Jekyll::Hooks.register :site, :post_write do |site|
  folder = site.in_dest_dir("assets", "bib")
  FileUtils.mkdir_p(folder)
  site.data.fetch("papers").each do |key, paper|
    slug = paper.fetch("id")
    next if paper["pending"]
    path = File.join(folder, "#{slug}.bib")
    record = site.data.fetch("citations").fetch(key)
    File.write(path, record) unless File.file?(path) && File.read(path) == record
  end
end

module PaperFilters
  def keep_phrases(text, phrases)
    result = CGI.escapeHTML(text.to_s)
    Array(phrases).each do |phrase|
      words = CGI.escapeHTML(phrase)
      result.gsub!(words) { "<span>#{words}</span>" }
    end
    result
  end

  # Let the title wrap naturally but keep the arrow with the final word.
  def project_heading(title, arrow)
    CGI.escapeHTML(title.strip).sub(/\S+\z/) { |word| "<span>#{word}#{arrow}</span>" }
  end

  def unnumbered_caption(caption)
    caption.to_s.sub(/\AFigures? [^·]+ · /, "")
  end

  # The project page link already appears above the article on project pages.
  def project_abstract(text)
    body = text.to_s.split(" Project Page: ", 2).first
    body.split(/\n\n+/).map.with_index do |paragraph, i|
      label = i.zero? ? "<strong>Abstract.</strong> " : ""
      "<p>#{label}#{abstract_links(paragraph)}</p>"
    end.join("\n")
  end

  def abstract_links(text)
    CGI.escapeHTML(text.to_s.gsub(/\n+/, " "))
       .gsub(" Project Page: ", "<br>Project Page: ")
       .gsub(%r{https://[^\s<]+[a-zA-Z0-9/_-]}) { |url| %(<a href="#{url}">#{url}</a>) }
  end
end

Liquid::Template.register_filter(PaperFilters)
