// Installer Lexik comme une application (écran d'accueil du téléphone ou de l'ordinateur).
// Chrome, Edge et Android proposent l'installation par un événement ; sur iPhone, on passe par le menu Partager.

import { ref } from "vue";

let invitation = null;
/** true quand le navigateur permet d'installer Lexik d'un clic. */
export const installable = ref(false);
/** true quand Lexik tourne déjà comme application installée. */
export const installe = ref(
  typeof window !== "undefined" && (window.matchMedia?.("(display-mode: standalone)").matches || window.navigator.standalone === true),
);
export const surIphone = typeof navigator !== "undefined" && /iphone|ipad|ipod/i.test(navigator.userAgent);

if (typeof window !== "undefined") {
  window.addEventListener("beforeinstallprompt", (e) => {
    e.preventDefault();
    invitation = e;
    installable.value = true;
  });
  window.addEventListener("appinstalled", () => {
    installe.value = true;
    installable.value = false;
  });
}

export async function installer() {
  if (!invitation) return;
  invitation.prompt();
  await invitation.userChoice.catch(() => null);
  invitation = null;
  installable.value = false;
}
