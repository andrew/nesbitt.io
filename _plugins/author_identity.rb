module Jekyll
  module AuthorIdentity
    def author
      person = super
      id = page_drop.author["id"]
      person["@id"] = id if person && id
      person
    end
  end
end

Jekyll::SeoTag::JSONLDDrop.prepend(Jekyll::AuthorIdentity)
