<script setup>
// Séance de révision du jour : découverte des nouvelles fiches, QCM, saisie, phrase à trous,
// dictée et sens des expressions (0.6), puis une note de 1 à 4 après chaque réponse (révision espacée calculée par le serveur).
import { ref, computed, nextTick, onMounted, onBeforeUnmount } from "vue";
import { lire } from "../api.js";
import { envoyerReponse } from "../hors-ligne.js";
import { session } from "../session.js";
import { parametreThemes } from "../choix-themes.js";
import { t } from "../i18n.js";
import { TYPES } from "../libelles.js";
import { verifier, phraseATrous } from "../verification.js";
import { parler, voixDisponible } from "../voix.js";
import BoutonVoix from "../composants/BoutonVoix.vue";

const props = defineProps({ mode: { type: String, default: "" } });

const NOTES = [
  { valeur: 1, libelle: "À revoir" },
  { valeur: 2, libelle: "Difficile" },
  { valeur: 3, libelle: "Bien" },
  { valeur: 4, libelle: "Facile" },
];
// SUPPOSITION : une fiche ratée revient au plus 3 fois dans la même séance, puis attend la prochaine.
const MAX_PASSAGES = 3;

const chargement = ref(true);
const erreur = ref("");
const file = ref([]);          // étapes à venir : { fiche, exercice, sens, passage }
const position = ref(0);
const phase = ref("question"); // question | correction | fin
const saisie = ref("");
const resultat = ref(null);    // { statut: exact|presque|faux, reponse, attendu, choix? }
const noteSuggeree = ref(3);
const envoiEnCours = ref(false);
const bilan = ref({ reponses: 0, justes: 0, nouvelles: 0, debut: Date.now() });
const objectif = ref({ objectif: 0, faites: 0 });
const encore = ref(0);   // nouvelles fiches qu'on peut encore demander en fin de séance
const champSaisie = ref(null);
// « Pas de son pour l'instant » : plus de dictée jusqu'à la fin de la séance.
const sansSon = ref(!voixDisponible);
const horsLigne = ref(false);   // au moins une réponse gardée pour plus tard pendant cette séance
let debutQuestion = Date.now();

const etape = computed(() => file.value[position.value] || null);
const fiche = computed(() => etape.value?.fiche || null);
const total = computed(() => file.value.length);
const trous = computed(() => {
  if (etape.value?.exercice !== "trous") return null;
  for (const e of fiche.value.exemples) {
    const r = phraseATrous(e.phrase, fiche.value.terme);
    if (r) return { ...r, traduction: e.traduction };
  }
  return null;
});
const choixQcm = computed(() => etape.value?.choix || []);
const pourcentage = computed(() => (bilan.value.reponses ? Math.round((100 * bilan.value.justes) / bilan.value.reponses) : 0));
const duree = computed(() => Math.max(1, Math.round((Date.now() - bilan.value.debut) / 60000)));

const melanger = (liste) => liste.map((v) => [Math.random(), v]).sort((a, b) => a[0] - b[0]).map((x) => x[1]);
const premierSens = (traduction) => traduction.split("/")[0].trim();

// Types de fiches qui ont droit à l'exercice « expression » (sens réel ou expression à retrouver).
const EXPRESSIONS = ["idiome", "proverbe", "verbe_particule"];
const sensReelPossible = (f) => !!f.sens_reel && (f.leurres.sens || []).length >= 2;

// Réglages de la séance (0.63) : sens des questions et nombre de nouvelles fiches découvertes à la suite.
const reglages = session.membre?.reglages || {};
const SENS = ["en-fr", "fr-en"].includes(reglages.sens_revision) ? reglages.sens_revision : "alterne";
const TAILLE_GROUPE = Math.max(1, Math.min(10, Number(reglages.taille_groupe) || 3));

/** Sens du QCM : celui choisi dans les réglages, ou en alternance (le premier QCM d'une fiche reste anglais → français). */
function sensQcm(f, passage = 0) {
  const sens = SENS === "alterne" ? ((f.repetitions || 0) + passage) % 2 ? "fr-en" : "en-fr" : SENS;
  // Pas assez d'autres mots anglais pour proposer 4 choix : on reste en anglais → français.
  return sens === "fr-en" && (f.leurres.termes || []).length < 2 ? "en-fr" : sens;
}

/** Choix de l'exercice selon le stade de la fiche. */
function exercicePour(f, passage = 0) {
  if (f.etat === "nouvelle") return { exercice: "decouverte", sens: "en-fr" };
  if (passage > 0 || f.etat !== "revision" || f.repetitions < 2) return { exercice: "qcm", sens: sensQcm(f, passage) };
  // En révision : on fait tourner les exercices possibles pour cette fiche, dans le sens choisi.
  // SUPPOSITION : pour une expression, l'exercice « expression » remplace la traduction tapée en français (difficile à corriger).
  const tours = [];
  const expression = EXPRESSIONS.includes(f.type);
  const aTrous = f.exemples.some((e) => phraseATrous(e.phrase, f.terme));
  if (SENS !== "fr-en") {
    if (!expression) tours.push({ exercice: "saisie", sens: "en-fr" });
    else if (sensReelPossible(f)) tours.push({ exercice: "idiome", sens: "en-fr" });
    else if (SENS === "en-fr") tours.push({ exercice: "qcm", sens: "en-fr" });
  }
  if (SENS !== "en-fr") {
    if (expression && (SENS === "fr-en" || !sensReelPossible(f))) tours.push({ exercice: "idiome", sens: "fr-en" });
    if (aTrous) tours.push({ exercice: "trous", sens: "fr-en" });
    tours.push({ exercice: "saisie", sens: "fr-en" });
  }
  // La dictée (on écoute l'anglais, on l'écrit) reste dans tous les sens.
  if (!sansSon.value) tours.push({ exercice: "dictee", sens: "audio" });
  return tours[f.repetitions % tours.length];
}

/** Ce qui remplace la dictée quand on coupe le son. */
const sansDictee = () => (SENS === "en-fr" ? "en-fr" : "fr-en");

function creerEtape(f, exercice, sens, passage = 0) {
  const etapeCree = { fiche: f, exercice, sens, passage };
  if (exercice === "qcm" && sens === "fr-en") {
    // Quel est le mot anglais ? (parmi d'autres mots anglais du même thème)
    etapeCree.bonne = f.terme;
    etapeCree.choix = melanger([f.terme, ...f.leurres.termes.slice(0, 3)]);
  } else if (exercice === "qcm") {
    etapeCree.bonne = premierSens(f.traduction);
    etapeCree.choix = melanger([etapeCree.bonne, ...f.leurres.traductions.slice(0, 3)]);
  } else if (exercice === "idiome" && sens === "en-fr") {
    // Que veut vraiment dire l'expression ? (son sens réel parmi ceux d'autres expressions)
    etapeCree.bonne = f.sens_reel;
    etapeCree.choix = melanger([f.sens_reel, ...f.leurres.sens.slice(0, 3)]);
  } else if (exercice === "idiome") {
    // Quelle expression anglaise correspond à ce sens ?
    etapeCree.bonne = f.terme;
    etapeCree.choix = melanger([f.terme, ...f.leurres.termes.slice(0, 3)]);
  }
  return etapeCree;
}

/** Ajoute une étape quelques fiches plus loin (ou à la fin si la séance est courte). */
function insererPlusLoin(etapeCree, ecart) {
  const indice = Math.min(file.value.length, position.value + ecart);
  file.value.splice(indice, 0, etapeCree);
}

/**
 * Met les fiches de la séance dans l'ordre : d'abord les révisions, puis les nouvelles fiches par groupes.
 * Chaque groupe : on découvre TAILLE_GROUPE fiches à la suite, puis un QCM sur chacune (dans le désordre).
 */
function composerFile(fiches) {
  const etapes = [];
  const nouvelles = [];
  for (const f of fiches) {
    if (f.etat === "nouvelle") nouvelles.push(f);
    else {
      const { exercice, sens } = exercicePour(f);
      etapes.push(creerEtape(f, exercice, sens));
    }
  }
  for (let i = 0; i < nouvelles.length; i += TAILLE_GROUPE) {
    const groupe = nouvelles.slice(i, i + TAILLE_GROUPE);
    for (const f of groupe) etapes.push(creerEtape(f, "decouverte", "en-fr"));
    // Le QCM de la découverte : marqué pour être retiré si on clique « Je connais déjà ».
    for (const f of melanger(groupe)) etapes.push({ ...creerEtape(f, "qcm", sensQcm(f)), apresDecouverte: true });
  }
  return etapes;
}

/** Charge une séance : celle du jour, « mes mots ratés » (rates) ou des fiches de plus (plus). */
async function charger(mode) {
  chargement.value = true;
  erreur.value = "";
  try {
    const r = await lire("api/revision.php?action=seance" + (mode ? "&mode=" + mode : "") + (mode === "rates" ? "" : parametreThemes()));
    position.value = 0;
    phase.value = "question";
    bilan.value = { reponses: 0, justes: 0, nouvelles: 0, debut: Date.now() };
    encore.value = r.encore;
    file.value = composerFile(r.fiches);
    objectif.value = { objectif: r.objectif, faites: r.reponses_du_jour };
    if (!file.value.length) phase.value = "fin";
    preparerQuestion();
  } catch (e) {
    erreur.value = e.message;
  } finally {
    chargement.value = false;
  }
}

onMounted(async () => {
  await charger(props.mode);
  window.addEventListener("keydown", raccourcis);
});
onBeforeUnmount(() => window.removeEventListener("keydown", raccourcis));

async function preparerQuestion() {
  saisie.value = "";
  resultat.value = null;
  debutQuestion = Date.now();
  await nextTick();
  champSaisie.value?.focus();
  if (etape.value?.exercice === "dictee" && phase.value === "question") parler(aDicter(fiche.value));
}

/** Nouvelle fiche vue : elle sera interrogée en QCM à la fin de son groupe (déjà prévu dans la file). */
async function apresDecouverte() {
  const f = fiche.value;
  envoiEnCours.value = true;
  try {
    await envoyerReponse({ action: "decouverte", fiche_id: f.id });
    bilan.value.nouvelles++;
    f.etat = "apprentissage";
    suivante();
  } catch (e) {
    erreur.value = e.message;
  } finally {
    envoiEnCours.value = false;
  }
}

async function jeConnais() {
  envoiEnCours.value = true;
  try {
    const f = fiche.value;
    await envoyerReponse({ action: "connue", fiche_id: f.id, connue: true });
    // Fiche déjà connue : pas de QCM de découverte pour elle.
    const i = file.value.findIndex((e, n) => n > position.value && e.fiche === f && e.apresDecouverte);
    if (i >= 0) file.value.splice(i, 1);
    suivante();
  } catch (e) {
    erreur.value = e.message;
  } finally {
    envoiEnCours.value = false;
  }
}

function corriger(statut, reponse, attendu) {
  resultat.value = { statut, reponse, attendu };
  noteSuggeree.value = statut === "faux" ? 1 : statut === "presque" ? 2 : 3;
  phase.value = "correction";
  if (["fr-en", "audio"].includes(etape.value.sens) || ["qcm", "idiome"].includes(etape.value.exercice)) parler(fiche.value.terme);
}

function choisir(choix) {
  if (phase.value !== "question") return;
  const e = etape.value;
  // Pour le QCM anglais → français, on montre toute la traduction (avec ses variantes) en correction.
  const attendu = e.exercice === "qcm" && e.sens === "en-fr" ? fiche.value.traduction : e.bonne;
  corriger(choix === e.bonne ? "exact" : "faux", choix, attendu);
}

/** La bonne réponse d'un choix multiple (QCM ou expression), pour la mettre en vert. */
function bonChoix(c) {
  return c === etape.value.bonne;
}

/** Dictée : on réécoute, ou on passe à un autre exercice si on ne peut pas mettre le son. */
// Pour une fiche à plusieurs variantes (« a syringe / a needle »), on ne dicte que la première.
const aDicter = (f) => premierSens(f.terme);
const reecouter = () => parler(aDicter(fiche.value));
function couperSon() {
  sansSon.value = true;
  // La dictée en cours et toutes celles à venir deviennent une traduction à taper (dans le sens choisi).
  for (let i = position.value; i < file.value.length; i++) {
    const e = file.value[i];
    if (e.exercice === "dictee") file.value.splice(i, 1, creerEtape(e.fiche, "saisie", sansDictee(), e.passage));
  }
  preparerQuestion();
}

function validerSaisie() {
  if (phase.value !== "question") return;
  const f = fiche.value;
  let attendu;
  let langue;
  if (etape.value.exercice === "trous") { attendu = trous.value?.reponse || f.terme; langue = "en"; }
  else if (etape.value.exercice === "dictee") {
    // La variante dictée, ou bien la fiche entière recopiée telle quelle.
    attendu = aDicter(f);
    const entiere = verifier(saisie.value.replace(/\s*\/\s*/g, " "), f.terme.replace(/\s*\/\s*/g, " "), "en");
    const statut = entiere === "exact" ? "exact" : verifier(saisie.value, attendu, "en");
    corriger(statut, saisie.value, f.terme);
    return;
  }
  else if (etape.value.sens === "fr-en") { attendu = f.terme; langue = "en"; }
  else { attendu = f.traduction; langue = "fr"; }
  corriger(verifier(saisie.value, attendu, langue), saisie.value, attendu);
}

async function noter(note) {
  if (phase.value !== "correction" || envoiEnCours.value) return;
  envoiEnCours.value = true;
  const e = etape.value;
  try {
    let r = await envoyerReponse({
      action: "repondre", fiche_id: e.fiche.id, note, exercice: e.exercice, sens: e.sens,
      juste: resultat.value.statut !== "faux", reponse: resultat.value.reponse || "", duree_ms: Date.now() - debutQuestion,
    });
    if (r) horsLigne.value = false;   // le réseau est revenu
    else {
      // Pas de réseau : réponse gardée pour plus tard ; « À revoir » fait revenir la fiche comme d'habitude.
      horsLigne.value = true;
      r = { a_revoir: note === 1, etat: "reapprentissage" };
    }
    bilan.value.reponses++;
    objectif.value.faites++;
    if (resultat.value.statut !== "faux") bilan.value.justes++;
    if (r.a_revoir && e.passage + 1 < MAX_PASSAGES) {
      e.fiche.etat = r.etat;
      insererPlusLoin(creerEtape(e.fiche, "qcm", sensQcm(e.fiche, e.passage + 1), e.passage + 1), 4);
    }
    suivante();
  } catch (err) {
    erreur.value = err.message;
  } finally {
    envoiEnCours.value = false;
  }
}

function suivante() {
  position.value++;
  if (position.value >= file.value.length) {
    phase.value = "fin";
    envoyerReponse({ action: "fin", reponses: bilan.value.reponses, justes: bilan.value.justes }).catch(() => {});
    return;
  }
  phase.value = "question";
  preparerQuestion();
}

/** Clavier : 1 à 4 pour noter, Entrée pour la note suggérée, 1 à 4 aussi pour les choix du QCM. */
function raccourcis(ev) {
  if (ev.target.tagName === "INPUT" && phase.value === "question") return;
  if (phase.value === "correction") {
    if (["1", "2", "3", "4"].includes(ev.key)) { ev.preventDefault(); noter(Number(ev.key)); }
    else if (ev.key === "Enter") { ev.preventDefault(); noter(noteSuggeree.value); }
  } else if (phase.value === "question" && ["qcm", "idiome"].includes(etape.value?.exercice) && ["1", "2", "3", "4"].includes(ev.key)) {
    const c = choixQcm.value[Number(ev.key) - 1];
    if (c) { ev.preventDefault(); choisir(c); }
  }
}
</script>

<template>
  <section class="revision">
    <p v-if="erreur" class="message-erreur">{{ erreur }}</p>
    <p v-if="chargement" class="chargement">{{ t("Chargement…") }}</p>

    <!-- Fin de séance -->
    <div v-else-if="phase === 'fin'" class="carte bilan">
      <template v-if="bilan.reponses || bilan.nouvelles">
        <h1>{{ t("Séance terminée !") }}</h1>
        <div class="tuiles">
          <div class="tuile"><strong>{{ bilan.reponses }}</strong><span>{{ t("réponses") }}</span></div>
          <div class="tuile"><strong>{{ pourcentage }} %</strong><span>{{ t("de bonnes réponses") }}</span></div>
          <div class="tuile"><strong>{{ bilan.nouvelles }}</strong><span>{{ t("nouvelles fiches découvertes") }}</span></div>
          <div class="tuile"><strong>{{ duree }}</strong><span>{{ t("minutes") }}</span></div>
        </div>
      </template>
      <template v-else>
        <h1>{{ mode === "rates" ? t("Aucun mot raté à revoir") : t("Rien à réviser pour l’instant") }}</h1>
        <p class="aide">{{ t("Toutes vos révisions sont à jour. Les fiches déjà vues reviendront dans les prochains jours.") }}</p>
      </template>
      <p v-if="objectif.objectif" class="aide">{{ t("Objectif du jour : {0} réponses sur {1}.", objectif.faites, objectif.objectif) }}</p>
      <p v-if="encore" class="aide">{{ t("Envie de continuer ? Chaque nouvelle fiche reviendra plusieurs fois les jours suivants : allez-y à votre rythme.") }}</p>
      <div class="barre-actions">
        <button v-if="encore" type="button" @click="charger('plus')">{{ encore === 1 ? t("Apprendre 1 fiche de plus") : t("Apprendre {0} fiches de plus", encore) }}</button>
        <RouterLink class="bouton" :class="{ secondaire: encore }" to="/">{{ t("Retour à l’accueil") }}</RouterLink>
        <RouterLink class="bouton secondaire" :to="{ name: 'progression' }">{{ t("Voir ma progression") }}</RouterLink>
      </div>
    </div>

    <template v-else-if="etape">
      <p v-if="mode === 'rates'" class="etiquette mode-rates">{{ t("Séance : mes mots ratés") }}</p>
      <div class="progres" role="progressbar" :aria-valuenow="position" aria-valuemin="0" :aria-valuemax="total">
        <div :style="{ width: (100 * position / total) + '%' }"></div>
      </div>
      <p class="aide compteur">{{ t("Fiche {0} sur {1}", position + 1, total) }}</p>
      <p v-if="horsLigne" class="aide hors-ligne">{{ t("Pas de réseau : vos réponses sont gardées et partiront dès que la connexion reviendra.") }}</p>

      <!-- Découverte d'une nouvelle fiche -->
      <article v-if="etape.exercice === 'decouverte'" class="carte fiche">
        <p class="etiquettes"><span class="etiquette nouvelle">{{ t("Nouvelle fiche") }}</span><span class="etiquette">{{ t(TYPES[fiche.type] || fiche.type) }}</span></p>
        <h1 lang="en">{{ fiche.terme }} <BoutonVoix :texte="fiche.terme" /></h1>
        <p v-if="fiche.phonetique" class="aide">{{ fiche.phonetique }}</p>
        <p class="traduction">{{ fiche.traduction }}</p>
        <dl>
          <template v-if="fiche.sens_litteral"><dt>{{ t("Mot à mot") }}</dt><dd>{{ fiche.sens_litteral }}</dd></template>
          <template v-if="fiche.sens_reel"><dt>{{ t("Ce que ça veut dire") }}</dt><dd>{{ fiche.sens_reel }}</dd></template>
          <template v-if="fiche.equivalent"><dt>{{ t("Équivalent en français") }}</dt><dd>{{ fiche.equivalent }}</dd></template>
          <template v-if="fiche.notes"><dt>{{ t("Notes") }}</dt><dd>{{ fiche.notes }}</dd></template>
        </dl>
        <ul v-if="fiche.exemples.length" class="exemples">
          <li v-for="(e, i) in fiche.exemples" :key="i"><span lang="en">{{ e.phrase }}</span> <BoutonVoix :texte="e.phrase" /><small v-if="e.traduction">{{ e.traduction }}</small></li>
        </ul>
        <div class="barre-actions">
          <button type="button" :disabled="envoiEnCours" @click="apresDecouverte">{{ t("Continuer") }}</button>
          <button type="button" class="secondaire" :disabled="envoiEnCours" @click="jeConnais">{{ t("Je connais déjà") }}</button>
        </div>
      </article>

      <!-- Questions -->
      <article v-else class="carte question">
        <template v-if="etape.exercice === 'qcm' || etape.exercice === 'idiome'">
          <template v-if="etape.exercice === 'idiome' && etape.sens === 'en-fr'">
            <p class="consigne">{{ t("Que veut vraiment dire cette expression ?") }}</p>
            <h1 lang="en">{{ fiche.terme }} <BoutonVoix :texte="fiche.terme" /></h1>
            <p v-if="fiche.sens_litteral" class="aide">{{ t("Mot à mot : {0}", fiche.sens_litteral) }}</p>
          </template>
          <template v-else-if="etape.exercice === 'idiome'">
            <p class="consigne">{{ t("Quelle expression anglaise veut dire :") }}</p>
            <h1>{{ fiche.equivalent || fiche.traduction }}</h1>
            <p v-if="fiche.sens_reel" class="aide">{{ fiche.sens_reel }}</p>
          </template>
          <template v-else-if="etape.sens === 'fr-en'">
            <p class="consigne">{{ t("Comment dit-on en anglais :") }}</p>
            <h1>{{ fiche.traduction }}</h1>
          </template>
          <template v-else>
            <p class="consigne">{{ t("Que veut dire :") }}</p>
            <h1 lang="en">{{ fiche.terme }} <BoutonVoix :texte="fiche.terme" /></h1>
          </template>
          <div class="choix">
            <button v-for="(c, i) in choixQcm" :key="c" type="button" :lang="etape.sens === 'fr-en' ? 'en' : null"
                    :class="{ bon: phase === 'correction' && bonChoix(c), mauvais: phase === 'correction' && c === resultat.reponse && resultat.statut === 'faux' }"
                    :disabled="phase !== 'question'" @click="choisir(c)">
              <span class="touche">{{ i + 1 }}</span> {{ c }}
            </button>
          </div>
        </template>

        <form v-else @submit.prevent="validerSaisie">
          <template v-if="etape.exercice === 'trous' && trous">
            <p class="consigne">{{ t("Complétez la phrase en anglais :") }}</p>
            <p class="phrase-trous" lang="en">{{ trous.texte }}</p>
            <p class="aide">{{ trous.traduction || fiche.traduction }}</p>
          </template>
          <template v-else-if="etape.exercice === 'dictee'">
            <p class="consigne">{{ t("Écoutez, puis écrivez ce que vous entendez :") }}</p>
            <div class="barre-actions">
              <button type="button" class="ecouter" @click="reecouter">🔊 {{ t("Écouter") }}</button>
              <button v-if="phase === 'question'" type="button" class="lien" @click="couperSon">{{ t("Pas de son pour l’instant") }}</button>
            </div>
            <p class="aide">{{ t("Indice : {0}", fiche.traduction) }}</p>
          </template>
          <template v-else-if="etape.sens === 'fr-en'">
            <p class="consigne">{{ t("Comment dit-on en anglais :") }}</p>
            <h1>{{ fiche.traduction }}</h1>
          </template>
          <template v-else>
            <p class="consigne">{{ t("Traduisez en français :") }}</p>
            <h1 lang="en">{{ fiche.terme }} <BoutonVoix :texte="fiche.terme" /></h1>
          </template>
          <label class="visuellement-cache" for="reponse">{{ t("Votre réponse") }}</label>
          <input id="reponse" ref="champSaisie" v-model="saisie" :lang="etape.sens === 'en-fr' ? 'fr' : 'en'" autocomplete="off" autocapitalize="off" spellcheck="false"
                 :readonly="phase !== 'question'" :placeholder="t('Votre réponse')">
          <div v-if="phase === 'question'" class="barre-actions">
            <button type="submit">{{ t("Valider") }}</button>
            <button type="button" class="secondaire" @click="corriger('faux', '', etape.sens === 'en-fr' && etape.exercice !== 'trous' ? fiche.traduction : fiche.terme)">{{ t("Je ne sais pas") }}</button>
          </div>
        </form>

        <!-- Correction et note -->
        <div v-if="phase === 'correction'" class="correction" :class="resultat.statut">
          <p class="verdict">
            <template v-if="resultat.statut === 'exact'">{{ t("Bonne réponse !") }}</template>
            <template v-else-if="resultat.statut === 'presque'">{{ t("Presque ! Attention à l’orthographe.") }}</template>
            <template v-else>{{ t("Pas tout à fait.") }}</template>
          </p>
          <p><span lang="en"><strong>{{ fiche.terme }}</strong></span> <BoutonVoix :texte="fiche.terme" /> = {{ fiche.traduction }}</p>
          <p v-if="fiche.sens_reel" class="aide">{{ fiche.sens_reel }}</p>
          <p v-if="fiche.exemples.length" class="aide" lang="en">« {{ fiche.exemples[0].phrase }} »</p>
          <p class="consigne">{{ t("C’était comment ?") }}</p>
          <div class="notes">
            <button v-for="n in NOTES" :key="n.valeur" type="button" :class="['note-' + n.valeur, { suggeree: n.valeur === noteSuggeree }]"
                    :disabled="envoiEnCours" @click="noter(n.valeur)">
              <span class="touche">{{ n.valeur }}</span> {{ t(n.libelle) }}
            </button>
          </div>
          <p class="aide">{{ t("La note fixe la date de la prochaine révision : plus c’était facile, plus elle sera lointaine.") }}</p>
        </div>
      </article>
    </template>
  </section>
</template>
