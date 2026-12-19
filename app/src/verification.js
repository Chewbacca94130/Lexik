// Vérification des réponses tapées, avec une tolérance aux petites fautes (comme dans l'ancienne version).

/** Minuscules, sans accents, sans parenthèses ni ponctuation. */
export function normaliser(texte) {
  return String(texte || "")
    .replace(/\([^)]*\)/g, " ")
    .normalize("NFD").replace(/[\u0300-\u036f]/g, "")
    .toLowerCase()
    .replace(/œ/g, "oe").replace(/æ/g, "ae")
    .replace(/[’`]/g, "'")
    .replace(/[^a-z0-9' -]+/g, " ")
    .replace(/\s+/g, " ")
    .trim();
}

// Petits mots de début qu'on n'exige pas : « to » des verbes anglais, articles et pronoms.
const DEBUTS = {
  en: [/^to /, /^(a|an|the) /, /^(to )?be /],
  fr: [/^(le|la|les|un|une|des|du|de la|de l'|l') ?/, /^(se|s') ?/],
};

function sansDebut(texte, langue) {
  let t = texte;
  for (const motif of DEBUTS[langue] || []) t = t.replace(motif, "");
  return t.trim();
}

export function distance(a, b) {
  if (a === b) return 0;
  const ligne = Array.from({ length: b.length + 1 }, (_, i) => i);
  for (let i = 1; i <= a.length; i++) {
    let precedent = ligne[0];
    ligne[0] = i;
    for (let j = 1; j <= b.length; j++) {
      const temp = ligne[j];
      ligne[j] = Math.min(ligne[j] + 1, ligne[j - 1] + 1, precedent + (a[i - 1] === b[j - 1] ? 0 : 1));
      precedent = temp;
    }
  }
  return ligne[b.length];
}

/** Fautes tolérées selon la longueur du mot attendu. */
function tolerance(longueur) {
  if (longueur <= 4) return 0;
  if (longueur <= 9) return 1;
  return 2;
}

/**
 * Compare une réponse tapée à la réponse attendue (plusieurs sens possibles, séparés par « / »).
 * Renvoie « exact », « presque » (petite faute de frappe, comptée juste) ou « faux ».
 */
export function verifier(reponse, attendu, langue) {
  const r = normaliser(reponse);
  if (!r) return "faux";
  const rCourt = sansDebut(r, langue);
  let meilleur = "faux";
  for (const sens of String(attendu).split("/")) {
    const a = normaliser(sens);
    if (!a) continue;
    const aCourt = sansDebut(a, langue);
    if (r === a || rCourt === aCourt) return "exact";
    const d = Math.min(distance(r, a), distance(rCourt, aCourt));
    if (d <= tolerance(aCourt.length)) meilleur = "presque";
  }
  return meilleur;
}

/**
 * Phrase à trous : remplace le terme dans un exemple par des tirets.
 * Renvoie null si le terme n'apparaît pas tel quel dans la phrase.
 */
export function phraseATrous(phrase, terme) {
  const t = String(terme).replace(/\([^)]*\)/g, "").replace(/^to /i, "").trim();
  if (t.length < 2) return null;
  const echappe = t.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  const motif = new RegExp(`\\b${echappe}\\b`, "i");
  if (!motif.test(phrase)) return null;
  return { texte: phrase.replace(motif, "_____"), reponse: t };
}
