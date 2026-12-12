require "net/http"
require "nokogiri"
require "json"
require "time"
require "digest"

class Announcements
  SITE = "https://nesbitt.io"
  NETWORKS = %w[mastodon bluesky].freeze

  def request(url, body: nil, headers: {})
    uri = URI(url)
    req = (body ? Net::HTTP::Post : Net::HTTP::Get).new(uri, headers)
    if body
      req.content_type = "application/json"
      req.body = JSON.generate(body)
    end
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 10, read_timeout: 20) do |http|
      http.request(req)
    end
    raise "#{uri.path} returned #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    body ? JSON.parse(response.body) : Nokogiri::HTML5(response.body)
  end

  def run(file = nil)
    paths = request("#{SITE}/posts/").css(".posts-main a.post-link").map { |a| a["href"] }.uniq.reverse
    raise "Missing post links" if paths.empty? || paths.any? { |path| !path.start_with?("/") }

    unless file && File.exist?(file)
      puts "Found #{paths.size} existing posts"
      return File.write(file, JSON.pretty_generate(paths.to_h { |path| [path, NETWORKS] })) if file
      paths = paths.last(1)
    end

    history = file ? JSON.parse(File.read(file)) : {}
    failures = []
    paths.each do |path|
      done = history[path] ||= []
      pending = NETWORKS - done
      next if pending.empty?

      url = SITE + path
      begin
        page = request(url)
        title = page.at_css("article .post-title").text.strip
        description = page.at_css("article .post-tagline")&.text.to_s.strip
        raise "Missing post title" if title.empty?
      rescue StandardError => e
        failures << "#{url}: #{e.message}"
        next
      end

      pending.each do |network|
        begin
          public_send(network, url, title, description, publish: !!file)
        rescue StandardError => e
          failures << "#{url} (#{network}): #{e.message}"
          next
        end
        next unless file

        done << network
        File.write(file, JSON.pretty_generate(history))
        puts "Shared #{url} on #{network}"
      end
    end
    raise failures.join("\n") unless failures.empty?
  end

  def mastodon(url, title, description, publish:)
    text = [title, description].reject(&:empty?).join("\n\n")
    status = "#{text.grapheme_clusters.take(475).join}\n\n#{url}"
    return puts status unless publish

    request("https://mastodon.social/api/v1/statuses",
      body: { status: status, visibility: "public" },
      headers: { "Authorization" => "Bearer #{ENV.fetch('MASTODON_ACCESS_TOKEN')}",
                 "Idempotency-Key" => Digest::SHA256.hexdigest(url) }).fetch("id")
  end

  def bluesky(url, title, description, publish:)
    collection = "app.bsky.feed.post"
    record = {
      "$type" => collection, text: title.grapheme_clusters.take(300).join, createdAt: Time.now.utc.iso8601,
      embed: { "$type" => "app.bsky.embed.external", external: { uri: url, title: title, description: description } }
    }
    return puts JSON.pretty_generate(record) unless publish

    @session ||= request("https://bsky.social/xrpc/com.atproto.server.createSession",
      body: { identifier: ENV.fetch("BSKY_HANDLE"), password: ENV.fetch("BSKY_APP_PASSWORD") })
    request("https://bsky.social/xrpc/com.atproto.repo.createRecord",
      body: { repo: @session.fetch("did"), collection: collection, record: record },
      headers: { "Authorization" => "Bearer #{@session.fetch('accessJwt')}" }).fetch("uri")
  end
end

if $PROGRAM_NAME == __FILE__
  abort "Expected --publish HISTORY or no arguments" unless ARGV.empty? || (ARGV.size == 2 && ARGV.first == "--publish")
  Announcements.new.run(ARGV[1])
end
