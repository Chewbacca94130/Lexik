<script setup>
// Création (props.paquet) ou modification (props.id) d'une fiche.
import { ref, computed, onMounted } from "vue";
import { useRouter } from "vue-router";
import { lire, envoyer } from "../api.js";
import { session } from "../session.js";
import { t } from "../i18n.js";
import { TYPES, REGISTRES, VARIANTES, NIVEAUX, MAX_EXEMPLES } from "../libelles.js";

const props = defineProps({ id: { type: String, default: "" }, paquet: { type: String, default: "" } });
const routeur = useRouter();

const fiche = ref(null);
const paquets = ref([]);          // paquets où le membre peut ranger la fiche
const erreur = ref("");
const erreurChargement = ref("");
const enCours = ref(false);
const doublons = ref([]);         // fiches au même terme, signalées par le serveur
const confirmerSuppression = ref(false);

const nouvelle = computed(() => !props.id);
const estExpression = computed(() => ["idiome", "proverbe", "collocation", "verbe_particule"].includes(fiche.value?.type));

function ficheVide(paquetId) {
  return {
    paquet_id: paquetId, terme: "", traduction: "", type: "mot", sens_litteral: "", sens_reel: "", equivalent: "",
    registre: "courant", variante: "les_deux", niveau: "", phonetique: "", notes: "", categorie: "",
    exemples: [{ phrase: "", traduction: "" }],
  };
}

onMounted(async () => {
  try {
    const liste = await lire("api/vocabulaire.php?action=paquets");
    paquets.value = liste.paquets.filter((p) => p.modifiable);
    if (nouvelle.value) {
      fiche.value = ficheVide(Number(props.paquet));
    } else {
      const r = await lire(`api/vocabulaire.php?action=fiche&id=${encodeURIComponent(props.id)}`);
      if (!r.paquet.modifiable) throw new Error(t("Vous ne pouvez pas modifier cette fiche."));
      fiche.value = { ...r.fiche, exemples: r.fiche.exemples.length ? r.fiche.exemples : [{ phrase: "", traduction: "" }] };
      if (r.fiche.type !== "mot" || r.fiche.sens_litteral || r.fiche.sens_reel || r.fiche.equivalent) plusDeChamps.value = true;
    }
  } catch (e) {
    erreurChargement.value = e.message;
  }
});

const plusDeChamps = ref(false);

// Aide de l'IA : remplit les champs encore vides (ce que le membre a déjà tapé est gardé).
const iaDisponible = computed(() => !!session.membre?.ia);
const iaEnCours = ref(false);
const iaMessage = ref("");
async function suggerer() {
  if (!fiche.value.terme.trim()) { erreur.value = t("Tapez d’abord le mot ou l’expression en anglais."); return; }
  iaEnCours.value = true;
  iaMessage.value = "";
  erreur.value = "";
  try {
    const r = await envoyer("api/ia.php", { action: "suggerer", terme: fiche.value.terme, traduction: fiche.value.traduction });
    const s = r.fiche;
    const f = fiche.value;
    for (const champ of ["traduction", "sens_litteral", "sens_reel", "equivalent", "phonetique", "notes", "categorie"]) {
      if (!String(f[champ] || "").trim() && s[champ]) f[champ] = s[champ];
    }
    // Listes de choix : on prend la proposition tant qu'elles sont à leur valeur par défaut.
    if (f.type === "mot") f.type = s.type;
    if (f.registre === "courant") f.registre = s.registre;
    if (f.variante === "les_deux") f.variante = s.variante;
    if (!f.niveau) f.niveau = s.niveau;
    if (s.terme && s.terme.toLowerCase() !== f.terme.toLowerCase()) iaMessage.value = t("Orthographe proposée par l’IA : {0}", s.terme);
    const vides = f.exemples.filter((e) => e.phrase.trim()).length === 0;
    if (vides && s.exemples.length) f.exemples = s.exemples.map((e) => ({ ...e }));
    plusDeChamps.value = true;
    iaMessage.value = (iaMessage.value ? iaMessage.value + " " : "") + t("Fiche remplie par l’IA : relisez-la avant d’enregistrer.");
  } catch (e) {
    erreur.value = e.message;
  } finally {
    iaEnCours.value = false;
  }
}

function ajouterExemple() {
  if (fiche.value.exemples.length < MAX_EXEMPLES) fiche.value.exemples.push({ phrase: "", traduction: "" });
}

async function enregistrer(confirmerDoublon = false) {
  enCours.value = true;
  erreur.value = "";
  try {
    const r = await envoyer("api/vocabulaire.php", {
      action: "fiche_enregistrer", ...fiche.value, id: props.id ? Number(props.id) : 0, confirmer_doublon: confirmerDoublon,
    });
    routeur.push({ name: "fiche", params: { id: r.id } });
  } catch (e) {
    if (e.statut === 409 && e.donnees?.doublons) {
      doublons.value = e.donnees.doublons;
    } else {
      erreur.value = e.message;
    }
  } finally {
    enCours.value = false;
  }
}

async function supprimer() {
  enCours.value = true;
  erreur.value = "";
  try {
    const r = await envoyer("api/vocabulaire.php", { action: "fiche_supprimer", id: Number(props.id) });
    routeur.push({ name: "paquet", params: { id: r.paquet_id } });
  } catch (e) {
    erreur.value = e.message;
  } finally {
    enCours.value = false;
  }
}

function retour() {
  if (props.id) routeur.push({ name: "fiche", params: { id: props.id } });
  else routeur.push({ name: "paquet", params: { id: props.paquet } });
}
</script>

<template>
  <section>
    <h1>{{ nouvelle ? t("Nouvelle fiche") : t("Modifier la fiche") }}</h1>
    <p v-if="erreurChargement" class="message-erreur">{{ erreurChargement }}</p>
    <form v-else-if="fiche" class="carte" @submit.prevent="enregistrer(false)">
      <label>{{ t("En anglais") }}<input v-model="fiche.terme" lang="en" maxlength="190" required :placeholder="t('ex. to break the ice')"></label>
      <label>{{ t("En français") }}<input v-model="fiche.traduction" maxlength="255" required :placeholder="t('ex. briser la glace')"></label>
      <p class="aide">{{ t("Plusieurs sens ? Séparez-les par « / ».") }}</p>
      <div v-if="iaDisponible" class="aide-ia">
        <button type="button" class="secondaire" :disabled="iaEnCours" @click="suggerer">{{ iaEnCours ? t("L’IA réfléchit…") : t("✨ Suggérer avec l’IA") }}</button>
        <p v-if="iaMessage" class="message-ok">{{ iaMessage }}</p>
      </div>

      <div class="deux-colonnes">
        <label>{{ t("Type") }}
          <select v-model="fiche.type">
            <option v-for="(libelle, cle) in TYPES" :key="cle" :value="cle">{{ t(libelle) }}</option>
          </select>
        </label>
        <label>{{ t("Thème") }}
          <select v-model="fiche.paquet_id">
            <option v-for="p in paquets" :key="p.id" :value="p.id">{{ p.nom }}</option>
          </select>
        </label>
        <label>{{ t("Sous-thème") }}<input v-model="fiche.categorie" maxlength="60" :placeholder="t('ex. Finance')"></label>
      </div>
      <p v-if="fiche.type === 'faux_ami'" class="aide">{{ t("Un faux ami ressemble au français mais veut dire autre chose : il n’est jamais mis de côté comme « trop évident ».") }}</p>

      <fieldset>
        <legend>{{ t("Exemples") }}</legend>
        <div v-for="(e, i) in fiche.exemples" :key="i" class="exemple-saisie">
          <input v-model="e.phrase" lang="en" maxlength="500" :aria-label="t('Phrase en anglais {0}', i + 1)" :placeholder="t('Phrase en anglais')">
          <input v-model="e.traduction" maxlength="500" :aria-label="t('Traduction {0}', i + 1)" :placeholder="t('Traduction (facultatif)')">
          <button type="button" class="lien" @click="fiche.exemples.splice(i, 1)">{{ t("Retirer") }}</button>
        </div>
        <button v-if="fiche.exemples.length < MAX_EXEMPLES" type="button" class="secondaire" @click="ajouterExemple">{{ t("Ajouter un exemple") }}</button>
      </fieldset>

      <button v-if="!plusDeChamps" type="button" class="lien" @click="plusDeChamps = true">{{ t("Plus de détails (sens, registre, niveau…)") }}</button>
      <template v-else>
        <template v-if="estExpression || fiche.sens_litteral || fiche.sens_reel">
          <label>{{ t("Mot à mot") }}<input v-model="fiche.sens_litteral" maxlength="255" :placeholder="t('ex. casser la glace')"></label>
          <label>{{ t("Ce que ça veut dire") }}<input v-model="fiche.sens_reel" maxlength="500"></label>
        </template>
        <label>{{ t("Équivalent en français") }}<input v-model="fiche.equivalent" maxlength="255"></label>
        <div class="deux-colonnes">
          <label>{{ t("Registre") }}
            <select v-model="fiche.registre">
              <option v-for="(libelle, cle) in REGISTRES" :key="cle" :value="cle">{{ t(libelle) }}</option>
            </select>
          </label>
          <label>{{ t("Variante") }}
            <select v-model="fiche.variante">
              <option v-for="(libelle, cle) in VARIANTES" :key="cle" :value="cle">{{ t(libelle) }}</option>
            </select>
          </label>
          <label>{{ t("Niveau") }}
            <select v-model="fiche.niveau">
              <option v-for="n in NIVEAUX" :key="n" :value="n">{{ n || t("Non précisé") }}</option>
            </select>
          </label>
        </div>
        <label>{{ t("Prononciation") }}<input v-model="fiche.phonetique" maxlength="120" placeholder="/aɪs/"></label>
        <label>{{ t("Notes") }}<textarea v-model="fiche.notes" maxlength="1000" rows="3"></textarea></label>
      </template>

      <div v-if="doublons.length" class="encadre avertissement">
        <strong>{{ t("Ce mot existe déjà :") }}</strong>
        <ul>
          <li v-for="d in doublons" :key="d.id">
            <RouterLink :to="{ name: 'fiche', params: { id: d.id } }" target="_blank">{{ d.terme }}</RouterLink> = {{ d.traduction }} ({{ d.paquet_nom }})
          </li>
        </ul>
        <button type="button" :disabled="enCours" @click="enregistrer(true)">{{ t("Enregistrer quand même") }}</button>
      </div>

      <p class="message-erreur">{{ erreur }}</p>
      <div class="barre-actions">
        <button type="submit" :disabled="enCours">{{ t("Enregistrer") }}</button>
        <button type="button" class="secondaire" @click="retour">{{ t("Annuler") }}</button>
        <template v-if="!nouvelle">
          <button v-if="!confirmerSuppression" type="button" class="danger" @click="confirmerSuppression = true">{{ t("Supprimer la fiche") }}</button>
          <button v-else type="button" class="danger" :disabled="enCours" @click="supprimer">{{ t("Confirmer la suppression") }}</button>
        </template>
      </div>
    </form>
    <p v-else class="chargement">{{ t("Chargement…") }}</p>
  </section>
</template>
