<script setup>
import { ref, computed, onMounted } from "vue";
import { lire } from "../api.js";
import { themesChoisis, choisirThemes, parametreThemes } from "../choix-themes.js";
import { session } from "../session.js";
import { t } from "../i18n.js";

const resume = ref(null);
const erreur = ref("");

const aApprendre = computed(() => (resume.value ? resume.value.total_fiches - resume.value.total_evidentes : 0));

// Thèmes de la séance : un thème, un groupe de thèmes, ou (rien de coché) tous les thèmes étudiés.
const choix = ref(themesChoisis());
const choixOuvert = ref(false);
const libelleChoix = computed(() => {
  if (!resume.value || !choix.value.length) return t("Tous les thèmes que j’étudie");
  const noms = resume.value.paquets.filter((p) => choix.value.includes(p.id)).map((p) => p.nom);
  return noms.length <= 2 ? noms.join(", ") : t("{0} thèmes choisis", noms.length);
});

async function charger() {
  try {
    resume.value = await lire("api/accueil.php" + parametreThemes().replace("&", "?"));
    // Thèmes supprimés ou plus visibles : on les retire du choix.
    const visibles = resume.value.paquets.map((p) => p.id);
    if (choix.value.some((id) => !visibles.includes(id))) {
      choix.value = choix.value.filter((id) => visibles.includes(id));
      choisirThemes(choix.value);
    }
  } catch (e) {
    erreur.value = e.message;
  }
}

async function basculerTheme(id) {
  choix.value = choix.value.includes(id) ? choix.value.filter((x) => x !== id) : [...choix.value, id];
  choisirThemes(choix.value);
  await charger();
}

async function tousLesThemes() {
  choix.value = [];
  choisirThemes([]);
  await charger();
}

onMounted(charger);
</script>

<template>
  <section>
    <h1>{{ t("Bonjour {0} !", session.membre.nom) }}</h1>
    <p class="aide">{{ t("Rôle : {0}.", session.membre.role_libelle) }}</p>

    <p v-if="erreur" class="message-erreur">{{ erreur }}</p>
    <template v-else-if="resume">
      <div class="carte seance-du-jour">
        <h2>{{ t("Aujourd’hui") }}</h2>
        <div class="choix-themes">
          <button type="button" class="lien" :aria-expanded="choixOuvert" @click="choixOuvert = !choixOuvert">
            {{ t("Thèmes de la séance : {0}", libelleChoix) }} {{ choixOuvert ? "▴" : "▾" }}
          </button>
          <div v-if="choixOuvert" class="liste-choix-themes">
            <p class="aide">{{ t("Cochez un ou plusieurs thèmes pour ne réviser qu’eux. Rien de coché : tous les thèmes que vous étudiez.") }}</p>
            <label v-for="p in resume.paquets" :key="p.id" class="case">
              <input type="checkbox" :checked="choix.includes(p.id)" @change="basculerTheme(p.id)">
              <span>{{ p.nom }}<span class="aide"> · {{ t("{0} fiches", p.fiches - p.evidentes) }}<template v-if="!p.etudie"> · {{ t("pas étudié d’habitude") }}</template></span></span>
            </label>
            <button v-if="choix.length" type="button" class="secondaire" @click="tousLesThemes">{{ t("Revenir à tous mes thèmes") }}</button>
          </div>
        </div>
        <p v-if="resume.aujourdhui.revisions || resume.aujourdhui.nouvelles" class="grand">
          {{ t("{0} révisions et {1} nouvelles fiches", resume.aujourdhui.revisions, resume.aujourdhui.nouvelles) }}
        </p>
        <p v-else class="grand">{{ t("Tout est à jour, bravo !") }}</p>
        <div class="objectif">
          <div class="progres"><div :style="{ width: Math.min(100, 100 * resume.aujourdhui.reponses / Math.max(1, resume.aujourdhui.objectif)) + '%' }"></div></div>
          <span class="aide">{{ t("Objectif du jour : {0} réponses sur {1}.", resume.aujourdhui.reponses, resume.aujourdhui.objectif) }}</span>
        </div>
        <div class="barre-actions">
          <RouterLink v-if="resume.aujourdhui.revisions || resume.aujourdhui.nouvelles" class="bouton" :to="{ name: 'revision' }">{{ t("Commencer la séance") }}</RouterLink>
          <RouterLink v-if="resume.aujourdhui.encore && !resume.aujourdhui.nouvelles" class="bouton" :class="{ secondaire: resume.aujourdhui.revisions }" :to="{ name: 'revision', query: { mode: 'plus' } }">
            {{ resume.aujourdhui.encore === 1 ? t("Apprendre 1 fiche de plus") : t("Apprendre {0} fiches de plus", resume.aujourdhui.encore) }}
          </RouterLink>
          <RouterLink class="bouton secondaire" :to="{ name: 'revision', query: { mode: 'rates' } }">{{ t("Réviser mes mots ratés") }}</RouterLink>
          <RouterLink class="bouton secondaire" :to="{ name: 'progression' }">{{ t("Ma progression") }}</RouterLink>
        </div>
      </div>
      <div class="tuiles">
        <div class="tuile"><strong>{{ aApprendre }}</strong><span>{{ t("fiches à apprendre") }}</span></div>
        <div class="tuile"><strong>{{ resume.paquets.length }}</strong><span>{{ t("thèmes") }}</span></div>
        <div class="tuile"><strong>{{ resume.total_evidentes }}</strong><span>{{ t("mots trop évidents mis de côté") }}</span></div>
      </div>
      <h2>{{ t("Thèmes") }}</h2>
      <ul class="liste-paquets">
        <li v-for="p in resume.paquets" :key="p.id">
          <RouterLink :to="{ name: 'paquet', params: { id: p.id } }"><strong>{{ p.nom }}</strong></RouterLink>
          <span> · {{ t("{0} fiches", p.fiches - p.evidentes) }}<template v-if="!p.commun"> · {{ t("thème personnel") }}</template></span>
        </li>
      </ul>
    </template>
    <p v-else class="chargement">{{ t("Chargement…") }}</p>
  </section>
</template>
