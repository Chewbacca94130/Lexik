// Langue de l'interface : français (par défaut) ou anglais.
// Le texte français sert de clé : t("Connexion") renvoie « Sign in » en anglais (voir textes_en.js).
// Le choix est gardé dans le navigateur et dans le témoin « lexik_langue », lu aussi par l'administration PHP.

import { ref } from "vue";
import textesEn from "./textes_en.js";

const LANGUES = ["fr", "en"];

function langueInitiale() {
  try {
    const memorisee = localStorage.getItem("lexik_langue");
    if (LANGUES.includes(memorisee)) return memorisee;
  } catch { /* stockage indisponible */ }
  const temoin = document.cookie.match(/(?:^|;\s*)lexik_langue=(fr|en)/);
  if (temoin) return temoin[1];
  return (navigator.language || "").toLowerCase().startsWith("en") ? "en" : "fr";
}

export const langue = ref(langueInitiale());
document.documentElement.lang = langue.value;

export function changerLangue(nouvelle) {
  if (!LANGUES.includes(nouvelle)) return;
  langue.value = nouvelle;
  document.documentElement.lang = nouvelle;
  try { localStorage.setItem("lexik_langue", nouvelle); } catch { /* stockage indisponible */ }
  document.cookie = `lexik_langue=${nouvelle}; path=/; max-age=${365 * 86400}; samesite=lax`;
}

/** Traduit un texte français ; {0}, {1}… sont remplacés par les valeurs données. */
export function t(fr, ...valeurs) {
  const texte = langue.value === "en" ? (textesEn[fr] ?? fr) : fr;
  return texte.replace(/\{(\d+)\}/g, (_, i) => String(valeurs[Number(i)] ?? ""));
}
