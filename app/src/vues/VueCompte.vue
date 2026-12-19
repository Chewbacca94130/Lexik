<script setup>
// Création de compte : installation (premier administrateur) ou inscription par invitation.
import { ref, computed, onMounted } from "vue";
import { useRouter } from "vue-router";
import { lire } from "../api.js";
import { authentifier } from "../session.js";
import { allerApresConnexion } from "../navigation.js";
import { t } from "../i18n.js";

const props = defineProps({
  mode: { type: String, required: true },   // installation | inscription
  jeton: { type: String, default: "" },
});

const routeur = useRouter();
const nom = ref("");
const courriel = ref("");
const motDePasse = ref("");
const erreur = ref("");
const envoi = ref(false);
const invitation = ref(null);
const invitationInvalide = ref("");

const titre = computed(() => (props.mode === "installation" ? t("Installation de Lexik") : t("Bienvenue dans Lexik")));
const intro = computed(() => {
  if (props.mode === "installation") {
    return t("Aucun compte n’existe encore. Créez le compte de l’administrateur : vous pourrez ensuite inviter la famille.");
  }
  return invitation.value
    ? t("Vous êtes invité comme {0}. Créez votre compte pour commencer.", invitation.value.role_libelle.toLowerCase())
    : "";
});

onMounted(async () => {
  if (props.mode !== "inscription") return;
  try {
    invitation.value = await lire(`api/auth.php?action=invitation&jeton=${encodeURIComponent(props.jeton)}`);
    courriel.value = invitation.value.courriel || "";
  } catch (e) {
    invitationInvalide.value = e.message;
  }
});

async function creer() {
  envoi.value = true;
  erreur.value = "";
  try {
    const membre = await authentifier({
      action: props.mode, jeton: props.jeton, nom: nom.value, courriel: courriel.value, mot_de_passe: motDePasse.value,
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
    <h1>{{ titre }}</h1>
    <template v-if="invitationInvalide">
      <p class="message-erreur">{{ invitationInvalide }}</p>
      <RouterLink to="/connexion">{{ t("Aller à la connexion") }}</RouterLink>
    </template>
    <template v-else>
      <p>{{ intro }}</p>
      <form @submit.prevent="creer">
        <label>{{ t("Prénom") }} <input v-model.trim="nom" type="text" maxlength="80" autocomplete="given-name" required autofocus></label>
        <label>{{ t("Courriel") }} <input v-model.trim="courriel" type="email" autocomplete="username" required></label>
        <label>{{ t("Mot de passe (8 caractères minimum)") }}
          <input v-model="motDePasse" type="password" minlength="8" autocomplete="new-password" required>
        </label>
        <p class="message-erreur" role="alert">{{ erreur }}</p>
        <button :disabled="envoi">{{ t("Créer mon compte") }}</button>
      </form>
    </template>
  </section>
</template>
