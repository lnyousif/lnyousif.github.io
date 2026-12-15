(() => {
  const form = document.getElementById('journal-search-form');
  const status = document.getElementById('journal-search-status');
  const results = document.getElementById('journal-search-results');
  const fields = ['q', 'section', 'year'];
  const params = new URLSearchParams(location.search);
  const sections = new Map(Array.from(form.elements.section.options, o => [o.value, o.text]));
  let indexPromise;
  let revision = 0;

  function fold(text) {
    return text.toLowerCase().normalize('NFD').replace(/[\p{M}ـ]/gu, '');
  }

  function tokens(text) {
    return Array.from(text.matchAll(/[\p{L}\p{M}\p{N}+#]+/gu), match => ({
      word: fold(match[0]), start: match.index, end: match.index + match[0].length
    }));
  }

  async function loadIndex() {
    const response = await fetch(form.dataset.index);
    if (!response.ok) throw new Error('Search index unavailable');
    const posts = await response.json();
    for (const post of posts) {
      post.body = post.body.replace(/&nbsp;/g, ' ').replace(/&lt;/g, '<')
        .replace(/&gt;/g, '>').replace(/&amp;/g, '&');
      post.titleWords = tokens(post.title);
      post.bodyWords = tokens(post.body);
      post.meta = tokens([post.description, post.topics, sections.get(post.section)].join(' '));
    }
    return posts;
  }

  function excerpt(post, terms) {
    const p = document.createElement('p');
    p.dir = 'auto';
    const hits = post.bodyWords.filter(t => terms.some(term => t.word.startsWith(term)));
    const text = post.body;
    const start = text.lastIndexOf(' ', Math.max(0, (hits[0]?.start || 0) - 55)) + 1;
    const boundary = text.indexOf(' ', start + 165);
    const end = boundary < 0 ? text.length : boundary;
    if (start) p.append('…');
    let cursor = start;
    for (const hit of hits) {
      if (hit.start >= end) break;
      const mark = document.createElement('mark');
      mark.textContent = text.slice(hit.start, hit.end);
      p.append(text.slice(cursor, hit.start), mark);
      cursor = hit.end;
    }
    p.append(text.slice(cursor, end), end < text.length ? '…' : '');
    return p;
  }

  async function search() {
    const current = ++revision;
    const url = new URL(location.href);
    for (const key of fields) {
      const value = form.elements[key].value.trim();
      if (value) url.searchParams.set(key, value);
      else url.searchParams.delete(key);
    }
    history.replaceState(history.state, '', url);
    results.replaceChildren();
    const { q, section, year } = Object.fromEntries(url.searchParams);
    const terms = tokens(q || '').map(t => t.word).filter(Boolean);
    if (!terms.length && !section && !year) {
      status.textContent = q ? 'Try a word or select a year.' : 'Enter a word or choose a section or year to browse.';
      return;
    }
    status.textContent = 'Searching…';
    try {
      const posts = await (indexPromise ??= loadIndex());
      if (current !== revision) return;
      const matches = [];
      for (const post of posts) {
        if (section && section !== post.section || year && !post.date.startsWith(year)) continue;
        let score = 0;
        const found = terms.every(term => {
          const test = t => t.word.startsWith(term);
          if (post.titleWords.some(test)) score += 2;
          else if (post.bodyWords.some(test)) score++;
          else return post.meta.some(test);
          return true;
        });
        if (found) matches.push({ post, score });
      }
      matches.sort((a, b) => b.score - a.score);
      status.textContent = matches.length
        ? matches.length + (matches.length === 1 ? ' result' : ' results')
        : 'No matching posts. Try another word or clear a filter.';
      const fragment = document.createDocumentFragment();
      for (const { post } of matches) {
        const item = document.createElement('li');
        const label = document.createElement('small');
        label.textContent = post.date + ' · ' + sections.get(post.section);
        const link = document.createElement('a');
        link.dir = 'auto';
        link.href = post.url;
        link.textContent = post.title;
        item.append(label, link, excerpt(post, terms));
        fragment.append(item);
      }
      results.append(fragment);
    } catch {
      indexPromise = null;
      if (current === revision) status.textContent = 'Search is unavailable. Please try again.';
    }
  }

  form.addEventListener('submit', event => { event.preventDefault(); search(); });
  for (const key of fields) {
    form.elements[key].value = params.get(key) || '';
    if (key !== 'q') form.elements[key].addEventListener('change', search);
  }
  form.addEventListener('reset', () => setTimeout(search, 0));
  for (const field of form.querySelectorAll('select')) {
    if (field.selectedIndex < 0) field.selectedIndex = 0;
  }
  search();
})();
