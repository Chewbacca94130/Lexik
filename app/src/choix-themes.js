// Thèmes choisis pour les séances (un thème seul ou un groupe de thèmes), retenus sur cet appareil pour chaque membre.
// Liste vide = tous les thèmes que le membre étudie.

import { session } from "./session.js";

const cle = () => `lexik_themes_seance_${session.membre?.id ?? 0}`;

export function themesChoisis() {
  try {
    const liste = JSON.parse(localStorage.getItem(cle()) || "[]");
    return Array.isArray(liste) ? liste.map(Number).filter((n) => n > 0) : [];
  } catch { return []; }
}

export function choisirThemes(ids) {
  try { localStorage.setItem(cle(), JSON.stringify([...new Set(ids)])); } catch { /* stockage interdit */ }
}

/** Paramètre à ajouter aux adresses de l'API (« &themes=3,7 »), ou rien. */
export function parametreThemes() {
  const ids = themesChoisis();
  return ids.length ? "&themes=" + ids.join(",") : "";
}
