// Prononciation par la synthèse vocale du navigateur (gratuite, rien à installer).
// Accent britannique (en-GB) ou américain (en-US) selon le réglage du membre.

import { session } from "./session.js";

export const voixDisponible = typeof window !== "undefined" && "speechSynthesis" in window;

function choisirVoix(langue) {
  const voix = window.speechSynthesis.getVoices();
  return voix.find((v) => v.lang === langue) || voix.find((v) => v.lang.replace("_", "-").startsWith(langue)) || voix.find((v) => v.lang.startsWith("en")) || null;
}

export function parler(texte) {
  if (!voixDisponible || !texte) return;
  const langue = session.membre?.reglages?.accent === "us" ? "en-US" : "en-GB";
  const message = new SpeechSynthesisUtterance(String(texte).replace(/\([^)]*\)/g, ""));
  message.lang = langue;
  const voix = choisirVoix(langue);
  if (voix) message.voice = voix;
  message.rate = 0.9;
  window.speechSynthesis.cancel();
  window.speechSynthesis.speak(message);
}
