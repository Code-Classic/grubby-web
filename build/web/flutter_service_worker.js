'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"assets/AssetManifest.bin": "a9b5762ef1f70bb0ea7025eb56cca173",
"assets/AssetManifest.bin.json": "5a31e5f32eca72284b45fca4dc31f1f9",
"assets/AssetManifest.json": "df8c186eee6237bc48c97a5b8ebb78d7",
"assets/assets/fonts/CircularStd-Black.otf": "14af8d5341c1f6caa80713ca822b8988",
"assets/assets/fonts/CircularStd-Bold.otf": "efda7ebbf296c232336d2c0767b9ec5a",
"assets/assets/fonts/CircularStd-Book.otf": "6365c40aa59d462f1cc52ccce9635cb4",
"assets/assets/fonts/CircularStd-Light.otf": "0d87e6913e64a11189278400b4e0ed46",
"assets/assets/fonts/CircularStd-Medium.otf": "4fcdd97fadc3a1d9887f816f2aa67f1d",
"assets/assets/png/kotak_bank_logo.png": "4596f71a5c596d08995b86a68a42e6ad",
"assets/assets/png/tijoree_brand.png": "796c9d175b71f26281c1134e92670fb0",
"assets/assets/png/tijoree_logo_single.png": "6a6588353c1af8c84d57b1c8647849f0",
"assets/assets/png/tijoree_yes_bank.png": "62057ffd46cebcf1320edc93124ff15b",
"assets/assets/png/unity_bank_logo.png": "73d475514cca9dab8c3b9402da0538b7",
"assets/assets/png/yes_bank_logo.png": "615aa7c4a2ab8e5a0b63f536d88b6119",
"assets/assets/svg/add-file.svg": "924442cf7a09d57d1e3d5c65c2f81c60",
"assets/assets/svg/bg.svg": "5864c51796cd6efc69b1c5d5b6b87fbc",
"assets/assets/svg/outline-delete.svg": "95338887640f8715820e207d7e8012da",
"assets/assets/svg/tijoree_yes_bank.svg": "4e6ad66548b2ebb5f7a2913c6d69c192",
"assets/FontManifest.json": "e0ac43e0bdf1c8ce6e40747c2c922c4b",
"assets/fonts/MaterialIcons-Regular.otf": "fd9a96928b121efe8dffbf1688cfd196",
"assets/NOTICES": "ef4c12eccdfbfdef09039f5f3e28decf",
"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "89ed8f4e49bcdfc0b5bfc9b24591e347",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"canvaskit/canvaskit.js": "66177750aff65a66cb07bb44b8c6422b",
"canvaskit/canvaskit.js.symbols": "48c83a2ce573d9692e8d970e288d75f7",
"canvaskit/canvaskit.wasm": "1f237a213d7370cf95f443d896176460",
"canvaskit/chromium/canvaskit.js": "671c6b4f8fcc199dcc551c7bb125f239",
"canvaskit/chromium/canvaskit.js.symbols": "a012ed99ccba193cf96bb2643003f6fc",
"canvaskit/chromium/canvaskit.wasm": "b1ac05b29c127d86df4bcfbf50dd902a",
"canvaskit/profiling/canvaskit.js": "e275cb040a1d217b0f8f54b8fbd2ef52",
"canvaskit/profiling/canvaskit.wasm": "371bc4e204443b0d5e774d64a046eb99",
"canvaskit/skwasm.js": "694fda5704053957c2594de355805228",
"canvaskit/skwasm.js.symbols": "262f4827a1317abb59d71d6c587a93e2",
"canvaskit/skwasm.wasm": "9f0c0c02b82a910d12ce0543ec130e60",
"canvaskit/skwasm.worker.js": "89990e8c92bcb123999aa81f7e203b1c",
"favicon.png": "a78d7ff958fa048260e55e555f26559e",
"flutter.js": "f393d3c16b631f36852323de8e583132",
"flutter_bootstrap.js": "9953bad782fdb79b8a095270414a348c",
"icons/Icon-192.png": "c4c96531315f4586df8ac5b0c57fa779",
"icons/Icon-512.png": "0c43c14b47b61f33391e86f3ad4bfb15",
"icons/Icon-maskable-192.png": "c4c96531315f4586df8ac5b0c57fa779",
"icons/Icon-maskable-512.png": "0c43c14b47b61f33391e86f3ad4bfb15",
"icons/tijoree_logo.png": "c1d78bc73cf56930c564233361fa7e4b",
"icons/tijoree_logo.svg": "2bcae9743d0f8c8bd6b37b4e45208d7a",
"index.html": "7a8cd7f973dbc6ca84dea812a2a0349c",
"/": "7a8cd7f973dbc6ca84dea812a2a0349c",
"main.dart.js": "cc1ed55cb1e3b6ec035b5b4ccc69e1f3",
"manifest.json": "bf0bdce29490648a3d1099e24554e5cd",
"version.json": "722f3c4b5ee45abe5ee4b7327e716ac7"};
// The application shell files that are downloaded before a service worker can
// start.
const CORE = ["main.dart.js",
"index.html",
"flutter_bootstrap.js",
"assets/AssetManifest.bin.json",
"assets/FontManifest.json"];

// During install, the TEMP cache is populated with the application shell files.
self.addEventListener("install", (event) => {
  self.skipWaiting();
  return event.waitUntil(
    caches.open(TEMP).then((cache) => {
      return cache.addAll(
        CORE.map((value) => new Request(value, {'cache': 'reload'})));
    })
  );
});
// During activate, the cache is populated with the temp files downloaded in
// install. If this service worker is upgrading from one with a saved
// MANIFEST, then use this to retain unchanged resource files.
self.addEventListener("activate", function(event) {
  return event.waitUntil(async function() {
    try {
      var contentCache = await caches.open(CACHE_NAME);
      var tempCache = await caches.open(TEMP);
      var manifestCache = await caches.open(MANIFEST);
      var manifest = await manifestCache.match('manifest');
      // When there is no prior manifest, clear the entire cache.
      if (!manifest) {
        await caches.delete(CACHE_NAME);
        contentCache = await caches.open(CACHE_NAME);
        for (var request of await tempCache.keys()) {
          var response = await tempCache.match(request);
          await contentCache.put(request, response);
        }
        await caches.delete(TEMP);
        // Save the manifest to make future upgrades efficient.
        await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
        // Claim client to enable caching on first launch
        self.clients.claim();
        return;
      }
      var oldManifest = await manifest.json();
      var origin = self.location.origin;
      for (var request of await contentCache.keys()) {
        var key = request.url.substring(origin.length + 1);
        if (key == "") {
          key = "/";
        }
        // If a resource from the old manifest is not in the new cache, or if
        // the MD5 sum has changed, delete it. Otherwise the resource is left
        // in the cache and can be reused by the new service worker.
        if (!RESOURCES[key] || RESOURCES[key] != oldManifest[key]) {
          await contentCache.delete(request);
        }
      }
      // Populate the cache with the app shell TEMP files, potentially overwriting
      // cache files preserved above.
      for (var request of await tempCache.keys()) {
        var response = await tempCache.match(request);
        await contentCache.put(request, response);
      }
      await caches.delete(TEMP);
      // Save the manifest to make future upgrades efficient.
      await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
      // Claim client to enable caching on first launch
      self.clients.claim();
      return;
    } catch (err) {
      // On an unhandled exception the state of the cache cannot be guaranteed.
      console.error('Failed to upgrade service worker: ' + err);
      await caches.delete(CACHE_NAME);
      await caches.delete(TEMP);
      await caches.delete(MANIFEST);
    }
  }());
});
// The fetch handler redirects requests for RESOURCE files to the service
// worker cache.
self.addEventListener("fetch", (event) => {
  if (event.request.method !== 'GET') {
    return;
  }
  var origin = self.location.origin;
  var key = event.request.url.substring(origin.length + 1);
  // Redirect URLs to the index.html
  if (key.indexOf('?v=') != -1) {
    key = key.split('?v=')[0];
  }
  if (event.request.url == origin || event.request.url.startsWith(origin + '/#') || key == '') {
    key = '/';
  }
  // If the URL is not the RESOURCE list then return to signal that the
  // browser should take over.
  if (!RESOURCES[key]) {
    return;
  }
  // If the URL is the index.html, perform an online-first request.
  if (key == '/') {
    return onlineFirst(event);
  }
  event.respondWith(caches.open(CACHE_NAME)
    .then((cache) =>  {
      return cache.match(event.request).then((response) => {
        // Either respond with the cached resource, or perform a fetch and
        // lazily populate the cache only if the resource was successfully fetched.
        return response || fetch(event.request).then((response) => {
          if (response && Boolean(response.ok)) {
            cache.put(event.request, response.clone());
          }
          return response;
        });
      })
    })
  );
});
self.addEventListener('message', (event) => {
  // SkipWaiting can be used to immediately activate a waiting service worker.
  // This will also require a page refresh triggered by the main worker.
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
    return;
  }
  if (event.data === 'downloadOffline') {
    downloadOffline();
    return;
  }
});
// Download offline will check the RESOURCES for all files not in the cache
// and populate them.
async function downloadOffline() {
  var resources = [];
  var contentCache = await caches.open(CACHE_NAME);
  var currentContent = {};
  for (var request of await contentCache.keys()) {
    var key = request.url.substring(origin.length + 1);
    if (key == "") {
      key = "/";
    }
    currentContent[key] = true;
  }
  for (var resourceKey of Object.keys(RESOURCES)) {
    if (!currentContent[resourceKey]) {
      resources.push(resourceKey);
    }
  }
  return contentCache.addAll(resources);
}
// Attempt to download the resource online before falling back to
// the offline cache.
function onlineFirst(event) {
  return event.respondWith(
    fetch(event.request).then((response) => {
      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });
    }).catch((error) => {
      return caches.open(CACHE_NAME).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response != null) {
            return response;
          }
          throw error;
        });
      });
    })
  );
}
