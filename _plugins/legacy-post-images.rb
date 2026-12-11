# Resolve legacy Chirpy front-matter images from the site root before SEO and
# Hydejack render them. Run after Jekyll has read each post's front matter.
Jekyll::Hooks.register :site, :post_read do |site|
  site.posts.docs.each do |post|
    image = post.data['image']
    if image.is_a?(Hash) && image['path'].is_a?(String) && image['path'].start_with?('assets/')
      image['path'] = "/#{image['path']}"
    elsif image.is_a?(String) && image.start_with?('assets/')
      post.data['image'] = "/#{image}"
    end
  end
end
