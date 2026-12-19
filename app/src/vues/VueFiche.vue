<script setup>
import { ref, watch } from "vue";
import { lire, envoyer } from "../api.js";
import BoutonVoix from "../composants/BoutonVoix.vue";
import { t } from "../i18n.js";
import { TYPES, REGISTRES, VARIANTES } from "../libelles.js";

const props = defineProps({ id: { type: String, required: true } });
const donnees = ref(null);
const erreur = ref("");

async function charger() {
  erreur.value = "";
  donnees.value = null;
  try {
    donnees.value = await lire(`api/vocabulaire.php?action=fiche&id=${encodeURIComponent(props.id)}`);
  } catch (e) {
    erreur.value = e.message;
  }
}

const ETATS = {
  nouvelle: "Pas encore étudiée",
  apprentissage: "En cours d’apprentissage",
  reapprentissage: "À réapprendre",
  revision: "En révision",
  connue: "Je la connais déjà",
  suspendue: "Mise de côté",
};

async function basculerConnue() {
  const pr = donnees.value.fiche.progression;
  try {
    await envoyer("api/revision.php", { action: "connue", fiche_id: donnees.value.fiche.id, connue: pr.etat !== "connue" });
    await charger();
  } catch (e) {
    erreur.value = e.message;
  }
}

/** « 2026-12-22 04:00:00 » → date lisible dans la langue de l'interface. */
const dateLisible = (d) => new Date(d.replace(" ", "T")).toLocaleDateString(document.documentElement.lang === "en" ? "en-CA" : "fr-CA", { day: "numeric", month: "long" });

watch(() => props.id, charger, { immediate: true });
</script>

<template>
  <section>
    <p v-if="donnees"><RouterLink :to="{ name: 'paquet', params: { id: donnees.paquet.id } }">← {{ donnees.paquet.nom }}</RouterLink></p>
    <p v-if="erreur" class="message-erreur">{{ erreur }}</p>
    <article v-else-if="donnees" class="carte fiche">
      <p class="etiquettes">
        <span class="etiquette">{{ t(TYPES[donnees.fiche.type] || donnees.fiche.type) }}</span>
        <span v-if="donnees.fiche.registre !== 'courant'" class="etiquette">{{ t(REGISTRES[donnees.fiche.registre]) }}</span>
        <span v-if="donnees.fiche.variante !== 'les_deux'" class="etiquette">{{ t(VARIANTES[donnees.fiche.variante]) }}</span>
        <span v-if="donnees.fiche.niveau" class="etiquette">{{ donnees.fiche.niveau }}</span>
        <span v-if="donnees.fiche.categorie" class="etiquette">{{ donnees.fiche.categorie }}</span>
        <span v-if="donnees.fiche.evidente" class="etiquette discrete">{{ t("trop évident : pas révisé") }}</span>
      </p>
      <h1 lang="en">{{ donnees.fiche.terme }} <BoutonVoix :texte="donnees.fiche.terme" /></h1>
      <p v-if="donnees.fiche.phonetique" class="aide">{{ donnees.fiche.phonetique }}</p>
      <p class="traduction">{{ donnees.fiche.traduction }}</p>

      <dl>
        <template v-if="donnees.fiche.sens_litteral"><dt>{{ t("Mot à mot") }}</dt><dd>{{ donnees.fiche.sens_litteral }}</dd></template>
        <template v-if="donnees.fiche.sens_reel"><dt>{{ t("Ce que ça veut dire") }}</dt><dd>{{ donnees.fiche.sens_reel }}</dd></template>
        <template v-if="donnees.fiche.equivalent"><dt>{{ t("Équivalent en français") }}</dt><dd>{{ donnees.fiche.equivalent }}</dd></template>
        <template v-if="donnees.fiche.notes"><dt>{{ t("Notes") }}</dt><dd>{{ donnees.fiche.notes }}</dd></template>
      </dl>

      <template v-if="donnees.fiche.exemples.length">
        <h2>{{ t("Exemples") }}</h2>
        <ul class="exemples">
          <li v-for="(e, i) in donnees.fiche.exemples" :key="i">
            <span lang="en">{{ e.phrase }}</span> <BoutonVoix :texte="e.phrase" />
            <small v-if="e.traduction">{{ e.traduction }}</small>
          </li>
        </ul>
      </template>

      <div class="ma-progression">
        <p>
          <strong>{{ t("Pour moi :") }}</strong> {{ t(ETATS[donnees.fiche.progression.etat] || donnees.fiche.progression.etat) }}
          <template v-if="donnees.fiche.progression.prochaine_le && donnees.fiche.progression.etat !== 'connue'">
            · {{ t("prochaine révision le {0}", dateLisible(donnees.fiche.progression.prochaine_le)) }}
          </template>
          <template v-if="donnees.fiche.progression.repetitions"> · {{ t("{0} réponses, {1} oublis", donnees.fiche.progression.repetitions, donnees.fiche.progression.oublis) }}</template>
        </p>
        <button type="button" class="secondaire" @click="basculerConnue">
          {{ donnees.fiche.progression.etat === "connue" ? t("Remettre dans mes révisions") : t("Je connais déjà") }}
        </button>
      </div>

      <div v-if="donnees.paquet.modifiable" class="barre-actions">
        <RouterLink class="bouton" :to="{ name: 'modifier-fiche', params: { id: donnees.fiche.id } }">{{ t("Modifier la fiche") }}</RouterLink>
      </div>
    </article>
    <p v-else class="chargement">{{ t("Chargement…") }}</p>
  </section>
</template>
