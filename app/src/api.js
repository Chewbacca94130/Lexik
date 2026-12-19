// Appels à l'API PHP (dossier api/). Le jeton CSRF est mis à jour par chaque réponse qui en contient un.

let jetonCsrf = "";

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
