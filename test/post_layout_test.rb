require "nokogiri"
require "json"
require "time"

root = File.expand_path("..", __dir__)
post_path = File.join(root, "_site/2026/08/25/hardening-the-override-flag.html")
document = Nokogiri::HTML(File.read(post_path))
header = document.at_css("article.post header.post-header")
elements = header.element_children
title_index = elements.index { |element| element.matches?("h1.post-title") }
tagline_index = elements.index { |element| element.matches?("p.post-tagline") }
meta_index = elements.index { |element| element.matches?("p.post-meta") }
expected_tagline = "export PIP_BREAK_SYSTEM_PACKAGES=1"
metadata = elements[meta_index].element_children
date_index = metadata.index { |element| element.matches?("time.dt-published") }
tags_index = metadata.index { |element| element.matches?("span.post-tags") }

raise "Post tagline is missing" unless tagline_index
raise "Post tagline does not match post description" unless elements[tagline_index].text.strip == expected_tagline
raise "Post tagline must follow the title" unless title_index < tagline_index
raise "Post tagline must precede the metadata" unless tagline_index < meta_index
raise "Post date must precede the tags" unless date_index < tags_index

if File.exist?(File.join(root, ".git")) && `git rev-parse --is-shallow-repository`.strip == "false"
  papers = Nokogiri::HTML(File.read(File.join(root, "_site/2025/11/13/package-management-papers.html")))
  metadata = JSON.parse(papers.at_css('script[type="application/ld+json"]').text)
  dataset_date = Time.iso8601(`git log -1 --format=%cI -- _data/package_management_papers.yml`.strip)
  modified = Time.iso8601(metadata.fetch("dateModified"))
  raise "Papers page predates its dataset" if modified < dataset_date
  raise "Publication date changed with dataset" unless metadata.fetch("datePublished").start_with?("2025-11-13")
  sitemap = Nokogiri::XML(File.read(File.join(root, "_site/sitemap.xml"))).remove_namespaces!
  entry = sitemap.at_xpath("//url[loc='#{metadata.fetch("url")}']")
  raise "Sitemap disagrees with article metadata" unless Time.iso8601(entry.at_xpath("lastmod").text) == modified
end

backlinks = document.css("article.post aside.backlinks a.related-title")
urls = backlinks.map { |link| link["href"] }
source = "/2026/09/15/shadowing-the-standard-library.html"
raise "Missing backlink to a post that cites this article" unless urls.include?(source)
source_page = Nokogiri::HTML(File.read(File.join(root, "_site", source)))
description = source_page.at_css("meta[name='description']")["content"]
backlink = backlinks.find { |link| link["href"] == source }
raise "Backlink description does not match the source" unless backlink.parent.at_css(".related-desc")&.text == description
dates = document.css("aside.backlinks time").map { |time| time["datetime"] }
raise "Backlinks must be newest first" unless dates == dates.sort.reverse
related = document.css("aside.related-posts:not(.backlinks) a").map { |link| link["href"] }
raise "Related posts repeat backlinks" unless (related & urls).empty?

posts = Nokogiri::HTML(File.read(File.join(root, "_site/posts/index.html")))
mobile = posts.at_css("details.mobile-archives")
desktop = posts.at_css("aside.posts-sidebar")
raise "Mobile archives must precede the posts" unless mobile.at_xpath("following-sibling::div[@class='posts-main']")
raise "Archive links differ between layouts" unless mobile.css("a").map { |a| a["href"] } == desktop.css("a").map { |a| a["href"] }

home = Nokogiri::HTML(File.read(File.join(root, "_site/index.html")))
about = Nokogiri::HTML(File.read(File.join(root, "_site/about/index.html")))
profiles = [home, about].map do |page|
  records = page.css('script[type="application/ld+json"]').map { |script| JSON.parse(script.text) }
  records.find { |record| record["@type"] == "ProfilePage" }.fetch("mainEntity")
end
raise "Home and About describe different authors" unless profiles.first == profiles.last
author = JSON.parse(document.at_css('script[type="application/ld+json"]').text).fetch("author")
%w[@id @type name url].each do |field|
  raise "Article author differs from profile on #{field}" unless author.fetch(field) == profiles.first.fetch(field)
end

recent = home.css("#recent-posts + ul a.post-link").map { |link| link["href"] }
featured = home.css("#featured-writing + ul a.post-link").map { |link| link["href"] }
raise "Featured writing repeats recent posts" unless (featured & recent).empty?
raise "Too many featured posts" if featured.size > 5

index = JSON.parse(File.read(File.join(root, "_site/search.json"))).to_h { |post| [post["url"], post["tags"]] }
tags = featured.flat_map { |url| index.fetch(url) }
raise "Unexpected featured post type" if tags.intersect?(%w[weekly announcement satire])
raise "Too many featured posts on one topic" if tags.tally.values.any? { |count| count > 3 }

document.css("a.post-tag").each do |link|
  path = link["href"]
  raise "Expected a static tag archive" unless path.start_with?("/tags/")
  archive = Nokogiri::HTML(File.read(File.join(root, "_site", path, "index.html")))
  expected = index.select { |_, labels| labels.include?(link.text) }.keys
  actual = archive.css("a.post-link").map { |a| a["href"] }
  raise "Incorrect posts or ordering in #{path}" unless actual == expected

  alternate = archive.at_css('link[type="text/markdown"]')["href"]
  markdown = File.read(File.join(root, "_site", alternate))
  expected.each do |url|
    raise "Missing Markdown link for #{url}" unless markdown.include?(url.sub(/\.html\z/, ".md)"))
  end
end
