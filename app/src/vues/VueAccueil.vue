<script setup>
import { ref, computed, onMounted } from "vue";
import { lire } from "../api.js";
import { session } from "../session.js";
import { t } from "../i18n.js";

const resume = ref(null);
const erreur = ref("");

const aApprendre = computed(() => (resume.value ? resume.value.total_fiches - resume.value.total_evidentes : 0));

onMounted(async () => {
  try {
    resume.value = await lire("api/accueil.php");
  } catch (e) {
    erreur.value = e.message;
  }
});
</script>

<template>
  <section>
    <h1>{{ t("Bonjour {0} !", session.membre.nom) }}</h1>
    <p class="aide">{{ t("Rôle : {0}.", session.membre.role_libelle) }}</p>

    <p v-if="erreur" class="message-erreur">{{ erreur }}</p>
    <template v-else-if="resume">
      <div class="carte seance-du-jour">
        <h2>{{ t("Aujourd’hui") }}</h2>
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
