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
      <div class="tuiles">
        <div class="tuile"><strong>{{ aApprendre }}</strong><span>{{ t("fiches à apprendre") }}</span></div>
        <div class="tuile"><strong>{{ resume.paquets.length }}</strong><span>{{ t("paquets") }}</span></div>
        <div class="tuile"><strong>{{ resume.total_evidentes }}</strong><span>{{ t("mots trop évidents mis de côté") }}</span></div>
      </div>
      <div class="encadre">
        <strong>{{ t("Bientôt : la session de révision du jour.") }}</strong>
        {{ t("En attendant, vous pouvez parcourir le vocabulaire et créer vos propres fiches.") }}
        <RouterLink :to="{ name: 'vocabulaire' }">{{ t("Aller au vocabulaire") }}</RouterLink>
      </div>
      <h2>{{ t("Paquets") }}</h2>
      <ul class="liste-paquets">
        <li v-for="p in resume.paquets" :key="p.id">
          <RouterLink :to="{ name: 'paquet', params: { id: p.id } }"><strong>{{ p.nom }}</strong></RouterLink>
          <span> · {{ t("{0} fiches", p.fiches - p.evidentes) }}<template v-if="!p.commun"> · {{ t("paquet personnel") }}</template></span>
        </li>
      </ul>
    </template>
    <p v-else class="chargement">{{ t("Chargement…") }}</p>
  </section>
</template>
