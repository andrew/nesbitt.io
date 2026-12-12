require "json"
require "nokogiri"
require "uri"

root = File.expand_path("..", __dir__)

pages = {
  "package-manager-threat-model" => ["# Package Manager Threat Model\n", "## Trust boundary"],
  "about" => ["# About\n", "I'm Andrew Nesbitt."],
  "consulting" => ["# Package Management Consulting\n", "## What I can help with"],
  "cv" => ["# Andrew Nesbitt's CV\n", "### Projects"],
  "oss-is-going-just-great" => ["# OSS Is Going Just Great\n", "## 2024"]
}

posts = {
  "2026/09/15/shadowing-the-standard-library" => ["# Shadowing the Standard Library\n", "PYTHONSAFEPATH"],
  "2025/11/13/package-management-papers" => ["# ", "papers-section"]
}

check = lambda do |slug, h1, body_marker, canonical_path, html_path|
  markdown_path = File.join(root, "_site/#{slug}.md")
  raise "#{slug}.md was not written" unless File.exist?(markdown_path)

  content = File.read(markdown_path)
  raise "#{slug}.md must not contain front matter" if content.start_with?("---")
  raise "#{slug}.md must start with the page title as an H1" unless content.start_with?(h1)
  raise "#{slug}.md is missing the page body" unless content.include?(body_marker)
  raise "#{slug}.md contains unrendered Liquid" if content.match?(/\{\{|\{%/)
  raise "#{slug}.md contains a script tag" if content.include?("<script")
  footer = %r{By Andrew Nesbitt \(https?://[^)\s]+\)\. Markdown version of https?://[^/\s]+#{Regexp.escape(canonical_path)}\n\z}
  raise "#{slug}.md is missing the attribution footer" unless content.match?(footer)

  html = File.read(File.join(root, "_site/#{html_path}"))
  link = %(<link rel="alternate" type="text/markdown" href="/#{slug}.md">)
  raise "#{slug} HTML page is missing the markdown link tag" unless html.include?(link)
end

pages.each do |slug, (h1, body_marker)|
  check.call(slug, h1, body_marker, "/#{slug}/", "#{slug}/index.html")
end

posts.each do |slug, (h1, body_marker)|
  check.call(slug, h1, body_marker, "/#{slug}.html", "#{slug}.html")

  html = File.read(File.join(root, "_site/#{slug}.html"))
  raise "#{slug} footer is missing the Markdown link" unless html.include?(%(<a href="/#{slug}.md">Markdown</a>))

  document = Nokogiri::HTML(html)
  article = JSON.parse(document.at_css('script[type="application/ld+json"]').text)
  metadata = File.read(File.join(root, "_site/#{slug}.md")).split("\n\n", 3)[1]
  tags = document.css("a.post-tag").map(&:text)
  raise "#{slug} publication date mismatch" unless metadata.include?("Published: #{article.fetch('datePublished')}")
  raise "#{slug} modification date mismatch" unless metadata.include?("Modified: #{article.fetch('dateModified')}")
  raise "#{slug} tag mismatch" unless metadata.include?("Tags: #{tags.join(', ')}")
  raise "#{slug} canonical URL mismatch" unless metadata.include?(document.at_css('link[rel="canonical"]')["href"])
end

home = File.read(File.join(root, "_site/index.html"))
raise "footer is missing the llms.txt link" unless home.include?(%(<a href="/llms.txt">llms.txt</a>))

site = File.join(root, "_site")
index = File.read(File.join(site, "llms.txt"))
directory, articles = index.split("\n## Posts\n", 2)
raise "Missing full text link" unless directory.include?("/llms-full.txt)")
links = index.lines.grep(/^- /).map do |line|
  url = URI.parse(line.match(/\]\(([^)]+)\)/)[1])
  raise "Expected an absolute URL for #{line}" unless url.host
  path = File.join(site, url.path)
  path = File.join(path, "index.html") if url.path.end_with?("/")
  raise "Missing llms.txt target #{url}" unless File.file?(path)
  url.path
end
expected = JSON.parse(File.read(File.join(site, "search.json"))).map { |post| post["url"].sub(/\.html\z/, ".md") }
raise "Expected every Markdown post newest first" unless articles && links.last(expected.size) == expected
