// Écrans de l'application. Adresses en « #/… » : aucun réglage du serveur nécessaire.

import { createRouter, createWebHashHistory } from "vue-router";
import { session, chargerSession } from "./session.js";
import VueConnexion from "./vues/VueConnexion.vue";
import VueCompte from "./vues/VueCompte.vue";
import VueAccueil from "./vues/VueAccueil.vue";
import VueVocabulaire from "./vues/VueVocabulaire.vue";
import VuePaquet from "./vues/VuePaquet.vue";
import VueFiche from "./vues/VueFiche.vue";
import VueEditionFiche from "./vues/VueEditionFiche.vue";
import VueRevision from "./vues/VueRevision.vue";
import VueReglages from "./vues/VueReglages.vue";
import VueProgression from "./vues/VueProgression.vue";

// Anciennes adresses : liens d'invitation « ?invitation=… » (créés par l'administration) et retour vers l'administration.
const params = new URLSearchParams(location.search);
if (params.get("invitation")) {
  history.replaceState(null, "", location.pathname + "#/invitation/" + encodeURIComponent(params.get("invitation")));
} else if (params.get("retour") === "admin") {
  sessionStorage.setItem("lexik_retour", "admin");
  history.replaceState(null, "", location.pathname + location.hash);
}

export const routeur = createRouter({
  history: createWebHashHistory(),
  scrollBehavior: () => ({ top: 0 }),
  routes: [
    { path: "/", name: "accueil", component: VueAccueil, meta: { membre: true } },
    { path: "/vocabulaire", name: "vocabulaire", component: VueVocabulaire, meta: { membre: true } },
    { path: "/theme/:id", name: "paquet", component: VuePaquet, props: true, meta: { membre: true } },
    { path: "/theme/:paquet/nouvelle-fiche", name: "nouvelle-fiche", component: VueEditionFiche, props: true, meta: { membre: true } },
    { path: "/fiche/:id", name: "fiche", component: VueFiche, props: true, meta: { membre: true } },
    { path: "/fiche/:id/modifier", name: "modifier-fiche", component: VueEditionFiche, props: true, meta: { membre: true } },
    { path: "/revision", name: "revision", component: VueRevision, props: (r) => ({ mode: ["rates", "plus"].includes(r.query.mode) ? r.query.mode : "" }), meta: { membre: true } },
    { path: "/progression", name: "progression", component: VueProgression, meta: { membre: true } },
    { path: "/reglages", name: "reglages", component: VueReglages, meta: { membre: true } },
    { path: "/connexion", name: "connexion", component: VueConnexion },
    { path: "/installation", name: "installation", component: VueCompte, props: { mode: "installation" } },
    { path: "/invitation/:jeton", name: "invitation", component: VueCompte, props: (r) => ({ mode: "inscription", jeton: r.params.jeton }) },
    { path: "/:pathMatch(.*)*", redirect: "/" },
  ],
});

routeur.beforeEach(async (vers) => {
  if (!session.charge) await chargerSession();
  if (session.erreur) return true;   // App.vue affiche l'erreur
  if (session.installation && vers.name !== "installation") return { name: "installation" };
  if (!session.installation && vers.name === "installation") return { name: "accueil" };
  if (session.membre && ["connexion", "invitation"].includes(vers.name)) return { name: "accueil" };
  if (vers.meta.membre && !session.membre) return { name: "connexion" };
  return true;
});
