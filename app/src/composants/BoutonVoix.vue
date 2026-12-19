<script setup>
import { voixDisponible, parler } from "../voix.js";
import { t } from "../i18n.js";

defineProps({ texte: { type: String, required: true } });
</script>

<template>
  <button v-if="voixDisponible" type="button" class="bouton-voix" :aria-label="t('Écouter')" :title="t('Écouter')" @click="parler(texte)">🔊</button>
</template>
