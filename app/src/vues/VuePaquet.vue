<script setup>
import { ref, computed, watch } from "vue";
import { useRouter } from "vue-router";
import { lire, envoyer } from "../api.js";
import { t } from "../i18n.js";
import { TYPES } from "../libelles.js";

const props = defineProps({ id: { type: String, required: true } });
const routeur = useRouter();

const donnees = ref(null);
const erreur = ref("");
const recherche = ref("");
const filtreType = ref("");
const filtreSousTheme = ref("");
const montrerEvidentes = ref(false);

// Modification du paquet (nom, description, visibilité)
const edition = ref(null);
const enCours = ref(false);
const erreurEdition = ref("");

/** Minuscules sans accents : « Éte » trouve « été ». */
const simplifier = (s) => s.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();

const fichesAffichees = computed(() => {
  if (!donnees.value) return [];
  const q = simplifier(recherche.value.trim());
  return donnees.value.fiches.filter((f) =>
    (montrerEvidentes.value || !f.evidente) &&
    (!filtreType.value || f.type === filtreType.value) &&
    (!filtreSousTheme.value || sousThemeDe(f) === filtreSousTheme.value) &&
    (!q || simplifier(f.terme).includes(q) || simplifier(f.traduction).includes(q) || simplifier(f.categorie).includes(q)));
});

// Sous-thèmes proposés dans le filtre. SUPPOSITION : ceux de moins de 5 fiches sont regroupés dans « Autres », pour garder une liste courte.
const MIN_SOUS_THEME = 5;
const AUTRES = "__autres";
const tailles = computed(() => {
  const n = new Map();
  for (const f of donnees.value?.fiches ?? []) if (f.categorie) n.set(f.categorie, (n.get(f.categorie) ?? 0) + 1);
  return n;
});
const sousThemeDe = (f) => ((tailles.value.get(f.categorie) ?? 0) >= MIN_SOUS_THEME ? f.categorie : AUTRES);
const sousThemes = computed(() => {
  const n = new Map();
  for (const f of donnees.value?.fiches ?? []) n.set(sousThemeDe(f), (n.get(sousThemeDe(f)) ?? 0) + 1);
  return [...n].map(([cle, fiches]) => ({ cle, fiches }))
    .sort((a, b) => (a.cle === AUTRES) - (b.cle === AUTRES) || a.cle.localeCompare(b.cle, "fr"));
});

const nbEvidentes = computed(() => donnees.value?.fiches.filter((f) => f.evidente).length ?? 0);

async function charger() {
  erreur.value = "";
  filtreSousTheme.value = "";
  try {
    donnees.value = await lire(`api/vocabulaire.php?action=paquet&id=${encodeURIComponent(props.id)}`);
  } catch (e) {
    erreur.value = e.message;
  }
}

function ouvrirEdition() {
  const p = donnees.value.paquet;
  edition.value = { id: p.id, nom: p.nom, description: p.description, partage: p.partage };
  erreurEdition.value = "";
}

async function enregistrer() {
  enCours.value = true;
  erreurEdition.value = "";
  try {
    const r = await envoyer("api/vocabulaire.php", { action: "paquet_enregistrer", ...edition.value });
    donnees.value.paquet = r.paquet;
    edition.value = null;
  } catch (e) {
    erreurEdition.value = e.message;
  } finally {
    enCours.value = false;
  }
}

async function basculerEtude() {
  const p = donnees.value.paquet;
  try {
    const r = await envoyer("api/revision.php", { action: "etudier", paquet_id: p.id, etudier: !p.etudie });
    p.etudie = r.etudie;
  } catch (e) {
    erreur.value = e.message;
  }
}

async function supprimer() {
  enCours.value = true;
  erreurEdition.value = "";
  try {
    await envoyer("api/vocabulaire.php", { action: "paquet_supprimer", id: donnees.value.paquet.id });
    routeur.push({ name: "vocabulaire" });
  } catch (e) {
    erreurEdition.value = e.message;
  } finally {
    enCours.value = false;
  }
}

watch(() => props.id, charger, { immediate: true });
</script>

<template>
  <section>
    <p><RouterLink :to="{ name: 'vocabulaire' }">← {{ t("Vocabulaire") }}</RouterLink></p>
    <p v-if="erreur" class="message-erreur">{{ erreur }}</p>
    <template v-else-if="donnees">
      <h1>{{ donnees.paquet.nom }}</h1>
      <p v-if="donnees.paquet.description" class="aide">{{ donnees.paquet.description }}</p>
      <p class="aide">
        <template v-if="donnees.paquet.commun">{{ t("Thème commun à la famille.") }}</template>
        <template v-else-if="donnees.paquet.a_moi">{{ donnees.paquet.partage ? t("Votre thème personnel, visible par la famille.") : t("Votre thème personnel, visible par vous seul.") }}</template>
        <template v-else>{{ t("Thème personnel de {0}.", donnees.paquet.proprietaire_nom) }}</template>
      </p>

      <label class="case etude"><input type="checkbox" :checked="donnees.paquet.etudie" @change="basculerEtude"> {{ t("J’étudie ce thème (ses fiches arrivent dans mes séances de révision)") }}</label>

      <div v-if="donnees.paquet.modifiable" class="barre-actions">
        <RouterLink class="bouton" :to="{ name: 'nouvelle-fiche', params: { paquet: donnees.paquet.id } }">{{ t("Ajouter une fiche") }}</RouterLink>
        <button type="button" class="secondaire" @click="ouvrirEdition">{{ t("Modifier le thème") }}</button>
      </div>

      <form v-if="edition" class="carte" @submit.prevent="enregistrer">
        <h2>{{ t("Modifier le thème") }}</h2>
        <label>{{ t("Nom") }}<input v-model="edition.nom" maxlength="100" required></label>
        <label>{{ t("Description (facultatif)") }}<input v-model="edition.description" maxlength="500"></label>
        <label v-if="!donnees.paquet.commun" class="case"><input v-model="edition.partage" type="checkbox"> {{ t("Visible par la famille") }}</label>
        <p class="message-erreur">{{ erreurEdition }}</p>
        <div class="barre-actions">
          <button type="submit" :disabled="enCours">{{ t("Enregistrer") }}</button>
          <button type="button" class="secondaire" @click="edition = null">{{ t("Annuler") }}</button>
          <button v-if="!donnees.fiches.length" type="button" class="danger" :disabled="enCours" @click="supprimer">{{ t("Supprimer le thème") }}</button>
        </div>
        <p v-if="donnees.fiches.length" class="aide">{{ t("Pour supprimer ce thème, supprimez d’abord ses fiches.") }}</p>
      </form>

      <div class="filtres">
        <label>{{ t("Rechercher") }}<input v-model="recherche" type="search" :placeholder="t('mot, traduction ou sous-thème')"></label>
        <label v-if="sousThemes.length > 1">{{ t("Sous-thème") }}
          <select v-model="filtreSousTheme">
            <option value="">{{ t("Tous les sous-thèmes ({0})", sousThemes.length) }}</option>
            <option v-for="s in sousThemes" :key="s.cle" :value="s.cle">{{ s.cle === AUTRES ? t("Autres") : s.cle }} ({{ s.fiches }})</option>
          </select>
        </label>
        <label>{{ t("Type") }}
          <select v-model="filtreType">
            <option value="">{{ t("Tous") }}</option>
            <option v-for="(libelle, cle) in TYPES" :key="cle" :value="cle">{{ t(libelle) }}</option>
          </select>
        </label>
        <label v-if="nbEvidentes" class="case"><input v-model="montrerEvidentes" type="checkbox"> {{ t("Afficher les mots trop évidents ({0})", nbEvidentes) }}</label>
      </div>

      <p class="aide">{{ t("{0} fiches affichées sur {1}.", fichesAffichees.length, donnees.fiches.length) }}</p>
      <ul class="liste-fiches">
        <li v-for="f in fichesAffichees" :key="f.id" :class="{ evidente: f.evidente }">
          <RouterLink :to="{ name: 'fiche', params: { id: f.id } }">
            <strong lang="en">{{ f.terme }}</strong>
            <span>{{ f.traduction }}</span>
          </RouterLink>
          <small>
            <template v-if="f.type !== 'mot'">{{ t(TYPES[f.type] || f.type) }}</template>
            <template v-if="f.exemples"> · {{ t("{0} ex.", f.exemples) }}</template>
            <template v-if="f.evidente"> · {{ t("trop évident") }}</template>
            <template v-if="f.etat === 'connue'"> · {{ t("connue") }}</template>
            <template v-else-if="f.etat !== 'nouvelle'"> · {{ t("en cours d’apprentissage") }}</template>
          </small>
        </li>
      </ul>
      <p v-if="!donnees.fiches.length" class="aide">{{ t("Ce thème est encore vide.") }}</p>
    </template>
    <p v-else class="chargement">{{ t("Chargement…") }}</p>
  </section>
</template>
