<script setup>
import { watch } from "vue";
import { useRouter } from "vue-router";
import { enAttente, viderFile, actualiserCompteur } from "./hors-ligne.js";
import { session, accesAdministration, deconnecter, chargerSession } from "./session.js";
import { langue, changerLangue, t } from "./i18n.js";

const routeur = useRouter();
const iconeUrl = "icon.svg";   // relatif à la page : fonctionne aussi dans un sous-dossier

// Dès qu'un membre est connecté, on envoie les réponses données sans réseau.
watch(() => session.membre?.id, (id) => { actualiserCompteur(); if (id) viderFile(); }, { immediate: true });

async function basculerLangue() {
  changerLangue(langue.value === "fr" ? "en" : "fr");
  if (session.membre) await chargerSession();   // libellé du rôle dans la nouvelle langue
}

async function seDeconnecter() {
  await deconnecter();
  routeur.push({ name: "connexion" });
}
</script>

<template>
  <header class="entete">
    <RouterLink class="marque" to="/"><img :src="iconeUrl" alt="" width="32" height="32"> Lexik</RouterLink>
    <nav class="entete-actions">
      <template v-if="session.membre">
        <RouterLink :to="{ name: 'revision' }">{{ t("Réviser") }}</RouterLink>
        <RouterLink :to="{ name: 'progression' }">{{ t("Progression") }}</RouterLink>
        <RouterLink :to="{ name: 'vocabulaire' }">{{ t("Vocabulaire") }}</RouterLink>
        <RouterLink :to="{ name: 'reglages' }">{{ t("Réglages") }}</RouterLink>
        <span>{{ session.membre.nom }} · {{ session.membre.role_libelle }}</span>
        <a v-if="accesAdministration" href="admin/">{{ t("Administration") }}</a>
        <button type="button" class="lien" @click="seDeconnecter">{{ t("Déconnexion") }}</button>
      </template>
      <button type="button" class="bouton-langue" :aria-label="t('Changer de langue')" :lang="langue === 'fr' ? 'en' : 'fr'" @click="basculerLangue">
        {{ langue === "fr" ? "EN" : "FR" }}
      </button>
    </nav>
  </header>

  <main class="app" aria-live="polite">
    <p v-if="enAttente && session.membre && $route.name !== 'revision'" class="message-attente">
      {{ enAttente === 1 ? t("1 réponse en attente d’envoi : elle partira dès que le réseau reviendra.") : t("{0} réponses en attente d’envoi : elles partiront dès que le réseau reviendra.", enAttente) }}
    </p>
    <p v-if="session.erreur" class="message-erreur">{{ session.erreur }}</p>
    <p v-else-if="!session.charge" class="chargement">{{ t("Chargement…") }}</p>
    <RouterView v-else :key="$route.fullPath" />
  </main>

  <footer class="pied">Lexik · {{ t("version {0}", session.version || "…") }}</footer>
</template>
