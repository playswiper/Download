(() => {
  if (window.__swiperNativeOfflineInstalled) return;
  window.__swiperNativeOfflineInstalled = true;
  const DB_NAME = 'swiper-native-offline-v1';
  const STORE = 'public-get-cache';
  const onlineOnly = /\b(shop|store|buy|purchase|multiplayer|quick\s*play|online\s*lobbies?|lobbies|friends?|chat|messages?|calls?|trade|trading|radio|challenge|invite|matchmaking|duel|publish|upload|request|submit|report|sign.?in|sign.?up|log.?in|login|register|password\s*reset)\b/i;
  let connected = navigator.onLine !== false;

  function openCache() {
    return new Promise((resolve, reject) => {
      const req = indexedDB.open(DB_NAME, 1);
      req.onupgradeneeded = () => {
        if (!req.result.objectStoreNames.contains(STORE)) req.result.createObjectStore(STORE, { keyPath: 'url' });
      };
      req.onsuccess = () => resolve(req.result);
      req.onerror = () => reject(req.error);
    });
  }
  async function getCached(url) {
    try {
      const db = await openCache();
      return await new Promise((resolve, reject) => {
        const req = db.transaction(STORE, 'readonly').objectStore(STORE).get(url);
        req.onsuccess = () => resolve(req.result || null);
        req.onerror = () => reject(req.error);
      });
    } catch (_) { return null; }
  }
  async function saveCached(url, body) {
    try {
      const db = await openCache();
      await new Promise((resolve, reject) => {
        const tx = db.transaction(STORE, 'readwrite');
        tx.objectStore(STORE).put({ url, body, savedAt: Date.now() });
        tx.oncomplete = resolve;
        tx.onerror = () => reject(tx.error);
      });
    } catch (_) {}
  }
  function tableFor(url) {
    const match = url.pathname.match(/\/rest\/v1\/(swipe_scores|swiper_levels)$/);
    return match ? match[1] : null;
  }
  function cachedResponse(entry, url) {
    let rows = JSON.parse(entry.body);
    if (!Array.isArray(rows)) throw new Error('Invalid cache');
    if (url.pathname.endsWith('/swipe_scores')) {
      const mode = url.searchParams.get('mode');
      if (mode && mode.startsWith('eq.')) rows = rows.filter(row => String(row.mode) === mode.slice(3));
      const order = url.searchParams.get('order');
      if (order && order.startsWith('score.')) {
        rows = [...rows].sort((a, b) => order.endsWith('.desc') ? Number(b.score) - Number(a.score) : Number(a.score) - Number(b.score));
      }
    }
    const limit = Number(url.searchParams.get('limit'));
    if (Number.isFinite(limit) && limit > 0) rows = rows.slice(0, limit);
    return new Response(JSON.stringify(rows), { status: 200, headers: { 'content-type': 'application/json', 'x-swiper-offline-cache': '1' } });
  }

  async function getOfflineEntry(requestUrl, url) {
    let saved = await getCached(requestUrl);
    if (!saved && tableFor(url) === 'swipe_scores' && url.searchParams.has('mode')) {
      const allModes = new URL(url.href);
      allModes.searchParams.delete('mode');
      saved = await getCached(allModes.href);
    }
    if (!saved) {
      const table = tableFor(url);
      const snapshot = window.__SWIPER_OFFLINE_SNAPSHOT__?.tables?.[table];
      const rows = Array.isArray(snapshot) ? snapshot : snapshot?.rows;
      if (Array.isArray(rows)) saved = { body: JSON.stringify(rows) };
    }
    return saved;
  }

  const nativeFetch = window.fetch.bind(window);
  window.fetch = async (input, init) => {
    let req;
    try { req = new Request(input, init); } catch (_) { return nativeFetch(input, init); }
    let url;
    try { url = new URL(req.url, location.href); } catch (_) { return nativeFetch(req); }
    if (req.method !== 'GET' || !tableFor(url)) return nativeFetch(req);

    if (!connected || navigator.onLine === false) {
      const saved = await getOfflineEntry(req.url, url);
      if (saved) { try { return cachedResponse(saved, url); } catch (_) {} }
    }
    try {
      const response = await nativeFetch(req);
      if (response.ok) {
        const body = await response.clone().text();
        if (body.length < 8 * 1024 * 1024) void saveCached(req.url, body);
      }
      return response;
    } catch (error) {
      const saved = await getOfflineEntry(req.url, url);
      if (saved) { try { return cachedResponse(saved, url); } catch (_) {} }
      throw error;
    }
  };

  function refreshControls() {
    const offline = !connected;
    document.querySelectorAll('button,[role="button"],input[type="button"],input[type="submit"]').forEach(el => {
      const label = [el.innerText, el.textContent, el.getAttribute('aria-label'), el.getAttribute('title'), el.value].filter(Boolean).join(' ').replace(/\s+/g, ' ').trim();
      if (!label || !onlineOnly.test(label)) return;
      if (offline) {
        if (!el.dataset.swiperWasDisabled) el.dataset.swiperWasDisabled = el.disabled ? '1' : '0';
        el.classList.add('swiper-offline-disabled');
        el.setAttribute('aria-disabled', 'true');
        if ('disabled' in el) el.disabled = true;
        el.title = 'Connect to the internet to use this feature';
      } else if (el.classList.contains('swiper-offline-disabled')) {
        el.classList.remove('swiper-offline-disabled');
        el.removeAttribute('aria-disabled');
        if ('disabled' in el) el.disabled = el.dataset.swiperWasDisabled === '1';
        delete el.dataset.swiperWasDisabled;
        if (el.title === 'Connect to the internet to use this feature') el.removeAttribute('title');
      }
    });
  }
  function setOffline(offline) {
    connected = !offline;
    document.documentElement.dataset.swiperOffline = offline ? 'true' : 'false';
    document.documentElement.classList.toggle('swiper-native-offline', offline);
    refreshControls();
    window.dispatchEvent(new CustomEvent('swiper:connectionchange', { detail: { online: !offline } }));
  }
  let probing = false;
  async function checkConnection() {
    if (probing) return;
    probing = true;
    if (navigator.onLine === false) { setOffline(true); probing = false; return; }
    try {
      const controller = new AbortController();
      const timeout = setTimeout(() => controller.abort(), 3500);
      await nativeFetch('https://upghyzhawctughyojwpo.supabase.co/rest/v1/?native-check=' + Date.now(), { cache: 'no-store', mode: 'no-cors', signal: controller.signal });
      clearTimeout(timeout);
      setOffline(false);
    } catch (_) { setOffline(true); }
    finally { probing = false; }
  }
  const style = document.createElement('style');
  style.textContent = '.swiper-offline-disabled{opacity:.30!important;filter:grayscale(1)!important;cursor:not-allowed!important;pointer-events:none!important}.swiper-offline-disabled *{cursor:not-allowed!important}';
  (document.head || document.documentElement).append(style);
  addEventListener('online', checkConnection);
  addEventListener('offline', () => setOffline(true));
  new MutationObserver(refreshControls).observe(document.documentElement, { childList: true, subtree: true, attributes: true, attributeFilter: ['aria-label', 'title'] });
  setOffline(!navigator.onLine);
  refreshControls();
  void checkConnection();
  setInterval(checkConnection, 15000);
})();