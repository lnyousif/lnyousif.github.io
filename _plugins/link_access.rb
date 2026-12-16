require 'cgi'

module LinkAccess
  LOCK = '<rect x="4" y="10" width="16" height="12" rx="2"/><path d="M7 10V7a5 5 0 0 1 10 0v3M12 15v2"/>'
  USER = '<circle cx="12" cy="7" r="4"/><path d="M4 21v-2a8 6 0 0 1 16 0v2"/>'
  TYPES = {
    'metered' => [LOCK, 'Limited access', 'A subscription may be required after free views'],
    'paid' => [LOCK, 'Subscription required', 'Full access requires a paid subscription'],
    'login' => [USER, 'Sign-in required', 'Sign in or register to access this content']
  }.freeze

  def self.badge(kind)
    icon, label, hint = TYPES.fetch(kind)
    %(<small class="link-access access-#{kind}" title="#{hint}" style="white-space:nowrap;font-size:max(.75rem,.78em);font-weight:500">&#160;<svg aria-hidden="true" focusable="false" width="1.12em" height="1.12em" style="vertical-align:-.15em" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">#{icon}</svg> #{label}</small>)
  end
end

# Only annotate listed destinations. An archive or public mirror has its own URL.
Jekyll::Hooks.register [:pages, :documents], :post_render do |page|
  next unless page.output_ext == '.html' && page.output.include?('<a ')
  access = page.site.data.fetch('link_access')
  page.output = page.output.gsub(%r{<a\b[^>]*?\shref=["']([^"']+)["'][^>]*>.*?</a\s*>}mi) do |link|
    url = CGI.unescapeHTML(Regexp.last_match(1)).split('#', 2).first
    kind = access[url]
    next link unless kind && !link.include?('link-access')
    link.sub(%r{</a\s*>}i) { LinkAccess.badge(kind) + '</a>' }
  end
end
