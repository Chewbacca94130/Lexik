<script setup>
import { ref } from "vue";
import { envoyer } from "../api.js";
import { session } from "../session.js";
import { t } from "../i18n.js";
import { voixDisponible, parler } from "../voix.js";

const r = session.membre.reglages;
const formulaire = ref({
  nouvelles_par_jour: r.nouvelles_par_jour,
  objectif_quotidien: r.objectif_quotidien,
  accent: r.accent,
  afficher_transparents: r.afficher_transparents,
});
const enCours = ref(false);
const message = ref("");
const erreur = ref("");

async function enregistrer() {
  enCours.value = true;
  message.value = "";
  erreur.value = "";
  try {
    const rep = await envoyer("api/reglages.php", formulaire.value);
    session.membre = rep.membre;
    message.value = t("Réglages enregistrés.");
  } catch (e) {
    erreur.value = e.message;
  } finally {
    enCours.value = false;
  }
}

function essayerAccent() {
  session.membre.reglages.accent = formulaire.value.accent;   // pour entendre l'accent choisi avant d'enregistrer
  parler("Would you like a cup of tea? I can't find my schedule.");
}
</script>

<template>
  <section>
    <h1>{{ t("Mes réglages") }}</h1>
    <form class="carte" @submit.prevent="enregistrer">
      <label>{{ t("Nouvelles fiches par jour") }}
        <input v-model.number="formulaire.nouvelles_par_jour" type="number" min="0" max="50" required>
      </label>
      <p class="aide">{{ t("Combien de fiches jamais vues vous sont proposées chaque jour (0 pour ne faire que des révisions).") }}</p>
      <label>{{ t("Objectif quotidien (réponses)") }}
        <input v-model.number="formulaire.objectif_quotidien" type="number" min="5" max="500" required>
      </label>
      <label>{{ t("Accent de la prononciation") }}
        <select v-model="formulaire.accent">
          <option value="uk">{{ t("Britannique") }}</option>
          <option value="us">{{ t("Américain") }}</option>
        </select>
      </label>
      <button v-if="voixDisponible" type="button" class="lien" @click="essayerAccent">{{ t("Écouter un exemple") }}</button>
      <label class="case"><input v-model="formulaire.afficher_transparents" type="checkbox"> {{ t("Réviser aussi les mots trop évidents") }}</label>
      <p class="message-erreur">{{ erreur }}</p>
      <p v-if="message" class="message-ok">{{ message }}</p>
      <div class="barre-actions"><button type="submit" :disabled="enCours">{{ t("Enregistrer") }}</button></div>
    </form>
  </section>
</template>
