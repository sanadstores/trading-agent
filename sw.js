const CACHE="ta-v15";
const CORE=["./","index.html","manifest.json","icon.png","icon-512.png","vendor/pdf.min.js","vendor/pdf.worker.min.js"];
self.addEventListener("install",e=>{
  e.waitUntil(caches.open(CACHE).then(c=>c.addAll(CORE)).then(()=>self.skipWaiting()));
});
self.addEventListener("activate",e=>{
  e.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(k=>k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim()));
});
self.addEventListener("fetch",e=>{
  const url=new URL(e.request.url);
  if(url.origin!==self.location.origin)return; // live market APIs: network only
  if(e.request.method!=="GET")return;
  if(url.pathname.includes("/vendor/")){
    e.respondWith(caches.match(e.request).then(hit=>hit||fetch(e.request).then(r=>{const copy=r.clone();caches.open(CACHE).then(c=>c.put(e.request,copy)).catch(()=>{});return r})));
    return;
  }
  // network-first so Khaled always gets the newest build; cache fallback offline
  e.respondWith(fetch(e.request).then(r=>{
    const copy=r.clone();
    caches.open(CACHE).then(c=>c.put(e.request,copy)).catch(()=>{});
    return r;
  }).catch(()=>caches.match(e.request).then(hit=>hit||caches.match("index.html"))));
});
