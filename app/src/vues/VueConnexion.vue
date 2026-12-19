<script setup>
import { ref } from "vue";
import { useRouter } from "vue-router";
import { authentifier } from "../session.js";
import { allerApresConnexion } from "../navigation.js";

const routeur = useRouter();
const courriel = ref("");
const motDePasse = ref("");
const souvenir = ref(true);
const erreur = ref("");
const envoi = ref(false);

async function seConnecter() {
  envoi.value = true;
  erreur.value = "";
  try {
    const membre = await authentifier({
      action: "connexion", courriel: courriel.value, mot_de_passe: motDePasse.value, souvenir: souvenir.value,
    });
    allerApresConnexion(routeur, membre);
  } catch (e) {
    erreur.value = e.message;
  } finally {
    envoi.value = false;
  }
}
</script>

<template>
  <section class="carte etroite">
    <h1>Connexion</h1>
    <form @submit.prevent="seConnecter">
      <label>Courriel <input v-model.trim="courriel" type="email" autocomplete="username" required autofocus></label>
      <label>Mot de passe <input v-model="motDePasse" type="password" autocomplete="current-password" required></label>
      <label class="case"><input v-model="souvenir" type="checkbox"> Rester connecté sur cet appareil</label>
      <p class="message-erreur" role="alert">{{ erreur }}</p>
      <button :disabled="envoi">Se connecter</button>
    </form>
    <p class="aide">Pas encore de compte ? Lexik est réservé à la famille : demandez un lien d’invitation à l’administrateur.</p>
  </section>
</template>
