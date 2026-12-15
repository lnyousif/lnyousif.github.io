# Apply responsive sources to rendered HTML only. Feed, metadata, download
# links and the original image in each picture remain unchanged.
Jekyll::Hooks.register [:pages, :documents], :post_render do |page|
  next unless page.output_ext == '.html' && page.output.include?('<img')
  images = page.site.data.fetch('responsive_images')
  page.output = page.output.gsub(/<img\b[^>]*>/i) do |tag|
    path = tag[/\bsrc="([^"]+)"/, 1]
    variant = images[path]
    next tag unless variant && !tag.include?('srcset=')

    attrs = []
    if path.start_with?('/assets/laith/posts/')
      attrs << 'loading="lazy"'
      attrs << %Q(width="#{variant['width']}" height="#{variant['height']}") unless tag.include?('width=')
    elsif path == '/assets/img/avatar.png'
      attrs << 'loading="lazy"'
    elsif path.end_with?('/from-baghdad-to-new-york.jpg')
      tag = tag.sub('loading="lazy"', 'loading="eager"')
    end
    tag = tag.sub('<img ', "<img #{attrs.join(' ')} ") unless attrs.empty?
    %Q(<picture class="site-picture"><source type="image/webp" sizes="#{variant['sizes']}" srcset="#{variant['srcset']}">#{tag}</picture>)
  end
end
