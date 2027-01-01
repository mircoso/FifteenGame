// The AdSense banner below the game. tool/build_web.dart publishes this file
// only when ads are enabled in web_ads.json.
const box = document.getElementById('ad');
// Forks, previews and local tests must not send traffic to this account.
if (location.hostname === box.dataset.host) {
  const choice = box.querySelector('button');
  const fc = (window.googlefc = window.googlefc || {});
  fc.callbackQueue = fc.callbackQueue || [];
  // Google's consent message comes with the same script; once it is there,
  // visitors can change their choice.
  fc.callbackQueue.push({ CONSENT_API_READY: () => { choice.hidden = false; } });
  choice.addEventListener('click', () => fc.callbackQueue.push(fc.showRevocationMessage));

  const script = document.createElement('script');
  script.async = true;
  script.crossOrigin = 'anonymous';
  script.src = `https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=${box.querySelector('ins').dataset.adClient}`;
  // Offline or blocked: the game keeps the whole page.
  script.onload = () => {
    box.hidden = false;
    (window.adsbygoogle = window.adsbygoogle || []).push({});
  };
  document.head.append(script);
}
