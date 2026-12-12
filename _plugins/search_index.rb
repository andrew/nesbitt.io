require "nokogiri"

module Jekyll
  module SearchIndex
    def search_index(posts)
      words = Hash.new { |hash, word| hash[word] = [] }
      entries = posts.each_with_index.map do |post, id|
        title = post.data["title"]
        tags = post.data["tags"]
        body = Nokogiri::HTML.fragment(post.content)
        body.css("script, style").remove
        text = [title, *tags, body.text].join(" ")
        text.downcase.scan(/[[:alnum:]]+/).uniq.each { |word| words[word] << id }

        { title: title, url: post.url, date: post.date.to_date, tags: tags }
      end
      { posts: entries, words: words }
    end
  end
end

Liquid::Template.register_filter(Jekyll::SearchIndex)
