# Build static links so post navigation works without JavaScript.
module PostReading
  STOP = %w[the this that they them then their there here from some just more than
            have has was were are been had will would could should with about what
            how why who when where which and but for you your his her its into out
            all our one can not now new like after over time iraq iraqi iraqis
            http https www com news article read source archived original
            bbc cnn cnncom middle east reuters yahoo source via world story
            posted click link here full report said also been only last first
            people just they from could good more years year day says after
            today other some many because much very most them still into].freeze

  def self.words(text)
    text.downcase.scan(/[[:alpha:]]{3,}/).reject { |word| STOP.include?(word) }
  end

  def self.features(post, timeline)
    terms = Hash.new(0)
    body = post.content.gsub(%r{https?://\S+|<[^>]+>}, ' ')
    words(body).each { |word| terms[word] += 1 if terms[word] < 3 }
    words(post.data['title']).uniq.each { |word| terms[word] += 4 }
    Array(post.data['tags']).each { |tag| terms["tag:#{tag}"] = 5 }
    topic = timeline.dig(post.data['slug'], 'topic')
    terms["topic:#{topic}"] = 9 if topic
    terms
  end

  # Normalize term weights per story so long articles don't dominate.
  def self.vectors(posts, timeline)
    vectors = posts.to_h { |post| [post, features(post, timeline)] }
    counts = vectors.values.flat_map(&:keys).tally
    vectors.each_value do |terms|
      terms.delete_if { |word, _| counts[word] == 1 || counts[word] == posts.size }
      terms.each_key { |word| terms[word] *= Math.log(1.0 + posts.size.fdiv(counts[word])) }
      length = Math.sqrt(terms.values.sum { |weight| weight**2 })
      terms.transform_values! { |weight| weight / length }
    end
    vectors
  end

  def self.links(post)
    return unless post
    { 'url' => post.url, 'title' => post.data['title'], 'date' => post.date }
  end

  def self.build(site)
    posts = site.posts.docs.sort.reverse
    slugs = posts.to_h { |post| [File.basename(post.url), post] }
    groups = site.data.fetch('reading_groups').map { |group| group.filter_map { |slug| slugs[slug] } }
    navigation = {}
    posts.group_by { |p| p.data['categories'].first }.each_value do |section|
      vectors = vectors(section, site.data.fetch('iraq_timeline'))
      section.each_with_index do |post, i|
        newer = section[i - 1] if i.positive?
        older = section[i + 1]
        excluded = [post, newer, older]
        picks = groups.select { |g| g.include?(post) }.flatten.uniq - excluded
        unless picks.any? && post.data['categories'].first == 'blabbing'
          scored = (section - excluded - picks).filter_map do |candidate|
            score = vectors[post].sum { |word, weight| weight * vectors[candidate].fetch(word, 0) }
            [candidate, score] if score >= 0.025
          end
          picks.concat(scored.sort_by { |candidate, score| [-score, candidate.url] }.map(&:first))
        end
        navigation[post.url] = {
          'newer' => links(newer), 'older' => links(older),
          'stories' => picks.first(3).map { |p| links(p) }
        }
      end
    end
    navigation
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  site.data['post_reading'] = PostReading.build(site)
end
