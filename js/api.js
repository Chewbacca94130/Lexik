// Appels à l'API PHP (dossier api/). Le jeton CSRF est renvoyé par chaque réponse d'authentification.

let jetonCsrf = "";

export function definirCsrf(jeton) {
  if (jeton) jetonCsrf = jeton;
}

async function appeler(url, options = {}) {
  let reponse;
  try {
    reponse = await fetch(url, { credentials: "same-origin", ...options });
  } catch {
    throw new Error("Impossible de joindre le serveur. Vérifiez votre connexion.");
  }
  let donnees = {};
  try { donnees = await reponse.json(); } catch { /* réponse vide ou invalide */ }
  if (!reponse.ok) {
    const erreur = new Error(donnees.erreur || "Erreur du serveur. Réessayez dans un instant.");
    erreur.statut = reponse.status;
    throw erreur;
  }
  if (donnees.csrf) definirCsrf(donnees.csrf);
  return donnees;
}

export function lire(chemin) {
  return appeler(chemin);
}

export function envoyer(chemin, corps) {
  return appeler(chemin, {
    method: "POST",
    headers: { "Content-Type": "application/json", "X-CSRF": jetonCsrf },
    body: JSON.stringify(corps),
  });
}
