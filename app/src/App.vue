<script setup>
import { useRouter } from "vue-router";
import { session, accesAdministration, deconnecter } from "./session.js";

const routeur = useRouter();
const iconeUrl = "icon.svg";   // relatif à la page : fonctionne aussi dans un sous-dossier

async function seDeconnecter() {
  await deconnecter();
  routeur.push({ name: "connexion" });
}
</script>

<template>
  <header class="entete">
    <RouterLink class="marque" to="/"><img :src="iconeUrl" alt="" width="32" height="32"> Lexik</RouterLink>
    <nav v-if="session.membre" class="entete-actions">
      <span>{{ session.membre.nom }} · {{ session.membre.role_libelle }}</span>
      <a v-if="accesAdministration" href="admin/">Administration</a>
      <button type="button" class="lien" @click="seDeconnecter">Déconnexion</button>
    </nav>
  </header>

  <main class="app" aria-live="polite">
    <p v-if="session.erreur" class="message-erreur">{{ session.erreur }}</p>
    <p v-else-if="!session.charge" class="chargement">Chargement…</p>
    <RouterView v-else />
  </main>

  <footer class="pied">Lexik · version {{ session.version || "…" }}</footer>
</template>
