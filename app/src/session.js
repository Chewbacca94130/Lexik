// État partagé : membre connecté, installation à faire, version. Une seule source de vérité pour tous les écrans.

import { reactive, computed } from "vue";
import { lire, envoyer } from "./api.js";

export const session = reactive({
  charge: false,
  membre: null,
  installation: false,
  version: "",
  erreur: "",
});

export const accesAdministration = computed(() =>
  !!session.membre && session.membre.droits.some((d) => d !== "apprendre"));

export async function chargerSession() {
  try {
    const r = await lire("api/auth.php?action=etat");
    session.membre = r.membre;
    session.installation = r.installation;
    session.version = r.version;
    session.erreur = "";
  } catch (e) {
    session.erreur = e.message;
  }
  session.charge = true;
}

/** Connexion, inscription ou installation : toutes renvoient le membre connecté. */
export async function authentifier(corps) {
  const r = await envoyer("api/auth.php", corps);
  session.membre = r.membre;
  session.installation = false;
  return r.membre;
}

export async function deconnecter() {
  try { await envoyer("api/auth.php", { action: "deconnexion" }); } catch { /* on revient à la connexion quand même */ }
  session.membre = null;
}
