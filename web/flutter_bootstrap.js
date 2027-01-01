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

// Counts visits without cookies (https://www.goatcounter.com). Forks, previews
// and local tests must not count as visits to this site.
if (location.hostname === 'fifteen.mircoso.com') {
  const counter = document.createElement('script');
  counter.dataset.goatcounter = 'https://fifteen.goatcounter.com/count';
  counter.async = true;
  counter.src = 'https://gc.zgo.at/count.js';
  document.head.append(counter);
}

// Never reload under a game being played. The app changes the address without
// firing events, hence the polling; it only runs while an update is waiting.
const notPlaying = () => new Promise((resolve) => {
  const check = () =>
    location.hash.startsWith('#/game') ? setTimeout(check, 1000) : resolve();
  check();
});

// Loads a new version by itself: now if possible, else when the game is left.
async function keepUpToDate() {
  const worker = navigator.serviceWorker;
  let controlled = !!worker.controller;
  worker.addEventListener('controllerchange', async () => {
    // The very first worker belongs to the version already on screen.
    if (!controlled) {
      controlled = true;
      return;
    }
    await notPlaying();
    location.reload();
  });

  const registration = await worker.register('sw.js');
  const takeOver = async () => {
    if (!registration.waiting || !worker.controller) return;
    await notPlaying();
    registration.waiting?.postMessage('update');
  };
  const watch = (installing) => installing?.addEventListener('statechange', () => {
    if (installing.state === 'installed') takeOver();
  });
  registration.addEventListener('updatefound', () => watch(registration.installing));
  watch(registration.installing);
  takeOver();

  // An app on the home screen can stay open for days: look again on return.
  document.addEventListener('visibilitychange', () => {
    if (document.visibilityState === 'visible') registration.update().catch(() => {});
  });
}

window.addEventListener('flutter-first-frame', async () => {
  document.getElementById('loading')?.remove();

  // sw.js only exists in builds made by tool/build_web.dart.
  if (!('serviceWorker' in navigator)) return;
  try {
    await keepUpToDate();
    const { active } = await navigator.serviceWorker.ready;
    // Which CanvasKit build is used depends on the browser, so tell the worker
    // what this page really loaded.
    active.postMessage(performance.getEntriesByType('resource').map((e) => e.name));
  } catch (e) {
    console.warn('Offline mode not available:', e);
  }
}, { once: true });
