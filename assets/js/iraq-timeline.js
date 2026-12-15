(() => {
  const root = document.querySelector('.iraq-time');
  if (!root) return;
  const tools = root.querySelector('.it-tools');
  const buttons = [...tools.querySelectorAll('button')];
  const [jump, order] = tools.querySelectorAll('select');
  const list = root.querySelector('ol');
  const entries = [...list.children];
  const params = new URLSearchParams(location.search);
  let active = buttons.find(b => b.textContent === params.get('topic')) || buttons[0];
  order.value = params.get('order') === 'asc' ? 'asc' : 'desc';

  function render() {
    for (const button of buttons) button.setAttribute('aria-pressed', String(button === active));
    const sorted = order.value === 'asc' ? [...entries].reverse() : entries;
    list.replaceChildren(...sorted);
    jump.length = 1;
    const years = new Map();
    let count = 0;
    for (const entry of sorted) {
      const {topic, year} = entry.dataset;
      entry.hidden = active !== buttons[0] && active.textContent !== topic;
      if (entry.hidden) continue;
      count++;
      if (!years.has(year)) {
        years.set(year, entry);
        jump.add(new Option(year, year));
      }
    }
    tools.querySelector('[role=status]').textContent = count + (count === 1 ? ' story' : ' stories');
    jump.onchange = () => {
      const entry = years.get(jump.value);
      if (!entry) return;
      entry.querySelector('a').focus({preventScroll: true});
      entry.scrollIntoView({block: 'start'});
      jump.value = '';
    };
    const url = new URL(location.href);
    if (active === buttons[0]) url.searchParams.delete('topic');
    else url.searchParams.set('topic', active.textContent);
    if (order.value === 'asc') url.searchParams.set('order', 'asc');
    else url.searchParams.delete('order');
    if (url.href !== location.href) history.replaceState(history.state, '', url);
  }

  for (const button of buttons) button.onclick = () => { active = button; render(); };
  order.onchange = render;
  tools.hidden = false;
  render();
})();
