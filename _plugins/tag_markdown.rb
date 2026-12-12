Jekyll::Hooks.register :site, :post_write do |site|
  base = File.join(site.config["url"], site.config["baseurl"].to_s)
  site.config["archives"].each do |archive|
    next unless archive.type == "tag"

    path = site.in_dest_dir(Jekyll::LLMSMarkdownWriter.markdown_url(archive))
    File.open(path, "w") do |file|
      file.puts "# Posts tagged #{archive.title}", ""
      archive.posts.each do |post|
        url = File.join(base, Jekyll::LLMSMarkdownWriter.markdown_url(post))
        file.puts "- #{post.date.to_date} [#{post.data["title"]}](#{url})"
      end
      file.puts Jekyll::LLMSMarkdownWriter.footer(site, archive)
    end
  end
end
