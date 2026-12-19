// Après une connexion : retour vers l'administration si elle l'avait demandée, sinon l'accueil.
export function allerApresConnexion(routeur, membre) {
  const retour = sessionStorage.getItem("lexik_retour");
  sessionStorage.removeItem("lexik_retour");
  if (retour === "admin" && membre.administration) {
    location.href = "admin/";
    return;
  }
  routeur.push({ name: "accueil" });
}
