Jekyll::Hooks.register :site, :pre_render do |site|
  index = site.pages.find { |page| page.url == "/llms.txt" }
  index.content = "{% include llms.txt %}" if index
end
