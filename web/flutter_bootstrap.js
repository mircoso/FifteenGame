{{flutter_js}}
{{flutter_build_config}}

// Fallback fonts would come from Google; keep every request on this site.
_flutter.loader.load({
  config: {
    fontFallbackBaseUrl: 'fonts/',
    // Not the whole page: the ad banner, when there is one, sits below.
    hostElement: document.getElementById('game'),
  },
});

window.addEventListener('flutter-first-frame', async () => {
  document.getElementById('loading')?.remove();

  // sw.js only exists in builds made by tool/build_web.dart.
  if (!('serviceWorker' in navigator)) return;
  try {
    await navigator.serviceWorker.register('sw.js');
    const { active } = await navigator.serviceWorker.ready;
    // Which CanvasKit build is used depends on the browser, so tell the worker
    // what this page really loaded.
    active.postMessage(performance.getEntriesByType('resource').map((e) => e.name));
  } catch (e) {
    console.warn('Offline mode not available:', e);
  }
}, { once: true });
