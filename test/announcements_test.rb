require "tmpdir"
require_relative "../_social/announce"

class FakeAnnouncements < Announcements
  attr_accessor :posts, :offline
  attr_reader :statuses, :cards

  def initialize
    @posts = { "/old.html" => "Old post" }
    @statuses = []
    @cards = []
  end

  def request(url, body: nil, headers: {})
    case url
    when "#{SITE}/posts/"
      links = posts.keys.map { |path| %(<a class="post-link" href="#{path}"></a>) }
      Nokogiri::HTML5(%(<div class="posts-main">#{links.join}</div>))
    when /statuses$/
      statuses << body.fetch(:status)
      { "id" => "123" }
    when /createSession$/
      { "did" => "did:plc:example", "accessJwt" => "token" }
    when /createRecord$/
      raise "service unavailable" if offline == :bluesky
      cards << body.dig(:record, :embed, :external)
      { "uri" => "at://example" }
    else
      path = url.delete_prefix(SITE)
      raise "404" if offline == path
      Nokogiri::HTML5(%(<article><h1 class="post-title">#{posts.fetch(path)}</h1><p class="post-tagline">A &amp; B</p></article>))
    end
  end
end

%w[BSKY_HANDLE BSKY_APP_PASSWORD MASTODON_ACCESS_TOKEN].each { |name| ENV[name] = "fake" }

Dir.mktmpdir do |dir|
  file = File.join(dir, "posts.json")
  site = FakeAnnouncements.new
  site.run(file)
  site.posts["/old.html"] = "Edited title"
  site.posts["/twipm.html"] = "This Week in Package Management"
  site.posts["/twisc.html"] = "This Week in Source Control"
  site.offline = :bluesky
  begin
    site.run(file)
    abort "Expected a failed run"
  rescue RuntimeError => e
    raise unless e.message.include?("service unavailable")
  end
  site.offline = nil
  site.run(file)
  site.run(file)
  abort "Unexpected Mastodon announcements" unless site.statuses.size == 2 && site.statuses.include?(
    "This Week in Source Control\n\nA & B\n\nhttps://nesbitt.io/twisc.html"
  )
  abort "Wrong link cards" unless site.cards.map { |card| card[:uri] }.sort == %w[
    https://nesbitt.io/twipm.html https://nesbitt.io/twisc.html
  ]

  site.posts["/new.html"] = "New article"
  site.offline = "/new.html"
  begin
    site.run(file)
    abort "Expected a missing page failure"
  rescue RuntimeError => e
    raise unless e.message.include?("404")
  end
  abort "Announced before publication" unless site.cards.size == 2 && site.statuses.size == 2
  site.offline = nil
  site.run(file)
  abort "Missed the new article" unless site.cards.last[:title] == "New article" && site.statuses.size == 3
end
