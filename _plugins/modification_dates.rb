require "open3"

module Jekyll
  class ModificationDates < Generator
    priority :high

    def generate(site)
      return unless File.exist?(site.in_source_dir(".git"))

      pages = site.pages.select { |page| page.data["raw_markdown"] }
      documents = site.posts.docs + pages
      sources = documents.flat_map { |doc| Array(doc.data["modified_sources"]) }.uniq
      dates = history(site.source, ["_posts", *pages.map(&:path), *sources])

      documents.each do |doc|
        paths = [doc.relative_path, *doc.data["modified_sources"]]
        updated = dates.values_at(*paths).compact.max
        next unless updated
        next if doc.is_a?(Document) && updated <= doc.date

        doc.data["last_modified_at"] ||= updated
      end
    end

    def history(root, paths)
      dates = {}
      log, status = Open3.capture2("git", "-c", "core.quotePath=false", "log", "--reverse", "--format=@%ct", "--raw",
                                  "--no-abbrev", "--find-renames", "--", *paths, chdir: root)
      raise "Could not read Git history" unless status.success?

      IO.popen(["git", "cat-file", "--batch"], "r+b", chdir: root) do |git|
        timestamp = nil
        log.each_line(chomp: true) do |line|
          if line.start_with?("@")
            timestamp = Time.at(line.delete_prefix("@").to_i)
            next
          end
          next unless line.start_with?(":")

          change, path, renamed = line.split("\t")
          _, _, before, after, kind = change.split
          if renamed
            dates[renamed] = dates.delete(path)
            path = renamed
          end
          if kind == "D"
            dates.delete(path)
            next
          end
          next if before == after
          if kind == "A"
            dates[path] = timestamp unless path.start_with?("_posts/")
          elsif content(git, before) != content(git, after)
            dates[path] = timestamp
          end
        end
      end
      dates
    end

    def content(git, id)
      git.puts(id)
      size = Integer(git.readline.split.last)
      text = git.read(size)
      git.read(1)
      # Ignore tag changes and publication metadata such as at_uri.
      text.sub(/\A---\n(.*?)\n---\n/m) do
        Regexp.last_match(1).lines(chomp: true).grep(/\A(?:title|description):/).join("\n")
      end
    end
  end
end
