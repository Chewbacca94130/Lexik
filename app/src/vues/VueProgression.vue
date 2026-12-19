<script setup>
// Écran Progression : série de jours, état des fiches par paquet, prévision des révisions,
// calendrier d'activité et mots les plus ratés.
import { ref, computed, onMounted } from "vue";
import { lire } from "../api.js";
import { t, langue } from "../i18n.js";

const donnees = ref(null);
const erreur = ref("");

// Étapes de l'apprentissage, de la plus claire à la plus foncée (une seule teinte : c'est une progression).
const ETAPES = [
  { cle: "nouvelles", libelle: "Pas encore vues" },
  { cle: "en_cours", libelle: "En cours" },
  { cle: "maitrisees", libelle: "Maîtrisées" },
  { cle: "connues", libelle: "Déjà connues" },
];

const locale = computed(() => (langue.value === "en" ? "en-CA" : "fr-CA"));
const dateCourte = (iso, options) => new Date(iso + "T12:00:00").toLocaleDateString(locale.value, options);

const totalFiches = computed(() => (donnees.value ? ETAPES.reduce((s, e) => s + donnees.value.totaux[e.cle], 0) : 0));
const maxPrevision = computed(() => Math.max(1, ...(donnees.value?.prevision.map((p) => p.revisions) ?? [1])));

// Calendrier : colonnes = semaines (lundi en haut), intensité selon le nombre de réponses du jour.
const semaines = computed(() => {
  if (!donnees.value) return [];
  const jours = donnees.value.calendrier;
  const premier = new Date(jours[0].jour + "T12:00:00");
  const decalage = (premier.getDay() + 6) % 7;   // 0 = lundi
  const cases = [...Array(decalage).fill(null), ...jours];
  const colonnes = [];
  for (let i = 0; i < cases.length; i += 7) colonnes.push(cases.slice(i, i + 7));
  return colonnes;
});
const niveau = (n) => (n === 0 ? 0 : n < 10 ? 1 : n < 25 ? 2 : n < 50 ? 3 : 4);
const joursActifs = computed(() => donnees.value?.calendrier.filter((j) => j.reponses > 0).length ?? 0);

const largeur = (ligne, cle) => {
  const total = ETAPES.reduce((s, e) => s + ligne[e.cle], 0);
  return total ? (100 * ligne[cle]) / total : 0;
};

onMounted(async () => {
  try {
    donnees.value = await lire("api/progression.php");
  } catch (e) {
    erreur.value = e.message;
  }
});
</script>

<template>
  <section class="progression">
    <h1>{{ t("Ma progression") }}</h1>
    <p v-if="erreur" class="message-erreur">{{ erreur }}</p>
    <template v-else-if="donnees">
      <div class="tuiles">
        <div class="tuile">
          <strong>{{ donnees.serie }}</strong>
          <span>{{ donnees.serie > 1 ? t("jours de suite") : t("jour de suite") }}</span>
          <small v-if="donnees.serie && !donnees.fait_aujourdhui" class="aide">{{ t("Révisez aujourd’hui pour garder la série.") }}</small>
          <small v-else class="aide">{{ t("Record : {0}", donnees.meilleure_serie) }}</small>
        </div>
        <div class="tuile"><strong>{{ donnees.totaux.maitrisees }}</strong><span>{{ t("fiches maîtrisées") }}</span></div>
        <div class="tuile">
          <strong>{{ donnees.reussite_30j === null ? "—" : donnees.reussite_30j + " %" }}</strong>
          <span>{{ t("de bonnes réponses sur 30 jours") }}</span>
          <small class="aide">{{ t("{0} réponses", donnees.reponses_30j) }}</small>
        </div>
      </div>

      <h2>{{ t("Où j’en suis") }}</h2>
      <p class="aide">{{ t("Une fiche est maîtrisée quand vous pouvez la retenir plus de {0} jours sans la revoir.", donnees.seuil_maitrise) }}</p>
      <ul class="legende" :aria-label="t('Légende')">
        <li v-for="(e, i) in ETAPES" :key="e.cle"><span :class="['pastille', 'etape-' + i]"></span>{{ t(e.libelle) }}</li>
      </ul>
      <div class="etats-paquets">
        <div class="ligne-etat total">
          <span class="nom">{{ t("Total") }}</span>
          <div class="barre-etat" role="img" :aria-label="ETAPES.map((e) => t(e.libelle) + ' : ' + donnees.totaux[e.cle]).join(', ')">
            <span v-for="(e, i) in ETAPES" :key="e.cle" v-show="donnees.totaux[e.cle]" :class="'etape-' + i"
                  :style="{ width: largeur(donnees.totaux, e.cle) + '%' }" :title="t(e.libelle) + ' : ' + donnees.totaux[e.cle]"></span>
          </div>
          <span class="chiffres">{{ t("{0} vues sur {1}", totalFiches - donnees.totaux.nouvelles, totalFiches) }}</span>
        </div>
        <div v-for="p in donnees.par_paquet" :key="p.id" class="ligne-etat">
          <RouterLink class="nom" :to="{ name: 'paquet', params: { id: p.id } }">{{ p.nom }}</RouterLink>
          <div class="barre-etat" role="img" :aria-label="ETAPES.map((e) => t(e.libelle) + ' : ' + p[e.cle]).join(', ')">
            <span v-for="(e, i) in ETAPES" :key="e.cle" v-show="p[e.cle]" :class="'etape-' + i"
                  :style="{ width: largeur(p, e.cle) + '%' }" :title="t(e.libelle) + ' : ' + p[e.cle]"></span>
          </div>
          <span class="chiffres">{{ p.en_cours + p.maitrisees + p.connues }} / {{ p.nouvelles + p.en_cours + p.maitrisees + p.connues }}</span>
        </div>
      </div>

      <h2>{{ t("Révisions des 7 prochains jours") }}</h2>
      <div class="prevision">
        <div v-for="(j, i) in donnees.prevision" :key="j.jour" class="jour-prevision" :title="t('{0} révisions', j.revisions)">
          <span class="valeur">{{ j.revisions }}</span>
          <div class="colonne"><div :style="{ height: (100 * j.revisions / maxPrevision) + '%' }"></div></div>
          <span class="date">{{ i === 0 ? t("Auj.") : dateCourte(j.jour, { weekday: "short" }) }}</span>
        </div>
      </div>
      <p class="aide">{{ t("Aujourd’hui comprend les révisions en retard. Les nouvelles fiches ne sont pas comptées.") }}</p>

      <h2>{{ t("Mon activité (12 semaines)") }}</h2>
      <div class="calendrier" role="img" :aria-label="t('{0} jours avec des révisions sur les 12 dernières semaines', joursActifs)">
        <div v-for="(s, i) in semaines" :key="i" class="semaine">
          <span v-for="(j, k) in s" :key="k" :class="j ? 'jour-activite niveau-' + niveau(j.reponses) : 'jour-activite vide'"
                :title="j ? dateCourte(j.jour, { day: 'numeric', month: 'long' }) + ' : ' + t('{0} réponses', j.reponses) : ''"></span>
        </div>
      </div>
      <p class="legende-calendrier aide">
        {{ t("Moins") }} <span class="jour-activite niveau-0"></span><span class="jour-activite niveau-1"></span><span class="jour-activite niveau-2"></span><span class="jour-activite niveau-3"></span><span class="jour-activite niveau-4"></span> {{ t("Plus") }}
        · {{ t("{0} jours avec des révisions", joursActifs) }}
      </p>

      <h2>{{ t("Mes mots les plus ratés (30 jours)") }}</h2>
      <template v-if="donnees.rates.length">
        <ul class="liste-fiches">
          <li v-for="f in donnees.rates" :key="f.id">
            <RouterLink :to="{ name: 'fiche', params: { id: f.id } }"><strong lang="en">{{ f.terme }}</strong><span>{{ f.traduction }}</span></RouterLink>
            <small>{{ f.erreurs > 1 ? t("{0} erreurs", f.erreurs) : t("1 erreur") }}</small>
          </li>
        </ul>
        <div class="barre-actions">
          <RouterLink class="bouton" :to="{ name: 'revision', query: { mode: 'rates' } }">{{ t("Réviser mes mots ratés") }}</RouterLink>
        </div>
      </template>
      <p v-else class="aide">{{ t("Aucune erreur ces 30 derniers jours.") }}</p>
    </template>
    <p v-else class="chargement">{{ t("Chargement…") }}</p>
  </section>
</template>
