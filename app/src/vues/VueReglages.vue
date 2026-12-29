<script setup>
import { ref } from "vue";
import { envoyer } from "../api.js";
import { session } from "../session.js";
import { t } from "../i18n.js";
import { voixDisponible, parler } from "../voix.js";
import { installable, installe, surIphone, installer } from "../installation.js";

const r = session.membre.reglages;
const formulaire = ref({
  nouvelles_par_jour: r.nouvelles_par_jour,
  objectif_quotidien: r.objectif_quotidien,
  accent: r.accent,
  afficher_transparents: r.afficher_transparents,
  sens_revision: r.sens_revision || "alterne",
  taille_groupe: r.taille_groupe || 3,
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
      <label>{{ t("Nouvelles fiches apprises à la suite") }}
        <input v-model.number="formulaire.taille_groupe" type="number" min="1" max="10" required>
      </label>
      <p class="aide">{{ t("Vous découvrez ce nombre de nouvelles fiches l’une après l’autre, puis vous êtes interrogé sur ces fiches avant de passer aux suivantes.") }}</p>
      <label>{{ t("Sens des questions") }}
        <select v-model="formulaire.sens_revision">
          <option value="alterne">{{ t("Alterner anglais → français et français → anglais") }}</option>
          <option value="en-fr">{{ t("Toujours anglais → français") }}</option>
          <option value="fr-en">{{ t("Toujours français → anglais") }}</option>
        </select>
      </label>
      <p class="aide">{{ t("La dictée reste proposée dans tous les cas, sauf si vous coupez le son.") }}</p>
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

    <div class="carte installation">
      <h2>{{ t("Lexik sur cet appareil") }}</h2>
      <p v-if="installe" class="message-ok">{{ t("Lexik est installé sur cet appareil.") }}</p>
      <template v-else>
        <p class="aide">{{ t("Installez Lexik pour l’ouvrir d’un geste, comme une application, depuis l’écran d’accueil.") }}</p>
        <button v-if="installable" type="button" @click="installer">{{ t("Installer Lexik") }}</button>
        <p v-else-if="surIphone" class="aide">{{ t("Sur iPhone ou iPad : dans Safari, touchez le bouton Partager, puis « Sur l’écran d’accueil ».") }}</p>
        <p v-else class="aide">{{ t("Dans le menu du navigateur, choisissez « Installer Lexik » ou « Ajouter à l’écran d’accueil ».") }}</p>
      </template>
      <p class="aide">{{ t("Une séance commencée continue même si le réseau coupe : les réponses partent dès qu’il revient.") }}</p>
    </div>
  </section>
</template>
