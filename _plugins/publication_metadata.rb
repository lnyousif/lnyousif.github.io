require 'nokogiri'
require 'json'
require 'cgi'

# Pagination copies the same homepage because the homepage uses site.posts.
# Retain old addresses, but list just the original in the sitemap.
Jekyll::Hooks.register :site, :pre_render do |site|
  site.pages.each do |page|
    next unless page.url.match?(%r{\A/page\d+/\z}) && page.pager
    page.data['sitemap'] = false
    page.data['canonical_url'] = site.config['url'] + '/'
  end
end

module PublicationMetadata
  CARDS = {
    'author' => 'Laith Yousif, writer, engineer and stand-up comic',
    'book' => 'Baghdad to Brooklyn, a memoir by Laith Yousif, with the book cover',
    'iraq' => 'Baghdad to New York — the Iraq archive, with the Tigris in Baghdad',
    'museums' => 'Museums of Iraq — Laith Yousif’s Iraq archive',
    'art' => 'Iraqi Art — Laith Yousif’s Iraq archive',
    'music' => 'Music of Iraq — Laith Yousif’s Iraq archive',
    'poetry' => 'شهرزاد — Shahrazad, Arabic poetry by Laith Yousif',
    'tech' => 'Notes on Technology, with an illustration of a desktop computer',
    'blabbing' => 'Blabbing Wisefully — comedy and code, with a stage microphone'
  }.freeze

  def excerpt_text(content, title)
    body = Nokogiri::HTML5.fragment(content.to_s)
    body.css('script,style,pre,iframe').remove
    text = body.css('p,li').map(&:text).join(' ').gsub(%r{https?://\S+}, '').gsub(/\s+/, ' ').strip
    text = text.gsub(' (archived)', '')
    text = text.sub(/\A#{Regexp.escape(title)}\s+/i, '') if text.length > title.length + 65
    return "#{title} — from Laith Yousif’s writing archive." if text.empty? || text == title
    return text if text.length <= 165
    short = text[0, 162].sub(/\s+\S*\z/, '')
    sentence = short[/\A.{64,}[.!?](?=\s|$)/]
    sentence || short.sub(/[,:;—–-]+\z/, '').rstrip + '…'
  end

  def publication_metadata(html, page)
    site = @context.registers[:site]
    root = site.config.fetch('url')
    head = Nokogiri::HTML5.fragment(html)
    canonical = head.at_css('link[rel=canonical]')['href']
    url = page['url'].sub(%r{index\.html$}, '')
    url = '/' if url.match?(%r{\A/page\d+/\z})
    title = head.at_css('meta[property="og:title"]')['content']
    desc = head.at_css('meta[name=description]')['content']
    card = 'author'
    lang = 'en'
    post = url.start_with?('/posts/') && url != '/posts/'
    if post
      story = site.data['iraq_timeline'][page['slug']]
      desc = page['description'] || story&.fetch('note') || excerpt_text(page['content'], title)
      case page['categories'].first
      when 'iraq-blog'
        card = { 'Music'=>'music', 'Art'=>'art', 'Museums'=>'museums' }.fetch(story&.fetch('topic'), 'iraq')
      when 'baghdad-to-brooklyn' then card = 'book'
      when 'shahrazad' then card = 'poetry'; lang = 'ar'
      when 'blabbing' then card = page['tags'].include?('comedy') ? 'blabbing' : 'tech'
      end
    elsif url.start_with?('/tags/', '/categories/')
      topic = CGI.unescape(File.basename(url)).tr('-', ' ').split.map(&:capitalize).join(' ')
      topic = { 'Fbtny'=>'From Baghdad to New York', 'Gtd'=>'GTD', 'C'=>'C#' }.fetch(topic, topic)
      title = "#{topic} — Writing Archive"
      desc = "Browse posts filed under #{topic} in Laith Yousif’s archive, with links to each story and its original publication date."
      card = 'blabbing' if %w[Comedy Humor].include?(topic)
      card = 'poetry' if %w[عربي شعر].include?(topic)
      card = 'book' if %w[Memoir Brooklyn Release Writing].include?(topic)
      card = 'tech' if %w[Computers Azure C# Cheatsheet Git Guide GTD Microsoft Productivity Trello].include?(topic)
      card = 'iraq' if %w[fbtny iraq].include?(File.basename(url))
    elsif %w[/press/ /buy/ /excerpt/ /baghdad/ /dubai/ /new-york/].include?(url)
      card = 'book'
    end
    title, desc, card = site.data['previews'].fetch(url, [title, desc, card])
    image = "#{root}/assets/previews/#{card}.jpg"
    head.at_css('title').content = title.include?('Laith Yousif') || lang == 'ar' ? title : "#{title} | Laith Yousif"
    head.css('meta[property^="og:"],meta[name^="twitter:"],meta[name="description"],link[rel=next],link[rel=prev]').remove
    fields = {
      'description'=>desc, 'og:description'=>desc, 'og:title'=>title, 'og:url'=>canonical,
      'og:site_name'=>site.config['title'], 'og:type'=>post ? 'article' : 'website',
      'og:locale'=>lang == 'ar' ? 'ar_IQ' : 'en_US',
      'og:image'=>image, 'og:image:width'=>'1200', 'og:image:height'=>'630',
      'og:image:type'=>'image/jpeg', 'og:image:alt'=>CARDS.fetch(card),
      'twitter:card'=>'summary_large_image', 'twitter:title'=>title, 'twitter:description'=>desc,
      'twitter:image'=>image, 'twitter:image:alt'=>CARDS.fetch(card),
      'twitter:site'=>'@lnyousif', 'twitter:creator'=>'@lnyousif'
    }
    fields['robots'] = 'max-image-preview:large' unless page['sitemap'] == false || page['noindex'] || page['no_index']
    fields.each do |key, value|
      tag = Nokogiri::XML::Node.new('meta', head.document)
      tag[key.start_with?('og:') ? 'property' : 'name'] = key
      tag['content'] = value
      head.add_child(tag)
    end
    script = head.at_css('script[type="application/ld+json"]')
    data = JSON.parse(script.content)
    data.merge!('headline'=>title, 'description'=>desc, 'inLanguage'=>lang, 'image'=>image)
    person = { '@type'=>'Person', 'name'=>'Laith Yousif', 'url'=>"#{root}/about/", '@id'=>"#{root}/about/#author" }
    data['publisher'] = person
    data['author'] = person if post
    if url == '/about/'
      data['@type'] = 'ProfilePage'
      data['mainEntity'] = person.merge('sameAs'=>site.config.dig('social', 'links'))
    elsif url == '/pages/baghdad-to-brooklyn/'
      data['mainEntity'] = { '@type'=>'Book', 'name'=>'Baghdad to Brooklyn', 'author'=>person,
        'isbn'=>'9798950391057', 'image'=>"#{root}/assets/img/book-cover.jpg", 'url'=>canonical }
    end
    script.content = JSON.generate(data).gsub('<', '\u003c')
    head.to_html
  end
end

Liquid::Template.register_filter(PublicationMetadata)
