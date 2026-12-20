// Appels à l'API PHP (dossier api/). Le jeton CSRF est mis à jour par chaque réponse qui en contient un.

import { langue, t } from "./i18n.js";

let jetonCsrf = "";

async function appeler(url, options = {}) {
  let reponse;
  try {
    reponse = await fetch(url, {
      credentials: "same-origin",
      ...options,
      headers: { ...(options.headers || {}), "X-Langue": langue.value },   // messages d'erreur dans la bonne langue
    });
  } catch {
    const erreur = new Error(t("Impossible de joindre le serveur. Vérifiez votre connexion."));
    erreur.reseau = true;   // pas de réseau : la séance peut garder la réponse pour plus tard (hors-ligne.js)
    throw erreur;
  }
  let donnees = {};
  try { donnees = await reponse.json(); } catch { /* réponse vide ou invalide */ }
  if (!reponse.ok) {
    const erreur = new Error(donnees.erreur || t("Erreur du serveur. Réessayez dans un instant."));
    erreur.statut = reponse.status;
    erreur.donnees = donnees;   // ex. liste des doublons possibles (statut 409)
    throw erreur;
  }
  if (donnees.csrf) jetonCsrf = donnees.csrf;
  return donnees;
}

export const lire = (chemin) => appeler(chemin);

export const envoyer = (chemin, corps) =>
  appeler(chemin, {
    method: "POST",
    headers: { "Content-Type": "application/json", "X-CSRF": jetonCsrf },
    body: JSON.stringify(corps),
  });
