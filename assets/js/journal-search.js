const searchForm = document.getElementById('journal-search-form');
const searchInput = document.getElementById('journal-search-query');
const searchStatus = document.getElementById('journal-search-status');
const searchResults = document.getElementById('journal-search-results');
let searchIndex;
let searchRequest = 0;

async function showResults() {
  const query = searchInput.value.trim().toLowerCase();
  if (!query) return;
  const request = ++searchRequest;
  searchStatus.textContent = 'Searching…';
  searchResults.replaceChildren();

  try {
    searchIndex ??= await fetch(searchForm.dataset.index).then((response) => {
      if (!response.ok) throw new Error('Search index unavailable');
      return response.json();
    });
    if (request !== searchRequest) return;

    const words = query.split(/\s+/);
    const matches = searchIndex.filter(({ title, description, topics }) => {
      const text = [title, description, topics].join(' ').toLowerCase();
      return words.every((word) => text.includes(word));
    });

    searchStatus.textContent = matches.length
      ? `${matches.length} result${matches.length === 1 ? '' : 's'}`
      : 'No matching posts. Try another word.';

    for (const { url, title } of matches) {
      const item = document.createElement('li');
      const link = document.createElement('a');
      link.href = url;
      link.textContent = title;
      item.append(link);
      searchResults.append(item);
    }
  } catch {
    if (request === searchRequest) searchStatus.textContent = 'Search is unavailable. Please try again.';
  }
}

searchForm.addEventListener('submit', (event) => {
  event.preventDefault();
  const url = new URL(location.href);
  url.searchParams.set('q', searchInput.value.trim());
  history.replaceState(history.state, '', url);
  showResults();
});

searchInput.value = new URLSearchParams(location.search).get('q') || '';
if (searchInput.value) showResults();
