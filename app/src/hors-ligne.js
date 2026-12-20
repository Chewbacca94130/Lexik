// Réponses données sans réseau : gardées dans le navigateur, puis envoyées dès que la connexion revient.
// Une séance déjà chargée peut ainsi continuer dans le métro ou en avion.

import { ref } from "vue";
import { envoyer } from "./api.js";
import { session } from "./session.js";

const CLE = "lexik_reponses_en_attente";
// SUPPOSITION : au-delà de 7 jours, le serveur compte la réponse comme donnée au moment de l'envoi.
const MAX_EN_ATTENTE = 500;

// Chaque élément : { membre: id du membre qui a répondu, corps: requête à envoyer }.
// Sur un appareil partagé, on n'envoie (et ne compte) que les réponses du membre connecté.
function lireFile() {
  try {
    const liste = JSON.parse(localStorage.getItem(CLE) || "[]");
    return Array.isArray(liste) ? liste.filter((e) => e && e.membre && e.corps) : [];
  } catch { return []; }
}
const miennes = (liste) => liste.filter((e) => e.membre === session.membre?.id);
function ecrireFile(liste) {
  try { localStorage.setItem(CLE, JSON.stringify(liste.slice(-MAX_EN_ATTENTE))); } catch { /* stockage plein ou interdit */ }
  enAttente.value = miennes(liste).length;
}

/** Nombre de réponses du membre connecté pas encore envoyées (affiché en haut de l'application). */
export const enAttente = ref(0);

/** Erreurs passagères : on garde la réponse et on réessaiera (réseau, session ou jeton expiré, serveur surchargé). */
const passagere = (e) => e.reseau || [401, 403, 408, 429].includes(e.statut) || e.statut >= 500;

/**
 * Envoie une réponse de révision. Sans réseau, la garde pour plus tard et renvoie null.
 * Les autres erreurs (session expirée, refus du serveur) sont transmises à l'appelant.
 */
export async function envoyerReponse(corps) {
  const avecMoment = { ...corps, repondu_le: Date.now() };
  if (miennes(lireFile()).length) {
    // Des réponses attendent déjà : on garde l'ordre.
    garder(avecMoment);
    viderFile();
    return null;
  }
  try {
    return await envoyer("api/revision.php", avecMoment);
  } catch (e) {
    if (!passagere(e)) throw e;
    garder(avecMoment);
    return null;
  }
}

function garder(corps) {
  const liste = lireFile();
  liste.push({ membre: session.membre?.id, corps });
  ecrireFile(liste);
}

let enCours = false;
/** Essaie d'envoyer les réponses en attente, dans l'ordre. S'arrête à la première coupure de réseau. */
export async function viderFile() {
  if (enCours) return;
  enCours = true;
  try {
    const moi = session.membre?.id;
    if (!moi) return;
    for (;;) {
      const element = lireFile().find((e) => e.membre === moi);
      if (!element) break;
      try {
        await envoyer("api/revision.php", element.corps);
      } catch (e) {
        if (passagere(e)) break;   // on réessaiera plus tard (retour du réseau, prochaine connexion)
        // Réponse refusée pour de bon (fiche supprimée, 404 ou 422) : on l'abandonne pour ne pas bloquer les suivantes.
      }
      ecrireFile(lireFile().filter((e) => e !== element && !(e.membre === element.membre && e.corps.repondu_le === element.corps.repondu_le && e.corps.action === element.corps.action && e.corps.fiche_id === element.corps.fiche_id)));
    }
  } finally {
    enCours = false;
  }
}

if (typeof window !== "undefined") {
  window.addEventListener("online", viderFile);
}

/** À appeler quand le membre connecté change : met le compteur à jour. */
export function actualiserCompteur() {
  enAttente.value = miennes(lireFile()).length;
}
