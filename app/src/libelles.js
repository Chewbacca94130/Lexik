// Libellés des listes de choix d'une fiche (mêmes valeurs que includes/vocabulaire.php).
// Les libellés sont en français et passent par t() au moment de l'affichage.

export const TYPES = {
  mot: "Mot",
  verbe_particule: "Verbe à particule",
  collocation: "Expression courante",
  idiome: "Expression idiomatique",
  proverbe: "Proverbe",
  faux_ami: "Faux ami",
};

export const REGISTRES = {
  courant: "Courant",
  familier: "Familier",
  soutenu: "Soutenu",
  argot: "Argot",
};

export const VARIANTES = {
  les_deux: "Anglais britannique et américain",
  uk: "Anglais britannique",
  us: "Anglais américain",
};

export const NIVEAUX = ["", "A1", "A2", "B1", "B2", "C1", "C2"];

export const MAX_EXEMPLES = 10;
