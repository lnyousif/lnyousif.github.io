# Resolve old Chirpy image paths before Hydejack and the SEO plugin render them.
# The Iraq archive shares a cover, so its replacement lives here instead of
# requiring changes to each historical post.
Jekyll::Hooks.register :site, :post_read do |site|
  site.posts.docs.each do |post|
    image = post.data['image']
    path = image.is_a?(Hash) ? image['path'] : image
    next unless path.is_a?(String)

    path = "/#{path}" if path.start_with?('assets/')
    if path == '/assets/laith/images/fbtn.svg'
      path = '/assets/laith/images/from-baghdad-to-new-york.jpg'
    end

    if image.is_a?(Hash)
      image['path'] = path
    else
      post.data['image'] = path
    end
  end
end
