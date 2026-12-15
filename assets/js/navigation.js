(() => {
  const drawer = document.getElementById('_drawer');
  const menu = document.getElementById('_menu');
  const sidebar = document.getElementById('_sidebar');
  const main = document.getElementById('_main');
  const toolbar = document.getElementById('_navbar');
  const close = sidebar.querySelector('.drawer-close');
  const more = sidebar.querySelector('.sidebar-more');
  const home = sidebar.querySelector('#_drawer--opened');
  const breakpoint = getComputedStyle(document.documentElement).getPropertyValue('--break-point-3').trim();
  const desktop = matchMedia('(min-width: ' + (breakpoint || '64em') + ')');

  for (const link of sidebar.querySelectorAll('.sidebar-nav-item')) {
    if (link.pathname === location.pathname) link.setAttribute('aria-current', 'page');
  }

  function update() {
    const open = drawer.opened;
    menu.setAttribute('aria-expanded', String(open));
    close.hidden = !open;
    sidebar.inert = !open && !desktop.matches;
    main.inert = toolbar.inert = open;
  }

  function setup() {
    menu.setAttribute('aria-controls', '_sidebar');
    let wasOpen = drawer.opened;
    update();
    desktop.addEventListener('change', update);
    drawer.addEventListener('hy-drawer-transitioned', () => {
      update();
      const open = drawer.opened;
      if (open && !wasOpen) home.focus();
      if (!open && wasOpen) menu.focus({ preventScroll: true });
      wasOpen = open;
    });
    close.addEventListener('click', () => drawer.close());
    document.addEventListener('keydown', event => {
      if (event.key !== 'Escape') return;
      if (more.open && more.contains(document.activeElement)) {
        more.open = false;
        more.querySelector('summary').focus();
      } else if (drawer.opened) {
        drawer.close();
      }
    });
  }
  if (drawer.classList.contains('loaded')) setup();
  else drawer.addEventListener('hy-drawer-init', setup, { once: true });
})();
