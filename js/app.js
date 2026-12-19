// Application Lexik : choix de l'écran (installation, invitation, connexion, accueil).
// Toute donnée venant du serveur est insérée avec textContent, jamais en HTML.

import { lire, envoyer } from "./api.js";

const app = document.getElementById("app");
const params = new URLSearchParams(location.search);
let etat = { membre: null };

function afficher(idModele) {
  const modele = document.getElementById(idModele);
  app.replaceChildren(modele.content.cloneNode(true));
  return app;
}

function erreurDans(form, message) {
  form.querySelector(".message-erreur").textContent = message;
}

/** Envoie un formulaire en désactivant son bouton pendant la requête. */
function brancherFormulaire(form, traiter) {
  form.addEventListener("submit", async (evenement) => {
    evenement.preventDefault();
    const bouton = form.querySelector("button");
    bouton.disabled = true;
    erreurDans(form, "");
    try {
      await traiter(Object.fromEntries(new FormData(form)));
    } catch (e) {
      erreurDans(form, e.message);
    } finally {
      bouton.disabled = false;
    }
  });
}

function majEntete() {
  const m = etat.membre;
  document.getElementById("entete-actions").hidden = !m;
  if (!m) return;
  document.getElementById("entete-nom").textContent = `${m.nom} · ${m.role_libelle}`;
  document.getElementById("lien-admin").hidden = !m.droits.some((d) => d !== "apprendre");
}

function apresConnexion(reponse) {
  etat.membre = reponse.membre;
  // Retirer le jeton d'invitation de l'adresse une fois le compte créé.
  if (params.has("invitation")) history.replaceState(null, "", location.pathname);
  if (params.get("retour") === "admin" && etat.membre.droits.some((d) => d !== "apprendre")) {
    location.href = "admin/";
    return;
  }
  demarrer();
}

function ecranConnexion() {
  const vue = afficher("ecran-connexion");
  const form = vue.querySelector("#form-connexion");
  brancherFormulaire(form, async (champs) => {
    apresConnexion(await envoyer("api/auth.php", {
      action: "connexion", courriel: champs.courriel, mot_de_passe: champs.mot_de_passe, souvenir: champs.souvenir === "on",
    }));
  });
  form.querySelector("input").focus();
}

function ecranCompte({ titre, intro, courriel = "", action, jeton = "" }) {
  const vue = afficher("ecran-compte");
  vue.querySelector(".titre-compte").textContent = titre;
  vue.querySelector(".intro-compte").textContent = intro;
  const form = vue.querySelector("#form-compte");
  form.courriel.value = courriel;
  brancherFormulaire(form, async (champs) => {
    apresConnexion(await envoyer("api/auth.php", { action, jeton, ...champs }));
  });
  form.nom.focus();
}

async function ecranInvitation(jeton) {
  try {
    const inv = await lire(`api/auth.php?action=invitation&jeton=${encodeURIComponent(jeton)}`);
    ecranCompte({
      titre: "Bienvenue dans Lexik",
      intro: `Vous êtes invité comme ${inv.role_libelle.toLowerCase()}. Créez votre compte pour commencer.`,
      courriel: inv.courriel, action: "inscription", jeton,
    });
  } catch (e) {
    ecranConnexion();
    erreurDans(app.querySelector("form"), e.message);
  }
}

async function ecranAccueil() {
  const vue = afficher("ecran-accueil");
  const m = etat.membre;
  vue.querySelector(".bonjour").textContent = `Bonjour ${m.nom} !`;
  vue.querySelector(".role-membre").textContent = `Rôle : ${m.role_libelle}.`;
  try {
    const r = await lire("api/accueil.php");
    vue.querySelector(".nb-fiches").textContent = r.total_fiches - r.total_evidentes;
    vue.querySelector(".nb-paquets").textContent = r.paquets.length;
    vue.querySelector(".nb-evidentes").textContent = r.total_evidentes;
    const liste = vue.querySelector(".liste-paquets");
    for (const p of r.paquets) {
      const li = document.createElement("li");
      const nom = document.createElement("strong");
      nom.textContent = p.nom;
      const detail = document.createElement("span");
      detail.textContent = ` · ${p.fiches - p.evidentes} fiches${p.commun ? "" : " · paquet personnel"}`;
      li.append(nom, detail);
      liste.append(li);
    }
  } catch (e) {
    vue.querySelector(".encadre").textContent = e.message;
  }
}

async function demarrer() {
  try {
    const r = await lire("api/auth.php?action=etat");
    etat.membre = r.membre;
    if (r.version) document.getElementById("app-version").textContent = r.version;
    majEntete();
    if (r.installation) {
      ecranCompte({
        titre: "Installation de Lexik",
        intro: "Aucun compte n’existe encore. Créez le compte de l’administrateur : vous pourrez ensuite inviter la famille.",
        action: "installation",
      });
    } else if (!r.membre && params.get("invitation")) {
      ecranInvitation(params.get("invitation"));
    } else if (!r.membre) {
      ecranConnexion();
    } else {
      ecranAccueil();
    }
  } catch (e) {
    app.replaceChildren(Object.assign(document.createElement("p"), { className: "message-erreur", textContent: e.message }));
  }
}

document.getElementById("bouton-deconnexion").addEventListener("click", async () => {
  try { await envoyer("api/auth.php", { action: "deconnexion" }); } catch { /* on revient à la connexion quand même */ }
  etat.membre = null;
  majEntete();
  ecranConnexion();
});

demarrer();
