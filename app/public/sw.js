// Lexik : travailleur de fond (service worker) qui rend l'application installable et la fait démarrer sans réseau.
// - Les fichiers de l'application (index.html, assets/, icônes) sont gardés en cache.
// - Les appels à api/ et les pages d'administration ne sont JAMAIS mis en cache : les données restent toujours à jour.
// Changer CACHE à chaque version qui modifie ce fichier.
const CACHE = "lexik-0.6";
const COQUILLE = ["./", "./index.html", "./manifest.webmanifest", "./icon.svg", "./icone-192.png"];

self.addEventListener("install", (e) => {
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(COQUILLE)).then(() => self.skipWaiting()));
});

self.addEventListener("activate", (e) => {
  e.waitUntil(
    caches.keys()
      .then((noms) => Promise.all(noms.filter((n) => n.startsWith("lexik-") && n !== CACHE).map((n) => caches.delete(n))))
      .then(() => self.clients.claim()),
  );
});

self.addEventListener("fetch", (e) => {
  const requete = e.request;
  if (requete.method !== "GET") return;
  const url = new URL(requete.url);
  if (url.origin !== self.location.origin) return;
  const chemin = url.pathname;
  if (chemin.includes("/api/") || chemin.includes("/admin/") || chemin.endsWith(".php")) return;   // toujours le réseau

  // Pages : le réseau d'abord (pour avoir la dernière version), le cache si pas de réseau.
  if (requete.mode === "navigate") {
    e.respondWith(
      fetch(requete)
        .then((r) => {
          if (r.ok) { const copie = r.clone(); caches.open(CACHE).then((c) => c.put("./index.html", copie)); }
          return r;
        })
        .catch(() => caches.match("./index.html")),
    );
    return;
  }

  // Fichiers de l'application (noms qui changent à chaque version) : le cache d'abord.
  e.respondWith(
    caches.match(requete).then((trouve) => trouve || fetch(requete).then((r) => {
      if (r.ok) { const copie = r.clone(); caches.open(CACHE).then((c) => c.put(requete, copie)); }
      return r;
    })),
  );
});
