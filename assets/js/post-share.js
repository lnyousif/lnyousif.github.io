(() => {
  const group = document.querySelector('.post-share');
  const { title, url } = group.dataset;
  const copy = group.querySelector('[data-copy]');
  const share = group.querySelector('[data-share]');
  const status = group.querySelector('[role="status"]');
  const field = group.querySelector('input');
  let timer;

  function reset() {
    clearTimeout(timer);
    field.hidden = true;
    status.textContent = '';
  }

  copy.hidden = false;
  copy.addEventListener('click', async () => {
    reset();
    try {
      await navigator.clipboard.writeText(url);
      status.textContent = 'Link copied';
      timer = setTimeout(reset, 3000);
    } catch {
      field.hidden = false;
      field.focus();
      field.select();
      status.textContent = 'Select and copy the link below.';
    }
  });

  if (navigator.share && (!navigator.canShare || navigator.canShare({ title, url }))) {
    share.hidden = false;
    share.addEventListener('click', async () => {
      reset();
      try {
        await navigator.share({ title, url });
      } catch (error) {
        if (error.name !== 'AbortError') status.textContent = 'Sharing unavailable. Try Copy link.';
      }
    });
  }
})();
