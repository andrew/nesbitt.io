module Jekyll
  module FeaturedPosts
    def featured_posts(posts, links, recent_urls, time)
      by_url = posts.to_h { |post| [post.url, post] }
      cutoff = time.to_date << 6
      ranked = links.filter_map do |entry|
        post = by_url[entry["url"]]
        next unless post
        next if recent_urls.include?(post.url)
        next if post.data["tags"].intersect?(%w[weekly announcement satire])

        count = entry["inbound_from"].count do |url|
          source = by_url[url]
          source && source.date.to_date >= cutoff
        end
        [post, count, entry["inbound_count"]] if count.positive?
      end

      tag_counts = Hash.new(0)
      selected = []
      ranked.sort_by { |post, count, total| [-count, -total, post.url] }.each do |post, _, _|
        tags = post.data["tags"]
        next if tags.any? { |tag| tag_counts[tag] >= 3 }

        selected << post
        tags.each { |tag| tag_counts[tag] += 1 }
        break if selected.size == 5
      end
      selected
    end
  end
end

Liquid::Template.register_filter(Jekyll::FeaturedPosts)
