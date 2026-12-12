# Run after jekyll-llmstxt writes the Markdown exports.
Jekyll::Hooks.register :site, :post_write, priority: :low do |site|
  next unless site.config.dig("llmstxt", "markdown")

  site.posts.docs.each do |post|
    path = site.in_dest_dir(Jekyll::LLMSMarkdownWriter.markdown_url(post))
    title, body = File.read(path).split("\n\n", 2)
    modified = post.data["last_modified_at"] || post.date
    canonical = File.join(site.config["url"], site.config["baseurl"].to_s, post.url)
    tags = post.data["tags"]

    File.open(path, "w") do |file|
      file.puts title, ""
      file.puts "- Published: #{post.date.xmlschema}"
      file.puts "- Modified: #{modified.xmlschema}"
      file.puts "- Tags: #{tags.join(', ')}" unless tags.empty?
      file.puts "- Canonical URL: <#{canonical}>", ""
      file.write(body)
    end
  end
end
