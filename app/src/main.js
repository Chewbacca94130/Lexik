import { createApp } from "vue";
import App from "./App.vue";
import { routeur } from "./routeur.js";
import "./styles.css";
import "./installation.js";   // écoute tôt l’invitation à installer

createApp(App).use(routeur).mount("#app");

// Application installable (écran d'accueil du téléphone) : enregistrement du travailleur de fond.
// Pas en développement (npm run dev), pour ne pas garder d'anciens fichiers en cache.
if ("serviceWorker" in navigator && import.meta.env.PROD) {
  window.addEventListener("load", () => navigator.serviceWorker.register("./sw.js").catch(() => {}));
}
