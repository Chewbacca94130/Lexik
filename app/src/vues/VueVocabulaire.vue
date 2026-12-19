<script setup>
import { ref, computed, onMounted } from "vue";
import { useRouter } from "vue-router";
import { lire, envoyer } from "../api.js";
import { t } from "../i18n.js";

const routeur = useRouter();
const donnees = ref(null);
const erreur = ref("");

// Formulaire « Nouveau paquet »
const formulaire = ref(null);   // null = fermé
const enCours = ref(false);
const erreurFormulaire = ref("");

const communs = computed(() => donnees.value?.paquets.filter((p) => p.commun) ?? []);
const miens = computed(() => donnees.value?.paquets.filter((p) => p.a_moi) ?? []);
const famille = computed(() => donnees.value?.paquets.filter((p) => !p.commun && !p.a_moi) ?? []);
const groupes = computed(() => [
  { titre: t("Mes paquets"), liste: miens.value },
  { titre: t("Paquets communs"), liste: communs.value },
  { titre: t("Paquets partagés par la famille"), liste: famille.value },
]);

async function charger() {
  try {
    donnees.value = await lire("api/vocabulaire.php?action=paquets");
  } catch (e) {
    erreur.value = e.message;
  }
}

function ouvrirFormulaire(commun) {
  // SUPPOSITION : un paquet personnel est partagé avec la famille par défaut (case décochable).
  formulaire.value = { nom: "", description: "", partage: true, commun };
  erreurFormulaire.value = "";
}

async function creer() {
  enCours.value = true;
  erreurFormulaire.value = "";
  try {
    const r = await envoyer("api/vocabulaire.php", { action: "paquet_enregistrer", ...formulaire.value });
    routeur.push({ name: "paquet", params: { id: r.paquet.id } });
  } catch (e) {
    erreurFormulaire.value = e.message;
  } finally {
    enCours.value = false;
  }
}

onMounted(charger);
</script>

<template>
  <section>
    <h1>{{ t("Vocabulaire") }}</h1>
    <p class="aide">{{ t("Consultez les paquets de la famille et ajoutez vos propres fiches.") }}</p>

    <p v-if="erreur" class="message-erreur">{{ erreur }}</p>
    <template v-else-if="donnees">
      <div class="barre-actions">
        <button v-if="donnees.peut_creer_perso" type="button" @click="ouvrirFormulaire(false)">{{ t("Nouveau paquet personnel") }}</button>
        <button v-if="donnees.peut_creer_commun" type="button" class="secondaire" @click="ouvrirFormulaire(true)">{{ t("Nouveau paquet commun") }}</button>
      </div>

      <form v-if="formulaire" class="carte" @submit.prevent="creer">
        <h2>{{ formulaire.commun ? t("Nouveau paquet commun") : t("Nouveau paquet personnel") }}</h2>
        <label>{{ t("Nom") }}<input v-model="formulaire.nom" maxlength="100" required></label>
        <label>{{ t("Description (facultatif)") }}<input v-model="formulaire.description" maxlength="500"></label>
        <label v-if="!formulaire.commun" class="case"><input v-model="formulaire.partage" type="checkbox"> {{ t("Visible par la famille") }}</label>
        <p class="message-erreur">{{ erreurFormulaire }}</p>
        <div class="barre-actions">
          <button type="submit" :disabled="enCours">{{ t("Créer le paquet") }}</button>
          <button type="button" class="secondaire" @click="formulaire = null">{{ t("Annuler") }}</button>
        </div>
      </form>

      <template v-for="groupe in groupes" :key="groupe.titre">
        <template v-if="groupe.liste.length">
          <h2>{{ groupe.titre }}</h2>
          <ul class="liste-paquets">
            <li v-for="p in groupe.liste" :key="p.id">
              <RouterLink :to="{ name: 'paquet', params: { id: p.id } }"><strong>{{ p.nom }}</strong></RouterLink>
              <span> · {{ t("{0} fiches", p.fiches) }}</span>
              <span v-if="p.evidentes"> · {{ t("dont {0} trop évidentes", p.evidentes) }}</span>
              <span v-if="!p.commun && !p.a_moi"> · {{ t("de {0}", p.proprietaire_nom) }}</span>
              <span v-if="p.a_moi && !p.partage"> · {{ t("privé") }}</span>
              <p v-if="p.description" class="aide">{{ p.description }}</p>
            </li>
          </ul>
        </template>
      </template>
      <p v-if="!miens.length && donnees.peut_creer_perso" class="aide">{{ t("Vous n’avez pas encore de paquet personnel. Créez-en un pour y ranger vos propres mots et expressions.") }}</p>
    </template>
    <p v-else class="chargement">{{ t("Chargement…") }}</p>
  </section>
</template>
