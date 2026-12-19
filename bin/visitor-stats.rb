# frozen_string_literal: true

require "json"
require "open-uri"
require "yaml"

# Read the same public totals as the report. Never publish individual hits.
module VisitorStats
  module_function

  def read(url, headers = {})
    options = { "User-Agent" => "ShuyaoShiWebsite/1.0 (+https://stoneshuyao.github.io/)",
                open_timeout: 6, read_timeout: 12 }
    URI.open(url, options.merge(headers), &:read)
  end

  def previous(url)
    data = JSON.parse(read(url))
    summary(Integer(data.fetch("views").to_s, 10), data.fetch("countries"), nil)
  rescue OpenURI::HTTPError => error
    raise unless error.io.status.first == "404"
    nil # First deployment.
  end

  def report(url)
    html = read(url)
    # The public dashboard initializes its pageview counter asynchronously.
    last = html[/var last_hit_id\s*=\s*(\d+)/, 1]
    params = {
      id: html[%r{['"]/ajax/orange_dots['"],\s*\{\s*['"]id['"]:\s*['"](\d+)}, 1],
      last_hit_id: last, max_hit_id: last,
      max_visit_count: html[/var max_visit_count\s*=\s*(\d+)/, 1]
    }
    raise "Unrecognized dashboard" if params.value?(nil)
    endpoint = URI.join(url, "/ajax/orange_dots")
    endpoint.query = URI.encode_www_form(params)
    live = JSON.parse(read(endpoint.to_s, "Referer" => url, "X-Requested-With" => "XMLHttpRequest"))
    heatmap = JSON.parse(html[/var gdpData\s*=\s*(\{.*?\})\s*;/m, 1] || "null")
    raise "Missing heatmap" unless heatmap.is_a?(Hash)
    [Integer(live.fetch("total_hits").to_s, 10), heatmap.select { |_, n| n.to_i.positive? }.keys]
  end

  def summary(views, codes, prior)
    # The heatmap's default time range resets each year. Retain known countries
    # across that boundary, ignoring unknown locations and non-country codes.
    countries = (codes.map(&:upcase) | Array(prior&.fetch("countries"))).select do |code|
      code.match?(/\A[A-Z]{2}\z/) && !%w[XX ZZ AP EU UN].include?(code)
    end.sort
    raise "Invalid totals" if views < countries.size || views < (prior&.fetch("views") || 0)
    { "views" => views, "countries" => countries }
  end

  def refresh(config)
    prior = previous("#{config.fetch('url')}/assets/visitor-stats.json")
    views, codes = report(config.fetch("visitor_globe").fetch("stats"))
    [summary(views, codes, prior), prior]
  rescue StandardError => error
    # Don't echo third-party responses, which can include individual visits.
    warn "::warning::Visitor totals unavailable (#{error.class}). Using the previous totals or the report link."
    [prior, prior]
  end
end

if $PROGRAM_NAME == __FILE__
  Dir.chdir(File.expand_path("..", __dir__))
  stats, prior = VisitorStats.refresh(YAML.load_file("_config.production.yml"))
  path = "_data/visitor_stats.json"
  if stats
    display = stats.fetch("views").to_s.reverse.scan(/\d{1,3}/).join(",").reverse
    File.write(path, JSON.generate(stats.merge("display_views" => display)) + "\n")
    puts "#{display} views from #{stats.fetch('countries').size} identified countries."
  elsif File.exist?(path)
    File.delete(path)
  end
  if ENV["GITHUB_OUTPUT"]
    File.open(ENV["GITHUB_OUTPUT"], "a") { |f| f.puts "changed=#{stats != prior}" }
  end
end
