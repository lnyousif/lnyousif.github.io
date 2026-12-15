(() => {
  const article = document.querySelector('article.post');
  const title = article.querySelector('.post-title');
  const progress = document.createElement('progress');
  progress.className = 'read-progress';
  progress.setAttribute('aria-label', 'Reading progress');
  progress.max = 100;
  progress.value = 0;

  const topButton = document.createElement('button');
  topButton.type = 'button';
  topButton.className = 'read-top';
  topButton.hidden = true;
  topButton.setAttribute('aria-label', 'Back to top');
  topButton.title = 'Back to top';
  topButton.innerHTML = '<span aria-hidden="true">↑</span><span>Back to top</span>';
  document.body.append(progress);
  document.querySelector('#_navbar .nav-span').append(topButton);

  function update() {
    // Finish when the article's last line is in view, excluding recommendations.
    const distance = article.getBoundingClientRect().bottom + window.scrollY - window.innerHeight;
    progress.hidden = distance <= 0;
    progress.value = distance > 0 ? Math.min(100, Math.max(0, 100 * window.scrollY / distance)) : 0;
    topButton.hidden = window.scrollY < window.innerHeight;
  }

  topButton.addEventListener('click', () => {
    title.tabIndex = -1;
    title.focus({ preventScroll: true });
    const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    window.scrollTo({ top: 0, behavior: reduced ? 'instant' : 'smooth' });
  });

  window.addEventListener('scroll', update, { passive: true });
  window.addEventListener('resize', update);
  window.addEventListener('pageshow', update);
  if ('ResizeObserver' in window) new ResizeObserver(update).observe(article);
  update();
})();
