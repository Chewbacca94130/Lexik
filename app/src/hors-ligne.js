// Réponses données sans réseau : gardées dans le navigateur, puis envoyées dès que la connexion revient.
// Une séance déjà chargée peut ainsi continuer dans le métro ou en avion.

import { ref } from "vue";
import { envoyer } from "./api.js";

const CLE = "lexik_reponses_en_attente";
// SUPPOSITION : au-delà de 7 jours, le serveur compte la réponse comme donnée au moment de l'envoi.
const MAX_EN_ATTENTE = 500;

function lireFile() {
  try { return JSON.parse(localStorage.getItem(CLE) || "[]"); } catch { return []; }
}
function ecrireFile(liste) {
  try { localStorage.setItem(CLE, JSON.stringify(liste.slice(-MAX_EN_ATTENTE))); } catch { /* stockage plein ou interdit */ }
  enAttente.value = liste.length;
}

/** Nombre de réponses pas encore envoyées (affiché en haut de l'application). */
export const enAttente = ref(lireFile().length);

/**
 * Envoie une réponse de révision. Sans réseau, la garde pour plus tard et renvoie null.
 * Les autres erreurs (session expirée, refus du serveur) sont transmises à l'appelant.
 */
export async function envoyerReponse(corps) {
  const avecMoment = { ...corps, repondu_le: Date.now() };
  if (lireFile().length) {
    // Des réponses attendent déjà : on garde l'ordre.
    garder(avecMoment);
    viderFile();
    return null;
  }
  try {
    return await envoyer("api/revision.php", avecMoment);
  } catch (e) {
    if (!e.reseau) throw e;
    garder(avecMoment);
    return null;
  }
}

function garder(corps) {
  const liste = lireFile();
  liste.push(corps);
  ecrireFile(liste);
}

let enCours = false;
/** Essaie d'envoyer les réponses en attente, dans l'ordre. S'arrête à la première coupure de réseau. */
export async function viderFile() {
  if (enCours) return;
  enCours = true;
  try {
    let liste = lireFile();
    while (liste.length) {
      try {
        await envoyer("api/revision.php", liste[0]);
      } catch (e) {
        if (e.reseau) break;          // toujours pas de réseau : on réessaiera plus tard
        if (e.statut === 401) break;  // pas connecté : on réessaiera après la connexion
        // Réponse refusée (fiche supprimée…) : on l'abandonne pour ne pas bloquer les suivantes.
      }
      liste = lireFile().slice(1);
      ecrireFile(liste);
    }
  } finally {
    enCours = false;
  }
}

if (typeof window !== "undefined") {
  window.addEventListener("online", viderFile);
}
