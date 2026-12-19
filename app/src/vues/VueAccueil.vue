<script setup>
import { ref, computed, onMounted } from "vue";
import { lire } from "../api.js";
import { session } from "../session.js";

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
    <h1>Bonjour {{ session.membre.nom }} !</h1>
    <p class="aide">Rôle : {{ session.membre.role_libelle }}.</p>

    <p v-if="erreur" class="message-erreur">{{ erreur }}</p>
    <template v-else-if="resume">
      <div class="tuiles">
        <div class="tuile"><strong>{{ aApprendre }}</strong><span>fiches à apprendre</span></div>
        <div class="tuile"><strong>{{ resume.paquets.length }}</strong><span>paquets</span></div>
        <div class="tuile"><strong>{{ resume.total_evidentes }}</strong><span>mots trop évidents mis de côté</span></div>
      </div>
      <div class="encadre">
        <strong>Bientôt : la session de révision du jour.</strong>
        Cette première version installe les comptes et le vocabulaire. Les révisions espacées arrivent dans une prochaine version.
      </div>
      <h2>Paquets</h2>
      <ul class="liste-paquets">
        <li v-for="p in resume.paquets" :key="p.id">
          <strong>{{ p.nom }}</strong>
          <span> · {{ p.fiches - p.evidentes }} fiches<template v-if="!p.commun"> · paquet personnel</template></span>
        </li>
      </ul>
    </template>
    <p v-else class="chargement">Chargement…</p>
  </section>
</template>
