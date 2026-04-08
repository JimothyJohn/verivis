/*
 * Verivis — Shared Theme Toggle
 * Include on every page. Reads/writes localStorage('verivis-theme').
 * Calls window.onThemeChange() after switching if defined.
 */
(function() {
  const btn = document.getElementById('themeToggle');
  if (!btn) return;

  function getTheme() {
    return document.documentElement.getAttribute('data-theme');
  }

  function setTheme(t) {
    document.documentElement.setAttribute('data-theme', t);
    btn.textContent = t === 'light' ? 'dark' : 'light';
    localStorage.setItem('verivis-theme', t);
    if (typeof window.onThemeChange === 'function') {
      requestAnimationFrame(window.onThemeChange);
    }
  }

  // Init from saved preference or system default
  var saved = localStorage.getItem('verivis-theme');
  if (saved) {
    setTheme(saved);
  } else if (window.matchMedia('(prefers-color-scheme: dark)').matches) {
    setTheme('dark');
  }

  btn.addEventListener('click', function() {
    setTheme(getTheme() === 'light' ? 'dark' : 'light');
  });

  // Expose for other scripts
  window.getTheme = getTheme;
  window.setTheme = setTheme;
})();
