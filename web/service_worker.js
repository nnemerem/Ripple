// Sparrow PWA Service Worker
// Caches the app shell and serves it offline.
// API responses (Supabase) use a network-first strategy with cache fallback.

const CACHE_NAME = 'sparrow-v1';
const APP_SHELL_URLS = [
  './',
  './index.html',
  './manifest.json',
  './favicon.png',
  './icons/Icon-192.png',
  './icons/Icon-512.png',
  './icons/Icon-maskable-192.png',
  './icons/Icon-maskable-512.png',
];

// Supabase API endpoints to cache (network-first, cache fallback)
const API_CACHE_NAME = 'sparrow-api-v1';
const API_URL_PATTERNS = [
  'rest/v1/',
  'realtime/v1/',
];

// Install: cache the app shell
self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => {
      return cache.addAll(APP_SHELL_URLS);
    }),
  );
});

// Activate: clean up old caches
self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((cacheNames) => {
      return Promise.all(
        cacheNames
          .filter((name) => name !== CACHE_NAME && name !== API_CACHE_NAME)
          .map((name) => caches.delete(name)),
      );
    }),
  );
});

// Fetch: app shell — cache-first; API — network-first with cache fallback
self.addEventListener('fetch', (event) => {
  const url = new URL(event.request.url);

  // App shell requests (same origin)
  if (url.origin === self.location.origin) {
    event.respondWith(
      caches.match(event.request).then((cached) => {
        if (cached) {
          return cached;
        }
        return fetch(event.request).then((response) => {
          // Cache GET responses for the app shell
          if (event.request.method === 'GET' && response.ok) {
            const clone = response.clone();
            caches.open(CACHE_NAME).then((cache) => {
              cache.put(event.request, clone);
            });
          }
          return response;
        });
      }),
    );
    return;
  }

  // Supabase API requests — network-first, cache fallback
  if (
    url.hostname.includes('supabase.co') &&
    API_URL_PATTERNS.some((p) => url.pathname.includes(p))
  ) {
    event.respondWith(
      fetch(event.request)
        .then((response) => {
          if (event.request.method === 'GET' && response.ok) {
            const clone = response.clone();
            caches.open(API_CACHE_NAME).then((cache) => {
              cache.put(event.request, clone);
            });
          }
          return response;
        })
        .catch(() => {
          return caches.match(event.request).then((cached) => {
            if (cached) {
              return cached;
            }
            // Return a minimal offline response so the app doesn't crash
            return new Response(
              JSON.stringify({ error: 'offline', offline: true }),
              {
                headers: { 'Content-Type': 'application/json' },
                status: 503,
              },
            );
          });
        }),
    );
    return;
  }
});

// Listen for messages from the main app (e.g. to clear cache)
self.addEventListener('message', (event) => {
  if (event.data && event.data.type === 'CLEAR_CACHE') {
    event.waitUntil(
      caches.keys().then((names) =>
        Promise.all(names.map((name) => caches.delete(name))),
      ),
    );
  }
});
